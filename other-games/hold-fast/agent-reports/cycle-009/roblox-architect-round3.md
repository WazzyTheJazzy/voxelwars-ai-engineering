=== CYCLE 9 ROUND 3 PATCHES ===
Target: scratchpad/arch_c9d.md. Each FIND below appears exactly once in the file (checked with Grep, before any patch) and no REPLACE creates a later FIND's text, so the patches can be applied in any order. A FIND that is only part of a line replaces just that part.

As-built checks behind these patches:
- `RateLimiter.luau:2` and `luau-scripter.md:205,308` both require the rate limit as a handler's first call.
- The `GuideDeps` type (`HudController.client.luau:154-160`) and the `Deps` type (`GuideView.luau:37-43`) have no `getActionPrompt` field.
- `showToast` is at `HudController:304`.
- `BoardingService.luau:355` is the only Sinking guard in BoardingService.
- `ShipController.luau:206-210` rolls and pitches HullRoot.
- `computer-player.md:129-131` sets a 30-minute default. The cycle-7 and cycle-8 player reports ran under a 75-minute box.

### O1 — Overview: ShipRegistry gains despawnAi (L14)
<<<<<<< FIND
  - AI-ship bookkeeping: release, a Destroying hook and getShipById;
=======
  - AI-ship bookkeeping: release, a Destroying hook, getShipById and despawnAi;
>>>>>>> REPLACE

### O2 — Overview: AttachedShips (L14)
<<<<<<< FIND
- `ShipController` gains `setAiIntent`, `setHalted`, `setRideOffset` and `count`.
=======
- `ShipController` gains `setAiIntent`, `setHalted`, `setRideOffset` and `count`, and writes `Workspace.Ships.AttachedShips` on every attach and detach.
>>>>>>> REPLACE

### O3 — Overview: InSparringOnly (L14)
<<<<<<< FIND
- The prompt-filter attributes `AfterTutorial` and `WhenLeaking`.
=======
- The prompt-filter attributes `AfterTutorial`, `WhenLeaking` and `InSparringOnly`.
>>>>>>> REPLACE

### O4 — Overview: verifier rounds 2 and 3 (L14)
<<<<<<< FIND
**Verifier round 1.** All 31 findings are folded in. The narrowed ones are listed in reports/cycle-009/roblox-architect.md.
=======
**Verifier round 1.** All 31 findings are folded in. The narrowed ones are listed in reports/cycle-009/roblox-architect.md.
**Verifier round 2.** 45 findings, folded in as the cycle-9 delta (reports/cycle-009/roblox-architect-delta.md).
**Round 3** (a consistency check of the delta, reports/cycle-009/m2-delta-consistency.md): 6 MEDIUM and 15 LOW, folded in by reports/cycle-009/roblox-architect-round3.md.
>>>>>>> REPLACE

### O5 — Service tree: Main's groups (L14)
<<<<<<< FIND
M2 adds Cannonballs and SinkingShips)
=======
M2 adds Cannonballs, SinkingShips and AiShips)
>>>>>>> REPLACE

### O6 — Main step 2: Cannonballs also collides with AiShips (L14)
<<<<<<< FIND
`Cannonballs` keeps colliding with `Default` and `Ships`, so balls splash on the map and hit hulls.
=======
`Cannonballs` keeps colliding with `Default`, `Ships` and `AiShips`, so balls splash on the map and hit hulls, the practice ship's included.
>>>>>>> REPLACE

### O7 — HudController: getActionPrompt in both dep types (L2)
<<<<<<< FIND
It returns the ProximityPrompt the ActionButton mirrors, or nil.
=======
It returns the ProximityPrompt the ActionButton mirrors, or nil.
    - Types (round 3): add `getActionPrompt: (() -> ProximityPrompt?)?` to HudController's `GuideDeps` (HudController.client.luau:154-160) and to GuideView's `Deps` (GuideView.luau:37-43). Under `--!strict`, a table literal with a field its type lacks fails the check. GuideView treats a missing dep as actionOnTarget false.
>>>>>>> REPLACE

### O8 — HudController: `_cannon` declared above showToast (L3)
<<<<<<< FIND
New state lives in one `_cannon` table and new constants in a frozen `CANNON` table.
=======
New state lives in one `_cannon` table and new constants in a frozen `CANNON` table. Declare both above `showToast`, because showToast and refilterAll read `_cannon` (round 3).
>>>>>>> REPLACE

