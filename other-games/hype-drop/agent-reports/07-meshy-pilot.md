# HYPE DROP: Meshy pilot report (reports/06 section H)

Status: **pilot closed 2026-10-22: P1-P9 done; 7 of 9 acceptance checks pass, check 5 recorded as "no bloom" (Neon fallback), check 8 partial (venues and booth deck not built).** Next: Aiden's Phase 2-5 spending decision (gate #7) and a place save. Updated 2026-10-22 21:20Z.

## Spend

**192 of 200 credits** (balance 1,197 before, 1,005 after; every call is a row in `art/meshy/credits.md`).

| Step | Planned | Spent | Notes |
|---|---|---|---|
| P1 style sheets | 18 | 18 | Aiden picked C "crisp chrome" |
| P2 speakers concept | 12 | 12 | concept 1 used |
| P3 Stack + Cone | 30 (+10) | 70 | 30 planned + 10 on two rejected remeshes + 30 on a second smart-topology pass |
| P5 fan | 64 | 74 | 30 lost on a 4-armed multi-image mesh; t2.5 route used instead (no remesh step) |
| P6 VOLT faces | 18 | 18 | 3 candidates for Aiden |
| **Total** | **142 (+10)** | **192** | 40 credits went to rejected outputs; 8 left in the pilot cap |

## Assets

| Asset | File | Tris | Size | glbcheck |
|---|---|---|---|---|
| speakers.Stack | `art/meshy/glb/speakers.Stack.glb` | 1,190 / 1,200 | 0.17 MB | PASS (luma 0.223, envelope 86%) |
| speakers.Cone | `art/meshy/glb/speakers.Cone.glb` | 310 / 320 | 0.07 MB | PASS (cap raised 300 -> 320, see finding 1) |
| crowd.FanRig_A | `art/meshy/glb/crowd.FanRig_A.glb` | 2,020 / 2,050 | 0.34 MB | PASS (24 bones, 4 influences; cap raised 2,000 -> 2,050) |
| Crowd_Groove (Meshy 65) | `art/meshy/clips/Crowd_Groove.fbx` (+ `.glb`) | | 6.2 s | PASS |
| Crowd_Cheer (Meshy 298) | `art/meshy/clips/Crowd_Cheer.fbx` (+ `.glb`) | | 1.9 s | PASS |
| Style reference | `art/meshy/style/style-ref.jpg` (sheet C) | | | |
| VOLT faces 1-3 | `art/meshy/concepts/volt-{1,2,3}.jpg` | | | Aiden picks 1 |

Reports: `art/meshy/reports/<id>.json`. Raw 2K downloads stay in the git-ignored `art/meshy/raw/` (Meshy files
expire 2026-10-25).

## Findings (they change how Phase 2 is run)

1. **Smart topology overshoots its target.** meshy-t2.5 gave 1,208 for 1,200; 310 for 300; 1,190 for 1,160;
   302 for 290; 2,020 for 1,940 (between -2% and +4%). C0 R1 set target = cap, which fails glbcheck by a few
   triangles. **Rule for Phase 2: `target_polycount` = 0.95 x cap.** The two caps moved here (Cone 320,
   FanRig_A 2,050) are recorded in their `meshes.json` rows with the budget effect (booth gear 19,720 of 20,000;
   booth view 243,880 of 250,000).
2. **Never remesh a smart-topology model.** `meshy_remesh` to 1,150 and 285 collapsed the Stack's front panel
   into shards and faceted the Cone. glbcheck passed both, because it checks numbers, not shape.
3. **glbcheck cannot see a broken mesh.** Every Meshy result now gets a look at Meshy's preview render
   (`thumbnail_url`, free) before it is accepted. Add this to G5 as step 0.
4. **Do not set `pose_mode` on an input that is already in an A-pose.** multi-image meshy-7.1 with
   `pose_mode: a-pose` produced a fan with 4 arms (both the input pose and a T-pose). R2 for the crowd becomes:
   front + back concepts, then image_to_3d meshy-t2.5 smart topology at 0.95 x cap from the front concept, then
   rig. No remesh, half the price (15 instead of 35), and Meshy's rig accepted it (24 bones).
5. **The P0 tools work on real Meshy files.** glbshrink took 4.8-5.6 MB GLBs down to 0.07-0.46 MB (2K -> 512/256,
   bufferViews kept, rig and animation intact); glbcheck read real skins and animations. Meshy's rig has no node
   named "root", so the rename never fired.
6. **Rerolls cost real money.** 40 of 192 credits (21%) went to rejected outputs. Phase 2-5 estimates should
   carry a 20% reroll reserve rather than the 100-credit Phase 5 reserve alone.
