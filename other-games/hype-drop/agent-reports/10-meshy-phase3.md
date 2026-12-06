# HYPE DROP: Meshy Phase 3 report (characters and crowd)

Status: **done: built, published and verified.** Started 2026-10-22 on Aiden's "Start Phase 3 character production
here, inside the 542 credits left". Every asset below is in the "music game" place and loads. The Meshy clips mirrored
the legs and shoulders as imported (finding 31). After Aiden's save (gate #19) and a Studio restart, the fixed versions
were published under the same ids on 2026-10-23, and Rival_Groove and the four DJ clips went up as new animations. Each
id was fetched back and compared with its local clip, and a play session showed the limbs staying on their own sides
(see "Publishing").

## Spend

| | Credits |
|---|---|
| Concepts: VOLT full body, FanPose back view | 12 |
| Meshes: VOLT (t2.5, 5,700 target), FanPose (t2.5, 950 target) | 30 |
| VOLT rig | 5 |
| Outfit retextures: FanRig B-D, FanPose B-D, plus FanPose_C and FanRig_D redone | 80 |
| Clips: Crowd_Dance, Crowd_FistPump, Crowd_Jump, Rival_Wave, Rival_Bow, Rival_Groove | 18 |
| **Phase 3 total** | **145** (re-planned 165) |
| HYPE DROP total so far | 603 of 1,000; **397 left** for Phase 4 picks |

Balance 739 before, 594 after. `art/meshy/credits.md` lists every call with its task id.

## What exists now

| Asset | Template (all A2: anchored, no collide, query or touch) | Roblox ids |
|---|---|---|
| Rigged fans, outfits B-D | `ReplicatedStorage.Assets.Crowd.FanRig_B/_C/_D`: clones of FanRig_A, only the ColorMap differs | colour B 90599218149007, C 134472295005247, D 102867358556096; mesh and the other maps shared with FanRig_A |
| Fist-pump fans A-D (mid tier) | `Assets.Crowd.FanPose_A.._D`: one rigid MeshPart `Body`, 4.5 studs, faces -Z (its back faces the booth camera) | mesh 95942633975957 (one MeshId for all four); normal 120396402849870; colour A 94184960391817, B 102781837473948, C 112622644834321, D 102135937015325 |
| DJ VOLT | `Assets.Rigs.Volt`: Root + Body (23 Bones) + AnimationController > Animator, 6 studs, faces +Z | mesh 123027489397709; C 75447916645077, N 115071912650909, R 102104904421001, M 105752555096811 |
| Crowd cards (impostor tier) | `art/meshy/images/crowd.Impostor<X>_<Sway or Up>.png`, 256 x 512 RGBA, one shared scale and feet line | A_Sway 78689112652971, A_Up 123308918488630, B_Sway 92155984319482, B_Up 70584767813084, C_Sway 98616445444543, C_Up 136454173021619, D_Sway 135679424270108, D_Up 107481772166763 |
| Meshy clips, fixed content (published 2026-10-23) | `<Name>_Fixed` KeyframeSequences in `ServerStorage.RBX_ANIMSAVES` (the FanRig_A entry and the `Volt` entry), next to the mirrored originals | Crowd_Groove 118495303063109, Crowd_Cheer 139693873646257 (pilot ids), Crowd_Dance 113694513312937, Crowd_FistPump 117994724084245, Crowd_Jump 78709597426690, Rival_Wave 74923014671643, Rival_Bow 95379079645577 (all overwritten in place); Rival_Groove 128169389493795 (new) |
| DJ clips (code-authored R15) | `RBX_ANIMSAVES.DJ_R15Rig`: DJ_Groove, DJ_ArmsUp, DJ_Point, DJ_Hush, 1.0 s each, on `Workspace.DJ_R15Rig` | DJ_Groove 70952347430168, DJ_ArmsUp 71846183578902, DJ_Point 140708412138666, DJ_Hush 122484338904505 |

Every image, mesh and published clip id above returned Success from a typed ContentProvider:PreloadAsync in Studio on
2026-10-23. All 32 new ids (27 at the build, 5 at publishing) are in `content/assets.json` verified (114 in total). The
meshes.json rows hold the Meshy task ids, sha256 and glbcheck results.

Studio work, by whom:
- **Game Master**, through computer use: VOLT and FanPose imported through the Import Queue; the clips imported
  without upload; every clip published in the Clip Editor (five before the fix was found, then seven overwrites and
  five new clips after the restart).
- **Game Master**, through the Studio MCP: the colour maps uploaded with `upload_image` from a localhost server.
- **world-builder**: sockets, the card bake, the clip fix, the colour swaps (`reports/phase3/world-builder-characters.md`,
  `world-builder-clip-fix.md`, `world/p3-socket-*.luau`).
