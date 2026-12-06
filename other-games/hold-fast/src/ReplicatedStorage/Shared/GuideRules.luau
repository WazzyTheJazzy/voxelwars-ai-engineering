--!strict
-- GuideRules: the pure rules of the M1 tutorial guide (cycle 5).
-- - resolve(snapshot): the one cue to show. Off, Wait, World (a "go here" marker over a named
--   target) or Button (a "press this" pointer on a named ShipHud button). The first match wins.
-- - rudderCoach, isOnScreen, edgePlacement, bounce: the numeric helpers GuideView draws with.
-- - ladderSide: the ladder a swimmer is sent to, held near the centre line (cycle 8).
-- - M2 (cycle 9): after the tutorial, resolve runs the fight chain (Content.FightSteps) the same
--   way; aimCoach names the aim button or FIRE, and cannonSide the cannon to man.
-- - M4 (cycle 11): after FightComplete, resolve runs the treasure chain (Content.TreasureSteps):
--   sail to the isle, anchor, go ashore for a chest, stow it at the hatch, sail home and bank.
-- - validate(): one line per config row or Balance.Guide key the guide cannot use.
-- It requires only Balance and Content and touches no service, instance or clock, so it can be
-- table-tested in Edit. It never decides progress: TutorialService does.

local Balance = require(script.Parent.Config.Balance)
local Content = require(script.Parent.Config.Content)

export type Snapshot = {
	step: number?, -- TutorialStep
	complete: boolean, -- TutorialComplete
	hasShip: boolean,
	hasCharacter: boolean,
	aboard: boolean, -- AboardShipId is your own ship
	atHelm: boolean,
	inWater: boolean,
	sawWater: boolean, -- InWater held Guide.OverboardLatchSeconds during the Overboard flow
	actionPrompt: string?, -- Name of the prompt the ActionButton mirrors
	returnShown: boolean, -- ShipHud.ReturnButton.Visible
	moored: boolean,
	onGangplank: boolean,
	anchorDown: boolean,
	raising: boolean, -- anchor down, inside the raise window after the AnchorRaising toast
	sailNotch: number,
	rudderNotch: number,
	pinned: boolean,
	pinTurn: string?, -- a HelmCommands Id (RudderLeft or RudderRight)
	stalled: boolean,
	courseDone: boolean,
	gateTarget: string, -- "LaneExit", a CourseGates Name, or "SparringBuoy" [M2]
	nearLadder: string, -- LadderPort or LadderStarboard
	jumpSide: string, -- JumpPort or JumpStarboard
	walkTarget: string, -- Capstan or BoardPoint
	hint: string?, -- a HelmCommands Id from rudderCoach
	-- [M2] The fight chain. A tutorial snapshot may leave these out: nil reads as false.
	fight: boolean?, -- the fight chain is running
	fightStep: number?, -- FightStep
	fightComplete: boolean?, -- FightComplete
	atCannon: boolean?, -- the AtCannon attribute
	inSparring: boolean?, -- your HullRoot inside SparringWaters
	sinking: boolean?, -- your ship's Sinking
	loaded: boolean?, -- the seated cannon's Loaded
	wrongCannon: boolean?, -- seated on the side that is not cannonTarget's
	actionOnTarget: boolean?, -- the ActionButton's CannonPrompt is cannonTarget's cannon
	aimHint: string?, -- a CannonCommands Id or "Fire" (aimCoach)
	cannonTarget: string?, -- CannonPort2 or CannonStarboard2 (cannonSide)
	-- [M4] The treasure chain. A tutorial or fight snapshot may leave these out.
	treasure: boolean?, -- the treasure chain is running
	treasureStep: number?, -- TreasureStep
	treasureComplete: boolean?, -- TreasureComplete
	carrying: boolean?, -- the Carrying attribute
	mooredAt: string?, -- your ship's MooredAt: "Isle", "Harbor" or ""
	landingInRange: string?, -- your ship's LandingInRange: "Isle", "Harbor" or ""
	cargoCount: number?, -- your ship's CargoCount
	bankable: boolean?, -- not carrying, moored in the harbor, with cargo on the rack
	-- [cycle 13 R1] within Guide.IsleNearStuds (flat) of Landing.IsleMoorPoint; nil reads as near
	nearIsle: boolean?,
}

export type Cue = { kind: string, target: string?, button: string? }

local KIND_OFF = "Off"
local KIND_WAIT = "Wait"
local KIND_WORLD = "World"
local KIND_BUTTON = "Button"

local FLOW_BOARD = "Board"
local FLOW_HELM = "Helm"
local FLOW_SAIL = "Sail"
local FLOW_STEER = "Steer"
local FLOW_WALK = "Walk"
local FLOW_ANCHOR = "Anchor"
local FLOW_OVERBOARD = "Overboard"
local FLOW_SPAR = "Spar" -- [M2] sail into SparringWaters
local FLOW_CANNON = "Cannon" -- [M2] man a cannon
local FLOW_FIRE = "Fire" -- [M2] aim and fire
local FLOW_ISLE = "Isle" -- [M4] sail to Treasure Isle
local FLOW_CHEST = "Chest" -- [M4] go ashore and pick up a chest
local FLOW_STOW = "Stow" -- [M4] carry it aboard and stow it at the hatch
local FLOW_HOME = "Home" -- [M4] sail home and anchor in the harbor
local FLOW_BANK = "Bank" -- [M4] bank the rack at the hatch

