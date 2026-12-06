=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slices 6-7, delta review after the review fix round and the REVISION 2 wiring
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: none given. The workflow takes this report as structured output, so I wrote no file.
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md (REVISION 2, section 3a item 7, Script Modifications) and T-Interactive/games/voxelwars/architecture-gear.md (REVISION 2 sections 5, 6, 7 and 10, Script Modifications R2, Config, Existing System Interactions, Risk Areas, Rollback)
Task: delta review of `git diff eea6f622 2dd3c0b6 -- src-mirror` (12 Luau files plus the manifest), through the POLISH-OFF INVARIANCE AND LIVE SAFETY lens
Scope: MEDIUM (delta, HIGH risk because Match.End is a phase transition). I read every hunk of the 12 files (1,701 added lines) with its surrounding function. I parsed AnimationDataCard in full (403 lines) and checked its data. 31 integration points were checked, among them: Main 95-130 and 180-210; MatchService 440-560, 776-830 and 845-873; StatsService 1008-1050; MetaConfig 673 and 1539-2803 (block bounds); IconRects 14-70 and 185-199; AnimationPlayer 46-60, 180-270, BaseClip 1290, publicRow 1326 and DebugState 1520; Icon3D MountRig 603-648 and newEntry 406; MetaUI 42-57, 570-600 and 1860-1880; CutsceneProbe 1-56, 1906 and 2059-2071; ClassService 24-28; RigPreview 29-33; Blocks 60-213; Config 1055-1100; ClientMain requires; CharacterSkin.Init; MurderMystery.OnDeath and OnLeave; and the world tools' WallSkin lines. Out of scope: files outside the delta, the art pipeline (make_gear.py, author_clips.py) and visuals.
Completeness: GAP by design (delta review). These changed files were not read end to end: ArenaHarness 2313, GearHarness 1471, BotHarness 1608, CutsceneProbe 2071, MetaConfig 2804, AnimationPlayer 1583, MetaUI 1926, ClassGear 471, ArenaDecor 1303 and MatchService 983. I read every changed hunk in full, with its enclosing function. The line counts in .mirror-manifest.json (2026-11-09T03:04:00Z, complete, 127/127) match the files. AnimationDataCard was read completely.
Play session: running per get_studio_state (Play; Client and Server; Client focused). I did not start it. My first get_studio_state read Edit; the next call, a read-only execute_luau hash check in Edit, was refused with "Edit datamodel is not available in Play mode", and a second get_studio_state confirmed Play. I made no execute_luau call in Server or Client. Through script_read on the Client I confirmed five client-visible ranges, and each one equals the mirror: IconRects 17-19, AnimationPlayer 222-236, MetaUI 582-587, ClassGear 298-322 and CutsceneProbe 2059-2071. Server Sources come from the mirror: the task states Studio equals the mirror at 2dd3c0b6, and gate-s67-r2.json was run on it. Game Master: a play session started during this review, while Aiden is in a GPU-heavy game. Find its owner (DevPlayLock, ListAgents) before anyone writes.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (127 scripts; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 at version 3, selene 0, stylua 0; reports/v1/gate-s67-r2.json: blocking 0, findings [])
- Bug #21 hand audit (remote-audit misses Net.Get("X").OnServerEvent): none of the 1,701 added lines contains OnServerEvent, OnServerInvoke, OnClientEvent, FireServer, InvokeServer, FireClient, FireAllClients, `Net.`, RemoteEvent or RemoteFunction. The delta adds no remote receiver and changes none. The only new entry points are the Studio-only BindableFunction commands t126Kill (BotHarness, in ServerStorage, which never replicates) and the existing CutsceneProbe.Run, which is created only in Init behind `assert(Config.IsStudio)`.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: architecture-gear.md R2 still says the card clip is read with AnimationPlayer.BaseClip and found with a bare FindFirstChild; the code is right on both points
Location: T-Interactive/games/voxelwars/architecture-gear.md:396, 397, 428, 432, 544, 561   (code: Controllers.CutsceneProbe cardClip, mirror CutsceneProbe.luau:1708-1713; Controllers.AnimationPlayer:224-229)
Expected: the contract describes what the code does.
Actual:
- Section 10, the C125 harness row, walkthrough step 3 and the AnimationPlayer risk all say the Knight card's `AnimationPlayer.BaseClip(rig)` reads "Class_Knight_Card".
  - Icon3D.MountRig (Icon3D.luau:635) plays the clip with no Layer. Neither Class_<Id> nor Class_Knight_Card has a Config.Anim.ClipRows row (Config.luau:1059-1082), so publicRow (AnimationPlayer.luau:1326-1345) puts every card clip on the Action layer.
  - BaseClip (1290-1297) returns the Base layer, so it would read the preview's Idle for every card, R1 included.
  - The probe reads `DebugState().rigs["Preview_" .. rig.Name].action` (CutsceneProbe.luau:1711-1712), the same way C56 reads pack clips. That is the correct reading.
