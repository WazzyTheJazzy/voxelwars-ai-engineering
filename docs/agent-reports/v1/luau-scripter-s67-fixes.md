=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, Slices 6-7, the review fix round plus the gear sheet wiring (luau-scripter, Mode B targeted fixes)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). Re-listed first: the id is unchanged. Edit only; no play session started, no DevPlayLock set.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s67-fixes.md
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md and architecture-gear.md (REVISION 2 read first); .claude/agents/luau-notes.md read first
Mode: B targeted fixes
Task: reviewer HIGH #1 (pickVictim) and #2 (Murder Mystery Kills), StyLua F1 in three files, the LOW items with replacement code, and the gear sheet wiring (ATLAS_V5, SheetIds, R2 rows)

Method: all 9 Studio Sources matched the mirror (bytes and djb2) before any write. Each file was edited on a scratch copy of the mirror file, formatted with StyLua 2.5.2 (T-Interactive/games/voxelwars/stylua.toml), and checked with Selene (0 errors, 0 warnings). Then the difference was written to Studio as one atomic multi_edit per script, with every old string proven unique at the point it applies by a simulation whose output equals the formatted copy byte for byte. Every Studio Source was then read back: its bytes and djb2 equal the formatted copy's.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.ArenaDecor (ModuleScript, 1088 -> 1113 lines; 33804 -> 34047 bytes; djb2 2711550455 -> 1260397123): #1, pickVictim rewritten as shedsBefore + pickVictim, the arenas reviewer's code verbatim; the 7 StyLua hunks. [surgical, 9 hunks, StyLua output]
- ServerScriptService.Server.Services.MatchService (ModuleScript, 968 -> 983 lines; 28064 -> 28698 bytes; djb2 3269100130 -> 3291099356): #2, the reviewer's 4 edits verbatim. PlayerState.HeldKills, newPlayerState HeldKills = 0, AddKill holds the lifetime Kill when Mode.HideKiller, and Match.End grants it once. [surgical]
- ServerStorage.VoxelTest.ArenaHarness (ModuleScript, 1822 -> 1953 lines; 60365 -> 60943 bytes; djb2 752284156 -> 3997046738): LOW, t124Report reads evidence.C124Server back (arenas reviewer #4 verbatim); the whole StyLua output. [surgical, 33 hunks, StyLua output]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2764 -> 2772 lines; 95082 -> 95317 bytes; djb2 4042341820 -> 995531769): F1 face signature. Gear R2: type SheetId -> SheetIds { string }; SheetIds = { GearAtlas1, GearAtlas2 }; Knight Shield Offset (0, -0.60, -0.375); Forager LeafMantle Slot ShoulderR; Medic ArmBand Offset (0, 0.70, 0); KitFolder comment. [surgical, 7 hunks]
- ReplicatedStorage.Shared.ClassGear (ModuleScript, 420 -> 440 lines; 12439 -> 13101 bytes; djb2 1075675600 -> 3136562508): Validate per gear R2 section 5 (SheetIds part). SheetIds must be a list of non-empty strings and be non-empty when final; with final, each template's TextureID must be in SheetIds, and all of one class's pieces must share one sheet. [surgical, 6 hunks]
- ReplicatedStorage.Shared.IconRects (ModuleScript, 199 -> 199 lines; 6443 -> 6463 bytes; djb2 1933842649 -> 3377838662): ATLAS_V5 = "rbxassetid://131432723560294"; header names "" as the rollback. [surgical]
- ServerStorage.VoxelTest.GearHarness (ModuleScript, 1414 -> 1421 lines; 46142 -> 46499 bytes; djb2 2826487148 -> 1267445300): LOW c114 literals, gear reviewer #4 rowsMark and cardsMark blocks verbatim. [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 2024 -> 2025 lines; 64824 -> 64899 bytes; djb2 340998280 -> 3208034364): LOW c114 literals, gear reviewer #4 runC125Cards `names` line verbatim. [surgical]
- ServerStorage.VoxelTest.BotHarness (ModuleScript, 1387 -> 1604 lines; 39938 -> 47511 bytes; djb2 454259389 -> 123661500): new check C126 for #2's proof. It adds the t126Kill command, CHECKS.C126, a CHECK_IDS row, a CombatService require and 2 header lines. [surgical, 4 hunks]

REMOTES:
- None (no remote added, changed or handled)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None (the compile and wiring probes were never parented into the DataModel and were destroyed; a final scan finds no CompileProbe, WiringProbe or _ScripterVerify, and no DevPlayLock)

ASSETS USED:
- rbxassetid://131432723560294: class-gear icon atlas v5, IconRects ATLAS_V5 (Polish only)
- rbxassetid://84294943038494: gear sheet 1, Meta.ClassGear.SheetIds[1] (12 filed meshes carry it)
- rbxassetid://123761534607124: gear sheet 2, Meta.ClassGear.SheetIds[2] (11 filed meshes carry it)
- All three are already in content/assets.json verified (C3); nothing new to record.

SCHEMA MODULE: N/A (no saved-profile change; HeldKills is match-local PlayerState; the game's dataSchemaFile StatsService.luau is untouched, and schema-guard reports 0)

FIXES APPLIED:
- #1 [HIGH] ServerScriptService.Server.Services.ArenaDecor: pickVictim -> shedsBefore + pickVictim, the same order (Training first under Shed.TrainingFirst, then the highest Seq). VERIFIED: Studio djb2 1260397123 = the formatted copy's; Selene on the file 0 errors, 0 warnings (was error[if_same_then_else] at :719); Roblox compile OK.
- #2 [HIGH] ServerScriptService.Server.Services.MatchService: the HideKiller hold-and-grant, as the reviewer wrote it. VERIFIED: Studio djb2 3291099356 = the formatted copy's; Selene 0/0; StyLua no drift; Roblox compile OK. Runtime proof: C126 is written and NOT RUN, because this task forbids a play session. See CHECKS.
- #3 [LOW] F1 in ArenaDecor, ArenaHarness and MetaConfig: Studio Source = StyLua's output of the edited mirror copy. VERIFIED: djb2 equal for all three (1260397123, 3997046738, 995531769); `stylua --check` clean on the copies; Selene 0 errors on all three.
- #4a [LOW] ArenaHarness unused `evidence` (L2): applied the arenas reviewer's #4, which reads C124Server back in t124Report. The gear reviewer's #2 instead deletes the store. The two conflict, and I took the Slice 6 reviewer's, whose scope is ArenaHarness. VERIFIED: Selene shows no unused_variable; djb2 3997046738.
- #4b [LOW] c114Gear literals: GearHarness rowsMark and cardsMark, and CutsceneProbe runC125Cards `names`, verbatim. VERIFIED: djb2 1267445300 and 3208034364; Selene 0/0.
- #4c [LOW] WallSkin room-side slack (0.05 -> EPS in world/90_arena_art_lib.luau:424/426 and tools/world/make_town_art.py:481/483): NOT APPLIED. The reviewer routed it to world-builder, these are world-builder files, and make_town_art.py is modified in the working tree right now (world-builder rebuilding). See ISSUES #3.
- #5 Gear sheet wiring (gear R2 Build Order 7.6 plus the R2 rows that the filed meshes need):
  - IconRects ATLAS_V5 and Meta.ClassGear.SheetIds are set.
  - Three rows now match R2 and the GearOffset/GearSlot that world/42 filed on the meshes: Knight Shield, LeafMantle and ArmBand.
  - With the R1 rows, Validate refuses the real kit (control 3 below).
  VERIFIED on fresh clones of Theme, MetaConfig, ClassGear and IconRects held outside the DataModel:
  - SheetIds lists both ids, and the three rows read their R2 values.
  - ClassGear.Validate(Meta.ClassGear, ServerStorage.ClassGearKit, final = true) returns 0 problems and 0 stand-ins.
  - The controls fail as they must:
    - Shield moved to sheet 1: "Knight on two sheets".
    - Shield set to an off-sheet id: "Gear_Knight_Shield texture; Knight on two sheets".
    - ArmBand row at R1's (0, 0.66, 0): "Gear_Medic_ArmBand offset 0, 0.7, 0".
  - IconRects.Atlas = rbxassetid://131432723560294 with Polish on (Studio).
  - Polish off is unchanged by construction: the Atlas expression and the `if Theme.Polish.Enabled` gate around Meta.ClassGear are untouched.

CHECKS:
| # | Check | How | Result |
|---|---|---|---|
| 1 | Studio = mirror before writing | bytes + djb2 of all 9 Sources vs .mirror-manifest.json | PASS, 9/9 equal |
| 2 | Formatted copies | stylua --check; selene (game selene.toml, std roblox) | PASS: clean; 0 errors, 0 warnings, 0 parse errors |
| 3 | Studio = formatted copy after writing | bytes + djb2 read back, line 1, last line | PASS, 9/9 equal; `--!strict` on line 1; each ends `return <Module>` |
| 4 | Roblox compiles each new Source | each Source wrapped in an uncalled function in a parentless ModuleScript, then required; control: a broken Source | PASS 9/9; the control fails ("error while loading") |
| 5 | Whole tree gate | `foreman.mjs mirror-gate` on a scratch game dir: the 7 Nov mirror with the 9 files overlaid, content/ and configs copied (not the GM's mirror) | PASS: R/E/C/S 0, selene 0, stylua 0 dirty, blocking 0 |
| 6 | Asset ids | every rbxassetid in the 9 files vs content/assets.json verified | PASS, 25 distinct ids, 0 missing |
| 7 | Gear wiring | ClassGear.Validate final on the real kit, plus 3 controls | PASS, 0 problems; controls fail |
| 8 | #2 runtime: MM kill reveals nothing, BW kill counts | C126 (BotHarness): `HarnessCall:Invoke("t126Kill", { mode = "BedWars" })`, then `("t126Kill", { mode = "MurderMystery" })`, then `("check", { id = "C126" })` | NOT RUN: no play session in this task. Prove step pending |
| 9 | C124 / C125 / regression | – | NOT RUN (prove step): C124 (ArenaMarks 9), C125 with t125Begin { final = true }, BotHarness C03 and C13-C15 |

How C126 proves #2:
- It runs the real kill path in the game VM. The harness player deals a bot a lethal CombatService.Damage, so HandleDeath, the Death event, Mode.OnDeath and Match.AddKill run as in play.
- A solo session has no second real player to kill. So Config.Bots.KillsOnBotsCount is opened for that one death, as TrainingHarness t64End does, and restored right after.
- The Bed Wars control runs first and must show the kill: Kills +1 at once, a Notice naming the killer, and Kill_Flex with the voxel pack on.
- Then Murder Mystery (Murderer = the player, Detective = @1, victim @2). At the kill it must show none of these:
  - a change to leaderstats;
  - a change to the killer's Player or character attributes (AnimCue included);
  - a Notice naming him.
- After End, Kills must be before + 1, so the kill is held, not lost.
- The check fails if the control ran second or did not see its kill.
- Each run adds one lifetime Kill to the Studio profile (ISSUES #4).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
- [x] Remote cross-reference: no remote added or changed; R1 0 on the scratch gate
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No remote handler touched; t126Kill is a Studio-only HarnessCall command (BotHarness asserts IsStudio, and ServerStorage is unreachable from clients)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = unchanged (no DataStore code touched)
- [x] No magic numbers outside Balance (new test tunables are named T126_* constants; gear and atlas ids are config rows); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance (execute_luau scan: ClassGearKit 23 MeshParts with GearOffset/GearSlot/TextureID; no stray probes, no locks; ServerStorage.ArenaDecor holds 66 BlockIsle models)
- [x] get_console_output clean (no line from these edits; the log holds only an earlier session's mirror dump and boot lines)
- [ ] #2 proven at runtime (C126)
  NOT RUN: the task forbids a play session here; the prove step runs it after the world-builder finishes
- [ ] The Game Master's own mirror + mirror-gate on Studio
  Not mine to run; the scratch-copy gate (CHECKS 5) passed

ISSUES:
#1 [MEDIUM]: Arenas REVISION 2 script changes are not in Studio, while 66 block isles already are
Location: ServerScriptService.Server.Services.ArenaDecor (no isleIssue / BlockIsle / Report().sets.isles), ReplicatedStorage.Shared.MetaConfig (no Meta.ArenaDecor.BlockIsle row), ServerStorage.VoxelTest.ArenaHarness (no ISLES_EXPECTED, controls f and g, Pillar_Stone control b, isle Inert samples)
Expected: architecture-arenas.md Script Modifications (R2) and Build Order Track A′ step 3.   Actual: revision-1 code. ServerStorage.ArenaDecor holds 66 KitArt "BlockIsle" models (8+16+7+14+14+0+7, as planned).
Impact: isles pass only the revision-1 rules (flags, class, keep-out). Neither the block-look rule (item 7: grid, odd extents, variant, TopFace) nor the per-set isle counts are checked, so C124 Sets can pass with wrong isles. Players are not at risk, because the decor stays non-solid and non-queryable.
Fix: luau-scripter — the R2 step 3 rows exactly as the architecture gives them, after the world-builder's rebuild, then C124 with the new controls.

#2 [MEDIUM]: Gear REVISION 2 card-clip work is not in Studio, so the Knight card still shows the shield edge-on
Location: ReplicatedStorage.Shared (no AnimationDataCard), StarterPlayer...AnimationPlayer (no merge), MetaUI.renderClass3D (no cardClip), Meta.ClassGear (no CardClips), C125 BaseClip readings
Expected: gear R2 Build Order 3.4-3.6 and 3.8.   Actual: none present. art/anim/card-clips.json and AnimationDataCard.luau do not exist yet (experience-designer-gear-r2.md:157, Build Order step 2).
Impact: the Knight's 3D card plays Class_Knight frame 0, so the shield faces left or up, not the camera (R2 note 2). Mannequins and in-play gear are unaffected. I left CardClips out on purpose: R2 Validate's always-rule needs AnimationDataCard, and adding the row would fail C125 Rows.
Fix: experience-designer — Build Order step 2 files; then luau-scripter — 3.4-3.6 and 3.8, plus the CardClips row and its Validate rule.

#3 [LOW]: WallSkin room-side slack still 0.05 (reviewer arenas #5)
Location: T-Interactive/games/voxelwars/world/90_arena_art_lib.luau:424, 426; tools/world/make_town_art.py:481, 483
Expected: `- EPS` / `+ EPS` (EPS 0.01, ArenaDecor's OverlapEpsilon).   Actual: 0.05 in both.
Impact: a WallSkin row 0.02-0.05 into its wall passes the generator and R.verify, but fails ValidateSet at boot, so the Murder Mystery set is refused and the match starts undressed.
Fix: world-builder — as reviewer #5 wrote it, in its own files, then rerun --arenas and the 96 chunk.

#4 [LOW]: C126 writes one lifetime Kill per run to the Studio profile
Location: ServerStorage.VoxelTest.BotHarness t126Kill
Expected: test side effects stay visible and bounded.   Actual: each t126Kill raises the Studio-store Kills of the test account by 1 (2 per proof). These are the real OnStat writes the proof needs. Live data is not touched.
Impact: none for players. The Studio profile's Kills rises by 2 per proof.
Fix: Game Master — accept, or read C126's killsBefore figures as the baseline.

WAITING ON AIDEN:
- None new. Carried unchanged: C114's Polish-off boot (studio_ui, the Theme flip) stays NOT RUN. These edits are live in the Team Create place and unsaved; the Game Master saves. Nothing was saved or published by me (the MCP cannot).

TOTAL: 9 scripts, 12510 lines
READY FOR REVIEW