7. **Clip lengths for AnimSync.** Crowd_Groove is 6.2 s and Crowd_Cheer 1.9 s at 30 fps. At 120 BPM, Groove with
   b = 4 needs speed 3.1, so AnimSync doubles b to 16 (speed 0.78); AnimProbe measures b after import.

## Acceptance checks (section H)

| # | Check | Status |
|---|---|---|
| 1 | glbcheck PASS for Stack, Cone and Fan | **PASS** (after the cap revisions in finding 1) |
| 2 | SurfaceAppearance survives the import; maps settable from `execute_luau` | **PASS**: Stack, Cone and FanRig_A each import as a MeshPart with one SurfaceAppearance carrying Color, Normal, Roughness and Metalness map ids; writing ColorMap and ColorMapContent from `execute_luau` (Edit) works. Open Cloud path not tried |
| 3 | AssetAudit speakers; cone pulse; Fx_Ripple; SpeakerHum | **PASS with one fix.** Manual audit against C1 (the AssetAudit script is Phase 0 and not built yet): StackL/R, ConeL/R, CableTop x2, Fx_Ripple x2, SpeakerHum, A2 properties all present. The cone Size pulse (x1.08) scales the separate ConeL/R MeshParts with no seams. Fx_Ripple rendered nothing at first (Speed 0 + VelocityPerpendicular); `Orientation = FacingCamera` fixed it in the template, the GearPreview copy and `world/p8-socket-1-speakers.luau`. SpeakerHum has no audio id yet (pending slot), so it was not played |
| 4 | Hologram reads; panel icon shows the textured mesh | **PASS.** The ForceField clone of the stack reads as a cyan wire hologram: keep `Fx.HologramMaterial = "ForceField"`. A ViewportFrame icon shows the textured stack (violet panels, chrome cage). Both were harness stand-ins; the real HoloShop and gear panel arrive with Phase 0 |
| 5 | EmissiveStrength bloom at Threshold 1.6 | **Recorded: no bloom.** EmissiveStrength 1.5 (`Fx.EmissivePulseMax`, magenta tint, mask = color map) lights the stack's bright texels but makes no halo at Bloom Threshold 1.6 under the place's current daytime lighting. Fallback, as planned: the Neon contract (anything that must bloom is a Neon Part); emissive stays a subtle tint. Re-check under the Afterglow night lighting in Phase 0 |
| 6 | Beat-lock median phase error <= 0.05 beat at 100/120/150 BPM | **PASS.** Crowd_Groove on 24 rigs, 32 beats each: median 0.0005 beat at 100 BPM (speed 0.856, b 12), 0.0029 at 120 (1.028, b 12), 0.0015 at 150 (half-time: 0.642, b 24); p95 <= 0.005; zero resyncs needed. Synthetic beat clock (no track audio yet), Studio desktop |
| 7 | Low booth view with 24 near rigs: memory, triangles, draw calls, frame time | **PASS (measured).** High, 24 rigs: 69,591 tris, 28 draw calls (16 opaque). Low, 6 rigs: 33,231 tris, 22 draw calls (10 opaque). GraphicsTexture 50.7 MB, GraphicsMeshParts 4.3 MB, Animation 37 MB in both. Studio frame 16.7 ms (vsync-capped, so it cannot separate the tiers). Phone FPS is P10 / gate #13 |
| 8 | 844x390 capture: speakers and fan meet G5 | **PARTIAL.** At 844x390 the booth-4 stack is about 37 x 57 px, fans 25-32 px tall, the cone on its own about 19 px; textures and silhouettes read. Not run: the DJ torso box, the Garage and Space venues and the Afterglow backdrop (none built yet). Fallback: re-capture G5 at the Phase 0 review |
| 9 | Time log | Claude: P1 10 min, P2-P6 20 min, P7 16 min (computer use: imports 3 min, clips 13 min incl. the failed editor imports), P8 28 min (world-builder), P9 about 25 min. Aiden: 2 picks and 0 min of Studio work. Decision: path (b) works with Claude doing the Studio steps through computer use; no Open Cloud key or Foreman change needed |


## P7 result (Claude via computer use, 2026-10-22)

| Asset | Studio instance | Mesh id | Color / Normal / Roughness / Metalness ids |
|---|---|---|---|
| speakers.Stack | `Workspace.speakers.Stack` | 82300790633887 | 86642445360087 / 140298210760558 / 124351458303900 / 138824025813286 |
| speakers.Cone | `Workspace.speakers.Cone` | 113521772249008 | 116045682955089 / 104745337748214 / 131123595529898 / 81691167860238 |
| crowd.FanRig_A | `Workspace.FanRig_A` (23 Bones, AnimationController + Animator) | 94594142088397 | 107781730939347 / 119473662129231 / 127789520676457 / 76019283064109 |

