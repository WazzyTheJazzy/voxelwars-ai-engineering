--!strict
-- TutorialService: the 8 steps of Content.TutorialSteps, each checked on the server, then [M2] the
-- 5-step fight chain of Content.FightSteps. One step can complete per tick; a player without a
-- loaded character is skipped for that tick, and with no ship (held during a respawn) every ship
-- check fails that tick.
-- Writes the player attributes TutorialStep (1..9) and TutorialComplete, and [M2] FightStep (0 until
-- the tutorial is done, then 1..6) and FightComplete. PracticeHits and ShipsSunk start at 0 here and
-- are never seeded; HullService counts them.
-- [M3] Main calls start(player, progress) once the profile load has resolved, so no step can pass
-- before the restore. tutorialComplete and fightComplete are saved (PlayerData.update, set true
-- only).
-- [M4] After FightComplete, the 6-step treasure chain of Content.TreasureSteps: TreasureStep (0
-- before the fight is done, then 1..7) and TreasureComplete. Nothing is saved: TreasureComplete is
-- derived from the bank's stats.chestsBanked. The ShipwrightReady toast moves from a live
-- FightComplete to a live TreasureComplete. Every treasure check reads attributes only (Carrying,
-- CargoCount, MooredAt, ChestsBanked), so TutorialService requires nothing new.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BoardingService = require(script.Parent.BoardingService)
local HullService = require(script.Parent.HullService)
local PlayerData = require(script.Parent.PlayerData)
local ShipRegistry = require(script.Parent.ShipRegistry)

local HORIZONTAL = Vector3.new(1, 0, 1)
local LANDING_ISLE = "Isle" -- [M4] BoardingService's MooredAt values
local LANDING_HARBOR = "Harbor"

type TutorialState = {
	walkSum: number,
	lastLocal: Vector3?,
	wasOverboard: boolean,
}

