=== REVIEW REPORT ===
Cycle: voxelwars polish round, the premium Vault, build step 6 (code review)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-vault-code.md (not written by me; returned here for the Game Master to file verbatim)
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (sections 1-5 and 7, Script Modifications, Config, Data Flow); background architecture-town.md; chest contract from reports/v1/experience-designer-vault-chests.md (PIECES, HANDOFF)
Task: review the ten Vault scripts luau-scripter wrote this round (HubShowpieces new; MetaConfig, HubDress, HubWorldFx, ClientMain, WorldProbe, WorldHarness, DressControls, MapPrint, MetaHarness changed). Added mid-review: the body change in world/49_file_worldkit.luau (06670b40..c5f56a35).
Scope: MEDIUM. I read 1 script in full (HubShowpieces, 731 lines). I read 9 more by their full diff 4f55c315..06670b40 plus context: headers, module-level locals, tails, and every function the changes call or are called by (about 1,900 lines). I also read the world/49 diff and the filing loop it touches (about 260 lines). I checked 15 integration points. Out of scope: CrateService, PolicyGate, ReceiptService, MetaUI, HubLighting and ChestCutscene, all unchanged this round. I read them only where the new code meets them.
Completeness: GAP: the added mark bodies in WorldProbe (about 1,260 lines) and WorldHarness (about 640 lines) are Studio-only measurement logic. I read them by targeted scan, not line by line: Studio guards, every state write, the command dispatch, sampler bounds, planted controls and their restores. Their results are the scripter's C123 run. I read both tails (WorldProbe 2560-2698, WorldHarness 2440-2467). Every other in-scope Source was read to its last line, and the line counts match the manifest.
Play session: none. get_studio_state shows Edit, with only Edit available. I started nothing and saved nothing.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (2026-11-07T02:55:40Z, 122 scripts; remote-audit 0 with 0 handlers, exploit-lint 0, content-lint 0, schema-guard 0 at version 3, Selene 0, StyLua 0). There is nothing to judge. Studio still matches the gated tree. Edit read of all ten in-scope Sources: HubShowpieces 21541 bytes / djb2 2102689453, MetaConfig 82520 / 4191582694, HubDress 31047 / 3315634697, HubWorldFx 19181 / 1653947536, ClientMain 5692 / 2911753171, WorldProbe 89454 / 3222612816, WorldHarness 83477 / 2044757897, DressControls 18266 / 992165624, MapPrint 18151 / 1581442001, MetaHarness 132501 / 4130687603. All are --!strict, and all match the scripter's report and the committed mirror.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: An empty HideRefuseClasses list turns the hide's "never reach what a player uses" check off without a word
Location: ServerScriptService.Server.Services.HubDress:606-611   (mirror: ServerScriptService/Server/Services/HubDress.luau:606)
Expected: section 2 says a hide may never reach a ProximityPrompt, ClickDetector, SpawnLocation, Seat or VehicleSeat. A Layout that cannot prove that is skipped.   Actual: a missing list is refused. An empty table `{}` passes, so hideRefusal finds nothing, and any Hides row, prompt included, is hidden and made not solid.
Impact: none with the shipped rows (5 classes). One later config edit would let a hide make the Chests prompt's part, or a seat or spawn, invisible and non-solid in the town.
Fix: luau-scripter — refuse an empty list exactly as a missing one, then re-run the Edit dry run (CheckLayout hides 2) and C119. The fixtures use the real list, so they are unaffected.
Current code:
```lua
	local hides = layout.Hides or {}
	local refuse = layout.HideRefuseClasses
	if #hides > 0 and type(refuse) ~= "table" then
		-- With no list of what a player uses, no hide can be shown to reach none of it.
		table.insert(problems, "Hides needs HideRefuseClasses")
	end
```
Replacement code (complete block, paste as-is):
```lua
	local hides = layout.Hides or {}
	local refuse = layout.HideRefuseClasses
	if #hides > 0 and (type(refuse) ~= "table" or #refuse == 0) then
		-- An absent or empty list of what a player uses proves no hide safe.
		table.insert(problems, "Hides needs HideRefuseClasses")
	end
```

