# VOXELWARS KIT ART — Architecture Document
Cycle: VoxelWars Release 2 "Wardrobe", build step 8a (TYPE C feature spec) | Studio: not provided (this run made no Studio calls; code truth is the mirror, 129 scripts, equal to Studio today) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-kit-8a.md
Architecture: T-Interactive/games/voxelwars/architecture.md plus architecture-gear.md, architecture-hub.md, architecture-fidelity.md (code truth: T-Interactive/games/voxelwars/src-mirror/, 129 scripts) | Task: TYPE C. Specify Slice 8a's code half for VoxelWars: the kit art resolver and the template plumbing that every later Release 2 slice files into. This document becomes the first section of a new T-Interactive/games/voxelwars/architecture-kit.md.
Task type: C-SYSTEMIC | Genre: VoxelWars (existing game: block-building PvP minigames hub: Bed Wars, Sky Wars, Duels, TNT, Spleef, Murder Mystery; classes, chests, Locker)
Feature: Slice 8a: the kit resolver `Shared.KitAssets`, the templates in `ServerStorage.KitArt` with their boot copy `KitArt.Init`, the wear stand-ins and the filing-chunk contract
Kits: T-Interactive/kits/README.md (read) | Content label target (prompt): 16+ declared (live label Mild; keep it; 8a adds no content)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06). 8a changes no loop, store metadata or place structure, so no new check was run. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: 16+ declared (live label Mild; 8a adds no content, no product and no descriptor)
KITS USED: none (README read: petsim does not fit a voxel minigame network. "KitAssets" and "KitArt" are this game's Blender art program, not a T-Interactive kit)
PART BUDGET: 0 Workspace parts (hard limit 5000; actual before this cycle: Workspace.Map 2,011 parts in Edit at the last preflight). Outside Workspace: +108 template parts in ServerStorage.KitArt.Wearables, and in Studio only a run-time copy of +108 in ReplicatedStorage plus 1 invisible Handle per worn hat or cape.

**What I read:**
- the plan (typed-imagining-dragon.md, Part B and the rest);
- luau-notes;
- Theme.luau in full;
- Config.luau 1-160, 987-1085 and the Bow rows;
- MetaConfig cosmetics rows 1173-1525, Character 354-402, Cosmetics 690-696, LockerTabs and SectionChips;
- the code that reads `Assets.Models` in Icon3D, InventoryService, CosmeticService, ChestCutscene, RigPreview, BotService, BowRig and ArrowFlight;
- ClassGear (Init and attach);
- Main.server.luau;
- GearHarness (header, Hat, c114Gear, Init);
- MetaHarness (header, clientEvidence, Init, C30, C40);
- CutsceneProbe (header, run, C114Gear);
- TrainingProbe 764-793;
- world/README.md, 42_file_gear.luau and 42a_gear_standins.luau;
- architecture-gear.md sections 4-6 and 10;
- the three wear manifests and make_wear.py (roster, seats, sources);
- art/models/manifest.json keys;
- the dressing-room spec (decisions, issues #7 and #8, sections 1, 15, 16 and 17);
- the Class Kits spec (sections 1, 4 and 7, interactions, C150, walkthrough) and the Game Master's amendments A1-A4;
- state.json (status and asks 40-45).

## Overview

8a adds one lookup, `KitAssets.Model(key)`. Every place that reads a 3D template today now asks it, and the answer depends on one new switch:
- **Switch off** (every live server and client until Aiden publishes Release 2): it returns exactly `Assets.Models:FindFirstChild(key)`, the instance the code reads today. Live players see no change.
- **Switch on** (every Studio session from 8a on): keys route by prefix to family folders.
  - Hats, capes and outfits resolve **only** to `Assets.Wearables`. There is no voxel fallback, no saved `ServerStorage.Cosmetics` shape and no plain-Part hat.
  - Items, chests and effects fall back to today's voxel template until their slice files real art.

Decisions in this document:
1. **The switch is a new Theme row, `Theme.KitArt.Enabled`, with `KIT_ART_ENABLED = IS_STUDIO`.** This is how Theme gated the Polish switches until Gate C. The plan's rollback ("Polish off returns the voxel template") no longer works, because Polish, Voxel3D and Cutscene have been true live since v451 (live is v488). The new switch is the rollback.
2. **There are ten lookup sites, not nine.** The plan's list names ten functions in eight files (ChestCutscene ×3 counts as three). All ten change, each to a single resolver line. A grep for `"Models"` finds no other game-code reader. Three Studio-only fixtures also read `Assets.Models`; they keep doing so on purpose.
3. **A wear template is a Model with an invisible `Handle` part.** That is the convention CosmeticService's existing `attachModel` already wears (`CosmeticService.luau:92-155`), so kit hats and capes sit on their kit seats with no new placement code until Slice 10's `Shared.Wear` arrives.
   - The worn path needs two short kit-only guards beyond its resolver line.
   - Without them, a Studio build would either wear voxel shapes or fail C30 and C40.
4. **The Studio build stays complete before Slice 10's art.** `world/46a_wear_standins.luau` is generated from the wear manifests that exist today (38 templates, 108 parts). Each template is a box in its rarity colour, in the exact template shape the real art will have.
5. **Nothing else changes.** There is no remote, no player-data change and no MetaConfig or Config edit (so nothing queues behind M1), and StatsService stays byte-identical (schema-guard S2).

## Feature Scope

- **Flavour:** C-SYSTEMIC: code, a Theme config block, a generated template chunk in ServerStorage and a harness. World changes: **no** (nothing in Workspace).
- **Agents:**
  - luau-scripter: all code, `tools/kit/make_filing.py`, the generated `world/46a`, the read-only `world/48`, and the harness and probe readings;
  - luau-reviewer;
  - roblox-playtester;
  - computer-player.
  - Not needed: world-builder, ui-designer (no GUI changes).
- **Out of scope:**
  - the M1 analytics;
  - item, armor and chest art (8b, 8c, 9);
  - Slice 10's models, `Shared.Wear`, card framing and atlas cells;
  - Slices 11 and 12;
  - the dressing-room UI (2a);
  - kitlib (done: reports/v1/wardrobe-art/kitlib-proof-8a.json).
- **Current actuals:**
  - 129 scripts;
  - Workspace.Map 2,011 parts (Edit);
  - schema v3, `ac396a5502ad4479` at stage v447;
  - live v488, private;
  - `Theme.luau` lines 17-20 have all three switches `true`, and Theme has no IS_STUDIO local today.
- **After 8a:** 132 scripts (3 new) and 14 modified. Edit-only additions: one tool and three chunks (one generated now).

## Feature Design

### 1. The switch (one Theme row)

`src-mirror/ReplicatedStorage/Shared/Theme.luau`. Insert after line 20 (`local POLISH_ENABLED = true`):

```lua
-- Release 2 "Wardrobe" kit art (architecture-kit.md, 8a). Studio only until Aiden publishes Release 2; that publish
-- sets it true, as Gate C did the three above. Off, Shared.KitAssets returns today's Assets.Models template for every
-- key and Services.KitArt copies nothing, so a live server and client see no change. Saves are not affected.
local IS_STUDIO = game:GetService("RunService"):IsStudio()
local KIT_ART_ENABLED = IS_STUDIO
```

Insert after line 696 (`Polish = { Enabled = POLISH_ENABLED and VOXEL3D_ENABLED },`) the `KitArt` block from section 2. Its first row is:

```lua
		Enabled = KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,
```

- **Why Theme and not Config.** Theme holds the round switches. Theme cannot use `Config.IsStudio`, because Config requires MetaConfig, which requires Theme.
- **Why `and POLISH and VOXEL3D`.** The fallback families need the voxel pack, and the Polish-off boot test (C114) must turn kit art off with it.
- **Reads.** Code reads `KitAssets.Enabled()` only, never `Theme.KitArt.Enabled` directly. That leaves a Studio-only override for the harness controls (section 2).
- **Release 2.** Aiden's Release 2 publish changes the one line to `local KIT_ART_ENABLED = true`. To roll back, set it to `IS_STUDIO` again and publish. Nothing is saved differently, so no save needs changing either way.

### 2. The resolver: `ReplicatedStorage.Shared.KitAssets` (new ModuleScript)

Mirror path: `src-mirror/ReplicatedStorage/Shared/KitAssets.luau`.
- It requires only `script.Parent:WaitForChild("Theme")`.
- It never yields or throws, keeps no cache of instances, and replicated folders that arrive late are found on the next call.
- Shared, because six of the sites are client code and three are server code.

```lua
--!strict
KitAssets.Model(key: string): Instance?        -- the one lookup (rules below); non-string key -> nil
KitAssets.Enabled(): boolean                   -- Theme.KitArt.Enabled, or the Studio override
KitAssets.FamilyOf(key: string): (string?, string?)  -- family Name and kit key, or nil when no family takes the key;
                                               -- the same with the switch on or off
KitAssets.IsKitOnly(key: string): boolean      -- Enabled() and FamilyOf(key)'s row has Fallback = false
KitAssets.IsStandIn(inst: Instance?): boolean  -- the KitStandIn attribute on inst or its ancestor Model
KitAssets.ValidateRows(rows: any?): { string } -- problems in Theme.KitArt (or a copy); pure
KitAssets.Debug(): { enabled: boolean, overridden: boolean, lookups: number, warned: { string } }
KitAssets._SetEnabled(on: boolean?)            -- Studio only (assert RunService:IsStudio()); nil = Theme's value; this VM only
KitAssets._Resolve(key: string, opts: { enabled: boolean, assets: Instance?, rows: any? }): Instance?  -- Studio only:
                                               -- the same resolve on a fixture tree (the Families mark)
KitAssets._ClearWarned()                       -- Studio only
```

**Resolution (`resolve(key, on, rows, assets)`, shared by `Model` and `_Resolve`):**
1. `fallback = assets and assets:FindFirstChild(rows.FallbackFolder)`.
2. **Off:** return `fallback and fallback:FindFirstChild(key)`. This is byte-for-byte what every site does today (`ReplicatedStorage:FindFirstChild("Assets")`, then `:FindFirstChild("Models")`, then `:FindFirstChild(key)`), and it is the only path a live server or client runs.
3. **On:** the first family row (in order) with a prefix row whose `From` starts the key gives `kitKey = To .. rest`. If no row takes the key, return `fallback:FindFirstChild(key)`.
4. Look up `Assets.<Target[1]>.<Target[2]?>` and that folder's child `kitKey`; if it exists, return it.
5. If nothing is found and the row has `Fallback = true`, return `fallback:FindFirstChild(key)`, using the **original** key.
6. Otherwise return nil. `Model` then warns once per kit key, `"[KitAssets] no Wearables template <kitKey>"`. A fallback family never warns.

**The `Theme.KitArt` block** (frozen with Theme; the rows here are the only family config):

```lua
	KitArt = {
		Enabled = KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,
		AssetsFolder = "Assets", -- ReplicatedStorage.Assets
		FallbackFolder = "Models", -- Assets.Models: today's voxel templates, the rollback
		SourceFolder = "KitArt", -- ServerStorage.KitArt.<Source>: the saved templates (world/43..46)
		ArmorSource = "Armor", -- ServerStorage.KitArt.Armor: server only, never copied (Services.KitArt.Armor)
		-- In match order, longest prefix first within a family. A key starting with From is the kit key To .. rest.
		Families = {
			{ Name = "Wearables", Source = "Wearables", Target = { "Wearables" }, Fallback = false, Prefixes = {
				{ From = "Cos_Outfit_", To = "Outfit_" }, { From = "Cos_Head_", To = "Head_" },
				{ From = "Cos_Cape_", To = "Cape_" }, { From = "CapeMesh_", To = "Cape_" },
				{ From = "Outfit_", To = "Outfit_" }, { From = "Head_", To = "Head_" }, { From = "Cape_", To = "Cape_" },
			} },
			{ Name = "Items", Source = "Items", Target = { "Items" }, Fallback = true, Prefixes = {
				{ From = "Item_", To = "Item_" }, { From = "Bow_", To = "Bow_" }, { From = "Prop_", To = "Prop_" },
			} },
			{ Name = "Chests", Source = "Chests", Target = { "Chests" }, Fallback = true, Prefixes = {
				{ From = "Chest_", To = "Chest_" },
			} },
			{ Name = "Fx", Source = "Fx", Target = { "Fx", "Cos" }, Fallback = true, Prefixes = {
				{ From = "Fx_", To = "Fx_" },
			} },
		},
		WearSlots = { Head = true, Cape = true, Outfit = true },
		-- The kit frame (tools/kit/make_wear.py HAT_SEAT, CAPE_JOINT = MetaConfig Cosmetics.CapeJointC0).
		Seats = { Head = Vector3.new(0, 0.75, 0), Cape = Vector3.new(0, 1.125, 0.47) },
		HandleName = "Handle",
		HandleSize = 0.2,
		Attributes = {
			Key = "KitKey", Family = "KitFamily", Slot = "KitSlot", StandIn = "KitStandIn", Digest = "KitDigest",
			HidesHair = "KitHidesHair", Part = "KitPart", Offset = "KitOffset", Hinge = "KitHinge",
		},
	},
```

`ValidateRows` rules:
- Names and Sources are unique.
- Every `Target` is non-empty, and `Target[1]` is not an existing Assets child (Models, ItemSkins, Vault, Gear, Wardrobe), except the parent `Fx` of `Fx.Cos`.
- Every `From` and `To` ends in `_`.
- No `From` starts with an earlier row's `From`: that row would be unreachable.
- Seats and attribute names are strings or Vector3 as typed.

**Why renaming lives in the resolver.** `Theme.Voxel3D.ModelKeys` is read live by Icon3D and maps `Cos_Cape_Red` to `CapeMesh_Red`. 8a leaves it byte-identical and lets the resolver map `CapeMesh_`/`Cos_Head_`/`Cos_Cape_`/`Cos_Outfit_` to the Cosmetics ids. New hats, capes and outfits therefore need no ModelKeys row.
- **Deviation from the dressing-room spec section 1**, which proposed new ModelKeys rows. The result is the same, and the live tables are untouched.
- Card framing (`BackOutPrefix`, per-model offsets) stays Slice 10's.

### 3. Which families fall back (switch on)

| Family | Keys the sites pass today | Template found in its family folder | Not found | Switch off | Stops falling back |
|---|---|---|---|---|---|
| Wearables (no fallback) | `Head_<Id>`, `CapeMesh_<Id>`, `Cape_<Id>`, `Outfit_<Id>`, `Cos_Head_*`, `Cos_Cape_*`, `Cos_Outfit_*` | `Assets.Wearables.<Cosmetics Id>` | **nil**, warned once. Wears nothing, card keeps its image, cutscene shows `iconCard`. Never voxel, `ServerStorage.Cosmetics` or a plain Part | `Assets.Models[key]` (today) | never fell back |
| Items | `Item_<Id>`, `Bow_Stave`, `Bow_Arrow`, `Prop_<Name>` (keeper props) | `Assets.Items.<key>` | `Assets.Models[key]` (today's voxel) | today | 8b sets `Fallback = false` in the same change that files its last template |
| Chests | `Chest_<CrateId>` | `Assets.Chests.<key>` | `Assets.Models[key]` | today | Slice 9, the same way |
| Fx | `Fx_<Id>` (reserved; no 8a site passes one) | `Assets.Fx.Cos.<key>` | `Assets.Models[key]`, which is nil: no voxel effect exists | today | Slice 11 decides |
| Armor (server only, not a KitAssets family) | `Armor_<Tier>` through `KitArt.Armor(key)` only | `ServerStorage.KitArt.Armor.<key>` | nil, today's state (armor is not visible) | nil | 8c owns its use |
| No family | everything else (`Upgrade_`, `Mode_`, `Res_`, `Slot_`, `Cos_Frame_/Kill_/Name_/Title_/Trail_`, `Class_`) | — | `Assets.Models[key]` | today | — |

`Prop_` is in Items so the keeper props can take kit art in a later slice and BotService's route can be proven. 8b files no prop unless its board adds them.

`Assets.Models.Cape_Voxel` starts with `Cape_` and so routes to Wearables. No site asks for it (buglist V15).

### 4. Templates and the boot copy

**Saved layout** (Edit only, written by the world chunks, never by run-time code):

```
ServerStorage.KitArt                (Folder)
  Wearables  (Folder)  <Cosmetics Id> Models    world/46a now (stand-ins), world/46 (Slice 10, real art)
  Items      (Folder)  Item_* / Bow_* / Prop_*  world/43 (8b)
  Chests     (Folder)  Chest_<CrateId> Models   world/44 (Slice 9)
  Armor      (Folder)  Armor_<Tier>             world/45 (8c); never replicated
  Fx         (Folder)  Fx_* templates           Slice 11's own chunk; copied to Assets.Fx.Cos
```

**`ServerScriptService.Server.Services.KitArt`** (new ModuleScript; mirror `src-mirror/ServerScriptService/Server/Services/KitArt.luau`). It requires Theme, KitAssets and Config through `ReplicatedStorage:WaitForChild("Shared")`.

```lua
--!strict
export type Report = { ran: boolean, families: { [string]: number }, skippedStandIns: number, ms: number }
KitArt.Init(): Report                -- asserts RunService:IsServer() and RunService:IsRunning(); once (a second call
                                     -- returns the first Report, as ClassGear.Init's `copied`)
KitArt.Armor(key: string): Instance? -- server only; KitAssets.Enabled() and ServerStorage.KitArt.Armor:FindFirstChild(key)
KitArt.Validate(root: Instance?, final: boolean?): ({ string }, number)  -- problems, stand-in count (section 5); pure
KitArt.Debug(): { [string]: any }    -- { ran, families, skippedStandIns, ms }
```

`Init`:
1. If not `KitAssets.Enabled()`: store and return `{ ran = false, families = {}, skippedStandIns = 0, ms = 0 }`. No folder is created, so with the switch off Assets is exactly as saved.
2. Read `source = ServerStorage.KitArt` and `assets = ReplicatedStorage.Assets`. No Assets is an error, caught by Main's pcall.
3. For each family row:
   - `from = source.<Source>`; if it is absent, skip.
   - `parent` = Assets, walked through `Target[1..n-1]`. No `Assets.Fx` means warn once and skip Fx.
   - Destroy any existing `parent.<Target[n]>` (a leftover).
   - `copy = from:Clone()`, `copy.Name = Target[n]`.
   - On a **non-Studio** server, destroy every template with `KitStandIn` and count it in `skippedStandIns` with one warn. A stand-in can never reach a live player even if a preflight missed one.
   - Count BaseParts into `families[Name]`, then `copy.Parent = parent`.
4. Armor is not a family row, so it is never copied.
5. Return the Report.

**Main** (`src-mirror/ServerScriptService/Server/Main.server.luau`). Insert before line 92 (`StatsService.Init()`), so the copy is in every joining client's first snapshot and exists before CosmeticService, LobbyService, ClassService or hub bots dress anyone:

```lua
-- Release 2 kit art (architecture-kit.md 8a): ServerStorage.KitArt copied to the replicated family folders before
-- anyone is dressed. Studio only until Release 2 (Theme.KitArt). A failure leaves every kit key on its fallback (wear
-- keys wear nothing) with one warning; FindFirstChild, so a missing module cannot stall the boot.
if Theme.KitArt.Enabled then
	local module = Services:FindFirstChild("KitArt")
	local ok, err = pcall(function()
		if module and module:IsA("ModuleScript") then
			(require(module) :: any).Init()
		end
	end)
	if not ok then
		warn("[Main] KitArt boot copy failed:", err)
	end
end
```

Also add "KitArt (kit art) ->" at the front of the header's boot-order line 10.

### 5. Template contracts (what every filing chunk produces)

**Every family:**
- a template's name is its kit key;
- every BasePart is Anchored, CanCollide, CanQuery and CanTouch false, Massless, CastShadow false;
- no LuaSourceContainer, JointInstance, WeldConstraint, Constraint, Light, ParticleEmitter, Fire, Smoke, Sparkles, Trail, Beam, Accessory or Tool anywhere under it. This is ClassGear's refused list plus Accessory and Tool. Attachments are allowed only where a family below names them.

**Items** (43, Slice 8b): a drop-in for today's `Assets.Models` template of the same key.
- One **BasePart** (MeshPart) named the key, in 41's frame (a half turn about Y, `PivotOffset = CFrame:Inverse()`), at the voxel's grip, pivot and thickness.
- `Bow_Stave` keeps Attachments `LimbTop`, `LimbBottom`, `Nock` and `ArrowRest`.
- Every Items site checks `IsA("BasePart")`. A glow part on an item needs a site change, which is 8b's.

**Chests** (44, Slice 9): a drop-in for `Assets.Models.Chest_<Id>`.
- A Model with BaseParts `Body`, `Lid` and `Lock` and Attachments `Hinge`, `Mouth` and `LockSeat` (the cutscene contract: `ChestCutscene.newChest` needs Body and Lid).

**Armor** (45, Slice 8c):
- 8a fixes the folder, the `Armor_<Tier>` names, server-only storage and the accessor. 8c fixes the shape.

**Wearables** (46, Slice 10; stand-ins 46a now). Every template has the same shape, real or stand-in, so code proven on stand-ins needs no change when the art lands:

| | Hat (`Head_<Name>`) | Cape (`Cape_<Name>`) | Outfit (`Outfit_<Class>_<Skin>`) |
|---|---|---|---|
| Root | Model named the Cosmetics Id; `PrimaryPart = Handle` | same | same |
| `Handle` | Part 0.2³, Transparency 1, at the seat, PivotOffset identity, attribute `AttachOffset = CFrame.new(Seats.Head)` | Part 0.2³, Transparency 1, at `seat * CapeJointC1:Inverse()` = (0, -1.5, 0) in the cape frame, `PivotOffset = CapeJointC1` (0, 1.5, 0) | Part 0.2³, Transparency 1, at the Torso's rest centre, PivotOffset identity |
| `model:GetPivot()` | the seat (head top) | the seat (the cape joint) | the Torso's rest centre |
| Visible parts, real art | `Shell` (mesh `<key>`), optional `Glow` (`<key>_Glow`, Neon), optional `Spin` (`<key>_Spin`) | `Collar` (`<key>`), `Row1`..`Row5` (`<key>_RowN`, attribute `KitHinge` = the manifest `hinged.rows[n].pivot`), optional `RowN_Glow` | `Torso`, `ArmL`, `ArmR`, `LegL`, `LegR` (`<group>_<Slot>`), optional `<Slot>_Glow`, laid out at rest (below) |
| Visible parts, stand-in | `Shell`: one box, the manifest `size` at `centre` | `Collar`: one box, the manifest `size` at `centre` | five boxes, each piece's `size` at its rest position plus `centre` |
| Per visible part | `KitPart = "Head"`, `KitOffset = Seats.Head` | `KitPart = "Torso"`, `KitOffset = Seats.Cape` | `KitPart` = the manifest `part` ("Torso", "Left Arm", ...), `KitOffset` = the manifest `offset` |
| Model attributes | `KitKey` (= Name), `KitFamily = "Wearables"`, `KitSlot` (Head, Cape or Outfit), `KitHidesHair` (manifest), `KitStandIn = true` on stand-ins only, `KitDigest` (manifest digest, real art only) | same | same |

- Outfit rest positions, relative to the Torso centre, from `Config.Character.Rig` (Config.luau:140, 153-158, PxStuds 0.1875): Torso (0, 0, 0), Left Arm (-1.125, 0, 0), Right Arm (1.125, 0, 0), Left Leg (-0.375, -2.25, 0), Right Leg (0.375, -2.25, 0).
- **Why the Handle.**
  - Hats: `attachModel` puts the Handle at `head.CFrame * AttachOffset` and welds every part to the head.
  - Capes: it puts the Handle at `torso.CFrame * CapeJointC0 * CapeJointC1:Inverse()`, hangs it on the `CapeJoint` Motor6D and welds the rest to it. The client's cape sway and `AnimationPlayer`'s CapeJoint lookup (`AnimationPlayer.luau:797`) keep working.
  - Cape rows and `Spin` stay rigid until Slice 10's `Shared.Wear` hinges and turns them.

`KitArt.Validate(root, final)` checks:
- `root.*` are Folders named a family Source or `Armor`;
- every template's name maps to its folder's family (`KitAssets.FamilyOf`; Armor: an `Armor_` prefix);
- Items templates are BaseParts, and Chests are Models with Body and Lid;
- Wearables follow the table above:
  - Name equals KitKey, and KitSlot agrees with the prefix;
  - the Handle is the PrimaryPart and invisible;
  - the hat AttachOffset equals `CFrame.new(Seats.Head)`, and the cape Handle PivotOffset equals `Config.Meta.Cosmetics.CapeJointC1` (±0.001);
  - every visible part has `KitPart` (a `Config.Character.Rig.Parts` name) and `KitOffset`;
  - each hat or cape part's KitOffset equals its Seat (±0.001);
  - each outfit slot appears exactly once;
- the flags and refused classes above.

It returns problems and the stand-in count. With `final`, there must be 0 stand-ins, and every visible non-Glow part is a MeshPart with a non-empty TextureID (the Release 2 preflight).

### 6. Before Slice 10's models exist: the stand-ins

- **What they are.** One template per wear group in the current manifests, in the exact Wearables shape:
  - rarity-coloured SmoothPlastic boxes, using Theme `RARITY_ROWS` Bottom (Common #B8B8B8, Uncommon #7FDC6A, Rare #5AA9FF, Epic #C07BFF, Legendary #FFB02E) and Mythic `Reveal.Rarities.Mythic.Glow` #FF5A8A;
  - `KitStandIn = true`.
  - They are obviously stand-ins: not voxel, not the old shapes, and not the board's W0A meshes, which would need an Import 3D.
- **Where they come from.**
  - `tools/kit/make_filing.py --family wear --standins` reads `art/kit/wear/{hats,capes,outfits}/wear-*-manifest.json` (not `round1/`).
  - It uses the `pieces[]` `key`, `kind`, `group`, `slot`, `part`, `offset`, `size`, `centre`, `rarity` and `hidesHair` fields and writes `world/46a_wear_standins.luau`.
  - The Game Master or luau-scripter runs it in Edit. It is idempotent.
- **Today's count:** 16 hats (5 W0B remakes, 11 W1), 14 capes (10 W0, 4 W1) and 8 outfits. That is 38 templates and 108 parts (hats and capes 2 parts each, outfits 6). Expected return on a fresh place: `made 38 refreshed 0 real 0 orphans 0 templates 38 parts 108`.
- **Key map** (manifest group → Cosmetics id):

  | Manifest group | Cosmetics id |
  |---|---|
  | `^W%d+[AB]?_Hat_(.+)$` | `Head_%1` |
  | `^W%d+_Cape_(.+)$` | `Cape_%1` |
  | `^W%d+_Outfit_(.+)$` | `Outfit_%1`, with pieces `<group>_<Slot>` becoming parts named `<Slot>` |

  - Retired groups (`W0A_*`, `W0B_Outfit_*`, as `make_wear.py is_retired`) are skipped.
  - The map yields the 5 live Head ids and the 7 live Cape ids, the Class Kits ids (`Head_ChampionHat`, `Cape_Champion` and the 8 `Outfit_<Class>_<Skin>`, e.g. `Outfit_Knight_SquiresGambeson`, all matching the Class Kits spec section 7) and Slice 10's new ids:
    - hats: `Head_PrismHalo`, `Head_AcornCap`, `Head_StrawSunHat`, `Head_Nightcap`, `Head_BoleteCap`, `Head_TrapperHat`, `Head_CaptainsTricorn`, `Head_StargazerHat`, `Head_AntlerCrown`, `Head_EmberLanternCrown`;
    - capes: `Cape_PlaidCloak`, `Cape_Thunder`, `Cape_Void`, `Cape_Patchwork`, `Cape_Banner`, `Cape_Frost`.
  - **Slice 10's Cosmetics rows must use these ids.** A different id means a renamed manifest group, never a lookup table.
  - The generator stops with exit code 2 and lists the problems when:
    - an id is over `Remote.IdMaxLength` 32;
    - two groups give one id;
    - a row's `voxel` disagrees with today's id: hats must have `voxel == id`, capes `voxel == "CapeMesh_" .. rest`;
    - a piece offset is not its Seat (outfits (0, 0, 0));
    - an outfit group lacks one of the five slots.
- **How the Studio build stays complete.**
  - Every Head and Cape row in MetaConfig today has a stand-in, and the Champion and outfit rows have theirs before Class Kits K1 or Slice 10 add the rows.
  - With the switch on in Studio:
    - every Locker, Index and Shop card for a hat or cape mounts its stand-in;
    - every worn hat and cape (players and hub bots) is the stand-in at the kit seat;
    - the cutscene's rising Head or Cape item is the stand-in;
    - C30 and C40 (worn cape, hat height, CapeJoint) still pass.
  - A row added later without a stand-in shows nothing in that slot and warns once in Studio. That is the dressing-room spec's "Model coming" state, and C130 Rows fails until 46a is re-run.
  - Studio stills taken before Slice 10 show boxes for hats and capes. That is expected and never ships: the Release 2 preflight runs `KitArt.Validate(final)`, and live `Init` refuses stand-ins.
- **Items, chests and effects** need no stand-in chunk: their voxel fallback is their stand-in. A `45a` armor stand-in is 8c's to decide (no armor is visible today).

### 7. The worn path under the switch (CosmeticService)

With the switch on, the existing calls run in this order:
1. `attachFiledHat` / `attachFiledCape` call `filedMesh`, now `KitAssets.Model`. That returns the Wearables **Model**, so `filedMesh`'s unchanged `IsA("BasePart")` check gives nil and the voxel path is never taken.
2. `attachModel` now takes its template from `KitAssets.Model(id)` for kit-only ids and wears it by its Handle.
3. If even that is nil (no kit template), a new guard returns before the plain-Part hat or cape.

So the switch on means kit only, and the switch off means byte-identical behaviour today. Slice 10 replaces this kit branch of `attachModel` and the `Theme.Voxel3D.Worn` reads with `Shared.Wear`.

### 8. Filing chunks: the contract for 43, 44, 45 and 46

**Generation:**
- **Generator:** `tools/kit/make_filing.py`, plain Python 3 (`python -I`, no Blender).
  - It reads only `art/kit/<family>/**/<family>-manifest.json` files and `art/kit/<family>/uploaded-<family>.json`.
  - It writes only `world/4N_*.luau`, LF line endings (`newline="\n"`), UTF-8 with no BOM.
  - It is deterministic, with sorted keys.
  - `--check` exits 1 if the chunk on disk differs from a fresh render.
  - It never touches make_wear.py, kitlib, art, uploads or the mirror.
- **8a builds:** the common emitter and the wear family (`--family wear --standins` now; `--file` once its inputs exist).
- **8b, 9 and 8c** each add one family function (Items, Chests, Armor) to the same file, not a new generator.
- **`--file` refuses** (exit code 2) until:
  - every mesh name in `pieces[].meshes` has a per-mesh box in a new manifest table `meshBoxes: { <mesh>: { size, centre } }` (centre in the seat frame). This is a requirement on make_wear.py, Slice 10's: Import 3D places meshes arbitrarily, 41 and 42 overwrite every CFrame from the manifest, and multi-mesh pieces need a box per mesh;
  - `uploaded-<family>.json` holds every sheet's id, recorded with this run's pixel sha1s (42's rule).

**Every generated real-art chunk `world/4N_file_<family>.luau`:**
1. Header: `GENERATED by tools/kit/make_filing.py from <manifests>: do not edit by hand`. It runs in Edit after File > Import 3D of the family FBX: Import Queue, Studio Default (Stud), factor 1, Merge Meshes off, No Rig.
2. `assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)`.
3. `SHEET_IDS` from `uploaded-<family>.json`. Any 0 means `error("<chunk>: preview only; ...")`.
4. Finds each imported MeshPart by mesh name wherever the importer put it: 42's `matchKey` over the same services, excluding `ServerStorage.KitArt`.
5. Builds or refreshes `ServerStorage.KitArt.<Source>.<kit key>` in its family's contract (section 5):
   - Size and CFrame come from the per-mesh box in the template frame, with 41's half turn.
   - It applies the flags, SmoothPlastic (Neon for `_Glow`), Color white, TextureID from the sheet, RenderFidelity Automatic and CollisionFidelity Box (each in a pcall), and removes any SurfaceAppearance.
   - It sets the attributes, including `KitDigest`.
6. Destroys a key's stand-in only when every mesh of that key was found. A key with any mesh missing keeps its stand-in and is listed as missing.
7. Removes import containers that hold no BasePart.
8. Writes only under `ServerStorage.KitArt`, never under ReplicatedStorage (the boot copy does that at run time).
9. Is idempotent and returns `filed <n>, missing <n> (<keys>), stand-ins left <n>, containers removed <n>, warnings: <...>`. For wear, expected after Slice 10's import: filed 38, missing 0, stand-ins left 0.

**Every stand-in chunk `world/4Na_<family>_standins.luau`:**
1. Idempotent: it refreshes rows that have `KitStandIn`, never touches a template without it (real art), and removes stand-ins whose key left the manifests (orphans).
2. Returns `made <n> refreshed <n> real <n> orphans <n> templates <n> parts <n>`.

**Verification chunk `world/48_kit_verify.luau`** (read-only, written by hand, Edit, no requires so the Edit module cache cannot mislead it):
- E1 SavedClean: the saved `ReplicatedStorage.Assets` has no `Items`, `Wearables` or `Chests` child, `Assets.Fx` has no `Cos`, and no instance under ReplicatedStorage or Workspace carries `KitFamily` or `KitStandIn`. Otherwise live clients would download templates whatever the switch says.
- E2 Switch: `Theme.Source` contains each of these lines exactly once: `local IS_STUDIO = game:GetService("RunService"):IsStudio()`, `local KIT_ART_ENABLED = IS_STUDIO` (at Release 2: `= true`, the chunk's `EXPECT_RELEASE2` flag), and `Enabled = KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED`.
- E3 Layout:
  - `ServerStorage.KitArt` children are a subset of {Items, Wearables, Chests, Fx, Armor};
  - `Wearables` holds the 46a key list (38 templates, 108 parts);
  - every template is a Model whose PrimaryPart is a part named `Handle`;
  - the stand-in count is reported; with `FINAL = true`, it must be 0.
- Each reading runs its control first on a detached fixture: a fixture Assets with a `Wearables` folder, a source string with `= true`, and a template with no Handle. Each control must be flagged.
- It returns JSON `{ E1, E2, E3, controls }`.

Add a "Release 2 kit art (8a)" section to `world/README.md` with the order: 46a, then 48. After each Slice 10 import: 46, then 48.

### 9. Contracts kept with the other Release 2 specs

- **Class Kits** (lines 548-552, A1-A4). "`KitAssets.Model` resolves the previews and icons. No voxel fallback with Polish on" now reads "with `KitAssets.Enabled()`".
  - `Outfit_*`, `Head_ChampionHat` and `Cape_Champion` keys, and their `Cos_` icon keys, route to Wearables with no fallback.
  - Their stand-ins exist from 46a before the rows do.
  - K1 may land before or after 8a. K2's previews call `KitAssets.Model` or `Icon3D.Mount`, never `Assets.Models`.
- **Dressing room (2a):**
  - its clone, stage and cards use `KitAssets.Model`;
  - "Model coming" means `KitAssets.Model` returned nil;
  - its rollback sentence ("Polish off returns the whole game to the voxel set") now names the KitArt switch.
- **Slice 10** owns:
  - the models and `meshBoxes`;
  - running 46;
  - `Shared.Wear` (replaces section 7's `attachModel` kit branch, hinges the cape rows, turns `Spin`, applies `KitHidesHair`);
  - the Outfit slot and its schema flag;
  - the atlas hat and cape cells and card framing (`BackOutPrefix` for capes that have no ModelKeys row).

## Script Modifications

**Site edits: ten resolver lines in eight files.** Each file also gains `local KitAssets = require(Shared:WaitForChild("KitAssets"))` at the line named. Mirror line numbers are Source lines; locate by string (KNOWN GOTCHAS).

| # | File (src-mirror/…) | Function | Old | New | Require after line |
|---|---|---|---|---|---|
| 1 | StarterPlayer/StarterPlayerScripts/Controllers/Icon3D.luau | `templateFor` (109-117) | 110-112: `local assets = ReplicatedStorage:FindFirstChild("Assets")` / `local models = assets and assets:FindFirstChild("Models")` / `local template = models and models:FindFirstChild(modelKey)` | `local template = KitAssets.Model(modelKey)` (113-116 unchanged) | 36 (`Items`) |
| 2 | ServerScriptService/Server/Services/InventoryService.luau | `voxelHeld` (106-131) | 112-117: `local assets = …` / `local models = …` / `local template = models and models:FindFirstChild(if stave then Config.Combat.Bow.StaveModel else "Item_" .. item.Id)` | `local template = KitAssets.Model(if stave then Config.Combat.Bow.StaveModel else "Item_" .. item.Id)` (StyLua may wrap it) | 21 (`Items`) |
| 3 | ServerScriptService/Server/Services/CosmeticService.luau | `filedMesh` (157-162) | 158-160: `local assets = …` / `local models = …` / `local template = models and models:FindFirstChild(name)` | `local template = KitAssets.Model(name)` | 29 (`CharacterRig`) |
| 4 | StarterPlayer/StarterPlayerScripts/Controllers/ChestCutscene.luau | `newChest` (372-386) | 373-374: `local models = assetsChild("Models")` / `local template = models and models:FindFirstChild("Chest_" .. crateId)` | `local template = KitAssets.Model("Chest_" .. crateId)` (the warn text at 376 unchanged) | 35 (`Config`) |
| 5 | ChestCutscene.luau | `itemTemplate` (406-426) | 420: `local template = models:FindFirstChild(key)` | `local template = KitAssets.Model(key)` (407-410 guard and 411-418 key list unchanged: Head, Cape and Outfit keys go kit-only, other slots' `Cos_<Id>` stay on Models) | (same file) |
| 6 | ChestCutscene.luau | `Preload` (1486-1527) | 1494: `local chest = models and models:FindFirstChild("Chest_" .. crateId)` and 1517: `local chest = models:FindFirstChild("Chest_" .. crateId)` | both `local chest = KitAssets.Model("Chest_" .. crateId)` (1492 and 1513 unchanged) | (same file) |
| 7 | StarterPlayer/StarterPlayerScripts/Controllers/RigPreview.luau | `AddProp` (125-152) | 126-128: `local assets = …` / `local models = …` / `local template = models and models:FindFirstChild(modelKey)` | `local template = KitAssets.Model(modelKey)`; header line 18 "an Assets.Models item" becomes "a KitAssets item" | 27 (`Config`) |
| 8 | ServerScriptService/Server/Services/BotService.luau | `AttachKeeperProps` (421-449) | 431: `local template = models:FindFirstChild(row.Prop)` | `local template = KitAssets.Model(row.Prop)` (425-429 guard unchanged; comment 420 "not in Assets.Models" becomes "with no template") | 29 (`CharacterRig`) |
| 9 | StarterPlayer/StarterPlayerScripts/Controllers/BowRig.luau | `Build` (94-130) | 95-98: `local assets = …` / `local models = …` / `local staveFile = models and models:FindFirstChild(BOW.StaveModel)` / `local arrowFile = models and models:FindFirstChild(BOW.ArrowModel)` | `local staveFile = KitAssets.Model(BOW.StaveModel)` / `local arrowFile = KitAssets.Model(BOW.ArrowModel)` | 28 (`Items`) |
| 10 | StarterPlayer/StarterPlayerScripts/Controllers/ArrowFlight.luau | `newArrow` (63-81) | 64-66: `local assets = …` / `local models = …` / `local file = models and models:FindFirstChild(BOW.ArrowModel)` | `local file = KitAssets.Model(BOW.ArrowModel)` | 25 (`Config`) |

**CosmeticService: two kit-only guards beyond the site line** (section 7):
- **Line 107** in `attachModel`:
  - old: `local template = slotFolder and slotFolder:FindFirstChild(id)`
  - new: `local template = if KitAssets.IsKitOnly(id) then KitAssets.Model(id) else slotFolder and slotFolder:FindFirstChild(id)`
- **Before line 206** in `attachCape` (`local cape = Instance.new("Part")`) and **before line 229** in `attachHead` (`local hat = Instance.new("Part")`), insert `if KitAssets.IsKitOnly(id) then return end`, with the comment "kit only: a missing kit template wears nothing (KitAssets warned)".
- **Header lines 9-10** gain "With Theme.KitArt on (Studio until Release 2), hat and cape are Assets.Wearables kit Models worn by their Handle; no voxel, saved or plain-part fallback".

**Every touched script:**

| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SH/Theme | 3 switches true; no IS_STUDIO | Section 1: 2 locals + the `KitArt` block | RunService | Theme requires nothing new. Deep-frozen. ModelKeys, Worn and Voxel3D are byte-identical |
| SH/KitAssets (NEW) | — | Section 2 | Theme | Off path = today's three FindFirstChild calls. `_` functions assert IsStudio |
| SV/Services/KitArt (NEW) | — | Section 4 | Theme, KitAssets, Config (Validate) | Init is safe to call twice; refuses Edit; never copies Armor; strips stand-ins on a non-Studio server |
| SV/Main | Boot order from StatsService | Section 4 block before line 92; header line 10 | Theme.KitArt | pcall + FindFirstChild: never stalls the boot |
| CTL/Icon3D | `templateFor` reads Assets.Models | Site 1 | KitAssets | `KindOf` and `newModel` follow. A missing wear template gives no viewport, and the host keeps its image |
| SV/InventoryService | `voxelHeld` reads Assets.Models | Site 2 | KitAssets | Items fall back, so identical until 8b |
| SV/CosmeticService | voxel `filedMesh`, saved models, plain parts | Site 3 + the two guards | KitAssets | `DressBotLook` follows. Hub bots wear stand-ins in Studio |
| CTL/ChestCutscene | 4 Models reads | Sites 4-6 | KitAssets | Chests fall back. Head, Cape and Outfit rising items are kit-only; a nil gives `iconCard` (as today for rows without a model) |
| CTL/RigPreview | `AddProp` reads Models | Site 7 | KitAssets | Class portrait props fall back |
| SV/BotService | keeper props from Models | Site 8 | KitAssets | `Prop_` falls back |
| CTL/BowRig | stave and arrow from Models | Site 9 | KitAssets | Both lines move together, so the Scale stays coherent |
| CTL/ArrowFlight | arrow from Models | Site 10 | KitAssets | Polish-only module, as before |
| VT/KitArtHarness (NEW) | — | C130 part 1 (section Checks) and `c114Kit` | KitAssets, KitArt, CosmeticService, InventoryService, BotService, StatsService._Test, BotHarness.Extend, Net (existing Combat_ArrowShot and Combat_ArrowHit) | Studio only, run-time probes only; `t130End` removes every probe |
| VT/MetaHarness | loads GearHarness last (4166-4169) | After it: `local kitArt = script.Parent:FindFirstChild("KitArtHarness")`, and if it is a ModuleScript, `(require(kitArt) :: any).Init({ Evidence = clientEvidence, Mark = mark })`; header line 18 names it | — | Loaded with the switch on or off |
| VT/GearHarness | C125 Hat real path: `worn:IsA("BasePart")`, pivot vs `WORN_HEAD[REAL_HAT]` (941-942) | `local seat = if KitAssets.Enabled() then CFrame.new(Theme.KitArt.Seats.Head) else WORN_HEAD[REAL_HAT]`; accept `worn:IsA("Model")`; compare `worn:GetPivot()` with `head.CFrame * seat`. Plus the require | KitAssets | The `plantHat` fixture (753-775) still plants voxel copies on a scratch rig: it tests ClassGear's HatSkips by name, never a player |
| CTL/CutsceneProbe | C125 readings | New ids `C130Client`, `C130ArrowArm`, `C130ArrowRead` and `C130Worn` in `run` (1916-2068), and a header block | KitAssets, Icon3D, RigPreview, BowRig, ChestCutscene, CharacterRig | Client-local probes only, removed before returning |
| tools/kit/make_filing.py (NEW) | — | Section 8 | manifests | Offline |
| world/46a_wear_standins.luau (generated), world/48_kit_verify.luau (new), world/README.md | — | Sections 6 and 8 | — | Edit only |

**Not edited:** StatsService (S2 byte-identical), MetaConfig, Config, Net, ReceiptService, CrateService, ClassGear, ClassService, `Theme.Voxel3D.*`, the UI chunks.

## Data Flow

- **Remotes:** none new, changed or removed. Every lookup is local, and the client decides nothing that reaches the server.
- **Server → client:** nothing new. In Studio only, the harness command `t130Arrow` fires the **existing** `Combat_ArrowShot` (id 990001, shooter nil, origin = the player's head + (0, 20, 0), velocity (0, 40, 0)) and then `Combat_ArrowHit` (990001, the same origin, false) to the one test client. This is the real path an echoed shot takes into `ArrowFlight.onShot`.
- **Player data:** none. Schema v3 holds. The harness grants `Head_Beanie` and `Cape_Red` to the Studio profile only (the Studio store, as C40 and C125 do).

## Config (new rows only)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Theme.KitArt.Enabled | boolean | `KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED`, where `KIT_ART_ENABLED = IS_STUDIO` | KitAssets.Enabled (only) | the switch; false live until Release 2 |
| Theme.KitArt.AssetsFolder / FallbackFolder / SourceFolder / ArmorSource | string | "Assets" / "Models" / "KitArt" / "Armor" | KitAssets, KitArt, 46a, 48 | the folders named once |
| Theme.KitArt.Families | rows | section 2 (Wearables kit-only; Items, Chests, Fx fall back) | KitAssets, KitArt, harness | new content is a prefix row |
| Theme.KitArt.WearSlots | set | Head, Cape, Outfit | harness Rows, KitArt.Validate | which Cosmetics slots must resolve |
| Theme.KitArt.Seats | Vector3s | Head (0, 0.75, 0); Cape (0, 1.125, 0.47) | KitArt.Validate, GearHarness, make_filing.py | the kit frame |
| Theme.KitArt.HandleName / HandleSize | string / number | "Handle" / 0.2 | KitArt.Validate, 46a, 46 | the existing `attachModel` name |
| Theme.KitArt.Attributes | names | KitKey, KitFamily, KitSlot, KitStandIn, KitDigest, KitHidesHair, KitPart, KitOffset, KitHinge | everything here | one spelling. "KitArt" is not used as an attribute: the town art pass and ArenaDecor already use that name |

## Existing System Interactions

- **Live (switch off):**
  - every site runs today's three `FindFirstChild` calls;
  - `KitArt.Init` is never required (Main's `if`);
  - no family folder exists;
  - `CosmeticService`'s guards are false (`IsKitOnly` is false);
  - `ServerStorage.KitArt` ships inert in any publish before Release 2 (server-side, unread, about 108 small parts).
- **CosmeticService, players and hub bots:**
  - kit hats and capes are Models named `Cosmetic_Head` and `Cosmetic_Cape`;
  - `clearWorn` removes them by name;
  - the `CapeJoint` Motor6D sits on the Handle, so C30 and C40's "cape joint" pass;
  - C40's hat height reads the Handle at head-top +0.75, inside [0.5, 1.5 + 0.75].
- **ClassGear:** the hat is a child named HatName, so `HatSkips` works unchanged. Gear and kit never share a name.
- **CharacterSkin:** hides hair under any `Cosmetic_Head`, as today. Per-hat `KitHidesHair` waits for Slice 10.
- **MetaUI Locker:** `watchLook` reacts to `Cosmetic_Head` by name; cards mount through Icon3D; the "Seen by others" copy carries the kit pieces.
- **Icon3D:**
  - Model templates frame by bounding box (`placeModel` 461-475); the invisible Handle sits inside every box;
  - new capes without a ModelKeys row show their inside until Slice 10 re-tunes `BackOutPrefix` (LOW);
  - low-end devices keep today's atlas cells until Slice 10 re-renders them.
- **ChestCutscene:**
  - `fitItem` sizes Models by box;
  - C50's honesty is untouched: nothing before LidOpen depends on the item;
  - `FaceDegrees` for kit capes is checked in Slice 10's C50/C51 re-run.
- **TrainingProbe.startReveal (769-775) and CutsceneProbe.fallbackRun (383-389):** they force the 2D reveal by renaming `Assets.Models.Chest_<Id>`. That stays valid while Chests fall back. **Slice 9 must change both to rename `KitAssets.Model("Chest_" .. id)`**, or the 2D control stops failing (MEDIUM, routed to Slice 9).
- **BotHarness C127 (network ownership):** kit pieces are welded into the character assembly, as voxel hats are. Re-run it.
- **HubDress, MapTown, ArenaDecor:** they use the attribute "KitArt" in their own trees. `ServerStorage.KitArt` is a folder name in another service, and no scan crosses it.
- **Class Kits K1 and K2, 2a, Slice 10:** section 9.
- **Slices 8b, 9 and 8c:** they file into their folders, extend `make_filing.py`, and flip their family's `Fallback` when complete.
- **StatsService, ReceiptService, PolicyGate, CrateService, IndexService:** untouched. No receipt, roll or index path reads a template.

## Checks: C130 part 1 (KitArtHarness, `ServerStorage.VoxelTest` attribute `KitArtMarks`, 8 marks)

The plan gives C130 to 8b's items. 8a proves the foundation marks now; 8b extends C130 with its own item marks and attribute.

Each mark runs its control inside the mark and passes only if the control failed and the real path passed. Evidence reads `controls=<n>/8 failed as expected`. Client readings reach the server through `clientEvidence`, as C125 does.

| Mark | Side | Play or Edit | Passes when | Control (must fail first) |
|---|---|---|---|---|
| Rows | server | play (pure; no player needed) | `KitAssets.ValidateRows(Theme.KitArt)` is empty, and the census holds:<ul><li>every `Meta.Cosmetics.List` row with a `WearSlots` slot maps `Id` and `"Cos_" .. Id` to Wearables with kit key = Id;</li><li>every Items row (tables with `Kind`) maps `"Item_" .. id`, `Bow.StaveModel`, `Bow.ArrowModel` and every `Meta.Hub.KeeperProps` Prop to Items;</li><li>every `Meta.Crates.Order` id maps `"Chest_" .. id` to Chests;</li><li>every `Theme.Voxel3D.ModelKeys` value of a `Cos_Head_`/`Cos_Cape_` key maps to Wearables with kit key = that key minus `Cos_`;</li><li>no `Assets.Models` child maps to Wearables unless it starts with `Head_`, `CapeMesh_` or `Cape_`</li></ul> | The same validator and census on a rows copy with `{ From = "Item_", To = "Item_" }` added to Wearables: every Item key is flagged |
| Rollback | server and client | play (client half needs a client) | With `KitAssets._SetEnabled(false)`, for every key in the census (all `Assets.Models` child names, `Cos_` + every Cosmetics Id, `Item_` + every item, `Chest_` + every crate, the bow and prop keys), `rawequal(KitAssets.Model(k), Assets.Models:FindFirstChild(k))` on the server and on the client. `Theme.KitArt.Enabled == (RunService:IsStudio() and Theme.Polish.Enabled and Theme.Voxel3D.Enabled)`. Override restored with nil | The same identity with the switch on (`_SetEnabled(nil)`) must differ on at least every Head and Cape key |
| Families | server | play (pure, on a fixture tree in `ServerStorage.VoxelTest`) | `_Resolve` on fixture `Models {Item_A, Head_A, Head_C, CapeMesh_A, Cape_A (Model), Chest_A, Upgrade_A, Cos_Title_A}`, `Items {Item_A}`, `Wearables {Head_A, Cape_A, Outfit_A}`, `Chests {}`, `Fx {Cos {Fx_A}}`. On: Item_A → Items; Item_B → nil; Chest_A → Models (fallback); Head_A and Cos_Head_A → Wearables.Head_A; CapeMesh_A, Cape_A and Cos_Cape_A → Wearables.Cape_A; Outfit_A and Cos_Outfit_A → Wearables.Outfit_A; **Head_C → nil (never Models.Head_C)**; Upgrade_A and Cos_Title_A → Models; Fx_A → Fx.Cos.Fx_A. Off: each key → `Models[key]` or nil | A rows copy with Wearables `Fallback = true`: Head_C returns Models.Head_C |
| Boot | server and client | play | `KitArt.Debug().ran`; `families.Wearables` equals the BasePart count of `ServerStorage.KitArt.Wearables` (108 at today's 46a); `Assets.Wearables` child names equal the source's, each a different instance; `Items`, `Chests` and `Fx.Cos` exist only if their source does; `KitArt.Init()` again returns the same Report table; the client's `C130Client` names equal the server's; `skippedStandIns == 0` in Studio | The same comparison against the source after the harness adds a temporary Part `KitArtControl` to `ServerStorage.KitArt.Wearables` must report the mismatch (removed after) |
| Sites | server and client | play | All 10 functions read through the resolver, proven by probes (run-time clones of the voxel template with attribute `KitProbe = true`):<ul><li>server, in a harness Bed Wars start (as `t125Match`): `Assets.Items.Item_WoodSword` probe, `InventoryService.Give` + `SelectItem` + `RefreshHeld`, then `HeldItem` has KitProbe; the same for `Gun` with a `Bow_Stave` probe;</li><li>server: `BotService.AttachKeeperProps` on a scratch `CharacterRig.Build()` with `AnimIdle` = a KeeperProps key holding `Prop_Hammer`, and an Items probe: the prop has KitProbe;</li><li>server: after the real Locker equips, `Cosmetic_Head` is a Model with `KitKey = "Head_Beanie"` and `Cosmetic_Cape` a Model with `KitKey = "Cape_Red"`;</li><li>client (`C130Client`, client-local probes): `Icon3D.Mount(scratch host, "Item_WoodSword")` mounts a KitProbe model, and `"Cos_Head_Beanie"` and `"Cos_Cape_Red"` mount KitKey models; `RigPreview.AddProp(scratch rig, "Item_WoodSword")` gives a KitProbe `ClassProp`; `BowRig.Build(clone of Models.Bow_Stave)` with probes `Bow_Stave` (Size ×2) and `Bow_Arrow`: `ArrowFile` has KitProbe and `Scale == 0.5`; `Assets.Chests.Chest_Wood` probe + a Hold preview (Wood, the row's rarity, itemId `Head_Beanie`, then `Cape_Red`) seeked to `Theme.Cutscene.Times.ItemLand + 0.1`: the stage chest has KitProbe and `CutsceneItem` carries KitKey Head_Beanie, then Cape_Red; after destroying `CurrentCamera.CutsceneWarm`, `ChestCutscene.Preload()` rebuilds it with a KitProbe `Chest_Wood` (rebuilt again without the probe after);</li><li>client (`C130ArrowArm`, then server `t130Arrow`, then `C130ArrowRead`): the first `Workspace.ArrowFlights.FlyingArrow` has KitProbe</li></ul> | With `_SetEnabled(false)`: the Inventory reading's HeldItem lacks KitProbe (server), and the Icon3D Item mount lacks it (client) |
| WearOnly | server and client | play | Switch on:<ul><li>every WearSlots Cosmetics row's `KitAssets.Model(id)` is a descendant of `Assets.Wearables`, never of Models;</li><li>the player's and every hub bot's worn `Cosmetic_Head` and `Cosmetic_Cape` are Models with KitKey equal to the equipped id, and no worn BasePart is named an `Assets.Models` Head_ or CapeMesh_ template;</li><li>hidden template: the harness renames `Assets.Wearables.Head_Beanie` to `Head_Beanie_Hidden` and re-equips. The character then has **no** `Cosmetic_Head` (no plain Part of `FallbackHatSize`, no `ServerStorage.Cosmetics` copy), and `KitAssets.Debug().warned` lists Head_Beanie. Rename back and re-equip: the hat returns;</li><li>client (`C130Client`, `C130Worn`): mounted Locker `ItemCard_Cape_*` viewports hold KitKey models; `Icon3D.Mount(host, "Cos_Head_Beanie")` returns false while the client renames its replicated template locally (restored after); the local character's worn pieces carry KitKey</li></ul> | `_SetEnabled(false)` and a re-equip: `Cosmetic_Head` is the voxel MeshPart with no KitKey, so the kit-only assertion fails. Then restore and re-equip |
| ServerOnly | server and client (plus Edit E1) | play | Client: `#ServerStorage:GetChildren() == 0`; no instance under ReplicatedStorage with `KitFamily = "Armor"`; no `Assets.Armor`. Server: `KitArt.Debug().families` has no Armor; `KitArt.Armor("Armor_Iron")` returns nil without error; `ReplicatedStorage.Assets` has only the expected family children | The client detector on a client-local fixture folder holding a `KitFamily = "Armor"` Part must report 1 |
| Templates | server | play (pure) | `KitArt.Validate(ServerStorage.KitArt, false)` is empty; the stand-in count is reported (38 today); every WearSlots Cosmetics row has a template in the source and in the copy | `Validate` on a detached clone of `Head_Beanie` with a `Weld` added and the Handle removed: at least 2 problems |

**Edit-only readings** (`world/48_kit_verify.luau`; roblox-playtester Tests 1 and 6 and every release preflight): E1 SavedClean, E2 Switch, E3 Layout (section 8). At the Release 2 preflight, run it with `FINAL = true` and `EXPECT_RELEASE2 = true`.

**Needs a play session:** all eight marks report from the harness in one session. Boot, Sites, WearOnly, and the client halves of Rollback and ServerOnly cannot run without a server and a client. Rows, Families and Templates are pure and could run on an empty server, but they report in the same session so `KitArtMarks` counts once.

**Updates to existing checks:**
- **C125 Hat** real path (GearHarness 941-942, Script Modifications).
- **`c114Kit`** (new handler in KitArtHarness; exists with the switch on or off). With Polish off it expects: `KitAssets.Enabled()` false; `KitArt.Debug().ran` false; no Items, Wearables, Chests or Fx.Cos at run time; the Rollback identity over the census; no worn Model with KitKey in Workspace. With the switch on it reports the on state with pass false, as `c114Gear` does. It runs at the next release preflight's Polish-off boot.
- **Regression set** (same session as C130): C30, C40, C50, C51, C52, C53, C62, C81, C87, C89, C125 (all 9), C127, and `c114Gear`'s on-state reading. No other literal changes: C40's Index total stays 44, since 8a adds no row.

## Build Order (luau-scripter; one writer under the DevPlayLock)

0. **Preconditions:**
   - no game running on Aiden's PC;
   - Studio drawing (Client RenderStepped > 0);
   - the DevPlayLock claimed;
   - `list_roblox_studios` re-listed (Team Create drops change the id);
   - the Source hash of each of the 14 scripts to modify matches the mirror before any write.
1. **Offline:** write `tools/kit/make_filing.py`, run `--family wear --standins`, then `--check` (exit 0). Commit both.
2. **Theme:** two inserts (section 1). Read back by `.Source` (the Edit VM caches modules) and check the last 10 lines and the `--!strict` header.
3. **`Shared.KitAssets`:** new ModuleScript.
4. **`Services.KitArt`:** new ModuleScript; then the Main block.
5. **The ten site lines**, one file at a time, each read back; then CosmeticService's two guards and header.
6. **Edit:** run `world/46a_wear_standins.luau`. Expect `made 38 refreshed 0 real 0 orphans 0 templates 38 parts 108`. Run `world/48_kit_verify.luau`: E1-E3 pass, 3 controls flagged.
7. **Harness:** `KitArtHarness` (new), the MetaHarness load, the CutsceneProbe readings, the GearHarness amendment and `c114Kit`.
8. **Play session:** the walkthrough below, C130 `KitArtMarks` 8, the regression set, and a console free of `[KitArt]`/`[KitAssets]` lines at boot. Stop play.
9. **Handoff:** report, then the Game Master's steps:
   - mirror + `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/voxelwars` (S2 clean: StatsService byte-identical);
   - luau-reviewer;
   - roblox-playtester Tests 1-8;
   - computer-player walkthrough;
   - commit and push;
   - Studio save (Aiden).

## Part Budget impact

| Where | Parts | Notes |
|---|---|---|
| Workspace.Map | 0 | 2,011 stays 2,011 |
| ServerStorage.KitArt.Wearables (saved) | +108 | 38 stand-in templates; replaced by real art at 46 (Slice 10's own budget) |
| ReplicatedStorage.Assets.Wearables (run time, Studio only until Release 2) | +108 | the boot copy; not in Workspace |
| Worn, per character with a hat and a cape (Studio) | +2 | the invisible Handles; a stand-in hat or cape is 1 box, where the voxel hat was 1 MeshPart |
| Texture memory | 0 | stand-ins carry no texture |

Total new Workspace parts: 0 of 5,000; reserve unchanged.

## PLAY-TEST WALKTHROUGH

**Goal:** prove in a real play session that every template lookup goes through `KitAssets`. With the switch on, the hat and cape you equip and see are Wearables kit templates (stand-ins today), never voxel. With the switch off, everything is exactly today's, and nothing server-only reaches the client.

**Proof:** `ServerStorage.VoxelTest` attribute `KitArtMarks` expected 8, and `check { id = "C130" }` pass true with evidence `controls=8/8 failed as expected`, within 10 seconds of step 13. Read it with execute_luau, datamodel "Server": `return game:GetService("ServerStorage").VoxelTest:GetAttribute("KitArtMarks")`.

**Controls:**
- E on a station's ProximityPrompt (the HubStation-tagged part whose attribute `Station = "Locker"`);
- left click on PlayerGui GuiButton paths (user_mouse_input with instance_path; find them with scripts/ClientUiQuery.luau);
- Q or Backspace closes a panel.
- Harness commands: Server chunk `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<cmd>", { … }))`.
- Probe readings: Client chunk `return game.Players.LocalPlayer.PlayerScripts.Controllers.CutsceneProbe.Run:Invoke("<id>")`, then Server `call:Invoke("clientEvidence", { id = "<id>", json = <that string> })`.

**Hazards per zone:** Workspace.Map (the hub town): none. The hub has no combat, and falling off the island respawns you at the terrace; dying here is not expected. The harness Bed Wars start inside `t130Server` is a scripted idle match; dying there is not expected either.

**Preconditions:**
- no game running on Aiden's PC;
- Studio drawing;
- the DevPlayLock claimed;
- 8a built;
- `world/46a` and `world/48` run in Edit (48 passing);
- Studio in Edit before step 1.

**Steps:**
1. Start play (`start_stop_play`, is_start true). At the spawn terrace, expect player attribute `ProfileLoaded` true within 30 s. Expect no `[KitArt]` or `[KitAssets]` line in `get_console_output`.
2. Server: `t130Begin`. Expect:
   - `{ ok = true, enabled = true, theme = true }`;
   - `boot.ran = true` and `boot.families.Wearables` = 108 (the BasePart count of `ServerStorage.KitArt.Wearables`).
   - It grants `Head_Beanie` and `Cape_Red` and remembers the equipped Head and Cape.
3. Navigate to the HubStation with `Station = "Locker"` and press E. Expect `PlayerGui.HubPanels.LockerPanel.Visible` true.
4. Click LockerPanel's `HeadTab`, then `HeadSections.HatChip`, then `ItemGrid.ItemCard_Head_Beanie`. Within 2 s, expect:
   - player attribute `Cos_Head` = "Head_Beanie";
   - on the Server, `workspace.<player>.Cosmetic_Head` is a **Model** with attributes `KitKey = "Head_Beanie"` and `KitStandIn = true`.
5. Wait 0.4 s. Click `CapeTab`, then `ItemGrid.ItemCard_Cape_Red`. Within 2 s, expect:
   - `Cos_Cape` = "Cape_Red";
   - `Cosmetic_Cape` is a Model with `KitKey = "Cape_Red"`;
   - a `CapeJoint` Motor6D under it whose Part0 is the character's `Torso`.
6. With the Locker still open, Client: `C130Client`. Send it as `clientEvidence { id = "C130Client" }`. Expect the probe's JSON to include `enabled = true`, `sites.bowScale = 0.5` and `wear.hiddenMount = false`.
7. Press Q. Expect LockerPanel hidden.
8. Client: `C130ArrowArm` (expect `armed = true`). Server: `t130Arrow` (expect `ok = true`). Client: `C130ArrowRead` (expect `seen = true`, `probe = true`). Send it as `clientEvidence { id = "C130ArrowRead" }` (the id KitArtHarness reads; "C130Arrow" leaves Sites at "arrow none", roblox-playtester-s12-reruns.md #2).
9. Server: `t130Server`. This runs Rows, Families, Templates, Boot, Rollback, Sites, WearOnly and ServerOnly, including the harness Bed Wars start and stop. Expect `{ ok = true }` within 60 s, and the player back in the hub with `Cosmetic_Head` restored.
10. Client: `C130Worn`. Send it as `clientEvidence { id = "C130Worn" }`. Expect head and cape `kitKey` set, and `bots.kit == bots.worn`.
11. Server: `t130Tally`. Expect `marks = 8, of = 8`.
12. Server: `c114Kit { start = false }`. Expect `polish = true, pass = false` (the on state, as `c114Gear` reports with Polish on).
13. Server: `check { id = "C130" }`. Expect pass true, evidence `KitArtMarks 8 of 8` and `controls=8/8 failed as expected`.
14. Server: `t130End`. Expect:
    - `ok = true`;
    - equipped Head and Cape restored;
    - `probesLeft = 0` (no instance with `KitProbe` in ReplicatedStorage or Workspace).
15. Stop play (`start_stop_play`, is_start false). Expect `get_studio_state` shows Edit.

**Abort if:**
- `ReplicatedStorage.Shared.KitAssets` or `ServerScriptService.Server.Services.KitArt` is missing;
- `ServerStorage.KitArt.Wearables` is missing or empty (46a not run);
- `ReplicatedStorage.Assets.Wearables` exists in Edit before step 1 (a saved copy: E1 should have caught it);
- `t130Begin` returns `enabled = false` in Studio;
- any purchase prompt appears;
- the console shows `[Main] KitArt boot copy failed`;
- schema-guard reports S2.

## Risk Areas

- **HIGH if missed: a saved family folder in ReplicatedStorage.**
  - Risk: it would ship templates to every live client whatever the switch says.
  - Mitigation: `KitArt.Init` is the only writer and refuses Edit; filing chunks write only ServerStorage; E1 runs at every preflight.
- **MEDIUM: live behaviour change.**
  - Risk: a mistake in the off path would reach live players.
  - Mitigation: the off path is today's three FindFirstChild calls in one function, proven by the Rollback identity on both sides and read in the source by E2. Main's block and `CosmeticService`'s guards are inert while the switch is off.
- **MEDIUM: the live-parity boot at the next publish preflight.**
  - With `KIT_ART_ENABLED = IS_STUDIO`, a Studio session is always kit-on, so live-parity needs a one-line `KIT_ART_ENABLED = false -- TEMP` in Theme beside the C114 flips, restored byte-identical.
  - That temporary Theme edit needs Aiden's OK, as C114's did; the Game Master asks at that preflight.
- **MEDIUM, routed to Slice 9: TrainingProbe and CutsceneProbe hide only `Assets.Models.Chest_<Id>`.** Section Existing System Interactions.
- **MEDIUM: Studio looks before Slice 10.**
  - Hats and capes are rarity-coloured boxes in Studio, including hub bots.
  - Any still or demo for Aiden before Slice 10 must say so. Never ship: `KitArt.Validate(final)` at the Release 2 preflight, and live `Init` strips stand-ins.
- **LOW: worn stand-ins are rigid.** Cape rows don't sway apart and halos don't spin until `Shared.Wear` (Slice 10). The cape still sways as one piece on its CapeJoint.
- **LOW: the plan says nine sites, the list names ten.** All ten are routed. Three Studio fixtures (GearHarness `plantHat`, CutsceneProbe `fallbackRun`, TrainingProbe `startReveal`) read Assets.Models on purpose.
- **LOW: `Cape_Voxel`** routes to Wearables and resolves nil when on. Nothing reads it (V15).
- **LOW: harness probes.** They are run-time only and planted under `IsRunning`; `t130End` asserts 0 left. A stopped session discards them anyway.
- **LOW: name overlap.** The "KitArt" attribute is used by the town art pass and ArenaDecor. The folder and module are in other services, and template attributes use `Kit*` names, never "KitArt".
- **LOW: manifests still in progress.** The 38 count can change. Regenerate 46a and re-run it whenever a wear manifest changes; `--check` and C130 Rows catch a stale chunk.
- **Session hygiene:**
  - no play session while a game runs;
  - a Team Create drop can lose the last edits: re-list the studio_id and re-check hashes;
  - MetaConfig is not touched, so 8a never queues behind M1's MetaConfig edits.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Save the VoxelWars place once 8a passes review and its play proof (the new KitAssets, KitArt and KitArtHarness scripts, the ten one-line lookups, and the 38 stand-in templates in ServerStorage.KitArt.Wearables); live players see none of it until Release 2's publish turns Theme.KitArt on", "since": "2026-11-11" }

ARCHITECTURE COMPLETE