- The AnimationPlayer row (428) says bare `Shared:FindFirstChild("AnimationDataCard")`. The code first waits for `game.Loaded` when the game is not loaded yet (AnimationPlayer.luau:227-229), under Polish only.
  - I accept the wait. It closes a join-snapshot race, and FindFirstChild, never WaitForChild, still lets a deleted module fail soft.
  - It moves the client's first Loaded wait from HubLighting.Init (ClientMain:73) to the require chain (ClientMain:23 → MetaUI → AnimationPlayer). The Inits that run between them pick up existing state: for example, CharacterSkin.Init tracks rigs that are already tagged (CharacterSkin.luau:351-353).
Impact: none for players. A playtester or Game Master who reads the contract literally would call AnimationPlayer.BaseClip and fail C125 Cards and c114Gear on correct code.
Fix: architect — replace the six passages below. Code change: none.
Current code:
```text
  - the Knight rig's `AnimationPlayer.BaseClip(rig)` is "Class_Knight_Card", and every other card's is "Class_<Id>". Control: mount the Knight card with clip nil → "Class_Knight" → fails.
- **c114Gear** adds: with Polish off, the Knight card's BaseClip is "Class_Knight".
| CTL/AnimationPlayer | Loads `AnimationData.Clips` (`:194`) | After that loop: if `Theme.Polish.Enabled` and `Shared:FindFirstChild("AnimationDataCard")`, require it and run the same per-clip preparation for each clip whose name is not already present. A duplicate gets one warn and is skipped | Theme, AnimationDataCard | Polish off: byte-for-byte today's behaviour. Cues (`ANIM.Clips`) are untouched; card clips are never cued |
| C125 harness (MetaHarness/GearHarness), CutsceneProbe | R1 marks | Section 10 amendment | AnimationPlayer.BaseClip | Controls fail first |
- **Step 3 adds:** `C125Cards` also reads the Knight card's BaseClip = "Class_Knight_Card", and every other card's "Class_<Id>".
    - C125 Cards and c114 read BaseClip;
```
Replacement code (complete block, paste as-is, each line replaces the one above it in the same order):
```text
  - the clip the Knight card rig plays is "Class_Knight_Card", and every other card's is "Class_<Id>". Icon3D.MountRig names no layer, so a card clip plays on the Action layer: read it as `AnimationPlayer.DebugState().rigs["Preview_Class_<Id>"].action` (BaseClip reads Base, which holds the preview's Idle). Control: mount the Knight card with clip nil → "Class_Knight" → fails.
- **c114Gear** adds: with Polish off, the clip the Knight card plays (DebugState action) is "Class_Knight".
| CTL/AnimationPlayer | Loads `AnimationData.Clips` (`:194`) | After that loop: if `Theme.Polish.Enabled`, wait for `game.Loaded` if the game has not loaded, then if `Shared:FindFirstChild("AnimationDataCard")` (never WaitForChild), require it in a pcall and run the same per-clip preparation for each clip whose name is not already present. A duplicate gets one warn and is skipped | Theme, AnimationDataCard | Polish off: byte-for-byte today's behaviour. Cues (`ANIM.Clips`) are untouched; card clips are never cued |
| C125 harness (MetaHarness/GearHarness), CutsceneProbe | R1 marks | Section 10 amendment | AnimationPlayer.DebugState (the card rig's Action clip) | Controls fail first |
- **Step 3 adds:** `C125Cards` also reads the clip the Knight card plays (DebugState action) = "Class_Knight_Card", and every other card's "Class_<Id>".
    - C125 Cards and c114 read the card rig's Action clip (DebugState);
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. The delta touches no purchase code. The only PurchaseFinished handlers are server-side (PassService, ReceiptService), and neither is in the delta.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74 (mirror grep `ProcessReceipt\s*=`).
- PolicyService: not applicable. The delta adds no paid random item or trade, and PolicyGate:33 is untouched. Gear and card clips are display only, never sold.
- Free text between players: none. No script in the place names a TextBox (mirror grep, 0 files), and the delta adds no UI text input, FilterStringAsync or TextChatService use.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed (hand audit above). HeldKills is a server-side count from Match.AddKill, which only MatchService.HandleDeath and the modes' OnDeath call, and only while State == "Playing" (MatchService.luau:858-860).

VERIFIED CORRECT:
- Polish-off invariance, hunk by hunk (live v53 has POLISH_ENABLED = IS_STUDIO and VOXEL3D_ENABLED = IS_STUDIO, Theme.luau:17-21 and 696):
  - MatchService (4 hunks: PlayerState.HeldKills, newPlayerState, AddKill, End): REACHABLE LIVE, judged as live code below.
  - IconRects: the module runs live, but only the constant ATLAS_V5 changed. `Atlas = if Theme.Polish.Enabled and ATLAS_V5 ~= "" then V5 elseif Theme.Voxel3D.Enabled then V4 else V3` (IconRects.luau:58-61), so live Atlas is still ATLAS_V3.
    - The AtlasV5 field is now non-empty live. Its only readers are GearHarness:662 and :1387 (ServerStorage) and CutsceneProbe:1816 and :1898 (never required live). A string id loads nothing.
  - AnimationPlayer: required live, but the new code is one `if Theme.Polish.Enabled then` block (224-269) and a header comment. The AnimationData preparation loop (197-219) has no diff line.
  - MetaUI renderClass3D (584-586): unreachable live, because Icon3D is nil without Voxel3D (MetaUI.luau:51, 573-575 return). Reached with only Polish off, `cardClip` is nil because Meta.ClassGear is nil, so MountRig plays `clipName or key` = Class_<Id>, as before.
  - MetaConfig: every runtime change sits inside `if Theme.Polish.Enabled then` (1559-2801): BlockIsle (2587-2610), SheetIds and CardClips (2743-2746), the gear offsets and the `face` reformat. Outside the block only type fields changed (ClassGearConfig.SheetIds and CardClips, :52-53). Meta.ClassGear is nil by default at :673. Meta.ArenaDecor and Meta.ClassGear are assigned only at :2557 and :2726.
  - ClassGear: it ships in ReplicatedStorage but is required only under Polish (ClassService:26-28, RigPreview:31-33, GearHarness:50-52). Validate's only caller is GearHarness.
  - AnimationDataCard: it ships and replicates 10,872 bytes, as the architecture accepts. It is data only: no require, no code, no globals. Its only requirers are AnimationPlayer's Polish block (pcall) and ClassGear.cardClipProblems (pcall, under Polish). So it is never required with Polish off; probe P4 in the r2-wiring report agrees.
  - ArenaDecor: Main requires it only inside `if Theme.Polish.Enabled`, by FindFirstChild in a pcall (Main.server.luau:106-120). Without that block its top-level asserts (ROWS :65-66, ISLE :85) would throw. Dress is nil otherwise (:127).
  - CutsceneProbe: required only from MetaUI:1867, under `Config.IsStudio and Theme.Cutscene.Enabled and Theme.Voxel3D.Enabled`. Init asserts Config.IsStudio (2060), and the Run bindable exists only after Init. Its new code (rigIn, cardClip, clipControl, runC114Gear(tools), CARD_CLASS) is inert live. `tools` is bound at 1906.
  - ArenaHarness, BotHarness, GearHarness: ServerStorage, which never replicates. Required only under Config.IsStudio (Main.server.luau:190-210 and MetaHarness). BotHarness's commands assertStudio (:100-101).
- Security (live MatchService): the HideKiller hold is the arenas review #2 fix, verbatim.
  - AddKill holds the lifetime Kill when `self.Mode.HideKiller and ps` (MatchService.luau:470-474). Only MurderMystery sets HideKiller (:56).
  - End grants once: End returns early when State is Ended or Closed (487-489), and HeldKills is zeroed (498). It grants before Wins and the reward callback.
  - Every PlayerState comes from newPlayerState (:700), which sets HeldKills = 0, so `ps.HeldKills > 0` can never compare nil. MetaHarness:2350's stand-in match goes only to RewardService.OnMatchEnded, never to End.
  - Bots never hold kills (the IsPlayer(killer) gate). PlayerStates are kept after LeaveMatch (:790-805), so a killer who left the match still has ps. A killer who left the server gets StatsService.Add → Apply with no session, which returns false (StatsService.luau:1014-1018, 1042-1047): no error, kill forfeited.
  - C126 PROVEN in play on this exact MatchService hash (3291099356, manifest = luau-scripter-s67-real-checks.md). Control: Kills 1→2→2, named=1, flex=true. Secret: Kills 2→2→3, changed=[], named=0, flex=false.
- Memory and lifecycle:
  - No new connection, player-keyed table or loop in live code.
  - The End loop is O(participants) and a no-op for every mode but Murder Mystery.
  - BotHarness t126Kill restores Config.Bots.KillsOnBotsCount and match.Notice after its pcall on every path, then closes the match. Config is not frozen.
  - CutsceneProbe's clip-control host is never parented, and it is released and destroyed.
  - The ArenaHarness Slab control puts the pivot back after its pcall.
- ArenaDecor (Polish):
  - pickVictim is exactly the reviewer's shedsBefore form. It is equivalent to the old chain in every case: Training first under Shed.TrainingFirst, then the highest Seq.
  - isleIssue matches section 3a item 7: (a) class and three string attributes; (b) a direct-child Block `Part` named `^Isle_<block>_%d+$`, with the block id from the BlockIsle.Blocks list, a Shared.Blocks key and a role; (c) axis, odd whole cells and the corner on cell lines; (d) Material, Variant and Tint-or-white, and Transparency, within ColorSlack, plus no Block or Key attribute; (e) one TopFace Texture equal to Assets.BlockFaces.<TopFace>, found with FindFirstChild; (f) pairwise overlap. Each part gets at most one issue from c, d or e.
  - Both SetEntry literals carry Isles (:728-729, :1156-1157), so Report() cannot index nil.
  - Meta.Textures (MetaConfig:1142-1149, base row) holds StudsPerTile, GrassTopOverlay and FacesFolder. Grass, Dirt, Stone, Sand, Gravel and Snow are all defined in Blocks, Grass.TopFace = "GrassTop", and Variant is VW_<id>.
- ClassGear (Polish):
  - cardClipProblems is the section 5 "always" rule. It requires the module in a pcall and never throws.
  - SheetIds: a list of non-empty strings, non-empty when final. `#sheetIds` is guarded by short-circuit.
  - final: TextureID must be in SheetIds, with one sheet per class.
  - `Shared` is script.Parent (:32).
