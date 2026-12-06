=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b step 0.5 (the live-parity session, PLAY-TEST WALKTHROUGH Part A, Aiden's ask 82), 2026-11-20 local / 2026-11-21Z
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704; universe 10773531246, Team Create)
- I listed it four times: before the first call, right before play, after the stop, and at the end. It was the same id every time, so no drop happened and no Theme recovery was needed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-parity.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md (PLAY-TEST WALKTHROUGH Part A, Build Order 0.5)
- Also read: luau-scripter-k3b-prep.md (#1), luau-reviewer-k3b.md, luau-scripter-k3b-apply-t.md.
- Also read in the mirror at cb48e9e0: handlers.c154Old and metaPing (MetaHarness), c114Kit and outfitSchema (KitArtHarness), and BotHarness invoke.
Mode: B targeted fixes (a scripted session: two Theme line swaps out and back, plus harness readings). I wrote no code into the place.
Task: Part A, steps A1-A6 and A8, frame-free. A7 was skipped, as briefed.

RESULT: PART A PASSED. Both goals are proven on today's v3 code with live's switches (Polish on, KitArt off, Wardrobe off).
- A5 c154Old: { ok = true, pass = true, version = 3, kitArt = false, diff = {}, control = { flagged = true } }. The Part A proof C154Old reads "true".
  - So a Release 1 server's Migrate turns the Release 2 fixture save into exactly R3v: stamp 3; the four v4 slots kept as written; only the KitArt-only Head and DropTrail reset; everything owned kept.
- A6 c114Kit: pass true with Polish on. All four Slice 10 switch-off readings read the off way, so R2-S10-C114OFF can close. No reading needed Polish off.
- A8: Theme reads 90770 / 2264698217 again, and the place reads 155 / 4176640549, which equals the committed mirror at cb48e9e0. DevPlayLock reads nil. Strays: 0.
- Neither abort rule fired. Theme read back equal at A8, and C154Old's diff is empty.

STEP READINGS (all UTC, 2026-11-21)

A1 (Edit, read-only, 03:39:55Z). I loaded the session library into shared.K3BP. It runs in this Edit session only and is not in the place.
- Self-test: djb2("abc") = 193485963, which matches every earlier apply. findAll is right. guard with no lock gives "LOCK NOT OURS: nil".
- ids 10773531246/102398406188704; running=false.
- DevPlayLock: nil on the ServerStorage attribute and nil on the Workspace attribute. No instance named DevPlayLock exists.
- AgentHelpers absent.
- Place: scripts=155, digest=4176640549 (as briefed).
- Theme 90770 / 2264698217 / 2336 lines (ModuleScript), equal to the mirror. "local KIT_ART_ENABLED = IS_STUDIO" x1 and "local WARDROBE_ENABLED = IS_STUDIO" x1; both "= false" forms x0.
- StatsService 40407 / 1721791440 / 1311 lines.
- MetaHarness 158027 / 65626952 / 4890 lines; it has `handlers.c154Old = function` x1.
- KitArtHarness 52103 / 3689983399 / 1539 lines; it has `handlers.c114Kit = function` x1.
- VoxelTest attributes: WardrobeUi99 only.
- Strays: AgentHelpers 0, TestCall 0, WardrobeClone 0, FxProbeRigs 0, CosFx_ under Workspace (Terrain and the camera included) 0.
- Lock claim, 03:40:01Z: read nil first, re-ran every precondition (all ok), set "k3b-parity 1795232401", and read it back equal.

Extra game check before any write (03:40:09Z, gamecheck.ps1):
- FOREGROUND 'VoxelWars - Roblox Studio' pid 34464; IDLE 4849 s.
- RobloxPlayerBeta pid 50832, steam, EpicGamesLauncher, two EpicWebHelper and wallpaper32 all have window handle 0. No game window is open or in front.

A2 (Edit, 03:40:17Z): one Source write to ReplicatedStorage.Shared.Theme.
- The guard passed first: ids match, Edit, the lock is ours, no AgentHelpers. Live Source = 90770 / 2264698217.
- Plain find, exactly once each, each a whole line (LF before and after), and the "= false" form absent first:
  - offset 1192: "local KIT_ART_ENABLED = IS_STUDIO" -> "local KIT_ART_ENABLED = false"
  - offset 1463: "local WARDROBE_ENABLED = IS_STUDIO" -> "local WARDROBE_ENABLED = false"
- Read back: 90762 / 537727833 / 2336 lines; line 1 `--!strict`. The "= IS_STUDIO" lines now x0 and the "= false" lines x1.
- Place digest 155 / 2372011220.
  - Both values equal what I predicted offline before any Studio call: Theme.off 90762 / 537727833, and the manifest chain with Theme swapped = 2372011220.
- script_read lines 24-28 (a separate tool path) show `local KIT_ART_ENABLED = false` and `local WARDROBE_ENABLED = false`. `local IS_STUDIO = ...` (line 24) is untouched.

A3:
- Game check, 03:40:35Z: same as above. Studio was in front, no game window was open, and idle was 4876 s.
- list_roblox_studios: same id. start_stop_play start returned "Game Started".
- get_studio_state: Mode Play, DataModels Client and Server.
- Server, 03:41:03Z:
  - running=true; 1 player (Partydude896).
  - ProfileLoaded true at the first poll (0.0 s).
  - HarnessCall is a BindableFunction.
  - The server copy of Theme is 90762 bytes, with KIT_ART false x1, WARDROBE false x1 and no "_ENABLED = IS_STUDIO" line.
  - The play copy carries the lock "k3b-parity 1795232401".
- Console: 5 lines, none from a game script an error or a warning:
  - [BotHarness] ready (Studio only)
  - [MetaHarness] ready (Studio only)
  - [VoxelWars] Server ready with 6 modes
  - two "Assistant plugin version changed from ef6b1b3 to c45ba58" warnings (ISSUES #2)

A4 (Server, 03:41:15Z), HarnessCall:Invoke("metaPing", {}), verbatim:
  {"ok":true,"profileLoaded":true,"persistent":true,"schema":3}
- ok, schema 3, as expected.

A5 (Server, 03:41:22Z), HarnessCall:Invoke("c154Old", {}):
- C154Old read nil before the call.
- Verbatim result: {"ok":true,"version":3,"control":{"flagged":true},"diff":[],"pass":true,"kitArt":false}
  - This equals the expected { ok = true, pass = true, version = 3, kitArt = false, diff = {}, control = { flagged = true } }. An empty Lua table encodes as [].
- The Part A proof, read in the same call (0.00 s after) and then again with the addendum's exact chunk: "true".

A6 (Server, 03:41:33Z), HarnessCall:Invoke("c114Kit", { start = false }), verbatim:
  {"ok":true,"fails":[],"outfitSlot":false,"pass":true,"enabled":false,"wornKit":0,"atlas":"not v6","slice10Rows":0,"schema":{"owned":"Outfit_Knight_SquiresGambeson","untouched":true,"version":3,"unowned":"Outfit_Brawler_ScrappersGi"},"polish":true}
- pass true, fails [], polish true. No reading needed Polish off, and I did not touch Polish.
- I used { start = false }, the form every Studio run of c114Kit has used. The brief's four readings need no match. The default start opens a meta Bed Wars match that "pays rewards" into the Studio profile. So matchKit (the Bed Wars-start half of the old C114 reading) was not taken, and is not claimed.

R2-S10-C114OFF, the four switch-off readings with their controls:

| Reading | Off (this run, live switches, Polish on) | Control (switch on, earlier Studio runs) | Verdict |
|---|---|---|---|
| 1. No Outfit in Meta.Slots | outfitSlot false | outfitSlot true, "Meta.Slots has Outfit" (s10-b2 2026-11-13; s12 reruns) | PASS, the control discriminates |
| 2. No SLICE10_WEAR row | slice10Rows 0 | 16 of 16 rows, "16 SLICE10_WEAR rows" (s10-b2; s12 reruns) | PASS, the control discriminates |
| 3. Atlas not V6 | "not v6". Corroborated on the Client (03:42:05Z, read-only): the 525 image objects in PlayerGui use atlas v5 x81, v6 x0, v7 x0 (v3 x0, v4 x0) | "unset" at s10-b2; "not v6" at the s11/s12 reruns, because with KitArt on the atlas is now v7 | PASS on the off side. The control has never discriminated (ISSUES #1, LOW) |
| 4. v3 record with an owned Equipped.Outfit kept at SchemaVersion 3 | schema version 3; owned "Outfit_Knight_SquiresGambeson" and unowned "Outfit_Brawler_ScrappersGi" both kept as written; untouched true | unowned reset to "", untouched false, "Equipped.Outfit not kept as written" (s10-b2; s12 reruns) | PASS, the control discriminates |

- The other off readings in the same call:
  - KitAssets.Enabled false;
  - no boot copy ("the boot copy ran" absent);
  - no kit family folder under Assets (no "Assets has ..." fail);
  - the census identity holds (no "census keys off Assets.Models" fail);
  - wornKit 0.
- The on-state fails list for comparison (s12 reruns): ["KitAssets.Enabled","the boot copy ran","Assets has Wearables","Assets has Fx","kit Models in Workspace","Meta.Slots has Outfit","16 SLICE10_WEAR rows","Equipped.Outfit not kept as written"]. Every entry reads the other way here.
- Client RenderStepped read 46/s at 03:42:05Z, so the display was awake. A7 was still skipped, as briefed.
- Console after A4-A6 and the client read: the same 5 lines, nothing added.

A8:
- start_stop_play stop returned "Game Stopped". list_roblox_studios showed the same id, Mode Edit, DataModels Edit only.
- Restore, Edit, 03:42:26Z:
  - The guard passed. Live Source = 90762 / 537727833.
  - Plain find, exactly once each, as whole lines:
    - offset 1192: "local KIT_ART_ENABLED = false" -> "local KIT_ART_ENABLED = IS_STUDIO"
    - offset 1467: "local WARDROBE_ENABLED = false" -> "local WARDROBE_ENABLED = IS_STUDIO" (1463 + 4, after the first swap)
  - Read back: 90770 / 2264698217 / 2336 lines; line 1 `--!strict`. "= IS_STUDIO" x1 each, "= false" x0. Place 155 / 4176640549, as expected.
- script_read lines 24-28 show both lines at `= IS_STUDIO` again.
- Final state, 03:42:38Z, read before the release: ALL OK.
  - ids ok; running false; AgentHelpers absent; scripts 155; digest 4176640549.
  - Theme 90770 / 2264698217; StatsService 40407 / 1721791440.
  - MetaHarness 158027 / 65626952; KitArtHarness 52103 / 3689983399.
- Release, 03:42:38Z: "lock was k3b-parity 1795232401, now nil". The Workspace attribute is nil.
- 03:42:45Z:
  - ServerStorage has no attributes. VoxelTest's attributes are WardrobeUi99 only; C154Old existed only in the play DataModel.
  - ReplicatedStorage.Remotes is nil in Edit, as before.
  - Strays: AgentHelpers 0, TestCall 0, WardrobeClone 0, FxProbeRigs 0, DevPlayLock instances 0. CosFx_ under Workspace 0 (Terrain 0, camera 0).
  - shared.K3BP is cleared to nil.
- get_studio_state: Edit. The console is unchanged (the same 5 lines).

DIGESTS
| Point | Theme bytes / djb2 | Place (scripts / digest) |
|---|---|---|
| A1 (start) | 90770 / 2264698217 | 155 / 4176640549 |
| A2 (switches off) | 90762 / 537727833 | 155 / 2372011220 |
| A8 (restored) | 90770 / 2264698217 | 155 / 4176640549 |
- The digest recipe is djb2 over the sorted "GetFullName|ClassName|#Source|djb2(Source)" rows, joined with LF. It is the same as the GM's recipe and the k3b-apply-t library.

LOCK TIMELINE (ServerStorage attribute DevPlayLock)
- 03:39:55Z: nil on ServerStorage and Workspace; no DevPlayLock instance.
- 03:40:01Z: read nil, then claimed "k3b-parity 1795232401" and read it back equal.
  - The brief's tag "k3b-parity" was used. The addendum's text says "k3b0-parity". I followed the brief; the difference is cosmetic.
- 03:40:17Z: the A2 guard confirmed it was ours.
- 03:41:03Z: the play Server copy read "k3b-parity 1795232401".
- 03:42:26Z: the A8 guard confirmed it was ours.
- 03:42:38Z: released. It read back nil, and the Workspace attribute was nil.
- 03:42:45Z: ServerStorage attributes {}.

WHAT I DID NOT DO
- No Source write except the two A2 lines and their A8 restore. Theme was written twice, and both writes are verified.
- No other script or instance was changed. The only attribute set was DevPlayLock, and it is cleared.
- No game module was required from execute_luau. I used HarnessCall only.
- No save or publish; the MCP has neither.
- No Studio shortcut, no user_keyboard_input or user_mouse_input, no computer use, no window change.
- A7 was not run.
- No mirror, gate or commit. In the repo I wrote only this report.
- Scratch files are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\k3b-parity\ (lib.luau, predict.mjs, chain.mjs, Theme.off.luau). Selene gave 0 errors on lib.luau, and its 1 warning is `shared` global_usage, as in every earlier apply.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2336 -> 2336 lines; 90770 -> 90762 -> 90770 bytes)
  - Changed: the two switch lines went to `= false` for the live-parity boot (A2) and back to `= IS_STUDIO` (A8). [surgical, out and back]
  - Net change: none. It ends byte-identical to the mirror at cb48e9e0 (90770 / 2264698217).

REMOTES:
- None. No remote was added, changed or handled. metaPing, c154Old and c114Kit are Studio-only BotHarness commands, reached through ServerStorage.VoxelTest.HarnessCall.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. DevPlayLock (an attribute) was set and cleared. C154Old was written by MetaHarness at run time in the play DataModel only.

ASSETS USED:
- None. The atlas ids appear only in the read-only Client comparison.

SCHEMA MODULE: N/A. StatsService (src-mirror/ServerScriptService/Server/Services/StatsService.luau) was not written. It is still SCHEMA_VERSION 3, 40407 / 1721791440.

FIXES APPLIED:
- N/A (no fix list). The two Theme swaps are recorded under A2 and A8.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Theme after A2: 90762 / 537727833 / 2336 lines. After A8: 90770 / 2264698217 / 2336 lines.
  - Both were also read with script_read lines 24-28.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote was touched.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. ReceiptService is untouched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was added or changed.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3, unchanged.
  - c154Old and c114Kit's outfitSchema run StatsService._Test.Migrate on deep copies. No profile write ran, and no metaGrant snapshot was taken.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). No code was added to the place.
- [x] Instances proved with search_game_tree / inspect_instance. No instance was created. The end-state chunk proves no strays and ServerStorage attributes {}.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - 5 lines in play: 3 ready lines and 2 Assistant plugin-version warnings that were already there (ISSUES #2). Unchanged after every call and after the stop.

ISSUES:
#1 [LOW]: c114Kit's atlas reading cannot fail in either switch state
Location: ServerStorage.VoxelTest.KitArtHarness, handlers.c114Kit (mirror :1462-1468)
Expected: a control that fails, i.e. the switch-on state reads "v6" or flags the kit atlas   Actual: it reads "not v6" in both states. Since Slice 12, KitArt on selects atlas v7 (IconRects FX_ATLAS_ON), and the check tests only Atlas == AtlasV6. Before atlas-v6 it read "unset" in both states (s10-b2 LOW #2).
Impact: none on players. The off reading stands on its own evidence: this run's PlayerGui uses v5 x81, v6 x0, v7 x0. But the harness alone cannot catch a kit atlas leaking into a switch-off build.
Fix: luau-scripter, at KitArtHarness's next edit (Studio only, publish-safe). Treat Atlas == AtlasV6 or Atlas == AtlasV7 as "kit atlas in use" (fail), and report which. The on-state control then fails as designed. Not a K3b blocker; file it next to R2-K3B-COMMENTS.

#2 [LOW]: Assistant plugin version warning in the Output (already there before this task, as at step 0.4)
Location: Studio Output, sabuiltin_Assistant toolInit
Expected: no plugin-version warning   Actual: "Assistant plugin version changed from ef6b1b3 to c45ba58 ... Please restart Roblox Studio to fix." (x2)
Impact: none. Every MCP call in this session worked: no drop, no studio_id change.
Fix: Game Master, note only. No restart was asked for.

WAITING ON AIDEN:
- None new. This session used ask 82's PC time and needed nothing from Aiden. Ask 82 can be marked done for Part A, with A7 (R2-OLDLOCKER-CLICK, optional) not run.

FOR THE GAME MASTER (bookkeeping, per the addendum):
- Close R2-S10-C114OFF with the four readings above. Their controls are the s10-b2 and s12 on-state readings; reading 3's control is weak (ISSUES #1).
- "New: c114Kit off readings and C154Old on v3 code" is now MET:
  - C154Old true, diff [], control flagged;
  - c114Kit pass true with Polish on.
- The Studio place is back at 155 / 4176640549, equal to the committed mirror (cb48e9e0). No re-mirror is needed for this step.

TOTAL: 1 script touched (Theme, net 0 lines changed), 0 lines added
READY FOR REVIEW
