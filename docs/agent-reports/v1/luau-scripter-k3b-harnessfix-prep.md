=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b step 4 fixes (offline prep only; test code)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). I made no Studio calls, so nothing was read or written there. The base is the committed mirror at 01b14ea2, which the brief says equals Studio (155 scripts, digest 3719694705).
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-harnessfix-prep.md. I did not write it to disk: this run's tool rules say to return the report as the final message, so the Game Master files this text.
Architecture: reports/v1/roblox-architect-k3b-addendum.md (reruns table: C133 13/13, C125 Cards on the real rows with no switch) and reports/v1/game-master-class-kits-amendments.md (A1, A2, A4, K3 correction 1)
Mode: B targeted fixes (OFFLINE PREP; nothing applied)
Task: complete new files for R2-K3B-C133SOURCES (WardrobeHarness Sources mark) and R2-K3B-C125CARDS (GearHarness cardsMark and the t125Begin Rows index total), from roblox-playtester-k3b-reruns2.md #1 and #2 (read in full)

DECISION #1 (C133 Sources): INTENDED Release 2 behaviour. This is not a game bug, so I updated the harness.
- **Who "this player" is.** sourcesMark judges fixture views, not Aiden's profile. The view in question is nonOwner(): Level 1, owns nothing (WardrobeHarness :250-252).
- **What the code does.**
  - ClassKits.ShowsInRoom (ReplicatedStorage.Shared.ClassKits :93-107): a product-only row shows when it is owned, or when `row.Source ~= nil and ClassKits.OfferAvailable(row.Source, view, flags)` (:106).
  - For a Kit, OfferAvailable (:71-85) refuses an owned OwnedFlag (:76-78), then returns `PRODUCTS.IsGemOnSale(pack) or devSale` (:84).
  - For the Bundle (:86-90) it needs IsOnSale AND `ClassKits.ChampionEligible(view)`.
  - ChampionEligible (:50-69) is true for Level >= 10, a Starter owner, or (ChampionAfterPurchase) any purchase.
- **What the rows hold since K3b L5 (b61435a7).**
  - MetaConfig isGemOnSale (:191-193) is `GemEnabled == true and GemPrice > 0`.
  - All 8 ClassKit blocks have `GemEnabled = true` (:910, :926, :942, :958, :974, :991, :1007, :1024) and GemPrice 220. Enabled stays false, so they sell on Gems only (A4).
  - Bundle_Champion (:1030-1041) has `Enabled = true` and ProductId 3730470072. ChampionMinLevel is 10 (:1127).
- **What a Level 1 non-owner sees.**
  - The 8 Kit titles (Title_Scrapper :1707 … Title_Bulwark :1777) and the 8 outfits (Outfit_Brawler_ScrappersGi :1980 … Outfit_Tank_BulwarkBrigandine :2057) show, locked: 16 rows.
  - Head_ChampionHat (:1624) and Cape_Champion (:1966) are hidden, because a Level 1 view is not eligible (A2).
  - Title_Starter (:1697) and Cape_Starter (:1956) have no Source, so they never show to a non-owner.
- **The amendments ask for exactly this.**
  - A1 shows a product-only item "only when … the player owns it; or its offer is available to this player right now".
  - A1 also says: "Rows enabled: when the rows are on sale (the expected Release 2 case after K3), nothing changes. The cards show locked, with 'Comes with the <Class> Kit'".
  - A4: "'available to this player' for a Kit means IsGemOnSale and not owned. NeedsClass doesn't hide the card."
  - K3 correction 1: while the Kits are on offer "the 8 titles show locked … Title locked 8".
  - A2: a player who is not eligible doesn't see the Champion Hat and Cape.
