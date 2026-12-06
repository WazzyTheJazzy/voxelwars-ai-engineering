# HYPE DROP — Asset & Animation Production Plan (architecture revision 3 delta)
Cycle: 1 (revision 3 — asset and animation production plan; paper only, no Studio) | Studio: not provided (paper only; place "music game", placeId 106505494394351, universe 10772403712) | Report path: T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2, lines 1-1342, read in full) | Task: TYPE B — revise HYPE DROP for a high-res, animation-heavy art direction made with Meshy, and write the complete Asset & Animation Production Plan that must be settled before any building starts.
Task type: B | Genre: rhythm clicker (Aiden's pick; HYPE DROP — "You are the DJ. Tap on the beat, fill the HYPE bar, and the beat drops")
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (WebSearch and the roblox.com game page, 2026-10-22, a short re-run for the art change) plus carried from revision 2 (apis.roblox.com omni-search, 2026-10-21)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 0, nothing built in Studio yet) | triangles on screen ≤ 380,000 in the worst case (WideShot, Showcase, High) and ≤ 250,000 in the booth view | ≤ 40 PBR texture sets, GraphicsTexture ≤ 160 MB (Studio client read)

**How to read this document.** It is a delta. Every revision 2 contract that this document does not name stays in force word for word: the loop, economy, remotes, data, monetization, kid safety, UI layout, lighting values and walkthrough proof. "A:<n>" is a revision 2 line number in `architecture.md`. Nothing here changes a remote, a payload, an attribute written by the server, or the player-data schema.

## 0. The decisions in one screen

1. **Art.** Aiden chose "Smooth Meshy everywhere" on 2026-10-22, a named exception to the voxel rule (decisions.md 2026-09-24).
   - Every modelled object is a smooth, PBR-textured Meshy mesh. That covers gear, deck, venue shells and props, barricade, moving heads, wing towers, crowd, DJ VOLT and the headphones.
   - Flat or linear structure is smooth Roblox Parts with MaterialVariants or alpha Textures: floor, deck, screens, truss lattice, beams and the LED frame. A mesh adds nothing there, and Meshy handles extreme aspect ratios badly. Nothing is voxel. Aiden may overrule this split.
2. **Contracts that keep the look working:**
   - Anything a script recolours per player, or that must bloom, stays a plain Neon `Part`.
   - Anything that pulses brightness only may be an untextured Neon MeshPart.
   - Every SurfaceGui screen is a flat `Part`.
   - Every moving sub-piece is its own named MeshPart.
3. **Budgets move from parts to triangles, texture sets and rigs.**
   - They are enforced offline at import (`glbcheck.py`) and in Studio (`DevHooks AssetAudit`, client memory tags and the render overlay).
   - FPS targets are numbers on a named device class.
4. **Crowd has 3 tiers.** Near fans are skeletal Meshy rigs (≤ 24 on High). Mid fans are rigid posed meshes moved by BulkMoveTo. Far fans are impostor cards. Per-venue "crowd field" rows show the promise of 60 / 2,000 / 40,000 / Everyone.
5. **DJ VOLT** becomes a rigged 3D robot rendered live in a ViewportFrame on the LED wall. The 12×12 pixel portrait stays as the mandatory fallback.
6. **The player's DJ** stays their R15 avatar.
   - It gets a server-added headphones accessory.
   - It plays 4 R15 clips that Claude authors as KeyframeSequences in code and Aiden publishes.
   - Until then it falls back to revision 2's nod and the default `cheer` emote.
7. **Clips are beat-locked** by `AnimSync`: AdjustSpeed from each clip's measured beats-per-loop, phase re-sync to `ClientState.beatNow()` on every bar, and half-time from 150 BPM.
8. **Import path (recommended).** Aiden runs batched Ctrl+M imports (about 6 sessions, about 2.5 h in total) and publishes the animations. An Open Cloud asset key is optional and comes later. No Foreman change is needed now.
9. **A paid pilot (≤ 200 credits) proves the whole chain before mass generation.** It covers one speaker gear, one rigged fan with 2 clips, and the VOLT concept. Total production is about 1,600 credits (two Pro months, about $40).
10. **Nothing blocks the scripter.** Every name and socket is fixed below. Voxel models stand in for every mesh until it lands.

## Originality Check (short re-run: the art changes the icon wording only)
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday, RoBeats (about 299M visits) | 4-key lane charts, 1v1 or solo | One button, tap anywhere on the beat; co-op shared drop; gear you can see | Never "FNF", "battle", "vs", "arrows", "lanes" | A row of 8 booths under one LED wall, not lanes or battle pads |
| DJ Krutika Mainstage (stage showcase, 2026 updates) | Take turns as DJ working lights for an audience; no score | Per-beat pay, personal and headline drops, incremental gear | Not "mainstage", "concert" or "showcase" in the title | 8 owned booths, not one shared DJ booth |
| Concert showcases (revision 2 list, A:88) | Props and roleplay | Ours is the beat loop | Unchanged | Unchanged |
| Phonk/aura cluster (A:82-86) | Towers, click-farms | Unchanged | Forbidden-word list unchanged (A:96) | Unchanged |

Verdict: PASS. The smooth art moves the look nearer to the concert showcases, but they have no loop. Our loop, our booth-row place structure and our metadata words stay apart.

---

## A. REV 3 CHANGES

### A1. Every revision 2 section or contract that changes
| # | Rev 2 (line) | Revision 3 |
|---|---|---|
| 1 | Header `PART BUDGET` (A:10) | 900 parts, plus the triangle and texture budgets (section B) |
| 2 | Core Concept "Each piece is a voxel model" (A:66) | "Each piece is a smooth stage model that drops onto your booth on a cable and joins the show" |
| 3 | Originality metadata: "icon is a voxel DJ under lasers" (A:81); Icon line (A:94) | Icon: "a stylized DJ in glowing headphones, arms up behind a lit DJ console, magenta and cyan light, laser fan, the HYPE ring around him", captured from the real 3D scene. The thumbnail line (A:95) and the forbidden words (A:96) are unchanged |
| 4 | Retention: bulbs "breathe on the beat" (A:144); friends nod (A:147); confetti popper (A:149) | Bulbs are driven by `Content.Venues.pulseParts` (A5). Friends are near-tier rigs playing `Crowd_Groove`. The popper is a gear-independent `Fx.PopperBurst` at DeckSpot on every drop |
| 5 | Service tree, 28 scripts (A:213-251) | 30 scripts. New: `ReplicatedStorage.Shared.Config.Assets` (ModuleScript) and `StarterPlayerScripts.Client.AnimSync` (ModuleScript). `ReplicatedStorage.Assets` gains `Crowd` (FanRig_A..D, FanPose_A..D), `Rigs` (Volt) and `Accessories` (DJHeadphones). `ServerStorage.AnimSaves` is authoring only and is cleared once the clips are published |
| 6 | Main boot asserts (A:256-265) | A3 |
| 7 | DevHooks (A:290-298) | + `AssetAudit()`, which returns "ok" or the first failure plus a counts JSON (A3) |
| 8 | StageService (A:393-413) | A4 |
| 9 | StageFx (A:515-554); DJ nod (A:539); cheer emote (A:537); RivalPanel (A:545); gear landing (A:546-548); roll call (A:549); quality (A:550-553) | E1, E4-E7, D5 and D7; the summary is in A4 |
| 10 | CrowdFx (A:556-558) | Rewritten as 3 tiers (D1-D2) |
| 11 | HoloShop hologram material (A:564) | Strip SurfaceAppearance, clear TextureID, then `Fx.HologramMaterial` (ForceField; Neon fallback). Adds the board's float bob, off under Reduced Motion |
| 12 | Hud and Panels (A:572-582), GoalChip `Icon` (A:1064), GearChecklist (A:1121) | GoalChip Icon is a ViewportFrame of the GearPreview (emoji label 🎧/🎟 for drop and venue goals). Checklist icons are small ViewportFrames. A new client-local `YouTag` BillboardGui shows over your DJ only in WideShot |
| 13 | Data Flow (A:584-631) | **Unchanged.** No remote, payload or attribute change |
| 14 | Balance (A:633-693) | New rows (A5). Rename `Motion.BeatHalveAboveBpm` (A:676) to `Motion.BeatHalveFromBpm` = 150: pulses and clips halve when bpm ≥ 150 (answers Q13) |
| 15 | Content.Palette (A:697-700) | It is no longer the colour source for meshes. The swatches are now exact targets for Neon parts, EmissiveTint and SurfaceGui colours. Mesh albedo follows the style bible (G) |
| 16 | Content.Rivals (A:715-718) | + `rigKey` (string, "" = pixels only) and `clips = {intro, loop, win, lose}` (Content.Anims keys). The pixel rows stay mandatory |
| 17 | Content.Gear `parts` (A:730-742) | sparks 1 → 4 (Base1..Base4); hologram 1 → 2 (Figure, Projector). Every other value is unchanged. The row shape is unchanged |
| 18 | Content.Venues (A:744-754) | + `crowdRows`, `pulseParts` and `crowdBedMult` (A5) |
| 19 | Player Data (A:830-852) | **Unchanged.** Schema v1, no migration |
| 20 | Monetization (A:854-865) | Unchanged |
| 21 | Lighting (A:872-883) | Technology = Future, needed for PBR specular and emissive. world-builder sets it if `execute_luau` can; otherwise it is a studio_ui ask. Every other value is unchanged, and the LightFloor is unchanged |
| 22 | Palette and voxel rules (A:885-896) | Replaced by the Mesh rules (A2) |
| 23 | Camera acceptance (A:898-904) | Recaptured after every phase. New rule: no mesh may cross the DJ torso box (x 0.45..0.55, y 0.45..0.62) |
| 24 | Templates (A:906-938) | Replaced by the socket spec (C1, C2) |
| 25 | Fx (A:925-926) | The 12 templates are unchanged (built-in textures). HeadlineBurst is a SurfaceGui `BurstLayer` (Q19). The Space venue's `Fx_Stars` emitter is new |
| 26 | Arena (A:940-969) | C3: lattice Parts, 25 barricade segments, 4 frame Parts, 16 moving heads |
| 27 | Wings (A:971-977) | Tower MeshPart (grille in its texture) plus WingLights: 2 parts per wing |
| 28 | Booths (A:979-1032) | C4: DeckBody mesh, JogL and JogR, 5 ConeTarget attachments, fans as impostor cards, CrowdField rows |
| 29 | Tags (A:1040-1047) | CrowdFan is a `Part` (card) with a new attribute `Variant`. New tag `CrowdField` (Part, 32) |
| 30 | Signature moments (A:1143-1177) | E4 and E5 |
| 31 | Build order (A:1179-1202) | Section I |
| 32 | Part budget and lights (A:1204-1237) | Section B. The lights budget is unchanged |
| 33 | Walkthrough (A:1239-1300) | The proof is unchanged. The step 2 eye check and the optional step 11 change (A7) |
| 34 | Risks (A:1317-1320, A:1323) | Updated in "Risk Areas (new)" |
| 35 | `check.mjs` (VX/src/drop) | A7 |

