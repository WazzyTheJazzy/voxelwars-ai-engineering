--!strict
-- GuideView: the client half of the M1 tutorial guide (cycle 5). Only HudController requires it:
-- start(deps) once, then refresh() when one of its own guide inputs changes.
-- - Snapshot: built from replicated attributes and cached parts at Guide.RefreshHz, and at once on
--   the attributes that move a cue. GuideRules.resolve turns it into one cue at a time.
-- - Draws only GuideLayer and its children (TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer,
--   KeyCap, GuideHalo, HaloStroke), wherever GuidePointer and GuideHalo are parented.
-- - Presentation only: it never fires a remote, never writes a server-visible property and never
--   touches a HudController property. TutorialService decides progress.
-- - The render step is bound only while a World or Button cue shows, and nothing is looked up or
--   allocated per frame. At TutorialComplete, or a step outside 1..8, the cue is Off, everything
--   hides, the render step is unbound and the tick idles; the attribute listeners stay, so a
--   tutorial restart re-arms the guide.
-- - Debug attributes on GuideLayer (client-local, never replicated): GuideCue, GuideStep,
--   GuideFlow, GuideKey, GuideGateDistance, GuideMode, GuideWorldPoint and GuideShipLocal.
-- - Cycle 6: the steering coach takes the flat distance to the next GateTrigger (_gateDistance),
--   and the edge arrow's track is tightened by the arrow's real half height
--   (_layer.edgeHalfHeight).
-- - Cycle 7: the ground trail. While Balance.Guide.Trail.Enabled, start loads the optional
--   ShipHud.GuideTrail module; every applyCue calls its update and the render step's World branch
--   its render, each in its own pcall, and the first error drops the trail for the session (the
--   guide then runs as in cycle 6). The edge arrow yields to the trail (GuideMode Trail) only
--   while the target is ahead of the camera and at least Guide.Trail.OnScreenMinChevrons chevrons
--   are on screen. The trail's parts and the GuideTrail* attributes belong to GuideTrail.
-- - Cycle 9 (M2): after the tutorial the same tick, snapshot and cue machinery runs the fight chain
--   (Content.FightSteps; GuideChain "Fight", GuideStep = FightStep): the practice buoy at the helm,
--   the cannon to man (GuideRules.cannonSide), the aim coach (GuideRules.aimCoach over CannonMath,
--   loaded lazily on the first fight tick), and Off at FightComplete. Its state and helpers live in
--   _fight, its constants in FIGHT.
-- - Cycle 11 (M4): after FightComplete the same machinery runs the treasure chain
--   (Content.TreasureSteps; GuideChain "Treasure", GuideStep = TreasureStep): the helm and the
--   landing to anchor at, the HoldHatch on your deck, and the IsleLanding bollard (its own world
--   kind, "Landing", found at the moment of use). Its helpers live in _treasure, its constants in
--   TREASURE.
-- - Local ceiling (bug #19): this main chunk sits near Luau's limit of 200 top-level locals (191
--   from cycle 11). New constants go into ATTR, MODE, FIGHT, TREASURE or another frozen table, new
--   state into a table or into GuideTrail, new helpers into _fight, _treasure, GuideTrail or
--   GuideRules: never add a top-level local without taking one away.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

export type Deps = {
	hud: ScreenGui,
	getOwnShip: () -> Model?,
	getActionPromptName: () -> string?,
	getRaisingUntil: () -> number,
	onActiveChanged: (active: boolean) -> (),
	-- [M2] The ProximityPrompt the ActionButton mirrors, or nil. Missing: actionOnTarget is false.
	getActionPrompt: (() -> ProximityPrompt?)?,
}

type GuideViewModule = {
	start: (deps: Deps) -> (),
	refresh: () -> (),
}

-- The top level never waits. HudController loads this view deferred, after every HUD wire and
-- once the join snapshot is in, so a module missing here is a broken place, not a slow one: the
-- view then loads as a stub whose start warns once and returns, and the HUD runs without a guide.
local REQUIRED_MODULES: { { string } } = {
	{ "Config", "Balance" },
	{ "Config", "Content" },
	{ "GuideRules" },
	{ "ShipMath" },
	{ "VoxelParts" },
}

local function missingModules(): { string }
	local missing: { string } = {}
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	for _, path in REQUIRED_MODULES do
		local node: Instance? = shared
		for _, name in path do
			node = if node then node:FindFirstChild(name) else nil
		end
		if node == nil or not node:IsA("ModuleScript") then
			table.insert(missing, "Shared." .. table.concat(path, "."))
		end
	end
	return missing
end

local missingNames = missingModules()
if #missingNames > 0 then
	local stubWarned = false
	local stub: GuideViewModule = {
		start = function(_deps: Deps)
			if not stubWarned then
				stubWarned = true
				warn(
					"GuideView: ReplicatedStorage is missing "
						.. table.concat(missingNames, ", ")
						.. "; no tutorial guide"
				)
			end
		end,
		refresh = function() end,
	}
	return table.freeze(stub)
end

-- Every module below exists (checked above), so each WaitForChild returns at once.
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))
local GuideRules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GuideRules"))
local ShipMath = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShipMath"))
local VoxelParts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VoxelParts"))

type Elements = {
	layer: Frame,
	targetMarker: TextLabel,
	edgeArrow: Frame,
	edgeGlyph: TextLabel,
	pointer: TextLabel,
	keyCap: TextLabel,
	halo: Frame,
	haloStroke: UIStroke,
}

local RENDER_STEP_NAME = "HoldFastGuide"
local RENDER_PRIORITY = Enum.RenderPriority.Camera.Value + 1 -- after the camera: this frame's view

local GANGPLANK_TAG = "Gangplank"
local COURSE_GATE_TAG = "CourseGate"
local BUOY_TAG = "Buoy"
local BERTH_TAG = "Berth"

local SHIP_ID_PREFIX = "Ship_"
local MAP_NAME = "Map"
local HARBOR_COVE_NAME = "HarborCove"
local BERTH_PREFIX = "Berth"
local SHIP_PIVOT_NAME = "ShipPivot"
local HULL_ROOT_NAME = "HullRoot"
local ROOT_PART_NAME = "HumanoidRootPart"
local RETURN_BUTTON_NAME = "ReturnButton"

local TARGET_HELM_PEDESTAL = "HelmPedestal"
local TARGET_LADDER_PORT = "LadderPort"
local TARGET_LADDER_STARBOARD = "LadderStarboard"
local TARGET_CAPSTAN = "Capstan"
local TARGET_BOARD_POINT = "BoardPoint"
local TARGET_GANGPLANK = "Gangplank"
local TARGET_JUMP_PORT = "JumpPort"
local TARGET_JUMP_STARBOARD = "JumpStarboard"
local TARGET_LANE_EXIT = "LaneExit"

local COMMAND_RUDDER_LEFT = "RudderLeft"
local COMMAND_RUDDER_RIGHT = "RudderRight"
local FLOW_WALK = "Walk"
local FLOW_OVERBOARD = "Overboard"
local SIDE_BOTTOM = "Bottom"
local SIDE_ABOVE_ROW = "AboveRow"
local GLYPH_MARKER = "Marker"
local GLYPH_EDGE = "Edge"
local KEYBOARD_AND_MOUSE = "KeyboardAndMouse"

local KIND_OFF = GuideRules.Kind.Off
local KIND_WAIT = GuideRules.Kind.Wait
local KIND_WORLD = GuideRules.Kind.World
local KIND_BUTTON = GuideRules.Kind.Button

