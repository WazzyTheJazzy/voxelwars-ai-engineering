# HYPE DROP: Meshy Phase 2 report (gear, deck, headphones)

Status: **done 2026-10-22: generated, imported, socketed and verified.** Started 2026-10-22 after Aiden's budget decision
("You have a total limit of 1000. After that we put meshy assets on hold"), read as 1,000 credits in total including the
pilot's 192. Open for Aiden: one more place save (gate #16) and the optional contact-sheet veto (gate #17).

## Spend

| | Credits |
|---|---|
| Concepts: 8 sheets (2-3 items each) + 3 rerolls | 66 (18 of them on rejected concepts) |
| Meshes: 13 textured meshy-t2.5 at 15 + 1 untextured at 5 | 200 |
| **Phase 2 total** | **266** (re-planned budget 350) |
| HYPE DROP total so far | 458 of 1,000; 542 left for Phase 3 (about 165) and Phase 4 picks |

Balance 1,005 before, 739 after (`art/meshy/credits.md` has every call with its task id).

## Assets

| Asset | Tris (cap) | glbcheck | Notes |
|---|---|---|---|
| lightbars.Mount | 1,429 (1,800) | PASS | concept rerolled (lamps hung too low); glbscale 1 x 2.1 x 1.05 |
| haze.HazeUnit | 573 (600) | PASS | |
| confetti.Cannon | 600 (600) | PASS | upright blower, not a barrel; glbscale XZ 1.25 |
| lasers.Body | 1,453 (2,000) | PASS | |
| ledpanels.LedFrame | 762 (800) | PASS | glbscale depth 1.6 |
| mirrorball.Ball | 1,172 (1,200) | PASS | |
| sparks.SparkBase | 353 (400) | PASS | |
| fireworks.Rack | 1,686 (1,800) | PASS | festive party tubes; glbscale depth 1.15 |
| jumbotrons.JumboFrame | 697 (800) | PASS | concept rerolled (came out landscape); glbscale depth 1.55 |
| hologram.Figure | 1,908 (1,950) | PASS | untextured Neon; cap 1,900 -> 1,950 with evidence |
| hologram.Projector | 500 (600) | PASS | |
| deck.DeckBody | 1,371 (1,500) | PASS | concept rerolled (was a flat controller); glbscale 1 x 1.5 x 0.9 |
| deck.Jog | 193 (200) | PASS | |
| accessories.DJHeadphones | 782 (800) | PASS | |

All 14 imported into "music game" through Studio's Import Queue by Claude with computer use (uploaded under Aiden's
account, creator Me); each textured mesh arrived with its Color, Normal, Roughness and Metalness maps. Ids are on the
rows in `art/meshy/meshes.json`.

## What Phase 2 taught (adds to report 07's findings)

19. **Several items per concept sheet works.** 2-3 related items on one 16:9 sheet, then an automatic crop per item
    (split on empty columns), cut concept cost from 6 per item to about 2-3. Long or flat items (light bar, rack) are
    better on their own sheet.
20. **Smart topology makes things thin.** 6 of 14 meshes came out slimmer or shallower than their envelope even
    though the concepts had the right proportions. `shared-assets/meshy/tools/glbscale.py` (new, tested) bakes a per-axis
    scale into the vertices for boxes and round columns: free instead of 15 credits per reroll.
21. **The overshoot can reach +6%.** The untextured hologram figure landed at 1,908 for target 1,805. Use 0.93 x cap
    for untextured meshes, keep 0.95 x cap for textured ones.
22. **Style C means chrome nearly everywhere.** Seven rows gained a 256 px metalness map (64 KB each).
23. **The Import Queue takes several files at once.** Its file dialog accepts a quoted list of names up to about 260
    characters (5 names per batch here); 14 files were queued and imported in one go.
24. **Opening the Studio app from computer use launches a second instance.** Bring the existing window forward with
    `tools/front.ps1` instead.
25. **A Studio MCP capture leaves a file.** `screen_capture` saves its JPG in the session's `tool-results` folder and
    prints the path under the image, so an in-Studio look can go straight onto a board (no PrintWindow needed).
