# VOXELWARS WARDROBE SLICE 10 — Architecture Document
Cycle: not provided (workflow run; Release 2 "Wardrobe", Slice 10) | Studio: not provided (read-only run, no MCP; src-mirror = Studio at d2887762) | Report path: not provided (the Game Master files this message; suggested T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice10.md)
Architecture: T-Interactive/games/voxelwars/architecture-kit.md (8a), architecture-wardrobe.md (2a), reports/v1/game-master-class-kits-amendments.md (A1-A5), on disk | Task: TYPE C for Slice 10, the final wearables (16 hats, 14 capes, 8 class outfits) replacing the 38 stand-ins
Task type: C-HYBRID | Genre: not provided (VoxelWars is live; genre unchanged)
Feature: Wardrobe Slice 10, final hats, capes and class outfits
HOOK: Every hat, cape and class outfit is now its real Storybook model: capes swing in five rows when you run and sway when you stand, every Mythic has its moving part (Prism Halo crystals turn, Flame Halo cores pulse, the Starfall trail shimmers, the Void rifts breathe), and your class outfit shows under its gear.
ORIGINALITY CHECK: PASS
Originality source: carried from the W0 round-2 board (state.json decisions 46, "I like the list"). This is original Storybook voxel-cartoon art that Aiden approved, made by tools/kit/make_wear.py. No game was copied. The feature changes no loop, metadata or place structure.
CONTENT LABEL TARGET: 16+ declared
Kid safety: every item is fixed (no new paid random item). The 8 outfits come only from the Class Kits, which are Gems-only (amendment A4). The 16 new hats and capes enter no chest (Crates NONE), so chest odds stay unchanged until Slice 12's P gate. There is no free text. Nothing on sale changes. The Mythic loops, cape sway and icons are visuals only.
KITS USED: none new
PART BUDGET: 2012 Workspace BaseParts, unchanged (hard limit 5000; actual before this cycle 2012, roblox-playtester-k3a.md:29). Templates live in ServerStorage.KitArt.Wearables: 38 Models, 204 BaseParts (38 Handles + 166 MeshParts; the stand-ins were 108 parts). That is 166 imported meshes and 0 generated meshes. Triangle caps: hat 1,500, cape 1,000, outfit 3,800, rig in a class match 10,500, match worn and held about 120k. The art measures 302-1,138, 464-744 and 1,488-2,388, 35,629 in all. Texture memory: GraphicsTexture at most 150 MB in three scenes (the room with every chip visited, an 8-rig Bed Wars match with class gear, a Gem Chest cutscene). Test 7 measures all of these.

