=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b steps 8-9: the one-chunk clean-up, then the read-only preflight
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704); re-listed first: same id, Edit, universe 10773531246, PlaceVersion 666
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-preflight.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md ("Preflight text assertions (deliverable 4: all or none)", P1-P11 and the standard items; Build Order steps 8-9); Release 1 equivalent: reports/v1/release-board/README.md and the state.json entry of 2026-11-10
Mode: B targeted fixes (operational: the step 8 clean-up and the step 9 read-only preflight; no Source written)
Task: Step 8, the one-chunk clean-up under DevPlayLock "k3b-cleanup <os.time()>", then step 9, the read-only preflight (P1-P11 on the live Studio Sources plus the standard items).

RESULT: Clean-up: found nothing and removed nothing, the same as Release 1. Preflight: every row passes, P1-P11 and all the standard items. Studio is 155 scripts, digest 689000814, before and after. That equals the committed mirror manifest at 42e29092.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None (no Source, Theme or MetaConfig change; all 155 Sources equal the mirror, digest 689000814 before and after)

REMOTES:
- None (no remote touched; P10's committed gate run shows remote-audit 0 findings)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. The only write was the lock attribute ServerStorage@DevPlayLock = "k3b-cleanup 1795242150". It was set and cleared inside the step 8 chunk (06:22:30Z) and reads nil. The verifiers' fixtures in world/48 and world/47v are detached: they are never parented into the DataModel and are destroyed in the same chunk.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (relative to T-Interactive/games/voxelwars/, as foreman.json dataSchemaFile; unchanged, SCHEMA_VERSION 4)

FIXES APPLIED:
- N/A

STEP 8, THE ONE-CHUNK CLEAN-UP (one execute_luau, Edit, 2026-11-21T06:22:30Z)
A read-only pre-read ran first (no writes). It showed the same state and the place digest 155 / 689000814 (string length 11,872), PlaceVersion 666.

| Item | Found | Removed |
|---|---|---|
| Lock read first: DevPlayLock on Workspace, ReplicatedStorage, ServerStorage (and VoxelTest) | all nil | no other session's tag, so the chunk went on |
| Lock claim | ServerStorage@DevPlayLock = "k3b-cleanup 1795242150", read back as ours | released inside the chunk only after confirming it was still ours; after = nil (Workspace and ReplicatedStorage nil) |
| ServerStorage.AgentHelpers | absent | nothing |
| ReplicatedStorage.TestCall | absent | nothing |
| WardrobeClone, FxProbeRigs, LeadProof*, CosFx_* under Workspace (includes Workspace.Terrain and the camera, Workspace.Camera) | 0 | nothing |
| DevPlayLock, Dev* and Check_* attributes on Workspace, ReplicatedStorage, ServerStorage | none (all three have no attributes apart from the lock while claimed) | nothing |
| ServerStorage.VoxelTest attributes (Studio-only, never replicates; listed, not touched) | WardrobeUi99 only, a stored JSON result of the UI-99 check (at 1794508636, pass true); DevPlayLock nil there | untouched, as specified |

found [] and removed [] (pcall ok). The digest read again after the clean-up was 155 / 689000814 at 06:23:42Z and again at 06:28:06Z. It equals the expected value.

STEP 9, THE READ-ONLY PREFLIGHT (Edit only, no writes of any kind after step 8, no lock, no play session, no require)
How it was checked:
- Live: P1-P9 ran as one Edit chunk on the live Studio Sources. The checks are line-anchored, like the addendum's multiline regexes. A block runs from its `^\t+<Key> = {$` line to its first `^\t+},$` line. P9 strips comments the way schema-guard does: long comments first, then `--` to the end of the line.
- Controls: two controls ran first, and both flagged as they should. The anchor control counted 1 of 4 fixture lines; it rejects a comment line, a line with no tab, and a line with a trailing comment. The stripper control equalled its expected output.
- Mirror: P1-P10 also ran as the addendum's exact JavaScript regexes over the committed mirror at 42e29092 (scratchpad mirror-pf.mjs): 27 of 27 pass, with the same values as the live chunk.
- The three files are equal byte for byte. Live Studio, the mirror file and the manifest row read:
  - MetaConfig 130178 B / djb2 502287948
  - Theme 90857 / 437820519
  - StatsService 41693 / 3849873045

| # | Assertion | Have (live Studio) | Want | Result |
|---|---|---|---|---|
| F | MetaConfig, Theme, StatsService bytes/djb2 = committed mirror | 130178/502287948, 90857/437820519, 41693/3849873045 | the same | PASS |
| P1 | MetaConfig `^\t+GemEnabled = true,$` | 8 | 8 | PASS |
| P2 | MetaConfig `^\t+GemEnabled = false,$` | 0 | 0 | PASS |
| P3 | MetaConfig `^\t+GemPrice = 220,$` | 8 | 8 | PASS |
| P4 | `ClassKit_<Class>` blocks | 8 (Brawler, Builder, Miner, Scout, Knight, Forager, Medic, Tank) | 8 | PASS |
| P4 | each block: blocks / Enabled false / Enabled true / ProductId / GemEnabled true / GemPrice 220 | 1 1 0 0 1 1 in all 8 | 1 1 0 0 1 1 | PASS (8 of 8) |
| P5 | Bundle_Champion: blocks / Enabled true / Enabled false / ProductId = 3730470072 / Gems = 250 / Desc line | 1 1 0 1 1 1 | 1 1 0 1 1 1 | PASS |
| P6 | `^\tstarter\.Gems = 120$` in file / inside the `if Theme.KitArt.Enabled then` after `-- R2_PRICING` (MetaConfig lines 2407-2411) | 1 / 1 | 1 / 1 | PASS |
| P6 | `^\tstarter\.Desc = "120 Gems, a cape and a title\. One per account\."$` file / inside | 1 / 1 | 1 / 1 | PASS |
| P6 | Starter block: blocks / `Gems = 100,` / `ProductId = 3727584925,` | 1 1 1 | 1 1 1 | PASS |
| P7 | Theme `^local KIT_ART_ENABLED = true$` | 1 | 1 | PASS |
| P7 | Theme `^local WARDROBE_ENABLED = true$` | 1 | 1 | PASS |
| P7 | Theme `IS_STUDIO` | 0 | 0 | PASS |
| P7 | Theme `^local (VOXEL3D\|CUTSCENE\|POLISH)_ENABLED = true$` | 3 | 3 | PASS |
| P8 | StatsService, the first `SCHEMA_VERSION\s*=\s*(\d+)` (the gate's reading, raw text) | 4 | 4 | PASS |
| P8 | StatsService `^local SCHEMA_VERSION = 4$` | 1 | 1 | PASS |
| P9 | `[3] = function` entries in MIGRATIONS (comments stripped; stripped table lines 167-216) | 1 | 1 | PASS |
| P9 | `[3]` body holds `data.SchemaVersion = 4` / `if equipped[slot] == nil then` | true true | true true | PASS |
| P9 | `^local V4_EQUIPPED_SLOTS = \{ "Outfit", "KillFx", "Aura", "WinFx" \}$` (stripped) | 1 | 1 | PASS |
| P9 | `MigrateOnly = function` count / next non-blank line | 1, `assertStudio()` | 1, `assertStudio()` | PASS |
| P10 | reports/last-gate.json: blocking / findings | 0 / [] (files 155; mirror.at 2026-11-21T05:33:50.110Z = the committed manifest's `at`; file unchanged since 42e29092 and clean in the tree) | 0 / [] | PASS |
| P11 | world/48_kit_verify.luau (FINAL true, EXPECT_RELEASE2 true), Edit chunk, verbatim | pass true. E1 pass. E2 pass (switch 1, otherSwitch 0, isStudio 0, row 1). E3 pass (38 templates, 204 parts, 0 stand-ins, final true). E4 pass (0 leftovers). E5 pass (38 real, 0 faults). E6 pass (34 templates, 0 stand-ins, 0 copies). All 13 controls true: E1, E2, E3, E4, E5Part, E5Texture, E5Digest, E6Burst, E6Texture, E6Card, E6Part, E6Digest, E6Copy | pass true | PASS |
| P11 | world/47v_wardrobe_verify.luau (EXPECT_RELEASE2 true), Edit chunk, verbatim | pass true. W1 pass (153 parts, worldkit 12, ring 24, shell closed). W2 pass (0 problems, 0 own UIListLayout). W3 pass (switch 1, row 1, metaUI 1). Controls W1, W2, W3 true | pass true | PASS |

P1-P11 is all-or-none: all pass. This is the K3b set, not the "read before K3b" opposite set, and not a mixed state.

P11 read-only proof:
- Both files were read in full before they ran, at the committed K3b L6 versions (b61435a7, unchanged to HEAD, clean in the tree).
- Neither calls `require`. Neither sets an attribute or a property on a DataModel instance, writes a Source, or parents anything into the DataModel.
- Every `Instance.new` and `:Clone()` is a detached fixture, destroyed in the same chunk. The SetAttribute calls in 48's E5/E6 controls touch only those detached fixtures and clones.

Standard items:

| Item | Have | Want | Result |
|---|---|---|---|
| Scripts equal the committed mirror manifest (42e29092) by path, class, bytes, djb2 | 155 of 155, shown by equal aggregates in Studio and the manifest (details below) | 155 of 155 | PASS |
| Place digest (djb2 over sorted "GetFullName\|ClassName\|#Source\|djb2(Source)" rows joined with "\n") | 155 / 689000814 (06:23:42Z; again 06:28:06Z after P11) | 155 / 689000814 | PASS |
| AgentHelpers anywhere | 0 | 0 | PASS |
| TestCall, WardrobeClone, FxProbeRigs, LeadProof*, CosFx_*, _ScripterVerify anywhere in game | 0 | 0 | PASS |
| Workspace attributes | none | none | PASS |
| Workspace.Map attributes | none | none | PASS |
| DevPlayLock (Workspace, ReplicatedStorage, ServerStorage, VoxelTest) | all nil | nil | PASS |
| Dev* / Check_* attributes (Workspace, ReplicatedStorage, ServerStorage, VoxelTest) | none (VoxelTest holds only WardrobeUi99) | none | PASS |
| TextBox anywhere (game:GetDescendants) | 0 | 0 | PASS |
| Theme KIT_ART_ENABLED and WARDROBE_ENABLED | true, true (P7, 1 line each) | true, true | PASS |
| Parts in Workspace | 2,012 = Map 2,011 + Terrain 1 (Workspace.Lighting folder 0, Camera 0) | 2,012 total | PASS |
| Running | IsRunning false, IsEdit true; get_studio_state: Edit only | not running | PASS |
| ProcessReceipt assignments (script_grep "ProcessReceipt =") | 1, ServerScriptService.Server.Services.ReceiptService `MarketplaceService.ProcessReceipt = ReceiptService.Process` | 1 | PASS |
| Newest publish in Studio's logs (%LOCALAPPDATA%\Roblox\logs\*Studio*_last.log: "publishType=1", "Published new changes") | 2026-11-15T01:35:36.300Z (details below) | live expected still v620 | PASS (no publish since v620) |

Aggregate details for the 155-of-155 row:
- Studio and the manifest give equal values for both hashes of the sorted 4-field rows: djb2 689000814 and sdbm 2064140235, over 11,872 bytes.
- With RunContext and Enabled added, they are also equal: djb2 2587012901 and sdbm 2643552754, over 13,124 bytes.
- Total Source bytes are equal: 4,494,189.

Studio log details:
- File: 0.747.0.7471481_20261114T163247Z_Studio_FEAC8_last.log.
- Line 50707: `2026-11-15T01:35:33.214Z ... publish request routing through state machine (publishType=1)`.
- Line 50717: `2026-11-15T01:35:36.300Z ... [FLog::CreatorOutput] Published new changes in "VoxelWars" to Roblox.`
- This is the softer-start publish, which state.json records as v620.
- The current session's log (0.748.0.7481526_20261118T160854Z_Studio_6E4ED_last.log) has 0 such lines. Its newest save is `2026-11-20T21:12:45.375Z ... Saved new changes in "VoxelWars" to Roblox.` (publishType=2).

DIGEST: 155 scripts, 689000814: before the clean-up (pre-read), after it (06:23:42Z), and at the end (06:28:06Z). It equals the committed mirror manifest at 42e29092. HEAD is now 7930131d, the board v1 commit; src-mirror, reports/last-gate.json and world/ are unchanged between the two.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. No script was written. All 155 live Sources were read in this run and equal the committed manifest (aggregates above)
- [x] Remote cross-reference (R1). No remote was touched. The committed gate run (P10) has 0 findings, remote-audit included
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. Not re-audited here: no code changed, and the reviewed tree's gate run is 0 findings. Assignments counted live: 1 (ReceiptService)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). Unchanged code, gate 0 findings (P10)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4 (P8, live and mirror)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Unchanged code, gate 0 findings (P10)
- [x] Instances proved with live Edit reads: no strays, no AgentHelpers, lock nil, Workspace 2,012 parts, 0 TextBox
- [x] get_console_output clean of anything this run caused: nothing I ran printed or errored. It holds lines from earlier play sessions: the three "ready" lines, a known "[KitAssets] no Wearables template Head_Beanie" (expected by C133KitOnly, R2-2a-BEANIEWARN), and Assistant plugin version and camera-reset notices

ISSUES:
- None

Notes, not issues:
- The clean-up found nothing, so this run's only write to Studio was the lock attribute, claimed and released in the same chunk.
- Studio was not saved or published. The MCP has no such tool, and the task forbids it. Nothing was committed.
- Any write to Studio after 2026-11-21T06:28:06Z voids this preflight, and step 9 must run again. Leaving the session alone until Alt+P keeps it valid.

WAITING ON AIDEN:
- live_publish: K3b step 10 is Alt+P in the VoxelWars Studio session that holds this preflight build (155 / 689000814, PlaceVersion 666).
  - The board's "ready for Alt+P" line is the Game Master's to write. Only step 9 being all green lets it appear.
  - Steps 11-14 come after the publish: confirm the published version and chunk sizes, restart servers, take schema-snapshot v4, and edit the Starter description.

TOTAL: 0 scripts, 0 lines
READY FOR REVIEW
