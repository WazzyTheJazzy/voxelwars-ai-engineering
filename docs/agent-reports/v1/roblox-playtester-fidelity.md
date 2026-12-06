=== PLAYTEST REPORT ===

Cycle: voxelwars v1, fidelity build 1
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704, universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-fidelity.md
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md (rev 2 overrides rev 1), architecture.md and architecture-hub.md in force
Task: eight structural tests on the fidelity build (blocky rig, client skins, code-driven animation, 21 MaterialVariants, Locker Head tab, atlas v3, props, ItemModels, Realistic lighting)
Foreman gate: PASS (69 scripts, all gates clean at commit ceed8ee; later one-line edit ChipColors.SelectedText = #FFFFFF, verified live as 1,1,1)
Change scope: FULL - new rig, skin, animation and material systems across server, client, config and world

MANIFEST: 69 scripts, 26 remotes, 17 zones, 9 tags, 8 new Config/MetaConfig row groups checked (Character.Rig, Anim, Inventory.HeldGrips, Meta.Character, LockerTabs, Slots, ChipColors, Fidelity), 4 ScreenGuis expected (HubHud, HubPanels, Moments, MatchHud); part budget 2770 (architecture; hard ceiling 5000; static cap 2172)

Test 1. Game Structure:        PASS
   69 LuaSourceContainers: 1 Script (ServerScriptService.Server.Main), 2 LocalScript (ClientMain, StarterCharacterScripts.Animate), 66 ModuleScript. Expected 69. Exactly 1 ProcessReceipt assignment in the place.
   MaterialService: 21 MaterialVariants, all named VW_, all with ColorMap, NormalMap and RoughnessMap set.
   ReplicatedStorage.Assets: BlockFaces (2 Texture), Fx (12), Character (Skins 6, Hair 7, Eyes 5, Band 1, Debug 1), ItemSkins (6 Decal). Hair 7 and Eyes 5 are correct under rev 2 section A: Hair_Default and Eyes_Default add no Texture. The rev 1 C43(b) wording (Hair 8, Eyes 6) is stale (issue #8).
   ServerStorage.ItemModels: 3 MeshParts (Sword 3x3x0.19, Pickaxe 2.8x2.8x0.19, Bow 2.6x2.8x0.19), MeshId and TextureID set on all three. Config.Inventory.HeldGrips has 3 rows.
   Remotes folder is created by Shared.Net at server start (absent in Edit by design; proven in Test 8). Config module is Shared.Config plus Shared.MetaConfig (there is no module named Balance in this game).
   SpawnLocation: Workspace.Map.SpawnPad.SpawnLocation. StarterGui ScreenGuis: HubHud, HubPanels, Moments, MatchHud (Enabled false in Edit, shown by the match).
   Leftovers: Workspace._VW_DesignerTest is gone (checked in Edit and in play). ServerStorage.MeshyTrial is still there (issue #6). Lighting: LightingStyle Realistic, PrioritizeLightingQuality true, Brightness 3.00, ClockTime 14.5. Lighting.Technology not tested, as instructed.
   AnimationData.Version in Studio Source is 93c17667ce9e (matches the Task; the scripter's report quotes the older 541d0194f841).
Test 2. Scripts Substance:     PASS
   All 69 start with --!strict. No TODO, FIXME or PLACEHOLDER anywhere. None is near-empty. Large heavy scripts present at tier (StatsService 1305 lines, MetaConfig 1292, MatchService 950, MetaUI 1512, Hud 717, AnimationPlayer 714, MatchHud 655, AnimationData 1266, CharacterSkin 340, CharacterRig 221, SkinLayout 135). New fidelity scripts all exist at the stated paths: CharacterRig, SkinLayout, AnimationData (Shared), AnimationCues (Server.Services), AnimationPlayer and CharacterSkin (Controllers), Animate (StarterCharacterScripts).
   Animate is a 4-line comment stub on purpose (it stops the engine inserting its default Animate); it is the only deliberate stub. The next smallest are Meta (43 lines, a light client controller), Grid (47) and ReceiptService (67), all at or above the light tier (15+).
   Class vs location: server code under ServerScriptService/ServerStorage, client code under StarterPlayer, shared modules under ReplicatedStorage.Shared; no server module sits in a shared tree.
Test 3. RemoteEvents:          PASS
   26 expected (Shared.Net NAMES), 26 found at runtime in ReplicatedStorage.Remotes, all RemoteEvent. Each has a handler AND a caller: 17 client-to-server remotes each have exactly one OnServerEvent service and at least one FireServer controller (Block_Action, Inventory_SelectSlot, Combat_Attack, Combat_Shoot, Combat_UseItem, Shop_Purchase, Queue_Request, Profile_Ready, Class_Unlock, Class_Equip, Upgrade_Buy, Locker_Equip, Crate_Open, Store_Buy, Store_PromptProduct, Index_Claim, Index_MarkSeen). The 9 server-to-client remotes each have a server sender and an OnClientEvent controller (Inventory_Sync, Hud_Title and Combat_Knockback fire through Participant.FireClient with a local alias, confirmed by script_grep).
   Changed remote Locker_Equip: caller MetaUI fires (slot, id) and (shown slot, false); handler CosmeticService.equip takes (player, slot: unknown, cosmeticId: unknown) with RateLimiter.Guard, string and SLOT_SET check (10 slots), false means default, IsId check, row exists, row.Slot == slot, owned or Free == true. Payload shape matches the architecture.
   No remote added or removed. Note: ServerStorage.Archive_BedWarsV1 holds 4 legacy RemoteEvents (BlockEvent, ShopPurchaseEvent, StateChangeEvent, CombatEvent); archived, not in ReplicatedStorage, not live.
Test 4. World/Spatial/Path:    PASS
   Zones: 17 found / 17 expected under Workspace.Map (HubIsland 111 descendants, SpawnPad 63, Spine 32, Walkways 87, HubWaypoints 12, Plaza 139, ArenaPortal 113, LeaderboardRow 137, ClassesHall 231, IndexLibrary 204, Garden 109, ShopStall 160, UpgradesStall 119, LockerBooth 102, CrateStage 121, TrainingYard 126, Decor 260). Every zone is non-empty.
   Spawn: one SpawnLocation at (0, 201.6, 56), size 6x0.2x6, Neutral, CanCollide false, with Workspace.Map.SpawnPad.PadFloor directly below (raycast hit). Runtime character stood at (0, 204.75, 55).
   Critical path: all 15 HubStation PromptAnchors (ArenaPortal 1, ClassesHall 9, CrateStage, IndexLibrary, LockerBooth, ShopStall, UpgradesStall) carry a StationPrompt ProximityPrompt, have a floor part under them (y 201.5 to 202.5), and PathfindingService (agent radius 2, height 6, jump allowed) from the spawn returned Success for all 15. The first goal in the hub is ArenaPortal at (0, 203, 20), 36 studs from spawn. This is a geometric judgment in Edit, not an observed walk. The arenas are built at run time (ArenaOrigin (0,100,1500)) and were not entered here.
   Hub kill plane is Y 140 (LobbyOrigin 200, LobbyKillDepth 60). Workspace.Simulator Icon Pack sits at Y 94.5 to 96, below the kill plane, so it cannot be walked on (issue #1).
   Unanchored parts: 0.
Test 5. UI Structure:          PASS
   ScreenGuis 4 / 4 expected, all ResetOnSpawn false. Walkthrough path objects found with the right classes: HubHud.LeftGrid.LockerButton (TextButton), HubPanels.LockerPanel.Body.Tabs (ScrollingFrame, 7 tab buttons: HeadTab, NameColorTab, TitleTab, FrameTab, KillMessageTab, DropTrailTab, CapeTab = LockerTabs 7), Tabs.HeadTab, Body.HeadSections with SkinChip, HairChip, EyesChip, HatChip (all TextButton, plus a UIListLayout), Body.ItemGrid (ScrollingFrame), Body.SeenByOthers (ViewportFrame), HubPanels.Templates.ItemCard (TextButton). 83 GuiButtons in StarterGui.
   ItemGrid base transform in Edit is Position (0.21,0,0,0), Size (0.43,0,1,0). The Head-tab shift (0,58) comes from MetaUI at run time and was not opened in this run.
   Run-time ScreenGuis seen in PlayerGui: HubHud, HubPanels, Moments, MatchHud (off), VoxelWarsHUD (built by Controllers.UI line 185), Freecam (Studio's own).
   TextBoxes in StarterGui: NONE. No script creates a TextBox or references TextChatService or FilterStringAsync. No player-to-player text channel exists. Kid-safety: clean.
Test 6. Tags/Config Wiring:    PASS
   Tags applied (world count, ClassName): CameraPoint 16 Part, ClassPedestal 8 Part, CrateDisplay 2 Model, HubNpcSpot 3 Part, HubStation 15 Part, HubWaypoint 12 Part, LeaderboardBoard 3 Model, LeaderboardStatueSlot 3 Part, TrainingDummy 4 Model. Counts and ClassNames match the architecture-hub tag table. There are no phantom tags (a tag read by a script and absent from the world).
   Readers: HubStation (MetaUI), LeaderboardStatueSlot (MetaUI), HubNpcSpot (LobbyService NPC_TAG), HubWaypoint (BotService and the Hub brain). ClassPedestal is reached by name (ClassService FindFirstChild("Pedestal")), LeaderboardBoard by name (LeaderboardService Board_<Id>), TrainingDummy by its TrainingDummy attribute (Interact). CameraPoint and CrateDisplay have no reader (issue #7).
   Attribute values: HubStation Station/ClassId values sane (Portal, Shop, Upgrades, Locker, Crates, Index, Classes; ClassId Tank, Builder, ...). HubNpcSpot Look* attributes are stale rev 1 ids (issue #2).
   Config rows, all present with expected values (read from fresh clones, not the Edit cache): Character.Rig (13 keys; HipHeight 0, R6LegLength 2.25), Anim (49 keys; Clips 20, ClipRows 20), Inventory.HeldGrips (3), Bots.WalkAnimationId "", Bots.BridgeCenterTolerance 1, Bots.Spleef.HoleOvershoot 1.5; Meta.Slots 10, LockerTabs 7, SlotLabels 4, SectionChips 4, LockerHints 10, SeenCamera 3, Character (14 keys; BotLooks 8, NpcLooks 3, DefaultLook 3), ChipColors (4; SelectedText 1,1,1 = #FFFFFF), Fidelity.TextureBudgetMb 160, UI.IconResample Pixelated, UI.PixelTextSizes 6, NameTag.StudsOffsetY 2.2, Textures.PendingArt {} ; 20 Free look rows (6 Skin, 8 Hair, 6 Eyes). The lighting presets live under Meta.Hub (PostFx, PostFxNames), not a top-level LightPresets key.
   Every new Anim and Character.Rig child key is read somewhere. Unused keys: Config.AllowSoloInStudio (issue #4) and Meta.Fidelity (issue #5). No key is used without being defined.
Test 7. Performance/Content:   PASS
   Parts: Workspace 2211 in Edit (Map 2034, which is inside the expected 2034 to 2172 and under the 2172 static cap; 177 in the stray Simulator Icon Pack). In play: 2334 total, Map 2050. Against the architecture's 2770 total (static plus runtime rigs): under. Hard ceiling 5000: under. Arena voxels are per match and were not built.
   Unanchored: 0. Sounds 0. ParticleEmitters 0 (combined Rate 0 / 80, max 0 / 20). Point or spot lights in Workspace: 36. MeshParts in Workspace: 0.
   Bad asset ids in Edit: 1 real (ServerStorage.MeshyTrial.WoodCrate_Meshy.MeshId empty, issue #6). 12 StarterGui template icons have Image "" on purpose (KitSlot2/3, ItemCard and IndexCell templates, Hotbar Slot2-9): MetaUI.setIcon and MatchHud set IconRects.Atlas at run time; not asset defects. No rbxassetid://0 anywhere.
   (a) ContentProvider:PreloadAsync from the Client, 89 distinct ids from art/uploaded-fidelity.json as rbxassetid:// strings, finished in 0.5 s: Success 19, Failure 70, no result 0, other 0. A repeat gave the same 19 / 70. First 10 failing ids with row names: VW_Wool 88629628852955; VW_Wool_n 138845995240506; VW_Wool_r 103811998733718; VW_Clay 87192804167786; VW_Clay_n 94392165197918; VW_Clay_r 86906032010095; VW_Wood 104726371795394; VW_Wood_n 79383911414392; VW_Wood_r 114745640156750; VW_EndStone 112993641553822. The other 60 failures: the remaining 50 VW_ colour, normal and roughness maps (all 60 of the 20 uploaded variants fail, 20 variants x 3 maps), TNTTop 78041897484011, IconAtlasV3 77323326422392, and 8 carrier ids: Skin_Peach, Skin_Deep, Hair_LongBrown, Hair_Auburn, Eyes_Amber, StoneSword, IronSword, WoodPickaxe. The 19 successes: GrassTop, Skin_Default, Skin_Tan, Skin_Brown, Skin_Fair, Hair_ShortBlack, Hair_Ginger, Hair_Blonde, Hair_BuzzDark, Hair_CurlyBlack, Eyes_Brown, Eyes_Green, Eyes_Grey, Eyes_Hazel, TeamBand, Skin_Debug, WoodSword, IronPickaxe, Gun.
   READ THIS BEFORE ACTING ON THE 70: the raw-string result is contradicted by every other path to the same ids, in the same Client session. (1) ContentProvider:GetAssetFetchStatus on all 63 MaterialVariant maps returned Success 63 of 63. (2) GetAssetFetchStatus on IconRects.Atlas (77323326422392) returned Success, and a PreloadAsync of PlayerGui (135 atlas ImageLabels) returned Success 918, Failure 0. (3) Instance PreloadAsync of ReplicatedStorage.Assets.Character returned Success 20 of 20 distinct ids, ItemSkins Success 6 of 6, BlockFaces (GrassTop and TNTTop) Success 2 of 2; these include the eight carrier ids that failed as raw strings. (4) An Edit-mode cross-reference found all 89 ids referenced by a live instance property (60 MaterialVariant maps, 29 Assets carriers and faces, 1 atlas) and none unreferenced. (5) The client drew 37 Textures on the player rig and GraphicsTexture sits at 54.5 MB. I therefore read the 70 Failures as an artifact of preloading raw Decal asset id strings, not as assets that fail to load. I did not see the pixels (no screen_capture), so the computer-player or look pass should still look at a block face and the Locker once. If the Game Master wants the raw-string count to gate, it reads 70 of 89 failed.
   (b) Stats GraphicsTexture: 50.5 MB before the preload, 50.5 MB after, 54.5 MB later in the session (budget 160). Texture count on the player's own character: 37 by descendant count and 37 from CharacterSkin.Count (expected about 37). PreloadAsync via instances finished in under 3 s for everything.
   Render check: RenderStepped fired 23 times in 1 s and 45 times in 2 s (about 22 fps), so Studio was rendering (not minimised, not 0). I took no window action.
Test 8. Server Boots Clean:    PASS
   After start_stop_play(true), get_studio_state read Play with DataModels Client and Server. Server chunk after task.wait(5): 1 player; ReplicatedStorage.Remotes present with 26 remotes, 0 non-RemoteEvent; StarterPlayer.StarterCharacter present (Model, tag VW_Rig) and StarterPlayer.LoadCharacterAppearance false; Workspace.HubActors present with 11 rigs; Lighting.VW_Bloom, VW_Grade, VW_SunRays, VW_Sky present, Terrain.VW_Clouds present, GlobalShadows true, LightingStyle Realistic; ServerStorage.VoxelBots.RigTemplate RigVersion 1; Workspace._VW_DesignerTest absent. Player character: R6 Humanoid, HipHeight 0, Health 100, children Torso, Head, Right Arm, Left Arm, Right Leg, Left Leg, HumanoidRootPart, Hitbox, Humanoid, Animate (LocalScript), plus Cosmetic_Head and Cosmetic_Cape (from the Studio DataStore profile) and an engine AudioEmitter and Health script; 0 Accessories; Look attributes Skin_Brown / Hair_ShortBlack / Eyes_Green (saved Studio profile, scripter issue #8).
   Console after boot, and again after all Client work: three lines only ("[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)", "[VoxelWars] Server ready with 6 modes"). 0 errors, 0 warnings, no "attempt to", no "is not a valid member", no "Infinite yield", no "Requested module experienced an error".
   Session stopped: yes. get_studio_state after stop: Edit, available DataModels Edit only.

STATS:
- Parts: 2211 / 2770 in Edit (Map 2034); 2334 in play (Map 2050); hard ceiling 5000
- Scripts: 69 (Script 1, LocalScript 2, ModuleScript 66)
- Remotes: 26 found / 26 expected
- Zones: 17 found / 17 expected
- Tags: 9 applied, 2 orphan (CameraPoint, CrateDisplay), 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20   Bad asset ids: 1 real (MeshyTrial), 12 empty-by-design templates; raw-string PreloadAsync 19 Success / 70 Failure / 0 no result (see Test 7)
- Console at boot: 0 errors, 0 warnings
- Studio calls used: about 60 (over the 25-40 budget: the Net-based remotes and the tag and key aliasing needed extra per-item reads, and the preload needed cross-checks)

ISSUES FOUND: 8

#1 [MEDIUM]: Stray Workspace.Simulator Icon Pack, 177 parts not in any architecture
Location: Workspace.Simulator Icon Pack (Folder, 16 sub-folders: Arrows, parts, Potions, Coins, Gems, Luck, ...)
Expected: Workspace holds Map, Terrain, Camera (and runtime HubActors, arenas). Nothing in the architecture or any script names this folder.   Actual: 378 descendants: 177 anchored CanCollide Parts, 125 Decals, 20 SurfaceGuis, 20 TextLabels, 20 UIStrokes, at X -25..43, Y 94.5..96.0, Z 150..228. No script references it (script_grep "Simulator Icon Pack" returns nothing).
Impact: none in play today (it is 45 studs below the hub kill plane at Y 140 and far from the arenas at Z 1500), but it ships in the place file, adds 177 parts and 125 Decals to the part count, and looks like a pasted toolbox pack or an icon-source leftover.
Fix: world-builder - confirm it is not the icon-atlas source Aiden needs, then delete it, or move it to ServerStorage if it must be kept.

#2 [MEDIUM]: HubNpcSpot Look attributes still hold rev 1 ids; the code falls back
Location: Workspace.Map.ShopStall.NpcSpot, Workspace.Map.UpgradesStall.NpcSpot, Workspace.Map.LockerBooth.NpcSpot (Part, tag HubNpcSpot)
Expected: LookSkin, LookHair, LookEyes name rows of Meta.Cosmetics (rev 2 section A: NpcLooks re-picked; section 3 says spots get the NpcLooks rows) and TorsoColor and LegsColor are retired.   Actual: 8 of 9 values name no row (Shop: Skin_Clay, Hair_CurlyBrown, Eyes_WideHazel; Locker: Skin_Frost, Hair_LongBlonde, Eyes_RoundBlue; Upgrades: Skin_Ash, Hair_BuzzDark which is a row, Eyes_NarrowGrey). TorsoColor and LegsColor are still on the spots. Live NpcLooks are Shop Skin_Tan / Hair_CurlyBlack / Eyes_Hazel, Locker Skin_Fair / Hair_Blonde / Eyes_Green, Upgrades Skin_Brown / Hair_BuzzDark / Eyes_Grey.
Impact: none for players: LobbyService.keeperLook takes a spot id only when it names a row of that slot, else NpcLooks[Role], and the scripter saw the right looks in play (Maple Skin_Tan). The world data is stale and only the fallback hides it. Rated MEDIUM rather than HIGH for that reason; upgrade it if you want strict attribute matching.
Fix: world-builder - set the nine Look* attributes on the three spots to the NpcLooks rows above and remove TorsoColor and LegsColor.

#3 [MEDIUM]: Raw-string PreloadAsync reports 70 of 89 uploaded ids as Failure, against every engine-level check
Location: art/uploaded-fidelity.json ids, checked from the Client with ContentProvider:PreloadAsync
Expected: Success for all 89.   Actual: Success 19, Failure 70, no result 0 (Test 7 (a) lists the first 10 and the full pattern). The engine's own fetch status says Success for all 63 MaterialVariant maps, the atlas, 918 PlayerGui assets, and 28 carrier and face ids loaded through instances.
Impact: if the 70 were real, block materials, the icon atlas and 5 skin and hair looks would not draw; the evidence says they do (37 Textures on the rig, 54.5 MB texture memory, fetch status Success). The risk is a false alarm in the next cycle, or a missed real failure if someone trusts the raw-string number.
Fix: Game Master - do not treat the raw-string count as an asset failure; for future preload checks use GetAssetFetchStatus on the live properties or PreloadAsync on instances; have the computer-player capture one block face and the Locker once to settle it by eye.

#4 [MEDIUM]: Config.AllowSoloInStudio is defined and read by nothing
Location: ReplicatedStorage.Shared.Config line 71 (AllowSoloInStudio = ALLOW_SOLO_IN_STUDIO)
Expected: every Config key has a reader.   Actual: no script outside Config reads it (script_grep returns only the definition).
Impact: none; dead config. Not new in this build.
Fix: luau-scripter - read it where the solo-in-Studio rule lives, or remove the key.

#5 [MEDIUM]: Meta.Fidelity (TextureBudgetMb 160) is read by no script
Location: ReplicatedStorage.Shared.MetaConfig line 819 (Fidelity = { ... })
Expected: the architecture names TextureBudgetMb as the W4 and Test 7 budget.   Actual: defined, never read, including by MetaHarness (the other "Fidelity" hits are comments). Measured GraphicsTexture 54.5 MB is far under the 160 value.
Impact: none; the budget is documentation only.
Fix: luau-scripter - have MetaHarness (or a client debug query) compare GraphicsTexture to it, or note in the config that it is a manual budget.

#6 [LOW]: ServerStorage.MeshyTrial leftover with an empty MeshId
Location: ServerStorage.MeshyTrial.WoodCrate_Meshy (MeshPart)
Expected: gone before staging.   Actual: 1 MeshPart, MeshId empty. This is the known empty spike you asked me to report.
Impact: none in play (server storage, not replicated); it would ship in the place and trips an empty-MeshId scan.
Fix: Game Master - delete ServerStorage.MeshyTrial before the stage step.

#7 [LOW]: Tags CameraPoint (16) and CrateDisplay (2) have no reader
Location: Workspace.Map.*.CameraPoint_* (Part, 16), Workspace.Map.CrateStage.CrateDisplay_Gem and CrateDisplay_Wood (Model, 2)
Expected: architecture-hub lists CrateDisplay as "client bob, reveal"; CameraPoint as a per-zone camera marker.   Actual: no script mentions either tag or the name CrateDisplay. The cameras are presumably for the screenshot and showcase tooling; the crate bob and reveal is not implemented. Neither belongs to the fidelity build.
Impact: the crate display models sit still; no progression object is affected.
Fix: architect - decide whether the CrateDisplay bob is still wanted (then luau-scripter wires it) or the tag is dropped from the table.

#8 [LOW]: Architecture text drifted from the shipped numbers
Location: T-Interactive/games/voxelwars/architecture-fidelity.md (rev 1 section 5 HipHeight 0.25; PLAY-TEST WALKTHROUGH step 9 C43(b) "Hair 8, Eyes 6"; C41(c) and C40(d) wording; step 1 LookSkin "Skin_Ember")
Expected: the document matches the build.   Actual: shipped HipHeight is 0 with R6LegLength 2.25, carriers are Hair 7 and Eyes 5 (Default rows add no Texture), default look is Skin_Default, and two check descriptions were rebuilt (scripter ISSUES #1 and #5).
Impact: the next reader of the walkthrough will expect numbers that cannot occur.
Fix: architect - correct those lines.

WAITING ON AIDEN:
- None (this run raises no new gate; the scripter's earlier asks, the 3D import save, Lighting > Technology = Future, saving the place and the live publish decision, are unchanged)

VERDICT: PASS
