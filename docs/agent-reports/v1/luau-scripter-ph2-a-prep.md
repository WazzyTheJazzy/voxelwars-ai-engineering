=== SCRIPTER REPORT ===
Cycle: VoxelWars PH-2 (live Release 2 v746 bug), phone Locker "PhoneSide" layout, step 3 OFFLINE PREP (nothing applied)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704, universe 10773531246). I only read, in Edit. No Source write, no instance change, no play session, no save, no publish. At the start and at the end: 155 scripts, digest 689000814, PlaceVersion 746, DevPlayLock nil, no VW_MobileCheckKit or VW_MobileCheck left behind.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-ph2-a-prep.md. I did not write it: this run's rules say to return reports as the final message, so the Game Master files this text. Repo `git status --porcelain` was empty before and after.
Architecture: reports/v1/experience-designer-ph2-locker-board.md, === EXPERIENCE SPEC === sections 1, 2, 3, 8, 9, 11 and 12, read in full. Background: architecture-wardrobe.md sections 6-7.
Mode: B targeted fixes (OFFLINE PREP; nothing applied)
Task: build Direction A "PhoneSide" (spec section 9 items 1-7) as complete files with orig/new/diffs, gate copies, a digest chain, a publish-safe APPLY PLAN and a ROLLBACK.

**Read this first: three places where I did not follow the spec's numbers exactly.** Each changes one Theme row, and the reviewer should accept or reject each one (ISSUES #1-#3).
1. **Close moves 6 px higher.** Its PhoneSide row is `Position (1,-16,0,4)`; the spec says `(1,-16,0,10)`. At y 10..54 Close sits 4 px above the chip row (content y 58..102). It is also above or beside the Cape chip, which ends at W-52 while Close starts at W-62. The spec's own check R7 ("at least 8 from every other shown button") then fails for every group. At y 4..48 the gap is 10.
2. **The card grid frame is 4 px larger on each side.** Its rows are `Position (0,4,0,100), Size (1,-8,0,126)`; the spec says `(0,8,0,104), (1,-16,0,118)`. The saved CardGrid has a 4 px UIPadding on every side. I proved in Studio that a Scale cell is measured inside that padding: the saved grid is 364 wide and its cell reads 174. With the spec's rows the cell would be 185, not 189, so "Bulwark Brigandine" (117 px) would wrap and R5 would fail. With my rows the cards land exactly where spec section 1 draws them: 189 x 56 at column x 8..392, y 104..222.
3. **The offer's BackButton keeps its saved place (8, 8).** Section 1 says (8, 6), but section 3 has no BackButton row, and I followed section 3.

FILES (bytes / djb2 / lines; lines are split on "\n", as the manifest counts them)
| Script | before (= mirror ea31de50 = Studio) | after |
|---|---|---|
| ReplicatedStorage.Shared.WardrobeRules (ModuleScript) | 35453 / 1251450485 / 970 | 38662 / 2682350948 / 1058 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeLayout (ModuleScript) | 7461 / 1329744869 / 261 | 7823 / 4111455686 / 268 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript) | 78387 / 898509489 / 2308 | 78733 / 4187219170 / 2311 |
| StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript) | 64418 / 2778892181 / 2153 | 65662 / 1243909118 / 2169 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript) | 123409 / 3625568162 / 3605 | 126709 / 3293238928 / 3677 |
| ServerStorage.VoxelTest.WardrobeHarness (ModuleScript) | 51125 / 1592443975 / 1519 | 52192 / 680314484 / 1536 |
| ReplicatedStorage.Shared.Theme (ModuleScript) | 90857 / 437820519 / 2337 | 97233 / 2598238742 / 2507 |
| repo chunk ui/99-mobile-check.luau (not a Studio script) | 74623 / 1553477329 / 1570 | 98776 / 897545444 / 1976 |
- **How I confirmed orig = mirror = Studio.**
  - In Studio, a read-only chunk gave 155 scripts and digest 689000814, and each of the 7 targets at exactly the "before" bytes and djb2 above.
  - The mirror at HEAD ea31de50 has 155 manifest rows, every row equal to its file, and the same digest 689000814 by two independent calculators.
  - `cmp` shows each orig\ file byte-equal to its mirror file, and orig\99-mobile-check.luau equal to the repo ui/99.
