=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called: the task forbids any Studio call, reads included, while the Game Master applies W01-W18.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\fix3-movement.md
Architecture: r3w1\design.md, r3w1\contract.md (2.11), r3w1\prep-report.md and the plan published-i-am-testing-rippling-moon.md ("Wave 1"); also read: reports\critic.md, review-correctness-r2.md, review-publish-r2.md (FallService items), review-security-r0.md, build-movement.md, fix-movement-r2.md, integrate-r2.md #4, luau-notes.md
Mode: B targeted fixes
Task: F6 (security SEC-2): give each participant's sample and each landing's Damage call its own pcall, rate-limit the warn per participant with a named local constant, keep the 20 Hz cadence and all behaviour; fix the r2 comment nits in FallService; leave the ledge-edge sampling (r2 #3) alone.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1
- Written: ROOT\new\ServerScriptService\Server\Services\FallService.luau (the only file I own) and this report.
- Scratch, all under ROOT\fix3\movement: before\FallService.luau (the r2 bytes), FallService.diff, lint\ (copies plus controls) and stat.mjs (read only; it imports integrate\lib.mjs's stat).
- Not touched: Studio, the repo, ROOT\new-r2, ROOT\apply\calls, Config.luau and every other ROOT\new file. I did not touch the other ROOT\fix3 files (apply_moves.py, gamecopy, repo, world, reach_table.py), which belong to another owner.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.FallService (ModuleScript, NEW in Wave 1, 332 -> 374 lines; 12,086 -> 14,387 bytes). Each participant's sample and each landing's Damage call now has its own pcall. A failure warns at most once per participant every WARN_REPEAT_SECONDS (30), and the whole-tick pcall stays. The header and floorUnder comments are fixed. [rewrite: one Write, then 4 exact Edits during the lint pass]
  - The integrate-method stat (lines counted as the manifest counts them, one more than wc -l):
    - before: 12086 / 2353448653 / 333. This equals prep-report W03 and ROOT\new-r2 (cmp: same).
    - after: 14387 / 3595082669 / 375.
    - sha1 98ea18bf415e -> b62fadc9719a.

REMOTES:
- None. No remote, handler or remote argument changes.

INTERFACE CONTRACT: (mode B)
- N/A. The public API is unchanged: Init, Falling, Debug and _Break, with the same signatures as contract 2.11.
  - Landings still call `CombatService.Damage(p, damage, nil, true, "fall")` with five arguments, now inside the local `dealFall(p, damage)`, which pcall runs.
  - No Config key added or read anew. The only new tunable is the named local `WARN_REPEAT_SECONDS = 30`, because Config has no warn-interval row (grep: none) and Config cannot change this round.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- #F6 [LOW] (review-security-r0 #2, SEC-2), ServerScriptService.Server.Services.FallService:
  - tick (lines 245-284):
    - Each participant's `sample(match, p, now, params, landings)` runs as `pcall(sample, ...)`. `seen[p] = true` is still set before the call, so a failing body keeps its track.
    - Each landing runs as `pcall(dealFall, p, landing.Damage)`. The `match.State == PLAYING and match:IsAlive(p)` guard is unchanged.
    - A failure calls `warnFailed(p, "a sample" | "a landing", now, err)`.
  - The limiter (lines 96-111):
    - `claimWarning(key, now)` allows one warning per key per WARN_REPEAT_SECONDS and stamps the time when it allows one.
    - `warnFailed` warns `[FallService] a sample failed for <Participant.Name(p)>; its repeats are quiet for 30 s:` plus the error. Participant.Name is nil-safe and returns "?" for anything else.
    - The per-participant stamps live in `warnedAt: { [any]: number }`, which Participant.OnRemoving clears beside `tracks[p]`. That is contract 2.11's "OnRemoving clears the per-participant state", and it covers players leaving and bots released (BotService.Release -> FireRemoving).
    - The table is bounded by the participants present, plus one TICK_WARNING entry.
  - onHeartbeat (lines 286-305): the outer `pcall(tick, now)` stays (review-security-r0: "Keep the outer pcall"). It now catches only tick-wide faults: the ray filter, ListMatches, IsAlive, the sweep and warnFailed itself.
    - Its warning went from once per server life (`warned`) to once per WARN_REPEAT_SECONDS under the key TICK_WARNING.
    - Its text went from "a sample failed; later failures are not repeated" (now wrong: a sample fault no longer reaches it) to "a tick failed; its repeats are quiet for 30 s:".
    - The `warned` flag is gone.
  - Unchanged:
    - Cadence: SampleSeconds 0.05 (20 Hz) accumulates; a long frame costs one sample, never a burst. `now` is os.clock(), taken where the pcall argument used to take it.
    - Sampling, the floor rays, the track, the resets, land(), the gates, the damage formula, the landing order, the "after the walk" rule, Falling, Debug, _Break and Init.
    - On the success path, every statement that ran before runs in the same order with the same arguments. Only a fault now costs less: one body's step, not the rest of the tick.
  - VERIFIED:
    - diff (ROOT\fix3\movement\FallService.diff): 9 hunks. Every changed code line is in tick's two call sites, onHeartbeat's warn, the new constants, `warnedAt`, claimWarning, warnFailed, dealFall and one line in the OnRemoving listener. The rest are comments.
    - Old text gone: `local warned = false`, `not warned` and "later failures are not repeated".
    - New text present: `pcall(sample, match, p, now, params, landings)` (line 259), `pcall(dealFall, p, landing.Damage)` (278), `CombatService.Damage(p, damage, nil, true, FALL_SOURCE)` (147), `warnedAt[p] = nil` (369).
    - Line 1 is `--!strict`. The last lines are `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / blank / `return FallService`.
    - The Studio check in review-security-r0's "Not confirmed (a)" (watch for "[FallService] a sample failed") still matches, since the new text starts the same way.
- Comment nits (comments only, no behaviour). The correctness r2 report's one literal comment nit is Config.luau:753 ("the floor ray" singular). That file is frozen this round, so it stays open (ISSUES #1). What r2 raised that shows up in FallService's own text:
  1. Header "Floor" entry (lines 13-14), from r2 #3(a). It said "Grounded: that top is within Fall.GroundStuds of the feet", but the code tests `feet - floorY <= GroundStuds`, which a top above the feet also passes (the case r2 #3(a) describes). Now: "Grounded: the feet stand at most Fall.GroundStuds over that top (a top above the feet counts too)."
  2. floorUnder's comment (lines 156-157), from r2 #3. It now records the known limit and that it is kept: a side point can read a top the body only passes beside (a slow step off an edge, a fall within FootprintStuds of a lip), and that top always stands above the real floor, so it can only under-count. The sampling code is byte-identical, as the task requires.
  3. My own find, not r2's. The header said "nothing else requires it", but Studio's GameplayHarness requires FallService (lazy(Services, "FallService") at GameplayHarness.luau:215, and restoreAll at :1415) for _Break and Debug, never Init. Now: "Otherwise only Studio's GameplayHarness requires it (for _Break and Debug, never Init)".
  4. New header entry "Faults" (lines 26-29) documents F6.
  - VERIFIED by diff: hunks 1-2 and the floorUnder hunk change only comment lines.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - FallService: 374 lines by wc -l (375 by the manifest's count), 14,387 bytes and characters (under 200,000).
  - 0 CR, no BOM (first bytes 2d 2d 21), one final LF, all ASCII.
  - The lint copy is cmp-identical to ROOT\new. ROOT\new-r2's FallService is unchanged and still equals my "before" copy.
- [x] Remote cross-reference: no remote or argument changed (R1)
- [x] Purchase-finished handlers: none touched (R2). ProcessReceipt assignments in place: 0 added (none in this file)
- [x] Every handler: FallService has no remote handler (E5, R3 not applicable)
- [x] DataStore: none (E4). SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The only new number is the named local constant WARN_REPEAT_SECONDS, which the task allows. TICK_WARNING and QUIET_NOTE are named constants.
- [x] StyLua 2.5.2 (T-Interactive\pipeline\vendor\stylua.exe, games\voxelwars\stylua.toml): `--check` exits 0 on ROOT\new's FallService. A live control (`local x={}`) exited 1 in the same run.
- [x] Selene 0.29.0 (pipeline\vendor\selene.exe, games\voxelwars\selene.toml, std roblox), on the copy in fix3\movement\lint: 0 errors, 0 warnings, 0 parse errors. A live control reported 1 error and 1 warning (exit 1).
- [x] Switch rule: with Config.Gameplay.Enabled false, Main never requires FallService. Only Studio's GameplayHarness loads it there, and it never calls Init. Module scope still makes no instance and connects nothing; the new constants are a number and two strings. So every publishable state behaves like live v757.
- [ ] Instances proved with search_game_tree / inspect_instance
      Not applicable: offline round, and the task forbids Studio calls.
- [ ] get_console_output clean
      Not run: no Studio call allowed.
- [ ] Luau strict type check
      The toolchain has no luau-analyze or luau-lsp. dealFall takes exactly the two arguments pcall passes, so the generic pack matches without relying on optional trailing parameters. `local ok, err = pcall(...)` is the pattern the r2 file and the live Participant.FireRemoving already use.

ISSUES:
#1 [LOW]: Config.luau:753's singular "the floor ray" comment is still open (review-correctness-r2 #2, optional)
Location: ROOT\new\ReplicatedStorage\Shared\Config.luau:753 (`RayUpStuds = 1, -- the floor ray starts this far above the feet`)
Expected: "-- the floor rays start this far above the feet".   Actual: unchanged. Config is frozen this round because Studio already has it.
Impact: none at run time.
Fix: contract owner, with the next real Config write (r2 says never at 13b). It moves W01 and every digest.

#2 [LOW]: FallService now differs from the applied S18 bytes, so Studio needs one more write (note for the Game Master, not a defect)
Location: ServerScriptService.Server.Services.FallService (W03's create, now in Studio with the r2 bytes)
Expected / Actual:
- Studio holds 12086 / 2353448653 / 333 (ROOT\new-r2) after W03.
- The fix-round-3 Source is 14387 / 3595082669 / 375.
Impact: none until applied. With the switch off, FallService is never required outside Studio's harness, so either version behaves like v757 live.
Fix: Game Master or integrate. Add one Source replace of FallService after S18 (a reviewed call that refuses unless the current bytes and djb2 equal the r2 values), or regenerate W03 and every digest from S3 on, as prep-report LOW #4 says. Then rerun mirror-gate on the new state.

WAITING ON AIDEN:
- None

TOTAL: 1 script, 374 lines
READY FOR REVIEW
