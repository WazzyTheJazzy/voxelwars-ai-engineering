# Giant Pumpkin v2 Drop 4.1 "The fair comes alive": experience handoff (build step 1)

Run: giant-pumpkin v2 drop 4.1, build step 1 (experience-designer, Mode build), 2026-10-16.
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697). Nothing was saved or published, and no play session was started.
Architecture: `T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md` (A1-A6, B1-B7, UI Brief, Signature Moments, Mobile Checklist, Game Master decisions 1-8).
Look: the shipped language of v361 (palette, Luckiest Guy and Nunito, the painted kit of Shadow + Face, paper chips, wooden signs, motion tokens, sound kit). No new board.

Replay files, all under `T-Interactive/games/giant-pumpkin/ui/`, each equal to the chunk that ran:
- writes (each starts with the place guard): `v2-d41-01` backdrop, `02` LoadingGui shell, `03` Programme + Lead, `04` List, `05` Footer, `06` the Name rename, `07` look fixes 1 (bunting, Fit scale, Plain emblem), `08` look fixes 2 (heading 22, Skip 44), `09` FolkBadge, `10` FolkSay, `11` GrowerSign, `12` TrolleyCard (S1) + TalkButton (S2), `13` FolkSay width, `14` mobile fixes, `15` FolkSay PopScale;
- reads: `00a`-`00i`;
- checks: `98` (mobile check, pass 1), `98b` (pass 2), `98c` (world text), `99` (verify);
- capture rigs: `90`, `90b`, `90c`, `90d`, `92`; `91` holds the 21 short calls that are not files of their own (rig modes, two camera moves, the cleanup), verbatim;
- `97` rollback (not run).

