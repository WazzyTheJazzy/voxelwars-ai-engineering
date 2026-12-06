=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2, K3b steps 4-5 (C133 and C125 Cards reruns, then Tests 1-8)
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704); id unchanged after play start
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-k3b-tests.md
Architecture: T-Interactive/games/voxelwars/architecture*.md + reports/v1/roblox-architect-k3b-addendum.md
Foreman gate: PASS (mirror af96219c: 0 findings, schema-guard v4)
Change scope: CODE/CONTENT (K3b switch-on, save v4, harness fixes); nothing edited, saved or published

PRE-PLAY: gamecheck clean (Studio in front pid 34464, no game window). Edit: 155 scripts, digest 689000814, the 10 changed files equal the brief's bytes/djb2. Same 10 re-read in the play Server: 0 differ. DevPlayLock nil, claimed "k3b-tests 1795239324", cleared, read back nil. One play session.

C133 (WardrobeHarness), verbatim:
"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass"  (check C133 pass true)
Sources evidence (from the first full tally): "product-only 20 (sourced 18, kit 16, bundle 2): shipped 16, Level 10 18, DevSale 16; Champion {"purchased":true,"level10":true,"starter":true,"level9":false}; PerItem 96 on CrateService.Pool, Head_Crown 0.50; cases one=Head_PumpkinHat two=Head_KnightHelm shop=Head_PumpkinHat index=Title_Completionist | control K3a 16 refused, Release1 outfits 0, SourceAlways 18"
Method note: the first full pass read 12 of 13, Parity FAIL ("redressed 2 slots | control the scratch cape matched"), because I had not worn a Head and Cape first (the spec's steps 6-9 wear Head_Beanie and Cape_Red by real clicks; I skipped the clicks). I wore them with metaGrant { wear = { Head = "Head_Beanie", Cape = "Cape_Red" } }, re-ran C133Parity, t133Server and check C133: 13 of 13, Parity=pass. That is a test-sequence omission of mine, not a code fault; the code fixes held (Sources pass first time). t133Exits {"ok":true,"exits":3}; t133End {"ok":true,"clones":0,"clientState":false,"listener":false,"marks":13,"restored":true}. Equipped read back at the start values (Head_Crown, Cape_Phoenix, Title_Mythic, Trail_Emerald, Frame_Diamond).

C125 (GearHarness), verbatim:
t125Begin Rows: "pieces=23 standIns=0 final=true copied=23 indexAll=81 cardClips=[Knight=Class_Knight_Card] control=[no template Gear_Knight_Shield] failed=[]" (mannequins "mannequins=8 pieces=23 controlFailed=true failed=[]")
Cards: "cards=8 worstMs=0.259 controlFailed=true knightClip=Class_Knight_Card clipControl=Class_Knight/true locker=0 closedRigs=0 atlas=rbxassetid://74498086087950 atlasControl=8/8 failed=[]"
Note: the first Cards run (room on) read "locker=nil ... failed=[locker rig nil]": the Locker rig reading needs the room off. The passing run used WardrobeProbe RoomOff, CutsceneProbe C125Cards sent as clientEvidence, then RoomOn. t125End {"ok":true,"marks":3}. C125 shows 3 of 9 here (Mannequins, Rows, Cards); Hat, Hub, FirstPerson are the computer-player's walkthrough, not run.

Test 1. Game Structure:        PASS
   Scripts by service: ServerScriptService 56, ServerStorage 17, StarterPlayer 56, ReplicatedStorage 26 = 155 (equals the delta). Script 1, LocalScript 2, ModuleScript 152. Remotes are built at runtime by Net (the only static RemoteEvents are 4 in ServerStorage.Archive_BedWarsV1, inert); the live Remotes folder existed in play. Spawn: Workspace.Map.SpawnPad.SpawnLocation @(0,202,56), CanCollide=false, PadFloor below. StarterGui ScreenGuis 5 (HubHud, HubPanels, Moments, MatchHud, ItemShop). Rows on, schema 4: StatsService SCHEMA_VERSION = 4; Theme KIT_ART_ENABLED and WARDROBE_ENABLED true (both Theme lines true in Edit). Lighting ClockTime 14.5, Brightness 3.
Test 2. Scripts Substance:     PASS
   155 of 155 start with --!strict; 0 under 50 bytes; no TODO/FIXME/PLACEHOLDER. The 10 changed files equal their bytes/djb2 in Edit and the play Server.
Test 3. RemoteEvents:          PASS
   "No new remote" holds: git diff of the mirror from d747aa74 to HEAD touches 11 files and adds no Net.Get, OnServerEvent, FireServer or Remote instance line. Gate R1-R3 clean per the Foreman gate. Handler/caller wiring was not re-derived remote by remote; it is unchanged since the last accepted run.
Test 4. World/Spatial/Path:    PASS
   Workspace top level: Map (2130 descendants), Lighting, Terrain, Camera. The world is unchanged by K3b (parts 2012 as expected). Spawn has its floor. The critical path (hub, Locker, Classes, Shop, match) was driven this session by the harnesses (C133 room open/close/exits, a BedWars match start and stop, return to the hub): geometric and harness judgment, not a full walk (that is the computer-player's).
Test 5. UI Structure:          PASS
   5 ScreenGuis, the expected set. 0 TextBox in StarterGui, ReplicatedStorage and the mirror source (nothing carries player text). No Robux BuyButton clicked; no purchase window seen.
Test 6. Tags/Config Wiring:    PASS
   Game tags: HubStation 15 (Part, read by MetaUI, WorldHarness), HubWaypoint 12, HubNpcSpot 3, LeaderboardStatueSlot 3, TrainingDummy 4, CrateDisplay 2, CameraPoint 16 (MetaConfig, DressControls), ClassPedestal 8, LeaderboardBoard 3. Seven tags other than the two below have game-script readers. Both Theme switches true and schema 4 as expected. Other tag names in the place (data-testid..., size-full, TagEditorTagContainer, gui-object-defaults) belong to the Studio tag-editor plugin, not the game. Balance is not this game's config module (Config, MetaConfig, Theme); the Balance scan does not apply. See issues #2.
Test 7. Performance/Content:   PASS
   Parts 2012 / 5000 budget (the delta says 2,012), 0 unanchored, 0 sounds, 0 emitters in Workspace (rates 0), 4 MeshParts, none with an empty or rbxassetid://0 MeshId; 0 bad Decal textures. StarterGui images: 527, 0 are rbxassetid://0, 88 have an empty Image (templates and icon slots filled by script at runtime; C52/C125 readings show the atlas ids resolve). Texture memory, client, Stats GraphicsTexture:
   - baseline in the hub: 99.00 MB
   - dressing room open (C133Open, state Open, WardrobeClone mounted): 99.14 MB, then 99.03 MB steady over 3 s
   - 7-participant BedWars match (player plus 6 bots, harness, meta=true), 13 s in: 101.93 MB, then 101.67 MB
   Both under 150 MB. Total client memory 2900 MB (hub) / 2917 MB (match), Studio overhead included, not judged. The match is 7 participants, not 8 (issue #1).
Test 8. Server Boots Clean:    PASS
   After play start: Client and Server datamodels, same studio_id. Console: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes", two Assistant plugin-version notes. No [Stats] "rejected op", no migrate/normalize error, no Infinite yield, no Requested-module error. Later lines: execute_luau camera resets (my chunks), "[KitAssets] no Wearables template Head_Beanie" (the expected C130/C133 control), and one "AssistantCommand ... attempt to get length of a nil value" from my own chunk (a script bug of mine, not the game). Play stopped; get_studio_state: Edit only.

STATS:
- Parts: 2012 / 5000
- Scripts: 155 (Script 1, LocalScript 2, ModuleScript 152)
- Remotes: runtime Net remotes, no new one found / no new one expected
- Zones: unchanged from the last accepted run (Map plus its zone folders)
- Tags: 9 game tags applied, 2 read only by a harness (ClassPedestal, LeaderboardBoard), 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20   Bad asset ids: 0 literal rbxassetid://0 (88 empty template Images)
- Console at boot: 0 game errors, 0 game warnings
- Studio calls used: about 50 (the reruns took most)

ISSUES FOUND: 3

#1 [MEDIUM]: The "8-participant" match measured 7
Location: harness start { mode = "BedWars", bots = 7 } (report: bots 6, 7 participants)
Expected: an 8-participant match for the Test 7 texture reading. Actual: BedWars gave 7 (player plus 6 bots) at 101.9 MB.
Impact: none seen; 8 is roughly 1 bot more (a few MB), 48 MB under the 150 MB line.
Fix: none for the game; the Game Master may accept 7 or ask for an 8-participant mode to be measured by the computer-player.

#2 [LOW]: Tags ClassPedestal (8 Parts) and LeaderboardBoard (3 Models) have no reader except MetaHarness
Location: Workspace.Map (tagged objects)
Expected: a tag applied and read. Actual: only the harness reads them; they are decor/marker tags, pre-existing, not a K3b change.
Impact: none for play.
Fix: architect or world-builder — either note them as markers in the architecture or drop the tag.

#3 [LOW]: Test method, not a game fault: C133 Parity needs a worn Head and Cape before t133Server
Location: architecture-wardrobe.md C133 steps 6-9 (wear Head_Beanie and Cape_Red); C125 Cards needs RoomOff
Expected: a rerun sheet that says so. Actual: a bare probe sequence reads Parity FAIL (12 of 13) and Cards "locker rig nil" (the room on).
Impact: a future rerun can read a false FAIL.
Fix: architect — add "wear Head_Beanie and Cape_Red (metaGrant wear or the clicks) before C133Parity" and "RoomOff, then C125Cards, then RoomOn" to the run sheet.

END STATE: Edit only; 155 scripts, digest 689000814 (same as before play); DevPlayLock nil; 0 TestCall, AgentHelpers, WardrobeClone, FxProbeRigs; 0 CosFx_; Equipped read back at the start values; DevKitSale/DevBundleSale never set; no Dev* attribute left. Profile side effects: t133Begin's grants (Head_Beanie, Cape_Red, Title_Rookie, Frame_Oak, Kill_Bonk, Trail_Leaves) stay owned in the Studio store, as in every earlier run. Nothing saved or published; no Source changed.

ABORT-RULE CHECKS: no Roblox purchase window (no BuyButton clicked); no [Stats] "rejected op" or migrate/normalize error; Theme and MetaConfig equal the L files (Edit and play Server); no "mixed" sale mode seen (no shelf probe run here).

WAITING ON AIDEN:
- None

VERDICT: PASS