-- GuideMode values. One frozen table on purpose (bug #19): see the local ceiling above.
local MODE = table.freeze({
	Off = "Off",
	Wait = "Wait",
	OnTarget = "OnTarget",
	Trail = "Trail", -- cycle 7: the ground trail shows the way; no marker, no edge arrow
	Edge = "Edge",
	Hidden = "Hidden",
	Button = "Button",
})

-- What a World cue's point is made of (see worldPoint).
local WORLD_NONE = ""
local WORLD_SHIP = "Ship" -- a welded ship part: HullRoot.CFrame * (local centre + lift)
local WORLD_JUMP = "Jump" -- beside a ladder over the water
local WORLD_GANGPLANK = "Gangplank"
local WORLD_GATE = "Gate" -- the lane exit or the next gate (CourseService.aimPoint)

-- Debug attribute names on GuideLayer. One frozen table on purpose: this main chunk sits near
-- Luau's 200-local limit, so new constants join a table instead of adding top-level locals.
local ATTR = table.freeze({
	Cue = "GuideCue",
	Step = "GuideStep",
	Flow = "GuideFlow",
	Key = "GuideKey",
	GateDistance = "GuideGateDistance",
	Mode = "GuideMode",
	WorldPoint = "GuideWorldPoint",
	ShipLocal = "GuideShipLocal",
	Chain = "GuideChain", -- [M2] "Fight" or "Tutorial"; removed when Off
})

-- [M2] The fight chain's constants. One frozen table on purpose (bug #19).
local FIGHT = table.freeze({
	AiShipTag = "AiShip",
	CannonPrompt = "CannonPrompt",
	CannonSeat = "CannonSeat",
	CannonPrefix = "Cannon", -- CannonPort1/2, CannonStarboard1/2
	PortSide = "Port",
	StarboardSide = "Starboard",
	PortTarget = "CannonPort2", -- the aft cannons are the ones the guide sends you to
	StarboardTarget = "CannonStarboard2",
	SparringBuoy = "SparringBuoy",
	DuelState = "Duel",
	ChainFight = "Fight",
	ChainTutorial = "Tutorial",
	CannonMathName = "CannonMath",
	Flat = Vector3.new(1, 0, 1),
})

-- [M4] The treasure chain's constants. One frozen table on purpose (bug #19). It sits above
-- SHIP_TARGETS, whose array literal reads HatchTarget at load.
local TREASURE = table.freeze({
	HatchTarget = "HoldHatch", -- the Part holding the Stow, Bank and Ashore prompts
	LandingTarget = "IsleLanding", -- the target of GuideRules' World:IsleLanding cue
	WorldLanding = "Landing", -- its own world kind: GuideTrail draws no route for it
	ChainTreasure = "Treasure",
	IsleName = "TreasureIsle",
	LandingName = "IsleLanding",
	BollardName = "Bollard",
	Harbor = "Harbor", -- MooredAt of a ship anchored inside the harbor's BankZone
	StepAttribute = "TreasureStep",
	CompleteAttribute = "TreasureComplete",
	CarryingAttribute = "Carrying",
	MooredAtAttribute = "MooredAt",
	LandingInRangeAttribute = "LandingInRange",
	CargoCountAttribute = "CargoCount",
})

-- Attributes that move a cue: a change rebuilds the snapshot at once.
local PLAYER_ATTRIBUTES: { [string]: boolean } = {
	TutorialStep = true,
	TutorialComplete = true,
	AboardShipId = true,
	AtHelm = true,
	InWater = true,
	CourseGate = true,
	CourseComplete = true,
	FightStep = true, -- [M2]
	FightComplete = true,
	AtCannon = true,
	Carrying = true, -- [M4]
	TreasureStep = true,
	TreasureComplete = true,
}
local SHIP_ATTRIBUTES: { [string]: boolean } = {
	AnchorDown = true,
	SailNotch = true,
	RudderNotch = true,
	NextGateRelDeg = true,
	Sinking = true, -- [M2]
	CargoCount = true, -- [M4]
	MooredAt = true,
	LandingInRange = true,
}

-- Welded ship targets whose HullRoot-local centres are read once per ship ([M2] the aft cannons:
-- their seat centres; [M4] the HoldHatch).
local SHIP_TARGETS: { string } = {
	TARGET_HELM_PEDESTAL,
	TARGET_LADDER_PORT,
	TARGET_LADDER_STARBOARD,
	TARGET_CAPSTAN,
	TARGET_BOARD_POINT,
	FIGHT.PortTarget,
	FIGHT.StarboardTarget,
	TREASURE.HatchTarget,
}

local HALF = 0.5
local UNSET = -1 -- a scale or thickness no write ever produces: forces the first write

local localPlayer = Players.LocalPlayer
local ownShipId = SHIP_ID_PREFIX .. localPlayer.UserId
local liftOffset = Vector3.new(0, Balance.Guide.MarkerLiftStuds, 0)
local waterMarkerY = Balance.World.SeaLevelY + Balance.Guide.WaterMarkerLiftStuds
local gateMarkerY = Balance.World.SeaLevelY + Balance.Guide.GateMarkerLiftStuds

local _deps: Deps? = nil
local _ui: Elements? = nil
local _buttons: { [string]: GuiObject } = {}
local _returnButton: GuiObject? = nil
local _warned: { [string]: boolean } = {}

-- Tag caches, kept by signals only.
local _gangplanks: { [number]: BasePart } = {}
local _gateTriggers: { [number]: BasePart } = {}
local _buoys: { [Instance]: boolean } = {}
local _bollards: { [BasePart]: boolean } = {}

-- Own ship and character.
local _ship: Model? = nil
local _hullRoot: BasePart? = nil
local _shipConnection: RBXScriptConnection? = nil
local _shipLocals: { [string]: Vector3 } = {}
local _shipLocalsComplete = false
local _shipPivot: BasePart? = nil
local _shipPivotBerth: number? = nil
local _root: BasePart? = nil

-- Sticky snapshot state.
local _lastStep: number? = nil
local _sawWater = false
local _inWaterSince: number? = nil -- InWater true since, during the Overboard flow
local _slowSince: number? = nil
local _pinSlowSince: number? = nil
local _pinned = false
local _pinDirection: string? = nil -- decided once when a pin starts, like the chunk's recoverNotch
local _hint: string? = nil
local _hintSince = 0
local _jumpSide: string? = nil
local _walkTarget = TARGET_CAPSTAN
local _nearLadder = TARGET_LADDER_PORT
local _atHelm = false
-- Flat distance from HullRoot to the next GateTrigger, while gateTarget is a CourseGates Name and
-- its trigger is streamed in; nil for the lane exit, the bearing fallback or no ship (cycle 6).
local _gateDistance: number? = nil

local _snapshot: GuideRules.Snapshot = {
	step = nil,
	complete = false,
	hasShip = false,
	hasCharacter = false,
	aboard = false,
	atHelm = false,
	inWater = false,
	sawWater = false,
	actionPrompt = nil,
	returnShown = false,
	moored = false,
	onGangplank = false,
	anchorDown = false,
	raising = false,
	sailNotch = 0,
	rudderNotch = 0,
	pinned = false,
	pinTurn = nil,
	stalled = false,
	courseDone = false,
	gateTarget = TARGET_LANE_EXIT,
	nearLadder = TARGET_LADDER_PORT,
	jumpSide = TARGET_JUMP_STARBOARD,
	walkTarget = TARGET_CAPSTAN,
	hint = nil,
	fight = false,
	fightStep = nil,
	fightComplete = false,
	atCannon = false,
	inSparring = false,
	sinking = false,
	loaded = false,
	wrongCannon = false,
	actionOnTarget = false,
	aimHint = nil,
	cannonTarget = FIGHT.PortTarget,
	treasure = false,
	treasureStep = nil,
	treasureComplete = false,
	carrying = false,
	mooredAt = "",
	landingInRange = "",
	cargoCount = 0,
	bankable = false,
}

-- Cue and drawing state. Positions are cached so a property is written only when it changes.
local _cueKey = ""
local _cueKind = KIND_OFF
local _active = false
local _mode = ""
local _worldKind = WORLD_NONE
local _worldLocal = Vector3.zero
local _worldPart: BasePart? = nil
local _aimFixed: Vector3? = nil
local _aimBearingDeg = 0
local _edgeSide = 1
local _pointerBaseY = 0
local _pointerBobSign = 1
local _pointerCommand: string? = nil -- the shown Button cue's command Id (the KeyCap's key)
local _pointerY = UNSET
local _haloThickness = UNSET
local _markerX, _markerY = UNSET, UNSET
local _edgeX, _edgeY = UNSET, UNSET
local _glyphRotation = 0
local _lastAttributeWrite = -math.huge
-- GuideLayer's absolute geometry and EdgeArrow's real half height (cycle 6, bug #18). One table on
-- purpose: this module's main chunk sits at Luau's 200-local limit (199 in cycle 5).
type LayerGeometry = {
	x: number,
	y: number,
	width: number,
	height: number,
	edgeMinPx: number, -- MinSize.Y of EdgeArrow's UISizeConstraint, read once in start
	edgeHalfHeight: number?, -- in GuideLayer scale; nil while the layer has no height
}
local _layer: LayerGeometry =
	{ x = 0, y = 0, width = 0, height = 0, edgeMinPx = 0, edgeHalfHeight = nil }
-- The ground trail's renderer (ShipHud.GuideTrail, cycle 7), as start loads it.
type TrailView = {
	start: (layer: Frame) -> boolean,
	update: (
		cue: GuideRules.Cue,
		snapshot: GuideRules.Snapshot,
		ship: Model?,
		hullRoot: BasePart?,
		root: BasePart?,
		worldKind: string,
		worldLocal: Vector3,
		worldPart: BasePart?,
		shipLocals: { [string]: Vector3 }
	) -> (),
	render: (now: number, camera: Camera, reducedMotion: boolean, layer: LayerGeometry) -> boolean,
	destroy: () -> (),
}
-- view is nil while the trail is disabled, missing, or dropped after its first error; onScreen is
-- this frame's answer from view.render. One table on purpose (bug #19).
local _trail: { view: TrailView?, onScreen: boolean } = { view = nil, onScreen = false }
local _reducedMotion = false
local _heartbeat: RBXScriptConnection? = nil
local _accumulator = 0
local _renderBound = false
local _rebuilding = false

-- Typed up front: the tick and the listeners defined below call GuideView.refresh.
local GuideView = {} :: GuideViewModule

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("GuideView: " .. message)
	end
end

local function numberAttribute(instance: Instance?, name: string): number
	if instance == nil then
		return 0
	end
	local value = instance:GetAttribute(name)
	if typeof(value) == "number" and value == value then
		return value
	end
	return 0
end

local function flatDistance(a: Vector3, b: Vector3): number
	local dx, dz = a.X - b.X, a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

-- A TutorialSteps row's Guide flow, or [M2] with fight set a FightSteps row's.
local function flowOf(step: number?, fight: boolean?): string?
	if step == nil or step ~= math.floor(step) then
		return nil
	end
	local row = if fight then Content.FightSteps[step] else Content.TutorialSteps[step]
	return if row then row.Guide else nil
end

local function setLayerAttribute(name: string, value: unknown)
	local ui = _ui
	if ui and ui.layer:GetAttribute(name) ~= value then
		ui.layer:SetAttribute(name, value)
	end
end

local function setMode(mode: string)
	if mode ~= _mode then
		_mode = mode
		setLayerAttribute(ATTR.Mode, mode)
	end
end

-- Tag caches ------------------------------------------------------------------------------------

local function indexAttribute(instance: Instance, name: string): number?
	local value = instance:GetAttribute(name)
	return if typeof(value) == "number" then value else nil
end

local function forgetIndexed(map: { [number]: BasePart }, instance: Instance)
	for index, part in map do
		if part == instance then
			map[index] = nil
		end
	end
end

local function onGangplankAdded(instance: Instance)
	local berthIndex = indexAttribute(instance, "BerthIndex")
	if berthIndex and instance:IsA("BasePart") then
		_gangplanks[berthIndex] = instance
	end
end

local function onGangplankRemoved(instance: Instance)
	forgetIndexed(_gangplanks, instance)
end

local function onGateAdded(instance: Instance)
	local gateIndex = indexAttribute(instance, "GateIndex")
	if gateIndex and instance:IsA("BasePart") then
		_gateTriggers[gateIndex] = instance
	end
end

local function onGateRemoved(instance: Instance)
	forgetIndexed(_gateTriggers, instance)
end

local function onBuoyAdded(instance: Instance)
	if instance:IsA("Model") or instance:IsA("BasePart") then
		_buoys[instance] = true
	end
end

local function onBuoyRemoved(instance: Instance)
	_buoys[instance] = nil
end

local function onBerthAdded(instance: Instance)
	if instance:IsA("BasePart") then
		_bollards[instance] = true
	end
end

local function onBerthRemoved(instance: Instance)
	if instance:IsA("BasePart") then
		_bollards[instance] = nil
	end
end

local function watchTag(tag: string, added: (Instance) -> (), removed: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removed)
	for _, instance in CollectionService:GetTagged(tag) do
		added(instance)
	end
end

-- Own ship, character and berth -----------------------------------------------------------------

local function clearShip()
	local connection = _shipConnection
	if connection then
		connection:Disconnect()
	end
	_shipConnection = nil
	_ship = nil
	_hullRoot = nil
	table.clear(_shipLocals)
	_shipLocalsComplete = false
	_shipPivot = nil
	_shipPivotBerth = nil
	_pinned = false
	_pinSlowSince = nil
	_pinDirection = nil
	_slowSince = nil
end

local function currentHullRoot(): BasePart?
	local ship = _ship
	if ship == nil then
		return nil
	end
	local hullRoot = _hullRoot
	if hullRoot and hullRoot.Parent == ship then
		return hullRoot
	end
	local found = ship:FindFirstChild(HULL_ROOT_NAME)
	local nextRoot = if found and found:IsA("BasePart") then found else nil
	if nextRoot ~= hullRoot then
		table.clear(_shipLocals) -- a new HullRoot: read every local centre again
		_shipLocalsComplete = false
	end
	_hullRoot = nextRoot
	return nextRoot
end

-- HullRoot-local centre of a welded target. Capstan goes through VoxelParts.pivotOf (it may be a
-- Model); HelmPedestal and the ladders are single Parts; BoardPoint is HullRoot's Attachment; [M2]
-- a cannon is read at its CannonSeat (GuideTrailRules.shipEnd puts the stand point beside it).
local function readShipLocal(ship: Model, hullRoot: BasePart, name: string): Vector3?
	if name == TARGET_BOARD_POINT then
		local attachment = hullRoot:FindFirstChild(TARGET_BOARD_POINT)
		return if attachment and attachment:IsA("Attachment") then attachment.Position else nil
	end
	local target = ship:FindFirstChild(name)
	if target == nil then
		return nil
	end
	if string.sub(name, 1, #FIGHT.CannonPrefix) == FIGHT.CannonPrefix then
		local seat = target:FindFirstChild(FIGHT.CannonSeat)
		return if seat and seat:IsA("BasePart")
			then hullRoot.CFrame:PointToObjectSpace(seat.Position)
			else nil
	end
	if name == TARGET_CAPSTAN then
		if target:IsA("BasePart") or target:IsA("Model") then
			return hullRoot.CFrame:PointToObjectSpace(VoxelParts.pivotOf(target).Position)
		end
		return nil
	end
	if target:IsA("BasePart") then
		return hullRoot.CFrame:PointToObjectSpace(target.Position)
	end
	return nil
end

-- Each centre is read once; a target that has not streamed in yet is tried again next tick.
local function ensureShipLocals(ship: Model, hullRoot: BasePart)
	if _shipLocalsComplete then
		return
	end
	local complete = true
	for _, name in SHIP_TARGETS do
		if _shipLocals[name] == nil then
			local localCentre = readShipLocal(ship, hullRoot, name)
			if localCentre then
				_shipLocals[name] = localCentre
			else
				complete = false
			end
		end
	end
	_shipLocalsComplete = complete
end

local function currentRoot(): BasePart?
	local character = localPlayer.Character
	local root = _root
	if root and character and root.Parent == character then
		return root
	end
	local found = if character then character:FindFirstChild(ROOT_PART_NAME) else nil
	local nextRoot = if found and found:IsA("BasePart") then found else nil
	_root = nextRoot
	return nextRoot
end

-- Workspace.Map.HarborCove.Berth<index>.ShipPivot, looked up again when it streams out.
local function shipPivotFor(berthIndex: number?): BasePart?
	if berthIndex == nil then
		_shipPivot = nil
		_shipPivotBerth = nil
		return nil
	end
	local pivot = _shipPivot
	if pivot and pivot.Parent ~= nil and _shipPivotBerth == berthIndex then
		return pivot
	end
	local map = workspace:FindFirstChild(MAP_NAME)
	local cove = if map then map:FindFirstChild(HARBOR_COVE_NAME) else nil
	local berth = if cove then cove:FindFirstChild(BERTH_PREFIX .. berthIndex) else nil
	local found = if berth then berth:FindFirstChild(SHIP_PIVOT_NAME) else nil
	local nextPivot = if found and found:IsA("BasePart") then found else nil
	_shipPivot = nextPivot
	_shipPivotBerth = berthIndex
	return nextPivot
end

local function nearestBollard(hullPosition: Vector3): BasePart?
	local best: BasePart? = nil
	local bestDistance = Balance.Guide.PierAvoidStuds
	for bollard in _bollards do
		local distance = (bollard.Position - hullPosition).Magnitude
		if distance < bestDistance then
			best, bestDistance = bollard, distance
		end
	end
	return best
end

-- The steering chunk's pin rule, decided once when a pin starts (the chunk's recoverNotch): turn
-- away from the nearest buoy close enough, else toward the next gate's side.
local function pinDirectionFor(ship: Model, hullRoot: BasePart): string
	local hullPosition = hullRoot.Position
	local best: Vector3? = nil
	local bestDistance = Balance.Guide.PinBuoyStuds
	for buoy in _buoys do
		if buoy.Parent ~= nil then
			local position = VoxelParts.pivotOf(buoy).Position
			local distance = (position - hullPosition).Magnitude
			if distance < bestDistance then
				best, bestDistance = position, distance
			end
		end
	end
	if best then
		return if hullRoot.CFrame:PointToObjectSpace(best).X < 0
			then COMMAND_RUDDER_RIGHT
			else COMMAND_RUDDER_LEFT
	end
	return if numberAttribute(ship, "NextGateRelDeg") < 0
		then COMMAND_RUDDER_LEFT
		else COMMAND_RUDDER_RIGHT
end

-- The latched pin turn, or nil when the rudder is already hard over that way.
local function pinTurnFor(turn: string, rudderNotch: number): string?
	local maxNotch = Balance.Ship.RudderNotchMax
	if
		(turn == COMMAND_RUDDER_RIGHT and rudderNotch >= maxNotch)
		or (turn == COMMAND_RUDDER_LEFT and rudderNotch <= -maxNotch)
	then
		return nil
	end
	return turn
end

-- Fight chain [M2] -------------------------------------------------------------------------------

-- The fight chain's state and helpers. One table on purpose (bug #19): cannonTarget is the held
-- cannon side (GuideRules.cannonSide), cannonMath is ReplicatedStorage.Shared.CannonMath once the
-- first fight tick loads it (false after a failed load: then no aim hint, and the M1 guide is
-- untouched).
type FightState = {
	cannonTarget: string,
	cannonMath: any,
	sideOf: (name: string) -> string?,
	loadCannonMath: () -> any,
	promptOnTarget: (deps: Deps, ship: Model) -> boolean,
	update: (
		s: GuideRules.Snapshot,
		ship: Model,
		hullRoot: BasePart,
		root: BasePart,
		deps: Deps
	) -> (),
}

local _fight: FightState
_fight = {
	cannonTarget = FIGHT.PortTarget,
	cannonMath = nil,

	-- "Port" or "Starboard" from a cannon's name, or nil.
	sideOf = function(name: string): string?
		if string.find(name, FIGHT.PortSide, 1, true) then
			return FIGHT.PortSide
		elseif string.find(name, FIGHT.StarboardSide, 1, true) then
			return FIGHT.StarboardSide
		end
		return nil
	end,

	-- Required once, in pcall; a miss warns once and stays false.
	loadCannonMath = function(): any
		local loaded = _fight.cannonMath
		if loaded ~= nil then
			return loaded
		end
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local module = if shared then shared:FindFirstChild(FIGHT.CannonMathName) else nil
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module)
		end
		if ok and typeof(result) == "table" then
			_fight.cannonMath = result
		else
			_fight.cannonMath = false
			warnOnce(
				"cannonMath",
				"Shared.CannonMath did not load; no aim hints: " .. tostring(result)
			)
		end
		return _fight.cannonMath
	end,

	-- True only when the ActionButton's prompt is a CannonPrompt on a CannonSeat of a cannon of
	-- your own ship, on cannonTarget's side.
	promptOnTarget = function(deps: Deps, ship: Model): boolean
		local getPrompt = deps.getActionPrompt
		local prompt = if getPrompt then getPrompt() else nil
		if prompt == nil or prompt.Name ~= FIGHT.CannonPrompt then
			return false
		end
		local seat = prompt.Parent
		local cannon = if seat and seat.Name == FIGHT.CannonSeat then seat.Parent else nil
		return cannon ~= nil
			and cannon:IsA("Model")
			and cannon.Parent == ship
			and _fight.sideOf(cannon.Name) == _fight.sideOf(_fight.cannonTarget)
	end,

	-- The fight fields of the snapshot, at the tick: inSparring, sinking, atCannon, the practice
	-- ship (the AiShip-tagged Model nearest your ship), cannonTarget from a flat offset (the same
	-- rule as AiShipService's duel side, so the hull's roll never flips it), actionOnTarget, and
	-- while seated at your own cannon: loaded, wrongCannon and the aim hint.
	update = function(
		s: GuideRules.Snapshot,
		ship: Model,
		hullRoot: BasePart,
		root: BasePart,
		deps: Deps
	)
		local cannonMath = _fight.loadCannonMath()
		local center = Balance.Sparring.Center
		local hullPosition = hullRoot.Position
		s.inSparring = flatDistance(hullPosition, center) <= Balance.Sparring.RadiusStuds
		s.sinking = ship:GetAttribute("Sinking") == true
		s.atCannon = localPlayer:GetAttribute("AtCannon") == true

		local practice: Instance? = nil
		local practiceRoot: BasePart? = nil
		local bestDistance = math.huge
		for _, tagged in CollectionService:GetTagged(FIGHT.AiShipTag) do
			local candidate = if tagged:IsA("Model")
				then tagged:FindFirstChild(HULL_ROOT_NAME)
				else nil
			if candidate and candidate:IsA("BasePart") then
				local distance = flatDistance(candidate.Position, hullPosition)
				if distance < bestDistance then
					practice, practiceRoot, bestDistance = tagged, candidate, distance
				end
			end
		end

		local centerX = ((center - hullPosition) * FIGHT.Flat):Dot(hullRoot.CFrame.RightVector)
		local duelX: number? = nil
		if
			practice
			and practiceRoot
			and practice:GetAttribute("AiState") == FIGHT.DuelState
			and practice:GetAttribute("DuelTargetUserId") == localPlayer.UserId
		then
			duelX = hullRoot.CFrame:PointToObjectSpace(practiceRoot.Position).X
		end
		_fight.cannonTarget = GuideRules.cannonSide(_fight.cannonTarget, centerX, duelX)
		s.cannonTarget = _fight.cannonTarget
		s.actionOnTarget = _fight.promptOnTarget(deps, ship)

		s.loaded, s.wrongCannon, s.aimHint = false, false, nil
		local character = root.Parent
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local seat = if humanoid then humanoid.SeatPart else nil
		local cannon = if seat and seat.Name == FIGHT.CannonSeat then seat.Parent else nil
		if cannon == nil or not cannon:IsA("Model") or cannon.Parent ~= ship then
			return
		end
		s.loaded = cannon:GetAttribute("Loaded") == true
		s.wrongCannon = _fight.sideOf(cannon.Name) ~= _fight.sideOf(_fight.cannonTarget)
		if cannonMath and practiceRoot then
			local cannonConfig = Balance.Cannon
			local yaw, pitch = cannonMath.aimAt(
				VoxelParts.pivotOf(cannon),
				practiceRoot.Position + Vector3.new(0, cannonConfig.AimLiftStuds, 0),
				cannonConfig.BallSpeed,
				cannonConfig.BallGravity
			)
			if pitch ~= nil then
				local yawNow = numberAttribute(cannon, "AimYawDeg")
				local pitchNow = numberAttribute(cannon, "AimPitchDeg")
				s.aimHint = GuideRules.aimCoach(yawNow - yaw, pitch - pitchNow, yawNow, pitchNow)
			end
		end
	end,
}