- AnimationPlayer merge (Polish):
  - I read it against `:194`, as the risk table asks. Its body is the loop's preparation verbatim.
  - The duplicate check covers both CLIPS and AnimationData.Clips, so a name skipped by ROUND_CLIPS_ON is still refused.
  - A missing or broken module warns once and never hangs.
- AnimationDataCard data:
  - My parse found one clip, Class_Knight_Card (Length 1.6, Loop true, Events {}).
  - It has 6 tracks. In every track #T = #Q (and #P where present), T rises strictly from 0 to 1.6, and every quaternion has norm 1.000.
  - Its sha1 181e1077… equals art/anim/AnimationDataCard.luau.
- Cross-system:
  - The CardClips row (MetaConfig:2746) → MetaUI:585 → Icon3D.MountRig clipName → AnimationPlayer.Play. The cache key stays Class_<Id>, as section 6 says.
  - DebugState keys preview rigs `Preview_<name>` (AnimationPlayer:1522), which is what the probe reads.
  - GearHarness clipFault and clipControl match the probe's fields (clip, baseLayer, clipControl).
  - C125's `names` line closes the last review's #4.
  - No new require cycle. The new edges are ArenaDecor→Shared.Blocks (which requires only Theme), BotHarness→CombatService, and ClassGear and AnimationPlayer→AnimationDataCard (which requires nothing).
  - The two new WaitForChild calls (Shared.Blocks on the server, under Polish; Services.CombatService, Studio) name instances that exist in the place.
  - The card module is found with FindFirstChild in both readers.