#2 [LOW]: HubDress.Hide is a second way to hide a live instance, and it skips checkTown's zone, drop and class checks
Location: ServerScriptService.Server.Services.HubDress:910-922   (mirror: ServerScriptService/Server/Services/HubDress.luau:915)
Expected: the town's hides go only through Layout.Hides → checkTown → runTown. The new API exists for C119's copies (scripter ISSUES #4).   Actual: Hide(target, refuseClasses) hides any instance it is handed, including one in Workspace.Map, with only the refusal test. Every caller today (DressControls:265, :279, :315) passes copies under an unparented Folder (DressControls:345).
Impact: none today; it is server-only and has no remote. It keeps "one path, one check" true for the next person who calls it.
Fix: luau-scripter — refuse a target inside the DataModel. C119's copies are outside it, so C119 is unchanged; re-run it.
Current code:
```lua
--[[
	One hide on any instance, for a check's copies (C119): refused, changing nothing, when anything in its reach is of
	one of refuseClasses; else hidden as the town's Hides rows are. Returns the parts hidden, or nil and why not. The
	town's own rows go through checkTown and runTown.
]]
function HubDress.Hide(target: Instance, refuseClasses: { string }): (number?, string?)
	local used = hideRefusal(target, refuseClasses)
	if used then
		return nil,
			target:GetFullName() .. " holds " .. used:GetFullName() .. ", which a player uses"
	end
	return hideAll({ target }), nil
end
```
Replacement code (complete function, paste as-is):
```lua
--[[
	One hide on a check's copy (C119), outside the DataModel: refused, changing nothing, when the target is in the place
	or anything in its reach is of one of refuseClasses; else hidden as the town's Hides rows are. Returns the parts
	hidden, or nil and why not. The town's own rows go through checkTown and runTown, and only there.
]]
function HubDress.Hide(target: Instance, refuseClasses: { string }): (number?, string?)
	if target:IsDescendantOf(game) then
		return nil, target:GetFullName() .. " is in the place; Hide is for a check's copies"
	end
	local used = hideRefusal(target, refuseClasses)
	if used then
		return nil,
			target:GetFullName() .. " holds " .. used:GetFullName() .. ", which a player uses"
	end
	return hideAll({ target }), nil
end
```

#3 [LOW]: Showpieces.AnswerSound names a Meta.Audio row that exists only under Theme.Cutscene
Location: ReplicatedStorage.Shared.MetaConfig:2054 (AnswerSound) and :1514-1530 (ChestRattle is defined only inside `if Theme.Cutscene.Enabled then`)   (mirror: ReplicatedStorage/Shared/MetaConfig.luau:2054)
Expected: Config section of the architecture: AnswerSound "ChestRattle", an existing row, played with every answer.   Actual: Polish is `POLISH_ENABLED and VOXEL3D_ENABLED`, which does not include Cutscene (Theme.luau:696). With Polish on and the cutscene off, Sfx.Play("ChestRattle") finds no row and plays nothing, with no warning. Both switches are IS_STUDIO today, so this cannot happen yet.
Impact: the day the switches split (Polish ships before Gate C), the knock goes silent and C123's Answer leg ("ChestRattle played once") fails.
Fix: luau-scripter — give the rattle a row inside the Polish block. It keeps the cutscene's row when that row exists, so it changes nothing today. The id is already verified (C3 clean).
Current code (insert directly after this line, MetaConfig:1536, inside `if Theme.Polish.Enabled then`):
```lua
	local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
```
Replacement code (that line plus the new rows, paste as-is):
```lua
	local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
	-- Showpieces.AnswerSound is the cutscene's rattle: a row here too, so the knock is heard without Theme.Cutscene.
	local audio = Meta.Audio :: any
	audio.ChestRattle = audio.ChestRattle
		or { Id = "rbxassetid://9119127069", Volume = 0.55, Speed = 1.1 }
```

#4 [LOW]: architecture-vault.md says three things the correct code does not do
Location: T-Interactive/games/voxelwars/architecture-vault.md, section 7 (Placed), Script Modifications (MapPrint, HubDress), Config table (Showpieces)
Expected / Actual: section 7 asks for "Front LookVector · (-1, 0, 0) ≥ 0.99". A Roblox LookVector is -Z, while section 1 makes the model front +Z. A correctly placed chest at yaw 270 has LookVector (+1, 0, 0) and would fail the literal test, so WorldHarness:492 tests the pivot's +Z, which is right. Script Modifications lists MapPrint as unchanged, but it gains the read-only Looks. Neither the Config table nor HubDress's API lists Easing, BindGraceSeconds, WriteDegrees, WriteValue or HubDress.Hide.
Impact: none on players. The next reader of the architecture would be misled.
Fix: architect — reword section 7 Placed to "the pivot's +Z (its -LookVector) · (-1, 0, 0) ≥ 0.99", add MapPrint.Looks and HubDress.Hide to Script Modifications, and add the four Showpieces keys to the Config table.

ADDED SCOPE (coordinator, mid-review): 1 item
A1: T-Interactive/games/voxelwars/world/49_file_worldkit.luau body, 06670b40..c5f56a35 (33 insertions, 9 deletions) — FINE, no fix.
- File: sha1 a746e2c5b3828bf898b276116d70097d7ba8e421 in the working tree and at c5f56a35, matching the designer's report. It is generated by tools/world/make_world_kit.py.
- The claim holds: a row with no part, no box name and no light name files exactly as before. The PIECES table (236 pieces) is byte-identical between the two commits, and no row in it carries `part`, `pivotSelf` or `name` (grep: 0). Hunk by hunk:
  - (a) The new kitMeshId loop adds entries only for rows with `part` (49:1139-1147).
  - (b) `apply` changes PivotOffset only for `pivotSelf` (49:1226-1228).
  - (c) The light name is `row.light.name or "Glow"` (49:1237-1239).
  - (d) `partName = row.part or row.key` gives row.key for every existing row, in the existing lookup, the rename, PrimaryPart and the points count (49:1260-1292).
  - (e) With no box names, `boxNames` is empty, so only `^Collision_%d+$` is destroyed and boxes keep "Collision_" .. i (49:1293-1306).
- The first kitMeshId loop now also records the chest children's names (Body, Lid, Lock, Crest, Spill_Pane). No key equals or is a prefix of those names, so matchKey never resolves to them.
- ATLAS4_ID and the `elseif row.atlas == 4` branch are not in the committed chunk. The generator writes them (make_world_kit.py:11159-11160, 11201-11203) only once WorldAtlas4 has an id. Until then it leaves out every atlas-4 piece (14518-14522), and with no atlas-3 id it leaves out atlas-4 pieces as well (14516). The chunk and its rows cannot disagree.
- Spill_Pane carries `neon`, so it gets Material Neon and TextureID "", as section 1 asks.
- `pivotSelf` only matters for a non-main part. On a main part, the model's pivot step at 49:1308-1318 would overwrite it. Today only the Crest uses it.
- The chest contract the chunk files matches HubShowpieces' PARTS and missingOf:
  - Body is the PrimaryPart; Lid, Lock, Crest and Spill_Pane are direct Model children.
  - Spill is a PointLight in Spill_Pane.
  - Hinge and Mouth are Attachments on Body.
  - Collision_Body.
- Hinge sign, checked by hand: 49 gives attachments world axes in the stored frame. At the half-turn pivot, Hinge X is the model's -X (world -Z at yaw 270), and CFrame.Angles(+a, 0, 0) about it lifts the front edge, which agrees with the designer's 0.878 / 0.980 studs at +15. The Crest's box is centred on its spin axis, and HubShowpieces spins the Crest about its own CFrame Y (part frame Y = world up), so the spin is true.

SCRIPTER ISSUES JUDGED:
- #3 (MapPrint.Looks added): ACCEPTED.
  - It is read-only: it reads Transparency, CastShadow, CanCollide, CanQuery and CanTouch of the parts and Enabled of the lights under a tag, and returns a sorted hash.
  - It needs only CollectionService and MapPrint's own pathOf. No contract line changed.
  - It lives in ServerStorage.VoxelTest, which loads only under Config.IsStudio.
  - It is required, because C114's Edit side cannot require MetaHarness (server services and Net).
  - Architect: see #4.
- #4 (extra keys, HubDress.Hide, HIDE_SWITCHES): ACCEPTED.
  - Easing (5 rows), BindGraceSeconds, WriteDegrees and WriteValue are tunables that section 3's prose names. They belong in config under the no-magic-numbers rule, and all of them sit inside the Polish block (MetaConfig:2037-2142).
  - HubDress.Hide: accepted, with the hardening in #2.
  - HIDE_SWITCHES is an engine-class list, not a tunable, so it stays in HubDress. It is a superset of section 2 (it adds Fire, Smoke and Sparkles), and every listed class has Enabled.
  - The `any` cast in hideOne is the cost of avoiding nine identical branches that Selene flags.
- #6 (front read as the pivot's +Z): ACCEPTED. It is correct against section 1; only section 7's wording is wrong (#4).
  - On centring, the designer's placed world boxes put the Wood's centre at (86.044, 73.000) and the Gem's at (86.012, 85.000). That is 0.044 and 0.012 off the plinth centres, inside the ±0.1 slack, so the real models should pass.
  - Confirm at the post-import re-run.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched. This round adds no purchase path and no PurchaseFinished handler (script_grep: ReceiptService comment, PassService's server-side re-check, both unchanged).
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: the paid Gem crate is gated on the server and fails closed, untouched (PolicyGate:40 `ArePaidRandomItemsRestricted == false`, mirrored at PolicyGate:27; CrateService:125). The new room greeting fails closed as well:
  - `PaidRandom = crate == nil or crate.PaidRandom ~= false` (HubShowpieces:509): a missing row or a missing field counts as paid random.
  - The Gem greets only when the attribute `== true` (HubShowpieces:217-219). Near (updateNear:223) and Answer (onTriggered:410) both require it.
  - A policy change re-evaluates at once (Init:636).
  - Meta.Crates.Rows: Wood PaidRandom false, Gem true (MetaConfig:711, 724).
- Free text between players: none. The place has 0 TextBoxes (Edit scan), and no text channel was added.
- Client-supplied amount/reward/position/outcome: none. No remote, handler or payload was added (remote-audit 0 handlers; no Instance.new of a remote in any diff). HubShowpieces and HubWorldFx are display only on this client.

VERIFIED CORRECT:
- Security:
  - No outcome theatre. HubShowpieces reads no wallet, price, odds, roll, LastBigRoll or MarketplaceService.
  - The Answer runs only on the local player's own press (`who ~= player` return, HubShowpieces:399-402). Near runs on this client's PromptShown.
  - The cutscene attribute (MetaUI:1416, local) only puts the chests to rest while the camera is at the stage.
  - Pace:
    - The breath is 0.26-0.31 Hz.
    - There is one knock per 1.2 s cooldown per chest (onTriggered:411), and the sound plays once per answered press.
    - Glints come at 0.25/s per anchor at random points.
    - There is no countdown, text or price in the room.
  - Hides: the server owns the hides and all solidity.
    - checkTown (HubDress:606-650) refuses a missing path, a dropped one (droppedUnder), one out of zone (the first segment must be in Layout.Zones; an empty path resolves to the map and fails here), one of the wrong class (Model, Folder or BasePart only), and one whose reach holds a refused class (hideRefusal:374 over the target and its descendants with IsA, so subclasses such as SpawnLocation, Seat and VehicleSeat are caught).
    - A bad row skips the whole town with one warning (runTown pcall).
    - hideOne (396-417) sets CanCollide false before CanQuery false and never touches CFrame, Size, tags or attributes.
    - Studio: CrateDisplay_Wood and _Gem hold 6 + 8 Parts and one PointLight "Glow" each, with nothing of a refused class.
  - The client writes only its own copies: Lid and Crest CFrame, Spill_Pane Transparency, and Spill Enabled, Brightness and Color (writePose 163-215, bind 523-527, forget 549-561).
  - Polish off: nothing new loads or runs.
    - All four MetaConfig hunks sit inside `if Theme.Polish.Enabled then` (1534-2440): Glow row :1661, Points :1873, Showpieces :2037, Hides :2429 and HideRefuseClasses :2431.
    - ClientMain requires HubShowpieces only in the Polish block (:78-80).
    - WorldProbe requires HubShowpieces, but WorldProbe loads only from HubWorldFx.Init under Config.IsStudio (HubWorldFx:483-485), and HubWorldFx loads only under Polish.
    - HubDress.Run runs only under Theme.Polish.Enabled (Main.server:141-149), and hideAll is called only in runTown (:766) under `layout.Enabled == true`.
- Data: no DataStore, schema or profile code touched; SCHEMA_VERSION 3.
- Memory and lifecycle:
  - HubShowpieces:
    - Init is guarded by `initialized` (629-633). Its connections live as long as the module: 3 player attributes, Heartbeat, the map attribute, DescendantAdded and DescendantRemoving.
    - Per-prompt connections are kept in `prompts` and disconnected on DescendantRemoving (608-619), with `shown` cleared.
    - `pieces` and `owners` are cleared in forget. `pending` is cleared in its deferred bind, which also refuses a model no longer in workspace. `warnAt` is cleared when its Model is removed. Every table is bounded by the showpieces and prompts present.
    - The Puff emitter: one per bind (HubWorldFx.MakeEmitter, Enabled false, Rate 0, Emit only), destroyed in forget. bind refuses a bound model, so a rebind always follows a forget, and emitters never accumulate.
    - The owners list is iterated with pairs semantics, so the Wood's nil Crest does not cut off light and mouth.
  - Per-frame work:
    - step returns at once while paused.
    - Range, low-end, reduced motion and policy are read every EvalSeconds.
    - Dormant and low-end write the rest pose once, behind the Resting flag.
    - Writes are thresholded at 0.01° / 0.005, so about 3-5 writes a frame in Idle.
    - The scripter measured 0.076 ms.
    - The policy, Mode and cutscene changes refresh at once (Init:634-636), so the rest pose lands within a Heartbeat.
  - HubWorldFx Point kind:
    - addSource guards `sources[anchor]` (:171-174).
    - It is matched last, after fire, fog, flies and banner (:413-445).
    - Range 45 applies to points only (:289). limitOf("Point") gives MaxSources 24 or LowEndSources 0 (:276).
    - Low-end cost is 0 from LowEndRate 0, so no point runs.
    - It is under the shared ParticleCap and the shared Mode and cutscene rules.
- Cross-system:
  - Studio: one StationPrompt under Workspace.Map with its part's Station = "Crates" (PromptAnchor).
  - Config.Anim.Polish.CutsceneAttribute = "CutsceneHidden" (Config:239), the same as HubWorldFx and HubLighting.
  - The Mode check is `== nil`, as in HubWorldFx:259-263.
  - Layout.AppliedAttribute is TownLayout.
  - Sfx.Play and Sfx.PlayCount exist (Sfx:60, :136). AudioMix builds rows from Meta.Audio (AudioMix:92), so #3's row would play in group Sfx.
  - HubLighting binds only Glow lights whose parent is a Glow.Lights row (HubLighting:314-322), so Spill has one writer. The old chests' Glow lights sit on a part named "Glow", which is no row, so no client relights a hidden chest.
  - No game code reads the CrateDisplay models except config (grep).
  - Require order has no cycle: HubShowpieces → HubWorldFx at module load; WorldProbe only from HubWorldFx.Init.
  - The hide runs before dressing, which changes floorsOf's input (CanCollide) only for parts their CrateDisplay tag already keeps. The scripter's C115 157/157 and 16/16 zones confirms it.
- Conventions:
  - --!strict is line 1 of all ten.
  - task.* only (task.defer, task.delay, task.spawn).
  - Instance.new then properties then Parent last (makeEmitter).
  - Every Vault tunable is a MetaConfig row; the test thresholds are named constants.
  - Names are descriptive.
  - The Studio setters assert IS_STUDIO: HubShowpieces._SetPaused, _SetLowEnd and _SetReduced (704-729); HubWorldFx._SetLowEnd, _SetPaused and _Choose; HubLighting._SetLowEnd and _SetPaused.
  - WorldProbe.Init asserts Config.IsStudio (2672-2673). The harness loads only under Config.IsStudio with ServerStorage.VoxelTest present (Main.server:171-190), and WorldHarness.Init asserts VoxelTest.
  - t123Policy writes only the test player's display attribute and restores it. Purchases stay on PolicyGate's server cache (CrateService:125), so even in Studio the hook cannot open a paid roll.
  - DressControls hides only copies under an unparented Folder (:345).
- Not confirmed (a static read cannot see these):
  - The model-dependent marks on the real chests: Placed, Idle's hinge sign and crest spin, FX with 16 real anchors and a lid glint riding the lid, C114 with MapTown +17, and C121 with the real Collision_Body. Step: the scripter's "RE-RUN AFTER THE REAL MODELS ARE PLACED" list, after Import 3D and world-builder placement. Watch the output for no `[HubShowpieces] … lacks` line.
  - The render cost of a moving lid that has CastShadow true (shadow-map updates). C118 measures script milliseconds only. Step: a phone or low-end frame-time read in the Vault (open risk V9).
  - The dropped-path refusal for Hides has no C119 fixture; I checked it by reading only (droppedUnder at HubDress:621). Step: add a fixture whose Hides path sits under a Drops row and expect "is dropped before it is hidden".
  - The engine docs say CanQuery false takes effect only when CanCollide is also false. If so, Collision_Body (CanCollide true, CanQuery false) still answers raycasts. This is the same pattern as every kit box. Nothing in the Vault depends on it, because the Chests prompt stands between the player and the chests. Step: a playtester raycast at a Collision_Body.
  - Whether the lid's hasp reads well against the static Lock at the 15° knock. That is for the look at Gate V and in play.
  - The WorldHarness planted controls (Body Transparency 0, Wood +0.5 y) restore inline without a pcall. A throwing read would leave the plant only in that play session's server copy, never in Edit.

WAITING ON AIDEN:
- None (Gate V, the Import 3D and the Vault look in play are already filed from the architecture; this review raises no new gate)

FIX ORDER: #1 and #2 are one HubDress edit; then re-run the Edit CheckLayout dry run and C119. #3 is an independent MetaConfig edit; then C123 Answer at the next play run. #4 is the architect's text. Run StyLua on both Sources (column 100, tabs) before the mirror-gate.

VERDICT: PASS