Paths below are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`.

## Overview
Slice 10 files the 38 approved round-2 wearables into ServerStorage.KitArt.Wearables in the 8a template shape (architecture-kit.md:273-283). It also makes them behave:
- capes hinge in five rows and sway gently at rest in the hub;
- the four Mythic moving parts run: the Prism Halo spin, the Flame Halo pulse, the Starfall shimmer and the Void breathe;
- each hat says whether it hides hair;
- a worn class outfit follows amendment A3 in the hub, in matches and in the dressing room's "In a match as" preview;
- kit cape cards show the cape's outside;
- every wear id and the 8 Kit titles get an icon cell (atlas-v6). This closes R2-C52, and R2-K3-ICONFAIL's guard lands with it.

Today the art lives offline in art/kit/wear/{hats,capes,outfits}/ and is untracked. It has no per-mesh boxes, no upload record and no filing emitter (make_filing.py:437-445 always refuses).

This document fixes the upload set, the record schema, the boxes, the emitter, the code and the checks. It orders the work so the code is proven on stand-ins before Aiden is asked for uploads, and so every saved state stays publish-safe. Theme's KIT_ART_ENABLED and WARDROBE_ENABLED stay `= IS_STUDIO` (src-mirror/ReplicatedStorage/Shared/Theme.luau:24-28). Live (v561) sees no change until K3b.

## Feature Scope
- **Flavour:** C-HYBRID. It changes Studio instances (ServerStorage templates, written only by world chunks) and code (shared, server, client, harness, tools). Workspace changes: none at rest. Import 3D puts Models in Workspace for minutes, and world/46 moves them out or removes them.
- **Agents:**
  - Game Master: commits, uploads, runs the tools and chunks, Import 3D (by computer use only if Aiden hands it over), saves through Aiden.
  - experience-designer (art session): the make_wear.py changes and the `--boxes-only` pass, the new make_atlas.py `VW_ATLAS_WEAR` mode, the atlas-v6 and Champion icon renders, the stills judgment.
  - luau-scripter: make_filing.py, every Luau change, the harness.
  - luau-reviewer (also reviews the Python tool diffs), roblox-playtester, computer-player.
  - The effects agent re-copies its hosts (board issue #1).
  - world-builder is not needed: no zone changes.
- **Actuals designed against:**
  - Workspace 2,012 parts (roblox-playtester-k3a.md:29).
  - 144 scripts (state.json:162).
  - 38 stand-in templates with 108 parts (world/46a_wear_standins.luau:14; world/48_kit_verify.luau:78).
  - StatsService v3, hash ac396a5502ad4479 (releases/.schema-snapshot.json, from the code survey).
  - The art: hats are 16 groups and 24 meshes, capes 14 and 102, outfits 8 and 40 (the manifests' pieces[].meshes).
  - Atlas: icons-v5.json has 154 cells, 12 of them Cos_Head_ or Cos_Cape_ cells.
- **Out of scope:**
  - Slice 11: the particle effects (Controllers.MythicFx, the four Mythic and four Legendary effects of mythic-fx-spec.md). The items' own moving parts are in this slice (decision 11).
  - Slice 12: pools, odds, Index, the P gate and final rarities.
  - 8c: armor models, and armor hiding the outfit pieces it covers. The hook is `Options.HidePieces`; D5 files next_planned R2-8C-HIDE.
  - The K3b flip and the Release 2 publish.
  - R2-S10-FEEL (next_planned, D5): the wear sounds (WearCloth, WearMetal, WearRare, CapeFlap), WearSparkle, the try-on motions, and the chest-reveal head stand, hanger and mannequin (w0-spec.md:48-55, 159-176). Whether Release 2 waits for them is asked in Ask W.

## Decisions
1. **Equipped.Outfit: I recommend schema v3 with StatsService byte-identical. The choice is Aiden's schema flag (A3, game-master-class-kits-amendments.md:31) and is asked under WAITING ON AIDEN. Slice 10's code is the same either way; only K3b differs.**
   - The recommended line: MetaConfig adds one line right after SLOTS (src-mirror/ReplicatedStorage/Shared/MetaConfig.luau:138-149): `if Theme.KitArt.Enabled then table.insert(SLOTS, "Outfit") end`. Theme is already required at :20.
   - Why v3 is safe:
     - (a) StatsService builds Equipped from Meta.Slots, in defaultProfile (StatsService.luau:170-174) and in normalize (:321-327). normalize resets only Meta.Slots keys and keeps every other Equipped key (:313 tableField plus the slot-only loop). So a record without Outfit loads as `Outfit = ""` on a Release 2 server, and a record with it loads unchanged on v561.
     - (b) Studio writes to `VoxelWarsStats_Studio_v1` (Config.luau:77; StatsService.luau:652), so no live record gains the key before K3b.
     - (c) The slot reaches live servers only through the line K3b flips.
   - The v4 alternative: StatsService has no switch, so a bump written before K3b would ship at Aiden's next Alt+P while the slot is still Studio-only. If Aiden picks v4, the bump is written into K3b's one reviewed flip change and judged there by schema-guard S2/S3. The bump is SCHEMA_VERSION 4, MIGRATIONS[3] setting Equipped.Outfit = "" when nil, and the header comment. A later rollback to v561 re-stamps records as 3 (normalize, :298) and keeps the key. A v4 server then re-runs MIGRATIONS[3], which does nothing to a record that already has the key. Either choice can be undone.
   - What the guard sees: schema-guard fingerprints StatsService.luau only (foreman.json:8). Under v3 the saved shape still changes: Release 2 saves gain Equipped.Outfit through MetaConfig, which the guard does not read. So S2 staying green proves nothing about this field. The proof is C152 Schema (switch on) and c114Kit's Schema readings (switch off), in Checks.
   - Cost of v3: StatsService's header comment (:25-31) will not list Outfit. The SLOTS comment in MetaConfig records it instead, and bug F8 (buglist.md:102) is where the doc moves.
2. **The upload set is the 38 item images and the 38 item FBX. Never the sheets or the family FBX.**
   - The approved spec uses one image per item (w0-spec.md:183-186; the manifests' itemsNote). Memory is per worn item: 1.4 MB or 5.6 MB.
   - The family FBX has its UVs on the sheets and the same 166 mesh names, so it must never be imported. World/46 refuses duplicate names and cleans them up (decision 8).
   - Ids are keyed by group, which removes the sheet-number collision at make_filing.py:418 and :432.
   - Contract amendment to architecture-kit.md section 8: `SHEET_IDS` from uploaded-<family>.json becomes `ITEM_IDS` from art/kit/wear/uploaded-wear.json, and "Import 3D of the family FBX" becomes "of the item FBX".
3. **The uploaded-wear.json schema** (named entries, as in the gear precedent art/gear/uploaded-gear.json):
   ```json
   { "note": "...",
     "<group>": { "id": 0, "file": "<family>/items/<group>.png", "sha1": "<pixel sha1>", "fileSha1": "<= manifest items[g].pngSha1>", "target": "Wearables.<kit id>" },
     "IconAtlasV6": { "id": 0, "file": "../../icons/atlas-v6.png", "sha1": "...", "fileSha1": "...", "target": "IconRects.ATLAS_V6" },
     "retired": { "<group>": [ { "id": 0, "sha1": "...", "retiredOn": "<date>", "why": "<redo name>" } ] } }
   ```
   - make_filing reads only the top-level entries whose key is a manifest group.
   - make_wear.py's freeze (make_wear.py:3385-3391) changes from "top-level key = relpath" to "every top-level entry whose `file` is an output of this run; `retired` is skipped". It freezes the uploaded item images: exit 4 on a pixel change, nothing written.
   - The sheets and the family FBX have no entry and are not frozen. They are working files. Decision 4's `--merge` rule keeps a partial run from writing them.
4. **make_wear.py: meshBoxes, partial runs and the freeze.**
   - `--boxes-only` rebuilds geometry only (build_wear, export_parts, hinged_parts), with no paint, renders or outfit checks. It writes into the three manifests:
     - `meshBoxes: { <mesh>: { size, centre } }`, in the seat frame, bounds(seat_verts(Q)) per exported sub-mesh, 4 decimals as make_wear.py:3410-3411;
     - `items[g].pixelSha1`.
   - Every manifest write also carries both fields, so no later run drops what A2 added. That is the manifest dict at make_wear.py:3455-3460, which today is built from scratch.
   - `--only` with the default output refuses (exit 5, nothing written) unless `--merge` is given. `--out <folder>` stays free. The reason: today `--only` rebuilds the family from the selected rows alone and restarts the cells at sheet 1 (0,0) (:3333-3341; cells_for :3033). It then overwrites the sheets (:3386, :3392-3393), the family FBX (:3451-3452), the manifest (:3455-3462) and the checks file (:3486-3487) with that group only.
   - `--only <group> --merge`:
     - keeps each group's existing cell and sheet number from the manifest;
     - writes only items/<group>.png and items/<group>.fbx;
     - replaces only that group's rows in the manifest (pieces, cells, items, layouts, meshBoxes) and in the checks file, then recomputes the summary;
     - never writes a sheet or the family FBX, and records `"sheetsLag": [<group>]`. A later full-family run refreshes the sheets, and the freeze stops it if any uploaded image would change.
   - `--boxes-only` refuses, writing nothing, if:
     - any piece's union of mesh boxes differs from its manifest size and centre by more than 0.001;
     - any mesh list differs from pieces[].meshes;
     - the re-serialised manifest, without the two new fields, differs by one byte from the file on disk.
   - Every PNG, FBX, sheet and checks file stays byte-identical (sha1 list of art/kit/wear before and after: 0 changed).
   - Why not take boxes from Studio: Import 3D re-centres meshes, so Studio cannot give seat-frame centres (architecture-kit.md:368). A full rerun takes about 753 s for outfits alone and can drift the approved art.
5. **Stand-ins v2: world/46a is regenerated from meshBoxes, one box per mesh, with the final part names and attributes.**
   - It sets KitHinge, the spin attributes and KitMesh. It sets no TextureID or KitDigest, and it keeps `KitStandIn = true`.
   - Count: 38 templates and 204 parts, the same as the real art.
   - Every Wear, AnimationPlayer, Validate and harness path is proven on stand-ins before any upload, which is 8a's own principle (architecture-kit.md:273).
6. **Template part names** (amends architecture-kit.md:280). Every part also carries the attribute `KitMesh` = its mesh name. This is how Slice 11's `Parent` rows map ("Hat" → Shell, "RowN" → RowN) and how Config.Anim.KitMythic.Loops names its parts.

   | Family | Parts |
   |---|---|
   | Hat | `Shell` (`<key>`), `Shell_Glow` (`<key>_Glow`), `Spin` (`<key>_Spin`) |
   | Cape | `Collar` (`<key>`), `Collar_Glow` (`<key>_Glow`: Emerald, Starter, Champion), `Row1`..`Row5` (`<key>_RowN`), `RowN_Glow` |
   | Outfit | `Torso`, `ArmL`, `ArmR`, `LegL`, `LegR`, `<Slot>_Glow` (none exported today) |

   - Why: KitArt's final rule exempts only the `_Glow` suffix (src-mirror/ServerScriptService/Server/Services/KitArt.luau:37, :275-282).
7. **KitDigest.**
   - Hats and capes: the Model carries its piece digest.
   - Outfits: the Model carries sha1 of `"Torso:<d>|ArmL:<d>|ArmR:<d>|LegL:<d>|LegR:<d>"` from the five piece digests, computed by make_filing. Each outfit part also carries its own piece digest.
8. **Filing is exact, fails closed, and cleans up after itself.**
   - World/46 matches imported MeshParts by exact mesh name first.
   - Then comes the single-child fallback all three precedents carry: a MeshPart whose parent Model holds exactly one MeshPart is matched by the Model's name (41_file_models.luau:177-186; 42_file_gear.luau:78-79; 49_file_worldkit.luau:1233).
   - Last comes 42's longest-prefix rule. Each fallback is used only when it gives a unique match.
   - A single-mesh hat's mesh, group and file share one name (Shell = `<key>`), so exact match also works when Import 3D names a bare MeshPart after its file.
   - Any mesh name found twice outside ServerStorage.KitArt is listed under `duplicates`, and that key is not filed: it keeps its stand-in. 42's first-found rule (42_file_gear.luau:81) is not used. A key is filed only when every one of its meshes is found.
   - Leftover clean-up, after filing:
     - 46 destroys every Model or bare MeshPart outside ServerStorage.KitArt in its search roots whose BaseParts are all MeshParts named after a manifest mesh and were not filed. That covers duplicates, a mistaken family FBX and a double import. They are counted as `leftovers removed`.
     - A container that also holds any other BasePart is kept and listed under `leftovers kept`, for the Game Master's one-chunk delete by exact name.
     - After a clean-up, re-import each duplicated key's item FBX and run 46 again.
     - 48 E4 proves 0 leftovers before any save (R1).
9. **Hat seat (board issue #8): already true, no change.**
   - Wear seats a kit hat at the Handle's `AttachOffset` (Wear.luau:100-107), and KitArt.Validate requires it to equal Seats.Head (0, 0.75, 0) (KitArt.luau:253-257).
   - Theme.Voxel3D.Worn.Head is read only on the switch-off voxel path (CosmeticService.luau:168-170) and stays as it is for live.
10. **Hinged cape rows and the idle sway.**
    - Wear.Attach builds the joints at attach time, because templates refuse JointInstance (KitArt.luau:40-54).
    - It makes five Motor6Ds named `CapeRow1`..`CapeRow5` (Theme.KitArt.Joints.HingePrefix). They are never named `CapeJoint`, which AnimationPlayer finds by recursive name (AnimationPlayer.luau:806) and Wear.Worn reads on the Handle (Wear.luau:316).
    - Part0 is the row above (for row 1, the Collar) and Part1 is the row. Both C0 and C1 come from the hinge's world frame, `hinge = handle.CFrame * COS.CapeJointC1 * CFrame.new(KitHinge)`: `C0 = Part0.CFrame:ToObjectSpace(hinge)` and `C1 = Row.CFrame:ToObjectSpace(hinge)`. Mesh origins are never trusted, because Import 3D re-centres meshes and 46 places every part by its box centre.
    - The frame check that can fail: KitHinge (the manifest pivot) and the row boxes share the seat frame. So each RowN's KitHinge must lie within Theme.KitArt.HingeTolerance (0.05: the 0.04 row overlap of w0-spec.md:62 plus 0.01) of RowN's top face, and inside its Z extent grown by the same tolerance.
      - make_filing refuses when this fails and reports the worst gap. KitArt.Validate checks it in both modes, and C152 Hinge reads it.
      - A real cape outside the tolerance is a data question for the art session before any upload.
    - What the joint reading proves: "hinge world point = torso·CapeJointC0·KitHinge" restates the construction, so it proves the wiring only. A wrong mesh orientation inside an imported part (board issue #6, a front-back flip) can only be seen. That rests on the W-P2 pilot stills and 46's axis-ratio warnings.
    - `RowN_Glow` is welded to RowN. The Collar and Collar_Glow are welded to the Handle, which keeps today's CapeJoint.
    - The client gives the whole cape one hem angle θ through a spring. Row n turns by θ·(w_n − w_{n−1}), with w = (mid-depth / length)^1.6 (w0-spec.md:57-62). Row n's angle from the torso is therefore θ·w_n. With pivots at depths 0 to 2.4 (wear-capes-manifest.json:1578-1654), the bottom row reaches w5·θ = 0.845θ, about 50.7° at a 60° hem, as the spec's "each row turns by the curve at its middle" means. "Hem" in every check means the spring's own θ.
    - Idle sway (w0-spec.md:53 "Capes sway gently"): while the local player's `Mode` attribute is nil (hub and dressing room), the goal adds `IdleDeg · max(0, 1 − speed/WalkSpeed) · sin(2π·t/IdleSeconds)`. t starts at the rig's first scan, so neighbours drift out of step.
    - CapeJoint.Transform is held at identity while rows exist. A cape with no rows (any voxel cape) keeps today's code path byte for byte.
11. **The four Mythic moving parts** (w0-spec.md:64-67; the manifests' component `anim` lines at wear-hats-manifest.json:678 and :756 and wear-capes-manifest.json:1489 and :2491). All are client-only. Beyond Config.Anim.KitMythic.RangeStuds (60) from the camera and on low-end devices (RewardFx.IsLowEnd, RewardFx.luau:36) they hold the rest look: the approved art.
    - **Prism Halo:** a Motor6D `HatSpin` joins the Head (Part0) to `Spin` (Part1) at the manifest pivot. The client sets `Transform = CFrame.fromAxisAngle(axis, 2π·(t mod s)/s)` with s = the template's KitSpinSeconds (18, the manifest's spin row).
    - **Flame Halo, Starfall Cape, Void Cape:** rows in Config.Anim.KitMythic.Loops keyed by Cosmetics id. The manifests carry these loops as prose only, so the Config rows are their machine form.
      - For the nth listed part, brightness is b = ½ − ½·cos(2π·(t/Seconds − (n−1)·PhaseStep)). AnimationPlayer writes Transparency = DimTransparency·(1 − b), and for the Flame Halo Size = template Size × lerp(ScaleMin, ScaleMax, b).
      - Starfall: PhaseStep 0.2 runs the brightness down Row1_Glow..Row5_Glow on 1.2 s.
      - Void: PhaseStep 0 breathes Row2_Glow..Row5_Glow on 2.4 s. Row 1 has no glow (manifest :2496-2506).
      - Flame Halo: Shell_Glow pulses on 1.6 s.
    - **Limit (told to Aiden in Ask W):** the Flame Halo's cores are one mesh (`W0B_Hat_FlameHalo_Glow`, wear-hats-manifest.json:684-685), so they pulse together, not "each a little out of step" (manifest :678). Out-of-step cores need the art session to split the glow mesh (a D4 redo). Scaling about the part's centre also moves the cores outward by up to 8%. The W8 stills judge it, and ScaleMin = ScaleMax = 1 turns it off in one Config change.
12. **KitHidesHair.**
    - CharacterSkin's hidesHair becomes `hat:GetAttribute(KitHidesHair) ~= false` (CharacterSkin.luau:133-140).
    - Voxel hats have no attribute, so they keep hiding hair (no live change). Crown, Flame Halo, Prism Halo, Antler Crown and Ember Lantern Crown stop hiding it (manifest hidesHair false).
    - It is re-read on ChildAdded and ChildRemoved (:277-282).
13. **Outfit layering per A3, with the class gear on top, in matches and in the room preview.**
    - The one rule is `Wear.OutfitShows(id, opts)`:
      - Hub and Room: always.
      - Match: only when `opts.ClassId == row.ClassId`, per Theme.KitArt.OutfitInMatch (or its Studio override).
    - MatchService passes `ClassId = LoadoutService.ClassOf(match, p)` only when `LoadoutService.Applies(match, p)` (LoadoutService.luau:70-79). Modes without classes (Duels, TNT Run, Spleef, Murder Mystery) therefore show no outfit. That is A3's literal reading and the Locker's own line ("Shows in matches when you play the Knight"). The Theme row makes it one config change if Aiden wants otherwise (asked in Ask W).
    - The dressing room uses the same rule. WardrobeStage.wearSlot passes `{ Context = if s.MatchLook then "Match" else "Room", ClassId = s.MatchLook }`, and SetMatchLook re-wears the Outfit slot after ClassGear. Wardrobe's classForLook picks the tried-on outfit's class, else EquippedClass (Wardrobe.luau:346-354). So a tried-on outfit always shows under its own class's gear (amendments :30), and a worn outfit of another class hides under the match look, as it would in a match.
    - Armor over class gear over outfit: ClassGear.Dress runs after Dress (ClassService.luau:276-287) and never touches Cosmetic_* (ClassGear.luau:98-133). The gear sits over the outfit, which was made to fit under it (w0-spec.md:79-80, 208-209).
    - Armor hiding (Chain: legs; Iron and Diamond: legs and torso) waits for 8c, because no armor model exists (Armor is a number attribute, CombatService.luau:116). The hook is `Options.HidePieces`; Slice 10 passes nil. D5 files R2-8C-HIDE.
    - A worn hat still replaces the class head piece (ClassGear HatSkips).
    - A3 wins over w0-spec section 9's "(hub and match)" (game-master-class-kits-amendments.md:3, 25-32).
14. **Card framing (board issue #7).**
    - Icon3D turns a kit Model half round when its KitSlot is in `Theme.Voxel3D.BackOutSlots = { Cape = true }`. Today only `CapeMesh_` parts turn (Icon3D.luau:471).
    - Class-card portraits wear no hat: RigPreview has no hat, Cosmetic or Wear path (grep of RigPreview.luau). So PortraitCamera (Theme.luau:1448) stays as it is.
    - Icon3D fits each model's outline (Icon3D.luau:499-510). The room's Head shot frames `Boxes.HeadHat` (Theme.luau:819) at Fill 0.55. The Stargazer top sits 1.364 studs over the seat (manifest centre 0.5102 + half of 1.7084). W1 and W6 check it; the lever is `Wardrobe.Boxes.HeadHat`.
15. **Stand-ins never reach live.**
    - World/46 replaces them.
    - At the W stills and at the Release 2 preflight, world/48 runs with `FINAL = true`, and C152 Final calls `KitArt.Validate(ServerStorage.KitArt, true)`, the first caller of final mode.
    - A non-Studio KitArt.Init strips any KitStandIn anyway (KitArt.luau:134-148), and the switch is off live.
16. **The 16 new Cosmetics rows are Studio-gated and inert, and their rarities are provisional.**
    - They sit in a `SLICE10_WEAR` list appended to COSMETICS only `if Theme.KitArt.Enabled`, before the Rows and List build (MetaConfig.luau:2062). The precedent is the `Theme.Cutscene.Enabled` block at :2090.
    - Fields:
      - Slot, Name and Rarity from w0-spec.md:93-103.
      - `Crates = NONE`, `InIndex = false`, not ProductOnly.
      - `Color` = the rarity's colour from Meta.Rarities (:697-704).
    - Rarity is a P-gate proposal (w0-spec.md:86; state.json:733 "Still open: rarities, pools and odds"), and the list's comment says so.
    - The glow art was cut to these rarities ("No Neon below Epic", w0-spec.md:71). So a P-gate change that drops a glowing item (Stargazer Hat, Antler Crown, Frost Cape, Ember Lantern Crown, Thunder Cape, Prism Halo, Void Cape) below Epic means a D4 redo of that item. D5 writes this into the Slice 12 hand-off.
    - Slice 12 sets Crates and InIndex. K3b gains a precondition: no SLICE10_WEAR row still has `Crates = NONE`.
17. **Icons: atlas-v6 for every wear id and the 8 Kit titles (closes R2-C52).**
    - atlas-v6 = atlas-v5 byte for byte, except 46 named cells:
      - the 12 live hat and cape cells (Cos_Head_ ×5, Cos_Cape_ ×7, icons-v5.json), re-rendered from the kit models at their v5 positions. This is the stated exemption from the byte proof;
      - 26 new wear cells;
      - the 8 Kit title cells (Cos_Title_Scrapper, Cos_Title_SiteBoss, Cos_Title_Lamplighter, Cos_Title_Trailblazer, Cos_Title_Squire, Cos_Title_Hedgewalker, Cos_Title_Lifeline, Cos_Title_Bulwark: the ids MetaConfig gives the Title_ rows).
      - 154 of 256 cells are used today, 188 after.
    - Renderer: a new make_atlas.py mode `VW_ATLAS_WEAR=1`, owned by experience-designer and reviewed by luau-reviewer.
      - It reads art/kit/wear/*/items/<group>.fbx and .png, starts from atlas-v5.png, and writes atlas-v6.png, icons-v6.json and atlas-v6-proof.png. atlas-v5.png is never written.
      - It stops if any pixel outside the 46 named cells differs from v5, or if a new cell overlaps a used one.
      - Cape cells are seen from the back, as v4's CapeMesh_ rule (make_atlas.py:14).
      - Title cells use the badge look the art session proposes (for example Cos_Title_Starter's voxel model, make_atlas.py:71, in the class's colour), shown on the proof sheet in the D3 report.
      - The mode can be written in A3 and is run in D3 after the W yes.
    - `IconRects.Atlas` uses ATLAS_V6 only while Theme.KitArt.Enabled; live keeps v5. A `KIT_CELLS` table for the 34 new keys applies under the same condition. A new `AtlasV6` field names it for the checks.
    - After D3, C52's noCell goes from 34 to 0, which closes R2-C52 (roblox-architect-class-kits-k3.md:256, :526).
    - R2-K3-ICONFAIL (buglist.md:15) is fixed in A4 by the reviewer's keepLocked guard (luau-reviewer-k3a-r8.md:20-58) with a UIKit re-review. It no longer rests on every key having a cell.
18. **Board issues #2 and #3: methods accepted.**
    - #2: the literal "no vertex inside a gear's volume" cannot hold, because frozen gear's inner faces sit 0.004 inside the skin (board :114-122). Gearclear's 0.002-below-outer-face rule is stricter where it can be.
    - #3: the bare body's clip into a garment (0.019-0.029) is the rig's own body-into-body clip at extreme Sprint and Jump_New frames (board :89, :124-130).
    - Both are judged by eye in W4. W4 covers all 8 classes at their worst named frames (walkthrough step 8).
19. **Commit before upload (board issue #5).** The frozen sha1s must be reproducible from git (A1), and every D4 redo commits before its upload.
20. **Phone outfit cull.**
    - On phones (UIKit.IsPhone, UIKit.luau:200), AnimationPlayer sets LocalTransparencyModifier = 1 on another rig's Cosmetic_Outfit parts beyond 90 studs from the camera (w0-spec.md:84).
    - It never touches the local rig. C152 Cull proves both.
21. **Studio-only overrides for the controls.** Theme is deep-frozen (Theme.luau:2036-2044), so no control writes a Theme row. Each new override does `assert(Config.IsStudio)` and resets with nil, following the KitAssets._SetEnabled (KitAssets.luau:271), Wardrobe._SetSourceRule (Wardrobe.luau:1943) and UIKit._SetPhone (UIKit.luau:2880) pattern:
    - `Wear._SetOutfitInMatch(rule: string?)`;
    - `Icon3D._SetBackOutSlots(set: { [string]: boolean }?)`;
    - `AnimationPlayer._SetCapeIdle(on: boolean?)` and `AnimationPlayer._SetMythicRange(studs: number?)`;
    - the existing `UIKit._SetPhone`.
    - Config and MetaConfig are not frozen, but no control writes them either.
22. **Harness hygiene: C152 leaves the profile as it found it.**
    - Own ops are a permanent union (StatsService.luau:12), and `_Test` has no un-own (:1190-1225).
    - So t152Begin takes `metaGrant({ snapshot = true })` (MetaHarness.luau:330-345, 394-396), and t152End restores it with `metaGrant({ restore = true })` (:347-387, in the hub).
    - t152Begin grants only what the marks need, through `_Test.Grant` because metaGrant refuses ProductOnly rows (:422-428): Cape_Starfall, Head_PrismHalo, Head_Crown, Head_FlameHalo, Head_Beanie, Cape_Void, Outfit_Knight_SquiresGambeson and the Knight class.
    - It returns ok = false unless at least one chest Head row and Outfit_Brawler_ScrappersGi stay unowned. That is the WardrobeHarness.luau:1173-1189 pattern, and those ids serve C133's locked try-on and C152 Equip.
    - `t152Begin { stills = true }` takes the same snapshot and equips by metaGrant's `wear` (no ownership check, :429-434), so nothing is owned for good.
    - C133, C130 and C125 run only after t152End.
23. **Aiden's sessions and saves.**
    - Every play session needs his word that no game is open and the display is awake (decision 2026-11-09, state.json:729; asks 47, 48 and 50). Every phase ends with a save ask, because the MCP cannot save (asks 46, 49, 51, 52).
    - Computer use on Studio happens only when he hands the step over. Each Studio-click ask offers him the click himself (memory aiden-declines-studio-computer-use).

## Feature Design

### Template frames (ServerStorage.KitArt.Wearables.<Cosmetics Id>, Model, PrimaryPart Handle)
- **Hat:**
  - Handle at the origin (the seat), with attribute `AttachOffset = CFrame.new(0, 0.75, 0)`.
  - Parts at `CFrame.new(meshBoxes[m].centre) * CFrame.Angles(0, math.pi, 0)` (41's half turn, as 42_file_gear.luau:100). Size = the box size; PivotOffset identity.
  - `Spin` adds `KitSpinAxis` (Vector3 0,1,0), `KitSpinPivot` (Vector3 0,0,0) and `KitSpinSeconds` 18.
- **Cape:**
  - Handle at `CapeJointC1:Inverse()` = (0, -1.5, 0), PivotOffset CapeJointC1 (unchanged), so the seat is at the origin.
  - Parts at their box centres with the half turn.
  - RowN has `KitHinge` = hinged.rows[n].pivot (cape frame). Example, Starfall: Row1 (0, 0, 0.02) through Row5 (0, -2.4, 0.2541) (wear-capes-manifest.json:1578-1654).
- **Outfit:**
  - Handle at the Torso rest centre.
  - Part <Slot> at `REST[part] + meshBoxes centre`, with the half turn. REST comes from Config.Character.Rig (make_filing.py:71-77).
- **Every part:**
  - `KitPart`, `KitOffset` (the Seat; outfits 0,0,0), `KitMesh`.
  - Flags: Anchored; CanCollide, CanQuery and CanTouch false; Massless; CastShadow false; Transparency 0.
- **Real art only:**
  - MeshPart, SmoothPlastic (Neon for `*_Glow`), Color white, `TextureID = rbxassetid://<ITEM_IDS[group]>`.
  - RenderFidelity Automatic and CollisionFidelity Box (each in a pcall).
  - SurfaceAppearance, Attachments and joints from the import are removed.