-- Treasure chain [M4] ----------------------------------------------------------------------------

-- The treasure chain's helpers. One table on purpose (bug #19): TREASURE and _treasure are this
-- chunk's only M4 top-level locals.
type TreasureState = {
	step: () -> number?,
	running: () -> boolean,
	flowOf: () -> string?,
	shipText: (name: string) -> string,
	bollard: () -> BasePart?,
	update: (s: GuideRules.Snapshot, ship: Model) -> (),
}

local _treasure: TreasureState
_treasure = {
	-- TreasureStep, when it is a number.
	step = function(): number?
		local value = localPlayer:GetAttribute(TREASURE.StepAttribute)
		return if typeof(value) == "number" then value else nil
	end,

	-- The chain runs: TreasureStep in 1..#TreasureSteps and TreasureComplete not true.
	running = function(): boolean
		local step = _treasure.step()
		return step ~= nil
			and step >= 1
			and step <= #Content.TreasureSteps
			and localPlayer:GetAttribute(TREASURE.CompleteAttribute) ~= true
	end,

	-- The current TreasureSteps row's Guide flow, or nil.
	flowOf = function(): string?
		local step = _treasure.step()
		if step == nil or step ~= math.floor(step) then
			return nil
		end
		local row = Content.TreasureSteps[step]
		return if row then row.Guide else nil
	end,

	-- Your own ship's string attribute; "" with no ship or no value.
	shipText = function(name: string): string
		local ship = _ship
		local value = if ship then ship:GetAttribute(name) else nil
		return if typeof(value) == "string" then value else ""
	end,

	-- Workspace.Map.TreasureIsle.IsleLanding.Bollard, found at the moment of use: it may not have
	-- streamed in, and then the cue hides.
	bollard = function(): BasePart?
		local map = workspace:FindFirstChild(MAP_NAME)
		local isle = if map then map:FindFirstChild(TREASURE.IsleName) else nil
		local landing = if isle then isle:FindFirstChild(TREASURE.LandingName) else nil
		local found = if landing then landing:FindFirstChild(TREASURE.BollardName) else nil
		return if found and found:IsA("BasePart") then found else nil
	end,

	-- The treasure fields of the snapshot, at the tick. bankable is HudController's WhenBankable
	-- rule: not carrying, moored in the harbor, with cargo on the rack.
	update = function(s: GuideRules.Snapshot, ship: Model)
		s.sinking = ship:GetAttribute("Sinking") == true
		local carrying = localPlayer:GetAttribute(TREASURE.CarryingAttribute) == true
		local mooredAt = _treasure.shipText(TREASURE.MooredAtAttribute)
		local cargoCount = numberAttribute(ship, TREASURE.CargoCountAttribute)
		s.carrying = carrying
		s.mooredAt = mooredAt
		s.landingInRange = _treasure.shipText(TREASURE.LandingInRangeAttribute)
		s.cargoCount = cargoCount
		s.bankable = not carrying and mooredAt == TREASURE.Harbor and cargoCount > 0
	end,
}

