=== CYCLE 6 PATCHES ===
### P1 — header: echo cycle 6
<<<<<<< FIND
Cycle: 5 | Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-005/roblox-architect.md
=======
Cycle: 6 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-006/roblox-architect.md
>>>>>>> REPLACE
### P2 — header: task
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C for M1: tutorial guidance arrows (Aiden: "Can we add arrows pointing to where the user needs to go?"), decided from three explored designs and two judgings, folding in LOW #6, #16 and #17, as patches to the cycle-4 document.
=======
Architecture: gamemaster/architecture.md | Task: TYPE C "M1 polish": the steering chunk's close-gate rule and the coach (computer-player cycle-5 issue #1), and bugs #7, #8, #15 and #18, as patches to the cycle-5 document.
>>>>>>> REPLACE
### P3 — header: feature
<<<<<<< FIND
Feature: M1 tutorial guide. One amber "go here" arrow, or one "press this" pointer and ring; an off-screen edge arrow; client-only, 0 parts, 0 remotes.
=======
Feature: M1 polish. A close-gate steering rule for the chunk and the coach, the step-done pulse and toast slide, button feedback numbers taken from Balance, the helm-exit hand-back warning, and an edge track sized to the arrow. 0 parts, 0 remotes, 0 new scripts.
>>>>>>> REPLACE
### P4 — header: originality carried
<<<<<<< FIND
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4 and 5 change no loop, metadata or place structure
=======
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4-6 change no loop, metadata or place structure
>>>>>>> REPLACE
### P5 — header: budget
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 5 adds 0)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 6 adds 0)
>>>>>>> REPLACE
### P6 — place state
<<<<<<< FIND
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done. Cycle 5 adds 2 ModuleScripts (GuideRules, GuideView) and 0 parts (Build Order, "M1 guide round").
=======
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done. Cycle 5 adds 2 ModuleScripts (GuideRules, GuideView) and 0 parts (Build Order, "M1 guide round"). Cycle 6 adds no script and no part (18 scripts; Build Order, "M1 polish round").
>>>>>>> REPLACE
### P7 — Cycle 6 changelog
<<<<<<< FIND
## Originality Check
=======
## Cycle 6 (M1 polish, TYPE C-SYSTEMIC)
Cycle 5's play-test and reviews left one test-transport failure and four LOW bugs. This revision fixes them with 0 parts, 0 remotes and 0 new scripts (18 stay). Server authority does not change; the only server edit is one HelmService log line.
- **Close-gate steering (computer-player cycle-5 issue #1, MEDIUM).**
  - **Cause.** A ship holding a rudder notch sails a fixed circle.
    - R = Ship.SailSpeeds[3] / rad(Ship.MaxTurnDegPerSec) ≈ 126 studs at ±2, at any speed from 6.6 studs/s, because ShipMath.turnRate scales the rate with speed. The circle at ±1 has radius 2R ≈ 252.
    - A gate inside the circle never comes dead ahead: the bearing stays above acos(d/R), where d is the gate's distance from the circle's centre.
    - At the FinishGate the chunk held ±2 with the gate inside that circle, and circled for 315 s with rel between 20° and 130°.
  - **Easing alone is not enough.** Both circles touch the bow's track on the same side, so the ±1 circle contains the ±2 one. A gate that ±2 cannot reach, ±1 cannot reach either.
    - Round 1's hand-eased turn converged only because the wide arc drifted the ship out of the hard circle.
    - The 5..20° ±1 band has the same trap. At 20° and 100 studs the gate is inside the ±1 circle, so the bearing sticks near 20°.
  - **Rule** (walkthrough, Controls). The chunk and the coach both apply it. D is the flat distance to the next GateTrigger and a = |rel|:
    - a ≤ 5 → centre;
    - D < 2R·sin a (the gate is inside the ±2 circle) → centre, and run straight until the gate is outside;
    - a > 20, or D < 4R·sin a (inside the ±1 circle) → ±2;
    - otherwise → ±1.
    - With D unknown (the lane exit, or a trigger not streamed in) this is the cycle-4 rule. On the gate-to-gate legs it picks the same notch as before.
  - **Why centre and not ease inside the ±2 circle.**
    - A straight run opens the distance fastest: at most about 21 s.
    - A player reads "straighten up" at once, and the coach can show it without a counter-turn button.
    - Both converge. Straightening, coming round and running in costs about 50 s.
  - **Coach.** A coach follower usually sits at ±1: the coach asks for one press, then goes quiet.
    - Right after Gate2, Gate3 lies 224 studs away at 43°. That is inside the ±1 circle and outside the ±2 one, so a follower could circle Gate3 with no cue. The computer-player's ±2 orbit had no cue either.
    - `rudderCoach` now takes the gate distance:
      - Centre while turning toward a gate inside the ±2 circle;
      - the same turn button again while at ±1 toward a gate inside the ±1 circle;
      - otherwise the cycle-5 sign rule.
  - The chunk reports `close=` and `dist=`. Step 10 allows 240 s.
- **Step-done pulse and toast slide (bug #7).** HudController owns both elements and the server pushes they react to.
  - A StepDone toast pulses TutorialPanel through its UIScale `StepPulse`: 1 → 1.08 → 1, 0.4 s in all.
  - Every toast, gate passed included, slides 0.02 down into place: 0.3 s, Back Out.
  - Reduced motion shows both at rest, and a change to it mid-session rests a running one at once.
  - TutorialPanel is re-anchored at its top centre (the same box), so the pulse grows evenly.
  - UIAnimations and GuideView's elements are untouched.
- **Button feedback numbers (bug #8).** One source of truth: UIAnimations requires Balance and reads Ui.ButtonHoverLift 0.08, ButtonPressScale 0.97, ButtonHoverSeconds 0.15 and ButtonPressSeconds 0.08 (the values it shipped with). It keeps no literal fallback and stays visual only.
- **Helm-exit hand-back warning (bug #15).** `handBackNow` returns whether it handed back. `tryHelmExit` warns `placed, not handed back` when a placed character stays server-owned. This is the luau-reviewer's code from cycle 4, round 5, issue #1. Logging only.
- **Edge arrow on short screens (bug #18).**
  - **The cause is EdgeArrow's 40-px MinSize, not the rotation or the aspect.**
    - Rotated 45°, EdgeGlyph's 0.7 box spans ±0.495 of the arrow, inside EdgeDisc's ±0.5, so shrinking the glyph changes nothing.
    - On a layer under 444 px the arrow is taller than 0.09 of the height. Under 345 px its bottom crosses 0.62 (0.6245 at 320 px), whatever the aspect.
  - **Fix.** `edgePlacement` takes the arrow's real half height and tightens the track, so the whole arrow, nudge included, stays in Guide.EdgeKeepOutTopY..EdgeKeepOutBottomY (0.255..0.615).
    - At the design size the track stays 0.33..0.55.
    - A 320-px layer gets a track bottom of 0.5405.
- **Walkthrough.**
  - The steering rule and the chunk change, and so does row 5's coach check.
  - The Guide snippet adds `gd` and `eh`, and there is an Edge keep-out check.
  - A Motion probe runs at step 7. It drops the anchor through the AnchorButton's own remote index, so AnchorButton's click-through is checked at steps 4 and 10 instead.
  - Steps 6 and 8 add console checks for #15.
  - The GuideRules check gains 10 coach cases and 4 edge cases. It runs in a play session or against clones.
- **Unchanged:**
  - every remote, replicated attribute and server rule;
  - Content;
  - the world (156 parts) and the Sloop (158);
  - CourseService, TutorialService, BoardingService, ShipController, ShipRegistry, Main, ShipVisuals, DeckFollow, ShipMath, VoxelParts and RateLimiter.

## Originality Check
>>>>>>> REPLACE
### P8 — HelmService spec: handBackNow returns (bug #15)
<<<<<<< FIND
  3. **Hand back** in the same step, with the as-built guards below. In the exit this code runs inside the thread above, not in its own `task.defer`:
  ```lua
  task.defer(function()
  	local root = player.Parent and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  	if player.Parent and root and root.Parent and root:IsDescendantOf(workspace) and root:CanSetNetworkOwnership() then
  		pcall(root.SetNetworkOwner, root, player)
  	end
  end)
  ```
  Without this, the character stays server-owned after LeaveHelm: the player's input stops moving it, and DeckFollow's writes are ignored. Space, the mobile jump button and `LeaveHelm` all end up here.
  - If the guards never pass in time: no placement, and no hand-back unless the root heads its own assembly (never hand the ship to a client). Warn once.
=======
  3. **Hand back** in the same step, inside the thread above (never in its own `task.defer`), under the as-built guard. `handBackNow` returns whether it handed back. This is cycle 6, bug #15, using the luau-reviewer's code from cycle 4, round 5, issue #1:
  ```lua
  local function handBackNow(player: Player): boolean
  	local character = player.Parent and player.Character
  	local root = character and character:FindFirstChild("HumanoidRootPart")
  	if player.Parent and root and root:IsA("BasePart") and root.Parent and root:IsDescendantOf(workspace)
  		and root.AssemblyRootPart == root and root:CanSetNetworkOwnership() then
  		local handedBack = pcall(root.SetNetworkOwner, root, player)
  		return handedBack
  	end
  	return false
  end
  ```
  - After the placement, `tryHelmExit` runs `if not handBackNow(player) then warn("HelmService: the helm exit for " .. player.Name .. " placed, not handed back") end`.
    - That character is still server-owned and in Characters, which never collide with Ships on the server, so it would sink through the quarterdeck. The warning says why.
    - There is no retry.
  - `handBack`'s `task.defer`, the ship-gone call and the timeout call ignore the result. The timeout already warns "timed out; not placed".
  Without the hand-back, the character stays server-owned after LeaveHelm: the player's input stops moving it, and DeckFollow's writes are ignored. Space, the mobile jump button and `LeaveHelm` all end up here.
  - If the guards never pass in time: no placement, and no hand-back unless the root heads its own assembly (never hand the ship to a client). Warn once.
>>>>>>> REPLACE
### P9 — HudController: pulse and slide (bug #7)
<<<<<<< FIND
  - HudController stays the only writer of OwnShipMarker, MarkerArrow and every ShipHud button property.
=======
  - HudController stays the only writer of OwnShipMarker, MarkerArrow and every ShipHud button property. From cycle 6 it is also the only writer of TutorialPanel's placement, TutorialPanel.StepPulse.Scale and Toast.Position.
- **Step-done pulse and toast slide (cycle 6, bug #7).** Both react to server pushes, so the owner of both elements runs them. UIAnimations and GuideView never touch them, and no guide element changes.
  - At start:
    - `toastRest = toast.Position` (the Edit value, (0.30,0.19));
    - `stepPulse = tutorialPanel:FindFirstChild("StepPulse")` if it is a UIScale. Otherwise warn once and skip the pulse.
  - **Pulse.** In `onUiNotify`, after the range check, when the index is `Content.MessageIndex.StepDone`:
    - cancel a running pulse and set Scale 1;
    - unless `reducedMotionOn()`, play `TweenService:Create(stepPulse, TweenInfo.new(Ui.StepPulseSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { Scale = Ui.StepPulseScale })`. It reverses to 1, 0.4 s in all.
    - With AnchorPoint (0.5,0) the top stays at 0.02 and the bottom peaks at 0.117, above the CompassBar (0.12).
  - **Slide.** `showToast` runs it for every toast, gate passed included. It first cancels a running slide.
    - Under reduced motion it sets `toast.Position = toastRest`.
    - Otherwise it sets `toastRest - UDim2.fromScale(0, Ui.ToastSlideScale)` (y 0.17, the CompassBar's bottom edge), then tweens Position to `toastRest` with `TweenInfo.new(Ui.ToastSlideSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out)`.
    - Text, Visible and the hide timer are unchanged.
  - **Reduced motion, live.** The one `ReducedMotionEnabled` connection made in startFinderBob now calls `applyReducedMotion()`. It runs applyFinderBob. Then, if reduced motion is on, it cancels a running pulse or slide and rests them (Scale 1, `toastRest`).
>>>>>>> REPLACE
### P10 — GuideRules: 46 required keys
<<<<<<< FIND
  - each missing Balance.Guide key (`REQUIRED_GUIDE_KEYS`: all 44 Guide rows of Config, `OverboardLatchSeconds` included);
=======
  - each missing Balance.Guide key (`REQUIRED_GUIDE_KEYS`: all 46 Guide rows of Config, including `OverboardLatchSeconds`, `EdgeKeepOutTopY` and `EdgeKeepOutBottomY`);
>>>>>>> REPLACE
### P11 — GuideRules: close-gate coach (issue #1)
<<<<<<< FIND
- **`rudderCoach(relDeg, rudderNotch): string?`**
  - rel > Guide.SteerTurnDeg and notch ≤ 0 → RudderRight;
  - rel < −SteerTurnDeg and notch ≥ 0 → RudderLeft;
  - |rel| < SteerCenterDeg and notch ≠ 0 → RudderCenter;
  - otherwise nil.
  - Both levels are exclusive: it turns only at |rel| > SteerTurnDeg and centres only at |rel| < SteerCenterDeg. The steering chunk and the walkthrough rule centre at |rel| ≤ 5. The two differ only at exactly 5°, where the chunk has already centred the rudder and the coach shows nothing, so the difference is harmless.
=======
- **`rudderCoach(relDeg, rudderNotch, gateDistance: number?): string?`** (cycle 6: the walkthrough steering rule, by sign).
  - Definitions:
    - a = |rel|;
    - side = +1 for rel > 0, else −1;
    - toward = rudderNotch × side (> 0 means turning toward the gate);
    - R = Ship.SailSpeeds[#SailSpeeds] / rad(Ship.MaxTurnDegPerSec), about 126 studs;
    - chord = 2R·sin a.
  - The first match wins:
    1. a < SteerCenterDeg and notch ≠ 0 → RudderCenter.
    2. gateDistance is finite and below chord (the gate is inside the ±2 circle, so no turn toward it can point at it) → RudderCenter when toward > 0, else nil. Straightening or turning away both open room.
    3. gateDistance is below 2 × chord (inside the ±1 circle) and 0 < toward < Ship.RudderNotchMax → the turn button again (RudderRight when side > 0, else RudderLeft). Only the hard turn reaches.
    4. a > SteerTurnDeg and toward ≤ 0 → RudderRight or RudderLeft by side (the cycle-5 rule).
    5. Otherwise nil.
  - A nil, NaN or infinite gateDistance skips rules 2-3, which is exactly the cycle-5 coach.
  - Rules 1 and 4 stay exclusive (turn past 20, centre inside 5). The chunk centres at a ≤ 5, so the two differ only at exactly 5°, which is harmless.
  - Rule 2 is the only cue that undoes a turn toward the gate, and it shows only while the gate is inside the ±2 circle. Rule 3 repeats the button just pressed, so it never flips between buttons.
>>>>>>> REPLACE
### P12 — GuideRules: height-aware edge track (bug #18)
<<<<<<< FIND
- **`edgePlacement(qx, qy, behind, side, aspect): (x, y, rotDeg)`**
=======
- **`edgePlacement(qx, qy, behind, side, aspect, halfHeight: number?): (x, y, rotDeg)`**
  - **halfHeight** (cycle 6, bug #18) is the arrow's real half height in GuideLayer scale (GuideView's `_edgeHalfHeight`). When it is given:
    - the lines below use minY = max(EdgeMinY, EdgeKeepOutTopY + EdgeNudgeScale + halfHeight) in place of EdgeMinY, and maxY = min(EdgeMaxY, EdgeKeepOutBottomY − EdgeNudgeScale − halfHeight) in place of EdgeMaxY. If they cross, both become their mean.
    - the behind dock's y is EdgeBehindY clamped into minY..maxY.
    - So the whole arrow, nudge included, stays in 0.255..0.615: the track is 0.33..0.55 at 0.045, and maxY is 0.5405 at 0.0625 (a 320-px layer).
  - With halfHeight nil the track is EdgeMinY..EdgeMaxY, as in cycle 5.
>>>>>>> REPLACE
### P13 — GuideView: gate distance for the coach
<<<<<<< FIND
  - **hint**: rudderCoach at the helm, held at least Guide.HintHoldSeconds; nil off the helm.
=======
  - **hint**: `rudderCoach(NextGateRelDeg, rudderNotch, gateDistance)` at the helm, held at least Guide.HintHoldSeconds; nil off the helm.
  - **gateDistance** (`_gateDistance`, cycle 6): the flat distance from HullRoot to the aim point while gateTarget is a CourseGates Name and its GateTrigger is streamed in.
    - It is nil for the lane exit and for the bearing fallback, so the coach keeps the cycle-5 rule there (the chunk's "far").
    - buildSnapshot calls updateGateTarget before updateMotionFields, so the distance and the hint come from the same tick.
>>>>>>> REPLACE
### P14 — GuideView: edge half height
<<<<<<< FIND
      - EdgeGlyph.Rotation = rotDeg.
=======
      - EdgeGlyph.Rotation = rotDeg.
      - edgePlacement's 6th argument is `_edgeHalfHeight` (cycle 6, bug #18) = max(EdgeArrow.Size.Y.Scale × layer height, `_edgeMinPx`) / (2 × layer height).
        - readLayerGeometry recomputes it; it is nil while the height is 0.
        - `_edgeMinPx` is the MinSize.Y of EdgeArrow's UISizeConstraint, read once in start (0 if there is none).
        - It is 0.045 on a layer of 444 px or more, and 0.0625 at 320 px.
>>>>>>> REPLACE
### P15 — GuideView: debug attribute
<<<<<<< FIND
  - GuideCue; GuideStep (0 when Off); GuideFlow; GuideKey;
=======
  - GuideCue; GuideStep (0 when Off); GuideFlow; GuideKey; GuideGateDistance (cycle 6: `_gateDistance` in whole studs, nil when unknown, written on change in applyCue);
>>>>>>> REPLACE
### P16 — Config: turn radius row
<<<<<<< FIND
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController | turn radius about 126 studs at half sail and full rudder (turn factor 12/22), about 252 at rudder ±1 |
=======
| Ship.MaxTurnDegPerSec [M1] | number | 10 | ShipController (ShipMath.turnRate), GuideRules.rudderCoach, the steering chunk | turn radius R = SailSpeeds[3] / rad(this) ≈ 126 studs at full rudder at any speed from 6.6 studs/s (MinTurnFactor × 22); 2R ≈ 252 at rudder ±1. The close-gate rule uses R (cycle 6) |
>>>>>>> REPLACE
### P17 — Config: Ui rows (bugs #7, #8)
<<<<<<< FIND
| Ui.MarkerBobScale / MarkerBobSeconds [M1] | number | 0.2 / 0.45 | HudController | finder bob (bug #6): MarkerArrow travels 0.2 of the billboard height, 0.45 s each way (about 1.1 Hz), inside the billboard; independent of Guide.Enabled (cycle 5) |
=======
| Ui.MarkerBobScale / MarkerBobSeconds [M1] | number | 0.2 / 0.45 | HudController | finder bob (bug #6): MarkerArrow travels 0.2 of the billboard height, 0.45 s each way (about 1.1 Hz), inside the billboard; independent of Guide.Enabled (cycle 5) |
| Ui.ButtonHoverLift / ButtonPressScale / ButtonHoverSeconds / ButtonPressSeconds [M1] | number | 0.08 / 0.97 / 0.15 / 0.08 | UIAnimations | hover colour lift (added to R, G and B, capped at 1), press scale, and the hover and press tween times. They are UIAnimations' only numbers, read from here (cycle 6, bug #8; the values it shipped with) |
| Ui.StepPulseScale / StepPulseSeconds [M1] | number | 1.08 / 0.2 | HudController | step-done pulse (bug #7): TutorialPanel.StepPulse.Scale goes to 1.08 and back, 0.2 s each way (Quad Out). The panel's bottom peaks at 0.117, above the CompassBar (0.12) |
| Ui.ToastSlideScale / ToastSlideSeconds [M1] | number | 0.02 / 0.3 | HudController | toast slide (bug #7): each toast starts 0.02 above its rest y 0.19, at the CompassBar's bottom edge (0.17), and settles in 0.3 s (Back Out) |
>>>>>>> REPLACE
### P18 — Config: coach needs no row
<<<<<<< FIND
| Guide.SteerTurnDeg / SteerCenterDeg / HintHoldSeconds [M1] | number | 20 / 5 / 0.8 | GuideRules, GuideView | the walkthrough steering rule's two levels, used by sign; a hint holds at least 0.8 s |
=======
| Guide.SteerTurnDeg / SteerCenterDeg / HintHoldSeconds [M1] | number | 20 / 5 / 0.8 | GuideRules, GuideView | the walkthrough steering rule's two levels, used by sign; a hint holds at least 0.8 s. The close-gate cues (cycle 6) need no row: they take R from Ship.SailSpeeds and Ship.MaxTurnDegPerSec |
>>>>>>> REPLACE
### P19 — Config: keep-out rows (bug #18)
<<<<<<< FIND
| Guide.EdgeNotchMaxX / EdgeNotchMaxY / EdgeBehindY [M1] | number | 0.30 / 0.46 / 0.5 | GuideRules | the chat-window notch cut from the track (UI Brief corner plus 0.01); y of a behind-camera dock |
=======
| Guide.EdgeNotchMaxX / EdgeNotchMaxY / EdgeBehindY [M1] | number | 0.30 / 0.46 / 0.5 | GuideRules | the chat-window notch cut from the track (UI Brief corner plus 0.01); y of a behind-camera dock |
| Guide.EdgeKeepOutTopY / EdgeKeepOutBottomY [M1] | number | 0.255 / 0.615 | GuideRules | the whole edge arrow (centre ± its real half height ± EdgeNudgeScale) stays in this band, 0.005 clear of the Toast (≤ 0.25) and of the ActionButton/ReturnButton band and thumbstick line (0.62). edgePlacement tightens the track by the half height, which passes 0.045 below a 444-px layer because of the 40-px MinSize. The design track stays 0.33..0.55 (cycle 6, bug #18) |
>>>>>>> REPLACE
### P20 — UI Brief: TutorialPanel re-anchored, StepPulse
<<<<<<< FIND
  TutorialPanel   Frame  Pos (0.30,0.02) Size (0.40,0.09)  StepIcon, StepText, StepCounter (TextLabels)
=======
  TutorialPanel   Frame  AnchorPoint (0.5,0) Pos (0.5,0.02) Size (0.40,0.09)  StepIcon, StepText, StepCounter (TextLabels), StepPulse (UIScale)   (cycle 6, bug #7: the same box, x 0.30..0.70, anchored at its top centre so the pulse grows evenly)
>>>>>>> REPLACE
### P21 — UI Brief: Toast rest and slide
<<<<<<< FIND
  Toast           TextLabel Pos (0.30,0.19) Size (0.40,0.06)
=======
  Toast           TextLabel Pos (0.30,0.19) Size (0.40,0.06)   (the rest position; each toast slides in from y 0.17, cycle 6)
>>>>>>> REPLACE
### P22 — UI Brief: ownership of #7 and #8
<<<<<<< FIND
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, palette colours, and one `UIAnimations` LocalScript (step-done pulse, gate-passed toast slide). The voxel rules apply to the world, not the UI.
=======
- **ui-designer polishes:** UICorner, UIStroke, UIAspectRatioConstraint on buttons, palette colours, and one `UIAnimations` LocalScript. UIAnimations does button hover and press only, and its four numbers are the Balance.Ui Button* rows (cycle 6, bug #8).
  - The step-done pulse and the toast slide react to server pushes, so HudController runs them (cycle 6, bug #7). ui-designer judges their look and proposes Balance.Ui values.
  - The voxel rules apply to the world, not the UI.
>>>>>>> REPLACE
### P23 — UI Brief: edge track keep-out
<<<<<<< FIND
  - **Edge track (fix round F4).** The arrow's centre stays in y 0.33..0.55, so the whole arrow (± half its 0.09 height, ± the 0.012 nudge) spans y 0.273..0.607.
=======
  - **Edge track (fix round F4; cycle 6, bug #18).** At the design size the arrow's centre stays in y 0.33..0.55, so the whole arrow (± half its 0.09 height, ± the 0.012 nudge) spans y 0.273..0.607.
    - On a layer under 444 px, the 40-px MinSize makes the arrow taller than 0.09. edgePlacement then tightens the track by the real half height, so the whole arrow always stays in Guide.EdgeKeepOutTopY..EdgeKeepOutBottomY (0.255..0.615).
>>>>>>> REPLACE
### P24 — UI Brief: script-owned list
<<<<<<< FIND
    - MarkerArrow Position and Size.
=======
    - MarkerArrow Position and Size.
    - TutorialPanel's AnchorPoint and Position, TutorialPanel.StepPulse.Scale, and Toast.Position (HudController's pulse and slide, cycle 6).
>>>>>>> REPLACE
### P25 — Signature Moment 1 builder
<<<<<<< FIND
   - Built by: ShipVisuals (scripter; it also creates the `Wake` emitter, D6), the SailFurled/SailHalf/SailFull Parts (world-builder), and a HUD pulse (ui-designer).
=======
   - Built by: ShipVisuals (scripter; it also creates the `Wake` emitter, D6), the SailFurled/SailHalf/SailFull Parts (world-builder), and the step-done pulse on TutorialPanel (HudController, cycle 6; the look is ui-designer's).
>>>>>>> REPLACE
### P26 — Signature Moment 2 builder
<<<<<<< FIND
   - Built by: CourseService and ShipVisuals (scripter), the buoys and flags (world-builder), and the toast (ui-designer).
=======
   - Built by: CourseService and ShipVisuals (scripter), the buoys and flags (world-builder), and the toast slide (HudController, cycle 6; the look is ui-designer's).
>>>>>>> REPLACE
### P27 — Script Modifications: Cycle 6
<<<<<<< FIND
**Cycle 5** (tutorial guide; CURRENTLY = the cycle-4 as-built mirror).
=======
**Cycle 6** (M1 polish; CURRENTLY = the cycle-5 as-built mirror, 18 scripts).
- **Balance.** CHANGE:
  - 8 Ui rows: ButtonHoverLift, ButtonPressScale, ButtonHoverSeconds, ButtonPressSeconds, StepPulseScale, StepPulseSeconds, ToastSlideScale and ToastSlideSeconds;
  - 2 Guide rows: EdgeKeepOutTopY and EdgeKeepOutBottomY;
  - each with the Config default and a comment. Balance stays deep-frozen, and each row has one reader.
- **GuideRules.**
  - CURRENTLY: `rudderCoach(rel, notch)` works by sign; `edgePlacement` uses EdgeMinY..EdgeMaxY; there are 44 required Guide keys.
  - CHANGE:
    - `rudderCoach(relDeg, rudderNotch, gateDistance?)` and `edgePlacement(..., halfHeight?)` (Scripts Detail);
    - the two keep-out keys join REQUIRED_GUIDE_KEYS (46).
  - READS (added): Ship.SailSpeeds, Ship.MaxTurnDegPerSec, Ship.RudderNotchMax, Guide.EdgeKeepOutTopY and Guide.EdgeKeepOutBottomY.
  - EDGE CASES:
    - a nil, NaN or infinite distance gives the cycle-5 coach;
    - rel 0 or ±180 gives chord 0, which is never close;
    - a nil halfHeight keeps EdgeMinY..EdgeMaxY;
    - crossing bounds collapse to their mean.
- **GuideView.**
  - CURRENTLY: buildSnapshot runs updateMotionFields (the hint) before updateGateTarget, and edgePlacement gets 5 arguments.
  - CHANGE:
    - updateGateTarget runs first;
    - `_gateDistance` feeds the coach and the GuideGateDistance attribute;
    - `_edgeMinPx` (read in start) and `_edgeHalfHeight` (computed in readLayerGeometry) feed edgePlacement.
  - EDGE CASES:
    - the lane exit, the bearing fallback or no ship: distance nil;
    - a layer height of 0: halfHeight nil;
    - a resize recomputes it.
- **HudController (bug #7).**
  - CURRENTLY: toasts appear at rest, and nothing pulses.
  - CHANGE: the pulse, the slide and `applyReducedMotion` (Scripts Detail). In Edit, TutorialPanel gets AnchorPoint (0.5,0) and Position (0.5,0,0.02,0) (the same box) and a child UIScale `StepPulse` (Scale 1).
  - READS: Ui.StepPulseScale, Ui.StepPulseSeconds, Ui.ToastSlideScale and Ui.ToastSlideSeconds.
  - EDGE CASES:
    - GatePassed and then CourseComplete in one frame: the slide restarts for the newer text;
    - StepDone during a pulse: the pulse restarts from 1;
    - reduced motion on at start or mid-tween: rest at once;
    - StepPulse missing: warn once and skip the pulse.
- **UIAnimations (bug #8).**
  - CURRENTLY: the literals HOVER_LIFT 0.08, PRESS_SCALE 0.97, 0.15 s and 0.08 s.
  - CHANGE:
    - require Balance (`ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance")`);
    - set HOVER_LIFT and PRESS_SCALE from Ui.ButtonHoverLift and Ui.ButtonPressScale;
    - build HOVER_INFO and PRESS_INFO from Ui.ButtonHoverSeconds and Ui.ButtonPressSeconds (Quad, Out, as now);
    - no literal fallback.
  - EDGE CASES: if Balance cannot load, only hover and press feedback stop, because HudController is a separate script.
- **HelmService (bug #15).**
  - CURRENTLY: handBackNow returns nothing, so a failed hand-back after the placement is silent.
  - CHANGE: the replacement code in reports/cycle-004/luau-reviewer-round5.md #1, as written (Scripts Detail, helm exit step 3).
  - EDGE CASES: there is no retry, because a welded root must never be handed over. handBack's defer, the ship-gone call and the timeout ignore the result.
- **Unchanged code:** Main, ShipRegistry, ShipController, BoardingService, CourseService, TutorialService, RateLimiter, Content, ShipMath, VoxelParts, ShipVisuals, DeckFollow.

**Cycle 5** (tutorial guide; CURRENTLY = the cycle-4 as-built mirror).
>>>>>>> REPLACE
### P28 — Build Order: M1 polish round
<<<<<<< FIND
7. **Game Master:** move #6, #16 and #17 to FIXED with the player's evidence.
=======
7. **Game Master:** move #6, #16 and #17 to FIXED with the player's evidence.

**M1 polish round (cycle 6, C-SYSTEMIC; 0 parts)**
1. **world-builder:** nothing to build. The Game Master skips the call and confirms that Workspace still holds 156 BaseParts.
2. **luau-scripter**, in order (Script Modifications, cycle 6):
   - Balance: the 8 Ui rows and the 2 Guide rows (Config).
   - GuideRules: rudderCoach, edgePlacement, and REQUIRED_GUIDE_KEYS (46).
   - GuideView: the snapshot order, `_gateDistance` and GuideGateDistance, `_edgeMinPx` and `_edgeHalfHeight`.
   - In Edit: TutorialPanel AnchorPoint (0.5,0) and Position (0.5,0,0.02,0), plus its UIScale `StepPulse` (Scale 1).
   - HudController: the pulse, the slide and applyReducedMotion.
   - UIAnimations: the four Balance.Ui reads.
   - HelmService: bug #15.
   - Verify:
     - the GuideRules check below returns `0 failed`;
     - `validate()` returns an empty list;
     - script_grep finds `placed, not handed back` in HelmService and `ButtonHoverLift` in UIAnimations.
3. **luau-reviewer.** Focus:
   - the coach and the chunk follow the walkthrough steering rule line for line: the same R from Ship rows, the same chord tests, the same order;
   - rudderCoach with a nil distance equals cycle 5;
   - the edge clamp keeps 0.255..0.615 for any half height, and the track is unchanged at 0.045;
   - one writer per property: HudController owns TutorialPanel's placement, StepPulse and Toast.Position; UIAnimations touches only GuiButtons; GuideView touches only guide elements;
   - nothing starts under reduced motion, and a mid-session change rests both animations;
   - #15 equals the round-5 block, with no retry;
   - no remote, replicated attribute or server rule changed; every new row has a reader.
4. **ui-designer (#7's look):** watch the pulse and the slide at 1651x1153 and on phone viewports of 844x390 and 800x360. Check that:
   - at the pulse peak the panel's bottom stays at or above 0.12;
   - the toast never covers the CompassBar;
   - the motion reads as a pop, not a flash.
   Propose any retune as Balance.Ui values for luau-scripter. Add nothing for TutorialPanel or Toast to UIAnimations.
5. **roblox-playtester:**
   - Test 2: HelmService contains `placed, not handed back`. UIAnimations reads the four Ui.Button* rows and holds none of the literals 0.08, 0.97 or 0.15.
   - Test 5:
     - TutorialPanel has AnchorPoint (0.5,0), Position (0.5,0,0.02,0) and Size (0.40,0.09);
     - `TutorialPanel.StepPulse` is a UIScale with Scale 1;
     - Toast Position is (0.30,0.19);
     - there is no TextBox.
   - Test 6:
     - the GuideRules check returns `0 failed`, and `validate()` is empty;
     - Balance.Guide has 46 keys (EdgeKeepOutTopY 0.255, EdgeKeepOutBottomY 0.615);
     - Balance.Ui has the 8 new rows at their Config defaults.
   - Test 8: a clean boot, with no GuideView, HudController or UIAnimations warning.
6. **computer-player:** the walkthrough. Report:
   - every steering-chunk output (`close=`, `dist=`);
   - the Motion probe output (step 7);
   - the console after the helm exits (steps 6 and 8);
   - the coach reads against row 5's check;
   - `eh` on any Edge read.
7. **Game Master:** move #7, #8, #15 and #18 to FIXED with the evidence, and close computer-player cycle-5 issue #1 with step 10's outputs.
>>>>>>> REPLACE
### P29 — GuideRules check: where to run it
<<<<<<< FIND
GuideRules check (`execute_luau`, `Edit`):
=======
GuideRules check (`execute_luau`).
- Run it in a play session's `Server` or `Client` datamodel, or in `Edit` against unparented clones of Shared.GuideRules with Config.Balance and Config.Content beside them. A plain Edit require can return the pre-edit Balance (KNOWN GOTCHAS, cycle 4), and cycle 6 edits Balance.
- The coach cases carry the gate distance as their 4th value, and the edge cases carry the half height as their 9th:
>>>>>>> REPLACE
### P30 — GuideRules check: coach cases
<<<<<<< FIND
for i, c in { { 25, 0, "RudderRight" }, { 25, 1 }, { -25, 0, "RudderLeft" }, { 3, 1, "RudderCenter" }, { 3, 0 }, { 12, -1 } } do
	if R.rudderCoach(c[1], c[2]) ~= c[3] then table.insert(fails, "coach " .. i) end
=======
for i, c in { { 25, 0, "RudderRight" }, { 25, 1 }, { -25, 0, "RudderLeft" }, { 3, 1, "RudderCenter" }, { 3, 0 }, { 12, -1 },
	{ 60, 2, "RudderCenter", 80 }, { 60, 0, nil, 80 }, { -60, -2, "RudderCenter", 80 }, { 60, -1, nil, 80 },
	{ 43.3, 1, "RudderRight", 223.6 }, { 43.3, 2, nil, 223.6 }, { 43.3, 1, nil, 400 }, { -15, -1, "RudderLeft", 100 },
	{ 3, 1, "RudderCenter", 50 }, { 25, 0, "RudderRight", 1000 } } do
	if R.rudderCoach(c[1], c[2], c[4]) ~= c[3] then table.insert(fails, "coach " .. i) end
>>>>>>> REPLACE
### P31 — GuideRules check: edge cases
<<<<<<< FIND
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.55, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.33, 0 },
	{ 0, 0.2, false, 1, 1, 0.3, 0.38, -59.04 }, { 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.5, -90 } } do
	local x, y, r = R.edgePlacement(c[1], c[2], c[3], c[4], c[5])
=======
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.55, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.33, 0 },
	{ 0, 0.2, false, 1, 1, 0.3, 0.38, -59.04 }, { 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.5, -90 },
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.55, 180, 0.045 }, { 0.5, 1.5, false, 1, 20 / 9, 0.5, 0.5405, 180, 0.0625 },
	{ 0.5, -1, false, 1, 16 / 9, 0.5, 0.367, 0, 0.1 }, { 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.453, -90, 0.15 } } do
	local x, y, r = R.edgePlacement(c[1], c[2], c[3], c[4], c[5], c[9])
>>>>>>> REPLACE
### P32 — walkthrough: distance-aware steering rule
<<<<<<< FIND
- **Steering rule.** The steering chunk below applies this rule; follow it by hand only as a fallback. Read the ship attribute `NextGateRelDeg`, and stay at half sail (notch 1, 12 studs/s). Set the rudder by pressing RudderRight or RudderLeft until the ship's `RudderNotch` matches:
  - above 20: +2;
  - 5..20: +1;
  - within ±5: press RudderCenter;
  - -20..-5: -1;
  - below -20: -2.
=======
- **Steering rule** (cycle 6: distance-aware). The steering chunk below applies this rule; follow it by hand only as a fallback. Stay at half sail (notch 1, 12 studs/s).
  - Inputs:
    - rel = the ship attribute `NextGateRelDeg`, and a = |rel|;
    - D = the flat distance from HullRoot to the next gate's GateTrigger (`CourseGate` tag, GateIndex = CourseGate + 1). Before Gate1 while HullRoot z > 60, or when that trigger is not streamed in, D is "far";
    - R = `Ship.SailSpeeds[3] / rad(Ship.MaxTurnDegPerSec)` ≈ 126 studs, the turning radius at rudder ±2 at any speed from 6.6 studs/s. Rudder ±1 turns on 2R ≈ 252.
  - Press RudderRight, RudderLeft or RudderCenter until `RudderNotch` matches, with the sign of rel:
    - a ≤ 5: 0 (press RudderCenter);
    - D < 2R·sin a: 0. The gate is inside the ±2 turning circle, and the ±1 circle contains that circle, so no turn toward it can ever point at it. Run straight until it is outside, then turn;
    - a > 20, or D < 4R·sin a (inside the ±1 circle): ±2;
    - otherwise: ±1.
  - With D far this is the cycle-4 rule: above 20 gives ±2, 5..20 gives ±1, and within ±5 gives centre.
>>>>>>> REPLACE
### P33 — walkthrough: chunk bullet
<<<<<<< FIND
  - One chunk at a time:
=======
  - Close-gate rule (cycle 6): `wanted(rel, distance)` is the steering rule above.
    - `gateDistance()` finds the next GateTrigger by the `CourseGate` tag and GateIndex = CourseGate + 1. For the lane exit, or a trigger that is not streamed in, it returns math.huge, which gives the cycle-4 rule.
    - The output adds `close=` (how many times it straightened for a gate inside the ±2 circle) and `dist=` (the last gate distance; 9999 means far).
  - One chunk at a time:
>>>>>>> REPLACE
### P34 — chunk: wanted(rel, distance)
<<<<<<< FIND
local function wanted(rel)
	if rel > 20 then return 2 elseif rel > 5 then return 1 elseif rel >= -5 then return 0 elseif rel >= -20 then return -1 end
	return -2
end
=======
local HARD_RADIUS = Balance.Ship.SailSpeeds[#Balance.Ship.SailSpeeds] / math.rad(Balance.Ship.MaxTurnDegPerSec) -- the ±2 turning radius, about 126 studs (±1: twice that)
local function gateDistance() -- flat studs from HullRoot to the next GateTrigger; math.huge = far (the cycle-4 rule)
	local gate = lp:GetAttribute("CourseGate") or 0
	if gate == 0 and hull.Position.Z > Balance.Course.LaneExitZ then return math.huge end -- the lane exit
	for _, trigger in CollectionService:GetTagged("CourseGate") do
		if trigger:IsA("BasePart") and trigger:GetAttribute("GateIndex") == gate + 1 then
			return ((trigger.Position - hull.Position) * Vector3.new(1, 0, 1)).Magnitude
		end
	end
	return math.huge -- not streamed in
end
local function wanted(rel, distance)
	local a = math.abs(rel)
	if a <= 5 then return 0 end
	local side = if rel > 0 then 1 else -1
	local chord = 2 * HARD_RADIUS * math.sin(math.rad(a)) -- inside the ±2 turning circle when distance < chord
	if distance < chord then return 0 end -- no turn toward it can point at it: run straight until it is outside
	if a > 20 or distance < 2 * chord then return 2 * side end -- inside the ±1 circle only the hard turn reaches
	return side
end
>>>>>>> REPLACE
### P35 — chunk: counters
<<<<<<< FIND
local aimedSince, stillSince, recoverUntil, recoverNotch = nil, nil, nil, 0
=======
local aimedSince, stillSince, recoverUntil, recoverNotch = nil, nil, nil, 0
local closes, wasClose, lastDistance = 0, false, math.huge
>>>>>>> REPLACE
### P36 — chunk: use distance
<<<<<<< FIND
		target = wanted(rel)
=======
		lastDistance = gateDistance()
		target = wanted(rel, lastDistance)
		local isClose = target == 0 and math.abs(rel) > 5
		if isClose and not wasClose then closes += 1 end
		wasClose = isClose
>>>>>>> REPLACE
### P37 — chunk: output
<<<<<<< FIND
return string.format("steer %s: %s after %.0f s, presses=%d, recoveries=%d, CourseGate=%s CourseComplete=%s NextGateRelDeg=%.1f RudderNotch=%s Speed=%.1f",
	MODE, result, os.clock() - started, presses, recoveries, tostring(lp:GetAttribute("CourseGate")),
	tostring(lp:GetAttribute("CourseComplete")), ship:GetAttribute("NextGateRelDeg") or 0,
	tostring(ship:GetAttribute("RudderNotch")), ship:GetAttribute("Speed") or 0)
=======
return string.format("steer %s: %s after %.0f s, presses=%d, recoveries=%d, close=%d dist=%.0f, CourseGate=%s CourseComplete=%s NextGateRelDeg=%.1f RudderNotch=%s Speed=%.1f",
	MODE, result, os.clock() - started, presses, recoveries, closes, math.min(lastDistance, 9999), tostring(lp:GetAttribute("CourseGate")),
	tostring(lp:GetAttribute("CourseComplete")), ship:GetAttribute("NextGateRelDeg") or 0,
	tostring(ship:GetAttribute("RudderNotch")), ship:GetAttribute("Speed") or 0)
>>>>>>> REPLACE
### P38 — Guide checks: click-through steps
<<<<<<< FIND
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 7, 8 and 10).
=======
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 8 and 10; step 7 drops the anchor through the Motion probe).
>>>>>>> REPLACE
### P39 — Guide snippet: format
<<<<<<< FIND
	"step=%s cue=%s mode=%s key=%s marker=%s(%.3f,%.3f) edge=%s(%.3f,%.3f) pointer=%s in=%s finder=%s arrowY=%.3f wp=%s sl=%s bad=%s",
=======
	"step=%s cue=%s mode=%s key=%s marker=%s(%.3f,%.3f) edge=%s(%.3f,%.3f) pointer=%s in=%s finder=%s arrowY=%.3f wp=%s sl=%s gd=%s eh=%.3f bad=%s",
>>>>>>> REPLACE
### P40 — Guide snippet: gd and eh
<<<<<<< FIND
	if #bad == 0 then "none" else table.concat(bad, ","))
=======
	tostring(a.GuideGateDistance), e.AbsoluteSize.Y / (2 * math.max(layer.AbsoluteSize.Y, 1)),
	if #bad == 0 then "none" else table.concat(bad, ","))
>>>>>>> REPLACE
### P41 — Motion probe (bug #7 proof)
<<<<<<< FIND
Projection check (Client; step 6, mode OnTarget on a ship target). Expect |dx| ≤ 0.02, and dy between −(Guide.BobScale + 0.02) and 0.02:
=======
Motion probe (Client; step 7; cycle 6, bug #7). It is a designed transport like the steering chunk, so report its use.
- It drops the anchor through `Remotes.Helm_Command` with AnchorButton's own index.
- It then samples the HUD every Heartbeat until 1.2 s after the StepDone toast, or for 12 s at most.
- Expect `stepDone=true`, `AnchorDown=true`, `TutorialStep=7` and `rest=(1.000,0.190)`.
- (R) Expect `pulseMax` ≥ 1.04 and `toastLift` ≥ 0.01. Under reduced motion expect exactly 1.000 and 0.000.
```lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Content = require(ReplicatedStorage.Shared.Config.Content)
local REST_Y = 0.19 -- the Toast's rest y (UI Brief)
local lp = Players.LocalPlayer
local hud = lp.PlayerGui:FindFirstChild("ShipHud")
local panel = hud and hud:FindFirstChild("TutorialPanel")
local pulse = panel and panel:FindFirstChild("StepPulse")
if not (pulse and pulse:IsA("UIScale")) then return "no TutorialPanel.StepPulse" end
if lp:GetAttribute("AtHelm") ~= true then return "not at helm" end
local toast = hud.Toast
local stepDoneAt = nil
local connection = ReplicatedStorage.Remotes.Ui_Notify.OnClientEvent:Connect(function(index)
	if index == Content.MessageIndex.StepDone and stepDoneAt == nil then stepDoneAt = os.clock() end
end)
ReplicatedStorage.Remotes.Helm_Command:FireServer(Content.HelmCommandIndex.AnchorToggle)
local started, pulseMax, toastLift = os.clock(), 1, 0
while os.clock() - started < 12 and not (stepDoneAt and os.clock() - stepDoneAt > 1.2) do
	RunService.Heartbeat:Wait()
	pulseMax = math.max(pulseMax, pulse.Scale)
	toastLift = math.max(toastLift, REST_Y - toast.Position.Y.Scale)
end
connection:Disconnect()
local ship = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
return string.format("stepDone=%s pulseMax=%.3f toastLift=%.3f rest=(%.3f,%.3f) AnchorDown=%s TutorialStep=%s",
	tostring(stepDoneAt ~= nil), pulseMax, toastLift, pulse.Scale, toast.Position.Y.Scale,
	tostring(ship and ship:GetAttribute("AnchorDown")), tostring(lp:GetAttribute("TutorialStep")))
```
Projection check (Client; step 6, mode OnTarget on a ship target). Expect |dx| ≤ 0.02, and dy between −(Guide.BobScale + 0.02) and 0.02:
>>>>>>> REPLACE
### P42 — row 5: coach check with close-gate cues
<<<<<<< FIND
| 5 | 4 (5 at the end) | World:LaneExit → World:Gate1 ((0, 8, 0) ± 1), or a coach button (Button:RudderLeftButton/RudderRightButton/RudderCenterButton), or a pin cue (see Also expect). When the chunk returns "gate reached", the read may already show GuideStep 5 at the helm: Button:RudderCenterButton if the rudder is over, else Button:LeaveHelmButton. That is row 6's first cue | Coach reads, sign check: Right ⇒ NextGateRelDeg > 0, Left ⇒ < 0, Center ⇒ \|rel\| < 10. The coach turns only at \|rel\| > 20 and centres only at \|rel\| < 5 (both exclusive; a hint holds 0.8 s). The chunk centres at \|rel\| ≤ 5; the two differ only at exactly 5°, which is harmless. Pin (from 2 s after Speed < 1.5 with the sails set, until Speed ≥ 6): one turn-away button, RudderLeftButton or RudderRightButton, chosen when the pin began and the same at every read of that pin; or Wait once the rudder is hard over that way. Never RudderCenterButton, and no sign check on pin reads. The guide may pick a different side from the chunk (most likely with no buoy within 40 studs); that is not a wrong cue |
=======
| 5 | 4 (5 at the end) | World:LaneExit → World:Gate1 ((0, 8, 0) ± 1), or a coach button (Button:RudderLeftButton/RudderRightButton/RudderCenterButton), or a pin cue (see Also expect). When the chunk returns "gate reached", the read may already show GuideStep 5 at the helm: Button:RudderCenterButton if the rudder is over, else Button:LeaveHelmButton. That is row 6's first cue | Coach reads, sign check (cycle 6): Right ⇒ NextGateRelDeg > 0, Left ⇒ < 0, Center ⇒ \|rel\| < 10 or gd < 260 (the close-gate straighten: the gate inside the ±2 turning circle). The coach turns at \|rel\| > 20 when the rudder is not turned that way. It turns again ("harder") at any \|rel\| ≥ 5 while the rudder is at ±1 toward a gate inside the ±1 circle (gd < 4 × 126 × sin\|rel\|). It centres at \|rel\| < 5, or while the rudder turns toward a gate inside the ±2 circle. A hint holds 0.8 s. The chunk centres at \|rel\| ≤ 5; the two differ only at exactly 5°, which is harmless. Pin (from 2 s after Speed < 1.5 with the sails set, until Speed ≥ 6): one turn-away button, RudderLeftButton or RudderRightButton, chosen when the pin began and the same at every read of that pin; or Wait once the rudder is hard over that way. Never RudderCenterButton, and no sign check on pin reads. The guide may pick a different side from the chunk (most likely with no buoy within 40 studs); that is not a wrong cue |
>>>>>>> REPLACE
### P43 — row 7: probe instead of click
<<<<<<< FIND
| 7 | 6 → 7 | World:HelmPedestal (Edge while facing the bow (R)) → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → Wait while the ship stops → GuideStep 7: Button:LeaveHelmButton, row 8's first cue | click-through: AnchorDown=true |
=======
| 7 | 6 → 7 | World:HelmPedestal (Edge while facing the bow (R)) → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → Wait while the ship stops → GuideStep 7: Button:LeaveHelmButton, row 8's first cue | the Motion probe drops the anchor instead of a click (cycle 6; AnchorButton's click-through is checked at steps 4 and 10): AnchorDown=true |
>>>>>>> REPLACE
### P44 — Edge keep-out check (bug #18)
<<<<<<< FIND
On any read with mode Edge (R), EdgeArrow.Position must be within x 0.048..0.952 and y 0.318..0.562 (the Guide.Edge* track, EdgeMinY 0.33 and EdgeMaxY 0.55, ± the 0.012 nudge). It must not be inside the notch (x < 0.30 and y < 0.46); a point on the notch boundary is allowed, because a nudge slides along it.
=======
On any read with mode Edge (R), EdgeArrow.Position must be within x 0.048..0.952 and y 0.318..0.562 (the Guide.Edge* track, EdgeMinY 0.33 and EdgeMaxY 0.55, ± the 0.012 nudge). It must not be inside the notch (x < 0.30 and y < 0.46); a point on the notch boundary is allowed, because a nudge slides along it.
- The whole arrow must stay in the keep-out band (cycle 6, bug #18): y − eh ≥ 0.254 and y + eh ≤ 0.616, where y is EdgeArrow.Position.Y.Scale and eh is the read's half height.
- eh is 0.045 on the desktop viewport. The GuideRules check proves the short-phone case.
>>>>>>> REPLACE
### P45 — step 5: lane-exit switch under the new rule
<<<<<<< FIND
   - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 1`. In the berth lane `NextGateRelDeg` reads about 0 (the lane exit), so the chunk holds the rudder centred until z 60, then steers to Gate1.
=======
   - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 1`. In the berth lane `NextGateRelDeg` reads about 0 (the lane exit), so the chunk holds the rudder centred until z 60, then steers to Gate1.
     - From Berth1 (x -25), Gate1 starts 65 studs away at about 23°, inside the ±2 circle. The chunk therefore runs straight through the 100-wide trigger at x -25, and `close=1` is expected.
>>>>>>> REPLACE
### P46 — step 6: #15 console check
<<<<<<< FIND
     - Server snippet: `charOwner=<player name>` and `owner=nil`;
=======
     - Server snippet: `charOwner=<player name>` and `owner=nil`. `get_console_output` has no HelmService `placed, not handed back` or `timed out; not placed` line (bug #15);
>>>>>>> REPLACE
### P47 — step 7: Motion probe
<<<<<<< FIND
7. Run the Under-way walk (Client) with `LEGS = { (0, 8, 14), (3, 11, 24) }` (the ship is still moving). Press E (HelmPrompt; the pedestal is about 4.5 studs away) and expect `AtHelm=true`. Click `AnchorButton`. Expect `AnchorDown=true`, `Speed < 1` within 6 s, and `TutorialStep=7`.
=======
7. Run the Under-way walk (Client) with `LEGS = { (0, 8, 14), (3, 11, 24) }` (the ship is still moving). Press E (HelmPrompt; the pedestal is about 4.5 studs away) and expect `AtHelm=true`.
   - Then, instead of clicking `AnchorButton`, run the Motion probe (Client, above; cycle 6).
   - Expect `stepDone=true`, `AnchorDown=true`, `TutorialStep=7`, `rest=(1.000,0.190)` and `Speed < 1` within 6 s.
   - (R) Expect `pulseMax` ≥ 1.04 and `toastLift` ≥ 0.01.
>>>>>>> REPLACE
### P48 — step 8: #15 console check
<<<<<<< FIND
   - Click `LeaveHelmButton`. The Client snippet shows about (3, 11.6, 29.5).
=======
   - Click `LeaveHelmButton`. The Client snippet shows about (3, 11.6, 29.5), and the console has no HelmService `placed, not handed back` line (bug #15).
>>>>>>> REPLACE
### P49 — step 10: budget
<<<<<<< FIND
    - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 4`. Call it again on "timeout" (each call runs at most 45 s), up to 180 s in all.
      - The distance from the step-7 anchorage varies. If `CourseGate` already reads 2 or 3, the ship may first turn back.
      - The chunk recovers pins on a passed gate's buoy.
=======
    - Run the steering chunk with `MODE = "gate"`, `UNTIL_GATE = 4`. Call it again on "timeout" (each call runs at most 45 s), up to 240 s in all (cycle 6).
      - The distance from the step-7 anchorage varies. If `CourseGate` already reads 2 or 3, the ship may first turn back.
      - The chunk recovers pins on a passed gate's buoy.
      - A gate inside the turning circle (the output's `close=` above 0) costs about 50 s: the chunk straightens, comes round and runs in. Never ease the rudder by hand between calls; the rule already does it.
      - Report a MEDIUM steering issue, with every call's output, if 240 s pass. Do the same if two calls in a row end with the same `CourseGate`, `close=0` and `recoveries=0` while Speed ≥ 8.
>>>>>>> REPLACE
### P50 — Risk: rule
<<<<<<< FIND
    - the two-level rudder rule (±2 above 20°);
=======
    - the two-level rudder rule (±2 above 20°), plus the close-gate rule (cycle 6): straight while the gate is inside the ±2 turning circle, ±2 while it is inside the ±1 circle;
>>>>>>> REPLACE
### P51 — Risk: budget
<<<<<<< FIND
  - Gates count in order, so a missed gate is recoverable, and step 10 allows 180 s. A passed gate's buoy can pin the bow; the chunk turns away after 2 s.
=======
  - Gates count in order, so a missed gate is recoverable. Step 10 allows 240 s (cycle 6); a gate inside the turning circle costs about 50 s. A passed gate's buoy can pin the bow; the chunk turns away after 2 s.
>>>>>>> REPLACE
### P52 — Risk: client copies
<<<<<<< FIND
  - **Client copies of server rules:** CourseService.aimPoint, BoardingService's moored test, the chunk's pin rule and the walkthrough's steering levels.
=======
  - **Client copies of server rules:** CourseService.aimPoint, BoardingService's moored test, the chunk's pin rule, and the walkthrough's steering levels and close-gate rule (the same R from Ship rows, cycle 6).
    - A coach Centre while the gate is plainly off to the side is that rule, not drift. It lasts only until the gate leaves the ±2 circle, about 21 s at most.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
- Issue #1 (steering chunk) cause: a held rudder sails a fixed circle, radius R = 22 / rad(10) ≈ 126 studs at ±2 and 252 at ±1, whatever the speed. A gate inside that circle never comes dead ahead, so the chunk circled the FinishGate for 315 s.
- Easing to ±1 alone is not a fix. The ±1 circle contains the ±2 one, and the 5..20° ±1 band has the same trap. Round 1's hand-eased turn converged only by drifting the ship out of the circle.
- The new rule (walkthrough source, used by both the chunk and the coach):
  - |rel| ≤ 5 → centre;
  - D < 2R·sin|rel| → centre (straight run until the gate is outside the circle);
  - |rel| > 20 or D < 4R·sin|rel| → ±2;
  - otherwise ±1.
  - With D unknown it equals the old rule, and the gate-to-gate legs pick the same notches as before.
- I chose to centre rather than ease inside the ±2 circle, departing from the Task. It opens the distance fastest (at most about 21 s), a player understands "straighten up", and the coach can show it without pressing the opposite-side button. Step 10 now allows 240 s, and the chunk output reports `close=` and `dist=`.
- The coach can leave a player circling. It asks for one press and then goes quiet, so a follower sits at ±1. Right after Gate2, Gate3 is inside the ±1 circle, and the coach says nothing. Fix: `rudderCoach` takes the gate distance from GuideView (new debug attribute GuideGateDistance). It shows Centre while turning toward a gate inside the ±2 circle, and the same turn button again while at ±1 toward a gate inside the ±1 circle.
- #7: HudController (owner of both elements) pulses TutorialPanel through a new UIScale `StepPulse` on StepDone (1.08, 0.2 s each way). Every toast slides 0.02 down into place (0.3 s, Back Out). Reduced motion is followed live through the one existing connection. TutorialPanel is re-anchored at (0.5,0) with the same box. GuideView's elements and UIAnimations are untouched.
- #8: one source of truth. UIAnimations requires Balance and reads the four new Ui.Button* rows, with no literal fallback.
- #15: added to the HelmService spec. handBackNow returns a boolean, and tryHelmExit warns "placed, not handed back"; no retry. This is logging only.
- #18: the cause is the 40-px MinSize on screens under about 345 px tall, not the rotation or the aspect. Rotated, the glyph already stays inside the disc, so shrinking it was rejected. edgePlacement takes the arrow's real half height and clamps the track so the whole arrow stays in 0.255..0.615 (2 new Guide rows, 46 keys). The desktop design track is unchanged.
- Walkthrough changes:
  - a Motion probe at step 7 proves #7, and AnchorButton's click-through stays covered at steps 4 and 10;
  - steps 6 and 8 add console checks for #15;
  - an Edge keep-out check proves #18;
  - the GuideRules check gains 10 coach and 4 edge cases, and must run in a play session or against clones because the Edit VM caches Balance.
- 0 parts, 0 remotes, 0 new scripts, and no server-authority change. The originality verdict carries over from cycle 3.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE
