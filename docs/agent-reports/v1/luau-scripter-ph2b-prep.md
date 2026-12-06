=== SCRIPTER REPORT ===
Cycle: VoxelWars PH-2b (follow-up on live v752), Locker tab labels + column fill + Crates odds, step 3 OFFLINE PREP (nothing applied)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704, universe 10773531246). Read only, in Edit. Start and end: 155 scripts, digest 4229165546, DevPlayLock nil on every spot, no VW_MobileCheckKit, no VW_MobileCheck host, no play session, nothing saved or published.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-ph2b-prep.md (filed by the Game Master from the hand-back; the transcript file was empty). Repo `git status --porcelain` empty before and after.
Architecture: reports/v1/experience-designer-ph2b-look.md (read in full), the PhoneSide spec reports/v1/experience-designer-ph2-locker-board.md (sections 1, 3, 11, 12 and the Game Master amendments). Models: luau-scripter-ph2-a-prep.md, luau-reviewer-ph2-a.md.
Mode: B targeted fixes (OFFLINE PREP; nothing applied)
Task: build the look report's HANDOFF: the chosen tab shows its name, the column fills taller phones, the Crates odds fit on phones; ui/99 R11-R13 and C1, the C133 tab mark, a publish-safe apply plan.

Deviations from the look report's code (ISSUES #3, for the reviewer):
- Choose picks its row keys the way Apply does (Side → { Side }, PhoneSide → { PhoneSide }, sheet → Collapsed, or Collapsed then Expanded). The report's code looked rows up by the Layout attribute ("Sheet" on the sheet), so a future Chosen.Collapsed row would never apply. Same behaviour today.
- The C133 control adds a phone flip; without one nothing re-applies the rows and the earlier chosen tab stays 104.
- C1 judges text width with no slack (at 772 the saved Rarity box is 66.0 for 67 px of "Uncommon"; a 1 px slack would let the control pass).

FILES (bytes / djb2 / lines)
| Script | before (= mirror at HEAD 17e4b0b3 = Studio) | after |
|---|---|---|
| ReplicatedStorage.Shared.WardrobeRules (ModuleScript) | 38662 / 2682350948 / 1058 | 42351 / 3805484722 / 1160 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeLayout (ModuleScript) | 7823 / 4111455686 / 268 | 10083 / 2474373339 / 326 |
| StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript) | 65662 / 1243909118 / 2169 | 66311 / 2759721951 / 2178 |
| StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript) | 109933 / 278437880 / 3213 | 110412 / 1612248068 / 3223 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript) | 126709 / 3293238928 / 3677 | 132633 / 3875666317 / 3826 |
| ReplicatedStorage.Shared.Theme (ModuleScript) | 97233 / 2598238742 / 2507 | 99604 / 3871282963 / 2557 |
| repo chunk ui/99-mobile-check.luau | 98942 / 1294701986 / 1977 | 134303 / 1145148432 / 2671 |
| rollback-crates\Theme.luau (optional partial rollback) | - | 99096 / 4277710944 / 2548 |
- orig = mirror = Studio: a read-only Studio chunk gave 155 / 4229165546 and each target at its before values; cmp of every orig\ file against the mirror at HEAD (and orig ui/99 against the repo); tools/digest.mjs over the 155 manifest rows (0 differ) and the independent r2-price1 digest.mjs agree.
- New files: `--!strict` line 1, return last, final LF, LF only, no BOM; the change adds no non-ASCII. Largest Source WardrobeProbe 130,255 characters; all under 200,000.