-- Snapshot ---------------------------------------------------------------------------------------

-- moored (BoardingService's BoardPrompt rule; [M4] a ship anchored anywhere inside the harbor's
-- BankZone counts too), onGangplank and nearLadder.
local function updatePlaceFields(
	s: GuideRules.Snapshot,
	hullRoot: BasePart,
	root: BasePart,
	berthIndex: number?
)
	local guide = Balance.Guide
	local pivot = shipPivotFor(berthIndex)
	s.moored = (
		pivot ~= nil
		and (hullRoot.Position - pivot.Position).Magnitude <= Balance.Boarding.MooredMaxDistance
	) or _treasure.shipText(TREASURE.MooredAtAttribute) == TREASURE.Harbor
	local plank = if berthIndex then _gangplanks[berthIndex] else nil
	s.onGangplank = plank ~= nil
		and plank.Parent ~= nil
		and flatDistance(root.Position, plank.Position) <= guide.ArriveStuds
	local portLocal = _shipLocals[TARGET_LADDER_PORT]
	local starboardLocal = _shipLocals[TARGET_LADDER_STARBOARD]
	if portLocal and starboardLocal then
		_nearLadder =
			GuideRules.ladderSide(_nearLadder, hullRoot.CFrame:PointToObjectSpace(root.Position).X)
	elseif starboardLocal then
		_nearLadder = TARGET_LADDER_STARBOARD
	elseif portLocal then
		_nearLadder = TARGET_LADDER_PORT
	end
	s.nearLadder = _nearLadder
