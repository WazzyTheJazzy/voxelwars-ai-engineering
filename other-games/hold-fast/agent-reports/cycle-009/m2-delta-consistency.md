## Adversarial check of arch_c9d.md (the cycle-9 delta applied)

**Method.** I diffed arch_c9.md against arch_c9d.md with difflib: 106 changed regions, saved at `scratchpad/m2delta/diff.txt`. I re-parsed all 102 delta patches: each FIND occurred exactly once in c9, and every REPLACE is present in c9d. Each changed region was then cross-checked against Overview, Service Architecture, Scripts Detail, Data Flow, Config, Tags, UI Brief, Script Modifications, Build Order, both walkthroughs and Risk Areas.

**Result.** Nothing is CRITICAL or HIGH. The delta's numbers agree across sections. The remaining defects are walkthrough steps that can't be judged in practice, a few spec contradictions, and gaps in the change map.

### MEDIUM

**M1. Fight step 1 still reads before the spar chunk (lines 5847-5853).** Line 5848 says to run the spar chunk before any extra read. But the bullets that follow list the Fight snippet, the Guide snippet (World:SparringBuoy) and the Bearing snippet *before* "Run the steering chunk". That is 3 round trips, about 30-75 s, while the ship sails north at 12 studs/s and HarborBounds MinZ is about 22 s away. Once the chunk has run, the expected cue is also wrong: the ship is inside the zone, so the cue is Button:AnchorButton. Fix: replace lines 5849-5853 with:
> "- Run the steering chunk with `MODE = "spar"` at once. Call it again on "timeout", up to 180 s in all. Expect "spar reached".
> - Then the Fight snippet: `FightStep` ≥ 2. The Guide snippet: GuideCue Button:AnchorButton (Fight table row 2). The Bearing snippet is optional here."

**M2. Short-lived events are still judged by later reads (steps 4-6).**
- Line 5886 expects "a Toast still visible at the next Client read". Line 5881 already concedes that a 10-25 s round trip cannot see a 3 s toast, so this check always fails or can't be judged.
- Line 5882 wants `ball:` "within 0.3 s of the click", but the click is never logged.
- Line 5890 ends step 5 "until the AI reads `sinking=true`", an 8 s window.
- Line 5898 takes the settle capture only after three reads, when the ship is already gone.

Fix: add two lines to the recorder, before `log("armed")`:
```lua
local hud = lp.PlayerGui:WaitForChild("ShipHud")
hud:WaitForChild("Toast"):GetPropertyChangedSignal("Text"):Connect(function() log("toast:" .. hud.Toast.Text) end)
hud:WaitForChild("CannonPanel"):WaitForChild("FireButton").Activated:Connect(function() log("click") end)
```
Then:
- line 5886 becomes "the log shows `toast:Hit! 2 more to go` and no other `toast:` entry within 3 s after it";
- line 5882 becomes "`ball:Ship_<UserId>` within 0.3 s of `click`";
- line 5890 becomes "until the log shows `Ai_1.Sinking:true`";
- step 6: take the screen_capture first, straight after the shot that leaves 1 pip, then run the reads. If the ship is already gone, note "capture missed", not a failure.

**M3. The AI ship's settle contradicts "setRideOffset is never called for them".** Line 2071 says setRideOffset is never called for AI ships. The settle thread (line 2106), the Overview (line 595) and Signature Moment 4 (line 3323, "settles 7 studs over 8 s") need it for the AI ship. Fix, line 2071: "…Their WaterLevel stays 0, and the water loop never calls setRideOffset for them. The sink settle still does."

**M4. Build Order step 1f.1 can destroy the only good template (line 4404).** "Destroy the patched Sloop wherever it is … or `ServerStorage.ShipTemplates.Sloop`" has no guard. If chunk c fails on an assert that runs before the backup (for example "stale Workspace.TemplateBuild"), the M1 template gets destroyed and no backup exists. Fix: "1. Only if `ServerStorage.M2TemplateBackup.Sloop` exists: destroy `Workspace.TemplateBuild` (and any Sloop in it), destroy `ShipTemplates.Sloop` only if it has `CannonPort1` (patched), and destroy `ServerStorage.ProjectileParts`. With no backup, destroy only `Workspace.TemplateBuild`; the template is untouched."