local ACTION_BUTTON = "ActionButton"
local RETURN_BUTTON = "ReturnButton"
local BOARD_PROMPT = "BoardPrompt"
local CLIMB_PROMPT = "ClimbPrompt"
local HELM_PROMPT = "HelmPrompt"
local TARGET_GANGPLANK = "Gangplank"
local TARGET_BOARD_POINT = "BoardPoint"
local TARGET_HELM_PEDESTAL = "HelmPedestal"
local TARGET_LADDER_PORT = "LadderPort"
local TARGET_LADDER_STARBOARD = "LadderStarboard"
local COMMAND_ANCHOR = "AnchorToggle"
local COMMAND_SAIL_UP = "SailUp"
local COMMAND_RUDDER_LEFT = "RudderLeft"
local COMMAND_RUDDER_RIGHT = "RudderRight"
local COMMAND_RUDDER_CENTER = "RudderCenter"
local COMMAND_LEAVE_HELM = "LeaveHelm"
local GLYPH_MARKER = "Marker"
local GLYPH_EDGE = "Edge"
-- [M2] The fight chain's prompt, buttons, cannon targets and aim commands.
local CANNON_PROMPT = "CannonPrompt"
local LEAVE_CANNON_BUTTON = "LeaveCannonButton"
local FIRE_BUTTON = "FireButton"
local AIM_FIRE = "Fire" -- aimCoach's answer when the aim is good
local AIM_LEFT = "AimLeft"
local AIM_RIGHT = "AimRight"
local AIM_UP = "AimUp"
local AIM_DOWN = "AimDown"
local TARGET_CANNON_PORT = "CannonPort2"
local TARGET_CANNON_STARBOARD = "CannonStarboard2"
local FIGHT_ANCHOR_STEP = 2 -- FightSteps row 2 (AnchorSpar): drop anchor in the zone
local FIGHT_MAN_STEP = 3 -- FightSteps row 3 (ManCannon): seated means wait for the server
local LIMIT_SLACK_DEG = 0.01 -- an aim this close to a cannon limit counts as at it
-- [M4] The treasure chain's prompts, targets and landings (BoardingService writes MooredAt and
-- LandingInRange with these landing Ids).
local ASHORE_PROMPT = "AshorePrompt"
local PICKUP_PROMPT = "PickupPrompt"
local STOW_PROMPT = "StowPrompt"
local BANK_PROMPT = "BankPrompt"
local TARGET_HOLD_HATCH = "HoldHatch"
local TARGET_ISLE_LANDING = "IsleLanding" -- GuideView draws it at the IsleLanding bollard
local LANDING_ISLE = "Isle"
local LANDING_HARBOR = "Harbor"

local CENTER = 0.5 -- GuideLayer scale: the screen centre; edgePlacement's ray points away from it
local QUARTER_TURN_DEG = 90
local HALF_TURN_DEG = 180
local FULL_TURN_DEG = 360
local EPSILON = 1e-9

