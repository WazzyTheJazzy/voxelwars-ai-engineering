--!strict
-- HudController: wires StarterGui.ShipHud as the UI Brief describes.
-- - TutorialPanel: the current step's icon, hint and counter (TutorialStep, TutorialComplete).
-- - CompassBar: heading, speed and the GateArrow (NextGateRelDeg) while you are aboard your ship.
-- - Toast: Ui_Notify messages; the index is range-checked and {arg}, {gates}, {steps} filled in.
-- - HelmPanel: visible while AtHelm. Its buttons and the W/S/A/D/C/R binds fire Helm_Command with a
--   row index into Content.HelmCommands. Space (LeaveHelm) is the engine's own jump-out, never bound.
-- - ReturnButton: the rescue, shown under the rule the server checks; fires Ship_ReturnRequest.
-- - ActionButton: mirrors the nearest shown ProximityPrompt and holds it for its HoldDuration.
-- - OwnerOnly prompt filter: hides flagged prompts that are not yours. Cosmetic only; the server
--   validates every trigger.
-- - OwnShipMarker (a StarterGui BillboardGui): adorned to your ship's MastFlag while you are off it
--   and no tutorial-guide cue shows (one arrow at a time). Its MarkerArrow bobs (bug #6).
-- - Tutorial guide (cycle 5): the optional GuideView module draws the guide; this script loads and
--   starts it deferred, after all the wiring above, feeds it the action prompt, the anchor raise
--   window and the own ship, and refreshes it.
-- - Step-done pulse and toast slide (cycle 6, bug #7): a StepDone push pulses TutorialPanel through
--   its UIScale StepPulse, and every toast slides down into its rest position. Reduced motion
--   shows both at rest, and a change to it mid-session rests a running one at once. This script is
--   the only writer of StepPulse.Scale and Toast.Position.
-- - M2 (cycle 9): CannonPanel (visible while AtCannon; its buttons and the A/D/W/S/F binds fire
--   Cannon_Command with a row index into Content.CannonCommands; aim repeats while held, FIRE once
--   per press; Space leaves through the engine), its gauges and reload fill, HullGauge, the fight
--   chain on TutorialPanel, the AfterTutorial / WhenLeaking / InSparringOnly prompt filters, and
--   the GateArrow, ActionButton, ReturnButton and ship-finder rules for the fight. State lives in
--   _cannon and constants in CANNON.
-- - M3 (cycle 10): the DataState load gate (TutorialPanel stays hidden until the player's data has
--   loaded, and hides again on an edge back to Loading, so a restored kid never sees 8/8 or 5/5
--   flash at join), and the Shipwright panel: while ShipwrightGui is enabled, the ActionButton, the
--   ReturnButton and GuideLayer hide. State lives in _shipwright.
-- - M4 (cycle 11): the wallet (DoubloonLabel, shown once the data has loaded; it counts up to a
--   new total), the cargo (CargoLabel while your rack holds cargo or you carry, DropButton while
--   you carry; it fires Cargo_Drop with nothing), the treasure chain on TutorialPanel (after the
--   fight's own row), the WhenCarrying / WhenBankable / WhenAshore / WhenMooredAt /
--   WhenEmptyHanded / ForUserId prompt filters, the CompassTarget arrow, and the ship finder
--   hiding on the isle while you look for a chest. State lives in _cargo and constants in CARGO.
-- - Cycle 12: the AfterTreasure and ForChartSpot prompt filters, and the DigSpot/ChartBoard tag
--   scans (constants in CARGO).
-- - [cycle 15] the CrewGui panel hides the same three, and the VoyageBoard joins the stream-in scan.
-- - [cycle 17] the NotOwnShip prompt filter (the StealPrompt) and, OpenSea only, bug #55's
--   nearest-wins rule for your hatch AshorePrompt, BailPrompt, RepairPrompts and CannonPrompts (in
--   CARGO and _cargo).
-- The client sends a command index or nothing; never a position, an outcome or an amount.
-- [cycle 19, M5d1] The commanded ship: CrewShipId (CrewService, open-sea servers only) when set, else Ship_<UserId>;
-- _ownShip, the aboard test and the OwnerOnly filter follow it, and the CrewShipId edge reselects it.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))
local VoxelParts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VoxelParts"))

local SHIP_TAG = "Ship"
local BERTH_TAG = "Berth"
local OWNER_ONLY_ATTRIBUTE = "OwnerOnly"
local LEAVE_HELM_ID = "LeaveHelm"
local HELM_ACTION_PREFIX = "ShipHud_Helm_"
local SHIP_ID_PREFIX = "Ship_"
local FILL_NAME = "Fill"
local SAIL_PIP_PREFIX = "Pip"
local RUDDER_PIP_CENTER = "PipC"
local RUDDER_PIP_LEFT_PREFIX = "PipL"
local RUDDER_PIP_RIGHT_PREFIX = "PipR"
local ARG_TOKEN = "{arg}"
local GATES_TOKEN = "{gates}"
local STEPS_TOKEN = "{steps}"
local FULL_TURN_DEG = 360
local HEADING_FORMAT = "%03d°"
local SPEED_FORMAT = "Speed %d"
local COUNTER_FORMAT = "%d/%d"
local ANCHOR_RAISING_ID = "AnchorRaising"
local GUIDE_VIEW_NAME = "GuideView"
local BOB_REPEAT_FOREVER = -1 -- TweenInfo RepeatCount: loop until the arrow is destroyed
local STEP_DONE_ID = "StepDone"
local STEP_PULSE_NAME = "StepPulse"
local REST_SCALE = 1 -- UIScale at rest
local PULSE_REPEAT_COUNT = 0 -- TweenInfo RepeatCount: play once; Reverses brings it back to rest
local PULSE_REVERSES = true

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local ownShipId = SHIP_ID_PREFIX .. localPlayer.UserId
-- [cycle 19, M5d1] The ship you command: your crew's ship while CrewShipId is set (CrewService writes it on an
-- open-sea server only), else your own. On a Harbor server CrewShipId never exists, so this is ownShipId.
local function commandedShipId(): string
	local crewShipId = localPlayer:GetAttribute("CrewShipId")
	return if type(crewShipId) == "string" and crewShipId ~= "" then crewShipId else ownShipId
end

local function waitFor(parent: Instance, name: string, className: string): Instance
	local child = parent:WaitForChild(name)
	assert(child:IsA(className), "ShipHud: " .. child:GetFullName() .. " is not a " .. className)
	return child
end

local hud = script:FindFirstAncestorOfClass("ScreenGui")
assert(hud, "HudController must sit inside the ShipHud ScreenGui")

local tutorialPanel = waitFor(hud, "TutorialPanel", "Frame") :: Frame
local stepIcon = waitFor(tutorialPanel, "StepIcon", "TextLabel") :: TextLabel
local stepText = waitFor(tutorialPanel, "StepText", "TextLabel") :: TextLabel
local stepCounter = waitFor(tutorialPanel, "StepCounter", "TextLabel") :: TextLabel
local compassBar = waitFor(hud, "CompassBar", "Frame") :: Frame
local headingLabel = waitFor(compassBar, "HeadingLabel", "TextLabel") :: TextLabel
local gateArrow = waitFor(compassBar, "GateArrow", "TextLabel") :: TextLabel
local speedLabel = waitFor(compassBar, "SpeedLabel", "TextLabel") :: TextLabel
local toast = waitFor(hud, "Toast", "TextLabel") :: TextLabel
local returnButton = waitFor(hud, "ReturnButton", "TextButton") :: TextButton
local actionButton = waitFor(hud, "ActionButton", "TextButton") :: TextButton
local helmPanel = waitFor(hud, "HelmPanel", "Frame") :: Frame
local sailGauge = waitFor(waitFor(helmPanel, "SailColumn", "Frame"), "SailGauge", "Frame")
local rudderGauge = waitFor(waitFor(helmPanel, "RudderRow", "Frame"), "RudderGauge", "Frame")
local ownShipMarker = waitFor(playerGui, "OwnShipMarker", "BillboardGui") :: BillboardGui
local markerArrow = waitFor(ownShipMarker, "MarkerArrow", "TextLabel") :: TextLabel
tutorialPanel.Visible = false -- [M3] hidden until the player's data has loaded (DataState)