26. **SurfaceGuis do render in an Edit-mode capture.** The PanelGui bars and JumboGui labels on cloned templates showed
    up; world-builder's minimal control board showed nothing, so check Face and Enabled before calling a GUI invisible.
27. **An empty ParticleEmitter texture draws nothing,** and Edit-mode particles only simulate while the emitter is in
    the camera view (hold the camera there before capturing). Confetti uses the built-in `SquareParticle.png`.
28. **EditableMesh ray casts measure an imported mesh exactly.** `AssetService:CreateEditableMeshAsync` on the mesh id
    plus `RaycastLocal` found the real lens windows, screen openings and deck surface (it fails on Roblox-owned meshes).
    Findings 26-28 belong in luau-notes KNOWN GOTCHAS, which is at its 650-line cap; they wait for a compaction pass.

## Socketing (world-builder)

world-builder built the templates from the 14 imports (chunks `world/p2-socket-1..5*.luau`, checks 6a-6c and 7b,
cleanup 8; full report with every measured number in `reports/phase2/world-builder-sockets.md`). Templates only: no
Map, booths or scripts.

| Template | Parts | Sockets (by name) |
|---|---|---|
| `ServerStorage.Templates.Gear.lightbars` | Mount, Bar1..3 (Neon) | Cone1..5, LightCone1..5 beams, CableTop |
| `.haze` | HazeL, HazeR | Nozzle > Fx_Haze, FogHiss, CableTop |
| `.confetti` | CannonL, CannonR | Fx_Confetti, CableTop |
| `.lasers` | Body, Heads (Neon) | Beam1..6, LaserBeam1..6, LaserSpot, CableTop |
| `.ledpanels` | FrameL/R, ScreenL/R | PanelGui (Bar01..12), CableTop |
| `.mirrorball` | Ball, Chain | BallLight, Fx_Sparkle, CableTop |
| `.sparks` | Base1..4 | Fx_Spark, CableTop |
| `.fireworks` | Rack | Fx_Shell x3, CableTop |
| `.jumbotrons` | FrameL/R, ScreenL/R | JumboGui (DisplayName, Combo, Headshot), CableTop |
| `.hologram` | Figure (Neon, untextured), Projector | CableTop |
| `ServerStorage.Templates.Booth.DJDeck` | DeckBody, JogL, JogR | |
| `ReplicatedStorage.Assets.Accessories.DJHeadphones` | Handle (Accessory, Hat) | HatAttachment |

Each gear template has an identical copy in `ReplicatedStorage.Assets.GearPreview`. 27 new gear parts plus the
pilot's 4 speakers make the 31 per booth in C1.

**Game Master verification** (Studio MCP, Edit, read-only):

- Structure: the 11 gear templates (10 new + speakers) equal their GearPreview copies part for part. Every gear and
  deck part is anchored, with collide, query and touch off and no shadow. Every MeshPart has Box fidelity. Every
  emitter, beam and light is off, and every emitter has a texture. No scripts. Pivots sit at the template origin.
  DJDeck: 3 parts, 8 x 4 x 3. DJHeadphones: an Accessory with an unanchored, massless Handle and a HatAttachment.
- Ids: all 14 Phase 2 mesh ids are on the parts above, each with its own 4 maps (the hologram Figure has none), exactly
  as in `art/meshy/meshes.json`. The only other mesh ids are the pilot speakers.
- Loading: typed PreloadAsync on the template MeshParts and on ImageLabels returned Success for 14 of 14 meshes and 52
  of 52 maps. All 66 ids are now in `content/assets.json` verified (82 in total).
- Workspace: only Terrain, Baseplate, SpawnLocation and Camera. The 14 raw imports and the P2_ scenes are gone.
- Look: the templates were cloned onto a stand-in stage at the architecture's booth anchors (AnchorRoot table, cx 0),
  captured from the booth CameraPoint and close up, then removed (`art/meshy/concepts/studio-p2-booth.jpg`,
  `studio-p2-front.jpg`, `studio-p2-rig.jpg`; Edit mode, daylight, effects off). Everything sits where the
  architecture puts it, and the screen GUIs render.

