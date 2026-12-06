=== REVIEW REPORT ===
Cycle: voxelwars polish round, Slice 7 (class gear) review
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-gear.md
Architecture: T-Interactive/games/voxelwars/architecture-gear.md (sections 1, 2, 4, 5, 6, 7, 9, 10, Script Modifications, Config, Risk Areas)
Task: First review of Slice 7 on stand-ins: new Shared.ClassGear and VoxelTest.GearHarness (C125), the ClassGearKit stand-ins (world/42a) and the Polish-only boot copy; changed ClassService, RigPreview, Icon3D, MetaUI, CharacterSkin, IconRects, CutsceneProbe, MetaHarness, MetaConfig. Also judged: all 5 mirror-gate findings (4 are in Slice 6 files).
Scope: MEDIUM (risk HIGH: a listener on the spawn lifecycle and a boot copy into ReplicatedStorage). 6 sources read in full (2,870 lines: ClassGear 420, ClassService 303, RigPreview 258, CharacterSkin 365, GearHarness 1,414, world/42a 110). 6 surgically edited scripts read as their diff hunks plus context. 24 integration points checked. Out of scope: Slice 6's own changes (ArenaDecor, ArenaHarness, WorldHarness, MatchService.Start dress hook, Main, AnimationCues, MurderMystery, DressControls, TrainingHarness, HubLighting), which a separate review covers; I judged only their gate findings here. Also out of scope: world/42_file_gear.luau, which gets the delta review after Gate G.
Completeness: GAP: Icon3D (798 lines), MetaUI (1,924), CutsceneProbe (2,024), MetaHarness (4,173), MetaConfig (2,764) and IconRects (199) were not read to their last line. The edits are anchored, and `git diff 9c5548ce` shows no other hunk in these files. I read every hunk with its surrounding function: Icon3D MountRig 603-636, release 376-396 and slots 180-209; MetaUI renderClass3D 576-587; CutsceneProbe 1648-1857 and the dispatcher; MetaHarness Init 4140-4170; MetaConfig 30-56, 660-672 and 2469-2764 (its tail, to the last line); IconRects 1-66 and 185-199 (its tail). The six full reads above were each read to their last line.
Play session: running per get_studio_state (Play, Client and Server, focused on Client; Aiden's session, not started by me). One script_read of ReplicatedStorage.Shared.ClassGear 187-214 matched the mirror exactly. Server scripts cannot be read from the focused Client datamodel, so I worked from the mirror: 126/126 scripts, complete, mirrored 2026-11-07T18:55:59Z after the build.

FOREMAN FINDINGS: 5 received (1 blocking); remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0
- L1 src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau:719 — FIX → issue #1. It is real: the first and third branches of pickVictim's if-chain have the same body (`best = entry`, at :713 and :719). Behaviour is right today. Selene errors block the gate, so the fix is HIGH.
- L2 src-mirror/ServerStorage/VoxelTest/ArenaHarness.luau:161 — FIX → issue #2. It is not a false positive. The only use of `evidence` is the write at :258 (`evidence.C124Server = ...`) into MetaHarness's clientEvidence table (MetaHarness.luau:2909). No check reads that id: grep "C124Server" finds that one line. The variable and the `list` built for it are dead.
- F1 src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau — FIX → issue #3 (7 hunks at column_width 100)
- F1 src-mirror/ServerStorage/VoxelTest/ArenaHarness.luau — FIX → issue #3 (28 hunks)
- F1 src-mirror/ReplicatedStorage/Shared/MetaConfig.luau — FIX → issue #3. The only drift is Slice 6's `face` signature at :2484. The Slice 7 gear block (2684-2760) is clean.

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 3)

