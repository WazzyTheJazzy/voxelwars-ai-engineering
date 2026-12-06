# HYPE DROP — Architecture Document
Cycle: HYPE DROP Phase 2 follow-up (architecture revision 3.1: the Phase 2 socket fit; paper only) | Studio: e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351); no Studio calls made | Report path: T-Interactive/games/drop/reports/09-roblox-architect-rev3.1-fit.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2, "A:<n>" = its line n) + T-Interactive/games/drop/reports/06-roblox-architect-rev3-production-plan.md (revision 3 delta, "R3 <section>", "R3 line n") | Task: TYPE C-SPATIAL, feature "Phase 2 socket fit (revision 3.1)". The 14 Phase 2 Meshy meshes are now built into templates in Studio, and world-builder measured them against the true triangles. Fold those measured numbers into the spec so the spec matches what exists: R3 C1 (gear), R3 C4 (DJDeck and the booth rows that depend on its height), R3 C5 (headphones), R3 B3 (map columns) and the screen GUI brief for PanelGui and JumboGui (A:918, A:922, A:524, A:528). Decide each open fit issue listed below, and write exact replacement text that the Game Master can paste.
Task type: C-HYBRID | Genre: rhythm clicker / incremental (interface-driven, visually intense), chosen by Aiden 2026-10-21
Feature: Phase 2 socket fit (revision 3.1)
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 1 (revision 3, report 06)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 0)

## Overview
Revision 3.1 is a delta on revision 3 and follows the same rule: everything not named here stays in force word for word. It does four things:
1. It folds the measured Phase 2 templates into the spec: C1 in full, plus C4, C5, B3, A:918 and A:922.
2. It decides the 11 open fit items from report 08.
3. It adds the screen GUI brief and rewrites A:524 and A:528.
4. It rechecks phone readability at the game's real camera.

**Why the camera recheck matters.** The look captures used Studio's FOV 70. The game camera is `Camera.Fov` 45 (A:664). At 45, three problems appear that the captures could not show:
- the jumbotron screens sit exactly under the phone HUD's top row;
- the fireworks rack on the TopBeam is above the frame;
- the first purchase's HoloTagButton (Light Bar) lands half off the top of the screen.

**What moves as a result:**
- the jumbotrons and the fireworks are flown lower, in front of the backdrop;
- the mirror ball drops 3 studs on a longer chain;
- the speakers move back 0.25;
- HoloShop gets a rule for placing the tag;
- the camera acceptance gets priorities and a computed starting point.

**Unchanged:** remotes, payloads, server-written attributes, the schema, the economy, monetization, part counts and kid safety. Nothing changes in Studio in this run.

## Feature Scope
- **Flavour.** The Task said C-SPATIAL. This is C-HYBRID because the GUI brief, 14 Balance rows and the HoloShop rule are systemic.
- **Agents.** world-builder does F1 now and F10 in Phase 0. ui-designer does F2. luau-scripter does F3-F9 and F11 in Phase 0. roblox-playtester runs the walkthrough.
- **World changes.**
  - One template part changes: the mirror ball Chain.
  - Four anchors move.
  - DeckLights moves down 0.35.
  - No Map exists yet, so the anchors and DeckLights are paper until Phase 0.
- **Actuals.** Workspace.Map has 0 of 900 parts and 0 scripts. The templates hold:
  - 31 gear parts per booth;
  - DJDeck: 3 parts;
  - headphones: 1 Handle.

  All 66 Phase 2 ids are verified.

## Feature Design

### FD1. Camera recheck
**Scale.** On an 844×390 phone, a stud at depth d covers f/d pt, where f = 195 / tan(FOV/2):
- **(a) Spec camera:** CameraPoint lookAt((cx,13,10),(cx,13,−40)) at Fov 45, so f = 470.8.
- **(b) Tune start (RB11):** camera y 11, Fov 50, so f = 418.2.
- **Captures at Fov 70:** f = 278.5. The Game Master's numbers are right for 70, but 70 is not a game camera.

**HUD zones on the phone:**
- The DropGui top row (HypeMeter, CrowdMeter, GoalChip, Counters, Settings; Scale y 0.164-0.307 of the safe area) covers y ≈ 60-113 pt, x ≈ 61-783.
- The BeatRing box is y 224-328 at (a) and 193-297 at (b).

| Object | Phone y (a) | Phone y (b) | Verdict |
|---|---|---|---|
| Light Bar Mount (y 32.6-34, z −43) | 6-18 | 11-22 | in frame, top band |
| Laser Body (y 28.8-31.2, z −41) | 21-44 | 23-44 | above the HUD row |
| Mirror ball rev 3 (y 26.7-29.3, z −45) | 52-75 | 52-73 | under the HUD row; its top meets the laser box edge |
| Jumbotron screens rev 3 (y 22.7-28.4, z −43.2) | 59-110 | 58-104 | entirely under the HUD row |
| Fireworks rack rev 3 (y 38-40.1, z −45) | above the frame (top edge y 35.3) | above the frame (36.1) | never in your own view |
| DJ torso (y ≈ 7.1-9.1, z −28) | 243-268 (0.62-0.69) | 216-238 (0.55-0.61) | (a) misses the 0.45-0.62 box |
| LED screens (y 4.6-11.1, z −35.6) | 215-282 | 195-254 | clear |
| Jumbotron screens rev 3.1 (y 12.7-18.4, z −37.9) | 142-198 | 130-181 | clear |
| Fireworks rack rev 3.1 (y 15.5-17.6, z −37.1) | 149-170 | 136-155 | clear, above the torso box |
| Mirror ball rev 3.1 (y 23.7-26.3, z −43.7) | 78-102 | 75-96 | under the HUD row (accepted: its sparkle and light carry it) |
| Light Bar tag at the raw anchor | ≈ 9 (half off the top) | ≈ 13 | N3 |

**Conclusion.** No camera tune that keeps the torso box and the Light Bar in frame can move world y 22-29 at the back of the booth out of the HUD row. So the screens move, not the camera.