type StepCheck = (
	player: Player,
	state: TutorialState,
	parts: BoardingService.CharacterParts
) -> boolean

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("TutorialService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local TutorialService = {}

local _states: { [Player]: TutorialState } = {}
local _warnedPlayers: { [Player]: boolean } = {}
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

local function numberAttribute(instance: Instance, name: string): number
	local value = instance:GetAttribute(name)
	return if typeof(value) == "number" then value else 0
end

-- [M3] Save a progress flag in memory (never yields; the next autosave tick writes it).
local function saveFlag(player: Player, label: string, mutator: (PlayerData.Profile) -> ())
	local ok, err = pcall(PlayerData.update, player, mutator)
	if not ok then
		warn(
			"TutorialService: saving "
				.. label
				.. " failed for "
				.. player.Name
				.. ": "
				.. tostring(err)
		)
	end
end

local function aboardOwnShip(player: Player): (boolean, Model?)
	local ship = ShipRegistry.getShip(player)
	if ship and BoardingService.isAboard(player, ship) then
		return true, ship
	end
	return false, ship
end

local function anchoredStopped(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	return ship ~= nil
		and ship:GetAttribute("AnchorDown") == true
		and numberAttribute(ship, "Speed") < Balance.Tutorial.AnchoredMaxSpeed
end

-- [M2] Your ship's HullRoot within Sparring.RadiusStuds (flat) of Sparring.Center, and you aboard
-- or at the helm.
local function inSparring(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	local hullRoot = if ship then findPart(ship, "HullRoot") else nil
	if ship == nil or hullRoot == nil then
		return false
	end
	local offset = (hullRoot.Position - Balance.Sparring.Center) * HORIZONTAL
	if offset.Magnitude > Balance.Sparring.RadiusStuds then
		return false
	end
	return player:GetAttribute("AtHelm") == true or BoardingService.isAboard(player, ship)
end

-- [M4] Your own ship's MooredAt (BoardingService is its only writer), or "" with no ship.
local function mooredAt(player: Player): string
	local ship = ShipRegistry.getShip(player)
	local value = if ship then ship:GetAttribute("MooredAt") else nil
	return if type(value) == "string" then value else ""
end

-- [M4] Your own ship's CargoCount (CargoService), or 0 with no ship.
local function cargoCount(player: Player): number
	local ship = ShipRegistry.getShip(player)
	return if ship then numberAttribute(ship, "CargoCount") else 0
end

-- Keyed by TutorialSteps.Check, [M2] FightSteps.Check and [M4] TreasureSteps.Check. New steps are
-- rows that reuse or add a check here.
local _checks: { [string]: StepCheck } = {
	Aboard = function(player: Player): boolean
		return (aboardOwnShip(player))
	end,
	AtHelm = function(player: Player): boolean
		return player:GetAttribute("AtHelm") == true
	end,
	SailSet = function(player: Player): boolean
		local ship = ShipRegistry.getShip(player)
		return ship ~= nil
			and ship:GetAttribute("AnchorDown") == false
			and numberAttribute(ship, "SailNotch") >= 1
	end,
	FirstGate = function(player: Player): boolean
		return numberAttribute(player, "CourseGate") >= 1
	end,
	-- Walk the deck while under way: not at the helm, aboard, Speed >= WalkMinSpeed, and the summed
	-- horizontal change of the ship-local position reaches WalkDistanceStuds; resets off the ship.
	WalkUnderWay = function(
		player: Player,
		state: TutorialState,
		parts: BoardingService.CharacterParts
	): boolean
		local aboard, ship = aboardOwnShip(player)
		local hullRoot = if ship then findPart(ship, "HullRoot") else nil
		if not aboard or ship == nil or hullRoot == nil then
			state.walkSum = 0
			state.lastLocal = nil
			return false
		end
		local localPosition = hullRoot.CFrame:PointToObjectSpace(parts.root.Position)
		local underWay = numberAttribute(ship, "Speed") >= Balance.Tutorial.WalkMinSpeed
		local lastLocal = state.lastLocal
		if lastLocal and underWay and player:GetAttribute("AtHelm") ~= true then
			state.walkSum += Vector2.new(
				localPosition.X - lastLocal.X,
				localPosition.Z - lastLocal.Z
			).Magnitude
		end
		state.lastLocal = localPosition
		return state.walkSum >= Balance.Tutorial.WalkDistanceStuds
	end,
	AnchoredStopped = function(player: Player): boolean
		return anchoredStopped(player)
	end,
	OverboardReturn = function(player: Player, state: TutorialState): boolean
		if player:GetAttribute("InWater") == true then
			state.wasOverboard = true
			return false
		end
		return state.wasOverboard and (aboardOwnShip(player))
	end,
	CourseComplete = function(player: Player): boolean
		return player:GetAttribute("CourseComplete") == true
	end,
	-- [M2] The fight chain.
	InSparring = function(player: Player): boolean
		return inSparring(player)
	end,
	AnchoredInSparring = function(player: Player): boolean
		return anchoredStopped(player) and inSparring(player)
	end,
	AtCannon = function(player: Player): boolean
		return player:GetAttribute("AtCannon") == true
	end,
	FirstHit = function(player: Player): boolean
		return numberAttribute(player, "PracticeHits") >= 1
	end,
	SankPractice = function(player: Player): boolean
		return numberAttribute(player, "ShipsSunk") >= 1
	end,
	-- [M4] The treasure chain.
	NearIsle = function(player: Player): boolean
		local ship = ShipRegistry.getShip(player)
		local hullRoot = if ship then findPart(ship, "HullRoot") else nil
		if ship == nil or hullRoot == nil then
			return false
		end
		local offset = (hullRoot.Position - Balance.Landing.IsleMoorPoint) * HORIZONTAL
		if offset.Magnitude > Balance.Treasure.IsleWatersStuds then
			return false
		end
		return player:GetAttribute("AtHelm") == true or BoardingService.isAboard(player, ship)
	end,
	MooredAtIsle = function(player: Player): boolean
		return mooredAt(player) == LANDING_ISLE
	end,
	HasChest = function(player: Player): boolean
		return player:GetAttribute("Carrying") == true or cargoCount(player) >= 1
	end,
	ChestStowed = function(player: Player): boolean
		return cargoCount(player) >= 1
	end,
	MooredAtHarbor = function(player: Player): boolean
		return mooredAt(player) == LANDING_HARBOR
	end,
	Banked = function(player: Player): boolean
		return numberAttribute(player, "ChestsBanked") >= 1
	end,
}

-- [M2] One fight step per tick. Past the last row FightComplete is set, and in the same tick the
-- crew patches the ship (HullService.onFightComplete, in pcall).
local function tickFight(
	player: Player,
	state: TutorialState,
	parts: BoardingService.CharacterParts
)
	if player:GetAttribute("FightComplete") == true then
		return
	end
	local stepIndex = numberAttribute(player, "FightStep")
	if stepIndex < 1 then
		player:SetAttribute("FightStep", 1) -- a tutorial finished before the chain was armed
		return
	end
	local row = Content.FightSteps[stepIndex]
	local check = if row then _checks[row.Check] else nil
	if not check then
		return
	end
	if check(player, state, parts) then
		local nextStep = stepIndex + 1
		player:SetAttribute("FightStep", nextStep)
		notify(player, "FightStepDone", stepIndex)
		if nextStep > #Content.FightSteps then
			player:SetAttribute("FightComplete", true)
			local ok, err = pcall(HullService.onFightComplete, player)
			if not ok then
				warn("TutorialService: HullService.onFightComplete failed: " .. tostring(err))
			end
			saveFlag(player, "fightComplete", function(profile: PlayerData.Profile)
				profile.fightComplete = true
			end)
			-- [M4] The treasure chain starts in the same tick; ShipwrightReady waits for a live
			-- TreasureComplete.
			player:SetAttribute("TreasureStep", 1)
		end
	end
end

-- [M4] One treasure step per tick, with TreasureStepDone. Past the last row TreasureComplete is set
-- (nothing is saved: it is derived from the bank), then the Shipwright toast after a delay, so it
-- lands after the "+n banked!" toast has been read.
local function tickTreasure(
	player: Player,
	state: TutorialState,
	parts: BoardingService.CharacterParts
)
	if player:GetAttribute("TreasureComplete") == true then
		return
	end
	local stepIndex = numberAttribute(player, "TreasureStep")
	if stepIndex < 1 then
		player:SetAttribute("TreasureStep", 1) -- a fight finished before the chain was armed
		return
	end
	local row = Content.TreasureSteps[stepIndex]
	local check = if row then _checks[row.Check] else nil
	if not check then
		return
	end
	if check(player, state, parts) then
		local nextStep = stepIndex + 1
		player:SetAttribute("TreasureStep", nextStep)
		notify(player, "TreasureStepDone", stepIndex)
		if nextStep > #Content.TreasureSteps then
			player:SetAttribute("TreasureComplete", true)
			task.delay(Balance.Shipwright.ReadyToastDelaySeconds, function()
				if player.Parent == Players then
					notify(player, "ShipwrightReady")
				end
			end)
		end
	end
end

local function tickPlayer(player: Player)
	local state = _states[player]
	if not state then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	if player:GetAttribute("TutorialComplete") == true then
		if player:GetAttribute("FightComplete") == true then
			tickTreasure(player, state, parts) -- [M4]
		else
			tickFight(player, state, parts)
		end
		return
	end
	local stepIndex = numberAttribute(player, "TutorialStep")
	local row = Content.TutorialSteps[stepIndex]
	local check = if row then _checks[row.Check] else nil
	if not check then
		return
	end
	if check(player, state, parts) then
		local nextStep = stepIndex + 1
		if nextStep > #Content.TutorialSteps then
			player:SetAttribute("TutorialComplete", true)
			player:SetAttribute("FightStep", 1) -- [M2] the fight chain starts in the same tick
			saveFlag(player, "tutorialComplete", function(profile: PlayerData.Profile)
				profile.tutorialComplete = true
			end)
		end
		player:SetAttribute("TutorialStep", nextStep)
		notify(player, "StepDone", stepIndex)
	end
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Tutorial.CheckHz then
		return
	end
	_accumulator = 0
	for _, player in Players:GetPlayers() do
		local ok, err = pcall(tickPlayer, player)
		if not ok and not _warnedPlayers[player] then
			_warnedPlayers[player] = true -- one line per player, never a per-tick flood
			warn("TutorialService: step check failed for " .. player.Name .. ": " .. tostring(err))
		end
	end
end

-- Begin the tutorial (Main calls it once the profile load has resolved). [M3] With saved progress
-- the tutorial is restored complete, and the fight chain complete or resumed from step 1 (from the
-- pier, as after a sink respawn). A restore sends no Ui_Notify and never calls
-- HullService.onFightComplete (the ship is fresh). [M4] The treasure chain is restored complete
-- after a bank (treasureComplete), armed at step 1 after the fight, and at step 0 before it.
function TutorialService.start(player: Player, progress: PlayerData.Progress?)
	_states[player] = { walkSum = 0, lastLocal = nil, wasOverboard = false }
	-- [M2] Session counters, never seeded from the profile: SankPractice always needs a real sink.
	player:SetAttribute("PracticeHits", 0)
	player:SetAttribute("ShipsSunk", 0)
	if progress and progress.treasureComplete then
		player:SetAttribute("TreasureStep", #Content.TreasureSteps + 1)
		player:SetAttribute("TreasureComplete", true)
	elseif progress and progress.fightComplete then
		player:SetAttribute("TreasureStep", 1)
		player:SetAttribute("TreasureComplete", false)
	else
		player:SetAttribute("TreasureStep", 0)
		player:SetAttribute("TreasureComplete", false)
	end
	if progress and progress.tutorialComplete then
		player:SetAttribute("TutorialStep", #Content.TutorialSteps + 1)
		player:SetAttribute("TutorialComplete", true)
		if progress.fightComplete then
			player:SetAttribute("FightStep", #Content.FightSteps + 1)
			player:SetAttribute("FightComplete", true)
		else
			player:SetAttribute("FightStep", 1)
			player:SetAttribute("FightComplete", false)
		end
		return
	end
	player:SetAttribute("TutorialStep", 1)
	player:SetAttribute("TutorialComplete", false)
	player:SetAttribute("FightStep", 0)
	player:SetAttribute("FightComplete", false)
end

function TutorialService.clear(player: Player)
	_states[player] = nil
	_warnedPlayers[player] = nil
end

function TutorialService.init()
	if _initialized then
		return
	end
	_initialized = true
	for _, row in Content.TutorialSteps do
		if _checks[row.Check] == nil then
			warn("TutorialService: no check named " .. row.Check .. " for step " .. row.Id)
		end
	end
	for _, row in Content.FightSteps do
		if _checks[row.Check] == nil then
			warn("TutorialService: no check named " .. row.Check .. " for fight step " .. row.Id)
		end
	end
	for _, row in Content.TreasureSteps do
		if _checks[row.Check] == nil then
			warn("TutorialService: no check named " .. row.Check .. " for treasure step " .. row.Id)
		end
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(TutorialService)
