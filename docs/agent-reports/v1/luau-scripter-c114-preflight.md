=== SCRIPTER REPORT ===
Cycle: voxelwars Part A, publish preflight item 1: C114 Polish-off boot and a live-parity boot (Mode B, proof run; the only edits were the temporary Theme flips, each restored byte-identical)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). list_roblox_studios gave the same id at the start, after both play starts and after both stops.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-c114-preflight.md (my harness forbids report files, so this message is the report and the Game Master files it)
Architecture: CONTRACT-polish.md (lines 115-125), architecture-vault.md:279, architecture-town.md:343/562, architecture-gear.md:1048-1056, architecture-arenas.md:639; procedure from luau-scripter-town-art-checks.md and luau-scripter-vault-real-checks.md; publish-audit-v53.md item 1
Mode: B targeted fixes (a proof run, no script edits)
Task: one Polish-off C114 session and one live-parity session (all three switches off), each with its own temporary Theme flip, then Theme restored to 42331 / 4249479984.

READ THIS FIRST
- **Theme ends at 42331 / 4249479984**, restored byte-identical after each session, with no TEMP text left.
- **Every game reading passed in both sessions.** With the switches off:
  - nothing new loads, the hub is today's hub, and the CrateDisplay chests look as saved;
  - all six modes start from the queue with the expected bot count, and the player is in each match;
  - the Shop, the chests panel (one Wood chest opened) and the Locker all work;
  - 27 remotes exist and none of the 13 Polish-only ones;
  - the live path writes no error or warning.
