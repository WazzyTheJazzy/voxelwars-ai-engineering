=== CYCLE 5 PATCHES ===
### P1 — header: cycle 5 echo and feature line
<<<<<<< FIND
Cycle: 4 | Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-004/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C for M1 "Sail": re-decide the ship motion model after the play-test proved it unworkable (bug #14), fold in bugs #9-#13 and the queued corrections, as patches to the cycle-3 document.
Task type: C-SYSTEMIC | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
Feature: M1 motion model and deck replication lag (collision split, lag-tolerant aboard checks, helm exit, measured Speed)
=======
Cycle: 5 | Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-005/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C for M1: tutorial guidance arrows (Aiden: "Can we add arrows pointing to where the user needs to go?"), decided from three explored designs and two judgings, folding in LOW #6, #16 and #17, as patches to the cycle-4 document.
Task type: C-SYSTEMIC | Genre: Sea of Thieves-style naval adventure with a steal layer: ship as your base, solo harbor to learn, template ship with slot customization, then ship-vs-ship open sea; only unbanked voyage cargo is stealable
Feature: M1 tutorial guide. One amber "go here" arrow, or one "press this" pointer and ring; an off-screen edge arrow; client-only, 0 parts, 0 remotes.
>>>>>>> REPLACE
### P2 — originality source carried
<<<<<<< FIND
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycle 4 changes no loop, metadata or place structure
=======
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4 and 5 change no loop, metadata or place structure
>>>>>>> REPLACE
### P3 — part budget line
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 4 adds 0)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 5 adds 0)
>>>>>>> REPLACE
### P4 — place state note
<<<<<<< FIND
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done.
=======
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done. Cycle 5 adds 2 ModuleScripts (GuideRules, GuideView) and 0 parts (Build Order, "M1 guide round").
>>>>>>> REPLACE
### P5 — Cycle 5 changelog
<<<<<<< FIND
## Originality Check
=======
## Cycle 5 (M1 tutorial guide, TYPE C-SYSTEMIC)
Aiden played the tutorial and asked: "Can we add arrows pointing to where the user needs to go?" This revision adds a client-only tutorial guide and folds in LOW bugs #6, #16 and #17.
- It adds 0 parts, 0 remotes and 0 replicated attributes, and changes no server script.
- Scripts go from 16 to 18 (GuideRules, GuideView).

**Cue language: one cue at a time.**
- **"Go here".** One amber ▼ (`ShipHud.GuideLayer.TargetMarker`) bounces over the target while the target is on screen.
  - Off screen, `EdgeArrow` slides along a safe inner track and points toward the target. If the target is behind the camera, it docks on the left or right edge.
  - The edge arrow never shows at the helm. The camera does not turn with the seat there, and the compass GateArrow (unchanged) is the off-screen cue.
- **"Press this".** A ▼/▲ pointer and a pulsing amber ring mark the one button to press. On a keyboard it also shows the key (R, W, A, D, C, Space).
- **Never both at once.** The ship finder (OwnShipMarker) is hidden while any guide cue shows.
- **Wait.** A step the server is about to complete shows nothing.
- **Colour.** Amber #FFB43B everywhere. It is the colour ShipVisuals gives the next gate's buoy lamps, so the arrow, the ring and the lamps say the same thing.
- **Motion.** Every pulse takes 0.9-1.0 s. Reduced motion stops them all.

**Per-step cues.** `GuideRules.resolve` holds the exact order. Before any step-specific cue, when you are off the ship:
- a Board or Climb prompt is in reach → ActionButton;
- ReturnButton is shown → ReturnButton;
- you are in the water, or the ship is away from its berth → the nearest ladder;
- otherwise → your gangplank.

| Step | Cues |
|---|---|
| 1 Board | ▼ Gangplank → on the plank, ▼ BoardPoint → with the Board prompt in reach, "Board" ActionButton |
| 2 TakeHelm | ▼ HelmPedestal (usually an edge arrow first: boardTo faces you toward the bow) → "Take helm" ActionButton |
| 3 SetSail | AnchorButton (R) → after the "Raising anchor" toast, SailUpButton (W) → nothing |
| 4 Gate1 | ▼ over the lane exit, then over Gate1 between the amber lamps; a rudder button when the coach or the pin rule fires |
| 5 WalkUnderWay | RudderCenterButton (C) if the rudder is over → LeaveHelmButton (Space) → ▼ Capstan ↔ BoardPoint; if stalled, back to the helm |
| 6 DropAnchor | ▼ HelmPedestal → "Take helm" → AnchorButton (R) → nothing while the ship stops |
| 7 Overboard | LeaveHelmButton → ▼ over the water outside the gangway gap on your side (away from any pier) → in the water, ▼ over the ladder → "Climb aboard" |
| 8 Finish | the step-4 chain from the helm: AnchorButton, then SailUpButton only at notch 0, then gate after gate |
| 9 | nothing; the finder bobs over your mast whenever you are off the ship |

**Steering coach.**
- It uses the walkthrough rule's two levels (20° and 5°), but only by sign:
  - right when the gate is more than 20° to starboard and the rudder is not already turned right;
  - left, the same way to port;
  - centre when the gate is within 5° and the rudder is over.
- It never asks you to undo a turn that is already pointing the right way.
- A hint holds for 0.8 s.
- A pinned bow gets the steering chunk's turn-away rule.

**Bugs folded in.**
- #6: the finder's MarkerArrow now bobs inside its billboard (a HudController tween). It is visible at any distance and runs whether or not Guide.Enabled is set.
- #16: helm-exit step 1 is reworded as two guard sets. There is no code change.
- #17: ReturnButton moves to (0.61,0.62), size (0.16,0.13). It sits beside ActionButton in the lower third, off the character at screen centre.

**Decided against.**
- World beacons and deck chevron trails: they need runtime client parts and a new voxel exception, and they show a world arrow while the player should be pressing a button.
- Re-aiming OwnShipMarker as the only arrow: a BillboardGui cannot point at something off screen.
- A server `NextAimPoint` attribute: GuideView copies CourseService.aimPoint from replicated data instead.
- Pulsing the GateArrow, or hiding it during rudder hints.
- Notch-matching rudder hints: they flip between buttons during an ordinary turn.

**Unchanged:**
- every server script, remote and replicated attribute;
- the world (156 parts) and the Sloop (158);
- ShipVisuals, DeckFollow and UIAnimations.

## Originality Check
>>>>>>> REPLACE
### P6 — Retention Design first minute
<<<<<<< FIND
  - Your own voxel sloop is about 32 studs ahead, with a bouncing arrow over its mast.
  - A gangplank with rope rails leads aboard, and the wheel has a glowing E prompt.
  - One sail button drops the furled canvas into a full sail, and the ship surges.
  - The tutorial panel uses an icon for each step, so nothing needs reading.
=======
  - Your own voxel sloop is about 32 studs ahead. An amber arrow bounces over its gangplank (the tutorial guide, cycle 5). The mast arrow is often above the top of the frame at spawn, so it is not the first cue.
  - A gangplank with rope rails leads aboard, and the wheel has a glowing E prompt.
  - One sail button drops the furled canvas into a full sail, and the ship surges.
  - The tutorial panel uses an icon for each step, so nothing needs reading. One amber arrow or one glowing button always shows the next place to go or the next thing to press.
  - After the tutorial, a bouncing arrow over your mast finds your ship whenever you are off it.
>>>>>>> REPLACE
### P7 — service tree: GuideRules
<<<<<<< FIND
    VoxelParts              (ModuleScript) [M1]  named-part access for voxel models (BasePart, union or Model)
