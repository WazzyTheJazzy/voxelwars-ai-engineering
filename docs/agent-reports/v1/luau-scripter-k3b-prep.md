=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b step 0.3 (offline prep only), 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704, universe 10773531246). I wrote nothing to Studio. I made one read-only call: list_roblox_studios at about 02:37Z (21:37 local). It showed the instance in Play mode: DataModels Client and Server, Client focused, no Edit. So I did not run the digest chunk inside a play session I do not own. The starting state is the Game Master's 21:13Z Edit reading (155 / 3902545831, DevPlayLock nil, saved) and the mirror (see BASE).
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md (read in full: Feature Design, Script Modifications T and L1-L6, Gates and checks incl. schema-guard and C154, Preflight text assertions, Build Order 0.3/0.4/1, Reviewer focus list)
Mode: E cross-cutting, OFFLINE PREP (nothing applied; the apply is steps 0.4 and 1)
Task: prepare T (Studio test code) and L (L1-L5, plus Aiden's 2026-11-20 PricingPlaceholder false) as complete new files, so luau-reviewer can review the whole diff before any apply

SCRATCH FOLDER: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k3b\
- orig\: the 8 touched mirror files, byte-equal to src-mirror (commit d747aa74 and later), plus mirror-manifest.json.
- newT\: all 8 files after T. The 3 T files are changed; the 5 L files are still orig.
- newL\: all 8 files after T and L. These are the files the L apply writes.
- diffs\:
  - per file: <File>.orig-newT.diff (3) and <File>.newT-newL.diff (5);
  - T.diff, L.diff, and K3b-T-and-L.diff (the whole review diff: 694 + 343 lines).
- gate-copy\T, \L1, \L2, \L3, \L4, \L: the gate copies. Each holds the committed voxelwars folder with that state's files and manifest rows.
- gate-copy-<state>-output.txt and gate-control-output.txt.
- summary.json: per-file stats, the digest chain and every edit with its line.
- preflight-newL.txt, preflight-newT.txt, emulation.txt, run-all-output.txt.
- lint\: the Selene inputs and a control.
- repoL6\: the world/48 and world/47v files and their diffs (L6, repo only).
- ladder\: the scratch run of make_fx_ladder with the newL Theme.
- tools\:
  - edits.mjs: every T and L edit as an exact find/replace;
  - c154_block.luau: the C154 section, StyLua-formatted;
  - build.mjs, make_gate.mjs, preflight.mjs, emulate.mjs, locals.mjs;
  - run_all.sh: reruns everything, and prints repo git status before and after.

BASE (self-check, before building):
- Committed mirror: 155 rows, manifest at 2026-11-20T18:07:25.749Z, placeVersion 666. Every row equals its file on disk (bytes and djb2).
- The place digest reproduces today's Studio reading, 3902545831. Method: djb2 over the sorted "GetFullName|ClassName|#Source|djb2(Source)" rows, joined with "\n".
  - build.mjs computes it and refuses any other base.
  - The independent calculator from the earlier prep (r2-price1\tools\digest.mjs) agrees.
- The 8 orig files are byte-equal to the mirror.
  - StatsService 40407 / 1721791440, MetaConfig 130106 / 470334731 and MetaHarness 137394 / 3999203366 are the addendum's own "current actuals".
  - Theme 90770 / 2264698217 is the driven-leads Theme applied at d747aa74.

FILES (bytes / djb2 / lines; lines = split on "\n", the manifest's count):
| Script | orig (= mirror = Studio 21:13Z) | after T | after L |
|---|---|---|---|
| ServerStorage.VoxelTest.MetaHarness (ModuleScript) | 137394 / 3999203366 / 4286 | 158027 / 65626952 / 4890 | same as T |
| ServerStorage.VoxelTest.WearHarnessMarks (ModuleScript) | 32042 / 3736562229 / 910 | 32085 / 2199169854 / 910 | same as T |
| ServerStorage.VoxelTest.KitArtHarness (ModuleScript) | 52078 / 164258829 / 1539 | 52103 / 3689983399 / 1539 | same as T |
| ServerScriptService.Server.Services.StatsService (ModuleScript) | 40407 / 1721791440 / 1311 | unchanged | 41693 / 3849873045 / 1341 |
| ServerScriptService.Server.Services.ClassKitService (ModuleScript) | 9177 / 2058063052 / 272 | unchanged | 9212 / 1647312000 / 273 |
| ServerScriptService.Server.Services.StoreService (ModuleScript) | 10054 / 1614461467 / 289 | unchanged | 10126 / 1276912941 / 291 |
| ReplicatedStorage.Shared.Theme (ModuleScript) | 90770 / 2264698217 / 2336 | unchanged | 90857 / 437820519 / 2337 |
| ReplicatedStorage.Shared.MetaConfig (ModuleScript) | 130106 / 470334731 / 3716 | unchanged | 130178 / 502287948 / 3717 |
- Format on all 8 new files:
  - LF only, no BOM, `--!strict` on line 1, the module's `return` last, a final LF.
  - StyLua --check clean (vendored stylua 2.5.2, voxelwars stylua.toml).
- Every Source is under the 200,000-character write limit. The largest is MetaHarness: 158,027 bytes, 157,288 characters.
- ClassKitService and StoreService are ASCII. The other six carry existing non-ASCII characters (box-drawing section rules and so on), so the apply generator transcodes them, as s11-leads-apply\gen.mjs did.

DIGEST CHAIN (155 scripts throughout; one write per file, in the apply order):
| Step | Write | Place digest before -> after |
|---|---|---|
| start | Studio = committed mirror | 3902545831 |
| T1 | MetaHarness | 3902545831 -> 942459578 |
| T2 | WearHarnessMarks | 942459578 -> 57615178 |
| T3 | KitArtHarness | 57615178 -> 4176640549 (end of T, step 0.4) |
| L1 | StatsService | 4176640549 -> 394320796 |
| L2 | ClassKitService | 394320796 -> 2345399499 |
| L3 | StoreService | 2345399499 -> 2516522413 |
| L4 | Theme | 2516522413 -> 311737211 |
| L5 | MetaConfig (L5a + L5b) | 311737211 -> 3719694705 (end of L, step 1) |
- Expected after T: 155 / 4176640549 (3 rows changed). Expected after L: 155 / 3719694705 (8 rows changed).
- Both values are computed two ways and agree: build.mjs, and r2-price1\tools\digest.mjs with the new files swapped in.
- The gate copies' manifests give the same digests: T 4176640549, L1 394320796, L2 2345399499, L3 2516522413, L4 311737211, L 3719694705.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (planned; prepared in newT\ / newL\, not written to Studio):
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4286 -> 4890 lines): T1. The header paragraph, C154_V4 / C154_V3, CHECK_IDS gaining C154 only on a v4 build, C40's stamp check, and the C154 section (helpers, fixtures, five marks, CHECKS.C154, handlers.c154Old). [rewrite, one full-Source write]
- ServerStorage.VoxelTest.WearHarnessMarks (ModuleScript, 910 -> 910 lines): T2. The Schema mark compares the stamp with stats.SCHEMA_VERSION; the OUTFIT_SCHEMA comment and the header line change. [rewrite, one write]
- ServerStorage.VoxelTest.KitArtHarness (ModuleScript, 1539 -> 1539 lines): T3. outfitSchema's `untouched` compares with stats.SCHEMA_VERSION; the OUTFIT_SCHEMA comment changes. [rewrite, one write]
- ServerScriptService.Server.Services.StatsService (ModuleScript, 1311 -> 1341 lines): L1. SCHEMA_VERSION 4, V4_EQUIPPED_SLOTS, MIGRATIONS[3], _Test.MigrateOnly and the header lines. [rewrite, one write]
- ServerScriptService.Server.Services.ClassKitService (ModuleScript, 272 -> 273 lines): L2, comment only. [rewrite, one write]
- ServerScriptService.Server.Services.StoreService (ModuleScript, 289 -> 291 lines): L3, comments only. [rewrite, one write]
- ReplicatedStorage.Shared.Theme (ModuleScript, 2336 -> 2337 lines): L4. KIT_ART_ENABLED and WARDROBE_ENABLED become true, the IS_STUDIO line goes, and the three switch comments change. [rewrite, one write]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3716 -> 3717 lines): L5a, the nine values and the "until K3b" comments; L5b, PricingPlaceholder false. [rewrite, one write]

