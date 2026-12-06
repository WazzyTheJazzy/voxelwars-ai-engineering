=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, the premium Vault, build step 5 (code), fix round after luau-reviewer-vault-code.md (VERDICT: PASS, 3 LOW code fixes plus one test fixture)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-vault-fixes.md. You file it; this message is the report, verbatim.
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (sections 2, 3 and 7)
Mode: B targeted fixes
Task: apply the reviewer's #1, #2 and #3 exactly as written, and add C119 Hides fixtures for a dropped path, an empty HideRefuseClasses and Hide on an instance inside the place.

READ THIS FIRST
- **All three of the reviewer's fixes are in, exactly as written,** plus the three new C119 fixtures.
- **Studio matches my scratch tree byte for byte:** 122 scripts, combined djb2 3983605168. The tree passed the full mirror-gate at 2026-11-07T03:18:04Z with 0 findings in all six gates (remote-audit, exploit-lint, content-lint, schema-guard, Selene, StyLua).
- **Proven in Edit:**
  - The CheckLayout dry run on the saved map: ok, 0 problems, hides 2.
  - An empty HideRefuseClasses on the real Layout rows is refused.
  - C119Edit on a fresh Config clone: 17 zones, 0 fails, all 7 Hides cases give the right answer.
  - The in-place Hide is refused and changes nothing.
  - With Theme.Cutscene off in a cloned Theme, the ChestRattle row still exists.
- **I did not need a play session.** The changed code reads the same in Edit as in play: DressControls parents its in-place fixture to ServerStorage either way, and the other fixtures sit outside the DataModel.
- **End state:**
  - Studio is in Edit.
  - Nothing temporary is left: no DevPlayLock, no stand-in, no _ScripterVerify or WorldHarnessHideLive, no VoxelTest attribute.
  - Map is 2011 parts as saved, with no TownLayout. Theme is untouched.
  - Nothing was saved or committed.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.HubDress (ModuleScript, 924 -> 927 lines; 31047 -> 31232 bytes; djb2 3315634697 -> 653562046) [surgical, 2 hunks]. The reviewer's #1 block and #2 function, pasted as written:
  - checkTown now refuses an empty HideRefuseClasses as it refuses a missing one: `type(refuse) ~= "table" or #refuse == 0`, with the reviewer's comment.
  - HubDress.Hide refuses any target that `IsDescendantOf(game)` ("… is in the place; Hide is for a check's copies"). Its doc comment is the reviewer's.
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2442 -> 2446 lines; 82520 -> 82775 bytes; 4191582694 -> 670653174) [surgical, 1 hunk]. The reviewer's #3 rows, right after `local SPARKLES = …`, inside the Polish block: `audio.ChestRattle = audio.ChestRattle or { Id = "rbxassetid://9119127069", Volume = 0.55, Speed = 1.1 }`, with his comment. The cutscene's row is kept when it exists. The id is already verified, so C3 stays clean.
- ServerStorage.VoxelTest.DressControls (ModuleScript, 557 -> 610 lines; 18266 -> 20160 bytes; 992165624 -> 3758591380) [surgical, 8 hunks]. Test code only:
  - HIDE_CASES is typed through `type HideCase`.
  - New case `dropped`: the Hides path `…FixtureShow.Body` sits under the Drops row `…FixtureShow`, and the case expects "is dropped before it is hidden".
  - New case `emptyRefuse`: HideRefuseClasses = {}, and the case expects "Hides needs HideRefuseClasses".
  - hideLayout(layout, path, drops?, refuse?) carries each case's Drops and refuse list.
  - New in-place fixture: a fresh kept-looking model goes into ServerStorage for one HubDress.Hide call and is destroyed in the same frame. It must be refused ("is in the place"), and its count of showing items must be the same after the call as before (and not 0).
  - The header describes the new fixtures and the one-frame ServerStorage fixture.
- Line counts are newline counts; Studio's split gives one more.

REMOTES:
- None

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None persist. Temporary, all proven absent in the final Edit read:
  - ServerStorage._ScripterVerify: clone-require folders, destroyed in the same chunk, twice.
  - ServerStorage.WorldHarnessHideLive: DressControls' in-place fixture, made and destroyed within one call.

ASSETS USED:
- rbxassetid://9119127069 — ChestRattle. It is the cutscene's existing row, now also defined in the Polish block. It was already in content/assets.json as verified; content-lint C3 is 0.

SCHEMA MODULE: N/A (no player-data change; StatsService SCHEMA_VERSION 3)

