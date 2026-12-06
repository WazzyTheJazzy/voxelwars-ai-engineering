=== PLAYTEST REPORT ===

Cycle: VoxelWars one-shot, round voxel3d, sign-off (game root T-Interactive/games/voxelwars/)
Studio: 4f2796dd-b455-496e-af09-b37093b0a153 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-voxel.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md (sections 1, 2, 3, 6, 7, 8, 9); part budget and tags from architecture-hub.md
Task: eight structural tests on the voxel 3D round before sign-off, plus saved-content size and clean-up candidates
Foreman gate: PASS (84 scripts, 0 findings, mirrored 2026-11-03T21:14Z, commit 2423e26). Independently confirmed: djb2 of all 84 scripts in Studio equals the mirror manifest, 84 match, 0 differ, 0 extra, 0 missing, so the place under test is the gated tree.
Change scope: FULL - 99 models, Vault, chest cutscene, live 3D icons, worn hats and capes, voxel held items, Frames, atlas v4, 34 new clips, keeper props

MANIFEST: 84 scripts (45 server, 2 harness, 14 shared, 23 client), 27 remotes (none new), 17 zones + Vault, 9 hub tags (contract names none), 0 Balance keys (this game uses Config/Theme/MetaConfig: 436 alias refs + 38 Theme.Voxel3D refs + 9 Theme.Cutscene refs resolved), 5 ScreenGuis expected, 99 children of Assets.Models (91 MeshParts + 2 chest Models + 6 saved Cape_ Models), 50 contract clip names + 4 prop clips; part budget 3255 runtime (hard limit 5000, architecture-hub.md); emitter caps 20 per emitter / 80 combined (defaults, the contract sets none)

Test 1. Game Structure:        PASS
   Scripts by service: ServerScriptService 45 (Main is the one Script), ServerStorage 2 (VoxelTest.BotHarness, MetaHarness), ReplicatedStorage.Shared 14 (incl. new BlockCube, PropClipData), StarterPlayer 23 (ClientMain and Animate are LocalScripts, 21 Controllers incl. new RigPreview, Icon3D, PropClips, ChestCutscene, CutsceneProbe). Totals: 1 Script, 2 LocalScript, 81 ModuleScript.
   Assets.Models: 99 children, exactly the manifest: 91 MeshParts, Chest_Wood and Chest_Gem (Model, PrimaryPart Body, parts Body/Lid/Lock, Attachments Hinge/Mouth/LockSeat on Body), and the 6 saved Cape_<Id> Models (PrimaryPart Handle, kept by contract).
   Assets.Vault: Model, PrimaryPart Origin, every child the contract names exists (Origin, Anchor_Chest, Anchor_Character, Anchor_ItemRest, Cam_Wide/Medium/Close/Crane/End, Torch_1..6, RoomLight_1..4, ChestKey, FloorKick) plus folders Shell, Pillars, VaultDoor, Shelves, Props.
   Rollback kept: ServerStorage.UIBackup_Pixel (HubHud, HubPanels, Moments, MatchHud; 1,678 instances), ServerStorage.ItemModels (Sword, Pickaxe, Bow), ServerStorage.Cosmetics (Head, Cape). Nothing new in Workspace (Map, Terrain, Camera only). Rest of the contract: SpawnLocation exists, Theme.Art.VoxelPalette = rbxassetid://109967565793613, IconRects.Atlas = v4 130037767510864 with the switch on (v3 77323326422392 with it off, read in IconRects source), Theme.IconResample.Atlas = Default.
   Leftovers: no "_VW_" in any instance name or any script source (0 hits), no AgentHelpers/GameStateBridge/AgentControl anywhere, no ProcessReceipt except the one in ReceiptService, no PromptPurchaseFinished.

