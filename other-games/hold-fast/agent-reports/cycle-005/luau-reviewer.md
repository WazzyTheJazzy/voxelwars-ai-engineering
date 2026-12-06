=== REVIEW REPORT ===
Cycle: 5
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-005/luau-reviewer.md
Architecture: gamemaster/architecture.md
Task: review round 1 of cycle 5: the client-only tutorial guide (GuideRules, GuideView, the HudController hooks), bug #6 (finder bob) and #17 (ReturnButton move)
Scope: MEDIUM — 5 scripts read in full (2909 lines: GuideRules 445, GuideView 1296, HudController 762, Balance 225, Content 181), 12 integration points checked (CourseService.aimPoint, BoardingService.onBoardPrompt, ShipRegistry.findShipPivot, ShipController.publishMotion, TutorialService checks, ShipMath, VoxelParts, UIAnimations, the steering chunk, the walkthrough steering rule, the GuideRules check chunk, the Sloop template and the tagged world parts); out of scope: the 13 unchanged scripts (all server scripts, ShipVisuals, DeckFollow, UIAnimations, ShipMath, VoxelParts), byte counts in Studio equal to the reviewed mirror
Completeness: every in-scope script read to its last line; Studio byte counts GuideRules 13548, GuideView 40042, HudController 24630, Balance 7343, Content 5626 equal the mirror manifest; tails confirmed with script_read (GuideView 1296 "return table.freeze(GuideView)", HudController 762 "startGuide(hud)")
Play session: running per get_studio_state (Play; Client and Server) from mid-review, not started by me; Edit reads were taken before it began, then only script_read, inspect_instance and the fresh mirror

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: During a pin, the guide undoes its own pin-recovery cue (centre/counter-turn ping-pong)
Location: ReplicatedStorage.Shared.GuideRules:212-215 (mirror: ReplicatedStorage/Shared/GuideRules.luau:212); StarterGui.ShipHud.GuideView:177, 361-376, 484-517, 553-600 (mirror: StarterGui/ShipHud/GuideView.luau:177, 361, 484, 553)
Expected: The steering chunk's pin rule (walkthrough ~2576-2627) decides the turn-away direction once, when the pin starts (`recoverNotch = awayFromPin()`). It then holds that notch for the whole recovery and ignores the steering rule meanwhile. The architecture's reviewer focus asks for "the pin rule vs the steering chunk" to match.
Actual: Two things differ from the chunk:
- `pinTurnFor` recomputes the direction every tick. With no buoy in range it follows the sign of NextGateRelDeg, which reads about 0 in the berth lane and flips with noise.
- Once the rudder is hard over in the pin direction, `pinTurn` is nil, but `pinned` is still true, so resolve falls through to the next cues:
  - Walk flow: `rudderNotch ~= 0`, so the cue is RudderCenterButton, every time.
  - Steer flow: with |rel| < 5 or rel on the other side beyond 20°, the rudderCoach hint is RudderCenter or the counter-turn.
  Pressing that button takes the rudder off hard over, so `pinTurn` returns and the cue goes back to the turn-away button. The cues ping-pong for as long as Speed stays under PinClearSpeed (6). A stopped hull turns at only MinTurnFactor 0.3 of the full rate (3°/s), so this lasts several seconds or longer.
Impact: A player who follows the arrows while pinned on a buoy, the pier or a cove arm is told to press the turn, then Centre, then the turn again. The recovery never holds, so the ship can stay pinned. Presentation only: no exploit and no data, and the player can still steer by hand. It is guaranteed in the Walk flow (step 5) whenever a pin happens.
Fix: luau-scripter — apply block A in GuideRules and blocks B-E in GuideView in the same build: while pinned, show the latched turn-away button or Wait, never a later cue, and decide the direction once per pin. architect: record the as-built rule in the GuideRules resolve step 3 and the GuideView pinTurn field, add the two check-chunk cases below, and add "or Wait with the rudder hard over during a pin" to the step-5 row of the per-step GuideCue table.
Verification: the check chunk plus `{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = -2, hint = "RudderCenter" }), "Wait" }` and `{ h({ step = 5, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = 2 }), "Wait" }` returns "0 failed". In play, pin the bow on a buoy with the rudder hard over away from it: three Guide snippet reads 1 s apart all show `cue=Wait` until Speed reaches 6.

