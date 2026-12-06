# HYPE DROP — Meshy to Roblox asset and animation pipeline (research, 2026-10-22)

Research agent report, filed verbatim by the Game Master. Web research plus one local check; no repo writes.
Meshy's public animation catalog was saved to `C:\Users\aiden\AppData\Local\Temp\meshyres\anims.json` (680 clips).
Claims carry their sources; prices and limits are as of 2026-10-22 and may change.

**Short answer:** Meshy is a good fit for static gear and for the rival DJs. The weak points are on the Roblox side:
- The Studio MCP cannot import a local .glb or .fbx and cannot upload a mesh.
- Animations still need Aiden to publish them in Studio.
- Static meshes can be automated end to end only through the Open Cloud Assets API, which needs a key with asset write.

---

## A. Meshy

**A1. MCP tools.** `@meshy-ai/meshy-mcp-server` is at v0.6.x and has 28 tools.
Sources: https://github.com/meshy-dev/meshy-mcp-server, https://docs.meshy.ai/en/api/ai, https://www.meshy.ai/tutorials/meshy-mcp-guide (2026-08-05). The README describes tools but not their parameter schemas; the parameters below come from the REST docs each tool wraps.

| Group | Tools | Key parameters (REST docs) |
|---|---|---|
| Generate | `meshy_text_to_3d` (preview), `meshy_text_to_3d_refine`, `meshy_image_to_3d`, `meshy_multi_image_to_3d` | See below |
| Post-processing | `meshy_remesh`, `meshy_retexture`, `meshy_uv_unwrap`, `meshy_resize`, `meshy_convert` | See below |
| Rig and animation | `meshy_rig`, `meshy_animate`, `meshy_text_to_motion`, `meshy_list_animations` (free) | See A4 |
| 2D images | `meshy_text_to_image`, `meshy_image_to_image` (can chain with `input_task_id`) | |
| Tasks | `meshy_get_task_status`, `meshy_list_tasks`, `meshy_cancel_task`, `meshy_download_model` (`save_to`; default folder `meshy_output`) | |
| Other | `meshy_list_models`, `meshy_check_balance`, `meshy_list_usage` (Studio/Enterprise only), Creative Lab and 3D-printing tools (not relevant) | |