end

-- stalled, pinned, pinTurn and the held steering hint.
local function updateMotionFields(
	s: GuideRules.Snapshot,
	ship: Model,
	hullRoot: BasePart,
	flow: string,
	now: number
)
	local guide = Balance.Guide
	local speed = numberAttribute(ship, "Speed")
	local sailing = not s.anchorDown and s.sailNotch >= 1

	local standing = s.aboard and not s.atHelm
	if flow == FLOW_WALK and standing and speed < Balance.Tutorial.WalkMinSpeed then
		_slowSince = _slowSince or now
	else
		_slowSince = nil
	end
	local slowSince = _slowSince
	s.stalled = slowSince ~= nil and now - slowSince >= guide.StalledSeconds

	if not sailing or speed >= guide.PinClearSpeed then
		_pinned = false
		_pinSlowSince = nil
		_pinDirection = nil
	elseif speed < guide.PinSpeed then
		local since = _pinSlowSince or now
		_pinSlowSince = since
		if now - since >= guide.PinSeconds then
			_pinned = true
		end
	else
		_pinSlowSince = nil -- between PinSpeed and PinClearSpeed: a pin holds, none starts
	end
	s.pinned = _pinned
	local direction = _pinDirection
	if _pinned and direction == nil then
		direction = pinDirectionFor(ship, hullRoot) -- once per pin, like the chunk's recoverNotch
		_pinDirection = direction
	end
	s.pinTurn = if _pinned and direction then pinTurnFor(direction, s.rudderNotch) else nil

	if s.atHelm then
		-- _gateDistance comes from this tick's updateGateTarget (buildSnapshot runs it first).
		local wanted = GuideRules.rudderCoach(
			numberAttribute(ship, "NextGateRelDeg"),
			s.rudderNotch,
			_gateDistance
		)
		if wanted ~= _hint and (_hint == nil or now - _hintSince >= guide.HintHoldSeconds) then
			_hint = wanted
			_hintSince = now
		end
	else
		_hint = nil
	end
	s.hint = _hint
end

-- gateTarget and its aim point: a copy of CourseService.aimPoint. When the part it needs is not
-- streamed in, the render step aims along NextGateBearingDeg instead. Also _gateDistance: the flat
-- distance to a streamed-in GateTrigger, nil for the lane exit and the bearing fallback. [M2] In
-- the fight chain the target is the lane exit while HullRoot z > Course.LaneExitZ (a ship back at
-- its berth), else "SparringBuoy" at Sparring.Center, with its flat distance.
local function updateGateTarget(
	s: GuideRules.Snapshot,
	ship: Model,
	hullRoot: BasePart,
	berthIndex: number?,
	courseGate: number
)
	local course = Balance.Course
	_aimBearingDeg = numberAttribute(ship, "NextGateBearingDeg")
	local fight = s.fight == true
	if (courseGate == 0 or fight) and hullRoot.Position.Z > course.LaneExitZ then
		s.gateTarget = TARGET_LANE_EXIT
		local pivot = shipPivotFor(berthIndex)
		_aimFixed = if pivot
			then Vector3.new(
				pivot.Position.X,
				Balance.World.SeaLevelY,
				course.LaneExitZ - course.LaneExitLeadStuds
			)
			else nil
		return
	end
	if fight then
		local center = Balance.Sparring.Center
		s.gateTarget = FIGHT.SparringBuoy
		_aimFixed = center
		_gateDistance = flatDistance(hullRoot.Position, center)
		return
	end
	local gates = Content.CourseGates
	local nextIndex = math.clamp(courseGate + 1, 1, math.max(#gates, 1))
	local row = gates[nextIndex]
	s.gateTarget = if row then row.Name else TARGET_LANE_EXIT
	local trigger = _gateTriggers[nextIndex]
	_aimFixed = if trigger and trigger.Parent ~= nil then trigger.Position else nil
	local aim = _aimFixed
	if row and aim then
		_gateDistance = flatDistance(hullRoot.Position, aim)
	end
end

-- jumpSide (Overboard flow) and walkTarget (Walk flow).
local function updateDeckFields(
	s: GuideRules.Snapshot,
	hullRoot: BasePart,
	root: BasePart,
	flow: string
)
	local guide = Balance.Guide
	local rootLocal = hullRoot.CFrame:PointToObjectSpace(root.Position)
	if flow == FLOW_OVERBOARD then
		local side = _jumpSide
		if side == nil then
			side = if rootLocal.X >= 0 then TARGET_JUMP_STARBOARD else TARGET_JUMP_PORT
		elseif rootLocal.X > guide.SideHysteresisStuds then
			side = TARGET_JUMP_STARBOARD
		elseif rootLocal.X < -guide.SideHysteresisStuds then
			side = TARGET_JUMP_PORT
		end
		_jumpSide = side
		local bollard = nearestBollard(hullRoot.Position)
		if bollard then -- a pier alongside: jump on the far side
			side = if hullRoot.CFrame:PointToObjectSpace(bollard.Position).X > 0
				then TARGET_JUMP_PORT
				else TARGET_JUMP_STARBOARD
		end
		s.jumpSide = side
	elseif flow == FLOW_WALK then
		local targetLocal = _shipLocals[_walkTarget]
		if targetLocal and flatDistance(rootLocal, targetLocal) <= guide.ArriveStuds then
			_walkTarget = if _walkTarget == TARGET_CAPSTAN
				then TARGET_BOARD_POINT
				else TARGET_CAPSTAN
		end
		s.walkTarget = _walkTarget
	end
end

local function bindShip(ship: Model?)
	if ship == _ship then
		return
	end
	clearShip()
	if ship == nil then
		return
	end
	_ship = ship
	_shipConnection = ship.AttributeChanged:Connect(function(name: string)
		if SHIP_ATTRIBUTES[name] then
			GuideView.refresh()
		end
	end)
end

local function buildSnapshot(deps: Deps, now: number)
	local s = _snapshot
	_gateDistance = nil -- unknown until updateGateTarget finds the next GateTrigger this tick
	local stepValue = localPlayer:GetAttribute("TutorialStep")
	local step: number? = if typeof(stepValue) == "number" then stepValue else nil
	if step ~= _lastStep then
		_lastStep = step
		_sawWater = false
		_inWaterSince = nil
		_walkTarget = TARGET_CAPSTAN
		_jumpSide = nil
		_slowSince = nil
	end
	s.step = step
	s.complete = localPlayer:GetAttribute("TutorialComplete") == true
	-- [M2] Fight mode: the tutorial is done, Guide.FightEnabled, FightStep in 1..#FightSteps and
	-- FightComplete not true.
	local fightValue = localPlayer:GetAttribute("FightStep")
	local fightStep: number? = if typeof(fightValue) == "number" then fightValue else nil
	s.fightStep = fightStep
	s.fightComplete = localPlayer:GetAttribute("FightComplete") == true
	s.fight = s.complete
		and Balance.Guide.FightEnabled
		and fightStep ~= nil
		and fightStep >= 1
		and fightStep <= #Content.FightSteps
		and not s.fightComplete
	-- [M4] Treasure mode: the fight is complete, Guide.TreasureEnabled, TreasureStep in
	-- 1..#TreasureSteps and TreasureComplete not true.
	s.treasureStep = _treasure.step()
	s.treasureComplete = localPlayer:GetAttribute(TREASURE.CompleteAttribute) == true
	s.treasure = s.complete
		and s.fightComplete == true
		and Balance.Guide.TreasureEnabled
		and _treasure.running()
	local flow = if s.fight
		then flowOf(fightStep, true)
		elseif s.treasure then _treasure.flowOf()
		else flowOf(step)
	if
		not Balance.Guide.Enabled
		or (s.complete and not s.fight and not s.treasure)
		or flow == nil
	then
		return -- resolve answers Off from these fields alone
	end

	bindShip(deps.getOwnShip())
	local ship = _ship
	local hullRoot = currentHullRoot()
	if ship and hullRoot then
		ensureShipLocals(ship, hullRoot)
	end
	local root = currentRoot()
	s.hasShip = ship ~= nil and hullRoot ~= nil
	s.hasCharacter = root ~= nil

	local atHelm = localPlayer:GetAttribute("AtHelm") == true
	_atHelm = atHelm
	s.atHelm = atHelm
	s.aboard = localPlayer:GetAttribute("AboardShipId") == ownShipId
	s.inWater = localPlayer:GetAttribute("InWater") == true
	if s.inWater and flow == FLOW_OVERBOARD then
		-- Latch only once InWater has held OverboardLatchSeconds: TutorialService samples it at
		-- 4 Hz, so a shorter dip may never count on the server and must not leave the cue on Wait.
		local inWaterSince = _inWaterSince or now
		_inWaterSince = inWaterSince
		if now - inWaterSince >= Balance.Guide.OverboardLatchSeconds then
			_sawWater = true
		end
	else
		_inWaterSince = nil
	end
	s.sawWater = _sawWater
	s.actionPrompt = deps.getActionPromptName()
	local returnButton = _returnButton
	s.returnShown = returnButton ~= nil and returnButton.Visible

	local anchorDown = ship ~= nil and ship:GetAttribute("AnchorDown") == true
	s.anchorDown = anchorDown
	s.raising = anchorDown and now < deps.getRaisingUntil()
	s.sailNotch = numberAttribute(ship, "SailNotch")
	s.rudderNotch = numberAttribute(ship, "RudderNotch")
	local courseGate = numberAttribute(localPlayer, "CourseGate")
	s.courseDone = localPlayer:GetAttribute("CourseComplete") == true
		or courseGate >= #Content.CourseGates

	if ship == nil or hullRoot == nil or root == nil then
		_hint = nil
		s.hint = nil
		return -- resolve waits for the ship and the character
	end
	local berthIndex = indexAttribute(ship, "BerthIndex")
	updatePlaceFields(s, hullRoot, root, berthIndex)
	-- The gate target first: the coach in updateMotionFields reads this tick's _gateDistance.
	updateGateTarget(s, ship, hullRoot, berthIndex, courseGate)
	updateMotionFields(s, ship, hullRoot, flow, now)
	updateDeckFields(s, hullRoot, root, flow)
	if s.fight then
		_fight.update(s, ship, hullRoot, root, deps)
	elseif s.treasure then
		_treasure.update(s, ship)
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), rule 6
		-- cues the rescue.
		s.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint)
			<= Balance.Guide.IsleNearStuds
	end