FIXES APPLIED:
- #1 [LOW] ServerScriptService.Server.Services.HubDress, checkTown — an empty HideRefuseClasses is refused like a missing one.
  VERIFIED:
  - Studio 31232 bytes, djb2 653562046, equal to the gated tree.
  - CheckLayout on the saved map with the real rows: ok, hides 2, problems [].
  - The same rows with HideRefuseClasses = {}: ok false, problems ["Hides needs HideRefuseClasses"].
  - C119 case emptyRefuse: "Hides needs HideRefuseClasses".
- #2 [LOW] ServerScriptService.Server.Services.HubDress, Hide — refuses a target inside the DataModel.
  VERIFIED:
  - C119 in-place fixture: "ServerStorage.WorldHarnessHideLive is in the place; Hide is for a check's copies"; showing items equal before and after; no fail.
  - C119's copies outside the DataModel still hide: the correct fixture hid 2 parts, and the real rows' copies hid 6 + 8 = 14.
- #3 [LOW] ReplicatedStorage.Shared.MetaConfig, Polish block — the ChestRattle row.
  VERIFIED:
  - Studio 82775 bytes, djb2 670653174.
  - Fresh-clone Config: ChestRattle is rbxassetid://9119127069, Volume 0.55, Speed 1.1.
  - Cloned Theme with CUTSCENE_ENABLED = false: Cutscene false, Polish true, ChestRattle still present, the cutscene-only LockPop absent. So the row comes from the Polish block. The real Theme was untouched (`local CUTSCENE_ENABLED = IS_STUDIO` still there).
- Fixture (the reviewer's "not confirmed" item) [LOW] ServerStorage.VoxelTest.DressControls — the dropped-path refusal now has a C119 fixture.
  VERIFIED: C119Edit cases:
  - correct: ok, hides 1
  - dropped: "WorldHarnessHideZone.FixtureShow.Body is dropped before it is hidden"
  - emptyRefuse: "Hides needs HideRefuseClasses"
  - light: wrong class
  - missing: "no … to hide"
  - notListed: "… is not in a Layout zone"
  - prompt: "… which a player uses"
  - fails []; 17 of 17 zones.

CHECKS
| Check | Result | Evidence |
|---|---|---|
| Edit CheckLayout dry run | PROVEN | Saved Workspace.Map, ServerStorage.MapTown and a fresh Layout clone: ok, 0 problems, hides 2 |
| C119 (Edit) | PROVEN | DressControls.Run on the saved map with the fresh Config clone: 17 zones, fails [], 7 Hides cases as listed, in-place refused, real copies 14 |
| C119 (play) | NOT RUN | Not needed: the changed code reads the same in play. Rerun with the next town session |
| C123 Answer (sound) | NOT RUN in play | The row is proven by clone. Rerun C123 Answer ("ChestRattle played once") at the next town play run, as the reviewer's fix order says |
| mirror-gate (scratch tree) | PROVEN | 122 scripts, all six gates at 0, MIRROR GATE PASSED, 2026-11-07T03:18:04Z |

VERIFICATION:
- [x] Every script read back after writing; byte counts and djb2 match the gated tree; --!strict on line 1 and the module return last. The full set is 122 rows, combined 3983605168, equal in Studio and the scratch tree.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0.
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1, untouched.
- [x] Every handler (E5, R3): no handler touched.
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3.
- [x] No magic numbers outside Balance. The rattle's values are a MetaConfig row, the same as the cutscene's. No loadstring (E3); no permission flag (E2).
- [x] Instances proved: the final Edit read shows 0 leftovers, 0 VoxelTest attributes and no DevPlayLock on Workspace, ServerStorage or ReplicatedStorage.
- [x] StyLua (column 100, tabs) clean on all three files, and Selene 0. I gave HIDE_CASES a type alias so StyLua keeps it readable.
- [ ] get_console_output after the Edit chunks
  Not read. No play session ran, and the Edit chunks returned no error.

ISSUES:
- None new from this round. Two open items:
  - The reviewer's #4 (architecture text) is the architect's.
  - My earlier report's re-run list for the real models still stands. Add one item to it: C119's play leg now also runs the dropped, emptyRefuse and in-place fixtures.

WAITING ON AIDEN:
- None. The MCP cannot save, so these edits exist only in the open Studio session until the place is saved. This is the same save step as before, not a new gate.

TOTAL: 3 scripts modified (2 game, 1 test); 2446 + 927 + 610 lines
READY FOR REVIEW
