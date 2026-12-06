# VOXELWARS DRESSING ROOM — Architecture Document
Cycle: VoxelWars Release 2 "Wardrobe", build step 2a, the dressing room (TYPE C feature spec) | Studio: not provided (no Studio calls this run; code truth is the mirror, 134 scripts, equal to Studio at commit 72fd7788) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-2a.md
Architecture: T-Interactive/games/voxelwars/architecture.md plus architecture-kit.md (8a, built), architecture-hub.md, architecture-fidelity.md, architecture-town.md (code truth: T-Interactive/games/voxelwars/src-mirror/) | Task: TYPE C. Turn Aiden's approved and locked dressing-room experience spec into the code contract luau-scripter (and any other builder assigned) builds from, against the code as it is today. The Game Master files this document as T-Interactive/games/voxelwars/architecture-wardrobe.md.
Task type: C-HYBRID | Genre: VoxelWars (existing game: block-building PvP minigames hub: Bed Wars, Sky Wars, Duels, TNT, Spleef, Murder Mystery; classes, chests, Locker)
Feature: Slice 2a, Juniper's Dressing Room: a client-only stage that replaces the Locker's "Seen by others" viewport. It covers try-on before wear, a paced Wear all, the phone bottom sheet, Shared.Wear (2a part), Shared.NameTag, the room's `Source` line, and an empty `WardrobeOffer` for K2.
Kits: T-Interactive/kits/README.md (read) | Content label target (prompt): 16+ declared (live label Mild; keep it)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06, as 8a carried it). 2a changes no loop, no store metadata and no place structure. The stage is a client-only model in ReplicatedStorage, not a place zone, so no new check was run. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: 16+ declared (live label Mild; 2a adds no content, no product, no descriptor and no text input)
KITS USED: none (README and kit-hazards.md read: petsim does not fit; "KitAssets"/"KitArt" are this game's Blender art program, not a T-Interactive kit)
PART BUDGET: 0 Workspace.Map parts (hard limit 5000; actual before this cycle: Workspace.Map 2,011 in Edit). Outside the map: ReplicatedStorage.Assets.Wardrobe, target 200 parts (cap 300, the Vault's). It goes under the camera only while the room is open, plus one clone of about 20 parts and its worn pieces.

**What I read:**
- luau-notes;
- the locked board report and spec, sections 0-17 and issues #1-#11, plus wardrobe-board/README.md, index.html ("How it works") and render/stage.py room_a and shots (the coordinates below come from it);
- plan 2a/2e;
- architecture-kit.md in full;
- roblox-architect-class-kits.md sections 5, 7, 8, Script Modifications, Data Flow, C150 and the walkthrough;
- the A1-A4 amendments;
- the experience-designer-phone-look.md CROWDING BUDGET;
- in the mirror:
  - CosmeticService, RigPreview, KitAssets, KitArtHarness (header, tally, commands, Init) and KitHarness header;
  - Theme 1-50 and 695-1345 (KitArt, Voxel3D, Cutscene, Kit, Touch, Phone), Theme.Motion;
  - MetaUI 1-1000 and 1288-2055;
  - ChestCutscene (stage, wipe, begin, Stop, Preload);
  - HubLighting in full, UIKit (IsPhone, OpenPanel/ClosePanel, ApplyPhoneRows, WatchPhone, _SetTouch/_SetPhone), PhoneLayout, ClientMain;
  - AnimationPlayer (updateBase, applyCape, AttachPreview, Play, airClip), Stance and InteriorFade's CutsceneHidden handling, AudioMusic duck;
  - Rewards startReveal, Sfx, CrateService.Pool/PickItem, RateLimiter, MetaConfig (Slots, Cosmetics rows incl. K1's Outfit and Champion rows, LockerTabs/Hints, NameTag, Crates, Products, ClassKits, Offers, Remote.Gaps, Audio), Config (Character.Rig, Anim cape rows, DuckLevel), ClassGear header;
  - CutsceneProbe Locker readers, MetaHarness loader;
- world/40_vault.luau header, world/49 WorldKit rows (sizes), ui/00, ui/02, ui/04 and ui/12 (the LockerPanel tree), ui/99 header;
- state.json (asks 40-46, next_planned R2-*).

## Overview

When the room is on, opening the Locker (Juniper's counter E, the Locker tile, or phone Menu → Locker) cuts through a Locker-orange stud wipe to a far-off, fully enclosed stage:
- a clone of you stands on a velvet turntable, wearing everything through `Shared.Wear`, with its name tag built by `Shared.NameTag`;
- the Locker list sits on the right on desktop and becomes a bottom sheet on phones;
- a tap tries an item on the clone only; **Wear** sends today's `Locker_Equip`; **Wear all** pages through owned try-ons past the remote gap;
- every exit restores the town camera exactly.

Decisions in this document:
1. **The switch is a new Theme row, `Theme.Wardrobe.Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED`, with `local WARDROBE_ENABLED = IS_STUDIO`.**
   - The room needs kit art: worn pieces are kit-only (Aiden: no voxel hats).
   - It needs the polish pack for clips, ClassGear and the stage-away attribute.
   - A row of its own gives a room-only rollback and a Studio override that does not turn kit art off.
   - With it false, MetaUI never requires the room, and every 2a line in MetaUI sits behind `if Wardrobe ...` (the proof is in section 1).
2. **No new remote, no schema change.** `Locker_Equip` is unchanged. Wear all is a client queue. StatsService stays byte-identical, and `Equipped.Outfit` is not written, because Outfit is not in `Meta.Slots`.
3. **Shared.Wear takes over 8a's kit branch of CosmeticService.** The server and the clone use the same seat math. With the switch off, CosmeticService runs exactly its pre-8a code (8a's two guards were inert there, and the move removes them).
4. **The room reuses the cutscene's "camera away" attribute** (`Config.Anim.Polish.CutsceneAttribute`, written by MetaUI only). That attribute already does everything the spec asks while the camera is away, and 9 controllers need no change:
   - HubLighting swaps instantly to the Cutscene preset GoldenHour (the warm "Wardrobe" light, issue #4);
   - AudioMusic ducks to 0.5 (−6 dB, spec section 11);
   - HubWorldFx, HubShowpieces and ModeStatues pause;
   - InteriorFade freezes the town rooms "as left";
   - Stance, ViewModel and TouchActions stand down.
5. **Saved stage at `ReplicatedStorage.Assets.Wardrobe`** (the Vault precedent; `KitAssets` already reserves the name), built by an Edit chunk from WorldKit pieces and town-material blocks. The saved GUI goes under `StarterGui.HubPanels.LockerPanel`, hidden. Both ship inert. An Edit check (world/47v) proves they cannot touch today's Locker.
6. **All room decisions are pure functions in `Shared.WardrobeRules` and `Shared.ClassKits`**: shots, the free area, per-item chance, the action-bar case, and the A1/A2 show rule. Most C133 marks are therefore frame-free and server-testable.

## Feature Scope

- **Flavour:** C-HYBRID.
  - World: a saved stage model in ReplicatedStorage (nothing in Workspace).
  - GUI: saved structure under LockerPanel.
  - Code: 9 new scripts, 7 modified.
- **Agents:**
  - experience-designer `Mode: build`: world/47 stage chunk and ui/33 GUI chunk, from its locked board (render/stage.py room_a) and its ui/ replay helpers. world-builder is the fallback for world/47 only.
  - luau-scripter: all Source, world/47v (verify), the ui/99 room block, the harness and the probe.
  - luau-reviewer.
  - ui-designer (visual polish of the room GUI, step 4b).
  - roblox-playtester.
  - computer-player.
  - Game Master: sound ids, mirror, gates, the frames session.
- **Out of scope:**
  - Slice 10's final models, sway rows, hinge, KitHidesHair and outfit layering in matches;
  - K2's offer sheet contents and wiring;
  - Slice 11 effects: the KillFx, Aura and WinFx chips are **hidden ("coming") until their rows exist**, and no stand-in effect is built;
  - Slice 12 loot;
  - Weapon Skin (decision 4).
- **Current actuals:**
  - 134 scripts; Workspace.Map 2,011 parts (Edit);
  - schema v3 `ac396a5502ad4479` at v447; live v488, private;
  - Theme: VOXEL3D/CUTSCENE/POLISH true, `KIT_ART_ENABLED = IS_STUDIO`;
  - `ServerStorage.KitArt.Wearables`: 38 stand-ins, 108 parts;
  - `ServerStorage.WorldKit`: 248 models.
- **After 2a:**
  - 143 scripts (9 new: Shared Wear, NameTag, ClassKits, WardrobeRules; Controllers Wardrobe, WardrobeStage, WardrobeLayout, WardrobeProbe; VoxelTest WardrobeHarness);
  - 7 modified (Theme, MetaConfig, CosmeticService, RigPreview, AnimationPlayer, MetaUI, MetaHarness);
  - Edit chunks: world/47 (new), world/47v (new), ui/33 (new), ui/99 (one new block).

## Feature Design

### 1. The switch, and why the off path is today's code path

`src-mirror/ReplicatedStorage/Shared/Theme.luau`:
- After line 25 (`local KIT_ART_ENABLED = IS_STUDIO`):
```lua
-- Release 2 "Wardrobe" dressing room (architecture-wardrobe.md, 2a). Studio only until Aiden publishes Release 2; that
-- publish sets it true with KIT_ART_ENABLED. Off, MetaUI never requires Controllers.Wardrobe and the Locker is today's.
local WARDROBE_ENABLED = IS_STUDIO
```
- After the `KitArt` block (line 771), the `Wardrobe` block from Config, below. Its first row is `Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,`.
- Code reads `Wardrobe.On()` (Controllers.Wardrobe), never the row directly: `On() = override ~= nil and override or (Theme.Wardrobe.Enabled and KitAssets.Enabled())`, with the override Studio only.
- Release 2 sets `WARDROBE_ENABLED = true` with `KIT_ART_ENABLED = true`. A room-only rollback is `WARDROBE_ENABLED = IS_STUDIO`. The release preflight's temporary `KIT_ART_ENABLED = false -- TEMP` line (8a, Aiden's OK) turns the room off with it.

**Proof that live (switch off) runs today's code:**
1. **The switch is off live.** On a live server and client, `IS_STUDIO` is false, so `Theme.Wardrobe.Enabled` is false.
2. **MetaUI.** Its require line is `local Wardrobe = if Theme.Wardrobe.Enabled then require(...) else nil`.
   - Every 2a block in MetaUI is an inserted block whose condition starts `Wardrobe and` (or `if Wardrobe then`), so each one is skipped.
   - No pre-2a line of MetaUI is edited. The reviewer confirms that `git diff` of MetaUI.luau has no removed or changed lines, only insertions (Studio-only probe and `_Test` lines aside, which assert `Config.IsStudio`).
3. **RigPreview and AnimationPlayer: insertions only.**
   - RigPreview gains a new function that nobody calls live.
   - AnimationPlayer gains two reads of attributes that only WardrobeStage sets. Live never sets them, so `type(nil) ~= "number"` and both values stay as they are.
4. **CosmeticService.** The new branches run only under `KitAssets.IsKitOnly(id)` or `Wear.Enabled()` (= `KitAssets.Enabled()`), and both are false live. The code that runs is the pre-8a CosmeticService text: 8a's two guards and its attachModel kit branch were inert with the switch off, and 2a moves them into Wear.
5. **The new modules are side-effect-free.** Wear, NameTag, ClassKits and WardrobeRules are pure tables. Requiring them (CosmeticService requires Wear and NameTag) runs no code with side effects.
6. **The saved instances are inert.** world/47v W1/W2 check them in Edit:
   - every room container is `Visible = false`;
   - no saved ImageLabel in the room GUI carries `IconKey`, so `Icon3D.BindTree` mounts nothing;
   - no room name collides with a name today's Locker code looks up recursively (list in section 6);
   - no scripts, Sounds, TextBoxes, KitFamily or KitStandIn.
7. **Runtime proof.** C133 OffPath runs today's Locker in Studio (override off). `c114Wardrobe` proves the live boot at the release preflight.

### 2. `ReplicatedStorage.Shared.Wear` (new ModuleScript): the 2a contract

Shared. It requires Config, Theme and KitAssets through `script.Parent:WaitForChild`. Pure apart from the instances it is handed. It never yields and never throws.

```lua
--!strict
export type Options = {
	Context: string?,                     -- "Hub" | "Match" | "Room"; 2a ignores it (Slice 10: A3's outfit-in-match rule)
	SkipSlots: { [string]: boolean }?,    -- reserved: Slice 10 layering under ClassGear
	Sway: boolean?,                       -- reserved: Slice 10 hinge rows, Spin, KitHidesHair
}
export type WornInfo = { Id: string, KitKey: string?, Anchor: string, Handle: CFrame, Parts: number,
	Joint: { C0: CFrame, C1: CFrame }? }  -- Handle in the anchor part's space
Wear.Enabled(): boolean                   -- KitAssets.Enabled(): the Release 2 switch (server and client)
Wear.WornName(slot: string): string?      -- Head -> Meta.Character.HatName ("Cosmetic_Head"), Cape -> "Cosmetic_Cape",
                                          -- Outfit -> "Cosmetic_Outfit"; any other slot -> nil
Wear.Template(id: string): Model?         -- KitAssets.Model(id) only when Wear.Enabled(), it is a Model whose PrimaryPart
                                          -- is a BasePart named Theme.KitArt.HandleName, and its KitKey attribute == id;
                                          -- else nil. Never a voxel MeshPart, never ServerStorage.Cosmetics
Wear.Attach(character: Model, slot: string, id: string, opts: Options?): Model?
                                          -- clone, place, weld, name WornName(slot), parent to character; nil (and nothing
                                          -- added) on no template, no anchor part or an unknown slot. The caller removes first
Wear.Remove(character: Model, slot: string): number   -- destroys descendants named WornName(slot); returns the count
Wear.AttachTrail(character: Model, id: string): Trail?  -- today's attachTrail construction exactly (names, positions,
                                          -- Lifetime COS.TrailLifetime, MinLength 0.1, FaceCamera, WidthScale 1→0,
                                          -- Transparency 0.2→1, Color/Color2); nil without a row or root
Wear.RemoveTrail(character: Model): number            -- Cosmetic_Trail and the CosmeticTrailA/B attachments
Wear.Worn(character: Model): { [string]: WornInfo }   -- slot -> what is worn there (C133 Parity), plus Trail present/colour
Wear.Validate(): { string }               -- Seats are Vector3, CapeJointC0/C1 CFrames, HatName a string, and Rig.Parts has
                                          -- Torso, Head and the four limbs
```

**Placement: the same math as today's `attachModel` kit branch** (CosmeticService.luau:101-161), so on-path behaviour is unchanged:
```lua
local function placement(slot: string, handle: BasePart): (string?, CFrame, boolean) -- anchor name, Handle offset, jointed
	if slot == "Head" then
		local attr = handle:GetAttribute("AttachOffset")
		return "Head", if typeof(attr) == "CFrame" then attr
			elseif typeof(attr) == "Vector3" then CFrame.new(attr)
			else CFrame.new(Theme.KitArt.Seats.Head), false
	elseif slot == "Cape" then
		return "Torso", COS.CapeJointC0 * COS.CapeJointC1:Inverse(), true
	elseif slot == "Outfit" then
		return "Torso", CFrame.identity, false -- the outfit Handle sits at the Torso's rest centre (8a section 5)
	end
	return nil, CFrame.identity, false
end
-- Attach: model:PivotTo(anchor.CFrame * offset * handle.CFrame:ToObjectSpace(model:GetPivot())); every BasePart gets
-- prepare() (Anchored, CanCollide, CanQuery and CanTouch false, Massless). Head: every part welded (WeldConstraint) to the
-- head. Cape: every part but the Handle welded to the Handle, then the Motor6D Config.Anim.CapeJointName (Part0 torso,
-- Part1 Handle, C0 COS.CapeJointC0, C1 COS.CapeJointC1, under the Handle). Outfit: the Handle welded to the Torso; each
-- visible part goes to the body part its KitPart attribute names:
--   part.CFrame = limb.CFrame * CFrame.new(rest[KitPart]):Inverse() * handle.CFrame:ToObjectSpace(part.CFrame)
-- with rest = (Config.Character.Rig.Parts[p].Center - Parts.Torso.Center) * PxStuds, then welded to that limb.
-- A part whose limb is missing is destroyed.
```
"Torso" falls back to "UpperTorso", as today.

**Slice 10 extends Wear without breaking callers:**
- the signatures stay;
- `Options` gains meaning (SkipSlots, Sway, Context);
- `Attach` gains hinge rows, Spin and KitHidesHair inside;
- CosmeticService adds "Cosmetic_Outfit" to its `WORN` list with the Outfit slot and its schema decision.

### 3. `ReplicatedStorage.Shared.NameTag` (new ModuleScript): the tag code beside Wear (issue #5)

```lua
--!strict
export type Spec = { Name: string, Color: Color3, Title: string? }
NameTag.Build(head: Instance, spec: Spec): BillboardGui  -- destroys head.NameTag, then builds exactly what AttachNameTag
                                          -- builds today (CosmeticService.luau:348-380): BillboardGui "NameTag", Size
                                          -- fromOffset(Meta.NameTag.Size), StudsOffset (0, StudsOffsetY, 0), AlwaysOnTop false,
                                          -- MaxDistance; NameLabel; TitleLabel only when spec.Title. Enabled stays true
NameTag.SetVip(tag: Instance, on: boolean)   -- refreshVipBadge's body exactly (VipBadge label, its position by TitleLabel)
NameTag.Describe(tag: Instance?): { [string]: any }  -- every property both builders set, for C133 Parity
```
The room never copies a tag. The clone's tag is built from the try-on state (Name Color, Title, `Pass_VIP`), so a phone's disabled own tag (PhoneLayout) can never reach the stage.

### 4. `Shared.ClassKits` and `Shared.WardrobeRules` (new ModuleScripts, pure)

**`ReplicatedStorage.Shared.ClassKits`.** This is A1's single helper. The room uses it now; K2's Shop cards and Classes button reuse it. It requires Config.
```lua
--!strict
export type Flags = { DevSale: boolean? }  -- Studio only: the caller reads Meta.ClassKits.DevSaleAttribute under Config.IsStudio
ClassKits.Pack(key: string): any?          -- Products.Packs[key] with Kind ClassKit or Bundle, else nil
ClassKits.ChampionEligible(view: any): boolean -- view.Level >= Offers.ChampionMinLevel, or Owned.Cosmetics[Packs.Starter.OwnedFlag],
                                           -- or (Offers.ChampionAfterPurchase and view.Offers and view.Offers.Purchased == true)
ClassKits.OfferAvailable(key: string, view: any, flags: Flags?): boolean
  -- Kit:    (Products.IsGemOnSale(pack) or (flags.DevSale == true and pack.GemPrice > 0)) and not owned(OwnedFlag);
  --         NeedsClass never hides it (A4)
  -- Bundle: Products.IsOnSale(pack) and not owned(OwnedFlag) and ChampionEligible(view)  (A2)
  -- other:  false
ClassKits.ShowsInRoom(row: any, view: any, flags: Flags?): boolean
  -- not row.ProductOnly or row.Free or view.Owned.Cosmetics[row.Id] or (row.Source ~= nil and OfferAvailable(row.Source, ...))
ClassKits.SourceLine(row: any): string?    -- Meta.ClassKits.Copy.ComesWith with the pack's Name, for rows with a Source
```

**`ReplicatedStorage.Shared.WardrobeRules`.** It requires Config and ClassKits. Every function is pure, so the server harness, the ui/99 check and the client share one answer.
```lua
--!strict
export type Rect = { X: number, Y: number, W: number, H: number }   -- viewport px
export type Case = { Line: string, Note: string?,
	Main: { Kind: string, Label: string, Panel: string?, Page: string?, Source: string?, Key: string? },
	Secondary: { Kind: string, Label: string } }  -- Main.Kind: Wear|Wearing|Crates|Shop|Index|Offer|None; Secondary: BackToMine|TakeOff|None
WardrobeRules.ValidateRows(theme: any?, meta: any?): { string }   -- C133 Rows (rules under Checks)
WardrobeRules.GroupOf(slot: string): string?
WardrobeRules.ChipShown(slot: string, view: any, flags: ClassKits.Flags?): boolean  -- at least one row ShowsInRoom
WardrobeRules.Wearable(slot: string): boolean    -- table.find(Meta.Slots, slot): Locker_Equip takes it (Outfit: false in 2a)
WardrobeRules.ShotFor(slot: string): (string, any)  -- Theme.Wardrobe.ChipShots -> Shots row
WardrobeRules.FreeRect(mode: string, sheet: string, viewport: Vector2, contentOrigin: Vector2, content: Vector2): Rect
WardrobeRules.SolveShot(row: any, box: { Center: Vector3, Size: Vector3 }, viewport: Vector2, free: Rect,
	zoom: number?): (CFrame, number, boolean)    -- camera CFrame in stage model space, vertical FOV, fits
WardrobeRules.Project(cf: CFrame, fov: number, viewport: Vector2, point: Vector3): Vector2   -- pinhole, no Camera instance
WardrobeRules.BoardRowPx(cf: CFrame, fov: number, viewport: Vector2): number
WardrobeRules.Pool(crateId: string, rarity: string): { string }   -- CrateService.Pool's rule, on Config only
WardrobeRules.PerItem(id: string, crateId: string): number?       -- Crates.Rows[c].Odds[rarity] / #Pool(c, rarity); nil if not in c
WardrobeRules.ActionCase(row: any, view: any, state: { TryingOn: boolean, OnYou: boolean, PaidRandomAllowed: boolean,
	DevSale: boolean, OfferHook: boolean }): Case
```

`SolveShot`:
1. The camera's look direction comes from the row's Yaw and Pitch. The offset from the subject is `(-sin(yaw)·cos(pitch), -sin(pitch), -cos(yaw)·cos(pitch))·d`, so Yaw 30 is the board's a-hero with its X mirrored into Roblox.
2. The subject box's centre is placed at the centre of the free rect by a lateral shift of the camera along its right and up axes. There is no lens shift.
3. `d` is the smallest distance at which all 8 box corners project inside the free rect, shrunk by `Margin`. A row with `Fill` instead fits the box height to `Fill × free height`. The search starts from the closed-form fit and steps up 5% at a time, at most 40 steps.
4. If the camera would leave `Theme.Wardrobe.Room.CameraBox`, the FOV widens 2° a step up to `FovMax`. If it still does not fit, the position is clamped into the box and `fits = false`.
5. `Zoom` (0.6-1.6) multiplies `d`, still clamped.
6. On the phone layout, a row with `PhoneBox`/`MinRowPx` also caps `d` so that `BoardRowPx ≥ 14`.

`ActionCase` is the spec section 6 table, case by case:

| Case | Line | Main | Secondary |
|---|---|---|---|
| owned, trying on | OwnedLine `"<Rarity> · owned"` (+ OutfitLine on outfits) | Wear, only if Wearable(slot), else None | BackToMine |
| on you | OnYouLine `"<Rarity> · on you"` | Wearing (inactive) | TakeOff, except Skin, Hair and Eyes (None) |
| locked, one chest | `"<Chest>: x.xx% per open"` | Crates (`"<Chest> ›"`) | None |
| locked, both chests | `"Wood x% · Gem y% per open"` | Crates (`"Chests ›"`) | None |
| locked, this week's Shop | `"In the Shop this week: <price>"` | Shop | None |
| locked, Kit | `"Epic · " .. SourceLine` | Offer `"<Kit Name> ›"`, only if OfferHook, else None | None |
| locked, bundle | SourceLine | Offer, only if OfferHook | None |
| Index reward | `"Index reward: find every item"` | Index (Page = slot) | None |

- A chest the player cannot open (`PaidRandom` and `PaidRandomAllowed ~= true`) leaves the line. If no chest is left, the line is `"<Chest>: not available here"` with Main None.
- Chances print with `Copy.Percent` ("%.2f%%"). With today's rows: Crown "Gem Chest: 0.93% per open"; Knight Helm "Wood 1.50% · Gem 6.33% per open".

### 5. The stage: `ReplicatedStorage.Assets.Wardrobe` (world/47, experience-designer `Mode: build`)

**The chunk.** `world/47_wardrobe_stage.luau`:
- Edit only, with the place guard (`game.GameId == 10773531246 and game.PlaceId == 102398406188704`);
- plain Instance calls, no requires;
- idempotent: it destroys and rebuilds its own Model.

**What it builds from.**
- WorldKit pieces are clones of `ServerStorage.WorldKit.<key>` (already filed, textures on the town's atlases, so the room adds no images).
- Blocks are Parts in the town's MaterialVariants, using the `world/40_vault.luau` KIND table (VW_Planks, VW_Stone, VW_Log), or SmoothPlastic in the hex given.
- Every BasePart is Anchored, with CanCollide, CanQuery and CanTouch false and **CastShadow false**.
- There is no Sound, no script and no Kit* attribute.
- WorldKit pieces' `Glow` PointLights stay `Enabled = false`, as filed.

**Frame.**
- Model space: Origin = the floor-top centre, at the podium's centre.
- The room's front (camera side) is −Z. Looking +Z, screen-right is −X, as in the Vault.
- Board → Roblox: `(x, y, z)_roblox = (−x_b, z_b, y_b)` from stage.py room_a.
- Interior: X −18..18, Y 0..22, Z −18..11, fully closed on six sides.
- Return: `"parts <n> worldkit <n> anchors ok shell closed"`.

| Name (child of `Wardrobe`, a Model, PrimaryPart `Origin`) | What | Model-space placement |
|---|---|---|
| `Origin` | Part 1³, Transparency 1 | (0, 0, 0) |
| `Anchor_Clone` | Part 1³, Transparency 1, LookVector −Z | (0, 1, 0): the turntable top, the clone's feet |
| `Anchor_Dummy` | Part 1³, Transparency 1, faces the podium | (−5.6, 0, −1.2), yaw toward Origin |
| `Anchor_Board` | Part 1³, Transparency 1 | (−8.5, 0, 3), outside the 6-stud lap |
| `Anchor_Mannequin` | Part 1³, Transparency 1, LookVector −Z | (8, 0, 5) |
| `Shell` (Folder) | `Floor` (36×1×30, VW_Planks); `BaseCourse_Back`, `_Left`, `_Right` (VW_Stone, 1.5 high); `WallBack`, `WallLeft`, `WallRight`, `WallFront` (#E6D2A8 plaster, 0.8-0.9 thick, to Y 22); `Ceiling` (#5A3A22, Y 22..22.6); `Beam_*` (#4A2E1B: 6 back verticals at x ±4.4, ±11, ±17, 2 back and 4 side horizontals at Y 8.5 and 15.5, side verticals at z −12/−4/4, 3 ceiling beams) | the board's boxes, mirrored |
| `Curtain` (Folder) | the board's voxel velvet: 16 strips 0.5 wide (#A11D22/#B92A2C/#8A1519/#C03236, depth alternating 0.25), valance #E8B33A plus lip #FFD24A, two gold side columns | X −4.6..4.6, Y 1.5..15, Z 8.75..9.7 |
| `Props` (Folder) | WorldKit: `Wardrobe_8` ×2, `Bookshelf_Tall`, `Mirror_Wall`, `Rug_Woven_10`, `Sconce_Candle` ×4, `Fabric_Rack`, `Chair_Wood` | wardrobes (±11.5, 0, 8.4) facing −Z; bookshelf on the +X wall at z −6; mirror on the −X wall at z −7.5; rug (0, 0, −8); sconces on the back wall at x ±6.5, ±15.5 with flames at about Y 8; rack and chair in the corners |
| `PodiumBase` (Folder) | 0.5-stud voxel disc r 4, Y 0..0.5, row-merged boxes (#6E4527/#7A4E2E/#5E3A20) | 16 parts, static |
| `Turntable` (Model, pivot at Origin) | voxel disc r 3.25, Y 0.5..1.0, velvet (#A11D22/#B22428/#931A1E) with the outermost cells #E8B33A, row-merged | about 39 parts; turns with the clone |
| `WearRing` (Folder) | `Cube_1`..`Cube_24`: Parts 0.5³, #FFC83D, Transparency 1 | ring radius 4.3, Y 1.0 |
| `Mannequin` (Model) | `Base` (1.8×0.3×1.4), `Post` (0.3×3×0.3) #3A2414; **`Torso` (1.5×2.25×0.75, the rig's torso)** and `Neck` #D9C3A0 | Torso centre (8, 4.125, 5), facing −Z; the run time hangs Cape_Red on it through Wear |
| `Dummy` (Model) | WorldKit `Training_Post` | at Anchor_Dummy; parented only on Fx chips |
| `Easel` (Model) | 3 legs (0.3×5×0.3 dark wood) plus `Board` (4×3×0.2, Front face toward −Z, tilted back 8°) with SurfaceGui `BoardGui` (SizingMode PixelsPerStud, 50): `Header` "TOP KILLS", `Row1`..`Row3` (Frames, each with `Name` and `Value` TextLabels and a UIStroke `FrameStroke`) | at Anchor_Board, the board centre at Y 4.4 |
| `Lights` (Folder) | `KeyLight` (Part 1³, Transparency 1, SpotLight `Key` #FFE7C4, Angle 42, Range 26, Enabled false); `RimLight` (SpotLight `Rim` #FFC46B, Angle 40, Range 22, Enabled false) | Key (6, 13, −9) aimed at (0, 4, 0); Rim (−5, 12, 7) aimed at (0, 5, 0) |

The count is about 160 parts (shell 30, curtain 20, props 15, podium 16, turntable 39, mannequin 4, dummy 1, easel 4, ring 24, anchors 5, lights 2). Target 200, cap 300.

### 6. The GUI: additions under `StarterGui.HubPanels.LockerPanel` (ui/33, experience-designer `Mode: build`)

**The chunk.** `ui/33-wardrobe.luau` needs ui/00 and ui/02. It is idempotent: it destroys and rebuilds only the four names below. It changes nothing that already exists under LockerPanel (TitleBar, Body and their children stay byte-identical).

**Saved state.**
- The desktop ("Side") layout is saved, with the containers `Visible = false`.
- There is no `IconKey` attribute and no `Sample` attribute anywhere.
- There is no TextBox.
- Every button is at least 44×44, and every text label is at least 14 px.

```
LockerPanel                       (existing; runtime attributes Layout "Side"|"Sheet", Sheet "Collapsed"|"Expanded")
├─ WardrobeList                   Frame, Visible false; UISizeConstraint Min (380, 0) Max (560, 10000); UICorner, UIStroke
│  ├─ Handle                      TextButton 64x44, BackgroundTransparency 1, Visible false; Grip (Frame 40x5)
│  ├─ Header                      Frame 56: Icon (ImageLabel), Title ("LOCKER"), WalletPills.Gold.{Icon,Amount}, WalletPills.Gems.{Icon,Amount}
│  ├─ Groups                      Frame 48, UIListLayout horizontal: LookTab, NameTab, EffectsTab (TextButton: Icon, Label, Dot)
│  ├─ Sections                    ScrollingFrame 48, horizontal: SkinChip, HairChip, EyesChip, HeadChip, OutfitChip, CapeChip,
│  │                              NameColorChip, TitleChip, FrameChip, KillMessageChip, DropTrailChip, KillFxChip, AuraChip,
│  │                              WinFxChip (TextButton 44 tall, min 52 wide: Label, Dot)
│  ├─ RoomHint                    TextLabel
│  ├─ CardGrid                    ScrollingFrame + UIGridLayout (CellSize (0.5,-4,0,86), CellPadding 8x8); run time: ItemCard_<Id>
│  ├─ TryOnTray                   Frame 52, UIListLayout horizontal; run time: TrayChip_<Slot> (TextButton: Label, RemoveButton 44x44);
│  │                              WearAllButton (TextButton, LayoutOrder 1000)
│  └─ ActionBar                   Frame 132: ItemName (17 px), ItemLine (14 px), ItemNote (14 px), MainButton, SecondaryButton (TextButtons, Label)
├─ StageControls                  Frame, full panel, BackgroundTransparency 1, Visible false, above WardrobeList
│  ├─ CloseButton                 TextButton 46x44 (UIKit.CloseX look)
│  ├─ FrontButton, SideButton, BackButton   TextButtons (desktop 96x44 pills; phone 44 round)
│  ├─ MatchLookToggle             TextButton 220x44 (Label, State)
│  ├─ TurnHint                    TextLabel ("Drag to turn you")
│  └─ FeedLine                    TextLabel, Visible false (the Kill Message sample at the feed's real spot, Colors.KillMine)
└─ WardrobeOffer                  Frame, Visible false; saved attributes OfferSource "", OfferId "", Prompted true, OpenedFrom ""
   ├─ BackButton                  TextButton 44x44
   ├─ OfferName (17 px), OfferLine (14 px)                TextLabels, empty
   ├─ Chips.Chip1..Chip4          Frames 44 tall: Icon (ImageLabel), Label, State (TextLabels), empty
   └─ PriceRow.RobuxButton, PriceRow.GemButton, PriceRow.AltLink   TextButtons (Label), Visible false, AltLink at least 44 tall
HubPanels.Templates.WardrobeCard  TextButton, Visible false: Icon (ImageLabel; child Lock), NewBadge ("NEW"), ItemName, Rarity, State
                                  (TextLabels), Border (UIStroke); inner layout in Scale, so it reads at 189x86 and at 134x56
```

**Deviation from spec section 16 (proposed names).** `Groups`, `Sections`, `TryOnTray` and `ActionBar` sit under one container, `WardrobeList`, so the desktop column and the phone sheet move as one. Close is `StageControls.CloseButton` (one instance for both layouts).

**K2's contract is kept exactly.** `LockerPanel.WardrobeOffer` keeps its children and attributes. The C150 walkthrough's "Outfit chip" is `LockerPanel.WardrobeList.Sections.OutfitChip`, its hat chip is `...Sections.HeadChip`, and "the room's CloseButton" is `LockerPanel.StageControls.CloseButton`.

**Names the old Locker code looks up recursively under LockerPanel** must appear nowhere in the room GUI (world/47v W2 checks this): `ItemGrid`, `Tabs`, `HeadSections`, `SeenByOthers`, `PreviewWorld`, `AccountLevel`, `Hint`, `Footer`, `Body`, `TitleBar`, and `HeadTab`/`NameColorTab`/`TitleTab`/`FrameTab`/`KillMessageTab`/`DropTrailTab`/`CapeTab`. The run-time cards reuse the prefix `ItemCard_` (C130 WearOnly and K2's KitProbe read it). They exist only while the room is open.

**Layout rows (`Theme.Wardrobe.Layout`).** `Controllers.WardrobeLayout` applies them and puts back exactly what it replaced.
- **Enter** (both modes) keeps and sets these, then **Leave** restores them byte-identical:
  - LockerPanel: AnchorPoint (0,0), Position (0,0,0,0), Size (1,0,1,0), BackgroundTransparency 1;
  - its UIStroke Enabled false; its UISizeConstraint Min (0,0) and Max (huge); `PanelScale.Scale` 1;
  - TitleBar.Visible false, Body.Visible false;
  - WardrobeList.Visible true, StageControls.Visible true.
- The room never calls `UIKit.OpenPanel`/`ClosePanel` on LockerPanel, so UIKit's panel Rest pose is never captured in room mode.

| Element | Side (desktop; content px) | Sheet collapsed (phone, 120 px) | Sheet expanded (phone, 210 px) |
|---|---|---|---|
| WardrobeList | AnchorPoint (1,0), Position (1,−8,0,8), Size (0.31,0,1,−16), clamp 380-560 wide | AnchorPoint (0,1), Position (0,0,1,0), Size (1,0,0,120), constraint lifted | Size (1,0,0,210) |
| Handle | hidden | visible, Position (0.5,−32,0,−28) | same |
| Header | top 56 | hidden | hidden |
| Groups / Sections | 48 rows below the header | row 1 (y 8, h 44): Groups x 8..152, Sections x 160..W−212 | same; MatchLookToggle moves to the end of row 1 (Look group only) |
| RoomHint | 24 row | hidden | hidden |
| CardGrid | fills; 2 columns, cell (0.5,−4,0,86) | row 2 (y 60, h 56), x 8..W−212, horizontal scroll, cell 134×56 | y 60, h 142, 4×2 grid scrolling vertically |
| TryOnTray | 52 row: chips plus WearAllButton | hidden | the pill: x W−204, y 8, 196×44, chips hidden, WearAllButton "Trying on n · Wear all" |
| ActionBar | bottom 132 | the action column x W−204, w 196: ItemName/ItemLine y 8..44; MainButton 196×56 at y 64 (the freed jump corner); Secondary hidden | ItemName/ItemLine y 108..140; SecondaryButton 196×44 at y 58; MainButton 196×56 at y 148 |
| WardrobeOffer | WardrobeList's footprint | the expanded footprint (210) | same; Gem/Robux 196×56 in the jump corner, BackButton top-left, AltLink in the bottom row |
| StageControls.CloseButton | AnchorPoint (1,0), Position (1,−14,0,14) (the list header's right end) | Position (1,−8,0,4) | same |
| Front/Side/Back | bottom centre of the free area, 96×44 each, 8 apart | left edge x 8, y 8/58/108, 44 round | hidden |
| MatchLookToggle | bottom-left (16, H−60), 220×44, Look group only | hidden | see Groups row |
| TurnHint | centre of the free area | centre of the free area | hidden |
| FeedLine | MatchHud's saved KillFeed place (top centre) | `Theme.Phone.MatchHud.KillFeed` (top right since Release 1) | same |

**Free rects** (`WardrobeRules.FreeRect`, content px, where L = the list width):
- Side: {16, 16, W−L−40, H−92}.
- Collapsed: {60, 8, W−122, H−136}.
- Expanded: {8, 8, W−70, H−226}.
- At 772×332: collapsed {60, 8, 650, 196}, expanded {8, 8, 702, 106}. The free stage is 212/332 = 64% (≥ 55%).
- Collapsed cover: sheet 36.1% + Close 0.8% + Front/Side/Back 2.3% + grip 0.1% = 39.3% (≤ 40%). This is why MatchLook is not on the collapsed phone sheet.

### 7. The room at run time

**New client modules** (StarterPlayer.StarterPlayerScripts.Controllers; `--!strict`). All per-frame work runs on `RunService.Heartbeat`, never RenderStepped, so the room keeps working while the display sleeps.

```lua
-- Wardrobe: the room's flow, list, try-ons and wear queue. Required by MetaUI only while Theme.Wardrobe.Enabled.
export type Hooks = { BeginRoom: () -> (), EndRoom: () -> (), OpenPanel: (string) -> (), OpenIndex: (string) -> (),
	View: () -> { [string]: any }?, RenderHud: () -> (), SetStageAway: (boolean) -> (), Busy: () -> boolean }
export type Onto = { Source: string, Key: string, From: string }            -- From: "Locker" | "Shop" | "Classes"
export type OfferHook = { Fill: (sheet: Frame, source: string, key: string) -> (), Clear: ((sheet: Frame) -> ())? }
Wardrobe.Init(panels: Instance, hooks: Hooks)
Wardrobe.On(): boolean                     -- the switch (section 1)
Wardrobe.Owns(): boolean                   -- the room holds LockerPanel: opening, open or closing
Wardrobe.HidesHud(): boolean               -- from the open's cut to the close's cut
Wardrobe.TryOpen(panel: Instance, onto: Onto?): boolean  -- false (nothing changed, warn once) when the stage, the view or a
                                           -- living character is missing or Hooks.Busy(): MetaUI then opens today's Locker
Wardrobe.Close(reason: string, after: (() -> ())?)       -- "close" | "panel" | "source": the wipe; "match" | "died" | "reveal" |
                                           -- "error": instant and synchronous (also when Mode is set or the character is dead)
Wardrobe.Render()                          -- the list for the current group and chip
Wardrobe.Sync3D()                          -- the room's card icons (Icon3D)
Wardrobe.LeaveTo(panelName: string, pageId: string?)     -- Close("source"), then that panel (Index: that page)
Wardrobe.OpenOnto(source: string, key: string, from: string): boolean   -- K2's openOffer
Wardrobe.ShowOffer(source: string, key: string): boolean -- needs the offer hook; false without it
Wardrobe.HideOffer()
Wardrobe.SetOfferHook(hook: OfferHook?)    -- K2
Wardrobe.Debug(): { open: boolean, state: string, group: string, chip: string, shot: string, tryOns: { [string]: string },
	layout: string, sheet: string, offer: { source: string, key: string }?, turn: number, zoom: number, ringPlays: number,
	stageParented: boolean, clones: number }
-- Studio only (assert Config.IsStudio): _SetEnabled(on: boolean?), _Break(name: string, on: boolean) (NoCut, CameraTurns,
-- TryOnEquips, WearAllUnpaced, LapInPlace, KeepStage, TouchOn), _SetSourceRule(rule: string?) (nil = A1, "Release1",
-- "SourceAlways"), _Act(action: string, arg: any?): any (the same functions the buttons call: Group, Chip, Card, Main,
-- Secondary, WearAll, TrayRemove, Front, Side, Back, Turn (px), Key, Zoom, Handle, Stage, MatchLook, Close)

-- WardrobeStage: the 3D half (stage, wipe, camera, clone, turntable, lap, ring, sparkle, board, lights).
WardrobeStage.Load(): boolean                     -- clone Assets.Wardrobe once (cached), PivotTo StagePosition, CastShadow off;
                                                  -- false and warn once if a Theme.Wardrobe.Required child is missing
WardrobeStage.Cover(onCovered: () -> (), reduced: boolean)   -- PlayerGui.WardrobeWipe (Theme.Wardrobe.Wipe) or a 0.15 s fade
WardrobeStage.Uncover()
WardrobeStage.Enter(camera: Camera, dress: { [string]: string }, tag: NameTag.Spec, vip: boolean): boolean
WardrobeStage.Leave()                             -- idempotent; every step under its own pcall (ChestCutscene.Stop pattern)
WardrobeStage.Apply(slot: string, id: string?)    -- one slot on the clone; nil or "" = the default look or nothing
WardrobeStage.SetChip(slot: string, free: Rect, instant: boolean?)
WardrobeStage.SetFree(free: Rect)                 -- the layout changed: reframe
WardrobeStage.TurnBy(deg: number), TurnTo(deg: number, seconds: number?), Zoom(mult: number)
WardrobeStage.SetTag(spec: NameTag.Spec, vip: boolean), SetFrame(color: Color3?), SetMatchLook(classId: string?)
WardrobeStage.Ring(), Sparkle(slot: string), Debug(): { [string]: any }

-- WardrobeLayout: requires Theme and Shared.WardrobeRules only (no LocalPlayer, no UIKit), so ui/99 can run it on clones.
WardrobeLayout.Enter(panel: Instance), Leave(panel: Instance), Apply(panel: Instance, mode: string, sheet: string)

-- WardrobeProbe (Studio only, loaded by MetaUI with the room on or off): Run:Invoke(id) -> JSON (Checks section).
```

**Open** (spec section 7; times are `Theme.Wardrobe.Times`):
- **0.00** MetaUI's `BeginRoom`: the tray closes, other panels leave, the scrim and TestPricesNote hide, UiOpen plays. If no panel was open, the touch state is saved and `TouchControlsEnabled = false`, then `onModal(true)` (ClientMain.applyModal: Interact off, TouchActions hidden, mouse free). `openPanel = "LockerPanel"`. WardrobeOpen plays; the wipe starts covering.
- **0.12 cut:**
  - camera state saved (CameraType, CameraSubject, FieldOfView, CFrame, Focus);
  - `CameraType = Scriptable`, asserted again every Heartbeat;
  - the stage under `CurrentCamera` (named `Wardrobe`, attributes `Shot`, `TryOns`, `Turn`, `Chip`) and `WardrobeGrade` ColorCorrection under the camera;
  - the local HumanoidRootPart anchored (ChestCutscene.freezeCharacter; thawed only if alive);
  - `SetStageAway(true)` (the CutsceneHidden attribute: lighting, music duck, town pauses);
  - the HUD hidden; the clone built and dressed; WardrobeLayout.Enter and Apply; LockerPanel visible;
  - Key and Rim lights and the sconce `Glow` lights on;
  - RoomTone.
- **0.14** Uncover.
- **0.14-0.75** The camera eases from 1.3× the shot's distance; the turntable eases to the shot's turn; the list settles (phone: the sheet rises).
- **0.75** Cards stagger (UIKit.Stagger); the first-visit TurnHint shows (once a session, gone after the first drag or 4 s).
- **Onto (K2):** at 0.75 the sheet settles in place of the stagger, on the Outfit chip (Kit) or the Head chip (bundle), with the item(s) tried on.
- **Reduced motion** (`RewardFx.IsReducedMotion`): a 0.15 s fade, cuts instead of eases, no pull-in, no glide, no idle variety.

**Close:**
- **0.00** UiClose and WardrobeClose; the list leaves; the wipe covers.
- **0.12** WardrobeStage.Leave():
  - the camera restored exactly, the subject checked as ChestCutscene.Stop does;
  - the root thawed;
  - the clone and every effect destroyed; the grade destroyed; lights off; RoomTone faded;
  - the stage unparented; the turntable reset; the dummy unparented;
  - cards and tray chips destroyed; WardrobeOffer hidden, with OfferSource and OfferId "".
- Then WardrobeLayout.Leave; LockerPanel.Visible false; `SetStageAway(false)`.
- MetaUI's `EndRoom`: `openPanel = nil`, touch restored, `onModal(cutsceneHidden or revealOpen)`, `sync3D(nil)`, the HUD back.
- **0.14** Uncover on the town; then `after()` runs (for example the source panel, or OpenedFrom's panel).

**Exits that run the same Stop:**
- Close; Q, Backspace or gamepad B (MetaUI's closePanels); Escape (bound by the room; the engine may take it for its menu);
- another panel (station E or a source button);
- a match starting (onModeChanged → closePanels; instant);
- Humanoid.Died, CharacterRemoving or CharacterAdded (instant);
- a chest reveal, whose `setRevealOpen(true)` closes the room synchronously before `ChestCutscene.Start` saves its camera;
- any error: everything runs under pcall, then Close("error").

**The clone.**
- `RigPreview.CloneForStage()` keeps BillboardGui, Trail, ParticleEmitter and Beam, strips scripts, Sound and ForceField, and removes tags.
- WardrobeStage then:
  - removes the copied worn pieces (`Wear.Remove` Head/Cape/Outfit, `Wear.RemoveTrail`) and `Head.NameTag`;
  - clears `Config.Stance.Attribute`;
  - pivots the root to `Anchor_Clone` + `CharacterRig.RootCenterY()`, then `AnimationPlayer.AttachPreview`;
  - removes `AnimIdle`, so the pack's idle variety plays (except on low-end or under reduced motion);
  - dresses every slot from `Cos_<slot>` plus the try-ons through `WardrobeStage.Apply`.
- Look slots set `Look<Slot>` and run `CharacterSkin.Apply`.
- A try-on swaps one slot; the clone is never rebuilt.
- The mannequin wears `Meta.Wardrobe.MannequinCape` ("Cape_Red") through `Wear.Attach`, once per cached stage.
- It is named `WardrobeClone`.

**Per chip** (`Theme.Wardrobe.ChipShots`, Shots, Boxes):

| Chip | Shot | Clone / stage |
|---|---|---|
| Skin | Full (yaw 30, pitch −12) | idles |
| Hair, Eyes | Face (yaw 8, eye level, Fill 0.45) | hat removed (note "Hat off while you style"), back when the chip changes |
| Head (Hats) | Head (yaw 32, Fill 0.55) | the kit piece pops on (0.18 s, Back Out) with 12 sparkles |
| Outfit | Outfit (Full, one 4 s turntable turn) | `Wear.Attach(clone, "Outfit", id)` on any class (A3); note OutfitLine |
| Cape | Back (turntable to 160°) | the cape swings on the turn |
| Name Color, Title | Tag | the tag is rebuilt; NameColor note "Team matches show your team's colour" |
| Frame | Frame (yaw −20; on phones PhoneBox Board with rows ≥ 14 px) | the easel's Row2 is you (DisplayName), `UIKit.SetFrameStroke(row, frame.Color)` |
| Kill Message | Fx (clone faces the dummy) | Dummy parented; Kill_Flex every 4 s; FeedLine pushes in with the row's text, `{killer}` = you and `{victim}` = "Practice Dummy" |
| Drop Trail | Trail (yaw 24, pitch −30, wide; expanded phone: follows the clone) | the clone jogs a lap, r 6 at 16 studs/s, on Heartbeat; `Wear.AttachTrail(clone, id)`; under reduced motion the lap stays and the camera holds |
| Kill Effect, Aura, Win Effect | Fx / Wide / Full rows exist | chips hidden in 2a: no rows yet (Slice 11 adds rows and templates; the chips then appear) |

**Turning and zoom.**
- Drag on the free stage turns the clone 0.45°/px, with a 0.35 s glide.
- Front, Side and Back turn to 0°, 90° and 180° in 0.6 s (UiClick + Swish).
- Left and Right turn 120°/s; the right stick turns 180°/s.
- The wheel or a pinch zooms 0.6-1.6× of the shot's distance.
- TurnTick plays every 30°, at most 4 a second.
- The camera never orbits. Manual turn and zoom last until the next chip change.

**The cape.**
- The rest sway is ±3° every 2.4 s, and a turn swings it, settling over 0.6 s.
- Both go through the clone's `PreviewCapeDeg` attribute, which AnimationPlayer adds to the cape goal.
- The lap sets `PreviewSpeed` = 16, so the clone runs with the real stride rate and the cape swings 40°.

**Try on and wear.**
- A card tap tries the item on (TryOn, card `pop`, cyan edge #3FE6FF, "Trying on"). Locked items try on the same way and keep their lock and line. Frame cards keep their frame-coloured edge, plus a cyan glow while tried.
- Owned cards read "Owned"; worn cards read "Wearing" with a gold edge, Colors.SelectedSlot. "Tap to wear" is retired, in the room only.
- Try-ons stack in the tray across chips for the session and come back on reopen.
- **Wear** fires `Locker_Equip(slot, id)` once (no second fire while it is pending). When `Cos_<slot) == id`: Equip + Wear sound, a gold edge, the ring (24 cubes up 1.5 and back, 0.6 s), and the try-on leaves the tray.
- **Take off** fires `Locker_Equip(slot, false)`. **Back to mine** drops the try-on.
- **Wear all (n)** counts owned try-ons in Wearable slots only. One per slot, in tray order:
  - it waits until `(Meta.Remote.Gaps.Locker_Equip or Gaps.Default) + WearAll.GapMargin` (0.35 s) has passed since the last fire;
  - it fires, then waits up to 2 s for `Cos_<slot>` to confirm (the card turns gold);
  - one that does not confirm stays in the tray;
  - one ring plays at the end;
  - locked try-ons are skipped and keep their lock (issue #6).
- **Outfit is try-on only in 2a.** Outfit is not in `Meta.Slots`, so the room shows no Wear for it. It appears with no room change when Slice 10 adds the slot.

**Cards and icons.**
- Cards come from `Templates.WardrobeCard` (`ItemCard_<Id>`).
- Grid filter: `ClassKits.ShowsInRoom` (A1), with flags `{ DevSale = Config.IsStudio and player:GetAttribute("DevKitSale") == true }`.
- Hat, cape and outfit icons: `Icon3D.Mount(icon, "Cos_" .. id, { Static = not selected, Priority = selected, NoHover = true })`. Only the selected card animates; low-end devices use the atlas.
- If `Wear.Template(id)` is nil, the card keeps its flat icon with State "Model coming", and the try-on wears nothing.
- NEW marks items owned since this session's previous open; it clears on try-on. A group button shows a Dot while one of its chips holds a NEW card.

**"In a match as <class>."** It shows on the Look group only and is off by default. On, it runs `ClassGear.Dress(clone, classId)`, with classId the tried outfit's ClassId if any, else `EquippedClass`. Off runs `ClassGear.Clear(clone)`. It resets on close.

**Phone.**
- `UIKit.WatchPhone` sets Layout "Sheet" and reapplies the layout.
- The handle tap toggles Collapsed and Expanded, and picking a card keeps it expanded. A tap on the stage, or the handle pulled down, collapses it.
- Every change reframes the shot through `SetFree`.
- Touch controls stay off (MetaUI's panel rule). The Release 1 TouchActions buttons are hidden by the modal and by the CutsceneHidden attribute.

**Input.**
- ContextActionService at High priority while open: WardrobeTurn (Left, Right, Thumbstick2), WardrobeWear (Return: Main when it is Wear), WardrobeGroup (ButtonL1, ButtonR1), WardrobeEscape.
- Unbound at Leave.
- Drag, pinch and wheel through UserInputService with `processed == false`.

**Light** (issue #4).
- The stage-away attribute puts HubLighting on its Cutscene state, GoldenHour, instantly under the wipe.
- `WardrobeGrade`: Brightness 0.02, Contrast 0.05, Saturation 0.04, Tint #FFF8F0.
- The shell has CastShadow off, so the sun lights the room evenly from frame one.
- The Key 0.6, Rim 0.5 and candles (0.5, range 8, flickering with `Meta.Hub.World.Glow.Wobble`, which is off on low-end) are faint accents, so a world light arriving 10-20 s after the cut changes little.
- No depth of field.

**Sound.** Keys `WardrobeOpen`, `WardrobeClose`, `TryOn`, `Wear`, `TakeOff`, `TurnTick`, `Swish` and `RoomTone` (looped) play through `Sfx.Play` and `Sfx.FadeOut`. A key with no row plays nothing (Sfx contract), so the room ships silent until the Game Master's sound step adds verified rows.

### 8. What 2a leaves for K2 (exact)

2a builds:
- the `WardrobeOffer` frame and every named child, empty and hidden;
- its desktop and phone placement;
- `ShowOffer`/`HideOffer`: the list leaves and the sheet settles; the camera goes to the Full shot; the try-on stays on the clone; the room does not wipe;
- the attributes `OfferSource`, `OfferId`, `Prompted = true` and `OpenedFrom`;
- Back (BackButton, Escape, B) returns to the list at the item's card;
- every room exit hides the sheet;
- `OpenOnto(source, key, from)`: opens the room or reuses it, lands on the chip, tries on, then the sheet. Close returns to OpenedFrom's panel. The return is false if the room cannot open;
- `LeaveTo(panel)` (also used by "Tank class ›");
- the A1/A2 helper `Shared.ClassKits`;
- the Source line (`ActionCase`);
- the Studio control `Wardrobe._SetSourceRule("Release1")`, which is C150 RoomSource's `kitSourceControl`.

K2 builds:
- `Wardrobe.SetOfferHook({ Fill = ... })`; until it is set, kit and bundle cards show their line with **no main button**;
- the sheet's contents: OfferName, OfferLine, chips, the Owned states, `GemButton` → `ClassKit_Buy`, `RobuxButton` → `Store_PromptProduct("Bundle_Champion")` with the live price (hidden until it loads), and AltLink "Get Gems" / "Tank class ›";
- the Short state and its notice;
- the grant landing: on `Profile_Sync`, "Owned", then back to the list after 1 s;
- reopening the sheet after Get Gems;
- MetaUI's `openOffer(source, key)` calling `Wardrobe.OpenOnto`, with K2's Shop fallback;
- wiring the Shop `KitCard_<Class>.TryButton` and the Classes `ClassKitButton`;
- KitProbe; C150's Hidden and RoomSource marks.

K2 reads these 2a paths:
- `LockerPanel.WardrobeList.CardGrid.ItemCard_<Id>`;
- `...ActionBar.ItemLine`;
- `...ActionBar.MainButton`;
- `LockerPanel.WardrobeOffer`.

### 9. Issues #1-#6: where each is solved

- **#1 (the trail draws only while moving):** the Heartbeat lap (radius 6, 16 studs/s). Proven by C133 Trail, whose control is LapInPlace.
- **#2 (Name Color hint):** `Meta.Wardrobe.Hints.NameColor` = "Your name above your head", plus `Notes.NameColor`.
- **#3 (Drop Trail hint):** `Hints.DropTrail` = "Follows you as you run".
  - For #2 and #3, the room-only copy ships with Release 2. `LockerHints` stays, because it is live copy on the off path.
- **#4 (stage light):** stage-away lighting + WardrobeGrade + CastShadow off + faint lights. Proven by C133 Light (frames).
- **#5 (clone's name tag on phones):** NameTag.Build on the clone and the copy's tag destroyed. C133 Parity asserts the tag is Enabled under `_SetPhone(true)`.
- **#6 (Wear all pacing):** the paced queue confirmed on `Cos_<slot>`. Proven by C133 Wear, whose control is WearAllUnpaced.

## Script Modifications

**New scripts:**

| Script (mirror path) | Class | Purpose (section) | Requires |
|---|---|---|---|
| ReplicatedStorage/Shared/Wear.luau | ModuleScript | kit attach, trail, Worn (2) | Config, Theme, KitAssets |
| ReplicatedStorage/Shared/NameTag.luau | ModuleScript | the tag builder (3) | Config, Theme |
| ReplicatedStorage/Shared/ClassKits.luau | ModuleScript | A1/A2 rule (4) | Config |
| ReplicatedStorage/Shared/WardrobeRules.luau | ModuleScript | pure room decisions (4) | Config, ClassKits |
| StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau | ModuleScript | the room (7) | Config, Theme, Net, KitAssets, Wear, NameTag, ClassKits, WardrobeRules, UIKit, Icon3D, Sfx, RewardFx, WalletDisplay, WardrobeStage, WardrobeLayout |
| StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau | ModuleScript | the 3D half (7) | Config, Theme, Wear, NameTag, WardrobeRules, CharacterRig, ClassGear, RigPreview, AnimationPlayer, CharacterSkin, RewardFx, Sfx |
| StarterPlayer/StarterPlayerScripts/Controllers/WardrobeLayout.luau | ModuleScript | layout rows and keep/restore (6) | Theme, WardrobeRules |
| StarterPlayer/StarterPlayerScripts/Controllers/WardrobeProbe.luau | ModuleScript | Studio-only client evidence (Checks) | the above plus UIKit, HubLighting, PhoneLayout |
| ServerStorage/VoxelTest/WardrobeHarness.luau | ModuleScript | C133 part 1 server side (Checks) | Config, Theme, KitAssets, Wear, NameTag, ClassKits, WardrobeRules, CosmeticService, CrateService, StatsService._Test, Net, BotHarness.Extend |

**Modified scripts:**

**Theme** (ReplicatedStorage.Shared.Theme)
- CURRENTLY: three round switches true; `KIT_ART_ENABLED = IS_STUDIO`; no Wardrobe block.
- CHANGE: section 1's local; the `Wardrobe` block (Config).
- READS: nothing new.
- EDGE CASES: deep-frozen. KitArt, Voxel3D, Cutscene and Phone are byte-identical. Check it by `.Source` (the Edit VM caches modules).

**MetaConfig** (ReplicatedStorage.Shared.MetaConfig)
- CURRENTLY: LockerTabs, SlotLabels, SectionChips, LockerHints, SeenCamera (the old Locker).
- CHANGE: a new `Wardrobe` block after `SeenCamera` (line 1227, Config). Everything existing is untouched.
- EDGE CASES: serialized with K2's and Slice 10's MetaConfig edits. Re-read the Studio source first.

**CosmeticService** (ServerScriptService.Server.Services.CosmeticService)
- CURRENTLY: 8a's kit branch in `attachModel` (lines 111-113) and the kit-only guards (210-213, 237-240).
- CHANGE:
  - (a) requires after line 33: `NameTag`, `Wear`;
  - (b) `attachCape`, after its guard (203): `if KitAssets.IsKitOnly(id) then Wear.Attach(character, "Cape", id) return end`; delete 210-213;
  - (c) `attachHead`, after 230: the same with "Head"; delete 237-240;
  - (d) `attachModel` 111-113 back to `local template = slotFolder and slotFolder:FindFirstChild(id)`;
  - (e) `attachTrail`, after 257: `if Wear.Enabled() then Wear.AttachTrail(character, id) return end`;
  - (f) `refreshVipBadge`, after 306: `if Wear.Enabled() then NameTag.SetVip(tag, Participant.IsPlayer(p) and p:GetAttribute(TAG.VipAttribute) == true) return end`;
  - (g) `AttachNameTag`, after 347:
    ```lua
    if Wear.Enabled() then
    	NameTag.Build(head, {
    		Name = Participant.DisplayName(p),
    		Color = teamColor or (if nameRow then nameRow.Color else nil) or Color3.new(1, 1, 1),
    		Title = if Participant.IsPlayer(p) and titleRow then titleRow.Name else nil,
    	})
    	refreshVipBadge(p, character)
    	return
    end
    ```
  - (h) header lines 9-13: "With Theme.KitArt on, hat, cape, trail and tag come from Shared.Wear and Shared.NameTag, the code the dressing room's clone uses".
- READS: KitAssets, Wear, NameTag.
- EDGE CASES: with the switch off, every new branch is false, so the pre-8a text runs. With it on, the worn Models keep the names Cosmetic_Head and Cosmetic_Cape, the CapeJoint is unchanged and clearWorn is unchanged, so C30, C40, C125 Hat, C127 and C130 WearOnly hold.
- INTERACTION: DressBotLook follows. Locker_Equip and equip() are unchanged.

**RigPreview** (Controllers.RigPreview)
- CURRENTLY: `Clone` strips BillboardGui, Trail, ParticleEmitter and Beam.
- CHANGE: insertions only: `local STAGE_STRIPPED = { "LuaSourceContainer", "ForceField", "Sound" }` after line 47; `function RigPreview.CloneForStage(): Model?` after line 124 (cloneCharacter; strip STAGE_STRIPPED; CanCollide, CanQuery and CanTouch off; tags removed; Humanoid display off and `EvaluateStateMachine = false`; `CharacterSkin.Apply`); a header line.
- EDGE CASES: no existing function changes. Live never calls it.

**AnimationPlayer** (Controllers.AnimationPlayer)
- CURRENTLY: preview speed comes from the root's velocity (0 when anchored); the cape goal is `CapeBaseDeg + swing`.
- CHANGE: insertions only:
  - constants `local PREVIEW_SPEED = Theme.Wardrobe.Rig.SpeedAttribute` and `local PREVIEW_CAPE = Theme.Wardrobe.Rig.CapeAttribute`;
  - in `updateBase`, after line 664: `local told = if rig.Preview then rig.Model:GetAttribute(PREVIEW_SPEED) else nil; if type(told) == "number" then speed = told end`;
  - in `applyCape`, after `local goal = ...` (line 820): `local extra = if rig.Preview then rig.Model:GetAttribute(PREVIEW_CAPE) else nil; if type(extra) == "number" then goal += extra end`.
- EDGE CASES: only `rig.Preview` rigs, and only WardrobeStage sets the attributes, so player, bot and cutscene rigs are untouched.
- Regression: C60, C162, C125.

**MetaUI** (Controllers.MetaUI)
- CURRENTLY: today's Locker.
- CHANGE: insertions only.
  - M1, after line 54: `local Wardrobe = if Theme.Wardrobe.Enabled then require(script.Parent:WaitForChild("Wardrobe")) else nil`.
  - M2, in `openPanelNamed`, after the guard at 565-567:
    ```lua
    if Wardrobe and Wardrobe.Owns() and name ~= "LockerPanel" then
    	Wardrobe.Close("panel", function() openPanelNamed(name) end)
    	return
    end
    if Wardrobe and name == "LockerPanel" and Wardrobe.On() and Wardrobe.TryOpen(panel) then
    	return
    end
    ```
  - M3, top of `closePanels` (after `if not panels then return end`): `if Wardrobe and Wardrobe.Owns() then Wardrobe.Close("close", nil) return end`.
  - M4, top of `renderers.LockerPanel`: `if Wardrobe and Wardrobe.Owns() then Wardrobe.Render() return end`.
  - M5, in `sync3D`, after the `if name ~= "LockerPanel"` block (line 377): `if Wardrobe and name == "LockerPanel" and Wardrobe.Owns() then Wardrobe.Sync3D() return end`.
  - M6, in `renderHud`, after line 1507 inside its `if`: `if Wardrobe and Wardrobe.HidesHud() then root.Enabled = false end`.
  - M7, top of `setRevealOpen`: `if open and Wardrobe and Wardrobe.Owns() then Wardrobe.Close("reveal", nil) end`.
  - M8, top of `setCutsceneHidden`: `if hidden and Wardrobe and Wardrobe.Owns() then Wardrobe.Close("reveal", nil) end`.
  - M9, in `MetaUI.Init` after `Rewards.Init` (line 1879): `if Wardrobe and panels then Wardrobe.Init(panels, { ... }) end`, with `BeginRoom`/`EndRoom` exactly as section 7 says (setTray, leavePanel or setVisible for the other panels, HideScrim, TestPricesNote, sound, touchWasEnabled, onModal, openPanel, syncPlayPulse / openPanel nil, touch restore, onModal, sync3D(nil), renderHud, syncPlayPulse); `OpenPanel = openPanelNamed`; `OpenIndex` (indexPage, then open); `View = view`; `RenderHud = renderHud`; `SetStageAway` (`if Theme.Polish.Enabled then player:SetAttribute(Config.Anim.Polish.CutsceneAttribute, on) end`, so MetaUI stays its one writer); `Busy = function() return cutsceneHidden or revealOpen end`.
  - M10, in the Studio block (line 1988): `if Config.IsStudio then require(script.Parent:WaitForChild("WardrobeProbe")).Init({ Wardrobe = Wardrobe, Open = ..., Close = closePanels, OpenName = function() return openPanel end }) end`.
  - M11, in `_Test`: `Wardrobe = function() return if Wardrobe then Wardrobe.Debug() else nil end`.
  - Header: one line naming the room.
- EDGE CASES:
  - TryOpen false (no stage or character) falls through to today's Locker.
  - A station E while inside is "another panel"; the Locker's own E is a no-op.
  - M7 runs before `ChestCutscene.Start` saves its camera, because Rewards calls setRevealOpen(true) first (Rewards.luau:845-846).
- INTERACTION: Rewards toasts still show over the stage, because `cutsceneHidden` (the local) is never set by the room.

**MetaHarness** (ServerStorage.VoxelTest.MetaHarness)
- CURRENTLY: loads KitArtHarness last (4187-4198).
- CHANGE: after it, the same FindFirstChild + pcall load of `WardrobeHarness` with `{ Evidence = clientEvidence, Mark = mark }`; header line 21.

**Edit chunks (not mirrored):**
- world/47 and ui/33 (sections 5 and 6);
- world/47v (Checks);
- ui/99: clone `WardrobeLayout` into `VW_MobileCheckKit`, and `WardrobeRules` and `ClassKits` into its `Shared` copy, then the new `room()` block (Checks).

**Not edited:** StatsService (S2 byte-identical), Net, ReceiptService, StoreService, ClassKitService, CrateService, KitAssets, KitArt, ChestCutscene, HubLighting, PhoneLayout, TouchActions, ClientMain, UIKit, Icon3D, CutsceneProbe, TrainingProbe, KitArtHarness, KitHarness.

## Data Flow

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Locker_Equip (reused, unchanged) | RemoteEvent | C→S | `slot: string, cosmeticId: string or false` | existing: `RateLimiter.Guard(player, "Locker_Equip", true, true)` (gap `Gaps.Default` 0.25 s; loaded; in the hub); slot in `Meta.Slots`; `RateLimiter.IsId`; row exists and `row.Slot == slot`; owned or Free (else Error "notowned"); no-op if already equipped | `StatsService.Apply` Set `Equipped.<slot>`, then `CosmeticService.Dress` (now through Wear and NameTag); mirror `Cos_<slot>` |

- **No new remote.** Try-ons, turning, shots, the lap and the layout are client-local display. The client sends only today's equip intent: a slot and an owned id, or false.
- **Server → client:** `Profile_Sync` (the view: Owned, Equipped, Level, Store, PaidRandomAllowed, Offers) and the `Cos_<slot>` attributes (the room's confirmation), both unchanged; `Pass_VIP` (the clone's VIP badge); `PaidRandomAllowed` (chest lines); `DevKitSale` (Studio only, written by KitHarness).
- **Client-only attributes:** the CutsceneHidden player attribute (MetaUI), the stage's `Shot`/`TryOns`/`Turn`/`Chip`, LockerPanel's `Layout`/`Sheet`, WardrobeOffer's four, and the clone's `PreviewSpeed`/`PreviewCapeDeg`.
- **Player data:** no change. Schema v3 holds, and StatsService is byte-identical. `Equipped.Outfit` is never written (Outfit is not in `Meta.Slots`; A3 leaves v3 or v4 to Slice 10).

## Config (new rows only)

**`Theme.Wardrobe`** (Theme.luau, after `KitArt`; frozen with Theme):
```lua
Wardrobe = {
	Enabled = WARDROBE_ENABLED and KIT_ART_ENABLED and POLISH_ENABLED and VOXEL3D_ENABLED,
	AssetName = "Wardrobe", CloneName = "WardrobeClone", StagePosition = Vector3.new(0, 5000, 600), -- 600 from the Vault
	Required = { "Origin", "Anchor_Clone", "Anchor_Dummy", "Anchor_Board", "Anchor_Mannequin", "Turntable", "WearRing",
		"Mannequin", "Dummy", "Easel", "Lights" },
	Attributes = { Shot = "Shot", TryOns = "TryOns", Turn = "Turn", Chip = "Chip", Layout = "Layout", Sheet = "Sheet",
		OfferSource = "OfferSource", OfferId = "OfferId", Prompted = "Prompted", OpenedFrom = "OpenedFrom" },
	Rig = { SpeedAttribute = "PreviewSpeed", CapeAttribute = "PreviewCapeDeg" },
	Room = { CameraBox = { Min = Vector3.new(-16.5, 1, -16.5), Max = Vector3.new(16.5, 20.5, 9.5) } },
	Boxes = {
		Full = { Center = Vector3.new(0, 4.4, 0), Size = Vector3.new(8, 7.4, 8) },
		Wide = { Center = Vector3.new(0, 4.6, 0), Size = Vector3.new(10, 8, 10) },
		Upper = { Center = Vector3.new(0, 5.6, 0), Size = Vector3.new(2.8, 3.6, 2) },
		Head = { Center = Vector3.new(0, 6.25, 0), Size = Vector3.new(1.8, 1.8, 1.8) },
		HeadHat = { Center = Vector3.new(0, 6.7, 0), Size = Vector3.new(2.4, 2.7, 2.4) },
		Tag = { Center = Vector3.new(0, 6.4, 0), Size = Vector3.new(3, 6.2, 1.5) },
		Lap = { Center = Vector3.new(0, 3.5, 0), Size = Vector3.new(14, 7, 14) },
		Fx = { Center = Vector3.new(-1.8, 4, -0.6), Size = Vector3.new(11, 8, 8) },
		Frame = { Center = Vector3.new(-3, 4, 1.5), Size = Vector3.new(14, 8, 9) },
		Board = { Center = Vector3.new(-8.5, 4.4, 3), Size = Vector3.new(4.4, 3.4, 0.6) },
	},
	Shots = { -- Detail: the box for the expanded phone strip; Follow: centred on the moving clone
		Full = { Box = "Full", Detail = "Upper", Yaw = 30, Pitch = -12, Fov = 50, Margin = 0.1 },
		Face = { Box = "Head", Detail = "Head", Yaw = 8, Pitch = 0, Fov = 42, Fill = 0.45 },
		Head = { Box = "HeadHat", Detail = "HeadHat", Yaw = 32, Pitch = -6, Fov = 42, Fill = 0.55 },
		Back = { Box = "Full", Detail = "Upper", Yaw = 24, Pitch = -12, Fov = 50, Margin = 0.1, Turn = 160 },
		Outfit = { Box = "Full", Detail = "Upper", Yaw = 30, Pitch = -12, Fov = 50, Margin = 0.1, SpinSeconds = 4 },
		Tag = { Box = "Tag", Detail = "Head", Yaw = 0, Pitch = 0, Fov = 46, Margin = 0.1 },
		Trail = { Box = "Lap", Detail = "Follow", Yaw = 24, Pitch = -30, Fov = 52, Margin = 0.06 },
		Fx = { Box = "Fx", Detail = "Upper", Yaw = 8, Pitch = -10, Fov = 46, Margin = 0.1, FaceAnchor = "Anchor_Dummy" },
		Frame = { Box = "Frame", Detail = "Board", Yaw = -20, Pitch = -8, Fov = 50, Margin = 0.1, PhoneBox = "Board", MinRowPx = 14 },
		Wide = { Box = "Wide", Detail = "Upper", Yaw = 30, Pitch = -12, Fov = 54, Margin = 0.12 },
	},
	ChipShots = { Skin = "Full", Hair = "Face", Eyes = "Face", Head = "Head", Outfit = "Outfit", Cape = "Back",
		NameColor = "Tag", Title = "Tag", Frame = "Frame", KillMessage = "Fx", DropTrail = "Trail",
		KillFx = "Fx", Aura = "Wide", WinFx = "Full" },
	Camera = { FovMin = 40, FovMax = 60, OpenPull = 1.3, ZoomMin = 0.6, ZoomMax = 1.6, WheelStep = 0.1,
		NominalViewport = Vector2.new(1920, 1080) }, -- used while the viewport is unset (Theme.Kit.ViewportUnsetMax)
	Turn = { DegreesPerPixel = 0.45, GlideSeconds = 0.35, ButtonSeconds = 0.6, Front = 0, Side = 90, Back = 180,
		TickDegrees = 30, TicksPerSecondMax = 4, KeyDegreesPerSecond = 120, StickDegreesPerSecond = 180 },
	Lap = { Radius = 6, Speed = 16 }, -- Config.Character.WalkSpeed; about 2.4 s a lap
	Cape = { SwayDegrees = 3, SwaySeconds = 2.4, SwingPerDegreePerSecond = 0.05, SwingMax = 20, SettleSeconds = 0.6 },
	Clips = { Flex = "Kill_Flex", FlexEverySeconds = 4, Win = "Win_Dance1" },
	Times = { Cut = 0.12, Uncover = 0.14, Settle = 0.75, CloseCut = 0.12, CloseUncover = 0.14, ReducedFade = 0.15,
		HintSeconds = 4, PopSeconds = 0.18, OfferReturn = 1 },
	Wipe = { Color = hex("#F0A020"), Stagger = 0.08, TileSeconds = 0.04, Rows = 5, MaxCols = 14, Overlap = 1.04,
		StudTile = UDim2.fromScale(0.5, 0.5), StudTransparency = 0.2, DisplayOrder = 30 },
	Grade = { Name = "WardrobeGrade", Brightness = 0.02, Contrast = 0.05, Saturation = 0.04, TintColor = hex("#FFF8F0") },
	Lights = { Key = 0.6, Rim = 0.5, Candle = 0.5, CandleRange = 8 },
	Sparkle = { Template = "RaritySparkle", Count = 12, LowEndCount = 6 },
	Ring = { Cubes = 24, Rise = 1.5, Seconds = 0.6 },
	WearAll = { GapMargin = 0.1, ConfirmSeconds = 2 },
	Edges = { TryOn = hex("#3FE6FF") },
	Board = { PixelsPerStud = 50, RowTextSize = 22, RowStuds = 0.44, YouRow = 2 },
	Sounds = { Open = { "WardrobeOpen" }, Close = { "UiClose", "WardrobeClose" }, Tab = { "UiTab" }, TryOn = { "TryOn" },
		Wear = { "Equip", "Wear" }, TakeOff = { "TakeOff" }, Tick = { "TurnTick" }, Button = { "UiClick", "Swish" },
		Room = "RoomTone" },
	Layout = { --[[ section 6 table, as rows: Side, Collapsed, Expanded per element; ListShare 0.31, ListMin 380,
		ListMax 560, Margin 8, SheetCollapsed 120, SheetExpanded 210, ActionColumn 196, MainButton 196x56,
		CardSide (0.5,-4,0,86), CardPhone 134x56 ]] },
	Budgets = { StageParts = 300, RoomParticles = 24 },
},
```

**`Meta.Wardrobe`** (MetaConfig.luau, after `SeenCamera`; player text and lists, read only by the room):
```lua
Wardrobe = {
	Groups = {
		{ Id = "Look", Label = "Look", Icon = "Slot_Head", Chips = { "Skin", "Hair", "Eyes", "Head", "Outfit", "Cape" } },
		{ Id = "Name", Label = "Name", Icon = "Slot_NameColor", Chips = { "NameColor", "Title", "Frame", "KillMessage" } },
		{ Id = "Effects", Label = "Effects", Icon = "Slot_DropTrail", Chips = { "DropTrail", "KillFx", "Aura", "WinFx" } },
	},
	DefaultGroup = "Look", DefaultChip = "Skin",
	ChipLabels = { Skin = "Skin", Hair = "Hair", Eyes = "Eyes", Head = "Hats", Outfit = "Outfit", Cape = "Cape",
		NameColor = "Name Color", Title = "Title", Frame = "Frame", KillMessage = "Kill Message", DropTrail = "Drop Trail",
		KillFx = "Kill Effect", Aura = "Aura", WinFx = "Win Effect" },
	Hints = { Skin = "Your body and clothes", Hair = "Your hair", Eyes = "Your eyes", Head = "Sits on your head",
		Outfit = "Over your clothes", Cape = "Hangs from your shoulders", NameColor = "Your name above your head",
		Title = "Under your name, above your head", Frame = "Around your card on boards and the feed",
		KillMessage = "In the feed when you win a fight", DropTrail = "Follows you as you run",
		KillFx = "When you win a fight", Aura = "Around you in the town", WinFx = "When you win a match" },
	Notes = { NameColor = "Team matches show your team's colour", Hair = "Hat off while you style",
		Eyes = "Hat off while you style", Aura = "Shows in the town only" },
	Copy = { TryingOn = "Trying on", Owned = "Owned", Wearing = "Wearing", ModelComing = "Model coming", New = "NEW",
		Wear = "Wear", WearAll = "Wear all (%d)", TrayPill = "Trying on %d · Wear all", BackToMine = "Back to mine",
		TakeOff = "Take off", OwnedLine = "%s · owned", OnYouLine = "%s · on you",
		OutfitLine = "Shows in matches when you play the %s", ChestLine = "%s: %s per open",
		TwoChestLine = "%s %s · %s %s per open", ChestBlocked = "%s: not available here", ChestButton = "%s ›",
		ChestsButton = "Chests ›", ShopLine = "In the Shop this week: %s", ShopButton = "Shop ›",
		IndexLine = "Index reward: find every item", IndexButton = "Index ›", OfferButton = "%s ›",
		Percent = "%.2f%%", TurnHint = "Drag to turn you", MatchLook = "In a match as %s", Front = "Front",
		Side = "Side", Back = "Back", Title = "LOCKER", Remove = "×" },
	ChestShort = { Wood = "Wood", Gem = "Gem" },
	Feed = { Victim = "Practice Dummy" },
	Board = { Title = "TOP KILLS", Rows = { { Name = "MapleMauler", Value = 41 }, { Name = "", Value = 37 },
		{ Name = "PixelPike", Value = 29 } } }, -- the empty name is you
	MannequinCape = "Cape_Red",
},
```

**`Theme.lua` local:** `WARDROBE_ENABLED = IS_STUDIO`, boolean. Read by `Theme.Wardrobe.Enabled` only. It is the switch.

**Sound rows (Game Master step G):**
- `Meta.Audio` rows `{ Id, Volume, Speed }` and `Config.Audio.ExistingGroups` entries (Ui, with RoomTone in an ambient group and looped) for WardrobeOpen, WardrobeClose, TryOn, Wear, TakeOff, TurnTick, Swish and RoomTone.
- Roblox-authored library audio only, each id added to `content/assets.json` `verified` (C3).
- Until the rows land, these keys are silent.

## Existing System Interactions

- **Live:** none. See section 1.
- **CosmeticService, players and hub bots (switch on):**
  - worn Models keep their names; clearWorn's names are unchanged (Wear uses Cosmetic_Head, Cosmetic_Cape, Cosmetic_Trail and CosmeticTrailA/B);
  - the CapeJoint Motor6D sits on the Handle; the tag is property-identical (C133 Parity).
  - Re-run C30, C40, C125 Hat, C127 and C130 8/8.
- **The cutscene:**
  - it cannot run while the room is open (M7 and M8 close it first);
  - its CutsceneWarm chests sit at (0, 4940, 0), 600 studs from the room;
  - it reuses the same attribute, written by MetaUI only.
- **HubLighting:** Cutscene state (GoldenHour) while the room is open; back to HubTown (SunnyDay) at the close cut. Untouched.
- **InteriorFade, HubWorldFx, HubShowpieces, ModeStatues, AudioMusic, Stance, ViewModel and TouchActions:** their existing CutsceneHidden branches. Untouched.
- **PhoneLayout:** keeps hiding the town character's own tag. The clone is not watched and its tag is built Enabled.
- **ClientMain.applyModal:** `metaModal` stays true from BeginRoom to EndRoom: Interact off, TouchActions hidden, the mouse freed by the 1 px modal button.
- **MatchCamera:** acts only on a Custom camera, so it is idle while the camera is Scriptable.
- **Icon3D:**
  - the room mounts cards itself; while inside, other panels' trees are released (sync3D);
  - there is no IconKey in the saved room GUI;
  - low-end devices keep the atlas.
- **UIKit:** LockerPanel's panel state is never created by room mode; WardrobeLayout keeps and restores its pose. `UIKit.SelectTab`, `Stagger`, `GhostCards`, `SetButtonState`, `SetTextGradient` and `SetFrameStroke` are reused.
- **ClassGear:** used on the clone only for "In a match as". HatSkips is unchanged.
- **K1:** ClassKitService's `Offers` view field feeds A2. `DevKitSale` is read only under `Config.IsStudio`, on the client in Wardrobe (the reviewer greps it, as K1's risk asks).
- **K2 and Slice 10:** sections 2 and 8.
- **Slice 11:** adds the KillFx, Aura and WinFx rows and `Fx_` templates (KitAssets' Fx family); the chips then appear. The Dummy anchor and the shot rows exist.
- **Existing checks that open LockerPanel** must run with `WardrobeProbe RoomOff` (they test today's Locker, the off path):
  - CutsceneProbe: the C53 panel census, C57 Cards, C125 Cards' Locker rig, C130 WearOnly client;
  - TrainingProbe's UI-motion Locker readings;
  - TrainingHarness E_Locker/realE;
  - WorldProbe's panel list;
  - MetaHarness `rigsOpen`.
  - Moving them onto the room is a Release 2 proof item (next_planned R2-LOCKER-CHECKS).

## Checks

### C133 part 1, the dressing room (WardrobeHarness, `ServerStorage.VoxelTest` attribute `WardrobeMarks`, 13 marks)

- **How a mark passes:** each mark runs its control inside the mark, and passes only when the control failed and the real path passed. Evidence reads `controls=<n>/13 failed as expected`.
- **Client evidence:** client readings reach the server as `clientEvidence { id, json }` from `Controllers.WardrobeProbe.Run:Invoke(id)`.
- **Display:** none of the 13 needs Studio drawing. Drivers run on Heartbeat, and readings use instance properties, attributes and the pure projection, never AbsolutePosition or captures.
- **Part 2:** Slice 10 adds its own marks to the same check id under its own attribute, and its spec decides how C133 combines them.

| Mark | Side | Passes when | Control (must fail first) |
|---|---|---|---|
| Rows | server, pure | `WardrobeRules.ValidateRows()` and `Wear.Validate()` are empty: the 14 slots sit in 3 groups exactly once (Look 6, Name 4, Effects 4); every chip has a ChipShots row, a Hint and a ChipLabels row; every shot row's Box/Detail is a Boxes key and its Fov is in [40, 60]; `Hints.NameColor`/`DropTrail` are the fixed copy; WearAll gap ≥ `Gaps.Locker_Equip or Gaps.Default`; Uncover > Cut; `Theme.Wardrobe.Enabled == (IsStudio and Theme.KitArt.Enabled)` | a rows copy with Head in two groups and a 70° Fov: at least 2 problems |
| Shots | server, pure | for every chip shown, at Desk (1920×1080, content (0,58) 1920×1022, Side), Phone844 (844×390, content (0,58) 844×332) and Phone772 (content (36,58) 772×332), each Collapsed (Box) and Expanded (Detail; Follow at lap angle 0): `SolveShot` fits, all 8 corners project inside the free rect less its Margin, Fov is in [40, 60], the camera is inside `Room.CameraBox`; the phone Frame shot gives `BoardRowPx ≥ 14` | the Head row with a box twice as tall at Margin 0 in the Phone772 Expanded strip: a corner outside |
| Sources | server, pure | ClassKits on fixture views. Rows as shipped, no DevSale: `ShowsInRoom` false for all 18 product-only rows to a non-owner. DevSale: the 8 outfits true, with SourceLine "Comes with the <Class> Kit". Bundle on sale (fixture): Level 9 with no Starter and no purchase false; Level 10, Starter owned or Purchased true. An owner always true; Kit titles never without ownership. `PerItem` equals `Odds / #CrateService.Pool` for every row and chest (Crown 0.93 Gem today); ActionCase lines for one-chest, two-chest, Shop and Index rows | `_SetSourceRule` stand-ins: the Release 1 rule under DevSale shows 0 outfits, and SourceAlways with rows as shipped shows 18. Both must be flagged |
| OffPath | client + server | `_SetEnabled(false)`, then the real MetaUI open of the Locker: Body visible; `SeenByOthers.PreviewWorld` holds 1 Model; camera Custom with its CFrame unchanged (±0.001); 0 `WardrobeClone`; no stage under the camera; WardrobeList, StageControls and WardrobeOffer hidden; CutsceneHidden unchanged; old cards read "Tap to wear"/"Equipped". Then close and `_SetEnabled(nil)` | the same readings with the room on differ in at least 5 |
| Open | client | after the station open: within 0.3 s of the cut, camera Scriptable; `CurrentCamera.Wardrobe` pivot at StagePosition; exactly 1 `WardrobeClone` at Anchor_Clone; HubHud.Enabled false; TouchControlsEnabled false; CutsceneHidden true; `HubLighting.State().state == Meta.Hub.World.Lighting.Cutscene`; local root Anchored; LockerPanel Layout "Side", TitleBar and Body hidden; the clone's NameTag Enabled with the equipped title | `_Break("NoCut")`: the camera stays Custom |
| Turn | client | `_Act("Turn", 200)`: turntable `Turn` +90 ±1, the clone's root yaw equal, the camera CFrame unchanged; Front, Side and Back reach 0, 90 and 180 within 0.7 s; `_Act("Key", "Right")` for 0.5 s adds 60 ±10; TurnTick ≤ 4 a second | `_Break("CameraTurns")`: the camera moves |
| TryOn | client + server | for every chip shown, one owned and one locked row through `_Act("Card")`: Head/Cape/Outfit as Cosmetic_<slot> with KitKey == id; look slots as `Look<Slot>` == id; NameColor/Title in NameLabel.TextColor3/TitleLabel.Text; Frame as Row2.FrameStroke.Color; KillMessage as FeedLine.Text; DropTrail as a Trail with the row's colours. On Hair and Eyes no Cosmetic_Head, and it comes back after. Server: `Equipped` deep-equal and every `Cos_*` unchanged; the harness's Locker_Equip listener saw 0 events | `_Break("TryOnEquips")`: at least 1 event (then restored) |
| KitOnly | client | every Head and Cape row tried on: the clone's piece is a Model with `KitKey == id` from `Assets.Wearables` (KitStandIn or KitDigest present); 0 BaseParts under the stage named `Head_*`/`CapeMesh_*` or with a MeshId equal to an `Assets.Models` Head_/CapeMesh_ template; the mannequin wears Cape_Red the same way | the client renames `Assets.Wearables.Head_Beanie` locally: the try-on gives no Cosmetic_Head, the card reads "Model coming", `KitAssets.Debug().warned` has Head_Beanie, and "every Head row worn" is flagged (restored after) |
| Parity | server + client | `Wear.Worn(town character)` (server) equals `Wear.Worn(WardrobeClone)` (client) for Head and Cape: KitKey, Anchor, Handle ±0.001, Parts, Joint C0/C1. `NameTag.Describe(server tag)` equals the clone's, Enabled aside; under `UIKit._SetPhone(true)` the clone's tag is Enabled and the town tag disabled. Server TagParity: the on-path tag equals the off-path tag (`KitAssets._SetEnabled(false)` + AttachNameTag) on every property | a scratch rig with the cape at `CapeJointC0 * (0, 0.1, 0)` must differ |
| Wear | client + server | Wear one: `Cos_Head` == Head_Beanie within 1 s, card "Wearing", `ringPlays` +1. Wear all with Cape_Red and Title_Rookie owned plus Head_Crown locked: both confirmed within 2.5 s, Head_Crown still in the tray with its lock, the server log has 2 events at least 0.25 s apart. Take off gives "" | `_Break("WearAllUnpaced")`: the second is dropped and not confirmed |
| Trail | client | on Drop Trail with a trail tried on: over 1 s of Heartbeat samples the root moves ≥ 8 studs; a Trail is Enabled on both root attachments; the root stays at 6 ±0.5 from Origin | `_Break("LapInPlace")`: < 1 stud |
| Close | client | four exits (CloseButton, Q via closePanels, a harness Bed Wars start, a harness reset) each restore the saved CameraType, CameraSubject, FieldOfView, CFrame (±0.001) and Focus; leave 0 `WardrobeClone` in the DataModel and no stage under the camera; HubHud.Enabled true; TouchControlsEnabled and root Anchored as before; CutsceneHidden false; LockerPanel's kept properties restored and TitleBar and Body visible; room containers hidden; WardrobeOffer hidden with empty attributes | `_Break("KeepStage")`: the stage stays under the camera |
| Phone | client (+ Edit ui/99) | `UIKit._SetPhone(true)`, then open: Layout "Sheet", Sheet "Collapsed"; `_Act("Handle")` gives Expanded, the camera reframes (Shot unchanged, CFrame different); `_Act("Stage")` gives Collapsed; WardrobeList Size offset Y 120/210; TouchControlsEnabled false; the TouchActions holder not visible; ui/99's room block passes (evidence copied from its last Edit run) | `_Break("TouchOn")`: TouchControlsEnabled true is flagged; ui/99 on a rows copy with a 200 px collapsed sheet fails "≤ 40%" and "≥ 55%" |

**Frames needed** ("C133 Frames", not in WardrobeMarks). These run in the frames session with the display awake (ask below).

| Reading | Passes when |
|---|---|
| Light (issue #4) | stills at 0.5 s and 20 s after the cut (`T-Interactive/tools/capture-studio.ps1`): the mean RGB over the clone's projected box differs by ≤ 4/255 per channel, and a white and an Emerald card read true by eye. Control: `_Break("WorldLight")` (shell CastShadow on, no stage-away) differs by more |
| Test 7 | `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)` ≤ 150 MB with the room open, after visiting every chip |
| Glyphs | `›`, `×` and `·` captured in the room's font. If one shows a box, its copy row changes to `>`/`X` (one row each) |
| Look | stills of Full, Back, Head, Trail, Fx and Frame, plus phone Collapsed and Expanded at 844×390, for the Game Master to set against the board (hats and capes are 8a stand-in boxes until Slice 10) |

**Edit readings:**
- **world/47v_wardrobe_verify.luau** (luau-scripter; read-only; no requires; JSON `{ W1, W2, W3, controls }`):
  - W1 Stage: the Model, PrimaryPart and every Required child; ≤ 300 BaseParts; every one Anchored, CanCollide/CanQuery/CanTouch false and CastShadow false; no script, Sound, Kit* attribute or Glow Enabled; WearRing exactly 24; Easel.Board.BoardGui with Header and Row1-3 (Name, Value, FrameStroke); Mannequin.Torso 1.5×2.25×0.75; the six shell faces cover the interior box.
  - W2 Gui: the four new LockerPanel names exist; every room container is hidden; no IconKey, Sample or TextBox; no name from the old-Locker list in section 6; buttons ≥ 44×44; every WardrobeOffer child name per the K2 contract.
  - W3 Switch: Theme.Source holds `local WARDROBE_ENABLED = IS_STUDIO` (or `= true` with `EXPECT_RELEASE2`) and the Enabled row once each; MetaUI.Source holds `local Wardrobe = if Theme.Wardrobe.Enabled then` once.
  - Controls on detached fixtures: a CanCollide part, a room `ItemGrid` descendant, and a source string with `= true`, each flagged.
- **ui/99 `room()` block** (luau-scripter), at W 772 and 844, H 332, on clones in fixed frames, through `WardrobeLayout.Enter`/`Apply`:
  - collapsed cover ≤ 40%; free stage ≥ 55% of the content height;
  - each chip's solved box inside the free rect; nothing outside the content area (the top band and notch insets);
  - the MainButton's centre inside the jump zone (x > W−180, y > H−180), which is allowed here because touch controls are off;
  - buttons ≥ 44×44; text ≥ 14 px;
  - the Frame shot's rows ≥ 14 px; the expanded sheet inside 772×332;
  - WardrobeOffer at the expanded footprint with Gem/Robux 196×56 in the jump corner.
  - The existing runs are unchanged: room containers stay hidden there.

**Updates to existing checks:**
- **`c114Wardrobe`** (new WardrobeHarness handler, loaded with the switch on or off), read at the release preflight's live-parity boot:
  - `Theme.Wardrobe.Enabled` false;
  - the client probe `C133Off114`: `MetaUI._Test().Wardrobe()` is nil; a Locker open is today's path (SeenByOthers clone, camera Custom); no `Wardrobe` under the camera; the CutsceneHidden attribute is never written by a Locker open.
- **Regression set** (same session as C133): C30, C40, C50, C51, C52, C53, C57, C60, C62, C81, C87, C89, C125, C127, C130 (8/8), C150's K1 marks, C162, and the on-state readings of c114Gear/c114Kit. Every Locker-opening one runs under `RoomOff`.

## Build Order (one Studio writer under the DevPlayLock)

0. **Preconditions (Game Master):**
   - no game running on Aiden's PC; the DevPlayLock claimed;
   - `list_roblox_studios` re-listed (Team Create drops change the id);
   - the Source hashes of the 7 scripts to modify equal the mirror at 72fd7788;
   - Studio drawing is needed only for step 9.
1. **Game Master, off-Studio, parallel:** pick 8 Roblox-authored library sounds, verify them, add them to `content/assets.json`, and prepare the Meta.Audio and Config.Audio rows (applied in step 3 by luau-scripter, or later; silent until then).
2. **experience-designer `Mode: build`:**
   - write and run `world/47_wardrobe_stage.luau` in Edit; expect `parts ~160 worldkit 14 anchors ok shell closed`;
   - write and run `ui/33-wardrobe.luau`; expect the four names created and HubPanels descendant counts reported.
   - Commit both chunks.
   - Names are fixed here, so step 3 can run in parallel.
3. **luau-scripter:**
   - Theme (the local and the block), then MetaConfig (`Meta.Wardrobe`; sound rows if step 1 is ready); read back by `.Source`, last 10 lines and the `--!strict` header;
   - then Shared Wear, NameTag, ClassKits, WardrobeRules;
   - then the CosmeticService on-path move.
4. **luau-scripter:** write `world/47v_wardrobe_verify.luau` and run it: W1-W3 pass, 3 controls flagged. Any W1 or W2 failure goes back to experience-designer.
5. **luau-scripter:** RigPreview.CloneForStage, then the AnimationPlayer reads.
6. **luau-scripter:** WardrobeLayout, WardrobeStage, Wardrobe, WardrobeProbe, then the MetaUI insertions M1-M11, each file read back.
7. **luau-scripter:** WardrobeHarness, the MetaHarness load, and the ui/99 room block; run ui/99 in Edit (room block PASS).
8. **luau-scripter play session:** the walkthrough below (WardrobeMarks 13), the regression set, and a console clean of `[Wardrobe]`/`[WardrobeStage]`/`[KitAssets]` lines. Stop play.
9. **Frames session** (Game Master, display awake, Aiden's OK): C133 Frames (Light, Test 7, Glyphs, Look stills).
10. **Game Master chain:**
    - mirror, then `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/voxelwars` (S2 clean: StatsService byte-identical);
    - luau-reviewer (diff discipline: MetaUI, RigPreview and AnimationPlayer insertions only; CosmeticService exactly (a)-(h); the DevKitSale reads under Config.IsStudio);
    - ui-designer polish of the room GUI and WardrobeCard (visual only: never Names, Visible, layout-row properties or attributes), then ui/99 again;
    - roblox-playtester Tests 1-8 (Test 4: world/47v W1; Test 5: the room GUI; Test 6: rows and attributes; Test 7: from step 9);
    - computer-player walkthrough; commit and push; Studio save (Aiden).

## Part Budget impact

| Where | Parts | Notes |
|---|---|---|
| Workspace.Map | 0 | 2,011 stays 2,011 |
| ReplicatedStorage.Assets.Wardrobe (saved) | ~160 (target 200, cap 300) | world/47; inert while the switch is off |
| Under CurrentCamera while the room is open | stage ~160 + clone ~20 + worn ≤ 8 (Handles included) + mannequin cape 2 | client-local; 0 after close (C133 Close) |
| StarterGui (saved GUI objects) | ~75 | ui/33; run-time cards ≤ 30 per chip, destroyed at close |
| Texture memory | 0 new images | WorldKit atlases and MaterialVariants are already loaded for the town (Test 7 ≤ 150 MB) |
| Particles | ≤ 24 from the room (12 sparkles a try-on, 6 on low-end) | the town's ambient emitters pause under the stage-away attribute |

Total new Workspace parts: 0 of 5,000; reserve unchanged.

## PLAY-TEST WALKTHROUGH

**Goal:** prove in a real play session that opening the Locker takes you into the dressing room with real clicks:
- you try items on the clone without equipping them;
- Wear and a paced Wear all equip through the unchanged `Locker_Equip`;
- the trail draws on a lap;
- every exit restores the town camera;
- with the switch off the Locker is today's.

**Proof:**
- `ServerStorage.VoxelTest` attribute `WardrobeMarks` expected 13;
- `check { id = "C133" }` pass true, with evidence `controls=13/13 failed as expected`, within 10 seconds of step 17;
- read with execute_luau, datamodel "Server": `return game:GetService("ServerStorage").VoxelTest:GetAttribute("WardrobeMarks")`.

**Controls:**
- E on the HubStation-tagged part with `Station = "Locker"` (StationPrompt);
- left click on PlayerGui paths (user_mouse_input with instance_path; list them with scripts/ClientUiQuery.luau);
- Q closes a panel.
- Harness commands: Server `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<cmd>", { … }))`.
- Probe readings: Client `return game.Players.LocalPlayer.PlayerScripts.Controllers.WardrobeProbe.Run:Invoke("<id>")`, then Server `call:Invoke("clientEvidence", { id = "<id>", json = <that string> })`.

**Hazards per zone:**
- Workspace.Map (the town): none. There is no combat in the hub, and dying here is not expected.
- In `t133Exits`, the harness Bed Wars start is a scripted idle match, and the harness reset kills you on purpose (dying there is expected, once).

**Preconditions:** no game running on Aiden's PC; DevPlayLock claimed; 2a built; world/47, ui/33 and world/47v (passing) run in Edit; Studio in Edit. Studio drawing is not needed.

**Steps:**
1. Start play (`start_stop_play`, is_start true). At the spawn terrace, expect the player attribute `ProfileLoaded` true within 30 s, and no `[Wardrobe]` or `[WardrobeStage]` warning in `get_console_output`.
2. Server: `t133Begin`. Expect `{ ok = true, on = true }`. It does the following:
   - snapshots Equipped;
   - grants Head_Beanie, Cape_Red, Title_Rookie, one Frame, one Kill message and one Trail row, with Head_Crown kept unowned;
   - sets Equipped Head, Cape, Title and DropTrail to "";
   - starts the Locker_Equip listener.
3. Client: `C133Off` (it runs today's Locker with the override off and restores the override). Send it as `clientEvidence { id = "C133Off" }`.
4. Navigate to the Locker station and press E. Within 1.5 s, expect:
   - `PlayerGui.HubPanels.LockerPanel.WardrobeList.Visible` true and LockerPanel attribute `Layout` = "Side";
   - (Client) `workspace.CurrentCamera.CameraType` = Scriptable and `workspace.CurrentCamera.Wardrobe.WardrobeClone` present.
   - Then Client `C133Open`, sent as clientEvidence.
5. Click `...LockerPanel.WardrobeList.Groups.LookTab`, then `...WardrobeList.Sections.HeadChip`. Expect the stage attribute `Shot` = "Head" within 1 s.
6. Click `...WardrobeList.CardGrid.ItemCard_Head_Beanie`. Expect `...ActionBar.MainButton` text "Wear" and the clone's `Cosmetic_Head` KitKey = "Head_Beanie". On the Server, `Cos_Head` is still "".
7. Click `...ActionBar.MainButton`. Expect Server `Cos_Head` = "Head_Beanie" within 1.5 s, and the card's State "Wearing".
8. Click `...Sections.CapeChip`; expect `Turn` = 160 within 1 s. Click `...StageControls.FrontButton`; expect `Turn` = 0 within 0.7 s. Click `...StageControls.BackButton`; expect 180.
9. Click `...CardGrid.ItemCard_Cape_Red`, then `...Groups.NameTab`, `...Sections.TitleChip`, `...CardGrid.ItemCard_Title_Rookie`, then `...Groups.LookTab`, `...Sections.HeadChip`, `...CardGrid.ItemCard_Head_Crown` (locked).
   - Expect `...TryOnTray.WearAllButton` to read "Wear all (2)".
   - Click it. Within 2.5 s, expect Server `Cos_Cape` = "Cape_Red" and `Cos_Title` = "Title_Rookie", with `TryOnTray.TrayChip_Head` still present.
10. Click `...Groups.EffectsTab`, `...Sections.DropTrailChip`, then the granted trail's card. Expect `Shot` = "Trail". Client `C133Trail`, sent as clientEvidence.
11. Client `C133Turn`, `C133TryOn`, `C133KitOnly`, `C133Parity`, `C133Wear` and `C133Phone`, in order, each sent as clientEvidence with its id. Each returns `ok = true`. C133Phone restores `_SetPhone(nil)`.
12. Click `...LockerPanel.StageControls.CloseButton`. Within 0.6 s, expect `CameraType` Custom, no `WardrobeClone` anywhere, and `PlayerGui.HubHud.Enabled` true.
13. Client `C133CloseArm` (it opens the room again and records the camera).
14. Server `t133Exits`: Q, a harness Bed Wars start and stop, a harness reset, each followed by a reopen. Expect `{ ok = true, exits = 3 }`.
15. Client `C133Close`, sent as clientEvidence.
16. Server `t133Server`: Rows, Shots and Sources, plus the server halves of TryOn, Parity and Wear. Expect `{ ok = true }` within 30 s. Then `t133Tally`; expect `marks = 13, of = 13`.
17. Server: `check { id = "C133" }`. Expect pass true and `controls=13/13 failed as expected`.
18. Server `t133End`. Expect `{ ok = true, restored = true, clones = 0 }`: Equipped restored, the listener gone, the client overrides reset. Stop play (`start_stop_play`, is_start false); `get_studio_state` shows Edit.

**Abort if:**
- `ReplicatedStorage.Assets.Wardrobe`, `Controllers.Wardrobe` or `LockerPanel.WardrobeList` is missing;
- E at the Locker opens today's Locker while `t133Begin` reported `on = true` (TryOpen fell back: read the warning);
- the camera stays Scriptable after step 12;
- any purchase prompt appears;
- a second ProcessReceipt or `[Main]` boot error appears;
- schema-guard reports S2.

## Risk Areas

- **HIGH if missed: the camera or controls not restored on some exit.**
  - Mitigation: one Leave path with a pcall per step (the ChestCutscene.Stop pattern); instant synchronous close for a match, a death or a reveal; Scriptable asserted every Heartbeat only while open.
  - C133 Close covers four exits; Open and OffPath bracket it.
- **HIGH if missed: saved instances changing today's Locker.**
  - Risk: a room name collides with an old recursive lookup, or an IconKey mounts viewports live.
  - Mitigation: world/47v W2 (names, no IconKey, all hidden), C133 OffPath, `c114Wardrobe`.
- **MEDIUM: the shared "camera away" attribute.**
  - Risk: a future consumer may read it as "a cutscene is playing".
  - Mitigation: MetaUI stays its one writer; the room closes before any cutscene starts (M7, M8); the meaning is documented in MetaUI's and Wardrobe's headers.
  - If Aiden wants a room light different from GoldenHour, that needs a new HubLighting state and attribute (a small, separate change).
- **MEDIUM: world lights reaching the stage 10-20 s late** (issue #4).
  - Mitigation: faint Key, Rim and candle rows (≤ 0.6); the look carried by the preset and WardrobeGrade; C133 Light.
  - Fallback: set the rows to 0 (one Theme edit).
- **MEDIUM: regressions in checks that open the Locker.**
  - Mitigation: the `RoomOff` rule (Existing System Interactions); R2-LOCKER-CHECKS moves them to the room before the Release 2 publish.
- **MEDIUM: the MetaUI diff.**
  - Mitigation: insertions only (reviewer diff check); all bookkeeping lives in two hooks defined inside Init, after every local they use.
- **MEDIUM: the Studio-only interim states before K2 and Slice 10.**
  - Kit and bundle lines have no button (no offer hook) with DevKitSale on.
  - Outfits are try-on only (no Outfit slot).
  - Hats and capes are stand-in boxes.
  - None of these can ship: Release 2 publishes after K2 and Slice 10, and 8a's `Validate(final)` blocks stand-ins.
- **MEDIUM: GUI layout readings on a sleeping display.**
  - Mitigation: the marks read row values, Visible and attributes, never AbsolutePosition; ui/99 runs in Edit on fixed frames.
- **LOW: deviations from the locked spec**, all keeping its intent:
  - the WardrobeList container and `StageControls.CloseButton` names;
  - the phone feed line top right, following the live `Theme.Phone.MatchHud.KillFeed` row (the spec's "real spot" rule; the spec text says top left);
  - MatchLook only on the expanded phone sheet (the 40% cover);
  - no "glance up" on a hat try-on (AnimationPlayer has no neck pitch);
  - idle variety every 8-15 s (the pack rows) instead of 8-12;
  - Juniper's nod (a spec option) not built;
  - `Wardrobe.Debug()` in place of `MetaUI.Debug().wardrobe`.
- **LOW: Escape may open the Roblox menu instead of closing.** Q, Backspace and B are the guaranteed keys, as today.
- **LOW: the new glyphs `›` and `×`.** They are captured in the frames session; the fallback is one copy row each.
- **LOW: NEW markers are per session**, by design.
- **Session hygiene:**
  - no play session while a game runs;
  - a Team Create drop can lose the last edits: re-list the studio_id and re-check hashes;
  - MetaConfig edits are serialized with K2's and Slice 10's.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Save the VoxelWars place once 2a passes review and its play proof (the dressing room: 9 new scripts, 7 changed, the Assets.Wardrobe stage and the LockerPanel room GUI); live players see none of it until Release 2's publish turns Theme.Wardrobe and Theme.KitArt on", "since": "2026-11-11" }
- { "gate": "studio_ui", "ask": "Keep your display awake, with no game running, for one frames session of about 20 minutes: the dressing room's light check (stills at 0.5 s and 20 s), texture memory with the room open, the new glyphs, and look stills you can set beside the approved board (hats and capes are still stand-in boxes until Slice 10)", "since": "2026-11-11" }

ARCHITECTURE COMPLETE