- **The room and the Shop agree.** The room's own list uses the same helper (Controllers.Wardrobe :566 rowsOf), and so does the Shop (MetaUI :1293). A shown Kit row gets the "<Class> Kit ›" Offer button (WardrobeRules lockedCase :835-853), so there is never a "Comes with" line without a way to buy (A1).
- **Cause.** The mark kept the K3a expectation, "as shipped, 0 show", which was right only while GemEnabled was false. My JS port of ClassKits over the mirror rows (emulation-sources.txt) reproduces the playtester's reading exactly: old mark "16 product-only rows show as shipped", controls passing.
- **#2's cause is older, from Slice 12 (a5af3223, 2026-11-16).** That apply put atlas v7 and the 81-entry All page in Studio, where KitArt was already on. C125 Cards and Rows last passed in the K3a rerun on 2026-11-12, which read indexAll=44 before Slice 12. Neither #1 nor #2 is a live or player-facing fault.

SCRATCH: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k3b-hfix\
- orig\: both files byte-equal to the mirror (cmp), plus mirror-manifest.json.
- new\: the two files to apply.
- diffs\: WardrobeHarness.diff (166 lines), GearHarness.diff (141 lines), K3b-harnessfix.diff (both).
- gate-copy\W and \WG, with gate-copy-*-output.txt and gate-control-output.txt.
- digest-chain.json, digest-chain-reverse.json, summary.json.
- emulation-sources.txt, emulation-cards.txt, run-all-output.txt.
- lint\ and tools\ (digest.mjs, make_gate.mjs, emulate-sources.mjs, emulate-cards.mjs, run_all.sh, which reruns everything and prints repo git status before and after).

