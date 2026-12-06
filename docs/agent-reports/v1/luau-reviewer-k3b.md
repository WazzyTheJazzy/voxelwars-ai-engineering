=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, K3b step 0.3 review (before any apply)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-k3b.md (returned only. I wrote nothing to the repo; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md (read in full, 679 lines)
Task: offline review of the whole prepared K3b diff (T: MetaHarness, WearHarnessMarks, KitArtHarness; L1-L5: StatsService v4, ClassKitService, StoreService, Theme, MetaConfig incl. L5b PricingPlaceholder) and L6 (world/48, 47v), before any apply
Scope: MEDIUM, at HIGH risk (save-format change plus the live switch-on). 8 changed scripts reviewed hunk by hunk from my own `diff -u` (734 changed lines; the prep's K3b-T-and-L.diff has the identical +/- line set). The C154 section (590 lines), ClassKitService (273), ReceiptService (85) and StatsService :1-680 and :1205-1275 were read in full. 14 integration points checked: MetaUI:729, BotHarness Extend/check/invoke, Main.server:222-224, StoreService prompt path :30-289, KitHarness:316, LootHarness:1433, the WearHarnessMarks Schema mark, KitArtHarness outfitSchema, schema-guard.mjs, foreman runGates and mirror-gate, lint.mjs, world/48 E2, world/47v W3, and state.json ask 18. Out of scope: the six R2-K3B-COMMENTS files (D7) and Release 2 content already reviewed in its slices.
Completeness: every hunk read. The unchanged regions are proven byte-identical to the committed mirror by diff and were not re-read. There are no unread hunks.
Play session: none. get_studio_state shows Edit only, and I made no other Studio call.
Inputs note: the prompt had no `Foreman findings:` line. Following the Task, the findings below come from my own mirror-gate runs on gate copies I built.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED on every one of my copies (T, L1, L2, L3, L4, L), plus a live control
- Copies: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k3b-review\gate\<state>. Each holds foreman.json, selene.toml, stylua.toml, content\, releases\ (v3 snapshot ac396a5502ad4479) and src-mirror\ from the repo. The state's files are swapped in, and their manifest rows are set to the new bytes, djb2 and lines. All 155 rows match the files beside them (0 mismatches).
- T (`node T-Interactive/pipeline/foreman.mjs mirror-gate <copy>\T`): exit 0. remote-audit 0 (handlers 28, callers 55), exploit-lint 0, content-lint 0, schema-guard 0 {version 3, hash ac396a5502ad4479 = previous}, selene 0 (exit 0), stylua 0 (dirty 0). "MIRROR GATE PASSED — 155 mirrored script(s)".
- L: exit 0, every gate 0. schema-guard {version 4, hash b9bec3aff5c16421, previous version 3 / ac396a5502ad4479}. S2 is quiet (4 ≠ 3), and S3 is satisfied because hasMigrationFrom(3) finds the `[3] = function` entry in MIGRATIONS. "MIRROR GATE PASSED — 155".
- L1, L2, L3, L4 (each mid-apply state): exit 0, 0 findings, schema-guard v4 / b9bec3aff5c16421 against previous v3.
- Control (copy Lctl, `-- was SCHEMA_VERSION = 3` added above the constant): exit 2, [CRIT] S2, gate read version 3. So the gate reads my copies and is live.
- `git status --porcelain` in the repo was empty before and after all my runs.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: MetaConfig's PRICING header contradicts PricingPlaceholder = false
Location: ReplicatedStorage.Shared.MetaConfig:9-13 (newL; mirror: src-mirror/ReplicatedStorage/Shared/MetaConfig.luau:9-13)
Expected: after ask 18 (Gold, 2026-11-20) and ask 67 (odds and refunds), the header says those rows are kept as Aiden confirmed them.   Actual: it still says the `Placeholder = true` rows hold numbers "he has not confirmed", right above `PricingPlaceholder = false`.
Impact: none at run time. No code reads the row `Placeholder` flags, and the only PricingPlaceholder reader is MetaUI:729. A future reader is misled.
Fix: luau-scripter — reword the header at MetaConfig's next touch (with R2-K3B-COMMENTS). Do not rebuild the reviewed L5 for this: it would move the L5 digest (311737211 -> 3719694705). Leave the 9 row flags alone, because LootHarness carries frozen crate rows with `Placeholder = true`.
Current code:
```lua
	PRICING (Aiden, 2026-10-29): the Gem packs and the Gem prices (Tank 500,
	Gem Chest 100, store offers 150-300) are set. Rows still flagged
	Placeholder = true hold Gold prices, odds, refunds or rewards he has not
	confirmed (a row's flag covers all of its numbers). A zero ProductId is
	never written.
```
Replacement code (complete block, paste as-is):
```lua
	PRICING (Aiden, 2026-10-29): the Gem packs and the Gem prices (Tank 500,
	Gem Chest 100, store offers 150-300) are set. The rows still flagged
	Placeholder = true hold the Gold prices, odds, refunds and rewards Aiden kept
	as they are (odds and refunds 2026-11-16, ask 67; Gold 2026-11-20, ask 18,
	to revisit with play data), so Meta.PricingPlaceholder is false. A row's flag
	covers all of its numbers. A zero ProductId is never written.
```
(Game Master doc note, not code: architecture-hub.md:357 still lists PricingPlaceholder's value as true.)

REVIEWER FOCUS LIST (addendum, step 0.3)
1. PASS. MIGRATIONS[3] (newL StatsService:241-257) guards a non-table Equipped. It fills only where nil, from the literal V4_EQUIPPED_SLOTS (:61, the exact names MetaConfig :177-180 inserts), stamps 4 and returns data, and it matches the spec byte for byte. The diff has no hunk in defaultProfile, normalize, migrate, MIGRATIONS[0]-[2], FIELDS, PeekLook or lookOf (code-only compare: the only code lines added are the constant, the V4 list, the [3] entry and MigrateOnly).
2. PASS. The only `SCHEMA_VERSION\s*=\s*\d+` match is `local SCHEMA_VERSION = 4` at :58. Header :5 and :25 read "(SCHEMA_VERSION 4)". "SchemaVersion = 1" (:34) is CamelCase and the gate's regex is case-sensitive, as today. sha256-16 is b9bec3aff5c16421.
3. PASS. `MigrateOnly` (:1221-1224) calls `assertStudio()` (Config.IsStudio), then `return migrate(deepCopy(record))`.
4. PASS (my own preflight script, written from the spec text). P1 GemEnabled true 8, P2 false 0, P3 GemPrice 220 8. P4: each of the 8 Kit blocks has Enabled false 1, true 0, ProductId 0, GemEnabled true 1, GemPrice 220 1. P5: Bundle Enabled true 1, false 0, ProductId 3730470072 1, Gems 250 1, Desc 1, PreviewRobux 199 1. P6: starter.Gems 120 and its Desc inside the R2_PRICING `if`; the Starter row keeps Gems 100 and ProductId 3727584925. Across the file, `Enabled = false,` lines go 9 -> 8 (only the Bundle). The opposite set holds on newT and orig.
5. PASS. Both lines are true, IS_STUDIO occurs 0 times (3 in orig: its line plus the two switch lines), and it is a local, so nothing else could read it. VOXEL3D, CUTSCENE and POLISH stay true (3). Selene is clean.
6. PASS. With comments stripped, ClassKitService and StoreService are code-identical to orig.
7. PASS. T is version-agnostic: C40 :1646, WearHarnessMarks :660 and KitArtHarness :1397-1398 compare with SCHEMA_VERSION, and CHECK_IDS gains C154 only when SCHEMA_VERSION >= 4. The controls are real and c154Old is guarded. Proven by running the real code (below): on an overwrite-MIGRATIONS[3] build, C154 falls to 3/5 (Step and Back FAIL); c154Old refuses on v4 and on v3 with KitArt on.
8. PASS. See KID SAFETY.
9. PASS. `until K3b` occurs 0 times in MetaConfig (8 before). No stale switch-on phrase is left in the five L files.

DEVIATION #9 [L5b] PricingPlaceholder true -> false: ACCEPTED
- It is Aiden's decision. state.json ask 18 "resolved" (2026-11-20) says "the Studio-only Test prices note (MetaConfig PricingPlaceholder) comes off in the K3b change".
- Its only reader is MetaUI:729, `META.ShowTestPriceFooter and META.PricingPlaceholder`, with ShowTestPriceFooter = IS_STUDIO (MetaConfig :1574). Nothing else reads it in src-mirror, world, tools, ui, content, pipeline or scripts. TestPricesNote is touched only by MetaUI :647, :728 and :2866 and by the ui/02 and ui/20 builder chunks.
- The real MetaConfig run shows the footer false on live before and after (ShowTestPriceFooter false), and false in Studio after (it was true). Live behaviour is unchanged.
- It is in the same write as the nine rows, so it cannot create a mixed state of its own.

DIGESTS (my own calculator from the committed manifest; every manifest row was checked against its file first: 155 rows, 0 mismatches)
- Base: 3902545831 (matches the Game Master's Studio reading).
- T1 3902545831 -> 942459578; T2 -> 57615178; T3 -> 4176640549 (after T).
- L1 -> 394320796; L2 -> 2345399499; L3 -> 2516522413; L4 -> 311737211; L5 -> 3719694705 (after L).
- Every file's bytes, djb2 and lines equal the prep's FILES table (for example StatsService 41693 / 3849873045 / 1341, MetaConfig 130178 / 502287948 / 3717).
- The prep's tools\edits.mjs, applied with my own plain-find loop, reproduces newT and newL exactly, and every find occurs once.

REAL-CODE RUN (luau.exe 0.747, the Game Master's verified release binary; no Studio and no DataStore)
- What ran: the real orig and newL Theme, MetaConfig and StatsService, the real Progression, and the real newT C154 section, loaded under Roblox stubs.
- The worlds: K3B, live parity (orig code with step A2's Theme edit), Studio-v3, overwrite control, live v620, live L1, live L4 and live L.
- Output: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k3b-review\run\c154run-output.txt
- Results:
  - K3B: C154 passes with SchemaMarks 5, evidence "SchemaMarks 5 of 5; controls=5/5 failed as expected; Step=pass | Fresh=pass | Paths=pass | Keep=pass | Back=pass". c154Old refuses (version 4).
  - Live parity: c154Old returns {ok=true, pass=true, version=3, kitArt=false, diff={}, control={flagged=true}} and C154Old is true, exactly A5's expectation. C154 refuses with "SCHEMA_VERSION 3, MigrateOnly nil" and SchemaMarks 0.
  - Overwrite control: C154 fails, 3 of 5.
  - c114Kit outfitSchema: parity v3 owned/unowned kept, untouched true. K3B v4 owned kept, unowned "", untouched false.
- Data safety along the real code paths:
  - (a) v3 record on K3B or live L: exactly SchemaVersion plus Equipped.Outfit, KillFx, Aura and WinFx change.
  - (b) A v4 record on v620 gives exactly R3v. Back on K3B, only Equipped.Head and Equipped.DropTrail differ from R4. A v620 save over v4 (+25 Gold, Title "") reloaded on K3B shows only those changes, the two resets and the Lock. A v620 Bundle receipt over a v4 record is granted (Gems, the hat, the cape and the flag, ledger written); the four v4 slots are kept; replaying the same purchase id answers "already" on both builds.
  - (d) A fresh player gets v4 with 15 Equipped keys on K3B and v3 with 11 on v620; the v620 one gains the four "" slots plus the stamp on K3B.
  - The step is idempotent. A non-table Equipped, v2 and v0 records all climb to v4 with nothing lost. A Studio v3 record that already holds the four keeps them all.

MID-APPLY PUBLISH SAFETY (an Alt+P can land on any saved state)
- T1-T3: safe. Only ServerStorage.VoxelTest changes, and Main requires it only under `if Config.IsStudio` (Main.server:222-224). Gate T passes.
- K3b-0 parity session: Theme A2 is the same Theme v620 already reads.
- L1: safe. A live L1 server writes v4 while KitArt is off; the four "" slots are ignored. Nothing goes on sale (Kits 0/8, Bundle off). A rollback to v620 changes only the stamp. Gate L1 passes.
- L2-L3: comment only.
- L4: safe. On live, the Release 2 surfaces are on, the Kits (0/8 on Gems, 0 on Robux) and the Bundle are not on sale, and the Starter pays 120 (it understates nothing a server grants).
- L5: the full release state. Kits 8/8 on Gems, 0 on Robux, the Bundle on sale, ByProductId[3730470072] present in every state, so a pending receipt is always found.
- The unsafe "rows on, art off" state cannot occur in the apply order or in the reverse undo order.
- MetaHarness compile limit. newT exceeds 200 main-chunk locals only at -O0 ("Out of local registers ... c154Path"). It compiles at -O1 and -O2 at every debug level. TrainingHarness, CutsceneProbe and the live MetaUI fail at -O0 the same way and run today, so Studio and live compile at -O1 or above. Live-local headroom at -O1 is now 62 (was 88). Not an issue, but larger new checks belong in their own module.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (CommitReceipt plus the ledger, untouched). The Bundle is granted there through ByProductId; Kits are Gems only through ClassKit_Buy (rate limiter guard, IsId, a Kit row, GemRefusal owned/classfirst/disabled/funds, the price from the server row).
- ProcessReceipt count: 1, at ReceiptService:82.
- PolicyService: PolicyGate is untouched by the diff. The Slice 12 chest pools and the Workshop go live through Theme.KitArt as already reviewed; both chests close where PolicyService restricts or has not answered. Covered by C135 in the reruns.
- Free text between players: none. The diff adds no Instance.new, no TextBox and no remote; scripts reference no "TextBox".
- Client-supplied amount/reward/position/outcome: none. ClassKit_Buy and Store_PromptProduct take a key only; the diff adds no handler. Nothing runs on PromptProductPurchaseFinished.

VERIFIED CORRECT:
- Security: no remote added or changed (remote-audit 28/55 before and after). handlers.c154Old is reachable only through BotHarness invoke (assertStudio). C154 and c154Old call only _Test transforms on deep copies, and the diff adds no DataStore call.
- Data: the v4 step and the four cases (a)-(d) were proven on the real code. The addendum's data-safety argument holds: v3 servers reading v4 records keep every owned id, currency, receipt, the Index entries and the four v4 slots, and reset only the worn KitArt-only Head and DropTrail.
- Memory and lifecycle: no connection added. C154 writes only the SchemaMarks and C154Old attributes on ServerStorage.VoxelTest (play session only).
- Cross-system: StatsService.SCHEMA_VERSION is exported (:131). `stats` is in scope in both T functions. The fixture ids exist in the right slots (Title_Squire :1747, Cape_Champion :1966 and the Outfit rows are base rows; Head_AcornCap :2125 and the Slice 11 effect rows are KitArt-only). WinBonusBankCap is 3, ReceiptLedgerMax 200, DefaultClass Brawler (all owned or within range in R4).
- Conventions: all 8 files are LF only, no BOM, `--!strict` on line 1, the module return last, StyLua and Selene clean. luau-analyze 0.747 finds 0 new messages in 7 files. MetaHarness gets +5, all of a kind the committed file already shows: unresolved require types, the `script` global, and the handler return-shape message already on 10 existing handlers.
- L6: world/48 FINAL and EXPECT_RELEASE2 true; E2 isStudio == 0 when EXPECT_RELEASE2, and its wrong-switch control stays live. world/47v EXPECT_RELEASE2 true. The orig copies equal the repo files.
- Not confirmed:
  - The Studio runs are the proof: A5 (c154Old), A6 (c114Kit off readings) and B3 (C154); my run used stubs.
  - The start digest 3902545831 at step 0.4. Studio is in Edit, but I did not read the digest.
  - Roblox compiling at -O1 or above is inferred from scripts that already run.
  - The Theme round-switch comment is conservative about CUTSCENE, which does not feed KitArt. Harmless.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (#1 is LOW, applied at MetaConfig's next touch, not in this apply)

VERDICT: PASS
