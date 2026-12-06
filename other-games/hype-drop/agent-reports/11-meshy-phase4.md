# HYPE DROP: Meshy Phase 4 report (venues and arena)

Status: **done: made, imported, socketed and verified in Studio; the place needs a save** (gate #20). Started 2026-10-23 on
Aiden's "Start Phase 4 here: arena props first, then the first venues, inside the 397 credits left". The plan budgeted
about 290 credits for "arena props, then the first venues". At the prices Phases 2 and 3 actually paid (21 per textured
mesh), all five venues fit, so Phase 4 made the arena props and every venue in the order players reach them, for 252.

## Spend

| | Credits |
|---|---|
| Arena concepts (barricade, sky head, wing tower) | 18 |
| Arena meshes | 45 |
| Venue concepts (5 shells, garage table, bunting, stadium lamp housing, planet) | 54 |
| Venue meshes | 135 |
| Neon meshes (string bulbs, neon arch, festoon lights) and images (lattice, 2 crowd strips, stadium banner) | 0 |
| **Phase 4 total** | **252** (planned 549 for all of it in report 06; about 290 for a partial phase) |
| HYPE DROP total | 855 of 1,000; **145 left**, nothing planned for them |

Nothing was rejected. Balance 594 before, 342 after. `art/meshy/credits.md` lists every call with its task id.

## What exists now

Every template part has the A2 set (anchored; no collide, query, touch or shadow; Box fidelity). Every Meshy import faced
-Z, so each mesh is turned 180 degrees and each Model's pivot is the identity: `PivotTo(CFrame.new(...))` keeps the front
on +Z.

| Template | Parts (size in studs) | Tris | Roblox ids (mesh; maps in meshes.json) |
|---|---|---|---|
| `Templates.Venues.garage` | Shell 22 x 14.6 x 2.6; Props (folding table, two speakers) 4 x 3.7 x 2.7 at (-6, 0, +1); StringBulbs (Neon #FFD34D, y 11..13, PointLight BulbLight) | 5,410 | 120526636686901; 75913019868707; 126770565305528 |
| `Templates.Venues.club` | Shell 22 x 15.2 x 4; NeonArch (Neon #FF3DA8 on the alcove trim); BackGlow (Neon #8A5CFF); FloorTiles (MaterialVariant ClubDanceTiles) | 5,339 | 77611656363840; 132573994382821 |
| `Templates.Venues.festival` | Shell 22 x 16.1 x 3; Flags (bunting); FestoonLights (Neon #FFD34D, y 15.65..16.6) | 5,905 | 133795973882616; 108701021281525; 118753059742304 |
| `Templates.Venues.stadium` | Shell 22 x 15.3 x 3.4; BannerPanel 16.9 x 11 over its banner (decal 121345486595023); LampHousingL/R on the corner cubes; SpotLampL/R (Neon lenses, SpotLights) | 5,860 | 103629464654716; 92223726123819 (twice) |
| `Templates.Venues.space` | ChromeArch 22 x 17.7 x 4; Planet 4.6 x 2.7 x 2 on the crown (y 15.6..18.4); Stars (Fx_Stars, cyan twinkle) | 5,459 | 87449725093459; 91760968924484 |
| `Templates.Arena.Barricade` | Segment 8 x 3 x 1 | 280 | 129043945139014 |
| `Templates.Arena.SkyHead` | Head 1.5 x 2 x 1.5, Attachment Sky at the lens | 276 | 133543386615991 |
| `Templates.Arena.WingTower` | Tower 6.6 x 24 x 6.7; WingLights (Neon #2EF2FF, PointLight) | 1,947 | 81748787389214 |
| `Templates.Arena` textures | Lattice (2 x 2-stud tile), CrowdStrip1, CrowdStrip2 (U 8) | - | 92324961338027; 77098755812735; 137370241017497 |

Each venue has a `VenueId` attribute ("garage" .. "space"), 3 to 6 BaseParts and stays inside the A3 box (x +-11.5,
y -0.5..18.5, z -2.5..2.5). The RB13 socket names exist. The pulse parts are Neon with no SurfaceAppearance. The lit parts
of the festival, stadium and space sit at venue y >= 15.6, above the flown fireworks rack and jumbotron frames (RB12).
Sizes and positions of every part: `reports/phase4/world-builder-venues-arena.md`.

## How it was made

- **Textured meshes (12):** `meshy_image_to_image` nano-banana-2 concept (the style reference, plus the voxel mock-up for
  the 5 shells), then `meshy_image_to_3d` meshy-t2.5 smart topology at about 95% of the cap, PBR 2K, then `glbshrink` to
  the class caps and `glbcheck`. All 12 concepts were used as made.
- **Neon meshes (3) in code, not Meshy (R3):** `tools/neonmesh.py` draws the garage string bulbs (384 tris), the club arch
  (560) and the festival festoon (540) from tubes and 20-triangle bulbs. Thin glowing shapes come out of Meshy as lumps at
  400-800 tris; in code they are exact and free.
- **Images (4) with Pillow, not Meshy (R4):** `tools/arenaimages.py` draws the truss lattice (a tiling alpha bay), two crowd
  strips cut from the 8 crowd cards (so the far crowd matches the near one), and the stadium banner.
- **Studio:** the 15 GLBs went in through the Import Queue (Creator Me) in two batches; the images through `upload_image`.
  world-builder built the templates (`world/p4-socket-*.luau`).

Changes to the plan, made by the Game Master:
- One stadium lamp housing used twice (LampHousingL/R) instead of a pair in one mesh: 2 x 484 tris inside the planned 1,000.
- `space.ChromeArch` row cap 4,000 -> 4,100: t2.5 made 4,001 tris for a target of 3,800. The class cap is 5,000 and Space
  stays under its planned 5,500 in total.
- Metalness 256 added to the `space.Planet` and `arena.WingTower` rows: both have chrome parts (as `ledpanels` in Phase 2).
  The garage shell, club shell and bunting have no metal: socketing cleared the MetalnessMap the importer made.
- `glbscale` on two meshes: the barricade came out 25% too deep (1.276 x 1.21 x 1); the club wall came out wide
  (1 x 1.1 x 1).
- **Stadium banner:** at the booth camera the shell's sound-meter banner smeared across a diagonal seam. Meshy gave that big
  flat panel only thin, stretched UV islands, so a retexture on the same UVs would smear too. A flat `BannerPanel` Part
  with a Pillow-drawn banner decal now covers it (the stadium's 6th part).

## Verification

- glbcheck PASS on all 15 meshes (`art/meshy/reports/<id>.json`).
- Typed PreloadAsync Success for every new id: 15 meshes, 45 maps and 4 images (64; all in `content/assets.json`, 178
  verified in total). The three MetalnessMaps that socketing cleared are not used, so they are not listed.
- Game Master's own check of the templates in Studio: part counts, bounding boxes, A2 flags, socket names, Neon and pulse
  parts, identity pivots, `VenueId`, and every id against the import table. Workspace is clean.
- Look: each venue was rendered in Studio at a booth-like camera (`art/meshy/concepts/studio-p4-*.jpg`, on the board).
  The images had passed moderation by then.

## What Phase 4 taught (adds to reports 07, 08 and 10)

40. **Real prices are half the plan.** A textured t2.5 asset costs 21 (concept 6 + mesh 15) when the concept is right the
    first time. Report 06 guessed 40 per asset; Phase 4 made everything planned for 549 credits with 252.
41. **Smart topology can starve a big flat panel of texture space.** Check large flat areas at the game camera, not only in
    glbcheck. A flat Part with a decal fixes it for free.
42. **Thin glowing shapes are better drawn in code** (`tools/neonmesh.py`): bulbs on a wire and neon tubes are exact, and
    their triangle count is chosen, not guessed.
43. **The 3D importer's file box holds about 260 characters.** Import about 8 files per batch. In a floating Import Queue
    the first "Start Import" click may only focus the window: check the status column.
44. **A fresh `upload_image` id can make PreloadAsync hang** while moderation runs (the first check timed out after the
    upload). Run each preload in `task.spawn` with a time limit, and check again later. All four loaded within the hour.
45. **t2.5 can pass its target by 5%** (4,001 tris for 3,800). Aim about 10% under a hard cap.
46. **Every Meshy import faces -Z.** After turning a mesh 180 degrees in a template, set each Model's PivotOffset to the
    inverse of the part CFrame, so `GetPivot()` is the identity; otherwise `PivotTo` turns it back (world-builder caught
    this on the arena models).
47. **Judge a render only after its textures have loaded.** The first capture of the space arch showed shattered,
    icy-looking chrome; a later one showed the clean violet panels of the concept. About a third of the `screen_capture`
    calls timed out; one retry usually worked.

## Issues for later (none blocks Phase 0)

| Sev | Issue | Owner |
|---|---|---|
| LOW | Stadium lamps stand on the corner cubes, not on the grille lamp plates: the plates sit behind the flown jumbotron frames, so RB12 moved the lit lenses up | architect (confirm, or amend RB12) |
| LOW | Space planet is depth-squashed (4.6 -> 2.0) to fit in front of the crown inside z +-2.5 | architect, only if a bigger planet is wanted |
| LOW | C3 says "WingR is a clone rotated 180 deg": that would face WingR away from the crowd | world-builder (Phase 0): place WingR with WingL's rotation unless the architect wants a mirror |
| LOW | A3 item 5 reads TextureID on every pulse part, but BackGlow and SpotLampL/R are Parts (no TextureID member) | luau-scripter (AssetAudit: read TextureID only on MeshParts) |
| LOW | BulbLight, the stadium SpotLights and WingLight ship Enabled true (gear lights ship false) | luau-scripter (StageFx quality gate for venue lights) |
| LOW | generate_material left two unused variants (ClubDanceTiles1, 3) in MaterialService | Game Master (keep; delete if unused at launch) |
| LOW | Festival bunting is partly behind the flown fireworks rack in the booth view (not a lit part) | accept |
| LOW | The club neon arch follows the trim to about 0.5 stud (the alcove top is flatter than a half circle) | accept |

## Still to do

1. Aiden saves the place (gate #20): the Phase 4 templates and the club floor material exist only in the open session.
2. Optional: veto any Phase 2-4 piece on the board (gate #17). 145 credits remain inside the 1,000 limit for a reroll.

Rollback: destroy `ServerStorage.Templates.Venues`, `ServerStorage.Templates.Arena` and
`MaterialService.AssistantMaterials["Material: ClubDanceTiles"]` (all made in Phase 4). Uploaded assets stay on Aiden's
account. Repo: `git revert` the Phase 4 commit.
