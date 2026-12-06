# Giant Pumpkin Weigh-Off v2, Drop 3 "room to breathe": experience handoff (build)

Run: giant-pumpkin v2 drop 3 "room to breathe" · experience-designer, Mode build · 2026-10-14
Inputs: architecture-v2-drop3.md (E.5, B2, C3, C4, F Test 5, decisions 1-20), reports/v2/80 (HANDOFF FOR THE EXPERIENCE-DESIGNER),
reports/v2/79 and 81 (NAMES), the approved board (art/board-drop3, Aiden's pick A "The Green", Farmstead, quiet edges) and spec reports/v2/76.
Build record: `ui/v2-d3-01-fx.luau` ... `ui/v2-d3-06c-plates-names.luau` (the write chunks as run, in order) and `ui/v2-d3-99-verify.luau` (checks).
Captures: `reports/v2/83-design-captures/`.

**Nothing here needs new code.** luau-scripter already wrote every driver (StageService, Podium, CountrysideLife; reports/v2/80), and
a play session in the Drop 3 layout showed each one finding and filling these Names (section 5). The scripter has only the small
follow-ups in section 6.

---

## 1. What was built, and where it lives between sessions

| Name (all under `Workspace.Map` unless noted) | Class | Swap status |
|---|---|---|
| `FairPaths.FairArch.SignBoard.SignGui` + `TitleLabel` (+ `Rule`, `Outline`) | SurfaceGui, TextLabel | rides with the D3 FairArch (no mark) |
| `Hub.Signpost.Board_<Stall/Stage/Patches/Records>.FrontGui` / `BackGui`, each + `Picture`, `WordLabel` (+ `Edge`, `Tip` with `ChevronUpper/Lower`) | SurfaceGui, ImageLabel, TextLabel | ride with the D3 Signpost |
| `Hub.RecordsBoard.BoardFace.BoardGui.SubTab`, `SubTabShadow` | Frame | new D3 children (D3 = true) |
| `Hub.RecordsBoard.BoardFace.BoardGui.SubLabel` | TextLabel | stage A's D3 child, re-laid |
| `...BoardGui.Title.Drop3Scale`, `...RowStrip1..3.Drop3Scale`, `...Row1..3.Drop3Scale` | UIScale | new D3 children |
| `Hub.Podium.Plate1..3.PlateGui.GrowerMark` | TextLabel | new D3 child (D3 = true) |
| `...PlateGui.NameLabel / LbsLabel / EmptyLabel.Drop3Scale` and `.Drop3Fit` | UIScale, UISizeConstraint | new D3 children |
| `...PlateGui.SunHat.Drop3Shape` (+ `Drop3Scale` on Plate3) | UIAspectRatioConstraint (+ UIScale) | new D3 children |
| `ReplicatedStorage.Assets.Fx.ChimneySmoke` (emitter `Smoke`), `Assets.Fx.PondRipple` (emitter `Ring`) | Attachment + ParticleEmitter | permanent (outside Map) |
| `ReplicatedStorage.Assets.Props.Bird` | UnionOperation | permanent (outside Map) |

- After this session's `undo`, the 34 new D3 children wait in `ServerStorage.Drop3Stage.New` beside the 70 earlier pieces (status: 104 staged
  pieces, 303 parts; 484 parts under Map; no tag under ServerStorage). `apply` installs them where they belong.