- **One new harness bug (ISSUES #1, MEDIUM, Studio only):** with Polish off, `ServerStorage.VoxelTest.GearHarness:64` requires TrainingService without a switch check. TrainingService's module-scope `Net.Get("Training_Stats")` then fails, because that remote is Polish-only.
  - Result: MetaHarness.Init throws, so **the c114Gear handler does not exist** ("unknown command").
  - Every Polish-off Studio boot logs 1 error and 1 warning. That fails "console clean" in both sessions as written.
  - I read c114Gear's assertions by hand with the same rules, and all of them pass. c114Gear itself has to be rerun after the fix.
- No purchase, no Robux prompt, no place save, no publish, no commit.
  - One Wood chest was opened with in-game Gold, as allowed. HubGold went 37844 -> 37634: -250, plus a 40 refund for a duplicate Common Beanie. Gems stayed 2385.
  - The game's own save path stores this on the test profile (metaPing: persistent true, schema 3).
- End state: Edit, no DevPlayLock anywhere, no VoxelTest or ServerStorage attributes, no _ScripterVerify. Map has 2011 parts and no attributes. 127 scripts, all hashes as at the start.

THEME
- Baseline: 42331 / 4249479984, checked in Edit before anything else.
  - It was saved to C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\c114pre\Theme.original.luau.
  - That file is a copy of src-mirror Theme.luau, and it equals Studio's Source by bytes and djb2.
  - The expected flip files sit beside it: Theme.session1.luau (42349 / 2569982273) and Theme.session2.luau (42406 / 1740663539).
- Flip 1 (line 21 only, `local POLISH_ENABLED = false -- TEMP C114, restore`): 42349 / 2569982273, equal to the session-1 file. The play server read the same Source.
- Restore 1: 42331 / 4249479984; line 21 is `local POLISH_ENABLED = IS_STUDIO`.
- Flip 2 (lines 18, 19 and 21, each `= false -- TEMP live parity, restore`): 42406 / 1740663539, equal to the session-2 file. The play server read the same Source.
- Restore 2 (final): **42331 / 4249479984**, no TEMP text, lines 18/19/21 back to `= IS_STUDIO`.
- How I restored: "from that file" over HTTP was refused. Studio's Assistant HTTP allowlist rejects 127.0.0.1. So each restore reversed the same plain-string swap and asserted, before writing, that the result's bytes and djb2 equal the saved file (42331 / 4249479984). It was then read back.

CHECKS — SESSION 1 (C114, Polish false; Voxel3D and Cutscene on)
Game check CLEAR right before play. Lock "c114-preflight-scripter 1794285637" set on ServerStorage (all three nil before) and cleared after. The client was drawing (RenderStepped 26/s, viewport 1651x877).
| Check | Result | Evidence |
|---|---|---|
| Edit half (tools/checks/edit-baseline.luau run verbatim, fresh Config/MetaConfig/Theme clone, before the flip) | PASS | hidden 14; C119Edit controls fails []; CheckLayout ok (zones 16, hides 2, drops 31, adds 49, moves 57); WorldBaseline 43,602 chars, C114Edit 3,668 chars. Edit reading: 17 zones; MapPrint.Sources MapV2 15 zones / 1045 parts, MapTown 16 / 1544; Looks 14 parts, 2 lights, hash 3984195770 |
| Switch state in play | PASS | Server Theme Source 42349 / 2569982273; Polish false, Voxel3D true, Cutscene true |
| Config.Meta.Hub.World nil (also AutumnDusk, ClassGear, ArenaDecor nil) | PASS | fresh read of Config: hubWorld false, autumnDusk false, classGear false, arenaDecor false |
| No TownLayout | PASS | Workspace.Map attributes {} |
| Waypoints | PASS | HubWaypoints 12 |
| No TrainingGate | PASS | Map.TrainingYard.TrainingGate absent (absent in Edit too) |
| Spawn | PASS | Workspace.Map.SpawnPad.SpawnLocation (0, 201.6, 56) |
| Clock | PASS | server ClockTime 16.2, latitude 35 (GoldenHour) |
| No "[HubDress]" lines | PASS | 0 in LogService history |
| Workspace.Map zones = Edit, only MapPrint.RUNTIME excused (MapTown in the reading) | PASS | 17 of 17 zones equal (parts and hash). Control with nothing excused: only LeaderboardRow 125 -> 149 (its run-time statues). Map 2035 parts in play = 2011 + 24 |
| MapPrint.Sources = Edit | PASS | 31 of 31 zones equal (parts, hash, children): MapV2 15 / 1045, MapTown 16 / 1544 |
| MetaHarness c114Looks (CrateDisplay looks) | PASS | polish false, 14 parts, 2 lights, hash 3984195770: equal to Edit. Every part reads Transparency 0, CastShadow true, CanCollide false, CanQuery true, CanTouch true; both Glow lights Enabled |
| WorldHarness absent | PASS | wBaseline and t123Begin give "unknown command" |
| C43 old rule | PASS | "variants=22 mapsUnreadable=66 lampShadows=4 others=32 held=checked failed=[]" |
| Client switch-off reading | PASS | no WorldProbe.Run, no TrainingProbe.Run (CutsceneProbe.Run present, as it should be with Voxel3D on); clock 16.2, latitude 35; 0 slice-5 emitters on (the 3 enabled emitters are the older HubFx_PortalShimmer and two HubFx_LeafFall); 0 kit Glow lights on (all 36 lit Glows are saved old-map lamps: PlazaLamp_*, PadLamp_*, Coals, Chandelier, PortalFace, the two CrateDisplay Glows…); 27 remotes |
| CutsceneProbe C114Gear (client half) | PASS | {"polish":false,"rows":false,"assetsGear":false,"worn":0,"atlas":"rbxassetid://130037767510864","atlasV5":"rbxassetid://131432723560294","knightMounted":true,"knightCard":"Class_Knight"}. **knightMounted = true.** |
| GearHarness c114Gear (server handler) | FAIL (harness) | `c114Gear` gives "unknown command": GearHarness never loaded (ISSUES #1). clientEvidence C114Gear was accepted ({"ok":true}). |
| c114Gear's assertions, read by hand with the handler's own rules | PASS | worn 0 ClassGear_* parts in Workspace; no Assets.Gear; Meta.ClassGear nil; atlas v5 not in use; 8 mannequins (Brawler, Builder, Miner, Scout, Knight, Forager, Medic, Tank), each with ClassProp, 10 children and 0 gear; harness Bed Wars start {meta=true, bots=1, brains=idle}: 0 gear on the player at 0.3 s and at 2.3 s; fails [] |
| Harness Bed Wars start: no Decor, Config.Meta.ArenaDecor nil | PASS | same start: Arena0_BedWars children [Blocks, Props], 0 instances named Decor under Workspace.Arenas, 1561 arena parts; ArenaDecor row nil; report source "harness", bots 1; stopped, reset activeBots 0, 0 arenas left, player Mode nil |
| Console | FAIL (harness only) | "[BotHarness] ready", the GearHarness/TrainingService error stack plus "[Main] meta harness failed to start …" (ISSUES #1), "[VoxelWars] Server ready with 6 modes". Nothing else: no "[HubDress]", no other warning or error |

CHECKS — SESSION 2 (live parity: Voxel3D, Cutscene and Polish false)
Game check CLEAR right before play. Lock "c114-preflight-scripter 1794285850" set (all three nil before) and cleared after.
| Check | Result | Evidence |
|---|---|---|
| Switch state | PASS | Server Theme Source 42406 / 1740663539; server and client: polish, voxel3d and cutscene all false; Hub.World, ArenaDecor and ClassGear rows nil |
| Boot clean | FAIL as written (harness only); live path PASS | 12 log lines: the same harness error and warning as session 1, and nothing else. No live-path error or warning, and no S67-3 asset lines this time |
| Hub loads, player spawns | PASS | root (4, 204.75, 53) beside the spawn (0, 201.6, 56); Mode nil; health 100; profile loaded (schema 3, persistent); HubHud, HubPanels, Moments, VoxelWarsHUD on and MatchHud off; CutsceneProbe, WorldProbe and TrainingProbe have no Run; clock 16.2, latitude 35; TownLayout nil |
| Six modes from the queue with bots | PASS | table below. Transport: client `Remotes.Queue_Request:FireServer("Join", id)`. A server listener on Queue_Request.OnServerEvent logged every call (play-only attribute) |
| Shop | PASS | real click on HubHud.RightColumn.ShopButton: ShopPanel shown (SHOP, 37,844 / 2,385, VIP and 2X GOLD owned, four Gem packs, Item of the Week YEET). Closed with a real click on TitleBar.CloseButton. No Robux button pressed. The "Test prices" note shows (Meta.ShowTestPriceFooter = IS_STUDIO, so Studio only) |
| Chests panel | PASS | real click on CratesButton. Odds shown before opening: Wood 62/26/9/3% with Legendary and Mythic "not in this chest"; Gem 35/38/19/6.5/1.5%. Pity and refund lines shown. One real click on CrateCard_Wood.OpenButton ("Open 250g", Gold the profile had): HubGold 37844 -> 37634; 2D reveal (Cutscene off): BEANIE, COMMON, "Duplicate: +40g". Closed with the real NICE click, panel closed with a real click |
| Locker | PASS | real click on LeftGrid.LockerButton: LockerPanel (39 texts: tabs, skins, "Seen by others" rig, 1 viewport). Closed with a real click |
| Polish-only remotes | PASS | 27 present (Net's base list), 0 of the 13 Polish-only (Move_Stance, Combat_BowDraw/ArrowShot/ArrowHit/ArrowsClear/Hit, Block_Changed, Training_Enter/Give/SetClass/ResetDummies/SetAttacker/Stats). The client sees 27 too |
| Forbidden ReplicatedStorage folders | PASS | ReplicatedStorage = [Assets, Shared, Remotes]; Assets = BlockFaces, Character, Fx, ItemSkins, Models, Vault, equal to Edit; no Assets.Gear |
| Bots released after the matches | PASS | end: activeBots 0, 0 arenas, Mode nil |
| Console at the end | PASS (nothing new) | the same 12 lines after six modes (8 matches), the shop, the chest and the Locker |

Queue table (session 2). "Bots" counts the bot identities in ServerStorage.VoxelBots whose Mode is that mode, 1-2 s after launch; BotService.newBot sets Mode for that match's Acquire. Expected FillTo - 1.
| Mode | Queue_Request reached the server | Launched after | Arena | Bots | Player in the match | Source |
|---|---|---|---|---|---|---|
| BedWars | Join BedWars | 10.5 s | Arena0_BedWars | 3 (Bot_1-3) | Mode BedWars, root (1.5, 105.3, 1591.6) inside the arena box | queue (inferred, see below) |
| SkyWars | Join SkyWars | 10.3 s | Arena0_SkyWars | 3 (Bot_4-6) | root (-37.5, 105.3, 1447.5) inside | queue (inferred) |
| Duels | Join Duels | 10.4 s | Arena0_Duels | 1 (Bot_7) | root (-31.0, 105.3, 1501.5) inside | **queue, read directly**: check C16 PASS "queue Duels match with 1 bot=3 snapshot Bots=1 seen=true" (match.Source == "queue", BotCount 1, player in match.Players) |
| TNTRun | Join TNTRun (3 joins) | 10.6 / 10.4 / 10.3 s | Arena0_TNTRun | 3 (Bot_8-10, then Bot_14-16) | 3rd join, at 1 s: root (-10.5, 105.3, 1471.5) inside. 2nd join: stood in the arena for the 3 s grace, then fell (y 105 -> 87 -> 75 -> -10) with "Partydude896 fell into the void!" | queue (inferred) |
| Spleef | Join Spleef | 10.4 s | Arena0_Spleef | 3 (Bot_17-19) | at 1 s: (16.5, 105.3, 1480.5) inside | queue (inferred) |
| MurderMystery | Join MurderMystery | 10.5 s | Arena0_MurderMystery | 4 (Bot_20-23) | at 1 s: (-19.5, 105.3, 1459.5) inside | queue (inferred) |
- Leaving: BedWars, SkyWars, Duels, Spleef and Murder Mystery were left with client `Queue_Request:FireServer("LeaveMatch")`. The player was back at the hub (y 204.75) within 0.0-2.0 s each time, and the bots were released before the next launch.
- TNT Run needed no leave: an idle player falls through after the 3 s grace, by design ("Keep moving!" subtitle, DropDelay 0.45). The first TNT Run's read came after that fall, which is why I ran it again.
- **Source for the five modes other than Duels is inferred, not read from the match:**
  - the call reached the server as Queue_Request;
  - no harness start ran this session (harness `report` gives "no harness match");
  - QueueService.luau:137 is the only Start call that passes "queue" while TrainingService (the other caller) is not loaded with Polish off.
  - No harness command returns Source and BotCount for a non-harness match in any other mode (ISSUES #2).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript): temporary flips only, each restored byte-identical, final 42331 / 4249479984. This is the approved test procedure, not a change. [restored]

REMOTES:
- None added or changed.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED: (none persist; all proven gone in the final Edit read)
- ServerStorage DevPlayLock attribute, set twice (one per session) and cleared after each
- ServerStorage.VoxelTest WorldBaseline and C114Edit attributes (Edit, session 1), cleared after it
- ServerStorage._ScripterVerify (edit-baseline's clone folder), destroyed in the same chunk
- play-only, gone with the session: ServerStorage _ScripterQueueLog and _ScripterMatchLog attributes; the Queue_Request and Mode listeners

ASSETS USED:
- None

SCHEMA MODULE: N/A (no data change; StatsService SCHEMA_VERSION 3)

FIXES APPLIED:
- N/A (proof run)

VERIFICATION:
- [x] Every script read back; Theme back to 42331 / 4249479984 with --!strict untouched. Final Edit hashes equal the start: BotNav 14666 / 2205971747, Brains.BedWars 7260 / 3769280151, Config 73946 / 2124031413, BotHarness 96049 / 77876618, 127 LuaSourceContainers. GearHarness 51138 / 836970960 and TrainingService 13612 / 10084431 equal the repo mirror.
- [x] Remote cross-reference (R1): no remote touched. Polish-off remote set: 27, matching Net.luau's base list.
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt untouched. No Robux prompt was raised.
- [x] Every handler (E5, R3): none touched.
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3.
- [x] No magic numbers, no loadstring (E3), no permission flag (E2): nothing written.
- [x] Instances proved: final Edit read shows no DevPlayLock on Workspace, ServerStorage or ReplicatedStorage; VoxelTest attributes [], ServerStorage attributes [], no _ScripterVerify, AgentHelpers or TestEvidence. Map 2011 parts, 0 attributes. Workspace [Map, Terrain, Camera, Lighting], ReplicatedStorage [Assets, Shared], ServerStorage 11 children.
- [ ] get_console_output clean
  Both sessions carry the GearHarness/TrainingService error and the "[Main] meta harness failed to start" warning (ISSUES #1). Both come from Studio-only harness code. The live path is clean.
- [x] Play stopped after each session; get_studio_state = Edit.

ISSUES:
#1 [MEDIUM]: With Polish off, GearHarness fails to load, so MetaHarness never finishes Init and c114Gear does not exist
Location: ServerStorage.VoxelTest.GearHarness line 64 (src-mirror/ServerStorage/VoxelTest/GearHarness.luau:64, entered in ac97be0c), which reaches ServerScriptService.Server.Services.TrainingService:60 `local statsRemote = Net.Get(STATS)`. Training_Stats is Polish-only (Net.luau:101-112).
Expected: "GearHarness (class gear) is loaded either way … c114Gear with it on or off" (MetaHarness header, line 18).   Actual: with Polish off, Net.Get waits 10 s and throws "Unknown remote Training_Stats". GearHarness fails to load, and MetaHarness.Init throws after BotHarness.Extend. So:
- c114Gear is not registered;
- "[MetaHarness] ready" is never printed;
- watchFirstLife is not connected, and the first baseline mark() is not taken;
- every Polish-off Studio boot logs 1 error and 1 warning.
Commands merged before the throw still work: c114Looks, clientEvidence, metaPing and checks such as C43.
Impact:
- None for players. Main requires the harnesses only under Config.IsStudio, and TrainingService only under Theme.Polish.Enabled; the live-parity boot shows no live-path line.
- It blocks C114's c114Gear, and it leaves every Polish-off preflight console unclean, which can hide a real boot error.
Fix: luau-scripter (test code). At GearHarness:64, use the file's own ClassGear pattern:
```lua
local TrainingService: any = if Theme.Polish.Enabled
	then require(Services:WaitForChild("TrainingService"))
	else nil
```
Its only uses (lines 972, 1057) are in t125Hat and t125Trial, which are registered only when ClassGear and GEAR exist, so only with Polish on. Then the reviewer and mirror-gate check it, and one more line-21 Polish-off boot reruns `clientEvidence C114Gear` + `c114Gear {}`. That run should show "[MetaHarness] ready" and a console with only the ready lines.

#2 [LOW]: No harness read of a queue match's Source and BotCount except Duels (C16) and a server-side Bed Wars join (t128Queue)
Location: ServerStorage.VoxelTest.BotHarness. `report` reads only harness matches (currentRecord -> harnessMatches); startedMatches has no command of its own.
Expected: a direct match.Source / match.BotCount read for each of the six modes after a client queue join.   Actual: for five modes Source is inferred (above) and BotCount is counted from bot identities.
Impact: none on players. Preflight item 3 (the live play pass) will need the same read.
Fix: luau-scripter (test code, optional): a BotHarness `matches` command that returns startedMatches rows { id, mode, source, botCount, realCount, state, hasPlayer }.

Notes (no new work):
- TNT Run and Spleef: an idle player falls after the 3 s grace, by design. A computer-player pass must move, or read "in match" within 3 s of launch.
- The gamecheck printed CLEAR before both starts. No foreign DevPlayLock was seen.

WAITING ON AIDEN:
- None new. The approval "Yes, run C114" (2026-11-10) was used for these two sessions. Whether it also covers the one extra line-21 flip that the c114Gear rerun after ISSUES #1's fix needs is the Game Master's call (studio_ui, carried).

TOTAL: 0 scripts changed (Theme flipped and restored twice); 0 lines
READY FOR REVIEW