### O9 — GuideView: predicted side from a flat offset (L15)
<<<<<<< FIND
`GuideRules.cannonSide(_fight.cannonTarget, HullRoot.CFrame:PointToObjectSpace(Balance.Sparring.Center).X, duelX)`.
=======
`GuideRules.cannonSide(_fight.cannonTarget, centerX, duelX)`, with `centerX = ((Balance.Sparring.Center - HullRoot.Position) * Vector3.new(1, 0, 1)):Dot(HullRoot.CFrame.RightVector)`. This is a flat offset, computed the same way as AiShipService's s, so the ship's roll never flips the predicted side (round 3).
>>>>>>> REPLACE

### O10 — CannonService: the load timer waits out the gunner's reload (L1)
<<<<<<< FIND
Loaded true after `Cannon.LoadSeconds` if the claim still holds.
=======
Loaded true at `math.max(now + Cannon.LoadSeconds, _readyAt[player] or 0)` if the claim still holds. So the guide never shows FIRE while the gunner's own reload would refuse it (round 3).
>>>>>>> REPLACE

### O11 — CannonService: the per-player reload text (L1)
<<<<<<< FIND
sits at a second cannon (loaded in 1 s) still waits out `Cannon.ReloadSeconds`.
=======
sits at a second cannon still waits out `Cannon.ReloadSeconds`, and that cannon's Loaded stays false until then (onClaim's load timer, round 3).
>>>>>>> REPLACE

### O12 — applyHit rule 4: a sinking AI's ball never lands (L5)
<<<<<<< FIND
4. an AI's ball (firingShip has OwnerUserId 0) → false unless
=======
4. an AI's ball (firingShip has OwnerUserId 0) → false if firingShip is Sinking. Round 3: a ball still in flight when the practice ship starts to sink must not land after the win's repair. Otherwise → false unless
>>>>>>> REPLACE

### O13 — HullService water: the settle still calls setRideOffset (M3)
<<<<<<< FIND
Their WaterLevel stays 0, and setRideOffset is never called for them.
=======
Their WaterLevel stays 0, and the water loop never calls setRideOffset for them. The sink settle (beginSinking's thread) still does, so the practice ship settles 7 studs over 8 s (round 3).
>>>>>>> REPLACE

### O14 — AiShipService: "never" becomes "rarely" (L15)
<<<<<<< FIND
so ShipController's out-of-bounds turn never fights the AI.
=======
so ShipController's out-of-bounds turn rarely fights the AI. It can still happen: with a 126-stud turn radius, a hull can swing past a carrot that sits 10 studs inside the bound (round 3).
>>>>>>> REPLACE

### O15 — AiShipService: s from a flat offset (L15)
<<<<<<< FIND
`s = if target.HullRoot.CFrame:PointToObjectSpace(Sparring.Center).X >= 0 then 1 else -1`.
=======
`s = if ((Sparring.Center - target.HullRoot.Position) * Vector3.new(1, 0, 1)):Dot(target.HullRoot.CFrame.RightVector) >= 0 then 1 else -1`. It uses a flat offset, so the hull's roll never flips the side (round 3).
>>>>>>> REPLACE

### O16 — Data Flow Cannon_Command: rate limit first, key from the raw index (M5)
<<<<<<< FIND
1) `typeof == "number"`, integer, not NaN, `1..#Content.CannonCommands` 2) the kind's key, the only rate limit: `RateLimiter.allow(player, if row.Id == "Fire" then "Cannon_Fire" elseif row.Id == "LeaveCannon" then "Cannon_Leave" else "Cannon_Aim")` (no shared flood key, cycle 9 delta) 3)
=======
1) the kind's key, the only rate limit and the handler's first call (round 3), chosen from the raw payload before any type check: `RateLimiter.allow(player, if commandIndex == Content.CannonCommandIndex.Fire then "Cannon_Fire" elseif commandIndex == Content.CannonCommandIndex.LeaveCannon then "Cannon_Leave" else "Cannon_Aim")`. `==` never errors, so any payload works, and an invalid one is charged to Cannon_Aim (no shared flood key, cycle 9 delta) 2) `typeof == "number"`, integer, not NaN, `1..#Content.CannonCommands` 3)
>>>>>>> REPLACE