=======
    VoxelParts              (ModuleScript) [M1]  named-part access for voxel models (BasePart, union or Model)
    GuideRules              (ModuleScript) [M1]  pure tutorial-guide rules: snapshot -> cue, edge placement, rudder coach (cycle 5)
>>>>>>> REPLACE
### P8 — service tree: ShipHud children and OwnShipMarker
<<<<<<< FIND
    HudController           (LocalScript) [M1]
=======
    HudController           (LocalScript) [M1]
    GuideView               (ModuleScript) [M1]  the tutorial guide's client half; required only by HudController (cycle 5)
    GuideLayer              (Frame) [M1]  guide overlay: TargetMarker, EdgeArrow, GuidePointer, GuideHalo (UI Brief; cycle 5)
    UIAnimations            (LocalScript) [M1]  ui-designer's hover and press feedback
  OwnShipMarker             (BillboardGui, ResetOnSpawn false) [M1]  the ship finder over your MastFlag
>>>>>>> REPLACE
### P9 — bug #16: helm exit step 1 as two guard sets (no code change)
<<<<<<< FIND
  1. **Wait for the weld.** Proceed only once all of these hold:
     - `player.Parent` is set and the character guard passes;
     - the Humanoid is the one that sat, and `humanoid.SeatPart == nil`;
     - the state is not Dead;
     - `root:IsDescendantOf(workspace)` and `root.AssemblyRootPart == root`.
     - Why: when `Occupant` clears, the SeatWeld can still join the character to the ship. That is why the synchronous `placeAtHelmExit` in the Occupant handler (built in cycle 4) never ran. Remove it.
