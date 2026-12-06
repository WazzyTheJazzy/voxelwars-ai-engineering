=== EXPERIENCE REPORT ===
Run: voxelwars polish round, the premium Vault, build step 1 (models, sheet, shaft texture, placement rows, stills, motion strip)
Studio: none (build: Blender only, headless; no Studio call, no upload, no insert, no Meshy)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-vault-chests.md (my harness forbids report files, so the Game Master files this text)
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (sections 1, 3, 4, 6, Build Order step 1) + architecture-town.md section 2
Mode: build

SUMMARY: Two hand-modelled display chests now stand on the plinths, built to the architecture's names, palettes and fit numbers:
- an oak chest with brass posts, bands and straps, a 12-segment barrel lid, a hasp, a lock plate with a keyhole and a staple, and iron handles;
- a purple-lacquer chest in a bevelled gold frame on a moulded skirt and claw feet, with three studded bands, a collet holding a turning faceted crest, cabochons and a lock gem.
Coins and cut gems are spilled on the plinths' front ledges. Large triangles bent after the weld: 0.00% on every mesh. The Hinge sign is proved on the filing chain: the front edge rises 0.878 (oak) and 0.980 (gem) studs at +15.
Only these files changed: manifest.json, vault-placement.json, world/49 and make_world_kit.py, plus 7 new files. Batches 1-19, the fix files, atlases 1-3 and every other placement JSON are byte-identical.

BUILT:
- ScreenGuis: none.   Elements: 0.   FX templates: 0 (the effects are rows and anchors, not templates).   Templates edited: none.
- Mobile check: not applicable (no GUI).   Console clean: not applicable. Every run exited 0 with no stop.
- New files, all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\:
  - batch-20.fbx: 11 meshes, 4,362 triangles with panes. sha1 0c3109f0a84d83299563769a2077fcd22825f246.
  - world_atlas_4.png: 1024 x 1024. File sha1 460a6f08aa8f49cb9e03d523316e8f64636c25b6; the generator's pixel sha1 is d38c9f3c50c66fbc2235c2b704088005bc0cb640.
  - fx_vault_shaft.png: 64 x 256 RGBA, white. File sha1 a6eb083add680b129a114b2f6467c91a07664787; pixel sha1 ebe2277e17ed5934c2b9c0f5653b877153a5081c.
    - Alpha falls off softly across the beam (image y), with faint rays.
    - It fades in over the top 14% and out over the bottom 28% along the beam (image x, from ShaftTop to ShaftBottom).
  - vault-chests-1-room.png, -2-closeup.png, -3-side-by-side.png: 1600 x 900 each.
  - strip-vault-chests.png: 2160 x 1168.
- Changed files:
  - manifest.json: 11 rows added, none changed. New header keys: atlas4, atlas4Sha1, kit4Since, gutter4, cells4. The note has one paragraph added.
  - vault-placement.json: 118 to 126 rows. The first 118 are identical and in order.
    - Totals: CrateStage cap 28,000; lights 11 of lightCap 12; room.spill 2, room.fxParts 4, room.showpieceBoxes 2; partsWithBoxesAndFx 147.
  - world/49_file_worldkit.luau: regenerated, sha1 a746e2c5b3828bf898b276116d70097d7ba8e421. The body changes are listed under HANDOFF. No batch-20 rows yet, because there is no WorldAtlas4 id.
  - tools/world/make_world_kit.py: about 2,880 lines added, 45 removed.
    - New: the batch-20 section (sp_convex, sp_sweep, rim_plan, band_prism, block, sp_dome, sp_ring, sp_gem; ISLES4, CW, CG; the painters and the 4 pieces), CELLS4 and _UV4, uploaded_atlas4, vault_fx and vault_well_rect, the stills code (show_angle, chain_pose, hinge_proof, write_vault_shaft, vault_stills, vault_strip, label_layer), and the `vault` still switch.
- Deterministic: a second full run rewrote nothing.

