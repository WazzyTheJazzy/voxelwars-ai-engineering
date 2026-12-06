=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 R-A, a fix round on B1 (the sit) after drills 265. Live is v867 (Drop 5.1). The R-A build is in Studio, reviewed (264 PASS) and mirrored at 8f66904.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/266-luau-scripter-drop52-sit-steer.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md section 4.2. Also read: 262 (B1's design), 264 #2 (the comment hunk), 265 #1 and the GM's note.
Mode: B targeted fixes. Fixes 265 #1 and folds in 264 #2. PropLife takes five unique-context hunks; Balance gets one new row.
Task: B1's walk lets the seat go when the player steers more than 60 degrees off its aim (Humanoid.MoveDirection, ActionBubble's tapped-slot rule), with no PlayerModule lookup. Then re-drill D43.3, D43.4 and one D43.1 seat.

RESULT: D43.3 now passes. The key lets the seat go on the same frame, with no hop. W held toward the seat keeps the walk, which goes on and seats. D43.4 and D43.1 (Stack01) still pass. The console has nothing from PropLife or any Client module. Studio ended in Edit with no Dev* attribute anywhere. Of 71 scripts, only PropLife and Balance changed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Client.PropLife (ModuleScript, 768 -> 763 lines; split count 769 -> 764) — the walk's move check is now a heading rule; the PlayerModule lookup is retired; stepWalk's comment is rewritten (264 #2) [surgical: 5 hunks]
  - Base: 29,125 B, djb2 2940414349. Asserted in Studio; equal to mirror 8f66904.
  - Final: 29,808 B, djb2 1690774339. Predicted offline, asserted before the write and read back. Written 2026-10-26T19:23:20Z.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 1,231 -> 1,236 lines; split count 1,232 -> 1,237) — adds Prop.SitKeepDot = 0.5 [surgical: 1 hunk]
  - Base: 61,475 B, djb2 3935371881. Asserted in Studio.
  - Final: 61,827 B, djb2 1554202622. Written 2026-10-26T19:22:41Z, before PropLife (see "Balance row" below).

THE HUNKS
- PropLife (every byte outside these five is unchanged):
  1. Header, B1's Walk bullet (lines 49-51), comment only. "A move input (the PlayerModule's move vector), a jump, another walk or Prop.SitWalkSeconds cancels it" now reads "A heading more than 60 degrees off the way to the aim (Humanoid.MoveDirection, Prop.SitKeepDot; report 266), a jump, another walk or Prop.SitWalkSeconds cancels it: the player is free. Heading toward it does not."
  2. `type Seat` gains `steered: boolean?` (line 94): the player steered toward the seat on the walk's last frame. It is optional, so sit()'s constructor stays byte-identical.
  3. `local _controls: any = nil` is removed.
  4. controls() and moveInput() (33 lines) become `headsOff(heading, toward)` (11 lines, 341-351). Both vectors are flattened. It returns true when `heading.X*toward.X + heading.Z*toward.Z < Prop.SitKeepDot * |heading| * |toward|`, so the cosine is below 0.5 (more than 60 degrees off). It returns false with no heading or no distance left; there is no `.Unit`, so no NaN.
  5. stepWalk (comment 463-475, body from 476):
     - The comment is rewritten. It folds in 264 #2 and says what each check catches under both PlayerModule layouts.
     - The let-go test `moveInput() or humanoid.WalkToPoint ~= seat.aim` becomes `humanoid.WalkToPoint ~= seat.aim or headsOff(humanoid.MoveDirection, seat.aim - root.Position)`. Either one still calls letGo.
     - New: on the frame a heading toward the seat stops (`seat.steered` was true, no heading now), `humanoid:MoveTo(seat.aim)` asks for the walk again. The player's move ended the humanoid's MoveTo (proved under VERIFICATION), so without this a toward-steer released beyond SitHopFromStuds would leave the player standing still while the seat stays held until SitWalkSeconds. `seat.steered` is updated every walk frame.
     - Unchanged byte for byte: the jump and timeout branch, the arrival, the stall rule, sit(), startHop, the hop, the pin, standUp, letGo, the ride, Pat and Splash.
