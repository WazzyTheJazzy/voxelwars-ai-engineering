=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 VFX build step 3, APPLY (revision 2, reviewed and accepted)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704, Team Create; universe 10773531246). Re-listed first: same id, Edit. The id did not change during the run.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-step3-apply.md
Architecture: reports/v1/luau-scripter-s11-step3-prep.md ("## Revision 2": apply table, hard edges, rollback). Reviews: luau-reviewer-s11-step3-a.md (PASS) and luau-reviewer-s11-step3-b.md. Spec: roblox-architect-slice11-vfx.md.
Mode: B targeted fixes (apply only: the 17 prepared steps as prepared, no code of my own)
Task: apply the 17 prepared steps to Studio (Edit) in summary.json order, read back after each step, stop at the first mismatch.

All 17 steps applied, in order. Every one read back equal to summary.json "after", and so did the place digest after every step. Final: scripts=152, digest 1169162929.
- No step failed. No transcription retry was needed, and nothing was reverted.
- The WardrobeStage and WardrobeProbe whole alternates were not used: their 13-edit and 8-edit lists applied directly.

HOW THE WRITES WERE MADE (read this first; it differs from the earlier applies):
- **Writer.** Each step was one guarded `execute_luau` (Edit) chunk, not `multi_edit`. It applies the same `edits/<Name>.json` list with the same rules: edits in order, each `old_string` found by plain `string.find`, and it must occur exactly once at its turn (overlaps counted, as replay.mjs counts them). It then assigns `Source` once. A create is `Instance.new("ModuleScript")`, then Name, Source, then Parent, under the summary.json parent.
- **Guard.** Nothing is written unless every check passes inside Studio, before the write:
  1. every old and new string's bytes and djb2 equal the JSON's;
  2. the target is unique by name at each level of its path;
  3. the live Source equals summary.json "before" (bytes and djb2);
  4. each old_string is unique at its turn;
  5. the result's bytes and djb2 equal "after" (a create's whole Source equals "after").
  - On a mismatch the chunk returns "nothing written" and names the bad string or the 50-line block. That never happened.
  - With `multi_edit`, a slip in a `new_string` would have landed in the place and needed the whole orig/ file re-applied. With the guard, a slip could not land at all.
- **Transcription aid.** Runs of U+2500 (the section-rule lines) were written in the chunk as `@R<n>@` and expanded in Studio with `string.rep(utf8.char(9472), n)`. The chunks are pure ASCII. The guard's hashes are over the expanded text, so the bytes that landed are the prepared bytes. U+2500 is the only non-ASCII in the 17 files.
- **Chunks.** They were generated offline from `edits/*.json`. The generator checks every list against orig/ and new/, and the chunks are Selene parse-clean (0 errors, 0 parse errors).
  - The generator, the 17 chunks and the step log are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-apply\ (gen.mjs, chunks\01-Theme.luau ... chunks\17-MetaHarness.luau, log.txt).