-- Step-done pulse and toast slide (bug #7). The ScreenGui is cloned whole, so StepPulse is either
-- here now or missing: then the pulse is skipped, with one warning. The toast's rest position is
-- its Edit value.
local stepPulseChild = tutorialPanel:FindFirstChild(STEP_PULSE_NAME)
local stepPulse: UIScale? = if stepPulseChild and stepPulseChild:IsA("UIScale")
	then stepPulseChild
	else nil
if stepPulse == nil then
	warn(
		"ShipHud: TutorialPanel has no UIScale named " .. STEP_PULSE_NAME .. "; no step-done pulse"
	)
end
local toastRest = toast.Position
local toastStart = toastRest - UDim2.fromScale(0, Balance.Ui.ToastSlideScale)
local PULSE_INFO = TweenInfo.new(
	Balance.Ui.StepPulseSeconds,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out,
	PULSE_REPEAT_COUNT,
	PULSE_REVERSES
)
local SLIDE_INFO =
	TweenInfo.new(Balance.Ui.ToastSlideSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

local function waitRemote(name: string): RemoteEvent
	return waitFor(remotesFolder, name, "RemoteEvent") :: RemoteEvent
end

local Remotes = {
	Helm_Command = waitRemote("Helm_Command"),
	Ship_ReturnRequest = waitRemote("Ship_ReturnRequest"),
	Ui_Notify = waitRemote("Ui_Notify"),
	Cannon_Command = waitRemote("Cannon_Command"), -- [M2]
	Cargo_Drop = waitRemote("Cargo_Drop"), -- [M4]
}

local _ownShip: Model? = nil
local _ownShipConnections: { RBXScriptConnection } = {}
local _shipPromptWatch: { [Model]: RBXScriptConnection } = {}
local _trackedPrompts: { [ProximityPrompt]: RBXScriptConnection } = {}
local _hiddenPrompts: { [ProximityPrompt]: boolean } = {}
local _shownPrompts: { [ProximityPrompt]: boolean } = {}
local _actionPrompt: ProximityPrompt? = nil
local _actionHolding = false
local _helmKeysBound = false
local _toastToken = 0
local _tutorialHideToken = 0
local _keyCodeByName: { [string]: EnumItem } = {}
local _raisingUntil = 0 -- os.clock() until which a just-raised anchor still reads AnchorDown
local _guideActive = false -- a guide cue shows: the ship finder stays hidden
local _pulseTween: Tween? = nil -- the running (or last) step-done pulse
local _slideTween: Tween? = nil -- the running (or last) toast slide

for _, keyCode in Enum.KeyCode:GetEnumItems() do
	_keyCodeByName[keyCode.Name] = keyCode
end

-- Tutorial guide (cycle 5) ----------------------------------------------------------------------

type GuideDeps = {
	hud: ScreenGui,
	getOwnShip: () -> Model?,
	getActionPromptName: () -> string?,
	getRaisingUntil: () -> number,
	onActiveChanged: (active: boolean) -> (),
	getActionPrompt: (() -> ProximityPrompt?)?, -- [M2] the prompt the ActionButton mirrors
}

type GuideViewModule = {
	start: (deps: GuideDeps) -> (),
	refresh: () -> (),
}

-- GuideView is optional: missing, throwing or yielding, the HUD runs unchanged without a guide.
-- Only startGuide loads it, deferred after every HUD wire at the end of this script.
local function loadGuideView(screenGui: ScreenGui): GuideViewModule?
	local moduleScript = screenGui:FindFirstChild(GUIDE_VIEW_NAME)
	if moduleScript == nil or not moduleScript:IsA("ModuleScript") then
		warn("ShipHud: no GuideView ModuleScript; running without the tutorial guide")
		return nil
	end
	local ok, result = pcall(require, moduleScript)
	if not ok or typeof(result) ~= "table" then
		warn(
			"ShipHud: GuideView failed to load; running without the tutorial guide: "
				.. tostring(result)
		)
		return nil
	end
	return result :: any
end

local guideView: GuideViewModule? = nil -- set once the guide has started (startGuide)

local function refreshGuide()
	local view = guideView
	if view then
		view.refresh()
	end
end

local function numberAttribute(instance: Instance, name: string): number
	local value = instance:GetAttribute(name)
	if typeof(value) == "number" and value == value then
		return value
	end
	return 0
end

local function characterRoot(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function hullRootOf(ship: Model): BasePart?
	local hullRoot = ship:FindFirstChild("HullRoot")
	if hullRoot and hullRoot:IsA("BasePart") then
		return hullRoot
	end
	return nil
end

local function isAboardOwnShip(): boolean
	return _ownShip ~= nil and localPlayer:GetAttribute("AboardShipId") == commandedShipId() -- [cycle 19]
end

-- Plain-text token replacement (no Lua patterns, so no character in the text is special).
local function replaceToken(text: string, token: string, value: string): string
	local result = text
	local start = string.find(result, token, 1, true)
	while start do
		result = string.sub(result, 1, start - 1) .. value .. string.sub(result, start + #token)
		start = string.find(result, token, start + #value, true)
	end
	return result
end

local function formatArg(arg: unknown): string
	if typeof(arg) == "number" and arg == arg and math.abs(arg) ~= math.huge then
		return tostring(math.round(arg))
	end
	return ""
end

local function reducedMotionOn(): boolean
	local readOk, reducedMotion = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return readOk and reducedMotion == true
end

-- M2 fight (cycle 9) -----------------------------------------------------------------------------

-- The fight's constants: one frozen table, so the chunk stays well under Luau's local limit.
local CANNON = table.freeze({
	ActionPrefix = "ShipHud_Cannon_",
	LeaveId = "LeaveCannon",
	FireId = "Fire",
	SeatName = "CannonSeat",
	FightStepDoneId = "FightStepDone",
	FightStepsToken = "{fightsteps}",
	AfterTutorialAttribute = "AfterTutorial",
	WhenLeakingAttribute = "WhenLeaking",
	InSparringOnlyAttribute = "InSparringOnly",
	-- [cycle 14, M5a] The open-sea cannon zone: anywhere your ship's InSafeZone reads false.
	ServerModeAttribute = "ServerMode",
	OpenSeaMode = "OpenSea",
	InSafeZoneAttribute = "InSafeZone",
	-- A gauge marker travels this fraction of its gauge, centred, so it never leaves the gauge.
	MarkerTravel = 0.9,
	-- The reload fill stops short of full until the server says Loaded, so FIRE never looks ready
	-- while the cannon would refuse it.
	UnloadedMaxFill = 0.95,
	Flat = Vector3.new(1, 0, 1),
})

-- The fight's state: one table. The panel and gauge parts are optional (FindFirstChild): the
-- ScreenGui is cloned whole, so a missing one means a broken place, and the HUD runs without it.
type CannonHud = {
	panel: GuiObject?,
	pitchMarker: GuiObject?,
	yawMarker: GuiObject?,
	reloadFill: GuiObject?,
	hullGauge: GuiObject?,
	hullFill: GuiObject?,
	waterFill: GuiObject?,
	keysBound: boolean,
	heldIndex: number?, -- the aim command being repeated
	repeatToken: number,
	inSparring: boolean, -- your ship inside SparringWaters (the GateArrow and the compass)
	-- [cycle 14] The InSparringOnly filter's zone: inSparring in Harbor mode, else your ship's
	-- InSafeZone == false.
	fireZone: boolean,
	leaking: boolean, -- your ship's WaterLevel > 0 (the WhenLeaking filter)
	toastShownAt: number, -- os.clock() of the last toast (FightStepDone never overwrites a fresh one)
	seatedCannon: Model?,
	loadedWas: boolean,
	fillStart: number,
	fillSeconds: number,
	fill: number,
	yawShown: number,
	pitchShown: number,
}

local _cannon: CannonHud = {
	panel = nil,
	pitchMarker = nil,
	yawMarker = nil,
	reloadFill = nil,
	hullGauge = nil,
	hullFill = nil,
	waterFill = nil,
	keysBound = false,
	heldIndex = nil,
	repeatToken = 0,
	inSparring = false,
	fireZone = false,
	leaking = false,
	toastShownAt = -math.huge,
	seatedCannon = nil,
	loadedWas = false,
	fillStart = 0,
	fillSeconds = 1,
	fill = -1,
	yawShown = math.huge,
	pitchShown = math.huge,
}

-- The fight chain is running: FightStep 1..#FightSteps and FightComplete not true.
local function fightRunning(): boolean
	local fightStep = localPlayer:GetAttribute("FightStep")
	return typeof(fightStep) == "number"
		and fightStep >= 1
		and fightStep <= #Content.FightSteps
		and localPlayer:GetAttribute("FightComplete") ~= true
end

-- M3 Shipwright and load gate (cycle 10) ---------------------------------------------------------

-- [M3] The Shipwright panel (ShipwrightController owns ShipwrightGui): while it is open the
-- ActionButton, the ReturnButton and GuideLayer hide. One table, so the chunk stays well under
-- Luau's local limit.
local _shipwright: { gui: ScreenGui?, open: boolean, crew: ScreenGui? } =
	{ gui = nil, open = false, crew = nil }

-- [M3] Loaded: the server's data load has finished, saved ("Ready") or not ("Unsaved").
local function dataLoaded(): boolean
	local dataState = localPlayer:GetAttribute("DataState")
	return dataState == "Ready" or dataState == "Unsaved"
end

-- M4 treasure (cycle 11) -------------------------------------------------------------------------

-- The treasure chain's constants: one frozen table, so the chunk stays well under Luau's local
-- limit. The two colours are script-owned (UI Brief, M4): amber is cargo not banked yet, grey the
-- wallet while the data does not save.
local CARGO = table.freeze({
	DoubloonLabelName = "DoubloonLabel",
	CargoLabelName = "CargoLabel",
	DropButtonName = "DropButton",
	CarryingAttribute = "Carrying",
	DoubloonsAttribute = "Doubloons",
	TreasureStepAttribute = "TreasureStep",
	TreasureCompleteAttribute = "TreasureComplete",
	CargoCountAttribute = "CargoCount",
	CargoValueAttribute = "CargoValue",
	MooredAtAttribute = "MooredAt",
	CompassTargetAttribute = "CompassTarget",
	WhenCarryingAttribute = "WhenCarrying",
	WhenBankableAttribute = "WhenBankable",
	WhenAshoreAttribute = "WhenAshore",
	WhenMooredAtAttribute = "WhenMooredAt",
	WhenEmptyHandedAttribute = "WhenEmptyHanded",
	ForUserIdAttribute = "ForUserId",
	NotOwnShipAttribute = "NotOwnShip", -- [cycle 17] the StealPrompt: never on your own or your crew's ship
	AshorePromptName = "AshorePrompt", -- [cycle 17, bug #55] the E group on your own ship
	CannonPromptName = "CannonPrompt",
	BailPromptName = "BailPrompt",
	RepairPromptName = "RepairPrompt",
	-- [cycle 12] Charts: the take-map prompt waits for TreasureComplete; a dig prompt shows only to the
	-- player whose held map names its spot. ChartService writes ChartSpot; the world-builder tags.
	AfterTreasureAttribute = "AfterTreasure",
	ForChartSpotAttribute = "ForChartSpot",
	ChartSpotAttribute = "ChartSpot",
	DigSpotTag = "DigSpot",
	ChartBoardTag = "ChartBoard",
	VoyageBoardTag = "VoyageBoard", -- [cycle 15] scanned like the ChartBoard (AfterTreasure)
	LandingHarbor = "Harbor", -- MooredAt values (BoardingService); "" is not moored
	LandingIsle = "Isle",
	FindChestStepId = "FindChest", -- the TreasureSteps row where the chest beacons lead
	StowChestStepId = "StowChest", -- [review c11 #2] with no chest, rule 2b guides it as FindChest
	TreasureStepDoneId = "TreasureStepDone",
	TreasureStepsToken = "{treasuresteps}",
	UnsavedState = "Unsaved",
	DoubloonFormat = "🟡 %d",
	CargoFormat = "🧰 %d/%d · 🟡 %d",
	MaxShown = 999999999, -- nine digits: %d formats every whole number up to here
	CargoTextColor = Color3.fromHex("FFB43B"), -- amber: carried or racked, not banked yet
	UnsavedTextColor = Color3.fromHex("9AA0A6"), -- the wallet under DataState "Unsaved"
})

-- The treasure chain's state and helpers: one table. The labels and the drop button are optional
-- (found in wire): the ScreenGui is cloned whole, so a missing one means a broken place, and the
-- HUD runs without it. Every helper reads only what is declared above this table.
type CargoHud = {
	doubloonLabel: TextLabel?,
	cargoLabel: TextLabel?,
	dropButton: GuiButton?,
	walletColor: Color3, -- DoubloonLabel's Edit TextColor3: the wallet while the data saves
	shownDoubloons: number, -- the whole number DoubloonLabel shows now
	countFrom: number,
	countTo: number,
	countStart: number?, -- os.clock() when the running count-up began; nil when none runs
	wasLoaded: boolean, -- DataState read loaded at its last change
	liveFight: boolean, -- FightComplete turned true this session while the data read loaded
	fightRowDone: boolean, -- the fight row's 5/5 has had its moment, or the fight was restored
	liveTreasure: boolean, -- TreasureComplete turned true this session while the data read loaded
	treasureRowDone: boolean, -- the treasure row's 6/6 has had its moment, or it was restored
	carrying: () -> boolean,
	whole: (value: number) -> number,
	shipText: (name: string) -> string,
	shipNumber: (name: string) -> number,
	bankable: () -> boolean,
	treasureRunning: () -> boolean,
	hideFinder: () -> boolean,
	filtered: (prompt: Instance) -> boolean,
	promptAllows: (prompt: ProximityPrompt) -> boolean,
	exclusive: ProximityPrompt?, -- [cycle 17, bug #55] the group member that shows; nil outside OpenSea
	exclusiveBusy: boolean, -- true while refreshExclusive asks the other filters
	inExclusiveGroup: (prompt: ProximityPrompt) -> boolean,
	refreshExclusive: (
		allowed: (ProximityPrompt) -> boolean,
		position: (ProximityPrompt) -> Vector3?
	) -> boolean,
	refreshTreasureRow: () -> boolean,
	onDataState: () -> (),
	showWallet: () -> (),
	refreshWallet: () -> (),
	refreshCargo: () -> (),
	tick: (now: number) -> (),
	wire: () -> (),
}

local _cargo: CargoHud
_cargo = {
	doubloonLabel = nil,
	cargoLabel = nil,
	dropButton = nil,
	walletColor = toast.TextColor3, -- replaced by DoubloonLabel's own colour in wire
	shownDoubloons = 0,
	countFrom = 0,
	countTo = 0,
	countStart = nil,
	wasLoaded = false,
	liveFight = false,
	fightRowDone = false,
	liveTreasure = false,
	treasureRowDone = false,
	exclusive = nil,
	exclusiveBusy = false,

	carrying = function(): boolean
		return localPlayer:GetAttribute(CARGO.CarryingAttribute) == true
	end,

	-- A whole number from 0 to CARGO.MaxShown, for display (the server writes whole numbers).
	whole = function(value: number): number
		if value ~= value or math.abs(value) == math.huge then
			return 0
		end
		return math.clamp(math.floor(value), 0, CARGO.MaxShown)
	end,

	-- Your own ship's string attribute; "" with no ship or no value.
	shipText = function(name: string): string
		local ship = _ownShip
		local value = if ship then ship:GetAttribute(name) else nil
		return if typeof(value) == "string" then value else ""
	end,

	-- Your own ship's number attribute; 0 with no ship, no value or NaN.
	shipNumber = function(name: string): number
		local ship = _ownShip
		return if ship then numberAttribute(ship, name) else 0
	end,

	-- The BankPrompt's rule: not carrying, your ship moored in the harbor with cargo on its rack.
	bankable = function(): boolean
		return not _cargo.carrying()
			and _cargo.shipText(CARGO.MooredAtAttribute) == CARGO.LandingHarbor
			and _cargo.shipNumber(CARGO.CargoCountAttribute) > 0
	end,

	-- The treasure chain is running: TreasureStep 1..#TreasureSteps and TreasureComplete not true.
	treasureRunning = function(): boolean
		local step = localPlayer:GetAttribute(CARGO.TreasureStepAttribute)
		return typeof(step) == "number"
			and step >= 1
			and step <= #Content.TreasureSteps
			and localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) ~= true
	end,

	-- On the isle, looking for a chest: the chest beacons are the only cue, so the finder hides.
	-- [review c11 #2] Also at StowChest once the chest has left your hands and none is on the rack
	-- (dropped ashore): GuideRules rule 2b guides that as FindChest.
	hideFinder = function(): boolean
		local step = localPlayer:GetAttribute(CARGO.TreasureStepAttribute)
		local lookingForChest = step == Content.TreasureStepIndex[CARGO.FindChestStepId]
			or (
				step == Content.TreasureStepIndex[CARGO.StowChestStepId]
				and _cargo.shipNumber(CARGO.CargoCountAttribute) < 1
			)
		return lookingForChest
			and not _cargo.carrying()
			and _cargo.shipText(CARGO.MooredAtAttribute) == CARGO.LandingIsle
	end,

	-- A prompt carrying any M4 or [cycle 12] Charts filter attribute is tracked by the prompt filter.
	filtered = function(prompt: Instance): boolean
		return prompt:GetAttribute(CARGO.WhenCarryingAttribute) ~= nil
			or prompt:GetAttribute(CARGO.WhenBankableAttribute) ~= nil
			or prompt:GetAttribute(CARGO.WhenAshoreAttribute) ~= nil
			or prompt:GetAttribute(CARGO.WhenMooredAtAttribute) ~= nil
			or prompt:GetAttribute(CARGO.WhenEmptyHandedAttribute) ~= nil
			or prompt:GetAttribute(CARGO.ForUserIdAttribute) ~= nil
			or prompt:GetAttribute(CARGO.AfterTreasureAttribute) ~= nil
			or prompt:GetAttribute(CARGO.ForChartSpotAttribute) ~= nil
			or prompt:GetAttribute(CARGO.NotOwnShipAttribute) ~= nil
	end,

	-- The M4 conditions, cosmetic only (every server handler refuses on its own): WhenCarrying shows
	-- only while you carry and WhenEmptyHanded only while you do not; WhenBankable only while
	-- bankable; WhenAshore only after the fight, not carrying, moored somewhere and not bankable (so
	-- the three hatch prompts never show together); WhenMooredAt only while your ship is moored at
	-- that landing; ForUserId (floating loot) only for that player.
	promptAllows = function(prompt: ProximityPrompt): boolean
		local carrying = _cargo.carrying()
		if prompt:GetAttribute(CARGO.WhenCarryingAttribute) == true and not carrying then
			return false
		end
		if prompt:GetAttribute(CARGO.WhenEmptyHandedAttribute) == true and carrying then
			return false
		end
		local mooredAt = _cargo.shipText(CARGO.MooredAtAttribute)
		local bankable = _cargo.bankable()
		if prompt:GetAttribute(CARGO.WhenBankableAttribute) == true and not bankable then
			return false
		end
		if
			prompt:GetAttribute(CARGO.WhenAshoreAttribute) == true
			and (
				carrying
				or bankable
				or mooredAt == ""
				or localPlayer:GetAttribute("FightComplete") ~= true
			)
		then
			return false
		end
		local wantedLanding = prompt:GetAttribute(CARGO.WhenMooredAtAttribute)
		if wantedLanding ~= nil and wantedLanding ~= mooredAt then
			return false
		end
		local forUserId = prompt:GetAttribute(CARGO.ForUserIdAttribute)
		if forUserId ~= nil and forUserId ~= localPlayer.UserId then
			return false
		end
		-- [cycle 12] AfterTreasure hides the take-map prompt until your TreasureComplete; ForChartSpot shows a
		-- dig prompt only while your held map names that spot (cosmetic: ChartService refuses on its own).
		if
			prompt:GetAttribute(CARGO.AfterTreasureAttribute) == true
			and localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) ~= true
		then
			return false
		end
		local chartSpot = prompt:GetAttribute(CARGO.ForChartSpotAttribute)
		if chartSpot ~= nil and chartSpot ~= localPlayer:GetAttribute(CARGO.ChartSpotAttribute) then
			return false
		end
		-- [cycle 17, M5c1] NotOwnShip (the StealPrompt): hidden on your own ship and your crew's ship
		-- (cosmetic; StealService refuses on its own). No Harbor prompt carries it.
		if prompt:GetAttribute(CARGO.NotOwnShipAttribute) == true then
			local holderShip = VoxelParts.shipOf(prompt)
			local holderId = if holderShip then holderShip:GetAttribute("ShipId") else nil
			if
				holderShip == nil
				or holderId == ownShipId
				or holderId == localPlayer:GetAttribute("CrewShipId")
			then
				return false
			end
		end
		-- [cycle 17, bug #55] the E group on your own ship shows only its winner (refreshExclusive).
		if
			not _cargo.exclusiveBusy
			and _cargo.exclusive ~= nil
			and prompt ~= _cargo.exclusive
			and _cargo.inExclusiveGroup(prompt)
		then
			return false
		end
		return true
	end,

	-- [cycle 17, bug #55] Your own ship's HoldHatch AshorePrompt, BailPrompt, RepairPrompts and
	-- CannonPrompts share E, and the engine's OnePerButton shows one of them by camera direction, not
	-- distance.
	inExclusiveGroup = function(prompt: ProximityPrompt): boolean
		local ship = _ownShip
		local name = prompt.Name
		return ship ~= nil
			and (name == CARGO.AshorePromptName or name == CARGO.CannonPromptName or name == CARGO.BailPromptName or name == CARGO.RepairPromptName)
			and VoxelParts.shipOf(prompt) == ship
	end,

	-- [cycle 17, bug #55] OpenSea only: the nearest group member that every other filter allows and
	-- whose holder is within its MaxActivationDistance of your root wins; true when the winner
	-- changed (the caller refilters). Harbor never sets a winner, so nothing changes there.
	refreshExclusive = function(
		allowed: (ProximityPrompt) -> boolean,
		position: (ProximityPrompt) -> Vector3?
	): boolean
		local winner: ProximityPrompt? = nil
		local root = characterRoot()
		if
			root ~= nil
			and ReplicatedStorage:GetAttribute(CANNON.ServerModeAttribute) == CANNON.OpenSeaMode
		then
			local best = math.huge
			_cargo.exclusiveBusy = true
			for prompt in _trackedPrompts do
				if _cargo.inExclusiveGroup(prompt) and allowed(prompt) then
					local at = position(prompt)
					local distance = if at then (at - root.Position).Magnitude else math.huge
					if distance <= prompt.MaxActivationDistance and distance < best then
						best = distance
						winner = prompt
					end
				end
			end
			_cargo.exclusiveBusy = false
		end
		if winner == _cargo.exclusive then
			return false
		end
		_cargo.exclusive = winner
		return true
	end,

	-- After FightComplete the treasure chain's row (Icon, Hint, n/#TreasureSteps) owns the panel,
	-- once the fight's own row has had its moment: a live FightComplete shows 5/5 first. While the
	-- chain runs it shows the step; a live TreasureComplete shows the last row and hides it after
	-- Ui.ToastSeconds; otherwise (restored, finished or not started) the panel hides. True when it
	-- decided the panel; false while the fight's row still owns it.
	refreshTreasureRow = function(): boolean
		if localPlayer:GetAttribute("FightComplete") ~= true then
			return false
		end
		if _cargo.liveFight and not _cargo.fightRowDone then
			return false
		end
		local steps = Content.TreasureSteps
		local complete = localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) == true
		local shown: number? = nil
		if _cargo.treasureRunning() then
			shown = math.floor(numberAttribute(localPlayer, CARGO.TreasureStepAttribute))
		elseif complete and _cargo.liveTreasure and not _cargo.treasureRowDone then
			shown = #steps
		end
		_tutorialHideToken += 1
		local row = if shown then steps[shown] else nil
		if shown == nil or row == nil then
			tutorialPanel.Visible = false
			return true
		end
		stepIcon.Text = row.Icon
		stepText.Text = row.Hint
		stepCounter.Text = string.format(COUNTER_FORMAT, shown, #steps)
		tutorialPanel.Visible = true
		if complete then
			local token = _tutorialHideToken
			task.delay(Balance.Ui.ToastSeconds, function()
				if _tutorialHideToken == token then
					_cargo.treasureRowDone = true
					tutorialPanel.Visible = false
				end
			end)
		end
		return true
	end,

	-- Every DataState change: an edge back to Loading forgets this session's chain edges, and the
	-- first loaded read marks a FightComplete or TreasureComplete restored at join as already shown,
	-- so a restored kid never sees 5/5 or 6/6 flash. Then the wallet.
	onDataState = function()
		if not dataLoaded() then
			_cargo.wasLoaded = false
			_cargo.liveFight, _cargo.fightRowDone = false, false
			_cargo.liveTreasure, _cargo.treasureRowDone = false, false
		elseif not _cargo.wasLoaded then
			_cargo.wasLoaded = true
			if localPlayer:GetAttribute("FightComplete") == true then
				_cargo.fightRowDone = true
			end
			if localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) == true then
				_cargo.treasureRowDone = true
			end
		end
		_cargo.refreshWallet()
	end,

	showWallet = function()
		local label = _cargo.doubloonLabel
		if label == nil then
			return
		end
		local text = string.format(CARGO.DoubloonFormat, _cargo.shownDoubloons)
		if label.Text ~= text then
			label.Text = text
		end
	end,

	-- DoubloonLabel shows Doubloons only once the data has loaded (never a false 0 while Loading),
	-- in grey while the data does not save. An increase on a shown label counts up over
	-- Ui.CountUpSeconds; at join, on a spend and under reduced motion it jumps.
	refreshWallet = function()
		local label = _cargo.doubloonLabel
		if label == nil then
			return
		end
		local loaded = dataLoaded()
		local target = _cargo.whole(numberAttribute(localPlayer, CARGO.DoubloonsAttribute))
		if target ~= _cargo.countTo or _cargo.countStart == nil then
			if
				loaded
				and label.Visible
				and target > _cargo.shownDoubloons
				and not reducedMotionOn()
			then
				_cargo.countFrom = _cargo.shownDoubloons
				_cargo.countStart = os.clock()
			else
				_cargo.countStart = nil
				_cargo.shownDoubloons = target
			end
			_cargo.countTo = target
		end
		local color = if localPlayer:GetAttribute("DataState") == CARGO.UnsavedState
			then CARGO.UnsavedTextColor
			else _cargo.walletColor
		if label.TextColor3 ~= color then
			label.TextColor3 = color
		end
		_cargo.showWallet()
		if label.Visible ~= loaded then
			label.Visible = loaded
		end
	end,

	-- CargoLabel while your rack holds cargo or you carry ("🧰 n/Cargo.MaxSlots · 🟡 CargoValue",
	-- amber); DropButton while you carry, off the helm and the cannons, with the Shipwright shut.
	refreshCargo = function()
		local carrying = _cargo.carrying()
		local count = _cargo.whole(_cargo.shipNumber(CARGO.CargoCountAttribute))
		local label = _cargo.cargoLabel
		if label then
			local visible = count > 0 or carrying
			if visible then
				local text = string.format(
					CARGO.CargoFormat,
					count,
					Balance.Cargo.MaxSlots,
					_cargo.whole(_cargo.shipNumber(CARGO.CargoValueAttribute))
				)
				if label.Text ~= text then
					label.Text = text
				end
				if label.TextColor3 ~= CARGO.CargoTextColor then
					label.TextColor3 = CARGO.CargoTextColor
				end
			end
			if label.Visible ~= visible then
				label.Visible = visible
			end
		end
		local drop = _cargo.dropButton
		if drop then
			local visible = carrying
				and localPlayer:GetAttribute("AtHelm") ~= true
				and localPlayer:GetAttribute("AtCannon") ~= true
				and not _shipwright.open
			if drop.Visible ~= visible then
				drop.Visible = visible
			end
		end
	end,

	-- The running count-up (from onHeartbeat); reduced motion turned on mid-count jumps to the end.
	tick = function(now: number)
		local start = _cargo.countStart
		if start == nil then
			return
		end
		local seconds = Balance.Ui.CountUpSeconds
		local progress = if seconds > 0 and not reducedMotionOn()
			then math.min((now - start) / seconds, 1)
			else 1
		local shown = _cargo.countTo
		if progress < 1 then
			shown = math.floor(_cargo.countFrom + (_cargo.countTo - _cargo.countFrom) * progress)
		else
			_cargo.countStart = nil
		end
		if shown ~= _cargo.shownDoubloons then
			_cargo.shownDoubloons = shown
			_cargo.showWallet()
		end
	end,

	-- Finds the M4 HUD parts once and wires the drop button. It fires Cargo_Drop with nothing: the
	-- server finds the drop point from its own copy of your character.
	wire = function()
		local function child(name: string, className: string): Instance?
			local found = hud:FindFirstChild(name)
			if found and found:IsA(className) then
				return found
			end
			warn("ShipHud: no " .. className .. " named " .. name .. "; the HUD runs without it")
			return nil
		end
		local wallet = child(CARGO.DoubloonLabelName, "TextLabel") :: TextLabel?
		local drop = child(CARGO.DropButtonName, "GuiButton") :: GuiButton?
		_cargo.doubloonLabel = wallet
		_cargo.cargoLabel = child(CARGO.CargoLabelName, "TextLabel") :: TextLabel?
		_cargo.dropButton = drop
		if wallet then
			_cargo.walletColor = wallet.TextColor3
		end
		if drop then
			drop.Activated:Connect(function()
				if _cargo.carrying() then
					Remotes.Cargo_Drop:FireServer()
				end
			end)
		end
	end,
}

-- Toast ------------------------------------------------------------------------------------------

-- Cancels a running toast slide and puts the toast at its rest position.
local function restToast()
	local slide = _slideTween
	if slide then
		slide:Cancel()
		_slideTween = nil
	end
	if toast.Position ~= toastRest then
		toast.Position = toastRest
	end
end

-- Every toast slides down into place (Back Out); a newer toast restarts the slide, and under
-- reduced motion it appears at rest.
local function slideToast()
	restToast()
	if reducedMotionOn() then
		return
	end
	toast.Position = toastStart
	local tween = TweenService:Create(toast, SLIDE_INFO, { Position = toastRest })
	_slideTween = tween
	tween:Play()
end

-- Cancels a running pulse and puts TutorialPanel back at scale 1.
local function restPulse()
	local pulse = _pulseTween
	if pulse then
		pulse:Cancel()
		_pulseTween = nil
	end
	if stepPulse and stepPulse.Scale ~= REST_SCALE then
		stepPulse.Scale = REST_SCALE
	end
end

-- StepDone: TutorialPanel grows to Ui.StepPulseScale and back (Quad Out, reversed). A pulse during
-- a pulse restarts from 1; under reduced motion nothing plays.
local function playStepPulse()
	local pulseScale = stepPulse
	if pulseScale == nil then
		return -- warned once at start
	end
	restPulse()
	if reducedMotionOn() then
		return
	end
	local tween = TweenService:Create(pulseScale, PULSE_INFO, { Scale = Balance.Ui.StepPulseScale })
	_pulseTween = tween
	tween:Play()
end

local function showToast(text: string)
	_toastToken += 1
	local token = _toastToken
	_cannon.toastShownAt = os.clock()
	toast.Text = text
	slideToast()
	toast.Visible = true
	task.delay(Balance.Ui.ToastSeconds, function()
		if _toastToken == token then
			toast.Visible = false
		end
	end)
end

local function onUiNotify(messageIndex: unknown, arg: unknown)
	if typeof(messageIndex) ~= "number" then
		return
	end
	if messageIndex ~= math.floor(messageIndex) then
		return -- NaN or not an integer
	end
	if messageIndex < 1 or messageIndex > #Content.Messages then
		return
	end
	if messageIndex == Content.MessageIndex[ANCHOR_RAISING_ID] then
		-- The anchor still reads down while it rises: the guide moves on to the sail meanwhile.
		_raisingUntil = os.clock() + Balance.Anchor.RaiseSeconds + Balance.Guide.RaiseSlackSeconds
		refreshGuide()
	end
	if messageIndex == Content.MessageIndex[STEP_DONE_ID] then
		playStepPulse()
	end
	if
		messageIndex == Content.MessageIndex[CANNON.FightStepDoneId]
		or messageIndex == Content.MessageIndex[CARGO.TreasureStepDoneId]
	then
		playStepPulse()
		-- [M2] Never overwrite a fresh toast: "Hit! 2 more to go" and "Practice ship sunk!" arrive
		-- just before the step, and both stay readable for their full Ui.ToastSeconds. [M4] The
		-- same for a treasure step: "+N 🟡 banked!" arrives just before the last one.
		if toast.Visible and os.clock() - _cannon.toastShownAt < Balance.Ui.ToastSeconds then
			return
		end
	end
	local row = Content.Messages[messageIndex]
	local text = replaceToken(row.Text, ARG_TOKEN, formatArg(arg))
	text = replaceToken(text, GATES_TOKEN, tostring(#Content.CourseGates))
	text = replaceToken(text, STEPS_TOKEN, tostring(#Content.TutorialSteps))
	text = replaceToken(text, CANNON.FightStepsToken, tostring(#Content.FightSteps))
	text = replaceToken(text, CARGO.TreasureStepsToken, tostring(#Content.TreasureSteps))
	showToast(text)
end

-- Tutorial panel ---------------------------------------------------------------------------------

-- [M2] After the tutorial: the fight chain's row (Icon, Hint, n/#FightSteps) while it runs, and at
-- FightComplete the last row, hidden after Ui.ToastSeconds. False while the chain has not started.
local function refreshFightRow(): boolean
	if localPlayer:GetAttribute("TutorialComplete") ~= true then
		return false
	end
	local fightSteps = Content.FightSteps
	local fightValue = localPlayer:GetAttribute("FightStep")
	if typeof(fightValue) ~= "number" or fightValue ~= fightValue or fightValue < 1 then
		return false
	end
	local fightComplete = localPlayer:GetAttribute("FightComplete") == true
	if not fightComplete and not fightRunning() then
		return false
	end
	local shown = math.clamp(math.floor(fightValue), 1, #fightSteps)
	local row = fightSteps[shown]
	stepIcon.Text = row.Icon
	stepText.Text = row.Hint
	stepCounter.Text = string.format(COUNTER_FORMAT, shown, #fightSteps)
	tutorialPanel.Visible = true
	_tutorialHideToken += 1
	if fightComplete then
		local token = _tutorialHideToken
		task.delay(Balance.Ui.ToastSeconds, function()
			if _tutorialHideToken == token then
				-- [M4] The fight's 5/5 has had its moment: the treasure chain's row takes the panel
				-- (what refreshTutorial would do now; it is declared below this function).
				_cargo.fightRowDone = true
				if not (dataLoaded() and _cargo.refreshTreasureRow()) then
					tutorialPanel.Visible = false
				end
			end
		end)
	end
	return true
end

local function refreshTutorial()
	if not dataLoaded() then
		tutorialPanel.Visible = false -- [M3] nothing shows until the player's data has loaded
		return
	end
	if _cargo.refreshTreasureRow() then
		return -- [M4] after the fight's own row, the treasure chain owns the panel
	end
	if refreshFightRow() then
		return
	end
	local steps = Content.TutorialSteps
	local stepValue = localPlayer:GetAttribute("TutorialStep")
	if typeof(stepValue) ~= "number" or stepValue ~= stepValue or #steps == 0 then
		tutorialPanel.Visible = false -- [M3] no tutorial step yet: nothing to show
		return
	end
	local shown = math.clamp(math.floor(stepValue), 1, #steps)
	local row = steps[shown]
	stepIcon.Text = row.Icon
	stepText.Text = row.Hint
	stepCounter.Text = string.format(COUNTER_FORMAT, shown, #steps)
	tutorialPanel.Visible = true
	_tutorialHideToken += 1
	if localPlayer:GetAttribute("TutorialComplete") == true then
		local token = _tutorialHideToken
		task.delay(Balance.Ui.ToastSeconds, function()
			if _tutorialHideToken == token then
				tutorialPanel.Visible = false
			end
		end)
	end
end

-- Compass and gauges -----------------------------------------------------------------------------

local function refreshCompass()
	local ship = _ownShip
	local visible = ship ~= nil and isAboardOwnShip()
	compassBar.Visible = visible
	if ship == nil or not visible then
		return
	end
	local heading = math.round(numberAttribute(ship, "HeadingDeg")) % FULL_TURN_DEG
	headingLabel.Text = string.format(HEADING_FORMAT, heading)
	speedLabel.Text = string.format(SPEED_FORMAT, math.round(numberAttribute(ship, "Speed")))
	gateArrow.Rotation = numberAttribute(ship, "NextGateRelDeg")
	-- [M2] During the fight chain the arrow points at the practice buoy, and only while you are
	-- outside SparringWaters: inside, the guide cues the anchor, a cannon or FIRE instead. [M4] It
	-- also shows while your ship has a treasure compass target (CompassTarget "Isle" or "Home").
	gateArrow.Visible = localPlayer:GetAttribute("CourseComplete") ~= true
		or (fightRunning() and not _cannon.inSparring)
		or _cargo.shipText(CARGO.CompassTargetAttribute) ~= ""
end

local function setPipLit(gauge: Instance, pipName: string, lit: boolean)
	local pip = gauge:FindFirstChild(pipName)
	local fill = if pip then pip:FindFirstChild(FILL_NAME) else nil
	if fill and fill:IsA("GuiObject") and fill.Visible ~= lit then
		fill.Visible = lit
	end
end

local function rudderPipName(notch: number): string
	if notch < 0 then
		return RUDDER_PIP_LEFT_PREFIX .. -notch
	elseif notch > 0 then
		return RUDDER_PIP_RIGHT_PREFIX .. notch
	end
	return RUDDER_PIP_CENTER
end

local function refreshGauges()
	local ship = _ownShip
	local sailNotch = if ship then numberAttribute(ship, "SailNotch") else 0
	local rudderNotch = if ship then numberAttribute(ship, "RudderNotch") else 0
	for notch = 0, #Balance.Ship.SailSpeeds - 1 do
		setPipLit(sailGauge, SAIL_PIP_PREFIX .. notch, notch == sailNotch)
	end
	local maxNotch = Balance.Ship.RudderNotchMax
	for notch = -maxNotch, maxNotch do
		setPipLit(rudderGauge, rudderPipName(notch), notch == rudderNotch)
	end
end

-- Helm -------------------------------------------------------------------------------------------

local function fireHelmCommand(commandIndex: number)
	if localPlayer:GetAttribute("AtHelm") ~= true then
		return
	end
	Remotes.Helm_Command:FireServer(commandIndex)
end

local function helmActionName(commandIndex: number): string
	return HELM_ACTION_PREFIX .. commandIndex
end

local function onHelmKey(
	commandIndex: number,
	inputState: Enum.UserInputState
): Enum.ContextActionResult
	if inputState == Enum.UserInputState.Begin then
		fireHelmCommand(commandIndex)
	end
	return Enum.ContextActionResult.Sink
end

local function bindHelmKeys()
	if _helmKeysBound then
		return
	end
	_helmKeysBound = true
	for commandIndex, row in Content.HelmCommands do
		local keyCode = _keyCodeByName[row.Key]
		if row.Id ~= LEAVE_HELM_ID and keyCode then
			ContextActionService:BindActionAtPriority(
				helmActionName(commandIndex),
				function(_actionName: string, inputState: Enum.UserInputState)
					return onHelmKey(commandIndex, inputState)
				end,
				false,
				Enum.ContextActionPriority.High.Value,
				keyCode
			)
		end
	end
end

local function unbindHelmKeys()
	if not _helmKeysBound then
		return
	end
	_helmKeysBound = false
	for commandIndex in Content.HelmCommands do
		ContextActionService:UnbindAction(helmActionName(commandIndex))
	end
end

local function refreshHelm()
	local atHelm = localPlayer:GetAttribute("AtHelm") == true
	helmPanel.Visible = atHelm
	if atHelm then
		bindHelmKeys()
	else
		unbindHelmKeys()
	end
	refreshGauges()
end

-- Cannon [M2] ------------------------------------------------------------------------------------

local function atCannon(): boolean
	return localPlayer:GetAttribute("AtCannon") == true
end

local function fireCannonCommand(commandIndex: number)
	if not atCannon() then
		return
	end
	Remotes.Cannon_Command:FireServer(commandIndex)
end

local function isAimCommand(commandIndex: number): boolean
	local row = Content.CannonCommands[commandIndex]
	return row ~= nil and row.Id ~= CANNON.FireId and row.Id ~= CANNON.LeaveId
end

-- Aim repeats every Ui.AimRepeatSeconds while held (the server's Cannon_Aim gap is shorter), one
-- held aim at a time; a release, a new aim or leaving the cannon stops it.
local function stopAimRepeat(commandIndex: number?)
	if commandIndex == nil or _cannon.heldIndex == commandIndex then
		_cannon.heldIndex = nil
		_cannon.repeatToken += 1
	end
end

local function startAimRepeat(commandIndex: number)
	_cannon.repeatToken += 1
	local token = _cannon.repeatToken
	_cannon.heldIndex = commandIndex
	fireCannonCommand(commandIndex)
	task.spawn(function()
		while true do
			task.wait(Balance.Ui.AimRepeatSeconds)
			if
				_cannon.repeatToken ~= token
				or _cannon.heldIndex ~= commandIndex
				or not atCannon()
			then
				return
			end
			fireCannonCommand(commandIndex)
		end
	end)
end

local function cannonActionName(commandIndex: number): string
	return CANNON.ActionPrefix .. commandIndex
end

local function onCannonKey(
	commandIndex: number,
	inputState: Enum.UserInputState
): Enum.ContextActionResult
	if isAimCommand(commandIndex) then
		if inputState == Enum.UserInputState.Begin then
			startAimRepeat(commandIndex)
		elseif
			inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel
		then
			stopAimRepeat(commandIndex)
		end
	elseif inputState == Enum.UserInputState.Begin then
		fireCannonCommand(commandIndex) -- FIRE: once per press
	end
	return Enum.ContextActionResult.Sink
end

-- The CannonCommands keys at High priority, sinking input; LeaveCannon's Space is the engine's.
local function bindCannonKeys()
	if _cannon.keysBound then
		return
	end
	_cannon.keysBound = true
	for commandIndex, row in Content.CannonCommands do
		local keyCode = _keyCodeByName[row.Key]
		if row.Id ~= CANNON.LeaveId and keyCode then
			ContextActionService:BindActionAtPriority(
				cannonActionName(commandIndex),
				function(_actionName: string, inputState: Enum.UserInputState)
					return onCannonKey(commandIndex, inputState)
				end,
				false,
				Enum.ContextActionPriority.High.Value,
				keyCode
			)
		end
	end
end

local function unbindCannonKeys()
	stopAimRepeat(nil)
	if not _cannon.keysBound then
		return
	end
	_cannon.keysBound = false
	for commandIndex in Content.CannonCommands do
		ContextActionService:UnbindAction(cannonActionName(commandIndex))
	end
end

-- The cannon you sit at: humanoid.SeatPart's parent when the SeatPart is a CannonSeat.
local function seatedCannon(): Model?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local seat = if humanoid then humanoid.SeatPart else nil
	local cannon = if seat and seat.Name == CANNON.SeatName then seat.Parent else nil
	if cannon and cannon:IsA("Model") then
		return cannon
	end
	return nil
end

-- A gauge marker's scale position for a value inside [minValue, maxValue]: 0.5 at the middle,
-- CANNON.MarkerTravel of the gauge end to end.
local function markerScale(value: number, minValue: number, maxValue: number): number
	local span = maxValue - minValue
	local t = if span > 0 then math.clamp((value - minValue) / span, 0, 1) else 0.5
	return 0.5 + (t - 0.5) * CANNON.MarkerTravel
end

-- YawMarker, PitchMarker and ReloadFill follow the seated cannon (Heartbeat, written on change).
-- Left is left on screen: positive yaw turns the barrel to your left. ReloadFill grows from the
-- bottom over Cannon.LoadSeconds after you sit and over Cannon.ReloadSeconds after a shot, and is
-- full while Loaded.
local function refreshCannonGauges(now: number)
	local cannon = if atCannon() then seatedCannon() else nil
	local cannonConfig = Balance.Cannon
	local loaded = cannon ~= nil and cannon:GetAttribute("Loaded") == true
	if cannon ~= _cannon.seatedCannon then
		_cannon.seatedCannon = cannon
		_cannon.loadedWas = loaded
		_cannon.fillStart = now
		_cannon.fillSeconds = cannonConfig.LoadSeconds
	elseif _cannon.loadedWas and not loaded then
		_cannon.fillStart = now -- a shot: the reload starts from empty
		_cannon.fillSeconds = cannonConfig.ReloadSeconds
	end
	_cannon.loadedWas = loaded
	if cannon == nil then
		return
	end
	local yaw = numberAttribute(cannon, "AimYawDeg")
	local pitch = numberAttribute(cannon, "AimPitchDeg")
	local yawMarker, pitchMarker = _cannon.yawMarker, _cannon.pitchMarker
	if yawMarker and yaw ~= _cannon.yawShown then
		_cannon.yawShown = yaw
		local x = markerScale(-yaw, -cannonConfig.YawLimitDeg, cannonConfig.YawLimitDeg)
		yawMarker.Position = UDim2.fromScale(x, 0.5)
	end
	if pitchMarker and pitch ~= _cannon.pitchShown then
		_cannon.pitchShown = pitch
		local y = 1 - markerScale(pitch, cannonConfig.PitchMinDeg, cannonConfig.PitchMaxDeg)
		pitchMarker.Position = UDim2.fromScale(0.5, y)
	end
	local fill = 1
	if not loaded then
		local seconds = math.max(_cannon.fillSeconds, 1e-3)
		fill = math.min((now - _cannon.fillStart) / seconds, CANNON.UnloadedMaxFill)
	end
	local reloadFill = _cannon.reloadFill
	if reloadFill and fill ~= _cannon.fill then
		_cannon.fill = fill
		reloadFill.Size = UDim2.fromScale(1, fill)
	end
end

-- CannonPanel is visible while AtCannon; its keys are bound only then.
local function refreshCannonPanel()
	local seated = atCannon()
	local panel = _cannon.panel
	if panel and panel.Visible ~= seated then
		panel.Visible = seated
	end
	if seated then
		bindCannonKeys()
	else
		unbindCannonKeys()
	end
	_cannon.yawShown, _cannon.pitchShown, _cannon.fill = math.huge, math.huge, -1
	refreshCannonGauges(os.clock())
end

-- HullGauge: visible while your ship exists and is hurt, holds water, or you are at a cannon.
local function refreshHullGauge()
	local gauge = _cannon.hullGauge
	if gauge == nil then
		return
	end
	local ship = _ownShip
	local maxHealth = if ship then numberAttribute(ship, "MaxHealth") else 0
	local health = if ship then numberAttribute(ship, "HullHealth") else 0
	local water = if ship then numberAttribute(ship, "WaterLevel") else 0
	local visible = ship ~= nil and (health < maxHealth or water > 0 or atCannon())
	if gauge.Visible ~= visible then
		gauge.Visible = visible
	end
	if not visible then
		return
	end
	local hullFill, waterFill = _cannon.hullFill, _cannon.waterFill
	if hullFill then
		local ratio = if maxHealth > 0 then math.clamp(health / maxHealth, 0, 1) else 0
		hullFill.Size = UDim2.fromScale(ratio, 1)
	end
	if waterFill then
		waterFill.Size = UDim2.fromScale(math.clamp(water, 0, 1), 1)
	end
end

-- The cannon buttons: aim buttons fire on press and repeat while held (mouse or touch), FIRE and
-- LeaveCannon once per press. Found by name under CannonPanel. A hold ends when its own input
-- ends, wherever the release lands: a thumb or cursor that slides off the button before it lets
-- go never reaches the button's InputEnded, so the pressing InputObject itself is watched.
local function wireCannonButtons(panel: Instance)
	for commandIndex, row in Content.CannonCommands do
		local button = panel:FindFirstChild(row.Button, true)
		if button and button:IsA("GuiButton") then
			if isAimCommand(commandIndex) then
				button.InputBegan:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind ~= Enum.UserInputType.MouseButton1
						and kind ~= Enum.UserInputType.Touch
					then
						return
					end
					local function ended(): boolean
						local state = input.UserInputState
						return state == Enum.UserInputState.End
							or state == Enum.UserInputState.Cancel
					end
					startAimRepeat(commandIndex)
					if ended() then
						stopAimRepeat(commandIndex) -- a tap already over when this handler ran
						return
					end
					local watch: RBXScriptConnection? = nil
					watch = input.Changed:Connect(function()
						if ended() then
							stopAimRepeat(commandIndex)
							local connection = watch
							if connection then
								connection:Disconnect()
							end
						end
					end)
				end)
				button.InputEnded:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if
						kind == Enum.UserInputType.MouseButton1
						or kind == Enum.UserInputType.Touch
					then
						stopAimRepeat(commandIndex)
					end
				end)
			else
				button.Activated:Connect(function()
					fireCannonCommand(commandIndex)
				end)
			end
		else
			warn("ShipHud: CannonPanel has no button named " .. row.Button)
		end
	end
end

-- The fight's HUD parts, found once (the ScreenGui is cloned whole).
local function findCannonHud()
	local function child(parent: Instance?, name: string): GuiObject?
		local found = if parent then parent:FindFirstChild(name, true) else nil
		return if found and found:IsA("GuiObject") then found else nil
	end
	local panel = child(hud, "CannonPanel")
	local gauge = child(hud, "HullGauge")
	_cannon.panel = panel
	_cannon.pitchMarker = child(panel, "PitchMarker")
	_cannon.yawMarker = child(panel, "YawMarker")
	_cannon.reloadFill = child(panel, "ReloadFill")
	_cannon.hullGauge = gauge
	_cannon.hullFill = child(gauge, "HullFill")
	_cannon.waterFill = child(gauge, "WaterFill")
	if panel then
		wireCannonButtons(panel)
	else
		warn("ShipHud: no CannonPanel; the cannons have no controls")
	end
	if gauge == nil then
		warn("ShipHud: no HullGauge; the hull has no gauge")
	end
end

-- Rescue -----------------------------------------------------------------------------------------

-- The server's rule: not aboard, and a long swim or far from the ship (BoardingService). [M2]
-- Hidden at a cannon, and while your ship is Sinking (the server refuses the rescue then).
local function returnButtonWanted(): boolean
	local ship = _ownShip
	if ship == nil or localPlayer:GetAttribute("AtHelm") == true or atCannon() then
		return false
	end
	if ship:GetAttribute("Sinking") == true then
		return false
	end
	local boarding = Balance.Boarding
	if numberAttribute(localPlayer, "InWaterSeconds") >= boarding.ReturnInWaterSeconds then
		return true
	end
	if isAboardOwnShip() then
		return false
	end
	local root = characterRoot()
	local hullRoot = hullRootOf(ship)
	return root ~= nil
		and hullRoot ~= nil
		and (root.Position - hullRoot.Position).Magnitude > boarding.ReturnMinDistance
end

-- OwnerOnly prompt filter ------------------------------------------------------------------------

-- [M2] The cosmetic conditions (the server refuses on its own in every handler): AfterTutorial hides
-- a prompt until your TutorialComplete, WhenLeaking unless your ship holds water, InSparringOnly
-- unless your ship is in the cannon zone (_cannon.fireZone: SparringWaters in Harbor mode, and
-- [cycle 14] outside every SafeZone in OpenSea, from your ship's InSafeZone).
local function conditionsAllow(prompt: ProximityPrompt): boolean
	if
		prompt:GetAttribute(CANNON.AfterTutorialAttribute) == true
		and localPlayer:GetAttribute("TutorialComplete") ~= true
	then
		return false
	end
	if prompt:GetAttribute(CANNON.WhenLeakingAttribute) == true and not _cannon.leaking then
		return false
	end
	if prompt:GetAttribute(CANNON.InSparringOnlyAttribute) == true and not _cannon.fireZone then
		return false
	end
	return _cargo.promptAllows(prompt) -- [M4] the carry, bank, ashore, landing and owner filters
end

-- Unflagged prompts always show. A flagged berth prompt shows only at your ship's berth; a flagged
-- ship prompt only on your ship (or your crew's ship, [M5] CrewShipId). [M2] Any prompt must also
-- pass its filter conditions, and no flagged prompt shows while the ship it serves is Sinking: the
-- server refuses every one of them then (Helm, Climb, Board, Cannon, Repair and Bail).
local function promptAllowed(prompt: ProximityPrompt): boolean
	if not conditionsAllow(prompt) then
		return false
	end
	if prompt:GetAttribute(OWNER_ONLY_ATTRIBUTE) ~= true then
		return true
	end
	local holder = prompt.Parent
	if holder and holder:IsA("BasePart") and CollectionService:HasTag(holder, BERTH_TAG) then
		local ownShip = _ownShip
		local berthIndex = holder:GetAttribute("BerthIndex")
		return ownShip ~= nil
			and ownShip:GetAttribute("Sinking") ~= true
			and typeof(berthIndex) == "number"
			and ownShip:GetAttribute("BerthIndex") == berthIndex
	end
	local holderShip = VoxelParts.shipOf(holder)
	if holderShip == nil then
		return true -- flagged, but neither a ship nor a berth prompt: nothing to filter
	end
	if holderShip:GetAttribute("Sinking") == true then
		return false -- [M2] a settling hull: every server handler refuses
	end
	local shipId = holderShip:GetAttribute("ShipId")
	if typeof(shipId) ~= "string" then
		return false
	end
	return shipId == commandedShipId() -- [cycle 19] your ship, or your crew's while you serve (your laid-up ship's prompts hide)
end

-- Only prompts this filter disabled are ever re-enabled here.
local function applyFilter(prompt: ProximityPrompt)
	if promptAllowed(prompt) then
		if _hiddenPrompts[prompt] then
			_hiddenPrompts[prompt] = nil
			prompt.Enabled = true
		end
	elseif prompt.Enabled then
		_hiddenPrompts[prompt] = true
		prompt.Enabled = false
	end
end

local function forgetPrompt(prompt: ProximityPrompt)
	local connection = _trackedPrompts[prompt]
	if connection then
		connection:Disconnect()
	end
	_trackedPrompts[prompt] = nil
	_hiddenPrompts[prompt] = nil
	_shownPrompts[prompt] = nil
end

local function watchPrompt(prompt: ProximityPrompt)
	if _trackedPrompts[prompt] == nil then
		_trackedPrompts[prompt] = prompt.AncestryChanged:Connect(function()
			if not prompt:IsDescendantOf(workspace) then
				forgetPrompt(prompt) -- streamed out or destroyed
			end
		end)
	end
	applyFilter(prompt)
end

-- A prompt is filtered when it carries OwnerOnly or [M2] [M4] one of the filter conditions.
local function considerPrompt(instance: Instance)
	if
		instance:IsA("ProximityPrompt")
		and (
			instance:GetAttribute(OWNER_ONLY_ATTRIBUTE) == true
			or instance:GetAttribute(CANNON.AfterTutorialAttribute) == true
			or instance:GetAttribute(CANNON.WhenLeakingAttribute) == true
			or instance:GetAttribute(CANNON.InSparringOnlyAttribute) == true
			or _cargo.filtered(instance)
		)
	then
		watchPrompt(instance)
	end
end

local function scanPrompts(root: Instance)
	for _, descendant in root:GetDescendants() do
		considerPrompt(descendant)
	end
end

local function refilterAll()
	for prompt in _trackedPrompts do
		applyFilter(prompt)
	end
end

-- ActionButton -----------------------------------------------------------------------------------

local function promptPosition(prompt: ProximityPrompt): Vector3?
	local holder = prompt.Parent
	if holder == nil then
		return nil
	elseif holder:IsA("BasePart") then
		return holder.Position
	elseif holder:IsA("Attachment") then
		return holder.WorldPosition
	elseif holder:IsA("Model") then
		return holder:GetPivot().Position
	end
	return nil
end

local function nearestShownPrompt(): ProximityPrompt?
	local root = characterRoot()
	if root == nil then
		return nil
	end
	local nearest: ProximityPrompt? = nil
	local nearestDistance = math.huge
	for prompt in _shownPrompts do
		local position = if prompt.Enabled and prompt:IsDescendantOf(workspace)
			then promptPosition(prompt)
			else nil
		if position == nil then
			_shownPrompts[prompt] = nil
		else
			local distance = (position - root.Position).Magnitude
			if distance < nearestDistance then
				nearest = prompt
				nearestDistance = distance
			end
		end
	end
	return nearest
end

local function refreshActionButton()
	-- Hidden at the helm and [M2] at a cannon.
	local prompt = if localPlayer:GetAttribute("AtHelm") == true or atCannon()
		then nil
		else nearestShownPrompt()
	local changed = prompt ~= _actionPrompt
	_actionPrompt = prompt
	local visible = prompt ~= nil and not _shipwright.open -- [M3] hidden under the Shipwright
	if actionButton.Visible ~= visible then
		actionButton.Visible = visible
	end
	if prompt and actionButton.Text ~= prompt.ActionText then
		actionButton.Text = prompt.ActionText
	end
	if changed then
		refreshGuide() -- the guide's Board, Climb and Helm cues follow this prompt
	end
end

local function onActionActivated()
	local prompt = _actionPrompt
	if prompt == nil or _actionHolding then
		return
	end
	_actionHolding = true
	local began = pcall(prompt.InputHoldBegin, prompt)
	if not began then
		_actionHolding = false
		return
	end
	task.delay(prompt.HoldDuration + Balance.Ui.ActionHoldPad, function()
		if prompt.Parent then
			pcall(prompt.InputHoldEnd, prompt)
		end
		_actionHolding = false
	end)
end

local function onPromptShown(prompt: ProximityPrompt)
	considerPrompt(prompt) -- prompts that streamed in late are filtered as they show
	if prompt.Enabled then
		_shownPrompts[prompt] = true
	end
	refreshActionButton()
end

local function onPromptHidden(prompt: ProximityPrompt)
	_shownPrompts[prompt] = nil
	refreshActionButton()
end

-- Own ship ---------------------------------------------------------------------------------------

local function refreshMarker()
	local ship = _ownShip
	local mastFlag = if ship then ship:FindFirstChild("MastFlag") else nil
	if mastFlag and mastFlag:IsA("BasePart") then
		if ownShipMarker.Adornee ~= mastFlag then
			ownShipMarker.Adornee = mastFlag
		end
		-- [M2] Never invite a swimmer to a hull that is settling away. [M4] On the isle, looking for
		-- a chest, the chest beacons lead instead.
		ownShipMarker.Enabled = not isAboardOwnShip()
			and not _guideActive
			and ship ~= nil
			and ship:GetAttribute("Sinking") ~= true
			and not _cargo.hideFinder()
	else
		ownShipMarker.Adornee = nil
		ownShipMarker.Enabled = false
	end
end

local function onOwnShipAttribute(name: string)
	if name == "SailNotch" or name == "RudderNotch" then
		refreshGauges()
	elseif
		name == "HeadingDeg"
		or name == "Speed"
		or name == "NextGateRelDeg"
		or name == CARGO.CompassTargetAttribute -- [M4] the treasure compass target
	then
		refreshCompass()
	elseif name == "BerthIndex" then
		refilterAll()
	elseif name == "HullHealth" or name == "MaxHealth" or name == "WaterLevel" then
		refreshHullGauge() -- [M2]
		local ship = _ownShip
		local leaking = ship ~= nil and numberAttribute(ship, "WaterLevel") > 0
		if leaking ~= _cannon.leaking then
			_cannon.leaking = leaking -- the WhenLeaking edge: refilter only when it flips
			refilterAll()
		end
	elseif name == "Sinking" then
		refreshMarker() -- [M2]
		refilterAll() -- [M2] a settling hull's prompts hide (the server refuses them)
	elseif name == CARGO.CargoCountAttribute then
		_cargo.refreshCargo() -- [M4]
		refilterAll() -- the WhenBankable and WhenAshore edge
		refreshMarker() -- [review c11 #2] the finder's StowChest test reads CargoCount
	elseif name == CARGO.CargoValueAttribute then
		_cargo.refreshCargo() -- [M4]
	elseif name == CARGO.MooredAtAttribute then
		refilterAll() -- [M4] WhenBankable, WhenAshore and WhenMooredAt follow the landing
		refreshMarker()
	end
end

local function setOwnShip(ship: Model?)
	if _ownShip == ship then
		return
	end
	for _, connection in _ownShipConnections do
		connection:Disconnect()
	end
	table.clear(_ownShipConnections)
	_ownShip = ship
	if ship then
		table.insert(_ownShipConnections, ship.AttributeChanged:Connect(onOwnShipAttribute))
		task.spawn(function()
			ship:WaitForChild("MastFlag")
			if _ownShip == ship then
				refreshMarker()
			end
		end)
	end
	_cannon.leaking = ship ~= nil and numberAttribute(ship, "WaterLevel") > 0 -- [M2]
	refilterAll()
	refreshGauges()
	refreshCompass()
	refreshMarker()
	refreshHullGauge()
	_cargo.refreshCargo() -- [M4] a respawned ship brings its rack back
end

local function onShipAdded(instance: Instance)
	if instance:IsA("Model") then
		if _shipPromptWatch[instance] == nil then
			_shipPromptWatch[instance] = instance.DescendantAdded:Connect(considerPrompt)
		end
		scanPrompts(instance)
		-- [cycle 19] the commanded ship by its ShipId (Ship_<UserId> iff OwnerUserId is yours: ShipRegistry sets
		-- both before parenting)
		if instance:GetAttribute("ShipId") == commandedShipId() then
			setOwnShip(instance)
		end
	end
end

local function onShipRemoved(instance: Instance)
	if instance:IsA("Model") then
		local watch = _shipPromptWatch[instance]
		if watch then
			watch:Disconnect()
			_shipPromptWatch[instance] = nil
		end
		if _ownShip == instance then
			setOwnShip(nil)
		end
	end
end

local function onBerthAdded(instance: Instance)
	scanPrompts(instance) -- the BoardPrompt is a child of the Berth-tagged Bollard
end

local function onPlayerAttribute(name: string)
	if name == "TutorialStep" then
		refreshTutorial()
	elseif name == "TutorialComplete" then
		refreshTutorial()
		refreshCompass()
		refilterAll() -- [M2] the AfterTutorial edge
	elseif name == "FightStep" or name == "FightComplete" then
		if name == "FightComplete" then
			-- [M4] A live FightComplete (the data already loaded) shows the fight's 5/5 row before
			-- the treasure chain's; WhenAshore waits for FightComplete.
			if localPlayer:GetAttribute("FightComplete") == true and dataLoaded() then
				_cargo.liveFight = true
			end
			refilterAll()
		end
		refreshTutorial() -- [M2] the fight chain's row
		refreshCompass()
	elseif name == CARGO.TreasureStepAttribute then
		refreshTutorial() -- [M4] the treasure chain's row
		refreshMarker()
	elseif name == CARGO.TreasureCompleteAttribute then
		if localPlayer:GetAttribute(CARGO.TreasureCompleteAttribute) == true and dataLoaded() then
			_cargo.liveTreasure = true -- [M4] a live TreasureComplete shows its last row, then hides
		end
		refreshTutorial()
		refilterAll() -- [cycle 12] the AfterTreasure edge
	elseif name == CARGO.CarryingAttribute then
		refilterAll() -- [M4] the WhenCarrying, WhenEmptyHanded, WhenBankable and WhenAshore edge
		refreshMarker()
		_cargo.refreshCargo()
	elseif name == CARGO.DoubloonsAttribute then
		_cargo.refreshWallet() -- [M4]
	elseif name == "AtCannon" then
		refreshCannonPanel() -- [M2]
		refreshActionButton()
		refreshHullGauge()
		_cargo.refreshCargo() -- [M4] the drop button hides at a cannon
	elseif name == "AtHelm" then
		refreshHelm()
		refreshActionButton()
		_cargo.refreshCargo() -- [M4] and at the helm
	elseif name == "AboardShipId" then
		refreshCompass()
		refreshMarker()
	elseif name == "CourseComplete" then
		refreshCompass()
	elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then
		if name == "CrewShipId" then
			-- [cycle 19, M5d1] the commanded ship changed: follow it (nil until it streams in; onShipAdded then
			-- selects it). Never fires on a Harbor server.
			local commanded: Model? = nil
			for _, tagged in CollectionService:GetTagged(SHIP_TAG) do
				if tagged:IsA("Model") and tagged:GetAttribute("ShipId") == commandedShipId() then
					commanded = tagged
				end
			end
			setOwnShip(commanded)
		end
		refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge
	elseif name == "DataState" then
		-- [M3] The load gate, on every DataState change. Not loaded (at join, or Ready -> Loading on
		-- a DevHooks Rejoin): the panel hides. Loaded: it shows only while a chain runs, so a
		-- restored kid never sees 8/8 or 5/5 flash at join. [M4] The same for the treasure chain;
		-- the wallet follows DataState too.
		_cargo.onDataState()
		if not dataLoaded() then
			tutorialPanel.Visible = false
			return
		end
		if
			localPlayer:GetAttribute("TutorialComplete") ~= true
			or fightRunning()
			or _cargo.treasureRunning()
		then
			refreshTutorial()
		else
			tutorialPanel.Visible = false
		end
		refreshCompass()
	end
end

-- [M2] Your ship inside SparringWaters (flat distance), and [cycle 14] the InSparringOnly
-- filter's fireZone: either edge refreshes the GateArrow and refilters.
local function refreshInSparring()
	local ship = _ownShip
	local hullRoot = if ship then hullRootOf(ship) else nil
	local inSparring = false
	if hullRoot then
		local sparring = Balance.Sparring
		local offset = (hullRoot.Position - sparring.Center) * CANNON.Flat
		inSparring = offset.Magnitude <= sparring.RadiusStuds
	end
	-- [cycle 14, M5a] In OpenSea the cannon zone is anywhere outside every SafeZone (ShipController's
	-- InSafeZone, false only once written); in Harbor it stays SparringWaters.
	local mode = ReplicatedStorage:GetAttribute(CANNON.ServerModeAttribute)
	local fireZone = if mode == CANNON.OpenSeaMode
		then ship ~= nil and ship:GetAttribute(CANNON.InSafeZoneAttribute) == false
		else inSparring
	if inSparring ~= _cannon.inSparring or fireZone ~= _cannon.fireZone then
		_cannon.inSparring = inSparring
		_cannon.fireZone = fireZone
		refreshCompass()
		refilterAll()
	end
end

local function onHeartbeat()
	refreshActionButton() -- the nearest shown prompt changes as you walk
	-- [M3] Hidden under the Shipwright; [M4] hidden while carrying (the server refuses a carrier,
	-- and DropButton takes the slot).
	local wanted = returnButtonWanted()
		and not _shipwright.open
		and localPlayer:GetAttribute(CARGO.CarryingAttribute) ~= true
	if returnButton.Visible ~= wanted then
		returnButton.Visible = wanted
		refreshGuide() -- the guide points at the rescue while it shows
	end
	refreshInSparring() -- [M2]
	-- [cycle 17, bug #55] OpenSea: the nearest allowed prompt of your own ship's E group wins.
	if _cargo.refreshExclusive(promptAllowed, promptPosition) then
		refilterAll()
	end
	if _cannon.seatedCannon ~= nil or atCannon() then
		refreshCannonGauges(os.clock())
	end
	_cargo.tick(os.clock()) -- [M4] the wallet count-up
end

-- Ship finder bob (bug #6): MarkerArrow travels inside its billboard, so it reads at any distance.
-- It runs whether or not Balance.Guide.Enabled is set; reduced motion leaves the arrow at rest,
-- and a change of the setting mid-session starts or stops the bob.
local _finderBob: Tween? = nil

local function applyFinderBob()
	local bob = _finderBob
	if reducedMotionOn() then
		if bob then
			bob:Cancel()
			_finderBob = nil
		end
		markerArrow.Position = UDim2.fromScale(0, Balance.Ui.MarkerBobScale)
		return
	end
	if bob then
		return
	end
	local bobInfo = TweenInfo.new(
		Balance.Ui.MarkerBobSeconds,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		BOB_REPEAT_FOREVER,
		true
	)
	local tween = TweenService:Create(markerArrow, bobInfo, { Position = UDim2.fromScale(0, 0) })
	_finderBob = tween
	tween:Play()
end

-- The one ReducedMotionEnabled listener (cycle 6): the finder bob follows the setting, and turning
-- reduced motion on rests a running step-done pulse or toast slide at once.
local function applyReducedMotion()
	applyFinderBob()
	if reducedMotionOn() then
		restPulse()
		restToast()
	end
end

local function startFinderBob()
	local bobScale = Balance.Ui.MarkerBobScale
	markerArrow.Size = UDim2.fromScale(1, 1 - bobScale)
	markerArrow.Position = UDim2.fromScale(0, bobScale)
	applyFinderBob()
	pcall(function()
		GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(applyReducedMotion)
	end)
end

-- Loads and starts the guide. It runs deferred after every HUD wire, so a missing, throwing or
-- yielding GuideView never stops the HUD; the HUD refreshes the guide only once it has started.
local function startGuide(screenGui: ScreenGui)
	if not game:IsLoaded() then
		game.Loaded:Wait() -- the join snapshot is in, so GuideView's module check never races it
	end
	local view = loadGuideView(screenGui)
	if view == nil then
		return
	end
	local deps: GuideDeps = {
		hud = screenGui,
		getOwnShip = function(): Model?
			return _ownShip
		end,
		getActionPromptName = function(): string?
			local prompt = _actionPrompt
			return if prompt then prompt.Name else nil
		end,
		getRaisingUntil = function(): number
			return _raisingUntil
		end,
		onActiveChanged = function(active: boolean)
			_guideActive = active
			refreshMarker() -- one arrow at a time: the finder hides while a guide cue shows
		end,
		getActionPrompt = function()
			return _actionPrompt
		end,
	}
	local ok, err = pcall(view.start, deps)
	if not ok then
		warn(
			"ShipHud: GuideView failed to start; running without the tutorial guide: "
				.. tostring(err)
		)
		return
	end
	guideView = view
end

-- Wiring -----------------------------------------------------------------------------------------

for commandIndex, row in Content.HelmCommands do
	local button = helmPanel:FindFirstChild(row.Button, true)
	if button and button:IsA("GuiButton") then
		button.Activated:Connect(function()
			fireHelmCommand(commandIndex)
		end)
	else
		warn("ShipHud: HelmPanel has no button named " .. row.Button)
	end
end

findCannonHud() -- [M2] CannonPanel's buttons and the gauges
_cargo.wire() -- [M4] the wallet, the cargo label and the drop button

returnButton.Activated:Connect(function()
	Remotes.Ship_ReturnRequest:FireServer()
end)
actionButton.Activated:Connect(onActionActivated)
Remotes.Ui_Notify.OnClientEvent:Connect(onUiNotify)
localPlayer.AttributeChanged:Connect(onPlayerAttribute)
localPlayer.CharacterRemoving:Connect(function()
	unbindCannonKeys() -- [M2] the keys go with the character
end)
ProximityPromptService.PromptShown:Connect(onPromptShown)
ProximityPromptService.PromptHidden:Connect(onPromptHidden)
CollectionService:GetInstanceAddedSignal(BERTH_TAG):Connect(onBerthAdded)
CollectionService:GetInstanceAddedSignal(SHIP_TAG):Connect(onShipAdded)
CollectionService:GetInstanceRemovedSignal(SHIP_TAG):Connect(onShipRemoved)
-- [cycle 12] The ChartBoard and the dig mounds are scanned as they arrive (streamed in), so a filtered
-- prompt is hidden before it can show; PromptShown stays the fallback.
for _, tag in { CARGO.DigSpotTag, CARGO.ChartBoardTag, CARGO.VoyageBoardTag } do
	CollectionService:GetInstanceAddedSignal(tag):Connect(scanPrompts)
	for _, tagged in CollectionService:GetTagged(tag) do
		scanPrompts(tagged)
	end
end
RunService.Heartbeat:Connect(onHeartbeat)

for _, berth in CollectionService:GetTagged(BERTH_TAG) do
	onBerthAdded(berth)
end
for _, ship in CollectionService:GetTagged(SHIP_TAG) do
	onShipAdded(ship)
end
-- [M3] The load gate decides the first state too: when the data finished loading before this
-- script connected AttributeChanged (a slow join), no DataState change will arrive, and a plain
-- refreshTutorial() would show a restored kid 8/8 or 5/5 for Ui.ToastSeconds.
onPlayerAttribute("DataState")
refreshHelm()
refreshCannonPanel()
refreshHullGauge()
_cargo.refreshCargo() -- [M4]
refreshCompass()
refreshMarker()
refreshActionButton()
startFinderBob()
-- [M3] ShipwrightController owns ShipwrightGui.Enabled; this follows it. While the panel is open the
-- ActionButton, the ReturnButton and GuideLayer hide (this script is GuideLayer.Visible's only
-- writer; GuideView draws only its children). TutorialPanel, Toast, CompassBar and HullGauge stay.
task.spawn(function()
	local found = playerGui:WaitForChild("ShipwrightGui")
	if not found:IsA("ScreenGui") then
		warn("ShipHud: PlayerGui.ShipwrightGui is not a ScreenGui; the HUD ignores the Shipwright")
		return
	end
	local shipwrightGui = found :: ScreenGui
	_shipwright.gui = shipwrightGui
	local guideLayer = hud:FindFirstChild("GuideLayer")
	local function onShipwrightEnabled()
		_shipwright.open = shipwrightGui.Enabled
			or (_shipwright.crew ~= nil and (_shipwright.crew :: ScreenGui).Enabled)
		if guideLayer and guideLayer:IsA("GuiObject") then
			guideLayer.Visible = not _shipwright.open
		end
		refreshActionButton()
		_cargo.refreshCargo() -- [M4] the drop button hides under the Shipwright
	end
	shipwrightGui:GetPropertyChangedSignal("Enabled"):Connect(onShipwrightEnabled)
	onShipwrightEnabled()
	-- [cycle 15] CrewController owns CrewGui.Enabled; the same three hide while it is open.
	local crewFound = playerGui:WaitForChild("CrewGui")
	if crewFound:IsA("ScreenGui") then
		_shipwright.crew = crewFound :: ScreenGui
		crewFound:GetPropertyChangedSignal("Enabled"):Connect(onShipwrightEnabled)
		onShipwrightEnabled()
	end
end)
task.defer(startGuide, hud) -- last: the HUD above is fully wired whatever the guide does
