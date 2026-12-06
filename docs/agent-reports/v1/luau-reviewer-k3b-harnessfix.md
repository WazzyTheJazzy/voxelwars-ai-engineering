=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, K3b step 4 fixes, review before apply
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), Edit, read-only
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-k3b-harnessfix.md (not written to disk, as the brief says; the Game Master files this text)
Architecture: reports/v1/roblox-architect-k3b-addendum.md (reruns table :364-386) and reports/v1/game-master-class-kits-amendments.md (A1, A2, A4, K3 correction 1)
Task: review the prepared fixes for R2-K3B-C133SOURCES (WardrobeHarness Sources) and R2-K3B-C125CARDS (GearHarness Cards and the Rows index total) before anything is applied
Scope: FOCUSED. 2 test modules, read as the full diff (307 lines) plus every function the diff touches: sourcesMark new :588-762, cardsMark :668-746, rowsMark :335-366, and the helpers they call. 14 integration points checked. Out of scope: the other 11 WardrobeHarness marks and the other 7 GearHarness marks. The diff shows them byte-unchanged.
Completeness: I read every changed hunk inside its whole function. I saw each file's head and tail (`--!strict` on line 1, `return WardrobeHarness` / `return GearHarness` last). I did not re-read the unchanged remainder: it is byte-identical to orig\, which equals both the mirror and Studio.
Play session: none (get_studio_state: Edit only)

INTENDED OR BUG: INTENDED. The harness change does not hide a game bug.
The question: on the K3b build, a Level 1 non-owner (WardrobeHarness nonOwner() :254-256: Level 1, owns nothing, no Offers) should see 16 Kit rows, locked with their Kit offer, and the 2 Champion rows should show only to an eligible player.

What the code does (ReplicatedStorage.Shared.ClassKits):
- ShowsInRoom :93-107: a product-only row shows when it is owned, or when `row.Source ~= nil and OfferAvailable(row.Source, view, flags)` (:106).
- OfferAvailable :71-91:
  - It returns false when the pack's OwnedFlag is owned (:76-78).
  - A Kit is on offer when `PRODUCTS.IsGemOnSale(pack) or devSale` (:84). There is no NeedsClass test, as A4 asks.
  - The Bundle is on offer when `(IsOnSale or devBundle) and ChampionEligible(view)` (:90).
- ChampionEligible :50-69: Level >= ChampionMinLevel, or the Starter OwnedFlag, or ChampionAfterPurchase together with Offers.Purchased.

What the rows hold (MetaConfig in the mirror at 01b14ea2, unchanged at HEAD 73c46a6a):
- isGemOnSale :191-193 is `GemEnabled == true and GemPrice > 0`. isOnSale :185-188 is `Enabled == true and id > 0`.
- All 8 ClassKit_<Class> blocks (:897-1026) read Enabled false, no ProductId, GemPrice 220, GemEnabled true.
- Bundle_Champion (:1030-1043) reads Enabled true and ProductId 3730470072. ChampionMinLevel is 10 (:1127) and ChampionAfterPurchase is true (:1128).
- There are 20 product-only rows:
  - 16 Kit-sourced: the 8 titles at :1713-1784 and the 8 outfits at :1986-2064;
  - 2 Bundle-sourced: Head_ChampionHat :1630 and Cape_Champion :1972;
  - 2 with no Source: Title_Starter :1703 and Cape_Starter :1962.

Hand evaluation: a Level 1 non-owner sees exactly the 16 Kit rows. A Level 10 non-owner sees those 16 plus the 2 Champion rows, 18 in all. The Starter rows never show to a non-owner. That is the playtester's reading ("kit 16 … shipped 16") and the prep's prediction.

This is what the amendments ask for:
- A1: show "only when owned, or its offer is available to this player right now". Its "Rows enabled" bullet says the cards then show locked, with "Comes with the <Class> Kit" and the "<Class> Kit ›" button.
- A1's "0 cards" Hidden assertion was written for rows shipped off. K3a replaced Hidden with Shelf (KitHarness :54).
- A4: for a Kit, available means "IsGemOnSale and not owned. NeedsClass doesn't hide the card."
- K3 correction 1: while the Kits are on offer, "Title locked 8".
- A2: a player who is not eligible does not see the Champion Hat and Cape.

Cross-checks:
- KitHarness's own record-based oracle (oracleKitOn / oracleBundleOn / oracleEligible / oracleShows, :428-468) is written separately from ClassKits and gives the same rule. C150 Shelf passed on the real rows in mode "on" (reruns part 1, 51a82fb4).
- A shown Kit row gets an Offer button with the pack's name (WardrobeRules.lockedCase :835-853), so no row has a "Comes with" line without a way to buy.
- The room and the Shop use the same helper: Controllers.Wardrobe :566, MetaUI :1293.

Conclusion: the old Sources expectation ("as shipped no product-only row shows") was a K3a-era assertion that went stale when K3b L5 turned GemEnabled on.

