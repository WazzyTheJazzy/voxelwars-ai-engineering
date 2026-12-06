--!strict
-- Balance: every tunable in Hold Fast. No other script hardcodes a number.
-- Rows follow the architecture's Config (Balance) table. Keys tagged [M5] exist only because an
-- M1 script already carries the M5 hook that reads them (ShipController bounds, the OpenSea cap).
-- [cycle 14, M5a] World.HarborBerthOrder and OpenSeaBerthOrder (BerthCount 8), the dark switch
-- Server.OpenSeaEnabled and Dev.StudioServerMode, which Main passes to MatchmakingRules.modeFor.
-- [cycle 15, M5b] Graduation, Voyage, Teleport, Harbors, Friends and four RemoteCooldowns rows.
-- [cycle 16, M5b2] Party (CacheSeconds, MaxMembers, RecordSeconds).
-- [cycle 17, M5c1] Steal, NewPlayer, RemoteCooldowns.StealPrompt and the Dev rival rows.
-- [cycle 18, M5c2] Splash, RemoteCooldowns.Crew_Splash, four Steal rows and three Dev rows.
-- [cycle 19, M5d1] Crew (MaxSize, LeaveGrabLockSeconds) and Dev.CrewSynthKeyBase.

export type Bounds = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
	ArmSpanX: number,
	OutsideArmsMaxZ: number,
}

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

-- [M4] MinZ -900 (was -860) sits 70 studs past TreasureIsle's north edge (z -830), more than the
-- 43-stud bow, so an out-of-bounds turn toward the origin ends before a bow can pin on the isle.
local HarborBounds: Bounds = {
	MinX = -560,
	MaxX = 560,
	MinZ = -900,
	MaxZ = 360,
	ArmSpanX = 260,
	OutsideArmsMaxZ = 160,
}

-- [cycle 14, M5a] The harbor sea's bounds until M5e widens the water and adds the open-sea walls;
-- then {MinX -1800, MaxX 1800, MinZ -2800}, 200 studs inside them. Read only in OpenSea mode.
local OpenSeaBounds: Bounds = {
	MinX = -560,
	MaxX = 560,
	MinZ = -900,
	MaxZ = 360,
	ArmSpanX = 260,
	OutsideArmsMaxZ = 160,
}

local RemoteCooldowns: { [string]: number } = {
	Default = 0.2, -- also covers the prompt keys HelmPrompt, BoardPrompt, ClimbPrompt
	Helm_Command = 0.15,
	Ship_ReturnRequest = 1.0,
	-- [M2] One key per Cannon_Command kind and no shared key, so an aim repeat never eats a Fire
	-- or a LeaveCannon: at most 10 aims, 3.3 fires and 3.3 leaves a second.
	Cannon_Aim = 0.1,
	Cannon_Fire = 0.3,
	Cannon_Leave = 0.3,
	CannonPrompt = 0.5,
	-- 0.8 x the holds (Hull.RepairHoldSeconds / BailHoldSeconds): skipping a hold gains nothing,
	-- and a second hold that lands early under network jitter is not eaten.
	RepairPrompt = 1.2,
	BailPrompt = 0.8,
	-- [M3] About 0.6 x Shipwright.SendGapSeconds, so a jittered pair of paced sends still passes:
	-- at most 5 equips a second.
	Shipwright_Equip = 0.2,
	ShipwrightPrompt = 0.5, -- prompt spam guard
	-- [M4] One buy or drop per half second; the client sends one per tap.
	Shipwright_Buy = 0.5,
	Cargo_Drop = 0.5,
	-- [M4] About 0.8 x each hold (Cargo.PickupHoldSeconds, Cargo.StowHoldSeconds,
	-- Bank.HoldSeconds), as for the M2 holds; Ashore is a teleport, one per half second. The
	-- IsleLanding BoardPrompt uses the BoardPrompt key (Default).
	PickupPrompt = 0.4,
	StowPrompt = 0.25,
	BankPrompt = 0.8,
	AshorePrompt = 0.5,
	-- [cycle 12] The ChartBoard take (a tap) and the dig hold (0.8 x Charts.DigHoldSeconds).
	ChartPrompt = 0.5,
	DigPrompt = 1.2,
	-- [cycle 15, M5b] One voyage send per two-tap confirm; a hint per 30 s (MemoryStore quota share);
	-- the board prompt as ShipwrightPrompt.
	Voyage_Request = 2,
	Harbor_FriendHint = 30,
	Harbor_Join = 2,
	VoyagePrompt = 0.5,
	StealPrompt = 1.6, -- [cycle 17] 0.8 x Steal.GrabHoldSeconds (a rate limit; the hold check is Steal.HoldFraction)
	Crew_Splash = 0.3, -- [cycle 18] a spam guard only; the game's gap is Splash.CooldownSeconds
}

-- [M3] A ship-local preview camera for one Shipwright tab.
export type PreviewView = {
	From: Vector3,
	LookAt: Vector3,
}