ITEMS (numbered for the reviewer; each is in diffs\K3b-T-and-L.diff, and exactly in tools\edits.mjs)

#1 [T1] MetaHarness. Five edits, each find matched exactly once:
- T1a: header. A new paragraph before "C50, C51 and C53 judge client state" describes C154, SchemaMarks, the CHECK_IDS condition and c154Old.
- T1b: after `local SNAPSHOT_KEY_PREFIX = "harness_snapshot_"`, a comment plus `local C154_V4 = 4` and `local C154_V3 = 3`.
- T1c: after the Polish block that adds C58-C62:
  `if StatsService.SCHEMA_VERSION >= C154_V4 then table.insert(CHECK_IDS, "C154") end` (three lines, with a comment).
  CHECKS.C154 itself always exists, so `check { id = "C154" }` on v3 answers "C154 needs save format v4 (K3b): SCHEMA_VERSION 3, MigrateOnly nil" with pass false and SchemaMarks 0. It is never counted in ChecksFailed there.
- T1d: C40's `migrated.SchemaVersion ~= 3` becomes `migrated.SchemaVersion ~= StatsService.SCHEMA_VERSION`.
- T1e: the C154 section (590 lines). It goes before "-- Every meta check ends by taking a new baseline (see the header).", so `wrapped` wraps CHECKS.C154 like every other check. Its parts:
  - `_Test` is read through `local T: any = StatsService._Test` with `type(T.MigrateOnly) == "function"`, so T type-checks on v3.
  - A second guard: Theme.KitArt.Enabled must be on, because R4 wears KitArt-only rows.
  - **Fixtures, built at run time by c154Fixtures() in the normal form for the build:**
    - R4:
      - SchemaVersion 4.
      - Owned.Classes { Brawler, Knight }.
      - Owned.Cosmetics: the spec's 11 ids.
      - Equipped: Class Knight, the spec's 8 worn ids, and every other slot "". It is built from the literal 10 Release 1 slots plus the 4 v4 slots, never from Meta.Slots, so it is the same record on the v3 and the v4 build.
      - Gems 123, HubGold 4567, Xp 2000.
      - Receipts { ["C154-R0"] = 1794700000 }, IndexClaimed { Head = 1 }, IndexSeen { Brawler, Knight, Head_AcornCap }.
      - Pity: META.Crates.Order at 0.
      - Season.Id = StatsService.CurrentSeason(). No Lock.
      - Every other v3 field is set to a non-default value (Wins 7, Kills 42, Matches 30, FastestWin { Duels = 905 }, Upgrades { StartBlocks = 2 }, WinBonus.Banked 2, ...), so a step that resets a field to its default would show up as a path.
    - R3v = v3BackOf(R4): stamp 3, with Equipped.Head and Equipped.DropTrail "" (C154_RELEASE1_RESETS). Everything else is kept, the four v4 slots included.
    - R3 = R3v without the four v4 slots.
    - Each mark builds its own fixtures. The _Test hooks deep-copy, and every control deep-copies before it changes anything.
  - **diffPaths(a, b)** returns the sorted leaf paths that differ: added, removed or changed. A leaf is a non-table value or an empty table. A key that is a table on one side lists that table's leaves, plus the key itself unless the other side is nil. So Load's new Lock shows as Lock.At and Lock.JobId, as the spec's Paths mark expects.
  - **The marks.** Each one runs its control first, and passes only when nothing failed and its control failed. The pattern is newMark's, from KitHarness.
    - Step:
      - MigrateOnly(R3) gives exactly { SchemaVersion, Equipped.Aura, Equipped.KillFx, Equipped.Outfit, Equipped.WinFx }, the four at "".
      - MigrateOnly(R3v) gives exactly { SchemaVersion }, stamped 4.
      - A v3 record whose Equipped is the string "C154-not-a-table" comes out with an Equipped of exactly the four "" keys, stamped 4.
      - MigrateOnly(R4) gives [].
      - Control: diffPaths(MigrateOnly(R3v), overwriteStep(R3v)) must be exactly the four slot paths.
    - Fresh:
      - Load(nil, os.time()) gives "ok" and v4. Equipped's keys are exactly Class plus Meta.Slots, every slot "", and Meta.Slots holds the four.
      - Control: the same comparator on a copy without Equipped.WinFx must report exactly "Equipped.WinFx missing".
    - Paths:
      - Load(R3) gives the 5 + Lock.JobId and Lock.At.
      - Merge(R3, { Add Gems 1 }) gives the 5 + Gems, and Gems is +1.
      - Receipt(R3, "C154-R1", { Add Gems 10, Own Cosmetics Cape_Red }) gives "granted" with the 5 + Gems + Owned.Cosmetics.Cape_Red + Receipts.C154-R1, and Gems +10.
      - Replaying C154-R1 gives "already".
      - Control: Receipt(granted, "C154-R2") must give "granted" and a second +10 Gems.
    - Keep:
      - Migrate(R4) gives [].
      - Control: R4 with Outfit set to Outfit_Brawler_ScrappersGi (a real Outfit row that R4 does not own) must give exactly { Equipped.Outfit }, reset to "".
    - Back:
      - Migrate(R3v) against R4 gives exactly { Equipped.DropTrail, Equipped.Head }, stamped 4. The evidence cites c154Old at K3b-0.
      - Control: Migrate(overwriteStep(R3v)) against R4 must give the 2 resets + the 4 slot paths.
  - **Evidence and attributes.**
    - The evidence reads "SchemaMarks 5 of 5; controls=5/5 failed as expected; Step=pass | Fresh=pass | Paths=pass | Keep=pass | Back=pass". A failing mark reads "<Mark>=FAIL <its evidence>". Each mark runs under pcall (c154Safe).
    - SchemaMarks (number 0-5) is written on ServerStorage.VoxelTest (script.Parent), 0 on either refusal. BotHarness writes Check_C154.
  - **handlers.c154Old (a command):**
    - It clears C154Old, then refuses with `{ ok = false, error, version, kitArt }` unless SCHEMA_VERSION == 3 and Theme.KitArt.Enabled == false.
    - It computes diff = diffPaths(R3v, Migrate(R4)).
    - Control: a stand-in that kept the worn hat (R3v with R4's Head) must give exactly { Equipped.Head }.
    - It writes C154Old = (#diff == 0 and flagged) and returns the spec's shape: `{ ok = true, pass, version = 3, kitArt = false, diff, control = { flagged } }`.
  - **Nothing in C154 or c154Old touches a DataStore.** No GetAsync, SetAsync, UpdateAsync or RemoveAsync is added (grep of the diff: none).

#2 [T2] WearHarnessMarks. Three edits:
- `local OUTFIT_SCHEMA = 3 -- decision 1 (recommended v3): Release 2 keeps SCHEMA_VERSION 3` becomes `local OUTFIT_SCHEMA = 3 -- the fixtures' stamp: Release 1 (v3) records; they load at StatsService.SCHEMA_VERSION`.
- `if out.SchemaVersion ~= OUTFIT_SCHEMA then` becomes `if out.SchemaVersion ~= stats.SCHEMA_VERSION then`. `stats` is that function's own `live().StatsService`.
- Header `SchemaVersion 3. Control: a Head id in Outfit` becomes `the server's SCHEMA_VERSION. Control: a Head id in Outfit`.
- OUTFIT_SCHEMA is still used: schemaRecord stamps the fixtures with it.
- MANIFEST_MESHES (read by make_filing --check) is untouched.

#3 [T3] KitArtHarness. Two edits:
- The OUTFIT_SCHEMA comment becomes `-- the fixtures' stamp: Release 1 (v3) records (they load at v4 since K3b, ask 53)`.
- In outfitSchema, `untouched = owned.SchemaVersion == OUTFIT_SCHEMA` / `and unowned.SchemaVersion == OUTFIT_SCHEMA` become `== stats.SCHEMA_VERSION`. These two lines are found together as one find, because "owned.SchemaVersion == OUTFIT_SCHEMA" alone is also a substring of the unowned line.
- The fixtures still stamp OUTFIT_SCHEMA (3).

#4 [L1] StatsService (the v4 step). Seven edits:
- Header: :5 and :25 now read "(SCHEMA_VERSION 4)", in that form, with no "=".
- Header: the Equipped list gains "Outfit, KillFx, Aura, WinFx" after "Eyes".
- Header: after ".DefaultLook).", the spec's MIGRATIONS[3] sentence, wrapped at the header's 80 columns.
- `local SCHEMA_VERSION = 3` becomes `local SCHEMA_VERSION = 4`. It is followed by a two-line comment and `local V4_EQUIPPED_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" }`.
- MIGRATIONS[3] goes after the [2] entry. It is the spec's code byte for byte: it guards a non-table Equipped, fills only where nil from V4_EQUIPPED_SLOTS, stamps `data.SchemaVersion = 4` and returns data. Its comment is wrapped to 100 columns.
- `_Test.MigrateOnly` goes right after Migrate: `assertStudio()`, then `return migrate(deepCopy(record))`.
- The spec's comment lines are kept word for word, except that they are wrapped to 100 columns. StatsService's own comments stay under 93.
- **No comment above the constant has the form `SCHEMA_VERSION = <n>`.**
  - The gate's first match is the constant, 4 (P8).
  - "Version 1 was { SchemaVersion = 1 ..." is CamelCase, and the gate's regex is case-sensitive. The same line is there today, and the gate reads 3.
- **Byte-identical:** defaultProfile, normalize, migrate, MIGRATIONS[0]-[2], FIELDS, PeekLook and lookOf. The L1 diff has no hunk in them.

#5 [L2] ClassKitService, comment only. `player while the rows ship with GemEnabled false; a live server never reads it.` becomes "player even where a row is off (C150's switch; every Kit row is on sale since K3b); a live" / "server never reads it." It is wrapped to the header's 99 columns, so it is now two lines.

#6 [L3] StoreService, comments only:
- `(K3a) the player attribute` becomes `(K3a; since K3b the Bundle row is on sale by itself) the player attribute`, with a line break before "Meta.ClassKits.DevBundleSaleAttribute".
- `(Meta.Workshop, Theme.KitArt on only)` becomes `(Meta.Workshop; Theme.KitArt, on for live servers since K3b)`, and that four-line paragraph is rewrapped to five lines, none past 115 columns (the file's widest). The words are unchanged apart from the replacement.

#7 [L4] Theme:
- `local KIT_ART_ENABLED = IS_STUDIO` becomes `local KIT_ART_ENABLED = true`.
- `local WARDROBE_ENABLED = IS_STUDIO` becomes `local WARDROBE_ENABLED = true`.
- `local IS_STUDIO = game:GetService("RunService"):IsStudio()` is deleted (D4). Nothing else in Theme read it: before the change it occurred exactly 3 times in Theme, its own line and the two switch lines.
- The comments: the round-switch comment is the spec's text. The KitArt comment says "On for live servers since K3b (the Release 2 publish), as Gate C did the three above" and ends "Saves are not affected (StatsService v4 keeps the Equipped slots either way)." The Wardrobe comment says "On for live servers since K3b, with KIT_ART_ENABLED".
- **Unchanged:** VOXEL3D_ENABLED, CUTSCENE_ENABLED and POLISH_ENABLED (`= true`), the Polish, KitArt and Wardrobe Enabled rows, and all of Fx.Cos.
- No comment contains "IS_STUDIO" (P7 counts it at 0).

#8 [L5a] MetaConfig, the nine values and the comments:
- `GemEnabled = false,` becomes `GemEnabled = true,` in each of the 8 ClassKit_<Class> blocks. Each is found by the block's own OwnedFlag + GemPrice + GemEnabled lines, so every find is unique.
- In the Bundle_Champion block only, `Enabled = false,` becomes `Enabled = true,` (found as Gems 250 + Enabled + ProductId 3730470072).
- Comments: header :15-16 and :20; SLOTS :174-175 (v4 and MIGRATIONS[3] replace "v3 recommended"); Kits :893-894; Bundle :1026-1028 ("its real id stays, so a pending receipt always finds this row (ByProductId)" is kept); :1977; :2119-2120; :2160-2161; :2248; :2404.
- Afterwards `until K3b` occurs 0 times (8 before).
- **Untouched:**
  - every `GemPrice = 220,` (8);
  - every Kit's `Enabled = false,` and no Kit ProductId;
  - the Bundle row's Gems 250, Desc, ProductId 3730470072 and PreviewRobux 199;
  - the Starter row (Gems 100, its Desc, ProductId 3727584925);
  - the R2_PRICING code;
  - every `Placeholder = true,` row (9 before, 9 after: Rewards, Progression and the rest);
  - every Gold value.

#9 [L5b] MetaConfig PricingPlaceholder (Aiden 2026-11-20, ask 18 resolved, "Keep today's (Recommended)"):
- `PricingPlaceholder = true,` (MetaConfig :196) becomes `PricingPlaceholder = false,`.
- One comment line goes above it: `-- Aiden kept today's Gold rewards and prices (2026-11-20, ask 18): no Studio "Test prices" note (MetaUI).`
- Its only reader is MetaUI :729, `META.ShowTestPriceFooter and META.PricingPlaceholder`, where ShowTestPriceFooter = IS_STUDIO. So it changes only Studio: the "Test prices" note no longer shows when a hub panel opens.
- Nothing else reads TestPricesNote: grep of src-mirror, world, tools and ui finds MetaUI's three setVisible lines and the two ui/ builder chunks, and no harness or probe.
- It is in the same write as #8.

#10 [L6, repo only, not in the place; the Game Master commits it with the L mirror] in repoL6\:
- world/48_kit_verify.luau (43330 / 2466941369 -> 43370 / 3835071861):
  - `local FINAL = true`;
  - `local EXPECT_RELEASE2 = true`;
  - E2's `counts.isStudio == 1` becomes `counts.isStudio == (if EXPECT_RELEASE2 then 0 else 1)`, with StyLua's one-operand-per-line wrap.
- world/47v_wardrobe_verify.luau (19430 / 1931545484 -> 19429 / 1146774785): `local EXPECT_RELEASE2 = true`.
- StyLua --check is clean on both.
- On the newL Theme, E2 counts [isStudio 0, switch 1, otherSwitch 0, row 1] pass, and W3 [switch 1, row 1] passes (preflight rows X4 and X5).
- E2's control stays live: the wrong-switch copy has no `= true` line, so it is flagged.

#11 [repo follow-up, Game Master] art/kit/fx/f2/ladder-checks.json records Theme's sha1, so `make_fx_ladder.py --check` will differ after the L mirror until it is refreshed, as after every Theme change.
- I ran it in a scratch copy (ladder\voxelwars: tools\kit, art\kit\fx\*.json, world 43f/43g/48, the f2 spec).
  - Control: with today's Theme it reports "check ok".
  - With the newL Theme it reproduces 200 of 200 rows, every summary PASS. The only diff against the committed json is line 15, the Theme sha1: 924783e48472f2df5961694c7e2e0265bcd4a362 -> 5e33909b2b9a596b77d3a499ffd11326ec7c3d0d.
- make_filing --check is unaffected: Theme's HingeTolerance and WearHarnessMarks' MANIFEST_MESHES are untouched.

APPLY PLAN (steps 0.4 and 1; for the applier, not done here)
- **Method for every write:** a full-Source replacement with the reviewed newT\ or newL\ file, byte-exact.
  - Use the guarded part writer of s11-leads-apply / r2-price-apply:
    - parts of about 22,000 bytes, ASCII-transcoded, each checked on arrival by bytes and djb2;
    - before any write, check the target's current bytes/djb2 and the place digest;
    - after the write, read it back by bytes/djb2 and check the post digest.
  - Expected parts at 22,000: MetaHarness 8, MetaConfig 6, Theme 5, KitArtHarness 3, StatsService 2, WearHarnessMarks 2, ClassKitService 1, StoreService 1.
  - Locate nothing by line number. Check by `.Source` text, never by an Edit-mode require.
- **Equivalent find/replace form (the cross-check):** tools\edits.mjs holds every edit as an exact find/replace string. build.mjs applies them to orig (T) and then to newT (L), asserts each find occurs exactly once at its turn, and its output is the newT\ / newL\ files above. So a plain-find apply of the same strings in the same order gives the same bytes. Counts: MetaHarness 5, WearHarnessMarks 3, KitArtHarness 2, StatsService 7, ClassKitService 1, StoreService 2, Theme 1, MetaConfig 20.
- **Step 0.4, T (publish-safe: ServerStorage.VoxelTest loads only under `if Config.IsStudio`, Main :222-224):**
  | # | Write | before -> after (bytes / djb2) | place digest |
  |---|---|---|---|
  | T1 | ServerStorage.VoxelTest.MetaHarness | 137394 / 3999203366 -> 158027 / 65626952 | 3902545831 -> 942459578 |
  | T2 | ServerStorage.VoxelTest.WearHarnessMarks | 32042 / 3736562229 -> 32085 / 2199169854 | 942459578 -> 57615178 |
  | T3 | ServerStorage.VoxelTest.KitArtHarness | 52078 / 164258829 -> 52103 / 3689983399 | 57615178 -> 4176640549 |
  Then the Game Master mirrors and gates: 0 findings, schema v3 ac396a5502ad4479, digest 4176640549.
- **Step 1, L, in this order, under DevPlayLock "k3b-apply <os.time()>", in one sitting.** Every state between two writes is gate-clean (see GATE RESULT):
  | # | Write | before -> after (bytes / djb2) | place digest | state if published here |
  |---|---|---|---|---|
  | L1 | ServerScriptService.Server.Services.StatsService | 40407 / 1721791440 -> 41693 / 3849873045 | 4176640549 -> 394320796 | v4 with Release 2 off on live: MIGRATIONS[3] adds "" keys that a 10-slot normalize ignores. Data-safe |
  | L2 | ServerScriptService.Server.Services.ClassKitService | 9177 / 2058063052 -> 9212 / 1647312000 | 394320796 -> 2345399499 | comment only |
  | L3 | ServerScriptService.Server.Services.StoreService | 10054 / 1614461467 -> 10126 / 1276912941 | 2345399499 -> 2516522413 | comment only |
  | L4 | ReplicatedStorage.Shared.Theme | 90770 / 2264698217 -> 90857 / 437820519 | 2516522413 -> 311737211 | Release 2 surfaces on (KitArt, Wardrobe, and under KitArt the Slice 10-12 rows, the Workshop and Starter 120). No Kit or Bundle on sale. Studio unchanged, since both lines were already true there |
  | L5 | ReplicatedStorage.Shared.MetaConfig (L5a + L5b) | 130106 / 470334731 -> 130178 / 502287948 | 311737211 -> 3719694705 | the full release state; P1-P10 hold |
- **Rows are switched on only at L5, after Theme, so the "rows on, art off" state cannot exist in this order.**
- **On a Team Create drop:** write nothing, re-list the studio_id, re-check every hash against the tables above, and resume at the first file that differs.

ROLLBACK TABLE (reverse order; each step writes the named file back to its previous bytes, from newT\ for L and from orig\ for T, the same way)
| Undo | Write back | bytes / djb2 after the undo | place digest after the undo |
|---|---|---|---|
| L5 | MetaConfig -> newT (= orig) | 130106 / 470334731 | 311737211 |
| L4 | Theme -> orig | 90770 / 2264698217 | 2516522413 |
| L3 | StoreService -> orig | 10054 / 1614461467 | 2345399499 |
| L2 | ClassKitService -> orig | 9177 / 2058063052 | 394320796 |
| L1 | StatsService -> orig | 40407 / 1721791440 | 4176640549 (= after T) |
| T3 | KitArtHarness -> orig | 52078 / 164258829 | 57615178 |
| T2 | WearHarnessMarks -> orig | 32042 / 3736562229 | 942459578 |
| T1 | MetaHarness -> orig | 137394 / 3999203366 | 3902545831 (= start) |
- In reverse order, the rows go off before the art (L5 before L4), so every partial rollback is also a safe state.
- Undoing L5 and L4 while keeping L1 is the addendum's "switch-off build" alternative. It keeps the stamp at 4, and the gate stays clean (v4 with its migration).
- Undoing L1 puts StatsService back byte-identical to the v3 snapshot (ac396a5502ad4479): no S2, and records already at v4 load as case (b).
  - In Studio, KitArt is still on, so nothing resets there.
  - Once a v4 snapshot exists, this is R2-SCHEMA-DOWNGRADE: "gate clean" proves nothing there.
- Undoing T on v4 code is harmless, but the old C40, C152 and c114Kit expect stamp 3 and would fail on v4. So undo T only after L1 is undone.

REMOTES:
- None (no remote added, changed or handled; remote-audit handlers 28, callers 55, the same before and after)

INTERFACE CONTRACT:
- Attributes:
  - SchemaMarks (number, 0-5) on ServerStorage.VoxelTest: set by MetaHarness CHECKS.C154; read by the Part B proof chunk and the Game Master.
  - C154Old (boolean, nil until a reading completes) on ServerStorage.VoxelTest: set by MetaHarness handlers.c154Old; read by the Part A proof chunk.
  - Check_C154 (boolean): set by BotHarness handlers.check, which is unchanged.
- Config keys (value changes only, no new row):
  - MetaConfig Products.Packs.ClassKit_<Brawler|Builder|Miner|Scout|Knight|Forager|Medic|Tank>.GemEnabled = true;
  - Products.Packs.Bundle_Champion.Enabled = true;
  - Meta.PricingPlaceholder = false;
  - Theme KIT_ART_ENABLED = true and WARDROBE_ENABLED = true.
  - StatsService SCHEMA_VERSION = 4 and V4_EQUIPPED_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" }, a frozen schema constant, not a tunable.
- Authority: unchanged.
  - One ProcessReceipt (ReceiptService :82, untouched). Nothing on PromptProductPurchaseFinished.
  - PolicyGate untouched. Kits are Gems only through ClassKit_Buy (server). The Bundle is granted only in ProcessReceipt with the ledger.
  - The client still sends only keys and indexes.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau. This is relative to T-Interactive/games/voxelwars, the game folder this mirror-gate reads, and voxelwars/foreman.json `dataSchemaFile` already names it, so nothing changes there. SCHEMA_VERSION goes 3 -> 4 at L1 with MIGRATIONS[3] (Aiden's ask 53).

FIXES APPLIED:
- N/A (offline prep; items #1-#11 above are prepared, none applied)

GATE RESULT (on copies; `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratch>\k3b\gate-copy\<state>`)
- **Each copy** holds the committed voxelwars content\, releases\ (the v3 snapshot ac396a5502ad4479, stage v447), src-mirror\, foreman.json, selene.toml and stylua.toml. The state's files are put in, and their manifest rows set to the new bytes, hash and lines. Every row of each copy's manifest equals the file beside it.
- **Results:**
  | State | Exit | Findings | schema-guard | Digest |
  |---|---|---|---|---|
  | T (schema still 3) | 0 | 0, MIRROR GATE PASSED, 155 scripts | version 3, hash ac396a5502ad4479 = the snapshot's | 4176640549 |
  | L1, L2, L3, L4 (each mid-apply state) | 0 | 0, PASSED | version 4, hash b9bec3aff5c16421, previous v3 | 394320796, 2345399499, 2516522413, 311737211 |
  | L (all of T and L) | 0 | 0, PASSED | version 4, hash b9bec3aff5c16421, previous v3 | 3719694705 |
  - remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0, blocking 0.
  - In the L states, S2 stays quiet (4 ≠ 3) and S3 finds the `[3] = function` entry in the MIGRATIONS table, as the addendum's schema-guard section says.
- **Controls (copies deleted afterwards; gate-control-output.txt):**
  - A: L with MIGRATIONS[3] present only inside a comment gives S3 CRIT, exit 2.
  - B: L with `-- was SCHEMA_VERSION = 3 before K3b` above the constant gives S2 CRIT. The gate read version 3.
  - C: T with MigrateOnly added to the v3 StatsService gives S2 CRIT. This is D2's reason for keeping MigrateOnly in L.
- **Repo check:** `git status --porcelain` printed nothing before and after every run. Each gate wrote its last-gate.json inside its own copy.
- **Selene 0.29.0** (voxelwars selene.toml, std roblox): 0 errors, 0 warnings, 0 parse errors on orig\, newT\ and newL\. The control file gives 1 error (undefined_variable) and 1 warning, so the lint is live.
- **Main-chunk locals** (Luau refuses a function with more than 200 live locals): the new MetaHarness has 222 main-chunk local names.
  - Of those, 75 are literal constants that Luau folds away (optimization 1, debug ≤ 1), so at most 147 take a slot (tools\locals.mjs).
  - Studio already compiles TrainingHarness (226 names) and CutsceneProbe (223), and the live client compiles MetaUI (224). So Studio and live fold constants, and 147 is far under 200.

PREFLIGHT TEXT ASSERTIONS (tools\preflight.mjs; JS multiline regexes on the raw text; blocks from `^\t+<Key> = \{$` to the first `^\t+\},$`)
- **Release set on newL: ALL PASS** (22 rows).
  - P1: GemEnabled true 8. P2: false 0. P3: GemPrice 220 8.
  - P4: each of the 8 Kit blocks has Enabled false 1, true 0, ProductId 0, GemEnabled true 1, GemPrice 220 1.
  - P5: Bundle Enabled true 1, false 0, ProductId 3730470072 1, Gems 250 1, Desc 1.
  - P6: starter.Gems 120 and its Desc inside the `if Theme.KitArt.Enabled then` after `-- R2_PRICING`. The Starter row has Gems 100 1 and ProductId 3727584925 1.
  - P7: KIT_ART true 1, WARDROBE true 1, IS_STUDIO 0, the three round switches true 3.
  - P8: the gate's first SCHEMA_VERSION = 4; `^local SCHEMA_VERSION = 4$` 1.
  - P9, with comments stripped as the gate strips them: one `[3] = function` in MIGRATIONS whose body holds `data.SchemaVersion = 4` and `if equipped[slot] == nil then`; the V4_EQUIPPED_SLOTS line 1; MigrateOnly 1, followed by `assertStudio()`.
  - P10: gate-copy\L last-gate.json has blocking 0 and findings [].
  - Extra rows: X1, `until K3b` 0. X2, PricingPlaceholder false 1 / true 0. X3, `Placeholder = true,` lines 9 = orig. X4/X5, world/48 E2 and 47v W3 counts with EXPECT_RELEASE2 true.
- **"Before K3b" opposite set on newT (= the live-path code today): ALL PASS** (22 rows): P1/P2 reversed (0 / 8), P5 with Enabled false, P7 with both lines `= IS_STUDIO` and the IS_STUDIO line once, P8 = 3 and no `[3]` entry, P3, P6 and the rest of P5 as in the release set, X1 8, X2 reversed.
- **P11** (world/48 and 47v run as Edit chunks) is the Game Master's Studio run after L6. Its static half is X4 and X5.

EMULATION (tools\emulate.mjs; a line-for-line JS port of the newL StatsService pure paths and the newT C154 section, with the mirror's MetaConfig facts; emulation.txt)
- **v3, KitArt off** (K3b-0's live-parity boot, after T):
  - c154Old gives `{"ok":true,"pass":true,"version":3,"kitArt":false,"diff":[],"control":{"flagged":true}}`.
  - C154 gives pass false, "C154 needs save format v4 (K3b): SCHEMA_VERSION 3, MigrateOnly nil", SchemaMarks 0.
  - C21 gives "migrate cases failed=[] of 5". C40's migrate case gives schema 3, ok. outfitSchema gives untouched true.
- **v3, KitArt on** (Studio today, after T): c154Old refuses, and outfitSchema gives the on state (untouched false), as c114Kit reads it today.
- **v4, KitArt on** (after L):
  - C154 gives pass true, "SchemaMarks 5 of 5; controls=5/5 failed as expected; Step=pass | Fresh=pass | Paths=pass | Keep=pass | Back=pass".
  - The paths: Load 7, Merge 6, Receipt 8, replay "already", Back [Equipped.DropTrail, Equipped.Head].
  - c154Old refuses. C21 passes. C40 gives schema 4, ok. outfitSchema gives version 4, owned kept, unowned "", untouched false.
- **Negative control:** a v4 build whose MIGRATIONS[3] overwrites the four slots gives C154 false, SchemaMarks 3 of 5 (Step and Back FAIL).
- **This is an emulation.** The proof is the Studio runs: A5 (c154Old) and B3 (C154).

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Not applied (offline prep). Offline: all 8 new files start with `--!strict`, end with their `return <Module>` and a final LF, are LF-only with no BOM, and their bytes, djb2 and lines are in FILES. The applier reads each write back against those numbers.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 on every copy (handlers 28, callers 55)
- [x] Purchase-finished handlers are UI-only (R2): none touched. ProcessReceipt assignments in place: 1 (ReceiptService :82, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no remote handler touched. handlers.c154Old is a Studio-only HarnessCall command, behind BotHarness's assertStudio.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): no DataStore call added or changed (exploit-lint 0); C154 and c154Old are pure transforms. SCHEMA_VERSION = 4 after L1 (3 until then).
- [x] No magic numbers outside Balance: the new values are config rows (MetaConfig, Theme) and one frozen schema constant. The harness's numbers are named test fixture values. No loadstring (E3); no permission flag false (E2).
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created. The one Studio call was list_roblox_studios (read-only). The digest chunk was not run because Studio was in Play.
- [ ] get_console_output clean
  No Studio session of mine. Offline lint instead: StyLua clean; Selene 0/0/0 with a live control; mirror-gate PASS on 6 states with 3 live controls.
- [x] Digest self-check: 3902545831 reproduced from the manifest by two independent calculators before computing 4176640549 (after T) and 3719694705 (after L)
- [x] Preflight P1-P10 (release set on newL, opposite set on newT): all pass; the C154 emulation as listed

ISSUES:
#1 [LOW]: Studio was in a play session when I listed it
Location: Studio 0623995e-595d-4355-86ee-7c6ae74ca8c4, about 02:37Z (21:37 local)
Expected: Edit, DevPlayLock nil (the 21:13Z reading)   Actual: mode Play, DataModels Client and Server, Client focused
Impact: none for this prep. The starting digest of the apply is unconfirmed since 21:13Z.
Fix: Game Master — before step 0.4, confirm Edit, DevPlayLock and 155 / 3902545831 in Edit. If any hash differs, the prep restarts from the new mirror (build.mjs refuses any other base).

#2 [LOW]: the addendum's Theme line numbers are one line off the mirror
Location: roblox-architect-k3b-addendum.md L4 (":15-16", ":21-23", ":26-27") against src-mirror Theme :14-15, :21-23, :26-27
Expected: matching line numbers   Actual: the round-switch comment is at :14-15
Impact: none. Every edit is found by string.
Fix: none needed. Noted so the reviewer does not look for a missing line.

#3 [LOW]: spec comment lines wrapped narrower
Location: newL StatsService (L1e, L1f, L1g comments); ClassKitService and StoreService headers
Expected: the spec's comment text   Actual: the same words, wrapped to 100 columns in StatsService and to each header's existing width elsewhere
Impact: none (comments only; P8/P9 and the gate read no comment). The review diff shows the wrap.
Fix: none, unless the reviewer wants the spec's line breaks.

WAITING ON AIDEN:
- None. The spec's four asks (the K3b-0 session, the save after L, the proof-chain PC time, and the live_publish text) are already the Game Master's. ask 18's Gold part is resolved (2026-11-20). The schema change is ask 53, applied exactly. Nothing here suggests live v620 is exploitable.

TOTAL: 8 scripts, 15298 lines after L (MetaHarness 4890, WearHarnessMarks 910, KitArtHarness 1539, StatsService 1341, ClassKitService 273, StoreService 291, Theme 2337, MetaConfig 3717); prepared offline, nothing applied
READY FOR REVIEW