- **Model attributes:** KitKey, KitFamily "Wearables", KitSlot, KitHidesHair, KitDigest (real art), KitStandIn (stand-ins only).
- **Counts per template** (parts = meshes + Handle): hats 2-4 (Prism Halo 4); capes 7-12 (Starfall 12: collar, 5 rows and 5 row glows, plus Handle); outfits 6. All 38: 204.

### State changes
- Studio profiles (VoxelWarsStats_Studio_v1) gain `Equipped.Outfit` (string, "" = none). The player attribute is `Cos_Outfit` (the CosmeticService mirror, CosmeticService.luau:466-475).
- A worn outfit is a Model `Cosmetic_Outfit` (Theme.luau:1402) under the character.
- Motors are made at run time: CapeRow1..5 on RowN, HatSpin on Spin.
- Client-only rig state in AnimationPlayer:
  - `rig.CapeRows { motors, weights }`;
  - `rig.Hem { angle, velocity, idleStart }`;
  - `rig.Spins { motor, axis, seconds }`;
  - `rig.Loops { parts, baseSizes, row }`.

### UI
- No new ScreenGui, TextBox or button.
- The 2a room's owned outfit card now shows Wear, because WardrobeRules.Wearable(Outfit) becomes true (WardrobeRules.luau:205). Its note line already exists (:595-601).
- Kit cape cards show the cape's outside. Every wear and Kit title card draws an icon after D3.
- The touch paths are 2a's, unchanged.

## Script Modifications
Each file is written in one `multi_edit` or `execute_luau` write, in the A4 order. Every intermediate saved state is publish-safe: every new path is reached only with Theme.KitArt on, which happens only in Studio. Read each Studio source before writing, and locate code by string, not by line number (KNOWN GOTCHAS).

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY: `KitArt.Attributes` has 9 names (:763-773). Voxel3D has `BackOutPrefix` (:1444). The whole table is deep-frozen (:2036-2044).
- CHANGE:
  - `KitArt.Attributes` adds `Mesh = "KitMesh"`, `SpinAxis = "KitSpinAxis"`, `SpinPivot = "KitSpinPivot"` and `SpinSeconds = "KitSpinSeconds"`.
  - New `KitArt.Parts = { Shell = "Shell", Collar = "Collar", Spin = "Spin", RowPrefix = "Row", RowCount = 5, GlowSuffix = "_Glow" }`.
  - New `KitArt.Joints = { HingePrefix = "CapeRow", Spin = "HatSpin" }`.
  - New `KitArt.OutfitInMatch = "OwnClass"` ("OwnClass" | "Any" | "Never").
  - New `KitArt.HingeTolerance = 0.05`.
  - New `Voxel3D.BackOutSlots = { Cape = true }`.
- The switch lines at :24-28 and :710 are not touched (48 E2 counts them).
- EDGE CASES:
  - KitAssets.ValidateRows must accept the new KitArt keys. Extend it only if it rejects unknown keys.
  - Overrides live in module locals of their readers (decision 21).

**Config** (src-mirror/ReplicatedStorage/Shared/Config.luau, Anim block near :405-415)
- CHANGE: adds `Anim.KitCape`, `Anim.KitMythic` and `Anim.KitOutfit` (rows in the Config table below). CapeJointName, CapeBaseDeg, CapeSwingDeg, CapeRefSpeed and CapeSmoothing stay as they are for rigid capes.

**MetaConfig** (src-mirror/ReplicatedStorage/Shared/MetaConfig.luau)
- CURRENTLY:
  - SLOTS has no Outfit (:138-149).
  - The outfit comment reads "Outfit is not in Meta.Slots yet" (:1919-1920).
  - There are 6 Head rows, 8 Cape rows and 8 Outfit rows.
- CHANGE:
  - The Outfit insert line after SLOTS, with the comment "Studio until K3b; Equipped.Outfit derived by normalize; v3 recommended, Aiden's schema flag (Slice 10 decision 1)".
  - The `SLICE10_WEAR` list of 16 rows, with the comment "rarities provisional (P gate)", and its gated append before :2062.
  - The :1919-1920 comment updated.
- READS: Theme.KitArt.Enabled, Meta.Rarities.
- EDGE CASES:
  - Serialised with other slices' MetaConfig edits.
  - Every Meta.Slots reader gains Outfit in Studio. luau-scripter reads and makes these safe first: MetaHarness :409 (metaGrant) and :1639 (C40). A slot with no grantable chest row must be skipped, not error.
  - KitHarness :2156, WardrobeHarness :1145, WardrobeProbe :731 and Wardrobe :1329 reset or listen per slot and need no edit.

**Wear** (src-mirror/ReplicatedStorage/Shared/Wear.luau)
- CURRENTLY:
  - `Options` is reserved and `Attach(..., _opts)` ignores it (:48-52, :152).
  - Hats weld every part to the head (:178-183).
  - Capes weld every part to the Handle and hang it on CapeJoint (:184-190).
  - Outfits move each part to its limb (:191-209).
  - Worn and Validate (:299-370).
- CHANGE (contract):
  ```lua
  export type Options = {
      Context: string?,                    -- "Hub" (nil = Hub) | "Match" | "Room"
      ClassId: string?,                    -- Match: the class this life plays (room preview: s.MatchLook); nil = a mode without classes
      SkipSlots: { [string]: boolean }?,   -- reserved, unused by Slice 10
      HidePieces: { [string]: boolean }?,  -- 8c: outfit slots armor covers ("Torso","LegL","LegR"); Slice 10 passes nil
      Sway: boolean?,                      -- default true: hinge rows and Spin; false = rigid (C152 controls)
  }
  export type WornInfo = { ...existing fields..., Hinges: number?, Spin: boolean? }
  function Wear.OutfitShows(id: string, opts: Options?): boolean -- row.Slot == "Outfit"; Hub/Room true; Match per (override or Theme.KitArt.OutfitInMatch)
  function Wear._SetOutfitInMatch(rule: string?) -- Studio only (assert Config.IsStudio); nil = the Theme row
  ```
  - Attach:
    - Outfit: if `OutfitShows` is false, it returns nil. HidePieces destroys the named parts.
    - Cape with Sway ~= false:
      - The Collar and Collar_Glow are welded to the Handle.
      - For n = 1..RowCount, RowN with a Vector3 KitHinge gets Motor6D `HingePrefix..n` (decision 10), parented to RowN, and RowN_Glow is welded to RowN.
      - The first missing row or hinge stops hinging: that row and the ones after it are welded to the Handle (rigid, never an error).
    - Hat with a `Spin` part carrying the three spin attributes, and Sway ~= false:
      - Motor6D `Joints.Spin`, Part0 Head, Part1 Spin.
      - `C0 = head.CFrame:ToObjectSpace(pivotWorld)` and `C1 = spin.CFrame:ToObjectSpace(pivotWorld)`, with `pivotWorld = head.CFrame * AttachOffset * CFrame.new(KitSpinPivot)`.
      - The other parts are welded to the head as today.
  - Worn counts `Hinges` (CapeRow* motors) and `Spin`.
  - Validate adds:
    - Joints names are non-empty and differ from Config.Anim.CapeJointName.
    - The KitCape and KitMythic rows are typed.
    - The KitCape spring's damped frequency is at most MaxHz.
    - IdleSeconds ≥ 1/MaxHz.
    - Every Loops row has Seconds ≥ 1/MaxHz, 0 ≤ PhaseStep < 1, 0 ≤ DimTransparency < 1, ScaleMin ≤ 1 ≤ ScaleMax, and part names of the Theme.KitArt.Parts form.
- EDGE CASES:
  - Never yields, never throws (header :8).
  - Stand-ins v2 have the same names, so these paths run on stand-ins.
  - `Wear.Remove` destroys by WornName, and the motors go with their parts.
  - The override is per Lua VM: the server's Context mark sets it on the server.