### O17 — Config SideHysteresisStuds readers (L14)
<<<<<<< FIND
from cycle 8 the target ladder (GuideRules.ladderSide, #25) |
=======
from cycle 8 the target ladder (GuideRules.ladderSide, #25); from cycle 9 the duel cannon side while the practice ship duels you (GuideRules.cannonSide's duelLocalX) |
>>>>>>> REPLACE

### O18 — UI Brief: FireLabel is static (L13)
<<<<<<< FIND
the fill sizes (ReloadFill Size included), FireLabel.Text, and PracticeGui.
=======
the fill sizes (ReloadFill Size included), and PracticeGui. FireLabel's "FIRE" is static Edit text, and no script writes it (round 3).
>>>>>>> REPLACE

### O19 — Connection Point: GateArrow inside the zone (L14)
<<<<<<< FIND
the compass GateArrow points at the centre (CourseService).
=======
the compass GateArrow points at the centre (CourseService) until you enter the zone. HudController hides it inside SparringWaters during the fight chain.
>>>>>>> REPLACE

### O20 — Change map: ShipController (M6)
<<<<<<< FIND
CHANGE: seaHold in the state; setAiIntent (AI only), setHalted, setRideOffset, count().
=======
CHANGE: seaHold in the state; setAiIntent (AI only), setHalted, setRideOffset, count(); `Workspace.Ships:SetAttribute("AttachedShips", n)` on every attach and detach (cycle 9 delta).
>>>>>>> REPLACE

### O21 — Change map: BoardingService (M6)
<<<<<<< FIND
CHANGE: isAboard is false on a Sinking ship; bindShip returns for AI ships; the onShipRespawned board and the ShipBack toast.
=======
CHANGE: isAboard is false on a Sinking ship; bindShip returns for AI ships; the onShipRespawned board and the ShipBack toast; the Sinking guards in onClimbPrompt, onBoardPrompt and boardTo (cycle 9 delta; Ship_ReturnRequest already has one, BoardingService.luau:355).
>>>>>>> REPLACE

### O22 — Change map: TutorialService (M6)
<<<<<<< FIND
CHANGE: the fight attributes at start, the fight chain after TutorialComplete, and 5 new checks.
=======
CHANGE: the fight attributes at start, the fight chain after TutorialComplete, and 5 new checks; `pcall(HullService.onFightComplete, player)` in the tick that sets FightComplete, through a new require TutorialService → HullService (cycle 9 delta; HullService never requires TutorialService).
>>>>>>> REPLACE

### O23 — Change map: HudController (M6, L2, L3)
<<<<<<< FIND
CHANGE: CannonPanel, HullGauge, the filter attributes, the `{fightsteps}` token and pulse, TutorialPanel's fight rows, the ActionButton, ReturnButton and GateArrow rules; `_cannon` and `CANNON`.
=======
CHANGE: CannonPanel, HullGauge, the filter attributes, the `{fightsteps}` token and pulse, TutorialPanel's fight rows, the ActionButton, ReturnButton and GateArrow rules; `_cannon` and `CANNON`, declared above showToast (round 3). Cycle 9 delta: the `getActionPrompt` dep (and its field in `GuideDeps`), the `InSparringOnly` filter, `_cannon.inSparring` and its GateArrow rule, the FightStepDone no-overwrite toast, and refreshMarker hiding the finder while your ship is Sinking.
>>>>>>> REPLACE

### O24 — Change map: GuideRules (M6)
<<<<<<< FIND
CHANGE: snapshot fields, FLOWS + Spar, Cannon, Fire; resolve's fight branch; commandCue for CannonCommands; aimCoach; validate; REQUIRED_GUIDE_KEYS 50.
=======
CHANGE: snapshot fields, FLOWS + Spar, Cannon, Fire; resolve's fight branch; commandCue for CannonCommands; aimCoach; validate; REQUIRED_GUIDE_KEYS 50. Cycle 9 delta: `cannonSide`, the `actionOnTarget` snapshot field, and fight rule 6's side test.
>>>>>>> REPLACE

### O25 — Change map: GuideView and its edge case (M6)
<<<<<<< FIND
  - CHANGE: `_fight` and `FIGHT` (189 locals), the fight snapshot, the SparringBuoy gate target, the cannon ship targets, KeyCap from CannonCommands, GuideChain.
  - EDGE CASES: with no practice ship, cannonTarget holds and aimHint is nil (Wait while seated).
=======
  - CHANGE: `_fight` and `FIGHT` (189 locals), the fight snapshot, the SparringBuoy gate target, the cannon ship targets, KeyCap from CannonCommands, GuideChain. Cycle 9 delta: CannonMath loaded lazily on the first fight-mode tick, `actionOnTarget` from `getActionPrompt` (and its field in `Deps`), and cannonTarget through GuideRules.cannonSide from a flat offset (round 3).
  - EDGE CASES: with no practice ship, cannonTarget is the predicted side (the side nearer `Sparring.Center`) and aimHint is nil (Wait while seated).
>>>>>>> REPLACE

### O26 — Build Order 1f: never destroy the only good template (M4)
<<<<<<< FIND
     1. Destroy the patched Sloop wherever it is, `Workspace.TemplateBuild.Sloop` or `ServerStorage.ShipTemplates.Sloop`, plus `Workspace.TemplateBuild` and `ServerStorage.ProjectileParts`. Cycle 9 delta: a check that fails after step e finds the patched Sloop already moved.
     2. Move `M2TemplateBackup.Sloop` back to `ShipTemplates`, and destroy the empty backup folder.
=======
     1. Only if `ServerStorage.M2TemplateBackup.Sloop` exists:
        - destroy `Workspace.TemplateBuild`, and any Sloop in it;
        - destroy `ShipTemplates.Sloop` only if it has `CannonPort1` (patched). Cycle 9 delta: a check that fails after step e finds the patched Sloop already moved;
        - destroy `ServerStorage.ProjectileParts`.
        - With no backup, chunk c stopped at an assert before it touched the template (round 3). Leave `ShipTemplates` alone. Destroy a stale `Workspace.TemplateBuild` only while `ShipTemplates.Sloop` exists. If there is neither a backup nor a `ShipTemplates.Sloop`, stop and report: M1 step 4 rebuilds the template.
     2. If `ShipTemplates` now holds no Sloop, move `M2TemplateBackup.Sloop` back to it. Then destroy the backup folder.
>>>>>>> REPLACE

### O27 — Reviewer focus: Cannon_Command order (M5)
<<<<<<< FIND
Cannon_Command's order and its three per-kind keys
=======
Cannon_Command's order (the per-kind rate limit first, keyed from the raw index; round 3) and its three per-kind keys
>>>>>>> REPLACE

### O28 — Build Order step 7: wall clock (L12)
<<<<<<< FIND
M1 alone cost about 48-60 rounds in cycles 7 and 8.
=======
M1 alone cost about 48-60 rounds in cycles 7 and 8. Wall clock: 75 min from the start call, as in cycles 7 and 8, not the agent's default 30 (round 3).
>>>>>>> REPLACE

### O29 — Build Order step 7: wording (L10)
<<<<<<< FIND
   - Run the M1 walkthrough in the same session, then the Fight walkthrough:
     - steps 1-10;
     - then the Proof snippet, which is step 11's first action;
     - skip the rest of step 11: no AnchorButton click and no stop.
=======
   - Run the M1 walkthrough first: steps 1-10, then the Proof snippet. Skip the rest of step 11: no AnchorButton click and no stop. Then run the Fight walkthrough in the same session (reworded in round 3).
>>>>>>> REPLACE

### O30 — Build Order step 7: keep the step-8 Trail read (L7)
<<<<<<< FIND
Skip the Trail and Visibility snippets, the ride probe, the Camera yaw snippet and the other captures. Cycle 8 proved them, and no trail geometry changed except the aft-cannon vias.
=======
Skip the other Trail snippets, the Visibility snippets, the ride probe, the Camera yaw snippet and the other captures. Cycle 8 proved them, and no trail geometry changed except the aft-cannon vias.
   - Keep one Trail snippet read at M1 step 8, before the drop, because that route may now pass the aft-cannon vias (Trail table, step 8). The ship is anchored there, so the read costs no sailing time (round 3).
>>>>>>> REPLACE

### O31 — Walkthrough header: wall clock (L12)
<<<<<<< FIND
- Round budget: 110: M1 45, M2 to the step-6 proof 35, and M2 steps 7-9 30.
=======
- Round budget: 110: M1 45, M2 to the step-6 proof 35, and M2 steps 7-9 30. Wall clock: 75 min (round 3).
>>>>>>> REPLACE

### O32 — Walkthrough header: the step-8 Trail read (L7)
<<<<<<< FIND
It skips the Trail and Visibility snippets, the ride probe,
=======
It skips the Trail snippets except one read at step 8 (the aft-cannon vias; round 3), the Visibility snippets, the ride probe,
>>>>>>> REPLACE

### O33 — M1 guide table row 11 (L11)
<<<<<<< FIND
| 11 | Fight 1 (cycle 9) |
=======
| 11 | Fight 1 (cycle 9; in the cycle-9 regression, M2 step 1 replaces this read) |
>>>>>>> REPLACE

### O34 — M2 abort carry-over: HullRoot-Y band follows the water (L4)
<<<<<<< FIND
- the HullRoot-Y/UpVector rule;
=======
- the HullRoot-Y/UpVector rule, with the Y band widened to [-3 - WaterLevel × Hull.SinkDepthAtFull, 3], because water rides your hull down to -2.97 before it sinks (round 3). The Fight snippet's `water=` is WaterLevel;
>>>>>>> REPLACE

### O35 — Recorder: when to arm it (L8)
<<<<<<< FIND
- Arm it once, after M2 step 3.
=======
- Arm it once, during M2 step 3, before you man the cannon (round 3).
>>>>>>> REPLACE

### O36 — Recorder prose: cap and the new hooks (M2, L9)
<<<<<<< FIND
which holds at most 40 entries.
=======
which holds at most 80 entries (round 3). From round 3 it also logs `toast:<text>` on each Toast text change and `click` on each FireButton press. Its return reports both hooks (`toast=true fire=true`). If either reads false, that path is missing: report it.
>>>>>>> REPLACE

### O37 — Recorder code: cap 80 (M2, L9)
<<<<<<< FIND
while #list > 40 do
=======
while #list > 80 do
>>>>>>> REPLACE

### O38 — Recorder code: log toasts and FIRE clicks (M2)
<<<<<<< FIND
log("armed")
return "recorder armed, run " .. run
=======
local hud = lp.PlayerGui:FindFirstChild("ShipHud")
local toast = hud and hud:FindFirstChild("Toast")
if toast and toast:IsA("TextLabel") then -- a toast that repeats the text already on screen logs nothing
	toast:GetPropertyChangedSignal("Text"):Connect(function() log("toast:" .. toast.Text) end)
end
local panel = hud and hud:FindFirstChild("CannonPanel")
local fire = panel and panel:FindFirstChild("FireButton")
if fire and fire:IsA("GuiButton") then
	fire.Activated:Connect(function() log("click") end)
end
log("armed")
return "recorder armed, run " .. run .. " toast=" .. tostring(toast ~= nil) .. " fire=" .. tostring(fire ~= nil)
>>>>>>> REPLACE

### O39 — Navigation: bail leg from a patch stand point (L6)
<<<<<<< FIND
The leg from a cannon stand point is straight.
=======
The leg from a cannon stand point is straight. From a patch stand point, walk that slot's legs in reverse to its first leg point, then go straight to (0, 8, 3.5). The straight line from slots 1/4 crosses the fore cannon box (round 3).
>>>>>>> REPLACE

### O40 — Fight step 1: the spar chunk first (M1)
<<<<<<< FIND
   - Run the spar chunk before any extra Guide read: the ship is still sailing north at about 12 studs/s (cycle 9 delta).
   - Fight snippet: `FightStep=1`. Guide snippet: GuideCue World:SparringBuoy, or a sail-prep or coach button.
   - If `AnchorDown` reads true, click `HelmPanel.AnchorButton` and wait 3 s. Hold `SailNotch` 1: click SailUpButton at 0, or SailDownButton at 2.
   - The Bearing snippet reads within ±3° of `NextGateBearingDeg`, wrapping at 360.
   - Run the steering chunk with `MODE = "spar"`. Call it again on "timeout", up to 180 s in all.
   - Expect "spar reached" and `FightStep` ≥ 2.
=======
   - Run the steering chunk with `MODE = "spar"` at once, before any other read. The ship is still sailing north at about 12 studs/s, and HarborBounds MinZ -860 is about 22 s away (round 3). Call it again on "timeout", up to 180 s in all.
     - Only if a call returns "timeout" with `Speed` below 1: click `HelmPanel.AnchorButton` if `AnchorDown` reads true and wait 3 s, set `SailNotch` 1 (SailUpButton at 0, SailDownButton at 2), then call the chunk again.
   - Expect "spar reached". Then the Fight snippet reads `FightStep` ≥ 2, and the Guide snippet reads GuideCue Button:AnchorButton (M2 Guide reads, row 2).
   - The Bearing snippet is optional here. If you run it, it reads within ±3° of `NextGateBearingDeg`, wrapping at 360.
>>>>>>> REPLACE

### O41 — Fight step 4: the ball judged against the logged click (M2)
<<<<<<< FIND
   - The log shows `ball:Ship_<UserId>` within 0.3 s of the click, and `<cannon>.Loaded:false` right after it.
=======
   - The log shows `click`, then `ball:Ship_<UserId>` within 0.3 s after it, then `<cannon>.Loaded:false`.
>>>>>>> REPLACE

### O42 — Fight step 4: the toast judged from the log (M2)
<<<<<<< FIND
     - a Toast still visible at the next Client read shows "Hit! 2 more to go". FightStepDone no longer overwrites it.
=======
     - the log shows `toast:Hit! 2 more to go` and no other `toast:` entry within 3 s after it, so FightStepDone no longer overwrites it (round 3: a read cannot see a 3 s toast).
>>>>>>> REPLACE

### O43 — Fight step 4: the dead-FireButton rule (M2)
<<<<<<< FIND
   - No `ball:` entry after a click on a Button:FireButton cue with Loaded true means a dead FireButton. Report a HIGH issue at once.
=======
   - A `click` with no `ball:Ship_<UserId>` within 0.3 s after it, on a Button:FireButton cue with Loaded true, means a dead FireButton. Report a HIGH issue at once.
>>>>>>> REPLACE

### O44 — Fight step 5: stop on the logged sink; capture at once (M2)
<<<<<<< FIND
5. **Sink it.** Repeat Loaded → FireButton until the AI reads `sinking=true`. That is nominally 3 hits; allow up to 12 shots or 120 s.
=======
5. **Sink it.** Repeat Loaded → FireButton, with the Log read after each click, until the log shows `Ai_1.Sinking:true` (round 3: the 8 s settle can end between two reads). That is nominally 3 hits; allow up to 12 shots or 120 s.
   - While the AI reads 20/60 (one pip), take a screen_capture straight after each FireButton click, before any read. Keep the one that shows the ship settling for step 6.
>>>>>>> REPLACE

### O45 — Fight step 6: judge the step-5 capture (M2)
<<<<<<< FIND
   - Take a screen_capture of the settling practice ship, showing empty pips on a readable PracticeGui. The 1-s confetti is not judged.
=======
   - Judge the step-5 capture taken straight after the sinking shot. It should show the practice ship settling, with empty pips on a readable PracticeGui. The 1-s confetti is not judged. If the ship was already gone, write "capture missed". That is not a failure (round 3).
>>>>>>> REPLACE

### O46 — Fight step 8: the evicted entry (L9)
<<<<<<< FIND
(Sink.Seconds 8 + Ai.RespawnSeconds 15 + 5).
=======
(Sink.Seconds 8 + Ai.RespawnSeconds 15 + 5). If the 80-entry cap has evicted `Ai_1.Sinking:true`, take its timestamp from the step-6 Log read (round 3).
>>>>>>> REPLACE

### O47 — Loss drill: the bail walk (L6)
<<<<<<< FIND
While `water` > 0, walk to (0, 8, 3.5), check
=======
While `water` > 0, walk to (0, 8, 3.5), check
>>>>>>> REPLACE
(Replace with the text below instead. The block above repeats the FIND so its start and end are visible.)
<<<<<<< FIND
While `water` > 0, walk to (0, 8, 3.5), check
=======
While `water` > 0, walk to (0, 8, 3.5) (from a patch stand point, by that slot's legs in reverse; see Navigation), check
>>>>>>> REPLACE

### O48 — Loss drill: the own-ship sink judged from the log (M2, same class)
<<<<<<< FIND
Stand still until your ship reads `sinking=true`.
=======
Stand still, with the Log read every 10 s, until the log shows `Ship_<UserId>.Sinking:true` or a read shows `sinking=true` (round 3: the 8 s settle can end between reads).
>>>>>>> REPLACE

### O49 — M2 Guide reads row 1 (M1)
<<<<<<< FIND
| 1 | Fight 1 | sail prep → World:SparringBuoy, or a coach or pin button (row 5's rules) | GuideWorldPoint (-360, 8, -360) ± 1; trail=Hidden |
=======
| 1 | Fight 1 | sail prep → World:SparringBuoy, or a coach or pin button (row 5's rules) | GuideWorldPoint (-360, 8, -360) ± 1; trail=Hidden. The cycle-9 regression does not read this row, because step 1 runs the spar chunk first; the M2 checks' fight rows 1-3 prove it (round 3) |
>>>>>>> REPLACE

Note for the Game Master on O47: apply only the second FIND/REPLACE pair. The first pair is a no-op with an identical FIND and REPLACE, so applying both gives the same result.

=== DECISION SUMMARY ===
Nothing is rejected: I checked all 21 items against arch_c9d.md and the mirror, and each one holds. Where I changed a fix, the reason is given.
- M1 (fight step 1 order): O40, O49. I kept the anchor and sail fallback, but only after a "timeout" with Speed < 1. The chunk does not raise the anchor or set the sail, and those are already right after M1 step 10. Row 1 of the M2 Guide table is marked "not read"; the M2 checks' fight rows 1-3 cover it.
- M2 (short events judged from the log): O36, O37, O38, O41-O45, plus O48 (the same problem at loss-drill step 5).
  - The hooks use FindFirstChild, not WaitForChild, so the arming call can never hang, and the return reports whether each hook attached.
  - I raised the cap from 40 to 80: the new toast and click entries, plus AI balls every 6 s, would evict entries inside step 5.
  - The report says "capture straight after the shot that leaves 1 pip". That capture would come before the sink, so O44 takes it straight after each click fired at one pip.
- M3 (setRideOffset for AI ships): O13.
- M4 (step 1f.1 could destroy the only good template): O26. I added a guard to step 2, which now restores the backup only when ShipTemplates has no Sloop, so a leftover backup cannot create two templates. A run with no backup and no template stops and reports.
- M5 (Cannon_Command rate limit first): O16 and O27. Comparing an untyped payload with `==` never errors (RateLimiter.luau:2; luau-scripter.md:205,308).
- M6 (change map and GuideView edge case): O20-O25. Each item exists in Scripts Detail at lines 1042, 1092-1094, 1201, 1231-1239, 1271-1286, 1378-1417, 1431 and 1556-1563. The edge case contradicted line 1556.
- L1 (FIRE shown while the reload refuses it): O10, and O11 for the stale "(loaded in 1 s)" text at line 2027.
- L2 (getActionPrompt missing from both dep types): O7 and O23/O25. Confirmed at HudController:154-160 and GuideView:37-43.
- L3 (`_cannon` declared after showToast): O8 and O23.
- L4 (HullRoot-Y abort band): O34. SinkDepthAtFull is 3, so water at 0.99 puts HullRoot at -2.97.
- L5 (late AI ball after the win): O12. onSinking(AI) sets AiState only and leaves DuelTargetUserId in place (line 2174), so rule 4 alone let the ball land.
- L6 (bail leg crosses the fore cannon box): O39 and O47. I generalised the fix to reverse legs for every slot, which also keeps slots 3/6 on the ramp.
- L7 (Trail regression gap): O30 and O32.
- L8 (when to arm the recorder): O35.
- L9 (log cap evicts the sink entry): O46, plus the cap raise in O36/O37.
- L10 (Build Order step 7 wording): O29.
- L11 (M1 guide row 11): O33.
- L12 (round budget vs wall clock): O28 and O31. computer-player.md:129-131 defaults to 30 min; the cycle-7 and cycle-8 player reports ran under a 75-minute box.
- L13 (FireLabel.Text): O18, dropped from script-owned; the text is static "FIRE" (line 3190).
- L14 (stale doc text): O1-O6, O17, O19.
- L15 (overclaim, and the optional roll fix): O14, and the optional part adopted in O9 and O15. ShipController.luau:206-210 rolls the hull. The spar chunk stops with Sparring.Center within about ±5° of the bow, so the local X of the centre is often near 0. There, roll could flip the predicted side, both the cue and the AI's P. A flat offset makes the side deterministic while anchored. GuideRules.cannonSide and its check rows are unchanged.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE
