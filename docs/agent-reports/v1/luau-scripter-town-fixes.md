=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 4 review fixes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-town-fixes.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md; fixes from reports/v1/luau-reviewer-town.md (read in full)
Mode: B targeted fixes
Task: the reviewer's #1, #2 (with the Game Master's C121 decision and the reviewer's three amendments), #5, #3, #4, #6, in that order; #7 skipped (no run has shown the portal stand fail).

READ THIS FIRST
- All six fixes are in, and each is verified (below). I used the reviewer's code as written. Three adjustments, none to logic: #5's deletion also takes out the `remember(town, map, layout)` line that #1's runTown still carried (the FIX ORDER says so); StyLua re-wrapped a few long lines (HubDress's Archivable message and `root` line, WorldHarness's TOWN_PLINTHS row and plinth block); and attributeProblem sits right after droppedUnder, as asked.
- One play session with the town on (DevPlayLock "town-fixes-scripter"). C115 town PASS (with the plinth check), C43 town PASS (now read from Layout.ShadowLights), C121 PASS on two separate live runs, boot console clean, Map.TownLayout true.
- The end state: Layout.Enabled = true, Theme as saved (42331 bytes, djb2 4249479984), Studio in Edit, no DevPlayLock, no WorldBaseline or ScripterOut attribute, no TestEvidence, no temp folder, the saved map unchanged (2011 parts, no TownLayout). Nothing was saved or published.
- The play view still does not render, so the frame checks stay PENDING FRAMES (unchanged from the phase 2 list).

FIXES APPLIED:
- #1 [MEDIUM] ServerScriptService.Server.Services.HubDress — attributeProblem (an unparented Configuration probe) added after droppedUnder. stepOf now tries every Attributes name and value on the probe. checkTown now checks AppliedAttribute, non-string Drop and template paths, an un-Archivable template, a dropped template, a zone listed twice, and a dropped Layout zone. runTown now runs checkTown under pcall, so a check that throws falls back to the slice 5 dressing instead of skipping both. The apply order is unchanged, and every check now completes before the first Drop. VERIFIED: Edit dry run, HubDress.CheckLayout through a fresh clone-require against the saved map and the complete MapTown. Today's rows: ok, 0 problems. Planted controls, each caught: Attributes = { ["Bad Name"] = 1 } -> "Plaza.CameraPoint_Plaza: the attribute Bad Name cannot be set (Attribute name contains illegal character ' ')"; "Plaza" twice in Zones -> "Plaza is listed twice in Layout.Zones"; a Drop of "Plaza" -> "Plaza.CameraPoint_Plaza is dropped before it moves | Plaza is a Layout zone and is dropped". Map descendants 2130 -> 2130 and no TownLayout attribute: nothing changed. In play the town still applies: TownLayout true and 0 "[HubDress]" lines.
- #2 [MEDIUM] ServerStorage.VoxelTest.WorldHarness wHubBots (C121 live run) — the header lines, TOWN_LIVE_SECONDS 240, the new TOWN_LIVE_MIN_SECONDS 120, TOWN_LIVE_AT {Waypoint_17, Waypoint_25} and the whole handler are the reviewer's. The placement is required ("n of m bots stood on their start waypoints"); every bot must cross a door ("n of m bots crossed a door"); the run lasts at least 120 s; 0 stuck; roomEntries is reported, not required. VERIFIED: H("wHubBots") twice in one town session. Run 1: placed {Waypoint_17, Waypoint_25}, doorCrossers 2, roomEntries 1, ranSeconds 120, 28 walks, 997 studs, stuck 0, fails [], C121 PASS. Run 2: placed {Waypoint_17, Waypoint_25}, doorCrossers 2, roomEntries 5, ranSeconds 120, 23 walks, 1199 studs, stuck 0, fails [], C121 PASS ("C121Bots clean" on fresh evidence, not a kept pass). C121Server in the same session: 180 open walks, 0 of the 91 intended walks shut, 0 fails.
- #5 [LOW] ServerScriptService.Server.Services.HubDress — deleted export type Placement, the `expected` table, remember() and its call, and HubDress.Expected; the header now reads "LayoutApplied(), CheckLayout(map, root?, layout)". VERIFIED: the Source has no Placement, expected[, remember or Expected (local grep); Selene shows 0 unused; the mirror-gate is clean; no caller existed (the reviewer's repo grep; MapPrint.Expected is a different function in another module).
- #3 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues — Init connects Workspace.Map's AppliedAttribute changed signal and resets every existing label's MaxDistance to labelReach(). VERIFIED: read back byte-identical; the play view was not rendering, so no client read this round. Phase 2 read 55 on all six labels in the town and 70 with Layout off, and the change only adds the re-read.
- #4 [LOW] ServerStorage.VoxelTest.MetaHarness — TOWN_SHADOW_PREFIX and TOWN_SHADOWS_PER_BUILDING now come from Meta.Hub.World.Layout.ShadowLights ("" and 0 with no Layout). VERIFIED: C43 town PASS in play (lampShadows 6, others 28, failed=[]).
- #6 [LOW] ServerStorage.VoxelTest.WorldHarness contractFails — in the town, each CrateDisplay's bounding box must sit on its plinth's top within 0.05 and its centre within 0.1 (TOWN_PLINTHS: CrateStage.Building.Interior.Plinth_Wood and Plinth_Gem, both confirmed in MapTown, tops 205.000 at (86, 73) and (86, 85)). VERIFIED: C115 town PASS in play, C115Server clean (157 saved items, 157 live, 16 of 16 zones, controls clean), so neither chest raised a plinth line.
- #7 [LOW] skipped: no run has shown the portal stand fail (it stands on Dais_StepB, 6 studs inside a 10-stud prompt).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.HubDress (ModuleScript, 761 -> 782 lines; 24876 -> 26323 bytes; djb2 2368099777 -> 2658494950) — #1 and #5 [surgical, 13 edits]
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, 1769 -> 1834; 60023 -> 62553; 3464094001 -> 925948940) — #2 and #6 [surgical, 9 edits]
- StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues (ModuleScript, 537 -> 550; 15730 -> 16135; 2668700387 -> 3875585979) — #3 [surgical]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4139 -> 4143; 131387 -> 131724; 443761764 -> 204237150) — #4 [surgical]
Every one is byte-identical in Studio to a local tree that passed the full Foreman mirror-gate (121 scripts; remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua all 0 findings). MetaConfig (74177, djb2 1000963414) and Theme (42331, 4249479984) are unchanged.

REMOTES:
- None added or changed (no TestEvidence bridge was needed this round)

INTERFACE CONTRACT:
- Config keys: Layout.ShadowLights is now read by MetaHarness C43; nothing else changed
- Attributes and authority: unchanged

INSTANCES CREATED:
- None that persist (ServerStorage._ScripterVerify for clone-requires, destroyed in each chunk; the WorldBaseline and ScripterOut attributes, removed). HubDress's attributeProbe is a module-local, unparented Configuration, never in the DataModel.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; StatsService SCHEMA_VERSION 3)

VERIFICATION:
- [x] Every script read back: the four modified scripts are byte-identical (bytes and djb2 above); --!strict on line 1; the last line is each module's return
- [x] Remote cross-reference unchanged; remote-audit 0 findings (R1)
- [x] Purchase handlers and ProcessReceipt untouched (R2)
- [x] No handler changed (E5, R3)
- [x] No DataStore code touched (E4); SCHEMA_VERSION 3
- [x] No magic numbers: the C121 times and waypoints and the plinth slacks are named harness constants; the shadow-light values come from the Config row; no loadstring, no permission flag
- [x] Instances proved by the Edit read-back after the session (no lock, attribute, temp folder or TestEvidence; map 2011 parts; Layout.Enabled = true in MetaConfig's Source)
- [x] Boot console in the town session: 0 warnings, 0 errors, 0 "[HubDress]" lines

ISSUES:
#1 [LOW]: C121's evidence line prints the run's cap, not its length
Location: ServerStorage.VoxelTest.WorldHarness CHECKS.C121 (the "%d bots for %d s" note)
Expected: the time the run took   Actual: "2 bots for 240 s" while row.ranSeconds is 120
Impact: none on the verdict; a reader of the evidence may think the run lasted 240 s
Fix: luau-scripter (optional) — print bots.ranSeconds or bots.seconds in that note

PENDING FRAMES (unchanged): C80's walk half, C82, C117Client, C118Client, C120's client marks, C122 and C122Client, InteriorFade in practice, TrainingProbe's own run.

For the Game Master (from the reviewer's #2): update architecture-town.md section 7 (C121 row) and walkthrough step 11. The start waypoints are 17 and 25 (or drop `at`); the criterion is "each bot crosses a door, at least 120 s, 0 stuck, room entries reported".

WAITING ON AIDEN:
- None

TOTAL: 4 scripts modified this round (782 + 1834 + 550 + 4143 = 7309 lines)
READY FOR REVIEW