PIECES (counted triangles / target; sizes are the filed model's x x y x z; world box as placed at yaw 270):
- Chest_Vault_Wood: 1,649 of 1,900 (showpiece cap 3,000).
  - Meshes: Body 776 (target 900), Lid 707 (760), Lock 166 (220), Spill_Pane 2 (not counted).
  - Size 5.013 x 3.85 x 3.528. World x 84.28..87.808, z 70.494..75.506, y 205.0..208.85 (209.30 at 15 degrees).
  - Body: plank walls and rim; velvet walls and floor inside. Brass corner posts (also the feet), rim and base bands, two straps front and back, 10 rivets, iron plates, eyes and D-rings, two hinge barrels.
  - Lid: barrel core (12-segment arc, skirts, velvet underside, arched ends), two swept straps, arched brass end frames, brass lip bands, 6 rivets, the hasp.
  - Lock: lock plate (painted keyhole), 4 rivets, staple.
- Chest_Vault_Gem: 2,179 of 2,800 (cap 3,000).
  - Meshes: Body 1,080 (1,150), Lid 874 (1,050), Lock 132 (320), Crest 93 (280), Spill_Pane 2.
  - Size 5.57 x 5.3 (lid crown 4.4) x 3.893. World x 84.065..87.958, z 82.215..87.785, y 205.0..210.3.
  - Body: moulded gold skirt, lacquer box, gold posts, rails and stiles, 4 claw feet, 2 cabochons in bezels, 2 end medallions with cyan studs, hinge barrels, violet velvet.
  - Lid: three swept bands with 6 cyan studs, end frames, lip bands, an octagonal collet, the hasp with a cyan stud.
  - Lock: plate, octagonal boss, hexagonal magenta lock gem, staple.
  - Crest: an eight-sided crystal 0.684 x 0.88. pivotSelf; its box is centred on the spin axis exactly.
- Coin_Spill_Plinth: 312 of 320 (prop). 2.046 x 0.411 x 0.805.
  - 15 eight-sided coins (6 leaning, 9 flat), two stacks of 8 and 5, crown and star faces. Every item rests on the ledge (bottom 205.0).
  - World x 83.147..83.952, z 70.348..72.394.
- Gem_Spill_Plinth: 218 of 320. 1.865 x 0.433 x 0.677.
  - Six stones: 2 eight-sided brilliants, 4 hexagonal cuts, in magenta, cyan and violet. A tipped velvet pouch with a gold cord.
  - World x 83.17..83.846, z 85.641..87.506.
- Contract on both chests:
  - Body (PrimaryPart), Lid, Lock, Crest (gem), Spill_Pane (Neon, no TextureID) with PointLight Spill: Range 8, Brightness 0.1, Shadows false, Enabled false. Colours #FFC66B and #C98BFF.
  - Collision_Body: oak 4.56 x 3.85 x 3.16; gem 5.6 x 4.4 x 3.9. Both inside their plinth tops.
  - Body attachments: Hinge (on the barrels' axis), Mouth (0.1 under the rim), LockSeat, FxMotes_Wood / FxMotes_Gem (front of the lid seam).
  - Glints: oak FxGlint_1 and _3 on the Lid, _2 on the Body. Gem FxGlint_1 and _4 on the Lid, _2 on the Body, _3 on the Lock. Spills: FxGlint_1 and _2 each.
  - CastShadow: true on Body and Lid; false on Lock, Crest, panes and spills.
  - No tags, no attributes, no kept names.
- Point sources: 13 Glint + MotesWood + MotesGem + WellDust = 16, as the architecture's VAULT_POINTS expects.

ATLAS:
- Sheet 4 cells (x, y, w, h from the top left, 4 px gutters, slots as specified):
  - chest_wood (4,4,504,504), chest_gem (516,4,504,504), crest_gem (4,516,248,248), spill_coins (260,516,248,248), spill_gems (516,516,248,248).
- Each cell is a hand-laid map (ISLES4 islands, dilated 8 px into the gaps). Light and wear are painted where they fall on that model: contact shadows by bands, posts, plates and frames; lit plank edges; bevel highlight lines; grime low down; a lacquer reflection.
- Density: oak front 68 px a stud, lid 66; gem front 60, lid 57; lock plates about 130; brass and gold trims 83 along.
- Sheet used: 68.8% with gutters. The lower half and the slot at 768..1024 x 512..768 are free.
- Memory: about +5.3 MB with mips, plus 0.1 MB for the shaft, as the architecture estimated.
- Atlases 1-3 are byte-identical (all the generator's proofs passed). UPLOADED_CELLS4 is empty: freeze it to CELLS4 at upload.

CHECKS RUN:
- Frozen checks:
  - check_frozen: "37 Gate B meshes keep their digests".
  - check_town_frozen: "239 meshes of batches 1-19 keep the digests the manifest recorded … the 3 T64 ceiling pieces and the 14 T66 pieces are re-cut with their boxes, centres, collision boxes and triangles kept".
  - Log: "not rewritten: batch-1.fbx … batch-19.fbx".
- Before and after sha1 of all 171 art and world files: only the 4 changed files and 7 new files listed above differ.
  - fix-t40, fix-ceiling, fix-flat, every other placement JSON and every earlier still are unchanged.
- Budgets: the new kind showpiece (3,000) and prop (320) hold.
  - CrateStage: 24,578 triangles with panes (24,350 counted) of 28,000.
  - CrateStage parts: 141 kit MeshParts (147 with the 2 Collision_Body and 4 fx Parts) of 240.
  - CrateStage lights: 9 Glow + 2 Spill = 11 of 12.
  - Town: 231,695 of 350,000 triangles, 1,214 kit MeshParts, 72 Glow + 2 Spill = 74 of 120.
- Re-import of batch-20.fbx in a clean Blender:
  - Names are exactly the 11 keys, triangles equal the manifest, sizes match to 0.0001, scale 1.
  - All UVs are inside their own cells, apart from the two Neon panes' (0,0), which carry no texture by design, as every kit pane does.
- Weld simulation (T64 method, on the FBX): large-triangle bent share 0.00% on all 11 meshes.
  - By component, every flat block, bevel and box has 0 bent area and 0 hard shared positions.
  - The only hard shared positions are on parts meant to read round: rivet and stud domes, the D-rings, staples and bezel rings, hinge barrels, claw feet, the hasp's rounded tips, coin rims, the pouch and its cord.
  - The lid bands' swept faces bend smoothly along the arc (3.0% and 2.7% of their area, by design).
  - Two real faults found and fixed on the way:
    - A bevel of exactly 2 x WELD_GAP put a face's cut corner on its side's. band_prism now refuses it.
    - Eight-facet points shared positions on the crest and studs; recut so each vertex joins three facets.
- Room check (fit_check through the filing chain, at 0 and 15 degrees):
  - Footprints inside the 6 x 6 tops; bottoms 205.000.
  - Chests centred 0.044 (oak) and 0.011 (gem) off the plinth's middle.
  - Kept Beam column clearance: oak 2.494, gem 2.215 (Collision_Body 2.2).
  - Nothing new above 221.5 in the well column: highest is the dust anchor at 220.4; ShaftTop sits at 221.3.
  - PromptAnchor 7.76, waypoint 27 14.43, probe stand 10.99 or more away.
  - New solids exist only on the plinth tops, so the walks do not change. verifyTown is the world-builder's step 4.
- Well rect, read from Ceiling_Oculus_16: x 83.415..88.585, z 76.4..81.6, centre (86.0, 79.0). Pile top read from Gold_Pile: 203.22, so the glint anchors sit at 202.92.
- Selene (pipeline/vendor/selene.exe, game selene.toml): 0 findings on 49 at HEAD, 49 as written, and the full preview with the batch-20 rows. A planted probe proved Selene was live.
- Looked at full size: all four images, 1:1 crops of the chests in the room, the strip's Answer frames, the sheet, plus a plastic-versus-diffuse A/B of the oak close-up.

WHERE THE STILLS FLATTER ROBLOX:
1. The weld is my simulation. The 0.015 cuts assume Roblox's weld tolerance is under 0.015, as T64 and T66 did.
2. The plastic stand-in for SmoothPlastic reflects the dim room at grazing angles, so the up-facing lids read darker and greyer in the stills. The A/B shows the paint and the light set their value too. Roblox reflects its sky cube and may lift them a little.
3. The Neon panes are rendered as emission at 1 - Transparency, under bloom. At Near and Answer, from above, the pane reads as a flat glowing slab in the gap. This is the architecture's known LOW risk.
4. The Spill and Well lights are Blender point lights on the kit's mapping (energy = 30 x Range x Brightness / 2), with inverse-square falloff, not Roblox's Range.
5. WellShaft is drawn as a camera-facing quad with normal blending at Brightness 1. Roblox's LightEmission 0.6 blends partly additively, so it may read brighter in play. I assumed a Beam's texture x runs from Attachment0 to Attachment1.
6. The effects are a frozen sample: about 22 dust specks, 3 + 5 motes, 1-2 glints and the puffs as sparkle sprites. The real emitters move, fade and use sparkles_main.dds.
7. The room is lit like the run-2 room stills: one flat ambient, every Glow on, Chandelier_1 shadowed, the upper storey left out. Studio's room reads brighter than these stills (town-art-05 against town-room-2).
8. 64-sample anti-aliasing. The 8 px dilation guards mips, but at the lowest mips neighbouring islands blend.
9. In -3 the cutscene chests use their imported normals, not a weld simulation. Both sets are on the same plastic and floor.

CHOICES YOU DID NOT GIVE ME:
- Filing names: mesh keys are Chest_Vault_*_Body / _Lid / _Lock / _Crest / _Spill_Pane, unique FBX names. A `part` field files them as Body, Lid, Lock, Crest, Spill_Pane, the way 41_file_models already files Chest_Wood_Body as Body.
- Hinge axis: I kept 49's attachment rule (identity in the stored frame). At the half-turn pivot that makes Hinge X the model's -X, world -Z at yaw 270, so +a lifts the front. I proved it on the full chain instead of adding an orientation field.
- Spill_Pane is filed at Transparency 0, 49's default. It is enclosed while the lid is shut, and HubShowpieces writes PaneClosed at bind.
- Panes sit 0.35 under the rim (Mouth stays 0.1 under). My first draft at 0.08 read as a lid made of light; deeper, the glow comes from inside and lights the velvet.
- WellShaft Width0 is 4.37, not 4.4. The architecture's own rule (well side - 0.8) gives 4.37 because T64 inset the lining's x sides by WELD_GAP, so the well is 5.17 x 5.2.
- Spill dimensions read as world x 1.0 (toward the door) by z 2.2 (along the ledge). Only that reading fits the ledges at the given positions.
- Box sizes come out a little under the round figures: oak 5.013 x 3.85 x 3.528 (front at the staple, back at the barrels); gem 5.57 x 5.3 x 3.893 (the skirt sides sit inside by the weld cut; the feet stay inside the skirt to keep the 2.2 Beam clearance). C123's ±0.1 centring holds.
- The hasp is on the Lid and the plate and staple are on the Lock. The hasp's tip ends above the staple, so no lid angle makes them pass through each other.
- The lock gem is a hexagon, as on the Chests icon. The studs are six-sided cuts. The Crest's crown and pavilion are turned half a step from its girdle, which the weld cut needs.
- Paint values: the oak boards are lifted (OAK_LIFT 1.22) so their shaded mean sits near #8A5530; the lacquer is lifted 1.2; the brass faces are toned toward #D9A441 so they read less pale.
- The Vault still scene no longer draws the old chest stand-ins, because they are hidden in play. town-room-2-vault.png would now show the new chests if re-rendered; I did not re-render it.
- 49's body changed now, while the batch-20 rows wait for the WorldAtlas4 id. The changes do nothing to existing rows (a row with no part, box name or light name files exactly as before), and the filter is printed in the run log.

PRINCIPLES CHECK:
- 1 World first: PASS — the chests are world objects that answer the Chests prompt; no panel and no UI were added.
- 2 Show, don't tell: PASS — each tier reads by palette and silhouette (brown wood with brass; purple with gold, magenta and cyan); there are no words in the room.
- 3 Every action answers back: PASS — the knock (15 degrees in 0.12 s, then 6, then settle), a puff and ChestRattle, with the light rising, all keyed in the strip; not yet seen in play.
- 4 One clear goal: PASS — the prompt, the walks and the keeper sightline are unchanged; new solids stand only on the plinth tops.
- 5 The fair is alive: PASS — breath, the shaft, dust, glints and motes, all inside the 250 particle cap (about 162 expected).
- 6 Players' words: PASS — no text in the world; the labels exist only on the review sheets.
- 7 Phone first: RISK — +4,362 triangles, a 1024 sheet (about 5.3 MB), 16 Point emitters within 45 studs and 3 lights. Low-end drops motion, Spill lights and Points. Not measured on a phone (open risk V9).
- 8 Calm, kind and honest: PASS — lids never pass 15 degrees, nothing is shown inside, the gem's violet is its constant tier colour, nothing flashes, and the greeting is policy-gated in code.
- 9 Test hooks never shape the UI: PASS — only contract Names and attachments; no tags, attributes or kept names; C123's anchors and counts match.

HANDOFF:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\batch-20.fbx (build): 15 elements (11 meshes in 4 pieces, plus 4 fx Parts), 3 moments (breath, Near, Answer), 3 open questions.
- What changed in 49 (body), so it can file the contract:
  - A row may carry `part`: the mesh is found by its key, filed under that name, and used for PrimaryPart and the attachment count.
  - kitMeshId also maps keys to part-named children, so a placed copy is never pulled back into the kit.
  - `pivotSelf` sets PivotOffset to identity.
  - A light may carry `name`: Spill, created or found under that name.
  - A box may carry `name`: Collision_Body, destroyed and rebuilt under that name.
  - ATLAS4_ID is added, with an `elseif row.atlas == 4` TextureID branch.
  - The header has two new lines.
- Game Master, after Gate V:
  1. Upload world_atlas_4.png as WorldAtlas4 (sha1 d38c9f3c…, fileSha1 460a6f08…) and fx_vault_shaft.png as VaultShaft. Record both in uploaded-world.json and assets.json. Set UPLOADED_CELLS4 = CELLS4.
  2. Rerun make_world_kit.py with VW_WORLD_NO_RENDER=1, so 49 gains the 4 pieces.
  3. Import 3D batch-20.fbx: Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig.
  4. Run 49, or a checked subset for the 4 pieces.
  5. Verify, for both chests:
     - Body is the PrimaryPart, and PivotTo(CFrame.new()) faces the front to +Z.
     - The Crest's PivotOffset is identity.
     - Each Spill light: Range 8, Brightness 0.1, Shadows false, Enabled false.
     - Collision_Body: CanCollide true, CanQuery false.
     - The attachments listed under PIECES are present.
- world-builder:
  - Place the 8 rows. The 4 rows with kind "fx" are plain Parts described by `part` (size, properties, the Glow, ShaftTop and ShaftBottom, and the WellShaft Beam with Texture = the VaultShaft id). make_town_art.py would treat them as kit keys today, so they need a route.
  - V2.TRIS gains the 11 mesh keys from the manifest. V2.TOWN caps: CrateStage 28,000 triangles and 12 lights.
- Chest_Vault_Wood.Lid <- HubShowpieces (Showpieces.Models.Chest_Vault_Wood) : breath 3 deg / 3.2 s; Near 8 deg; Answer 15 then 6 then base | motion settle-like (NearIn 0.35 s Quad Out), ease-cam-like (NearOut 0.6 s Sine InOut), knock 0.12 / 0.20 / 0.23 s | sound ChestRattle (existing Sfx row) | fx Puff (Mouth, 10), MotesWood (FxMotes_Wood), Glint (FxGlint_1..3)
- Chest_Vault_Gem.Lid and .Crest <- HubShowpieces (Chest_Vault_Gem; PaidRandomAllowed gate) : breath 3.5 deg / 3.8 s, phase 1.3; Near 9 deg; Answer 0.08 s after the oak; the Crest turns 360 deg in 10 s and bobs 0.06 over 2.4 s | motion as above, float for the Crest | sound ChestRattle | fx Puff (Mouth, 12), MotesGem, Glint (FxGlint_1..4)
- Chest_Vault_*.Spill_Pane / Spill <- HubShowpieces : k = angle / 15; pane Transparency 0.75 to 0.1; Spill Brightness 0.1 to 0.9 (oak) / 1.0 (gem) | motion follows the lid | sound none | fx none
- Vault_Well_Light.Glow <- HubLighting (Glow.Lights.Vault_Well_Light, LowEnd false, Wobble false) : on in the hub | motion none | sound none | fx none
- WellShaft <- no runtime owner (Enabled true, static) : the light shaft | motion none | sound none | fx none
- FxAnchor_WellDust <- HubWorldFx Points (WellDust) : dust drifting in the shaft | motion none | sound none | fx WellDust
- FxGlint_PileN / FxGlint_PileS and the spills' FxGlint_1..2 <- HubWorldFx Points (Glint) : glints on the gold and gems | motion none | sound none | fx Glint
- Open questions (Gate V):
  1. Is the glowing pane at Near and Answer too flat or too strong? The fixes are PaneOpen / PaneClosed in Config, or a smaller pane inside the mouth (one constant).
  2. Should the oak be lighter? The spec's #8A5530 is darker than the cutscene and icon wood (see -3).
  3. Beam texture orientation: if Roblox maps x across the beam, transpose the shaft image (one function).

ISSUES:
#1 [MEDIUM]: The Neon pane reads as a flat glowing slab from above at Near and Answer
Location: Chest_Vault_*.Spill_Pane; vault-chests-2-closeup.png; strip rows NEAR and ANSWER
Expected: a seam of warm or violet light.   Actual: through the gap, the whole mouth glows at Transparency 0.31-0.1.
Impact: it can read as "full of light" rather than a seam; a look question.
Fix: Aiden at Gate V; then luau-scripter (PaneOpen / PaneClosed rows) or experience-designer (pane inset, one constant).

#2 [MEDIUM]: make_town_art.py has no route for the fx rows
Location: art/world/vault-placement.json rows Vault_Well_Light, FxAnchor_WellDust, FxGlint_PileN, FxGlint_PileS (kind "fx")
Expected: built as plain Parts from `part`.   Actual: the generator would emit them as kit rows.
Impact: zoneRun would look for WorldKit models that do not exist.
Fix: world-builder — route kind "fx" rows when regenerating 8g (step 4).

#3 [LOW]: The lids read darker than the fronts in the stills
Location: the oak's Lid; vault-chests-2-closeup.png
Expected: warm oak on top.   Actual: a deep brown under the room's light from above (paint plus light, confirmed by the A/B).
Impact: the oak can look heavy next to the gem.
Fix: Game Master — a Studio look after import; experience-designer — OAK_LIFT or the lid's painted light (paint only, no mesh change).

#4 [LOW]: Beam texture orientation is assumed
Location: art/world/fx_vault_shaft.png
Expected: x runs along the beam.   Actual: unproven in Studio.
Impact: if it is reversed, the shaft brightens in its middle instead of fading top to bottom.
Fix: Game Master — look at WellShaft in Studio; experience-designer — transpose in write_vault_shaft.

#5 [LOW]: 49's body changed before its rows exist
Location: world/49_file_worldkit.luau
Expected: no change until WorldAtlas4.   Actual: the filing extensions are in now, with no effect on existing rows (Selene clean).
Impact: none on filing today.
Fix: luau-reviewer — read the body diff listed under HANDOFF.

#6 [LOW]: Not yet seen in Studio
Location: batch-20.fbx
Expected: as in the stills.   Actual: proved by re-import, weld simulation, the chain proof and weld-shaded renders.
Impact: weld tolerance, Neon and lights may differ.
Fix: Game Master — the import, then the Vault look.

WAITING ON AIDEN:
- None new. Gate V (studio_ui, already filed by the architecture) covers the four images, plus open questions 1 and 2 above.

Scratch tools, in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\vault\:
- comp_probe.py, fit_check.py, reimport4.py
- dev.py, dev_fbx.py, ab_lid.py
- before.sha1, final.sha1, det_a.sha1, det_b.sha1
- run1.log … run11.log, 49_preview.luau
- T64's weld_sim.py, reused unchanged
Nothing was committed. Studio, state.json, buglist.md, uploaded-world.json, make_town_art.py and the other placement files were not touched. The untracked tools\world\__pycache__\ was already there before this run.

READY FOR REVIEW