**M5. The Cannon_Command order breaks the team's RateLimiter-first rule (Data Flow line 2252).** The row now runs `typeof` first and the rate limit second, "the only rate limit". That contradicts `.claude/agents/luau-scripter.md:205` and `:308` ("first call of every handler") and the as-built `RateLimiter.luau:2`. The reviewer will bounce it. Fix: 1) `local key = if commandIndex == Content.CannonCommandIndex.Fire then "Cannon_Fire" elseif commandIndex == Content.CannonCommandIndex.LeaveCannon then "Cannon_Leave" else "Cannon_Aim"`, then `RateLimiter.allow(player, key)`. Any payload works, and invalid ones fall into Cannon_Aim. 2) Then typeof, integer and range, as now.

**M6. The Script Modifications change map (lines 3369-3393) misses delta changes.** Line 3344 says "this list is the change map" and Build Order step 3 follows it. Add:
- TutorialService: "calls `HullService.onFightComplete` in pcall in the FightComplete tick; new require TutorialService → HullService".
- BoardingService: "Sinking guards in onClimbPrompt, onBoardPrompt and boardTo".
- ShipController: "`Workspace.Ships.AttachedShips` on attach and detach".
- HudController: "`getActionPrompt` dep, InSparringOnly filter, `_cannon.inSparring` and its GateArrow rule, no-overwrite toast, refreshMarker hides on Sinking".
- GuideRules: "`cannonSide`, the `actionOnTarget` field, rule 6".
- GuideView: "lazy CannonMath, `actionOnTarget`, cannonTarget via cannonSide".
- Also fix the GuideView EDGE CASE at line 3393, which contradicts lines 1417 and 1556. Replace "cannonTarget holds" with "cannonTarget is the predicted side (nearer `Sparring.Center`); aimHint is nil".

### LOW

1. **Per-player reload vs Loaded (lines 2022-2028).** At a second cannon, Loaded goes true after 1 s, but Fire is refused until `_readyAt[player]`. The guide then shows FIRE while FIRE does nothing. Fix: "the load timer fires at `math.max(now + Cannon.LoadSeconds, _readyAt[player] or 0)`".
2. **getActionPrompt types.** The delta adds `getActionPrompt` to the deps table, but the strict types `GuideDeps` (`HudController.client.luau:154-160`) and `Deps` (`GuideView.luau:37-43`) lack it. Add "`getActionPrompt: (() -> ProximityPrompt?)?` to both types; GuideView treats a missing dep as actionOnTarget false" at line 1233.
3. **`_cannon` declaration order.** showToast (`HudController.client.luau:304`) and refilterAll (`:573`) now write or read `_cannon`. Add to line 1262: "declare `_cannon` and `CANNON` above showToast".
4. **HullRoot-Y abort carried into M2 (lines 5635-5638).** The water offset reaches −2.97 at water 0.99 against the [−3, 3] rule. Fix: "the HullRoot-Y rule uses [−3 − WaterLevel × Hull.SinkDepthAtFull, 3]".
5. **A late AI ball after the win.** A ball in flight when the AI starts Sinking can land after onFightComplete, and step 6 expects health at max. Add to applyHit rule 4 (line 2053): "…or firingShip is Sinking → false".
6. **Bail leg from patch slots 1/4 (lines 5843 and 5916).** A straight walk from (sx×7.5, 8, −16.5) to (0, 8, 3.5) crosses the fore cannon box at z −9 (x ≈ 4.7). Fix: "from a patch stand point, reverse that slot's legs to (sx×3.5, 8, 6), then go to (0, 8, 3.5)".
7. **Trail regression gap (lines 4817 and 4934).** The regression skips the Trail snippets, but M1 step 8's route changed (aft-cannon vias, line 5534). Keep the step-8 Trail snippet read.
8. **Recorder arming.** Line 5695 says "after M2 step 3", but line 5871 arms it inside step 3 before seating. Make line 5695 read "during step 3, before you man the cannon".
9. **Log cap.** The 40-entry log can evict `Ai_1.Sinking:true` before step 8 (line 5904). Say "or use the step-6 Log read's timestamp".
10. **Build Order step 7 wording (lines 4808-4811).** The bullets read as if they apply to the Fight walkthrough. Reword: "Run the M1 walkthrough (steps 1-10, then the Proof snippet; skip the rest of step 11), then the Fight walkthrough, in the same session."
11. **M1 guide table row 11 (line 5518)** still assumes the anchor was dropped at step 11. Add "(cycle-9 regression: M2 step 1 replaces this read)".
12. **Round budget vs wall clock.** 110 rounds at about 19 s per round is about 35 min. The computer-player's default box is 30 min (`computer-player.md:129-131`); cycles 7 and 8 were given 75. State "wall clock 75 min" at lines 4805 and 4932.
13. **FireLabel.Text** is listed as script-owned (line 3299) but no text states are given. Specify them, or drop it from the list.
14. **Stale doc text:**
    - line 618: add `InSparringOnly`;
    - line 604: add despawnAi;
    - line 607: add AttachedShips;
    - line 626: add "Verifier round 2: 45 findings, cycle-9 delta";
    - line 732: add "and AiShips";
    - line 886: "…colliding with `Default`, `Ships` and `AiShips`";
    - line 2394: SideHysteresis readers + cannonSide;
    - line 3341: "…GateArrow points at the centre until you enter the zone".