### A2. Mesh rules (replace the voxel rules, A:890-896) — rev 3.1: report 09 RB7 changes the batching sentence
- **Named exception** (Aiden, 2026-10-22): HYPE DROP is smooth and non-voxel. The Game Master records it in `T-Interactive/docs/decisions.md` and in `state.json` `decisions`; today's state.json does not list it.
- **MeshPart properties on every imported mesh:** Anchored; CanCollide, CanQuery and CanTouch false; CastShadow false; CollisionFidelity Box; RenderFidelity Automatic; DoubleSided false.
- **Materials:** at most one SurfaceAppearance per MeshPart (one material per mesh). Maps per class are in B3.
- **Neon contract.** A per-player recolour (glow) or anything that must bloom is a plain `Part`, Material Neon: `Bar1..3`, `Heads`, `DeckLights`, `GlowStrip`, `BackGlow`, `SpotLampL/R`, `WingLights`.
- **Beat brightness pulses** without a per-player colour (`StringBulbs`, `NeonArch`, `FestoonLights`, hologram `Figure`) may be untextured Neon MeshParts: no SurfaceAppearance, TextureID "".
- **Screens are flat `Part`s**, never MeshParts: `ScreenL/R`, `NamePlate`, `HeadlineScreen`. Each sits 0.05 stud in front of its frame mesh, with its SurfaceGui on Back (+Z).
- **Moving sub-pieces are separate named MeshParts:** ConeL/R (Size pulse), Ball (spin), JogL/R (spin), Head1..16 (tilt), Figure (scale pulse).
- **Batching.** Clone templates; never re-import a duplicate. Same MeshId plus same SurfaceAppearance means one instanced draw group. No per-booth SurfaceAppearance edits except the headphones' EmissiveTint (8 copies).
- **Orientation.** Every asset's front faces world +Z (the crowd side). Gear WorldPivot is its `Anchor_<id>`. The venue pivot is (cx, 4, −42).

### A3. Main boot asserts (replace A:260-261 and A:265; every other assert is unchanged) — rev 3.1: report 09 RB14 adds to item 4
Errors (our own build):
1. `Templates.Gear.<id>` exists with BasePart count ≤ `row.parts`. `Templates.Venues.<id>` has ≤ 6 BaseParts.
2. Every BasePart in Templates and `Assets.GearPreview` has the A2 property set. Every MeshPart has CollisionFidelity Box.
3. Every name in `Assets.Sockets[id]` exists as a descendant of that template, and of its GearPreview copy.
4. Neon contract: every listed Neon name is ClassName `Part`, Material Neon. Every screen name is ClassName `Part` with its SurfaceGui child (`PanelGui`, `JumboGui`, `PlateGui`, `HeadlineGui`).
5. Pulse parts (`Content.Venues.pulseParts`, `Figure`) are Material Neon, with no SurfaceAppearance and TextureID "".
6. Each venue's `GetBoundingBox` lies within x ±11.5, local y −0.5..18.5, local z −2.5..2.5.
7. Every `Assets.Animations` and `Assets.Images` value is "" or matches `^rbxassetid://%d+$`.
8. Every `Content.Anims` row names an existing `Assets.Animations` key and has `beatsPerLoop` ≥ 1.
9. Kept: `Content.Rivals` pixels are 12 × 12 with known letters (now the fallback).

Warnings (the game degrades to stand-ins):
10. A rival `rigKey` has no `Assets.Rigs[rigKey]` with AnimationController plus Animator. The pixel portrait shows.
11. `Assets.Crowd.FanRig_<v>` or `FanPose_<v>` is missing. That tier is skipped.
12. An Animation id is "". The fallback motion plays.