- Balance: after `SitWalkOnStuds = 0.8,`, a 4-line comment and `SitKeepDot = 0.5,` (lines 1215-1219).

THE THREE CALLS THE TASK ASKED ME TO MAKE
- **Balance row, not a local: Prop.SitKeepDot = 0.5.**
  - Every tunable belongs in Balance, and nothing about the single-writer rule makes a row impractical this round. No other wave writes Balance before W2.
  - W2's hunks (264 #1) and R-B's release write still find their strings exactly once in the new Balance. Their results are recomputed under Notes.
  - Order is enforced. The row went in first, in its own chunk. The PropLife chunk refuses unless Balance's Source has the row, and the undo removes the row only after PropLife no longer reads it. So no build ever exists where PropLife reads a missing row; an Alt+P between the two chunks would catch only an unread row.
  - Cost: w1c-sit-undo.luau and w1a-switch-undo.luau assert the old bytes, so they now refuse until w1d-steer-undo.luau has run. That is a refusal, not a corruption. The undo order is w1d, then w1c, then w1a.
- **controls() is removed. It now fires never.**
  - Under the Input-Action layout (this build), PlayerScripts has no PlayerModule, so it never resolved. That is 265's bug.
  - Under the classic layout it would cancel on any move vector, including one toward the seat. That double-counts exactly what rule 1 must keep: a key pressed toward the seat, or a classic click-to-move steering along the walk (its pather writes the controller's moveVector, ClickToMoveController.lua 1098).
  - Every input it could see also reaches Humanoid.MoveDirection through the same per-frame Player:Move. Once the MoveDirection rule exists, it adds nothing.
- **The rule against ActionBubble's.** The threshold is the same (0.5, more than 60 degrees). The heading is compared by angle alone. ActionBubble dots the raw MoveDirection, so for a full push (magnitude 1.00, measured for W) the two agree; for a stick pushed part way toward the seat, the angle test keeps the walk (issue #1).

WHAT EACH CHECK CATCHES, UNDER BOTH LAYOUTS (from the install's own sources, version-7aaa6838d36c4448)
- Both layouts pass the keys, a stick and their own click- or tap-to-move to Player:Move every frame, at RenderPriority.Input. That runs before FairClient's PropLife step at Camera+1 (FairClient:524).
  - Classic: PlayerModule.module/ControlModule.lua binds at 123-125 and calls moveFunction at 508.
  - Input-Action: PlayerModule/init.lua 99-106 binds ControlModule:Update, which moves at ControlModule/init.lua 699-730.
  - The server-authority and PCS relays end in humanoid:Move too (InputReplication.lua 135 and 264).
  - Neither layout's click-to-move calls Humanoid:MoveTo. The classic pather sets moveVector (ClickToMoveController.lua 1098); the Input-Action one sets playerData.moveVector (1080-1085).
- headsOff (MoveDirection) catches keys, sticks, click-to-move and tap-to-move when they head more than 60 degrees off the aim. A script's MoveTo leaves MoveDirection at 0 (265 measured 0.00; this session saw 0 on every frame of an unsteered walk). Even if an engine filled it during MoveTo, it would point at the WalkToPoint, which is the aim (dot 1), so the walk itself can never trip the rule.
- WalkToPoint off the aim catches another script's MoveTo: Season.walkWithin (Season:304) and ActionBubble's slot tap (ActionBubble:1049). Click- and tap-to-move never change WalkToPoint under either layout. No script listens to MoveToFinished.
- The jump branch reads Humanoid.Jump, which each ControlModule writes every frame at Input priority (classic 512; Input-Action 700-730).
- SitWalkSeconds (4) gives up a walk that never arrives.

REMOTES:
- None (PropLife fires nothing: 0 FireServer, InvokeServer or DataStore in the final file; D43.7 holds by construction)

INTERFACE CONTRACT:
- N/A (mode B). The one new key is Balance.Prop.SitKeepDot = 0.5, read by PropLife only. Hooks are unchanged: SitPhase and PropSeated on Workspace.ClientFx.Games.

INSTANCES CREATED:
- None kept. Transient instances, each gone by the end:
  - ServerStorage DevPlayLock, DevDataMode and DevSeedJson, set by E2 and removed by E4.
  - In the play session's Client only: the BindableFunctions LocalPlayer.D266Rec and D266Stack and their RenderStep bindings. They went away when play stopped.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no data change; saves stay v4; PlayerSchema untouched)

FIXES APPLIED:
- 265 #1 [MEDIUM] StarterPlayer.StarterPlayerScripts.Client.PropLife stepWalk — the walk lets the seat go when MoveDirection heads more than 60 degrees off the aim (headsOff, Prop.SitKeepDot); the PlayerModule lookup is retired; the walk resumes after a toward-steer — VERIFIED: D43.3 PASS (SitPhase "" in the key's frame, no hop, the player free). Read-back: 29,808 B djb2 1690774339.
- 264 #2 [LOW] the same script, stepWalk's comment — rewritten for both layouts — VERIFIED: script_read 463-476; StyLua and Selene clean.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Each chunk read back its own write: PropLife 29,808 / 1690774339 and Balance 61,827 / 1554202622.
  - script_read of PropLife: line 1 `--!strict`; headsOff at 341-351; stepWalk at 476-500; the last line, 763, is `return PropLife`.
  - Balance lines 1210-1236: the row at 1219; the last line, 1236, is `return deepFreeze(Balance)`.
  - script_grep "SitKeepDot": PropLife 50, 342 and 350; Balance 1217 and 1219.
  - The disk files under scripts-d52/src hash the same as Studio.
- [x] Remote cross-reference (R1): no remote touched. The scratch mirror-gate's remote-audit: 0 findings (14 handlers, 15 callers).
- [x] Purchase-finished handlers UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): N/A, PropLife has no handler
- [x] Every DataStore write has a literal pcall( (E4): N/A, none here; SCHEMA_VERSION = 4 (unchanged)
- [x] No magic numbers outside Balance: the keep dot is Prop.SitKeepDot. No loadstring (E3), no permission flag (E2), no wait(, spawn( or TODO.
- [x] Instances proved: E2's and E4's scans; get_studio_state shows Edit with the Edit DataModel only.
- [x] get_console_output clean: the designed "PlayerData: mode Memory" notice and 5 engine CorePackages UIBlox "FoundationProvider not found" warnings (as 265). Nothing from PropLife, FairClient ("step failed") or any Client module.
- [x] Lint:
  - StyLua 2.5.2 --check clean on both files. Selene 0.29.0 (roblox std): 0 errors, 0 warnings, 0 parse errors. All four w1d chunks also parse clean.
  - Scratch mirror-gate: mirror 8f66904 with the two final files swapped in, run as `foreman.mjs mirror-gate <scratch>`. It PASSED with 0 findings in all six gates: 71 scripts; schema v4 hash caffd607e8eae291 unchanged.
  - New lines stay within 100 columns. The only wider lines are older comment lines that StyLua leaves alone.
- [x] Chunks: every chunk asserts the place, Edit, not running, DevPlayLock nil, a closed editor, and the base by bytes and djb2. Each hunk's context must occur once and the result must equal its prediction before the write; the write is read back with a rollback. Messages are built only on a failure.
  - The undo was not run in Studio. Run offline with the same reverse hunks, it gives back 29,125 / 2940414349 and 61,475 / 3935371881 exactly, and the undone PropLife no longer mentions SitKeepDot.
- [x] Lock and play times (UTC, 2026-10-26):
  - Edit, not running and no DevPlayLock before every write: at the base check before the writes, and inside the Balance (19:22:41) and PropLife (19:23:20) chunks.
  - E2 at 19:28:05: no Dev* on 10,532 instances. It set DevPlayLock "scripter-266 2026-10-26T19:28:05Z", DevDataMode "Memory" and DevSeedJson `{"tutorialStep":6,"coins":1000,"daily":{"lastDay":20752,"tile":1}}` (265's seed; day 20752 is today).
  - Play from about 19:28:10 to about 19:32:35, about 4.5 minutes.
  - E4 at 19:32:51, the next call after the stop: "DevPlayLock removed (scripter-266 2026-10-26T19:28:05Z); DevDataMode removed; DevSeedJson removed". No Dev* left on 10,532 instances.
  - At the end: 71 scripts, djb2 sum 155135877243. That equals 158766686512 (mirror 8f66904) minus the two old hashes plus the two new ones, so nothing else changed. running false; get_studio_state Edit. No foreign lock or play session was met, so there was no wait.
- [x] Drills, one play session in Memory mode.
  - Every E, A, W and Space was a real key through user_keyboard_input. Transport was Client character pivots onto the ground (HipHeight 2.64) with the camera aimed along the walk (look · way to the mark = 1.000), so W heads at the seat and A at 90 degrees.
  - Studio was drawing: 15-16 RenderStepped frames in 0.6 s. The bubble's Mode read "Prop" at each start. PlayerScripts held FairClient, RbxCharacterSounds and Client, and the PlayerModule is StarterPlayer.PlayerModule.
  - The recorder sampled after every RenderStep binding (RenderPriority.Last). Times are seconds from the E press.

| Drill | Start | Input | Result | Verdict |
|---|---|---|---|---|
| D43.3 (265's FAIL) | 9.00 behind PicnicNorth/SitSpot1, aim (0.75, 1.00, −12.00) | A held +0.429 to +0.744 (heading dot to the aim 0.000) | SitPhase "" at +0.430, in the key's own frame. No Hop, Sit false, PropSeated "". MoveDirection was nonzero on 8 frames while A was held. The root went from (−6.5, −12.0) to (−6.4, −17.0) and stayed there until +5.97 s: free, never walked back, never hopped. At the A press the root was 2.2 studs flat from the mark, the spot where 265's stall rule grabbed the player. | PASS |
| W toward the seat | the same start | W held +0.434 to +0.785 (dot 1.000) | SitPhase stayed "Walk". After the release the root kept walking with MoveDirection 0 (x −2.0 at +0.7, −0.3 at +0.8): the re-issued walk. Hop +0.864 on arrival, Seated +1.215. Sit true on 123 of 123 seated frames, root to pose 0.000, facing dot 1.000, PropSeated "PicnicNorth". | PASS |
| D43.4 | the same start | Space at +0.434 | SitPhase "" at +0.436 (one frame). The walk stopped where it was (WalkToPoint became the root at +0.435; MoveToFinished true at +0.437). Sit false, PropSeated "". The player jumped and landed at (−4.8, −12.0), free. | PASS |
| D43.1 | Hub Stack01, 9.00 flat from its right side, (−9, −26) | E only | Walk at the press, Hop +0.679, Seated +1.107 (limit SitWalkSeconds + 0.6 = 4.6). Sit true on 158 of 158 seated frames, root to pose max 0.000, facing dot 1.000, PropSeated "Stack01". | PASS |

  - Not counted as D43.1: a first Stack01 try from 9 in front, (0, −17). There the nearest offer is PicnicNorth/SitSpot2 (5.9 studs 3D, against Stack01's 9.0). E seated that seat with the designed instant hop (5.31 flat, within SitHopFromStuds) at 0.000 from its pose. This is ActionBubble's nearest-offer rule, not a fault (Notes).
  - The move ends the engine's MoveTo. In the D43.3 trace PropLife had let go, and the root never resumed toward the aim after A came up, with no MoveToFinished event. In the W trace the root walked on after W came up with MoveDirection 0, which only the re-issued MoveTo explains. stepWalk's comment rests on both traces.

ISSUES:
#1 [LOW]: ActionBubble's tapped-slot rule tests the raw MoveDirection against the threshold, not the angle
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble:423-428 (`moving:Dot(toward.Unit) < WALK_KEEP_DOT`)
Expected: a tap-walk ends only when the avatar heads more than 60 degrees off (its own comment, line 218).   Actual: if the engine reports a stick pushed part way as a MoveDirection shorter than 1 (not verified here; a key reads 1.00), a push of less than half heading straight at the slot reads below 0.5 and ends the tap-walk focus.
Impact: at most, a gamepad player nudging toward a tapped slot loses the tap-walk focus early; the slot still focuses once in range. PropLife's rule (this round) compares the angle alone, so it does not share this.
Fix: luau-scripter (a later wave that touches ActionBubble) — compare `moving:Dot(toward) < WALK_KEEP_DOT * moving.Magnitude * toward.Magnitude`, or accept.

WAITING ON AIDEN:
- None (R-A's live_publish ask from report 260 stands as recorded)

## Notes (no action needed unless the GM rules otherwise)
- **Downstream numbers moved with Balance.** The same script reproduces 264's own figures on 61,475 B (61,358 / 2141185681 and 61,474 / 3953571646). On the new 61,827 B:
  - W2's two SitReachStuds hunks (264 #1) give 61,710 B, djb2 1597703206. Both find strings still occur once.
  - R-B's release write (`local DROP52_ENABLED = false` to `true`) gives 61,826 B, djb2 3845902547.
  - Both together give 61,709 B, djb2 2150626779.
- **The undo order is now** w1d-steer-undo.luau, then w1c-sit-undo.luau, then w1a-switch-undo.luau. The w1d undo restores PropLife first, then takes the row out.
- **D43.1 starts.** Stack01's front start at 9 studs, (0, −17), sits inside PicnicNorth/SitSpot2's offer. Start Stack01 from its right side, as this session did, or from any side away from the picnic.
- **The classic layout was not run in play.** Running it would mean putting a forked PlayerModule into the place, which is out of scope. The claim that both layouts behave alike rests on the install's sources cited above and on this build's measurements. Whether live clients load the Input-Action layout is still unverified (265).
- **A far release was not drilled separately.** A toward-steer released beyond SitHopFromStuds goes through the same re-issue path the W drill exercised (arrival by walking, not by the stall rule).
- **Touch (262 #6) stays open.** Tap-to-move and the touch stick steer through the same move vector, so the rule applies, but there is no touch emulation through the MCP.
- **FairPlay.controls()** has the same dead lookup. It is unchanged here, as the GM routed it to R-B's W3.
- **Untracked file.** `tools/review/content-drop52a.json` is untracked in the worktree. It is not mine and I left it alone.
- **Not done.** No save, no publish, no commit. I did not touch gamemaster/, the HOLD FAST place or .secrets.

FILES WRITTEN:
- T-Interactive/games/giant-pumpkin/scripts-d52/src/StarterPlayer/StarterPlayerScripts/Client/PropLife.luau (29,808 B, djb2 1690774339, equal to Studio)
- T-Interactive/games/giant-pumpkin/scripts-d52/src/ReplicatedStorage/Shared/Config/Balance.luau (61,827 B, djb2 1554202622, equal to Studio)
- T-Interactive/games/giant-pumpkin/scripts-d52/w1d-steer-balance-apply.luau (run first; ran 19:22:41Z), w1d-steer-apply.luau (PropLife; ran 19:23:20Z), w1d-steer-undo.luau (both scripts, PropLife first) and w1d-steer-status.luau (read-only; last read "PropLife W1D 29808 B djb2 1690774339, reads SitKeepDot true / Balance W1D 61827 B djb2 1554202622, row SitKeepDot true")

TOTAL: 2 scripts modified, 1,999 lines (PropLife 763, Balance 1,236); diff +39 / −39 lines
READY FOR REVIEW

GAME MASTER (2026-10-26): ACCEPTED, pending review 267.
- Verified in Studio at about 19:40 UTC:
  - PropLife 29,808 B djb2 1690774339;
  - Balance 61,827 B djb2 1554202622, with one `SitKeepDot = 0.5` row;
  - 71 scripts, djb2 sum 155135877243;
  - no Dev* attribute; not running.
- The undo order w1d, w1c, w1a is recorded.
- #1 (ActionBubble's raw-magnitude dot) goes to a later wave that touches ActionBubble.
