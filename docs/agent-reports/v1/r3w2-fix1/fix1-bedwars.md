=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 1 (offline, the Game Master's Workflow B2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used, not even to read, by instruction: the Game Master is test-playing Wave 1 there.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\fix1-bedwars.md
Architecture: r3w2\design.md, r3w2\contract.md, r3w2\prep-report.md, the plan published-i-am-testing-rippling-moon.md (Wave 2 and Wave 3)
Mode: B targeted fixes
Task: review-security-r0 #1 / critic #10: give BedWars tierAt its own Config.IsStudio guard on match.Data.TierAt (the review's replacement block); nothing else in BedWars changes

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ROOT\new\ServerScriptService\Server\Modes\BedWars.luau (ModuleScript, 854 -> 855 lines; 27,966 -> 28,088 bytes) — tierAt reads match.Data.TierAt only when Config.IsStudio, so a live server always uses Config.Loop.Tiers.Steps[index].At. This is review-security-r0 #1's replacement block, pasted as-is. [surgical]

REMOTES:
- None (no remote added, removed or changed)

INTERFACE CONTRACT: - N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [LOW] (review-security-r0 #1 = critic #10) ServerScriptService.Server.Modes.BedWars:139-146 (ROOT\new) — `local override = match.Data.TierAt` became the review's two lines: the comment `-- Studio only, as MatchService.Start's opts.Data: a live server always reads the rows.` and `local override = if Config.IsStudio then match.Data.TierAt else nil`. The rest of the function is unchanged. VERIFIED by read-back:
  - Lines 139-146 now equal the review's block character for character. The new text appears once and the old line `local override = match.Data.TierAt` appears 0 times.
  - Putting the old line back in memory reproduces the pre-fix sha256 574d4829fa0b1af8...c8ef0 exactly, so nothing else in the file moved.
  - New sha256 931f1917751e977f27e7ce3fd2935cc3c9aab9f1218cc721dbf745c8e6bea790.
  - Switch rule: tierAt's only callers are tickTiers, which Mode.Tick runs only under tiersOn() (line 556), and nextEvent, which Mode.Scoreboard calls only under tiersOn() (line 786). With Config.Loop off, the function never runs and BedWars behaves exactly like BASE.
  - Studio is unchanged: Config.IsStudio (Config.luau:238, RunService:IsStudio()) is true there, so C171 Tiers' opts.Data.TierAt override still works. MatchService.Start already merges opts.Data only under Config.IsStudio (mirror MatchService.luau:742).
- ShopService.luau: no fix names it, so it was not touched. ROOT\new sha256 62b4b32ffb128783... is unchanged.

VERIFICATION:
- [x] Every file I touched was read back after writing:
  - BedWars.luau is 855 lines and 28,088 bytes, which matches one added comment line and one longer line (+122 bytes).
  - `--!strict` is on line 1 and the final line is `return Mode`.
  - The file has 0 CR bytes, no BOM and one final LF. It is 27,190 characters, well under 200,000.
- [x] Remote cross-reference (R1): no remote or handler changed.
- [x] Purchase-finished handlers (R2): none in these files. ProcessReceipt assignments in the files I touched: 0. The one in the place is ReceiptService, untouched.
- [x] Every handler has RateLimiter, typeof, range, existence and state checks (E5, R3): no handler changed. ShopService's purchase path is untouched.
- [x] DataStore writes (E4): none in these files. SCHEMA_VERSION = N/A (no saved data touched).
- [x] No magic numbers outside Balance/Config: the guard reads Config.IsStudio and the Tiers rows. No loadstring (E3). No permission flag set to false (E2).
- [x] StyLua and Selene, with games/voxelwars/stylua.toml and selene.toml and the binaries in pipeline/vendor:
  - `stylua --check` exits 0 on both files in my row (BedWars.luau and ShopService.luau). An unformatted control exits 1, so the check is live.
  - Selene reports 0 errors, 0 warnings and 0 parse errors on both files. A control with an unused local and an undefined global reports 1 error and 1 warning, so the linter is live.
  - The lint copies were in a scratch folder, now removed.
- [x] ROOT\orig holds BASE. Neither file is in r3w1\new, so BASE is the mirror:
  - orig BedWars.luau: sha256 0c3f98c643df2b4c..., equal to games/voxelwars/src-mirror.
  - orig ShopService.luau: sha256 4b0f06dd6ef1c64b..., equal to the mirror.
  - `diff` against the mirror is empty for both.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable: this is an offline round, no instance was created and Studio was not called, by instruction.
- [ ] get_console_output clean
  Not run: Studio was not called, by instruction. Static checks only. The runtime proof is C171 Tiers at apply time.

ISSUES:
#1 [LOW]: BedWars' digest and diff are stale until the integrate step runs again
Location: ROOT\diffs\W09-BedWars.diff, ROOT\diffs\W23.diff, ROOT\digest-chain.json and the chain states from W09 on (apply\calls\W09-BedWars.luau, U04-BedWars.luau, gate states)
Expected: every artefact carries BedWars new sha256 931f1917751e977f...   Actual: they were generated from the pre-fix sha256 574d4829fa0b1af8...
Impact: none for players. Run as they stand, the apply calls' digest check would refuse BedWars or write the pre-fix text.
Fix: Game Master (the integrator) — re-run the integrate step (chain, gate, gen, replay, lint, proof, report). Then the security lens re-reviews BedWars, as review-security-r0 #1 asks. These artefacts are outside my owner row, so I did not regenerate them.

WAITING ON AIDEN:
- None new from this fix. Carried unchanged from review-security-r0 and the critic: questionnaire — TNT adds player-damaging explosives to Bed Wars; confirm the current violence answer still holds before Config.Explosives.Enabled goes live.

TOTAL: 1 script modified, 855 lines (BedWars.luau); ShopService.luau untouched (271 lines)
READY FOR REVIEW
