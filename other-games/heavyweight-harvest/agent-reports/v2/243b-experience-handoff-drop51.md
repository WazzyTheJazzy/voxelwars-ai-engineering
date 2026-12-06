# Drop 5.1 experience handoff: the names, states, motion, sound and feel the client wires

Experience-designer, build mode, 2026-10-26 (report 243). For luau-scripter's wave 3 (Client.TractorPull and Client.KiteHill
written new; the reviewed hunks of FairPlay, FairCard, ActionBubble, PropLife, PlotSigns, Regatta, RibbonsPage), wave 2's
FairCardService (the two sign GUIs, the rail's Pennants), the reviewer's client lens, the ui-designer finisher and the
playtester's Test 1 and Test 5 manifest.

Scope: architecture 239 section 6 (with 2.2, 2.4, 5.4, 6.6 and the M1, M2, S3, S4, S5, S6 rows of 1.1), the Drop 5 blueprint
where 239 is silent, and polish 234 #3. Direction B ("Country Games", Aiden's pick, state.json v2.drop5.picks); the board
`art/review-drop5/board-directions.html` is the picture this build follows (the pull and kite frames).

Replay files (repo `T-Interactive/games/giant-pumpkin/ui/`, in order): `v2-d51-00-kit.luau`, `v2-d51-01-bubble-buttons.luau`,
`v2-d51-02-panel-pull-kite.luau`, `v2-d51-03-dial.luau`, `v2-d51-04-slider.luau`, `v2-d51-05-card-four-holes.luau`,
`v2-d51-06-sign-guis.luau`, `v2-d51-07-games-templates.luau` (with `07b`, which rebuilt the first SledPumpkin as two parts),
`v2-d51-08-fx.luau`, `v2-d51-09-bigbutton-popscale.luau`, `v2-d51-10-fixes-after-check.luau`, `v2-d51-01-rail.luau` (R:
registers `_G.XD51Rail` with apply, undo and status; the build ran apply once), the check `v2-d51-98-mobile-check.luau`, the
undo of the whole build `v2-d51-97-rollback.luau`, and `v2-d51-99-kit-clear.luau`. Every write file starts with the place
guard and is idempotent (it builds or sets only what is missing or different); files 01, 02, 04 and 07 already carry the
fixes of 07b and 10, so a fresh replay needs neither.

Seen drawn: five GUI captures from a play client at 1651x1153 (the 3D view was white, the GUI drew), in
`reports/v2/243-captures/`: the four-hole card with five tiles, the same scrolled to the kite with fitCanvas, the pull round
(card, gauge, Hold), the kite round (card, Gust coming!, slider, Fly!, the bubble with Look), and the stall swirl with the
Ride, Look and Cheer buttons. The phones are measured, not seen.

PATHS THAT DIFFER FROM 239 SECTION 6 (each for a reason given where it is described; the playtester's manifest takes these):
- `GameGui.Dial` (239: `Panel.Pull.Dial`): the board puts the rev gauge beside the Pedal button; a Panel child cannot anchor
  to the screen's corner. Section 2.3.
- `GameGui.Panel.Pull.GoalLabel` and `GameGui.Panel.Kite.GoalLabel` (new): the two cards hide the strip header, so the round's
  goal line lives in each card. Section 2.2.
- `GameGui.Slider.Cue` (new): the kite's countdown and GO words, which the hidden BigButton shows for every other game.
  Section 2.4.
- `GameGui.Slider.Track.Rail`, `GameGui.Slider.Marks` (new, drawing only).
- `ActionGui.Bubble.Buttons.LookButton.Portrait.PopScale` (239: `LookButton.PopScale`): the button already carries the
  `PressScale` ButtonFeel presses, and the engine applies only the first UIScale child of a GuiObject (measured, section 1).

---

## 0. Everything ships off; what turns each piece on

A publish before the release's last write shows nothing new: every new GuiObject is Visible false, every new ScreenGui,
SurfaceGui and template is Enabled false, and the Pennants rows are Visible false (dark servers never write them).

| Piece | Ships as | Who turns it on, and the property | When |
|---|---|---|---|
| `ActionGui.Bubble.Buttons.LookButton` | Visible false | ActionBubble.render (MODE_BUTTONS Kite) | a Kite offer has the focus and 2 or more looks are owned (KiteHill says so in the view) |
| `ActionGui.Bubble.Buttons.CheerButton` | Visible false | ActionBubble.render (MODE_BUTTONS Cheer) | Client.Regatta's Cheer offer has the focus (S4) |
| `PropButton.Glyphs.Ride` | Visible false | ActionBubble.renderOfferButton (view.glyph = "Ride", as shipped) | PropLife's Ride offer (S3) |
| `GameGui.Panel.Pull`, `.Kite` | Visible false | FairPlay.applyLayout (layout "Pull", "Kite"), as Regatta and Guess today | the round's start |
| `GameGui.Panel.Kite.GustCue` | Visible false | Client.KiteHill | Kite.GustWarnSeconds before each gust, until it starts |
| `GameGui.Dial` (+ `Dial.Stall`) | Visible false | Client.TractorPull (`begin` on, `finish` off); Stall on a stall | the pull's round |
| `GameGui.Slider` (+ `Slider.Cue`) | Visible false | FairPlay, for a game whose `control` is "Slider" (it hides the BigButton) | the kite's round |
| `GameGui.Result.PunchLine.PopScale` | Scale 1 | FairPlay (`Fx.popIn`, as shipped) | a punch (234 #3) |
| `CardGui...Holes.Hole4` (3 frames) | Visible false | FairCard.renderHoles (n <= Card.Holes) | Holes 4 (open servers) |
| the holes' `Size4`, `Position4` | attributes | FairCard.init (section 3.1 rule) | Holes 4 |
| `CardGui.Panel.Games.Tile_pull`, `Tile_kite` | Visible false | FairCard (one tile per enabled game) | the row is enabled |
| `Assets.Ui.SignGui_pull`, `SignGui_kite` | templates, Enabled false | FairCardService clones them for an enabled row (section 5.1) | open servers |
| the 12 rails' `Pennants` | Visible false | FairCardService.writeRail: `Visible = Balance.Fair.Drop51Open` | open servers, an owned patch |
| `Assets.Games.PedalTractor`, `PullSled`, `SledPumpkin`, `Kite` | templates | Client.TractorPull, Client.KiteHill clone them | a pull or a kite flies |
| `Assets.Fx.GustStreaks`, `CheerPuff` | emitters Enabled false | Fx.attach / Fx.burst | a gust (own kite); row 38 |

---

## 1. ActionGui.Bubble.Buttons: LookButton, CheerButton, PropButton.Glyphs.Ride

**LookButton** (ImageButton, LayoutOrder 13): a clone of the shipped FaceButton (the Prize mode's face picker button).
- ActionBubble: `WIDTH.LookButton = 84`; `LABEL_COPY.LookButton = "ButtonLook"`; `MODE_BUTTONS.Kite = { "GameButton", "LookButton" }`;
  `Bubble.OfferRank.Kite = 1` (Balance). Bubble width in mode Kite: 228 + 6 + 84 + 20 = 338 at design size (measured on both
  phones: section 9).
- Children: `Disc` (pale sky #e3f3fc with a pale sky gradient #f4fbff -> #bfe0f2), `Portrait` (ImageLabel: the owned look's kite;
  sample Items.Kite_plain), `Label` ("Look", 14-20 px Luckiest Guy), `KeyHint` ("F", shown with a keyboard as every key hint).
- **The pop:** `LookButton.Portrait.PopScale` (UIScale 1). ButtonFeel already presses `LookButton.PressScale`; a second UIScale
  on the button itself would be ignored (the engine applies only the first UIScale child of a GuiObject: measured
  2026-10-25 in Edit, PressScale 1 and PopScale 0.5 gave 100 x 100 px, PressScale 0.8 gave 80 x 80).
- render writes `view.lookPicture` (`Items.Kite_<id>`) to `LookButton.Portrait` with `ClientState.setPicture`.
- A press (tap, click, F while the LookButton shows, as FACE_KEY does) calls `activate(offer, "LookButton")` -> FairPlay's
  `extra` -> KiteHill cycles to the next owned look: UiTap (ButtonFeel), the Portrait pops (`Fx.bump(Portrait.PopScale, 1.15)`,
  `pop`), and the GameButton's picture and line stay the game's.
- The Look button shows only when 2 or more looks are owned (`ClientState.ownedLooks()`): KiteHill sets `view.lookPicture`
  only then, and render shows the LookButton only while `view.lookPicture` is set (MODE_BUTTONS lists it, the view decides), so
  with only the plain kite the bubble is the GameButton alone and its width drops back to 228.

**CheerButton** (S4; ImageButton, LayoutOrder 14): a clone of the shipped StallButton (cream disc, 58 px).
- `WIDTH.CheerButton = 58`; `LABEL_COPY.CheerButton = "ButtonCheer"` (S4's hunk only: with S4 cut, leave it out of
  LABEL_COPY, or ActionBubble.init's `need` stops the client); `MODE_BUTTONS.Cheer = { "CheerButton" }`; OfferRank Cheer 2.
- Children: `Glyph` (Frame: two cream mittens with red cuffs clapping under three gold sparks; drawn, no image), `Label`
  ("Cheer", 14.3 px at 844x390), `KeyHint` ("E").
- A press is Client.Regatta's literal `Fair_Cheer:FireServer()`; then dim the button for 2 s (`Disc.BackgroundTransparency`
  0.35, back at the end) so a second press visibly waits (the server's limiter is 2 s).

**PropButton.Glyphs.Ride** (S3; Frame, Visible false): a hay trailer (wood bed, hay load with straw, two wheels with brass hubs,
the hitch). The shipped glyph rule shows it when the Prop view's `glyph` is "Ride"; Label ButtonRide "Ride"; KeyHint "E" (the
RidePrompt).

---

## 2. StarterGui.GameGui (as shipped: DisplayOrder 25, CoreUISafeInsets, Enabled by FairPlay while FairOpen)

### 2.1 What a pull round and a kite round show

| | Pull (control "Hold") | Kite (control "Slider") |
|---|---|---|
| Panel | layout `Pull`: the measure card at the top centre, header hidden | layout `Kite`: the same card, header hidden |
| Big number | `Panel.Pull.FeetLabel` "38 ft" | `Panel.Kite.HeightLabel` "312 ft" |
| Two short lines | `Panel.Pull.PullLabel` "Pull 2 of 3 · 2 pumpkins", `Panel.Pull.GoalLabel` the goal | `Panel.Kite.TimeLabel` "0:31 left", `Panel.Kite.GoalLabel` the goal |
| The control | `GameGui.BigButton` ("Hold"; Ring hidden) beside `GameGui.Dial` | `GameGui.Slider` (BigButton hidden) |
| Countdown words | on the BigButton, as shipped | on `Slider.Cue` |
| Cue | `Dial.Stall` on a stall | `Panel.Kite.GustCue` before a gust |
| Leave | `GameGui.LeaveButton`, as shipped | the same |

### 2.2 Panel.Pull and Panel.Kite (the measure card)

Both carry the same layout attributes, so the card stands in one place for both games:
`PanelAnchor (0, 0)`, `PanelPosition {0.436, 0},{0.013, 0}`, `PanelSize {0.343, 0},{0.31, 0}`, `PanelAspect 2.7`,
`PanelMinSize (210, 78)`, `PanelMaxSize (420, 156)`, `ShowsHeader false`. Measured (device px): 257 x 95 at x 374-631,
y 62-157 at 844x390 (the purse ends at 366, the slider column starts at 656); 229 x 85 at x 291-520 at 667x375 (purse 283,
column 526); 420 x 156 at x 837-1257 on desktop. Every worst-case line fits at 14 px or more ("150 ft", "Pull 3 of 3 · 3
pumpkins", "Pennant: pull 3 pumpkins", "535 ft", "0:45 left", "Pennant: 400 ft", "A full pull for a punch").

| Name | Shows | Font, size | Driver |
|---|---|---|---|
| `Pull.FeetLabel` | MarkFeet "%s ft" with the client's predicted feet (whole), eased toward PullFt | Luckiest Guy 22-44, centred | Client.TractorPull, each render step on change |
| `Pull.PullLabel` | PullCount "Pull {n} of {total} · {load} pumpkins" (load 1: "1 pumpkin", section 10) | Nunito Heavy 14-22, left, bottom | PullLoad |
| `Pull.GoalLabel` | PullGoalPunch "A full pull for a punch" while today's punch is open, else PullGoalPennant "Pennant: pull {n} pumpkins" (the next pennant's load), else ResultBestToday "Best today: {mark}" | Nunito Heavy 14-20, left, top, two lines | Client.TractorPull at begin and after each pull |
| `Pull.Divider` | a tan rule between the number and the lines | - | static |
| `Kite.HeightLabel` | MarkFeet with the predicted height (whole), eased toward KiteFt | Luckiest Guy 22-44 | Client.KiteHill |
| `Kite.TimeLabel` | KiteLeft "{time} left" (`ClientState.formatClock(KiteStartsAt + Kite.RoundSeconds - serverNow)`); "" in the countdown | Luckiest Guy 14-26 | each second |
| `Kite.GoalLabel` | KiteGoalPunch "100 ft for a punch", else KiteGoalPennant "Pennant: {mark}" (MarkFeet of the next tier: 200, 300, 400 ft), else ResultBestToday | Nunito Heavy 14-20 | at begin; when the height passes a mark it already shows the next |
| `Kite.GustCue` (+ `Label` "Gust coming!", `Arrow`, `PopScale`) | the warning, hung under the card's right end | Luckiest Guy 14-20, white with an ink outline on sky blue | section 2.5 |

**The goal line:** FairPlay.setLine writes `Panel.Line`, which these layouts hide. Have `FairPlay.setLine(text)` also write
`layoutOf(mode.game).GoalLabel` when that child exists (or let the two modules write their GoalLabel themselves): one line of
words, the game's goal.

Motion: the card comes in with FairPlay's shipped `settle` (PopScale 0.9 -> 1) and leaves with `leave`. The big number counts
(no tween: it follows the prediction each frame, so it never runs backwards); when a pull ends full, the card bumps
(`Fx.bump(Panel.PopScale, 1.06)`, `pop`), and so does the kite's when its height passes a mark. The short lines are 14-16 px on
the phones and grow to 20-26 px on desktop's 420 x 156 card (the captures showed them too small there).

### 2.3 GameGui.Dial: the Tractor Pull's rev gauge (top-level, Visible false)

Placement: `AnchorPoint (1, 1)`, `Position {1, -164},{1, -70}`, `Size {0, 0},{0.3, 0}` with `UIAspectRatioConstraint` 1.45
(height-driven) and `UISizeConstraint` (116, 80)-(203, 140): left of the BigButton, its foot level with the button's middle.
Measured: 135 x 93 at x 498-633, y 206-299 at 844x390 (the BigButton x 669-787, y 239-357: 36 px apart; the real jump
button's place x 749-819, y 300-370 untouched); 138 x 95 at 667x375 (34 px from the BigButton); 203 x 140 on desktop (4 px).
A segment draws 3.0 x 13.5 px on the phones (4.5 x 20 desktop), the needle 3.9 x 44 px.

Children (all drawn; the ImageLabels have no image and are painted by their background):

| Name | What | The code |
|---|---|---|
| `Arc` (ImageLabel, ClipsDescendants) + `Arc.Face`, `Arc.Rim` | the cream half-dial with its ink rim and a tan bezel ring | static |
| `Foot` | the wooden bar the dial stands on | static |
| `Ticks.Tick01` .. `Ticks.Tick40` (ImageLabel) | 40 segments round the arc from the left (needle 0) to the right (needle 1); each carries attribute `Value` = (i - 0.5) / 40, the needle value at its centre | colour and lit, below |
| `Needle` (ImageLabel, transparent square centred on the hub) + `Needle.Bar`, `Needle.Tail` | the ink needle | `Needle.Rotation = -90 + 180 * needle` (needle 0..1; 0.5 is straight up). Rotation turns an element about its centre, so the needle is a square centred on the hub and its Bar runs from the centre up |
| `Hub` | the brass hub over the needle's foot | static |
| `Stall` (ImageLabel, Visible false) + `Puff1..3`, `Tyre` (`Spoke0..2`, `HubCap`), `Spin1..3` | a tyre spinning in its dust over the dial's middle | section 2.5 |

Attributes on `Dial`: `GreenColor` #5c9a3c, `RedColor` #c8473a, `OffColor` #d9c29a, `UnlitTransparency` 0.55.

**The ticks, each render step, written on change only:**
```lua
local low, high = FairRules.greenBand(load, ft, 0) -- the drawn band: no grace (the server's graced band is wider, D20.2)
for _, tick in Dial.Ticks:GetChildren() do
	local v = tick:GetAttribute("Value") :: number
	local color = if v >= Balance.Pull.RedFrom then RedColor elseif v >= low and v <= high then GreenColor else OffColor
	local transparency = if v <= needle then 0 else UnlitTransparency -- the arc fills as the revs climb
	if tick.BackgroundColor3 ~= color then tick.BackgroundColor3 = color end
	if tick.BackgroundTransparency ~= transparency then tick.BackgroundTransparency = transparency end
end
```
The band narrows as the sled goes (greenBand by ft), so a few ticks change colour during a pull: that is the "green narrows as
the load slides forward" the board promises. Nothing else on the dial moves but the needle.

**The needle:** the client's own prediction (`FairRules.needleAfter` with the local pedal), every frame. On a server stall (a
PullStallUntil change) it drops to `Pull.SpinDropTo` with `settle` (0.35 s), never a snap-flash. In the red (needle >= RedFrom)
it shakes: `Needle.Rotation += 1.5 * math.sin(now * 2 * math.pi * 4)` degrees, a small sway, not a flash (decision: the
board's "the needle shakes when hot"; no colour changes faster than 3 a second).

### 2.4 GameGui.Slider: Kite Hill's line control (top-level, Visible false)

The Slider frame IS the knob's travel: `AnchorPoint (1, 0)`, `Position {1, -77},{0, 32}`, `Size {0, 64},{1, -64}`,
`UISizeConstraint` (64, 150)-(64, 400). The column's centre is 109 px in from the safe area's right edge, clear of Leave and
the bag button, which stay in a round; the knob's centre is 32 px inside the top and bottom at its ends. Measured: at 844x390
the travel is x 656-720, y 90-337 (247 px), the knob 47 px (top end y 67-113, bottom end 314-360, inside the safe area), the
touch column y 58-369, Leave (x 736-789) and the bag button (x 724-781, y 116-173) clear; at 667x375 253 px of travel and a
48 px knob; on desktop 400 px and 60 px. The band (0.24 of the travel at Kite.BandHalfWidth 0.12) is 59 px tall on the
phones, so it shows above and below the 47 px knob.

| Name | What | The code |
|---|---|---|
| `Track` (Frame, Active) | the touch column: 64 px wide, the travel plus 32 px at each end | `InputBegan` (touch or mouse): set the notch under the finger and start a drag |
| `Track.Rail` | the dark rounded bar (26 px, ink at 0.42, ink stroke) | static |
| `Marks.Mark5`, `Mark10`, `Mark15` | faint cream ticks at notches 5, 10, 15 | static |
| `Band` (+ `Lift1`, `Lift2`) | the green lift band | `AnchorPoint (0.5, 0)`: `Position = UDim2.new(0.5, 0, 1 - hi, 0)`, `Size = UDim2.new(0, 22, hi - lo, 0)`, with `centre = FairRules.windAt(serverNow)`, `lo = clamp(centre - Kite.BandHalfWidth, 0, 1)`, `hi = clamp(centre + BandHalfWidth, 0, 1)`; every render step, on change |
| `Thumb` (ImageButton, `UiSkipAnim` true, 47 px at 844x390, 44-60) + `Shadow`, `Disc`, `Kite`, `SparUp`, `SparAcross`, `PopScale` | the cream knob with the gold kite | `Position = UDim2.new(0.5, 0, 1 - notch / Kite.Notches, 0)` (AnchorPoint 0.5, 0.5); drag: `notch = round((1 - (y - Slider.AbsolutePosition.Y) / Slider.AbsoluteSize.Y) * Kite.Notches)`, clamped 0..20 |
| `Cue` (+ `Label`, `Tail`, `TailCover`, `PopScale`) | the countdown and GO bubble left of the column at 0.62 of the travel (100 x 64 px at 844x390, x 542-642, y 211-275: below the GustCue's place), its tail pointing at the column | FairPlay's renderBig words for a Slider game: Gathering "Ready" (no dim), Countdown "3", "2", "1" (each `Fx.bump(Cue.PopScale, BIG_PEAK)` with WeighTick), GO "Fly!" (proposed KiteGo) for Fair.GoWordsSeconds, then the Cue leaves (`leave`) and hides |

Feel: a notch change while dragging pops nothing (it would flicker); the Thumb pops (`Fx.bump(Thumb.PopScale, 1.12)`) when it
enters the band from outside, with a soft UiTap, at most once a second. W/S, Up/Down step one notch every
Kite.SliderStepSeconds; the right stick (Thumbstick2 Y past Kite.StickDeadzone) does the same. Every change sends through
FairPlay's one `sendInput("Slider", notch)`.

### 2.5 The cues

**Dial.Stall** (a stall: PullStallUntil set): `Visible` true, the Stall rotates by a small sway
`Rotation = 8 * math.sin(now * 2 * math.pi * 2)` (2 Hz, no flash), `Stall.Tyre.Rotation += 540 * dt` (the wheel spins), for
Pull.SpinStallSeconds; WheelSpin (3D at the own tractor's rear wheels); then Visible false. The sled stops (the world shows
it), the needle drops (2.3).

**Panel.Kite.GustCue**: at `gust start - Kite.GustWarnSeconds` (FairRules.windAt's warn): `Visible`, `PopScale` 0 -> 1 (`pop`)
with CountryGust; it stays until the gust begins, then leaves (`leave`, 0.2 s) and hides. One cue per gust, so four a round.

### 2.6 BigButton for the pull (as shipped, with three code points)

- Words: `handlers.words = { ready = "BigReady", go = "PullGo", play = "BigHold" }`: "Ready", "3", "2", "1", "Pull!", "Hold".
- `Ring` hidden for the pull (only Tap games show it).
- **The face takes the game's colour:** at the round's start `BigButton.Face.BackgroundColor3 = Color3.fromHex(row.colorHex)`
  (the pull's red #d0453a; the regatta's teal is the template's value, so set it for every game).
- **Hold feel:** InputBegan -> `PopScale` to Fair.PressScale (0.9) in Fair.PressSeconds and stays there while held; the
  PedalCreak loop starts (3D at the own tractor, `Sfx.loop`); InputEnded (or the touch's end anywhere) -> PopScale back to 1
  with `pop`, the loop stops.
- The BigButton's PopScale was shadowed by an unused PressScale since Drop 5 (the engine applies only the first UIScale child);
  replay file 09 removed that PressScale, so the shipped press dip, the countdown's bumps and the pop-in now play (report 243
  ISSUES #2). UIScale shrinks toward the AnchorPoint, so the dip pulls the button toward its bottom-right corner (measured).

### 2.7 Result for the pull and the kite (as shipped)

- `MarkLabel`: MarkFeet ("142 ft", "312 ft"), counting up (`count`) with WeighTick, as the regatta's time.
- `PlaceLabel` hidden for both (no places).
- `Pennant.Flag.ImageColor3`: the game's colour (#d0453a, #6fb7e6); stars by tier as shipped.
- `AgainButton` shown for both (a new round is free while a lane or spot is free).
- `PunchLine.PopScale` (234 #3, new): FairPlay's shipped `Fx.popIn(PunchLine.PopScale, MIN_POP)` now has its UIScale.
- **LeaveButton's pop (234 #3) needs one code line, not a UIScale:** the button carries ButtonFeel's PressScale, so a second
  UIScale there would be ignored. In FairPlay.init:
  `_leavePop = ClientState.find(leaveButton, "PopScale", "UIScale") or ClientState.find(leaveButton, "PressScale", "UIScale")`
  (Hud's chip and Season's face buttons already bump their PressScale this way). No PopScale was added under LeaveButton, so
  the fallback finds the working one.

---

## 3. CardGui at four holes

### 3.1 The holes

`Hole4` (a clone of each frame's Hole3: Picture hidden, Empty shown; Visible false) under `CardGui.Panel.Holes`,
`CardGui.Punch.Holes` and `SatchelGui.Satchel.Pages.RibbonsPage.FairCard.Holes`.

Every Hole1..Hole4 of the three frames carries `Size3`, `Position3`, `Size4`, `Position4` (UDim2):

| Frame | Size3 (today) | Size4 | Measured at 844x390 (3 -> 4) |
|---|---|---|---|
| CardGui.Panel.Holes | {0.31, 0},{0, 0} | {0.224, 0},{0, 0} | 53 -> 39 px (667x375: 47 -> 34; desktop 75 -> 54) |
| CardGui.Punch.Holes | {0.31, 0},{0, 0} | {0.224, 0},{0, 0} | 40 -> 29 px (667x375: 37 -> 27; desktop 50 -> 36) |
| RibbonsPage.FairCard.Holes | {0.29, 0},{0, 0} | {0.2075, 0},{0, 0} | 36 -> 26 px (667x375: 27; desktop 38) |

The frames lay their holes out with a UIListLayout (padding 0.035, 0.04), so `Position3` = `Position4` = the shipped (0, 0) and
only the size changes; four fit with the shipped padding. **The rule, once in FairCard.init:**
```lua
local n = Card.Holes
for _, root in { CardGui, RibbonsPage.FairCard } do
	for _, d in root:GetDescendants() do
		local size, position = d:GetAttribute("Size" .. n), d:GetAttribute("Position" .. n)
		if typeof(size) == "UDim2" then (d :: GuiObject).Size = size end
		if typeof(position) == "UDim2" then (d :: GuiObject).Position = position end
	end
end
```
At Holes 3 (a dark server) nothing moves (D25b: the holes keep their shipped Size and Position). renderHoles then shows Hole<n>
for n <= Card.Holes (239 3.5), and on a release-day card full at 3 it hides Hole4.

### 3.2 The tiles

`CardGui.Panel.Games.Tile_pull` (LayoutOrder 4) and `Tile_kite` (5), Visible false: copies of Tile_guess with Picture
Items.Game_pull / Game_kite, NameLabel "Tractor Pull" / "Kite Hill", StatusLabel sample "Today: a punch", Pennants.P1..P3
tinted #d0453a / #6fb7e6 (ImageTransparency 0.7 = not earned, 0 = earned, as shipped), Tick and Featured hidden, ShowMe
("Show me": closes the panel and draws the Trail to PullSign, or to KiteSign at the hill's foot). FairCard writes them exactly
as the three shipped tiles.

**The Games list does not scroll to the 4th and 5th tile by itself (MUST, FairCard).** Measured in the rigs: five tiles are
547 px of content at 844x390 (487 at 667x375, 763 desktop) in a 341 px window (304, 477), but `AbsoluteCanvasSize.X` stays at
the window's width: AutomaticCanvasSize leaves out children whose size follows the canvas (the tiles are height-driven,
Size {0,0},{1,0} with a ScaleWithParentSize aspect), so the canvas never grows and Tile_pull and Tile_kite cannot be reached. A
plain list of fixed-size frames grows as expected (500 px for five 100 px frames), so this is the tiles' scale sizing, not
the ScrollingFrame. With three tiles (455 px of content in a 477 px window at 1651x1153, read in a play client) it never showed.
The fix, once in FairCard.init (it holds for any number of enabled games, so a dark server's three tiles do not scroll):
```lua
local games = CardGui.Panel.Games :: ScrollingFrame
local list = games:FindFirstChildOfClass("UIListLayout") :: UIListLayout
local function fitCanvas()
	local x = list.AbsoluteContentSize.X
	if games.CanvasSize.X.Offset ~= x or games.CanvasSize.X.Scale ~= 0 then
		games.CanvasSize = UDim2.new(0, x, games.CanvasSize.Y.Scale, games.CanvasSize.Y.Offset) -- Y stays 0.9 (the #119 fix)
	end
end
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitCanvas)
fitCanvas()
```
Verified twice. In the rigs: with fitCanvas the canvas is 546, 486 and 762 px wide, the list scrolls to its end and the kite
tile's right edge meets the window's (562 vs 561 px at 844x390), and with three tiles the canvas falls back to the window's
width (no scroll). In my play client (1651x1153, five tiles shown by hand): as built the canvas stayed 477 px, CanvasPosition
could not move and Tile_kite sat at x 1175-1323 past the window's right edge 1037; with fitCanvas the canvas was 762 px, it
scrolled to 284.7 and Tile_kite ended at 1038 with its Show me whole (captures 1 and 2 in reports/v2/243-captures). 3.1 tiles
show at once on every device; the scroll bar (6 px, brown) shows while the list can scroll. Proposal (FairCard, optional): order the tiles so today's useful ones come first (LayoutOrder = the
featured game 1, then unpunched games in Content order, then punched ones), so the two new games are not hidden behind the
scroll on a player's first look.

**Tile names at 667x375 (ui-designer, the phone sweep):** since #119 made the tiles 10% shorter, a two-line NameLabel ("Guess the
Weight", "Lost Ducklings", "Pumpkin Regatta", "Tractor Pull") needs 28 px in a 27.4 px label at 667x375 and is clipped; this
is live today for the three shipped tiles. Fix all five together: NameLabel Position {0.5,0},{0.28,0}, Size {0.92,0},{0.155,0}
(29.3 px at 667x375; StatusLabel still starts at 0.44). The two new tiles copy the shipped ones exactly so one change covers all.

---

## 4. The world GUIs

### 4.1 SignGui_pull and SignGui_kite (ReplicatedStorage.Assets.Ui)

Copies of SignGui_guess (SurfaceGui, Front, 100 px a stud, 600 x 400 on the 6 x 4 board, Enabled false), attributes
`CloneAs "SignGui"`, `Target` (the GameSign), `Writer "FairCardService"`. FairCardService.init clones `SignGui_<gameId>` for each
ENABLED row onto its GameSign (PullSign, KiteSign) and writes:

| Name | Pull | Kite |
|---|---|---|
| `TitleLabel` (static) | "Tractor Pull" | "Kite Hill" |
| `Picture` (static) | Items.Game_pull | Items.Game_kite |
| `ClearLabel` | SignClear_pull "A full pull for a punch" (SignPaused while paused) | SignClear_kite "100 ft for a punch" |
| `Marks.Mark1..3` | SignMarkLoad "1 pumpkin", SignMarkLoads "2 pumpkins", "3 pumpkins" | MarkFeet "200 ft", "300 ft", "400 ft" |
| `Marks.Star1..3.Flag` (static tint) | #d0453a | #6fb7e6 |
| `TodayLabel` | TodayBest "Today's best here: {name} · {n} ft" or TodayBestNone | the same |
| `Featured` (+ `Label` "×2") | Visible in the pull's featured week | the kite's |

Measured adorned to the real boards (PullSign, KiteSign) with the worst words ("Today's best here: MegaWeighWonder_2012 ·
535 ft", the ×2 badge shown): 7 and 6 labels, every one fits, every text 0.30 studs or taller.

### 4.2 The gate rail (R, applied on all 12 faces; `_G.XD51Rail`)

`Workspace.Map.Patches.Patch<N>.Gate.RibbonRail.RailBoard.<RailFront | RailBack>`:
- `Items` (GardenService's, unedited code): re-laid in the left 0.705 of the board; slots 66 px, pictures 60 px (1.2 studs),
  count badges 59 x 30 px at TextSize 24. `Items.Keepsake` (build 2) exists, Visible false, no writer.
- `Pennants` (Frame, Visible false) on the right 0.27: `Pennant_guess`, `Pennant_ducks`, `Pennant_regatta` on the first string
  (hung from the rope), `Pennant_pull`, `Pennant_kite` on the second (`Cord2`). Each `Pennant_<id>`: `Hook`, `Peg` (always
  shown inside the frame), `Flag` (ImageColor3 = the game's colorHex; Visible false), `Star1`, `Star2`, `Star3` (stacked down
  the flag's middle; Visible false), `PopScale` (UIScale 1).
- **writeRail (FairCardService):** `Pennants.Visible = Balance.Fair.Drop51Open`; per enabled game `Flag.Visible = tier >= 1`,
  `Star<i>.Visible = i <= tier`. The rail's faces are Enabled by GardenService (an owner with a weigh-in or a rosette);
  writeRail never touches Enabled (one writer per property), so pennants show on a rail that already shows.
- **The pop (S5, PlotSigns):** on row 33 for the own player, set the new pennant's `PopScale.Scale` to 0 locally; once the rail
  is on screen within Contest.RailInViewStuds, `Fx.popIn(PopScale, 0)` (`pop`), then its stars one by one 0.12 s apart (each
  Star's own Visible stays the server's; pop the pennant, not the stars), with PennantFlap then PennantBell 0.15 s later, and
  GateSparkle with the PlotSparkle burst as the rosettes do.
- Measured adorned to Patch1's board with all four slots, "×99" badges and five three-star pennants: slots 66 x 100 px,
  pictures 60 px (1.2 studs), badges 59 x 30 px (the text fits), the Pennants frame 108 x 100 px clear of the slots, flags
  33 x 40 px (0.8 studs), stars 9, 7 and 6 px; every pennant inside the board.
- **The world-builder's d5-91 round trip** compares a whole-Map inventory with its baseline: R adds 960 entries (80 a face).
  Run `_G.XD51Rail.undo()` before the round trip and `_G.XD51Rail.apply()` after it (both refuse to run twice), or count them.

### 4.3 Board_Pull

The world-builder's (report 241, B04/B13): FrontGui and BackGui Enabled false on a dark server; FairCardService turns them on
for an enabled pull and writes SignpostPull "Tractor Pull" (239 4.3 (4)). Nothing of mine.

---

## 5. ReplicatedStorage.Assets.Games (client clones; outside the arrival preload)

| Template | Parts | Pivot and attachments | Use |
|---|---|---|---|
| `PedalTractor` (Model, PrimaryPart Body) | `Body` (red, the trim merged), `Wheels` (dark tyres, yellow hubs): the world's Tractor1 copied | pivot at the base centre, nose -Z; `Body.RiderSeat` model (0, 2.5, 1.0) facing -Z (the rider's hips; 190 #1); `Body.Hitch` model (0, 0.75, 2.25) | the own lane's moving copy (and the other busy lanes'): `PivotTo(CFrame.new(x, 0, laneZ) * CFrame.Angles(0, math.rad(90), 0))`, as the world's, x = 62 - ft * Pull.StudsPerFt |
| `PullSled` (Model, PrimaryPart Sled) | `Sled` (the world's Sled1) | pivot at the base centre, front -Z; `Sled.Slot1` (middle), `Slot2` (front), `Slot3` (back) on the deck top, model y 1.0; `Sled.Hitch` model (0, 0.5, -2.5) | x = 67.5 - ft; PullLoad k: a SledPumpkin on Slot1..Slot<k> |
| `SledPumpkin` (Model, PrimaryPart Body) | `Body`, `Ribs` (both UsePartColor; the stem is fused into Ribs and wears its darker shade) | pivot at its base centre; 1.7 x 1.58 x 1.7 studs | `PumpkinLook.apply(p, crop, mutation)` with the owner's HeaviestCrop and HeaviestMutation; `p:PivotTo(slot.WorldCFrame)` |
| `Kite` (Model, PrimaryPart Frame) | `Sail` (UsePartColor; sample the plain orange), `Frame` (the spars, the tail with red bows) | pivot at the spar crossing, model (0, 4.25, 0); the front (-Z) faces the flyer (upwind); `Frame.Bridle` 0.4 in front of the crossing; `Line` (Beam template: Attachment0 and Attachment1 nil, ink, 0.08 -> 0.14 wide, FaceCamera, 1 segment) | Sail.Color = KiteLooks[KiteLook].sailHex; `PivotTo(CFrame.lookAt(kitePos, flyerPos))` turns its front to the flyer; Line.Attachment0 = the flyer's `RightHand.RightGripAttachment`, Line.Attachment1 = `Frame.Bridle` |

Every part: Anchored, CanCollide, CanQuery and CanTouch false, Massless, no tags. A busy lane moves 2 + 1 + 2 x load parts (a
full three-pumpkin lane 9; three lanes 27) and a kite 2 (six kites 12): 239 5.8 estimated pulls at 18, so the all-at-once
case of Test 7 (3 pulls, 6 kites, a 6-boat race, 3 parades) counts 9 more movers than planned, about 93 of 86 (report 243
ISSUES #7).

Tractor motion: the copy moves only -X; on a stall it sways ±2 degrees about Y at 2 Hz for the stall's second (no hop); a full
pull: the sled stops with its front under the bunting, Ribbon plays, Confetti (12) bursts at the bunting's cord.

---

## 6. ReplicatedStorage.Assets.Fx

| Template | Emitters | Use |
|---|---|---|
| `GustStreaks` (BurstDefault 0) | `Streaks`: soft white squashed streaks, Rate 6, Lifetime 0.5-0.8, Speed 26-34, EmissionDirection Back, VelocityParallel | `Fx.attach("GustStreaks", ownKite.Sail, CFrame.identity, Balance.Kite.GustStreaksPerSecond)` at the gust's start, `Fx.release` at its end: streaks stream downwind off your own kite (its +Z is downwind while its front faces you). Never on other kites (the phone budget) |
| `CheerPuff` (BurstDefault 12) | `Puff` (0.5), `BitsGold` (0.25), `BitsRed` (0.25) | row 38: `Fx.burst("CheerPuff", head.Position + Vector3.new(0, 2, 0))` over the cheerer; soft Claps (3D at the cheerer) |

---

## 7. The moments

Motion tokens are Balance.Motion's (`pop` 0.18 Back Out, `settle` 0.35 Quad Out, `leave` 0.2 Quad In, `count` 0.6-1.2 Quad Out,
`float` 2.5 Sine InOut, `ease-cam` 0.6 Sine InOut). Nothing flashes faster than 3 times a second.

| Moment | t | What the player sees and does | Motion | Sound | FX |
|---|---|---|---|---|---|
| Walk up to the lanes | - | the bubble: "Pull", "Today: a punch" (or "Punched today · best 142 ft") | the bubble's `pop` | none | |
| Tap Pull | 0 | controls pause; the camera eases to ChalkLines' GameCamera | `ease-cam` | UiTap, then GameStart when FairRound turns | |
| | 0.35 | the card settles in at the top; the Dial and the BigButton ("Ready") pop in beside the thumb | `settle`; `pop` | | |
| Countdown | 3 s | "3", "2", "1" on the BigButton | `pop` each | WeighTick each | |
| GO | 0 | "Pull!" for 1 s, then "Hold" | `pop` | WeighOffBell (3D at the lanes) | |
| Pedal held | live | the needle climbs; the arc fills; the sled crawls west | needle each frame; button pressed (0.9) | PedalCreak loop (3D) | CartDust behind the moving sled |
| In the green | live | the sled moves at the load's speed | | | |
| Too hot (red 0.5 s) | 0 | the tyre-in-dust swirl over the dial; the sled stops 1 s; the needle drops to 0.5 | swirl sway 2 Hz; needle `settle` | WheelSpin (3D) | DirtPuff (8) at the rear wheels |
| A full pull | 0 | the sled under the bunting | the card pops 1.06 | Ribbon | Confetti 12 at the cord |
| Next pull | +1.5 s | "Pull 2 of 3 · 2 pumpkins"; a second pumpkin on the sled; the sled back at the line | | | |
| Result | after pull 3 | "142 ft" counts up; a red pennant drops in; the punch line pops | `count`, `settle`, `pop` | WeighTick, PennantFlap + PennantBell, PunchClack | |
| Walk up to the kite stand | - | the bubble: "Fly" + "Look" (your kite) | `pop` | | |
| Tap Look | 0 | the next kite you own | Portrait `pop` 1.15 | UiTap | |
| Tap Fly | 0-0.6 | the camera eases to the stand's camera; the card and the Slider settle in | `ease-cam`; `settle` | GameStart | |
| Countdown | 3 s | "3", "2", "1" on the Cue by the slider | `pop` each | WeighTick | |
| GO | 0 | "Fly!", then the Cue leaves | `pop`, `leave` | WeighOffBell | |
| Flying | live | drag the knob; the band drifts with the wind; the kite climbs in the band, sinks outside | band and knob each frame; knob `pop` on entering the band (at most 1/s) | KiteFlutter loop (3D at your kite) | |
| Gust coming | 2 s ahead | "Gust coming!" under the card; the windmill's sails speed up | `pop`, then `leave` | CountryGust | |
| Riding the gust | 3 s | the band rises; streaks stream off your kite | | KiteFlutter louder (volume 1.3x) | GustStreaks (6/s) |
| Result | 45 s | "312 ft" counts up; a sky-blue pennant drops in; the punch line | `count`, `settle`, `pop` | WeighTick, PennantFlap + PennantBell, PunchClack | |
| The 4th hole | after a result | the punch card with four holes; the new one pops | as Drop 5 | as Drop 5 | Crumbs |
| A cheer (S4) | 0 | a puff and paper bits over the spectator; the CheerButton dims 2 s | `pop` (the button), then the dim | soft Claps (3D) | CheerPuff 12 |
| The trailer ride (S3) | 0 | hop onto the trailer and ride the lap; the bubble shows "Ride" with the trailer glyph | the hop (Prop.RideHopSeconds) | UiTap | |
| The rail pop (S5) | in view | your new pennant pops on your gate | `pop`, stars 0.12 s apart | PennantFlap, PennantBell | PlotSparkle, GateSparkle |
| Keepsake (S6) | 0 | a calm notice, then a duckling waddling at your gate | `float` | DuckJoin | DuckHop 6 |

---

## 8. Sounds (Balance.Audio keys; the scripter writes the rows, the GM's picks, report 222)

| Key | Take | How it plays |
|---|---|---|
| PedalCreak | 9125655166 (Mechanical Squeak Ear Protectors Being Folded 1), Looped, a LoopRegion by ear, volume about 0.25 | 3D at the own moving tractor while the pedal is held; stops on release and at a pull's end |
| WheelSpin | 9113312788 (Baseball Lots Of Variations 1), one slide about 0.5 s (PlaybackRegion), volume about 0.3 | 3D at the tractor's rear on a stall |
| KiteFlutter | 9114461415 (Flag Flapping 1), Looped, a LoopRegion by ear (check the seam: a 7 s take), volume about 0.15 | 3D at the own kite from GO to the result; x1.3 volume during a gust |
| CountryGust, WeighTick, WeighOffBell, Ribbon, PennantFlap, PennantBell, PunchClack, GameStart, Claps, UiTap, DuckJoin | as shipped | as the table above |

A key with no take plays silence (Sfx), so a missing row is a quiet moment, never an error.

---

## 9. Measured (the mobile arithmetic check, v2-d51-98, three devices; device px)

Rigs in CoreGui of the CoreUISafeInsets area (844x390 with a 47 px notch a side and a 21 px home bar, 667x375, 1920x1080),
with clones of what stays on screen in a round (the purse, the bag button, the event chip, Leave, the BigButton) and the worst
copy. The final run after the fixes of replay file 10:

| Check | 844x390 | 667x375 | 1920x1080 |
|---|---|---|---|
| New pieces inside the safe area, under the 58 px band | yes | yes | yes |
| Pull: card, Dial, BigButton, Leave clear of each other, the purse, the bag, the event chip | yes | yes | yes |
| Kite: card, GustCue, Slider column, knob at both ends, Cue clear of each other and of what stays | yes | yes | yes |
| Dial, cards, GustCue, Cue clear of the real jump button's place | yes | yes | - |
| Targets 44 px or more (Thumb, LookButton, CheerButton, PropButton) | 47 / 78 / 53 / 53 | 48 / 80 / 54 / 54 | 60 / 119 / 82 / 82 |
| Labels filled with the worst words that fit at 14 px or more | 46 of 46 | 42 of 46 (the tiles' names: section 3.2) | 46 of 46 |
| Bubble in mode Kite (GameButton + LookButton) | 317 x 90 | 323 x 92 | 458 x 130 |
| Fair Card at four: card / punch / compact hole | 39 / 29 / 26 px | 34 / 27 / 27 px | 54 / 36 / 38 px |
| Five tiles reachable | no as built; yes with FairCard's fitCanvas (section 3.2, verified in a play client too) | the same | the same |

World GUIs (adorned to the real parts): SignGui_pull 7 labels and SignGui_kite 6, all fit, all 0.30 studs or taller; the
re-laid rail: badges fit, pennants inside the board and clear of the slots.

---

## 10. Copy: the keys this build shows, and proposals (the scripter owns Content; keys may not change)

Used as 239 4.7 lists them: ButtonPull, ButtonFly, ButtonLook, ButtonCheer, ButtonRide, PullGo, BigHold, BigReady, PullCount,
PullGoalPunch, PullGoalPennant, KiteGoalPunch, KiteGoalPennant, GustComing, KiteLeft, MarkFeet, SignClear_pull,
SignClear_kite, SignMarkLoad, SignMarkLoads, SignpostPull, TodayBest, ResultBestToday.

Proposed:
| Key | Words | Where | Why |
|---|---|---|---|
| KiteGo | "Fly!" | Slider.Cue at GO | the kite's GO word (the pull has PullGo "Pull!") |
| PullCount (word change) | "Pull {n} of {total} · {pumpkins}" with {pumpkins} = SignMarkLoad / SignMarkLoads | Panel.Pull.PullLabel | "Pull 1 of 3 · 1 pumpkins" otherwise; a player sees the first pull's words first |

Every proposed and listed line was measured in its label at 14 px or more on both phones (section 9): "Pennant: pull 3
pumpkins" and "A full pull for a punch" take two lines in the GoalLabel and fit; "Gust coming!" fits the GustCue (180 x 38 at
844x390, 160 x 34 at 667x375); "Fly!" fits the Cue.

---

## 11. Open questions

1. (scripter) FairPlay.setLine for a layout without a header: write `layout.GoalLabel` (section 2.2), or have the two modules
   write their GoalLabel themselves? Either works; pick one so the Line is never written twice.
2. (scripter) The kite's countdown on `Slider.Cue` (section 2.4): FairPlay's renderBig writes the Cue for `control == "Slider"`
   the way it writes the BigButton for the others, with words { ready = "BigReady", go = "KiteGo" } and no play word (the Cue
   hides after GO).
3. (GM) The camera frames: the BigButton covers the bottom-right corner of the pull's view, where the sleds start (the frame is
   x 13-67 at 16:9 and the sleds stand at x 66-70). Check the lane-1 sled is not hidden under the BigButton at 844x390 in the
   frames proof (239 5.9 #10), and the kite's height at 500 ft stays left of the slider column.
4. (GM) A pennant earned by a grower who has never weighed a pumpkin shows nowhere on the rail: GardenService enables the faces
   only for an owner with a weigh-in or a rosette, and writeRail must not write Enabled. Accept (nearly every grower weighs
   first), or let GardenService count pennants too.
5. (scripter) The tiles' order (section 3.2): today's useful games first, or Content order as shipped?