R2-K3B-C125CARDS is not a game bug either. I compared the eight Class_ cells (64x64 at x 256..704, y 64) of atlas-v7.png and atlas-v5.png in art/icons pixel by pixel: all 8 are identical. v5 equals v6, v4 differs from v5, and v3 differs from v7. So the v7 atlas that IconRects selects (:139-149) carries the gear cells, and accepting it hides nothing.

FOREMAN FINDINGS: 0 (my own gate run): MIRROR GATE PASSED
- Copy: scratchpad\rev-k3b-hfix\copy. I built it myself (rev.mjs) from the committed voxelwars content, releases (with .schema-snapshot.json), src-mirror, foreman.json, selene.toml and stylua.toml, plus the two new\ files and their manifest rows. Manifest digest 689000814.
- Run: `node T-Interactive/pipeline/foreman.mjs mirror-gate <copy>`, exit 0, 155 scripts.
  - remote-audit 0 (handlers 28, callers 55, testRootSkipped 1)
  - exploit-lint 0
  - content-lint 0
  - schema-guard 0: v4 b9bec3aff5c16421, previous v3 ac396a5502ad4479
  - selene 0
  - stylua 0
  - blocking 0
- Control: a second copy with one unformatted line in GearHarness gave `[LOW ] F1 src-mirror\ServerStorage\VoxelTest\GearHarness.luau`, so the gate reads these files. The scripter's control was on WardrobeHarness.
- `git status --porcelain` was empty before and after every run.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: the shipped-count assertion reuses the DevSale constant
Location: ServerStorage.VoxelTest.WardrobeHarness:143 and :625 (new\)   (mirror after apply: ServerStorage/VoxelTest/WardrobeHarness.luau:143, :625)
Expected: one named expectation per leg.   Actual: `shippedShown ~= A1_DEV_SALE_SHOWN`. The comment at :143 explains it ("as shipped too, since K3b"), but a switch-off build would need the two legs to differ.
Impact: none for players; readability only.
Fix: luau-scripter, at the next touch of this file, not needed for this apply: add `local A1_SHIPPED_SHOWN = 16 -- K3b: every Class Kit on sale on Gems (A4)` after :144 and use it at :625.

#2 [LOW]: the 81/44 All-page total now lives in two harnesses
Location: ServerStorage.VoxelTest.GearHarness:91-93 (new\) and ServerStorage.VoxelTest.MetaHarness:110-112
Expected: one source for C40's total.   Actual: two copies of `if Theme.KitArt.Enabled then 81 else 44`. They are identical today. GearHarness cannot require MetaHarness, which requires it, so there is no import route.
Impact: none now. A future change to the All page must update both, or Rows fails again the way it did here.
Fix: luau-scripter, at the next MetaHarness edit: pass `IndexAllTotal = INDEX_ALL_TOTAL` in the GearHarness.Init args (MetaHarness :4791) and read it in GearHarness in place of the copy.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. Game passes are confirmed on the server: PassService :225-294 (server PromptGamePassPurchaseFinished, then confirmPurchase outside Studio). The diff has 0 Marketplace, remote or DataStore tokens.
- ProcessReceipt count: 1, at ReceiptService:82. 0 `PromptProductPurchaseFinished:Connect` in the mirror.
- PolicyService: not touched by this change. The Kits are Gems only (A4). No paid random path was changed.
- Free text between players: 0 TextBox in Studio Edit (StarterGui, ReplicatedStorage, ServerStorage, Workspace, StarterPlayer), and no "TextBox" literal in any mirrored script.
- Client-supplied amount/reward/position/outcome: none. No handler was added or changed; both files are Studio-only test judges.

VERIFIED CORRECT:
- Security:
  - Both files load only in Studio. Main.server.luau:223 `if Config.IsStudio then` (the prep says :222, which is the comment line; immaterial) guards the only loads, BotHarness and MetaHarness.
  - MetaHarness is the only requirer: GearHarness at :4791, and WardrobeHarness at :4821-4831 inside pcall.
  - Both files live in ServerStorage.VoxelTest, which never replicates.
- Data: no DataStore call in either file. StatsService is untouched, and SCHEMA_VERSION stays 4 (schema-guard above).
- WardrobeHarness hunks:
  - The new showFaults :496-510 compares by Id set: every product-only row must show if and only if its Id is in `want`.
  - The shipped leg :621-630 requires set equality with the 16 kitIds and a count of 16.
  - The new Level 10 leg :677-690 requires set equality with the 18 eligibleIds and `#championRows == 2`. level10 is defined at :655, before its use.
  - The DevSale, Champion rule, owner, PerItem and action-case legs are unchanged.
  - Control K3a :733: `#showFaults(productOnly, view, nil, {})` must equal #kitRows (> 0). It is a judge-liveness control. It fails if showFaults ever goes vacuous, or if the rows go off or mixed: the prep's emulation shows 14 with one Kit off.
  - The two independent stand-in rules stay: Release1 under DevSale shows 0 outfits, and SourceAlways shows 18. 18 ≠ 16 only because of the 2 Champion rows. If ChampionEligible broke open, that control and the main judge would both fail.
  - The format string has 17 placeholders for 17 arguments. The evidence gains "bundle", "Level 10" and "control K3a … refused".