Captures: `reports/v2/142-design-captures/` (JPEG, 2556 x 1153 viewport crops by `world/d4-62-capture-jpg.ps1`; the MCP's `screen_capture` does not draw CoreGui previews).

This is the contract the luau-scripter wires: LoadingScreen (step 1), and GrowerBeds, FairFolk, FolkTalk, FairLife and the S1/S2 code (step 2). Each element says what drives it, what it does, its motion token, its sound key and its test hook. Where something is a proposal and not a decision, it says so. Section 9 holds the open questions. Ask them; do not guess. Words may change; keys never do.

---

## 0. Read first

- **Names are the contract.** Every path below is a chain of direct children: find them with `FindFirstChild` (ClientState.find/need do).
- **The one rename from the UI Brief: `Name` is `NameLabel`.** The Brief named `List.Row1..Row5.Name` and `FolkBadge.Plate.Name`. A child called `Name` is shadowed by the Instance property on dotted access: `row.Name` is the string "Row1", so `row.Name.Text` errors (the capture rig hit it on its first call). The shipped game never has a child called Name and uses `NameLabel` everywhere (EventChip, stall cards, podium plates, Season page), so both are `NameLabel`, as Drop 4 renamed FacePicker's `Selected` to `PickedRing`.
  - **For the Game Master:** the walkthrough's step 1 path becomes `PlayerGui.LoadingGui.Programme.List.Row1.NameLabel.Text`, and Test 1's names list should use `NameLabel`.
- **Ship state.**
  - Every label a script writes ships empty (buglist #27).
  - Every piece a script shows ships hidden.
  - Dynamic pictures ship `Image = ""` with a `PortraitKey` attribute. The one static picture (TrolleyCard's bell) holds its id and its key.
  - Four words are authored because they show before Content can arrive. The script may rewrite them from Copy, with the same words:
    - `Splash.Title` "Giant Pumpkin Weigh-Off";
    - `Splash.Status` "Loading the fair";
    - `Plain.Label` "Almost there…";
    - `SkipButton.Label` "Skip".
- **Text (A6).** In the loading guis and the world templates every label has a fixed `TextSize`, wraps where it can grow, uses AutomaticSize Y where a line can become two, and is never `TextScaled`, so `GuiService.PreferredTextSize` applies. The TalkButton is a bubble button and follows the bubble's own rule (TextScaled with a 14 px floor), like its neighbours.
- **The loading screen is silent** (A3): no `Sfx` call from LoadingScreen.
- **Motion tokens** (`Balance.Motion`; `Fx.info` where the module is loaded, plain TweenInfo in LoadingScreen, which runs before Fx):
  - `pop` 0.18 s Back Out; `settle` 0.35 s Quad Out; `leave` 0.2 s Quad In; `count` 0.6-1.2 s Quad Out; `float` 2.5 s Sine InOut; `ease-cam` 0.6 s Sine InOut;
  - the loading screen's leave is `Loading.FadeSeconds` (0.35 s, Quad In).
  - With `ReducedMotionEnabled` every loading-screen tween is 0 s or skipped (2.6).
  - Nothing flashes faster than 3 times a second.
- **LoadingScreen's literals.** Test 2 allows only HARD_CAP_SECONDS and SKIP_AFTER_SECONDS. Every other number in 2.2 is read from the gui (attributes and the authored sizes) or from `Balance.Loading`.

## 1. `ReplicatedFirst.LoadingBackdrop` (ScreenGui; frames only)

| Property | Value |
|---|---|
| ScreenInsets / IgnoreGuiInset | None / true (the whole screen, the top 58 px band included) |
| DisplayOrder | 100 |
| ResetOnSpawn | false |
| ZIndexBehavior | Sibling |

| Name | What | Driver | Motion |
|---|---|---|---|
| `Fill` (+ `Gradient`) | The warm brown curtain, #3a2416 at the top to #5b3a24 at the bottom. `Active = true`: it swallows taps, so the hidden thumbstick and jump button (TouchGui sits below DisplayOrder 100) never fire under it. | LoadingScreen parents the gui first (A2 step 1) | Leave: `BackgroundTransparency` 0 → 1 over `Loading.FadeSeconds` (Quad In) |
| `Bunting.Cord`, `Bunting.Flags.Flag01..Flag32` | The fair's rectangular bunting across the top band: a wooden cord and 32 flags in red #c8473a, cream #f3e3c3, pumpkin #ef7d22 and gold #e2c25a (the world's own flag colours). A UIGridLayout spreads them; each is tipped ±2°. | static | Leave: each flag's and the cord's `BackgroundTransparency` → 1 with the Fill. 34 tweens, once. |

## 2. `ReplicatedFirst.LoadingGui` (ScreenGui)

| Property | Value |
|---|---|
| ScreenInsets / IgnoreGuiInset | CoreUISafeInsets / false (the safe area: under the top bar, inside the notch and home-bar insets) |
| DisplayOrder | 101 |
| ResetOnSpawn | false |
| ZIndexBehavior | Sibling |
| attribute `Phase` | "Splash" as shipped. LoadingScreen writes the phase ("Programme", "Plain", "Leaving", "Done"), and FairClient's handshake (A4) reads it. |

Tree (decorative pieces in brackets; they are never scripted):

```
LoadingGui
  Splash            (visible) [UIListLayout] Emblem[Stem, Leaf, RibLeft, RibRight, Middle], Title, Status
  Programme         (hidden)  Bounds (UISizeConstraint), Fit (UIScale)
    Lead            [Shadow] Picture, PictureNext, Glyph (hidden), Scrim, Chip, Dots (hidden) {Dot1..Dot5}, Headline, Line
    List            [UIListLayout] Heading, Row1..Row5 {Icon, NameLabel, When, Highlight (hidden) {Arrow}, [Divider]}
    Footer          Progress {Track, Fill, Shimmer (hidden)}, Status
  Plain             (hidden)  [UIListLayout] Emblem, Label
  SkipButton        (hidden)  [UIAspectRatioConstraint, UISizeConstraint] PressScale, [Shadow], [Face], Label
  Preload           (hidden)  Slot01..Slot10 (empty ImageLabels)
```

### 2.1 Order of appearance (A2), what each step flips

1. **Splash** shows at once: text and colour only, already visible as shipped. Before `RemoveDefaultLoadingScreen`, parent LoadingBackdrop, then LoadingGui. While Config has not arrived, `Splash.Status` may breathe: `TextTransparency` 0 ↔ 0.35 on `float` (skipped with ReducedMotion).
2. **Skip at `SKIP_AFTER_SECONDS`** (1 s): `SkipButton.Visible = true`, then `PressScale.Scale` 0.9 → 1 (`pop`). From now it works by touch and click (`Activated`), Enter, Space, gamepad ButtonA and ButtonB. Never Escape. For a gamepad, set `GuiService.SelectedObject = SkipButton` while it shows; clear it on leave.
3. **Programme**, when FairShowcase has a programme:
   - run the layout step (2.2) and fill everything (2.3);
   - `Programme.Visible = true`, then fade it in over `settle` by tweening its pieces' transparencies from 1 (or simply show it under the Splash's fade-out);
   - `Splash.Visible = false` once the Programme is in;
   - Phase "Programme".
4. **Plain**, after an early Skip (before Loaded): `Programme.Visible = false`, `Splash.Visible = false`, `SkipButton.Visible = false`, `Plain.Visible = true`. Phase "Plain".
5. **Leave**: Phase "Leaving", then `LoadingGui.Enabled = false` at once (the words go first), then the backdrop fades (section 1). At the end, Phase "Done" and both guis are destroyed. So the curtain lifts, rather than every word fading separately.

### 2.2 The layout step (LoadingScreen; once before the Programme shows, and again on `LoadingGui:GetPropertyChangedSignal("AbsoluteSize")`)

Read the authored values once at init, before the first write. Then every number comes from the gui:

```lua
local programme = gui.Programme
local fit, bounds = programme.Fit, programme.Bounds
local skip = gui.SkipButton
local skipLimit = skip:FindFirstChildOfClass("UISizeConstraint") :: UISizeConstraint
local authored = {
	size = programme.Size, -- {1, -32, 1, -12}: the safe area less the margins
	skipMin = skipLimit.MinSize, skipMax = skipLimit.MaxSize, -- (112, 44), (124, 48)
	skipText = skip.Label.TextSize, -- 20
	skipPosition = skip.Position, skipAnchor = skip.AnchorPoint,
}

local function layout()
	local area = gui.AbsoluteSize -- the safe area (CoreUISafeInsets)
	local tall = area.X / area.Y < programme:GetAttribute("TallBelowAspect")
	local key = if tall then "Tall" else "Wide"
	local box = Vector2.new(area.X + authored.size.X.Offset, area.Y + authored.size.Y.Offset)
	local reference = programme:GetAttribute(key .. "Reference") :: Vector2
	local s = math.clamp(math.min(box.X / reference.X, box.Y / reference.Y), 1, programme:GetAttribute("MaxScale"))
	fit.Scale = s
	programme.Size = UDim2.new(authored.size.X.Scale / s, authored.size.X.Offset / s, authored.size.Y.Scale / s, authored.size.Y.Offset / s)
	bounds.MaxSize = programme:GetAttribute(key .. "MaxSize")
	for _, name in { "Lead", "List", "Footer" } do
		local piece = programme[name]
		piece.Position = piece:GetAttribute(key .. "Position")
		piece.Size = piece:GetAttribute(key .. "Size")
	end
	programme:SetAttribute("Arrangement", key) -- a test hook
end
```

- **What it gives** (measured by `v2-d41-98b` with the longest words):
  - phones: Fit 1, the authored layout (Wide in landscape, Tall upright);
  - a 1920 x 1080 desktop: Fit 1.8, a 1548 x 648 programme centred, rows 79 px, names 31 px, Skip 216 x 86;
  - a portrait tablet: Tall at Fit 1.51.
- **Skip, once the Programme shows** (after one frame, so AbsolutePosition is current):
  - move it to the Programme's bottom-right corner;
  - scale its UISizeConstraint `MinSize`/`MaxSize` and `Label.TextSize` by `s` (`math.round`);
  - on phones that is where it already stands, so it never moves there.
  - While only the Splash shows, keep the authored place and size, the safe area's bottom-right corner.
- **The overflow rule** (after the rows are filled and laid out): hide any row whose bottom edge passes `SkipButton.AbsolutePosition.Y`, and its dot. Hook: the script's `Rows` attribute counts the rows shown.
  - It never triggers at Medium text size on the six screens measured, 800 x 360 included (5 of 5 rows fit).
  - It is the guard for Larger text sizes and for future rows.

### 2.3 Elements: driver, behaviour, motion, test

| Name | Driver | Behaviour | Motion | Test |
|---|---|---|---|---|
| `Splash.Title`, `Splash.Status` | authored | "Giant Pumpkin Weigh-Off" (Luckiest Guy 40, cream, ink outline) and "Loading the fair" (Nunito Heavy 16, soft cream) under a drawn pumpkin. A UIListLayout stacks them, so a wrapped title (an upright phone, a Larger text size) pushes the others apart. | Status breathes on `float` until Config | LoadingPhase "Splash" |
| `Programme` | FairShowcase arrives | See 2.1 and 2.2. Attributes: `Arrangement` (hook; ships "Wide", the authored arrangement, and the layout step rewrites it), `TallBelowAspect` 1.25, `MaxScale` 1.8, `WideReference` (718, 299), `TallReference` (358, 620), `WideMaxSize` (860, 360), `TallMaxSize` (520, 900). Lead, List and Footer carry `WidePosition`/`WideSize`/`TallPosition`/`TallSize` (UDim2). | `settle` in | `Arrangement` |
| `Lead.Picture` | row 1's `picture` (`Portraits.Loading.<Name>`) | `Image` from `Portraits.image(Portraits.Loading[name])`. Set `PortraitKey` to "Loading.<Name>". ScaleType Crop, so the 16:9 frame fills the column on every screen: 74-95% of its width shows on phones, 83% on a desktop. The authored background (#6e4527) shows until the image loads. | — | `PortraitKey` |
| `Lead.Glyph` (added) | that row's picture not loaded yet | While a row's picture has not arrived, show the row's icon large in the middle of the wooden card: `Glyph.Image` = the row's `icon`, `Visible = true`. When the picture's preload callback reports Success, fade the picture in (`PictureNext` recipe below) and hide the Glyph. This is A2's "the row shows its colour and icon". | `settle` | — |
| `Lead.PictureNext` (added) | the cross-fade | Every `Loading.LeadCycleSeconds` (3), the lead moves to the next row: (1) set `PictureNext.Image`, `ImageTransparency = 1`; (2) tween it to 0 over 0.6 s (the `ease-cam` timing, Sine InOut); (3) copy the image to `Picture`; (4) set `PictureNext.ImageTransparency = 1`. Headline, Line and Chip swap at the tween's midpoint. With ReducedMotion, no cross-fade: swap at once, or stay on row 1. | 0.6 s Sine InOut | — |
| `Lead.Chip` | the lead row's `when` | Paper pill, ink Nunito Heavy 15, grows to its words (AutomaticSize XY, wraps beyond 260 px). Hide it when `when` is "". | — | — |
| `Lead.Headline` | the lead row's `name` | Luckiest Guy 24, cream, ink outline, bottom-aligned above the Line | — | — |
| `Lead.Line` | the lead row's `lead` | Nunito Heavy 16, cream, two lines, top-aligned, over the scrim. **Proposal:** at Larger and Largest text sizes, hide it, as the rows hide their When (2.6). | — | — |
| `Lead.Dots`, `Dot1..Dot5` | rows shown | `Dots.Visible` when two or more rows show. `DotK.Visible = K <= rows`. The current row's dot is filled (`BackgroundTransparency 0`); the others are rings (1). Shape, not colour alone. | the new dot `pop` | — |
| `List.Heading` | `Copy.LoadHeading` with `{date}` | "Today at the fair · Thu 29 Oct", Luckiest Guy 18, cream | — | — |
| `List.RowK` | FairShowcase row K | `Visible = K <= #rows`. 44 px tall (AutomaticSize Y grows it if the text needs more). | — | `Rows` |
| `RowK.Icon` | row `icon` | `Portraits` image of the key, `PortraitKey` = the key (32 px) | — | `PortraitKey` |
| `RowK.NameLabel` | row `name` | Nunito ExtraBold 17, cream | — | walkthrough step 1 (`Row1.NameLabel.Text` not empty) |
| `RowK.When` | row `when` | Nunito Bold 15, soft cream #e9d3a7. Hidden at Larger and Largest text sizes (A6). | — | — |
| `RowK.Highlight` (+ `Arrow`) | the lead's row | `Visible` only on the row the picture shows: a pumpkin outline, a faint pumpkin wash and a small arrow pointing at the picture. When the lead moves, hide the old one and show the new one. | new highlight `pop` | — |
| `Footer.Progress.Track` | static | 6 px dark track with a wooden edge | — | — |
| `Footer.Progress.Fill` | Loaded, then n of N | Before Loaded: `Size.X.Scale = 0` and `Shimmer.Visible = true`. After Loaded: `Fill.Size.X.Scale = PreloadDone / PreloadTotal`, tweened with `count`. At the end it shows full; it is never parked at 99%. | `count` | `PreloadDone`, `PreloadTotal` |
| `Footer.Progress.Shimmer` | before Loaded | A soft glow 22% of the track wide. Slide `Position.X.Scale` from -0.22 to 1 over 1.2 s (Sine InOut), repeat, while indeterminate; hide it after Loaded. With ReducedMotion, no slide: show it still in the middle. | 1.2 s loop | — |
| `Footer.Status` | phase | `Copy.LoadStatusLoading` "Loading the fair", then `LoadStatusAlmost` "Almost there", then `LoadStatusReady` "Ready" (Nunito Heavy 14) | — | `LoadingPhase` |
| `SkipButton` (+ `Label`, `PressScale`) | from 1 s | See 2.1 step 2 and 2.2. Press: `PressScale` 1 → 0.94 → 1 (`Balance.Ui.ButtonPressScale`; not wired by ButtonFeel, which starts later). Silent. | `pop` | `ClosedBy` "Skip" |
| `Plain.Label` (+ `Emblem`) | an early Skip before Loaded | "Almost there…" (Luckiest Guy 22) under the pumpkin | — | LoadingPhase "Plain" |
| `Preload.Slot01..Slot10` | the rows | Set each row's picture and icon into a slot's `Image`, then `ContentProvider:PreloadAsync({ slots... }, callback)`. Use ImageLabels, never strings (decision 21's note). Ten slots hold five rows' pictures and icons. They stay hidden. | — | `PreloadDone`/`PreloadTotal` |

### 2.4 Hooks (A2; written on the LoadingScreen script, plus these on the gui)

- `LoadingGui` `Phase` (ships "Splash"), and `Programme` `Arrangement` ("Wide" or "Tall"; ships "Wide").
- On LoadingScreen: `LoadingPhase`, `ClosedBy`, `ShownSeconds`, `Rows`, `FirstRow`, `PreloadDone`, `PreloadTotal` (A2, unchanged).

### 2.5 Measured (`v2-d41-98b`, pass 2: 0 problems)

| Screen | Arrangement, Fit | Programme | Picture (shows of a 16:9 frame) | Rows above Skip | Skip |
|---|---|---|---|---|---|
| 844x390 (notch 47, home bar 21) | Wide, 1.00 | x 63-781, y 64-363 | 380.5 x 249 (86%) | 5 of 5, each 44 px | 110 x 44, x 671-781, y 319-363 |
| 667x375 | Wide, 1.00 | x 16-651, y 64-369 | 336.5 x 255 (74%) | 5 of 5 | 110 x 44 |
| 800x360 | Wide, 1.00 | x 16-784, y 64-354 | 407 x 240 (95%) | 5 of 5 | 110 x 44 |
| 1920x1080 | Wide, 1.80 | x 186-1734, y 245-893 | 820 x 558 (83%) | 5 of 5, each 79 px | 216 x 86 |
| 768x1024 portrait tablet | Tall, 1.51 | x 16-752, y 63-999 | 736 x 356 (86%) | 5 of 5, each 66 px | 169 x 68 |
| 390x844 upright phone | Tall, 1.00 | x 16-374, y 111-804 | 358 x 263 (76%) | 5 of 5 | 112 x 45 |

- Nothing from LoadingGui draws in the top 58 px band on any screen; only the backdrop's bunting does.
- Every filled label fits with the longest words (the check used "Today at the fair · Wed 25 Nov", "Grand Weigh-Off results", "Lantern Night every other hour", "Next: Lantern Night, 12:07 PM" and the 59-character season lead).
- Text renders at 14 px or more everywhere.
- Contrast (WCAG):
  - rows 13.2 / 9.2 on the darkest / lightest backdrop;
  - whens 9.9 / 6.9;
  - the chip 11.2;
  - the line on the scrim 16.5;
  - the Skip label 7.0 / 5.3.
- **Skip in the jump-button corner** is by A5's design. While the curtain is up, the touch controls are hidden under it (TouchGui is below DisplayOrder 100) and `Fill.Active` swallows touches, so there is nothing to collide with. This is reasoned, not yet seen in play; Q7 asks for that check.

### 2.6 Accessibility (A6)

- **`GuiService.PreferredTextSize`:**
  - fixed text sizes grow by Roblox's own rule;
  - at Larger and Largest, hide every `RowK.When` (A6) and, as a proposal, `Lead.Line`;
  - re-run the overflow rule after.
- **`ReducedMotionEnabled`:** no cross-fade (swap or stay), no shimmer slide, no Status breathing, a leave of 0 s, and Skip appears without its pop.
- **`GuiService.PreferredTransparency`:** multiply the `BackgroundTransparency` of `Lead.Chip`, `Lead.Dots` and each row's `Highlight` wash. Leave the scrim, which protects the words.
- **Input:** Skip by touch and mouse (Activated), Enter, Space, ButtonA, ButtonB, from 1 s. Never Escape. Gamepad: `SelectedObject` (2.1).

## 3. World templates (`ReplicatedStorage.Assets.Ui`) and the S2 button

### 3.1 `FolkBadge` (BillboardGui): the named people's wooden tag (B6)

- **Properties:**
  - Size {0, 150, 0, 62}, pixel-sized, so its text reads the same at any distance;
  - SizeOffset (0, 0.5), so its bottom edge sits on the anchor;
  - StudsOffset (0, 2.3, 0) from the Head's centre;
  - MaxDistance 50 (`Npc.NameDisplayStuds`); AlwaysOnTop false (walls hide it); LightInfluence 0; Active false.
- **Tree:** `PlateShadow` (decor), `Plate` (wood gradient #94613b → #7c5030, ink border, brass nails) → `NameLabel` (Nunito Heavy 16, cream), `Role` (Nunito Bold 14, soft cream) and `SunHat` (hidden; the podium plates' straw hat, tipped onto the tag's corner).
- **Driver:**
  - FairLife badges the host and the keeper (NameLabel `Content.Names.Host`/`Keeper`, Role `Copy.RoleHost`/`RoleKeeper`);
  - FairFolk badges the growers (name from `Content.FairFolk`/`FairGrowers`, Role `Copy.PlateGrowerMark` "Fair grower", `SunHat.Visible = true`);
  - visitors and Fairgoer4 get none.
  - `Adornee` = the Head; the Humanoid's own display goes off (`DisplayDistanceType None`).
- **Fit the height per person:** `StudsOffset.Y = (highest accessory top − Head.Position.Y) + 0.35`, at fit time and again when a costume hat swaps in. Everyday hats reach 1.7 above the head top, and the Halloween witch hats about 2.2. Use FairLife's DescendantAdded bookkeeping for that.
- **Motion:** follows its wearer's fade. `Enabled = false` once the wearer is invisible (alpha 1), and true again when they show. A BillboardGui has no group transparency.
- **Sound:** none. Capture 09b.

### 3.2 `FolkSay` (BillboardGui): the one pooled speech card (B5)

- **Properties:**
  - Size {0, 290, 0, 170}, pixel-sized; SizeOffset (0, 0.5); StudsOffset (0, 2.3, 0), the badge's anchor, so set it with the badge's fitted value;
  - MaxDistance 40 (`FolkTalk.SayStuds`); AlwaysOnTop false; LightInfluence 0;
  - **Enabled false as shipped**;
  - `PopScale` (UIScale) directly under it.
- **Tree:**
  - `Tail` (a turned paper square);
  - `Card` (paper #fbf3df, brown border #6e4527, corner 10), grows from its bottom edge (AutomaticSize XY) → `Label` (Nunito Heavy 16, ink, 260 px wide with 12 px padding, so a 236 px text column, at most two lines);
  - `TailCover` (hides the card's border where the tail joins).
  - The look is the honesty marker: the fair's paper card, never Roblox's white chat bubble, never in the chat window.
- **Position:** the card's bottom sits 66 px above the anchor, clear of the badge and its hat. **For a speaker with no badge** (the family, Fairgoer4), set the Y offset of `Card`, `Tail` and `TailCover` from -66 to -8, the same number for all three.
- **Driver (FolkTalk):**
  - `Adornee` = the speaker's Head, `Label.Text` = the line, `Enabled = true`;
  - hold `FolkTalk.LineMinSeconds` + `LineSecondsPerChar` × characters, at most `LineMaxSeconds` (4-6 s);
  - then out. Hook `LastLine`.
- **Motion:** in: `PopScale` 0.7 → 1 (`pop`); out: `PopScale` → 0.85 (`leave`), then `Enabled = false`.
- **Sound:** none; a line is quiet.
- **Fit:** all 48 lines take two lines or fewer (`v2-d41-98c`, 0 problems: the widest line fills the 236 px column, at most 32 px tall).
- Capture 09b (the narrow-wrap fault in 09a is fixed by chunk 13).

### 3.3 `GrowerSign` (SurfaceGui): the overlay on a free Prize bed's sign (B3)

- **Properties:**
  - a copy of the bed's SignGui (report 140 2B, read in Studio): Face Front, PixelsPerStud 80 (a 480 x 240 canvas on the 6 x 3 BedSign; CanvasSize 800 x 600 stored, as SignGui stores it), LightInfluence 0.2, Brightness 1.05, AlwaysOnTop false;
  - **ZOffset 1** (SignGui's is 0);
  - ClipsDescendants true.
- **Tree:** `Board`, `Nail1..4`, `PanelShadow` and `Panel` (opaque cream, so the server's "Prize bed" never shows through; Test 5) → `OwnerLabel`, `SunHat`, `GrowerMark`, `DaysLabel`.
- **Words:**
  - `OwnerLabel`: `string.format(Text.PrizeBedOwner, name)`, e.g. "Rosie's Prize Pumpkin" (Nunito Heavy 52, fair red, one line).
  - `GrowerMark`: `Copy.PlateGrowerMark` "Fair grower" (Nunito ExtraBold 32, fair red), beside the SunHat.
  - `DaysLabel`: the server's rows, `Text.PrizeBedDays`/`PrizeBedDay`/`PrizeBedDaysMedal`/`PrizeBedDayMedal`, and `PrizeBedFinal` after the finale (Nunito ExtraBold 44, ink, exactly SignGui's).
- **The one departure from SignGui's sizes:**
  - The owner line is one line at 52, not two at 76. A two-line owner (152 px) plus the days line (46 px) fill the 208 px panel, and the honesty mark would have no room.
  - At 52 every grower's line fits (the widest, "Mabel's Prize Pumpkin", is 425 of 439 px; `v2-d41-98c` checked all six with the longest days lines), and the sign still reads as the same sign (capture 10c, a player's sign beside a grower's).
  - **If the six names change, check the longest at 52 px.**
- **Driver (GrowerBeds):**
  - clone it per shown giant, named `Sign` under `Workspace.ClientFx.Growers.Grower_<id>` (the walkthrough reads `Grower_rosie.Sign.Panel`), `Adornee = Bed<k>.BedSign`;
  - `Enabled = false` the moment the bed's OwnerUserId turns non-zero (the server's sign then shows the player), and `true` again when it is freed.
- **Motion:** none of its own; the giant pops and shrinks (B3).
- Captures 10a-10c.

### 3.4 `TrolleyCard` (SurfaceGui, S1, **Enabled false**)

- **Properties:** Face Left, PixelsPerStud 80, LightInfluence 0.2, ZOffset 1.
  - Face Left is the Cart's -X face, the 3 x 1.5 face toward the green (`Hub.GrowerTrolleys.Trolley1..3.Cart`, unrotated, at (61, 1.75, 14 / 20 / 26)).
  - The world-builder confirms the part and face (decision 6). Set `Face` from that report.
- **Tree:** `Card` (paper, brown border) → `Bell` (static `Items.Bell` picture, PortraitKey "Items.Bell") and `Label` (Nunito Heavy 26, ink, wraps to "Back for / the bell").
- **Driver (FairFolk, S1):**
  - while the rota's grower is away (its trip route), clone it onto that grower's trolley Cart with `Label.Text = Copy.TrolleyAway` "Back for the bell", and `Enabled = true`;
  - `Enabled = false` when it is home.
- **Motion:** none. **Sound:** none.
- **Cut on Monday:** destroy it (ROLLBACK, MODE "should"). Capture 11b.

### 3.5 `StarterGui.ActionGui.Bubble.Buttons.TalkButton` (S2, **Visible false**)

- **The kit:** a copy of FindSeedsButton's: an ImageButton holder, aspect 0.8049 (66 / 82), 44 px minimum, `PressScale`, `DiscShadow`, `Disc` (cream #f3e3c3, brown border).
  - `Icon` is a **TextLabel** holding 👋 (U+1F44B, Emoji 1.0, TextScaled 14-56). It is not an ImageLabel, so do not set `.Image`.
  - `Label` ships empty (Luckiest Guy, TextScaled 14-20).
  - `KeyHint` "E" (hidden).
  - LayoutOrder 11, after FaceButton.
- **Wiring (ActionBubble, S2 only):**
  - add `TalkButton = 66` to `WIDTH` and `TalkButton = "ButtonTalk"` to `LABEL_COPY` ("Say hello");
  - Mode "Talk" shows it alone, so the bubble aspect is (66 + 20) / 96;
  - ButtonFeel already wires it (press, UiTap).
  - Until S2's code exists, ActionBubble never touches it, so it stays hidden.
- **Cut on Monday:** destroy it (ROLLBACK, MODE "should"). Capture 12a.

## 4. The people: acts, emotes and timings (B1, B2, B4)

Emotes are `Balance.NpcAnimations`: Idle (looped, its own random phase), Wave, Cheer and Point, each played once over Idle. Walk is `Folk.WalkAnimationId`, at `speed / Folk.WalkAnimStudsPerSecond`.

### 4.1 Acts (the `act` field of a FolkRoutes step)

| act | Facing | Gestures |
|---|---|---|
| `Watch` | the ScalePlatform's centre (46, 0) (the mark's yaw already faces it) | Idle. FairLife.watch landings and cheers apply. |
| `Look` | the mark's yaw (a patch front, the board, the field) | Idle |
| `Point` | the mark's yaw | Point once on arrival, then Idle |
| `Chat` | the pair partner (parent ↔ child), else the mark's yaw | every `Folk.ChatGestureEverySeconds` {6, 9}: the parent plays Point, the child Wave, taking turns, never together |
| `Tend` | the bed's centre (the T mark's yaw) | Point every `Folk.TendPointEverySeconds` {8, 14}. At the grower's own scheduled tend (GrowerBeds.onTend), Point at once with the giant's WaterSplash and pop (B3). |

### 4.2 Per person

| Person | Badge | Routine (route; away) | Acts | Lines | Reactions |
|---|---|---|---|---|---|
| Hattie Marrow (host) | "Hattie Marrow" / "Fair host" | FairLife's beats, unchanged | — | DisplayBubble lines, unchanged (S3 styles them) | unchanged |
| Pip Furrow (keeper) | "Pip Furrow" / "Seed stall" | the stall, unchanged; the giant in Bed 1 when free | — | DisplayBubble, unchanged | unchanged |
| Fern (Fairgoer1) | "Fern" / "Fair grower" + hat | home H_FERN; S1 trip to Bed 2 | Watch at home; Tend on the trip | gentle, talks to her pumpkins | cheers; beaten line; tend cheer |
| Theo (Fairgoer2) | "Theo" / "Fair grower" + hat | home H_THEO; S1 trip to Bed 3 | as Fern | young, excitable, measures everything | as Fern |
| Mabel (Fairgoer3) | "Mabel" / "Fair grower" + hat | home H_MABEL; S1 trip to Bed 6 | as Fern | forty autumns, proud, a warm rival | as Fern |
| Rosie (new) | "Rosie" / "Fair grower" + hat | `rosie` (most of each round tending Bed 4); before the opening `rosie_away` | Watch at C9; Tend at T4W | cheerful, practical, the field's teacher | look-up glance from the bed; best line; tend cheer |
| Bert (new) | "Bert" / "Fair grower" + hat | `bert` (the stage, then Bed 5 about τ 200-480); before the opening `bert_away` | Watch at C10; Tend at T5W | laid-back, rests on Sundays | as Rosie |
| a fairgoer (parent, new) | none | `family` (the walks, patch fronts, the stall, the board, the south-east yard) | Point, Look, Chat | friendly visitor | walker waves; gathers; cheers |
| the child (new, 0.8 scale) | none | 2.5 studs behind the parent (`Folk.GroupGapStuds`); its own pairMarks at C6 and C8 | mirrors the parent; Wave in Chat | one line | cheers, a beat after the parent |
| the Records Board regular (Fairgoer4) | none | `board` (at the board most of the round; gathers at C2) | Look at the board; Watch at C2 | a records enthusiast | gathers; cheers |

### 4.3 The gathering (Signature Moment 2), every round

| τ (round time) | What every person does |
|---|---|
| 495-520 | The walkers take their routes' last legs to the stage, at the stroll pace. A grower at a bed in the field walks back by its route. |
| 520 | The five stand on their gather marks, facing the scale: C2 Fairgoer4, C5 the parent, C6 the child, C9 Rosie, C10 Bert. The three Hub growers stand at home on the row. Idle with their own phases. |
| 540 (HostCall, the bell) | No text and no gesture, so the host is heard. The crowd turns to the PodiumMark (42.5, -12), where the host appears, over `settle`, and holds. |
| ceremony + 1.4 s (1st place's hop, `FairLife.cheer()` "Podium") | Cheer: every gathered person and the three growers, each starting `rng(0, Folk.CheerStaggerSeconds)` (0-0.4 s) after the hop, over the Podium's Claps. The child cheers 0.2 s after its parent. |
| ceremony + 7 s (`FolkTalk.BeatenDelaySeconds`) | The highest-placed beaten Hub grower says its beaten line (B4), if you placed 1-3 above it. |
| 14 (next round, `Folk.GatherHoldSeconds`) | They turn back to the scale over `settle`, then drift off along their routes. |

### 4.4 Reactions (B4) as gestures

| Trigger | Who | Gesture and timing |
|---|---|---|
| Glance (you within 15 studs, inside 75° of a standing person's facing) | that person | Turn to you over `settle` (0.35 s), hold `Folk.GlanceSeconds` (1.8 s), turn back over `settle`. At most once per `Folk.GlanceRepeatSeconds` (20 s). The first glance of a visit plays Wave, at most once per `WaveRepeatSeconds` (180 s) per person, and never two folk waves within `WaveGapSeconds` (6 s). |
| A field tender notices you (within 30 studs, any direction) | Rosie, Bert, the S1 grower | the same turn: "looking up from the giant" |
| A walker passes within 15 studs ahead | the walker | Wave while walking (no turn, no line) |
| A walker would meet you (next 3 studs within 3 studs of you) | the walker | eases up to 2 studs aside over `settle`, then back |
| Your weigh-in landing | standing folk within 45 studs of the scale | turn to watch for `Npc.WatchSeconds` (4 s) |
| Your personal best | up to 3 nearest standers within 45 studs, plus the nearest grower | Cheer (staggered 0-0.4 s); the grower's best line as a priority line |
| Your fair record | every shown person | Cheer, staggered |
| Your tend (PrizeTendsToday rises) | a grower within 30 studs | Cheer, no line |

## 5. FolkRoutes (9 rows): the step lists and shares (B2)

- **Field values:**
  - every route has `anchorArrive = 520` (`Contest.RoundSeconds − Folk.GatherLeadSeconds`) and `anchorLeave = 14` (`Folk.GatherHoldSeconds`);
  - `kind`: `anchor`, `walk`, `pause` (`seconds` ≤ `Folk.CorridorPauseSeconds` 8), `linger` (`share` of the slack; only on zone-3 marks) and `tend`.
- **Marks:** MarkIds as in the document's World Layout. The world-builder proves the "X_" connectors in parallel.
  - A mark it moves keeps its MarkId.
  - A connector that needs more than one point to keep legs ≤ 30 studs (X_N6C7 is about 61 studs from N6 to C7) gets suffixed points in order, X_N6C7a and X_N6C7b. The route takes them as written.
- **Format:** "a > b" below is a walk through each mark. A step written `MARK (kind, …)` stands at that mark.

**`family`** (the parent; the child trails it, `pairMark` at the anchor and the linger):
```
C5 (anchor, act Watch, pairMark C6)
F2 (pause 6, act Point: the growers' row) > F3 > F4 > X_F4S4 >
S4 (pause 6, act Look: Patch 6 front) > S3 >
S2 (pause 6, act Look: Patch 5 front) > S1 >
X_S1W (pause 6, act Look: Patch 4 front, there and back on the lane) > S1 > S8 > X_S8P3 > P3 >
P2 (pause 8, act Look: the stall front) > P1 > X_P1N9 > N9 > N1 >
X_N1W (pause 6, act Look: Patch 1 front, there and back) > N1 >
N2 (pause 8, act Point: the Records Board) > N3 > N4 >
N5 (pause 6, act Look: Patch 3 front) > N6 > X_N6C7 >
C7 (linger, share 1.0, act Chat, pairMark C8) > C5
```
Walk ≈ 440 studs (88 s at 5 studs/s) plus 52 s of pauses, so the linger at C7 holds the rest: about 6 minutes a round in the south-east yard, small figures in any weigh-in shot.

**`rosie`** (from the first round boundary after the opening):
```
C9 (anchor, act Watch) > N6 > N5 > X_E1 > X_E2 > X_E3 > X_G1 >
R1 (pause 4, act Look: into the field) > R2 > R3 > R4 > X_B1 > X_V4 >
T4W (tend, share 1.0, act Tend) > X_V4 > X_B1 > R5 > R6 > R7 > R8 > X_G1 > X_E3 > X_E2 > X_E1 > N5 > N6 > C9
```
About 7 minutes a round at Bed 4.

**`rosie_away`** (before the opening):
```
C9 (anchor, act Watch) > N6 > N5 > N4 > N3 > N2 (pause 8, act Look: the Records Board) > N1 > N9 > N8 > N7 > N6 >
C9 (linger, share 1.0, act Watch)
```

**`bert`**:
```
C10 (anchor, act Watch) > C10 (linger, share 0.35, act Watch) > N6 > N5 > X_E1 > X_E2 > X_E3 > X_G1 >
R1 (pause 4, act Look) > R2 > R3 > R4 > X_B1 > X_B2 >
T5W (tend, share 0.65, act Tend) > X_B2 > X_B1 > R4 > R3 > R2 > R1 > X_G1 > X_E3 > X_E2 > X_E1 > N5 > N6 > C10
```
In the field about τ 200-480.

**`bert_away`**:
```
C10 (anchor, act Watch) > N6 > N5 > N4 > N3 (pause 6, act Look: Patch 2 front) > N4 > N5 > N6 >
C10 (linger, share 1.0, act Watch)
```

**`board`** (Fairgoer4):
```
C2 (anchor, act Watch) > X_C2N3 > N3 > H_BOARD (linger, share 1.0, act Look: the board) > N3 > X_C2N3 > C2
```
He leaves the board about τ 508.

**`trip_fern` / `trip_theo` / `trip_mabel`** (S1; the rota's grower for the round):
```
H_FERN | H_THEO | H_MABEL (anchor, act Watch) > X_Y1 > X_Y2 > X_E2 > X_E3 > X_G1 > R1 > R2 > R3 >
X_V2 | X_V3 | X_V6 > T2R | T3R | T6R (tend, share 1.0, act Tend) >
X_V2 | X_V3 | X_V6 > R3 > R2 > R1 > X_G1 > X_E3 > X_E2 > X_Y2 > X_Y1 > home
```

- **Rules the steps keep:** pauses ≤ 8 s; lingers, tends, gathers and homes only on zone-3 marks (C, T, H); no stop at the cone crossing (X_E1..X_G1, the FestivalPath mouth); no mark is a Trail goal.
- **Before the opening** (SeasonState "Before") Rosie and Bert use their `away` routes. They switch at the first round boundary after 16:00 UTC Fri 23 Oct (B2).

## 6. Lines (Content.Lines): the final words, 48 keys

**The count:** B5's draft table holds 48 keys, while its text and the Task say 46. Every key in the table is kept (keys never change), so there are 48 lines. Test 6 and the reviewer should count 48 (question Q1).

Every line is 50 characters or fewer, names no player, has no price, odds or urgency, and says nothing negative. `v2-d41-98c` fitted all 48 on the FolkSay card, each in two lines or fewer.

| Key | Words | Chars | `FolkLineWhen` |
|---|---|---|---|
| RosieHello | Morning! My giant's drinking well today. | 40 | — |
| RosieWait | The field opens soon. I can't wait! | 35 | beforeOpen |
| RosieTip1 | Tend it once a day. It grows more every day! | 44 | seasonOpen |
| RosieTip2 | Missed a day? It still grows a little. | 38 | seasonOpen |
| RosieTip3 | Up to four tends a day, three hours apart! | 42 | seasonOpen |
| RosieTip4 | We growers aren't on the boards. They're yours! | 47 | — |
| RosieTip5 | Pick a lantern face for your giant this week! | 45 | halloween |
| RosieBest | Ooh, that's your best one yet! | 30 | — |
| BertHello | Ah, hello. Lovely weather for pumpkins. | 39 | — |
| BertWait | Field's not open yet. Soon, though. | 35 | beforeOpen |
| BertTip1 | I tend mine once a day. Slow and steady. | 40 | seasonOpen |
| BertTip2 | I rest on Sundays. It still grows a little! | 43 | seasonOpen |
| BertTip3 | The weigh-off's every ten minutes. Good fun! | 44 | — |
| BertTip4 | Every grower gets a medal at the Grand Weigh-Off. | 49 | seasonOpen |
| BertTip5 | Have a look at the race boards on the field path. | 49 | seasonOpen (new entry: the boards are inside the field) |
| BertBest | Now that's a fine pumpkin. | 26 | — |
| MabelHello | Forty autumns growing giants. Still a thrill! | 45 | — |
| MabelTip1 | My Jarrahdale's 900 lbs. Think you can beat it? | 47 | — |
| MabelTip2 | Four tends a day. That's my secret. | 35 | seasonOpen |
| MabelTip3 | Big pumpkins need patience. And water. | 38 | — |
| MabelTip4 | Each new ribbon brings bonus coins, dear. | 41 | — |
| MabelBest | Now that's a pumpkin! | 21 | — |
| MabelBeaten | Well grown! You beat my Jarrahdale. | 35 | — |
| TheoHello | Did you see the scale? I measure everything! | 44 | — |
| TheoTip1 | Every watering adds pounds. I keep a chart! | 43 | — |
| TheoTip2 | Golden Hour means more Golden pumpkins! | 39 | seasonOpen |
| TheoTip3 | My Cinderella's 350 lbs. Beat me fair and square! | 49 | — |
| TheoTip4 | Heavier pumpkins sell for more coins! | 37 | — |
| TheoBest | A personal best! I saw it on the scale! | 39 | — |
| TheoBeaten | Whoa, you beat my Cinderella! Well grown! | 41 | — |
| FernHello | Shh, my pumpkins are napping. Hello! | 36 | — |
| FernTip1 | I sing to my Sugar Pies every morning. | 38 | — |
| FernTip2 | Moon seeds grow while you're away! | 34 | — |
| FernTip3 | Small pumpkins are sweet. Big ones win, though! | 47 | — |
| FernTip4 | My Sugar Pie is 120 lbs. Isn't she lovely? | 42 | — |
| FernBest | Lovely! What a beauty. | 22 | — |
| FernBeaten | Oh, well done! You beat my Sugar Pie. | 37 | — |
| FamilyHello1 | Lovely day for the fair! | 24 | — |
| FamilyGather | Here comes the weigh-off! | 25 | gather |
| FamilyHello2 | Have you seen the giants on the stage? | 38 | — |
| FamilyGolden | What a golden evening! | 22 | evening:goldenhour |
| FamilyLantern | Look at all the lantern faces! | 30 | evening:lanternnight |
| FamilyHello3 | Those Prize Pumpkins are huge this year! | 40 | seasonOpen |
| FamilyHello4 | We come for the weigh-off every time. | 37 | — |
| KidHello | Pumpkins! Pumpkins everywhere! | 30 | — |
| BoardHello | I check the Records Board every day. | 36 | — |
| BoardTip1 | Your name could go up here one day! | 35 | — |
| BoardTip2 | The heaviest pumpkins end up on this board! | 43 | — |

- **What changed from the draft:**
  - RosieTip1 is shorter. dayGain(k) rises with each tend-day, so "grows more every day" is true.
  - RosieTip3: the draft "Come back in 3 hours for an extra tend!" read as a call to return. It is now the rule itself (`Season.TendsPerDay` 4, `ExtraTendGapSeconds` 10800).
  - RosieTip5 names what you can do: the FaceButton in Halloween week.
  - BertWait: "still shut" became "not open yet".
  - BertTip4: "28 November" is a different date in time zones east of UTC+6, so the line names the Grand Weigh-Off instead.
  - BertTip5: the boards stand on the field path, not by the gate; it is gated seasonOpen.
  - MabelTip4: "pay their weight in coins" was not true. A new ribbon pays a bonus (`RibbonEarned` +c coins).
  - BoardTip1 is encouraging: "Your name could go up here one day!".
- **Every fact checked against the code:**
  - Mabel's 900, Theo's 350 and Fern's 120 are `FairGrowers.lbs`;
  - four tends a day, three hours apart (`Balance.Season`);
  - a missed day still adds `NeglectLbsPerDay`;
  - moon seeds grow while away (the ComeBack message);
  - every grower is weighed and gets a medal or the Entry keepsake at the finale (`PrizeMedalEntry`).

**Pools** (the `lines` field of each FairFolk row, drawn in this order, skipping a key its context does not allow; `nextLine` never repeats a key in a session):

| Row | lines | bestLine | beatenLine |
|---|---|---|---|
| rosie | RosieHello, RosieWait, RosieTip1, RosieTip2, RosieTip3, RosieTip4, RosieTip5 | RosieBest | — |
| bert | BertHello, BertWait, BertTip1, BertTip2, BertTip3, BertTip4, BertTip5 | BertBest | — |
| mabel | MabelHello, MabelTip1, MabelTip2, MabelTip3, MabelTip4 | MabelBest | MabelBeaten |
| theo | TheoHello, TheoTip1, TheoTip2, TheoTip3, TheoTip4 | TheoBest | TheoBeaten |
| fern | FernHello, FernTip1, FernTip2, FernTip3, FernTip4 | FernBest | FernBeaten |
| parent | FamilyHello1, FamilyGather, FamilyHello2, FamilyGolden, FamilyLantern, FamilyHello3, FamilyHello4 | — | — |
| child | KidHello | — | — |
| board | BoardHello, BoardTip1, BoardTip2 | — | — |
| pip | (none: a giant only) | — | — |

Roles (`role`, a Copy key): rosie, bert, fern, theo and mabel → `PlateGrowerMark`; pip → none; parent, child and board → none (no badge).

**S4 proposal** (the growers' own lantern faces, `face`, a `Content.LanternFaces` id, all friendly): pip "kitty", fern "smile", theo "wow", mabel "stars", rosie "wink", bert "sleepy".

## 7. Copy (Content.Copy): every row of A1, A2 and B, within its length

Limits: names 24 characters, whens 30, leads 60. Every count below is the longest filled case.

| Row | Name key: words | When key: words | Lead key: words |
|---|---|---|---|
| eveningnow | LoadEveningNowName: "{event} now" (17, "Lantern Night now") | LoadEveningNowWhen: "More {look} pumpkins" (29, "More Jack-o'-Lantern pumpkins") | LoadEveningNowLead: "The sky changes, and so do the pumpkins. Weigh one!" (52) |
| finaleday | LoadFinaleDayName: "Grand Weigh-Off today" (21) | LoadFinaleDayWhen: "At {time}" (11) | LoadFinaleDayLead: "Every Prize Pumpkin is weighed. Medals for every grower." (55) |
| halloweenweekend | LoadWeekendName: "Halloween weekend" (17) | LoadWeekendWhen: "Lantern Night every other hour" (30) | LoadWeekendLead: "Lantern-faced giants glow at the Prize Pumpkin Field." (53) |
| opening | LoadOpeningName: "Prize Pumpkin Season" (20) | LoadOpeningWhen: "Opens {datetime}" (26, "Opens Fri 23 Oct, 12:00 PM") | LoadOpeningLead: "Grow one free giant all autumn." (31) |
| results | LoadResultsName: "Grand Weigh-Off results" (23) | LoadResultsWhen: "Medals for every grower" (23) | LoadResultsLead: "See every final weight at the Prize Pumpkin Field." (50) |
| lantern | LoadLanternName: "Lantern Nights" (14) | LoadLanternWhen: "Halloween week" (14); LoadLanternWhenSoon: "From {date}" (15) | LoadLanternLead: "Pick a lantern face for your Prize Pumpkin." (43) |
| season | LoadSeasonName: "Prize Pumpkin Season" (20) | LoadSeasonWhen: "Grand Weigh-Off in {n} days" (26, n 36); LoadSeasonWhenOne: "Grand Weigh-Off tomorrow" (24) | LoadSeasonLead: "Tend your free giant once a day at the Prize Pumpkin Field." (59) |
| over | LoadOverName: "Thanks for the season!" (22) | LoadOverWhen: "Your giant stays on show" (24) | LoadOverLead: "The weigh-off goes on every 10 minutes." (39) |
| week | LoadWeekName: "{crop} week" (19, "Porcelain Doll week") | LoadWeekWhen: "Until {date}" (16) | LoadWeekLead: "New at the stall, with a race for the heaviest." (47) |
| encore | LoadEncoreName: "Fall varieties are back" (23) | LoadEncoreWhen: "Until {date}" (16) | LoadEncoreLead: "This week's race: the heaviest fall pumpkin." (44) |
| evenings | LoadEveningsName: "Fair evenings" (13) | LoadEveningsWhen: "Next: {event}, {time}" (29, "Next: Lantern Night, 12:07 PM") | LoadEveningsLead: "A fair evening every hour, each with its own look." (50) |
| weighoff | LoadWeighOffName: "The Weigh-Off" (13) | LoadWeighOffWhen: "Every {n} minutes" (16) | LoadWeighOffLead: "Weigh your heaviest pumpkin. The top 3 win rosettes." (52) |
| grow | LoadGrowName: "Grow a giant" (12) | LoadGrowWhen: "In your own patch" (17) | LoadGrowLead: "Plant, water and weigh it on the fair's stage." (46) |

- **Changed from the draft, so every row fits its limit:**
  - LoadFinaleDayName "Today: the Grand Weigh-Off" (26) → "Grand Weigh-Off today";
  - LoadFinaleDayWhen "{time}" → "At {time}": a bare clock read as a countdown;
  - LoadResultsName "The Grand Weigh-Off is done" (27) → "Grand Weigh-Off results";
  - LoadOverName "Thanks for a great season!" (26) → "Thanks for the season!";
  - LoadWeekName "This week: {crop}" (25 with Porcelain Doll) → "{crop} week";
  - LoadEncoreName "Every fall variety is back" (26) → "Fall varieties are back";
  - LoadEveningNowWhen "More {look} pumpkins for a while" (41 with Jack-o'-Lantern) → "More {look} pumpkins";
  - LoadEveningNowLead → a line that says what changes;
  - LoadLanternLead and LoadSeasonLead now say what to do and where.
- **Placeholders are unchanged:** {event}, {look}, {time}, {datetime}, {date}, {n} and {crop} are the draft's.

| Key | Words | Where |
|---|---|---|
| LoadHeading | "Today at the fair · {date}" (30, "Today at the fair · Wed 25 Nov") | List.Heading |
| LoadStatusLoading | "Loading the fair" | Footer.Status; also Splash.Status as authored |
| LoadStatusAlmost | "Almost there" | Footer.Status after Loaded |
| LoadStatusReady | "Ready" | Footer.Status at the leave |
| LoadSkip | "Skip" | SkipButton.Label (authored too) |
| LoadPlain | "Almost there…" | Plain.Label (authored too). The ellipsis U+2026 renders in Luckiest Guy (capture 06b). |
| RoleHost | "Fair host" | FolkBadge.Plate.Role on the host |
| RoleKeeper | "Seed stall" | FolkBadge.Plate.Role on the keeper |
| PlateGrowerMark (existing) | "Fair grower" | the growers' badges and GrowerSign.Panel.GrowerMark |
| TrolleyAway | "Back for the bell" (S1) | TrolleyCard.Card.Label |
| ButtonTalk | "Say hello" (S2) | TalkButton.Label |

## 8. Kid-safety read (every word in sections 6 and 7)

- No player name inside any line or Copy row. Names appear only on badges and bed signs, from Content.
- No price, Robux, pass, offer, "hurry" or "last chance".
- No countdown in seconds anywhere on the loading screen: dates, days and clock times only, and never next to a price.
- No odds: "more Golden pumpkins", never a share or a multiplier.
- No reel, spinner or wheel: the lead cross-fades calmly and the progress bar is honest.
- No TextBox. No free text: every line is a fixed row.
- The child is a cheerful fairgoer. Nobody stares (a glance is at most 1.8 s), follows or blocks.
- Nothing negative: a missed day "still grows a little"; a beaten grower says "Well grown!".

## 9. Open questions

- **Q1 (Game Master, architect): 46 or 48 lines.** B5's table has 48 keys and its text says 46. This handoff keeps all 48 (keys never change). Test 6 should count 48.
- **Q2 (Game Master): the walkthrough path.** Step 1 becomes `Programme.List.Row1.NameLabel.Text` (section 0).
- **Q3 (luau-scripter): the TrolleyCard face.** Face Left is set from the trolleys' layout. Confirm it with the world-builder's report before S1 wires it.
- **Q4 (architect): Lead.Line at Larger and Largest.** A6 drops only the rows' When lines. Hiding the Line too is proposed (2.6). Say no and the Line stays, and may overlap the headline at Largest.
- **Q5 (Game Master): the FolkBadge height.** The fitted StudsOffset (3.1) needs the costume hats in place to prove it. Look at a Halloween-week capture in play.
- **Q6 (luau-scripter): "Loading." picture keys.**
  - `ClientState.portraitImage` resolves only "Items.<key>" and "Crops.<id>.<look>", so a "Loading.<Name>" key returns "".
  - LoadingScreen runs from ReplicatedFirst before ClientState exists, so it sets its own pictures: `Portraits.image(Portraits.Loading[name])` for the lead, and `Portraits.image` of the row's Items or Crops id for the icons and the Glyph. It also writes `PortraitKey` itself.
  - `Portraits.Loading` (Opening, Field, Weighoff, Week, Lantern) is not in Config yet (the Game Master's commit 93b88c2 says the ids follow).
  - If a verify chunk resolves `PortraitKey` through ClientState, give `portraitImage` a "Loading." branch (one line).
- **Q7 (computer-player, roblox-playtester): Skip in the jump corner.**
  - At 844 x 390 Skip stands at x 671-781, y 319-363, inside the 180 x 180 jump zone, as A5 places it.
  - The reasoning is that while the curtain is up, the touch controls draw beneath it (TouchGui below DisplayOrder 100) and `Fill.Active` takes the tap.
  - Confirm it in play with touch emulation: a tap on the curtain where the jump button will stand must not jump, and only Skip answers.

## 10. Files

- This handoff: `reports/v2/143-experience-handoff-drop4-1.md`.
- The report: returned to the Game Master as the EXPERIENCE REPORT (report 142).
- Replay chunks: `ui/v2-d41-*.luau` (listed at the top).
- Captures: `reports/v2/142-design-captures/`:
  - 01 phone 844x390 programme;
  - 02 phone 667x375;
  - 03 desktop;
  - 04 portrait tablet;
  - 05 splash;
  - 06 plain;
  - 07 phone 800x360;
  - 08 upright phone;
  - 09 growers' badges and a speech card;
  - 10 grower signs;
  - 11 trolley card;
  - 12 the Talk button.