**KitArt** (src-mirror/ServerScriptService/Server/Services/KitArt.luau)
- CURRENTLY: `wearFaults` (:223-295) checks names, Handle, seats, KitPart and KitOffset, the outfit slots once, and the final textured rule (:275-282). It does not restrict other part names.
- CHANGE:
  - GLOW_SUFFIX is read from Theme.KitArt.Parts (today a local at :37).
  - Shape rules in both modes:
    - Hat: exactly 1 Shell; at most 1 Shell_Glow; at most 1 Spin, and a Spin has a unit Vector3 axis, a Vector3 pivot and seconds > 0.
    - Cape: exactly 1 Collar; at most 1 Collar_Glow; Row1..Row5 all or none, each with a Vector3 KitHinge that lies within Theme.KitArt.HingeTolerance of its row's top face and Z extent (decision 10); RowN_Glow only with RowN.
    - Outfit: as today.
    - Any other part name is a problem.
  - With final: every visible part has a string KitMesh, in addition to today's textured-MeshPart rule and 0 stand-ins.
- EDGE CASES: C130 Templates' control (a Head_Beanie clone with a Weld and no Handle) still flags at least 2 problems.

**CosmeticService** (src-mirror/ServerScriptService/Server/Services/CosmeticService.luau)
- CURRENTLY:
  - `WORN = { HAT_NAME, "Cosmetic_Cape", "Cosmetic_Trail" }` (:51).
  - `Dress(p, character, teamColor?)` wears Head, Cape and Trail (:416-435).
  - Kit-only ids call `Wear.Attach(character, slot, id)` with no options (:204-205, :231-232).
- CHANGE:
  - WORN adds `Wear.WornName("Outfit")`.
  - The contract becomes `Dress(p: any, character: Model?, teamColor: Color3?, context: Wear.Options?)` (nil = Hub).
  - attachHead and attachCape pass the context to Wear.Attach.
  - New `attachOutfit(character, id, context)`: `if KitAssets.IsKitOnly(id) then Wear.Attach(character, "Outfit", id, context) end`. There is no off path.
  - Dress adds `if row(equipped.Outfit) then attachOutfit(...) end` after the cape.
  - `equip` (:481-523) is unchanged: SLOT_SET comes from Meta.Slots (:46-49).
- EDGE CASES:
  - Hub bots (DressBotLook) never get outfits.
  - LobbyService:231 keeps `Dress(player, character, nil)`, which is the Hub.
  - The Locker re-dresses only in the hub (:519-521).

**MatchService** (src-mirror/ServerScriptService/Server/Services/MatchService.luau:392-397)
- CHANGE: Dress's fourth argument becomes `{ Context = "Match", ClassId = if LoadoutService.Applies(self, player) then LoadoutService.ClassOf(self, player) else nil }`.
- EDGE CASES:
  - Applies is false for bots and for harness matches without Meta (LoadoutService.luau:70-74), so they get no ClassId and no outfit.
  - The context is evaluated on every respawn.
  - Training's mid-life SetClass updates the outfit at the next spawn only (R12).

**CharacterSkin** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CharacterSkin.luau:133-140)
- CHANGE: `local hat = model:FindFirstChild(LOOKS.HatName); if hat then return hat:GetAttribute(Theme.KitArt.Attributes.HidesHair) ~= false end`, then the gear head piece check as today.
- EDGE CASES: voxel hats carry no attribute, so hair stays hidden and live is unchanged.

**AnimationPlayer** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau)
- CURRENTLY:
  - Rigs are tracked by tag Config.Character.Rig.Tag (:65, :1582-1585).
  - scan finds the first `CapeJoint` (:806-807).
  - applyCape writes one Transform from an exponential smoothing (:823-838).
- CHANGE:
  - scan also collects `CapeRow1..RowCount` under the worn cape model, with weights from the Part1s' KitHinge:
    - d_n = −KitHinge_n.Y;
    - mid_n = (d_n + d_{n+1}) / 2; the last row's mid = d_5 + (d_5 − d_4) / 2;
    - L = d_5 + (d_5 − d_4), which matches the manifest lengths to 0.006 studs;
    - w_n = (mid_n / L)^Exponent.
  - scan also collects the `HatSpin` motors, and the KitMythic.Loops parts for the worn Cosmetic_Head and Cosmetic_Cape models' KitKey (by part name, with base Size recorded).
  - applyCape with rows:
    - goal = HemDeg(speed) + PreviewCapeDeg + the idle term (decision 10).
    - HemDeg is HemRestDeg at 0, HemWalkDeg at Config.Character.WalkSpeed (:131) and HemRunDeg at WalkSpeed × SprintMult (:533), linear between and clamped.
    - A damped spring takes ζ and ω from PeakSeconds and Overshoot, with substeps of at most 1/60 s.
    - CapeJoint.Transform = identity. Row n gets `CFrame.Angles(-math.rad(θ·(w_n - w_{n-1})), 0, 0)`.
    - It holds beyond RangeStuds or off screen, and runs at LowEndRate on low-end devices.
  - Without rows: today's code, unchanged.
  - New applySpin, applyLoops and applyOutfitCull (decisions 11 and 20).
  - New `AnimationPlayer.DebugWear(model)` returns `{ hem, rowAngles, weights, spinDeg, loops = { [part] = { transparency, sizeRatio } }, cull }` for the probe, beside the existing Debug* functions (:1475-1551).
  - New Studio-only `_SetCapeIdle(on?)` and `_SetMythicRange(studs?)`.
- READS: Config.Anim.KitCape, KitMythic and KitOutfit; Theme.KitArt.Joints and Parts; RewardFx.IsLowEnd; UIKit.IsPhone. Neither UIKit (requires IconRects, Theme, UI: UIKit.luau:26-28) nor RewardFx (Theme, Sfx, UIKit: RewardFx.luau:19-21) requires AnimationPlayer, so requiring them makes no cycle.
- EDGE CASES:
  - The dressing-room clone (rig.Preview) uses PreviewSpeed and PreviewCapeDeg (Theme.luau:810), and its loops run.
  - The cull never touches the local rig.
  - The rest look (Transparency 0, template Size) is restored whenever a loop pauses or its model leaves.

**Icon3D** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Icon3D.luau:460-474)
- CHANGE:
  - In the Model branch: `if backOut[clone:GetAttribute(Theme.KitArt.Attributes.Slot)] then entry.Rest = CFrame.Angles(0, math.pi, 0) * entry.Rest end`, with `backOut = override or TOKENS.BackOutSlots`.
  - New Studio-only `Icon3D._SetBackOutSlots(set?)`.
- EDGE CASES: only kit Models carry KitSlot, so live is unchanged.

**WardrobeStage** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau)
- CHANGE:
  - wearSlot (:477-495): `Wear.Attach(clone, slot, id, { Context = if s.MatchLook then "Match" else "Room", ClassId = s.MatchLook })`.
  - SetMatchLook (:1254-1266) calls `wearSlot(s, "Outfit")` after ClassGear.Dress or Clear.
- EDGE CASES: classForLook (Wardrobe.luau:346-354) already sets MatchLook to a tried-on outfit's class, so try-on always shows (A3 room line).

**IconRects** (src-mirror/ReplicatedStorage/Shared/IconRects.luau; the id is set in D3)
- CHANGE:
  - `ATLAS_V6 = "rbxassetid://<IconAtlasV6 id>"` ("" until D3).
  - `Atlas = if Theme.KitArt.Enabled and ATLAS_V6 ~= "" then ATLAS_V6 elseif ...` (today's chain, :58-60).
  - New field `AtlasV6 = ATLAS_V6`.
  - A `KIT_CELLS` table for the 34 new keys (26 wear, 8 titles), applied only under the same condition (the V4_ONLY pattern, :23-55). The 12 live wear keys keep their Rects positions.

**UIKit** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau)
- CHANGE: the reviewer's `keepLocked(label)` guard after showIcon in the watchIcon failure branch (:379-431) and in bindSaved (:2106-2112), as written in luau-reviewer-k3a-r8.md:20-58 (R2-K3-ICONFAIL).
- EDGE CASES: WardrobeCard has no Swatch (luau-reviewer-k3a-r8.md:59). UIKit is re-reviewed in A5.

**Harness**
- **WearHarness (new):** `src-mirror/ServerStorage/VoxelTest/WearHarness.luau` for C152 (C133 part 2), loaded by MetaHarness the way WardrobeHarness is.
  - Commands: `t152Begin { stills? }`, `t152Load { scene = "Room" | "Match" | "Cutscene" }`, `t152Server`, `t152Tally`, `t152End`, `check C152`.
  - Attribute: `WearMarks` on ServerStorage.VoxelTest.
  - Studio only (assert Config.IsStudio). Snapshot, grants and refusals follow decision 22.
  - Probe rigs: server clones of the test character (Archivable set only on the clone), tagged Config.Character.Rig.Tag, named `WearProbe_<n>`, with `WearProbe = true` and the root anchored.
  - `t152Load Match` starts a harness Bed Wars (the human plus 7 bots, idle brains). The harness dresses each bot rig in a different class's gear (ClassGear.Dress) and that class's outfit, plus a hat and a cape (the Tank rig in Crown and Frost). The worn Models carry `WearProbe = true`.
  - `t152Load Cutscene` plays the Gem Chest reveal of Cape_Starfall through the cutscene probe path C50/C51 use.
  - t152End proves 0 WearProbe instances and the snapshot restored.
- **WardrobeProbe:** gains client ids C152Hinge, C152Mythic, C152Hair, C152Cards and C152Cull.
- **WardrobeHarness:**
  - PARITY_SLOTS (:107) adds "Outfit", and Parity also compares Hinges and Spin.
  - KitOnly adds an Outfit row.
- **KitArtHarness:**
  - Templates runs `KitArt.Validate(source, standIns == 0)`.
  - WearOnly adds the worn outfit as a kit Model.
  - c114Kit (:1318-1387) adds, with the switch off:
    - `table.find(META.Slots, "Outfit")` is nil;
    - no SLICE10_WEAR id is in META.Cosmetics.Rows;
    - IconRects.Atlas ~= IconRects.AtlasV6 (when set);
    - `_Test.Migrate` of a v3 record with an owned Equipped.Outfit keeps the key untouched at SchemaVersion 3.
    - Each reading's control is the switch-on run, where all four read the other way.
- **MetaHarness:** metaGrant (:409) and C40 (:1639) are made Outfit-safe.
- **GearHarness:**
  - C125 Cards' `wantAtlas` (:669) becomes `if IconRects.AtlasV6 ~= "" and IconRects.Atlas == IconRects.AtlasV6 then IconRects.AtlasV6 elseif IconRects.AtlasV5 ~= "" then IconRects.AtlasV5 else IconRects.AtlasV4`. v6 keeps v5's Class_ cells byte for byte, so the low-end card reading (:673-686) holds.
  - The c114 rule at :1439 stays.
- **CutsceneProbe:** the atlas evidence (:1838) adds `v6 = IconRects.AtlasV6`.