Test 2. Scripts Substance:     PASS
   All 84 are --!strict; no TODO, FIXME, PLACEHOLDER or loadstring; none near-empty. Contract modules: RigPreview 246 L (Clone, Show, Clear, HeadItem), Icon3D 791 L (Mount, Release, BindTree, ReleaseTree, Debug), PropClips 290 L (Play), AnimationPlayer 1224 L (Play, LookAt), ChestCutscene 1674 L (Start, SkipToEnd, Stop), Rewards 1682 L, BlockCube 96 L (shared Build/BuildTextured), PropClipData 2018 L, AnimationData 14,881 L / 371 KB. The five contract modules (RigPreview, Icon3D, PropClips, AnimationPlayer, ChestCutscene) end in their return line. UIKit does not require Icon3D (hook only). CrateService reads Theme.Reveal.Times.End and does not mention Cutscene.
   Clip data: AnimationData holds 70 clips (the old 20 + all 50 contract names, 0 missing); PropClipData holds Chest_Drop, Chest_Rattle, Chest_Burst, Chest_IdleBreath. Class vs location is right (only Main is a Script; client code is ModuleScript/LocalScript under StarterPlayer).
   Held items: all 14 non-block items have Assets.Models.Item_<Id>, a HeldGripsVoxel row (by id, Tool or Kind) and a HeldScale row; all 23 blocks build through BlockCube.Build and BuildTextured. InventoryService sets HeldItem Anchored false, CanCollide/CanQuery/CanTouch false, Massless true, and welds with C1 = PivotOffset.

Test 3. RemoteEvents:          PASS
   27 remotes in Net.NAMES; the round adds none. Net creates them on the server at boot (none exist in Edit, by design). Every name is referenced by a server script and a client script; Client to Server ones have an OnServerEvent side and a FireServer caller, Server to Client ones a FireClient/FireAllClients side and an OnClientEvent listener (presence checked per remote; payload shapes not re-derived because nothing changed there, and R1-R3 are clean). No Net.Get name outside the 27. Boot check: 27 remotes under ReplicatedStorage.Remotes on both Server and Client. Only RemoteEvents in the whole Edit place besides those: 4 inert ones in ServerStorage.Archive_BedWarsV1.

Test 4. World/Spatial/Path:    PASS
   Geometric judgment, not observed (no eye saw it). Spawn: Workspace.Map.SpawnPad.SpawnLocation at (0,202,56), CanCollide false, PadFloor (CanCollide true) directly below it; at boot the character stood at (0,204.75,54). Zones: 17 Map folders as in architecture-hub (HubIsland, SpawnPad, Spine, Walkways, HubWaypoints, Plaza, ArenaPortal, LeaderboardRow, ClassesHall, IndexLibrary, Garden, ShopStall, UpgradesStall, LockerBooth, CrateStage, TrainingYard, Decor); parts 2011 + Terrain.
   Vault: shell interior measures 45 x 27 x 33 studs (contract: about 44 x 26 x 34), fully closed (Floor 51x39, Ceiling, 4 walls 3 thick, no gap). 258 parts (limit 300), all Anchored, CanCollide/CanQuery/CanTouch false. Anchor_Chest y 0.60 = pedestal upper step top 0.60; Anchor_Chest faces -Z; all five Cam_* look about +Z (0.0 to 0.28 in X, -0.13 to 0.35 in Y) from inside the room at z -15.4 to -5.4; Anchor_Character at (6.5,0,-0.8) is on the screen-left side for a +Z camera, look (-0.71,0,-0.71); Anchor_ItemRest (0,8.6,1.8) above the chest. FloorKick 12 plates (max 12). Torch_1..6: ParticleEmitter Flame and PointLight Glow, both Enabled false. ChestKey SpotLight Key Enabled true. Palette: 22 distinct colours (stone greys, warm stone, wood browns, gold, white), one orange (232,122,34) on 6 parts, no saturated purple, blue, green or red.
   Chests (both): Body/Lid/Lock sizes 6x2.6x4, 6x2x4, 1.6x2.6x0.4 match the manifest; Hinge (0,2.6,2) with axis X, Mouth (0,2.6,0), LockSeat (0,1.9,-2) in model space, all within 0.01 of the manifest; Lid seam at 2.6.
   Filed meshes: all 97 (91 + 6 chest parts): ClassName MeshPart, Size and bounding-box centre within 0.011 of the manifest, Anchored true, CanCollide/CanQuery/CanTouch false, Massless true, CastShadow false, Material SmoothPlastic, Color white, TextureID rbxassetid://109967565793613, MeshId non-empty. Rest rotation is a half turn about Y (LookVector +Z) and GetPivot() has identity rotation with the pivot at the model origin, on every one. Head_ (5), CapeMesh_ (7), Item_ (25 incl. DiamondShovel, GoldenApple), Prop_ (3), Mode_, Res_, Slot_, Upgrade_, Cos_ all included. Slot_Frame and Cos_Frame_Oak share one MeshId (same art), nothing else shares.

