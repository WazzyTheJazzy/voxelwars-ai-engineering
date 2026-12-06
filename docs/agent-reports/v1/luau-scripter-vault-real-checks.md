=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, the premium Vault, build step 7a (checks on the real chests)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704). list_roblox_studios gave the same id at the start and after every play start and stop. The 8 script hashes matched the prompt before I started; 122 scripts.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-vault-real-checks.md
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (section 7 Checks, PLAY-TEST WALKTHROUGH with its "As built" note, Risk Areas)
Mode: C complex feature, verification only. I changed test code only.
Task: run my re-run list from luau-scripter-vault-code.md (items 1-5) on the real chests, plus C119 in play with the new fixtures, C120 and C122. Report each check as PROVEN, FAILED or NOT RUN, with evidence.

READ THIS FIRST
- **C123 passes on the real chests: VaultMarks 7 of 7, and `check C123` passes (session 2).**
  - Session 1 failed Placed because of two test assumptions the stand-ins hid:
    - Every placed kit model carries the pipeline's `KitArt` attribute.
    - A spill's single MeshPart has the same name as its model.
  - I fixed both in ServerStorage.VoxelTest.WorldHarness. That is the only script I changed. No game code changed.
- **All the model-dependent marks are proven on the real models:**
  - Placed.
  - The well constants.
  - The Hinge sign: each lid's middle rises 0.089 and 0.113 studs.
  - The Crest turns about its own Y: 0.00002 studs of sideways drift in the lid's frame.
  - A FxGlint_ attachment on a moving Lid.
  - VAULT_POINTS 16.