end

-- Drawing ----------------------------------------------------------------------------------------

local function hideWorldMarkers(ui: Elements)
	if ui.targetMarker.Visible then
		ui.targetMarker.Visible = false
	end
	if ui.edgeArrow.Visible then
		ui.edgeArrow.Visible = false
	end
end

local function clearWorldAttributes(ui: Elements)
	ui.layer:SetAttribute(ATTR.WorldPoint, nil)
	ui.layer:SetAttribute(ATTR.ShipLocal, nil)
end

-- The pointer and halo go back under GuideLayer, hidden.
local function parkPointer(ui: Elements)
	_pointerCommand = nil
	ui.pointer.Visible = false
	ui.halo.Visible = false
	ui.keyCap.Visible = false
	ui.pointer.Parent = ui.layer
	ui.halo.Parent = ui.layer
	setLayerAttribute(ATTR.Key, "")
end

local function prefersKeyboard(): boolean
	-- PreferredInput is read through any: older type definitions may not list it yet.
	local ok, value = pcall(function(): unknown
		return (UserInputService :: any).PreferredInput
	end)
	if ok and typeof(value) == "EnumItem" then
		return value.Name == KEYBOARD_AND_MOUSE
	end
	local lastInput = UserInputService:GetLastInputType()
	return lastInput == Enum.UserInputType.Keyboard
		or lastInput == Enum.UserInputType.MouseMovement
		or lastInput == Enum.UserInputType.MouseButton1
		or lastInput == Enum.UserInputType.MouseButton2
		or lastInput == Enum.UserInputType.MouseWheel
end

-- KeyCap: the shown Button cue's key, only while keyboard and mouse is the preferred input. It is
-- applied when the pointer is placed and again when the preferred input changes under the same cue.
-- The key comes from HelmCommands, or [M2] from CannonCommands (the two share no Id).
local function applyKeyCap(ui: Elements)
	local keyText = ""
	local command = _pointerCommand
	if command ~= nil and Balance.Guide.ShowKeyCaps and prefersKeyboard() then
		local commandIndex = Content.HelmCommandIndex[command]
		local cannonIndex = Content.CannonCommandIndex[command]
		if commandIndex then
			keyText = Content.HelmCommands[commandIndex].Key
		elseif cannonIndex then
			keyText = Content.CannonCommands[cannonIndex].Key
		end
	end
	if ui.keyCap.Text ~= keyText then
		ui.keyCap.Text = keyText
	end
	local visible = keyText ~= ""
	if ui.keyCap.Visible ~= visible then
		ui.keyCap.Visible = visible
	end
	setLayerAttribute(ATTR.Key, keyText)
end

local function onPreferredInputChanged()
	local ui = _ui
	if ui ~= nil and _pointerCommand ~= nil then
		applyKeyCap(ui)
	end
end

-- "Press this": the pointer and the halo ride inside the button, so they follow its position,
-- PressScale and visibility.
local function placePointer(ui: Elements, buttonName: string)
	local button = _buttons[buttonName]
	local rowIndex = Content.GuideButtonIndex[buttonName]
	local row = if rowIndex then Content.GuideButtons[rowIndex] else nil
	if button == nil or row == nil then
		warnOnce("button:" .. buttonName, "no ShipHud button or GuideButtons row " .. buttonName)
		parkPointer(ui)
		return
	end
	local guide = Balance.Guide
	local pointer = ui.pointer
	pointer.Text = Content.GuideGlyphs[row.Side] or ""
	pointer.Size = UDim2.fromScale(guide.PointerScale, guide.PointerScale)
	if row.Side == SIDE_BOTTOM then
		pointer.AnchorPoint = Vector2.new(HALF, 0)
		_pointerBaseY = 1 + guide.PointerGapScale
		_pointerBobSign = -1
	elseif row.Side == SIDE_ABOVE_ROW then
		-- The tip sits on the parent row's top edge, over this button.
		local sizeY = button.Size.Y.Scale
		local rowTop = if sizeY > 0 then -button.Position.Y.Scale / sizeY else 0
		pointer.AnchorPoint = Vector2.new(HALF, 1)
		_pointerBaseY = rowTop - guide.PointerGapScale
		_pointerBobSign = 1
	else
		pointer.AnchorPoint = Vector2.new(HALF, 1)
		_pointerBaseY = -guide.PointerGapScale
		_pointerBobSign = 1
	end
	_pointerY = _pointerBaseY
	pointer.Position = UDim2.fromScale(HALF, _pointerY)
	pointer.Parent = button
	ui.halo.Parent = button
	_haloThickness = UNSET

	_pointerCommand = row.Command or row.CannonCommand
	applyKeyCap(ui)
	pointer.Visible = true
	ui.halo.Visible = true
end

local function showCue(ui: Elements, cue: GuideRules.Cue)
	hideWorldMarkers(ui)
	if cue.kind ~= KIND_WORLD then
		clearWorldAttributes(ui)
	end
	if cue.kind == KIND_BUTTON then
		placePointer(ui, cue.button or "")
		setMode(MODE.Button)
		return
	end
	parkPointer(ui)
	if cue.kind == KIND_WORLD then
		setMode(MODE.Hidden) -- the render step picks OnTarget, Trail, Edge or Hidden
		_lastAttributeWrite = -math.huge -- write the debug points on the first frame
	elseif cue.kind == KIND_WAIT then
		setMode(MODE.Wait)
	else
		setMode(MODE.Off)
	end
end

-- Refreshes what a World cue's point is made of (streaming and aim changes keep the same key).
local function updateWorldTarget(cue: GuideRules.Cue)
	_worldKind = WORLD_NONE
	_worldPart = nil
	if cue.kind ~= KIND_WORLD then
		return
	end
	local guide = Balance.Guide
	local target = cue.target or ""
	if target == TARGET_GANGPLANK then
		local ship = _ship
		local berthIndex = if ship then indexAttribute(ship, "BerthIndex") else nil
		local plank = if berthIndex then _gangplanks[berthIndex] else nil
		if plank and plank.Parent ~= nil then
			_worldKind = WORLD_GANGPLANK
			_worldPart = plank
			return
		end
		target = TARGET_BOARD_POINT -- the plank has not streamed in: aim at the deck beside it
	end
	if target == TARGET_JUMP_PORT or target == TARGET_JUMP_STARBOARD then
		local port = target == TARGET_JUMP_PORT
		local ladderLocal =
			_shipLocals[if port then TARGET_LADDER_PORT else TARGET_LADDER_STARBOARD]
		if ladderLocal then
			local outward = if port then -guide.JumpOutStuds else guide.JumpOutStuds
			_worldLocal =
				Vector3.new(ladderLocal.X + outward, 0, ladderLocal.Z + guide.JumpAftStuds)
			_worldKind = WORLD_JUMP
		end
		return
	end
	if target == TREASURE.LandingTarget then
		-- [M4] The isle landing's bollard, found at the moment of use; hidden while not streamed.
		local bollard = _treasure.bollard()
		if bollard then
			_worldKind = TREASURE.WorldLanding
			_worldPart = bollard
		end
		return
	end
	local shipLocal = _shipLocals[target]
	if shipLocal then
		_worldLocal = shipLocal + liftOffset
		_worldKind = WORLD_SHIP
		return
	end
	if target == _snapshot.gateTarget then
		_worldKind = WORLD_GATE -- LaneExit or a CourseGates Name
	end
end