**Tools and chunks**
- **make_wear.py:** decisions 3 and 4 (`--boxes-only`, manifests always carrying meshBoxes and pixelSha1, `--merge`, the `--only` refusal, the freeze by file).
- **make_filing.py:**
  - `--standins` emits v2 from meshBoxes.
  - `--file` writes world/46_file_wear.luau (contract below) and regenerates 48's key block.
  - `--file --preview` skips only the uploaded-wear.json refusals and writes every ITEM_IDS entry as 0. It keeps every geometry refusal (meshBoxes, unions, names, key map, hinge faces). The chunk errors in Studio ("46: preview only").
  - `--check` compares 46a, 46 and 48's generated block against the manifests and uploaded-wear.json.
  - New refusals:
    - every group has a top-level uploaded entry with id > 0, its `sha1` equals the manifest's items[g].pixelSha1, and its `fileSha1` equals pngSha1;
    - every mesh has a box, and every union equals its piece box;
    - no mesh name repeats across manifests;
    - every RowN pivot passes the hinge-face rule (Theme.KitArt.HingeTolerance, read from Theme's source as Config.Character.Rig is read at :71-77). The report gives the worst gap.
- **make_atlas.py:** the new `VW_ATLAS_WEAR=1` mode (decision 17). The docstring (:1-33) gains its paragraph.
- **world/46_file_wear.luau (generated, new):**
  - Header: "GENERATED ... from <3 manifests> and art/kit/wear/uploaded-wear.json: do not edit by hand. execute_luau, Edit, after File > Import 3D of art/kit/wear/<family>/items/<group>.fbx only (never wear-<family>.fbx): Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig, Front/Top."
  - Asserts: GameId 10773531246 and PlaceId 102398406188704; `RunService:IsStudio() and not RunService:IsRunning()` (the 49 precedent).
  - `ITEM_IDS` keyed by group; any 0 errors.
  - MESHES rows `{ mesh, key, part, group, size, centre, glow, kitPart, kitOffset, hinge?, spin?, digest }`.
  - Searches Workspace, ReplicatedStorage, ServerStorage minus KitArt, ReplicatedFirst, StarterPack, Lighting and ServerScriptService (42_file_gear.luau:69). Matching follows decision 8 (exact, single-child, unique prefix).
  - For each fully found key it builds a fresh real Model and destroys that key's stand-in. A missing or duplicated key keeps its stand-in. It removes touched containers with no BasePart, then runs the leftover clean-up (decision 8). It is idempotent: real templates are refreshed by KitMesh.
  - Returns `filed <n>, refreshed <n>, missing <n> (<keys>), duplicates <n> (<names>), stand-ins left <n>, containers removed <n>, leftovers removed <n>, leftovers kept <n> (<paths>), warnings: <axis-ratio warnings as 42:90-97 or none>`.
- **world/48_kit_verify.luau:**
  - The generated key block adds EXPECTED_MESHES (166 names), `EXPECTED_TEXTURE` (key → item id; 0 before B3) and `EXPECTED_DIGEST`, and sets `EXPECTED_PARTS = 204`.
  - The count rule (:185-188) applies always.
  - New E4 Leftovers: no BasePart outside ServerStorage.KitArt is named after an EXPECTED_MESHES entry, and no Model is named after a wear group. Control: a detached Folder holding a Part named `W1_Hat_AcornCap` is flagged.
  - New E5 Textures: every real (non-stand-in) template's visible non-Handle parts are MeshParts whose TextureID is `rbxassetid://<EXPECTED_TEXTURE[key]>`, and its KitDigest equals EXPECTED_DIGEST[key]. With FINAL, 0 stand-ins (E3). Controls: a fixture template whose Shell is a Part, and one whose TextureID is another key's id, are both flagged.
  - The return gains E4 and E5.
- **world/README.md:** the order becomes "46a, then 48; after each Slice 10 import: 46, then 48".

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Locker_Equip (existing) | RemoteEvent | C→S | `slot: string`, `cosmeticId: string \| false` | `RateLimiter.Guard(player, "Locker_Equip", true, true)`. Type: slot is a string in SLOT_SET (Meta.Slots; Outfit only while Theme.KitArt.Enabled). Id: `RateLimiter.IsId` (at most 32 characters, RateLimiter.luau:92) or `false`. Existence: `COS.Rows[id]` with `row.Slot == slot`. State: profile loaded; `Owned.Cosmetics[id]` or `Free`, else Result `notowned`; differs from the current value. Fails silently otherwise (CosmeticService.luau:481-523) | One `Set Equipped.<slot>` op; in the hub, Dress again |
| ClassKit_Buy (existing, unchanged) | RemoteEvent | C→S | Kit key | unchanged (A4) | grants the outfit id (Own Cosmetics) |
| HarnessCall t152* (Studio only) | existing harness path | C→S (harness) | command name and fixture args (`stills`, `scene`) | asserts IsStudio; harness only | C152 marks, stills scenes |

Server → client pushes:
- Player attribute `Cos_Outfit` (the mirror, on every profile change).
- The worn `Cosmetic_Outfit`, `Cosmetic_Cape` and `Cosmetic_Head` Models with their `KitKey` and `KitHidesHair` attributes, and the CapeRow1..5 and HatSpin Motor6Ds, replicated with the character.
- The ReplicatedStorage.Assets.Wearables copy made by KitArt.Init (Studio until K3b).

No new remote. No client ever names a position, outcome, amount or reward. Mythic loops, idle sway and the cull are client-only visuals.

## Config (new rows only; no magic numbers)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Config.Anim.KitCape.HemRestDeg | number | 0 | AnimationPlayer | The rows hang straight at rest. The row pivots already step out +Z, from 0.02 to 0.254 |
| Config.Anim.KitCape.HemWalkDeg | number | 20 | AnimationPlayer | w0-spec.md:57 |
| Config.Anim.KitCape.HemRunDeg | number | 60 | AnimationPlayer | w0-spec.md:57, reached at WalkSpeed × SprintMult = 20.8 |
| Config.Anim.KitCape.Exponent | number | 1.6 | AnimationPlayer | w0-spec.md:58 |
| Config.Anim.KitCape.PeakSeconds | number | 0.25 | AnimationPlayer | "about 0.25 s to catch up" (w0-spec.md:61) |
| Config.Anim.KitCape.Overshoot | number | 0.1 | AnimationPlayer | One small overshoot: 60° to a stop gives about −6°, the board's settle value. ζ = 0.59, damped 2.0 Hz |
| Config.Anim.KitCape.MaxHz | number | 3 | Wear.Validate | Nothing flaps faster than 3 a second (w0-spec.md:62, :176) |
| Config.Anim.KitCape.RangeStuds | number | 120 | AnimationPlayer | w0-spec.md:156 |
| Config.Anim.KitCape.LowEndRate | number | 0.5 | AnimationPlayer | Half rate on low-end (w0-spec.md:157) |
| Config.Anim.KitCape.IdleDeg | number | 3 | AnimationPlayer | "Capes sway gently" (w0-spec.md:53): 15% of the walk swing; tuned at W7 |
| Config.Anim.KitCape.IdleSeconds | number | 3 | AnimationPlayer, Wear.Validate | A slow breath, far under MaxHz |
| Config.Anim.KitMythic.RangeStuds | number | 60 | AnimationPlayer | Mythic loops pause beyond 60 studs (w0-spec.md:67) |
| Config.Anim.KitMythic.PauseLowEnd | boolean | true | AnimationPlayer | Paused on low-end (w0-spec.md:67) |
| Config.Anim.KitMythic.Loops.Head_FlameHalo | row | `{ Parts = { "Shell_Glow" }, Seconds = 1.6, DimTransparency = 0.3, PhaseStep = 0, ScaleMin = 0.92, ScaleMax = 1.08 }` | AnimationPlayer, Wear.Validate | Manifest :678. Dim, never off; less dim because the size pulses too |
| Config.Anim.KitMythic.Loops.Cape_Starfall | row | `{ Parts = { "Row1_Glow", "Row2_Glow", "Row3_Glow", "Row4_Glow", "Row5_Glow" }, Seconds = 1.2, DimTransparency = 0.5, PhaseStep = 0.2 }` | AnimationPlayer, Wear.Validate | Capes manifest :1489: brightness runs down the trail |
| Config.Anim.KitMythic.Loops.Cape_Void | row | `{ Parts = { "Row2_Glow", "Row3_Glow", "Row4_Glow", "Row5_Glow" }, Seconds = 2.4, DimTransparency = 0.5, PhaseStep = 0 }` | AnimationPlayer, Wear.Validate | Capes manifest :2491: the rifts breathe |
| Config.Anim.KitOutfit.PhoneCullStuds | number | 90 | AnimationPlayer | w0-spec.md:84 |
| Theme.KitArt.Attributes.Mesh / SpinAxis / SpinPivot / SpinSeconds | string | "KitMesh" / "KitSpinAxis" / "KitSpinPivot" / "KitSpinSeconds" | 46, 46a, Wear, KitArt, AnimationPlayer | One name each, one writer (the chunks) |
| Theme.KitArt.Parts | table | Shell, Collar, Spin, Row, 5, "_Glow" | 46, 46a, Wear, KitArt, AnimationPlayer | Decision 6 |
| Theme.KitArt.Joints | table | HingePrefix "CapeRow", Spin "HatSpin" | Wear, AnimationPlayer | Never `CapeJoint` (decision 10) |
| Theme.KitArt.OutfitInMatch | string | "OwnClass" | Wear.OutfitShows | A3 (decision 13) |
| Theme.KitArt.HingeTolerance | number | 0.05 | KitArt.Validate, make_filing, WearHarness | The 0.04 row overlap (w0-spec.md:62) + 0.01 |
| Theme.Voxel3D.BackOutSlots | table | { Cape = true } | Icon3D | Decision 14 |
| MetaConfig SLOTS "Outfit" (gated) | row | only while Theme.KitArt.Enabled | StatsService, CosmeticService, WardrobeRules, Wardrobe | Decision 1 |
| IconRects.ATLAS_V6 (set in D3) | string | uploaded id (also in content/assets.json "verified"); "" before | IconRects | Decision 17 |

Content rows: `SLICE10_WEAR` → `{ Id, Slot, Name, Rarity, Crates = NONE, InIndex = false, Color = Meta.Rarities[Rarity].Color }`. Every Rarity is provisional (P gate).
- Hats:
  - Head_AcornCap "Acorn Cap" Common
  - Head_StrawSunHat "Straw Sun Hat" Common
  - Head_Nightcap "Nightcap" Uncommon
  - Head_BoleteCap "Bolete Cap" Uncommon
  - Head_TrapperHat "Trapper Hat" Rare
  - Head_CaptainsTricorn "Captain's Tricorn" Rare
  - Head_StargazerHat "Stargazer Hat" Epic
  - Head_AntlerCrown "Antler Crown" Epic
  - Head_EmberLanternCrown "Ember Lantern Crown" Legendary
  - Head_PrismHalo "Prism Halo" Mythic
- Capes:
  - Cape_PlaidCloak "Plaid Cloak" Uncommon
  - Cape_Thunder "Thunder Cape" Legendary
  - Cape_Void "Void Cape" Mythic
  - Cape_Patchwork "Patchwork Cape" Common
  - Cape_Banner "Banner Cape" Rare
  - Cape_Frost "Frost Cape" Epic

(Names and rarities from w0-spec.md:93-103; ids from the key map, architecture-kit.md:326-329.)

## Checks
Every mark runs its control first, and the control must fail.

**C152 (new; C133 part 2)**
- WearHarness, attribute `WearMarks`, 10 marks.
- It maps the plan's C133 Wear list: hub equip → Equip; hat with outfit, ownership per context, redress → Context; Locker preview → C133 Parity; cards bare → Cards. Hinge, Mythic, Hair, Schema, Cull and Leftovers cover Slice 10's own rules.
- "C133 complete" for Release 2 means part 1 at 13/13 and C152 at 10/10.

| Mark | Side | Passes when | Control (must fail first) |
|---|---|---|---|
| Final | server, pure | `KitArt.Validate(ServerStorage.KitArt, true)` returns 0 problems and 0 stand-ins. Reports PENDING (not counted) while stand-ins remain | A detached clone of one real template with its Shell TextureID cleared gives at least 1 problem |
| Hinge | server + C152Hinge | **Server data:** Cape_Starfall's template passes the hinge-face rule (decision 10). Worn on the town character: 5 CapeRow motors; Part0 chain Collar→Row1→…→Row4; exactly 1 CapeJoint. **Wiring** (proves construction only): each hinge's world point is within 0.01 of `torso * CapeJointC0 * CFrame.new(KitHinge)`. **Client,** with `_SetCapeIdle(false)`: 1.5 s at speed 16 gives hem θ 20±4 and each row's angle from the torso w_n·θ ±10% (bottom row 16.9±3.4); at 20.8, θ 60±6 (bottom row 50.7±5.1); 1 s after a stop, θ has a negative excursion in (−8, 0). Then `_SetCapeIdle(nil)`, standing 6 s in the hub: θ peak-to-peak ≥ IdleDeg and \|θ\| ≤ IdleDeg + 1 | The same cape attached with `Sway = false` has 0 CapeRow motors, and the client reads no row movement |
| Mythic | server + C152Mythic | Head_PrismHalo: HatSpin has Part0 Head and Part1 Spin, and the angle advances 60°±6° in 3 s. Head_FlameHalo: over 1.6 s, Shell_Glow's Transparency spans ≥ 0.25 and its Size ratio spans 0.92 to 1.08 (±0.01). Cape_Starfall: Row5_Glow's brightest moment lags Row1_Glow's by 0.96±0.1 s. Cape_Void: each Row2-5_Glow Transparency spans ≥ 0.4 over 2.4 s | `AnimationPlayer._SetMythicRange(0)`: spin 0°, every span 0, size ratio 1 |
| Hair | C152Hair | Head_Crown (KitHidesHair false): the hair textures on `HairHiddenUnderHat` faces equal the bare count. Head_Beanie: 0 | A Crown clone with the attribute forced true reads 0 |
| Context | server | Owned and equipped Outfit_Knight_SquiresGambeson with Equipped.Class Brawler. Hub Dress: Cosmetic_Outfit with 6 parts, plus a hat. Harness Bed Wars as Knight: worn, ClassGear_* over it, the head piece replaced by the hat. As Brawler: none. Harness Duels: none. Respawn: re-dressed | `Wear._SetOutfitInMatch("Any")` on the server: worn as Brawler (reset to nil after) |
| Equip | server (_TestEquip) | ("Outfit", owned id) sets Equipped.Outfit and Cos_Outfit = id. The unowned Outfit_Brawler_ScrappersGi is refused (`notowned`, unchanged). A Head id in slot Outfit is refused. `false` sets "" | The same id after an Own op is accepted, so the ownership gate is what refused (the snapshot removes it at t152End) |
| Schema | server, pure | Through `StatsService._Test.Migrate`, with the switch on: a v3 record without Equipped.Outfit loads with Outfit "" at SchemaVersion 3. One with an owned outfit keeps it. One with an unowned outfit loads "". Every other Equipped key is unchanged | A fixture holding a Head id in Outfit is reset to "", so the slot rule ran (the reading "kept as given" fails) |
| Cards | C152Cards | The Cos_Cape_Starfall card's Rest includes the half turn (the camera sees the cape's back: dot > 0). The Head_StargazerHat card's 8 box corners project inside its viewport | `Icon3D._SetBackOutSlots({})`: dot < 0 (reset to nil after) |
| Cull | C152Cull | With `UIKit._SetPhone(true)`: a WearProbe rig in Outfit_Knight_SquiresGambeson at 100 studs from the camera has every Cosmetic_Outfit part at LocalTransparencyModifier 1, and 0 at 60 studs. The local rig, with the camera held 100 studs away, reads 0 | `UIKit._SetPhone(false)`: the probe rig at 100 studs reads 0 (reset to nil after) |
| Leftovers | server | Wearables has 38 templates and 204 parts. The Assets.Wearables copy equals the source. No MeshPart outside KitArt or Assets.Wearables is named after a manifest mesh | A scratch Workspace folder holding a MeshPart named W1_Hat_AcornCap is flagged (removed after) |