**Issues** (none blocks Phase 3; the architect's are one pass over C1/C4 and the UI brief):

| # | Sev | What | Owner |
|---|---|---|---|
| 1 | MEDIUM | LED and jumbotron screen openings are 3.40 x 6.44 and 3.40 x 5.84, not 4 x 8 and 4 x 7 (canvases 340 x 644, 338 x 578) | architect (C1, UI brief), ui-designer |
| 2 | MEDIUM | Headphones need a per-axis scale (2.1, 1.15, 1.15) to reach the ears; the cup ring texture stretches 1.8x | architect: accept, or a wider reroll (about 21 credits) |
| 3 | LOW | Screen GUIs are placeholders (seen rendering in the look; world-builder had rated it MEDIUM before anyone saw them) | ui-designer |
| 4 | LOW | Haze nozzles are on the mesh's ends: unit turned -90 deg, 1.39 x 1.54 x 2.0 instead of 2.5 x 2 x 2 | architect (C1) |
| 5 | LOW | Lightbar lens windows are 1.3 x 0.3 at x -4.95/0/+4.95; the 4-stud Neon Bars cover them | architect: keep, or shrink the Bars |
| 6 | LOW | Deck top surface is y 3.65 (knobs reach 4.0); jogs at x +-2.28, y 3.75, not x +-2.5 | architect (C4) |
| 7 | LOW | Fireworks rack has 6 tubes and 3 Fx_Shell; from the booth camera only its soft front panel shows (the tubes are on top) | architect: accept |
| 8 | LOW | An empty particle texture is invisible; confetti now uses SquareParticle.png | done (world-builder) |
| 9 | LOW | Every textured mesh came with a MetalnessMap (B3 wants metal only on lightbars, lasers, mirrorball, deck, jogs); deck and fireworks fronts are soft | architect: clear the unused maps or keep |
| 10 | LOW | Sparks Base1/Base4 overlap the speaker stacks by 0.16 stud | architect: nudge Anchor_sparks +0.2 z, or accept |
| 11 | info | Pivots, socket names and emitter base rates for the scripter | luau-scripter (StageFx, StageService) |
| 12 | LOW | From the booth camera the mirror ball hangs right under the laser box (4 studs behind it) and reads as part of it | architect: accept, or lower Anchor_mirrorball |

**Decided 2026-10-22 by revision 3.1** (`reports/09-roblox-architect-rev3.1-fit.md`; the Game Master's 108 as-built
checks in Studio pass). The game camera is Fov 45, not the captures' 70. At 45 the jumbotron screens sat under the phone
HUD's top row and the fireworks rack sat above the frame, so both are now flown lower in front of the backdrop
(Anchor_jumbotrons (cx, 12, -38.2), Anchor_fireworks (cx, 15.5, -38.2)). Accepted as built: 2 (headphones, no reroll,
no tint), 4, 5, 6 (DeckLights to y 7.4), 7, 9 (metalness everywhere, no emissive). 1 and 3: the screen GUIs are rebuilt
to the FD4 brief at PixelsPerStud 100. 10: Anchor_speakers to z -21.25. 12: the mirror ball drops to y 25 on a 9.5-stud
chain. Template follow-ups: F1 (world-builder, the chain) and F2 (ui-designer, the screen GUIs); F3-F11 land with Phase 0.

**F1 and F2 done and verified 2026-10-22** (`reports/phase2/world-builder-f1-mirrorball-chain.md`,
`experience-designer-build-screens.md` and its handoff). F2 went to the experience-designer's build mode, because the
ui-designer's rules limit it to restyling StarterGui. The engine caps TextSize at 100, so `Combo` is TextSize 100 with a
UIScale of 1.5 (same box as FD4; the architect folds it into FD4). The Game Master's checks: walkthrough step 8 in both
copies, FD4 on all 8 GUIs (0 fails), template = preview over 175 descendants, no scripts. First look at the screens and at
the revision 3.1 booth from the game camera (Fov 45): `art/meshy/concepts/studio-p31-screens.jpg` and `studio-p31-booth.jpg`.

Rollback: destroy the ten new `Templates.Gear` and `GearPreview` entries (keep speakers), `Templates.Booth` and
`Assets.Accessories`. To rebuild, re-import the 14 GLBs from `art/meshy/glb` into Workspace and run chunks 1-5.
Lighting was not touched.