- **luau-scripter**: the DJ clips (`reports/phase3/luau-scripter-dj-clips.md`, `world/p3-dj-clips-*.luau`).

## The clip mirroring and its fix

A play session showed the problem: each clip played on a clone of the template, measuring each limb's side along the
figure's own right vector.
- Every Meshy clip swaps the legs, shoulders and hands while it plays (legs -0.43 at rest, +0.43 playing).
- At the cheer peak the toes point backward while the head still faces forward.
- It holds for the pilot's Crowd_Groove and Crowd_Cheer too.

The cause (world-builder, checked against the source GLBs):
- The source skeleton faces +Z with an identity Hips rest. The Roblox rig's Hips rest frame carries a 180 degree yaw.
- The imported non-root poses arrive conjugated by that yaw. The leftover Hips pose holds the yaw, and the Animator
  never applies a Hips pose.

The fix and its checks:
- `world/p3-socket-12-fix-clip.luau` writes `<Name>_Fixed`, conjugating every non-root pose by the yaw back to the
  source's own local rotations.
- Checked with the real Animator on all 804 keyframes: 0 limb flips.
- Checked against the glb: the rotations match the source to 0.04 degrees.
- The control: the originals flip on every keyframe.
- Rival_Groove (VOLT's own clip) was fixed with the same chunk (`world/p3-socket-24`).
- Published 2026-10-23: the seven ids now serve the fixed clips, checked pose by pose and in a play session
  (see "Publishing").

## What Phase 3 taught (adds to reports 07 and 08)

29. **Outfits are colour swaps.** A `meshy_retexture` with `enable_original_uv` on the base mesh task keeps the UV layout
    exactly (2,134 of 2,134 UV points). Only the colour map changes. `tools/swapcolor.py` builds the outfit GLB from the
    base GLB, and the outfit keeps the mesh, skin and instancing: 10 credits per outfit instead of a new mesh.
30. **Meshy rigs share bone names, not proportions.** VOLT's 24 joints match the fan's by name and order, but the fan's
    groove leaves his legs crossed halfway (+0.18 against 0.70). Animate each rig's own clips (3 credits each).
31. **Meshy clips through the 3D importer mirror the limbs on their own rig.** Fix them with chunk 12 before publishing;
    check each one in a play session by limb side, not by eye from behind. The pilot's beat-lock test measured timing
    only, so it could not see this.
32. **The Animator never applies the root bone's pose on these skinned rigs**, even with Weight 1 (Game Master test: a
    forced +0.35 stud offset left Hips.Transform at identity). So pelvis motion is lost: jump height, the dance spin, hip
    bob. Crowd_Jump reads as legs tucked at standing height until Phase 0 adds the hop.
33. **`upload_image` takes http URLs.** Serve local files from a localhost http server. Identical content returns the
    same id. Two of nine uploads never loaded; re-encoding gave new ids that do.
34. **Edit-mode `Animator:StepAnimations` poses nothing until the track has loaded** (Length > 0).
35. **R15 rigs from `CreateHumanoidModelFromDescription` here use AnimationConstraints, not Motor6D**, and carry an
    Animate LocalScript (removed). Revision 2's Neck-C0 nod fallback cannot work on such a rig.
36. **The Clip Editor can get stuck closed.** After its panel was closed with its own X, the editor would not open again
    in that session: it stays checked in Window > Avatar but is never drawn. Window > Reset Layout needs a Studio
    restart. Save first, then restart.
37. **A play-session `screen_capture` shows the player's camera**, not a scripted one: the default camera scripts take it
    back.
38. **The Clip Editor lists only clips in an `RBX_ANIMSAVES` entry it made itself.** For DJ_R15Rig, whose entry
    luau-scripter made in code, the editor added a second, empty entry and Load stayed greyed out. Moving the four
    KeyframeSequences into the editor's entry fixed it. Entries the editor made earlier (FanRig_A's "Scene", "Volt")
    were still found after the restart. Code that writes clips should put them in the editor's entry, or move them
    there before publishing.
39. **Overwriting a published animation keeps its id.** In Publish to Roblox, choose "Overwrite an existing asset...",
    then type the exact id into "Filter ID" so only that asset is left to pick. The field takes key presses; the
    computer-use `type` action does not reach it. `KeyframeSequenceProvider:GetKeyframeSequenceAsync` returns the new
    version at once, so the result can be compared with the local clip pose by pose. The Load menu moves the last-loaded
    clip to the end of its list, so read the list before each click.

## Issues for later (none blocks Phase 4)