15. **Overclaim.** "never fights the AI" (lines 2143 and 2985) is too strong: with a 126-stud turn radius, a carrot 10 studs inside the bound can still overshoot it. Say "rarely". Optionally, compute s and centerLocalX from a flat (Y-zeroed) offset dotted with RightVector, so rocking can never flip the side (lines 1417 and 2148).

### Verified consistent
- Rate-limit keys and cooldowns (0.1 / 0.3 / 0.3; 0.5 / 1.2 / 0.8) agree across Data Flow, Config, Build Order, Script Modifications and the reviewer focus. No stale Cannon_Command key and no "equal the holds" text remain.
- The water-cap rule agrees across Overview, HullService (code), Config, walkthrough steps 5, 6 and 9, and onFightComplete. Hole, water and sink timings check out:
  - 0.02/s → 50 s to fill; 10 s from the 0.8 cap;
  - 16 s ShipSinking;
  - 28 s AI respawn.
- AiShips pairs are identical in Main, spawnAi, chunk a and Test 8. adoptPart uses the ship's group.
- Counts:
  - parts 159, 175 and 163 from scratch; 170 RootWelds, 4 motors, 15 unions, 174 joints;
  - Interactable 12 / 15 raw, in the Tags table, M1 step 7, Build Order step 1 and Test 6;
  - checks 127 + 7 = 134;
  - Sloop.mjs notes 175/170 vs 163/162.
- The inlined check-specs block is byte-identical to `scratchpad/m2verify/sloopblock.mjs`.
- UI:
  - FireButton x 0.86-0.98, y 0.27-0.41, 0.03 clear of PitchColumn (0.83) and LeaveCannonButton (0.44);
  - pointer y 0.193-0.263 below HullGauge (0.185); the KeyCap clears PitchColumn;
  - touch targets are at least 0.12 of screen height.
- Stand-point distances recomputed (7.27 / 8.15, 6.23 / 8.15, 9.11 / 13.2, bail 6.96 / 8.17, wrong-side prompt 4.7). The other side's prompt is 11.97 away, so it never shows.
- cannonSide check rows hold with SideHysteresisStuds 2. AiShipService's s matches the cannonSide prediction, tie to starboard.
- GuideView stays at 189 locals (+11 = 200). REQUIRED_GUIDE_KEYS is 50 and Guide.Trail 50.
- M1 is untouched: TutorialSteps, the tilt guard (`snapshot.fight`, line 1876, TiltSteps {1,2}), the as-built GateArrow M1 clause (`HudController.client.luau:380`), and the one-cue rule.

### Delta claims spot-checked against gamemaster/src-mirror
- `ShipRegistry.luau`:
  - `release` at 115-140 is idempotent: an ownerless, berthless ship returns at 116-119;
  - it pcalls listeners at 120-125 and disconnects the Destroying hook at 135-139;
  - the hook is at 305-307;
  - `despawn` at 336-343 is release then Destroy. The despawnAi claims hold.
- `RateLimiter.luau:29` (`perPlayer[key] = now`) stamps every allowed call, so a shared key would indeed eat Fire presses.
- `BoardingService.luau:355` has the Sinking guard in Ship_ReturnRequest. `onBoardPrompt` (277), `onClimbPrompt` (309) and `boardTo` (179) have none yet.
- `HelmService.luau:133-163`: `tryHelmExit` returns "wait"/"done", and the ship-gone branch calls handBackNow (147-149). The SeatStation Sinking-branch wording matches.
- No require cycle from TutorialService → HullService: the mirror's server requires show HullService's dependencies never reach TutorialService.

Scratch output: `C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/m2delta/diff.txt` (and `block_doc.js`). Nothing in the repo was edited.
