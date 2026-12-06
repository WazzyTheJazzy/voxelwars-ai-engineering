=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, Slices 6-7, proof on the real art (luau-scripter, Mode C verification)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). Re-listed first: the id is unchanged. All 9 fix-round Sources matched their reported bytes and djb2 before I started; 126 scripts.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s67-real-checks.md
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md and architecture-gear.md (REVISION 2 read first); .claude/agents/luau-notes.md, luau-scripter-arenas.md, luau-scripter-gear.md, luau-scripter-s67-fixes.md and world-builder-arenas-r2.md read first
Mode: C complex feature (verification only; test code changed, no game code changed)
Task: C124 on the real block-isle sets, C125 on the real gear meshes, C126 (the Murder Mystery killer reveal) in play, the named regression, and measurements on the real art.

READ THIS FIRST
- C124 passes on the real block-isle sets: ArenaMarks 9 of 9, and `check C124` passes. Every control failed first.
- C125 passes on the real gear meshes with `t125Begin { final = true }`: GearMarks 9 of 9, and `check C125` passes. FirstPerson ran with Studio drawing. All 23 card gear parts are real MeshParts on the two gear sheets, and the low-end portraits use atlas v5.
- C126 passes in play after one fix to its own test code. The Bed Wars control first failed because the harness hit the bot in its first frames, and a Humanoid hit to 0 health that early never dies (ISSUES #3). With a 1 s settle, the control shows the kill, and Murder Mystery shows nothing at the kill and lands the held Kill at End.
- Regression: every named check passes except C53, whose shop half could not run because the ShopPrompt never showed while Studio was behind a game (ISSUES #4). C53's panels and hotbar halves were read and are clean.
- Game-code finding #1 (MEDIUM): REVISION 2's ValidateSet item 7 and the `Meta.ArenaDecor.BlockIsle` row are still not in Studio, so controls (f) and (g) cannot run. I wrote the replacement code and proved it on clones in Edit. It gives 0 issues on all 7 real sets, and exactly 1 issue for (f), (g) and four more faults. The patch is T-Interactive/games/voxelwars/reports/v1/luau-scripter-s67-item7.patch.
- A game was in front for both play sessions: Team Fortress 2 from 19:13 and Deadlock from 19:58. I waited the full 20 minutes each time, re-checking every minute. I then played only because the wait was over. Studio drew throughout (RenderStepped 10-15 a second) and never stopped responding.
- End state: Studio is in Edit. No DevPlayLock, no VoxelTest attribute (WorldBaseline and C114Edit cleared), and no probe, scratch or _ScripterVerify left. Game code is byte-identical to the fix round. Nothing was saved, published or committed.

CHECKS
| Check | Result | Evidence |
|---|---|---|
| C124 Sets | PROVEN | All 7 sets ok with 0 issues, and 0 stand-ins. Parts and tris: BW 156 / 24,056, SW 116 / 17,728, Duels 70 / 14,634, TNT 94 / 6,400, Spleef 86 / 10,456, MM 90 / 22,862, Training 59 / 7,332. Isles (ISLES_EXPECTED): BW 8/36, SW 16/68, Duels 7/28, TNT 14/54, Spleef 14/54, MM 0/0, Training 7/28. Every isle is Backdrop (the Duels Slab Underside), has an IsleId, and no part carries Block or Key. Reach, the tightest per mode: BW Team1.Home gap 30.0 of 27.0; SW Pillars@0 29.7 of 26.6; Training Yard 24.0 of 23.0; TNT Quarry@0 34.2 of 17.2; Spleef Peak@180 30.0 of 15.7. These are the architecture's table to the decimal. Controls, each exactly 1 issue: (a) CanQuery; (b) a Pillar_Stone 40 into the keep-out; (c) PointLight; (d) Skin_Table_2x1 outside its BlockSkin zones; (e) drip half-width 2.00; (h) a Diag isle removed ("isles 7 / 33 parts"); (i) the Quarry moved inside Reach ("gap 9.4 is inside Reach 17.2"); (j) an isle part given Block. Controls (f) and (g) are NOT RUN in the harness, because they need ValidateSet item 7 (ISSUES #1). Both were proven on the probe |
| C124 Dressed | PROVEN | 16 starts, none failing. The 10 required starts are all Full (Admit Full): BW 1/2/3/4 teams at live 3143/3531/3919/4307, SW 2959, Duels 3152, TNT 4469, Spleef 3204, MM 3853, Training 2546. Every Decor sampled at least one isle pivot. Nothing sits under Blocks or Props. Control: the ceiling-0 start left no Decor ("budget") |
| C124 Clear | PROVEN | Clear ok on every real map. Duels' Slab top is 0.000 off the bottom of the map's lowest blocks, on all 3 Duels starts. Controls: the MM floor probe and the BW Backdrop probe both failed Clear, and the Slab lowered 1 stud failed too. Bed Wars Undersides inside the build volume: 24/16/12/20 by team count, max half 1.39 |
| C124 Inert | PROVEN | BW (2 teams): 12 rays and boxes, including a Home top box and a Diag box, with 0 decor hits. Wool on Flowers_Asters' cell (4,-27) was placed through VoxelService.Request; its box contains the flower; it broke through Request; the flower is unchanged. MM: 12 rays and boxes, 0 hits. Control: a queryable part was found by the ray |
| C124 PathSame | PROVEN | A (dressed MM) and B (bare MM) both Success with 33 waypoints, worst difference 0.000. Control: C124_Door gave 34, different from B |
| C124 BedOut (real banners) | PROVEN | Reacting parts are the real MeshParts: 2 Banner_<Team>_Cloth and 1 Lantern_Post_A_Pane per team. Control (react off): Red's bed broke and nothing changed. The bot broke Blue's bed: at the event, cloths 2/2 at Transparency 1, pane 1/1 SmoothPlastic #3A3A44, BedOut_Blue true, Red unchanged |
| C124 Budget | PROVEN | Pure cases 5/5 (4000 Full; 4803 Core; 4842 Core; 4803 with no fallback none; 4820 with reclaim 40 Full, need 18). Control 4843 gave none. Real starts: ceiling 0 gave none:budget, max 0 gave none:count, and once restored, Full = Admit. Training at max 0 gave none:count |
| C124 Shed | PROVEN | Control (shed off): 0 shed. At ceiling 3632: shed [AlwaysExtra], Core 0, live 3629. At 0: 6 of 6 groups shed, 0 parts left, live 3537 = fresh 3537 |
| C124 Close | PROVEN | 0 Decor left, 0 dressed, live 1970 = fresh 1970, every set's parts and hash as at t124Begin. Control: a stray Decor failed as it must |
| C124 (whole) | PROVEN | ArenaMarks 9; `check C124` pass; t124End left no C124Scratch |
| C125 Rows | PROVEN | final=true: "pieces=23 standIns=0 final=true copied=23 indexAll=44 control=[no template Gear_Knight_Shield] failed=[]". Assets.Gear holds 23 MeshParts |
| C125 Mannequins | PROVEN | "mannequins=8 pieces=23 controlFailed=true failed=[]" |
| C125 Hub | PROVEN | "hubSpawns=2 equip=true returned=true outside=0 controlFailed=true". Training was entered by a real E at the gate and left by a real L |
| C125 Cards | PROVEN | "cards=8 worstMs=0.557 controlFailed=true locker=0 closedRigs=0". Each card wears its exact set (Knight 2, the others 3). GearMs 0.19-0.56 ms against a budget of 1. With the panel open, all 23 card gear parts are MeshParts with a MeshId and a TextureID on GearAtlas1/2 (84294943038494 / 123761534607124), and none is a stand-in. Low-end path: no viewports, every portrait on rbxassetid://131432723560294 (IconRects.Atlas = AtlasV5 under Polish) at its Class_ cell. A still of the Classes panel was taken: the cards render, and the gear is visible at portrait size |
| C125 Trial | PROVEN | "lives=8 hat=true controlFailed=true back=Builder" |
| C125 Hat | PROVEN | Beanie "pivot off 0.0000 gear 0"; t125Hats "combos=40 controlFailed=true"; hat off in Training "Builder head=Gear_Builder_Cap diff=[]" |
| C125 FirstPerson | PROVEN | As the Knight in Training, rendering at 15 fps: first person LTM min 1 on both pieces (Pauldron, Shield), view-model gear 0, third person LTM max 0. "class=Knight pieces=2 firstMin=1 thirdMax=0 viewModel=0 controlFailed=true" |
| C125 Redress | PROVEN | "live=0 mannequin=0 controlFailed=true/true" |
| C125 Match | PROVEN | "class=Builder bots=1 respawned=true duelsGear=0 workspaceParts=3639 gearParts=26 classPlayers=1 transport=harness Bed Wars controlFailed=true" |
| C125 (whole) | PROVEN | GearMarks 9; `check C125` pass. Not covered: R2's Cards BaseClip reading (Class_Knight_Card), because AnimationDataCard and CardClips are not in Studio (ISSUES #2) |
| C126 (MM killer reveal) | PROVEN after a test fix | Session 1 FAILED on the control only: the Bed Wars bot never died (died=false), while MM worked. Cause: a Humanoid hit to 0 at once after its start never fires Died (reproduced 3 times; ISSUES #3). With T126_SPAWN_SETTLE 1 s (session 2): control "Kills 1->2->2 named=1 flex=true"; secret "Kills 2->2->3 changed=[] named=0 notices=0 flex=false"; failed=[] |
| C08 | PROVEN | "bed breaks rejected los=1 bedAlive=true" (decor present) |
| C09 | PROVEN | "wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1" |
| C10 (bridging) | PROVEN | "wool buys=3 places=34 bedsDestroyed=1" at 50 s of 240 |
| C12 | PROVEN | "snow breaks=3 player void deaths=1 winners=1" |
| C13 | PROVEN | "@3 gold pickups=1" |
| C14 | PROVEN | "@2 ok shots=1 @1 killed by @2=1 headline=The murderer has been stopped! winCounted[player]=false", first try |
| C15 | PROVEN | "player killed by @1=1 @2 killed by @1=1 winners=1 headline=The murderer killed everyone!" |
| C19 | PROVEN | "activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0" |
| C21 | PROVEN | "migrate cases failed=[] of 5" |
| C34 | PROVEN | "map parts=1836 spawn dot=1.00 town failed=[]" |
| C40 (Index 44) | PROVEN | "schema=3 hatHeight=0.95 indexAll=44 failed=[]" |
| C52 | PROVEN | "keys=131 mesh=80 cube=16 head=20 rig=8 atlas=7 v3Live=0 v4Only=31 onAtlas=31 noCell=[] missing=[]", on atlas 131432723560294 |
| C53 | NOT RUN (shop half) | The panels half is clean: ClassesPanel peakLive 8, peakAnimating 6 (the limit), rigsOpen 8, rigsAfter 0; no panel left icons. The hotbar half is clean: filled 2, changed true. C53Shop needs the Bed Wars ShopPrompt, which never showed: PromptShown did not fire, and InputHold and a real E did nothing while Studio was behind Deadlock/TF2 (ISSUES #4). `check C53` was not called |
| C59 | PROVEN | "overhang=-0.09 heldDrop=0.00 guardFrames=15 jump=4.38 slide=2.53 back=2.88 knock=1.01/1.01 pushed=3.00 control=3.00 class=16.0 failed=[]" |
| C62 | PROVEN | "parts=2 item=IronSword followed=GoldenApple bodyHidden=50/50 shownBody=[] ms=0.072 failed=[]", with C62Cutscene and C62Death |
| C66 | PROVEN | "applied=8 saved=Builder unowned=Forager refused=true failed=[]": tRun class in Training, then t66Outside in the hub around a real Class_Equip("Forager") |
| C70 | PROVEN | "items=37 classes=8 clips=76/76 sounds=98/98 unloaded=1 hud="Training" failed=[]" |
| C115 | PROVEN | "157 saved items, 157 live; 16 of 16 listed zones dressed; undressed as saved: HubWaypoints; the Hides hid 14 parts", controls clean. The baseline comes from tools/checks/edit-baseline.luau in Edit (43,602 characters, hidden 14, checkLayout ok) |
| C117 | PROVEN | Sources {Fire 5, Fog 0, Flies 0, Banners 20, Point 16}: 0 fails, 5 tagged, 5 AmbFire. FogPick: the town's day picks no fog from 6 points. At the Forge door: hub 10 emitters (130.1), lowEnd 10 (65.05), off 0, back 10; leaves 2; wobble 1.33 peaks a second, 7.5%. In the forge: fire loops 1. Vault: hub 16 of 16 (138.8), lowEnd 0, off 0, back 16 |
| C118 | PROVEN | Server: 1836 parts, aim 3500. Client in the Vault with both real chests Idle: Heartbeat 0.83 / 0.63 paused / 0.76 ms; HubShowpieces 0.0955 ms on and 0 paused; HubWorldFx 0.059 / 0; HubLighting 0.044 / 0. Frames 67 ms (Studio behind a game) |
| C123 | PROVEN | VaultMarks 7 of 7: Hidden 14 of 14, Placed clean, and the client marks Idle, Near, Answer, Rest and FX all clean. Near: shown 0.29 s, policy off 0.55 s, policy on 0.29 s. Answer: a real E twice, Wood peak 14.92° at 0.149 s, Gem 14.96° at 0.215 s, delay 0.080 s, 22 puffs, the sound once. CratesPanel closed with a real click (the second click; the first did not register) |
| Console | PROVEN (with notes) | 0 "[ArenaDecor]", "[ClassGear]", "[HubDress]" or "[HubShowpieces]" lines in either session; 0 server errors. Session 1 had 4 engine "Asset content representation is being generated" warnings, for 89382427372974 (WorldAtlas5), 84294943038494 and 123761534607124 (the gear sheets) and 77463790663787 (VaultShaft) (ISSUES #5). Two client errors and one warning were caused by my own chunks (ISSUES #6). Session 2: 0 warnings, 0 errors. Edit get_console_output: the three ready lines only |
| Step 0 (Edit) | READ | StreamingEnabled true, StreamingTargetRadius 1024, StreamingMinRadius 64, StreamOutBehavior Opportunistic, Gravity 196.20 |
| C114 Polish-off boot | NOT RUN | It needs the Theme flip, which is Aiden's call (carried) |

MEASURED (not asserted)
- Parts in Workspace with the hub and the largest arena dressed: 4,518, read 3 s after a 4-team Bed Wars start with 6 bots, 156 decor parts. Live at dress was 4,307, base0 1,970, and 9.17 parts per character. The Sky Wars + Duels pair held 4,236.
- Dress cost: max 9.22 ms (the 4-team Bed Wars).
- Client GraphicsTexture: 92.5 MB in Bed Wars; 115.4 MB in the hub with the Classes panel open on the 8 real-gear cards. Both are under 160.
- FrameTime: 66 ms in matches and 100 ms with the panel open. Studio was behind a game at 10-15 fps, so this is not a frame-rate reading.
- SceneTriangleCount: 1,706 in Bed Wars (it looks stale; treat it as unreadable), and 118,098 in the hub with the panel open.
- Per-frame cost on the cards: ClassGear has no per-frame code (welded parts); its only cost is Dress, 0.19-0.56 ms once per card. HubShowpieces costs 0.0955 ms a frame on, 0 paused (C118).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.ArenaHarness (ModuleScript, 1953 -> 2252 lines; 60943 -> 72188 bytes; djb2 3997046738 -> 847810367): test code only, the REVISION 2 Script Modifications row that does not depend on game code. [surgical, 26 hunks in one multi_edit, StyLua output]
  - Control (b) moves a Pillar_Stone, not the first Backdrop: on the real art that is a block isle.
  - ISLES_EXPECTED and an isle line per set in Sets.
  - isleFaults: each isle's id, class, no Block or Key attribute, and Reach from Config.Stance.MaxSpeed, Config.Character.JumpHeight and workspace.Gravity.
  - Three harness controls (h, i, j); runSetControls now takes the list and the reader.
  - Dressed samples at least one isle pivot; Bed Wars Inert samples a Home top box and a Diag box.
  - Clear holds Duels' Slab to the map's bottom, with a Slab control; t124Report prints it.
  - Header doc.
- ServerStorage.VoxelTest.BotHarness (ModuleScript, 1604 -> 1608 lines; 47511 -> 47787 bytes; djb2 123661500 -> 3825552491): test code only. t126Kill waits T126_SPAWN_SETTLE (1 s) after the victim's character appears and before the lethal hit (ISSUES #3). [surgical, 2 hunks]
- Both: each edit was made on the fix round's formatted copy (whose bytes and djb2 equal Studio's). StyLua 2.5.2 with the game's stylua.toml changed nothing; Selene (selene.toml, std roblox) gave 0 errors, 0 warnings and 0 parse errors. Each multi_edit was simulated to give the copy byte for byte, then read back: bytes and djb2 equal, `--!strict` first, `return <Module>` last. A compile probe passed and its control failed. Both ran in play (Studio hashes read in the game VM).

REMOTES:
- None. No remote added, changed or handled. Transports used and named: Training_SetClass("Knight") and Class_Equip("Forager") fired from the client as their panels do; harness starts (t124Start, start, t125Match); the Training gate by a real E; leaving by a real L.

INTERFACE CONTRACT:
- Test only: ArenaMarks, GearMarks and VaultMarks on ServerStorage.VoxelTest, all during play. No game attribute or Config key was added or changed.

INSTANCES CREATED:
- None persist. Temporary ones, all removed and proven gone in the final Edit read:
  - Edit: ServerStorage._ScripterVerify (the item-7 probe holder and the Edit-baseline holder, each destroyed in its own chunk); VoxelTest attributes WorldBaseline and C114Edit, cleared; ServerStorage DevPlayLock "luau-scripter-s67-real <time>", cleared.
  - Play only: C124Scratch, C124_Probe, C124_Door and the harness arenas.
- Final read: no lock on Workspace, ServerStorage or ReplicatedStorage; VoxelTest attributes []; no strays; Workspace attributes []; 126 scripts.

ASSETS USED:
- None new. Read in play: 84294943038494, 123761534607124 (gear sheets), 131432723560294 (atlas v5) and 89382427372974 (world sheet 5). All are already in content/assets.json verified.

SCHEMA MODULE: N/A (no saved-profile change. C126 added 2 lifetime Kills, and C125 the Beanie it re-grants, to the Studio test profile; t125End put the Head slot back)

FIXES APPLIED:
- N/A (verification run). Test fixes are under SCRIPTS MODIFIED.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Only ArenaHarness and BotHarness were written. The 7 other fix-round Sources and Theme are unchanged in the final read: ArenaDecor 34047/1260397123, MatchService 28698/3291099356, MetaConfig 95317/995531769, ClassGear 13101/3136562508, IconRects 6463/3377838662, GearHarness 46499/1267445300, CutsceneProbe 64899/3208034364, Theme 42331/4249479984.
- [x] Remote cross-reference: no remote touched (R1 N/A)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched)
- [x] Every handler: no handler touched (E5, R3 N/A)
- [x] DataStore writes: none touched (E4); SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside Balance: the new test tunables are named constants (ISLES_EXPECTED, REACH_*, SLAB_*, T126_SPAWN_SETTLE), and Reach reads Config; no loadstring (E3); no permission flag (E2)
- [x] Instances proved: the final Edit read is listed under INSTANCES CREATED
- [x] get_console_output clean in Edit (ready lines only); play logs as in CHECKS "Console"
- [ ] The Game Master's mirror and mirror-gate on the changed tree
  Not mine. Both changed files are StyLua-clean and Selene-clean on their exact bytes.

ISSUES:
#1 [MEDIUM]: REVISION 2's block-isle look rule (ValidateSet item 7) and its Config row are not in Studio
Location: ServerScriptService.Server.Services.ArenaDecor (inspectModels, inspectSet, Report); ReplicatedStorage.Shared.MetaConfig (Meta.ArenaDecor)
Expected: architecture-arenas.md section 3a: item 7 on every KitArt "BlockIsle" model, `Report().sets[mode].isles`, and the `BlockIsle` row after `Footprints`.   Actual: none present ("isleIssue" and "BlockIsle" not found in either Source). The world-builder's lib used built-in defaults.
Impact: an isle that drifts off the grid, loses its TopFace or its MaterialVariant, or gets an even extent passes boot validation and is dressed into matches. The Gate M art is correct today: the probe below finds 0 issues. Players are not at risk, since isles stay non-solid and non-queryable (C124 Inert).
Fix: luau-scripter, as written and proven here. The patch is T-Interactive/games/voxelwars/reports/v1/luau-scripter-s67-item7.patch.
- It is against Studio's current Sources (ArenaDecor 34047/1260397123, MetaConfig 95317/995531769), which the GM's next mirror will hold.
- `git apply --check` also accepts it on today's older repo mirror (with offsets).
- Results: ArenaDecor 41053 bytes / djb2 2662655393 / 1302 lines; MetaConfig 96165 / 1573855051 / 2799. Both StyLua-clean and Selene 0/0.
- How it was proven, in Edit, on clones held in ServerStorage._ScripterVerify (Config, MetaConfig with the row, Theme, Blocks, Grid and the patched ArenaDecor, whose Sources had exactly those hashes), destroyed afterwards:
  - All 7 real sets: ok, 0 issues.
  - Each fault gave exactly 1 issue:
    - (f) a Diag S1 box moved 1 in x: "corner 170.500, -21.000, 169.500 is off the cell lines";
    - (g) a Home TopFace destroyed: "0 faces, wants one Texture named TopFace";
    - (b) a Pillar_Stone into the keep-out: one issue only, so control b stays clean under item 7;
    - a cleared MaterialVariant: "material Ground/";
    - an even extent: "size 36.000, 3.000, 21.000 is not odd whole cells";
    - a PointLight under an isle part: one "refused class Light", so the light is not double-counted.
- With it, add controls (f) and (g) to ArenaHarness (test code; not added now, because without item 7 they fail the Sets mark). After ISLE_CONTROLS:
```lua
-- REVISION 2 controls (f) and (g): ValidateSet item 7 must find each exactly once.
local ITEM7_CONTROLS: { { name: string, mode: string, plant: (Instance) -> string? } } = {
	{
		name = "f a Diag isle's S1 box 1 stud in x",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "^Diag")
			for _, part in if isle then isle:GetChildren() else {} do
				if part:IsA("BasePart") and part:GetAttribute(ISLE_ROLE_ATTRIBUTE) == ISLE_TOP_ROLE then
					part.CFrame += Vector3.new(1, 0, 0)
					return nil
				end
			end
			return "no Diag S1 box"
		end,
	},
	{
		name = "g a Home top box's TopFace destroyed",
		mode = "BedWars",
		plant = function(copy: Instance): string?
			local isle = isleBy(copy, "%.Home$")
			for _, part in if isle then isle:GetChildren() else {} do
				local face = part:FindFirstChild("TopFace")
				if face then
					face:Destroy()
					return nil
				end
			end
			return "no Home TopFace"
		end,
	},
}
```
  and in setsMark run `runSetControls(source, ITEM7_CONTROLS, validateIssues)`, adding its count to `good` and `#ITEM7_CONTROLS` to the wanted total.
The patch in full (this is the exact replacement code):
```diff
diff --git a/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau b/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau
--- a/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau
+++ b/T-Interactive/games/voxelwars/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau
@@ -2580,6 +2580,33 @@ if Theme.Polish.Enabled then
 			WallSkin = { LowDepth = 0.25, HighDepth = 1.6, HighFrom = 6.2 },
 			UndersideHang = { MaxHalf = 1.4, CellInset = 0.1, TopSlack = 0.1 },
 			Footprints = { Shrine_Ring = { Kind = "Octagon", Half = 2.1, Chamfer = 1.25 } },
+			-- REVISION 2: block isles (architecture-arenas.md sections 1a and 3a). Readers: Services.ArenaDecor
+			-- (ValidateSet item 7), VoxelTest.ArenaHarness. Isles are built in Edit by world/90_arena_art_lib.luau;
+			-- nothing reads these at match time.
+			BlockIsle = {
+				KitArt = "BlockIsle",
+				Look = "Variant",
+				TileParity = "odd",
+				GridSlack = 0.001,
+				ColorSlack = 1 / 255,
+				Blocks = {
+					Grass = true,
+					Dirt = true,
+					Stone = true,
+					Snow = true,
+					Sand = true,
+					Gravel = true,
+				},
+				Roles = { top = true, under = true, core = true },
+				TopRole = "top",
+				PartPrefix = "Isle_",
+				BlockAttribute = "IsleBlock",
+				RoleAttribute = "IsleRole",
+				IdAttribute = "IsleId",
+				ShapeAttribute = "IsleShape",
+				ThemeAttribute = "IsleTheme",
+				Classes = { Backdrop = true, Underside = true },
+			},
 			Classes = { "Backdrop", "Underside", "Inlay", "CellSkin", "WallSkin", "BlockSkin" },
 			ClassAttribute = "DecorClass",
 			KitAttribute = "KitArt",
diff --git a/T-Interactive/games/voxelwars/src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau b/T-Interactive/games/voxelwars/src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau
--- a/T-Interactive/games/voxelwars/src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau
+++ b/T-Interactive/games/voxelwars/src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau
@@ -12,7 +12,8 @@
 	  Dress(match)              "Full", "Core" or "none:<mode|set|state|bounds|count|budget>"; never yields
 	  Admit(...)                the pure admission rule: Full, Full with reclaim, Core, Core with reclaim, none
 	  Frame(match)              the set's frame in the world
-	  ValidateSet(set, modeId)  (ok, issues): the static class rules, part flags, refused classes, tags and caps
+	  ValidateSet(set, modeId)  (ok, issues): the static class rules, part flags, refused classes, tags and caps,
+	                            and item 7 on each block isle: attributes, parts, grid, look, faces, overlap
 	  Report()                  sets, dressed arenas, skips, sheds, the counter, overrides and costs
 	The live shed: once the counter passes PartCeiling, one deferred step removes decor groups (Training first, then
 	the newest arena; Extra groups in row order, then Core groups in reverse) until the excess is gone or no decor
@@ -28,6 +29,7 @@ local ServerStorage = game:GetService("ServerStorage")
 local Shared = ReplicatedStorage:WaitForChild("Shared")
 local Config = require(Shared:WaitForChild("Config"))
 local Grid = require(Shared:WaitForChild("Grid"))
+local Blocks = require(Shared:WaitForChild("Blocks"))
 local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
 
 export type Box = { Min: Vector3, Max: Vector3 }
@@ -43,6 +45,7 @@ type SetEntry = {
 	StandIns: number,
 	BoxStandIns: number,
 	UndersideInBuild: { count: number, maxHalf: number },
+	Isles: { count: number, parts: number },
 }
 type Dressed = {
 	Decor: Model,
@@ -79,6 +82,11 @@ local MS = 1000 -- Report().costs is in milliseconds
 local PIVOT_SLACK = 1e-3 -- studs: a set's WorldPivot counts as the identity
 local AXIS_DOT = 0.9999 -- a pivot whose up axis is this close to +Y turns about Y only
 local YAW_SLACK = 0.5 -- degrees off a multiple of CellSkin.YawStep
+local ISLE: any = assert(ROWS.BlockIsle, "ArenaDecor needs Meta.ArenaDecor.BlockIsle (REVISION 2)")
+local TEXTURES: any = (Config.Meta :: any).Textures
+local WHITE = Color3.new(1, 1, 1)
+local ISLE_AXIS_DOT = 0.9999 -- an isle part's RightVector.X and UpVector.Y: axis-aligned in the set frame
+local FACE_CLASSES = { "Texture", "Decal" }
 
 local ArenaDecor = {}
 
@@ -416,6 +424,182 @@ local function partIssue(part: BasePart, class: string): string?
 	return if #bad > 0 then table.concat(bad, ", ") else nil
 end
 
+-- Item 7 helpers: a Size axis is a whole (odd under TileParity "odd") number of cells, and a corner coordinate
+-- (already offset onto the cell lines) is a whole number of cells, each within GridSlack.
+local function cellsOk(studs: number): boolean
+	local n = math.round(studs / B)
+	return n >= 1
+		and math.abs(studs - n * B) <= ISLE.GridSlack
+		and (ISLE.TileParity ~= "odd" or n % 2 == 1)
+end
+
+local function onLine(cells: number): boolean
+	return math.abs(cells - math.round(cells)) <= ISLE.GridSlack
+end
+
+local function colourNear(a: Color3, b: Color3): boolean
+	local s: number = ISLE.ColorSlack
+	return math.abs(a.R - b.R) <= s and math.abs(a.G - b.G) <= s and math.abs(a.B - b.B) <= s
+end
+
+local function faces(part: BasePart): { Instance }
+	local out: { Instance } = {}
+	for _, child in part:GetChildren() do
+		for _, class in FACE_CLASSES do
+			if child:IsA(class) then
+				table.insert(out, child)
+				break
+			end
+		end
+	end
+	return out
+end
+
+-- c: on the grid, axis-aligned in the set frame.
+local function gridIssue(part: BasePart): string?
+	local cf, size = part.CFrame, part.Size
+	if cf.RightVector.X < ISLE_AXIS_DOT or cf.UpVector.Y < ISLE_AXIS_DOT then
+		return "not axis-aligned"
+	end
+	if not (cellsOk(size.X) and cellsOk(size.Y) and cellsOk(size.Z)) then
+		return string.format(
+			"size %.3f, %.3f, %.3f is not %s whole cells",
+			size.X,
+			size.Y,
+			size.Z,
+			ISLE.TileParity
+		)
+	end
+	local min = cf.Position - size / 2
+	if not (onLine((min.X + HALF) / B) and onLine(min.Y / B) and onLine((min.Z + HALF) / B)) then
+		return string.format("corner %.3f, %.3f, %.3f is off the cell lines", min.X, min.Y, min.Z)
+	end
+	return nil
+end
+
+-- d: drawn as VoxelService.SetBlock draws the block (or the Textured fallback), and no map-block attribute.
+local function lookIssue(part: BasePart, def: any): string?
+	if part:GetAttribute("Block") ~= nil or part:GetAttribute("Key") ~= nil then
+		return "carries Block or Key"
+	end
+	local variant = ISLE.Look == "Variant" and def.Variant ~= nil
+	local material = if ISLE.Look == "Variant" then def.Material else Enum.Material.SmoothPlastic
+	local look = if variant then def.Variant else ""
+	local colour: Color3 = if variant then def.Tint or WHITE else def.Color
+	if part.Material ~= material or part.MaterialVariant ~= look then
+		return "material " .. part.Material.Name .. "/" .. part.MaterialVariant
+	end
+	if not colourNear(part.Color, colour) then
+		return "colour " .. part.Color:ToHex()
+	end
+	if math.abs(part.Transparency - (def.Transparency or 0)) > ISLE.ColorSlack then
+		return "transparency " .. part.Transparency
+	end
+	return nil
+end
+
+-- e: the top face where SetBlock puts one, and no other face (the Textured look: six Face<NormalId>).
+local function faceIssue(part: BasePart, def: any, role: string): string?
+	local found = faces(part)
+	local tile: number = TEXTURES.StudsPerTile
+	if ISLE.Look ~= "Variant" then
+		local seen: { [string]: boolean } = {}
+		local distinct = 0
+		for _, face in found do
+			local tex = face :: Texture
+			if
+				not face:IsA("Texture")
+				or face.Name ~= "Face" .. tex.Face.Name
+				or tex.StudsPerTileU ~= tile
+				or tex.StudsPerTileV ~= tile
+			then
+				return face.Name .. " is not a Face<NormalId> Texture at StudsPerTile " .. tile
+			end
+			if not seen[tex.Face.Name] then
+				seen[tex.Face.Name] = true
+				distinct += 1
+			end
+		end
+		return if #found == 6 and distinct == 6 then nil else #found .. " faces, wants 6"
+	end
+	local faceName = def.TopFace
+	local wantsTop = role == ISLE.TopRole and faceName ~= nil and TEXTURES.GrassTopOverlay == true
+	if not wantsTop then
+		return if #found == 0 then nil else #found .. " faces where none belongs"
+	end
+	local folder = ReplicatedStorage:FindFirstChild("Assets")
+	folder = folder and folder:FindFirstChild(TEXTURES.FacesFolder)
+	local template = folder and folder:FindFirstChild(faceName)
+	local face = found[1]
+	if #found ~= 1 or not face:IsA("Texture") or face.Name ~= "TopFace" then
+		return #found .. " faces, wants one Texture named TopFace"
+	end
+	local tex = face :: Texture
+	if
+		not template
+		or not template:IsA("Texture")
+		or tex.Face ~= Enum.NormalId.Top
+		or tex.Texture ~= template.Texture
+		or tex.StudsPerTileU ~= tile
+		or tex.StudsPerTileV ~= tile
+	then
+		return "TopFace is not " .. tostring(faceName) .. " on Top at StudsPerTile " .. tile
+	end
+	return nil
+end
+
+-- Item 7 (section 3a) on one block isle: a, then per part b and the first of c, d and e it fails, then f.
+local function isleIssue(model: Model, class: string, add: (string) -> (), entry: SetEntry)
+	local path = model:GetFullName()
+	entry.Isles.count += 1
+	if not ISLE.Classes[class] then
+		add(path .. ": isle class " .. class)
+	end
+	for _, name in { ISLE.IdAttribute, ISLE.ShapeAttribute, ISLE.ThemeAttribute } do
+		if type(model:GetAttribute(name)) ~= "string" then
+			add(path .. ": no " .. name)
+		end
+	end
+	local boxes: { { Box: Box, Path: string } } = {}
+	for _, d in model:GetDescendants() do
+		if not d:IsA("BasePart") then
+			continue
+		end
+		entry.Isles.parts += 1
+		local part = d :: BasePart
+		local blockId = part:GetAttribute(ISLE.BlockAttribute)
+		local role = part:GetAttribute(ISLE.RoleAttribute)
+		local def = if type(blockId) == "string" then (Blocks :: any)[blockId] else nil
+		local why: string? = nil
+		if
+			part.Parent ~= model
+			or part.ClassName ~= "Part"
+			or (part :: Part).Shape ~= Enum.PartType.Block
+		then
+			why = "not a Block Part directly under its isle"
+		elseif type(blockId) ~= "string" or not ISLE.Blocks[blockId] or not def then
+			why = "IsleBlock " .. tostring(blockId)
+		elseif type(role) ~= "string" or not ISLE.Roles[role] then
+			why = "IsleRole " .. tostring(role)
+		elseif string.match(part.Name, "^" .. ISLE.PartPrefix .. blockId .. "_%d+$") == nil then
+			why = "not named " .. ISLE.PartPrefix .. blockId .. "_<n>"
+		else
+			why = gridIssue(part) or lookIssue(part, def) or faceIssue(part, def, role)
+		end
+		if why then
+			add(part:GetFullName() .. ": " .. why)
+		end
+		table.insert(boxes, { Box = ArenaDecor.PartBox(part), Path = part.Name })
+	end
+	for i = 1, #boxes do
+		for j = i + 1, #boxes do
+			if ArenaDecor.Overlaps(boxes[i].Box, boxes[j].Box) then
+				add(string.format("%s: %s overlaps %s", path, boxes[i].Path, boxes[j].Path))
+			end
+		end
+	end
+end
+
 local function inspectModels(
 	folder: Instance,
 	group: string,
@@ -467,6 +651,9 @@ local function inspectModels(
 				end
 			end
 		end
+		if model:GetAttribute(KIT_ATTRIBUTE) == ISLE.KitArt then
+			isleIssue(model, class, add, entry)
+		end
 		local b = ArenaDecor.ModelBox(model)
 		local why = classIssue(model, class, group, rows, b)
 		if why then
@@ -539,6 +726,7 @@ local function inspectSet(set: Instance, modeId: string): (boolean, { string },
 		StandIns = 0,
 		BoxStandIns = 0,
 		UndersideInBuild = { count = 0, maxHalf = 0 },
+		Isles = { count = 0, parts = 0 },
 	}
 	local v = template:GetAttribute(VERSION_ATTRIBUTE)
 	entry.Version = if type(v) == "string" then v else nil
@@ -1036,6 +1224,7 @@ function ArenaDecor.Report(): { [string]: any }
 			standIns = entry.StandIns,
 			boxStandIns = entry.BoxStandIns,
 			undersideInBuild = entry.UndersideInBuild,
+			isles = { count = entry.Isles.count, parts = entry.Isles.parts },
 		}
 	end
 	local outDressed: { [string]: any } = {}
```
Polish off is unchanged by construction: Main requires ArenaDecor only under Theme.Polish.Enabled, and the row sits in the Polish block. If the row is missing, ArenaDecor's load fails closed through Main's existing pcall (one "[Main] ArenaDecor failed" warning; matches start undressed).

#2 [LOW]: Gear REVISION 2's card clip is still not in Studio, so C125's R2 BaseClip reading cannot run
Location: ReplicatedStorage.Shared (no AnimationDataCard), Meta.ClassGear (no CardClips), AnimationPlayer, MetaUI.renderClass3D
Expected: architecture-gear.md section 10: the Knight card's BaseClip "Class_Knight_Card".   Actual: AnimationDataCard nil, CardClips absent. This is carried from the fix round's #2.
Impact: the Knight's card plays Class_Knight frame 0, so its shield is not facing the camera. C125 still passes 9/9 on the R1 readings.
Fix: experience-designer: card-clips.json and AnimationDataCard.luau (Build Order step 2). Then luau-scripter: 3.4-3.6, 3.8, the CardClips row and its Validate rule.

#3 [LOW]: A server-owned bot hit to 0 health in its first frames never dies
Location: engine Humanoid behaviour, reached through ServerScriptService.Server.Services.CombatService.Damage (`humanoid:TakeDamage(dealt)`)
Expected: Died fires and HandleDeath runs.   Actual: in Bed Wars, a bot hit for 1000 at once after the harness start stayed Running at Health -900 (or 0), with no Died and no Death event, 3 s later and beyond. Reproduced 3 times. One second after the start, the same hit kills at once. In the same probe, `humanoid:ChangeState(Enum.HumanoidStateType.Dead)` on the stuck bot fired Died, and the harness logged the death.
Impact: the C126 control failed (fixed in test code). In play, a bot struck in the first frames after it spawns could be left alive at 0 health. That is unlikely: it needs a hit at spawn. I did not test respawns.
Fix: luau-scripter, after a respawn repro. Candidate code, untested as a change; only the ChangeState call itself was shown to work. In CombatService.Damage, after `humanoid:TakeDamage(dealt)`:
```lua
	if humanoid.Health <= 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
		humanoid:ChangeState(Enum.HumanoidStateType.Dead) -- a Humanoid not yet stepped never reaches Dead by itself
	end
```

#4 [LOW]: C53's shop half not run: the Bed Wars ShopPrompt never showed while Studio was behind a game
Location: Workspace.Arenas.Arena0_BedWars.Props.Shopkeeper.HumanoidRootPart.ShopPrompt
Expected: the run sheet's InputHoldBegin/End (or E) opens ItemShop.   Actual: at 5 studs (MaxActivationDistance 14, Enabled true, LineOfSight false), PromptShown never fired. InputHold and a real E did nothing, with TF2 or Deadlock in front and Studio at 10-15 fps. The Vault's Chests prompt did show in the same session, which suggests a focus or timing effect, not a broken prompt.
Impact: C53 is unjudged. Its panels and hotbar halves are clean.
Fix: Game Master: run C53Shop with Studio in front (front.ps1), then `check C53`.

#5 [LOW]: Engine "Asset content representation is being generated" warnings for the new sheets
Location: session 1 boot, server and client: 89382427372974 (WorldAtlas5), 84294943038494 and 123761534607124 (gear sheets), 77463790663787 (VaultShaft)
Expected: no such line (the vault-real-checks run had none).   Actual: one each at boot. They are not tagged lines. Session 2 had none.
Impact: early in a server's life, the batch-22 pieces, the gear or the shaft may draw untextured for a moment.
Fix: Game Master: watch for it in the next session. If it persists, PreloadAsync the new ids in Edit. No code change.

#6 [LOW, process]: three console lines came from my own chunks
Location: client log, session 1
Actual: "WorldProbe:714: invalid argument #2" twice, because I first passed FogPick Vector3s instead of {x, y, z} rows (rerun correctly; C117 clean). "[MetaUI] missing HubPanels.ItemShop", because I tried CutsceneProbe "Open", "ItemShop" while chasing #4.
Impact: none on the game.
Fix: none.

#7 [LOW, unverified observation]: the first real click on CratesPanel.TitleBar.CloseButton did not close it; the second did
Location: PlayerGui.HubPanels.CratesPanel.TitleBar.CloseButton
Actual: a click 1.5 s after the two E presses left Visible true; a moveTo then a click closed it. This is like vault-real-checks #8 (Training's LobbyButton).
Impact: perhaps a click swallowed during the panel's open motion. Not investigated.
Fix: computer-player: try it in a real session.

WAITING ON AIDEN:
- None new. Carried: the C114 Polish-off boot (studio_ui, the Theme flip) stays NOT RUN. My two test-code edits are live in the Team Create place and unsaved (the Game Master saves).

TOTAL: 2 scripts modified (test code only), 3860 lines; 1 proposed game-code patch (2 files) in reports/v1/luau-scripter-s67-item7.patch
READY FOR REVIEW