**c114Kit (KitArtHarness, switch off; extended)**
- Reads: no Outfit in Meta.Slots; no SLICE10_WEAR row; Atlas is not V6; a v3 record with an owned Equipped.Outfit migrates with the key untouched at SchemaVersion 3.
- Control: the switch-on run reads all four the other way.

**Existing checks that change**
- **C133 (WardrobeHarness):** Parity adds Outfit, Hinges and Spin. KitOnly adds an Outfit row. Still 13 marks. Its controls are unchanged, and R2-2a-PARITYCTL still applies (wear Beanie and Cape first). It runs only outside a t152 session (decision 22).
- **C130 (KitArtHarness):**
  - Templates: Validate(source, final once 0 stand-ins).
  - WearOnly: adds the worn outfit.
  - The walkthrough literal 108 becomes 204 (architecture-kit.md:316 and its C130 step).
  - Rollback is unchanged: Outfit is in SLOTS while Theme.KitArt.Enabled, and `_SetEnabled(false)` only changes resolution.
  - Run in both switch states.
- **C125 (GearHarness):**
  - Re-run 9/9 with a class outfit worn under the gear and the kit hat pivot at head × Seats.Head.
  - Re-run again in D3 after atlas-v6 (Cards' wantAtlas).
- **C52 (CutsceneProbe):**
  - Census: +16 Cos_ ids.
  - Expected noCell: 34 on stand-ins and before D3; 0 after atlas-v6.
  - The control is unchanged.
- **C150 (KitProbe):** re-run 8/8. RoomOutfit reads locked cards and is unchanged. A1_DEV_SALE_SHOWN stays 16 (WardrobeHarness.luau:135).
- **C40 and MetaHarness:** INDEX_ALL_TOTAL stays 44 (the new rows have InIndex false). metaGrant must be Outfit-safe.
- **Re-run, no edit:** C30, C50 and C51 (kit cape FaceDegrees), C127 (bot capes now carry CapeRow motors: network ownership), and the c114Kit and c114Wardrobe switch-off boots.
- **world/48:** EXPECTED_PARTS 204; E4 and E5, each with its controls.
- **roblox-playtester Test 7, three scenes, each at most 150 MB GraphicsTexture:**
  1. Room: the room open with every Head, Cape and Outfit chip visited.
  2. Match: `t152Load Match`, the 8-rig harness Bed Wars with class gear (WearHarness).
  3. Cutscene: `t152Load Cutscene`, the Gem Chest reveal of Cape_Starfall with KitArt on.
  - Plus:
    - parts 2,012 of 5,000 at rest; worn parts at most 22 per rig;
    - measured triangles: per worn rig in scene 2 at most 10,500 (gear + outfit + hat + cape), and all worn and held in the match at most 120,000. Each MeshPart counts the faces of `AssetService:CreateEditableMeshAsync` on its mesh content (pcall, cached by MeshId); a block Part counts 12. If the API refuses, the manifest sums are reported and marked "offline count";
    - join time and KitArt.Debug().ms.

## Existing System Interactions
- **KitAssets:** unchanged. The `Cos_Outfit_`, `Head_` and `Cape_` prefixes already route (Theme.luau:716-731).
- **ClassGear and ClassService:** unchanged. The gear goes on after Dress and over the outfit, and HatSkips still applies.
- **StatsService:** byte-identical under the recommended v3 (decision 1). Under v4 it changes only in K3b.
- **ReceiptService and ProcessReceipt:** untouched. Outfits are granted by ClassKit_Buy. Champion grants stay in ProcessReceipt (C151 proved them).
- **NameTag:** unchanged. Tall hats and the tag are checked in W1 (R14).
- **ChestCutscene:** unchanged. Kit Head and Cape items rise as their templates, and the new rows are in no chest. Mythic loops do not run on cutscene or card clones.
- **UIKit:** keepLocked guard only (R2-K3-ICONFAIL).
- **Wardrobe and WardrobeRules:**
  - Owned outfits get Wear.
  - The room's "In a match as" uses the tried-on outfit's class, else EquippedClass (Wardrobe.luau:346-354). With the WardrobeStage change, a worn outfit of another class hides under the match look.
  - A try-on sends 0 Locker_Equip (C133 TryOn).
- **CharacterSkin team band:** an outfit's Torso covers the band in a class match (R4).
- **Edge cases:**
  - A template missing at run time: Wear.Attach returns nil and KitAssets warns once (KitAssets.luau:113-117).
  - A cape stand-in with rows behaves like the real one.
  - A real template with a row missing hinges up to the gap, then goes rigid.
  - A loop part missing from a template is skipped. Wear.Validate checks the row names; C152 Mythic checks the four items.

## Build Order
Rules for every step:
- Each save is publish-safe. The Theme switch lines stay as they are. The new rows, the slot and the atlas are behind Theme.KitArt.Enabled. Nothing on sale changes.
- No "PASS" or "gates passed" line is written before the end of a step (memory aiden-publishes-on-gates-passed).
- No play session runs while a game is in front.

**(a) Offline and in Edit (no Aiden)**
1. **A1 Commit policy (Game Master; board issue #5)**
   - Root .gitignore gains: `T-Interactive/games/voxelwars/art/kit/wear/*/stills/`, `T-Interactive/games/voxelwars/art/kit/wear/*/wear-*-contact.png`, `T-Interactive/games/voxelwars/art/kit/wear/round1/`, `T-Interactive/games/voxelwars/art/kit/wear/outfits/coverage/`, `**/__pycache__/`.
   - Commit art/kit/wear/*/items/ (38 PNG + 38 FBX), the 16 sheets wear_<family>_N.png, the 3 family FBX, the 3 manifests and 3 checks, art/kit/wear/w0r2_board_build.py, reports/v1/wardrobe-art/w0r2-board/ (1.4 MB), and tools/kit/make_wear.py, make_fx_tex.py and render_fx_board.py. That is about 38.3 MB, about 29.5 MB of unique blobs.
   - Verify `git ls-files art/kit/wear` and record the hash. Nothing is deleted.
2. **A2 make_wear.py (experience-designer writes decisions 3 and 4; the Game Master runs it)**
   - Command: `"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/kit/make_wear.py -- --family all --boxes-only` (the tool's own invocation, make_wear.py:3-5).
   - Expect: 3 manifests changed (meshBoxes 166, items[].pixelSha1 38), 0 other files changed (sha1 list), exit 0.
   - Also prove `--only W1_Hat_AcornCap` without `--merge` exits 5 and writes nothing.
   - Commit.
3. **A3 Tools (luau-scripter: make_filing.py; experience-designer: make_atlas.py VW_ATLAS_WEAR)**
   - Run `python -I tools/kit/make_filing.py --family wear --standins`: expect "38 templates, 204 parts" and the hinge-face worst gap. A cape outside the tolerance stops here and goes to the art session.
   - Run `--file --preview`: ITEM_IDS 0, every geometry refusal applied.
   - Record 46's bytes and djb2. Over 44,000 bytes, it is sent by the 49 route.
4. **A4 Studio code (luau-scripter, Edit; Studio reachable; one write per file, in this order)**
   1. Theme and Config rows.
   2. KitArt.Validate.
   3. Wear.
   4. CosmeticService.
   5. MatchService.
   6. CharacterSkin.
   7. AnimationPlayer.
   8. Icon3D.
   9. WardrobeStage.
   10. UIKit (keepLocked).
   11. IconRects (ATLAS_V6 "", AtlasV6, gated KIT_CELLS).
   12. MetaConfig (the SLOTS line and SLICE10_WEAR).
   13. The harness (WearHarness, WardrobeProbe, WardrobeHarness, KitArtHarness, MetaHarness, GearHarness, CutsceneProbe).
   14. world/48 regenerated.
   - Then run world/46a v2 in Edit: expect `made 0 refreshed 38 real 0 orphans 0 templates 38 parts 204`.
   - Then world/48 (FINAL false): `pass` true.
5. **A5 Review:** mirror and mirror-gate (S2 quiet: StatsService untouched; C3 clean). luau-reviewer on the code (UIKit re-reviewed for ICONFAIL), 46a v2, the 46 preview, make_filing, and the make_wear and make_atlas diffs. Fix loop to `VERDICT: PASS`.
6. **A6 Effects hosts (board issue #1, parallel):** the effects agent re-copies the four Mythic hosts from the committed items/ and the hinged and spin rows (Slice 11 prep).
7. **A7 File the asks:** Ask S, Ask V, the schema flag, Ask U, Ask W and the product icon go under WAITING ON AIDEN.

**(b) Stand-in session (Ask S), then save (Ask V)**
1. **B1:** Ask S answered. The foreground is checked in its own call: no game, display awake (RenderStepped > 0), get_studio_state Edit, DevPlayLock nil.
2. **B2 Structural test:** roblox-playtester Tests 1-8 on stand-ins, including the switch-off boots (c114Kit with its new readings).
3. **B3 Play on stand-ins:**
   - t152Begin, check C152 at 9/10 (Final PENDING), then t152End (snapshot restored).
   - Then C133 13/13, C130 8/8 (both switch states), C125 9/9, C127, C30, C40, C50 and C51, C52 (noCell 34), C150 8/8.
   - Locker-opening checks run under WardrobeProbe RoomOff where needed (R2-2a-RUNSHEET).
4. **B4 Save (Ask V):** Aiden saves, and the Game Master confirms "Saved new changes" in the log.

**(c) Uploads and import (Ask U)**
1. **C1:** Ask U answered, including who clicks Import 3D and Save.
2. **C2 Uploads (Game Master)**
   - 38 files: hats (16 × 512 px, 4,220,872 B), capes (14 × 512 px, 3,440,395 B) and outfits (8 × 1024 px, 8,756,416 B), from art/kit/wear/{hats,capes,outfits}/items/<group>.png.
   - Serve them on 127.0.0.1 (a free port, from the 8765-8768 precedent) for the upload only. Upload with the Studio MCP `upload_image`, one family at a time; on an error, wait and retry once. Stop the server and confirm the port is closed.
   - Read each back with `AssetService:CreateEditableImageAsync` at full size (512 or 1024).
   - A refused or failed image keeps that item on its stand-in and is reported.
3. **C3 Record:**
   - Fill art/kit/wear/uploaded-wear.json (decision 3) and add each id to content/assets.json "verified".
   - Run `make_filing.py --family wear --file` (46 and 48's block), then `--check`. Record bytes and djb2.
   - Commit.
4. **C4 Wait until Studio is free:** Aiden's "Stopped, go ahead" or "I'm out, go ahead"; no game in front; get_studio_state Edit; DevPlayLock nil; display awake.
5. **C5 Pilot Import 3D (board issue #6), 4 files:**
   - Files: art/kit/wear/capes/items/W1_Cape_Champion.fbx (7 meshes), art/kit/wear/capes/items/W0_Cape_Starfall.fbx (11), art/kit/wear/hats/items/W1_Hat_PrismHalo.fbx (3) and art/kit/wear/hats/items/W1_Hat_AcornCap.fbx (1, the single-mesh case).
   - File > Import 3D → Import Queue → preset Studio Default: Stud, factor 1, Merge Meshes off, No Rig, Front/Top → Import.
   - If Aiden handed it over: request access to Roblox Studio once (check list_granted_applications against the running exe after any Studio update). Never open_application on Studio. switch_display LS27FG51x. Check the foreground in its own call, and run front.ps1 -Title Studio right before the one computer_batch that holds the whole job.
   - Otherwise Aiden imports with the same preset and says "imported".
   - Never Publish, never Publish As, never Game Settings. A white Import Preview means the display is asleep: stop and ask.
   - Check that every new MeshPart has a MeshId: 22 expected. Record how each file arrived (a Model named after the file, or a bare MeshPart).

**(d) Studio after the import (Game Master, at once, no save in between)**
1. **D1 Run world/46** (whole, or by the 49 route: parts into a temporary ModuleScript, each part and the whole checked by djb2, the module removed after).
   - Expect `filed 4, refreshed 0, missing 34 (...), duplicates 0, stand-ins left 34, containers removed <C5's count>, leftovers removed 0, leftovers kept 0, warnings: none`.
2. **D2 Run world/48** (FINAL false): pass, with E4 at 0 leftovers and E5 exact on the 4 real templates. Edit checks per template: names, flags, TextureID = its item id, KitHinge on the rows, spin attributes, KitDigest, no SurfaceAppearance or joints.
3. **D3 Save:** by computer use if handed over (zoom the File menu first: Save to Roblox sits just above Publish) or by Aiden. Confirm the log line "Saved new changes".
4. **D4 Pilot play check** (under Ask U's session):
   - C152 Hinge and Mythic (spin) on the real Starfall, Champion and Prism Halo, and Acorn Cap filed by exact name.
   - Stills W-P1 (Prism Halo, two frames 4.5 s apart, about 90° turned), W-P2 (Starfall back view standing, walking 16 and sprinting 20.8: the front-back orientation check for issue #6), W-P3 (Champion Hat and Cape, front and back) and W-P4 (Acorn Cap).
   - A pivot or axis fix is a make_filing change, then 46 again (idempotent). No new upload.
5. **D5 Full import:** the other 34 item FBX (144 MeshParts) by the same procedure.
   - world/46: `filed 34, refreshed 4, missing 0, duplicates 0, stand-ins left 0, containers removed <34 × C5's per-file rule>, leftovers removed 0, warnings: none`.
   - world/48 with FINAL true: pass.
   - Edit checks, then save as in D3.

**(e) Review, structural test, stills, icons**
1. **E1:** mirror and mirror-gate. luau-reviewer on the 46 output and any fix. roblox-playtester Tests 6 and 7 (three scenes, measured triangles, parts, join).
2. **E2 W stills session:** the walkthrough below, played by computer-player and the Game Master. The stills go to Aiden for Ask W.
3. **E3 After W says yes:**
   - The art session runs `VW_ATLAS_WEAR=1` (decision 17): the 46 named cells; every other pixel byte-identical to v5; the proof sheet in the report.
   - Upload 1 image, record IconAtlasV6 in uploaded-wear.json, update content/assets.json, and set IconRects ATLAS_V6 (gated).
   - Expect C52 noCell 0. C125 re-run 9/9. Reviewer, mirror-gate, save.
   - Champion Bundle icon: the art session renders a 512 px picture of the Champion Hat and Cape from the item FBX and PNG. On the icon ask's yes, the Game Master uploads it in Aiden's Chrome (Creator Hub, his OK on the save) and reads it back through the developer-products API.
4. **E4 Redo loop** for any named item:
   1. The art session runs `--family <fam> --only <group> --merge`. The freeze stops it (exit 4) until the Game Master moves that group's entry under `"retired"` in uploaded-wear.json (id and sha1 kept).
   2. `--boxes-only --family <fam>` re-run as the proof: 0 changes.
   3. sha1 list of art/kit/wear: only items/<group>.png, items/<group>.fbx, the family manifest and its checks changed.
   4. Commit (decision 19).
   5. A new studio_ui ask for the one upload. Upload, read back, record the new top-level entry and keep the retired one, update content/assets.json.
   6. `make_filing --file`, then `--check` (46 and 48 regenerated with the new id, boxes and digest). Commit.
   7. Studio free. Re-import that one item FBX. Run 46 by the 49 route if large: expect `filed 1, refreshed 37`.
   8. Per-template checks for that key: TextureID = the new id, Sizes = the new boxes, KitDigest = the new digest.
   9. 48 (FINAL true: E5 exact). Save. Re-stills of that item. C152 Final.
   10. If the item has a cell, re-render that cell (VW_ATLAS_WEAR with that key only) under its own upload ask.
5. **E5 Record:**
   - state.json: R2-S10 done.
   - next_planned:
     - R2-S10-FEEL, with the K3b status from Ask W's answer;
     - R2-8C-HIDE ("armor hides the outfit pieces it covers via Wear Options.HidePieces; re-run the match rig with real tier counts", owner roblox-architect then luau-scripter);
     - R2-S11 for the particle effects if not already filed (its K3b status is not set here);
     - the K3b precondition "no SLICE10_WEAR row with Crates NONE".
   - The Slice 12 hand-off note: the 16 rarities are proposals, and a glowing item dropped below Epic is an E4 redo.
   - buglist: R2-C52 and R2-K3-ICONFAIL to FIXED.
   - architecture-kit.md amendments (sections 5 and 8).
   - Commit and push.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace (actual 2,012) | +0 | Import 3D Models are filed out or cleaned up by 46 within the same session; 48 E4 proves 0 left |
| ServerStorage.KitArt.Wearables | 108 → 204 | 38 Handles + 166 meshes (stand-ins v2 have the same count) |
| ReplicatedStorage.Assets.Wearables (run-time copy, Studio until K3b) | 108 → 204 | Not in Workspace |
| Per worn rig | up to 22 | hat 2-4 + cape 7-12 + outfit 6 |
| 8-rig scene (Test 7 scene 2) | up to 176 worn | Against 5,000; InMatchMaxPerRig stays 3 (MetaConfig.luau:3299-3300) |
| Triangles | 35,629 in templates | Measured in Test 7 scene 2: per rig ≤ 10,500, match ≤ 120k. The board's 7,377-9,320 counts armor at its 3,200 cap (board :55-66) |
| Texture | 30 × about 1.4 MB + 8 × about 5.6 MB | Estimates: about 67 MB in an 8-player worst case plus 11 MB of gear (w0-spec.md:151-153); about 87 MB with every room card mounted. Cap 150 MB in each of Test 7's three scenes |

Total Workspace: 2,012 of 5,000; reserve 2,988.

## PLAY-TEST WALKTHROUGH
Goal: every final wearable shows and behaves in game in Studio. Capes hinge and idle-sway, the four Mythic moving parts run, hair follows KitHidesHair, outfits follow A3 (the room preview included), cape cards show their outside, and phones cull far outfits. Aiden gets the W stills to judge.

Proof:
- `ServerStorage.VoxelTest` attribute `WearMarks` = 10 (C152), read by `execute_luau` Server within 10 s of `check C152`.
- Also, from Edit before play: world/46's last return reads real templates 38 (filed + refreshed), missing 0, duplicates 0, stand-ins left 0, leftovers kept 0, and world/48's JSON has `pass = true` with FINAL true.

Controls:
- E opens a station prompt.
- Room drivers: `Controllers.Wardrobe._Act("Card", id)` and `_Act("Main")` (the drivers KitProbe.luau:685-698 use), and the room's "In a match as" switch.
- Harness: `HarnessCall` t152Begin, t152Load, t152Server, check C152, t152End, check C133/C130/C125.
- Overrides (Studio only): Wear._SetOutfitInMatch, Icon3D._SetBackOutSlots, AnimationPlayer._SetCapeIdle and _SetMythicRange, UIKit._SetPhone. Each is reset to nil after use.
- Poses for stills: real input (the sprint key, Space) or `AnimationPlayer.DebugViewClip(model, "Sprint" | "Jump_New")` on probe rigs.
- Camera holds use BindToRenderStep and are handed back with task.delay(4). Frames are taken by PrintWindow (cap2.ps1) and cropped to the viewport.

Hazards per zone:
- Hub and dressing room: none.
- Harness Bed Wars and Duels matches (bots idle by the harness flag): a death is expected and not a failure, because the respawn re-dresses, which the Context mark uses.

Steps:
1. In Edit: get_studio_state is Edit, DevPlayLock is nil, no game is in front, RenderStepped > 0. Run world/48 (FINAL true): `pass` true, E4 0 leftovers, E5 exact. Install AgentHelpers.
2. start_stop_play. Expect Server and Client datamodels and KitArt.Debug().ran true. Assets.Wearables holds 204 parts.
3. t152Begin. Expect the snapshot taken, the decision-22 grants in place, and ok true (a chest Head row and Outfit_Brawler_ScrappersGi still unowned).
4. check C152. Expect WearMarks 10 and `controls=10/10 failed as expected`.
5. t152End. Expect the snapshot restored (Owned and Equipped as before step 3) and 0 WearProbe instances.
6. t152Begin { stills = true }. Room stills (the room open, each card by `_Act("Card", id)`; Test 7 scene 1 read here):
   - W1: the 16 hats on the Head shot, checking the Stargazer and Champion tops (board issue #7).
   - W2: the 14 capes on the Back shot, plus the Frost Cape on the lap.
   - W3: the 8 outfits on the Outfit shot, front and back, each with "In a match as <its class>" on, so it shows under its gear.
7. Mythic stills, W8: Flame Halo, Starfall and Void, two frames half a loop apart each.
8. Match stills: `t152Load Match` (Test 7 scene 2 read here).
   - W4, all 8 classes, each in its outfit and gear: front, back, Run, Sprint and Jump_New frames, with the board's worst frame named per class (board :68-73):
     - Brawler and Forager: left sleeve at idle (and the Brawler wrap corner, issue #2);
     - Builder, Scout and Tank: right trouser leg at the end of the run;
     - Miner: left sleeve, jumping;
     - Knight: the top's back against a sprinting head;
     - Medic: right trouser leg, jumping (and the arm band corner, issue #2);
     - Knight and Tank torso against a sprinting thigh (issue #3).
   - W5: the 8 rigs at 30 studs: can the teams be told apart (R4)?
9. W6 cards: the Locker grid with hat, cape and outfit cards (cape outside, tall hats whole). W7 hub: the player in outfit, cape and hat walking past the plaza, then standing (idle sway). `t152Load Cutscene` (Test 7 scene 3 read here).
10. t152End. Expect the snapshot restored, 0 WearProbe instances, no WardrobeClone.
11. check C133 (13/13), check C130 (8/8), check C125 (9/9). Each Test 7 GraphicsTexture reading is at most 150 MB.
12. Stop play. In Edit: DevPlayLock nil, no strays, 48 passes again.

Abort if:
- world/46 or world/48 did not pass in Edit;
- a MeshPart named after a wear mesh sits outside KitArt;
- any C152 control did not fail;
- t152Begin returns ok false;
- Assets.Wearables is missing at boot;
- RenderStepped stays 0 (display asleep: frame-free marks only, and ask Aiden to wake it).

## Risk Areas
- **R1 HIGH, publish on sight in the import window.**
  - Raw MeshParts sit in Workspace between Import 3D and world/46. They carry no Kit attribute, so 48 E1 misses them.
  - Mitigation:
    - 46 runs in the same session right after the import, and its leftover clean-up removes duplicates and mistaken imports.
    - The save comes only after 48 E4 reads 0.
    - The ask asks Aiden not to publish between "importing now" and "clean, saved".
    - If he publishes in the window, the Game Master reads published-versions, and the next publish follows the clean-up.
- **R2 MEDIUM, hinge pivots or axes after import (board issue #6).**
  - Mitigation:
    - C0 and C1 come from KitHinge and the box centres, never from mesh origins.
    - The hinge-face rule catches a pivot/box frame mismatch offline (make_filing) and in Studio (Validate, C152 Hinge).
    - A front-back flip inside a mesh is caught only by W-P2 and 46's axis warnings.
    - The 4-item pilot runs first. Any fix is a generator change, with no re-upload.
- **R3 MEDIUM, texture memory in the room** (about 87 MB of wear alone if every card mounts; an estimate).
  - Mitigation: Test 7 scene 1 with every chip visited. The levers are wear cards on atlas-v6 cells (Theme.Voxel3D FlatHostParents style) or a lower MaxAnimating.
- **R4 MEDIUM, an outfit's Torso covers the team band in class matches.**
  - Mitigation: the board kept every outfit's dominant colour at least delta E 23.3 from every team colour (board :76-87), and the name tag carries the team colour. W5 is Aiden's judgment; a band follow-up would be its own feature.
- **R5 MEDIUM, world/46 over the ~48 KB transport limit.**
  - Mitigation: the 49 route with djb2 per part (the precedent took 72 KB in 4 parts). Never re-encode around a safety stop.
- **R6 MEDIUM, rows, the slot or the atlas leaking live.**
  - Mitigation: everything is gated by Theme.KitArt.Enabled. c114Kit's new readings prove it with the switch off; 48 E2 counts the switch lines. The K3b precondition keeps the 16 rows out of live until Slice 12 gives them pools.
- **R7 MEDIUM, the spec conflict** between w0-spec section 9 "(hub and match)" and A3: A3 wins (decision 13).
- **R8 LOW, uploads** (38 calls; rate limits and moderation unknown).
  - Mitigation: family batches, one retry. A failed item stays a stand-in and is listed.
- **R9 LOW, the wrong FBX imported** (a family FBX or a double import).
  - Mitigation: world/46 refuses duplicate names, keeps the stand-ins and removes the leftovers. The ask names the item files only.
- **R10 LOW, glow look:** Neon with a TextureID and Color white may wash out.
  - Mitigation: the pilot stills (Prism Halo, Starfall rows) and W8. The fix lives in the 46 generator (for example Color from the rarity row).
- **R11 LOW, an outfit part named `Torso`** could be found by a recursive `FindFirstChild("Torso", true)`.
  - Mitigation: the grep of src-mirror finds none, and AnimationPlayer's scan is not recursive (AnimationPlayer.luau:803). The reviewer re-greps the delta.
- **R12 LOW, Training's mid-life SetClass:** the outfit context updates at the next spawn only.
- **R13 LOW, the chest cutscene** shows a rising cape from its front. This is pre-existing (no back-out there), and no new row is in a chest.
- **R14 LOW, tall hats against the name tag:** checked in W1.
- **R15 LOW, id headroom:** Outfit_Miner_LamplightCoveralls is 31 of 32 characters (RateLimiter.luau:92). A future skin name over 32 fails make_filing's exit-2 rule and needs a shorter group name.
- **R16 MEDIUM, losing the untracked art:** A1 commits it before anything else.
- **R17 LOW, a Team Create drop mid-filing:** re-list studio_id and re-check hashes. 46 is idempotent.
- **R18 LOW, StatsService header comment drift under v3:** recorded in the MetaConfig comment and bug F8 (decision 1).
- **R19 MEDIUM, the Mythic loop look:** Transparency on textured Neon and the Flame Halo size pulse moving its cores.
  - Mitigation: W8 stills. Every value is a Config row; ScaleMin = ScaleMax = 1 turns the size pulse off.
- **R20 LOW, triangle counting:** CreateEditableMeshAsync may refuse a mesh.
  - Mitigation: pcall, then the manifest sums, labelled "offline count".
- **R21 LOW, harness profile drift:** decision 22's snapshot and restore. t152Begin refuses when the unowned ids it needs are owned.
- **R22 LOW, rarities change at the P gate:** a glowing item dropped below Epic is an E4 redo (decision 16).
- **Board issues:**
  - #1 MEDIUM: assigned to the effects agent at A6 (hosts re-copied from the committed items/ and the hinged and spin rows; Slice 11 maps Parent "Hat"→Shell and "RowN"→RowN by KitMesh).
  - #2 MEDIUM: method accepted; W4 corner stills (decision 18).
  - #3 MEDIUM: accepted; W4 Sprint and Jump_New stills for all 8 classes (decision 18).
  - #4 LOW: no action now; R2-8C-HIDE re-runs the match rig, and Options.HidePieces is the hook.
  - #5 LOW: A1.
  - #6 LOW: decision 10, pilot C5/D4, C152 Hinge and Mythic, W-P2.
  - #7 LOW: decision 14, W1 and W6.
  - #8 LOW: already true (decision 9).

## Mobile Checklist
- [x] every action has a touch path (2a's room buttons; no new input)
- [x] UI Scale-based, 44 px targets (no new UI)
- [x] parts under budget (Workspace +0; up to 22 per rig; the phone outfit cull at 90 studs, proven by C152 Cull)

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "About 75 minutes with no game open on the PC and the display awake, for the Slice 10 checks on the stand-in hats, capes and outfits: the new wear check (swinging and idling cape rows, the Mythic moving parts, hair under hats, outfits only in their own class's matches, the phone distance rule, the save-format reading), then the dressing-room, kit, gear and icon checks and the structural playtest. Claude drives Studio; nothing for you to click. Everything stays Studio-only.", "since": "2026-11-13" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once the Slice 10 code is reviewed and proven on the stand-ins: Wear, CosmeticService, MatchService, CharacterSkin, AnimationPlayer, Icon3D, WardrobeStage, UIKit, IconRects, MetaConfig, Theme, Config, the new WearHarness and the regenerated stand-in templates. All of it is Studio-only; saving publishes nothing. The MCP cannot save.", "since": "2026-11-13" }
- { "gate": "live_publish", "ask": "Saved player data gains one new field when Release 2 goes live: the class outfit you wear. I propose keeping the save format at version 3 with no upgrade step (older servers simply leave the field alone, and going back to today's version loses nothing). OK, or should Release 2 move the save format to version 4 with an upgrade step, written into the Release 2 switch-on change?", "since": "2026-11-13" }
- { "gate": "studio_ui", "ask": "May I upload the 38 new item pictures (16 hats and 14 capes at 512 px, 8 outfits at 1024 px; 16.4 MB; art/kit/wear/{hats,capes,outfits}/items/*.png) to your Roblox account, then bring their 38 matching models (items/*.fbx, never the wear-*.fbx files) into Studio with File > Import 3D in two goes (first the Champion Cape, Starfall Cape, Prism Halo and Acorn Cap, then the other 34), filing each go at once, and Save to Roblox after each go and after the icon sheet? You choose who clicks: say 'you do it' and I run Import 3D and Save by computer use (I ask for access once), or do them yourself with the preset I give you (Studio Default: Stud, factor 1, Merge Meshes off, No Rig, Front/Top) and tell me 'imported' and 'saved'. Then about 60 minutes of checks and pictures in Studio with no game open and the display awake; I drive. I never press Publish; please don't publish between my 'importing now' and 'clean, saved' messages.", "since": "2026-11-13" }
- { "gate": "studio_ui", "ask": "W stills: look at the in-game pictures of all 38 items (dressing room, hub, a Bed Wars match with all eight classes in their outfits under their gear, eight players at a distance, and the four Mythic moving parts) and answer yes, or redo and name the items. Note: the Flame Halo's flame cores pulse together, because they are one piece in the model, and the Mythic particle effects come later with the effects slice. A yes also lets me upload one small-icon sheet (art/icons/atlas-v6.png: icons for all 38 items and the eight Kit titles) and save. Two questions: (1) Should a class outfit also show in modes without classes (Duels, TNT Run, Spleef, Murder Mystery)? I set it to no, to match the Locker line 'Shows in matches when you play the Knight'. (2) May Release 2 ship before the new wear sounds, the try-on motions and the chest-reveal stands (they would follow in a later update), or should it wait for them?", "since": "2026-11-13" }
- { "gate": "studio_ui", "ask": "After your yes to the W stills: OK for Claude to upload a 512 px picture of the Champion Hat and Cape, rendered from the approved models, as the Champion Bundle developer product's icon in your Chrome (Creator Hub, with your OK on the save; no price, name or description change)? Until then Roblox's purchase window shows its default icon; you may also say to ship with the default.", "since": "2026-11-13" }

There is no pricing ask: the new rows have no price or pool until Slice 12's P gate, and their rarities are proposals for it.

## REVIEW DISPOSITION
1. pipeline, "The D4 redo loop cannot work with make_wear.py and make_filing.py as they are": FIXED. Verified at make_wear.py:3333-3341, 3385-3393, 3451-3462, 3486-3487 and make_filing.py:407-434. Decision 4 now refuses `--only` without `--merge` or `--out`, adds `--merge` (only that group's item files and rows, no sheets or family FBX), and makes every manifest write carry meshBoxes and pixelSha1. Decision 3 now says the freeze covers item images only (the sheets have no entry). E4 is the full redo sequence (merge, boxes proof, sha1 list, commit, upload ask, retired entry kept, make_filing --file/--check, import, 46, per-template TextureID check, 48 with E5 exact ids, re-stills).
2. pipeline, "Two Aiden steps are missing from WAITING ON AIDEN: the A6/A7 play session and the save of the A4 code": FIXED. Verified against asks 47, 48, 50 (sessions) and 46, 49, 51, 52 (saves) in state.json:484-523. The stand-in play steps moved to phase (b) under a new Ask S, and Ask V (save) follows B3, before any upload.
3. pipeline, "No atlas-v6 renderer exists, and no step builds one": FIXED. make_atlas.py:24-33 and :622-628 have only the v4, ONLY and GEAR modes. Decision 17 adds the VW_ATLAS_WEAR=1 mode with an owner, a review and a byte proof, names the 12-cell exemption, and lists the tool under Tools and chunks.
4. pipeline, "The import pilot has no single-mesh item, and decision 8 drops the single-child fallback": FIXED. The fallback is verified at 41:177-186, 42:78-79 and 49:1233. The pilot adds W1_Hat_AcornCap (22 MeshParts), decision 8 keeps the fallback behind uniqueness, and C5's container count comes from the pilot. A single-mesh hat's mesh, group and file share one name, so exact match also covers a bare MeshPart named after its file.
5. pipeline, "A duplicate import leaves raw MeshParts in Workspace with no clean-up step": FIXED. 42:162-177 removes only empty containers. 46 gains the leftover clean-up (decision 8) with `leftovers removed` and `leftovers kept` in its return, and 48 E4 gates the save.
6. pipeline, "Two Phase-(a) commands fail as written": FIXED. A2 uses the invocation from make_wear.py:3-5 (full Blender 5.1 path, --factory-startup --background --python). `--preview` now skips only the uploaded-wear.json refusals and keeps every geometry refusal (make_filing.py:426-428 would otherwise refuse). `which blender` could not be run here (no shell); the documented path is the tool's own.
7. code, "t152Begin's permanent 38-id grant breaks C133 and C152's own Equip mark": FIXED. Verified at WardrobeHarness.luau:1173-1189 and StatsService.luau:12, 1190-1225. Decision 22 adds the metaGrant snapshot and restore (MetaHarness.luau:330-387), minimal grants, a refusal unless a chest Head row and Outfit_Brawler_ScrappersGi stay unowned, and stills equipped by `wear`. C133, C130 and C125 move after t152End (walkthrough step 11).
8. code, "C152 Context and Cards controls depend on changing Theme rows, but Theme is deep-frozen": FIXED. Verified at Theme.luau:2036-2044 and Icon3D.luau:44. Decision 21 adds the Studio-only overrides Wear._SetOutfitInMatch, Icon3D._SetBackOutSlots, AnimationPlayer._SetCapeIdle and _SetMythicRange, and uses UIKit._SetPhone. The Spin control's Config write and the Equip control's "row marked Free" fixture are replaced too.
9. code, "Atlas-v6 (D3) breaks C125 Cards, and GearHarness is not in the modification list": FIXED. Verified at GearHarness.luau:669-686 and IconRects.luau:58-64. IconRects gains an AtlasV6 field, GearHarness's wantAtlas follows V6 when in use (the :1439 rule stays), CutsceneProbe's atlas evidence adds v6, and C125 re-runs 9/9 in E3.
10. code, "C152 Hinge's reading only restates how the joints are built": FIXED. Verified at Wear.luau:88-96, 109 and capes manifest :1578-1654 (w5 = 0.9^1.6 = 0.845). Hinge now states that the wiring reading proves construction only and that issue #6 rests on W-P2. It adds the failing data reading (KitHinge on its row's top face within HingeTolerance, also a make_filing refusal), defines hem as the spring's θ, and bands every row at w_n·θ (bottom row 0.845θ).
11. code, "No check proves the Outfit slot and SLICE10_WEAR rows are absent with the switch off": FIXED. Verified at KitArtHarness.luau:1318-1387 and 48:123-135. c114Kit gains the Slots, rows, atlas and schema readings with switch-on controls, and R6 cites them.
12. code, "Dressing-room 'In a match as' preview shows a worn outfit of another class": FIXED. Verified at Wardrobe.luau:346-354 and WardrobeStage.luau:477-495, 1254-1266. wearSlot passes Context Match with ClassId = s.MatchLook, and SetMatchLook re-wears the Outfit slot (decision 13).
13. complete, "The schema flag the approved plan reserves for Aiden is dropped": FIXED. Verified at amendments :31, architecture-kit.md:416, architecture-wardrobe.md:184 and :718, foreman.json:8 and the plan's :200 and :239. v3 is kept as the recommendation with the v4 path (written into K3b), and the false "nothing it guards changes" framing is corrected. The plain-words ask is filed, along with the C152 Schema mark and the c114Kit schema reading outside schema-guard. luau-notes' gate vocabulary has no schema gate (it says "stop and flag"), so the ask is filed under live_publish because the field first reaches live saves at the Release 2 publish. The Game Master may re-route the gate id through luau-notes.
14. complete, "R2-C52 stays open, so a K3b precondition still fails after Slice 10": FIXED. Verified at roblox-architect-class-kits-k3.md:256, :526, state.json:826-830, :853, buglist.md:8, :15 and make_atlas.py:71. atlas-v6 adds the 8 Kit title cells, C52 expects noCell 0, the keepLocked guard (luau-reviewer-k3a-r8.md:20-58) lands in A4 with a UIKit re-review, and E5 closes both R2-C52 and R2-K3-ICONFAIL.
15. complete, "The Champion Bundle product icon (a K3b precondition) is missing": FIXED. Verified at state.json:465-466, :853 and k3 spec :257, :527, :787. E3 renders and uploads the icon, and the drafted ask is filed (updated) under WAITING ON AIDEN.
16. complete, "Three of the four Mythic moving parts are moved to Slice 11 with no recorded owner": FIXED, by building them in Slice 10 (decision 11, Config.Anim.KitMythic.Loops, C152 Mythic, W8 stills, Ask W's note on the Flame Halo). Correction to the issue: the manifests' `anim` fields are not all null. The four Mythic glow components carry prose loop lines (wear-hats-manifest.json:678, :756; wear-capes-manifest.json:1489, :2491). What was missing was machine data, now in the Config rows.
17. complete, "Test 7 misses the plan's cutscene texture scene and the in-match triangle caps": FIXED. Verified at plan :122-125, :255 and w0-spec.md:144-154. Test 7 now has three scenes (room, 8-rig Bed Wars with class gear, Gem Chest cutscene) and measured per-rig (≤10,500) and match (≤120k) triangle counts, with an offline fallback (R20).
18. complete, "The W stills show only 4 of the 8 class outfits under their gear in a match, and #3's jump frames are missing": FIXED. Verified at board :68-74, :89, :124-130. W3 shows each outfit under its gear through "In a match as", and W4 covers all 8 classes with Run, Sprint and Jump_New frames and the board's worst frame per class.
19. complete, "Approved spec items deferred with no K3b status and no word to Aiden": FIXED. Verified at w0-spec.md:50-55, :79-81, :159-176, :297-298 and AnimationPlayer.luau:823-838. Idle sway is built (decision 10, IdleDeg and IdleSeconds, C152 Hinge's idle reading). R2-S10-FEEL's Release 2 timing is asked in Ask W and recorded in E5. R2-8C-HIDE is filed in E5.
20. complete, "Rarities of the 16 new rows are treated as settled": FIXED. Verified at w0-spec.md:71, :86, :252-256 and state.json:733. Decision 16 marks them provisional in the SLICE10_WEAR comment and the E5 record, with the Slice 12 hand-off note on glow-coupled redos (R22).
21. complete, "The phone outfit cull has no proof": FIXED. C152 Cull runs under UIKit._SetPhone (UIKit.luau:2880) with the 100/60-stud readings and the local-rig reading, and its control is _SetPhone(false). WearMarks becomes 10.
22. complete, "No save ask after phase (a), and the code waits on Ask U's computer-use save": FIXED. Ask V saves the stand-in phase before any upload (with #2). Ask U lets Aiden choose computer use or his own Import 3D and Save, per memory aiden-declines-studio-computer-use.

ARCHITECTURE COMPLETE