### FD2. Decisions
| # | Issue | Decision | Reason | Follow-up owner |
|---|---|---|---|---|
| 1 | Screen openings 3.40×6.44 and 3.40×5.84 | Change the spec (RB2, RB9) and change the template: SurfaceGuis to PixelsPerStud 100 | the mesh fixes the opening; a FixedSize canvas stretches on any resize | GM; ui-designer F2 |
| 2 | Headphones per-axis scale (2.1, 1.15, 1.15) | Accept as built; no reroll; no EmissiveTint (RB6, RB7) | the cups reach the ears; the 1.8× stretch runs along the band and the cup rims, ≈ 1-2 pt on a phone; there is no emissive mask to tint. A wider reroll (≈ 21 credits) is not recommended | GM; luau-scripter F8 |
| 3 | Screen GUIs are placeholders | Change the template to FD4 | "DJ NAME / COMBO x0" in GothamBold would otherwise ship | ui-designer F2; luau-scripter F5 |
| 4 | Haze turned −90°: 1.393×1.540×2.000 | Accept as built; change the spec | the nozzle faces the crowd as intended and clears the stacks by 0.05 | GM |
| 5 | Light Bar windows 1.3×0.3; the 4×0.5×0.5 Bars cover them | Accept as built | a window-sized bar would be ≈ 12×3 pt on a phone; the 4-stud strip (≈ 36×4.5 pt) carries the glow and the chase | GM |
| 6 | Deck plateau y 7.65; wells and jogs at x ±2.28, z −24.5 | Accept as built; change the spec (RB3, RB4): DeckLights y 7.75 → 7.4; NamePlate unchanged | at 7.75, DeckLights stood 0.35 proud and hid ≈ 1.8 studs of the deck top from the camera. NamePlate (y 4-6) never depended on the top | GM; world-builder F10 |
| 7 | Fireworks: 6 tubes, 3 Fx_Shell, middle one between tubes; soft front | Accept the socket; change the spec: Anchor_fireworks → (cx, 15.5, −38.2), flown (RB5) | at Fov 45 the TopBeam is above the frame, so the rack, its landing, hologram, tag and shells never reach your view. The middle-shell offset is invisible from every camera | GM; world-builder F10; luau-scripter F7 |
| 8 | Empty particle texture | Done (SquareParticle.png) | — | — |
| 9 | M256 on all 13 meshes, no emissive maps, soft deck and fireworks fronts | Change the spec (RB8): M256 everywhere; emissive none; keep the 512 caps; no retexture | Roblox splits glTF metallicRoughness, so a roughness map always brings metalness; style C wants chrome; 13 × 64 KB ≈ 0.8 MB of 160. Only y 6.0-7.15 of the deck front shows | GM (also the meshes.json ledpanels row) |
| 10 | Spark Base1/4 overlap the stacks by 0.16 | Change the spec: Anchor_speakers z −21 → −21.25 | the stacks then clear the bases by 0.09. Moving the sparks +0.2 instead would hang them 0.42 over the lip (already 0.22) | GM |
| 11 | Socket notes for the scripter | Folded into F6 | — | luau-scripter F6 |
| 12 | Mirror ball reads as part of the laser box | Change the template (Chain 9.5, CableTop y 11) and the spec (anchor y 28 → 25) | a 2.8-stud chain now shows between the eyelet and the laser box silhouette; the ball still clears the backdrop top (centre needs ≥ 23.5) | world-builder F1; GM |
| E | No emissive map on any import | Accept as built; change the spec (A2, B3, C5, E7) | pilot check 5 found no bloom at Threshold 1.6. The Neon contract carries every glow. The EmissivePulse keys stay for VOLT and venue assets | GM; luau-scripter F8 |
| N1 | Readability numbers used FOV 70 | Recheck at Fov 45 (FD1) | on a phone, things are ≈ 1.5-1.7× bigger than the capture numbers | — |
| N2 | Jumbotron screens under the phone HUD row | Change the spec: Anchor_jumbotrons → (cx, 12, −38.2), flown; add a Phase 4 facade rule (RB12) | screens now sit at 130-198 pt at every tested camera | GM; world-builder F10; luau-scripter F7 |
| N3 | HoloTagButton at raw anchor projections | Change the spec: HoloShop clamps the tag (RB16) | the first-purchase tag sits half off the top; floor-gear tags land on the ring, where a tap is a beat | luau-scripter F3 |
| N4 | Camera acceptance fails at the spec camera | Replace A:898-904 (RB11) | at (a) the torso sits at 0.62-0.69 | world-builder F10 |

### FD3. Replacement blocks
Each block runs from its heading to the next heading.

#### RB1. REPLACES R3 C0, "Every gear template" first sub-bullet (R3 line 311)
  - root Model named `<id>`; PrimaryPart is the first part listed; the pivot is the template origin (= the `Anchor_<id>` point), carried by `PrimaryPart.PivotOffset` (a Model with a PrimaryPart ignores WorldPivot); StageService places a clone with `PivotTo(AnchorRoot.Anchor_<id>.WorldCFrame)` and never assigns WorldPivot;

#### RB2. REPLACES R3 C1 (R3 lines 317-332)
### C1. Gear (11) — revision 3.1, as built and measured
Template frame: origin = the anchor, +Y up, front +Z. Sizes are world-axis extents in that frame. Pivots:
- base centre: floor gear and the flown jumbotrons and fireworks;
- top centre of the Mount: lightbars;
- body centre: lasers;
- sphere centre: mirrorball.