-- R: the radius of the circle a ship sails holding the rudder hard over (full sail speed over the
-- full turn rate; ShipMath.turnRate scales the rate with speed, so R holds at any speed from
-- MinTurnFactor x top speed). At half rudder the circle is twice as wide. A gate inside a circle
-- never comes dead ahead while that notch is held.
local HARD_TURN_RADIUS = Balance.Ship.SailSpeeds[#Balance.Ship.SailSpeeds]
	/ math.rad(Balance.Ship.MaxTurnDegPerSec)
local HARD_TURN_DIAMETER = 2 * HARD_TURN_RADIUS
local HALF_RUDDER_CIRCLE_SCALE = 2 -- the half-rudder circle is twice the hard-turn one

local FLOWS: { string } = {
	FLOW_BOARD,
	FLOW_HELM,
	FLOW_SAIL,
	FLOW_STEER,
	FLOW_WALK,
	FLOW_ANCHOR,
	FLOW_OVERBOARD,
	FLOW_SPAR,
	FLOW_CANNON,
	FLOW_FIRE,
	FLOW_ISLE,
	FLOW_CHEST,
	FLOW_STOW,
	FLOW_HOME,
	FLOW_BANK,
}

local FLOW_SET: { [string]: boolean } = {}
for _, flow in FLOWS do
	FLOW_SET[flow] = true
end

-- Every Balance.Guide key GuideRules or GuideView reads; validate() names each missing one.
local REQUIRED_GUIDE_KEYS: { string } = {
	"Enabled",
	"RefreshHz",
	"AttributeHz",
	"MarkerLiftStuds",
	"WaterMarkerLiftStuds",
	"GateMarkerLiftStuds",
	"GateFallbackLeadStuds",
	"GateHideStuds",
	"JumpOutStuds",
	"JumpAftStuds",
	"PierAvoidStuds",
	"ArriveStuds",
	"MarkerHideStuds",
	"StalledSeconds",
	"OverboardLatchSeconds",
	"PinSpeed",
	"PinSeconds",
	"PinClearSpeed",
	"PinBuoyStuds",
	"SteerTurnDeg",
	"SteerCenterDeg",
	"HintHoldSeconds",
	"RaiseSlackSeconds",
	"NearClipStuds",
	"SideHysteresisStuds",
	"OnScreenMargin",
	"OnScreenHysteresis",
	"EdgeMinX",
	"EdgeMaxX",
	"EdgeMinY",
	"EdgeMaxY",
	"EdgeNotchMaxX",
	"EdgeNotchMaxY",
	"EdgeBehindY",
	"EdgeKeepOutTopY",
	"EdgeKeepOutBottomY",
	"BobScale",
	"BobPeriodSeconds",
	"EdgeNudgeScale",
	"PointerScale",
	"PointerGapScale",
	"PointerBobScale",
	"HaloStrokeMinPx",
	"HaloStrokeMaxPx",
	"HaloPulseSeconds",
	"ShowKeyCaps",
	"Trail", -- the ground trail's sub-table (cycle 7); GuideTrailRules.validate checks its keys
	"FightEnabled", -- [M2] the fight chain's kill switch
	"AimYawToleranceDeg", -- [M2] aimCoach
	"AimPitchToleranceDeg",
	"TreasureEnabled", -- [M4] the treasure chain's kill switch
	"IsleNearStuds", -- [cycle 13 R1] GuideView's nearIsle
}

local OFF_CUE: Cue = table.freeze({ kind = KIND_OFF })
local WAIT_CUE: Cue = table.freeze({ kind = KIND_WAIT })

local GuideRules = {}

GuideRules.FLOWS = table.freeze(FLOWS)
GuideRules.Kind = table.freeze({
	Off = KIND_OFF,
	Wait = KIND_WAIT,
	World = KIND_WORLD,
	Button = KIND_BUTTON,
})

local function worldCue(target: string): Cue
	return { kind = KIND_WORLD, target = target }
end

local function buttonCue(button: string): Cue
	return { kind = KIND_BUTTON, button = button }
end

-- A HelmCommands Id maps to its row's Button, then [M2] a CannonCommands Id (the two tables share
-- no Id); an unknown Id shows nothing.
local function commandCue(commandId: string): Cue
	local index = Content.HelmCommandIndex[commandId]
	local row = if index then Content.HelmCommands[index] else nil
	if row ~= nil then
		return buttonCue(row.Button)
	end
	local cannonIndex = Content.CannonCommandIndex[commandId]
	local cannonRow = if cannonIndex then Content.CannonCommands[cannonIndex] else nil
	if cannonRow ~= nil then
		return buttonCue(cannonRow.Button)
	end
	return WAIT_CUE
end

-- False for NaN and for ±infinity.
local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isStepIndex(step: number?): boolean
	return step ~= nil
		and step == math.floor(step) -- also false for NaN
		and step >= 1
		and step <= #Content.TutorialSteps
end

-- Off the ship: prompts first, then the rescue, then the ladder, then the gangplank. A shown
-- BoardPrompt counts only while the ship is moored (BoardingService refuses Board farther than
-- Boarding.MooredMaxDistance from the berth); a ClimbPrompt counts at any time.
local function resolveOffShip(s: Snapshot): Cue
	local prompt = s.actionPrompt
	if prompt == CLIMB_PROMPT or (prompt == BOARD_PROMPT and s.moored) then
		return buttonCue(ACTION_BUTTON)
	end
	if s.returnShown then
		return buttonCue(RETURN_BUTTON)
	end
	if s.inWater or not s.moored then
		return worldCue(s.nearLadder)
	end
	return worldCue(if s.onGangplank then TARGET_BOARD_POINT else TARGET_GANGPLANK)
end

-- Seated at the helm: sail prep (anchor, then sail) before any steering cue.
local function resolveAtHelm(s: Snapshot, flow: string): Cue
	if flow == FLOW_BOARD or flow == FLOW_HELM then
		return WAIT_CUE
	end
	if flow == FLOW_OVERBOARD then
		return commandCue(COMMAND_LEAVE_HELM)
	end
	if flow == FLOW_ANCHOR then
		return if s.anchorDown then WAIT_CUE else commandCue(COMMAND_ANCHOR)
	end
	if s.anchorDown and not s.raising then
		return commandCue(COMMAND_ANCHOR)
	end
	if s.sailNotch < 1 then
		return commandCue(COMMAND_SAIL_UP)
	end
	if s.anchorDown then
		return WAIT_CUE -- the anchor is rising
	end
	if flow == FLOW_SAIL then
		return WAIT_CUE
	end
	if flow == FLOW_STEER and s.courseDone then
		return WAIT_CUE
	end
	if s.pinned then
		-- The steering chunk's recovery: hold the turn away until the hull moves again. With the
		-- rudder already hard over that way (no pinTurn) show nothing, never a centre or a counter
		-- turn that would undo the recovery.
		local pinTurn = s.pinTurn
		return if pinTurn ~= nil then commandCue(pinTurn) else WAIT_CUE
	end
	if flow == FLOW_WALK then
		return commandCue(if s.rudderNotch ~= 0 then COMMAND_RUDDER_CENTER else COMMAND_LEAVE_HELM)
	end
	local hint = s.hint
	if hint ~= nil then
		return commandCue(hint)
	end
	return worldCue(s.gateTarget)
end