- **Text to 3D, preview** (https://docs.meshy.ai/en/api/text-to-3d.md): `model_type` standard, smart-topology or lowpoly; `ai_model` meshy-7.1/latest, meshy-6, meshy-6-lite, meshy-t2/t2.5; also `geometry_resolution`, `should_remesh`, `topology` (quad or triangle), `target_polycount`, `decimation_mode`, `pose_mode` (a-pose or t-pose), `target_formats`, `auto_size`/`origin_at`, `alpha_thumbnail`, `moderation`.
- **Text to 3D, refine:** `enable_pbr` adds metallic, roughness and normal maps (emission map only with meshy-6); `texture_resolution` 2k, 4k or 8k; texture guidance by `texture_prompt` or `texture_image_url`.
- **Image to 3D** (https://docs.meshy.ai/api/image-to-3d.md): `image_url` or `input_task_id`, plus `should_texture`, `enable_pbr`, `image_enhancement`, `remove_lighting`, `save_pre_remeshed_model`.
- **Multi-image to 3D** (https://docs.meshy.ai/api/multi-image-to-3d.md): 1 to 4 views (with meshy-7.1 the first is the front); also `texture_image_urls` (1 to 4).
- **Remesh** (https://docs.meshy.ai/api/remesh.md): output glb, fbx, obj, usdz, blend, stl or 3mf; `target_polycount` 100 to 300k; input GLB, glTF, OBJ, FBX or STL.
- **Retexture** (https://docs.meshy.ai/api/retexture.md): style from `text_style_prompt`, `image_style_url` or `multiview_image_urls`, plus `enable_original_uv` and `enable_pbr`.
- **Formats:** glb, fbx, obj+mtl, usdz and stl by default, 3mf on request. Choose formats at task creation; converting later costs 1 credit.

**A2. Credits, plans and limits** (https://docs.meshy.ai/api/pricing.md):

| Task | Credits |
|---|---|
| Text to 3D preview: meshy-7.1 / meshy-6 | 20 |
| Text to 3D preview: 6-lite, t2, t2.5 | 5 |
| Refine (texture) | 10 (2K/4K), 15 (8K) |
| Image to 3D or multi-image: 7.1 / 6 | 20 mesh only, 30 with 2K/4K, 35 with 8K |
| Image to 3D: t2.5 smart topology | 5 mesh only, 15 with 2K/4K, 20 with 8K |
| Ultra geometry (2k/4k) | +5 |
| Retexture | 10 / 15 |
| Remesh / UV unwrap | 5 / 5 |
| Rig | 5 |
| Animate | 3 per action, up to 10 actions per request |
| Text to motion | 10 (prime, FBX) / 3 (swift, BVH) |
| Convert / resize | 1 / 1 |
| Text to image | 3 to 9 |
| Image to image | 3 to 12 |

- Failed tasks and deleted PENDING tasks are refunded.
- **Plans** (https://www.meshy.ai/pricing): Free 100 credits, no API, assets CC BY 4.0. Pro $20/month, 1,000 credits, 10 queued tasks. Premium $40, 3,000 credits, 30 queued. Ultra $100, 8,000 credits, 100 queued. Studio $70 + $10/seat, 5,500 credits; API assets kept 14 days. Monthly credits do not roll over. API and MCP need Pro or above.
- **Rate limits** (https://docs.meshy.ai/api/rate-limits.md): 20 requests/s on all plans; queue limit per account, shared with the web app.
- **Generation time:** not documented by Meshy. Third-party reviews: about 1 minute for textured text-to-3D, under 30 s for rigging (unverified; https://stacksheriff.com/tools/meshy-ai-review/).
- **File lifetime:** result files expire (`expires_at`), so download promptly. API tasks do not appear in the web workspace (https://docs.meshy.ai/api/rigging.md).

**A3. Polycount and style control.**
- **Smart Topology** (`model_type: smart-topology`, `meshy-t2.5`) generates directly at `target_polycount`: 100 to 30k faces, default 15k (meshy-t2: 100 to 15k). Triangles only.
- **Standard models** need `should_remesh: true` for `target_polycount` to apply (100 to 300k, default 30k). Quad topology only through remesh.
- **Deprecated, no effect:** `art_style`, `symmetry_mode`.
- **Retiring:** `lowpoly` retires **2026-10-30**. Do not build on it.
- **No seed parameter is documented.**
- **Keeping one style** therefore means image-driven generation: (1) `meshy_text_to_image` for a style sheet or concept per asset; (2) feed it to `meshy_image_to_3d` with `input_task_id`, or multi-image with our own concept renders; (3) unify a set with `meshy_retexture` + `image_style_url`, or `texture_image_url` at refine.

**A4. Rigging, animation and licensing.**
- **API rigging is humanoid (biped) only.** Needs a textured model, ≤320k faces, facing +Z. Output: rigged FBX and GLB plus free walk and run clips. Bone naming not documented (https://docs.meshy.ai/api/rigging.md). The web app also offers quadruped and "smart-rig" rigging (https://docs.meshy.ai/en/webapp/guides/3d-model/rigging); the API docs do not mention quadrupeds.
- **Animation** (https://docs.meshy.ai/api/animation.md): `rig_task_id` with one `action_id`, or `action_ids` (up to 10, merged into one file, one clip each), or `motion_task_id`. `post_process`: `change_fps` (24/25/30/60), `fbx2usdz`, `extract_armature`. Outputs GLB and FBX.
- **Library** (https://api.meshy.ai/web/public/animations/resources): 680 biped clips. Dancing 33, Idle 25, Interacting 45, Acting 68, Jumping 16, Fighting, others.
- **Clips useful for HYPE DROP:**
  - Dances: 65 Bass Beats, 78 Rhythmic Dance, 63 Arm Circle Shuffle, 64 All Night Dance, 66 Boom Dance, 591–594 Hip Hop Dance, 596 YMCA Dance, 22–24 Funny Dancing.
  - Crowd and cheers: 298 Cheer with Both Hands Up, 303 Cheer with Both Hands, 49 Motivational Cheer, 59 Victory Cheer, 403 Victory Fist Pump, 460 Jump with Arms Open, 44/61 Happy Jump.
  - Rival DJ: 88 Chest Pound Taunt, 41 Formal Bow, 412 Victory, 28 Big Wave Hello, 51 Shouting Angrily.
  - Idles: 0, 11, 12, 243–254.
- **Licensing:** paid plans give "Private, customer-owned" assets (https://www.meshy.ai/pricing), provided inputs do not infringe others' copyright (https://docs.meshy.ai/faq). Free plan assets are CC BY 4.0 with attribution. No separate licence text was found for preset animation clips; confirm in Meshy's Terms of Use before shipping.

## B. Getting Meshy output into Roblox

**B1. Import limits.**

| Item | Limit or behaviour | Source |
|---|---|---|
| Triangles per mesh | 20,000; ≤4 bone influences per vertex; root joint at origin; one animation track per file | https://create.roblox.com/docs/art/modeling/specifications |
| Texture size | "Up to 4096×4096", but the same page caps UV texture maps at 1024. Images usually ≤512 (minor ones under 256). Memory scales with pixel count. | https://create.roblox.com/docs/art/modeling/texture-specifications ; https://create.roblox.com/docs/performance-optimization/improve |
| One material per mesh | PBR maps: albedo, normal (OpenGL), roughness, metalness, emissive mask | texture-specifications |
| SurfaceAppearance | Map properties are Plugin Security: settable from Studio or execute_luau, not game scripts. `EmissiveStrength`, `EmissiveTint` and `Color` are scriptable at runtime (suits beat-pulsing neon). `AssetService:CreateSurfaceAppearanceAsync` exists. | https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance ; https://create.roblox.com/docs/reference/engine/classes/AssetService |
| Formats | .fbx, .obj, .gltf/.glb. Only fbx and gltf carry hierarchy, PBR, rigs, animation and vertex colours. | https://create.roblox.com/docs/art/modeling/3d-importer |
| Importer | Rig Type R15, Custom or None; Scale Unit (default studs); Merge Meshes; Upload to Roblox (on by default); batch queue | same |
| Fidelity | RenderFidelity Automatic or Performance; CollisionFidelity Box for small or non-interactive parts with CanCollide, CanTouch, CanQuery false. Precise is the most expensive. | performance-optimization/improve |
| Meshy FBX | Arrives zipped; Studio cannot open a zip. GLB recommended. | https://www.meshy.ai/tutorials/3d-model-for-roblox-workflow (2026-08-06) |

**B2. Skinned meshes and animation.**
- **Custom rig:** import the rigged GLB/FBX with Rig Type = Custom; the file's animation is saved to `ServerStorage.AnimSaves`. The Animation Clip Editor importer gained Rest Pose Source and track selection on 2026-08-04 (https://devforum.roblox.com/t/animation-import-improvements/4775593).
- **R15 playback (Adaptive Animation):** the Avatar tab's Adaptive Animation tool maps ≥15 joints into a HumanoidRigDescription; the custom character can then play any R15 animation (https://create.roblox.com/docs/en-us/characters/adaptive-animation).
- **Avatar Setup** can rig and skin a plain mesh to R15 (https://create.roblox.com/docs/avatar-setup).
- **Non-humanoid rigs** play animations through AnimationController + Animator (https://create.roblox.com/docs/animation/using).
- **Known import quirks** (user reports): a bone named "root" is rejected; Mixamo-style root motion can be lost; rotations can come in inverted (https://devforum.roblox.com/t/root-partbone-not-animated/4201712 ; https://devforum.roblox.com/t/problems-while-importing-glb-and-fbx-animations-inverted-bone-rotations-on-skinned-mesh-rigs/4807176).
- **Meshy clips as Roblox Animation assets:** yes, but only by importing them and publishing from Studio's Animation Editor as the group that owns the experience. Since Aug 2025 animations can be shared with groups or experiences through Creator Hub Permissions (https://devforum.roblox.com/t/sharing-animation-assets-with-connections-and-groups/3892540). Restricted meshes and images need an explicit, permanent grant to the experience (https://create.roblox.com/docs/projects/assets/privacy).

**B3. Automation.**
- **Open Cloud Assets API** (https://create.roblox.com/docs/cloud/guides/usage-assets):
  - **Model:** .fbx, .gltf, .glb, .rbxm, .rbxmx → a Model containing MeshParts, as a package. 20 MB per call.
  - **Mesh:** Roblox-format only.
  - **Animation:** .rbxm or .rbxmx only (no FBX); files made outside Studio "might not" work.
  - **Image:** under 8000 px.
  - **Group creator:** via `groupId`. **Key:** Assets permission (asset:read, asset:write).
  - **Moderation:** poll `operations/{id}` for `assetId` and `moderationResult`.
  - Announced 2025-10-23; staff confirmed a glTF with vertex colours uploads correctly (https://devforum.roblox.com/t/open-cloud-upload-support-for-more-asset-types/4022082).
  - **Not verified:** whether GLB textures and PBR survive this upload. Test one asset first.
- **Studio MCP** (page updated 2026-10-22, https://create.roblox.com/docs/studio/mcp.md): 26 tools incl. `generate_mesh`, `generate_material`, `generate_procedural_model`, `search_asset`, `insert_asset` (by ID), `upload_image` (from HTTP URLs — Meshy texture URLs work), `store_image` (local image), `execute_luau`. **No tool to import a local mesh, publish an asset, or upload an animation.**
- **Steps that need Aiden:** create the Open Cloud key (or import manually with Ctrl+M); import rigs and publish animations in Studio as the group; grant permissions in Creator Hub where needed; approve Meshy spend.
- **Repo note:** `T-Interactive/pipeline/lib/opencloud.mjs` only allows the publish and luau-execution endpoints. The assets endpoint would have to be added to it and to the stage-guard allowlist. The existing CI key's scopes were not checked.

**B4. Mobile budgets.**
- Official example threshold: "below 1,000 draw calls and 1,000,000 triangles" on your baseline device (https://create.roblox.com/docs/performance-optimization/design).
- Roblox staff guide (2024-08-20): 500k triangles and 500 draw calls in scene, client memory under 1.3 GB to support 2 GB phones, one draw call per particle emitter (https://devforum.roblox.com/t/3127146).
- Shadows turn off below graphics level 4. Use few shadowed lights. Humanoids are costly: use AnimationController, animate on the client, skip distant NPCs (performance-optimization/improve).
- **Instancing rule:** identical MeshContent plus identical SurfaceAppearance/texture = one draw call. Upload each mesh once and clone it; importing the same mesh twice gives different IDs.
- **8 players × gear (inference):** about 80 gear meshes stay manageable only if every tier reuses the same mesh and SurfaceAppearance. Per-player recolours that create distinct SurfaceAppearances break batching.
- No official budget for animated rigs. Recommendation (judgement, not documented): about 20–30 skeletal crowd rigs near the camera, impostors beyond.

**B5. Roblox's own generators** (https://create.roblox.com/docs/en-us/assistant/guide.md, updated 2026-10-22):
- **`generate_mesh`:** text or image, triangle cap default 10k; Assistant shows 4 previews and can segment into 8 parts; lands directly in the place (no upload step). No published price, no rigging, no documented PBR. In-game GenerationService: 5 generations/minute/experience (https://create.roblox.com/docs/reference/engine/classes/GenerationService).
- **`generate_material`** creates MaterialVariants; built-in materials use far less memory than custom textures.
- **`generate_procedural_model`** builds from primitive parts, up to 50 per 24 hours.
- **Roblox generators win for:** blockout, filler props, venue surfaces, trusses and LED-wall frames, anything where skipping import/upload matters.
- **Meshy wins for:** hero gear, PBR and emissive detail, consistent style from our own concept art, rigged and animated characters.

## C. Local kit
- `C:\Users\aiden\roblox-games` does not exist on this machine; nothing named `*Meshy*` under `C:\Users\aiden` (6 levels).
- The vault is the private repo `WazzyTheJazzy/t-interactive-kits` (STUDIO.md 65–77); `gh` is not installed, not checked.
- The reorg script moved the bridge from `Downloads\MeshyRobloxBridge-v0.1.0` (`T-Interactive\tools\reorg-2026-09-21.ps1` lines 47, 57).
- **What it is (web):** Meshy's legacy desktop "Meshy Roblox Bridge". OAuth "Write/Read Assets", **static** models only, ≤20 MB, to the **personal** inventory, Pro or above. Superseded by the in-browser DCC Bridge (https://docs.meshy.ai/en/roblox-plugin/bridge-to-roblox).
- **Verdict:** not useful here — GUI app, no automation surface, assets land in the personal inventory rather than the group's.

---

## Recommended pipeline

| Step | Who |
|---|---|
| 1. Prompts and style sheet; `meshy_text_to_image` for concepts (Aiden approves spend and art) | Claude via Meshy MCP; Meshy key (Pro+) |
| 2. `meshy_image_to_3d` with `input_task_id`, smart-topology t2.5, `target_polycount` per class, `enable_pbr`, 2K texture, `target_formats ["glb"]` (+ fbx for rigs), `alpha_thumbnail` for shop icons | Claude via MCP |
| 3. Unify with `meshy_retexture` + `image_style_url`; then `meshy_rig` and `meshy_animate` (≤10 clips) for characters | Claude via MCP |
| 4. `meshy_download_model`; downscale textures to 512–1024; check each mesh <20k triangles and file <20 MB | Claude locally |
| 5a. Static meshes: Open Cloud POST of the .glb, group as creator, poll for asset ID and moderation | Claude via script; Open Cloud key with asset write for the group |
| 5b. Or the 3D Importer (Ctrl+M), Upload on, creator = group | Aiden |
| 5c. Rigs: import with Rig Type Custom, publish each AnimSaves clip through the Animation Editor as the group | Aiden |
| 6. `insert_asset` the IDs; RenderFidelity, CollisionFidelity Box, CastShadow off, SurfaceAppearance/emissive (`upload_image` for missing maps); clone templates in ServerStorage | Claude via Studio MCP |
| 7. Record IDs in an `Assets` ModuleScript manifest; load animations through an Animator under an AnimationController | Claude via `multi_edit` |
| 8. Grant permissions for restricted assets or animations not owned by the group | Aiden (Creator Hub) |

## Recommendations per asset class
- **Static stage gear and boss gear:** Meshy t2.5 at about 2–6k triangles, PBR textures downscaled to 512–1024; emissive mask or Neon Part strips for glow; one mesh per gear tier, cloned per booth; Collision Box, no shadows; `alpha_thumbnail` renders for gear icons.
- **Venues:** do not generate whole venues (20k triangles and one material per mesh). Build shells from Parts with `generate_material` and `generate_procedural_model`, plus about 5–15 Meshy hero props per venue.
- **Crowd:** one low-poly Meshy humanoid (about 1.5–3k triangles), rigged, with 3–4 outfits via retexture with `enable_original_uv` (each outfit its own draw-call group). Animate about 20–30 near-camera rigs on the client with AnimationController using clips 65, 298, 403, 460. Mid-range: rigid meshes bobbing by CFrame. Festival/stadium scale: sprite-sheet impostors (ImageRectOffset).
- **Rival DJs and boss:** image to 3D from our concept, `pose_mode t-pose`, about 8–15k triangles, rig, then clips Idle, Bass Beats, Chest Pound Taunt, Formal Bow, Victory. Or make it R15 through Avatar Setup / Adaptive Animation so it can also use Roblox dances.
- **Effects:** not Meshy. ParticleEmitters (one draw call each), Beams, Neon, EmissiveStrength pulsed on the beat; very few shadowed lights. Meshy `text_to_image` can make particle/flipbook textures, uploaded with `upload_image`.

## Rough cost (estimate)
- Gear piece: about 21 credits (image 6 + t2.5 with 2K texture 15); about 31 with a retexture.
- Rigged DJ: about 71 credits (image 6 + 7.1 with 2K texture 30 + rig 5 + 10 clips 30).
- 40 gear pieces, about 50 venue props, 5 DJs and a crowd set: roughly 2,500–3,000 credits (one month of Premium, $40).

## Top risks
1. **No local import or upload in the Studio MCP.** Full automation needs an Open Cloud asset-write key for the group; otherwise Aiden imports in Studio.
2. **Animation publishing stays manual.** Open Cloud takes only .rbxm/.rbxmx animations; clips must be owned by or shared with the group; rig import quirks ("root" bone, rest pose, inverted rotations).
3. **Meshy defaults exceed Roblox limits.** Standard remesh defaults to 30k (over the 20k cap); textures start at 2K+ (20 MB upload limit, memory). Downscale every texture.
4. **Style drift.** `art_style` is ignored and there is no seed; consistency depends on our concept images plus retexture.
5. **Unverified:** whether textures and PBR survive an Open Cloud GLB Model upload. Test one asset first.
6. **Meshy expiry:** result files expire (API assets kept 14 days on Studio plans); `lowpoly` retires 2026-10-30.
7. **Asset Privacy and moderation:** restricted meshes and images need a grant; moderation can delay or reject uploads.
8. **Licence of Meshy's animation presets** is not stated separately; verify before shipping.
9. **Roblox's generators:** `generate_mesh` has no published price; ownership undocumented.