- GearHarness hunks:
  - INDEX_ALL_TOTAL :93 equals MetaHarness :112 exactly. Rows' own count is #Classes plus InIndex rows (:354-362); the rerun read 81.
  - wantAtlas :710 is IconRects.Atlas, the selector that C52 holds the client to (MetaHarness :3223-3224, `e.atlas == IconRects.Atlas and ~= AtlasV3`).
  - gearCellAtlas :638-646:
    - It returns false early for "", so an empty constant cannot match.
    - It accepts v5, v6 and v7 (pixel-proven above), and v4 only when ATLAS_V5 = "" (the old rollback branch, kept).
    - So a build selecting v4 while v5 is set still fails "atlas".
  - lowEndFaults :649-666 is the old loop unchanged.
  - Atlas control :717-722: the same readings judged on AtlasV3 must fail on all 8 cards, and v3 must not count as a gear atlas. v3's Class_ cells really differ from v7's, so the control uses a really wrong atlas.
  - A control that does not fail adds "atlas control passed" to fails, the same pattern as the card and clip controls.
  - The client record (CutsceneProbe :1822-1851) reads the real icon.Image and ImageRectOffset with `atlas = IconRects.Atlas`.
  - c114Gear's "atlas v5 in use" (:1478) is the Polish-off check. KitArt needs Polish, so v6/v7 can never be selected there, and leaving it unchanged is correct.
- Nothing else changed:
  - `diff -u orig new` gives the same hunks as diffs\*.diff, and K3b-harnessfix.diff is the two diffs joined.
  - orig\ is byte-equal (cmp) to the working mirror and to `git show 01b14ea2:` for both files.
  - HEAD 73c46a6a touches only the prep report; src-mirror has no diff from 01b14ea2.
- Studio equals the mirror (read-only Edit chunk, the dump-scripts.luau service list and path rule): 155 scripts, digest 3719694705. WardrobeHarness reads 48365 / 2906087145 / 1455 and GearHarness 51802 / 784779635 / 1528, the before values. DevPlayLock is nil on ServerStorage.VoxelTest and on Workspace.
- Digest chain, computed with my own script (rev.mjs, using write-mirror.mjs's djb2):
  - All 155 manifest rows equal their files; start 3719694705.
  - After WardrobeHarness (51125 / 1592443975 / 1519): 3923216780.
  - After GearHarness (53448 / 1043727424 / 1563): 689000814.
  - GearHarness first: 485478739, then 689000814.
  - All values match the prep.
- Format:
  - Both new files: `--!strict` on line 1, the module's return last, a final LF, CR 0, no BOM, tab indentation only.
  - Characters: 49,893 and 52,316 by my count (the prep says 49,895 for WardrobeHarness; either way far under 200,000).
  - StyLua 2.5.2 `--check` with voxelwars stylua.toml: exit 0.
  - Selene with voxelwars selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors.
- I agree with the prep's three LOWs: a switch-off build restores orig\WardrobeHarness; the other 7 C125 marks are still due in the computer-player's 9/9; CutsceneProbe's record lacks a v7 field, which is cosmetic.
- Not confirmed:
  - Runtime: the C133 rerun should read WardrobeMarks 13 of 13, with Sources "product-only 20 (sourced 18, kit 16, bundle 2): shipped 16, Level 10 18, DevSale 16 … | control K3a 16 refused, Release1 outfits 0, SourceAlways 18".
  - t125Begin Rows should read "indexAll=81 … failed=[]".
  - The C125 Cards rehearsal should read "atlas=rbxassetid://74498086087950 atlasControl=8/8 failed=[]".
  - The reruns need a new play session, because MetaHarness requires both modules at server start.
  - Strict type-checking: no luau-analyze exists offline. After the apply, Studio's Script Analysis on the two modules should show no new errors.
  - The uploaded asset 74498086087950 equals atlas-v7.png. IconRects :32-33 records it as read back at Slice 12, and C52 passes on it. My pixel check was on the repo file.

WAITING ON AIDEN:
- None. This is Studio-only test code: no schema, pricing, questionnaire, publish or live change, and nothing here suggests the live game is exploitable.

FIX ORDER: n/a. Both LOWs wait for the next touch of their files. The apply may go in the prep's order (WardrobeHarness then GearHarness: 3719694705 → 3923216780 → 689000814) or the reverse (→ 485478739 → 689000814). Every partial state is publish-safe. Check each write by `.Source` bytes and djb2, not by an Edit-mode require.

VERDICT: PASS