| Clip | Animation id | Length | Proof |
|---|---|---|---|
| Crowd_Groove (Meshy 65 Bass Beats) | **118495303063109** | 6.17 s | KeyframeSequenceProvider fetch (149 keyframes), Animator:LoadAnimation in Edit and Client, plays |
| Crowd_Cheer (Meshy 298) | **139693873646257** | 1.87 s | fetch (46 keyframes), loads and plays in Edit and Client |

Findings:

8. **The Animation Editor's Import > From File breaks Meshy clips.** On the imported FanRig_A, the FBX clip had its hip
   translation with Y and Z swapped (the fan floats), and the GLB clip had the legs flipped (feet above the head).
   The 3D importer converts the same GLB correctly: import the clip GLB with Import 3D (Upload off), and the
   KeyframeSequence it saves plays upright and grounded on FanRig_A (feet within 4 studs of rest, hips bounce 75 -> 60,
   loop seamless). Then Load it in the Animation Editor and Publish. Phase 3 clips use this route.
9. **PreloadAsync needs typed instances (corrected in P8).** P7 probed bare id strings, which ContentProvider fetches as
   images, so meshes and animations reported Failure ("Asset type does not match requested type"). Probed as a
   MeshPart, an ImageLabel or an Animation, all 16 ids in use return Success: they are in `content/assets.json`
   `verified` with their kind and proof. Moderation was never the problem.
10. Imported sizes are in Meshy units (Stack 0.95 studs tall, fan 130 studs tall); socketing scales them. The fan
    import also produced a MetalnessMap the crowdNear class does not use; drop it at socketing.
11. **The place is not saved.** The imports exist in the open "music game" session; every id is recorded in
    `meshes.json`, so they can be rebuilt if the session closes. Save after P8 is reviewed.

## P7 steps as planned (for reference; Claude ran them on 2026-10-22) (about 30 minutes, in the "music game" Studio window)