local Balance = {
	RemoteCooldowns = RemoteCooldowns,
	World = {
		SeaLevelY = 0,
		-- Only a fallback: from cycle 14 Main writes ServerMode from MatchmakingRules.modeFor.
		DefaultServerMode = "Harbor",
		BerthCount = 8, -- [cycle 14, M5a] Pier1 Berth1-4, Pier2 Berth5-6, Pier3 Berth7-8
		-- [cycle 14, M5a] Fill orders by server mode. A harbor uses Pier1 only (the lane exit and the
		-- guide trail know only Pier1). Berth3/4 sit in Berth1/2's lanes, so they fill last in both.
		HarborBerthOrder = { 1, 2, 3, 4 } :: { number },
		OpenSeaBerthOrder = { 1, 2, 5, 6, 7, 8, 3, 4 } :: { number },
		HarborBounds = HarborBounds,
		OpenSeaBounds = OpenSeaBounds,
		OutOfBoundsMaxSpeed = 12,
	},
	Ship = {
		SailSpeeds = { 0, 12, 22 } :: { number },
		Acceleration = 3,
		Deceleration = 4,
		MaxTurnDegPerSec = 10,
		RudderNotchMax = 2,
		MinTurnFactor = 0.3,
		RideHeight = 0,
		HoldForceY = 5000000,
		HoldResponsiveness = 20,
		DriveMaxForce = 1000000,
		AttitudeMaxTorque = 100000000,
		AttitudeResponsiveness = 12,
		RollAmplitudeDeg = 1.0,
		PitchAmplitudeDeg = 0.5,
		RockPeriodSeconds = 8,
		BankPerTurnDeg = 3,
		HullDensity = 0.5,
		-- The rest of HullBody's PhysicalProperties (the architecture's (density, 0.5, 0, 1, 1)).
		HullFriction = 0.5,
		HullElasticity = 0,
		HullFrictionWeight = 1,
		HullElasticityWeight = 1,
		StopWhenEmpty = true,
		EmptyGraceSeconds = 5,
		AttributeHz = 5,
		MotionMode = "Dynamic",
	},
	Anchor = {
		RaiseSeconds = 2,
		Deceleration = 8,
	},
	Deck = {
		FollowMode = "IdleLock",
		DriftToleranceStuds = 0.05,
		MaxSnapStuds = 3,
		GroundRayLength = 8,
		IdleMoveThreshold = 0.1,
		-- A MoveTo goal this close (horizontally) counts as reached once the root stops moving.
		WalkToArriveStuds = 1.5,
		-- Studs/s relative to the deck: the lock waits until the root moves slower than this.
		SettledSpeed = 1,
	},
	Helm = {
		PromptMaxDistance = 10,
		-- Ship-local helm exit on the quarterdeck top (y 8), starboard of HelmPedestal: every seat
		-- exit stands the character here (the walkthrough's sidestep point).
		ExitOffset = Vector3.new(3, 8, 29.5),
		-- The helm exit waits up to this long for the SeatWeld to go, then places and hands back.
		ExitRetrySeconds = 0.5,
	},
	Boarding = {
		BoardPromptMaxDistance = 10,
		MooredMaxDistance = 30,
		ClimbPromptHoldSeconds = 0.3,
		ClimbPromptMaxDistance = 8,
		-- ClimbPrompt works only while the character root is below HullRoot Y + this.
		ClimbMaxRootAboveHullY = 5,
		ReturnCooldownSeconds = 20,
		ReturnMinDistance = 60,
		ReturnInWaterSeconds = 15,
		AboardCheckHz = 10,
		-- isAboard and inReach also test the root moved forward by the deck velocity x this: the
		-- server's copy of a client-owned character trails a moving deck (0.27-0.38 s in Studio).
		LagLeadSeconds = 0.6,
		-- A positive aboard read holds this long (never below the water line).
		AboardGraceSeconds = 1,
	},
	Prompts = {
		-- Server re-check of prompt reach: MaxActivationDistance + this (latency on a moving deck).
		ServerSlackStuds = 6,
	},
	Course = {
		CheckHz = 10,
		LaneExitZ = 60,
		LaneExitLeadStuds = 60,
	},
	Tutorial = {
		CheckHz = 4,
		WalkMinSpeed = 8,
		WalkDistanceStuds = 20,
		OverboardY = -1,
		AnchoredMaxSpeed = 1,
	},
	Ui = {
		ToastSeconds = 3,
		ActionHoldPad = 0.05,
		WakePerStud = 2,
		BuoyBobStuds = 0.4,
		BuoyBobPeriodSeconds = 4,
		LighthouseSpinDegPerSec = 30,
		FinishBurstCount = 40,
		WakeLifetimeSeconds = 1.5,
		FinishBurstSeconds = 2,
		FinishBurstSpeed = 12,
		-- Ship finder bob (bug #6): MarkerArrow travels this fraction of the billboard height,
		-- MarkerBobSeconds each way, inside the billboard. Independent of Guide.Enabled.
		MarkerBobScale = 0.2,
		MarkerBobSeconds = 0.45,
		-- UIAnimations' only numbers (cycle 6, bug #8): the hover colour lift added to R, G and B
		-- (capped at 1), the press scale, and the hover and press tween times.
		ButtonHoverLift = 0.08,
		ButtonPressScale = 0.97,
		ButtonHoverSeconds = 0.15,
		ButtonPressSeconds = 0.08,
		-- Step-done pulse (bug #7): TutorialPanel.StepPulse.Scale goes to StepPulseScale and back,
		-- StepPulseSeconds each way (Quad Out). The panel's bottom peaks at 0.117, above CompassBar.
		StepPulseScale = 1.08,
		StepPulseSeconds = 0.2,
		-- Toast slide (bug #7): each toast starts ToastSlideScale above its rest y (0.19), at the
		-- CompassBar's bottom edge, and settles in ToastSlideSeconds (Back Out).
		ToastSlideScale = 0.02,
		ToastSlideSeconds = 0.3,
		-- [M2] Bubbles per second while Sinking, and the fade over the settle's last seconds.
		SinkBubbleRate = 30,
		SinkFadeSeconds = 2,
		-- [M2] The muzzle puff, the water splash, the hull chips and the first-sink confetti.
		PuffCount = 8,
		SplashCount = 20,
		ChipCount = 12,
		ConfettiCount = 40,
		EffectSeconds = 1, -- particle lifetime
		EffectSpeed = 10, -- particle speed
		AimRepeatSeconds = 0.15, -- aim buttons and keys repeat while held, above the Cannon_Aim gap
		CountUpSeconds = 1, -- [M4] the wallet counts up to a new total (reduced motion: it jumps)
	},
	-- The client-only tutorial guide (cycle 5): GuideRules and GuideView. Presentation only.
	Guide = {
		Enabled = true, -- kill switch for the guide; the finder bob stays
		RefreshHz = 5, -- snapshot tick; attribute changes also refresh at once
		AttributeHz = 5, -- GuideWorldPoint / GuideShipLocal debug attribute writes
		-- Marker point above a target's centre; the jump and gate points sit above SeaLevelY.
		MarkerLiftStuds = 5,
		WaterMarkerLiftStuds = 2,
		GateMarkerLiftStuds = 8,
		-- Aim point along NextGateBearingDeg when the GateTrigger or ShipPivot is not streamed in.
		GateFallbackLeadStuds = 150,
		GateHideStuds = 30, -- the gate marker hides this close to the hull (horizontal)
		-- Jump point = ladder + (±JumpOutStuds, 0, JumpAftStuds) ship-local.
		JumpOutStuds = 5,
		JumpAftStuds = 3,
		PierAvoidStuds = 40, -- a Berth bollard this close to HullRoot flips the jump side
		ArriveStuds = 5, -- horizontal: gangplank -> BoardPoint switch, walk ping-pong flip
		MarkerHideStuds = 4, -- a world marker hides this close to the client root (horizontal)
		StalledSeconds = 3, -- standing in the Walk flow below Tutorial.WalkMinSpeed this long
		-- sawWater latches only after InWater holds this long (two of TutorialService's 4 Hz
		-- ticks), so a dip the server never samples cannot leave the Overboard cue on Wait.
		OverboardLatchSeconds = 0.5,
		-- The steering chunk's pin rule, plus a clear hysteresis.
		PinSpeed = 1.5,
		PinSeconds = 2,
		PinClearSpeed = 6,
		PinBuoyStuds = 40,
		-- The walkthrough steering rule's two levels, used by sign; a hint holds HintHoldSeconds.
		SteerTurnDeg = 20,
		SteerCenterDeg = 5,
		HintHoldSeconds = 0.8,
		RaiseSlackSeconds = 0.5, -- raise window = Anchor.RaiseSeconds + this after the toast
		NearClipStuds = 0.5, -- camera-space Z above -NearClipStuds is behind the camera
		-- No side flip this close to the centre line: the behind dock, the jump side and the
		-- target ladder (GuideRules.ladderSide, cycle 8).
		SideHysteresisStuds = 2,
		-- On-screen test in GuideLayer scale: enter inside the margin, leave outside margin - hyst.
		OnScreenMargin = 0.04,
		OnScreenHysteresis = 0.02,
		-- Edge-arrow track in GuideLayer scale, minus the chat-window notch (x < NotchMaxX and
		-- y < NotchMaxY); EdgeBehindY is the y of a behind-camera dock. MinY/MaxY keep the whole
		-- arrow (centre ± its 0.045 half height ± EdgeNudgeScale) in 0.273..0.607: clear of the
		-- Toast (y <= 0.25) and of the ActionButton/ReturnButton band and thumbstick (y >= 0.62).
		EdgeMinX = 0.06,
		EdgeMaxX = 0.94,
		EdgeMinY = 0.33,
		EdgeMaxY = 0.55,
		EdgeNotchMaxX = 0.30,
		EdgeNotchMaxY = 0.46,
		EdgeBehindY = 0.5,
		-- The whole edge arrow (centre ± its real half height ± EdgeNudgeScale) stays in this band,
		-- 0.005 clear of the Toast and of the button band and thumbstick line. edgePlacement
		-- tightens the track by the half height, which passes 0.045 below a 444-px layer because
		-- of EdgeArrow's 40-px MinSize; at the design size the track stays 0.33..0.55 (bug #18).
		EdgeKeepOutTopY = 0.255,
		EdgeKeepOutBottomY = 0.615,
		-- Marker hop (fraction of GuideLayer height) and edge nudge, abs-sine at BobPeriodSeconds.
		BobScale = 0.02,
		BobPeriodSeconds = 0.9,
		EdgeNudgeScale = 0.012,
		-- Pointer height as a fraction of its button's height, gap from the button edge, and the
		-- bob toward the button as a fraction of the pointer.
		PointerScale = 0.5,
		PointerGapScale = 0.05,
		PointerBobScale = 0.15,
		-- Halo stroke pulse (UIStroke thickness is in pixels).
		HaloStrokeMinPx = 2,
		HaloStrokeMaxPx = 5,
		HaloPulseSeconds = 1.0,
		ShowKeyCaps = true, -- key letters from HelmCommands.Key on keyboard and mouse
		-- [M2] Kill switch for the fight chain's cues: false gives cycle 8's Off after the tutorial.
		FightEnabled = true,
		-- [M2] GuideRules.aimCoach says FIRE inside these. 8 is well inside the +-28 degrees a
		-- 64-stud hull spans at 60 studs; 2 is above half the 3-degree aim step, so FIRE is reachable.
		AimYawToleranceDeg = 8,
		AimPitchToleranceDeg = 2,
		-- [M4] Kill switch for the treasure chain's cues: false gives Off after FightComplete.
		TreasureEnabled = true,
		-- [cycle 13 R1] Your character within this (flat) of Landing.IsleMoorPoint is on the
		-- isle for the treasure guide. Farther away at FindChest (HarborSpawn is 942), a shown
		-- ReturnButton is cued. The isle's farthest edge is 201, so 400 never cues it on the isle.
		IsleNearStuds = 400,
		-- The ground trail, "Ember Path" (cycle 7): GuideTrailRules and GuideTrail. Client-only.
		Trail = {
			Enabled = true, -- kill switch: false loads no GuideTrail, exactly the cycle-6 guide
			-- Pool: Chevrons x 3 boxes client parts; needs >= ceil(ShowStuds / PitchStuds) + 1.
			Chevrons = 8,
			-- The stepped chevron: rows WidthStuds, WidthStuds - RowNarrowStuds and WidthStuds -
			-- 2 x RowNarrowStuds wide (4/2.5/1 from cycle 8; round 2 was 5/3/1, round 1 3/2/1),
			-- each RowStuds deep and ThickStuds thick, on the 0.5-stud prop grid. The 0.75-stud
			-- steps read edge-on, and half the width equals ObstaclePadStuds, so a wing tip reaches
			-- a padded face but never passes it.
			WidthStuds = 4,
			RowNarrowStuds = 1.5,
			RowStuds = 1,
			ThickStuds = 0.5,
			PitchStuds = 3.5, -- centre to centre (a 0.5 gap)
			StartGapStuds = 3, -- the nearest centre ahead of the feet: its back clears the body
			EndGapStuds = 1.5, -- the last centre before the end: its tip touches the stand point
			ShowStuds = 24, -- the visible window
			MaxRouteStuds = 200, -- a longer route draws nothing (the marker and edge arrow do)
			MarchSeconds = 0.9, -- one pitch per marker hop (BobPeriodSeconds), about 3.9 studs/s
			-- Stepped colour bands, pink-red at the feet to yellow. Round 2 retires FadeStuds and
			-- FadeSteps: rows clip at the window ends, so no chevron is ever translucent.
			ColorSteps = 6,
			LiftStuds = 0.1, -- the gap under a chevron on a floor
			WaterLiftStuds = 0.3, -- and on the water (waves 0.1)
			StepMaxStuds = 1.5, -- a higher rise is an obstacle (treads 1, capstan 2, rails 3)
			ProfileStepStuds = 1, -- height samples along the route
			ProfileMarginStuds = 4, -- slack for feet that move between ticks
			ShipCellStuds = 1, -- ship height cells: the Sloop is on the 1-stud grid
			WorldCellStuds = 0.5, -- world height cells: the planks end on half studs
			ShipRayTopY = 14, -- ship-local rays start above the rails (11)...
			ShipRayLengthStuds = 20, -- ...and end at y -6
			WorldRayTopY = 30, -- world rays start here...
			WorldRayLengthStuds = 90, -- ...and end at y -60, so the seabed (-48) reads as water
			-- Own-ship parts routes go around, the 4 cannons from M2 (cycle 9). A cannon Model boxes
			-- with its seat to x -+(4.5..9.5), z +-(8..10); its detour always takes the inboard side.
			ObstacleNames = {
				"MainMast",
				"Capstan",
				"HelmPedestal",
				"CannonPort1",
				"CannonPort2",
				"CannonStarboard1",
				"CannonStarboard2",
			} :: { string },
			-- [M2] A cannon's stand point: this far from its seat toward midships, at (-+5.5, +-5),
			-- outside the padded box and 4-5 studs from the CannonPrompt.
			CannonStandStuds = 4,
			ObstaclePadStuds = 2, -- route clearance from an obstacle; cannot grow (helm stand point); equals half the 4-wide chevron
			HullSwimPadStuds = 3, -- swim routes stay this far off the hull and each swim obstacle
			-- Own-ship parts outside the hull box that swim routes go round (cycle 8), padded by
			-- HullSwimPadStuds, on the side away from the hull. A part the ship lacks is skipped;
			-- an empty list gives the cycle-7 swim routes.
			SwimObstacleNames = { "RudderBlade" } :: { string },
			RampFootStuds = 1.5, -- RampFoot sits this far before the ramp
			RampTopStuds = 2, -- RampTop sits past the quarterdeck front, clear of its rail blocks
			StandBackStuds = 2, -- the helm and capstan stand points, (0, 24) and (0, -8)
			GapInsetStuds = 3, -- GapInner sits this far inboard of the hull edge
			LadderOutStuds = 2, -- the ladder water point, (-13, 0) or (13, 0)
			ViaReachStuds = 1.5, -- a via this close to the feet is dropped
			-- A Gangplank route from off the pier (the beach, the hut, the shore steps) enters by
			-- the pier's shore end: off the pier is |x - PierEntry.X| > PierHalfWidthStuds or
			-- z > PierShoreZ.
			PierEntry = Vector3.new(0, 0, 246),
			PierHalfWidthStuds = 12,
			PierShoreZ = 244,
			-- The edge arrow yields only while this many chevrons are clear: drawn, on screen and
			-- not behind your avatar's screen box (round 2).
			OnScreenMinChevrons = 2,
			MaxVertices = 14, -- the route buffer (10 before cycle 9: the cannon detours add up to 4)
			-- A chevron is drawn only while its centre is on screen and at least this deep in front
			-- of the camera: no slabs under the camera (round 2).
			NearCameraStuds = 9,
			-- The one-shot look-down tilt (round 2). False keeps the trail, never moves the camera.
			TiltEnabled = true,
			-- GuideSteps whose standing trail may tilt the camera, once each: Board and TakeHelm,
			-- spawn and boarding only (Aiden, 2026-09-26); both legs end at the helm.
			TiltSteps = { 1, 2 } :: { number },
			TiltPitchDeg = 50, -- the look-down pitch; validate keeps it under 75 (engine clamp 80)
			TiltSeconds = 0.8, -- the ease (smoothstep) to TiltPitchDeg, and back at the helm
			TiltDelaySeconds = 0.4, -- the avatar hides the trail this long, camera still, first
			TiltHiddenChevrons = 3, -- the trigger: at least this many on-screen chevrons hidden
			TiltInputDeg = 0.75, -- a pitch change the tilt did not write is the player's: stop
			TiltKeepDeg = 3, -- at the helm, restore only within this of where the tilt left it
			TiltMinZoomStuds = 2, -- no tilt with the camera this close to Focus (first person)
		},
	},
	-- [M2] Cannons (CannonService, ProjectileService, AiShipService, the guide). M5's Standard
	-- CannonTypes row is seeded from these (CannonTypes moved from M3 to M5 in cycle 10).
	Cannon = {
		-- The barrel stays near its 2-wide gun port; 3-degree steps reach the duel window in one or
		-- two presses. Positive yaw turns the barrel to the gunner's left.
		YawLimitDeg = 24,
		PitchMinDeg = -5,
		PitchMaxDeg = 12,
		AimStepDeg = 3,
		-- ProjectileService's own gravity, so workspace.Gravity and jumps are untouched. From the
		-- 6-stud muzzle, pitch 0 lands 71.6 studs out and +3 lands 97; at the 70-stud duel every
		-- pitch from -3 to +6 hits.
		BallSpeed = 160,
		BallGravity = 60,
		Damage = 20, -- 3 hits sink the practice ship (Ai.Health 60)
		LoadSeconds = 1, -- auto-load after sitting
		ReloadSeconds = 3,
		MaxBallsInFlight = 24,
		BallMaxLifeSeconds = 6,
		-- A ball lingers, invisible, at its impact point long enough for Impact to replicate.
		ImpactHoldSeconds = 0.2,
		PromptMaxDistance = 8, -- CannonPrompt reach from the stand point (about 5 studs)
		AimLiftStuds = 2, -- aim at the target hull this far above its waterline
		-- Cannon-local exit, inboard of the seat: ship (-+4, 5, +-9) plus the stand height, clear of
		-- the Capstan and the BailHatch.
		ExitOffset = Vector3.new(0, 0, 4),
	},
	-- [M2] Hull health, holes and water (HullService).
	Hull = {
		MaxHealth = 100, -- a player ship takes 10 practice hits
		HoleThresholdDamage = 15, -- one hole per this much damage
		HolesMax = 6,
		WaterPerHolePerSecond = 0.01, -- 2 open holes fill the hold in 50 s
		BailAmount = 0.1,
		SinkDepthAtFull = 3, -- the deck stays 2 studs above the sea at full water
		RepairHealth = 15, -- a patch heals one and a half practice hits
		-- Water never passes this unless the owner's FightComplete is true AND an AI ship duels
		-- them, Provoked and not Sinking: the first fight is lost only by health, which the mercy
		-- rule protects, and the crew patches her after the practice win.
		PracticeWaterCap = 0.8,
		RepairHoldSeconds = 1.5,
		BailHoldSeconds = 1.0,
		RepairPromptMaxDistance = 12, -- a patch at HoleSlot y 3 is about 7 studs from the deck
		BailPromptMaxDistance = 10,
		CheckHz = 5,
	},
	-- [M2] A cartoon settle that ends with the deck top 2 studs under the surface. Your ship is
	-- back at its berth Seconds + RespawnSeconds after the settle began.
	Sink = {
		Seconds = 8,
		DepthStuds = 7,
		RespawnSeconds = 8,
	},
	-- [M2] The practice zone, at least 147 studs from every course buoy and inside HarborBounds.
	Sparring = {
		Center = Vector3.new(-360, 0, -360),
		RadiusStuds = 150,
	},
	-- [M2] The practice ship (AiShipService; ShipRegistry caps AI ships at MaxShips).
	Ai = {
		MaxShips = 1, -- 2 from M5; part budget 2 x 180 at peak
		Health = 60, -- 3 player hits sink it
		Damage = 10, -- its hit costs a player ship a tenth of its health
		RespawnSeconds = 15,
		ThinkHz = 4,
		PatrolSailNotch = 1, -- half sail: 12 studs/s, turn radius 42 (TurnRateScale 3)
		-- The practice ship turns this many times faster than a player ship (ShipController). At 1
		-- its 126-stud hard-turn circle is larger than the duel geometry (P 70 off your beam, a full
		-- circle 66 s): it orbited P until the 90 s respawn (cycle 9 review round 2).
		TurnRateScale = 3,
		ArriveStuds = 30, -- a waypoint, the entry point or the duel point counts within this
		-- Every carrot (waypoint, entry point, side step, duel point) is clamped to this radius
		-- round Sparring.Center, so x >= -550, 10 studs inside HarborBounds' MinX.
		LeashStuds = 190,
		DuelRangeStuds = 70, -- parks this far off your beam, where a pitch-0 shot hits
		DuelLeadStuds = 130, -- runs in parallel from this far fore or aft of the duel point
		KeepAwayStuds = 40, -- never closer than this across your beam
		-- A side step starts while the practice ship lies within KeepAwayStuds + this of your
		-- centre line.
		SideStepMarginStuds = 10,
		-- A waypoint or entry point counts as passed once it lies more than this off the bow within
		-- two turn radii (2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec) / TurnRateScale,
		-- about 84 studs).
		PassedWaypointDeg = 100,
		ApproachTimeoutSeconds = 90, -- a slower approach respawns it at the duel point
		-- The entry point is dropped this long into an approach: a hull circling it (the point near
		-- the centre of its turning circle, about 90 degrees abeam) heads for the duel point instead.
		EntryTimeoutSeconds = 30,
		-- A practice ship on the far side of your ship, within this of your centre fore or aft, runs
		-- on past your bow or stern on its own side before it crosses to the duel side: it never
		-- sails through your hull (the Sloop hull is 64 studs long).
		CrossClearStuds = 70,
		-- At the duel point it turns to within this of your heading (either way) before it anchors,
		-- so its broadside bears (its cannons yaw only Cannon.YawLimitDeg).
		SettleDeg = 15,
		-- The walkthrough's two-level rudder rule, by heading.
		SteerHardDeg = 20,
		SteerCenterDeg = 5,
		FireIntervalSeconds = 6, -- slow, forgiving return fire, only after you hit it
		AimErrorStuds = 14, -- most shots land near
		MercyHoles = 2, -- it holds fire while its target has this many open holes
		SinkCreditSeconds = 30, -- everyone who hit it this recently gets the sink
	},
	Server = {
		OpenSeaMaxShips = 8, -- [M5] read only when ServerMode is "OpenSea"
		-- [cycle 14] Every live server stays a Harbor while this is false. It turns true only in M5g:
		-- a reviewed change, in a build staged only to the Private stage, where Aiden runs the live
		-- friends test; live_publish only after that test passes. False in every build before M5g.
		OpenSeaEnabled = false,
	},
	-- [M3] The Shipwright: ShipwrightService (the prompts, the close poll, the equip reach) and
	-- ShipwrightController (the panel, the preview and the beacon, all client-only visuals).
	Shipwright = {
		-- An equip needs the root this close to the Part that opened the panel: 6 studs above
		-- PromptMaxDistance, so the panel never opens and closes at once.
		MaxDistance = 14,
		-- ShipwrightPrompt reach: players stand 3-5 studs from the Counter, 6-7 from the Plinth.
		PromptMaxDistance = 8,
		CheckHz = 4, -- the close poll
		OpenConfirmSeconds = 1, -- the client closes if the server never confirms the open
		SendGapSeconds = 0.35, -- one equip per gap, well above RemoteCooldowns.Shipwright_Equip
		PendingSeconds = 1.5, -- an unconfirmed tile snaps back to the equipped one
		PreviewRefreshSeconds = 0.25, -- re-clone once the server's change has replicated
		-- "The Shipwright is open!" waits until "Practice ship sunk!" (Ui.ToastSeconds) was read.
		ReadyToastDelaySeconds = 4,
		BeaconPosition = Vector3.new(-55.5, 24, 290), -- above the Counter and the hut roof
		BeaconMaxStuds = 1200, -- SparringWaters is about 715 studs away
		PreviewFieldOfView = 40,
		-- A ship-local camera per tab: the bow is -Z, the sails face +-Z, the flag faces +-X. The
		-- ui-designer tunes them on captures. SailPattern and Flag view the lit +Z and +X faces
		-- (ShipPreview's light travels along (-1, -1, -1)), so their colours read true.
		PreviewViews = {
			HullStripe = { From = Vector3.new(-60, 14, -18), LookAt = Vector3.new(0, 5, 4) },
			SailPattern = { From = Vector3.new(34, 16, 95), LookAt = Vector3.new(0, 14, 0) },
			Figurehead = { From = Vector3.new(-14, 9, -56), LookAt = Vector3.new(0, 5, -34) },
			Flag = { From = Vector3.new(11, 43.5, -2), LookAt = Vector3.new(0, 42.5, -0.5) },
		} :: { [string]: PreviewView },
	},
	-- [M3] Player data (PlayerData only). The store name is versioned once (kit hazard: no
	-- PROFILE_KEY renames); Studio's Store mode appends StudioStoreSuffix and a tag, so no Studio
	-- session ever writes the launch store.
	-- Invariant 1: 2 x AutosaveSeconds < LockStaleSeconds (240 < 300), because every autosave
	-- refreshes the lock.
	-- Invariant 2: LockWaitSeconds > BudgetWaitSeconds + the retry waits + RetryAttempts x about
	-- 5 s per UpdateAsync (25 > 5 + 3 + 15), so a take-over happens only after a departing
	-- server's release has had its full retry window.
	-- Invariant 3 [M4]: 6 <= EconomySaveDelaySeconds < LockWaitSeconds < AutosaveSeconds, and
	-- EconomySaveDelaySeconds < EconomyRetrySeconds < AutosaveSeconds. A refused late release after
	-- the take-over loses at most about 6 s of economy changes (about 30 s after a failed write),
	-- and a spend and its grant always travel in one snapshot, so a loss is never a dupe.
	Data = {
		StoreName = "HoldFastPlayer_v1",
		StudioStoreSuffix = "_Studio_",
		RetryAttempts = 3,
		RetryBaseSeconds = 1, -- waits of 1 s, then 2 s; none after the last attempt
		AutosaveSeconds = 120,
		LockStaleSeconds = 300, -- a stored lock older than this is taken at once
		LockWaitSeconds = 25, -- a held lock is taken over after this long
		LockPollSeconds = 2, -- a held lock is re-read this often
		-- BindToClose (and a load waiting on a same-server release) waits up to this of Roblox's
		-- 30 s.
		CloseBudgetSeconds = 25,
		-- A save waits this long, once, before its first attempt when the UpdateAsync budget is 0.
		BudgetWaitSeconds = 5,
		-- [M4] Save-soon: an economy change is written about this long later (the per-key write
		-- pacing, which coalesces a burst of banks into one write).
		EconomySaveDelaySeconds = 6,
		-- [M4] A failed save of a dirty session retries after this long instead of AutosaveSeconds.
		EconomyRetrySeconds = 30,
	},
	-- [M4] Cargo (CargoService). Items live in server memory only, one holder each.
	Cargo = {
		MaxSlots = 6, -- the rack's Slot1..6: a visible, finite hold
		CarrySpeedFactor = 0.8, -- a carrier walks at StarterPlayer.CharacterWalkSpeed x this (12.8)
		PickupHoldSeconds = 0.5,
		StowHoldSeconds = 0.3,
		PickupPromptMaxDistance = 8,
		-- The hatch stand point (3, 8, -2) is 6.3 from the HoldHatch centre; the bail stand point
		-- (0, 8, 3.5) is 10.8, so the hatch prompts never reach it.
		StowPromptMaxDistance = 8,
		-- The chest's pivot (base-bottom centre) relative to the HumanoidRootPart: held in front,
		-- lock forward, the same on R15 and R6.
		CarryOffset = CFrame.new(0, -1, -2.25),
		-- Anti-teleport: the farthest spawn from Landing.IsleMoorPoint is 160, plus MoorStuds 80 =
		-- 240. Measured from the first spawn-point pickup, which a drop never moves.
		MaxStowFromPickupStuds = 250,
		DropRayStuds = 12, -- reaches any floor you stand on, never the seabed (-48)
		OutboardStuds = 12, -- a death chest off a ship lands this far from the hull centre line
		FloatingLootLifetimeSeconds = 180,
		FloatingLootMax = 20, -- part cap (20 x 2 parts); the oldest goes first
		BeaconMaxStuds = 300, -- the chest beacon reads across the isle
		BeaconSizePx = 40, -- the LootBeacon billboard, square
		BeaconLiftStuds = 3, -- the LootBeacon sits this far above the chest Base
		GlowColorHex = "FFD27A", -- one glow colour for every tier (no tier-specific effects)
		GlowRange = 8,
		GlowBrightness = 1.5,
		CheckHz = 1, -- the floating-lifetime tick
	},
	-- [M4] Chest spawning on TreasureIsle (TreasureSpawner).
	Treasure = {
		MaxActive = 6, -- 6 of 8 points, so a second kid always finds chests
		RespawnSeconds = 60, -- a point refills this long after its pickup
		CheckHz = 1, -- one fill per tick
		IsleWatersStuds = 200, -- TutorialService NearIsle: step 1 -> 2 on approach
		FacePoint = Vector3.new(-380, 6, -713), -- the IsleStep top: every chest's lock faces it
	},
	-- [M4] The landing verb (BoardingService, TutorialService, CourseService, the guide).
	Landing = {
		IsleMoorPoint = Vector3.new(-380, 0, -630), -- 43 studs south of the jetty head (z -673)
		HarborMoorPoint = Vector3.new(-80, 0, 110), -- the home compass point, inside the BankZone
		MoorStuds = 80, -- anchored within this of IsleMoorPoint counts as moored at the isle
		ArriveStuds = 40, -- the steering chunk stops within this
		AshoreHoldSeconds = 0.3,
		AshorePromptMaxDistance = 8, -- the same reach as Stow
	},
	-- [M4] Banking (BankService).
	Bank = {
		HoldSeconds = 1,
		PromptMaxDistance = 8,
		-- Each lid pops open in turn (one C0 write each, LidStaggerSeconds apart), and all go
		-- LidBeatSeconds after the last. 80 keeps a Gilded lid ahead of the rack's aft rail.
		LidOpenDeg = 80,
		LidStaggerSeconds = 0.3,
		LidBeatSeconds = 0.6,
		-- Cargo.MaxSlots x the highest possible chest value (6 x 400; a day-7 gift is 250). A larger
		-- payout is a config bug and is refused; BankService.init asserts it covers every row and
		-- every price.
		MaxPayout = 2400,
	},
	-- [M4] The daily gift chest (BankService.grantGift): 100 on day 1, +25 per consecutive day,
	-- 250 on day 7 and after.
	Streak = {
		MaxDays = 7,
		DayBonusFactor = 0.25,
		GiftToastDelaySeconds = 4, -- the gift toast waits for the join toasts
	},
	-- [cycle 12] Charts (ChartService, ChartController). Dig reach + Cargo.PickupPromptMaxDistance
	-- (6 + 8 = 14) stays under 15.8, the nearest ChestSpawn to any dig spot (ChartService warns).
	Charts = {
		BoardPromptMaxDistance = 8,
		DigPromptMaxDistance = 6,
		DigHoldSeconds = 1.5,
		MapGraceDays = 1, -- a map taken on UTC day d digs its spot through day d + 1
		CheckHz = 1, -- the day tick and the ChartState refresh
		ReadyToastDelaySeconds = 8, -- after the gift toast: Streak.GiftToastDelaySeconds + Ui.ToastSeconds + 1
		BeaconMaxStuds = 2000, -- the farthest HarborBounds corner to a dig spot (1447) + camera zoom (128), with slack
		BeaconSizePx = 56,
		XLiftStuds = 4, -- the X floats this far above the mound's centre
		BoardBeaconPosition = Vector3.new(10, 14, 222), -- 3 studs above the ChartBoard roof
		XColorHex = "FF3B6B", -- the trail's pink-red
	},
	-- [cycle 15, M5b] Voyages and friends routing (MatchmakingService, the ports, PlayerData's
	-- handoff, CrewController). All of it is dark on a live server until M5g (Server.OpenSeaEnabled).
	Graduation = {
		MinBankedVoyages = 1, -- graduated = tutorialComplete and fightComplete and voyagesBanked >= this
	},
	Voyage = {
		PromptMaxDistance = 8, -- VoyagePrompt reach; the stand point (21, 7.5, 248) is 3.8 from the Board
		MaxDistance = 14, -- panel close and both voyage remotes: PromptMaxDistance + Prompts.ServerSlackStuds
		CheckHz = 4, -- the close poll and the handoff watchdog
		OpenConfirmSeconds = 1, -- the client closes if the server never confirms the open
		ConfirmSeconds = 3, -- two taps on one tile within this send; a stray tap never teleports
		HandoffSaveWaitSeconds = 10, -- beginHandoff's longest wait for a running save
		HandoffTimeoutSeconds = 45, -- above Data.LockWaitSeconds (25): a hung teleport unfreezes
		CurtainMaxSeconds = 50, -- visual only: the client drops the curtain after this
		FailCooldownSeconds = 10, -- no new voyage this soon after a failed one
		MaxPerSession = 10, -- voyages started per player per server session
		JoinFactsSeconds = 5, -- the follow gather at join; a missing fact counts as absent
		HintWaitSeconds = 5, -- client: friend tiles wait this long at most for a hinted list
		BeaconPosition = Vector3.new(21, 15, 252), -- 4 studs above the VoyageBoard roof (top Y 11)
		BeaconMaxStuds = 400,
		BeaconSizePx = 56,
	},
	Teleport = {
		MaxAttempts = 3, -- attempts per voyage, the same access code each time
		RetryBackoffSeconds = 2,
		FloodedBackoffSeconds = 5,
		FakeInitDelaySeconds = 1, -- Studio fake: a scripted TeleportInitFailed arrives this long after
	},
	Harbors = {
		MapName = "HoldFastHarbors_v1", -- MemoryStore hash map (live only; Studio: Memory adapter)
		RefreshSeconds = 60,
		ExpirySeconds = 180,
		FreshSeconds = 90, -- a value whose at is older than this reads as absent
		ClaimSeconds = 60, -- a berth claim lasts this long unless the joiner arrives
		BootFindSeconds = 30, -- a new harbor looks this long for its s_ key, else runs unlisted
		BaseUnitsPerMinute = 40, -- bucket = base + per player x #Players, refilled each minute
		UnitsPerPlayerPerMinute = 80, -- under the 120-per-CCU quota share; empty means fail closed
		MaxHintIds = 20,
		RetryAttempts = 2,
		RetryBaseSeconds = 1,
		CloseSeconds = 5, -- BindToClose's best-effort key removal
	},
	Friends = {
		CacheSeconds = 60, -- one friendship verdict per pair lasts this long (an error is "no")
	},
	-- [cycle 16, M5b2] Party routing (MatchmakingService, FriendsPort); dark on a live server until M5g.
	Party = {
		CacheSeconds = 5, -- one party answer per party id lasts this long (an error too)
		MaxMembers = 6, -- the platform's largest party: at most this many party rows are read
		RecordSeconds = 60, -- a party's harbor stays joinable from this server (as Harbors.ClaimSeconds)
	},
	-- [cycle 17, M5c1] The steal layer (StealService, StealRules, CargoService, BankService, HullService's
	-- PvP rule). Read only on an open-sea server; every live server stays a Harbor until M5g.
	Steal = {
		GrabHoldSeconds = 2, -- the StealPrompt hold: a victim nearby has time to react
		HoldFraction = 0.8, -- Triggered counts only after a server-seen HoldBegan this x the hold earlier
		HoldGraceSeconds = 1.5, -- a HoldBegan older than GrabHoldSeconds + this is stale
		PromptMaxDistance = 6, -- StealPrompt reach from RackBase.StealPoint
		ServerSlackStuds = 2, -- the grab's server reach slack (not Prompts.ServerSlackStuds)
		StealPointOffset = Vector3.new(0, 0.5, 4), -- RackBase-local: the rack's aft edge, top centre
		RayOvershootStuds = 1, -- the rack ray ends this far past StealPoint, inside RackBase
		RayLiftStuds = 1.5, -- the rack ray starts this far above the root (clears the Capstan)
		ShieldSeconds = 300, -- a robbed ship's shield: at most one chest per shield
		RepeatVictimLockSeconds = 900, -- one thief never robs the same victim again this soon
		SafeZoneMarginStuds = 40, -- half a ship length on X and Z: no grab, no PvP hit
		SalvagePercent = 25, -- the victim's salvage; the thief banks the rest x the payout percent
		LevelGapThreshold = 2, -- tiers below the thief that count as a newer player (0 until M5f)
		LowTargetPayoutPercent = 25, -- the thief's payout percent against a newer player
		ProtectionToastDelaySeconds = 4, -- ProtectionOver waits Ui.ToastSeconds + 1
		CheckHz = 4, -- the prompt, Protected and pair-lock refresh, and the carry check (r3)
		RespawnGraceSeconds = 60, -- [cycle 18] after a sink, from the first moment the ship is outside the grown zone
		StowTravelSlackStuds = 16, -- [cycle 18] a stolen stow needs elapsed x 34.8 >= distance - this
		ProtectedShotToastSeconds = 30, -- [cycle 18] at most one ProtectedShot per shooter this often
		VoyagesToastDelaySeconds = 12, -- [cycle 18] the session's first ProtectedVoyages waits past the join toasts
	},
	NewPlayer = {
		ProtectedVoyages = 3, -- equals PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft (StealService asserts)
	},
	-- [cycle 18, M5c2] The splash (StealService, StealRules.splashMiss) and its client view (StealView). Read
	-- only on an open-sea server; every live server stays a Harbor until M5g.
	Splash = {
		Range = 10, -- flat studs from your root to the carrier's root
		ConeDeg = 120, -- the FULL cone: 60 degrees each side of your facing
		CooldownSeconds = 4, -- per evaluated press, hit or miss; a press refused for it never extends it
		ServerCooldownSlackSeconds = 0.5, -- the server charges CooldownSeconds minus this (jitter never refuses a client-allowed press)
		TargetImmunitySeconds = 4, -- a chest grabbed less than this long ago (grabbedAt) cannot be splashed
		ChaseMarkerMaxStuds = 1000, -- the ChaseMarker's MaxDistance (inside StreamingTargetRadius 1024)
		ViewHz = 10, -- StealView's redraw: the cooldown fill, the shield bar, the marker and the ring
	},
	-- [cycle 19, M5d1] Crews (CrewService, CrewRules, BankService's split, StealService's crew-hop test). Read
	-- only on an open-sea server; every live server stays a Harbor until M5g. M5d2 adds the invite rows.
	Crew = {
		MaxSize = 4, -- the captain and up to three members
		LeaveGrabLockSeconds = 180, -- no grab or re-join either way between a player who left a crew and that crew
	},
	-- [M3] Studio only, used when ServerStorage has no DevDataMode, DevStoreTag or [cycle 14]
	-- DevServerMode attribute. Live servers never act on them.
	Dev = {
		StudioDataMode = "Memory",
		StudioStoreTag = "main",
		StudioServerMode = "Harbor", -- [cycle 14] used when ServerStorage has no DevServerMode
		-- [cycle 17, M5c1] Studio DevHooks rivals (StealService.dev, ShipRegistry.devSpawnRival).
		RivalKeyBase = -1000, -- rival owner keys are RivalKeyBase - n (-1001, -1002, ...)
		RivalAbeamStuds = 40, -- a rival spawns this far abeam of your ship (20 studs of water)
		RivalHoldOffset = CFrame.new(4, 5, -13), -- a synthetic carry rests on the rival deck (HullRoot-local)
		RivalMaxTier = 5, -- SpawnRival's tier is a whole number in -5..5
		RivalRackTypes = { "Captain", "Gilded" }, -- a rival's rack, slot 1 then slot 2 (550)
		RivalClearanceSize = Vector3.new(20, 12, 64), -- SpawnRival refuses a colliding part in this hull box
		RivalClearanceOffset = CFrame.new(0, 4, 0), -- the box centre, pivot-local
		RivalCarrierOffset = CFrame.new(-4, 12, 2), -- [cycle 18] RaidMe "carry": the dummy's spot (rival HullRoot-local); a down ray finds the deck
		RivalCarrierRayStuds = 12, -- [cycle 18] that down ray's length
		RivalFarAbeamStuds = 120, -- [cycle 18] SpawnRival "farstarboard" (the travel-floor drill; port 100+ and starboard 150+ hit the cove arms at Berth 3)
		CrewSynthKeyBase = -2000, -- [cycle 19] Studio synthetic crewmates are CrewSynthKeyBase - n (-2001, -2002, ...), below every rival key
	},
}

export type Balance = typeof(Balance)

return deepFreeze(Balance)