Test 5. UI Structure:          PASS
   StarterGui: HubHud, HubPanels, Moments (Enabled), MatchHud and ItemShop (Enabled false, opened by their controllers). Runtime PlayerGui at boot: HubHud, HubPanels, Moments, MatchHud, ItemShop, VoxelWarsHUD (runtime), Freecam (Studio). TextBoxes: none anywhere, so no player text channel. One static ViewportFrame (HubPanels.LockerPanel.Body.SeenByOthers, from an earlier round). Icon3D viewports are pooled at run time, none saved.
   IconKey attributes: 183 labels; of those, 158 resolve in IconRects or Assets.Models, 15 are empty placeholders for runtime-filled slots (hotbar, chips, templates), and Robux, VIP, Check resolve in Theme.Icons (glossy rows left alone on purpose). Slice-1 targets present: the six Upgrade_ keys and the two chest cards (Crate_Wood, Crate_Gem, which Theme.Voxel3D.ModelKeys maps to Chest_Wood/Chest_Gem; 14 ModelKeys entries, all resolve). Saved labels hold only the v3 atlas, no v4 id. IconRects has 154 rects, identical in position to art/icons/icons-v4.json (0 missing, 0 extra, 0 moved; v4 = 123 v3 cells unmoved + 31 new in the V4Only table).