| Sev | Issue | Owner |
|---|---|---|
| MEDIUM | Pelvis motion is lost (finding 32): add the Crowd_Jump hop and the hip bob in CrowdFx from the source Hips curves (world-builder has them per clip), or a rig with an extra root bone | architect, luau-scripter (Phase 0) |
| MEDIUM | DJ_Groove under Reduced Motion at weight 0.5 lifts the hands off the decks; use a separate DJ_GrooveRm clip at weight 1 | architect |
| LOW | Crowd_FistPump bows the head 88 degrees for about 0.17 s per loop (the source motion) | accept, or a damped variant |
| LOW | The crowd card Part (2 x 4.5, report 06 C4) is smaller than the baked scale (2.6 x 5.2 studs) | architect |
| LOW | Pivots differ by tier: FanRig and Volt at the feet, FanPose at the Body centre (2.25 up) | luau-scripter (CrowdFx) |
| LOW | DJ clips: centre the aura and ring on UpperTorso; stop DJ_Hush on the downbeat; keep RootHeightOffset 3; the arms dip slightly into the deck top | luau-scripter, architect |
| LOW | luau-notes gotchas (34, 35, 38, 39, a feet offset after GetBoundingBox before parenting, CollisionFidelity read-back): the file is at its line cap | Game Master (compaction pass) |
| LOW | The Crowd_Groove asset's own Priority is Action (the fixed clip kept the pilot clip's settings), where E3 says Movement: set each track's Priority from its Content.Anims row when it plays | luau-scripter (Phase 0 AnimSync) |
| LOW | `RBX_ANIMSAVES` still holds the mirrored originals beside each `_Fixed` clip (kept for comparison). Publish only `_Fixed` clips, or delete the originals once nobody needs them | Game Master |

## Publishing (done 2026-10-23)

Aiden saved the place (gate #19, which covered #18). Claude restarted Studio (Window > Reset Layout). The place
reopened with every Phase 3 template and clip in it (checked through the MCP), and the Clip Editor opened again.

Published in the Clip Editor by Claude through computer use, on Aiden's account (Creator Me):

| Clip | How | Id |
|---|---|---|
| Crowd_Groove, Crowd_Cheer, Crowd_Dance, Crowd_FistPump, Crowd_Jump | `<Name>_Fixed` overwrote the published asset | unchanged: 118495303063109, 139693873646257, 113694513312937, 117994724084245, 78709597426690 |
| Rival_Wave, Rival_Bow | `<Name>_Fixed` overwrote the published asset | unchanged: 74923014671643, 95379079645577 |
| Rival_Groove | `Rival_Groove_Fixed`, new asset (title Rival_Groove_Fixed) | 128169389493795 |
| DJ_Groove, DJ_ArmsUp, DJ_Point, DJ_Hush | new assets | 70952347430168, 71846183578902, 140708412138666, 122484338904505 |

Verification:
- **Loads:** every id returned Success from a typed PreloadAsync on an Animation.
- **Content:** each id was fetched back with KeyframeSequenceProvider.
  - The eight Meshy ids equal their `_Fixed` clips on every pose (Crowd_Groove 3,427 of 3,427, Crowd_Cheer 1,058,
    Crowd_Dance 3,887, Crowd_FistPump 851, Crowd_Jump 2,047, Rival_Wave 2,967, Rival_Bow 4,255, Rival_Groove 3,427).
    Against the mirrored originals they share at most the unchanged clip-root pose (one per keyframe in VOLT's
    clips, 0 or 1 pose in the fans' clips).
  - The DJ ids equal their local clips (keyframe times, pose counts, Loop, Priority).
- **Play session** (Client, `world/p3-play-check-published.luau`): the eight Meshy ids played on local clones of
  FanRig_A and VOLT, one full pass each.
  - No leg, shoulder or hand swaps. The legs stay at -0.43 on the fans and -0.70 on VOLT; the same ids showed +0.43
    before the fix.
  - The head never turns away (smallest cosine 0.03, Crowd_FistPump's known head bow), and the toes never point backward.
  - Crowd_Dance crosses the feet for 0.18 s at t 5.0 s. That is the dance step chunk 13 found in 4 of its keyframes.
- **Templates:** afterwards FanRig_A-D and Volt are unchanged and back in their folders (111 descendants each, no
  posed bones). The empty code-made DJ entry is removed. The Clip Editor was closed from the ribbon, so its bone
  helpers left Workspace.

The publishing session changed only `RBX_ANIMSAVES` in the place (the DJ clips moved into the editor's entry, finding 38).
Nothing depends on saving that; the next save keeps it. To undo a fix, republish the mirrored original over its id: the
originals are still in `RBX_ANIMSAVES`.

Rollback: destroy the Phase 3 templates (`Assets.Crowd.FanRig_B-D`, `FanPose_A-D`, `Assets.Rigs`) and the
`RBX_ANIMSAVES` entries `Volt` and `DJ_R15Rig`, plus `Workspace.DJ_R15Rig`. Published assets stay on Aiden's account.
