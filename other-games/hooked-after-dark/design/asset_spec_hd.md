# HD asset pass: higher-fidelity rebuild (applies to every group)

The developer's feedback was that the assets need higher fidelity, so every asset is being rebuilt to a "front-page Roblox game" standard. Everything in `design/asset_spec.md` and `design/asset_spec_v5.md` still holds:
- exact names
- one mesh per asset
- front = Blender −Y
- origin at the bbox centre (unless the spec says otherwise)
- sizes in studs
- measured contract heights:
  - DropRing deck top = +1
  - Cliff_Ledge walkable top = +2.5
  - Lurker eye offsets stay valid, or report new ones

What changes is the quality bar.

## Geometry
- **Triangle budgets:**

  | Asset type | Budget |
  |---|---|
  | Fish, Lurker parts, rods, DropRing, stalls | **12k–18k tris** (Roblox's hard limit per MeshPart is 20k) |
  | Medium props | 4k–10k |
  | Nature props instanced dozens of times (trees, rocks, reeds, lily pads, bushes) | ≤ 3k |

- **Organic shapes** (fish bodies, fins, tentacles, kelp, the Lurker) are **smooth**: subdivision surface level 2 or more before applying, smooth shading with weighted or auto-smooth normals. No visible faceting on anything organic.
- **Hard surfaces** (wood, metal, stone, appliances) get **bevels on every visible edge** (2–3 segments), so highlights catch the edges.
- **Real modelled detail.**
  - Fish: lips, gill lines, fin membranes with ribs, eyelids or brows, glossy eyes with a highlight (bake the highlight into the texture).
  - Food and objects: crust lip on toast, laces on sneakers, sprinkles that stand off the icing, a dial and slots on the toaster.
  - Wood: plank gaps and nail heads.

## Textures (new)
- **Every asset has its own UV-unwrapped base-colour texture**, baked in Blender and **embedded in the GLB**:
  - **1024×1024** for fish, Lurker, rods, DropRing, stalls, Cliff_Ledge and Brainrot_Meteor.
  - **512×512** for everything else.
- **What goes in the base colour:**
  - The base hues, keeping the shared palette's look so the whole game stays cohesive. Gradients are allowed and encouraged.
  - Procedural detail:
    - fish: belly-to-back gradient, a scale pattern, spots or stripes
    - wood: grain and per-plank tone variation
    - rock: noise plus moss on the upward faces
    - metal: subtle brushed streaks
    - food: crumb, sprinkle and crust colouring
  - **Baked ambient occlusion multiplied in** (strength about 0.35–0.5), so crevices read in any lighting.
- **Optional:** a 1024 or 512 tangent-space **normal map** for fine relief (fish scales, wood grain, rock). Embed it as the glTF normal texture.
- **UVs:** non-overlapping for baking (Smart UV Project / lightmap pack is fine), with a small margin.
- **No vertex colours.** One material per asset.
- **Glow parts** (eyes, flames, crystals): paint them bright in the texture. The game adds Neon and light where needed.

## Verification before reporting
- Re-read every exported GLB and check name, mesh count (1), tris within budget, embedded image count and size, bbox size and centre against the spec, and the contract heights.
- Previews: 512×512 renders with the textures visible, plus the labelled `_sheet.png`.
- `manifest.json` gains `"texture": [w, h]` and `"normalMap": true/false`.