- **Format of the new files.** `--!strict` on line 1 and the module's `return` last, a final LF, LF only (CR 0), no BOM.
- **Size.** The largest Source is WardrobeProbe at 124,331 characters; Theme is 97,232. All are under 200,000.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (prepared in new\, not written to Studio):
- **ReplicatedStorage.Shared.WardrobeRules** (ModuleScript, 970 -> 1058 lines) [rewrite, one full-Source write]
  - FreeRect accepts mode "PhoneSide": it uses Free.PhoneSide, takes no ListShare, and returns Phone true, Detail false and Side true. The new optional Rect field Side is set only on the PhoneSide rect, so every other rect is the same table it was.
  - New pure `ShotRow(row, free)`: when free.Side, it returns a copy of the row with row.PhoneSide merged in (the PhoneSide key removed); otherwise it returns the row itself.
  - ValidateRows: PhoneMode must be nil, "Sheet" or "PhoneSide"; when PhoneMode is set, Free.PhoneSide must be four margins; every Shots.*.PhoneSide key must be one of Yaw, Pitch, Fov, Margin, Fill or PhoneBox, with its PhoneBox a Boxes key and its Fov in range.
  - A Theme without PhoneMode gets the same problem list as today.
- **StarterPlayer.StarterPlayerScripts.Controllers.WardrobeLayout** (ModuleScript, 261 -> 268 lines) [rewrite]
  - Enter also keeps PhoneSide-row properties.
  - Apply accepts "PhoneSide" and applies the keys { "PhoneSide" } on the kept originals, as Side does.
  - It sets the Layout attribute to "PhoneSide"; the Sheet attribute is nil, by the existing expression.
  - The `local Shared = ReplicatedStorage:WaitForChild("Shared")` line that ui/99 rewrites is unchanged.
- **StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage** (ModuleScript, 2308 -> 2311 lines) [rewrite]
  - solve() and stepCamera's Focus now pass every Shots row through `WardrobeRules.ShotRow(row, free)` before BoxFor and SolveShot.
  - These are the only places a Shots row reaches either function. The Follow branch runs only on the expanded sheet.
- **StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe** (ModuleScript, 2153 -> 2169 lines) [rewrite]
  - WatchPhone uses `phoneLayout()`, which reads `(ROOM.Layout :: any).PhoneMode`: "PhoneSide", else "Sheet".
  - renderTray: in PhoneSide the tray is the pill, with Copy.WearAll and the wearable count; Sheet Expanded keeps TrayPill.
  - renderTray, one addition: in PhoneSide the tray frame shows only while something is tried on, as spec section 1 says. Without this an empty pill box would show.
  - renderStageControls: the match switch is allowed in PhoneSide.
  - Debug().sheet is nil in PhoneSide.
  - setSheet and the stage tap were already guarded to the Sheet; I left them as they are.
- **StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe** (ModuleScript, 3605 -> 3677 lines) [rewrite]
  - C133Phone branches on PhoneMode. "PhoneSide" runs the new c133PhoneSide; "Sheet" or no row runs today's reading, byte for byte.
  - c133PhoneSide checks:
    - Layout == PhoneMode and the Sheet attribute is nil;
    - WardrobeList's AbsoluteSize.Y equals the content height times its PhoneSide row's Size.Y (Scale and Offset; content - 8), within 0.5;
    - the Handle is hidden;
    - `_Act("Handle")` and `_Act("Stage")` leave the Sheet attribute nil and the camera unchanged (FuzzyEq 0.001, read after the ease has finished);
    - touch is off and the touch buttons are hidden.
  - The TouchOn control is kept. In PhoneSide the Handle never reapplies the layout, so the control reapplies it with a phone flip (`_SetPhone(false)`, then `true`). It reports `control.touchOn` as the harness reads it.