| id | Route | Meshes (cap; actual tris) | Textures | Parts (names: role) | Required children | WorldPivot and envelope (studs, local) | Anim | Credits |
|---|---|---|---|---|---|---|---|---|
| lightbars | R1 | Mount 1,800 (1,429) | C512 N512 R256 M256 | Mount (truss bar, 3 lamp housings: lens windows 1.3×0.3 at x −4.95/0/+4.95, centre y −1.0, front plane z +0.694); Bar1/Bar2/Bar3 (Neon Part 4×0.5×0.5, recolour) at (−4.95 / 0 / +4.95, −1.0, +0.75), one three-segment strip over the windows | Mount: Attachments `Cone1..5` at (−8 + 4(n−1), −1.0, 1.05), `CableTop` (0,0,0); Beams `LightCone1..5` (Width0 0.5, Width1 6, #8A5CFF, Transparency 0.55→0.9, Enabled false), Attachment0 `Cone<n>`, Attachment1 wired by StageService to `AnchorRoot.ConeTarget1..5` | Anchor_lightbars (cx, 34, −43); Mount 16.500×1.361×1.387, y −1.361..0 | code: bar chase | 27 |
| haze | R1 | HazeUnit 600 ×2, one MeshId (573) | C512 N512 R256 M256 | HazeL/HazeR at x ∓6, turned −90° about Y (nozzle end to +Z), each 1.393 (x) × 1.540 (y) × 2.000 (z), base y 0 | each: `Nozzle` at (∓6, 0.755, 1.020) emitting +Z with `Fx_Haze` (smoke_main.dds, base Rate 3, Enabled false), `CableTop` (∓6, 1.540, 0); Sound `FogHiss` in HazeL | Anchor_haze (cx, 4, −19.25); units z −1.0..+1.0 | — | 17 |
| speakers | R1 (pilot) | Stack 1,200 ×2 (1,190); Cone 320 ×2 (310) | Stack C512 N512 R256 M256; Cone C256 N256 R256 M256 | StackL/StackR at (∓9, 3.918, 0), each 4.500×7.836×3.878, turned 180° (recess +Z; panel z +1.81, rods +1.94); ConeL/ConeR (Size pulse) 2.298×2.286×1.070 at (−9.05 / +8.95, 5.5, 1.27), front z +1.805 flush | each cone: attribute `BaseSize`, Attachment `Fx_Ripple` (front centre) with emitter `Ripple` (Rate 0, Enabled false); `CableTop` at each stack's top centre; `SpeakerHum` in StackL | Anchor_speakers (cx, 4, −21.25) (rev 3.1: was −21); model 22.5×7.836×3.878 | code: cone pulse | pilot |
| confetti | R1 | Cannon 600 ×2 (600) | C512 N512 R256 M256 | CannonL/CannonR at x ∓3.5, each 1.453×3.000×1.442, base y 0 (upright blower, funnel rim on top) | each: `Fx_Confetti` at (∓3.5, 2.96, 0) emitting up with emitter `Fx_Confetti` (Texture rbxasset://textures/particles/SquareParticle.png, Rate 0, Enabled false), `CableTop` (∓3.5, 3.0, 0) | Anchor_confetti (cx, 4, −19) | — | 17 |
| lasers | R1 | Body 2,000 (1,453) | C512 N512 R256 M256 | Body 6.167×2.491×3.500 centred on the pivot (aperture panel z +1.65); Heads (Neon Part 5×0.5×0.5, #2EF2FF) at (0, 0, 1.9) | Heads: `Beam1..6` at x −2.05/−1.23/−0.41/+0.41/+1.23/+2.05, y 0, z 2.15; Beams `LaserBeam1..6` (Width 0.3, LightEmission 1, odd #2EF2FF, even #FF3DA8, Enabled false), Attachment1 wired to `LaserTarget1..6`; Body: SpotLight `LaserSpot` (Front, Angle 55, Range 28, Brightness 2, Enabled false), `CableTop` (0, 1.245, 0) | Anchor_lasers (cx, 30, −41) = body centre | code: target sweep | 18 |
| ledpanels | R1 | LedFrame 800 ×2 (762) | C512 N512 R256 M256 | FrameL/FrameR at x ∓7, each 4.500×7.668×1.113, base y 0 (opening 3.40×6.44, floor z +0.349, lip z +0.49); ScreenL/ScreenR (Part #0B0716, 3.400×6.440×0.500) at (∓7, 3.834, 0.147), front z 0.397, corners under the bezel's rounded inner corners | each Screen: `PanelGui` (FD4) with `Backlight`, `Eq`, `Eq.Bar01..Bar12`; `CableTop` per frame (∓7, 7.668, 0) | Anchor_ledpanels (cx, 4, −36) | code: equaliser | 18 |
| mirrorball | R1 | Ball 1,200 (1,172) | C512 N512 R256 M256 | Ball 2.663×3.000×2.680 (sphere r 1.342 on the pivot; part centre 0.158 above on the vertical axis; eyelet top y 1.652); Chain (P: Part, Cylinder, Metal, #4A4066) 0.4 × 9.5, y +1.5..+11.0 (rev 3.1: was 6.5) | Ball: PointLight `BallLight` (Range 16, Brightness 1.5, #F2EEFF, Enabled false), `Fx_Sparkle` at the sphere centre (base Rate 6, Enabled false); `CableTop` (0, 11, 0) on Chain | Anchor_mirrorball (cx, 25, −45) = sphere centre (rev 3.1: was y 28); chain top at the TopBeam underside y 36 | code: spin about the vertical axis through the pivot | 18 |
| sparks | R1 | SparkBase 400 ×4 (353) | C256 N256 R256 M256 | Base1..Base4 at x −9, −1.5, +1.5, +9, each 1.423×1.500×1.443, base y 0 (grille flush with the top) | each: `Fx_Spark` at (x, 1.48, 0) emitting up (Rate 0, Enabled false), `CableTop` (x, 1.5, 0) | Anchor_sparks (cx, 4, −18.5) | — | 17 |
| fireworks | R1 | Rack 1,800 (1,686) | C512 N512 R256 M256 | Rack 8.500×2.111×2.288, base y 0 (six tubes on top at x ±0.67/±2.02/±3.37, rims y 2.111) | 3 `Fx_Shell` at (−2.05 / 0 / +2.05, 2.111, 0) emitting up (Rate 0, Enabled false; the middle one sits between the centre tubes); `CableTop` (0, 2.111, 0) | Anchor_fireworks (cx, 15.5, −38.2), flown on its cable in front of the backdrop (rev 3.1: was (cx, 38, −45), above the booth view) | — | 21 |
| jumbotrons | R1 | JumboFrame 800 ×2 (697) | C512 N512 R256 M256 | FrameL/FrameR at x ∓9.5, each 4.500×7.322×1.146 (top 0.36 = hanging eyelet), base y 0, back plane z −0.5; opening 3.40×5.84 centred y 3.541; ScreenL/ScreenR (Part #0B0716, 3.380×5.780×0.500) at (−9.49 / +9.51, 3.541, 0.026), front z 0.276, top corners under the chrome brackets | each Screen: `JumboGui` (FD4) with `Backlight`, `Safe`, `Safe.Headshot` + `GlowRing`, `Safe.DisplayName`, `Safe.Combo`; `CableTop` per eyelet (∓9.5, 7.322, 0.073) | Anchor_jumbotrons (cx, 12, −38.2), flown on two cables in front of the backdrop (rev 3.1: was (cx, 22, −43.5), under the phone HUD row) | code: screens | 24 |
| hologram | R3 + R1 | Figure 1,950 untextured (1,908); Projector 600 (500) | Projector C256 N256 R256 M256 | Figure (Neon MeshPart #2EF2FF, Transparency 0.35, no SurfaceAppearance, TextureID "", toes +Z) 6.001×9.231×2.254, feet y 0.461; Projector 3.969×0.480×4.000 on y 0, flat top 0.467 | `CableTop` (0, 9.692, 0) on Figure; PrimaryPart = Figure | Anchor_hologram (cx, 4, −33) | code: scale pulse, feet held at y 0.461 | 26 |

**Subtotal.**
- 31 parts per booth (unchanged).
- Triangles, caps: 1,800 + 2×600 + 2×1,200 + 2×320 + 2×600 + 2,000 + 2×800 + 1,200 + 4×400 + 1,800 + 2×800 + 1,950 + 600 = 19,590 per booth. Actual: 17,824.
- 12 textured sets, each with M256 and no emissive mask.
- 203 credits for the ten Phase 2 gear ids, plus the pilot's speakers.

#### RB3. REPLACES R3 C4 rows DJDeck.DeckBody, DJDeck.JogL / JogR, "DJDeck.DeckLights, NamePlate, GlowStrip, DeckSpot, CameraPoint" (R3 lines 368-370)
| DJDeck (template) | P (Phase 2) | `ServerStorage.Templates.Booth.DJDeck` (DeckBody, JogL, JogR; PrimaryPart DeckBody; pivot = the deck's bottom centre). world-builder clones it into each `Booth<i>` as `DJDeck` with `PivotTo(CFrame.new(cx, 4, −24.5))`, then adds `DeckLights` | — | 0 |
| DJDeck.DeckBody | R1 1,500 (1,371); C512 N512 R256 M256, no emissive | DJ console 8.000×4.000×3.000 (per-axis 8.363/8.389/7.150), x cx−4..cx+4, y 4..8, z −26..−23. Top surface: a plateau at y 7.65 (rim steps 7.1-7.2); only the knobs and faders reach 8.0. Wells (openings 1.91×1.54, floor y 6.80) centred at (cx ∓ 2.28, −24.5) | — | 24 |
| DJDeck.JogL / JogR | R1 small, 200 (193); C256 N256 R256 M256 | Platter 2.000×0.183×2.004 at (cx ∓ 2.28, 7.75, −24.5), resting on the plateau over the wells | spin `Fx.JogRps` about the part's own Y axis (the part centre is on the disc axis) | 18 |
| DJDeck.DeckLights | P | Neon Part 7×0.5×0.5 at (cx, 7.4, −22.75): top flush with the plateau 7.65, back face on the deck front z −23; colour = glow (rev 3.1: was y 7.75) | glow recolour (StageService); drop cycle (StageFx) | 0 |
| NamePlate, GlowStrip, DeckSpot, CameraPoint | P | Unchanged (A:1001-1004). NamePlate (y 4..6) sits on the deck front below the plateau | — | 0 |

#### RB4. REPLACES A:999 and A:1000
  - `DJDeck`: a clone of `ServerStorage.Templates.Booth.DJDeck` pivoted to (cx, 4, −24.5): `DeckBody` 8×4×3 MeshPart, x cx−4..cx+4, y 4..8, z −26..−23, top plateau y 7.65 (knobs and faders to 8.0); `JogL`/`JogR` at (cx ∓ 2.28, 7.75, −24.5) (rev 3.1).
  - `DJDeck.DeckLights`: Neon Part 7x0.5x0.5 at (cx, 7.4, −22.75), top flush with the plateau; colour = glow (rev 3.1).

#### RB5. REPLACES A:1011, A:1015, A:1017, A:1018 (AnchorRoot rows)
| Anchor_speakers | (cx, 4, −21.25) (rev 3.1: the stacks clear the Pyro Cannons by 0.09) |
| Anchor_mirrorball | (cx, 25, −45) = the ball centre (rev 3.1; chain up to the TopBeam underside y 36) |
| Anchor_fireworks | (cx, 15.5, −38.2) = the rack's base centre, flown on its cable in front of the backdrop (rev 3.1; the TopBeam spot was above the booth view) |
| Anchor_jumbotrons | (cx, 12, −38.2) = the frames' base centre, flown on two cables in front of the backdrop (rev 3.1; the old spot sat under the phone HUD row) |

#### RB6. REPLACES R3 C5 row `Assets.Accessories.DJHeadphones` (R3 line 382)
| `Assets.Accessories.DJHeadphones` | R1 | Cap 800 tris (782); C256 N256 R256 M256; no emissive mask.<br>Accessory (Hat) + Handle MeshPart 1.900×1.096×0.541, from a per-axis scale (2.1, 1.15, 1.15) so the cups reach the ears of a default R15 head (band 0.06 above the crown, cups ≈ 0.37 beyond the head sides).<br>Handle: Anchored false, Massless true, CanCollide/CanQuery/CanTouch false. `HatAttachment` at Handle-local (0, 0.394, 0).<br>No EmissiveTint: all 8 copies stay identical (one instanced group). The owner's glow lives on DeckLights, GlowStrip and the aura (rev 3.1) | — | 21 |

#### RB7. REPLACES the last sentence of R3 A2 "Batching" (R3 line 99)
No per-booth SurfaceAppearance edits (rev 3.1: the headphones carry no EmissiveTint).

#### RB8. REPLACES R3 B3 rows "Gear piece" and "DeckBody, JogL/R, Headphones" (R3 lines 263-264), plus a note after the table
| Gear piece | per C1 (300-2,000); ≤ 20,000 per booth (actual 17,824) | 512 | 512 | 256 | 256 on every textured mesh | none | no 2048 anywhere |
| DeckBody, JogL/R, Headphones | 1,500 / 200 / 800 | 512 (256 headphones, jogs) | 512 / 256 | 256 | 256 (all three) | none | |

Note (rev 3.1):
- **Metalness.** A textured import always brings a MetalnessMap, because Roblox splits glTF's packed metallicRoughness. Keep it everywhere, except clear it at socketing for classes marked "no" (wing tower, crowd near, crowd mid), as was done for FanRig_A.
- **Emissive.** Meshy PBR output has no emissive map (0 of 13), and emissive does not bloom at Threshold 1.6 (pilot check 5). The emissive column for venue props, arena props and VOLT is therefore optional. Where wanted, the mask is the asset's ColorMap or a Pillow image imported with the image batch (0 credits). Nothing that must read may depend on it.

#### RB9. REPLACES A:918 and A:922
| ledpanels (LED Wall) | FrameL, FrameR (MeshParts 4.500x7.668x1.113 at x ±7, base y 0), ScreenL, ScreenR (Parts #0B0716 3.400x6.440x0.500 at (±7, 3.834, 0.147)) | | `PanelGui` per screen: Face Back, PixelsPerStud 100 (340x644), LightInfluence 0, Brightness 1.2; `Backlight`, `Eq.Bar01..Bar12` (rev 3.1 screen brief) |
| jumbotrons | FrameL, FrameR (MeshParts 4.500x7.322x1.146 at x ±9.5, base y 0, eyelet on top), ScreenL, ScreenR (Parts #0B0716 3.380x5.780x0.500 at (−9.49 / +9.51, 3.541, 0.026)) | | `JumboGui` per screen: Face Back, PixelsPerStud 100 (338x578), LightInfluence 0, Brightness 1.2; `Backlight`, `Safe.Headshot` + `GlowRing`, `Safe.DisplayName`, `Safe.Combo` (rev 3.1 screen brief) |

#### RB10. REPLACES A:524 and A:528
| ledpanels | On each beat k, snap `PanelGui.Eq.Bar01..Bar12` heights (Size Y Scale) to 12 draws from `Random.new(TrackIndex × 100000 + k)` in `Fx.EqMinHeight..Fx.EqMaxHeight` (floor `Fx.EqDropMinHeight` inside that booth's drop). The same draws go to every booth and both screens. Every other beat when bpm ≥ `Motion.BeatHalveFromBpm`; under Reduced Motion, every other beat too. On that booth's drop downbeat, burst: centre-out to `Fx.EqMaxHeight` over `Fx.EqBurstBeats` in 6 pair steps (06/07 … 01/12), with one colour change to `Fx.EqBurstColor` and one back to `Fx.EqColor` at the next beat (governor). Reduced Motion: no wave; a `Motion.Settle` colour cross-fade instead. Hush: `Brightness` → `Fx.ScreenBrightness × Hush.LightFraction`, restored at the downbeat. In a Gap, and on booths outside the quality radius (A:551-553), the authored idle silhouette holds | — |
| jumbotrons | Written on change only. `Safe.DisplayName.Text` = the owner's DisplayName ("" if absent). `Safe.Headshot.Image` = `Players:GetUserThumbnailAsync(OwnerUserId, HeadShot, Enum.ThumbnailSize[Ui.JumboHeadshotSize])` (pcall, cached per user; on failure the disc stays). `Safe.Headshot.GlowRing.Color` = the `Content.Glows` hex of the booth's `Glow`. `Safe.Combo` Text and TextColor3 = label and hex of `Content.ComboTiers[RhythmMath.comboTier(booth Combo)]`, written only when the tier changes. Both screens identical. Hush dim as ledpanels | — |

#### RB11. REPLACES A:898-904 (camera frame acceptance)
**Camera frame acceptance** (rev 3.1).

**How it is checked.** world-builder checks every CameraPoint at 16:9 and at 844x390, with the camera at `CameraPoint.CFrame` and `Camera.Fov`:
- HUD rules: by projection (`Camera:WorldToViewportPoint`, DropGui safe area). An Edit capture has no HUD.
- Eye checks: a capture from a play session.

**Criteria:**
1. The DJ's torso (default R15 at DeckSpot) projects inside x 0.45..0.55, y 0.45..0.62, and no mesh in front of the DJ crosses that box.
2. Every gear piece (all 11 at level 1) shows at least 20 px of its own body at 844x390 (G5).
3. No ledpanels or jumbotrons `ScreenL`/`ScreenR` projects above Scale y 0.31 of the safe area (the HUD's top row).
4. Crowd heads run along the bottom edge.
5. The HeadlineScreen top band (y 26..34) is visible at 16:9. On phones, part of it sits behind the HUD row; accepted.
6. The front gear row (Bass Stack outer edges, x cx ± 11.25) spans ≥ 40% of the width at 16:9 and ≥ 35% at 844x390.

**Procedure.** Tune CameraPoint y/z and `Camera.Fov`, starting from lookAt((cx, 11, 10), (cx, 11, −40)) at Fov 50. That start is computed to pass 1-6:
- torso 0.55-0.61;
- Light Bar 11-22 pt from the top;
- jumbotron screens 130-181 pt;
- front row 38% / 46%.

Report the values. If not all six pass, keep 1, 2, 4, 3 in that order and return the numbers to the architect. A tune never moves a gear anchor.

#### RB12. REPLACES the A:930 bullet; ADDS a rule to R3 C2 (after R3 line 336)
- A:930: Footprint x ±11, z −44..−40, y 4..22. Nothing above y 22, so the HeadlineScreen band stays clear. From the Festival on, flown gear hangs in front of the facade (R3 C2).
- C2 rule (rev 3.1): from the Festival on, the fireworks rack (x ±4.25, y 15.5..17.61, z −39.34..−37.06) hangs in front of the facade. From the Stadium on, so do the jumbotron frames (x ±7.25..11.75, y 12..19.32, z −38.7..−37.55). The lit parts of the Festival FestoonLights, Stadium SpotLampL/R and Space Planet stay outside those boxes: at world y ≥ 19.6, or within x ±4.4..7.1 below that.

#### RB13. REPLACES R3 A6 `Sockets = { ... }` (R3 line 175)
```lua
  Sockets = {
    lightbars = { "Mount", "Bar1", "Bar2", "Bar3", "Cone1", "Cone2", "Cone3", "Cone4", "Cone5",
      "LightCone1", "LightCone2", "LightCone3", "LightCone4", "LightCone5", "CableTop" },
    haze = { "HazeL", "HazeR", "Nozzle", "Fx_Haze", "FogHiss", "CableTop" },
    speakers = { "StackL", "StackR", "ConeL", "ConeR", "Fx_Ripple", "Ripple", "SpeakerHum", "CableTop" },
    confetti = { "CannonL", "CannonR", "Fx_Confetti", "CableTop" },
    lasers = { "Body", "Heads", "Beam1", "Beam2", "Beam3", "Beam4", "Beam5", "Beam6", "LaserBeam1", "LaserBeam2",
      "LaserBeam3", "LaserBeam4", "LaserBeam5", "LaserBeam6", "LaserSpot", "CableTop" },
    ledpanels = { "FrameL", "FrameR", "ScreenL", "ScreenR", "PanelGui", "Backlight", "Eq", "Bar01", "Bar02", "Bar03",
      "Bar04", "Bar05", "Bar06", "Bar07", "Bar08", "Bar09", "Bar10", "Bar11", "Bar12", "CableTop" },
    mirrorball = { "Ball", "Chain", "BallLight", "Fx_Sparkle", "CableTop" },
    sparks = { "Base1", "Base2", "Base3", "Base4", "Fx_Spark", "CableTop" },
    fireworks = { "Rack", "Fx_Shell", "CableTop" },
    jumbotrons = { "FrameL", "FrameR", "ScreenL", "ScreenR", "JumboGui", "Backlight", "Safe", "Headshot", "GlowRing",
      "DisplayName", "Combo", "CableTop" },
    hologram = { "Figure", "Projector", "CableTop" },
    garage = { "StringBulbs", "BulbLight" }, club = { "NeonArch", "BackGlow" }, festival = { "FestoonLights" },
    stadium = { "SpotLampL", "SpotLampR" }, space = { "Stars", "Fx_Stars" },
  },
```

#### RB14. ADDS to R3 A3 item 4 (R3 line 107)
Both checks apply in every template and preview:
- Every `PanelGui` and `JumboGui` has SizingMode PixelsPerStud and PixelsPerStud 100.
- `PanelGui.Eq` holds `Bar01..Bar12` Frames. `JumboGui.Safe` holds `Headshot` (ImageLabel) and `DisplayName`, `Combo` (TextLabels, TextScaled false).

#### RB15. REPLACES the R3 E1 "Gear landing" row (R3 line 455) and the first bullet of R3 E7 (R3 line 544)
- E1: | Gear landing (cable, 12-stud drop, Settle) | Code tween. The cable runs from each CableTop to (x, max(`Stage.CableTopMinY`, anchor.y + `Stage.CableRiseStuds`), z). Gear in `Stage.HungGear` keeps its cables after landing and skips `Fx.GearLand`; under Reduced Motion its cables fade in with it (rev 3.1) |
- E7: - **One flash governor** in StageFx owns every brightness change. That covers Neon Color lerps, `SurfaceAppearance.EmissiveStrength` (no Phase 2 mesh has a mask, so this is VOLT and venue assets only), light Brightness, Decal swaps, screen `SurfaceGui.Brightness` and the equaliser colour (rev 3.1). It refuses a brightness extreme less than 1 / `Fx.MaxFlashHz` s after the previous one.

#### RB16. REPLACES A:566 and A:569; ADDS after A:564
- after A:564: `  - every SurfaceGui in the clone Enabled false (rev 3.1);`
- A:566: - **Tag** (rev 3.1). On goal change, camera-mode change or viewport resize, HoloShop places `DropGui.Hud.HoloTagButton`:
  - It projects the centre of the hologram clone's bounding box (`Model:GetBoundingBox()`) with `Camera:WorldToViewportPoint` into the DropGui safe area.
  - It clamps the tag centre to Scale x `Ui.TagBandMinX`..`Ui.TagBandMaxX` and y `Ui.TagBandMinY`..`Ui.TagBandMaxY`.
  - If the tag box then comes within `Ui.TagRingGapPx` of the BeatRing box, it moves up until clear, never above `Ui.TagBandMinY`.
  - A point behind the camera takes the band's centre.
  - The tag hides while CameraRig is not on the booth CameraPoint.
- A:569: - **The Taste:** on your first drop, clones every GearPreview at your anchors for `Fx.TasteBeats` (hologram look, SurfaceGuis off), then destroys them.

### FD4. Screen GUI brief: PanelGui and JumboGui
**Scope.** 8 SurfaceGuis: ScreenL and ScreenR of `Templates.Gear.ledpanels` and `.jumbotrons`, plus their GearPreview copies. Each template and its preview must match exactly. No TextBox, no input (Active false). ui-designer builds them; StageFx writes only what RB10 names.

**SurfaceGui settings (both kinds):**
- Face Back (+Z), SizingMode PixelsPerStud, PixelsPerStud 100. Canvas: 340×644 (PanelGui), 338×578 (JumboGui).
- LightInfluence 0. Brightness 1.2 (`Fx.ScreenBrightness`; below Bloom Threshold 1.6, so text stays crisp).
- AlwaysOnTop false, ZIndexBehavior Sibling, ClipsDescendants true.
- Enabled true. HoloShop turns it off in its clones.

**Safe insets.** Nothing but `Backlight` touches the canvas edge.
- PanelGui: content in x 0.06..0.94, y 0.03..0.97 (≈ 20 px all round). That clears rounded bezel corners up to radius ≈ 0.68 stud.
- JumboGui: x 0.06..0.94, y 0.08..0.965 (20 px at the sides and bottom, 46 px at the top under the chrome brackets).

**PanelGui:**
- `Backlight`: Frame, Size (1,0,1,0), #0B0716, ZIndex 0.
- `Eq`: Frame, Position (0.06,0,0.03,0), Size (0.88,0,0.94,0), BackgroundTransparency 1, ZIndex 1.
  - `Bar01..Bar12`: Frames, AnchorPoint (0,1), ZIndex 2, #2EF2FF flat (no gradient; the burst recolours it), BorderSizePixel 0.
  - Bar k Position (0.085714 × (k−1), 0, 1, 0), Size (0.057143, 0, h_k, 0): 17.1 px bars with 8.5 px gaps; Bar12 ends at 1.0.
  - Authored idle h_k (StageFx reads them at clone): 0.30, 0.42, 0.55, 0.66, 0.78, 0.88, 0.88, 0.78, 0.66, 0.55, 0.42, 0.30.

**JumboGui:**
- `Backlight`: Frame (1,1), #0B0716, ZIndex 0.
- `Safe`: Frame, Position (0.06,0,0.08,0), Size (0.88,0,0.885,0), transparent, ZIndex 1 (297×512 px).
  - `Headshot`: ImageLabel, AnchorPoint (0.5,0), Position (0.5,0,0,0), Size (0.78,0,0.4535,0) (232 px square), #1E1236, Image "", ScaleType Crop, ZIndex 2.
    - UICorner (0.5,0) (a disc).
    - UIAspectRatioConstraint 1.
    - `GlowRing`: UIStroke, Thickness 16, Color #FF3DA8, ApplyStrokeMode Border.
  - `DisplayName`: TextLabel, Position (0,0,0.485,0), Size (1,0,0.12,0). FontFace Sarpanch Bold (`Ui.FontLabels`), TextSize 52, #F2EEFF. TextScaled false, TextWrapped false, TextTruncate AtEnd, centred, Text "".
  - `Combo`: TextLabel, Position (0,0,0.62,0), Size (1,0,0.38,0). FontFace Michroma (`Ui.FontNumbers`), TextSize 150, #F2EEFF. TextScaled false, TextWrapped false, centred, Text "".
- Fixed TextSize everywhere (luau-notes "TextScaled traps"). Fallback font: `Ui.FontFallback`.

**TextBounds check (ui-designer).** On a preview clone parented to Workspace:
- "x4" must fit (TextBounds ≤ 297×194). Otherwise step TextSize down by 10 and report the value.
- 20 "W"s in DisplayName must truncate cleanly.
- Delete the clone afterwards.

**What reads where** (phone 844×390; screen sizes LED / jumbo):
| Camera | pt per stud (LED / jumbo) | Screen size (pt) | What reads |
|---|---|---|---|
| Booth CameraPoint, spec (Fov 45) | 10.3 / 9.8 | 35×66 / 33×57 | equaliser motion and colour; headshot disc ≈ 23 pt with the glow ring; Combo "x1".."x4" at ≈ 14.7 pt em in the tier colour. DisplayName (≈ 5 pt) does not read on phones; at ≈ 14 px on 1080p desktop it does |
| Tune start (Fov 50, y 11) | 9.2 / 8.7 | 31×59 / 29×50 | same; Combo ≈ 13 pt em |
| Drop punch (Fov −6, 0.35 s) | ×1.17 | | same |
| Intro / Moving Day (14 studs back) | ×0.78 | | equaliser, colours; Combo ≈ 10-11 pt (borderline) |
| WideShot / Lineup (Fov 60, ≈ 138 studs) | ≈ 2.4 | 8×16 / 8×14 | colour only |
| Neighbour booths | as yours | | same; on Low, their equalisers hold idle |
| Panel icons (ViewportFrame) | — | — | not a target; if a SurfaceGui draws there, it shows the idle state |
| HoloShop hologram, Taste | — | — | GUIs off |
| Rev 3 look captures (Studio Fov 70) | 6.1 / 5.2 | 21×39 / 18×30 | not a game camera |

"Showcase" is a DevHooks state, not a camera: it uses the active camera. On phones the HUD's ComboLabel can overlap the lower-left of the right LED screen; the equaliser reads around it.

### FD5. Follow-ups
#F1 [MEDIUM]: Mirror ball chain too short for the rev 3.1 anchor
Location: ServerStorage.Templates.Gear.mirrorball.Chain and ReplicatedStorage.Assets.GearPreview.mirrorball.Chain
Expected: Cylinder Size (9.5, 0.4, 0.4) at (0, 6.25, 0) × Angles(0,0,π/2), `CableTop` at (0, 11, 0)   Actual: Size (6.5, 0.4, 0.4) at (0, 4.75, 0); CableTop (0, 8, 0)
Impact: at Anchor_mirrorball y 25 the ball would hang from nothing
Fix: world-builder — patch both copies (chunk with the GameId/PlaceId assert), then re-run p2-socket-6a (template ≡ preview)

#F2 [MEDIUM]: Screen GUIs are FixedSize placeholders
Location: Templates.Gear.ledpanels/jumbotrons ScreenL/ScreenR PanelGui/JumboGui + 4 GearPreview copies
Expected: FD4   Actual: FixedSize 340×644 / 338×578, Bars directly under PanelGui, "DJ NAME", "COMBO x0", GothamBold 40, square headshot
Impact: placeholders ship; RB10 paths do not exist
Fix: ui-designer — rebuild all 8 per FD4 and run the TextBounds check; world-builder re-runs 6a

#F3 [HIGH]: HoloTagButton lands off-screen, under the HUD, or on the BeatRing
Location: HoloShop (A:566), DropGui.Hud.HoloTagButton
Expected: RB16 clamp   Actual (spec camera, phone): Light Bar tag ≈ 9 pt (half off the top); haze, speakers, confetti and sparks tags at 332-344 pt over the ring (224-328)
Impact: the first purchase (FirstGear, ≈ 0:30) is half hidden, and a tag over the ring steals beat taps
Fix: luau-scripter — implement RB16 with the Ui.TagBand* keys; ui-designer verifies at 844×390 and 16:9

#F4 [MEDIUM]: Hologram and Taste clones show screen content
Location: HoloShop clones of Assets.GearPreview
Expected: every SurfaceGui Enabled false before parenting   Actual: templates ship Enabled true
Impact: bright bars and a disc float over the ForceField hologram
Fix: luau-scripter — RB16 addition

#F5 [MEDIUM]: StageFx screen drivers
Location: StageFx (A:524, A:528)
Expected: RB10 exactly; event-driven, no per-frame GUI writes (spec S:176); through the flash governor   Actual: rev 2 text
Impact: wrong paths or a per-frame cost
Fix: luau-scripter — build per RB10. Edge cases: owner leaves mid-drop (gear destroyed, drop the state); thumbnail failure; Gap; ≥ 150 BPM

#F6 [LOW]: Socket semantics
Location: StageService.applyGear, StageFx
Expected:
- Clone with PivotTo(Anchor WorldCFrame); find children by name, never from C1 numbers.
- Emitter = the ParticleEmitter child of each Fx_* / Nozzle attachment (speakers: `Ripple`). Base rates read at clone (Fx_Haze 3, Fx_Sparkle 6). Burst emitters Rate 0, fired with :Emit.
- Cone pulse from `BaseSize`.
- Mirror ball spins about the vertical axis through the pivot (the part centre lies on it); jogs spin about their own Y.
- Hologram pulse: Figure Size × s and CFrame y = 0.461 + 4.6155 s, with s ≤ 1 + Motion.BeatScaleMax. Never read the hologram model's GetPivot after a pulse; use the anchor.

Actual: R3 text
Impact: wobble or misplacement
Fix: luau-scripter — as Expected

#F7 [MEDIUM]: Flown gear needs its cables
Location: StageFx gear landing (RB15)
Expected: Stage.HungGear (jumbotrons, fireworks) keep their CableTop cables and skip Fx.GearLand   Actual: cables only while landing
Impact: screens and rack float with no support
Fix: luau-scripter — RB15

#F8 [LOW]: Headphones carry no tint
Location: StageService.placeAtDeck
Expected: clone + AddAccessory (pcall; re-added on CharacterAdded); no SurfaceAppearance write   Actual: C5 asked for EmissiveTint
Impact: none for the player; keeps one instanced group
Fix: luau-scripter

#F9 [LOW]: DJ clip hand targets (Phase 3)
Location: ServerStorage.AnimSaves DJ_Groove
Expected: right hand on the JogL top (cx − 2.28, 7.84, −24.5), left hand on the mixer (cx, 7.65..8.0, −24.5). The near jog edge is 2.5 studs ahead of the root (DeckSpot z −28): lean ≈ 15-20°, or the hands hover (D7)   Actual: unauthored
Impact: cosmetic
Fix: luau-scripter (Phase 3)

#F10 [MEDIUM]: Phase 0 booth build with rev 3.1 numbers
Location: Workspace.Map.Booths.Booth1..8
Expected:
- DJDeck cloned from Templates.Booth.DJDeck at (cx, 4, −24.5);
- DeckLights at (cx, 7.4, −22.75);
- AnchorRoot rows per RB5;
- camera tuned per RB11 with a play-session capture at 844×390.

Actual: not built
Impact: gear and screens land where FD1 says they must not
Fix: world-builder (Phase 0)

#F11 [LOW]: Asserts and manifest
Location: ServerScriptService.Main (R3 A3), ReplicatedStorage.Shared.Config.Assets
Expected: RB13 Sockets; RB14 check   Actual: Sockets placeholder
Impact: AssetAudit cannot catch a missing GUI child
Fix: luau-scripter

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES |
|---|---|---|---|---|
| StageService | R3 A4; C5 tint on attach | No headphones tint (F8). applyGear unchanged (the anchors are world data) | Assets.Accessories, AnchorRoot | — |
| StageFx | A:524, A:528; R3 E1, E7 | RB10 drivers, hush screen dim, HungGear cables (RB15), F6 semantics | new Fx/Stage rows, Content.ComboTiers/Glows/Palette, RhythmMath.comboTier, booth OwnerUserId/Glow/Combo/DropStartBeat/DropEndBeat, TrackIndex | owner leaves; thumbnail error; 20-char names; Low quality; ≥ 150 BPM; Gap |
| HoloShop | A:560-570; R3 A1 #11 | GUIs off in clones; tag rule (RB16) | Ui.TagBand*, Ui.TagRingGapPx, BeatRing rect, CameraRig mode | anchor behind the camera; resize |
| Main | R3 A3 | A3 #4 addition (RB14); #3 uses the filled Sockets | Assets.Sockets | — |
| Assets | R3 A6 placeholder | Sockets filled (RB13) | — | — |
| Balance | R3 A5 | 14 new keys | — | — |

## Data Flow and Config (new rows only)
**Data Flow:** unchanged. No remote, payload or server-written attribute changes. The client reads only replicated attributes that already exist.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Fx.ScreenBrightness | number | 1.2 | StageFx | screen GUI brightness; × Hush.LightFraction in the hush; under Bloom 1.6 |
| Fx.EqMinHeight / EqMaxHeight / EqDropMinHeight | number | 0.12 / 1 / 0.45 | StageFx | per-beat bar range (Scale of Eq); a louder floor in that booth's drop |
| Fx.EqBurstBeats | number | 1 | StageFx | centre-out burst on a drop downbeat |
| Fx.EqColor / EqBurstColor | string | "LaserCyan" / "PerfectGold" | StageFx | Content.Palette keys |
| Ui.JumboHeadshotSize | string | "Size150x150" | StageFx | Enum.ThumbnailSize name; the disc is ≤ 80 px on 1080p |
| Ui.TagBandMinX / TagBandMaxX / TagBandMinY / TagBandMaxY | number | 0.23 / 0.77 / 0.37 / 0.52 | HoloShop | tag-centre clamp: below the HUD row (0.307), clear of the side columns |
| Ui.TagRingGapPx | number | 8 | HoloShop | a tag never covers the ring |
| Stage.HungGear | {string} | {"jumbotrons", "fireworks"} | StageFx | flown gear keeps its cables and skips Fx.GearLand |

`Fx.EmissivePulseMax` / `EmissivePulseMaxRm` stay; they now govern only later emissive assets (VOLT).

## Existing System Interactions
- **StageService applyGear, applyVenue, clear:** flown gear is an ordinary clone. Venue swaps never touch it: the rack's back at −39.34 clears the venue limit of −39.5.
- **Venue templates (Phase 4):** the RB12 rule.
- **CameraRig:** no code change; RB11 may change CameraPoint and Camera.Fov.
- **Hud:** unchanged. HoloShop reads the BeatRing rect, and the tag band follows the HUD layout.
- **Flash governor:** owns screen brightness and the equaliser colour: one dim plus one restore, and one burst colour in plus one out, per drop.
- **Quality and Reduced Motion:** equaliser updates follow the existing full-fx radius. Reduced Motion halves them and swaps the burst wave for a cross-fade.
- **Showcase:** shows all flown gear.
- **AssetAudit:** uses the RB13 Sockets.
- **Unchanged:** lights budget, CrowdFx, data and kid safety. DisplayName and the headshot are Roblox's own; nothing typed by a player.

## Build Order
1. **Game Master.** Paste RB1-RB16 as revision 3.1 and file this report. Update meshes.json: add metalness 256 to the ledpanels maps, and refresh the socketing text for mirrorball, speakers, fireworks and jumbotrons. Run the Studio steps after Aiden's place save (gate #16).
2. **world-builder:** F1.
3. **ui-designer:** F2, then world-builder re-runs 6a.
4. **roblox-playtester:** walkthrough steps 1-17; step 18 reports "skipped: no Map".
5. **Phase 0:**
   - luau-scripter: F3-F8 and F11 with the scripts;
   - world-builder: F10 (booths plus the RB11 tune);
   - a play-session capture;
   - walkthrough step 18.
6. **Later phases:** F9 in Phase 3, the RB12 rule in Phase 4.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Gear per booth | 31 (unchanged) | Chain is still one part |
| DJDeck + DeckLights | 4 (unchanged) | |
| Hung cables | 0 | Beams: 3 per booth when owned; on Low, only your booth's show |
| Total change | 0 | B5 stands: 731 of 900 worst case |

## PLAY-TEST WALKTHROUGH
Goal: Prove that the Phase 2 templates in the open "music game" session match revision 3.1. Structure only; no gameplay change.
Proof: the string returned by the step 17 chunk (execute_luau, datamodel_type "Edit", read-only, opening with `assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)`). Expected "ok" (0 fails), within 30 seconds of the last step.
Controls: none (Edit only, no play session).
Hazards per zone: none (no Workspace.Map).

**Tolerances.** Sizes ±0.005, positions ±0.01. "AABB" means world-axis extents in the template frame (model pivot at identity).

Steps:
1. `ServerStorage.Templates.Gear` and `ReplicatedStorage.Assets.GearPreview` each hold 11 Models with every GetPivot() = identity.
   - BaseParts: lightbars 4, haze 2, speakers 4, confetti 2, lasers 2, ledpanels 4, mirrorball 2, sparks 4, fireworks 1, jumbotrons 4, hologram 2.
   - `Templates.Booth.DJDeck` has 3; `Assets.Accessories.DJHeadphones` has 1 Handle.
2. **lightbars.**
   - Mount AABB 16.500×1.361×1.387, centre (0, −0.681, 0).
   - Bar1/2/3: Neon, Size (4, 0.5, 0.5), at (−4.95 / 0 / 4.95, −1, 0.75).
   - Cone1..5 at (−8 + 4(n−1), −1, 1.05).
   - LightCone1..5: Attachment1 nil, Enabled false.
   - CableTop (0,0,0).
3. **haze.**
   - HazeL/R AABB 1.393×1.540×2.000, centres (∓6, 0.770, 0).
   - Nozzle at (∓6, 0.755, 1.020) with Fx_Haze Rate 3.
   - CableTop (∓6, 1.540, 0); FogHiss in HazeL.
4. **speakers.**
   - StackL/R AABB 4.500×7.836×3.878, centres (∓9, 3.918, 0).
   - ConeL/R AABB 2.298×2.286×1.070, centres (−9.05 / 8.95, 5.5, 1.27), each with BaseSize.
   - Fx_Ripple > Ripple; SpeakerHum; CableTop (∓9, 7.836, 0).
5. **confetti.**
   - CannonL/R AABB 1.453×3.000×1.442, centres (∓3.5, 1.5, 0).
   - Fx_Confetti at (∓3.5, 2.96, 0), Texture rbxasset://textures/particles/SquareParticle.png.
   - CableTop (∓3.5, 3, 0).
6. **lasers.**
   - Body AABB 6.167×2.491×3.500 at the origin.
   - Heads: Neon, (5, 0.5, 0.5) at (0, 0, 1.9).
   - Beam1..6 at x −2.05/−1.23/−0.41/0.41/1.23/2.05, y 0, z 2.15.
   - LaserBeam1..6: Attachment1 nil. LaserSpot in Body. CableTop (0, 1.245, 0).
7. **ledpanels.**
   - FrameL/R AABB 4.500×7.668×1.113, centres (∓7, 3.834, 0).
   - ScreenL/R: Part, #0B0716, Size (3.400, 6.440, 0.500), at (∓7, 3.834, 0.147).
   - CableTop (∓7, 7.668, 0).
8. **mirrorball (after F1).**
   - Ball AABB 2.663×3.000×2.680, centre (0, 0.158, 0).
   - Chain: Cylinder, AABB 0.4×9.5×0.4, centre (0, 6.25, 0). CableTop (0, 11, 0).
   - BallLight; Fx_Sparkle at (0,0,0), Rate 6.
9. **sparks.**
   - Base1..4 AABB 1.423×1.500×1.443, centres (−9 / −1.5 / 1.5 / 9, 0.75, 0).
   - Fx_Spark at (x, 1.48, 0); CableTop (x, 1.5, 0).
10. **fireworks.**
    - Rack AABB 8.500×2.111×2.288, centre (0, 1.056, 0).
    - Fx_Shell at (−2.05 / 0 / 2.05, 2.111, 0); CableTop (0, 2.111, 0).
11. **jumbotrons.**
    - FrameL/R AABB 4.500×7.322×1.146, centres (∓9.5, 3.661, 0.073).
    - ScreenL (3.380, 5.780, 0.500) at (−9.49, 3.541, 0.026); ScreenR at (9.51, 3.541, 0.026).
    - CableTop (∓9.5, 7.322, 0.073).
12. **hologram.**
    - Figure: Neon #2EF2FF, Transparency 0.35, TextureID "", no SurfaceAppearance; AABB 6.001×9.231×2.254, bottom y 0.461.
    - Projector AABB 3.969×0.480×4.000, centre (0, 0.240, 0).
    - PrimaryPart Figure; CableTop (0, 9.692, 0).
13. **DJDeck.** DeckBody AABB 8×4×3, centre (0, 2, 0); JogL/R AABB 2.000×0.183×2.004, centres (∓2.28, 3.75, 0).
14. **DJHeadphones.**
    - AccessoryType Hat.
    - Handle Size (1.900, 1.096, 0.541); Anchored false, Massless true, CanCollide false.
    - HatAttachment at (0, 0.394, 0).
15. **SurfaceGuis (after F2).** All 8:
    - PixelsPerStud 100, Face Back, LightInfluence 0, Brightness 1.2.
    - `Eq` at (0.06, 0.03), size (0.88, 0.94). Bar k X Scale 0.085714 (k−1), width 0.057143, heights = the idle list.
    - `Safe` at (0.06, 0.08), size (0.88, 0.885). Headshot (0.78, 0.4535) with GlowRing Thickness 16. DisplayName TextSize 52, TextTruncate AtEnd. Combo TextSize 150, or ui-designer's reported value. TextScaled false on both.
16. **General.**
    - A2 properties on every BasePart (the Handle excepted by design).
    - No Script and no TextBox under any template.
    - Template ≡ preview (6a signature).
    - Every RB13 Sockets name exists under each gear template and its preview.
17. Return "ok", or the first failing path and values.
18. **Phase 0 only.** On Booth4 (cx −12):
    - AnchorRoot: Anchor_speakers (−12, 4, −21.25), Anchor_mirrorball (−12, 25, −45), Anchor_fireworks (−12, 15.5, −38.2), Anchor_jumbotrons (−12, 12, −38.2).
    - DJDeck pivot (−12, 4, −24.5); DeckLights at (−12, 7.4, −22.75).

Abort if any of these holds: Templates or GearPreview is missing (place unsaved, gate #16); a MeshId differs from art/meshy/meshes.json; Studio is in a play session.

## Risk Areas
- **Camera tune on other aspects (19.5:9, 4:3) (MEDIUM).** Mitigation: the RB11 priorities, plus a report-only 1024×768 capture.
- **HeadlineGui RivalPanel (VOLT) on phones (MEDIUM).** Only the wall's top ≈ 5 studs (Scale y ≈ 0-0.23) shows above the HUD row and over the facade. Check its placement in the Phase 0 capture; if it fails, it returns to the architect.
- **Flown gear can read as floating, and the fireworks cable crosses the laser Heads (LOW-MEDIUM).** Mitigation: HungGear cables plus the eyelets. If the Phase 0 capture reads badly, move the rack's CableTop to its ends.
- **Facade occlusion at venues 3-5 (LOW).** Covered by the RB12 rule.
- **Fonts and thumbnails (LOW).** Fallback font, the TextBounds check, pcall and a cache.
- **Edit captures disagree on whether SurfaceGuis render (LOW).** World-builder saw none; report 08 #26 saw them. Check Face and Enabled, and judge the look in a play session.
- **Fireworks' soft front is now mid-frame (LOW).** Accepted. A ≈ 10-credit retexture stays available under Aiden's veto #17.
- **Tag band constants follow the HUD layout (LOW).** If ui-designer moves the top row, keep them in step.

## WAITING ON AIDEN
- None
No reroll is recommended, so nothing new is added to the open contact-sheet veto (state.json #17, gate `genre`). For that veto, the costs are a wider headphone reroll at ≈ 21 credits and a fireworks retexture at ≈ 10, out of 542 left. Gate #16 (place save) still precedes F1 and F2.

ARCHITECTURE COMPLETE