- **Regression checks:**
  - These pass: C115, C116, C117, C118, C119 (Edit and play, with the dropped, emptyRefuse and in-place fixtures), C120, C121, C122 (ten visits, real presses), C34, C43 and C48.
  - **C114 did not run.** A Polish-off boot needs a temporary flip of `POLISH_ENABLED` in ReplicatedStorage.Shared.Theme. The permission classifier refused that edit as a change to a shared resource. I did not work around it, and Theme was never changed (42331 / 4249479984). The Edit side of C114 is read and ready (ISSUES #3).
- **Console:**
  - Both sessions show only the three ready lines.
  - No "[HubShowpieces] … lacks" line and no "[HubDress] town layout skipped" line.
  - The five "Asset content representation is being generated" lines are gone.
- **WellShaft is on (Enabled true), but in daylight you cannot see it.** Two screen captures from inside the Vault show no shaft under the open well. I did not touch the Beam. Whether it should show is Aiden's call on the look (ISSUES #4).
- **I made one mistake in session 1 (ISSUES #5).** A Server chunk required QueueService, which rebuilt ReplicatedStorage.Remotes. Everything that check C121's live bot run depended on was run again cleanly in session 2, and it passed.
- **End state:**
  - Studio is in Edit.
  - Nothing temporary is left: no DevPlayLock, no WorldBaseline or C114Edit attribute, no _ScripterVerify, no stand-ins.
  - Workspace.Map is 2011 parts as saved. MapTown is 1544 parts in 16 zones. WorldKit was not touched.
  - Nothing was saved, published or committed.

CHECKS
| Check | Result | Evidence |
|---|---|---|
| 1. Edit baseline, with `hidden` (fresh Config/MetaConfig/Theme clone, bug T68) | PROVEN | The clone holds Config, MetaConfig, Theme and MapPrint, plus HubDress and DressControls with their Config require pointed at the clone. Results: zones 17; contract 108 lines; expected 157 lines with 0 uncovered; source MapTown 16 zones and 1544 parts; statues 1 for each of the 6 modes; **hidden 14**; JSON 43,602 characters. In play `wBaseline` gave ok, items 108, controls true. The chunk is kept at scratchpad/edit-baseline.luau (ISSUES #6). |
| C119Edit (same clone) | PROVEN | DressControls.Run on the saved map took 0.72 s: 17 of 17 zones, fails []. Hides cases: correct "ok, hides 1"; dropped "…FixtureShow.Body is dropped before it is hidden"; emptyRefuse "Hides needs HideRefuseClasses"; light "…is a PointLight…"; missing "no …FixtureNothing to hide"; notListed "…is not in a Layout zone"; prompt "…which a player uses". In-place: "ServerStorage.WorldHarnessHideLive is in the place; Hide is for a check's copies". Real copies hid 14. |
| Edit CheckLayout dry run | PROVEN | Saved map, MapTown and fresh Layout: ok true, problems [], stats zones 16, hides 2, drops 31, adds 49, moves 57. |
| HubDress.Report().Layout.hidden | PROVEN 14 | Read through the harness: t123Begin gave hidden.reported 14, and C115 said "the Hides hid 14 parts". **Why world-builder got []:** an execute_luau Server chunk that requires HubDress gets its own fresh copy of the module (luau-notes, KNOWN GOTCHAS). That copy never ran Run(), so its Report() is the empty initial table. The harness holds the game's own instance. |
| 2. C123 Hidden | PROVEN | Both sessions: 14 parts at Transparency 1 with CastShadow, CanCollide, CanQuery and CanTouch false; no light on. HubDress reported 14 and the baseline wanted 14 (wantFrom "baseline"). Control: Wood.Body shown, fails only on "CrateDisplay_Wood.Body is seen or solid". |
| C123 Placed | PROVEN (session 2, after a test fix) | Session 1: FAILED on 4 lines, both test assumptions (ISSUES #1). Session 2, with the fix: fails []. Control: "Chest_Vault_Wood stands 0.500 over its plinth, 0.044 off its middle, -0.493 past its edge". Real numbers: Wood rise 0.0001, off 0.044, past -0.494, front 1.000. Gem rise 0.0001, off 0.004, past -0.200, front 1.000. Coin spill middle (-2.45, -1.63) from its plinth, rise 0.000. Gem spill (-2.49, 1.57), rise 0.000. One each of the four fx parts. |
| Placed: the WorldHarness well constants | PROVEN | ShaftTop (86.000, 221.300, 79.000): \|dx\| 0.000 and \|dz\| 0.000 against a half-width of 2.6. Highest new part top is 220.400 (FxAnchor_WellDust), under 221.5. In the client's raycast from the Vault floor (86, 203, 79), nothing up the well blocks the column. |
| Gem clearance to the kept Beam column | REPORTED | All parts in world extents: Wood 2.493500, Gem **2.200000** (exactly at the limit). No Placed constant compares this gap, so float noise cannot fail it. Nothing was loosened. |
| C123 Idle | PROVEN | Session 2 (session 1 the same within 0.003): Wood 0.0016 to 2.99999°, period 3.1999 s. Gem 0.00002 to 3.49999°, period 3.8000 s. Crest turned 145.1° (wants 145.8 ± 10%). Pane and light within 0.005 of the angle. Control (paused): 9 fails. |
| Idle: the Hinge sign | PROVEN | The lid's middle rises as the angle grows: Wood 0.089, Gem 0.112 studs (limit 0.01). Geometry agrees: each Hinge sits on the back top edge (Wood x 87.7, Gem x 87.85, with the front at -X). Its X axis is world (0, 0, -1), so +a lifts the front. |
| Idle: the Crest about its own Y | PROVEN | My client read over 3 s (77 frames) of the Crest in the Lid's frame. Sideways drift 0.00002 studs. Bob 0.0600 span (the row's 0.06). Its Y axis tilted 0.02°. It turned 107.5° about its own Y (wants 108). PivotOffset is 0; size 0.684 × 0.880 × 0.684, so its footprint is square about the axis. |
| C123 Near | PROVEN | Session 2: both near 0.312 s after the prompt showed (limit 0.55). Policy off: the Gem back in 0.548 s (limit 0.7) and the Wood stayed. Policy on: the Gem near in 0.313 s. Prompt hidden: Wood back 0.466 s, Gem 0.543 s (limit 0.9). Shown again: both 0.312 s. Control: "no Near with the prompt off". |
| C123 Answer | PROVEN | Two real E presses 0.4 s apart (user_keyboard_input). One answer each. Gem knock 0.0800 s after the Wood. Peaks: Wood 14.99° at 0.172 s, Gem 14.97° at 0.250 s. 22 puff particles; ChestRattle played once; cooldown proven by the player's own second press; CratesPanel shown. Control (paused, the probe's built-in press): no answer. The panel was closed with a real click on TitleBar.CloseButton (Visible false afterwards). |
| C123 Rest | PROVEN | t123Rest, then 16 s: the "vaultRest" mark has 0 fails. restMark adds a fail when its control passes, or when any Vault point emitter stays on in low-end. So the control failed first and the low-end path had 0 points on. The Client aggregator does not return the leg values. |
| C123 FX | PROVEN | The "vaultFX" mark has 0 fails. My own reading at the prompt: Point sources 16, 16 on, expected 115.2 (cap 250). The Wood Lid's FxGlint_1 moved from its rest (85.031, 208.594, 71.800) to (85.238, 209.004, 71.800) at 9.1°, which is 0.46 studs (the mark wants 0.1). WellShaft Enabled, Transparency 0.82 at its start. Well Glow on in the hub. 0 points from the Forge door. |
| FX: VAULT_POINTS 16 against the real anchors | PROVEN | MapTown in Edit has 16. Glints 13: Wood Body 1 and Lid 2; Gem Lid 2, Body 1 and Lock 1; spills 2 + 2; piles 2. Motes 2, WellDust 1. wPoints gave 16; HubWorldFx registered 16; mapPoints 16. |
| C123 | PROVEN | Session 2: "C123Server clean \| C123Client clean \| VaultMarks 7 of 7 \| hidden 14 parts, HubDress 14, wanted 14 (baseline); controls failed: Hidden 1, Placed 1 \| client marks passed: Answer,FX,Idle,Near,Rest". The sequence matched item 2, with the bridge and then t123Tally (7). Session 1: 6 of 7, failing only Placed (ISSUES #1). |
| C115 | PROVEN | "C115Server clean \| C115Controls clean \| 157 saved items, 157 live; 16 of 16 listed zones dressed; undressed as saved: HubWaypoints \| the Hides hid 14 parts". Controls: slotAttribute 2/0, keptAttribute 2/0, statuePart 1/0. |
| C116 (census includes Vault_Well_Light) | PROVEN | Edit Glow census of MapTown: 72, made of Brazier_A_Coals 4, Candle_Cluster_Pane 3, Chandelier_Iron_Pane 13, Forge_Hearth_Embers 1, Lantern_Hanging_A_Pane 12, Lantern_Post_A_Pane 16, Sconce_Candle_Pane 22 and **Vault_Well_Light 1**. Client: hub 72 of 72 on; lowEnd 18; match (BrightNoon) 0; back 72. 49 values each, 0 fails. wServerLight: 39 values, clean. `check C116` passed. |
| C117 (expect.Point = MapTown count) | PROVEN | Sources against the Edit reading {Fire 5, Fog 0, Flies 0, Banners 20, Point 16}: 0 fails, AmbFire 5, tagged 5. FogPick from 6 points: town by day, none picked. At the Forge door (57.7, 204.7, 12.4): hub 10 emitters (130.1), lowEnd 10 (65.0), off 0, back 10, banners 5 of 20 swaying. Leaves 2. Wobble 1.5 peaks a second, 7.8%. Fire loop 1 from inside the forge at (79.4, 204.7, 15.9). VaultFx in the Vault: hub 16 of 16 (115.2), lowEnd 0, off 0, back 16. "C117Sources clean \| C117Client clean \| the map has 16 Vault point anchors". |
| C118 (cost with MeshParts) | PROVEN | Server: 1836 parts against the aim of 3500 (moved in 1544, kept old 253, runtime 39); MapTown empty after dressing; 1222 of the 1836 are MeshParts. Client, in the Vault with both real chests Idle: HubShowpieces 0.0719 and 0.0660 ms, all three modules 0.210 and 0.190 ms, paused 0 / 0 / 0. Frames 39.0 ms (about 26 fps in this Studio window). Not a phone measurement. |
| C119 in play (with dropped, emptyRefuse and in-place) | PROVEN | wControls fails []. The same 7 cases as Edit, word for word; inPlace refused; real copies 14. "C119Server clean \| C119Edit clean \| the Edit run tried 17 of the saved place's 17 zones". |
| C34 | PROVEN | "map parts=1836 spawn dot=1.00 town failed=[]". At boot the map had **1828** (1811 + 17, as the design predicted). The 8 more are run-time items that appeared after boot (runtime 39 in C118). |
| C43 | PROVEN | "variants=22 mapsUnreadable=66 lampShadows=6 others=72 held=checked failed=[]". The 3 new lights are shadowless. |
| C48 (the kept Beam through the well) | PROVEN | "bigRoll at 4.57s (reveal 4.30s) early=0; restricted code=policy; prompts=1; failed=[]". On the client in the Vault, CrateStage.Beam went to 0.35 from 4.50 s to 7.46 s (3.0 s), then back to 1.00. A ray up the well from the floor hits nothing. |
| C120 | PROVEN | Session 1, before ISSUES #5: "C120Client clean \| C120Labels clean \| C120Server clean \| C120Queue clean \| queue none>BedWars>SkyWars>none". The 8 marks on the six real statues (real, modeHidden, modeBack, cutHidden, cutBack, picker 6 of 6, presses, hub) each had 0 fails. The presses used the InputHold transport (triggerMark's own). Session 2, real E at the real SkyWars statue: the server queue went SkyWars, and a second E gave nil. Stand-in controls not rerun (ModeStatues unchanged). |
| C121 | PROVEN | Session 2, clean: "C121Server clean \| 1830 walks, 179 open, 1651 blocked … 3 grazing; isolated 0; groups 61 \| forced 01-06: chosen 20, shut again 0 \| planted on 01-02: shut true, chosen 0; taken away: open true, chosen 21 \| … 0 stops offered none \| C121Bots clean \| 2 bots for 120 s: 27 walks started; 912 studs walked; stuck 0; resyncs 0; nowhere 0; 0 left". 91 of 91 intended walks open; doorCrossers 2. wHubWalks took 88.4 s. Session 1 also passed. |
| C122 (ten-visit town walk, real presses) | PROVEN | "C122Server clean \| C122Client clean \| TownVisits 10; presses 9; Crates@21.4, Upgrades@47.7, Shop@72.7, Portal@95.3, Index@118.8, ClassesEntrance@143.7, ClassesBay@162.9, Locker@188, HallOfFame@218.1, TrainingGate@248.1". Every walk used character_navigation. Every press was a real E after turning the camera to the prompt. All seven panels were closed with a real click on TitleBar.CloseButton. The Hall of Fame was reached over (-48, -94), 9.2 studs from the plate. The gate E entered Training (Mode = Training). The town mark has 0 fails: all 6 rooms entered, faded and back, and all 7 panels shown. Transport: at the Crates station I turned the root in place once (rotation only). |
| C114 (Polish-off boot) | NOT RUN | The edit to Theme's `POLISH_ENABLED` was refused by the permission classifier (ISSUES #3). Edit side is read: Looks 14 parts, 2 lights, hash 3984195770 (equal to the last run's Polish-off reading). Sources MapV2 15 zones / 1045 parts and MapTown 16 zones / **1544** parts (1527 + 17). Map zones 17. |
| 5. Console, every play session | PROVEN | Sessions 1 and 2, read after boot, after C48 and at the end: `[BotHarness] ready`, `[MetaHarness] ready`, `[VoxelWars] Server ready with 6 modes`. Session 2 also has one MCP tool line about my Scriptable camera being reset. No "[HubShowpieces] … lacks", no "[HubDress] town layout skipped", no warnings or errors. |
| The "Asset content representation is being generated" lines | GONE | None in either session. The atlas drew on the chests in the capture. |
| The shaft in a screen capture | CAPTURED, NOT VISIBLE | Two captures in play from inside the Vault at clock 13.5. Camera (71, 206, 79) toward the chests: both chests and the spills drawn, no shaft in front of the door. Camera (73, 204, 79) up at the well: sky in the oculus, no shaft below it. Display awake: RenderStepped 26/s, viewport 2385x1025. |

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.WorldHarness (ModuleScript; newline count 2467 -> 2488, Studio split 2468 -> 2489; 83477 -> 84183 bytes; djb2 2044757897 -> 548109856) [surgical, 5 hunks in one multi_edit]. Test code only. The reason is the real models (ISSUES #1).
  - New constant `VAULT_KIT_ATTRIBUTE = "KitArt"`, with a comment: it is the town-art pipeline's mark on every kit model it places.
  - New helper `outermost(found)`: the found instances that no other found one holds.
  - Placed uses `outermost(named(room, …))` for chests and spills, so a kit piece whose single mesh shares its model's name counts once.
  - `pieceFails` ignores `KitArt` on the piece's top instance only. Any other attribute, or any tag on any instance, still fails.
  - No threshold, slack or constant changed.
  - Verified:
    - Read back 84183 bytes / 548109856, `--!strict` on line 1, `return WorldHarness` last.
    - The new strings are present and the three old strings are gone.
    - A local copy built from the mirror with the same 5 edits matches byte for byte. On it, StyLua `--check` (games/voxelwars/stylua.toml) passed, and Selene (selene.toml, std roblox) gave 0 errors, 0 warnings, 0 parse errors.
    - Session 2 required the new file (84183 / 548109856 in play), and Placed passed while its control still failed.

REMOTES:
- None. No remote, payload or handler was added or changed.

INTERFACE CONTRACT:
- Attributes read, none added:
  - ServerStorage.VoxelTest VaultMarks and TownVisits, written by WorldHarness, in play only.
  - Player WorldProbeVault and WorldProbeTown, written by WorldHarness, in play only.
- Config keys: none changed.
- Authority: unchanged. The test change reads only; it writes nothing new.

INSTANCES CREATED:
- None persist. Temporary ones, all removed and proven gone in the final Edit read:
  - Edit:
    - ServerStorage._ScripterVerify (clone folders, destroyed in the same chunk, twice).
    - VoxelTest attributes WorldBaseline (43,602 characters) and C114Edit (3,668 characters).
    - ServerStorage DevPlayLock "vault-real-checks-scripter 1794057278".
  - Play only, gone with each session:
    - VoxelTest `_ScripterWalks` and `_ScripterC48`.
    - Player `_ScripterC120`.
- Final read:
  - VoxelTest attributes [].
  - No DevPlayLock on Workspace, ServerStorage or ReplicatedStorage.
  - No _ScripterVerify or WorldHarnessHideLive; 0 stand-ins.
  - No attribute on Workspace or Workspace.Map.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; StatsService SCHEMA_VERSION 3)

FIXES APPLIED:
- N/A (verification run). The one test fix is under SCRIPTS MODIFIED and ISSUES #1.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Only WorldHarness was written (84183 / 548109856). The final Edit read shows these unchanged:
  - HubShowpieces 21541 / 2102689453
  - HubDress 31232 / 653562046
  - MetaConfig 82775 / 670653174
  - HubWorldFx 19181 / 1653947536
  - WorldProbe 89454 / 3222612816
  - DressControls 20160 / 3758591380
  - MetaHarness 132501 / 4130687603
  - MapPrint 18151 / 1581442001
  - ClientMain 5692 / 2911753171
  - Theme 42331 / 4249479984
  - 122 scripts in all.
- [x] Remote cross-reference (R1): no remote touched.
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1, untouched.
- [x] Every handler (E5, R3): no handler touched.
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3.
- [x] No magic numbers outside Balance in game code. The new test constant is named. No loadstring (E3); no permission flag (E2).
- [x] Instances proved: final Edit read as listed under INSTANCES CREATED. Map 2011, MapTown 1544 in 16 zones.
- [x] get_console_output clean in both play sessions and in Edit.
- [ ] Full Foreman mirror-gate on the changed tree
  Not run. Mirroring is the Game Master's. I ran StyLua and Selene on the exact bytes; WorldHarness has no remote and no DataStore.

ISSUES:
#1 [LOW]: C123 Placed assumed stand-in shapes the real kit models do not have (test code, fixed)
Location: ServerStorage.VoxelTest.WorldHarness, placedRead and pieceFails
Expected: Placed passes on the real chests.   Actual (session 1): 4 fails:
- "…Chest_Vault_Wood has a tag or an attribute" and the same for Chest_Vault_Gem. The cause is `KitArt = Chest_Vault_*` on each top Model. The pipeline puts it on every kit model it places (37 of 41 in the Vault's Interior), and its re-run clears models by it.
- "2 Coin_Spill_Plinth under CrateStage.Building.Interior, wants one on its plinth" and the same for Gem_Spill_Plinth. The cause is a Model whose one MeshPart has the same name.
Impact: none on players. C123 could not reach 7 on the real models.
Fix: luau-scripter — done (SCRIPTS MODIFIED). The two load-bearing hunks:
```lua
local function outermost(found: { Instance }): { Instance }
	local out: { Instance } = {}
	for _, d in found do
		local inner = false
		for _, other in found do
			inner = inner or (other ~= d and d:IsDescendantOf(other))
		end
		if not inner then
			table.insert(out, d)
		end
	end
	return out
end
-- in pieceFails:
		local attributes = d:GetAttributes()
		if d == model then
			attributes[VAULT_KIT_ATTRIBUTE] = nil
		end
		if #CollectionService:GetTags(d) > 0 or next(attributes) ~= nil then
```
The Game Master should mirror it and run mirror-gate; luau-reviewer should judge it.

#2 [LOW]: Architecture section 1 says "no tags, no attributes" on the new pieces
Location: architecture-vault.md, section 1 (Fixed for both chests) and section 7 (Placed: "No tag or attribute")
Expected: the wording matches the pipeline.   Actual: every placed kit model carries KitArt, which nothing in game code reads (`grep KitArt` over the mirror finds nothing). HubDress's keep rules use KeepAttributes only.
Impact: none.
Fix: architect — change it to "no tags and no attributes, except the town-art pipeline's KitArt on the placed model".

#3 [MEDIUM]: C114 (Polish-off boot) not run: the temporary Theme flip was refused
Location: ReplicatedStorage.Shared.Theme line 21, `local POLISH_ENABLED = IS_STUDIO`
Expected: boot once with it set to `false`, read, then restore byte for byte (the procedure of the last two runs).   Actual: the permission classifier refused multi_edit on Theme ("Modify Shared Resources"). I made no other attempt, and Theme is unchanged.
Impact: unproven: with Polish off, the kept chests show as saved and nothing new loads. The code paths C114 guards are unchanged since its last PASS (this run changed no game code). MapTown's +17 is confirmed on the Edit side (1544).
Fix: Game Master — run it with a grant for that one edit, or by hand:
- Rebuild the Edit reading with scratchpad/edit-baseline.luau, or re-read MapPrint.Looks / Sources / Zones.
- Edit Theme line 21 to `false`, then start play.
- Server checks:
  - `H("c114Looks")`: 14 parts, 2 lights, hash 3984195770.
  - MapPrint.Zones(Map, RUNTIME) equal to Edit for 17 of 17 zones.
  - MapPrint.Sources: MapTown 1544 parts in 16 zones.
  - Theme.Polish.Enabled false, no TownLayout, `t123Begin` answers "unknown command".
- Client checks: no WorldProbe.Run, 0 Vault emitters.
- Stop play and restore line 21. Verify 42331 / 4249479984.

#4 [LOW, a look question]: WellShaft is on but cannot be seen in daylight
Location: Workspace.Map.CrateStage.Building.Interior.Vault_Well_Light.WellShaft
Expected (design): a soft shaft of light from the ceiling well.   Actual: Enabled true, Transparency 0.82 at its start (0.82 / 0.88 / 0.95), LightEmission 0.6. In two in-play captures at clock 13.5 nothing shows under the open oculus or in front of the vault door. This matches world-builder's two attempts.
Impact: the room shows no shaft. Nothing is broken.
Fix: Aiden decides at the Vault look; architect / experience-designer then set the Transparency row (for example a start near 0.6). I changed nothing.

#5 [LOW, process]: Session 1: a Server chunk required QueueService, which rebuilt ReplicatedStorage.Remotes
Location: my execute_luau (Server) after C120, meant to read the queue
Expected: no fresh require of a module that pulls in Net (luau-notes KNOWN GOTCHAS).   Actual: `require(QueueService)` built a fresh Net, which destroys and recreates Remotes. That spoiled remote traffic for the rest of session 1.
Impact on this report:
- Evidence taken before it stands: C123 client marks, C115-C120, C34, C43, C48.
- After it, I ran only C121's live bot run (server-side) and stopped.
- Session 2 reran C123 in full, C121 in full, C122 and the real statue E, all clean.
Fix: luau-scripter — read queues through `H("wStatueServer").myQueue`, as I did in session 2.

#6 [LOW]: The Edit baseline chunk is still rebuilt by hand each run
Location: the WorldBaseline / C114Edit chunk (bug T68)
Expected: a kept chunk.   Actual: I rebuilt it and left a copy at C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\edit-baseline.luau. It builds { zones, contract, expected, source, statues, hidden, controls } and C114Edit with the fresh clone.
Impact: the next run may build a stale baseline again.
Fix: Game Master — file it in the repo (for example games/voxelwars/tools/checks/edit-baseline.luau).

#7 [LOW, procedure]: C117's Sources and FogPick share a mark key when given the same label
Location: WorldProbe run(): both write `marks["src" .. label]`
Expected: C117Sources with 2 marks.   Actual: with label "town" for both, the second overwrote the first ("only 1 marks"). With FogPick labelled "fog" there were 2 marks, both clean.
Impact: none, once the labels differ.
Fix: Game Master — write "Sources town / FogPick fog" into the C117 procedure.

#8 [LOW, unverified observation]: In Training, a real click on MatchHud.InfoPanel.LobbyButton did not return to the lobby; the L key did
Location: PlayerGui.MatchHud.InfoPanel.LobbyButton ("[L] Lobby")
Expected: the click returns to the hub.   Actual: after a user_mouse_input click on the button, Mode was still Training 3 s and 5 s later. The L key returned me at once. It may be first-person mouse lock swallowing GUI clicks under the MCP transport. I did not investigate.
Impact: perhaps a click target that does nothing for mouse players in Training.
Fix: computer-player / Game Master — try the click in a real session before anyone treats it as a bug.

WAITING ON AIDEN:
- None new.
  - The shaft question (ISSUES #4) belongs to the existing studio_ui ask "Vault look". The ask can now say: "the light shaft does not show in daylight".
  - The WorldHarness test fix exists only in the open Studio session until the place is saved. That is the same save step as before, not a new gate.

TOTAL: 1 script modified (test code), 2488 lines (+21)
READY FOR REVIEW