- **Read-backs.**
  - Each write chunk read the whole Source back right after assigning it: bytes/djb2/lines, line 1, the last line, and the empty final segment (the file ends in LF).
  - Then `calc\readback-hash.luau` ran as its own call. Per step I sent its code with the 22-line comment header left out (the code is byte-for-byte the file's). The final run sent the file verbatim, header included.
- **Step 5 hard edge.** The Wear chunk first re-checked that ReplicatedStorage.Shared.CosFx exists, is a ModuleScript and reads 22632/2649558527. Only then did it touch Wear. That is the live edge Theme, then CosFx, then Wear.

PRECONDITIONS (02:24:04Z, before any write): all met
- `list_roblox_studios`: one studio, 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da, "VoxelWars (placeId: 102398406188704)", Edit, persistedToCloud.
- `get_studio_state`: Edit only (Available DataModels: Edit).
- ServerStorage DevPlayLock: nil.
- readback-hash.luau: scripts=147, digest 2384208247, and all 12 modified targets at "before":

| Script | Before (bytes / djb2 / lines) | Last line |
|---|---|---|
| Theme | 80986 / 1710031355 / 2175 | return Theme |
| MetaConfig | 116600 / 2384904828 / 3424 | return Meta |
| Net | 4937 / 4239559536 / 146 | return Net |
| Wear | 25870 / 1486922534 / 747 | return Wear |
| WardrobeRules | 33824 / 3729675930 / 956 | return WardrobeRules |
| KitArt | 18385 / 799815528 / 541 | return KitArt |
| Main | 8414 / 3011824103 / 231 | the Server ready print |
| ClientMain | 6167 / 430563413 / 176 | end |
| WardrobeStage | 73945 / 2372827079 / 2206 | return WardrobeStage |
| Wardrobe | 62155 / 1429411323 / 2116 | return Wardrobe |
| WardrobeProbe | 103999 / 2223426169 / 3058 | return WardrobeProbe |
| MetaHarness | 135788 / 448044665 / 4250 | return MetaHarness |

- The 5 new scripts do not exist: no instance anywhere in the place is named CosFx, CosFxService, CosmeticFx, FxProbe or FxHarness.
  - Their 4 parents exist as Folders: ReplicatedStorage.Shared, ServerScriptService.Server.Services, StarterPlayer.StarterPlayerScripts.Controllers and ServerStorage.VoxelTest.
- ServerStorage.KitArt.Fx holds 34 templates (34 Folder children).
- Theme lines 1-40, joined by LF: 1670 bytes, djb2 1883610587. This equals orig/ and new/ offline.
  - Line 25 is `local KIT_ART_ENABLED = IS_STUDIO`.
  - Line 28 is `local WARDROBE_ENABLED = IS_STUDIO`.

APPLY, step by step (every write chunk returned WRITTEN or CREATED on its first send):

| Step | Script | Write | Read back (bytes / djb2 / lines) | = after | readback-hash (UTC) | scripts | digest | = table |
|---|---|---|---|---|---|---|---|---|
| 1 | Theme | 3 edits | 85134 / 3205997491 / 2256 | yes | 02:25:12Z | 147 | 1786346820 | yes |
| 2 | MetaConfig | 3 edits | 121602 / 3513523754 / 3516 | yes | 02:26:14Z | 147 | 2724739992 | yes |
| 3 | Net | 2 edits | 5581 / 2444474199 / 154 | yes | 02:27:02Z | 147 | 1633526321 | yes |
| 4 | CosFx | create ModuleScript under ReplicatedStorage.Shared | 22632 / 2649558527 / 675 | yes | 02:29:04Z | 148 | 1544563558 | yes |
| 5 | Wear | 6 edits (after the CosFx re-check) | 27860 / 3240711369 / 788 | yes | 02:30:05Z | 148 | 3812104703 | yes |
| 6 | WardrobeRules | 2 edits | 34632 / 3275315554 / 970 | yes | 02:30:53Z | 148 | 1684699474 | yes |
| 7 | KitArt | 5 edits | 26928 / 3869616775 / 765 | yes | 02:32:06Z | 148 | 2454878632 | yes |
| 8 | CosFxService | create ModuleScript under ServerScriptService.Server.Services | 18560 / 249251842 / 548 | yes | 02:33:38Z | 149 | 3324783312 | yes |
| 9 | Main | 2 edits | 8977 / 1827441281 / 246 | yes | 02:34:19Z | 149 | 606230125 | yes |
| 10 | CosmeticFx | create ModuleScript under StarterPlayer.StarterPlayerScripts.Controllers | 37072 / 4009737645 / 1227 | yes | 02:37:01Z | 150 | 2839825752 | yes |
| 11 | ClientMain | 1 edit | 6480 / 1178519403 / 183 | yes | 02:37:55Z | 150 | 122066896 | yes |
| 12 | WardrobeStage | 13 edits (list, not the whole alternate) | 78387 / 898509489 / 2308 | yes | 02:39:02Z | 150 | 983699058 | yes |
| 13 | Wardrobe | 6 edits | 63377 / 3269679286 / 2140 | yes | 02:39:51Z | 150 | 3270591957 | yes |
| 14 | WardrobeProbe | 8 edits (list, not the whole alternate) | 116695 / 156574414 / 3440 | yes | 02:41:43Z | 150 | 2095884322 | yes |
| 15 | FxProbe | create ModuleScript under StarterPlayer.StarterPlayerScripts.Controllers | 40996 / 2728483394 / 1150 | yes | 02:44:27Z | 151 | 2679632828 | yes |
| 16 | FxHarness | create ModuleScript under ServerStorage.VoxelTest | 40090 / 2625555237 / 1229 | yes | 02:47:13Z | 152 | 1329692516 | yes |
| 17 | MetaHarness | 2 edits | 136255 / 4112799438 / 4264 | yes | final run below | 152 | 1169162929 | yes |

- Every step's own read-back showed line 1 `--!strict`, the expected last line (summary.json lastLine) and an empty final segment, so every file ends in LF.
- Each readback-hash run also listed every target already applied at its "after" value and every later target still at "before". DevPlayLock was nil and KitArt.Fx was 34 at every run.

FINAL (02:48:11Z, calc\readback-hash.luau sent verbatim): scripts=152 digest=1169162929 DevPlayLock=nil KitArt.Fx=34. All 17 targets are at "after":
- CosFx 22632/2649558527/675, MetaConfig 121602/3513523754/3516, Net 5581/2444474199/154, Theme 85134/3205997491/2256.
- WardrobeRules 34632/3275315554/970, Wear 27860/3240711369/788, Main 8977/1827441281/246.
- CosFxService 18560/249251842/548, KitArt 26928/3869616775/765, FxHarness 40090/2625555237/1229, MetaHarness 136255/4112799438/4264.
- ClientMain 6480/1178519403/183, CosmeticFx 37072/4009737645/1227, FxProbe 40996/2728483394/1150.
- Wardrobe 63377/3269679286/2140, WardrobeProbe 116695/156574414/3440, WardrobeStage 78387/898509489/2308.

THEME SWITCH LINES (lines 1-40, joined by LF):
- Before step 1: 1670 / 1883610587.
- Step 1's chunk computed it again on the Source it read, and on the Source it wrote: 1670 / 1883610587, both.
- At the end: 1670 / 1883610587.
- Line 25 `local KIT_ART_ENABLED = IS_STUDIO` and line 28 `local WARDROBE_ENABLED = IS_STUDIO` are byte-identical before and after.

FIRST AND LAST LINES, all 17 (one read-only chunk after the final read-back):
- Every file has `--!strict` on line 1, ends with LF, and has no CR.
- Every file is the only child of that name under its parent.
- Last lines:
  - `return <Module>` for the 15 that return a module (MetaConfig's is `return Meta`);
  - Main: `print(string.format("[VoxelWars] Server ready with %d modes", #modes))`;
  - ClientMain: `end`.
- ClassNames and parents:
  - Main is a Script and ClientMain a LocalScript (its parent is StarterPlayerScripts). The other 15 are ModuleScripts.
  - `search_game_tree` (LuaSourceContainer) lists the 5 new ones as ModuleScripts at ReplicatedStorage.Shared.CosFx, ServerScriptService.Server.Services.CosFxService, StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx, StarterPlayer.StarterPlayerScripts.Controllers.FxProbe and ServerStorage.VoxelTest.FxHarness.
- **ModuleScript syntax.** A syntax error in a ModuleScript does not show in Edit until the module is required, and no game module was required here. So the console cannot prove syntax for these.
  - What does prove it: every applied Source is byte-identical to the reviewed new/ files (equal bytes and djb2 for all 17).
  - The prep proved those same bytes Selene-clean (0 errors, 0 warnings, 0 parse errors), StyLua-clean, and MIRROR GATE PASSED over 152 scripts.

WHAT I RAN (in order; all Studio calls Edit, all read-only except the 17 guarded writes):
1. Offline, in node:
   - read summary.json, the edit lists and readback-hash.luau;
   - generated the 17 guarded chunks (gen.mjs checks every list against orig/ "before" and new/ "after");
   - Selene-parsed the chunks;
   - confirmed no `@R<n>@` text and no `]==]` in any Source, and that U+2500 is the only non-ASCII.
2. `list_roblox_studios`, `get_studio_state`, a `get_console_output` baseline, then readback-hash.luau.
3. One read-only precondition chunk: the 5 new names anywhere in the place, their parents, Theme lines 1-40, and the KitArt.Fx children.
4. Steps 1-17: each was its guarded write chunk, then readback-hash.luau.
5. The final verbatim readback-hash.luau, then one read-only chunk for the first and last lines, LF, CR, class, parent, unique names and Theme lines 1-40.
6. `get_console_output`, `get_studio_state` (Edit only), and `search_game_tree` for the 5 new scripts.

What I did not do:
- No `require` of a game module, no play session, no save, no publish.
- No Studio shortcut through user_keyboard_input.
- No other script or instance was touched. Each chunk ran in seconds.
- Nothing was mirrored, committed or written in the repo except this report.

CONSOLE (`get_console_output` after the apply):
- It is the same set of lines as the pre-apply baseline, and nothing new appeared.
- No line names any of the 17 scripts.
- Every line predates this run:
  - "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)" and "[VoxelWars] Server ready with 6 modes" (an earlier play session);
  - the Assistant plugin notice "Assistant plugin version changed from 5fbaca9 to ef6b1b3 ..." (2 lines);
  - "ContentId: rbxassetid://85397430223604 failed ..." (3 lines);
  - "rbxassetid://1 ... not found" and "Failed to load sound rbxassetid://1" (6 lines);
  - "[KitAssets] no Wearables template Head_Beanie" (5 lines);
  - three "execute_luau changed camera type" lines;
  - "AssistantCommand:3: invalid argument #2 to 'insert' ..." and "GuiTexture is not a valid member of "Enum.DeveloperMemoryTag"", each with a Stack block (earlier MCP chunks, not this run's);
  - "[ChestCutscene] ... CutsceneProbe: a planned error" and "[ChestCutscene] Assets.Models.Chest_Wood is missing, using the 2D reveal".

SCRIPT ANALYSIS: not read.
- Script Analysis is a Studio UI panel the MCP cannot read, so no strict-mode warning on the 17 scripts has been seen.
- It stays re-check item 5 (prep revision 2, both reviews). A finding goes back to luau-scripter as a fix.

SCRIPTS CREATED:
- game.ReplicatedStorage.Shared.CosFx (ModuleScript, 675 lines) — Slice 11's pure effect rules (Template, Pick, Order/IndexOf/IdAt, Budget, SceneSum, Rank, TrailLook, CardImage, Validate). 22632 / 2649558527.
- game.ServerScriptService.Server.Services.CosFxService (ModuleScript, 548 lines) — the server's kill and win effect decisions and sends (FireClient only), booted by Main when Theme.KitArt is on. 18560 / 249251842.
- game.StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (ModuleScript, 1227 lines) — the client effects under one budget (auras, streams, item effects, kill and win one-shots, room previews), started by ClientMain when Theme.KitArt is on. 37072 / 4009737645.
- game.StarterPlayer.StarterPlayerScripts.Controllers.FxProbe (ModuleScript, 1150 lines) — the client half of C134 (Studio only). CosmeticFx.Init loads it by FindFirstChild. 40996 / 2728483394.
- game.ServerStorage.VoxelTest.FxHarness (ModuleScript, 1229 lines) — C134's twelve marks and the t134 commands (Studio only). MetaHarness loads it. 40090 / 2625555237.

SCRIPTS MODIFIED (each as prepared, every edit from edits/<Name>.json):
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2175 -> 2256 lines) — Theme.Fx.Cos rows; Wardrobe Boxes.WidePhone and Shots.Wide.PhoneBox. The switch lines are untouched. [surgical, 3 edits]
- game.ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3424 -> 3516 lines) — the CosmeticRow Set and Fx type fields. Gated on Theme.KitArt.Enabled: the KillFx, Aura and WinFx slots, the 21 rows, ItemFx, 2 Gaps rows and Copy.ItemFx. [surgical, 3 edits]
- game.ReplicatedStorage.Shared.Net (ModuleScript, 146 -> 154 lines) — KillFx_Play and WinFx_Play in NAMES, gated on Theme.KitArt.Enabled, with the doc lines. [surgical, 2 edits]
- game.ReplicatedStorage.Shared.Wear (ModuleScript, 747 -> 788 lines) — requires CosFx; AttachTrail clones a DropTrail template's TrailA, TrailB and Trail when one resolves; Worn reports the trail's Width and Texture. [surgical, 6 edits]
- game.ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 956 -> 970 lines) — ItemFxNote. [surgical, 2 edits]
- game.ServerScriptService.Server.Services.KitArt (ModuleScript, 541 -> 765 lines) — the Fx family Template contract: the fxFaults checks and the commonFaults exceptions for Fx templates. [surgical, 5 edits]
- game.ServerScriptService.Server.Main (Script, 231 -> 246 lines) — the gated FindFirstChild + pcall boot of CosFxService. [surgical, 2 edits]
- game.StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 176 -> 183 lines) — the gated spawned start of CosmeticFx. [surgical, 1 edit]
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 2206 -> 2308 lines) — the room's effect previews (syncFx, playFx, Replay, Strip on Enter, ClearPreview on Leave, KeepFx break, Debug().fx). These are half B #1 and #7. [surgical, 13 edits]
- game.StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript, 2116 -> 2140 lines) — CardImage art for cells with no atlas entry, the ItemFxNote action-bar note, and Replay on a KillFx or WinFx tap. [surgical, 6 edits]
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 3058 -> 3440 lines) — C134Room; the C133TryOn effect and template-trail readings; the C134 reset on error. These are half B #3 and #4. [surgical, 8 edits]
- game.ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4250 -> 4264 lines) — the FindFirstChild + pcall load of FxHarness. [surgical, 2 edits]