-- Aboard and standing on the deck.
local function resolveStanding(s: Snapshot, flow: string): Cue
	if flow == FLOW_BOARD then
		return WAIT_CUE
	end
	if flow == FLOW_OVERBOARD then
		return if s.sawWater then WAIT_CUE else worldCue(s.jumpSide)
	end
	if flow == FLOW_ANCHOR and s.anchorDown then
		return WAIT_CUE
	end
	if flow == FLOW_STEER and s.courseDone then
		return WAIT_CUE
	end
	local sailing = not s.anchorDown and s.sailNotch >= 1
	if flow == FLOW_WALK and sailing and not s.stalled then
		return worldCue(s.walkTarget)
	end
	if s.actionPrompt == HELM_PROMPT then
		return buttonCue(ACTION_BUTTON)
	end
	return worldCue(TARGET_HELM_PEDESTAL)
end

-- [M2] The fight chain's step: an integer in 1..#FightSteps.
local function isFightStepIndex(step: number?): boolean
	return step ~= nil and step == math.floor(step) and step >= 1 and step <= #Content.FightSteps
end

-- [M2] Seated at a cannon: leave it when it cannot help yet (outside the zone, anchor up, or before
-- the chain reaches it), wait for the server at the ManCannon step, leave the wrong side's cannon,
-- wait while it loads, then the aim button or FIRE.
local function resolveAtCannon(s: Snapshot, fightStep: number): Cue
	if not s.inSparring or not s.anchorDown or fightStep <= FIGHT_ANCHOR_STEP then
		return buttonCue(LEAVE_CANNON_BUTTON)
	end
	if fightStep == FIGHT_MAN_STEP then
		return WAIT_CUE
	end
	if s.wrongCannon then
		return buttonCue(LEAVE_CANNON_BUTTON)
	end
	if not s.loaded then
		return WAIT_CUE
	end
	local aimHint = s.aimHint
	if aimHint == AIM_FIRE then
		return buttonCue(FIRE_BUTTON)
	elseif aimHint ~= nil then
		return commandCue(aimHint)
	end
	return WAIT_CUE
end

-- [M4] The treasure chain's step: an integer in 1..#TreasureSteps.
local function isTreasureStepIndex(step: number?): boolean
	return step ~= nil and step == math.floor(step) and step >= 1 and step <= #Content.TreasureSteps
end