### A4. Script modifications (TYPE B; "CURRENTLY" means revision 2's spec, since nothing is built)
| Script | CURRENTLY | CHANGE | READS | EDGE CASES |
|---|---|---|---|---|
| Main | Asserts A:256-265 | A3; DevHooks `AssetAudit` | Assets, Content, Templates | A rig that has not been imported warns, never errors |
| StageService | A:393-413 | `placeAtDeck`: clone `Assets.Accessories.DJHeadphones` and call `Humanoid:AddAccessory` (pcall; re-added on CharacterAdded). `applyGear`: after the clone, wire `LightCone1..5`.Attachment1 to `AnchorRoot.ConeTarget1..5` and `LaserBeam1..6`.Attachment1 to `LaserTarget1..6`. `setFans`: visible fan means `Impostor` Decal Transparency 0, and Part Transparency 0 while the Decal Texture is "" (stand-in), else 1; hidden means both 1. `applyVenue`: `CrowdField.Row<k>.Strip` Transparency 0 for k ≤ `crowdRows`. `clear`: remove the headphones; rows go to the Garage (0) | Assets, Content.Venues | An avatar that rejects the accessory skips it silently. Sole-writer rules are unchanged |
| StageFx | A:515-554 | Per-gear drivers (E1); venue `pulseParts`; RivalView (D5); CableTop cables (Q11); RM table (E6); flash governor (E7); `Fx.PopperBurst` on every drop; SkyRig head tilt; DJ clip cues through AnimSync, with the nod and PlayEmote as fallback | Balance.Fx, Content, Assets | A missing socket name skips that effect and never throws |
| CrowdFx | A:556-558 | 3-tier LOD (D1, D2) | Balance.Crowd, Assets.Crowd | No rigs means mid, then impostor; WideShot means all impostor |
| AnimSync (new) | — | E2: `bind`, `playLoop`, `cue`, `onBpm`, `step` (RenderStepped) | ClientState, Balance.Anim, Content.Anims, Assets | A "" id or a failed `LoadAnimation` returns nil, and the caller falls back |
| HoloShop | A:560-570 | Hologram material (A1 #11); float bob | Balance.Fx | A TextureID write that fails falls back to Neon |
| Hud | A:572-577 | `YouTag`; GoalChip ViewportFrame icon | — | YouTag shows only while CameraRig is on WideShot |
| DropClient | A:474-476 | Boot order: ClientState, Sfx, MusicSync, **AnimSync**, CameraRig, CrowdFx, StageFx, HoloShop, Hud, Panels, Notify, BeatInput. Preload your own booth's templates first (`Perf.PreloadOwnFirst`) | — | — |
| Assets (new) | — | Manifest (A6) | — | — |

### A5. New Balance and Content rows
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Crowd.NearRigsLow / NearRigsMid / NearRigsHigh | number | 6 / 12 / 24 | CrowdFx | skeletal rig cap per quality (B2) |
| Crowd.MidPoolLow / MidPoolMid / MidPoolHigh | number | 18 / 30 / 36 | CrowdFx | rigid pool cap |
| Crowd.MidBoothRadius | number | 1 | CrowdFx | booths each side of yours that get rigid fans |
| Crowd.NearMaxDistance | number | 40 | CrowdFx | studs from the camera (your pit is 16-26) |
| Crowd.ReassignBeats | number | 4 | CrowdFx | LOD swaps only on bar lines (no popping mid-bar) |
| Crowd.BobStuds / JumpStuds / RowBobStuds / TiltDegrees | number | 0.35 / 1.2 / 0.25 / 12 | CrowdFx | rigid, impostor and field motion |
| Anim.MinSpeed / MaxSpeed | number | 0.6 / 1.6 | AnimSync | clips never look sped up or dragged |
| Anim.ResyncBeats / ResyncToleranceBeats / FadeSeconds / RmWeight | number | 4 / 0.1 / 0.15 / 0.5 | AnimSync | phase lock, cross-fades, Reduced Motion |
| Fx.EmissivePulseMax / EmissivePulseMaxRm | number | 1.5 / 1.15 | StageFx | photosensitivity amplitude cap (E7) |
| Fx.HologramMaterial / HologramFallbackTransparency | string / number | "ForceField" / 0.7 | HoloShop | the pilot picks the material |
| Fx.HoloFloatStuds | number | 0.3 | HoloShop | the board's float bob (Motion.Float) |
| Fx.LaserSweepStuds / SkyHeadTiltDegrees | number | 6 / 25 | StageFx | sweep amplitude (rate ≤ `Fx.MaxSweepHz`) |
| Fx.MirrorBallRps / JogRps | number | 0.15 / 0.55 | StageFx | spin speeds (×0.5 under Reduced Motion) |
| Fx.PopperBurst | number | 12 | StageFx | drop confetti that does not need gear (Q10) |
| Stage.CableTopMinY / CableRiseStuds | number | 37 / 14 | StageFx | cable top point (Q11) |
| Motion.BeatHalveFromBpm (renamed) | number | 150 | StageFx, CrowdFx, AnimSync, Hud | halve at bpm ≥ 150 |
| Perf.PreloadOwnFirst | boolean | true | DropClient | your own booth loads before the others |

Content additions:
- **`Content.Venues`** adds `crowdRows`, `pulseParts` and `crowdBedMult`:

  | id | crowdRows | pulseParts | crowdBedMult |
  |---|---|---|---|
  | garage | 0 | {"StringBulbs"} | 0.6 |
  | club | 1 | {"NeonArch", "BackGlow"} | 0.8 |
  | festival | 2 | {"FestoonLights"} | 1 |
  | stadium | 3 | {"SpotLampL", "SpotLampR"} | 1.2 |
  | space | 4 | {} (Fx_Stars twinkle) | 1.2 |

- **`Content.Rivals[1]`** adds `rigKey = "Volt"` and `clips = {intro = "Rival_Wave", loop = "Rival_Groove", win = "Rival_Bow", lose = "Rival_Wave"}`.
- **`Content.Anims`** is in E3.

### A6. The Assets manifest (`ReplicatedStorage.Shared.Config.Assets`, ModuleScript, frozen) — rev 3.1: report 09 RB13 fills Sockets
```lua
--!strict
local Assets = {
  Animations = { Crowd_Groove = "", Crowd_Dance = "", Crowd_Cheer = "", Crowd_FistPump = "", Crowd_Jump = "",
    Rival_Groove = "", Rival_Wave = "", Rival_Bow = "", DJ_Groove = "", DJ_ArmsUp = "", DJ_Point = "", DJ_Hush = "" },
  Images = { ImpostorA_Sway = "", ImpostorB_Sway = "", ImpostorC_Sway = "", ImpostorD_Sway = "",
    ImpostorA_Up = "", ImpostorB_Up = "", ImpostorC_Up = "", ImpostorD_Up = "" },
  Sockets = { --[[ gear/venue id -> required descendant names, from section C ]] },
  NeonParts = { "Bar1", "Bar2", "Bar3", "Heads", "DeckLights", "GlowStrip", "BackGlow", "SpotLampL", "SpotLampR", "WingLights" },
}
```
- Every id is a full `"rbxassetid://<n>"` string literal, so Foreman C3 sees it and it must be in `content/assets.json` `verified`. Never build the string at runtime: that hides the id from C3.
- "" means "not yet": the stand-in or fallback runs.
- **Never name a field `assetId` with a 0.** content-lint C1 matches `\w*assetId\w* = 0` and raises HIGH.

### A7. Checks: `check.mjs`, the new mesh gate, Test 7, playtester and computer-player
- **`check.mjs` (VX/src/drop).** Change its `ARCH` constant to `T-Interactive/games/drop/reports/03-roblox-architect-rev2.md` (byte-identical revision 2), so it keeps validating the voxel stand-ins while `architecture.md` moves on. Its role is now the stand-in checker only.
  - world-builder builds stand-ins from the unchanged JSON and applies revision 3 names in Studio.
  - sparks is built in parts mode, so its 4 boxes become `Base1..Base4`.
  - hologram gets a stand-in `Projector` Part 4×0.5×4 #2A1C4A.
- **New mesh gate:** `T-Interactive/shared-assets/meshy/tools/glbcheck.py` (Python plus Pillow; Pillow is already used by `render_iso.py`). It reads the GLB JSON and binary chunks and checks each asset against its row in `T-Interactive/games/drop/art/meshy/meshes.json`:
  - triangles per mesh and in total;
  - material count;
  - every embedded image size;
  - skin joint count;
  - POSITION bounds against the envelope;
  - the albedo luma rules (G4);
  - emissive coverage.

  It exits 1 on any miss and writes `art/meshy/reports/<id>.json`. A companion `glbshrink.py` downscales the embedded textures to the class caps and renames a bone called "root" (Roblox rejects it).
- **Playtester Test 7** (replaces A:1201). `DevHooks Showcase(true)`, then:
  1. BaseParts under `Workspace.Map`, Server plus Client, ≤ 900.
  2. `DevHooks AssetAudit()` returns "ok".
  3. On an effects-Low client: enabled lights ≤ `Fx.MaxLightsLow`; near-rig models ≤ `Crowd.NearRigsLow`; Animators with playing tracks ≤ `Crowd.NearRigsLow` + 2 (your DJ and VOLT).
  4. Client `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)` ≤ 160, and `GraphicsMeshParts` ≤ 60 (first guesses, tuned after the pilot).
  5. Client mean RenderStepped dt over 600 frames in WideShot at effects Low, as a Studio proxy only: ≤ 16.7 ms on the dev PC.
  6. Render overlay (Shift+F2 render stats or MicroProfiler Ctrl+F6), read by a human and saved with `tools/capture.ps1`: triangles ≤ 380k in WideShot and draw calls ≤ 600.
  7. Every mesh in the place has a PASS report in `art/meshy/reports/`.

  Test 4 (LightFloor) is unchanged, plus the readability captures (G5).
- **computer-player.**
  - Proof and steps 1-10 are unchanged. Step 7 and step 9 still expect 4 BaseParts for `lightbars`.
  - Step 2's eye check adds: "gear meshes, crowd fans and the DJ's headphones are distinguishable from the floor and backdrop."
  - **New optional step 11** (in the boss track of step 10). Client read: `HeadlineScreen.HeadlineGui.RivalPanel.RivalView.WorldModel` holds a Model whose Animator has ≥ 1 playing track; or, when `rigKey` assets are missing, `RivalPanel.PixelGrid.Visible == true`. Report only.

### A8. TYPE B sections
- **Connection Point:** none. This revision adds no area.
- **Progression Arc** (the art escalation per venue):

  | Venue | What the art adds |
  |---|---|
  | Garage | Roller door, bulbs, 4 rigged friends |
  | Club | Neon arch, a crowd field row |
  | Festival | Scaffold, flags, 2 rows |
  | Stadium | Lamp heads, 3 rows, stadium roar |
  | Space | Chrome portal, ringed planet, twinkling stars, 4 rows |

  Gear is kept throughout, so every venue only gets louder.

---

## B. PERFORMANCE BUDGET

### B1. Device tiers and FPS targets (first guesses, measured)
| Tier (`ClientState.quality()`) | Baseline device class | Booth view | WideShot (8 s headline) | Memory |
|---|---|---|---|---|
| Low (SavedQualityLevel ≤ 3) | 2 GB RAM Android, Adreno 610 / Mali-G52 class (Galaxy A12/A13, Redmi 9A/10A), 720p | ≥ 30 FPS (p95 frame ≤ 40 ms) | ≥ 25 FPS | client total ≤ 1.0 GB (Roblox staff: < 1.3 GB for 2 GB phones) |
| Mid | 4 GB; Apple A12-A13 (iPhone XR/11), Galaxy A5x | ≥ 45 | ≥ 30 | ≤ 1.3 GB |
| High (≥ 8) | PC GTX 1050 class; iPhone 13+ | 60 | 60 | — |

Join target: your own booth (deck, gear, backdrop) fully textured ≤ 15 s after spawn on Wi-Fi. `Perf.PreloadOwnFirst` runs `ContentProvider:PreloadAsync` on your booth's templates, then your venue, then the rest.

### B2. Scene budgets (StreamingEnabled false, A:868)
| Budget | WideShot worst (High, Showcase, headline) | Booth view worst (High, Showcase, boss plus Taste) | Low booth view |
|---|---|---|---|
| Gear (8 × ≤ 20,000 tris) | 160,000 | 3 booths in frustum: 60,000 | 60,000 |
| Venues (8 × ≤ 8,000) | 64,000 | 24,000 | 24,000 |
| Booth decks (8 × 2,000) | 16,000 | 6,000 | 6,000 |
| Arena plus wings | 16,600 | 8,000 | 8,000 |
| Crowd | impostors only, about 500 | near 24 × 2,000 + mid 30 × 1,000 = 78,000 | 6 × 2,000 + 18 × 1,000 = 30,000 |
| VOLT (ViewportFrame) | 0 (no WideShot in a boss row, A:509) | 6,000 | 6,000 |
| Holograms (Taste ≤ 20,000 once; next gear ≤ 3,000) | 3,000 | 23,000 | 23,000 |
| Headphones (8 × 800) | 6,400 | 2,400 | 2,400 |
| Player avatars (not ours to control; assumed 12,000 each) | 96,000 | 36,000 | 36,000 |
| **Triangles total** | **≈ 362,500 (budget 380,000)** | **≈ 243,400 (budget 250,000)** | **≈ 195,400** |
| Draw calls (instanced groups + Neon parts + emitters + beams + SurfaceGuis + avatar parts) | ≤ 600 | ≤ 450 | ≤ 300 (other booths' emitters and beams are off on Low, A:551) |
| Animated rigs (Animator) | own DJ + others' replicated DJs (8) | 24 crowd + VOLT + 8 DJs | 6 crowd + VOLT + 8 DJs |
| Skinned bones | — | ≤ 25 rigs × ≤ 30 bones = 750 | ≤ 210 |
| Particles, lights | Unchanged from revision 2 (A:1220-1237): ≤ 40 per burst; ≤ 60 / 24 / 10 lights; + `Fx_Stars` ≤ 20 live per Space booth (own booth only on Low) | | |
| Unique PBR texture sets | ≤ 40 (planned 36) plus ≤ 16 single images | | |
| Texture memory | GraphicsTexture ≤ 160 MB (Studio read; uncompressed-ish estimate about 160 MB worst; devices compress to roughly 1/3) | | |

### B3. Per-asset-class caps — rev 3.1: report 09 RB8 replaces the gear and deck rows
| Class | Tris per mesh | ColorMap | NormalMap | RoughnessMap | MetalnessMap | Emissive mask | Notes |
|---|---|---|---|---|---|---|---|
| Gear piece | per C1 (300-2,000); ≤ 20,000 per booth | 512 | 512 | 256 | 256, metal only | 256, lamps and LEDs only (≤ 15% of texels) | no 2048 anywhere |
| DeckBody, JogL/R, Headphones | 1,500 / 200 / 800 | 512 (256 headphones, jogs) | 512 / 256 | 256 | metal only | DeckBody, headphones | |
| Venue shell | ≤ 5,000 | 1024 | 512 | 256 | metal only | no | ≤ 8,000 per venue in total |
| Venue prop | ≤ 1,500 | 512 | 512 | 256 | metal only | Planet bands | |
| Untextured Neon mesh | ≤ 2,000 | — | — | — | — | — (Neon material) | |
| Arena prop (barricade, sky head) | 300 | 512 / 256 | 256 | 256 | yes | sky head lens | |
| Wing tower | 2,000 | 512 | 512 | 256 | no | no | |
| Crowd near rig (skinned) | 2,000; ≤ 30 bones; ≤ 4 influences per vertex | 512 per outfit | 512 shared | 256 shared | no | no | |
| Crowd mid (rigid) | 1,000 | 256 per outfit | 256 shared | no | no | no | |
| Impostor card | 2 (Decal) | 256×512 alpha PNG | — | — | — | — | |
| VOLT and guest rivals | 6,000; ≤ 30 bones | 1024 | 1024 | 512 | 512 | 512 | one at a time |
| Lattice and crowd strips | Texture on a Part | 512² / 1024×256 alpha | — | — | — | — | |

### B4. How each budget is measured
| Budget | Offline (at import) | In Studio |
|---|---|---|
| Tris per mesh, materials, texture sizes, bones, bounds, luma | `glbcheck.py` on the processed GLB (scripts cannot read triangles, GP199:33) | — |
| Sockets, flags, Neon contract, part counts, footprint | — | `DevHooks AssetAudit()` (Server) |
| Triangles and draw calls on screen | Sum of caps (B2) | Shift+F2 render stats or MicroProfiler, human-read and captured with `tools/capture.ps1` (the pilot confirms the overlay labels) |
| Texture and mesh memory | Sum of caps | Client `Stats:GetMemoryUsageMbForTag` (GraphicsTexture, GraphicsMeshParts, GraphicsParticles); the pilot confirms it is readable from `execute_luau` Client |
| Rigs and tracks | — | Client: count of `Animator:GetPlayingAnimationTracks()` |
| FPS | — | Studio proxy (A7 Test 7.5). On a device: Roblox Settings > Performance Stats on Aiden's phone (live_publish precondition) |

### B5. Part count (replaces A:1204-1217)
| Zone or agent | Parts | Notes |
|---|---|---|
| Arena | 64 | Floor 1, StageDeck 1, Barricade segments 25, Truss0..8 9, TopBeam 4, HeadlineScreen 1, HeadlineFrame 4, SkyRigBody 1, Head1..16 16, WideShot 1, SpawnLocation 1 |
| Wings | 4 | 2 × (Tower, WingLights) |
| Booths, static | 296 | 8 × 37: DeckBody, JogL, JogR, DeckLights, NamePlate, GlowStrip, DeckSpot, CameraPoint, AnchorRoot (9), Backdrop ≤ 6, Fan cards 18, CrowdField rows 4 |
| Gear, runtime worst case | 248 | 8 × 31 (C1) |
| Client-local in ClientFx | 119 | Taste 31, hologram ≤ 4, near rigs 24 × ≤ 2 = 48, mid pool 36 |
| Reserve | 169 | |

Worst case under `Workspace.Map`: 612 server + 119 client = 731 of 900; the hard limit is 3,000. Parts no longer measure cost; B2 does.

---

## C. ASSET SPEC SHEET ("socket spec")

### C0. Rules for every row — rev 3.1: report 09 RB1 changes the pivot rule
- **Meshy routes** (credits are first guesses from report 05's price list):
  - **R1:** `meshy_image_to_image` (input: the voxel render `renders/drop/<id>.png` as the shape reference, plus the G2 prompt; 2 candidates), then `meshy_image_to_3d` with model `meshy-t2.5`, `model_type: smart-topology`, `target_polycount` = cap, `should_texture`, `enable_pbr`, 2K, `remove_lighting`, `target_formats ["glb"]`, `moderation: true`. Then a `meshy_retexture` with `image_style_url` = the style reference, only if G4 fails. About 40 credits per asset; 30 for a small one-concept piece.
  - **R2:** front concept (`text_to_image`, 2-3 candidates), a back view (`image_to_image`), then `meshy_multi_image_to_3d` with `meshy-7.1`, PBR 2K, `pose_mode: a-pose`; then `meshy_remesh` to the cap, `meshy_rig`, and `meshy_animate` one action per request (Roblox imports one track per file).
  - **R3:** R1 with `should_texture: false` (t2.5 mesh only, 5), used as an untextured Neon MeshPart. About 15 credits.
  - **R4:** `meshy_text_to_image` used as a flat image (Texture or Decal). 12 credits.
  - **P:** Roblox Parts, with `generate_material` MaterialVariants where named. 0 credits.
- If t2.5 rejects `enable_pbr`, add a 10-credit PBR retexture. That is accounted for in the Phase 5 reserve.
- **Every gear template:**
  - root Model named `<id>`; PrimaryPart is the first part listed; WorldPivot is `Anchor_<id>`;
  - A2 properties;
  - an identical copy at `ReplicatedStorage.Assets.GearPreview.<id>`;
  - at least one `CableTop` Attachment at the top centre of each listed part that carries one (StageFx draws one cable Beam per `CableTop`).
- Emitters, lights and sounds are created by world-builder inside the template, under the named Attachments, as in revision 2 (A:913-923).

### C1. Gear (11) — superseded by revision 3.1 (`09-roblox-architect-rev3.1-fit.md` RB2, as built and measured)
| id | Route | Meshes (tri cap each) | Textures | Parts (names: role) | Required children | WorldPivot and envelope (studs, local) | Anim | Credits |
|---|---|---|---|---|---|---|---|---|
| lightbars | R1 | Mount 1,800 | C512 N512 R256 M256 E256 | Mount (truss bar with 3 lamp housings); Bar1..3 (Neon Part 4×0.5×0.5, recolour, in the housing lens slots at x −6/0/6, y −1, z +0.75) | Mount: Attachments `Cone1..5` (x −8..8 step 4, y −1), `CableTop`; Beams `LightCone1..5` (Fx.LightCones style), Attachment1 wired by StageService to `AnchorRoot.ConeTarget1..5`, Enabled by tier | Anchor_lightbars (cx, 34, −43); 16.5×1.5×1.5, hangs y −1.5..0 | code: bar chase | 40 |
| haze | R1 | HazeUnit 600 (×2, one MeshId) | C512 N512 R256 | HazeL, HazeR at x ±6 | each: Attachment `Nozzle` (front) with ParticleEmitter `Fx_Haze` (A:914), `CableTop`; Sound `FogHiss` in HazeL | Anchor_haze (cx, 4, −19.25); each 2.5×2×2, base y 0 | — | 40 |
| speakers | R1 (pilot) | Stack 1,200 (×2); Cone 300 (×2) | Stack C512 N512 R256; Cone C256 N256 R256 M256 | StackL/StackR at x ±9 (recess for the cone); ConeL/ConeR (driver, Size pulse) at the stack front z +2.05, y 5 | each cone: Attachment `Fx_Ripple` with a ParticleEmitter (cyan ring, Enabled false); `SpeakerHum` in StackL; `CableTop` on each stack | Anchor_speakers (cx, 4, −21); stack 4.5×8.5×4.5 | code: cone pulse | 52 (pilot) |
| confetti | R1 | Cannon 600 (×2) | C512 N512 R256 | CannonL/CannonR at x ±3.5 (confetti blower, not a barrel) | each: muzzle Attachment `Fx_Confetti` + emitter (A:916), `CableTop` | Anchor_confetti (cx, 4, −19); each 1.5×3×1.5 | — | 40 |
| lasers | R1 | Body 2,000 | C512 N512 R256 M256 E256 | Body; Heads (Neon Part 5×0.5×0.5, #2EF2FF, front aperture row) | Heads: Attachments `Beam1..6`; Beams `LaserBeam1..6` (A:917), Attachment1 wired to `LaserTarget1..6`; Body: SpotLight `LaserSpot`, `CableTop` | Anchor_lasers (cx, 30, −41); 6.5×2.5×3.5 | code: target sweep | 40 |
| ledpanels | R1 | LedFrame 800 (×2) | C512 N512 R256 | FrameL/FrameR at x ±7; ScreenL/ScreenR (Part 4×8×0.5, #0B0716) | **each** Screen: SurfaceGui `PanelGui` (Face Back, LightInfluence 0, Brightness 1.2), `Bar01..12`; `CableTop` on each frame | Anchor_ledpanels (cx, 4, −36); frame 4.5×8.5×1.2 | code: equaliser | 40 |
| mirrorball | R1 | Ball 1,200 | C512 N512 R256 M256 | Ball (spins about Y); Chain (P: Part Cylinder 0.4 × 6.5, metal MaterialVariant) | Ball: PointLight `BallLight`, Attachment `Fx_Sparkle` + emitter; `CableTop` at the chain top | Anchor_mirrorball (cx, 28, −45) = ball centre; ball 3×3×3; chain y +1.5..+8 | code: spin | 40 |
| sparks | R1 | SparkBase 400 (×4) | C256 N256 R256 | Base1..Base4 at x −9, −1.5, 1.5, 9 (spark machines, not guns) | each: Attachment `Fx_Spark` + emitter (A:919), `CableTop` | Anchor_sparks (cx, 4, −18.5); each 1.5×1.5×1.5 | — | 40 |
| fireworks | R1 | Rack 1,800 | C512 N512 R256 | Rack | 3 Attachments `Fx_Shell` + emitters at the tube mouths; `CableTop` | Anchor_fireworks (cx, 38, −45); 8.5×2.5×2.5 | — | 40 |
| jumbotrons | R1 | JumboFrame 800 (×2) | C512 N512 R256 | FrameL/FrameR at x ±9.5; ScreenL/ScreenR (Part 4×7×0.5) | **each** Screen: SurfaceGui `JumboGui` (DisplayName, Combo, Headshot ImageLabel); `CableTop` on each frame | Anchor_jumbotrons (cx, 22, −43.5); frame 4.5×7.5×1.2 | — | 40 |
| hologram | R3 + R1 | Figure 1,900 (untextured); Projector 600 | Projector C256 N256 R256 E256 | Figure (Neon MeshPart #2EF2FF, Transparency 0.35, friendly DJ arms up); Projector (disc 4×0.5×4) | `CableTop` on Figure | Anchor_hologram (cx, 4, −33); figure 6×10×2 standing on the projector | code: scale pulse | 45 |

Subtotal: 31 parts per booth; ≤ 19,700 tris per booth; 12 textured sets; about 457 credits (52 of them in the pilot).

### C2. Venues (5): `ServerStorage.Templates.Venues.<id>` — rev 3.1: report 09 RB12 adds a facade rule
- WorldPivot (cx, 4, −42); local footprint x ±11, y 0..18, z ±2; ≤ 6 BaseParts; ≤ 8,000 tris; attribute `VenueId`.
- Each shell concept is generated at a 22:18 front aspect, scaled uniformly to 22 wide in socketing, and depth-squashed to 4 at most (a facade).

| id | Shell (route, tris) | Hero props | Neon and lights | Parts | Tris | Credits |
|---|---|---|---|---|---|---|
| garage | Shell R1 4,000 (roller door, toolboard, shelves; C1024 N512 R256) | Props R1 1,500 (folding table with two small speakers, at (−6, 0, +1)) | StringBulbs R3 400 Neon #FFD34D at y 11..13, with PointLight `BulbLight` (A:934) | 3 | 5,900 | 95 |
| club | Shell R1 5,000 (walls with built-in speaker columns) | — | NeonArch R3 800 Neon #FF3DA8; BackGlow Neon Part 20×0.5×0.5 #8A5CFF; FloorTiles P (Part 22×0.2×4, `generate_material` "glossy black-violet dance tiles") | 4 | 5,850 | 55 |
| festival | Shell R1 5,000 (scaffold wing with fabric flats) | Flags R1 1,000 (bunting) | FestoonLights R3 600 Neon #FFD34D | 3 | 6,600 | 95 |
| stadium | Shell R1 5,000 (steel frame with a banner panel) | LampHousings R1 1,000 (pair) | SpotLampL/R (Neon Parts, lenses) + 2 SpotLights (A:937) | 4 | 6,050 | 80 |
| space | ChromeArch R1 4,000 (chrome portal; C1024 N512 R256 M256) | Planet R1 1,500 (ringed, emissive bands E256) | Stars (P: Part Transparency 1 + ParticleEmitter `Fx_Stars`: sparkles texture, #2EF2FF, Speed 0, Lifetime 10, Rate 2, LightEmission 1) | 3 | 5,500 | 80 |

`Assets.Sockets` for venues: garage {StringBulbs, BulbLight}; club {NeonArch, BackGlow}; festival {FestoonLights}; stadium {SpotLampL, SpotLampR}; space {Stars, Fx_Stars}. Subtotal about 405 credits.

### C3. Arena and Wings (`Workspace.Map.Arena`, `.Wings`; positions as revision 2 unless stated)
| Instance | Route | Spec | Moves | Credits |
|---|---|---|---|---|
| Floor, StageDeck | P | A:954-955; MaterialVariants `StageFloor` ("dark glossy stage floor") and `StageDecking` (generate_material). Colours unchanged | — | 0 |
| Barricade.Segment1..25 | R1 300 tris (C512 N256 R256 M256) | 8×3×1 crowd barrier at x −96 + 8(k−1), y 1.5, z −16.5 | — | 40 |
| Trusses.Truss0..8 | P + R4 | Part 2×32×2 at (−96 + 24j, 20, −45), Transparency 1, 4 Textures `Lattice` (Front/Back/Left/Right, StudsPerTile 2×2; image TrussLattice 512² alpha) | — | 12 |
| TopBeam1..4 | P | Parts 49×2×2 together at (0, 37, −45), same Lattice textures | — | 0 |
| HeadlineScreen | P | Unchanged (A:959-963); `HeadlineGui` gains `BurstLayer` (Frame + UIStroke ring for HeadlineBurst) and `RivalPanel.RivalView` (D5) | — | 0 |
| HeadlineFrame Top/Bottom/Left/Right | P | 194×1×1.2 at y 34.5 and 9.5; 1×26×1.2 at x ±96.5; z −47.5; MaterialVariant `FrameMetal` (brushed dark metal), #4A4066 | — | 0 |
| SkyRigBody | P | Part 192×1×2 at (0, 38.5, −45), Lattice; the 2 SkyRig SpotLights are unchanged (A:943) | — | 0 |
| SkyRig.Head1..16 | R1 300 (C256 N256 R256 M256 E256 lens) | Moving-head fixtures 1.5×2×1.5 at x = −90 + 12(n−1), y 35.75, z −43.75; Attachment `Sky` at the lens; Beams `SkyBeam1..16` to `Floor.SkyTarget1..16` (A:965), Enabled false | tilt ≤ `Fx.SkyHeadTiltDegrees` on headlines | 40 |
| WingL/WingR.Tower | R1 2,000 (C512 N512 R256) | Line-array speaker tower 8×24×8 at (±108, 12, −30); WingR is a clone rotated 180° | — | 40 |
| WingL/WingR.WingLights | P | Neon Part on the tower face + PointLight (A:974) | pulse, gold on headline | 0 |
| Crowd strips | R4 | 2 images, 1024×256 alpha silhouette strips (`CrowdStrip1/2`) for the CrowdField rows | — | 12 |

Arena tris ≈ 16,600. About 144 credits.

### C4. Booth shell (×8; positions from A:999-1030 unless stated) — rev 3.1: report 09 RB3 replaces the DJDeck rows
| Instance | Route | Spec | Moves | Credits |
|---|---|---|---|---|
| DJDeck.DeckBody | R1 1,500 (C512 N512 R256 M256 E256 mixer LEDs) | DJ console (mixer plus two decks), x cx−4..cx+4, y 4..8, z −26..−23; jog recesses at x ∓2.5 | — | 40 |
| DJDeck.JogL / JogR | R1 small, 200 (C256 N256 R256 M256) | Platter 2×0.2×2 at (cx ∓ 2.5, 8.1, −25) | spin `Fx.JogRps` | 30 |
| DJDeck.DeckLights, NamePlate, GlowStrip, DeckSpot, CameraPoint | P | Unchanged (A:1000-1004) | — | 0 |
| AnchorRoot | P | Unchanged, plus Attachments `ConeTarget1..5` at (cx − 8 + 4n, 0.5, −10), n = 0..4 | client moves LaserTarget1..6 (Q7) | 0 |
| CrowdPit.Fan01..18 | P + image | Card Part 2×4.5×0.1, Transparency 1 (0 while it is a stand-in), Decal `Impostor` Face Back, Texture `Assets.Images.Impostor<v>_Sway`; positions as A:1028-1029; base y 0; tag CrowdFan; attributes BoothIndex, FanIndex, Variant "A".."D" (cycling). Stand-in: Color = variant shirt hex | BulkMoveTo bob (client) | — |
| CrowdField.Row1..4 | P + R4 | Part 22 × (4.5 + 0.5k) × 0.1, Transparency 1, Texture `Strip` Face Back (CrowdStrip1/2 alternating, StudsPerTileU 8), at z −2, 6, 14, 22, base y 0.5(k−1); tag CrowdField; attribute Row = k; Strip Transparency 1 until the venue's `crowdRows` ≥ k | row bob (client) | — |

### C5. Characters and accessories — rev 3.1: report 09 RB6 replaces the headphones row
| Asset | Route | Spec | Clips | Credits |
|---|---|---|---|---|
| `Assets.Crowd.FanRig_A..D` | R2 (pilot: A) | Friendly all-ages fan, stylized proportions, 4.5 studs, feet at y 0, faces −Z (the camera sees the back, so the back view concept is mandatory). Remesh 2,000; rig ≤ 30 bones. Model: `Root` (Part, Transparency 1, Anchored) + skinned MeshPart `Body` + AnimationController + Animator. Outfits B-D: `meshy_retexture` with `enable_original_uv`, maps applied as SurfaceAppearance on the same mesh | library (E3) | 64 (pilot) + 30 outfits + 18 clips |
| `Assets.Crowd.FanPose_A..D` | R1 | Rigid figure in the "fist pump, one arm up" pose, back view first; 1,000 tris; C256 N256; 3 retextures | — | 51 |
| Impostor images (8) | Studio bake | Each FanPose and a FanRig frame in the `Crowd_Cheer` pose, posed in Studio against a #00FF00 Part, captured with `tools/capture.ps1` from behind with a long lens, then chroma-keyed and cropped with Pillow to 256×512 alpha. Fallback: Pillow-drawn rim-lit silhouettes | — | 0 |
| `Assets.Rigs.Volt` | R2 | Friendly chrome robot DJ, gold lightning-bolt quiff, cyan glint visor, magenta grin (A:716); remesh 6,000; rig; C1024 N1024 R512 M512 E512 (visor, grin, bolt) | library (Rival_*) | concept 18 (pilot) + 76 + 15 if clip reuse fails |
| `Assets.Accessories.DJHeadphones` | R1 | 800 tris, C256 N256 R256 E256 (cup rings; EmissiveTint = the owner's glow, set once on attach); Accessory + Handle MeshPart + Attachment `HatAttachment` | — | 40 |
| DJ R15 clips (4) | Code-authored | KeyframeSequences built by luau-scripter via `execute_luau` in `ServerStorage.AnimSaves`, R15 joint poses (E3) | DJ_* | 0 |

---

## D. CHARACTERS AND CROWD

### D1. Crowd tiers at the worst case (144 visible fan slots)
| Tier | What | Where | Cap per quality (Low / Mid / High) | Motion | Draw cost |
|---|---|---|---|---|---|
| Near | `FanRig_<v>` clone (skinned, AnimationController + Animator) in `Booth<i>.ClientFx` | Visible slots within `Crowd.NearMaxDistance`, your booth first | 6 / 12 / 24 | Beat-locked library clips (E3) | Not assumed instanced; capped |
| Mid | `FanPose_<v>` clone (rigid MeshPart) | Next visible slots in your booth ± `Crowd.MidBoothRadius` | 18 / 30 / 36 | BulkMoveTo: beat bob `Crowd.BobStuds`, hands-up tilt `Crowd.TiltDegrees`, drop jump `Crowd.JumpStuds` | Instanced per outfit (4 groups) |
| Impostor | The server's card Part (Decal) | Every other visible slot, and **every** slot while the camera is on WideShot or Lineup | all | BulkMoveTo bob and jump; Decal swaps `_Sway` to `_Up` for hands-up moments (≤ 1 swap per beat) | 8 images |
| Field | CrowdField rows | WideShot, and the Moving Day pull-back (invisible from CameraPoint: the rows sit below the lower view edge) | 0-4 rows by venue | Row bob `Crowd.RowBobStuds`, alternate phase | 2 images |

### D2. LOD assignment (CrowdFx)
- Reassign only on bar lines (`Crowd.ReassignBeats`) and on a camera mode change. Hysteresis: a slot keeps its tier unless it falls out of its rank by more than 2.
- The near or mid clone takes the card's CFrame. The card is hidden locally (`Impostor.LocalTransparencyModifier = 1`; Part `LocalTransparencyModifier = 1` for stand-ins).
- Parked clones go to a pool (Parent nil), never destroyed per bar.
- A missing rig or pose asset skips that tier silently.

### D3. Outfits and variants
- A, B, C, D = shirt accents AuraMagenta, LaserCyan, Ultraviolet, PerfectGold (shirt albedo luma ≥ 0.30, so they read from behind in the dark).
- Skin tones alternate light (#E8B98F) on A and D and deep (#A86B44) on B and C. Hair colour varies per retexture; geometry is shared.
- All-ages clothing; no logos, text, drinks or bottles.

### D4. How the venue crowd promises are shown
| Venue (label) | Pit (FansVisible: pitBase, up to 18) | Field rows | Audio | Where you see it |
|---|---|---|---|---|
| Garage ("4 friends") | 4 rigged friends, all near tier | 0 | CrowdBed × 0.6 | Booth view |
| Club ("60") | 8+ | 1 (about 20 more silhouettes) | × 0.8 | Moving Day pull-back, WideShot |
| Festival ("2,000") | 12+ | 2 | × 1 | same, plus flags in the backdrop |
| Stadium ("40,000") | 15+ | 3 | × 1.2, plus StadiumRoar layered on HeadlineHit | same |
| Space ("Everyone") | 18 | 4 | × 1.2 | same, plus Stars |

`crowdBedMult` scales `Audio.CrowdBedVolume` by your own venue (client-local). The labels stay promises of scale, never counts.

### D5. DJ VOLT
- **Where.** VOLT becomes a 3D rigged model shown **on the LED wall**, not on the stage floor. Two reasons:
  - The booth cameras never see above y about 36 at the wall (A:1004 framing).
  - Boss rows skip the WideShot (A:509).
- **How it is built** (StageFx, client):
  - It builds `HeadlineGui.RivalPanel.RivalView` (ViewportFrame, Size 1,1, BackgroundTransparency 1, Ambient #8A7CB0, LightColor #F2EEFF, LightDirection (−0.3, −1, −0.6)).
  - It adds a `WorldModel` and a `Camera` framing VOLT from the waist up.
  - It clones `Assets.Rigs[row.rigKey]` into the WorldModel, so the Animator works inside the ViewportFrame.
- **Clips and timing.**
  - Intro (in the boss gap, Motion.Settle slide replaced by a fade-in): `clips.intro`.
  - During the track: `clips.loop`, beat-locked and half-time at 150.
  - Player wins: `clips.win` (bow). Player loses: `clips.lose` (wave).
- **Fallback.** The 144-frame pixel portrait moves into `RivalPanel.PixelGrid`. It shows when the rig or a clip is missing. The 12×12 assert stays (A3 #9).
- **Cost:** one rig of 6,000 tris, no lights.

### D6. Guest rivals (weekly live ops, A:172)
1. One `Content.Rivals` row with pixels plus `rigKey`.
2. Concept → Aiden approves the face (genre gate) → R2 → Ctrl+M import.
3. Clips: reuse the published library if the Meshy skeleton's bone names match (proved at the VOLT import), else 4 publishes.
4. About 90 credits per rival (a spending ask per rival).
5. The row goes live by `availableFrom` as before.

### D7. The player's DJ (the R15 avatar; Meshy rigs cannot drive it)
- **Headphones:** yes. StageService adds `DJHeadphones` (A4); this is the costume that says "you are the DJ".
- **Animations:** 4 R15 KeyframeSequences, authored in code and published by Aiden (E3). Adaptive Animation is not used (players are standard R15). Roblox's default emote `cheer` stays the fallback for `DJ_ArmsUp`, and the Neck-C0 nod (A:539) stays the fallback for `DJ_Groove`.
- **Who plays them.** Your client plays them on your own character, so they replicate to everyone. Others see your timing with your latency (about 0.1 s), which is cosmetic.
- **Fit.** Poses target a default-scale R15 at DeckSpot. Unusual proportions may hover over the deck; that is cosmetic and accepted.

---

## E. ANIMATION SYSTEM

### E1. What stays code, and what becomes Animation assets — rev 3.1: report 09 RB15 replaces the gear landing row
| Motion | Driver |
|---|---|
| Camera, UI, ring, cards | Code (unchanged) |
| Gear landing (cable, 12-stud drop, Settle) | Code tween. The cable runs from each `CableTop` to (x, max(`Stage.CableTopMinY`, anchor.y + `Stage.CableRiseStuds`), z) |
| Speaker cones | Code: MeshPart Size pulse ≤ `Motion.BeatScaleMax` |
| Mirror ball, jog wheels | Code: CFrame spin `Fx.MirrorBallRps` / `Fx.JogRps` (×2 during a drop, capped) |
| Lasers | Code: client-local LaserTarget sweep ± `Fx.LaserSweepStuds`, ≤ `Fx.MaxSweepHz` |
| Light bars | Code: Bar1..3 chase in the glow colour |
| LED walls, jumbotrons, HeadlineGui | Code: SurfaceGui frames |
| SkyRig heads | Code: tilt ≤ `Fx.SkyHeadTiltDegrees` |
| Hologram gear Figure | Code: scale pulse |
| HoloShop hologram | Code: float `Fx.HoloFloatStuds` |
| Emissive and Neon brightness | Code, through the flash governor (E7) |
| Crowd mid, impostor and field | Code: BulkMoveTo |
| Crowd near | **Animation assets** (Meshy library) |
| VOLT and guest rivals | **Animation assets** (Meshy library) |
| Player DJ | **Animation assets** (authored R15) |

### E2. Beat-locking (`AnimSync`)
- **Per clip:** `L` = track Length (s) and `b` = `beatsPerLoop` (Content.Anims, measured by the AnimProbe chunk, which reads the hip Pose height minima in the imported KeyframeSequence).
- **Speed:** `s = (L / b) × bpm / 60`.
  - If s > `Anim.MaxSpeed`, double b and recompute. This is half-time, and it is forced from `Motion.BeatHalveFromBpm`.
  - If s < `Anim.MinSpeed` and b is even, halve b.
  - `AdjustSpeed(s)` runs at each track start (TrackBpm change).
- **Phase:** `target = ((beatNow − phaseBeats) mod b) / b × L`, where `beatNow = ClientState.beatNow()`.
  - Every `Anim.ResyncBeats` beats (on the bar line), if the circular distance from `TimePosition` to target is greater than `Anim.ResyncToleranceBeats × L / b`, set `TimePosition = target`.
  - This also repairs drift from Animator throttling. Set `Workspace.ClientAnimatorThrottling = Enabled`; world-builder sets it in Edit.
- **One-shots on a beat:** start at `beatTime(cue) − hitSeconds / s`, so the clip's hit frame lands on the beat. Cross-fade with `Anim.FadeSeconds`.
- **Above 150 BPM:** half-time loops and every-other-beat pulses (the photosensitivity rule). The boss at 150 is half-time.
- **Gaps** (SetState "Gap"): loops keep playing on the last bpm. There is no beat clock, so nothing is cued.
- **Development before our clips exist:** AnimSync is exercised in a Studio-only test chunk with Roblox's default R15 Idle 507766388 (proven on Giant Pumpkin). That id never appears in shipped code.

### E3. `Content.Anims` rows `{key, beatsPerLoop, hitSeconds, looped, priority, rmKey}`
Meshy ids are from report 05. b is a first guess until AnimProbe measures it.

| key | Source | b | hit | looped | priority | Reduced Motion |
|---|---|---|---|---|---|---|
| Crowd_Groove | Meshy 65 Bass Beats | 4 | 0 | yes | Movement | same, weight `Anim.RmWeight` |
| Crowd_Dance | Meshy 78 Rhythmic Dance | 4 | 0 | yes | Movement | Crowd_Groove |
| Crowd_Cheer | Meshy 298 Cheer with Both Hands Up | 2 | 0 | yes | Action | same |
| Crowd_FistPump | Meshy 403 Victory Fist Pump | 2 | 0 | yes | Action | Crowd_Groove |
| Crowd_Jump | Meshy 460 Jump with Arms Open | 2 | measured (landing) | no | Action2 | Crowd_Cheer (no jump) |
| Rival_Groove | Meshy 65 on VOLT | 4 | 0 | yes | Movement | weight 0.5 |
| Rival_Wave | Meshy 28 Big Wave Hello | — | 0 | no | Action | same |
| Rival_Bow | Meshy 41 Formal Bow | — | 0 | no | Action | same |
| DJ_Groove | authored: head nod + shoulder bounce, right hand on the jog, left on the fader | 2 | 0 | yes | Action | weight 0.5 |
| DJ_ArmsUp | authored: both arms up, hold | 2 | 0.25 | no | Action2 | same |
| DJ_Point | authored: point to the crowd | 2 | 0.2 | no | Action2 | same |
| DJ_Hush | authored: hands off the decks, head down, hold 0.4 s | — | 0 | no | Action3 | same |

Clip library cost: 8 Meshy clips at 3 credits = 24 (2 in the pilot). The pilot proves one fan rig; VOLT's import proves whether the library replays on another Meshy rig.

### E4. The drop, beat by beat (120 BPM, 1 beat = 0.5 s; D = downbeat)
| When | Audio (unchanged) | Your DJ | Near crowd | Mid, impostor, field | Gear and world | Camera and UI |
|---|---|---|---|---|---|---|
| Armed, D − 4 beats | Riser, BuildFilter | DJ_Groove continues; DJ_Point cued on beat D − 4 | Cross-fade to Crowd_Cheer (hands rise) | Tilt up; Decals swap to `_Up`; field bob × 1.5 | Laser targets converge to the centre; cones keep pulsing | DropTag gold |
| D − 0.4 s, the hush | Music 0.08×, HushKick | DJ_Hush (hold) | All near tracks `AdjustSpeed(0)` (a held breath) | Bob stops | Booth lights and emissive to 40% in 0.1 s; HushSpot on | — |
| D, DROP | DropHit, CrowdRoar, PyroWhoosh (if sparks owned) | DJ_ArmsUp | Crowd_Jump, then Crowd_Dance | Jump `Crowd.JumpStuds` | Popper (`Fx.PopperBurst`); owned gear: Confetti, PyroBurst, Shells, cone ripple, LED burst, sparkle, mirror ball and jogs ×2, lasers fan; emissive restore and beat pulse | Punch; aura flare; "DROP! x3" |
| D + 1 … DropEndBeat | the track | DJ_Groove | Crowd_Dance (beat-locked) | Bob on each beat | Sweeps ≤ 2.5/s; pulses ≤ 1 per beat | — |
| DropEndBeat | PayoutChord, Applause | DJ_Point | Cross-fade to Crowd_Groove | Decals back to `_Sway` | — | PayoutCard; first drop: the Taste |
| Headline (all clients) | as above plus HeadlineHit | as above | as above until the WideShot, then all impostors | all booths jump | SkyRig heads tilt-fan; SkyBeams on; every booth fires; WingLights gold; BurstLayer ring | WideShot; YouTag visible |

### E5. Other moments
- **Gear arrives** (A:1157-1161): the cable drop; DJ_Point toward the anchor on landing; the test effect.
- **Moving Day** (A:1173-1177): the pull-back reveals the new venue's field rows. Roll call: one gear test per beat, and near fans play Crowd_Cheer.
- **Boss** (A:1167-1172): VOLT intro, loop, then bow or wave (D5). On a win the crowd plays Crowd_FistPump with CrowdChant; on a loss, Crowd_Groove plus CrowdAww.
- **Combo tier up:** near crowd plays a one-shot Crowd_FistPump on the next beat, and CrowdHey plays (Q20).

### E6. Reduced Motion, for every animated thing
| Thing | Reduced Motion |
|---|---|
| Camera intro, punch, shake, headline, Moving Day | Unchanged (A:511) |
| DJ_Groove, Rival loops | Weight `Anim.RmWeight` |
| DJ_ArmsUp, DJ_Point, DJ_Hush, Rival wave and bow | Kept (single character poses, no flashing) |
| Neck-C0 nod (fallback) | `Motion.NodDegrees` × 0.5 |
| Crowd near | Loops at weight 0.5; Jump becomes Cheer; Dance becomes Groove |
| Crowd mid and impostor | Bob × 0.5, no jumps (A:558) |
| Crowd field rows | Static |
| Gear landing | No drop or cable; fade in at the anchor over `Motion.Settle`; GearLand at 1/3 |
| Roll call (Moving Day) | One test per 2 beats, bursts × 1/3 |
| Cone pulse | Off |
| Mirror ball, jogs | Speed × 0.5 |
| Lasers | Fixed fan (A:1155) |
| SkyRig heads | Fixed fan, no tilt motion |
| Emissive and Neon pulse | Amplitude ≤ `Fx.EmissivePulseMaxRm` |
| Hologram float, hologram gear scale pulse | Off (brightness only) |
| Taste | Fade in and out, no motion |
| LED and headline burst | Cross-fade instead of the burst ring (spec S:198) |
| Aura flare | Brightness only, no particle burst |
| VOLT slide-in | Fade |

### E7. Photosensitivity applied to the new emissive and animated assets — rev 3.1: report 09 RB15 replaces the first bullet
- **One flash governor** in StageFx owns every brightness change: Neon Color lerps, `SurfaceAppearance.EmissiveStrength`, light Brightness, Decal swaps. It refuses a brightness extreme less than 1 / `Fx.MaxFlashHz` s after the previous one.
- **Pulses** happen at most once per beat (≤ 2.5 Hz up to 149 BPM) and every other beat from 150 BPM.
- **Amplitude:** emissive between base and base × `Fx.EmissivePulseMax`; never fully off and on. The hush is the single deep dim per drop (A:117).
- **Colour:** the DeckLights cycle stays ≤ 3 Hz. No full-screen white or red. ViewportFrame lighting is static.
- **Motion:** laser targets and sky heads sweep ≤ `Fx.MaxSweepHz`. Character motion has no brightness component.

---

## F. PIPELINE AND OWNERSHIP

### F1. End-to-end path by asset class
Legend:
- **C-MCP:** Claude through the Meshy or Studio MCP.
- **C-local:** Claude with local tools, no key.
- **AIDEN:** needs Aiden's hands.
- **KEY:** needs a key Aiden holds.

| Step | Static mesh (gear, venue, arena, deck, headphones) | Untextured Neon mesh | Image (lattice, strips, impostors, outfit maps) | Crowd and rival rig | Clips | DJ R15 clips |
|---|---|---|---|---|---|---|
| 1. Concept | C-MCP (Meshy; KEY: `MESHY_API_KEY`). Aiden approves the style reference and the VOLT face only | C-MCP | C-MCP (R4); impostors: C-MCP Studio bake + C-local Pillow | C-MCP | — | C-MCP: `execute_luau` builds KeyframeSequences in `ServerStorage.AnimSaves` |
| 2. Generate | C-MCP | C-MCP | — | C-MCP (multi-image, remesh, rig) | C-MCP `meshy_animate`, one action per request, `change_fps` 30 | — |
| 3. Download within the same session | C-MCP `meshy_download_model` | same | same | same | same | — |
| 4. Process and check | C-local `glbshrink.py`, `glbcheck.py` | same | C-local Pillow (size, alpha, luma) | same, plus the bone-name fix | — | — |
| 5. Import or upload | **AIDEN** Ctrl+M batch (Upload on, the universe's creator), path (b). Optional path (a): C via Open Cloud (KEY plus a Foreman change) | same | C-MCP `upload_image` or `store_image` if the Studio MCP exposes them (ToolSearch "roblox studio upload_image"), else AIDEN Asset Manager bulk import in the same session | **AIDEN** Ctrl+M, Rig Type Custom | **AIDEN** Animation Editor: import each clip onto the imported rig, then Publish to Roblox as the experience owner | **AIDEN** opens each KeyframeSequence and publishes it |
| 6. Socket | C-MCP: move into Templates or Assets, rename, Attachments, emitters, lights, sounds, SurfaceGuis, WorldPivot, properties, GearPreview copy | same | C-MCP: set Decal/Texture or SurfaceAppearance maps (Edit, plugin security; the pilot proves it) | C-MCP: Root, AnimationController, Animator | — | — |
| 7. Record ids | C: `meshes.json`, `content/assets.json` detail; Assets.Images entries for ids scripts use | same | same | same | C: `Assets.Animations` (multi_edit), `content/assets.json` | same |
| 8. Verify | C-MCP: `ContentProvider:PreloadAsync`, AssetFetchStatus Success in this place, then `verified` | same | same | same | C-MCP Client: `Animator:LoadAnimation`, Length > 0, plays | same |
| 9. Privacy | None, if the uploader is the universe's creator. Otherwise AIDEN shares each asset with the experience (Creator Hub > Permissions) | same | same | same | Same rule; animations not owned by or shared with the experience fail silently | same |

### F2. Import path: (a) Open Cloud key vs (b) Aiden's Ctrl+M
| | (a) Open Cloud Assets key | (b) Aiden Ctrl+M batches (recommended) |
|---|---|---|
| What Aiden does | Creates a key with **only** asset:read and asset:write for the universe's creator. It is never the stage key, it lives in `T-Interactive/.secrets/assets-key`, and it is never quoted | About 6 batch sessions totalling about 2.5 h: pilot 30 min, Phase 2 20, Phase 3 60 (with publishing), Phase 4 25, Phase 5 15 |
| Code change | Reviewed Foreman change. `opencloud.mjs` gains a third keyed API (`POST /assets/v1/assets`, `GET /assets/v1/operations/{id}`). `stage-guard.mjs` gains an `ASSET_CREATORS` allowlist checked against `creationContext`. Tests extend `gates.test` | None |
| Proven? | No. Whether GLB PBR textures survive the Model upload is unverified (report 05 B3) | Yes, it is the documented importer path for PBR and rigs |
| Rigs and animations | Still Aiden (Studio-only) | Aiden |

**Recommendation: (b).** Aiden must already be in Studio to import rigs and publish clips, the volume is about 45 meshes, and (b) needs no new key surface. Revisit (a) only for weekly guest rivals at live ops, after the pilot shows PBR survives an Open Cloud upload.

### F3. Animation publishing
- Aiden publishes as the **experience owner** (the user or group that owns universe 10772403712; to be confirmed).
- Two sessions: the pilot (2 clips), and Phase 3 (6 more library clips + 4 DJ clips = 10).
- Claude prepares everything: imported rigs in place, clip files named `<key>.glb` in `art/meshy/clips/`, and the DJ KeyframeSequences in AnimSaves.
- Aiden sends the ids back. Claude records, verifies and clears AnimSaves.

### F4. Moderation and kid safety
- Every upload is moderated. Concepts use the G2 negative list (no text, logos, weapons look, drinks or horror), which keeps rejections rare.
- A rejected or pending asset shows nothing in game, so it stays out of `verified` and the stand-in or fallback runs.
- Pyro, sparks and confetti read as stage machines, never guns.

### F5. Where ids live
1. The place (MeshParts, SurfaceAppearances, Decals), the primary home for meshes.
2. `ReplicatedStorage.Shared.Config.Assets`, for every id a script uses (full literals; A6).
3. `content/assets.json`. Every id proven by PreloadAsync goes in `verified`. `detail` gains kinds `mesh`, `image`, `animation`, `model`, as `{id, kind, what, source}` (source = Meshy task id + file sha256). `pending` lists every planned slot.
4. `art/meshy/meshes.json`, the production record per asset: route, task ids, credits, caps, envelope, file path and sha256, glbcheck result, import path, Roblox ids.

Foreman C3 needs no code change (it already scans every `rbxassetid`). Remember the C1 `assetId = 0` trap (A6).

### F6. Files, sizes and the Meshy expiry
- **Committed** (no Git LFS today; the repo has no `.gitattributes`):
  - `T-Interactive/games/drop/art/meshy/concepts/*.jpg` (≤ 400 KB each, about 60, about 20 MB);
  - `art/meshy/glb/<id>.glb` (accepted finals only, processed, ≤ 3 MB each, about 45, about 100 MB);
  - `art/meshy/clips/*.glb`, `art/meshy/style/style-ref.jpg`, `art/meshy/meshes.json`, `art/meshy/reports/*.json`, `art/meshy/credits.md` (ledger: `meshy_check_balance` before and after each phase).
  - Cap 150 MB committed. Above that, propose Git LFS (a spending ask if it passes the free quota).
- **Git-ignored:** `T-Interactive/games/drop/art/meshy/raw/` (original 2K downloads; add the line to the root `.gitignore`).
- **Expiry.** Meshy result URLs expire (`expires_at`; API assets kept 14 days on some plans), and API tasks do not appear in the web workspace. Rule: download in the same session the task succeeds, and never plan a later re-download.
- **Avoid** `lowpoly` (retires 2026-10-30).

### F7. Tooling to write (Phase 0, no spend; Claude)
| Tool | Purpose |
|---|---|
| `T-Interactive/shared-assets/meshy/tools/glbcheck.py` | The A7 gate |
| `T-Interactive/shared-assets/meshy/tools/glbshrink.py` | Texture downscale and bone rename |
| `art/meshy/meshes.json` | Schema plus one row per asset from section C |
| AnimProbe chunk (`execute_luau`) | Measures b and hit times from AnimSaves |
| Impostor bake chunk + `capture.ps1` + Pillow key | Builds the impostor images |
| Meshy MCP server entry in `.mcp.json` | Reads `MESHY_API_KEY` from the user environment; no key in the file |

---

## G. STYLE CONSISTENCY ("Afterglow smooth")

### G1. Style reference
- In pilot step P1, `meshy_text_to_image` makes 3 sheets. Each shows a stage-gear trio (speaker, light bar, DJ console) plus one fan, on neutral grey.
- Aiden picks one, saved as `art/meshy/style/style-ref.jpg`. It is the `image_style_url` for every retexture and the visual yardstick in every review.

### G2. Prompts
- **Asset template:** "Stylized smooth 3D game asset: <object>. Chunky readable silhouette, soft bevelled edges, toy-like proportions, clean PBR materials: satin violet-graphite body, black rubber, brushed chrome details, small glowing strips in magenta #FF3DA8 and cyan #2EF2FF. Front three-quarter view, neutral grey background, even flat lighting, no baked shadows. No text, no logos, no brand names."
- **Character template:** "Friendly stylized cartoon <fan | robot DJ>, all ages, soft rounded shapes, head about 1/5 of height, A-pose, full body, <front | back> view, neutral grey background, even lighting, no text or logos."
- **Negative (every prompt):** text, letters, logos, brands, weapons, guns, barrels, flames from a muzzle, alcohol, bottles, cups, cigarettes, skulls, blood, scary faces, revealing clothing.
- **Shape input:** the voxel render of the same asset (`renders/drop/<id>.png`) is the `image_to_image` input, so proportions match the sockets.

### G3. Palette as targets
- Neon parts and EmissiveTint use the exact Afterglow swatches (A:698). SurfaceGui colours are unchanged.
- Albedo stays in the violet, graphite and chrome family. Saturated colour is ≤ 10% of texels, so the neon reads as light, not paint.
- Emissive masks cover lamps, lenses and LEDs only (≤ 15%).

### G4. Albedo luma floor (`glbcheck.py`; luma = 0.2126 R + 0.7152 G + 0.0722 B on 0..1, same as A:283)
- Mean ColorMap luma over opaque texels:
  - gear, venue and arena in [0.18, 0.70];
  - crowd and characters in [0.22, 0.75];
  - crowd shirt regions ≥ 0.30.
- At most 25% of opaque texels below luma 0.06, so shapes never vanish into the StagePurple floor (luma about 0.08).
- Why 0.18: EdgePurple #3A2860 is about 0.19. Revision 2's ambient floor (luma 0.32 / 0.39) lights it readably, while DeckPurple (about 0.14) alone goes muddy on phones in sunlight.
- If it fails, retexture with `image_style_url` and a "lighter satin" prompt.

### G5. Acceptance per asset
1. glbcheck PASS (caps, maps, bounds, G4).
2. AssetAudit PASS (sockets, flags, Neon contract).
3. Booth-view capture at 844x390 (Booth4, in the Garage and in Space):
   - the silhouette is distinct from the backdrop;
   - each gear piece is ≥ 20 px in its largest dimension;
   - the DJ torso box is clear.
4. WideShot capture: gear clusters read per booth, and impostors are ≥ 10 px tall.
5. Side-by-side with the style reference: hue family and bevel language match (Claude judges; Aiden can veto on the phase contact sheet).
6. Kid-safety read (G2 negative list).

---

## H. PILOT FIRST (≤ 200 credits)
Scope: the speakers gear (multi-part, moving cone, emitter, sound), one rigged crowd fan with 2 clips, and the DJ VOLT concept.

| Step | Who | What |
|---|---|---|
| P0 | AIDEN + C | Aiden: Meshy Pro, `MESHY_API_KEY` user env var. Claude: Meshy MCP entry, `glbcheck.py`, `glbshrink.py`, `meshes.json`, `.gitignore` raw; `meshy_check_balance` written to the ledger |
| P1 | C-MCP, then AIDEN pick | 3 style reference sheets (18 credits) |
| P2 | C-MCP | Speakers concept, `image_to_image` from `renders/drop/speakers.png`, 2 candidates (12) |
| P3 | C-MCP | Stack (t2.5, 1,200 tris) and Cone (t2.5, 300) with PBR 2K (30); one retexture if G4 fails (10); download at once |
| P4 | C-local | `glbshrink` to 512 and 256; `glbcheck` |
| P5 | C-MCP | Fan front concept, 2 candidates (12) + back view (6) → multi-image 7.1 PBR (30) → remesh 2,000 (5) → rig (5) → animate 65 and 298, one per request (6); download |
| P6 | C-MCP, then AIDEN pick | VOLT face, 3 candidates (18) |
| P7 | AIDEN | Ctrl+M: Stack, Cone, fan rig (Custom). Import the 2 clips onto the rig and publish as the owner; send the ids. If key (a) exists, Claude also uploads Stack through Open Cloud for comparison |
| P8 | C-MCP | Socket `Templates.Gear.speakers` plus the GearPreview copy (C1 row); FanRig_A into `Assets.Crowd`; Assets manifest ids; AnimProbe sets b for both clips |
| P9 | C-MCP | Play session: `Showcase(true)` with mesh speakers on 8 booths; 24 near-rig clones of FanRig_A; tracks at 100, 120 and 150 BPM (DevHooks Track); hologram and Taste; panel icon; effects Low and High |
| P10 | AIDEN (optional) | 5 minutes on a phone with Performance Stats |

Acceptance (all must pass before Phase 2 spends):
1. glbcheck PASS for Stack, Cone and Fan (tris, maps, luma, bones ≤ 30, no "root" bone).
2. SurfaceAppearance (Color, Normal, Roughness) survives the import; Claude can set or replace maps from `execute_luau`. Record whether the Open Cloud path kept PBR, if it was tried.
3. AssetAudit "ok" for speakers. The cone Size pulse scales without seams. `Fx_Ripple` emits, and `SpeakerHum` plays where an id is set.
4. Hologram: the ForceField clone reads as a hologram in a capture, else switch `Fx.HologramMaterial` to "Neon". The panel icon ViewportFrame shows the textured mesh.
5. Emissive: record whether `EmissiveStrength` at `Fx.EmissivePulseMax` blooms at Threshold 1.6. Either way, the Neon contract holds.
6. Beat-lock: median phase error ≤ 0.05 beat over 32 beats at 100, 120 and 150 BPM. Measured by a Client chunk comparing `TimePosition` with the E2 target; 150 runs at half-time.
7. Low, booth view, Showcase: 24 → `Crowd.NearRigsLow` near rigs. Record GraphicsTexture and GraphicsMeshParts MB, overlay triangles and draw calls, and the Studio frame time. Calibrate the B2 first guesses.
8. 844x390 capture: speakers and fan meet G5.
9. Time log: Claude minutes and Aiden minutes per asset. This decides (a) vs (b) and the Phase 2 to 4 schedule.

Credits: 18 + 12 + 30 + 10 + 64 + 18 = 152, plus contingency, so a cap of 200.

---

## I. PHASED BUILD ORDER AND CREDIT BUDGET
| Phase | Starts | Credits (first guess) | Claude | Aiden | In parallel, never blocked |
|---|---|---|---|---|---|
| 0. Paper and code | Now | 0 | Game Master files revision 3 and records the art decision. F7 tooling; `check.mjs` repoint | — | **luau-scripter:** all 30 scripts per revision 2 + this delta (Assets with "", AnimSync, CrowdFx tiers with fallbacks). **world-builder:** Arena, Wings, Booths with revision 3 names and Parts (stand-in colours until images land); stand-in templates from the 16 voxel JSONs (revision 3 renames); impostor cards as coloured Parts; Lighting; `ClientAnimatorThrottling`. **ui-designer:** UI per revision 2 + YouTag and ViewportFrame icons |
| 1. Pilot | Spending gate approved | ≤ 200 | H | P1 and P6 picks, P7 session | Phase 0 continues |
| 2. Gear, deck, headphones | Pilot accepted | ≈ 515 (9 gear × 40 + hologram 45 + DeckBody 40 + Jog 30 + Headphones 40) | 11 gear templates, DeckBody, JogL/R, Headphones; GearPreview copies; captures | One Ctrl+M batch | Scripter wires StageFx per-gear drivers against the stand-ins (same names) |
| 3. Characters | With or after Phase 2 | ≈ 220 (outfits 30, clips 18, FanPose 51, VOLT 76, reuse fallback 15, contingency 30) | FanRig B-D maps, FanPose A-D, impostor bake, VOLT, DJ clips authored, AnimProbe | One Ctrl+M + publish session (10 clips) | CrowdFx and AnimSync tuned on FanRig_A from the pilot |
| 4. Venues and arena | After Phase 2 | ≈ 549 (venues 405, arena 144) | 5 venues, barricade, sky heads, wing towers, lattice, crowd strips | One Ctrl+M batch + image import | Lighting Future check; camera captures |
| 5. Performance and readability | After Phases 2-4 | ≈ 100 reserve (retextures and rerolls) | Test 7, G5 captures, B2 recalibration, fixes | Fix batch; device check (live_publish precondition) | Review, mirror-gate, computer-player |
| **Total** | | **≈ 1,584 → cap 1,600** | | **≈ 2.5 h** | |

- **Plan.** Pro ($20, 1,000 credits) covers the pilot and Phase 2 (≈ 715). A second Pro month (or Premium $40) covers Phases 3-5 (≈ 870). That is about $40 in total.
- **Guest rivals** are about 90 credits each, a later spending ask.
- **Stand-ins until meshes land:**
  - voxel models for gear and venues (`renders/drop` and `models/drop`);
  - coloured cards for the crowd;
  - the pixel portrait for VOLT;
  - nod and `cheer` for the DJ;
  - Parts in revision 2 colours for the arena.

---

## J. ANSWERS TO THE 22 OPEN QUESTIONS (report 04 §8)
| # | Question | Decision | Owner |
|---|---|---|---|
| 1 | Meshy or voxel per asset | Meshy for every modelled object (C); smooth Parts for flat or linear structure; all 16 voxel models become stand-ins and shape references | Decided (Aiden may overrule the Parts split) |
| 2 | Budgets and FPS | Section B | Decided (first guesses, pilot calibrates) |
| 3 | Crowd scale vs labels | 18-slot pit with 3 tiers + 0-4 field rows + audio (D4) | Decided |
| 4 | Rest pose | Rest = Crowd_Groove, arms swaying. Hands up = Crowd_Cheer on meter-full and combo milestones. Mid and impostor fans hold fist-pump or sway poses | Decided |
| 5 | Sway timing | Beat-locked (E2). `Motion.Float` 2.5 s stays for the hologram bob only | Decided |
| 6 | Garage bulbs driver | `Content.Venues.pulseParts` via StageFx and the flash governor | Decided |
| 7 | Laser sweep mechanism | Client-local LaserTarget movement ± `Fx.LaserSweepStuds`; heads do not rotate | Decided |
| 8 | LightCones targets | `AnchorRoot.ConeTarget1..5` at (cx − 8 + 4n, 0.5, −10) | Decided |
| 9 | Confetti StageFx row | Drop: Emit `Fx_Confetti` (count × tier × quality ≤ 40). Test: one burst. Length effect unchanged | Decided |
| 10 | Drop FX before gear | Gear-independent: popper (`Fx.PopperBurst`), hush, aura, DJ and crowd clips, camera. Gear FX only when owned | Decided |
| 11 | Cable points | One Beam per `CableTop`, to (x, max(`Stage.CableTopMinY`, anchor.y + `Stage.CableRiseStuds`), z) | Decided |
| 12 | Reduced Motion gaps | E6 covers every animated thing | Decided |
| 13 | Exactly 150 BPM | Halve at ≥ 150 (`Motion.BeatHalveFromBpm`) | Decided |
| 14 | Boss 150 vs 172 | 150 stays the default row. Any licensed track up to 165 BPM fits the Easy assert; animations half-time automatically | Decided (the music may change the row) |
| 15 | VOLT 2D only? | 3D rig in a LED-wall ViewportFrame + pixel fallback; the bow is Meshy 41 | Decided; the VOLT face is Aiden's pick |
| 16 | DJ look | Headphones accessory + DJ_Groove (hands on the decks), DJ_ArmsUp, DJ_Point, DJ_Hush | Decided |
| 17 | Gold YOU tag | Client-local `YouTag` BillboardGui, WideShot only | Decided |
| 18 | Icon art | GoalChip and checklist use ViewportFrames, emoji for non-gear goals. Pass and product images wait for prices (from Studio captures) | Decided; images under the pricing gate |
| 19 | ledpanels GUI; HeadlineBurst medium | One `PanelGui` per screen (and one `JumboGui` per screen); HeadlineBurst is a SurfaceGui `BurstLayer` ring | Decided |
| 20 | Declared-only SFX triggers | TapPerfect, TapGood, TapOff by predicted judgement; CrowdHey every 4th consecutive Perfect; ComboStep on a tier up (pitched); ComboLost when a combo ≥ 8 resets; PyroWhoosh with PyroBurst; StadiumRoar layered on HeadlineHit when your venue ≥ 4 | Decided |
| 21 | Track drops inside the window | When measuring, the scripter sets `audioOffset` so play starts a whole number of bars before the track's own drop; `musicDrops` past `lengthBeats` are ignored | Decided (measured in Build Order step 4) |
| 22 | Space look under the shared sky | ChromeArch + Planet + `Fx_Stars` in the backdrop, plus 4 field rows and the client VenueGrade tint | Decided |

---

## Risk Areas (new; revision 2 risks stand)
- **PBR, plugin-security maps, ForceField on meshes and emissive bloom are unproven: HIGH.** The pilot checks each one. Fallbacks: Neon hologram, Neon contract, importer path (b).
- **Animations fail silently if not owned by the experience owner: HIGH.**
  - Confirm the creator first.
  - Verify with LoadAnimation in a Client session.
  - Every clip has a fallback.
- **Studio cannot report triangles, and Studio often renders 0 frames (luau-notes): MEDIUM.**
  - The offline gate is authoritative.
  - For overlay reads, impostor bake and captures, use `capture.ps1` and the title-bar click fix.
- **Skinned meshes may not instance: MEDIUM.** Near-rig caps per quality; the pilot measures draw calls with 24 rigs.
- **Meshy bone names and the "root" bone; clip reuse across rigs: MEDIUM.** `glbshrink` renames the bone. Reuse is tested at the VOLT import; fallback is 4 more publishes.
- **Style drift across about 45 assets: MEDIUM.** One style reference, the voxel shape input, the G4 numbers, and contact-sheet review per phase.
- **Credits are shared with Giant Pumpkin if it is one Meshy account: MEDIUM.** A separate ledger in `credits.md`, and a balance check before every phase.
- **Player avatars' triangles are uncontrolled: LOW-MEDIUM.** Budgeted at 12k each; Low tier relies on Roblox's avatar LOD.
- **Accessory clipping on unusual avatars: LOW.** Cosmetic.

## Mobile Checklist
- [x] every action has a touch path (unchanged)
- [x] UI Scale-based, 44 px targets (YouTag is display only)
- [x] parts 731 of 900 (hard limit 3,000)
- [ ] triangles, draw calls and FPS proven on the Low baseline device (pilot, then the Phase 5 device check)

## Files this plan reads or creates (absolute)
- Read:
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\architecture.md
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\04-asset-animation-inventory.md
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\05-meshy-roblox-pipeline.md
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\shared-assets\voxel\src\drop\check.mjs
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\pipeline\lib\opencloud.mjs
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\pipeline\lib\stage-guard.mjs
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\pipeline\lib\gates\content-lint.mjs
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\content\assets.json
- To create (Phase 0):
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\shared-assets\meshy\tools\glbcheck.py
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\shared-assets\meshy\tools\glbshrink.py
  - C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\meshy\meshes.json
- Sources for the originality re-run:
  - [DJ Krutika Mainstage](https://www.roblox.com/games/106142421373151)
  - [RoBeats on Rotrends](https://rotrends.com/game/301252049/RoBeats-Music-Rhythm-RPG)

## K. Aiden's gates
Already open and unchanged (do not duplicate): state.json #4 `studio_ui` (Max Players 8, R15 only, API access), #5 `pricing` (4 product ids), #6 `questionnaire` (Meshy art adds no descriptor; the Minimal answer stands). The Game Master should also record the 2026-10-22 "Smooth Meshy everywhere" decision in `decisions.md` and `state.json` `decisions`.

WAITING ON AIDEN:
- { "gate": "spending", "ask": "Approve Meshy for HYPE DROP: a Pro plan ($20, 1,000 credits) now for the pilot (cap 200 credits) and Phase 2 (about 515), then a second Pro month or Premium ($40) for Phases 3-5 (about 870); total cap 1,600 credits, about $40. Set MESHY_API_KEY as a user environment variable on the build machine (never in the repo), say whether this Meshy account is shared with Giant Pumpkin, and confirm Meshy's terms allow the preset animation clips in a commercial Roblox experience.", "since": "2026-10-22" }
- { "gate": "genre", "ask": "Two art picks in the pilot: 1 of 3 'Afterglow smooth' style reference sheets (it steers every asset) and 1 of 3 DJ VOLT faces; everything else follows the style bible, with your veto on each phase's contact sheet.", "since": "2026-10-22" }
- { "gate": "studio_ui", "ask": "Choose the import path: (b, recommended) you run batched Ctrl+M 3D imports (Upload on) and Asset Manager image imports, about 6 sessions and 2.5 h in total; or (a) create an Open Cloud API key limited to Assets read/write for the experience's creator so Claude uploads static meshes and images (this needs a reviewed Foreman change first). Also tell us who owns universe 10772403712 (your user or a group): every upload and animation must come from that same creator.", "since": "2026-10-22" }
- { "gate": "studio_ui", "ask": "Pilot session on the build machine (about 30 min): Ctrl+M import the speaker Stack and Cone GLBs and the crowd fan rig (Rig Type Custom), import the 2 fan clips onto the rig in the Animation Editor, Publish to Roblox as the experience owner, and send the 2 animation ids.", "since": "2026-10-22" }
- { "gate": "studio_ui", "ask": "Phase 3 animation publishing (about 45 min): publish 6 more Meshy library clips (crowd and DJ VOLT) and the 4 DJ clips Claude authors in ServerStorage.AnimSaves (DJ_Groove, DJ_ArmsUp, DJ_Point, DJ_Hush) as the experience owner, and send the 10 ids.", "since": "2026-10-22" }
- { "gate": "studio_ui", "ask": "Only if the MCP cannot set it: in the Properties panel set Lighting > Technology to Future (the PBR metal and emissive materials need it; weaker devices fall back automatically).", "since": "2026-10-22" }
- { "gate": "live_publish", "ask": "Before HYPE DROP is ever made public: play the Private build on a 2 GB Android phone (Adreno 610 / Mali-G52 class) with Roblox Settings > Performance Stats on, through a Showcase booth view and a headline drop, and confirm at least 30 FPS in the booth view and 25 FPS in the wide shot.", "since": "2026-10-22" }

ARCHITECTURE COMPLETE