FILES (bytes / djb2 / lines, where lines = split on "\n", the manifest's count)
| Script | before (= mirror 01b14ea2) | after |
|---|---|---|
| ServerStorage.VoxelTest.WardrobeHarness (ModuleScript) | 48365 / 2906087145 / 1455 | 51125 / 1592443975 / 1519 |
| ServerStorage.VoxelTest.GearHarness (ModuleScript) | 51802 / 784779635 / 1528 | 53448 / 1043727424 / 1563 |
- **Format, both new files:** `--!strict` on line 1, the module's `return` last, a final LF, LF only (CR 0), no BOM.
  - The Edit tool wrote CRLF in scratch. I converted back to LF and rechecked, so CR is 0.
  - Each file keeps its existing non-ASCII box-drawing rules: 616 and 566 characters, 49,895 and 52,316 characters in all, far under 200,000.
- **Lint:** StyLua 2.5.2 --check is clean on orig and new (voxelwars stylua.toml). Selene 0.29.0 gives 0/0/0 on orig and new; the control gives 1 error and 1 warning, so the lint is live.
- **No other file is touched.** CutsceneProbe already sends `atlas = IconRects.Atlas`, and MetaHarness is unchanged.
- **WardrobeHarness changes:**
  - Header Sources text.
  - A1_DEV_SALE_SHOWN comment.
  - New `A2_CHAMPION_ROWS = 2`.
  - New helper `showFaults(rows, view, flags, want)`, which judges by Id set, not by count alone.
  - sourcesMark:
    - collects championRows (Source pack Kind == BundleKind);
    - as shipped, the Level 1 non-owner must see exactly the 16 Kit rows (set equality, and count == 16);
    - new leg: a Level 10 eligible non-owner sees exactly Kit rows + the 2 Champion rows, the Bundle being on sale (#championRows == 2);
    - the DevSale, Champion-rule, owner, PerItem and action-case legs are unchanged.
  - Controls:
    - NEW: the K3a expectation ("as shipped none") run through the same judge must be refused on every Kit row (k3aRefused == #kitRows > 0).
    - KEPT: Release1 under DevSale shows 0 outfits, and SourceAlways as shipped shows all 18 sourced rows. SourceAlways shows the 2 Champion rows a Level 1 view is not offered, so it differs from A1's 16.
  - The evidence gains "bundle %d", "Level 10 %d" and "control K3a %d refused".
- **GearHarness changes:**
  - INDEX_ALL_TOTAL is now `if Theme.KitArt.Enabled then 81 else 44`. This is the same expression as MetaHarness :112 (C40). MetaHarness requires GearHarness, so it cannot be shared without editing a third file.
  - New `gearCellAtlas(atlas)`: true for v5, v6 and v7 (each keeps v5's Class_ cells byte for byte: IconRects header :10-21), and v4 only when ATLAS_V5 is "" (the old rule's rollback branch).
  - New `lowEndFaults(lowEnd, atlas)`: the old loop, unchanged, as a function.
  - cardsMark:
    - wantAtlas = IconRects.Atlas, the shared selector (IconRects :139-149) that C52 holds the client to (MetaHarness :3223 `e.atlas == IconRects.Atlas`);
    - "atlas" fails unless gearCellAtlas(wantAtlas) holds and the client read the same id;
    - NEW control: the same low-end readings judged on AtlasV3 (flat cells) must be refused for all 8 cards;
    - the clip and card controls are unchanged;
    - the evidence gains "atlas=%s atlasControl=%d/%d".
  - Header lines for Rows and Cards.

EMULATION (JS ports; the proof is the Studio rerun)
- **Sources, new mark on the mirror rows:**
  - shipped 16 with no faults, Level 10 18 with no faults, DevSale 16;
  - controls: K3a 16 refused, Release1 0, SourceAlways 18, so controlFailed is true.
  - Negative checks: one Kit's GemEnabled off gives "Title_Scrapper hidden; Outfit_Brawler_ScrappersGi hidden"; the Bundle off gives "Head_ChampionHat hidden; Cape_Champion hidden". The new judge catches a mixed sale state.
- **Cards, on the rerun's reading (atlas v7, Knight low-end 512,64 = Rects.Class_Knight):**
  - the old judge gives the playtester's 9 fails ("atlas; low-end ×8");
  - the new judge gives failed=[] with atlasControl 8/8;
  - a v6 build passes with both judges;
  - a client on v5 while the build selects v7 fails 9;
  - a build selecting v4 while ATLAS_V5 is set fails "atlas".
- **Predicted rerun lines:**
  - C133 Sources: "product-only 20 (sourced 18, kit 16, bundle 2): shipped 16, Level 10 18, DevSale 16; … | control K3a 16 refused, Release1 outfits 0, SourceAlways 18", so WardrobeMarks 13 of 13.
  - t125Begin Rows: "… indexAll=81 … failed=[]".
  - C125 Cards: "cards=8 … atlas=rbxassetid://74498086087950 atlasControl=8/8 failed=[]".

DIGEST CHAIN (155 scripts throughout; djb2 over the sorted "GetFullName|ClassName|#Source|djb2(Source)" rows joined with "\n")
| Step | Write | Place digest |
|---|---|---|
| start | Studio = mirror 01b14ea2 (all 155 manifest rows equal the files on disk) | 3719694705 (reproduced) |
| 1 | WardrobeHarness | 3719694705 -> 3923216780 |
| 2 | GearHarness | 3923216780 -> 689000814 (end) |
- If GearHarness goes first: 3719694705 -> 485478739 -> 689000814.
- Every value is computed two ways and agrees: tools\digest.mjs and the independent r2-price1\tools\digest.mjs. The gate copies' manifests give the same values (W 3923216780, WG 689000814).

GATE RESULT (`node T-Interactive/pipeline/foreman.mjs mirror-gate <scratch>\k3b-hfix\gate-copy\<state>`; each copy is the committed voxelwars content, releases, src-mirror, foreman.json, selene.toml and stylua.toml, with the new files and their manifest rows; every row equals its file)
| State | Exit | Findings | schema-guard |
|---|---|---|---|
| W (WardrobeHarness only, mid-apply) | 0 | 0, MIRROR GATE PASSED, 155 scripts | v4 b9bec3aff5c16421, previous v3 ac396a5502ad4479 (unchanged; StatsService untouched) |
| WG (both, end state) | 0 | 0, MIRROR GATE PASSED, 155 scripts | v4 b9bec3aff5c16421, previous v3 ac396a5502ad4479 |
- remote-audit 0 (handlers 28, callers 55, testRootSkipped 1, the same as before), exploit-lint 0, content-lint 0, selene 0, stylua 0, blocking 0.
- Control: WG with one unformatted line gives `[LOW ] F1 src-mirror\ServerStorage\VoxelTest\WardrobeHarness.luau`, so the gate is live.
- `git status --porcelain` was empty before and after every run. Each gate wrote its last-gate.json inside its own copy.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (prepared in new\, not written to Studio):
- ServerStorage.VoxelTest.WardrobeHarness (ModuleScript, 1455 -> 1519 lines): Sources mark expects the K3b sale state (16 Kit rows to a Level 1 non-owner, plus the 2 Champion rows to a Level 10 one) by Id set; new K3a-expectation control; Release1 and SourceAlways controls kept; header and evidence updated [rewrite, one full-Source write]
- ServerStorage.VoxelTest.GearHarness (ModuleScript, 1528 -> 1563 lines): INDEX_ALL_TOTAL follows Theme.KitArt (81/44, as C40); cardsMark follows IconRects.Atlas with a gear-cell guard and a new atlas-v3 control; low-end loop moved into lowEndFaults; header and evidence updated [rewrite, one full-Source write]

REMOTES:
- None (no remote added, changed or handled)

INTERFACE CONTRACT:
- N/A (mode B). Attributes WardrobeMarks and GearMarks are unchanged in name and meaning. No Config key changes.

INSTANCES CREATED:
- None

ASSETS USED:
- None (no new rbxassetid; the atlas ids are read from Shared.IconRects as before)

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (relative to T-Interactive/games/voxelwars, as voxelwars/foreman.json `dataSchemaFile` names it). Not touched; SCHEMA_VERSION stays 4.

FIXES APPLIED:
- #1 [HIGH] R2-K3B-C133SOURCES, ServerStorage.VoxelTest.WardrobeHarness. Prepared, not applied. Verified offline: StyLua and Selene clean, the gate passes, and the emulation passes with live controls.
- #2 [HIGH] R2-K3B-C125CARDS, ServerStorage.VoxelTest.GearHarness. Prepared, not applied. Verified offline the same way.

APPLY PLAN (for the applier; not done here)
1. **Before any write.** Studio must be in Edit with no play session, and DevPlayLock nil. Claim it as "k3b-hfix <os.time()>" for the two writes, so no side session starts play mid-apply. Check 155 scripts / 3719694705, and each target at its before bytes/djb2.
2. **Write 1.** ServerStorage.VoxelTest.WardrobeHarness gets new\WardrobeHarness.luau as one full-Source replacement, byte-exact.
   - Use the guarded part writer (r2-price-apply / s11-leads-apply): parts of about 22,000 bytes, so 3 parts, ASCII-transcoded because of the box-drawing characters, each checked on arrival by bytes and djb2.
   - Read back 51125 / 1592443975 / 1519, `--!strict` first, `return WardrobeHarness` last. Place digest 3923216780.
3. **Write 2.** GearHarness gets new\GearHarness.luau the same way (3 parts). Read back 53448 / 1043727424 / 1563. Place digest 689000814.
   - Clear DevPlayLock and read it back nil.
4. **Check by `.Source` only.** The Edit-mode require caches modules.
5. **Game Master.** Mirror and mirror-gate: expect 0 findings and schema-guard v4 b9bec3aff5c16421 (previous v3). `git diff 01b14ea2` must show only the two files, equal to diffs\K3b-harnessfix.diff.
6. **Review and reruns.**
   - luau-reviewer reviews the diff, then confirms Studio = mirror = new\.
   - The reruns need a NEW play session, because MetaHarness requires both modules at server start: C133 (expect 13/13 and the predicted Sources line); t125Begin Rows and the C125 Cards rehearsal item; then the computer-player's C125 9/9.
   - Aiden's save is "not a publish".
7. **Publish-safe in every state (before, between and after the writes).**
   - Main :222 `if Config.IsStudio then` (Config.IsStudio = RunService:IsStudio(), Config :12/:82) guards the only loads: BotHarness :224-232 and MetaHarness :233-241.
   - MetaHarness is the only requirer: GearHarness at :4791, WardrobeHarness at :4821-4831 (pcall).
   - Both files live in ServerStorage, which never replicates. A live server never requires either file.

ROLLBACK
- **Studio:** write the orig\ files back the same way.
  - WardrobeHarness returns to 48365 / 2906087145 / 1455; GearHarness to 51802 / 784779635 / 1528.
  - Digest: undoing GearHarness first gives 689000814 -> 3923216780 -> 3719694705. Undoing WardrobeHarness first gives 485478739 -> 3719694705.
  - Both are Studio-only, so any partial state is publish-safe.
- **Repo:** I committed nothing. The Game Master's mirror commit reverts with `git revert <hash>`.
- **Switch-off build:** if the addendum's switch-off rollback (L4/L5 reversed) is ever built, the new Sources mark would read "as shipped 0 shown: … hidden ×16". Restore orig WardrobeHarness with that build (ISSUES #1).

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Not applied (offline prep). Offline: both new files have `--!strict` on line 1, the return last, a final LF, LF only, no BOM. Bytes, djb2 and lines are in FILES for the applier's read-back.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 (handlers 28, callers 55) on both copies
- [x] Purchase-finished handlers are UI-only (R2): none touched; 0 `PromptProductPurchaseFinished:Connect`/`PromptPurchaseFinished:Connect` in the mirror. ProcessReceipt assignments in place: 1 (ReceiptService :82, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler added or changed. Both files are Studio-only test marks.
- [x] Every DataStore write has a literal pcall( (E4): neither file contains a DataStore call; exploit-lint 0. SCHEMA_VERSION = 4 (unchanged)
- [x] No magic numbers outside Balance: the new numbers are named test expectations (A2_CHAMPION_ROWS, INDEX_ALL_TOTAL 81/44 mirroring C40). No loadstring (E3); no permission flag (E2)
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created and no Studio call made (offline prep).
- [ ] get_console_output clean
  No Studio session. Offline instead: StyLua clean; Selene 0/0/0 with a live control; mirror-gate PASS on both states with a live F1 control; both emulations as listed.
- [x] Digest self-check: 3719694705 reproduced from the manifest by two independent calculators (all 155 rows equal the files) before computing 3923216780 and 689000814

ISSUES:
#1 [LOW]: the Sources mark now pins the K3b sale state
Location: ServerStorage.VoxelTest.WardrobeHarness sourcesMark (new\ :621-630, :677-690)
Expected: C133 13/13 on the Release 2 build   Actual: on a switch-off build (addendum Rollback, "alternative that keeps the Studio place") Sources would fail on 16 "hidden" Kit rows
Impact: none for players. This only matters if that rollback build is made.
Fix: luau-scripter, only with that build: write orig\WardrobeHarness.luau back (ROLLBACK). No action now.

#2 [LOW]: the other seven C125 marks have not run since Slice 12
Location: ServerStorage.VoxelTest.GearHarness (Mannequins, Hub, Trial, Hat, FirstPerson, Redress, Match)
Expected: GearMarks 9 of 9   Actual: only Rows and Cards were read on Slice 12+ rows (both fixed here). My scan for switch-sensitive expectations (Cosmetics, Index, Atlas, KitArt reads) found only :88 and :669-690.
Impact: the computer-player's C125 9/9 is their first run on Slice 12 and K3b rows; a runtime mark could still surprise.
Fix: computer-player runs C125 9/9 as planned; any new failure comes back to luau-scripter.

#3 [LOW]: CutsceneProbe's C125Cards atlas record lists v4, v5 and v6 but not v7
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe :1846-1851
Expected: none needed   Actual: the record's `atlas` field is IconRects.Atlas (v7), which is all the judge reads
Impact: none (readability of the evidence only).
Fix: none now; optionally add v7 at that file's next edit (out of this task's two files).

WAITING ON AIDEN:
- None. The changes are Studio-only test code: no schema, pricing, questionnaire or live change. Nothing here suggests live is exploitable.

TOTAL: 2 scripts, 3082 lines after (WardrobeHarness 1519, GearHarness 1563); prepared offline, nothing applied, nothing committed
READY FOR REVIEW