=======
  1. **Wait for the weld, or end.** Each try checks two guard sets, in this order (cycle 5, bug #16; this rewording matches the as-built `tryHelmExit`, and no code changes):
     - **(b) End at once, unplaced and without a warning,** if any of these holds:
       - `player.Parent ~= Players`;
       - the same Humanoid has re-claimed this helm;
       - the character guard fails;
       - the guard's Humanoid is not the one that sat;
       - that Humanoid is Dead;
       - the character is not in Workspace.
       
       If instead the ship or its HullRoot is gone, hand the root back under `handBackNow`'s guard and end, unplaced.
     - **(a) Wait** (try again next Heartbeat) while `humanoid.SeatPart ~= nil` or `root.AssemblyRootPart ~= root`. Step 2 runs only when neither holds.
     - Why: when `Occupant` clears, the SeatWeld can still join the character to the ship. That is why the synchronous `placeAtHelmExit` in the Occupant handler (built in cycle 4) never ran. Remove it.
>>>>>>> REPLACE
### P10 — HudController hooks, bug #6, and the GuideRules and GuideView specs
<<<<<<< FIND
- Also: the tutorial panel, the compass, `Ui_Notify` toasts (index range-checked), and the `OwnShipMarker` BillboardGui adorned to your ship's `MastFlag` (a single Part).
=======
- Also: the tutorial panel, the compass, `Ui_Notify` toasts (index range-checked), and the `OwnShipMarker` BillboardGui (the ship finder) adorned to your ship's `MastFlag` (a single Part).
- **Tutorial guide hooks (cycle 5).**
  - Load: `local ok, GuideView = pcall(require, hud:WaitForChild("GuideView"))`. On failure, warn once and run the HUD without a guide.
  - After wiring, call `GuideView.start({ hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged })`.
  - `getActionPromptName` returns `_actionPrompt and _actionPrompt.Name`. Call `GuideView.refresh()`:
    - from `refreshActionButton`, when `_actionPrompt` changes;
    - from `onHeartbeat`, when `ReturnButton.Visible` changes.
  - In `onUiNotify`, after its range check: when the index is `Content.MessageIndex.AnchorRaising`, set `_raisingUntil = os.clock() + Anchor.RaiseSeconds + Guide.RaiseSlackSeconds`, then call `GuideView.refresh()`.
  - `onActiveChanged(active)` stores `_guideActive` and calls `refreshMarker`, which sets `ownShipMarker.Enabled = not isAboardOwnShip() and not _guideActive` (one arrow at a time).
- **Finder bob (bug #6).**
  - At start, set MarkerArrow Size to (1, 1 − Ui.MarkerBobScale) and Position to (0,0,Ui.MarkerBobScale,0).
  - Unless `GuiService.ReducedMotionEnabled` (read in pcall), run one looping TweenService tween of Position to (0,0,0,0): Ui.MarkerBobSeconds, Sine, InOut, RepeatCount −1, Reverses true.
  - The bob stays inside the billboard, so it reads at any distance, and it runs whether or not Guide.Enabled is set.
  - HudController stays the only writer of OwnShipMarker, MarkerArrow and every ShipHud button property.

**GuideRules (ModuleScript) — ReplicatedStorage.Shared.GuideRules [M1, cycle 5]**
- **Purpose.** The pure rules of the tutorial guide.
  - It requires only Balance and Content, and touches no service, instance or clock, so the playtester table-tests it in Edit.
  - It never decides progress; TutorialService does.
- **`export type Snapshot`**:
  - fields: `{ step: number?, complete, hasShip, hasCharacter, aboard, atHelm, inWater, sawWater: boolean, actionPrompt: string?, returnShown, moored, onGangplank, anchorDown, raising: boolean, sailNotch, rudderNotch: number, pinned: boolean, pinTurn: string?, stalled, courseDone: boolean, gateTarget, nearLadder, jumpSide, walkTarget: string, hint: string? }`;
  - `actionPrompt` is the Name of the prompt the ActionButton mirrors;
  - `pinTurn` and `hint` are HelmCommands Ids;
  - `gateTarget` is "LaneExit" or a CourseGates Name;
  - `nearLadder` is LadderPort or LadderStarboard; `jumpSide` is JumpPort or JumpStarboard; `walkTarget` is Capstan or BoardPoint.
- **`export type Cue = { kind: string, target: string?, button: string? }`**, with kind Off, Wait, World or Button. `key(cue)` returns "Off", "Wait", "World:<target>" or "Button:<button>"; this is the GuideCue attribute.
- **`FLOWS`**: Board, Helm, Sail, Steer, Walk, Anchor, Overboard.
- **`validate(): {string}`** returns one line for:
  - each TutorialSteps row whose `Guide` is not a flow;
  - each GuideButtons row whose Command is not in HelmCommandIndex, or whose HelmCommands row's `Button` differs from its Id;
  - each missing Balance.Guide key.
- **`resolve(s): Cue`.** The first match wins. Buttons are named by ShipHud name, and a HelmCommands Id maps to its row's Button.
  1. **Off / Wait / flow.**
     - Off when Guide.Enabled is false, when `complete`, or when `step` is not an integer in 1..#TutorialSteps.
     - Wait when there is no ship or no character.
     - Otherwise `flow = TutorialSteps[step].Guide`.
  2. **Off the ship** (not aboard, not at the helm):
     - actionPrompt BoardPrompt or ClimbPrompt → ActionButton;
     - returnShown → ReturnButton;
     - inWater, or not moored → World nearLadder;
     - otherwise World BoardPoint if onGangplank, else World Gangplank.
  3. **At the helm:**
     - Board or Helm flow → Wait.
     - Overboard → LeaveHelmButton.
     - Anchor → Wait if anchorDown, else AnchorButton.
     - Otherwise, sailPrep first:
       - AnchorButton if anchorDown and not raising;
       - SailUpButton if sailNotch < 1;
       - Wait if anchorDown.
     - Then:
       - Sail → Wait;
       - Steer and courseDone → Wait;
       - pinned with a pinTurn → that rudder button;
       - Walk → RudderCenterButton if rudderNotch ≠ 0, else LeaveHelmButton;
       - Steer → the hint's button if there is a hint, else World gateTarget.
  4. **Aboard and standing:**
     - Board → Wait;
     - Overboard → Wait if sawWater, else World jumpSide;
     - Anchor and anchorDown → Wait;
     - Steer and courseDone → Wait;
     - Walk, sailing (anchor up and sailNotch ≥ 1) and not stalled → World walkTarget;
     - otherwise, actionPrompt HelmPrompt → ActionButton, else World HelmPedestal.
- **`rudderCoach(relDeg, rudderNotch): string?`**
  - rel > Guide.SteerTurnDeg and notch ≤ 0 → RudderRight;
  - rel < −SteerTurnDeg and notch ≥ 0 → RudderLeft;
  - |rel| < SteerCenterDeg and notch ≠ 0 → RudderCenter;
  - otherwise nil.
- **`isOnScreen(qx, qy, wasOn): boolean`**, in GuideLayer scale:
  - enter inside [OnScreenMargin, 1 − OnScreenMargin];
  - leave outside [OnScreenMargin − OnScreenHysteresis, 1 − OnScreenMargin + OnScreenHysteresis].
- **`edgePlacement(qx, qy, behind, side, aspect): (x, y, rotDeg)`**
  - Behind the camera: (EdgeMaxX if side > 0 else EdgeMinX, EdgeBehindY, ±90).
  - Otherwise: the first crossing of the ray from (0.5, 0.5) toward (qx, qy) with the track. The track is the rectangle EdgeMinX..EdgeMaxX × EdgeMinY..EdgeMaxY, minus the notch x < EdgeNotchMaxX and y < EdgeNotchMaxY.
  - `rotDeg = deg(atan2(dy, dx × aspect)) + 90`, wrapped to (−180, 180]; 0 points up.
- **`bounce(t, period)`** = |sin(π t / period)|.

**GuideView (ModuleScript) — StarterGui.ShipHud.GuideView [M1, cycle 5]**
- **Purpose.** The client half of the guide: caches, the snapshot, the cue, the drawing and the debug attributes.
  - Only HudController requires it: `start(deps)` once, then `refresh()` on demand.
- **What it writes.**
  - Only GuideLayer and its children: TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap, GuideHalo and HaloStroke, wherever GuidePointer and GuideHalo are parented.
  - It never fires a remote, never writes a server-visible property, and never touches a HudController property.
- **Caches** (from signals, never per frame):
  - tags `Gangplank` (by BerthIndex), `CourseGate` (GateTrigger by GateIndex), `Buoy` and `Berth`;
  - `Workspace.Map.HarborCove.Berth<BerthIndex>.ShipPivot` through a FindFirstChild chain, looked up again when its Parent is nil;
  - on own-ship bind, the HullRoot-local centres of these welded targets, each read once:
    - HelmPedestal, LadderPort and LadderStarboard, read directly (`HullRoot.CFrame:PointToObjectSpace(part.Position)`);
    - Capstan, through `VoxelParts.pivotOf`;
    - `HullRoot.BoardPoint.Position`.
- **Snapshot.** Built at Guide.RefreshHz (Heartbeat accumulator), and at once on:
  - player attributes TutorialStep, TutorialComplete, AboardShipId, AtHelm, InWater, CourseGate and CourseComplete;
  - own-ship attributes AnchorDown, SailNotch, RudderNotch and NextGateRelDeg;
  - CharacterAdded;
  - `refresh()`.
  
  Field rules:
  - **aboard** = AboardShipId == "Ship_<UserId>".
  - **returnShown** = ShipHud.ReturnButton.Visible.
  - **raising** = AnchorDown and os.clock() < getRaisingUntil().
  - **moored**: HullRoot within Boarding.MooredMaxDistance of the ShipPivot (BoardingService's BoardPrompt rule). A missing ShipPivot counts as not moored.
  - **onGangplank**: the client root within Guide.ArriveStuds (horizontal) of your Gangplank.
  - **sawWater**: set when InWater is true during the Overboard flow; cleared on every TutorialStep change.
  - **stalled**: standing aboard in the Walk flow with Speed < Tutorial.WalkMinSpeed for Guide.StalledSeconds.
  - **pinned**: sailing with Speed < Guide.PinSpeed for Guide.PinSeconds; cleared at Speed ≥ Guide.PinClearSpeed.
  - **pinTurn**: away from the nearest Buoy within Guide.PinBuoyStuds (RudderRight when its HullRoot-local X < 0, else RudderLeft). With no buoy that close, use the sign of NextGateRelDeg. nil when the rudder is already at ±Ship.RudderNotchMax that way.
  - **hint**: rudderCoach at the helm, held at least Guide.HintHoldSeconds; nil off the helm.
  - **courseDone**: CourseComplete, or CourseGate ≥ #CourseGates.
  - **gateTarget and its aim point**, a copy of CourseService.aimPoint:
    - while CourseGate == 0 and HullRoot z > Course.LaneExitZ: "LaneExit" at (ShipPivot.X, SeaLevelY, LaneExitZ − LaneExitLeadStuds);
    - otherwise: the CourseGates Name of GateIndex CourseGate + 1, at its GateTrigger's position;
    - when the part it needs (the ShipPivot or the GateTrigger) is not streamed in: HullRoot + ShipMath.forward(rad(NextGateBearingDeg)) × Guide.GateFallbackLeadStuds.
  - **nearLadder**: the ladder nearer the client root.
  - **jumpSide**: the sign of the root's HullRoot-local X, kept until |x| > Guide.SideHysteresisStuds; starboard when x ≥ 0 at the first read. The nearest Berth bollard within Guide.PierAvoidStuds of HullRoot forces the side away from it.
  - **walkTarget**: Capstan first. It flips to BoardPoint, and back, when the root is within Guide.ArriveStuds of it in HullRoot-local XZ. Reset on every step change.
- **Cue change** (when `key` differs):
  - Write GuideCue, GuideStep and GuideFlow.
  - Call `onActiveChanged(kind == "World" or kind == "Button")`.
  - **Button cue**: parent GuidePointer and GuideHalo into the button (found once by name under ShipHud) and show GuideHalo.
    - Pointer Text = `GuideGlyphs[Side]`; Size = (Guide.PointerScale, Guide.PointerScale) of the button.
    - AnchorPoint and Position by Side:
      - Top: (0.5,1) at (0.5, −PointerGapScale);
      - Bottom: (0.5,0) at (0.5, 1 + PointerGapScale);
      - AboveRow: (0.5,1) at (0.5, −button.Position.Y.Scale / button.Size.Y.Scale − PointerGapScale), which is the parent row's top edge.
    - KeyCap shows `HelmCommands[Command].Key` only when all three hold: Guide.ShowKeyCaps, the row has a Command, and `UserInputService.PreferredInput` is KeyboardAndMouse (read in pcall; fallback GetLastInputType). Write the GuideKey attribute.
  - **World, Wait and Off cues**: move the pointer and halo back under GuideLayer, hidden.
- **Render.** `RunService:BindToRenderStep("HoldFastGuide", Enum.RenderPriority.Camera.Value + 1, render)`, so the camera and the hull are this frame's. `b = bounce(os.clock(), Guide.BobPeriodSeconds)`, or 0 under reduced motion.
  - **World cue: the point p.**
    - Ship targets: `HullRoot.CFrame * (cachedLocal + Vector3.new(0, Guide.MarkerLiftStuds, 0))`.
    - Gangplank: its Position + (0, MarkerLiftStuds, 0).
    - Jump: `HullRoot.CFrame * Vector3.new(ladder.X ± Guide.JumpOutStuds, 0, ladder.Z + Guide.JumpAftStuds)`, with Y = SeaLevelY + WaterMarkerLiftStuds.
    - Gate: (aim.X, SeaLevelY + GateMarkerLiftStuds, aim.Z).
  - **World cue: mode.**
    - Hidden when p is nil, when the client root is within Guide.MarkerHideStuds of p (horizontal), or, for a gate, when HullRoot is within Guide.GateHideStuds of it.
    - Otherwise test behind: camera-space Z > −Guide.NearClipStuds.
    - Not behind: `q = (Camera:WorldToScreenPoint(p).XY − GuideLayer.AbsolutePosition) / GuideLayer.AbsoluteSize`. Both are in the same GUI-inset space, so ScreenInsets and IgnoreGuiInset cancel.
    - On screen: TargetMarker at (q.X, q.Y − Guide.BobScale × b); mode OnTarget.
    - Off screen or behind, at the helm: mode Hidden.
    - Off screen or behind, standing: mode Edge.
      - EdgeArrow goes to the edgePlacement point. When behind, the side comes from camera-space X with Guide.SideHysteresisStuds.
      - It is pushed outward by Guide.EdgeNudgeScale × b.
      - EdgeGlyph.Rotation = rotDeg.
  - **Button cue.**
    - The pointer bobs toward its button by PointerBobScale × PointerScale × b.
    - HaloStroke.Thickness = HaloStrokeMinPx + (HaloStrokeMaxPx − HaloStrokeMinPx) × bounce(t, HaloPulseSeconds), or HaloStrokeMaxPx under reduced motion.
  - Properties are written only on change. No FindFirstChild, GetTagged, Instance creation or table allocation happens per frame.
- **Debug attributes on GuideLayer** (client-local, never replicated):
  - GuideCue; GuideStep (0 when Off); GuideFlow; GuideKey;
  - GuideMode: Off, Wait, OnTarget, Edge, Hidden or Button;
  - GuideWorldPoint, and GuideShipLocal (HullRoot-local; ship targets and the jump point only, removed otherwise), both at Guide.AttributeHz.
- **Done.** At TutorialComplete, or when the step leaves 1..8:
  - the cue is Off, everything is hidden, the render step is unbound and the tick is idle;
  - the attribute listeners stay, so a tutorial restart re-arms the guide.
>>>>>>> REPLACE
### P11 — Data Flow push note (no new remote)
<<<<<<< FIND
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising.
=======
- `Ui_Notify` on gate passed, step done, harbor full and anchor raising. The client also uses the AnchorRaising index to open the tutorial guide's raise window (cycle 5; no new remote).
>>>>>>> REPLACE
### P12 — Balance rows (Ui finder bob and the Guide table)
<<<<<<< FIND
| Ui.FinishBurstSpeed [M1] | number | 12 | ShipVisuals | Burst spreads about 24 studs, readable from the deck |
=======
| Ui.FinishBurstSpeed [M1] | number | 12 | ShipVisuals | Burst spreads about 24 studs, readable from the deck |
| Ui.MarkerBobScale / MarkerBobSeconds [M1] | number | 0.2 / 0.45 | HudController | finder bob (bug #6): MarkerArrow travels 0.2 of the billboard height, 0.45 s each way (about 1.1 Hz), inside the billboard; independent of Guide.Enabled (cycle 5) |
| Guide.Enabled [M1] | boolean | true | GuideRules | kill switch for the tutorial guide; the finder bob stays (cycle 5) |
| Guide.RefreshHz / AttributeHz [M1] | number | 5 / 5 | GuideView | snapshot tick (events also refresh at once); Vector3 debug attribute writes |
| Guide.MarkerLiftStuds / WaterMarkerLiftStuds / GateMarkerLiftStuds [M1] | number | 5 / 2 / 8 | GuideView | marker point above a target's centre (HelmPedestal 9.5 → 14.5, above the wheel top 14; Gangplank 4.5 → 9.5; Capstan 6 → 11; ladder −1 → 4); jump point above SeaLevelY; gate point above SeaLevelY (lamp tops 5.5) |
| Guide.GateFallbackLeadStuds / GateHideStuds [M1] | number | 150 / 30 | GuideView | aim point along NextGateBearingDeg when the next GateTrigger or ShipPivot is not streamed in; the gate marker hides this close to the hull (horizontal) |
| Guide.JumpOutStuds / JumpAftStuds / PierAvoidStuds [M1] | number | 5 / 3 / 40 | GuideView | jump point = ladder + (±5, 0, 3) ship-local (x ±16, z 3: the walkthrough's point, clear of the ladder at z −1..1); a Berth bollard this close to HullRoot flips the jump side away from the pier |
| Guide.ArriveStuds / MarkerHideStuds [M1] | number | 5 / 4 | GuideView | horizontal: gangplank → BoardPoint switch and walk ping-pong flip; a world marker hides this close to the client root |
| Guide.StalledSeconds [M1] | number | 3 | GuideView | Speed under Tutorial.WalkMinSpeed this long while standing in the Walk flow: back to the helm (the walk no longer counts) |
| Guide.PinSpeed / PinSeconds / PinClearSpeed / PinBuoyStuds [M1] | number | 1.5 / 2 / 6 / 40 | GuideView | the steering chunk's pin rule (PIN_SPEED, PIN_SECONDS, BUOY_NEAR) plus clear hysteresis |
| Guide.SteerTurnDeg / SteerCenterDeg / HintHoldSeconds [M1] | number | 20 / 5 / 0.8 | GuideRules, GuideView | the walkthrough steering rule's two levels, used by sign; a hint holds at least 0.8 s |
| Guide.RaiseSlackSeconds [M1] | number | 0.5 | HudController | raise window = Anchor.RaiseSeconds + this after the AnchorRaising toast |
| Guide.NearClipStuds / SideHysteresisStuds [M1] | number | 0.5 / 2 | GuideView | camera-space Z above −0.5 is behind the camera; no side flip (behind dock, jump side) within 2 studs of the centre line |
| Guide.OnScreenMargin / OnScreenHysteresis [M1] | number | 0.04 / 0.02 | GuideRules | enter on-target inside 0.04..0.96 of GuideLayer; leave outside 0.02..0.98 |
| Guide.EdgeMinX / EdgeMaxX / EdgeMinY / EdgeMaxY [M1] | number | 0.06 / 0.94 / 0.30 / 0.60 | GuideRules | edge-arrow track in GuideLayer scale: below TutorialPanel, CompassBar and Toast (≤ 0.25), above the ActionButton band and thumbstick (0.62), 0.06 in from landscape notches |
| Guide.EdgeNotchMaxX / EdgeNotchMaxY / EdgeBehindY [M1] | number | 0.30 / 0.46 / 0.5 | GuideRules | the chat-window notch cut from the track (UI Brief corner plus 0.01); y of a behind-camera dock |
| Guide.BobScale / BobPeriodSeconds / EdgeNudgeScale [M1] | number | 0.02 / 0.9 / 0.012 | GuideView | marker hop (fraction of GuideLayer height) and edge nudge, abs-sine at 0.9 s (1.1 Hz, no strobe) |
| Guide.PointerScale / PointerGapScale / PointerBobScale [M1] | number | 0.5 / 0.05 / 0.15 | GuideView | pointer height as a fraction of its button's height; gap from the button edge; bob toward the button as a fraction of the pointer |
| Guide.HaloStrokeMinPx / HaloStrokeMaxPx / HaloPulseSeconds [M1] | number | 2 / 5 / 1.0 | GuideView | halo stroke pulse (UIStroke is pixel-based) |
| Guide.ShowKeyCaps [M1] | boolean | true | GuideView | key letters from HelmCommands.Key while PreferredInput is KeyboardAndMouse |
>>>>>>> REPLACE
### P13 — Content: TutorialSteps gain Guide
<<<<<<< FIND
- `TutorialSteps` [M1], rows `{Id, Check, Icon, Hint}`:
=======
- `TutorialSteps` [M1], rows `{Id, Check, Icon, Hint, Guide}`. Cycle 5 adds `Guide`, the client guide flow in GuideRules. The type gains `Guide: string`. Rows 1-8 take Board, Helm, Sail, Steer, Walk, Anchor, Overboard, Steer:
>>>>>>> REPLACE
### P14 — Content: GuideButtons, GuideGlyphs, GuideButtonIndex
<<<<<<< FIND
- Reverse lookups built from the rows (as built; not tables of their own): `HelmCommandIndex`, `TutorialStepIndex` and `MessageIndex` (Id → row index). Every `Ui_Notify` sender and the steering chunk use them.
=======
- Reverse lookups built from the rows (as built; not tables of their own): `HelmCommandIndex`, `TutorialStepIndex`, `MessageIndex` and, from cycle 5, `GuideButtonIndex` (Id → row index). Every `Ui_Notify` sender and the steering chunk use them.
- `GuideButtons` [M1, cycle 5], rows `{Id, Side, Command?}`:
  - Id is the ShipHud button name.
  - Command is a HelmCommands Id: its Key feeds the KeyCap, and its row's Button must equal Id.
  - Rows:
    1. ActionButton, Top
    2. ReturnButton, Top
    3. AnchorButton, Top, AnchorToggle
    4. SailUpButton, Top, SailUp
    5. LeaveHelmButton, Bottom, LeaveHelm
    6. RudderLeftButton, AboveRow, RudderLeft
    7. RudderCenterButton, AboveRow, RudderCenter
    8. RudderRightButton, AboveRow, RudderRight
- `GuideGlyphs` [M1, cycle 5]: `{ Marker = "▼", Edge = "▲", Top = "▼", Bottom = "▲", AboveRow = "▼" }`. No new player-visible words: glyphs and key names only.
>>>>>>> REPLACE
### P15 — voxel exceptions: finder wording; the guide adds nothing to the world
<<<<<<< FIND
  - BillboardGui markers: OwnShipMarker (the arrow over your mast), the floating-loot beacon [M4], the revenge marker [M5].
=======
  - BillboardGui markers: OwnShipMarker (the bouncing ship finder over your mast, hidden while a tutorial guide cue shows), the floating-loot beacon [M4], the revenge marker [M5]. The tutorial guide (cycle 5) is HUD-only (`ShipHud.GuideLayer`) and adds no Part, BillboardGui, Beam or Attachment to the world.
>>>>>>> REPLACE
### P16 — HarborCove Life
<<<<<<< FIND
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, your berth's BoardPrompt and the arrow over your ship appear only for you.
=======
- **Life:** ambient, the lighthouse beam turns and the lamps glow. Reactive, only you see your berth's BoardPrompt, the tutorial guide's amber arrow, and (after the tutorial) the bouncing finder over your mast.
>>>>>>> REPLACE
### P17 — HarborSpawn first sight
<<<<<<< FIND
- **Orientation (0,0,0).** The default LookVector points -Z, so the player faces north up the pier. Berths 1 and 2 are about 32 studs ahead, to the left and right, and the owned ship carries the arrow marker.
=======
- **Orientation (0,0,0).** The default LookVector points -Z, so the player faces north up the pier. Berths 1 and 2 are about 32 studs ahead, to the left and right, and the tutorial guide's amber arrow bounces over your berth's gangplank (cycle 5).
>>>>>>> REPLACE
### P18 — UI Brief: ReturnButton moves (bug #17)
<<<<<<< FIND
  ReturnButton    TextButton Pos (0.41,0.46) Size (0.18,0.13)  "⤴ Ship"   (cycle 4: out of the desktop chat corner, above ActionButton)
=======
  ReturnButton    TextButton Pos (0.61,0.62) Size (0.16,0.13)  "⤴ Ship"   (cycle 5, bug #17: lower third, beside ActionButton, off the character at screen centre)
>>>>>>> REPLACE
### P19 — UI Brief: GuideView, GuideLayer tree, finder
<<<<<<< FIND
  HudController   LocalScript
```
=======
  HudController   LocalScript
  GuideView       ModuleScript   (cycle 5)
  GuideLayer      Frame Pos (0,0) Size (1,1) BackgroundTransparency 1, Active false, Interactable false, ZIndex 5   (cycle 5)
    TargetMarker  TextLabel "▼" Size (0.08,0.08) SizeConstraint RelativeYY, AnchorPoint (0.5,1), Visible false; UISizeConstraint MinSize 36x36
    EdgeArrow     Frame Size (0.09,0.09) SizeConstraint RelativeYY, AnchorPoint (0.5,0.5), BackgroundTransparency 1, Visible false; UISizeConstraint MinSize 40x40
      EdgeDisc    Frame Size (1,1), UICorner (0.5,0)
      EdgeGlyph   TextLabel "▲" Pos (0.15,0.15) Size (0.7,0.7)
    GuidePointer  TextLabel "▼" Size (0.5,0.5) + UIAspectRatioConstraint 1 (DominantAxis Height), Visible false; UISizeConstraint MinSize 32x32   (runtime parent: the target button)
      KeyCap      TextLabel AnchorPoint (1,0.5) Pos (-0.05,0,0.5,0) Size (1.6,0.6), Visible false
    GuideHalo     Frame Pos (0,0) Size (1,1) BackgroundTransparency 1, Visible false; UICorner HaloCorner; UIStroke HaloStroke (Border)   (runtime parent: the target button)
OwnShipMarker     BillboardGui (StarterGui sibling; as built: AlwaysOnTop, Size 4x4 studs, StudsOffset (0,5,0), LightInfluence 0)
  MarkerArrow     TextLabel "▼" Size (1,0.8) Pos (0,0,0.2,0) at rest; HudController bobs Position.Y.Scale 0.2 ↔ 0 (bug #6)
```
>>>>>>> REPLACE
### P20 — UI Brief: tutorial guide rules
<<<<<<< FIND
  - The world SurfaceGuis (`NamePlate.NameGui`, `BerthSign.Board.BerthGui`, the hut `Sign.SignGui`, and `StallGui` [M6]) show only text the server sets.
=======
  - The world SurfaceGuis (`NamePlate.NameGui`, `BerthSign.Board.BerthGui`, the hut `Sign.SignGui`, and `StallGui` [M6]) show only text the server sets.
- **Tutorial guide (cycle 5).** One cue at a time.
  - **"Go here":** TargetMarker sits on an on-screen target. EdgeArrow rides the Guide.Edge* track, or docks left or right when the target is behind the camera. It never shows while AtHelm; GateArrow is unchanged there.
  - **"Press this":** the pointer and the pulsing HaloStroke ring. Both are parented into the target button, so they follow its position, PressScale and visibility.
  - OwnShipMarker is hidden while a guide cue shows.
  - **Pointer placements** (Content.GuideButtons Side), checked against both CoreGui corners and the thumb zones. KeyCaps sit left of the pointer.

    | Button | Side | Approximate area | Notes |
    |---|---|---|---|
    | ActionButton | Top | y 0.55-0.61 | |
    | ReturnButton | Top | x ≈ 0.69, y 0.55-0.61 | |
    | AnchorButton | Top | x 0.90-0.94, y 0.21-0.27 | |
    | SailUpButton | Top | x 0.75-0.80, y 0.12-0.19 | clear of the Toast (x ≤ 0.70) and, at 16:9 and phone aspects, of the player-list corner |
    | LeaveHelmButton | Bottom | y 0.57-0.63 | clear of the jump zone |
    | RudderLeft/Center/RightButton | AboveRow | y 0.71-0.77 | tip at RudderRow's top, over the button's x; clear of the RudderGauge pips; ActionButton is hidden at the helm |
  - **Nothing new is interactive.** GuideLayer is Interactable false, and every guide GuiObject is Active false. GuideLayer holds no button, so UIAnimations is unchanged. A click on a button under its halo must still reach the button.
  - **Clipping.** The GuideButtons targets and every ancestor up to ShipHud (HelmPanel, SailColumn, RudderRow) keep ClipsDescendants false.
  - **Script-owned** (ui-designer never touches):
    - Parent, Position, Size, Rotation and Visible of TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap and GuideHalo;
    - GuidePointer.Text and KeyCap.Text;
    - HaloStroke.Thickness;
    - the GuideLayer attributes;
    - MarkerArrow Position and Size.
  - **ui-designer styles:**
    - amber #FFB43B on every guide glyph, on HaloStroke and on MarkerArrow (recoloured from #FFD27A);
    - text stroke #23262A;
    - EdgeDisc #3A3F45 at 0.35 transparency;
    - KeyCap #3A3F45 with #F2EBDD text;
    - HaloCorner 12 px, like the buttons;
    - GothamBold, and UITextSizeConstraint MinTextSize 14 on every guide text.
    
    No gradient and no flashing.
>>>>>>> REPLACE
### P21 — Script Modifications: Cycle 5
<<<<<<< FIND
**Cycle 4** (M1 is built; CURRENTLY = the as-built mirror of 2026-09-25).
=======
**Cycle 5** (tutorial guide; CURRENTLY = the cycle-4 as-built mirror).
- **GuideRules (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS: Balance.Guide, Content.TutorialSteps (Guide), Content.GuideButtons, Content.HelmCommands and HelmCommandIndex.
  - EDGE CASES:
    - TutorialStep missing, 0 or 9: Off.
    - A Guide that names no flow: Off, and validate() lists it.
    - A pin hint for a rudder already hard over that way: none.
- **GuideView (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS:
    - Balance: Balance.Guide, Boarding.MooredMaxDistance, Course.LaneExitZ/LaneExitLeadStuds, World.SeaLevelY, Tutorial.WalkMinSpeed, Ship.RudderNotchMax;
    - Content;
    - player attributes TutorialStep, TutorialComplete, AboardShipId, AtHelm, InWater, CourseGate, CourseComplete;
    - ship attributes AnchorDown, SailNotch, RudderNotch, Speed, NextGateRelDeg, NextGateBearingDeg, BerthIndex;
    - tags Gangplank, CourseGate, Buoy, Berth.
  - EDGE CASES:
    - HarborFull (no ship) or no character: Wait.
    - Respawn: CharacterAdded rebinds the root.
    - A replaced own ship: the caches are rebuilt.
    - A target not streamed in: its fallback (BoardPoint, "not moored", the bearing point).
    - TutorialComplete: the render step is unbound; a restart re-arms it.
  - INTERACTION: HudController (deps). The steering chunk and the Under-way walk are unaffected, because the guide fires nothing.
- **HudController.**
  - CURRENTLY:
    - refreshMarker enables OwnShipMarker whenever you are off your ship;
    - MarkerArrow is static;
    - AnchorRaising is only a toast.
  - CHANGE: the cycle-5 hooks and the finder bob (Scripts Detail). The scripter moves ReturnButton's stored Position and Size in Edit (#17).
  - READS: Anchor.RaiseSeconds, Guide.RaiseSlackSeconds, Ui.MarkerBobScale, Ui.MarkerBobSeconds.
  - EDGE CASES:
    - GuideView missing, or throwing at require: warn once and keep the HUD unchanged.
    - Reduced motion: no bob.
- **Balance, Content.** The cycle-5 rows (Config).
- **HelmService.** No code change. Bug #16 rewords the helm-exit spec to match the as-built code.
- **Unchanged code:** every server script, ShipVisuals, DeckFollow, UIAnimations, ShipMath, VoxelParts, RateLimiter.

**Cycle 4** (M1 is built; CURRENTLY = the as-built mirror of 2026-09-25).
>>>>>>> REPLACE
### P22 — Build Order: cycle 5 round with the GuideRules check
<<<<<<< FIND
5. **computer-player** with the updated walkthrough.
=======
5. **computer-player** with the updated walkthrough.

**M1 guide round (cycle 5, C-SYSTEMIC; 0 parts)**
1. **world-builder:** nothing to build (no world or template change). The Game Master skips the call and confirms that Workspace still holds 156 BaseParts.
2. **luau-scripter**, in order:
   - Balance (the Guide table, `Ui.MarkerBobScale`, `Ui.MarkerBobSeconds`) and Content (`TutorialSteps.Guide`, `GuideButtons`, `GuideGlyphs`, `GuideButtonIndex`);
   - `ReplicatedStorage.Shared.GuideRules`;
   - in Edit, the GuideLayer tree with readable defaults (UI Brief), and ReturnButton moved to Pos (0.61,0.62), Size (0.16,0.13) (#17);
   - `StarterGui.ShipHud.GuideView`, then the HudController hooks and the finder bob (#6).
   - Verify: the chunk below returns `0 failed`, and `GuideRules.validate()` returns an empty list.
3. **luau-reviewer.** Focus:
   - the guide fires no remote;
   - one writer per property: HudController owns OwnShipMarker, MarkerArrow and every button; GuideView owns only the guide elements;
   - resolve covers every flow;
   - the client copies match their sources: the aim point vs CourseService.aimPoint, moored vs BoardingService, the pin rule vs the steering chunk, the steering levels vs the walkthrough rule;
   - nothing is looked up or allocated per frame;
   - the render step is unbound at the end;
   - the AnchorRaising branch sits after onUiNotify's range check.
4. **ui-designer:**
   - GuideLayer colours, fonts, strokes and corners, and MarkerArrow to #FFB43B (UI Brief);
   - check the pointer placements and the moved ReturnButton at 1651x1153 and on a phone viewport;
   - keep ClipsDescendants false on the target buttons and their ancestors.
5. **roblox-playtester:**
   - Test 5:
     - the GuideLayer tree and ClassNames;
     - GuideLayer is Interactable false, and every guide GuiObject is Active false;
     - no TextBox;
     - ReturnButton at Pos (0.61,0.62), Size (0.16,0.13);
     - ClipsDescendants false on every GuideButtons target and its ancestors up to ShipHud.
   - Test 6: the chunk below, `validate()`, and every Balance.Guide key plus the two Ui rows.
   - Test 8: a clean boot with no GuideView warning.
6. **computer-player:** the walkthrough with its Guide checks, plus screen_capture at steps 1, 3, 4 and 8.
7. **Game Master:** move #6, #16 and #17 to FIXED with the player's evidence.

GuideRules check (`execute_luau`, `Edit`):
```lua
local R = require(game:GetService("ReplicatedStorage").Shared.GuideRules)
local B = { step = 1, complete = false, hasShip = true, hasCharacter = true, aboard = false, atHelm = false,
	inWater = false, sawWater = false, returnShown = false, moored = true, onGangplank = false, anchorDown = true,
	raising = false, sailNotch = 0, rudderNotch = 0, pinned = false, stalled = false, courseDone = false,
	gateTarget = "LaneExit", nearLadder = "LadderPort", jumpSide = "JumpPort", walkTarget = "Capstan" }
local function s(t) local c = table.clone(B) for k, v in t do c[k] = v end return c end
local H = { aboard = true, atHelm = true }
local function h(t) local c = table.clone(H) for k, v in t do c[k] = v end return c end
local cases = {
	{ { step = 0 }, "Off" }, { { step = 9, complete = true }, "Off" }, { { hasShip = false }, "Wait" },
	{ {}, "World:Gangplank" }, { { onGangplank = true }, "World:BoardPoint" },
	{ { actionPrompt = "BoardPrompt" }, "Button:ActionButton" },
	{ { inWater = true, moored = false, nearLadder = "LadderStarboard" }, "World:LadderStarboard" },
	{ { inWater = true, returnShown = true }, "Button:ReturnButton" },
	{ { inWater = true, returnShown = true, actionPrompt = "ClimbPrompt" }, "Button:ActionButton" },
	{ { step = 2, aboard = true }, "World:HelmPedestal" },
	{ { step = 2, aboard = true, actionPrompt = "HelmPrompt" }, "Button:ActionButton" },
	{ h({ step = 3 }), "Button:AnchorButton" }, { h({ step = 3, raising = true }), "Button:SailUpButton" },
	{ h({ step = 3, raising = true, sailNotch = 1 }), "Wait" },
	{ h({ step = 4, anchorDown = false, sailNotch = 1 }), "World:LaneExit" },
	{ h({ step = 4, anchorDown = false, sailNotch = 1, hint = "RudderRight" }), "Button:RudderRightButton" },
	{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, pinTurn = "RudderLeft" }), "Button:RudderLeftButton" },
	{ h({ step = 5, anchorDown = false, sailNotch = 1, rudderNotch = 1 }), "Button:RudderCenterButton" },
	{ h({ step = 5, anchorDown = false, sailNotch = 1 }), "Button:LeaveHelmButton" },
	{ { step = 5, aboard = true, anchorDown = false, sailNotch = 1 }, "World:Capstan" },
	{ { step = 5, aboard = true, anchorDown = false, sailNotch = 1, stalled = true }, "World:HelmPedestal" },
	{ h({ step = 6, anchorDown = false, sailNotch = 1 }), "Button:AnchorButton" }, { { step = 6, aboard = true }, "Wait" },
	{ h({ step = 7 }), "Button:LeaveHelmButton" }, { { step = 7, aboard = true }, "World:JumpPort" },
	{ { step = 7, aboard = true, sawWater = true }, "Wait" }, { h({ step = 8 }), "Button:AnchorButton" },
	{ h({ step = 8, anchorDown = false, sailNotch = 1, courseDone = true }), "Wait" },
}
local fails = {}
for i, c in cases do
	local got = R.key(R.resolve(s(c[1])))
	if got ~= c[2] then table.insert(fails, string.format("case %d: %s ~= %s", i, got, c[2])) end
end
for i, c in { { 25, 0, "RudderRight" }, { 25, 1 }, { -25, 0, "RudderLeft" }, { 3, 1, "RudderCenter" }, { 3, 0 }, { 12, -1 } } do
	if R.rudderCoach(c[1], c[2]) ~= c[3] then table.insert(fails, "coach " .. i) end
end
local function near(a, b) return math.abs(a - b) < 0.005 end
for i, c in { { -0.5, 0.5, false, 1, 16 / 9, 0.06, 0.5, -90 }, { 1.5, 0.5, false, 1, 16 / 9, 0.94, 0.5, 90 },
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.6, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.3, 0 },
	{ 0, 0.2, false, 1, 1, 0.3, 0.38, -59.04 }, { 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.5, -90 } } do
	local x, y, r = R.edgePlacement(c[1], c[2], c[3], c[4], c[5])
	if not (near(x, c[6]) and near(y, c[7]) and math.abs(r - c[8]) < 0.1) then table.insert(fails, "edge " .. i) end
end
return #fails .. " failed " .. table.concat(fails, "; ")
```
>>>>>>> REPLACE
### P23 — Part Budget: cycle 5 adds nothing
<<<<<<< FIND
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycle 4 changes no part. Counts are BaseParts after the listed unions.
=======
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycles 4 and 5 change no part: the cycle-5 tutorial guide is HUD-only, with no BasePart, BillboardGui or runtime client part. Counts are BaseParts after the listed unions.
>>>>>>> REPLACE
### P24 — Walkthrough: guide checks per step
<<<<<<< FIND
**Steps:**
=======
**Guide checks (cycle 5).**
- The guide is presentation only. No server expectation below changes, no guide result is an abort, and the guide adds no controls (GuideLayer holds no buttons).
- Within 1 s of each step's last action, run the Guide snippet (Client) and compare the result with the table.
- Report a missing or wrong cue, or any `bad=` entry, as MEDIUM.
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 7, 8 and 10).
```lua
local lp = game:GetService("Players").LocalPlayer
local hud = lp.PlayerGui:FindFirstChild("ShipHud")
local layer = hud and hud:FindFirstChild("GuideLayer")
if not layer then return "no GuideLayer" end
local pointer = hud:FindFirstChild("GuidePointer", true)
local halo = hud:FindFirstChild("GuideHalo", true)
local finder = lp.PlayerGui:FindFirstChild("OwnShipMarker")
local function shown(g)
	local c = g
	while c and c ~= hud do
		if c:IsA("GuiObject") and not c.Visible then return false end
		c = c.Parent
	end
	return c == hud
end
local a, m, e = layer:GetAttributes(), layer.TargetMarker, layer.EdgeArrow
local p = pointer ~= nil and shown(pointer)
local bad = {}
if m.Visible and e.Visible then table.insert(bad, "marker+edge") end
if (m.Visible or e.Visible) and p then table.insert(bad, "arrow+pointer") end
if finder and finder.Enabled and (m.Visible or e.Visible or p) then table.insert(bad, "finder+guide") end
if p and not (halo and halo.Parent == pointer.Parent and shown(halo)) then table.insert(bad, "halo") end
return string.format(
	"step=%s cue=%s mode=%s key=%s marker=%s(%.3f,%.3f) edge=%s(%.3f,%.3f) pointer=%s in=%s finder=%s arrowY=%.3f wp=%s sl=%s bad=%s",
	tostring(a.GuideStep), tostring(a.GuideCue), tostring(a.GuideMode), tostring(a.GuideKey),
	tostring(m.Visible), m.Position.X.Scale, m.Position.Y.Scale, tostring(e.Visible), e.Position.X.Scale, e.Position.Y.Scale,
	tostring(p), pointer and pointer.Parent and pointer.Parent.Name or "none", tostring(finder and finder.Enabled),
	finder and finder.MarkerArrow.Position.Y.Scale or -1, tostring(a.GuideWorldPoint), tostring(a.GuideShipLocal),
	if #bad == 0 then "none" else table.concat(bad, ","))
```
Projection check (Client; step 6, mode OnTarget on a ship target). Expect |dx| ≤ 0.02, and dy between −(Guide.BobScale + 0.02) and 0.02:
```lua
local lp = game:GetService("Players").LocalPlayer
local layer = lp.PlayerGui.ShipHud.GuideLayer
local ship = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
local sl = layer:GetAttribute("GuideShipLocal")
if not (ship and sl and layer.TargetMarker.Visible) then return "no on-screen ship target" end
local sp = workspace.CurrentCamera:WorldToScreenPoint(ship.HullRoot.CFrame * sl)
local q = (Vector2.new(sp.X, sp.Y) - layer.AbsolutePosition) / layer.AbsoluteSize
local mp = layer.TargetMarker.Position
return string.format("dx=%.3f dy=%.3f", mp.X.Scale - q.X, mp.Y.Scale - q.Y)
```

| Step | GuideCue, in order | Also expect |
|---|---|---|
| 1 | World:Gangplank | mode OnTarget (Edge if the camera starts turned); GuideWorldPoint (-11.5, 9.5, 200) ± 0.5; finder=false; bug #6: arrowY differs across three reads 0.2 s apart, each in [0, 0.2] |
| 2 | Button:ActionButton (BoardPrompt) or World:BoardPoint on the plank → aboard: World:HelmPedestal | in=ActionButton on the Button cue; aboard: mode Edge or OnTarget, GuideShipLocal (0, 14.5, 27) ± 0.5 |
| 3 | Button:ActionButton (HelmPrompt) → seated: Button:AnchorButton | key=R; halo shown; marker and edge hidden |
| 4 | Button:AnchorButton → Button:SailUpButton (key W) within 1 s of the click → World:LaneExit | click-through: AnchorDown=false and SailNotch=1 as before. While HullRoot z > 60: GuideWorldPoint (-25, 8, 0) ± 1, and the bearing from HullRoot to it within ±3° of NextGateBearingDeg (`ShipMath.relDeg`). Mode OnTarget or Hidden, never Edge |
| 5 | World:LaneExit → World:Gate1 ((0, 8, 0) ± 1), or Button:RudderLeftButton/RudderRightButton/RudderCenterButton | sign check at each read: Right ⇒ NextGateRelDeg > 0, Left ⇒ < 0, Center ⇒ \|rel\| < 10; during a pin recovery a rudder button with Speed < 1.5 is expected |
| 6 | Button:RudderCenterButton (key C) or Button:LeaveHelmButton (key Space) → World:Capstan | click-through: AtHelm=false; GuideShipLocal (0, 11, -12) ± 0.5; moving ship: two reads 1 s apart, GuideShipLocal equal within 0.05 and GuideWorldPoint moved 12 ± 3 studs; projection check passes |
| 7 | World:HelmPedestal (Edge while facing the bow) → Button:ActionButton → Button:AnchorButton → Wait | click-through: AnchorDown=true |
| 8 | Button:LeaveHelmButton → World:JumpStarboard, then World:JumpPort at (-6, 8, 3) → after the drop, World:LadderPort or Button:ActionButton | click-through: AtHelm=false; before the drop GuideShipLocal (-16, 2, 3) ± 0.7 and GuideWorldPoint.Y 2 ± 0.2 |
| 9 | Button:ActionButton (ClimbPrompt), or Button:ReturnButton after 15 s with no prompt in reach → aboard: Wait → World:HelmPedestal | in=ActionButton |
| 10 | Button:ActionButton → Button:AnchorButton → Button:SailUpButton only if SailNotch read 0 → World:Gate2/Gate3/FinishGate, or a rudder button | click-through: AnchorDown=false; GuideWorldPoint = the next gate's centre at y 8 ± 1 |
| 11 | Off | marker, edge, pointer and halo hidden; GuideStep 0 |

On any read with mode Edge, EdgeArrow.Position must be within x 0.048..0.952 and y 0.288..0.612, and not in the notch (x < 0.30 and y < 0.46).

**Steps:**
>>>>>>> REPLACE
### P25 — Risk Areas: tutorial guide
<<<<<<< FIND
  - CourseService runs on the server, which sees everything, so gate detection never depends on streaming.
=======
  - CourseService runs on the server, which sees everything, so gate detection never depends on streaming.
- **MEDIUM: tutorial guide (cycle 5).**
  - **Input.** The pointer and halo sit inside the button they mark, with Active false and Interactable false. The walkthrough clicks five buttons through a halo. Fallback if a device still hit-tests them: parent both to the button's parent, positioned from the button's Position and Size, at a lower ZIndex.
  - **Client copies of server rules:** CourseService.aimPoint, BoardingService's moored test, the chunk's pin rule and the walkthrough's steering levels.
    - If a copy drifts, it shows a wrong cue for a moment and never changes progress, because the server decides every step.
    - Change both sides together. The step-4 bearing check and the step-5 sign check catch drift.
  - **Inferred server-only state.**
    - `wasOverboard` is inferred as sawWater.
    - The raise window is the AnchorRaising toast plus Anchor.RaiseSeconds and Guide.RaiseSlackSeconds. A lost toast keeps the anchor ring up about 2.5 s longer, and the server ignores a second press.
  - **Streaming.** Tag signals and FindFirstChild at use, with the BoardPoint, "not moored" and bearing-point fallbacks.
  - **Frame order.** The render step runs after the camera, so the marker, the hull and the camera share one frame. The step-6 projection check guards this.
  - **Over-guidance.** One cue at a time, nothing shown in Wait states, hints held 0.8 s, and Guide.Enabled as a kill switch. A player-facing "hide guide" setting is a later feature.
  - **APIs.** `UserInputService.PreferredInput` and `GuiService.ReducedMotionEnabled` are read inside pcall. If either is missing, key letters follow GetLastInputType and motion stays on.
>>>>>>> REPLACE
### P26 — Mobile Checklist
<<<<<<< FIND
- [x] UI is Scale-based; every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones.
=======
- [x] UI is Scale-based; every button is at least 0.12 of screen height (about 47 pt), clear of the thumbstick and jump zones. ReturnButton sits beside ActionButton at (0.61,0.62) (cycle 5, #17). The tutorial guide adds no touch target, and its pointers stay outside both CoreGui corners.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
- **Design.** A screen-space guide. The core is hud-guide (the only design with an off-screen edge arrow). On top of it go kid-first's rules:
  - one cue at a time;
  - the pointer and halo parented into the button, so no AbsolutePosition maths;
  - handoff by the `_actionPrompt` name;
  - centre the rudder before LeaveHelm;
  - GuideCue as the oracle;
  - the finder bob inside the billboard.
- **Must_fix items applied:**
  - the edge arrow is never shown at the helm;
  - no server `NextAimPoint` (the client copies aimPoint);
  - GateArrow stays as built (no pulse, never hidden);
  - one amber, #FFB43B;
  - no world beacon during button steps, no chevron parts, and the finder is suppressed while a cue shows;
  - pointer sides as Content rows (Top, Bottom, AboveRow);
  - the rudder coach works by sign with the 20/5 thresholds (both judges' points reconciled);
  - reduced motion is handled;
  - key letters follow PreferredInput;
  - the rules are pure and table-tested;
  - screen mapping goes through GuideLayer.AbsolutePosition/AbsoluteSize.
- **New ReplicatedStorage.Shared.GuideRules** (pure): resolve, rudderCoach, isOnScreen, edgePlacement, bounce, key, validate.
- **New StarterGui.ShipHud.GuideView:** caches, snapshot, cue application, a BindToRenderStep at Camera+1, and debug attributes on GuideLayer.
- **HudController:**
  - pcall-requires GuideView and calls start and refresh;
  - opens the raise window from Ui_Notify(AnchorRaising);
  - `OwnShipMarker.Enabled = not aboard and not guideActive`;
  - the MarkerArrow bob tween (#6).
- **Balance:** a Guide table plus Ui.MarkerBobScale and Ui.MarkerBobSeconds. **Content:** TutorialSteps.Guide, GuideButtons, GuideGlyphs, GuideButtonIndex.
- **UI:** the GuideLayer tree under ShipHud, created in Edit, and ReturnButton moved to (0.61,0.62)/(0.16,0.13) (#17).
- **No change** to the world, the Sloop template, remotes, server scripts or replicated attributes. 0 parts; scripts go from 16 to 18.
- **#16:** helm-exit step 1 is reworded as two guard sets; no code change.
- **Walkthrough:** a Guide snippet (Client) with invariants at every step, plus:
  - a per-step GuideCue table;
  - the lane-exit bearing check and the rudder sign check;
  - a moving-ship lock check and a projection check;
  - the edge-track bounds;
  - a HIGH click-through proof on five buttons;
  - the #6 arrowY reads.
- **Build Order "M1 guide round":** a GuideRules unit chunk in Edit, and the playtester's structural checks.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE
