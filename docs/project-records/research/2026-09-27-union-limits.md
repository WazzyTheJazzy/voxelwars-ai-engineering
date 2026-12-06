# Union limits for voxel models (Studio test, 2026-09-27)

**Question.** Aiden's pirate mood board (`docs/reference/art/hold-fast/`) wants buildings far denser than the kit's
guideline of about 450 boxes for a hero model. Does the kit's union mode make that affordable, and where does it break?

**Answer.** It is affordable. A union costs one part however many boxes it holds, so the 872-box KeelHall concept
costs 16 parts. Two limits are real, and both are now known:

1. **About 20,000 triangles per union.** Above that, Roblox simplifies the union's mesh and the voxel faces break into
   diagonal slivers.
2. **One material per union.** A union keeps every box's colour but takes the first box's material for the whole
   union. Neon mixed into a wall either vanishes or makes the wall glow.

## Setup

- **Place:** HOLD FAST (placeId 111785691949117, the Team Create build and stage place), Edit mode.
- **Scope:** everything was built under one folder, `Workspace.UnionProbe_Temp`, and removed afterwards.
- **Baseline:** 157 BaseParts in Workspace (Terrain included) and 20 scripts, the same before and after.
- **Not changed:** no script or value was created, and Lighting was not touched. The Studio camera and
  `StarterGui.ShowDevelopmentGui` were changed for the captures and restored.
- **Tooling:** `shared-assets/voxel/tools/union_payload.mjs` flattens models into a compact text, and
  `tools/union_probe.luau` builds them and times each `UnionAsync` (the same call VoxelBuilder makes: CollisionFidelity
  Box, RenderFidelity Precise, UsePartColor false).
- **Model:** `KeelHall` (voxel kit, concept) at pivot (-70, 3, 217), in the water west of the pier beside Berth1.
- **For scale:** a clone of the real `ServerStorage.ShipTemplates.Sloop`, moored at Berth1.
- **Dressing:** kit props Barrel ×3, Crate ×3, CargoSacks, RopeCoil, Rowboat and Seagull.

## Results

**One union per named part (how the kit builds).** All 15 unions succeeded first try; the Counter stays one Part.

| Piece | Boxes | Seconds | Triangles |
|---|---|---|---|
| Windows (Neon) | 19 | 0.01 | 228 |
| Deck | 44 | 0.04 | 496 |
| Jetty | 13 | 0.02 | 140 |
| Stilts | 128 | 0.04 | 1,844 |
| HallWalls | 159 | 0.10 | 1,268 |
| Canopy | 24 | 0.01 | 208 |
| UpperWalls | 158 | 0.09 | 1,500 |
| HullRoof | 138 | 0.09 | 1,444 |
| Lookout | 41 | 0.03 | 364 |
| Balcony | 27 | 0.01 | 322 |
| Stairs | 44 | 0.04 | 512 |
| Awning | 30 | 0.02 | 250 |
| Sign | 16 | 0.01 | 100 |
| Railing | 22 | 0.02 | 298 |
| Lanterns (Neon) | 8 | 0.01 | 96 |
| **KeelHall** | **872** | **about 0.6** | **about 9,100 in 16 parts** |

In parts mode, the same model would be 872 Parts. Each prop is one union:

| Prop | Boxes | Triangles |
|---|---|---|
| Barrel | 36 | 274 |
| Crate | 38 | 136 |
| CargoSacks | 14 | 138 |
| RopeCoil | 13 | 136 |
| Rowboat | 26 | 248 |
| Seagull | 9 | 100 |

**The whole model as a single union (the ladder).** Two runs:

| Boxes | Seconds | Triangles | Result |
|---|---|---|---|
| 845 / 870 | 0.65 to 0.83 | 8,876 to 8,906 | clean |
| 1,740 | 1.61 | 17,776 | clean |
| 2,535 / 2,610 | 2.89 to 3.19 | **20,000** | **capped** (about 26,600 expected); the mesh is visibly broken |
| 3,480 | 4.28 | **20,000** | **capped** (about 35,500 expected) |

`union-20k-cap.png` shows the result:

- **Front:** the 845-box union at 8,906 triangles is clean.
- **Back:** three halls fused into one union hit the cap. The windows and roof edges break into diagonal triangles.

**Material.** Two-block unions, a Neon cube (#FFD27A) and a SmoothPlastic cube (#5A3A22):

- **Neon block first:** the union is `Material = Neon`, and the brown block glows red.
- **Wood block first:** the union is `Material = SmoothPlastic`, and the Neon is gone.

The first KeelHall build had the lantern caps in the Lanterns union, and the caps glowed red. After the split, Windows
and Lanterns are all-Neon unions and every other piece reads SmoothPlastic.

**Context.**

| Build | Makeup | Triangles |
|---|---|---|
| Current M1 harbor (`Workspace.Map`) | 75 Parts + 81 unions | about 11,100 |
| Sloop template | 149 Parts + 7 unions | about 2,400 |
| KeelHall | 16 parts | about 9,100 |

A Part counts as 12 triangles. One hero building roughly doubles the harbor's triangles, for +16 parts. The M1 world
budget has 94 parts spare.

## What it means

- **Box count is not the constraint in union mode.** Part cost is the number of named parts, plus any colliders.
- **Keep each union under 10,000 triangles**, half the cap. That is roughly 1,000 boxes of wall-and-trim geometry at 9
  to 12 triangles per box. Split anything bigger into more named parts.
- **Never mix Neon with anything in one named part.** VoxelBuilder unions boxes in list order, so a mixed part's
  material depends on which box comes first. A scan of all 46 Hold Fast models on 2026-09-27 found none mixed. The
  KeelHall generator keeps Neon in `Windows` and `Lanterns`.
- **Creating a union costs time only in Studio.** A 3,000-box union takes about 4 s. At runtime a union is a saved mesh.

## Not measured

- **Phones.** Studio cannot show a phone's frame time. This test measured triangles and instance counts, not frames per
  second. A real phone on the private place, after a dense harbor is built, is the check.
- **Dusk lighting.** HOLD FAST's Lighting was left untouched, so the Neon windows are seen only at the current 14:30
  light.
- **Team Create cost.** How much many unions add to Team Create saves and uploads.

## Proposal (not adopted)

Kit rule 10 could become:

> Hero models may run to about 1,000 boxes when built in union mode, with every union under 10k triangles and Neon in
> its own part.

That is an art-direction change for Aiden and the Game Master. It goes in `decisions.md` when adopted.

## Images

All four are Studio frames from `T-Interactive/tools/capture-studio.ps1`, in the current HOLD FAST lighting:

- `2026-09-27-union-test/keelhall-harbor-west.png`
- `2026-09-27-union-test/keelhall-from-berth1.png`
- `2026-09-27-union-test/keelhall-eye-level.png`
- `2026-09-27-union-test/union-20k-cap.png`

The kit's isometric render is `shared-assets/voxel/renders/hold-fast/KeelHall.png`.