-- [M4] The ActionButton's prompt serves this step's flow: the helm for the sailing flows, going
-- ashore or a chest for Chest, the hatch (or boarding while carrying) for Stow, the bank for Bank.
local function treasurePromptServes(s: Snapshot, flow: string): boolean
	local prompt = s.actionPrompt
	if prompt == nil then
		return false
	end
	if flow == FLOW_ISLE or flow == FLOW_ANCHOR or flow == FLOW_HOME then
		return prompt == HELM_PROMPT
	elseif flow == FLOW_CHEST then
		return prompt == ASHORE_PROMPT or prompt == PICKUP_PROMPT
	elseif flow == FLOW_STOW then
		-- [review c11 r2 #1, cycle 13 bug #36] A BoardPrompt serves a carrier only where
		-- BoardingService boards one: a berth while moored there, or the IsleLanding bollard
		-- (shown only while moored at the isle).
		return prompt == STOW_PROMPT
			or (
				s.carrying == true
				and (
					prompt == CLIMB_PROMPT
					or (prompt == BOARD_PROMPT and (s.moored or s.mooredAt == LANDING_ISLE))
				)
			)
	elseif flow == FLOW_BANK then
		return prompt == BANK_PROMPT
	end
	return false
end

-- [M4] Seated at the helm in the treasure chain: leave it (anchored) to go ashore, stow or bank; at
-- the landing the step wants, anchor once it is in range, then leave; else sail prep, and the
-- compass arrow shows the way.
local function resolveTreasureAtHelm(s: Snapshot, flow: string): Cue
	if
		flow == FLOW_CHEST
		or flow == FLOW_STOW
		or (flow == FLOW_BANK and s.mooredAt == LANDING_HARBOR)
	then
		return commandCue(if s.anchorDown then COMMAND_LEAVE_HELM else COMMAND_ANCHOR)
	end
	local wanted = if flow == FLOW_ISLE or flow == FLOW_ANCHOR then LANDING_ISLE else LANDING_HARBOR
	if s.landingInRange == wanted then
		return commandCue(if s.anchorDown then COMMAND_LEAVE_HELM else COMMAND_ANCHOR)
	end
	if s.anchorDown and not s.raising then
		return commandCue(COMMAND_ANCHOR)
	end
	if s.sailNotch < 1 then
		return commandCue(COMMAND_SAIL_UP)
	end
	return WAIT_CUE
end

-- [M4] After FightComplete: the treasure chain, the first match wins. It never shows while
-- Guide.Enabled or Guide.TreasureEnabled is off, outside TreasureSteps, or once TreasureComplete.
local function resolveTreasure(s: Snapshot): Cue
	local treasureStep = s.treasureStep
	if
		not Balance.Guide.TreasureEnabled
		or treasureStep == nil
		or not isTreasureStepIndex(treasureStep)
		or s.treasureComplete == true
	then
		return OFF_CUE
	end
	if not s.hasShip or not s.hasCharacter or s.sinking == true then
		return WAIT_CUE
	end
	local flow = Content.TreasureSteps[treasureStep].Guide
	if not FLOW_SET[flow] then
		return OFF_CUE -- validate() names the row
	end
	-- [U1] A step whose precondition the kid undid is guided as the step that restores it; the step
	-- itself never goes back. No chest in hand or on the rack: Stow is guided as Chest, and Chest
	-- while your ship is not moored at the isle as Isle (CourseService points "Isle" on this test).
	-- [review c11 #1] A chest in hand is guided as Stow at every step: the helm refuses a carrier
	-- (HelmPrompt is WhenEmptyHanded), and ashore the IsleLanding bollard boards a carrier with no
	-- swim. So a second chest at steps 5-6 is taken to the hatch: never to the helm, and never to the
	-- ladder from land while the isle bollard can board you (cycle 13, bug #36).
	local carrying = s.carrying == true
	local noChest = not carrying and (s.cargoCount or 0) < 1
	if carrying then
		flow = FLOW_STOW
	elseif flow == FLOW_STOW and noChest then
		flow = FLOW_CHEST
	end
	if flow == FLOW_CHEST and noChest and s.mooredAt ~= LANDING_ISLE then
		flow = FLOW_ISLE
	end
	if treasurePromptServes(s, flow) then
		return buttonCue(ACTION_BUTTON)
	end
	if s.atHelm then
		return resolveTreasureAtHelm(s, flow)
	end
	if s.aboard then
		-- Standing, or seated at a cannon: this chain never branches on atCannon.
		if flow == FLOW_CHEST then
			return worldCue(
				if s.mooredAt == LANDING_ISLE then TARGET_HOLD_HATCH else TARGET_HELM_PEDESTAL
			)
		elseif flow == FLOW_STOW then
			return if carrying then worldCue(TARGET_HOLD_HATCH) else WAIT_CUE
		elseif flow == FLOW_BANK and s.bankable == true then
			return worldCue(TARGET_HOLD_HATCH)
		end
		return worldCue(TARGET_HELM_PEDESTAL)
	end
	-- Off the ship. Looking for a chest on land, the chest beacons and prompts lead.
	if flow == FLOW_CHEST then
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), a shown
		-- ReturnButton boards you: before the ladder, in resolveOffShip's order. On the isle it
		-- would skip the chest, so there the beacons lead and a swimmer is sent to the ladder.
		if s.returnShown and s.nearIsle == false then
			return buttonCue(RETURN_BUTTON)
		end
		return if s.inWater then worldCue(s.nearLadder) else WAIT_CUE
	end
	-- [review c11 r2 #1, cycle 13 bug #36] A carrier on land beside a ship moored at the isle
	-- walks to the IsleLanding bollard. Anywhere else a carrier is guided back aboard as anyone
	-- off the ship is: the ladder from the water or beside an unmoored ship, the gangplank and a
	-- berth's Board at a harbor mooring.
	if flow == FLOW_STOW and carrying and not s.inWater and s.mooredAt == LANDING_ISLE then
		return worldCue(TARGET_ISLE_LANDING)
	end
	return resolveOffShip(s)
end

-- [M2] After the tutorial: the fight chain, the first match wins. It never shows while Guide.Enabled
-- or Guide.FightEnabled is off, or outside FightSteps. [M4] Once FightComplete, the treasure chain
-- answers instead (a restored FightStep is #FightSteps + 1, which the step test would turn Off),
-- and only Guide.TreasureEnabled switches it off.
local function resolveFight(s: Snapshot): Cue
	if s.fightComplete == true then
		return resolveTreasure(s)
	end
	local fightStep = s.fightStep
	if not Balance.Guide.FightEnabled or fightStep == nil or not isFightStepIndex(fightStep) then
		return OFF_CUE
	end
	if not s.hasShip or not s.hasCharacter or s.sinking == true then
		return WAIT_CUE
	end
	if s.atCannon == true then
		return resolveAtCannon(s, fightStep)
	end
	local flow = if s.inSparring ~= true
		then FLOW_SPAR
		elseif fightStep == FIGHT_ANCHOR_STEP or not s.anchorDown then FLOW_ANCHOR
		else Content.FightSteps[fightStep].Guide
	if not FLOW_SET[flow] then
		return OFF_CUE -- validate() names the row
	end
	if not s.aboard and not s.atHelm then
		return resolveOffShip(s)
	end
	if s.atHelm then
		if flow == FLOW_CANNON or flow == FLOW_FIRE then
			return commandCue(COMMAND_LEAVE_HELM)
		end
		return resolveAtHelm(s, flow) -- Spar: sail prep, the pin, the coach, then the buoy
	end
	if flow == FLOW_CANNON or flow == FLOW_FIRE then
		-- The ActionButton mirrors the nearest prompt on either side: cue it only for the target's
		-- cannon, or a player placed beside the wrong seat would be sent straight back into it.
		if s.actionPrompt == CANNON_PROMPT and s.actionOnTarget == true then
			return buttonCue(ACTION_BUTTON)
		end
		return worldCue(s.cannonTarget or TARGET_CANNON_PORT)
	end
	return resolveStanding(s, flow)
end

function GuideRules.resolve(s: Snapshot): Cue
	local step = s.step
	if not Balance.Guide.Enabled then
		return OFF_CUE
	end
	if s.complete then
		return resolveFight(s) -- [M2] the fight chain replaces Off
	end
	if step == nil or not isStepIndex(step) then
		return OFF_CUE
	end
	if not s.hasShip or not s.hasCharacter then
		return WAIT_CUE
	end
	local flow = Content.TutorialSteps[step].Guide
	if not FLOW_SET[flow] then
		return OFF_CUE -- validate() names the row
	end
	if not s.aboard and not s.atHelm then
		return resolveOffShip(s)
	end
	if s.atHelm then
		return resolveAtHelm(s, flow)
	end
	return resolveStanding(s, flow)
end

-- The GuideCue attribute: "Off", "Wait", "World:<target>" or "Button:<button>".
function GuideRules.key(cue: Cue): string
	if cue.kind == KIND_WORLD then
		return KIND_WORLD .. ":" .. (cue.target or "")
	elseif cue.kind == KIND_BUTTON then
		return KIND_BUTTON .. ":" .. (cue.button or "")
	end
	return cue.kind
end

-- The walkthrough steering rule, by sign (cycle 6). a = |relDeg|; toward > 0 means the rudder turns
-- toward the gate; chord = 2R·sin a: a gate nearer than chord lies inside the hard-turn circle, one
-- nearer than 2 x chord inside the half-rudder circle. gateDistance is the flat distance from
-- HullRoot to the next GateTrigger. The first match wins:
-- 1. a < SteerCenterDeg with the rudder over: RudderCenter.
-- 2. The gate inside the hard-turn circle: no turn toward it can point at it, so RudderCenter
--    while turning toward it, else nothing (straightening or turning away both open room).
-- 3. The gate inside the half-rudder circle at half rudder toward it: the same turn again.
-- 4. a > SteerTurnDeg and not turning toward the gate: turn toward it (the cycle-5 rule).
-- A nil, NaN or infinite gateDistance skips 2 and 3, which is exactly the cycle-5 coach. Rule 2 is
-- the only cue that undoes a turn toward the gate; rule 3 repeats the button just pressed.
-- Rules 1 and 4 stay exclusive. The steering chunk centres at |relDeg| <= 5, so the two differ only
-- at exactly 5 degrees: there the chunk centres while this shows nothing, or (rule 3) the same turn
-- again. NextGateRelDeg is an unrounded float, so this never matters in play.
function GuideRules.rudderCoach(relDeg: number, rudderNotch: number, gateDistance: number?): string?
	local guide = Balance.Guide
	local absRel = math.abs(relDeg)
	local side = if relDeg > 0 then 1 else -1
	local toward = rudderNotch * side
	local turnCommand = if side > 0 then COMMAND_RUDDER_RIGHT else COMMAND_RUDDER_LEFT
	if absRel < guide.SteerCenterDeg and rudderNotch ~= 0 then
		return COMMAND_RUDDER_CENTER
	end
	if gateDistance ~= nil and isFinite(gateDistance) then
		local chord = HARD_TURN_DIAMETER * math.sin(math.rad(absRel))
		if gateDistance < chord then
			return if toward > 0 then COMMAND_RUDDER_CENTER else nil
		end
		if
			gateDistance < HALF_RUDDER_CIRCLE_SCALE * chord
			and toward > 0
			and toward < Balance.Ship.RudderNotchMax
		then
			return turnCommand
		end
	end
	if absRel > guide.SteerTurnDeg and toward <= 0 then
		return turnCommand
	end
	return nil
end

-- GuideLayer scale. Enter inside [margin, 1 - margin]; once on, leave only outside
-- [margin - hysteresis, 1 - margin + hysteresis].
function GuideRules.isOnScreen(qx: number, qy: number, wasOn: boolean): boolean
	local guide = Balance.Guide
	local margin = if wasOn
		then guide.OnScreenMargin - guide.OnScreenHysteresis
		else guide.OnScreenMargin
	return qx >= margin and qx <= 1 - margin and qy >= margin and qy <= 1 - margin
end

-- The ladder a swimmer is sent to (cycle 8, #25): the one on your side of the ship's centre line,
-- held until your HullRoot-local X passes Guide.SideHysteresisStuds to the other side (the jump
-- side's hold). The ladders sit at local x -11 and 11, z 0, so that side's ladder is also the
-- nearer one. NaN keeps the current ladder.
function GuideRules.ladderSide(current: string, localX: number): string
	local hold = Balance.Guide.SideHysteresisStuds
	if localX > hold then
		return TARGET_LADDER_STARBOARD
	elseif localX < -hold then
		return TARGET_LADDER_PORT
	end
	return current
end

-- [M2] The aim coach. rightDeg: how far the target lies right of the barrel; upDeg: the solution
-- pitch minus the current pitch; yawDeg and pitchDeg: the barrel's aim now. Yaw first, then pitch,
-- then "Fire". At a cannon limit the matching turn is nil (nothing more to press). Positive yaw
-- turns the barrel left, so AimRight lowers the yaw.
function GuideRules.aimCoach(
	rightDeg: number,
	upDeg: number,
	yawDeg: number,
	pitchDeg: number
): string?
	local guide, cannon = Balance.Guide, Balance.Cannon
	if math.abs(rightDeg) > guide.AimYawToleranceDeg then
		if rightDeg > 0 then
			return if yawDeg <= -cannon.YawLimitDeg + LIMIT_SLACK_DEG then nil else AIM_RIGHT
		end
		return if yawDeg >= cannon.YawLimitDeg - LIMIT_SLACK_DEG then nil else AIM_LEFT
	end
	if math.abs(upDeg) > guide.AimPitchToleranceDeg then
		if upDeg > 0 then
			return if pitchDeg >= cannon.PitchMaxDeg - LIMIT_SLACK_DEG then nil else AIM_UP
		end
		return if pitchDeg <= cannon.PitchMinDeg + LIMIT_SLACK_DEG then nil else AIM_DOWN
	end
	return AIM_FIRE
end

-- [M2] The cannon to man: CannonPort2 or CannonStarboard2. While the practice ship duels you,
-- duelLocalX (its HullRoot X in your HullRoot's frame) picks its side, held within
-- Guide.SideHysteresisStuds of your centre line (the ladderSide rule). Otherwise it is the side the
-- practice ship will park on: AiShipService puts the duel point on the side nearer Sparring.Center,
-- so starboard when centerLocalX (the flat offset to the centre along your right) is >= 0. An
-- anchored ship does not move, so that prediction needs no hysteresis.
function GuideRules.cannonSide(current: string, centerLocalX: number, duelLocalX: number?): string
	if duelLocalX ~= nil then
		local hold = Balance.Guide.SideHysteresisStuds
		if duelLocalX > hold then
			return TARGET_CANNON_STARBOARD
		elseif duelLocalX < -hold then
			return TARGET_CANNON_PORT
		end
		return current
	end
	return if centerLocalX >= 0 then TARGET_CANNON_STARBOARD else TARGET_CANNON_PORT
end

-- The edge track's y bounds (cycle 6, bug #18). Given the arrow's real half height in GuideLayer
-- scale, the track tightens so the whole arrow, nudge included, stays in
-- EdgeKeepOutTopY..EdgeKeepOutBottomY; bounds that cross both become their mean. Without a finite
-- half height the track is EdgeMinY..EdgeMaxY, as in cycle 5.
local function edgeTrackY(halfHeight: number?): (number, number)
	local guide = Balance.Guide
	local minY, maxY = guide.EdgeMinY, guide.EdgeMaxY
	if halfHeight == nil or not isFinite(halfHeight) then
		return minY, maxY
	end
	minY = math.max(minY, guide.EdgeKeepOutTopY + guide.EdgeNudgeScale + halfHeight)
	maxY = math.min(maxY, guide.EdgeKeepOutBottomY - guide.EdgeNudgeScale - halfHeight)
	if minY > maxY then
		local mean = (minY + maxY) / 2
		return mean, mean
	end
	return minY, maxY
end

-- Where the edge arrow sits for an off-screen target at (qx, qy) in GuideLayer scale, and its
-- rotation (0 points up). Behind the camera it docks on the side's edge at EdgeBehindY, clamped
-- into the track. Otherwise it is the first crossing with the track (the rectangle EdgeMin..EdgeMax
-- minus the chat notch, x < EdgeNotchMaxX and y < EdgeNotchMaxY) of a ray pointing from the centre
-- toward (qx, qy) but starting at O = (0.5, the centre's y clamped into the track), or O itself
-- when there is none (cycle 8, #21). Wherever the track holds the centre, O is the centre and the
-- placement is cycle 6's; on a layer under about 194 px the tightened track lies above the centre,
-- and a ray from the centre could miss it. halfHeight (optional) is the arrow's real half height;
-- it tightens the track's y bounds (edgeTrackY), and every y returned lies inside them. If the
-- tightened track lies wholly beside the chat notch (EdgeNotchMaxY >= maxY), the ray track starts
-- at x = EdgeNotchMaxX; if it lies wholly below it (EdgeNotchMaxY <= minY), nothing is cut. Both
-- happen only at half heights above about 0.143 (layers under 140 px); the behind dock keeps
-- EdgeMinX. aspect = GuideLayer width / height, so the rotation is true on screen. No allocation.
function GuideRules.edgePlacement(
	qx: number,
	qy: number,
	behind: boolean,
	side: number,
	aspect: number,
	halfHeight: number?
): (number, number, number)
	local guide = Balance.Guide
	local minY, maxY = edgeTrackY(halfHeight)
	if behind then
		local dockY = math.clamp(guide.EdgeBehindY, minY, maxY)
		if side > 0 then
			return guide.EdgeMaxX, dockY, QUARTER_TURN_DEG
		end
		return guide.EdgeMinX, dockY, -QUARTER_TURN_DEG
	end
	local minX, maxX = guide.EdgeMinX, guide.EdgeMaxX
	local notchX, notchY = guide.EdgeNotchMaxX, guide.EdgeNotchMaxY
	if notchY >= maxY then
		-- A track tightened wholly beside the chat notch starts right of it.
		minX = math.max(minX, notchX)
		notchX, notchY = minX, minY
	elseif notchY <= minY then
		notchX, notchY = minX, minY -- the notch ends above the track: nothing to cut
	end
	local dx, dy = qx - CENTER, qy - CENTER
	if math.abs(dx) < EPSILON and math.abs(dy) < EPSILON then
		return CENTER, minY, 0 -- no direction: park at the top of the track, pointing up
	end
	-- The ray's origin: the centre, its y clamped into the track (min before max, so a track whose
	-- bounds cross never throws). It is exactly CENTER wherever the track holds the centre.
	local originY = math.max(minY, math.min(CENTER, maxY))
	local bestT, bestX, bestY = math.huge, CENTER, originY
	-- Vertical segments: right edge, left edge below the notch, the notch's right side.
	if math.abs(dx) > EPSILON then
		local t = (maxX - CENTER) / dx
		local y = originY + dy * t
		if t > 0 and t < bestT and y >= minY - EPSILON and y <= maxY + EPSILON then
			bestT, bestX, bestY = t, maxX, y
		end
		t = (minX - CENTER) / dx
		y = originY + dy * t
		if t > 0 and t < bestT and y >= notchY - EPSILON and y <= maxY + EPSILON then
			bestT, bestX, bestY = t, minX, y
		end
		t = (notchX - CENTER) / dx
		y = originY + dy * t
		if t > 0 and t < bestT and y >= minY - EPSILON and y <= notchY + EPSILON then
			bestT, bestX, bestY = t, notchX, y
		end
	end
	-- Horizontal segments: top edge right of the notch, bottom edge, the notch's bottom side.
	if math.abs(dy) > EPSILON then
		local t = (minY - originY) / dy
		local x = CENTER + dx * t
		if t > 0 and t < bestT and x >= notchX - EPSILON and x <= maxX + EPSILON then
			bestT, bestX, bestY = t, x, minY
		end
		t = (maxY - originY) / dy
		x = CENTER + dx * t
		if t > 0 and t < bestT and x >= minX - EPSILON and x <= maxX + EPSILON then
			bestT, bestX, bestY = t, x, maxY
		end
		t = (notchY - originY) / dy
		x = CENTER + dx * t
		if t > 0 and t < bestT and x >= minX - EPSILON and x <= notchX + EPSILON then
			bestT, bestX, bestY = t, x, notchY
		end
	end
	local rotDeg = math.deg(math.atan2(dy, dx * aspect)) + QUARTER_TURN_DEG
	if rotDeg > HALF_TURN_DEG then
		rotDeg -= FULL_TURN_DEG
	end
	return bestX, bestY, rotDeg
end

-- |sin(pi t / period)|: 0 at rest, 1 at the top of each hop.
function GuideRules.bounce(t: number, period: number): number
	return math.abs(math.sin(math.pi * t / period))
end

-- One line per problem; an empty list means the guide can use every row.
function GuideRules.validate(): { string }
	local problems: { string } = {}
	for index, row in Content.TutorialSteps do
		if not FLOW_SET[row.Guide] then
			table.insert(
				problems,
				string.format(
					"TutorialSteps[%d] %s: Guide %s is not a flow",
					index,
					row.Id,
					tostring(row.Guide)
				)
			)
		end
	end
	for index, row in Content.FightSteps do
		if not FLOW_SET[row.Guide] then
			table.insert(
				problems,
				string.format(
					"FightSteps[%d] %s: Guide %s is not a flow",
					index,
					row.Id,
					tostring(row.Guide)
				)
			)
		end
	end
	for index, row in Content.TreasureSteps do
		if not FLOW_SET[row.Guide] then
			table.insert(
				problems,
				string.format(
					"TreasureSteps[%d] %s: Guide %s is not a flow",
					index,
					row.Id,
					tostring(row.Guide)
				)
			)
		end
	end
	for index, row in Content.GuideButtons do
		if Content.GuideGlyphs[row.Side] == nil then
			table.insert(
				problems,
				string.format("GuideButtons[%d] %s: Side %s has no glyph", index, row.Id, row.Side)
			)
		end
		local cannonCommand = row.CannonCommand
		if row.Command ~= nil and cannonCommand ~= nil then
			table.insert(
				problems,
				string.format("GuideButtons[%d] %s: both Command and CannonCommand", index, row.Id)
			)
		end
		if cannonCommand ~= nil then
			local cannonIndex = Content.CannonCommandIndex[cannonCommand]
			if cannonIndex == nil then
				table.insert(
					problems,
					string.format(
						"GuideButtons[%d] %s: CannonCommand %s is not in CannonCommandIndex",
						index,
						row.Id,
						cannonCommand
					)
				)
			elseif Content.CannonCommands[cannonIndex].Button ~= row.Id then
				table.insert(
					problems,
					string.format(
						"GuideButtons[%d] %s: CannonCommands %s has Button %s",
						index,
						row.Id,
						cannonCommand,
						Content.CannonCommands[cannonIndex].Button
					)
				)
			end
		end
		local command = row.Command
		if command ~= nil then
			local commandIndex = Content.HelmCommandIndex[command]
			if commandIndex == nil then
				table.insert(
					problems,
					string.format(
						"GuideButtons[%d] %s: Command %s is not in HelmCommandIndex",
						index,
						row.Id,
						command
					)
				)
			elseif Content.HelmCommands[commandIndex].Button ~= row.Id then
				table.insert(
					problems,
					string.format(
						"GuideButtons[%d] %s: HelmCommands %s has Button %s",
						index,
						row.Id,
						command,
						Content.HelmCommands[commandIndex].Button
					)
				)
			end
		end
	end
	for _, glyph in { GLYPH_MARKER, GLYPH_EDGE } do
		if Content.GuideGlyphs[glyph] == nil then
			table.insert(problems, "GuideGlyphs." .. glyph .. " is missing")
		end
	end
	local guideConfig: { [string]: unknown } = Balance.Guide :: any
	for _, key in REQUIRED_GUIDE_KEYS do
		if guideConfig[key] == nil then
			table.insert(problems, "Balance.Guide." .. key .. " is missing")
		end
	end
	return problems
end

return table.freeze(GuideRules)