SCRIPTS MODIFIED (prepared in new\, not written to Studio):
- WardrobeRules (1058 -> 1160): new chosenProblems (from ValidateRows) and hasElementRow. With Layout.Chosen: Strip a non-empty string; other keys among Side, Collapsed, Expanded, PhoneSide; no FreeAt or Copy in Chosen rows; each Chosen property also has an Elements row of the same mode on the same path on every Meta.Wardrobe group tab; and no Elements row under the Strip, in a mode Chosen uses, may place by FreeAt (Choose re-applies them without a free rect). A Theme without Chosen gives today's list.
- WardrobeLayout (268 -> 326): WardrobeLayout.Choose(panel, chosen) on the real resolve, applyRows(inst, rows, free: WardrobeRules.Rect), kept and ATTR. Returns at once with no Chosen table, before Enter, or when the applied keys have no Chosen rows (Side, the sheet); otherwise resets every Elements row under the Strip to the layout's own rows, then applies the Chosen rows on the chosen tab. Enter, Apply, Leave, Kept and the Shared line ui/99 rewrites are byte-identical.
- Wardrobe (2169 -> 2178): renderGroups calls `WardrobeLayout.Choose(panel, group .. ROOM_META.GroupTabSuffix)` after the tab loop and before UIKit.SelectTab, unless breaks.ChosenOff; header gains a PH-2b paragraph and _Break("ChosenOff"). Underline timing confirmed in UIKit: SelectTab → queueLine waits one Heartbeat:Once before placeLine, which reads the tab's AbsoluteSize/Position, so it reads the final 104 px. applyLayout calls render() after every Apply, so the choice survives a re-Apply.
- MetaUI (3213 -> 3223): setKitPhone, after the Shop rows, reads `(Theme.Phone :: any).CratesPanel`; with the panel and rows it calls ApplyPhoneRows on phones, and RestorePhoneRows otherwise only when UIKit.PhoneApplied(crates). No rows, no panel, or a desktop that never was a phone: nothing written (not even the PhoneLayout attribute).
- WardrobeProbe (3677 -> 3826): c133PhoneSide gains the tab mark, judged only once Theme has Layout.Chosen (before that C133Phone is v752's in effect). After the first SETTLE: chosen tab at the Chosen width with Label shown, the others at their own width with Labels hidden; after the Handle/Stage camera reads, act("Group", "Name") from Look and TRY_WAIT, read again; with Polish on, TabRail_Groups.Underline's horizontal centre within 2 px of the tab's (inRail reported, not judged). Control: breakRule("ChosenOff", true), a phone flip, act("Group", other): no tab may be named and the reading must fail; then the break off and act("Chip", startChip) restores and must pass. Result ok = pass and controlTouch and tabControlFailed, with control.chosenOff; the harness still reads only control.touchOn.
- Theme (2507 -> 2557; the one write that switches PH-2b on): PhoneSide Groups 204x44 (Position (8,6)); new LookTab/NameTab/EffectsTab entries PhoneSide Size (0,44,1,0) and their .Label entries Visible false; TryOnTray (222,6) 112x44; CardGrid Size (1,-8,1,-198); ActionBar AnchorPoint (0,1), Position (0,8,1,-6); new Layout.Chosen = { Strip = "WardrobeList.Groups", PhoneSide = { [""] = { Size = (0,104,1,0) }, Label = { Visible = true } } }; new Theme.Phone.CratesPanel (Rarity Size (0.39,1); Chance Position (0.42,0), Size (0.56,1)). diffs\Theme.diff: every removed line is in a PhoneSide table (5 values) or one comment line; no added Side, Collapsed or Expanded row; Shots untouched.
- ui/99-mobile-check.luau (1977 -> 2671): room() judges PhoneAiden 810x353 (893x412 at (41,58)), Phone844Tall and Phone932Tall 844x372 / 932x372 (844x430 / 932x430 at (0,58)) on R11-R13 with R2-R4 reported; Phone667 667x317 reported only; R1-R10 stay judged at the two 332 sizes (their frame now takes Choose on the default group). Each group laid out as the room renders it (Apply, then Choose) with worst-case words (widest cosmetic Name; widest Line/Main/Secondary from Rules.ActionCase over every row, owned or not, TryingOn, OnYou, PaidRandomAllowed, OfferHook, and the Shop's featured offer; every ChipLabels value; the widest "In a match as <class>"; "Wear all (12)"). R11 words fit (control: Phone772 with the tab and Label rows undone and the strip at 144 must report the three tab Labels). R12 column fill (control: v752's grid and bar rows at Phone844Tall). R13 tabs (control: Phone772 without Choose reports "no named tab"). Verdict gains labelFaults, tabsChosen, underButtons, gridRows (plus gridHeight, trayGaps, span, pill, fillFaults); control.side gains words, columnFill, tabs; controlFailed needs them. Theme-before-code guard. New crates() (C1): stages CratesPanel at Phone772, Phone844, PhoneAiden (judged) and Phone667 (reported) with Theme.Phone.CratesPanel through the kit's UIKit.ApplyPhoneRows and MetaUI's Chance texts; every Row_* Rarity and Chance holds its text at 14 px with no width slack, Rarity ends at most 1 px past Chance's start; a desk frame applies then RestorePhoneRows must put every box back; control: Phone772 without the rows must report Row_Uncommon.Rarity. Kit copy list as in the repo. Selene: exactly orig's findings (1 error, 25 warnings).
- What ui/99 creates in Studio and removes: ServerStorage.VW_MobileCheckKit (10 ModuleScript copies: UI, UIKit, WardrobeLayout; Shared: Config, MetaConfig, Theme, WardrobeRules, ClassKits, LootRules, Progression; 165 scripts while it runs; destroyed at the end); one StarterGui.VW_MobileCheck ScreenGui at a time (destroyed per block); ItemShop sample tabs and cells (destroyed after their check); the WardrobeUi99 attribute (replaced) and _G.VWUI in the Edit VM. A run that errors part-way can leave the kit or a host (the next run destroys them first) or ItemShop samples (remove by hand). After a clean run: 155 scripts, end digest 2423447168.

REMOTES: None. INTERFACE CONTRACT: N/A (no new attribute; Layout and Sheet values unchanged; _Break("ChosenOff") Studio only; K2 names, ItemCard_, prices, odds values and offers unchanged). INSTANCES CREATED: None. ASSETS USED: None. SCHEMA: StatsService untouched, SCHEMA_VERSION 4, schema-guard v4 b9bec3aff5c16421 in every gate copy.

VERIFIED OFFLINE (Edit reads only: studio-readonly-reads.txt, studio-math-new-output.txt)
- ValidateRows' Chosen checks on the new rows: 0 problems; v752's Theme also 0 new problems; each control (NameTab row removed, FreeAt in a Chosen row, a Chosen.Sheet key, Strip not a path, a FreeAt row under the strip) gives exactly 1 problem.
- Enter keeps every Chosen property (3 tab Sizes, 3 Label Visibles, all in PhoneSide Elements rows).
- Choose on a table model: PhoneSide chosen 104 and others 44 (Look 8..112 / Name 58..162 / Effects 108..212; strip 8..212); chosen Label 58 px against needs 28 / 34 / 43 at 14 ("Effects" 55 at 18). Side: nothing changes.
- R12/R13 by math: 332 sizes: column 400x324, grid inner 118, 2.00 rows, bar top 226, 6 under (grid (4,100) 392x126, bar (8,226) 384x92 = v752); PhoneAiden 400x345, 139, 2.34 rows, bar 247, 6 under; 372 sizes 400x364, 158, 2.65 rows, bar 266, 6 under; Phone667 400x309, 103, 1.76 rows, bar 211, 6 under. Tray 222..334, 10 px from the strip and 12 from Close (346..392); Wear all button 234..334. R12 control: v752's rows at 844x372 leave 46 px.
- R11 by math: 0 faults predicted (ItemName "Ember Lantern Crown" 159 at 17 in 384x18; ItemLine "Wood 2.00% · Gem 7.00% per open" 203 at 14 in 384x18; Main "Champion Bundle ›" 112 in 180x33; Secondary "Back to mine" 76 in 166x33; "Wear all (12)" 76 in 92x29; "In a match as Brawler" 127 in 140; Kill Message chip 73 in 96.6; Front 32 in 40.5). Control: three Labels in a -2 (or 0) box against 28 / 34 / 43.
- C1 by math (Rarity / Chance): 667 69.3 (2.3 left) / 99.5 (2.5 left); 772 80.5 / 115.5; 810 84.5 / 121.4; 844 88.2 / 126.6; Rarity ends exactly where Chance starts. Without the rows: 667 56.8 (Uncommon and Legendary fail), 772 66.0 (Uncommon fails).
- Lint: StyLua --check clean on all orig, new and the rollback Theme; Selene 0/0/0 orig and new; control 1 error + 1 warning.

DIGEST CHAIN (155 scripts throughout)
| Step | Write | Place digest |
|---|---|---|
| start | Studio = mirror 17e4b0b3 = live v752 | 4229165546 |
| 1 | WardrobeRules | 3118985916 |
| 2 | WardrobeLayout | 311805032 |
| 3 | Wardrobe | 1025348906 |
| 4 | MetaUI | 3823380033 |
| 5 | WardrobeProbe | 3899371165 |
| 6 | Theme | 2423447168 (end) |

GATE RESULT: S1 to S6 and CratesRollback: each exit 0, MIRROR GATE PASSED, 155 scripts, 0 findings (remote-audit 0 with 28 handlers / 55 callers, exploit-lint 0, content-lint 0, selene 0, stylua 0; schema-guard v4 b9bec3aff5c16421). Control copy with one unformatted line: `[LOW ] F1 ...WardrobeLayout.luau`.

APPLY PLAN
- Order (every prefix behaves exactly as v752; only write 6 switches anything on): 1 WardrobeRules (no Chosen in the v752 Theme, so today's list); 2 WardrobeLayout (Enter/Apply/Leave byte-identical; Choose has no caller); 3 Wardrobe (Choose returns at its first line while LAYOUT.Chosen is nil); 4 MetaUI (Theme.Phone.CratesPanel nil: applies, restores and sets nothing); 5 WardrobeProbe (Studio only; tab mark skipped without Chosen); 6 Theme, last.
- Unsafe orders: Wardrobe before WardrobeLayout (a nil Choose: every render errors, the room does not open); Theme before WardrobeLayout or Wardrobe (44 px picture tabs with no name shown).
- Before any write: Edit, no play, DevPlayLock nil; claim "ph2b <os.time()>" on ServerStorage.VoxelTest; check 155 / 4229165546 and each target at its before values.
- Each write ONE `.Source` assignment, byte-exact from new\, staged in the Edit VM's `shared` with the guarded writer from ph2-a-apply\lib.luau (ASCII-transcoded); read back bytes, djb2, lines, `--!strict` first, return last; then the place digest from the chain; check by `.Source`.
- After write 6: clear DevPlayLock, read back nil. Run ui/99 (new\99-mobile-check.luau, 134,303 bytes, about 7 staged parts): expect "crates (C1 ...): PASS" with the control flagged and "desk gives the saved places back: yes (24 boxes)", and "room: PASS" with every control flagged; afterwards 155 / 2423447168, no kit, no host. The Game Master copies the file to ui/.
- Game Master: mirror and mirror-gate (expect PASS, 0 findings); `git diff 17e4b0b3` should equal diffs\PH2b.diff.
- Reviewer, then a play session: C133 13/13; the Phone mark shows tabsStart, tabsTarget and tabsRestored ok, underline gap 2 px or less, control.chosenOff true. Then a phone-size look.

ROLLBACK
- Smallest exact rollback, one write: orig\Theme.luau back (97233 / 2598238742 / 2507) → S5, digest 3899371165, gate PASS; exactly v752 for players (every new code path is a no-op without the rows). Restore ui/99 from git.
- Partial, Crates only: rollback-crates\Theme.luau (99096 / 4277710944 / 2548), digest 1754765025, gate PASS; the Locker keeps PH-2b, the phone odds go back to v752's.
- No single row rolls the Locker back (removing Chosen alone leaves nameless 44 px tabs).
- Full restore: orig\ files in reverse order, Theme first: 2423447168 -> 3899371165 -> 3823380033 -> 1025348906 -> 311805032 -> 3118985916 -> 4229165546.

ISSUES
#1 [LOW]: In Studio's C133 the tab underline is clipped (TabRail_Groups copied the desktop strip when the room first opened on the desktop layout), so inRail reports false; the centre check still holds. No impact on a phone. Fix later with look #7 (the rail follows the strip).
#2 [LOW]: The Wear all button sits flush right in its tray (TraySpacer FlexMode Fill plus a 6 px gap; predicted 234..334 in 222..334; v752 the same). Cosmetic; ui-designer later.
#3 [LOW]: Deviations for the reviewer: (a) Choose keys like Apply; (b) `none` typed WardrobeRules.Rect and an early return for a missing tab; (c) ValidateRows refuses FreeAt rows under the Strip; (d) probe: tabs judged only once Chosen exists, group changes after the Handle/Stage camera reads, a phone flip in the ChosenOff control, the underline's horizontal centre; (e) ui/99: a non-wrapping label is always one line, C1 has no width slack, ActionCase cases are a superset, the R1-R10 frame takes Choose, taller sizes' shot faults go to info; (f) MetaUI restores only when the rows were applied.
#4 [LOW]: ui/99, crates() and C133 are predicted, not run; the applier runs ui/99 after write 6.
#5 [LOW]: Choose sets the chosen tab's Size and Label Visible twice per render (reset, then Chosen) in one synchronous call; no frame passes between.

WAITING ON AIDEN:
- None (the designer chose the fix within Aiden's "find your own solution that looks good").

TOTAL: 6 scripts, 13270 lines after (plus the ui/99 chunk, 2671 lines); prepared offline, nothing applied, nothing committed
READY FOR REVIEW

Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\ph2b\ (orig\, new\, rollback-crates\, diffs\PH2b.diff and per-file diffs, gate-copy\S1..S6 and CratesRollback with outputs, gate-control-output.txt, digest-chain*.json, studio-readonly-reads.txt, studio-math-new-output.txt, math-new.luau, run-all-output.txt)