Test 6. Tags/Config Wiring:    PASS
   Theme.Voxel3D (33 keys) and Theme.Cutscene (Enabled, StagePosition, Times, CamMoves, Effects) match contract section 6; every Voxel3D/Cutscene key is read somewhere outside Theme. Theme.Voxel3D.Enabled and Theme.Cutscene.Enabled are both IS_STUDIO (Theme lines 17-19, 637, 782). Theme.Reveal.Times.End = 4.3 = Theme.Cutscene.Times.End with the switch on, 2.3 with it off (End2D 2.3 is the fallback row). Meta.Audio has ChestDrop, ChestRattle, LockPop, LidBurst, ItemRise and the five Reveal rows. MetaConfig Frame rows: 4, each with a Color; Head rows 5 and Cape rows 7 all have their Head_/CapeMesh_ model. Unresolved Theme/Config/MetaConfig refs: 2, both type aliases (Config.ShopEntry, Config.LootEntry), not values.
   Assets: every rbxassetid in any script source (131 refs) is in content/assets.json; every non-mesh asset id on the new models and GUI is too. See issue #1 for mesh ids.
   Tags (the contract names none; counts equal architecture-hub): HubStation 15, ClassPedestal 8, LeaderboardBoard 3, LeaderboardStatueSlot 3, CrateDisplay 2, HubNpcSpot 3, TrainingDummy 4, HubWaypoint 12, CameraPoint 16. Five have a literal reader; four have none outside the harness (issue #6). Phantom tags (read but not applied) were not scanned.

Test 7. Performance/Content:   PASS
   Parts: Workspace 2011 (+ Terrain) at Edit, all Anchored; 2269 with the Vault staged; 2146 measured in the live hub at boot (with bots and the character), against 3255 planned and a 5000 hard limit. MeshParts in Workspace: 4 (ShopStall CounterGoods from the fidelity round); in ReplicatedStorage 97. Sounds in Workspace/Assets: 0. Emitters: 0 in Workspace; 20 in the Assets templates (14 in Assets.Fx, max Rate 18, all off; 6 Vault flames at Rate 26, issue #2). Bad asset ids (empty or rbxassetid://0) on MeshPart, Decal, Texture, Image, Sound, SurfaceAppearance, MaterialVariant, Sky, emitters: 0. GraphicsTexture on the server at boot 86.9 MB (earlier rounds measured against 160). Not run: PreloadAsync of the 99 new mesh ids (the meshes are not drawn at boot), so "loads on a client" is unproven here.

Test 8. Server Boots Clean:    PASS
   Start: Studio went to Play with Server and Client datamodels. Boot chunk (Server, after 5 s): 1 player; found 9 of 9 paths (ReplicatedStorage.Remotes with 27 remotes, Assets.Models with 99, Assets.Vault, Shared.Theme, Workspace.Map, the SpawnLocation, ServerStorage.Cosmetics, ItemModels, UIBackup_Pixel), 0 missing; Workspace gained only VoxelBots, HubActors and the player; no Vault or _VW_ in Workspace. Client chunk: 5 game ScreenGuis plus VoxelWarsHUD and Freecam in PlayerGui, 21 Controllers, Assets.Models 99 and Vault present. Both switches on (Studio): Theme.Voxel3D.Enabled and Theme.Cutscene.Enabled true.
   Console (polled three times over about 20 s of play): [BotHarness] ready (Studio only), [MetaHarness] ready (Studio only), [VoxelWars] Server ready with 6 modes. 0 errors, 0 warnings. A published server has no harness lines and both switches false: that path was not run here (the 57/0 session already covered a forced-off run).
   Stopped with start_stop_play false; get_studio_state shows Edit only; post-session Edit check: 84 scripts, Workspace Map/Terrain/Camera, RS Shared/Assets.
   Disclosure: before the play start the output log held old lines. Two came from my own read-only scan chunks: a require of every Shared module made Net wait for ReplicatedStorage.Remotes ("Infinite yield possible"; nothing was created, verified), and one bad table.insert of mine. The play start cleared the log, so none of that is boot output. I also printed one marker line to the log and built then discarded unparented cubes inside a chunk; no instance in the DataModel was created, changed or destroyed.

STATS:
- Parts: 2011 static (+ Terrain) / 3255 planned, 5000 hard limit; 2146 measured live in the hub
- Scripts: 84 (Script 1, LocalScript 2, ModuleScript 81)
- Remotes: 27 found (runtime) / 27 expected
- Zones: 17 found / 17 expected, plus Vault (1 Model, 258 parts)
- Tags: 9 applied, 4 orphan (no literal reader, all hub-round), phantom not scanned
- Sounds: 0   Emitters: 0 in Workspace, 20 in templates (Vault flames 6 x Rate 26 = 156 combined vs 80 / max 26 vs 20)   Bad asset ids: 0 (99 mesh ids not registered in assets.json, issue #1)
- Console at boot: 0 errors, 0 warnings
- Studio calls used: about 90 (over the 25-40 guideline: the per-item cross-checks asked for, 97 meshes, 154 icon rects, 84 hashes, 50 clips)

SAVED CONTENT SIZE (estimate; the saved file is not readable through the MCP: it is a cloud place with no local .rbxl, and AppData\Local\Roblox\server.rbxl is a 2.9 MB snapshot of another game from 2026-10-26):
- 7,843 instances: StarterGui 2,941, ServerStorage 2,174, Workspace 2,133, ReplicatedStorage 485, MaterialService 21, ServerScriptService 50, StarterPlayer 26.
- Script source is what grew: 1.48 MB in Studio (mirror 1,516,032 bytes), up from 0.90 MB (901,618 bytes, 77 files) at the end of the cartoon UI round, commit 9aa243d: +614 KB, +68%. AnimationData 29 KB to 371 KB (+342 KB, more than half of the growth; one ModuleScript of 14,881 lines), PropClipData +52 KB, ChestCutscene +51 KB, CutsceneProbe +31 KB, Icon3D +22 KB, MetaHarness +21 KB. The 3D content is about 400 more instances (99 models = 123, Vault 281), roughly 5% of the instance count.
- The 3D art itself is cheap in the file: meshes and images are stored as ids (MeshId, TextureID), not as geometry. Allow tens of KB of property data for the 99 models and the Vault, not MB.
- A joining client receives ReplicatedStorage (557 KB of source, of which AnimationData 371 KB), StarterPlayer (403 KB) and StarterGui; ServerStorage (146 KB of harness source and 2,174 instances) and ServerScriptService (376 KB) stay on the server.
- My guess for the stored place: low single-digit MB (script text compresses well). Treat it as a guess; the way to know is the byte size of the saved version in Version History or an rbxl export, which this role cannot do.

SHOULD ANYTHING BE REMOVED BEFORE SIGN-OFF
Nothing blocks the verdict. If the aim is a lean, test-free place, in this order:
1. Test scaffolding (issue #3): ServerStorage.VoxelTest (BotHarness 40 KB, MetaHarness 109 KB) and StarterPlayerScripts.Controllers.CutsceneProbe (31 KB, replicated to every client although only required under Config.IsStudio). Removing CutsceneProbe also means removing the guarded require block at MetaUI:1680-1694, or Studio's WaitForChild waits forever. The Studio-only hooks inside the services can stay (each asserts IsStudio).
2. Ready leftovers named by the contract or this round: Assets.Vault.RoomLight_1..4 (contract: remove at the next Vault build), Assets.Models.Cape_Voxel (contract: stays unused), the 6 saved Assets.Models.Cape_<Id> Models (ChestCutscene:413 only falls back to them after CapeMesh_; the rollback copies live in ServerStorage.Cosmetics.Cape, so confirm and drop).
3. Older debris, not from this round and not mine to decide: ReplicatedStorage.Assets.Character.Debug (Skin_Debug decal, replicated to clients, referenced only in a comment), Lighting.DepthOfField (Enabled false; the cutscene makes its own under the camera), ServerStorage.Archive_BedWarsV1 (77 instances, 4 RemoteEvents, nothing reads it), ServerStorage."Simulator Icon Pack" (378 instances; no script reads it; about 50 of its decal ids are not in assets.json; Aiden placed it there on purpose).
Keep: UIBackup_Pixel, ItemModels, Cosmetics (rollback, as instructed).

APPENDIX - mesh ids to register in content/assets.json (issue #1). Filed models, name=MeshId (97 parts, 96 distinct: Slot_Frame and Cos_Frame_Oak share 94621631535682):
CapeMesh_Autumn=98095621738263 CapeMesh_Emerald=80207790453163 CapeMesh_Knight=84739962142053 CapeMesh_Phoenix=85065076599759 CapeMesh_Red=136650221426175 CapeMesh_Starfall=134207053901074 CapeMesh_Starter=95155621385841 Cape_Voxel=93497320046873 Chest_Gem.Body=71835075862991 Chest_Gem.Lid=88462069477960 Chest_Gem.Lock=82113793452750 Chest_Wood.Body=82973901746249 Chest_Wood.Lid=94866216271485 Chest_Wood.Lock=137297568029481 Cos_Frame_Diamond=108370920733152 Cos_Frame_Ember=92407858545222 Cos_Frame_Iron=99465760477801 Cos_Frame_Oak=94621631535682 Cos_Kill_Bonk=108333717104324 Cos_Kill_Leaves=81243363667411 Cos_Kill_Pie=97859820894173 Cos_Kill_Thunder=101169560925241 Cos_Kill_Yeet=134284328810783 Cos_Name_Emerald=93364211610898 Cos_Name_Gold=119549062209442 Cos_Name_Leaf=102033525038262 Cos_Name_Ruby=127180630257581 Cos_Name_Sky=103955560358852 Cos_Title_BedBreaker=81745842237588 Cos_Title_Bridger=88023834929958 Cos_Title_Completionist=86173581630287 Cos_Title_Legend=117538968169285 Cos_Title_Mythic=87002372762376 Cos_Title_Rookie=112631751739662 Cos_Title_Starter=88548456382326 Cos_Title_Untouchable=112478191239824 Cos_Trail_Ember=73071265095667 Cos_Trail_Emerald=108846305406693 Cos_Trail_Leaves=129395433122403 Cos_Trail_Sparks=131541072864137 Cos_Trail_Void=70970359469771 Head_Beanie=74849063077932 Head_Crown=128209387481956 Head_FlameHalo=92694581393155 Head_KnightHelm=105640092460432 Head_PumpkinHat=83004925893726 Item_Boots=79611572868351 Item_ChainArmor=135797060009266 Item_Clay=114664984278166 Item_Cobble=89546743135042 Item_DiamondArmor=73161248980119 Item_DiamondPickaxe=80876035654050 Item_DiamondShovel=125470534561228 Item_DiamondSword=79753215512000 Item_EndStone=122964348131642 Item_Glass=137757364691691 Item_GoldenApple=89579720628938 Item_Gun=75112063944722 Item_IronArmor=71951442342360 Item_IronAxe=140419078995704 Item_IronPickaxe=94566159234479 Item_IronSword=93569075657569 Item_Knife=81485730735626 Item_Obsidian=124758337458535 Item_Shears=116413328206711 Item_Steak=79191722710889 Item_StoneSword=76725104012884 Item_Wood=136881906368739 Item_WoodPickaxe=91354368497110 Item_WoodSword=130508624444012 Item_Wool=89662139860563 Mode_BedWars=123866439182097 Mode_Duels=93732730378203 Mode_MurderMystery=119920929820516 Mode_SkyWars=112405969246187 Mode_Spleef=113262845338084 Mode_TNTRun=72813829375543 Prop_Coin=98002533373002 Prop_Hammer=107237526009473 Prop_Rag=99095017181141 Res_Diamond=114141263856506 Res_Emerald=139714431773789 Res_Gold=98153076880330 Res_Iron=136778572159164 Slot_Cape=122618557673317 Slot_DropTrail=76914227258361 Slot_Frame=94621631535682 Slot_Head=90875247828464 Slot_KillMessage=111375840916285 Slot_NameColor=127243133411178 Slot_Title=126301243073344 Upgrade_ApplePouch=106421133588650 Upgrade_GoldRush=119094462158710 Upgrade_SharpStart=131232702283230 Upgrade_StartBlocks=127988873485271 Upgrade_StartIron=139994579746468 Upgrade_ToughSkin=97321334361828
Earlier-round meshes also unregistered: 139993511341959 (Sword, ShopStall CounterGoods_1/6), 109081908320966 (Pickaxe, CounterGoods_5), 117787278783471 (Bow, CounterGoods_2). Earlier-round textures unregistered: 102833985191902 (Bow), 116067521185724 (Sword), 73840742108911 (Pickaxe).

ISSUES FOUND: 7

#1 [MEDIUM]: 99 mesh ids on models and props are not in content/assets.json (96 on the filed models, 3 from the earlier item meshes)
Location: ReplicatedStorage.Assets.Models (97 MeshParts, 96 distinct MeshIds); Workspace.Map.ShopStall.CounterGoods_1/2/5/6 and ServerStorage.ItemModels.{Sword,Pickaxe,Bow} (3 earlier-round meshes, 3 earlier-round textures)
Expected: "every asset id in the new scripts and on the models is in content/assets.json" (task). Actual: the palette texture 109967565793613 and atlas ids are listed, and every rbxassetid in script source is listed (131 of 131), but no MeshId is. C3 only reads script source, so the gate cannot see this. Nothing suggests they are unauthorized (Studio imports under Aiden's account); this role cannot read ownership.
Impact: no player impact today. A rollback or a rebuilt place cannot be diffed against the repo; if a mesh were moderated or lost, nothing in the repo says which model it was.
Fix: luau-scripter or the Game Master (docs/data only) - add the 99 ids from the APPENDIX to content/assets.json (or write a MeshIds block in art/uploaded-voxel.json and say in the assets.json note that meshes are tracked there), then run PreloadAsync on them once in Edit. Not a gate, no owner needed on Aiden's side.

#2 [MEDIUM]: Vault torch flames are over the default emitter caps and ignore the low-end share
Location: ReplicatedStorage.Assets.Vault.Torch_1..Torch_6.Flame (ParticleEmitter)
Expected: per-emitter Rate <= 20 and combined <= 80 (defaults, the contract sets none); contract section 3: on low-end, half the particles. Actual: Rate 26 on all six = 156 combined while lit; ChestCutscene:525 scales only the rarity staging particles by FX.LowEndParticleShare, not the torches (lightTorch just sets Enabled).
Impact: for about 4 seconds of the cutscene, 156 particles per second from fixed torches, also on a phone. Not a Workspace emitter, and short-lived, so MEDIUM.
Fix: world-builder - set the six Flame Rates to 13 (6 x 13 = 78), or luau-scripter - multiply Rate by the low-end share when a torch is lit.

#3 [MEDIUM]: Test scaffolding is saved in the place that is about to be signed off
Location: ServerStorage.VoxelTest.BotHarness (40 KB) and MetaHarness (109 KB); StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (31 KB)
Expected: contract sign-off criterion "no stray test instances in the place". Actual: deliberate, documented and Studio-gated (Main:151 requires them only under Config.IsStudio; each asserts IsStudio; MetaUI:1680 requires CutsceneProbe only under IsStudio and both switches), so inert on a live server. But the harnesses are saved with the place and CutsceneProbe is replicated to every client.
Impact: none at run time on a live server; 180 KB of source (12% of the script bytes) that exists only for tests; a future edit that drops the IsStudio guard would expose test hooks.
Fix: luau-scripter - keep for the final regression, then remove the three modules and the guarded blocks (Main:151-172, MetaUI:1680-1694) in one reviewed change, or leave and record the decision. The Game Master decides.

#4 [LOW]: Unused instances the contract already marks for removal
Location: ReplicatedStorage.Assets.Vault.RoomLight_1..RoomLight_4 (PointLight Light, off); ReplicatedStorage.Assets.Models.Cape_Voxel; ReplicatedStorage.Assets.Models.Cape_Autumn/Emerald/Knight/Phoenix/Red/Starfall (6 Models)
Expected: RoomLight_ removed "when the Vault is next built"; Cape_Voxel "stays unused"; the saved Cape_ Models "stay until CapeMesh_ are filed". Actual: all still present; CapeMesh_ x7 are filed, so the Cape_ Models are now only a fallback in ChestCutscene:413.
Impact: none; a few dozen instances and 1 mesh.
Fix: world-builder - delete RoomLight_1..4 with the next Vault touch; luau-scripter - confirm nothing else reads Assets.Models.Cape_<Id>, then delete them and Cape_Voxel.

#5 [LOW]: Contract text names the chest card keys Chest_Wood/Chest_Gem; the saved cards carry Crate_Wood/Crate_Gem
Location: StarterGui.HubPanels (Chests cards) IconKey attributes; ui/CONTRACT-voxel3d.md section 7
Expected: keys Chest_Wood, Chest_Gem (contract). Actual: Crate_Wood, Crate_Gem, mapped to the models by Theme.Voxel3D.ModelKeys (Crate_Gem=Chest_Gem, Crate_Wood=Chest_Wood), which matches icons-v3 spelling and works.
Impact: none; a stale contract line.
Fix: architect - correct the contract line (or leave as is).

#6 [LOW]: Four hub tags have no reader (hub round, outside this contract)
Location: ClassPedestal (8 Parts), LeaderboardBoard (3 Models), CrateDisplay (2 Models), CameraPoint (16 Parts)
Expected: architecture-hub lists them for "mannequin placement", "binding", "client bob, reveal". Actual: no non-test script holds the tag name (only the harness counts them); counts do equal the architecture.
Impact: none visible; CameraPoint is a world-builder marker by convention, the others look like markers kept from before the Locker and chest cards moved to Icon3D.
Fix: architect - say whether the three non-camera tags are still wanted; world-builder - remove if not.

#7 [LOW]: Older clutter in the place, listed so nobody is surprised
Location: ReplicatedStorage.Assets.Character.Debug.Skin_Debug (Decal); Lighting.DepthOfField (Enabled false); ServerStorage.Archive_BedWarsV1 (77 instances incl. 4 RemoteEvents); ServerStorage."Simulator Icon Pack" (378 instances, 52 Parts named "Part")
Expected: nothing the build does not use. Actual: none is read by any script (Skin_Debug only in a comment); none from this round.
Impact: none at run time; Skin_Debug replicates to clients; the pack's unlisted decal ids are an asset-registry gap if it is ever read.
Fix: luau-scripter or world-builder for Skin_Debug and Lighting.DepthOfField; the archive and the icon pack are Aiden's call, no gate.

WAITING ON AIDEN:
- None

VERDICT: PASS