REMOTES:
- KillFx_Play (RemoteEvent, server->client, payload: index: number into CosFx.Order("KillFx"), spot: Vector3). Fired by ServerScriptService.Server.Services.CosFxService (FireClient), handled by StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx (OnClientEvent, validated: whole index in range, finite spot under MaxSpotMagnitude).
- WinFx_Play (RemoteEvent, server->client, payload: index: number into CosFx.Order("WinFx"), character: Model). Fired by the same CosFxService (FireClient), handled by the same CosmeticFx (OnClientEvent, validated: index in range, a player's character Model in Workspace with a root).
- Both are registered by Shared.Net at runtime and only while Theme.KitArt.Enabled is true. No RemoteEvent instance was created in Edit.
- Nothing connects OnServerEvent to either one, so R1 has no handler to flag. The applied text has no FireServer or InvokeServer.

INTERFACE CONTRACT:
- N/A (mode B apply; the contract is the reviewed prep's and the architecture's, applied unchanged)

INSTANCES CREATED:
- None (non-script). The only new instances are the 5 ModuleScripts under SCRIPTS CREATED.

ASSETS USED:
- None new. The only asset strings in the applied edits are:
  - Theme.Fx.Cos.StandInTexture = rbxasset://textures/particles/sparkles_main.dds, an engine texture, not an rbxassetid, so C3 does not apply;
  - KitArt's pattern string "^rbxassetid://%d+$".
- The rbxassetid sound rows in MetaConfig are existing lines, untouched.

SCHEMA MODULE: N/A. The configured schema module, src-mirror/ServerScriptService/Server/Services/StatsService.luau, was not edited.
- The prep's scratch gate over these exact bytes reported schema-guard version 3, hash unchanged, 0 findings.
- MetaConfig's three new slots exist only with Theme.KitArt on. Equipped.<slot> is derived by normalize, and that is ask 53 (live_publish), already open.

FIXES APPLIED:
- Revision 2's fixes, all as prepared and reviewed:
  - half A: LOW #1 (CosFxService kill window adds ClearPad) and LOW #2 (CosFx GLOW_TOLERANCE);
  - half B: #1 to #7 (WardrobeStage playFx and syncFx under safely, once a frame per id; Theme WidePhone rows; WardrobeProbe C134Room readings; FxProbe itemRates and C134Off; FxHarness override resets).
- VERIFIED: the 7 files they touch read back equal to revision 2's new/ (CosFx 22632/2649558527, CosFxService 18560/249251842, Theme 85134/3205997491, WardrobeStage 78387/898509489, WardrobeProbe 116695/156574414, FxProbe 40996/2728483394, FxHarness 40090/2625555237). The final digest 1169162929 is revision 2's (revision 1's was 2460806863).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - A whole-Source read-back inside each write chunk, plus readback-hash after every step.
  - The final verbatim readback-hash shows all 17 at "after" and 152 scripts at digest 1169162929.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No client fire was added. The two new remotes run server->client only and have no OnServerEvent.
  - The prep's scratch gate over these bytes: remote-audit 0, handlers 28 and callers 53, unchanged.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  - The applied text has no purchase API. ReceiptService's single assignment was not touched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No server remote handler was added.
  - The server's own sends are gated by RateLimiter.Allow(killer or winner, "KillFx_Play" / "WinFx_Play"), as reviewed.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (StatsService not edited)
  - The applied text has no DataStore call.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - None in the applied text. Tunables are the reviewed Theme.Fx.Cos rows; probe and harness constants are test values, as reviewed.
- [x] Instances proved with search_game_tree / inspect_instance
  - `search_game_tree` and the class/parent chunk both show the 5 new ModuleScripts at their summary.json paths, each unique by name.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line names any of the 17 scripts. The output is the same as before the run, and every line predates it (listed above).
- Post-apply: `get_studio_state` shows Edit only, DevPlayLock is nil, and KitArt.Fx still has 34 templates.

ISSUES:
#1 [LOW]: Script Analysis not read for the 17 scripts
Location: Studio's Script Analysis panel (all 17 targets)
Expected: no strict-mode warning   Actual: not readable through the MCP
Impact: none at run time (a strict warning never stops a script). A type slip would go unseen until someone looks.
Fix: Game Master — keep re-check item 5. Read the panel during the Slice 11 session, or have Aiden glance at it, and send any finding to luau-scripter.

#2 [LOW]: Assistant plugin version notice in the Studio output (pre-existing)
Location: Studio output log (sabuiltin_Assistant toolInit)
Expected: no plugin warning   Actual: "Assistant plugin version changed from 5fbaca9 to ef6b1b3 ... Please restart Roblox Studio" (2 lines, there before this run)
Impact: none for players. Every MCP call this run succeeded.
Fix: Game Master — note it. If MCP calls start failing, ask Aiden to restart Studio; an agent never restarts it.

Rollback, if wanted: summary.json's rollbackOrder, last step first.
- Re-apply orig\<Name>.luau whole for each modified script, and delete the 5 created ModuleScripts.
- Order: Wear goes back before CosFx is deleted, and CosFx before Theme.
- Every prefix of the apply was publish-safe, and the whole set is.

WAITING ON AIDEN:
- studio_ui: save the place (File > Save; the MCP cannot save) so this applied state of the 17 scripts (152 scripts, digest 1169162929) survives a Team Create drop. The Game Master files this ask.
- Still open and unchanged (from the prep): the Slice 11 session (studio_ui), the F review page (studio_ui), ask 53 widened (live_publish), and Slice 12's pool table (pricing).

TOTAL: 17 scripts (5 created, 12 modified), 25859 lines after the apply (lines = newlines + 1); 147 -> 152 scripts, digest 2384208247 -> 1169162929
READY FOR REVIEW