- **ServerStorage.VoxelTest.WardrobeHarness** (ModuleScript, 1519 -> 1536 lines) [rewrite]
  - Phone844 and Phone772 take Mode = PhoneMode.
  - A Phone772Sheet fixture is added only when PhoneMode is not "Sheet", so the rollback's Expanded and Follow cases still run. The Shots control's strip uses that Sheet fixture.
  - With PhoneSide the SHEETS loop runs once (`fixture.Mode ~= "Sheet"`), and every row goes through ShotRow.
  - With PhoneMode nil or "Sheet", the fixtures and cases are exactly today's.
- **ReplicatedStorage.Shared.Theme** (ModuleScript, 2337 -> 2507 lines) [rewrite; the one write that switches PhoneSide on]
  - New: `Layout.PhoneMode = "PhoneSide"`, `Layout.Free.PhoneSide = { Left 8, Top 8, Right 416, Bottom 60 }`, and `Shots.Wide.PhoneSide = { Yaw = 20 }`.
  - Every section 3 row as a PhoneSide table on its Elements entry, with deviations #1 and #2 above.
  - New entries:
    - WardrobeList.HeaderFill and WardrobeList.HeaderLine: Side Visible true, Collapsed Visible false (issue #1 on the sheet), PhoneSide Visible false;
    - StageControls.MatchLookToggle.State and .Label: PhoneSide only.
  - Reviewer diff check (diffs\Theme.diff):
    - the only removed lines are 5 comment lines and the one-line ItemNote entry, which is re-expanded with an identical Collapsed table plus its PhoneSide table;
    - no existing `Side =` table changed; the only added `Side = {` lines are the two new entries' `{ Visible = true }`, which equal the saved Visible true I read in Studio;
    - in Shots, only the Wide row's added PhoneSide field and one comment change.
- **ui/99-mobile-check.luau** (repo chunk, 1570 -> 1976 lines)
  - The sheet runs are kept as the rollback's budgets.
  - R6 is judged on the sheet's Collapsed and Expanded frames too.
  - With PhoneMode "PhoneSide" it lays out 772x332 and 844x332 and judges R1-R10 per section 11, with controls for R1-R7. R8-R10 keep today's controls: the 200 px sheet, the retired OfferLine and the chip control.
  - The OfferLine runs take PhoneMode at the phone sizes.
  - New verdict fields on ServerStorage.VoxelTest.WardrobeUi99: `mode`, `phone[width]` (mode, bottomShare, stageHeightShare, cloneFull, cloneBack, cardCell, wrappingNames, headerPieces, plus close, main, offer and chips), `control.side` and `control.sheetHeaderFailed`. controlFailed needs every control.
  - With PhoneMode "Sheet" the verdict is today's plus R6, and the side fields are reported only.

**What ui/99 creates in Studio when it runs, and removes:**
- ServerStorage.VW_MobileCheckKit: a Folder of 8 ModuleScript copies (UI, UIKit, WardrobeLayout, and Shared: Config, MetaConfig, Theme, WardrobeRules, ClassKits). The place holds 163 scripts while it runs, and the folder is destroyed at the end.
- One StarterGui.VW_MobileCheck ScreenGui at a time, destroyed at the end of each block.
- ItemShop sample tabs and cells, destroyed after their check.
- It persists the WardrobeUi99 attribute (replaced on each run) and `_G.VWUI` in the Edit VM only.
- A run that errors part-way can leave the kit or a host, which the next run destroys first. ItemShop samples left that way must be removed by hand. All of this is written in the chunk's header.

REMOTES:
- None (no remote added, changed or handled).

INTERFACE CONTRACT:
- N/A (mode B). LockerPanel's Layout attribute gains the value "PhoneSide", with the Sheet attribute nil. K2 names are unchanged: LockerPanel.WardrobeOffer and its children and attributes, WardrobeList.Sections.OutfitChip and HeadChip, StageControls.CloseButton. ItemCard_ is unchanged. No new instance, ScreenGui, data or save field.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (relative to T-Interactive/games/voxelwars, as its foreman.json names it). Not touched; SCHEMA_VERSION stays 4; schema-guard reads v4 b9bec3aff5c16421 in every gate copy.

FIXES APPLIED:
- PH-2 [HIGH]: prepared, not applied. Verified offline by StyLua, Selene, the mirror-gate on all 7 intermediate states and the Studio math below.

VERIFIED OFFLINE
- **Framing, in Studio.** I ran the new WardrobeRules framing functions and the new Theme rows as one pure-math chunk (no require, no instance), on viewport 844x390 (studio-math-new-output.txt).
  - PhoneSide free rect: {8,8,348,264} at 772 and {8,8,420,264} at 844, 79.5% of the height (R2). The sheet's is 59.0% (the control).
  - Clone height: Full 156.5 and Back 157.5 at both widths (R3 needs 150 or more). The sheet's is 124.4 / 125.3.
  - Every shot fits. Frame rows are 22.2 (772) and 24.4 (844). The Wide row fits at FOV 54 with Yaw 20; without it, it gives fits=false at FOV 60 with 1 corner out (R4's control).
  - Desk/Side and both sheet states run through the unchanged path, because ShotRow returns the row itself there.
- **Hand counts for R1 (2 px raster).** Bottom share is about 45.6% on the Look group and 42.1% on the others. The sheet is about 92% Collapsed and 59% Expanded.
- **Hand counts for R7, R8 and R10.** Close's nearest button is 10 px away (the Cape chip); the pill is 50 px away. MainButton's centre is at (W-114, 297). The offer's footprint equals the column's, and its Chips (y 58..252) clear PriceRow (y 262).
- **Lint.**
  - StyLua 2.5.2 --check is clean on all 7 orig and new files.
  - Selene gives 0/0/0 on orig and on new; the control file gives 1 error and 1 warning, so the lint is live.
  - ui/99 is not gated. Selene parses it with the same 1 error and 25 warnings as orig, so I added nothing.

DIGEST CHAIN (155 scripts throughout; the end state is 155 again after ui/99 destroys its kit)
| Step | Write | Place digest |
|---|---|---|
| start | Studio = mirror ea31de50 | 689000814 |
| 1 | WardrobeRules | 1671051455 |
| 2 | WardrobeLayout | 472973365 |
| 3 | WardrobeStage | 1830535404 |
| 4 | Wardrobe | 2688094079 |
| 5 | WardrobeProbe | 2142015690 |
| 6 | WardrobeHarness | 1009477172 |
| 7 | Theme | 4229165546 (end) |
- The end digest agrees with the independent r2-price1 digest.mjs (4229165546) and with each gate copy's manifest.

GATE RESULT (`node T-Interactive/pipeline/foreman.mjs mirror-gate <scratch>\ph2-a\gate-copy\S<n>`; S<n> = the first n writes)
- **S1 to S7: each exit 0, MIRROR GATE PASSED, 155 scripts, 0 findings.**
  - remote-audit 0 (handlers 28, callers 55), exploit-lint 0, content-lint 0, selene 0, stylua 0, blocking 0.
  - schema-guard v4 b9bec3aff5c16421, previous v4 (stage 746).
- **The one-row Sheet rollback state** (rollback-sheet\) also passes.
- **The gate is live.** A control copy with one unformatted line gives `[LOW ] F1 ...WardrobeLayout.luau`.

APPLY PLAN (for the applier; not done here)
- **Order and why each intermediate state is safe.** After every prefix of this order the place behaves exactly as today. Only write 7 switches anything on. So Aiden can press Publish between any two writes, and an aborted apply needs no repair.
  1. **WardrobeRules.** Old consumers call FreeRect with "Side" or "Sheet" only, and get the same values and no Side field. Nobody calls ShotRow yet. ValidateRows on the old Theme returns today's list.
  2. **WardrobeLayout.** The old Theme has no PhoneSide tables, so the kept set and the Apply keys are today's. Nobody passes "PhoneSide" yet.
  3. **WardrobeStage.** It needs write 1, because it calls ShotRow. With no Side flag, ShotRow returns the row itself.
  4. **Wardrobe.** PhoneMode is nil, so phoneLayout() returns "Sheet". The pill, layoutAllows and Debug truth tables are unchanged for Side and Sheet.
  5. **WardrobeProbe (Studio only).** PhoneMode nil runs today's C133Phone.
  6. **WardrobeHarness (Studio only; ServerStorage never replicates).** It needs write 1. With PhoneMode nil its fixtures, cases and control are today's.
  7. **Theme, last: the one write that turns PhoneSide on.**
  - Unsafe orders to avoid: WardrobeStage or WardrobeHarness before WardrobeRules, which would call a nil ShotRow; and Theme before writes 1-4.
- **Before any write.** Studio in Edit, no play session, DevPlayLock nil; claim it as "ph2-a <os.time()>". Check 155 / 689000814 and each target at its "before" bytes and djb2.
- **Each write is ONE `.Source` assignment, byte-exact from new\.**
  - Stage the parts in the Edit VM's `shared` table with the guarded part writer (r2-price-apply / k3b-hfix-apply), never in the place, ASCII-transcoded. Every file except WardrobeLayout has non-ASCII box-drawing characters.
  - Read back bytes, djb2 and lines from FILES, `--!strict` first and the module's return last. Then check the place digest from the chain.
  - Check by `.Source`: an Edit-mode require caches modules.
- **After write 7.** Clear DevPlayLock and read it back nil.
- **Run ui/99** (new\99-mobile-check.luau, execute_luau, Edit).
  - Expect "room: PASS" and every control flagged, with R1 at about 46/42%, R2 79.5%, R3 156/157, R5 cell 189 with 2 names (PC 2), R6 0 (control 2), R7 gap 10 px.
  - Afterwards: 155 / 4229165546, no kit, no host.
  - The Game Master copies the file to T-Interactive/games/voxelwars/ui/99-mobile-check.luau in the commit.
- **Game Master.** Mirror and mirror-gate: expect PASS, 0 findings, schema-guard v4. `git diff ea31de50` should equal diffs\PH2-PhoneSide.diff.
- **Reviewer, then a new play session.**
  - C133: Shots (PhoneSide frames plus Phone772Sheet) and Phone (PhoneSide reading plus ui99.pass); expect WardrobeMarks 13/13.
  - Then a landscape look at 844x390, since only a live screen proves R1 and R7.

ROLLBACK
- **One row (the spec's rollback).** In Theme, change the unique string `PhoneMode = "PhoneSide",` to `PhoneMode = "Sheet",`.
  - Result: Theme 97229 / 4294376528 / 2507, digest 2098796271, gate PASS (rollback-sheet\Theme.luau).
  - Behaviour: today's sheet, with the header strips still hidden (the issue #1 fix stays); the desktop is unchanged. C133Phone runs today's assertions, the harness runs today's fixtures, and ui/99 gives the sheet verdict plus R6.
- **Full restore.** Write the orig\ files back in reverse order, Theme first. Every intermediate state is again today's or the finished change.
  - Digests: 4229165546 -> 1009477172 -> 2142015690 -> 2688094079 -> 1830535404 -> 472973365 -> 1671051455 -> 689000814.
  - Also restore ui/99 from git.
- **Repo.** I committed nothing; the Game Master's commit reverts with `git revert <hash>`.

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Not applied (offline prep). Offline, all 7 new files have `--!strict` on line 1, the return last, LF only and a final LF. The read-back targets are in FILES.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 (handlers 28, callers 55) in S1-S7
- [x] Purchase-finished handlers are UI-only (R2): none touched. ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler added or changed
- [x] Every DataStore write has a literal pcall( (E4): no DataStore call in these files; exploit-lint 0. SCHEMA_VERSION = 4
- [x] No magic numbers outside Balance: layout values are Theme rows; probe, harness and ui/99 numbers are named test expectations. No loadstring (E3); no permission flag (E2)
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created. Saved properties were read with read-only execute_luau (studio-readonly-reads.txt).
- [ ] get_console_output clean
  No write and no play session. Offline instead: StyLua, Selene with a live control, mirror-gate on 7 states with a live F1 control, and the Studio math.
- [x] Desktop/Side behaviour is unchanged, by construction:
  - FreeRect("Side") computes the same values; ShotRow returns the row itself; Apply keys are { Side }.
  - The new Side rows equal the saved values.
  - The newly kept properties (UIGridLayout.CellPadding, MatchLookToggle.State and Label Position/Size/TextSize, HeaderFill and HeaderLine Visible) are only written back to their own saved values. No other code writes them (grep).

ISSUES:
#1 [MEDIUM]: The spec's Close position fails its own R7
Location: Theme.Wardrobe.Layout.Elements StageControls.CloseButton PhoneSide
Expected: (W-62..W-16, 10..54) and 8 px or more from every button.   Actual: the chip row sits at content y 58; Look ends at W-52 and Name/Effects at W-65, so the gap is 4 px (Look) and about 5 px (Name/Effects).
Impact: a slightly high tap on the Cape chip closes the room; R7 fails.
Fix: experience-designer / Game Master: accept the built y 4 (gap 10), or keep y 10 and drop or relax R7's chip-row neighbour.
#2 [LOW]: Section 3's CardGrid rows ignore the grid's 4 px UIPadding
Location: Theme ... WardrobeList.CardGrid PhoneSide
Expected: 189 x 56 cards at column (8..392, 104..222).   Actual with the spec's rows: 185 px cells, the second row clipped 4 px, "Bulwark Brigandine" wrapping (R5 fails).
Impact: one more wrapping name.
Fix: built as Position (0,4,0,100), Size (1,-8,0,126), which gives exactly the spec's card geometry. Reviewer to accept.
#3 [LOW]: Offer BackButton (8,6) in section 1, no row in section 3
Location: WardrobeOffer.BackButton
Expected / Actual: built with section 3, so the saved (8,8) is kept; the difference is 2 px.
Impact: none.
Fix: none unless the designer wants the row.
#4 [LOW]: ui/99 and the C133 reruns are predicted, not run
Location: the APPLY PLAN verification steps
Expected: room PASS. Actual: the R1 and R7 values above are hand counts from saved sizes.
Impact: if a real layout differs, the first ui/99 run says so.
Fix: the applier runs ui/99 after write 7, before the play session.

WAITING ON AIDEN:
- None. There is no gate here: no schema, pricing, questionnaire or live change, and nothing suggests live is exploitable. Aiden's design pick ("A, side column") is already in. Deviations #1-#3 are for the designer and reviewer.

TOTAL: 7 scripts, 13526 lines after (plus the ui/99 chunk, 1976 lines); prepared offline, nothing applied, nothing committed
READY FOR REVIEW

Everything is in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\ph2-a\ — the main files:
- orig\ (7 files and ui/99, plus mirror-manifest.json)
- new\ (the files to write)
- diffs\PH2-PhoneSide.diff (one diff per file in the same folder)
- gate-copy\S1..S7 and gate-copy-S1-output.txt .. gate-copy-S7-output.txt
- rollback-sheet\Theme.luau
- digest-chain.json, digest-chain-rollback.json, digest-chain-rollback-sheet.json
- studio-readonly-reads.txt, studio-math-new-output.txt
- run-all-output.txt (re-run with tools\run_all.sh)