Files are in `C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\meshy\` on this PC.

1. **Import the 3 meshes** (Home tab > Import 3D, or Ctrl+M; one file at a time; keep the uploaded-asset option
   on so the meshes and textures upload under your account):
   - `glb\speakers.Stack.glb`, default settings.
   - `glb\speakers.Cone.glb`, default settings.
   - `glb\crowd.FanRig_A.glb`: under Rig General set **Rig Type: Custom** (it is a Meshy skeleton, not R15).
   Leave all three in Workspace where they land. Claude moves, renames and sockets them in P8.
2. **Make the 2 clips** (Avatar tab > Animation Editor):
   - Select the imported fan model in Workspace, open the Animation Editor, and create a new animation named
     `Crowd_Groove`.
   - In the editor's menu (the three dots) choose Import > From FBX Animation, and pick `clips\Crowd_Groove.fbx`.
   - Publish it with Publish to Roblox, as yourself (your account owns the experience), and copy the animation id.
   - Repeat with `Crowd_Cheer` and `clips\Crowd_Cheer.fbx`.
3. **Send Claude the 2 animation ids** (Crowd_Groove and Crowd_Cheer), in chat or on HQ.

If the FBX import refuses a file, try the `.glb` of the same name in `clips\`, and tell Claude which one worked.

## P8 result (world-builder, Game Master verified, 2026-10-22)

| Template | Path | Facts |
|---|---|---|
| speakers | `ServerStorage.Templates.Gear.speakers` (+ identical `ReplicatedStorage.Assets.GearPreview.speakers`) | StackL/R 4.50 x 7.84 x 3.88 at x -9/+9 (scale 8.22, rotated 180 deg: the imports face -Z); ConeL/R 2.30 x 2.29 x 1.07 seated at (stackX - 0.05, 5.5, 1.27), `BaseSize` attribute; Fx_Ripple + Ripple emitter per cone; CableTop per stack; SpeakerHum in StackL; A2 properties; pivot at the floor anchor via PrimaryPart StackL |
| FanRig_A | `ReplicatedStorage.Assets.Crowd.FanRig_A` | Root (1 x 1 x 1, invisible, anchored, PrimaryPart) at the feet + Body (skinned, 23 bones) + AnimationController > Animator; `ScaleTo` 0.0346 -> 4.5 studs; faces -Z; MetalnessMap cleared |

Rebuild chunks: `world/p8-socket-1-speakers.luau`, `p8-socket-2-fanrig.luau`, `p8-socket-3-cleanup-verify.luau`;
world-builder's report: `reports/pilot/world-builder-p8.md`.

## P9 result (measured play session, 2026-10-22)

Harness: `tools/pilot-p9-harness.luau` (client-only test chunks, nothing saved into the place). Studio Device Simulator
at a custom 844 x 390 device with actual-resolution scaling. Scene: 8 speaker sets (GearPreview clones) on the 8 booth
anchors (x -84..84, z -21), 24 FanRig_A clones in booth 4's pit, a ForceField hologram probe, an emissive probe and a
ViewportFrame icon probe; camera at (-12, 9, 18) looking at booth 4. Results are in the acceptance table above.

More findings:

12. **`Model:ScaleTo` scales the clips too.** FanRig_A at scale 0.0346 dances grounded and at the right size with the
    unscaled published clips. No per-scale clip copies are needed.
13. **Clip beats (AnimProbe).** Crowd_Groove dips its hips every ~0.51 s, so b = 12 (the plan guessed 4); Crowd_Cheer
    pumps twice in 1.87 s, so b = 2. With `Anim.MinSpeed/MaxSpeed` 0.6/1.6 every speed lands in range at 100, 120 and
    150 BPM (Cheer goes to b 4 at 120). Update `Content.Anims` b to 12 and 2.
14. **A particle with Speed 0 and `VelocityPerpendicular` orientation is invisible.** Use `FacingCamera` (or give it
    speed). The sparkle texture reads as a burst, not a ring: a ring texture is a Phase 2 VFX item.
15. **CollisionFidelity silently stays Default outside Workspace.** world-builder sets it while the template is parented
    to Workspace, then moves it back (scripted in `p8-socket-1`).
16. **The cone seat differs from C1.** Measured: (stackX - 0.05, y 5.5, z 1.27), not (z 2.05, y 5). The architect
    updates C1; code places cones from the template, never from the C1 numbers.
17. **Skinned clones batch.** Each near rig costs exactly its 2,020 mesh triangles, and 18 extra rigs added 6 opaque
    draw calls. The B2 booth-view budget (250k triangles, 450 draw calls) has wide headroom at the pilot's scope.
18. **Close the Animation Editor before saving the place.** Its bone helpers (`Workspace.RBX_MICROBONE_NODES`,
    unanchored parts) only disappear when the editor closes. `ServerStorage.RBX_ANIMSAVES` is the editor's own clip
    store and can stay.

## Phase 2-5: the spending ask (gate #7)

The pilot proved the pipeline end to end: Meshy -> glbshrink/glbcheck -> Studio import -> socketed templates ->
beat-locked crowd. What it changes in the plan:

- Smart topology at 0.95 x cap, no remesh, and a preview look before accepting (findings 1-3): fewer rerolls.
- Crowd and VOLT via t2.5 + rig instead of multi-image + remesh: about 20 credits cheaper per rig (finding 4).
- A 20% reroll reserve: 40 of 192 pilot credits (21%) went to rejected outputs (finding 6).

| Phase | Plan | With the pilot's lessons | What it makes |
|---|---|---|---|
| 2 Gear, deck, headphones | 515 | about 560 | 10 more gear templates, DeckBody, JogL/R, DJHeadphones |
| 3 Characters | 220 | about 190 | FanRig B-D outfits, FanPose A-D, DJ VOLT (screen face) rig and clips, 6 more library clips |
| 4 Venues and arena | 549 | about 600 | 5 venues, barricade, sky heads, wing towers, lattice, crowd strips |
| 5 Reserve | 100 | 100 | rerolls and readability fixes |
| **Total** | **1,384** | **about 1,450** | cap asked: 1,500 credits |

Balance today: 1,005 credits (the account shows no monthly credits; reset date 2026-11-15). That covers Phase 2 and most
of Phase 3. Phases 4-5 need about 450-500 more credits: one more Meshy Pro month ($20, 1,000 credits) or a top-up.
Every Studio step (imports, clip publishing) can run through computer use, so Aiden's time stays at picks and vetoes.

Checks that did not fully pass, and their fallbacks:

- Check 5 (no bloom at Threshold 1.6): Neon parts carry every glow; re-test emissive under the night lighting.
- Check 8 (partial): re-capture G5 once the booth deck, arena and venues exist (Phase 0 and 4).

**Decision (Aiden, 2026-10-22):** "You have a total limit of 1000. After that we put meshy assets on hold". Read as 1,000 credits in total including the pilot, so 808 remain: Phase 2 about 350, Phase 3 about 165, then about 290 for Phase 4 picks (arena props first, then the first venues players reach). Everything past the cap stays on the voxel and Part stand-ins the plan already has (section I).
