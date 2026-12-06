--!strict
-- CourseService: the buoy course. A gate counts only when the hull is inside the next GateTrigger
-- AND the owner is aboard, in order. Publishes where the next gate is for the HUD arrow, with a
-- stateless lane exit before Gate1 so a berthed ship is never pointed into the pier.
-- Writes the player attributes CourseGate, CourseComplete, CourseTimeSeconds and the ship
-- attributes NextGateIndex, NextGateBearingDeg, NextGateRelDeg.
-- [M2] A Sinking ship is skipped. After the course, while the owner's fight chain runs (FightStep
-- 1..#FightSteps, FightComplete not true), the bearing points at the practice buoy: up the berth
-- lane first for a ship back at its berth, then Sparring.Center. NextGateIndex keeps its value.
-- [M3] restoreComplete marks the course done for a returning player whose saved profile has
-- tutorialComplete (step 8 is the course finish, so the course holds no other state).
-- [M4] Once the course is done and the fight chain is not running, the ship attribute CompassTarget
-- (this module is its only writer) names the treasure compass target and NextGate* point at it:
-- "Isle" (Landing.IsleMoorPoint, up the berth lane first) for treasure steps 1-2, and [U2] for
-- steps 3-4 while no chest is carried or on the rack and the ship is not moored at the isle; "Home"
-- (Landing.HarborMoorPoint) while not moored in the harbor with steps 5-6 to go or unbanked cargo
-- after the chain, else "" and nothing is published. It reads attributes only.
-- [cycle 12] after the chain, a held chart with room on the rack points at the isle until the ship
-- is moored there, and shows no arrow while it is, nor while it is moored at home with cargo aboard
-- (M4's bank-first rule).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ShipMath = require(ReplicatedStorage.Shared.ShipMath)
local BoardingService = require(script.Parent.BoardingService)
local ShipRegistry = require(script.Parent.ShipRegistry)

local COURSE_GATE_TAG = "CourseGate"
local SHIP_TAG = "Ship"
-- [M4] CompassTarget values, and the MooredAt value of the harbor landing (BoardingService).
local COMPASS_ISLE = "Isle"
local COMPASS_HOME = "Home"
local COMPASS_NONE = ""
local LANDING_HARBOR = "Harbor"
local LANDING_ISLE = "Isle" -- [U2] the MooredAt value of the isle landing (BoardingService)
-- [cycle 12] The player attribute ChartService writes, and its held-map value.
local CHART_STATE_ATTRIBUTE = "ChartState"
local CHART_HELD = "Held"
-- [M4] The compass keys on the Content.TreasureSteps Guide flow, the same key that
-- GuideRules.resolveTreasure dispatches on (rule 2b). A new or reordered row then never splits the
-- compass from the guide.
local ISLE_FLOWS: { [string]: boolean } = { Isle = true, Anchor = true } -- sail there, moor there
local CHEST_FLOWS: { [string]: boolean } = { Chest = true, Stow = true } -- [U2] rule 2b's steps
local HOME_FLOWS: { [string]: boolean } = { Home = true, Bank = true } -- sail home, bank

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("CourseService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local CourseService = {}

local _gates: { BasePart } = {}
local _courseStart: { [Player]: number } = {}
local _lastPublish: { [Model]: number } = {}
local _warnedShips: { [Model]: boolean } = {}
local _accumulator = 0
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function gateIndexOf(part: BasePart): number
	local index = part:GetAttribute("GateIndex")
	return if typeof(index) == "number" then index else math.huge
end

-- The CourseGate-tagged GateTrigger Parts, sorted by GateIndex.
local function collectGates(): { BasePart }
	local gates: { BasePart } = {}
	for _, tagged in CollectionService:GetTagged(COURSE_GATE_TAG) do
		if tagged:IsA("BasePart") and typeof(tagged:GetAttribute("GateIndex")) == "number" then
			table.insert(gates, tagged)
		end
	end
	table.sort(gates, function(a: BasePart, b: BasePart): boolean
		return gateIndexOf(a) < gateIndexOf(b)
	end)
	return gates
end

local function refreshGates()
	_gates = collectGates()
end

local function validateGates()
	if #_gates ~= #Content.CourseGates then
		warn(
			string.format(
				"CourseService: %d CourseGate-tagged GateTriggers, Content.CourseGates has %d rows",
				#_gates,
				#Content.CourseGates
			)
		)
	end
	for index, gate in _gates do
		local row = Content.CourseGates[index]
		if gateIndexOf(gate) ~= index then
			warn(
				"CourseService: "
					.. gate:GetFullName()
					.. " has GateIndex "
					.. gateIndexOf(gate)
					.. ", expected "
					.. index
			)
		end
		if row and (gate:GetAttribute("IsFinish") == true) ~= row.IsFinish then
			warn(
				"CourseService: "
					.. gate:GetFullName()
					.. " IsFinish differs from Content.CourseGates"
			)
		end
	end
end

-- The lane-exit point straight up the ship's berth lane, Course.LaneExitLeadStuds past the cove
-- mouth, while HullRoot z > Course.LaneExitZ; nil once past it (or with no berth pivot).
local function laneExitPoint(ship: Model, position: Vector3): Vector3?
	local course = Balance.Course
	if position.Z <= course.LaneExitZ then
		return nil
	end
	local berthIndex = ship:GetAttribute("BerthIndex")
	local pivot = if typeof(berthIndex) == "number"
		then ShipRegistry.berthPivot(berthIndex)
		else nil
	if pivot == nil then
		return nil
	end
	return Vector3.new(
		pivot.Position.X,
		Balance.World.SeaLevelY,
		course.LaneExitZ - course.LaneExitLeadStuds
	)
end

-- Where the HUD arrow points: the next gate, or before Gate1 the lane-exit point.
local function aimPoint(ship: Model, gate: number, position: Vector3): Vector3
	if gate == 0 then
		local laneExit = laneExitPoint(ship, position)
		if laneExit then
			return laneExit
		end
	end
	return _gates[gate + 1].Position
end

-- [M2] The fight chain is running: FightStep 1..#FightSteps and FightComplete not true.
local function fightRunning(owner: Player): boolean
	local fightStep = owner:GetAttribute("FightStep")
	return typeof(fightStep) == "number"
		and fightStep >= 1
		and fightStep <= #Content.FightSteps
		and owner:GetAttribute("FightComplete") ~= true
end

-- [M4] The treasure compass target after the course and the fight: its CompassTarget name and
-- world point, or COMPASS_NONE and nil. The step's Guide flow decides, as in GuideRules.
local function treasureTarget(owner: Player, ship: Model, position: Vector3): (string, Vector3?)
	local stepValue = owner:GetAttribute("TreasureStep")
	local step = if typeof(stepValue) == "number" then stepValue else 0
	local row = Content.TreasureSteps[step]
	local flow = if row then row.Guide else ""
	local complete = owner:GetAttribute("TreasureComplete") == true
	local cargoValue = ship:GetAttribute("CargoCount")
	local cargo = if typeof(cargoValue) == "number" then cargoValue else 0
	-- [U2] Chest and Stow with no chest in hand or on the rack point back at the isle until the
	-- ship is moored there: GuideRules guides them as the Isle step on the same test (rule 2b).
	local lostIsle = CHEST_FLOWS[flow] == true
		and owner:GetAttribute("Carrying") ~= true
		and cargo < 1
		and ship:GetAttribute("MooredAt") ~= LANDING_ISLE
	if not complete and (ISLE_FLOWS[flow] == true or lostIsle) then
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	-- [cycle 12] A held chart with room on the rack (ChartService writes ChartState): no arrow while the
	-- ship is moored at the isle (dig first, whatever the cargo), else the isle, up the berth lane first.
	-- Once the chest is aboard the map is gone, and the Home rule below takes over.
	if
		complete
		and owner:GetAttribute(CHART_STATE_ATTRIBUTE) == CHART_HELD
		and cargo < Balance.Cargo.MaxSlots
		and not (ship:GetAttribute("MooredAt") == LANDING_HARBOR and cargo > 0) -- at home with cargo: M4's rule (bank first)
	then
		if ship:GetAttribute("MooredAt") == LANDING_ISLE then
			return COMPASS_NONE, nil
		end
		return COMPASS_ISLE, laneExitPoint(ship, position) or Balance.Landing.IsleMoorPoint
	end
	if
		ship:GetAttribute("MooredAt") ~= LANDING_HARBOR
		and ((not complete and HOME_FLOWS[flow] == true) or (complete and cargo > 0))
	then
		return COMPASS_HOME, Balance.Landing.HarborMoorPoint
	end
	return COMPASS_NONE, nil
end

local function setCompassTarget(ship: Model, target: string)
	if ship:GetAttribute("CompassTarget") ~= target then
		ship:SetAttribute("CompassTarget", target)
	end
end

-- Publish the bearing to a point, throttled to Ship.AttributeHz (NextGateIndex only when given).
local function publishBearing(
	ship: Model,
	now: number,
	position: Vector3,
	target: Vector3,
	nextIndex: number?
)
	local lastPublish = _lastPublish[ship]
	if lastPublish and now - lastPublish < 1 / Balance.Ship.AttributeHz then
		return
	end
	_lastPublish[ship] = now
	local bearing = ShipMath.bearingDeg(position, target)
	local headingValue = ship:GetAttribute("HeadingDeg")
	local heading = if typeof(headingValue) == "number" then headingValue else 0
	if nextIndex ~= nil then
		ship:SetAttribute("NextGateIndex", nextIndex)
	end
	ship:SetAttribute("NextGateBearingDeg", bearing)
	ship:SetAttribute("NextGateRelDeg", ShipMath.relDeg(heading, bearing))
end

local function checkShip(ship: Model, now: number)
	-- AI ships [M2] and ownerless ships are skipped before any owner attribute is read.
	if ship:GetAttribute("OwnerUserId") == 0 then
		return
	end
	if ship:GetAttribute("Sinking") == true then -- [M2] HullService owns Sinking
		return
	end
	local owner = ShipRegistry.getOwner(ship)
	local hullRoot = findPart(ship, "HullRoot")
	if owner == nil or hullRoot == nil then
		return
	end
	local gateCount = #_gates
	if gateCount == 0 then
		return
	end
	if _courseStart[owner] == nil and ship:GetAttribute("AnchorDown") == false then
		_courseStart[owner] = now -- the clock starts the first time the anchor is up
	end

	local stored = owner:GetAttribute("CourseGate")
	local gate = if typeof(stored) == "number" then stored else 0
	local position = hullRoot.Position
	if gate >= gateCount then
		-- Course done: keep the last NextGate* values, except during the fight chain [M2], when
		-- the bearing points up the berth lane, then at the practice buoy, and [M4] toward the
		-- treasure compass target once the fight chain is not running.
		if fightRunning(owner) then
			setCompassTarget(ship, COMPASS_NONE)
			local target = laneExitPoint(ship, position) or Balance.Sparring.Center
			publishBearing(ship, now, position, target, nil)
			return
		end
		local compass, point = treasureTarget(owner, ship, position)
		setCompassTarget(ship, compass)
		if point then
			publishBearing(ship, now, position, point, nil)
		end
		return
	end
	setCompassTarget(ship, COMPASS_NONE) -- [M4] the course itself: no treasure target
	local nextIndex = gate + 1
	if ShipMath.inBox(_gates[nextIndex], position) and BoardingService.isAboard(owner, ship) then
		gate = nextIndex
		owner:SetAttribute("CourseGate", gate)
		notify(owner, "GatePassed", gate)
		local row = Content.CourseGates[gate]
		if row and row.IsFinish then
			local elapsed = now - (_courseStart[owner] or now)
			owner:SetAttribute("CourseTimeSeconds", elapsed)
			owner:SetAttribute("CourseComplete", true)
			notify(owner, "CourseComplete", math.floor(elapsed))
		end
		_lastPublish[ship] = nil -- swing the arrow to the new gate at once
		if gate >= gateCount then
			return
		end
	end

	publishBearing(ship, now, position, aimPoint(ship, gate, position), gate + 1)
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Course.CheckHz then
		return
	end
	_accumulator = 0
	local shipsFolder = workspace:FindFirstChild("Ships")
	if not shipsFolder then
		return
	end
	local now = os.clock()
	for _, ship in shipsFolder:GetChildren() do
		if ship:IsA("Model") and CollectionService:HasTag(ship, SHIP_TAG) then
			local ok, err = pcall(checkShip, ship, now)
			if not ok and not _warnedShips[ship] then
				_warnedShips[ship] = true -- one line per ship, never a per-tick flood
				warn("CourseService: gate check failed for " .. ship.Name .. ": " .. tostring(err))
			end
		end
	end
end

-- A fresh course for this player (Main calls it on PlayerAdded).
function CourseService.reset(player: Player)
	_courseStart[player] = nil
	player:SetAttribute("CourseGate", 0)
	player:SetAttribute("CourseComplete", false)
	player:SetAttribute("CourseTimeSeconds", 0)
end

-- [M3] The course, already finished in a saved session: done at once, with no Ui_Notify. Main
-- calls it after reset once the load resolves. checkShip then treats the course as done.
function CourseService.restoreComplete(player: Player)
	_courseStart[player] = nil
	player:SetAttribute("CourseGate", #Content.CourseGates)
	player:SetAttribute("CourseComplete", true)
	player:SetAttribute("CourseTimeSeconds", 0)
end

function CourseService.clear(player: Player)
	_courseStart[player] = nil
end

function CourseService.init()
	if _initialized then
		return
	end
	_initialized = true
	refreshGates()
	validateGates()
	CollectionService:GetInstanceAddedSignal(COURSE_GATE_TAG):Connect(refreshGates)
	CollectionService:GetInstanceRemovedSignal(COURSE_GATE_TAG):Connect(refreshGates)
	ShipRegistry.onShipDespawning(function(ship: Model)
		_lastPublish[ship] = nil
		_warnedShips[ship] = nil
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(CourseService)