- **Edits to Drop 2 children** (they stay in both layouts): RowStrip1..3, Row1..3 and Title were re-anchored (AnchorPoint plus the matching
  Position); on each plate NameLabel, LbsLabel and SunHat were re-anchored at their centre line and their centre Y became a Scale+Offset line
  through two points (the Drop 2 value at 120 px and the Drop 3 value at the plate's height), and the Medal's height likewise. In the Drop 2
  layout every one of the 58 GUI elements on the three plates and the board draws exactly as before: a before/after dump of AbsolutePosition,
  AbsoluteSize, Visible, ZIndex, TextSize and Text showed 0 differences. The swap inventory cannot see GUI properties, so this dump is the proof.
- No script, remote, data, part or Lighting was touched. Nothing was saved or published.

## 2. Each element: driver, behaviour, motion, sound, FX, test Name

| Element | Driver | Behaviour | Motion | Sound | FX |
|---|---|---|---|---|---|
| `FairArch.SignBoard.SignGui.TitleLabel` | StageService.writeStaticSigns (Text.ArchTitle), once at boot | "Giant Pumpkin" / "Weigh-Off" on two lines, Luckiest Guy 70, fair red #c8473a, soft ink outline, on the Front face (looks west down the road) | none | none | none |
| `Signpost.Board_*.{FrontGui,BackGui}.WordLabel` | StageService.writeStaticSigns (Text.SignpostStall/Stage/Patches/Records), once | Nunito Heavy, ink; 64 px (Seeds, Patches, Records), 48 px (Weigh-Off) | none | none | none |
| `Signpost.Board_*.{FrontGui,BackGui}.Picture` | static (no script) | SeedBag, Bell, Pass_ExtraSlot (a plot), Rosette_Gold, 124 px beside the red tip at the end that points at the place | none | none | none |
| `BoardGui.SubLabel` (+ `SubTab`, `SubTabShadow`) | StageService.writeStaticSigns (Text.BoardSubtitle), once | "Players' best", Nunito ExtraBold 44, fair red on a cream tab hanging from the red title band | none | none | none |
| `BoardGui.Title` / `Row1..3` | StageService (unchanged) | Drop 3 only: the title 85% (49.3 px, raised inside the band), rows 96% (38.4 px), so the tab fits | none | none | none |
| `PlateGui.GrowerMark` | Podium.writePlate: Visible on a grower's plate (userId 0) with Copy.PlateGrowerMark; hidden on players' and empty plates | "Fair grower", Nunito ExtraBold, fair red, left-aligned under the name: 32 px on Plate1/2, 22 px on Plate3 | appears with its plate (no own motion) | none | none |
| `PlateGui.NameLabel` (Drop 3) | Podium.writePlate (unchanged) | 46 px x Drop3Scale 2.0 = 92 px, width capped by Drop3Fit (138 px unscaled = 276 px drawn); a name wider than the plate ends in "..." | unchanged | unchanged | unchanged |
| `PlateGui.LbsLabel` (Drop 3) | Podium.writePlate (unchanged) | 45.6 px on Plate1/2, 30 px on Plate3 | unchanged | unchanged | unchanged |
| `PlateGui.EmptyLabel` (Drop 3) | Podium.writePlate (unchanged) | "Your giant could be here" on two lines, 50 px (Plate1/2), 43.9 px (Plate3) | unchanged | unchanged | unchanged |
| `PlateGui.SunHat` (Drop 3) | Podium.writePlate (unchanged) | sits at the lbs row's right end (Drop 2: top right); Plate3's at 80% | unchanged | unchanged | unchanged |
| `Assets.Fx.ChimneySmoke` | CountrysideLife.attachFx: Fx.attach at each `ChimneyTop` (template CFrame ignored) | a thin warm-grey wisp leaning with the fair's leaf wind (-X, +Z): Rate 2, life 4.5-5.5 s, 0.9 to 3.6 studs, smoke_main.dds | continuous | none | B8: chimney 2/s |
| `Assets.Fx.PondRipple` | CountrysideLife.attachFx: Fx.attach on each Duck part at THIS template's CFrame | soft flat rings at the waterline (Position (0, -0.46, 0) = 0.04 above the water), expanding 0.9 to 2.7 studs over 2.4-3 s; the rings stay where they form, so a swimming duck leaves a short wake; explosion01_shockwave_main.dds | continuous | (CountryQuack is CountrysideLife's) | B8: 1/s a duck, 3/s |
| `Assets.Props.Bird` | CountrysideLife.buildBirds: 7 clones in `ClientFx.Country`, shown only during a flight within 300 studs | 1.5 x 0.5 x 1.5 voxel union (dark body, lighter wings), front -Z, inert, no shadow | whole-body bob and roll at BirdFlapHz (code's) | none | none |

Every template ships Enabled false with the house attributes (BurstDefault 0, Emission "Point", Use, BurstShare 1 on each emitter).

## 3. Audience spots and measured sizes (for roblox-playtester Test 5)

Method (`ui/v2-d3-99-verify.luau`, section 3): a player's feet at the spot, the Classic camera 12.5 studs behind a focus 4.5 studs above the
feet, pitched 10 / 15 / 20 degrees down, vertical FOV 70 on 844 x 390; a label's on-screen TextSize is the projected height of a
TextSize-tall segment at its centre (rendered size = TextSize x every UIScale above it).

| Text | Audience spot | 844 x 390 size (10 / 15 / 20 deg) | 14 px |
|---|---|---|---|
| Plate1-3 `NameLabel` (92 px) | on the ViewMark, facing the podium | 15.1 / 14.8 / 14.6 (Plate1, Plate2), 14.9 / 14.5 / 14.2 (Plate3) | yes |
| same, camera swung to put a side plate in the middle | ViewMark | Plate2 14.1 / 13.8 / 13.7, Plate3 13.4 / 13.2 / 13.0 | info |
| `GrowerMark` | ViewMark | 5.2 / 5.1 / 4.9 (Plate1/2), 3.5 / 3.4 / 3.3 (Plate3); on a 1920 x 1080 desktop x 2.77: about 14 (Plate1/2) and 9 (Plate3) | no (see report ISSUES #2) |
| `LbsLabel` | ViewMark | 7.3 / 7.1 / 6.9 (Plate1/2), 4.8 / 4.6 / 4.5 (Plate3) | info (not required) |
| `BoardGui.SubLabel` | at the board, 2 studs in front of its centre | 14.9 / 15.2 / 15.5 | yes |
| same | 4 studs in front | 13.0 / 13.3 / 13.6 | info |
| `BoardGui.Title` | 2 / 4 studs | 17.0-18.0 / 14.9-15.8 | yes |
| `SignGui.TitleLabel` | on the road 10 / 20 studs west of the arch, facing it | 21.8-27.6 / 14.1-17.1 | yes |
| Signpost `WordLabel` | on the green 6 / 10 studs in front of a board face | 7.2-10.7 / 6.0-8.8 | no (see report ISSUES #1) |
| Signpost `Picture` (124 px) | same | 17.5-20.8 / 14.9-17.1 | the picture is the sign (principle 2) |

The weigh-in shot (WeighCameraMark) sees the plate names at about 12 px; the architecture asks for the ViewMark only.
No TextBox in any new GUI. Text fits (TextBounds with samples): "Mabel" 203 px of 276, "Fern" 147, "Partydude896" truncates ("Party...");
lbs "123,456 lbs" 187 of 276; "Fair grower" 132 (Plate1/2) and 92 (Plate3); the arch's two lines 508 x 134 in 664 x 138; "Players' best" 199 of 236.

## 4. The swap rules as applied

- A SurfaceGui on a Drop 3 piece (arch, signpost boards) carries no mark and rides with its piece.
- Every new instance added to a Drop 2 piece got `D3 = true` at birth (34 of them); undo staged all of them, apply installs them.
- Edits to existing Drop 2 GUI children keep the Drop 2 rendering identical (section 1), so a Drop 2 hotfix shows the old board and plates.
- `Assets.Fx` and `Assets.Props` additions are permanent; CountrysideLife stays quiet in the Drop 2 layout.
- Round trip after this session's undo: `world/d3-01-inventory.luau` pages 1-4 (pasted byte-checked), assembled to 3,327 entries,
  compared with `world/d3-drop2-inventory.json`: ROUND TRIP: EQUAL (exit 0).

## 5. Seen working in play (Drop 3 layout, two sessions, both stopped, Studio in Edit)

- Rendering: RenderStepped about 25/s, viewport 296 x 481 (it rendered; the scripter's "not rendering" did not recur after front.ps1).
- StageService wrote "Giant Pumpkin Weigh-Off", the four words on both faces of every board, and "Players' best".
- Podium filled the three plates with the fair's growers at boot: Mabel 900, Theo 350, Fern 120, each with "Fair grower" visible, the hat
  and the straw face.
- CountrysideLife: ActiveMovers 12; one ChimneySmoke attached; PondRipple on all three Duck parts at local (0, -0.46, 0), world y 0.04;
  a flight of the flock 13 s in: 7 `Bird` copies in `ClientFx.Country`, fading in, heading along BirdLoop.
- Console: only "PlayerData: mode Memory". No Fx warning, no CountrysideLife warning.

## 6. Questions and small follow-ups for luau-scripter (none blocks)

1. **Content comment (no behaviour change):** `Content.FairGrowers` says "Names of 9 characters or fewer fit beside the sun hat on a podium
   plate". In Drop 3 a plate name is 92 px wide-capped at 276 px: about 5-6 letters show whole (Mabel 203 px). Please reword the comment
   (and decision 14 #6's live-ops note) next time Content is touched: "Names of 5 letters fit whole on a Drop 3 plate; longer ones end in ...".
2. **Podium's grower width rule** (name ends left of the hat) still computes and is right in Drop 2. In Drop 3 the D3 width cap (138 px
   unscaled) is narrower than both widths and the hat sits in the lbs row, so the rule changes nothing there. Keep it; no change needed.
3. **The PondRipple offset** is the template's own CFrame, (0, -0.46, 0), not the (0, -0.5, 0) your handoff suggested: 0.04 above the
   still water, so the rings never sit under the surface.
4. **Optional, Game Master's call:** if a scale picture and a plain plot picture are uploaded (report ISSUES #6), swap `Picture.Image` on both
   faces of `Board_Stage` and `Board_Patches` (4 ImageLabels; a property edit on a Drop 3 piece, no code).

## 7. Not built, on purpose

- No BackGui on the arch: the spec names the Front face only, and from the green the arch's back is 140+ studs off (about 4 px).
- No new ScreenGui, no TextBox, no new sound key, no new motion token.