A. GuideRules, inside resolveAtHelm.
Current code:
```lua
	local pinTurn = s.pinTurn
	if s.pinned and pinTurn ~= nil then
		return commandCue(pinTurn)
	end
```
Replacement code (complete block, paste as-is):
```lua
	if s.pinned then
		-- The steering chunk's recovery: hold the turn away until the hull moves again. With the
		-- rudder already hard over that way (no pinTurn) show nothing, never a centre or a counter
		-- turn that would undo the recovery.
		local pinTurn = s.pinTurn
		return if pinTurn ~= nil then commandCue(pinTurn) else WAIT_CUE
	end
```

B. GuideView, the sticky snapshot state.
Current code:
```lua
local _pinSlowSince: number? = nil
local _pinned = false
```
Replacement code (complete block, paste as-is):
```lua
local _pinSlowSince: number? = nil
local _pinned = false
local _pinDirection: string? = nil -- decided once when a pin starts, like the chunk's recoverNotch
```

C. GuideView, clearShip.
Current code:
```lua
	_pinned = false
	_pinSlowSince = nil
	_slowSince = nil
end
```
Replacement code (complete block, paste as-is):
```lua
	_pinned = false
	_pinSlowSince = nil
	_pinDirection = nil
	_slowSince = nil
end
```

D. GuideView, the whole pinTurnFor function (lines 484-517).
Current code:
```lua
-- The steering chunk's pin rule: turn away from the nearest buoy close enough, else toward the
-- next gate's side; nil when the rudder is already hard over that way.
local function pinTurnFor(ship: Model, hullRoot: BasePart, rudderNotch: number): string?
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
	local turn
	if best then
		turn = if hullRoot.CFrame:PointToObjectSpace(best).X < 0
			then COMMAND_RUDDER_RIGHT
			else COMMAND_RUDDER_LEFT
	else
		turn = if numberAttribute(ship, "NextGateRelDeg") < 0
			then COMMAND_RUDDER_LEFT
			else COMMAND_RUDDER_RIGHT
	end
	local maxNotch = Balance.Ship.RudderNotchMax
	if
		(turn == COMMAND_RUDDER_RIGHT and rudderNotch >= maxNotch)
		or (turn == COMMAND_RUDDER_LEFT and rudderNotch <= -maxNotch)
	then
		return nil
	end
	return turn
end
```
Replacement code (complete functions, paste as-is):
```lua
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
```

E. GuideView, the whole updateMotionFields function (lines 553-600).
Current code (the lines that change, inside updateMotionFields):
```lua
	if not sailing or speed >= guide.PinClearSpeed then
		_pinned = false
		_pinSlowSince = nil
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
	s.pinTurn = if _pinned then pinTurnFor(ship, hullRoot, s.rudderNotch) else nil
```
Replacement code (complete function, paste as-is over lines 553-600):
```lua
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
		local wanted =
			GuideRules.rudderCoach(numberAttribute(ship, "NextGateRelDeg"), s.rudderNotch)
		if wanted ~= _hint and (_hint == nil or now - _hintSince >= guide.HintHoldSeconds) then
			_hint = wanted
			_hintSince = now
		end
	else
		_hint = nil
	end
	s.hint = _hint
end
```