- Yields:
  - The only new yield outside test code is AnimationPlayer's module-scope `game.Loaded:Wait()`, under Polish only. It is not in an Init, a RenderStepped or a remote handler. Issue #1 covers the contract text.
  - t126Kill's task.wait runs in a Studio-only BindableFunction handler.
- Conventions:
  - `--!strict` is line 1 of AnimationDataCard and every changed file.
  - No wait(, spawn( or delay(: the two `wait(` hits in the added lines are task.wait. No loadstring, no Instance.new with a parent.
  - New tunables are config rows (BlockIsle GridSlack and ColorSlack, SheetIds, CardClips) or named locals (ISLE_AXIS_DOT, WHITE, CARD_CLASS, CARD_CLIP, T126_*, SLAB_CONTROL_DROP, ISLE_TOP_FACE).
  - StyLua and Selene are clean per the gate.
- Earlier review items, closed:
  - arenas #1 and gear #1: pickVictim is fixed, and L1 is gone.
  - arenas #2: the HideKiller hold-and-grant, proven by C126.
  - arenas #3 and gear #3: StyLua is clean.
  - arenas #4: t124Report returns evidence.C124Server.
  - arenas #5: the WallSkin room-side slack is EPS (0.01) at world/90_arena_art_lib.luau:680/682 and tools/world/make_town_art.py:481/483. Its control is proven in world-builder-arenas-r2-wallskin.md.
  - gear #4: the c114 literal checks are in rowsMark, runC125Cards and cardsMark.
- Scripter claims judged:
  - r2-wiring #1 (BaseClip): the code is right, and issue #1 updates the contract.
  - #2 (the game.Loaded wait): accepted, contract updated by #1.
  - #3 (the duplicated preparation): accepted. It keeps the Polish-off loop byte-identical, so no extraction is needed.
  - #4 (c114Gear judges the card only with client evidence): accepted, as a walkthrough step.
  - fixes #4 (C126 adds Kills to the Studio profile): Studio store only, accepted.
- Not confirmed:
  - In play, after the REVISION 2 wiring: C124 with item-7 controls (f) and (g), C125 Cards' knightClip and clipControl, and the regression set (C56, C60, C70's 76/76 clip list). Proof so far is Edit probes on clones only. Run the r2-wiring NOT RUN sheet with Studio in front (RenderStepped > 0).
  - C114 Polish-off boot with C114Gear: this review proves it by code only. It still needs Aiden's Theme flip. In that run, read `knightMounted = true` in c114Gear's result: when the Knight card does not mount, the card judgement is skipped.
  - Accepted trade-off of the HideKiller hold (arenas review #2 notes): a murderer who leaves the server mid-round, or a server that closes mid-round, forfeits that round's lifetime Kills. A player who leaves forfeits the round's rewards in every mode, so this matches. No issue.
  - Server Sources were not hashed in Studio this run, because Edit was unavailable once the play session started. The gate and the task's mirror-equals-Studio statement cover them, and the five Client script_read ranges matched.

WAITING ON AIDEN:
- None new. Carried unchanged: studio_ui, the C114 Polish-off boot needs the one-line temporary POLISH_ENABLED flip in ReplicatedStorage.Shared.Theme (allow it, flip it yourself, or leave c114Gear unrun). These edits are unsaved in the Team Create place. The Game Master saves after the in-play proofs.

FIX ORDER: n/a. #1 is a contract text change for the architect and does not block. The Game Master runs the in-play sheet (C124, C125, regression) next.

VERDICT: PASS