-- The World cue's point this frame, from cached parts only.
local function worldPoint(): Vector3?
	local kind = _worldKind
	if kind == WORLD_SHIP then
		local hullRoot = _hullRoot
		return if hullRoot then hullRoot.CFrame * _worldLocal else nil
	elseif kind == WORLD_JUMP then
		local hullRoot = _hullRoot
		if hullRoot == nil then
			return nil
		end
		local point = hullRoot.CFrame * _worldLocal
		return Vector3.new(point.X, waterMarkerY, point.Z)
	elseif kind == WORLD_GANGPLANK then
		local plank = _worldPart
		return if plank then plank.Position + liftOffset else nil
	elseif kind == TREASURE.WorldLanding then
		local bollard = _worldPart
		return if bollard and bollard.Parent then bollard.Position + liftOffset else nil
	elseif kind == WORLD_GATE then
		local aim = _aimFixed
		if aim == nil then
			local hullRoot = _hullRoot
			if hullRoot == nil then
				return nil
			end
			aim = hullRoot.Position
				+ ShipMath.forward(math.rad(_aimBearingDeg))
					* Balance.Guide.GateFallbackLeadStuds
		end
		return Vector3.new(aim.X, gateMarkerY, aim.Z)
	end
	return nil
end

local function placeMarker(ui: Elements, x: number, y: number)
	if x ~= _markerX or y ~= _markerY then
		_markerX, _markerY = x, y
		ui.targetMarker.Position = UDim2.fromScale(x, y)
	end
	if ui.edgeArrow.Visible then
		ui.edgeArrow.Visible = false
	end
	if not ui.targetMarker.Visible then
		ui.targetMarker.Visible = true
	end
end

local function placeEdge(ui: Elements, x: number, y: number, rotation: number)
	if x ~= _edgeX or y ~= _edgeY then
		_edgeX, _edgeY = x, y
		ui.edgeArrow.Position = UDim2.fromScale(x, y)
	end
	if rotation ~= _glyphRotation then
		_glyphRotation = rotation
		ui.edgeGlyph.Rotation = rotation
	end
	if ui.targetMarker.Visible then
		ui.targetMarker.Visible = false
	end
	if not ui.edgeArrow.Visible then
		ui.edgeArrow.Visible = true
	end
end

-- Places the marker or the edge arrow for a visible point; returns the mode.
local function placeWorldCue(
	ui: Elements,
	point: Vector3,
	root: BasePart,
	camera: Camera,
	bob: number
): string
	local guide = Balance.Guide
	if flatDistance(root.Position, point) < guide.MarkerHideStuds then
		return MODE.Hidden -- you are there
	end
	local hullRoot = _hullRoot
	if
		_worldKind == WORLD_GATE
		and hullRoot
		and flatDistance(hullRoot.Position, point) < guide.GateHideStuds
	then
		return MODE.Hidden
	end
	local cameraPoint = camera.CFrame:PointToObjectSpace(point)
	local behind = cameraPoint.Z > -guide.NearClipStuds
	local qx, qy = HALF, HALF
	if not behind then
		-- WorldToScreenPoint and AbsolutePosition share the GUI-inset space, so the inset cancels.
		local screenPoint = camera:WorldToScreenPoint(point)
		qx = (screenPoint.X - _layer.x) / _layer.width
		qy = (screenPoint.Y - _layer.y) / _layer.height
		if GuideRules.isOnScreen(qx, qy, _mode == MODE.OnTarget) then
			placeMarker(ui, qx, qy - guide.BobScale * bob)
			return MODE.OnTarget
		end
	end
	if _atHelm then
		return MODE.Hidden -- at the helm the compass GateArrow is the off-screen cue
	end
	if not behind and _trail.onScreen then
		-- Ahead but off screen, with enough chevrons on screen: they already show the way (cycle
		-- 7). A target behind the camera keeps the edge dock while the trail draws at the feet.
		return MODE.Trail
	end
	if behind then
		if cameraPoint.X > guide.SideHysteresisStuds then
			_edgeSide = 1
		elseif cameraPoint.X < -guide.SideHysteresisStuds then
			_edgeSide = -1
		end
	end
	-- The arrow's real half height keeps the whole arrow in the keep-out band (bug #18).
	local x, y, rotation = GuideRules.edgePlacement(
		qx,
		qy,
		behind,
		_edgeSide,
		_layer.width / _layer.height,
		_layer.edgeHalfHeight
	)
	local nudge = guide.EdgeNudgeScale * bob
	local radians = math.rad(rotation)
	local nudgedX = x + math.sin(radians) * nudge
	local nudgedY = y - math.cos(radians) * nudge
	local notchX, notchY = guide.EdgeNotchMaxX, guide.EdgeNotchMaxY
	if nudgedX < notchX and nudgedY < notchY then
		-- Never nudge into the chat notch: slide onto its nearer boundary instead.
		if notchX - nudgedX < notchY - nudgedY then
			nudgedX = notchX
		else
			nudgedY = notchY
		end
	end
	placeEdge(ui, nudgedX, nudgedY, rotation)
	return MODE.Edge
end

local function writeWorldAttributes(ui: Elements, now: number, point: Vector3?)
	if now - _lastAttributeWrite < 1 / Balance.Guide.AttributeHz then
		return
	end
	_lastAttributeWrite = now
	ui.layer:SetAttribute(ATTR.WorldPoint, point)
	local hullRoot = _hullRoot
	local shipLocal = if point
			and hullRoot
			and (_worldKind == WORLD_SHIP or _worldKind == WORLD_JUMP)
		then hullRoot.CFrame:PointToObjectSpace(point)
		else nil
	ui.layer:SetAttribute(ATTR.ShipLocal, shipLocal)
end

local function renderWorld(ui: Elements, bob: number)
	local point = worldPoint()
	local root = _root
	local camera = workspace.CurrentCamera
	local mode = MODE.Hidden
	if point and root and camera and _layer.width > 0 and _layer.height > 0 then
		mode = placeWorldCue(ui, point, root, camera, bob)
	end
	if mode == MODE.Hidden or mode == MODE.Trail then
		hideWorldMarkers(ui)
	end
	setMode(mode)
end

local function renderButton(ui: Elements, now: number, bob: number)
	local guide = Balance.Guide
	local y = _pointerBaseY + _pointerBobSign * guide.PointerBobScale * guide.PointerScale * bob
	if y ~= _pointerY then
		_pointerY = y
		ui.pointer.Position = UDim2.fromScale(HALF, y)
	end
	local thickness = if _reducedMotion
		then guide.HaloStrokeMaxPx
		else guide.HaloStrokeMinPx
			+ (guide.HaloStrokeMaxPx - guide.HaloStrokeMinPx)
				* GuideRules.bounce(now, guide.HaloPulseSeconds)
	if thickness ~= _haloThickness then
		_haloThickness = thickness
		ui.haloStroke.Thickness = thickness
	end
end

local function render()
	local ui = _ui
	if ui == nil then
		return
	end
	local now = os.clock()
	local bob = if _reducedMotion then 0 else GuideRules.bounce(now, Balance.Guide.BobPeriodSeconds)
	if _cueKind == KIND_WORLD then
		-- The ground trail first (cycle 7), so the marker knows whether its chevrons are on screen.
		-- Its own pcall: the first error drops the trail for the session, never the guide.
		local trailView, camera = _trail.view, workspace.CurrentCamera
		_trail.onScreen = false
		if trailView and camera then
			local ok, result = pcall(trailView.render, now, camera, _reducedMotion, _layer)
			if ok then
				_trail.onScreen = result == true
			else
				_trail.view = nil
				warnOnce("trail", "ground trail dropped for this session: " .. tostring(result))
				pcall(trailView.destroy)
			end
		end
		renderWorld(ui, bob)
	elseif _cueKind == KIND_BUTTON then
		renderButton(ui, now, bob)
	end
end

local function onRenderStep()
	local ok, err = pcall(render)
	if not ok then
		warnOnce("render", "render step failed: " .. tostring(err))
	end
end

local function setRenderBound(bound: boolean)
	if bound == _renderBound then
		return
	end
	_renderBound = bound
	if bound then
		RunService:BindToRenderStep(RENDER_STEP_NAME, RENDER_PRIORITY, onRenderStep)
	else
		RunService:UnbindFromRenderStep(RENDER_STEP_NAME)
	end
end

-- Cue and tick -----------------------------------------------------------------------------------

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Guide.RefreshHz then
		return
	end
	_accumulator = 0
	GuideView.refresh()
end

local function setTicking(ticking: boolean)
	local connection = _heartbeat
	if ticking and connection == nil then
		_accumulator = 0
		_heartbeat = RunService.Heartbeat:Connect(onHeartbeat)
	elseif not ticking and connection ~= nil then
		connection:Disconnect()
		_heartbeat = nil
	end
end