#2 [LOW]: The finder bob ignores a mid-session reduced-motion change
Location: StarterGui.ShipHud.HudController:670-690 (mirror: StarterGui/ShipHud/HudController.client.luau:670)
Expected: The cycle-5 cue language says "Reduced motion stops them all". GuideView re-reads GuiService.ReducedMotionEnabled on change (GuideView 1264-1269).   Actual: startFinderBob reads the setting once at start. Turning reduced motion on later leaves the MarkerArrow bobbing, and turning it off never starts the bob.
Impact: Accessibility only. A player who turns on reduced motion mid-session still sees the finder bob until they rejoin.
Fix: luau-scripter — replace startFinderBob with the block below. It keeps HudController as the only writer of MarkerArrow, and StyLua checks it on the next touch of HudController.
Current code:
```lua
-- Ship finder bob (bug #6): MarkerArrow travels inside its billboard, so it reads at any distance.
-- It runs whether or not Balance.Guide.Enabled is set; reduced motion leaves the arrow at rest.
local function startFinderBob()
	local bobScale = Balance.Ui.MarkerBobScale
	markerArrow.Size = UDim2.fromScale(1, 1 - bobScale)
	markerArrow.Position = UDim2.fromScale(0, bobScale)
	local readOk, reducedMotion = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	if readOk and reducedMotion then
		return
	end
	local bobInfo = TweenInfo.new(
		Balance.Ui.MarkerBobSeconds,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		BOB_REPEAT_FOREVER,
		true
	)
	TweenService:Create(markerArrow, bobInfo, { Position = UDim2.fromScale(0, 0) }):Play()
end
```
Replacement code (complete block, paste as-is):
```lua
-- Ship finder bob (bug #6): MarkerArrow travels inside its billboard, so it reads at any distance.
-- It runs whether or not Balance.Guide.Enabled is set; reduced motion leaves the arrow at rest,
-- and a change of the setting mid-session starts or stops the bob.
local _finderBob: Tween? = nil

local function reducedMotionOn(): boolean
	local readOk, reducedMotion = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return readOk and reducedMotion == true
end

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

local function startFinderBob()
	local bobScale = Balance.Ui.MarkerBobScale
	markerArrow.Size = UDim2.fromScale(1, 1 - bobScale)
	markerArrow.Position = UDim2.fromScale(0, bobScale)
	applyFinderBob()
	pcall(function()
		GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(applyFinderBob)
	end)
end
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0 hits)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0 hits)
- PolicyService: not applicable, no paid random or trading
- Free text between players: none. The place has 0 TextBoxes (Edit scan, every instance). The guide shows glyphs (▼ ▲) and HelmCommands key names only; no new player-visible words (Content.GuideGlyphs, KeyCap from HelmCommands.Key).
- Client-supplied amount/reward/position/outcome: none. The guide fires no remote; the only FireServer sites are unchanged: HudController 318 (Helm_Command, a Content row index) and 738 (Ship_ReturnRequest, no arguments).

VERIFIED CORRECT:
- Security:
  - GuideView fires nothing (no FireServer or InvokeServer).
  - Its only SetAttribute calls target PlayerGui.ShipHud.GuideLayer (lines 281, 760-761, 1035, 1042), which is client-local. It writes no player, ship or replicated attribute.
  - onUiNotify keeps its typeof (220), integer/NaN (223) and range (226) checks ahead of the new AnchorRaising branch (229-233).
  - Pulses run at 0.9-1.0 s; there is no flashing or gambling-style motion.
- Data: no DataStore, no schema; the 13 unchanged scripts have the same byte counts in Studio as the reviewed cycle-4 mirror.
- Memory and lifecycle:
  - The render step is bound only on a World or Button cue (applyCue 1142-1143) and unbound on the key change to Off or Wait (setRenderBound 1098-1108).
  - The Heartbeat tick disconnects on Off (1121-1130). The attribute listeners stay, so a restart re-arms it.
  - start() runs once (1237 guard). The ship AttributeChanged connection is disconnected in clearShip (362-366) on a ship change.
  - The tag caches drop entries on InstanceRemoved. Every cache is bounded by world instances.
  - HudController adds one tween and no new per-player table.
  - refresh() cannot re-enter (1168 guard) and is pcall-wrapped.
  - Respawn: CharacterAdded clears _root (1288-1291).
- Per frame:
  - The render path (render 1077, renderWorld 1045, placeWorldCue 969, worldPoint 907, renderButton 1059) reads cached parts and the cached GuideLayer geometry only.
  - Every FindFirstChild and GetTagged is in tick or start code (387, 401, 404, 445, 462-465, 354, 1182, 1249).
  - edgePlacement returns scalars and allocates nothing. Properties are written on change only.
- One writer:
  - Every GuideView property write (752-770, 803-839, 941-964, 1064, 1073, 1258-1259) targets TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap, GuideHalo or HaloStroke. The pointer and halo are parented into the button, and no button property is written.
  - HudController alone writes OwnShipMarker (572-578) and MarkerArrow (674-689).
  - The git diff of HudController removes only two lines: the Enabled line (now 575, `not isAboardOwnShip() and not _guideActive`) and one header comment.
  - UIAnimations touches only GuiButtons, so the TextLabel pointer and the Frame halo are untouched.
- Cross-system:
  - Aim point = CourseService.aimPoint (115-130): the same `gate == 0 and HullRoot.Z > LaneExitZ` test, then (pivot.X, SeaLevelY, LaneExitZ - LaneExitLeadStuds), else the GateTrigger of GateIndex gate+1. GateIndex 1-4 are verified on the 4 CourseGate-tagged GateTriggers. The fallback along NextGateBearingDeg uses ShipMath.forward, which matches bearingDeg's convention.
  - Moored = BoardingService.onBoardPrompt (298-304): the same `<= MooredMaxDistance` (30) test.
  - The client pivot path Workspace.Map.HarborCove.Berth<i>.ShipPivot is, for all 4 berths, the Berth-tagged Bollard's parent's ShipPivot, which is what ShipRegistry.findShipPivot resolves.
  - The Speed attribute is the horizontal HullRoot assembly speed (ShipController 85-90), the chunk's `flat`. PinSpeed 1.5, PinSeconds 2, PinBuoyStuds 40 and the turn-away sign match the chunk; only the recovery hold differs (#1).
  - rudderCoach uses the walkthrough rule's 20° and 5° levels by sign.
  - The architecture's check chunk, traced by hand, gives the expected value for all 29 resolve cases, 6 coach cases and 6 edge cases. validate() finds 43/43 Balance.Guide keys and every GuideButtons Command whose HelmCommands Button equals its Id.
  - resolve covers all 7 FLOWS in each of the three branches (off ship, at the helm, standing). The final gate cue is reachable only in Steer.
  - Sloop template centres: HelmPedestal (0,9.5,27), LadderPort/Starboard (±11,-1,0), Capstan union (0,6,-12), BoardPoint attachment (0,8.5,5). These give the walkthrough's (0,14.5,27), (0,11,-12) and (-16,2,3).
  - Content.MessageIndex.AnchorRaising exists (row 4).
  - Each of the 8 GuideButtons Ids names exactly one ShipHud descendant. ClipsDescendants is false on every target and on its ancestors up to ShipHud.
- UI tree and #17:
  - GuideLayer has 15 instances with the UI Brief sizes and anchors. Every guide GuiObject is Active false and Interactable false; the world markers, pointer and halo start hidden.
  - ReturnButton sits at (0.61,0.62)/(0.16,0.13), clear of ActionButton (x 0.41-0.59). MarkerArrow rests at (1,0.8)/(0,0.2).
  - ShipHud: ResetOnSpawn false, IgnoreGuiInset true, ZIndexBehavior Sibling. OwnShipMarker: ResetOnSpawn false, so HudController's references survive a respawn.
- Conventions:
  - All 18 scripts start with --!strict. The new code has no wait/spawn/delay and no Instance.new.
  - Literals are named constants (HALF, UNSET, EPSILON, turn degrees, BOB_REPEAT_FOREVER); every tunable is in Balance.Guide or Balance.Ui.
  - Descriptive names throughout.
  - The scripter's as-built deviations (a)-(f), for example FindFirstChild instead of WaitForChild for GuideView and debug points on the tick, are sound. They are the architect's to record (scripter issue #3).
- Not confirmed:
  - Click-through under the halo on ActionButton, AnchorButton, LeaveHelmButton and SailUpButton (walkthrough steps 4, 6, 7, 8 and 10; HIGH if a click fails to change the server attribute).
  - The projection check and the Edge bounds on a rendering client (walkthrough step 6, and every Edge read).
  - The step-2 leg from the plank onto the deck: onGangplank uses a 5-stud radius around the plank centre. If the deck edge lies beyond it, the cue can flip back to World:Gangplank for a moment before AboardShipId arrives. Three Guide snippet reads while crossing show it.
  - The KeyCap appears only with PreferredInput KeyboardAndMouse (desktop key=R at step 3).
  - The #1 fix in play: a pinned bow reads cue=Wait with the rudder hard over.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (block A in GuideRules and blocks B-E in GuideView in one build, then the architect's rule and check-chunk update), then #2

VERDICT: NEEDS FIXES