#1 [HIGH]: ArenaDecor.pickVictim has two identical if-branches (Selene if_same_then_else, blocks mirror-gate)
Location: game.ServerScriptService.Server.Services.ArenaDecor:707-724   (mirror: src-mirror/ServerScriptService/Server/Services/ArenaDecor.luau:719)
Expected: mirror-gate passes with no L1 (Build Order step 3: "must PASS").   Actual: `if not current then best = entry ... elseif entry.Seq > current.Seq then best = entry end`. The first and third branches are the same block.
Impact: no effect on players (the picks are correct). mirror-gate FAILS, so the stand-in build cannot go to the playtester or be saved (Build Order steps 3-4), for Slice 6 and Slice 7 alike.
Fix: luau-scripter (the Slice 6 ArenaDecor owner) — replace pickVictim with the predicate form below. It makes the same pick in every case: Training first under Shed.TrainingFirst, then the highest Seq. I checked it on a scratch copy of the mirror file: Selene 0 errors and 0 warnings with the game's selene.toml, and StyLua shows no drift in the new block.
Current code:
```lua
local function pickVictim(): Dressed?
	local best: Dressed? = nil
	for _, entry in dressed do
		if #entry.Left > 0 and entry.Decor.Parent ~= nil then
			local current = best
			if not current then
				best = entry
			elseif ROWS.Shed.TrainingFirst and entry.Training ~= current.Training then
				if entry.Training then
					best = entry
				end
			elseif entry.Seq > current.Seq then
				best = entry
			end
		end
	end
	return best
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- Shed `entry` before `current`? Training arenas first (Shed.TrainingFirst), then the newest.
local function shedsBefore(entry: Dressed, current: Dressed): boolean
	if ROWS.Shed.TrainingFirst and entry.Training ~= current.Training then
		return entry.Training
	end
	return entry.Seq > current.Seq
end

local function pickVictim(): Dressed?
	local best: Dressed? = nil
	for _, entry in dressed do
		if #entry.Left > 0 and entry.Decor.Parent ~= nil then
			local current = best
			if not current or shedsBefore(entry, current) then
				best = entry
			end
		end
	end
	return best
end
```

#2 [LOW]: ArenaHarness writes C124Server evidence that nothing reads (Selene unused_variable)
Location: game.ServerStorage.VoxelTest.ArenaHarness:161, 248-260, 1801-1804   (mirror: src-mirror/ServerStorage/VoxelTest/ArenaHarness.luau:161)
Expected: no dead stores (L2).   Actual: `evidence` is set to MetaHarness's clientEvidence in Init (:1803) and written once in tally (:258). Nothing reads `C124Server`: MetaHarness reads only its own ids (C50-C62), and ArenaHarness reads nothing from it.
Impact: none for players. A Selene warning, and a tally that builds a list nobody uses.
Fix: luau-scripter (Slice 6) — delete the module local, the write and its `list`, and the Init assignment. Keep the Init signature, because MetaHarness still passes Evidence. I checked it on a scratch copy: Selene 0 errors and 0 warnings. Removing only the write would leave `list` unused, so all three edits are needed.
Current code:
```lua
local evidence: { [string]: any } = {}
```
```lua
local function tally(): number
	local n = 0
	local list: { string } = {}
	for _, name in MARKS do
		if passed[name] then
			n += 1
			table.insert(list, name)
		end
	end
	script.Parent:SetAttribute(MARKS_ATTRIBUTE, n)
	evidence.C124Server = { id = "C124Server", done = n == #MARKS, passed = list, notes = notes }
	return n
end
```
```lua
	evidence = deps.Evidence
	mark = deps.Mark
```
Replacement code (complete function or block, paste as-is):
```lua
-- (line 161: delete `local evidence: { [string]: any } = {}`, nothing replaces it)
```
```lua
local function tally(): number
	local n = 0
	for _, name in MARKS do
		if passed[name] then
			n += 1
		end
	end
	script.Parent:SetAttribute(MARKS_ATTRIBUTE, n)
	return n
end
```
```lua
	mark = deps.Mark
```

#3 [LOW]: Three Sources are not StyLua-formatted (F1)
Location: game.ServerScriptService.Server.Services.ArenaDecor (whole Source), game.ServerStorage.VoxelTest.ArenaHarness (whole Source), game.ReplicatedStorage.Shared.MetaConfig:2484   (mirror: the same three files, line 0)
Expected: `stylua --check` clean with T-Interactive/games/voxelwars/stylua.toml (column_width 100, tabs).   Actual: Slice 6 lines run past column 100: ArenaDecor 7 hunks, ArenaHarness 28 hunks, MetaConfig 1 hunk (the `face` helper in the ArenaDecor rows).
Impact: none for players. Noisy diffs.
Fix: luau-scripter — ArenaDecor and ArenaHarness: after #1 and #2, run StyLua 2.5.2 (`T-Interactive/pipeline/vendor/stylua.exe --config-path T-Interactive/games/voxelwars/stylua.toml <file>`) on a local copy of each file's current Studio Source, then write the formatted Source back whole and check its bytes. MetaConfig: one exact-string edit, below.
Current code:
```lua
		local function face(axis: string, at: number, into: number, top: number, gaps: { { number } })
```
Replacement code (complete function or block, paste as-is):
```lua
		local function face(
			axis: string,
			at: number,
			into: number,
			top: number,
			gaps: { { number } }
		)
```