local function applyCue(ui: Elements, deps: Deps, cue: GuideRules.Cue, step: number?, now: number)
	local off = cue.kind == KIND_OFF
	local fight = _snapshot.fight == true
	local treasure = _snapshot.treasure == true -- [M4]
	setLayerAttribute(ATTR.Step, if off then 0 else step or 0)
	setLayerAttribute(
		ATTR.Flow,
		if off then "" elseif treasure then _treasure.flowOf() or "" else flowOf(step, fight) or ""
	)
	setLayerAttribute(
		ATTR.Chain,
		if off
			then nil
			elseif fight then FIGHT.ChainFight
			elseif treasure then TREASURE.ChainTreasure
			else FIGHT.ChainTutorial
	)
	local gateDistance = _gateDistance -- whole studs; removed while unknown
	setLayerAttribute(ATTR.GateDistance, if gateDistance then math.round(gateDistance) else nil)
	local key = GuideRules.key(cue)
	if key ~= _cueKey then
		_cueKey = key
		_cueKind = cue.kind
		setLayerAttribute(ATTR.Cue, key)
		showCue(ui, cue)
		local active = cue.kind == KIND_WORLD or cue.kind == KIND_BUTTON
		setRenderBound(active)
		setTicking(not off) -- Off: the tick idles; the attribute listeners re-arm it
		if active ~= _active then
			_active = active
			deps.onActiveChanged(active) -- HudController hides the ship finder while a cue shows
		end
	end
	updateWorldTarget(cue)
	-- The ground trail sees every cue (cycle 7): it draws only for a standing or swimming World
	-- cue, hides on any other in this same call, and is destroyed on Off. Its own pcall: the first
	-- error drops it for the session, never the guide.
	local trailView = _trail.view
	if trailView then
		local ok, err = pcall(
			trailView.update,
			cue,
			_snapshot,
			_ship,
			_hullRoot,
			_root,
			_worldKind,
			_worldLocal,
			_worldPart,
			_shipLocals
		)
		if not ok then
			_trail.view = nil
			_trail.onScreen = false
			warnOnce("trail", "ground trail dropped for this session: " .. tostring(err))
			pcall(trailView.destroy)
		end
	end
	if cue.kind == KIND_WORLD then
		-- The debug points ride the tick, not the render step, so they read the same whether or
		-- not the client is drawing frames.
		writeWorldAttributes(ui, now, worldPoint())
	end
end

local function rebuild(ui: Elements, deps: Deps)
	local now = os.clock()
	buildSnapshot(deps, now)
	local cue = GuideRules.resolve(_snapshot)
	-- GuideStep is FightStep in the fight chain [M2], TreasureStep in the treasure chain [M4].
	local guideStep = if _snapshot.fight
		then _snapshot.fightStep
		elseif _snapshot.treasure then _snapshot.treasureStep
		else _snapshot.step
	applyCue(ui, deps, cue, guideStep, now)
end

-- Rebuilds the snapshot and the cue now. Safe before start (no-op) and never throws into the HUD.
function GuideView.refresh()
	local ui, deps = _ui, _deps
	if ui == nil or deps == nil or _rebuilding then
		return
	end
	_rebuilding = true
	local ok, err = pcall(rebuild, ui, deps)
	_rebuilding = false
	if not ok then
		warnOnce("rebuild", "guide refresh failed: " .. tostring(err))
	end
end

-- Start -----------------------------------------------------------------------------------------

local function childOfClass(parent: Instance, name: string, className: string): Instance?
	local child = parent:FindFirstChild(name)
	if child and child:IsA(className) then
		return child
	end
	return nil
end

local function findElements(hud: ScreenGui): Elements?
	local layer = childOfClass(hud, "GuideLayer", "Frame")
	if layer == nil then
		return nil
	end
	local targetMarker = childOfClass(layer, "TargetMarker", "TextLabel")
	local edgeArrow = childOfClass(layer, "EdgeArrow", "Frame")
	local edgeGlyph = if edgeArrow then childOfClass(edgeArrow, "EdgeGlyph", "TextLabel") else nil
	local pointer = childOfClass(layer, "GuidePointer", "TextLabel")
	local keyCap = if pointer then childOfClass(pointer, "KeyCap", "TextLabel") else nil
	local halo = childOfClass(layer, "GuideHalo", "Frame")
	local haloStroke = if halo then childOfClass(halo, "HaloStroke", "UIStroke") else nil
	if
		targetMarker == nil
		or edgeArrow == nil
		or edgeGlyph == nil
		or pointer == nil
		or keyCap == nil
		or halo == nil
		or haloStroke == nil
	then
		return nil
	end
	return {
		layer = layer :: Frame,
		targetMarker = targetMarker :: TextLabel,
		edgeArrow = edgeArrow :: Frame,
		edgeGlyph = edgeGlyph :: TextLabel,
		pointer = pointer :: TextLabel,
		keyCap = keyCap :: TextLabel,
		halo = halo :: Frame,
		haloStroke = haloStroke :: UIStroke,
	}
end

local function readReducedMotion(): boolean
	local ok, value = pcall(function(): unknown
		return GuiService.ReducedMotionEnabled
	end)
	return ok and value == true
end

-- Also EdgeArrow's real half height in GuideLayer scale: its Size.Y (Scale of the layer height,
-- RelativeYY, plus its Offset in pixels) or its UISizeConstraint MinSize.Y, whichever is taller,
-- over twice the layer height. Nil while the layer has no height.
local function readLayerGeometry(ui: Elements)
	local position, size = ui.layer.AbsolutePosition, ui.layer.AbsoluteSize
	local layer = _layer
	layer.x, layer.y, layer.width, layer.height = position.X, position.Y, size.X, size.Y
	if layer.height > 0 then
		local arrowSizeY = ui.edgeArrow.Size.Y
		local arrowPx =
			math.max(arrowSizeY.Scale * layer.height + arrowSizeY.Offset, layer.edgeMinPx)
		layer.edgeHalfHeight = arrowPx / (2 * layer.height)
	else
		layer.edgeHalfHeight = nil
	end
end

function GuideView.start(deps: Deps)
	if _deps ~= nil then
		return
	end
	local ui = findElements(deps.hud)
	if ui == nil then
		warnOnce("start", "ShipHud.GuideLayer is missing or incomplete; no tutorial guide")
		return
	end
	_deps = deps
	_ui = ui

	for _, row in Content.GuideButtons do
		local button = deps.hud:FindFirstChild(row.Id, true)
		if button and button:IsA("GuiObject") then
			_buttons[row.Id] = button
		else
			warnOnce("button:" .. row.Id, "ShipHud has no button named " .. row.Id)
		end
	end
	_returnButton = _buttons[RETURN_BUTTON_NAME]

	ui.targetMarker.Text = Content.GuideGlyphs[GLYPH_MARKER] or ui.targetMarker.Text
	ui.edgeGlyph.Text = Content.GuideGlyphs[GLYPH_EDGE] or ui.edgeGlyph.Text
	hideWorldMarkers(ui)
	parkPointer(ui)
	clearWorldAttributes(ui)

	_reducedMotion = readReducedMotion()
	pcall(function()
		GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
			_reducedMotion = readReducedMotion()
		end)
	end)
	-- The KeyCap follows the preferred input. An engine without PreferredInput throws on its
	-- changed signal; the last input type (prefersKeyboard's fallback) drives it instead.
	local preferredWatched = pcall(function()
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(onPreferredInputChanged)
	end)
	if not preferredWatched then
		UserInputService.LastInputTypeChanged:Connect(onPreferredInputChanged)
	end
	local edgeSizeConstraint = ui.edgeArrow:FindFirstChildOfClass("UISizeConstraint")
	_layer.edgeMinPx = if edgeSizeConstraint and edgeSizeConstraint:IsA("UISizeConstraint")
		then edgeSizeConstraint.MinSize.Y
		else 0
	readLayerGeometry(ui)
	ui.layer:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		readLayerGeometry(ui)
	end)
	ui.layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		readLayerGeometry(ui)
	end)

	-- The ground trail (cycle 7) is optional. Disabled, missing, throwing or refusing to start, the
	-- guide runs exactly as in cycle 6. Guide.Trail is read guarded: a missing sub-table must not
	-- stop the guide itself (GuideRules.validate names it).
	local trailConfig: { [string]: any }? = (Balance.Guide :: any).Trail
	if trailConfig ~= nil and type(trailConfig) == "table" and trailConfig.Enabled == true then
		local trailModule = deps.hud:FindFirstChild("GuideTrail")
		local problem = "ShipHud has no GuideTrail ModuleScript"
		if trailModule and trailModule:IsA("ModuleScript") then
			local loaded, view = pcall(require, trailModule)
			if not loaded or typeof(view) ~= "table" then
				problem = "GuideTrail failed to load: " .. tostring(view)
			else
				local ok, started = pcall(view.start, ui.layer)
				if ok and started == true then
					_trail.view = view
				else
					problem = "GuideTrail did not start: " .. tostring(started)
				end
			end
		end
		if _trail.view == nil then
			warnOnce("trail", problem .. "; the guide runs without the ground trail")
		end
	end

	watchTag(GANGPLANK_TAG, onGangplankAdded, onGangplankRemoved)
	watchTag(COURSE_GATE_TAG, onGateAdded, onGateRemoved)
	watchTag(BUOY_TAG, onBuoyAdded, onBuoyRemoved)
	watchTag(BERTH_TAG, onBerthAdded, onBerthRemoved)

	localPlayer.AttributeChanged:Connect(function(name: string)
		if PLAYER_ATTRIBUTES[name] then
			GuideView.refresh()
		end
	end)
	localPlayer.CharacterAdded:Connect(function()
		_root = nil -- respawn: rebind the root
		GuideView.refresh()
	end)

	GuideView.refresh()
end

return table.freeze(GuideView)