#4 [LOW]: The Polish-off proof (c114Gear, C114Gear) reads copied name literals that could drift from Meta.ClassGear
Location: game.ServerStorage.VoxelTest.GearHarness:91-92 with rowsMark 341-343 and cardsMark 642-644; game.StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:1654-1655 with runC125Cards 1774-1781   (mirror: src-mirror/ServerStorage/VoxelTest/GearHarness.luau:91)
Expected: with the switch off, C114 looks for the names gear really uses.   Actual: `C114_PREFIX = "ClassGear_"` and `C114_ASSETS = "Gear"` (GearHarness), and `GEAR_PREFIX` and `GEAR_ASSETS` (CutsceneProbe), are hand copies of Meta.ClassGear.Prefix and AssetsFolder, and nothing checks that they still match. This is unavoidable with the switch off, because the rows are nil then.
Impact: if a row is renamed later, c114Gear passes without testing anything while gear still loads under the new name. The C114 gate would be green with nothing proven.
Fix: luau-scripter — with Polish on, C125 fails when a copy differs from the row: rowsMark checks GearHarness's copies; runC125Cards reports CutsceneProbe's, and cardsMark judges them.
Current code (GearHarness rowsMark):
```lua
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
```
Replacement code (complete function or block, paste as-is):
```lua
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
	-- c114Gear reads these copies with the switch off, when the rows are nil: they must stay the rows' names.
	if GEAR.Prefix ~= C114_PREFIX or GEAR.AssetsFolder ~= C114_ASSETS then
		table.insert(fails, "c114 names " .. C114_PREFIX .. "/" .. C114_ASSETS)
	end
```
Current code (CutsceneProbe runC125Cards return):
```lua
		lowEnd = lowEnd,
		atlas = { atlas = IconRects.Atlas, v4 = IconRects.AtlasV4, v5 = IconRects.AtlasV5 },
	}
end
```
Replacement code (complete function or block, paste as-is):
```lua
		lowEnd = lowEnd,
		atlas = { atlas = IconRects.Atlas, v4 = IconRects.AtlasV4, v5 = IconRects.AtlasV5 },
		names = GEAR.Prefix == GEAR_PREFIX and GEAR.AssetsFolder == GEAR_ASSETS,
	}
end
```
Current code (GearHarness cardsMark):
```lua
	if type(e.closed) ~= "table" or e.closed.rigs ~= 0 then
		table.insert(fails, "rigs after closing")
	end
```
Replacement code (complete function or block, paste as-is):
```lua
	if type(e.closed) ~= "table" or e.closed.rigs ~= 0 then
		table.insert(fails, "rigs after closing")
	end
	if e.names ~= true then
		table.insert(fails, "C114Gear names drifted from Meta.ClassGear")
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74 (untouched). Gear is not sold, granted, rolled, saved or listed. The only PurchaseFinished handler is PassService's server-side ownership re-check (:225, :294), untouched.
- ProcessReceipt count: 1, at ReceiptService:74.
- PolicyService: not applicable to this change (no paid random item or trading is touched). PolicyGate (:33) is unchanged. The Tank's Gem/Robux reach is declared in architecture section 8, and the price is unchanged.
- Free text between players: none. No TextBox exists outside VoxelTest (grep), and this slice adds no UI text.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. In-match gear comes from LoadoutService.ClassOf (the server profile's equipped class, checked owned, else Brawler; or TrainingService's validated trial class; LoadoutService.luau:35-55). The client dresses only its own ViewportFrame rigs, and its gearClass is the card's own row.Id (MetaUI.luau:584).

VERIFIED CORRECT:
- Security:
  - ClassService.dressSpawned (:278-287) returns unless `LoadoutService.Applies`, which requires IsPlayer, a class mode, and Data.Meta for a harness match (LoadoutService.luau:70-74). So bots, Training dummies, Duels, TNT Run, Spleef, Murder Mystery and BotHarness C01-C19 stay bare.
  - The bus pcalls every listener (MatchEvents.luau:49-53), and Dress never yields: FindFirstChild only, no WaitForChild.
  - ClassGear.Init asserts IsServer and IsRunning (:133-136), so an Edit chunk can never save the copy. _TestAttachOnly asserts IsStudio (:401).
  - GearHarness loads only through MetaHarness, under `if Config.IsStudio` (Main.server.luau:191).
  - Scripter ISSUE #1 judged: the code is right and the architecture row is wrong. Locker_Equip and Class_Equip both call `RateLimiter.Guard(player, key, true, true)`. needsHub refuses whenever `MatchService.GetMatch(player) ~= nil` (RateLimiter.luau:81-83, Main.server.luau:81-82, CosmeticService.luau:453, ClassService.luau:122), Training included. Neither the hat nor the class can change mid-match, so gear can never disagree with the life's stats or hat.
  - Architect: the "Locker equip saves at any time" row and the Risk Areas LOW "Class_Equip has no mid-match guard" are both already closed in code. The routed LOW fix is not needed.
  - The harness's in-match hat-off uses StatsService._Test.Grant, which is Studio-only (assertStudio, StatsService.luau:1187) and writes the Studio store (:652). t125End restores Equipped.Head and calls SaveNow (GearHarness.luau:1279-1291).
- Data: Slice 7 makes no DataStore call and no profile-schema change, and live code writes nothing to the profile. Schema-guard 0 agrees.
- Memory and lifecycle:
  - No player-keyed table is added. ClassService connects one MatchEvents "Spawned" listener, once, in Init (:295).
  - Gear dies with its character. Every life is a fresh LoadCharacter (CharacterService.luau:146), including the return to the hub (LobbyService.luau:229), so nothing carries into the hub.
  - Training's SetClass respawns through Mode.Respawn → match:SpawnPlayer (Training.luau:262-266) → Spawned, so each class life is dressed fresh.
  - Dress clears before it attaches (ClassGear.luau:192). Each weld is parented under its piece (:127), so Clear takes both.
  - The `warned` table is bounded by 23 keys. Icon3D's release destroys the rig and its gear through RigPreview.Clear (Icon3D.luau:389-390), and pooled slots are emptied (:200).
  - The harness's watchers are disconnected on re-watch and in t125End (GearHarness.luau:515-518, 1292-1295).
- Cross-system:
  - Weld math: Part1 = Part0 · C0 · C1⁻¹ with C1 = PivotOffset, so the pivot lands on the seat, for stand-ins (42a :97-98) and for filed meshes (the half turn is kept inside the pivot).
  - Hat order: CosmeticService.Dress runs synchronously before Spawned (MatchService.luau:379-384). attachFiledHat names the hat Cosmetic_Head synchronously (CosmeticService.luau:173). HatName is shared: MetaConfig.luau:383.
  - clearWorn removes WORN names only (CosmeticService.luau:45, 268-285). stripAvatar's classes are Accessory, Shirt, Pants, ShirtGraphic, BodyColors and CharacterMesh (Config.luau:189-196). Gear makes no Cosmetic_*, CapeJoint, Accessory or Motor6D, so the cape sway (AnimationPlayer.luau:728) never sees it.
  - Held item: InventoryService replaces "HeldItem" by name (:146). ViewModel copies only that item and builds its own arm (ViewModel.luau:295-339). ViewModel.Debug lists only its own model.
  - CharacterSkin: the HidesHair attribute is set before the piece is parented (ClassGear.luau:113 vs :128), so it replicates with ChildAdded. onChild repaints on add and remove (:276-282). The hit tint touches body parts only (:214-219).
  - Order of operations:
    - RigPreview: Dress after ApplyLook and before prepare and CharacterSkin.Apply (RigPreview.luau:103-121).
    - Mannequins: after StandRig and addProp, before Parent (ClassService.luau:260-265).
  - C40: gear keys are refused as cosmetic ids (Validate :365), and Cosmetics rows are unchanged (the MetaConfig diff only adds lines). C52: IconRects.Rects and V4Only are unchanged.
  - Atlas: v5 is chosen only with Polish on and a non-empty id (IconRects.luau:58-61). UIKit's fallback keys on IconRects.Atlas (UIKit.luau:398-400, 450-453), so a failed v5 drops to v3 as v4 does.
  - No require cycle: LoadoutService, MatchEvents and Participant do not require ClassService (only Main and HubStatusService do).
  - Statues are built fresh (LeaderboardService.luau:279). ChestCutscene and the Locker preview copy the bare hub character, and the hub panels are disabled in a match.
- Polish off (the C114 proof, read in code):
  - Theme gates Polish on IS_STUDIO and Voxel3D (Theme.luau:21, 696), so live it is off.
  - Meta.ClassGear stays nil: it is set only inside `if Theme.Polish.Enabled` (MetaConfig.luau:1558-2761).
  - ClassGear is required only under Polish: ClassService :26, RigPreview :31, GearHarness :46. CutsceneProbe never requires it.
  - ClassService.Init skips the copy and the listener (:290). spawnMannequins skips Dress (:262). RigPreview skips Dress (:105).
  - CharacterSkin's GEAR_HEAD is nil, so `child.Name == nil` is never true (:40, :277).
  - IconRects stays on V4/V3, and Assets.Gear is never created.
  - GearHarness's top level reads only base rows (Theme.Voxel3D.Worn :729, Meta.Remote.Gaps :402, Config.Training.ClassAttribute :535), so its Polish-off require cannot throw inside MetaHarness.Init.
- Conventions:
  - `--!strict` is line 1 in ClassGear, GearHarness and every changed script; 42a is a repo chunk.
  - Only task.* is used; Instance.new sets Parent last; no new magic number (every tunable is a Meta.ClassGear row, and the harness and probe constants are named).
  - Names are descriptive (ClassGear_<Slot>, GearWeld).
  - `ClassGear: any` for the conditional require follows the house pattern (CutsceneProbe's ViewModel).
  - The GearHarness module, instead of MetaHarness code, follows ArenaHarness and WorldHarness (scripter #3): accepted.
  - Anchored multi-edits instead of rewrites (scripter #5) are accepted: the diffs show exactly the stated hunks.
- Not confirmed:
  - C125 FirstPerson (rendering). There is no custom PlayerModule under StarterPlayerScripts, so the default TransparencyController should give every character BasePart, gear included, LocalTransparencyModifier 1 in LockFirstPerson (MatchCamera.luau:178). The code should pass. To prove it, the playtester runs the scripter's #2 step with Studio drawing (RenderStepped > 0): Training as the Knight, VIEW, `C125FirstPerson`, then `check C125`.
  - C53, C59 and C62: I found no code reason for them to fail. Gear adds no viewport, is Massless, and is absent from the ViewModel. Rerun them with rendering.
  - C114 Polish-off boot: proven above by code only. A real run needs Aiden's Theme flip.
  - Test 7's two-arena Workspace reading with InMatchMaxPerRig 3.
  - Server-script lines were read from the mirror, not from Studio, because Studio was in Aiden's play session.
  - Art, not code:
    - Scripter #4: the manifest boxes for Gear_Builder_Cap (6.86 tall) and Gear_Tank_PauldronR/L (3.50 × 7.35) disagree with section 2. The gear meshes are being reworked to kit quality now, so world/42_file_gear.luau and its sizes get the delta review after Gate G (architecture check 4).
    - Clipping in motion and against hats is the make_gear sweep's job.

WAITING ON AIDEN:
- studio_ui: Gate G is still open, before any upload or import. The gear meshes are being reworked to kit quality, so the stills and atlas-v5-proof are re-rendered before he looks. Carried from the scripter and the architecture.
- studio_ui: C114 needs the one-line temporary flip of POLISH_ENABLED in ReplicatedStorage.Shared.Theme; allow it, flip it yourself, or leave c114Gear unrun. Carried.
- studio_ui: nothing is saved yet. The stand-in kit and every Slice 7 edit are live and unsaved. The Game Master saves after review and playtest PASS. Carried.

FIX ORDER: Wait until Aiden's play session ends, because writes go to the Edit datamodel. Slice 6's review touches the same two files, so one scripter at a time works under the DevPlayLock and re-reads the Studio Source first. Order: #1 on ArenaDecor, then #3's StyLua pass on ArenaDecor; #2 on ArenaHarness, then #3's StyLua pass on it; #3's MetaConfig edit and #4 in any order. Then mirror, mirror-gate (must PASS), and a re-review of the touched blocks only.

VERDICT: NEEDS FIXES
