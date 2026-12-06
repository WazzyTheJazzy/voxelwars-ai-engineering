# Drop 5 experience handoff: the names, states, motion, sound and feel the client wires

Experience-designer, build mode, 2026-10-24 (report 228). For luau-scripter's client step (FairPlay, FairCard, Regatta,
GuessStand, Ducklings, PropLife and the modified ActionBubble, RibbonsPage, GrowerBeds), the reviewer's client lens, the
ui-designer finisher and the playtester's Test 1 and Test 5 manifest.

Scope: Aiden's "core games first" (GM, 2026-10-24). This release is the blueprint's MUST set: the Pumpkin Regatta, Guess
the Weight, Lost Ducklings, the Fair Card with **3 holes**, pennants, bests, "Today's best here", the props that answer back
and 217's sign story. The Tractor Pull (S1), Kite Hill (S2) and S3-S6 come in a follow-up (section 12 lists what it adds).

Sources: board `art/review-drop5/board-directions.html` (direction B), spec report 124, architecture-v2-drop5.md A1-A13 and
the UI Brief with GM decisions 1-79, rebase 185 (A1, A3, A4, A7, A12, UI Brief delta win), reports 190, 190b, 217 F1, 222.

Replay files: `ui/v2-d5-00-kit.luau` to `08` (08 = the world-GUI templates), the undo `ui/v2-d5-97-rollback.luau`, the
check `ui/v2-d5-98-mobile-check.luau`, the prop generator `tools/d5-props/`.

---

## 0. Everything ships off, and what the client turns on

A publish before the release flip shows nothing new. The code turns each piece on only while ReplicatedStorage
`FairOpen` is true (FairCardService publishes it: true in Studio, and on live servers once `Balance.Fair.LiveEnabled` is
true). If `FairOpen` goes false during a session, hide them all again.

| Piece | Ships as | Who turns it on, and the property | When |
|---|---|---|---|
| `StarterGui.GameGui` | `Enabled = false`, all four children `Visible = false` | `PlayerGui.GameGui.Enabled = true` (FairPlay.init) | FairOpen; children stay hidden until a round |
| `StarterGui.CardGui` | `Enabled = false`, `Panel` and `Punch` `Visible = false` | `PlayerGui.CardGui.Enabled = true` (FairCard.init) | FairOpen; Panel on open, Punch in its moment |
| `ActionGui.Bubble.Buttons.GameButton` | `Visible = false` | `Visible`, by ActionBubble.render (MODE_BUTTONS Game) | a Game offer has the focus (FairPlay offers nothing while FairOpen is false) |
| `ActionGui.Bubble.Buttons.PropButton` | `Visible = false` | `Visible`, by ActionBubble.render (MODE_BUTTONS Prop) | a Prop offer has the focus (PropLife offers nothing while FairOpen is false) |
| `SatchelGui.Satchel.Pages.RibbonsPage.FairCard` | `Visible = false`; the page's rows in today's layout | `FairCard.Visible = true` and the card layout (section 4) | FairOpen and the card is introduced |
| `ReplicatedStorage.Assets.Ui.GrowerSign.Panel.StoryLabel` | `Text = ""`, `Visible = false` | `Text` and `Visible = Text ~= ""` (GrowerBeds.build, 217) | FairOpen (keep the story with the release) |
| `Assets.Ui.DuckPeep` | `Enabled = false` (template) | clones `Enabled` in turn | Ducklings, while FairOpen |
| `Assets.Fx.DuckHop` | emitters `Enabled = false` (template) | `Fx.burst("DuckHop", ...)` | Ducklings |
| `Assets.Games.*` | templates | clones | Regatta and Ducklings |
| `Assets.Ui.SignGui_guess`, `SignGui_regatta`, `SignGui_ducks` | templates, `Enabled = false` | FairCardService clones one onto each GameSign as `SignGui`, writes it, then `Enabled = FairOpen` (section 11) | FairOpen |
| `Assets.Ui.DockBoard` | template, `Enabled = false` | Client.Regatta clones it onto `DockBoardAnchor`, `Enabled = FairOpen` | FairOpen |
| `Assets.Ui.StakeGui` | template, `Enabled = false` | Client.GuessStand clones it onto the Stake; `Enabled = true` for the guesser only | the guesser's own guess is waiting or revealed |

---

## 1. ActionGui.Bubble.Buttons (the bubble's two new buttons)

**GameButton** (ImageButton, LayoutOrder 11): a clone of the shipped TendButton (green disc, portrait, verb, status, E).
- ActionBubble: `WIDTH.GameButton = 228`; `LABEL_COPY.GameButton = "ButtonPlay"` (fallback words only);
  `MODE_BUTTONS.Game = { "GameButton" }`.
- render writes from the offer's view: `Label` ← view.label (ButtonRace "Race", ButtonGuess "Guess"); `StatusLabel` ←
  view.status (up to two lines at 14-16 px in 150 px: tested with "Revealed at the weigh-off in 6:10" and
  "Punched today · best 18 lbs off"); `Portrait` ← `ClientState.setPicture(portrait, "Items.Game_<id>")`; the Bubble's
  `GameId` hook ← view.gameId.
- Status words (Copy): LineToday "Today: a punch" (the punch is still open), LinePunched "Punched today · best {mark}",
  while a race gathers LineNextRace and LineBoats joined: "Next race in 0:05 · 3 boats ready".
- `Glow` (as Tend's, `setGlow`): on while today's punch is still open, so a game that pays today invites.
- `KeyHint` "E": the game's StartPrompt (E, gamepad ButtonX). A tap or E fires `Fair_Start(gameIndex, 0)`.

**PropButton** (ImageButton, LayoutOrder 12): a clone of the shipped StallButton (cream disc, label, E), with drawn glyphs.
- `WIDTH.PropButton = 58`; `LABEL_COPY.PropButton = "ButtonPat"`; `MODE_BUTTONS.Prop = { "PropButton" }`.
- **The glyph rule (MUST, one line in render):** the Prop view carries `glyph` ("Pat", "Splash" or "Sit");
  `for _, g in PropButton.Glyphs:GetChildren() do g.Visible = g.Name == view.glyph end`. All three ship hidden, so a
  view without a glyph shows an empty disc: the playtester checks the glyph matches the label.
  - Pat: a red heart (the cows). Splash: three water drops (the pond). Sit: a hay bale (benches, stacks, blankets).
- `Label` ← ButtonPat "Pat" / ButtonSplash "Splash" / ButtonSit "Sit". `KeyHint` "E": the ReactPrompt or SitPrompt.

**Not built (scope cut):** `LookButton` (S2) and `CheerButton` (S4). **Do not list them in LABEL_COPY, MODE_BUTTONS or
WIDTH this release:** ActionBubble.init calls `ClientState.need` on every LABEL_COPY button and would stop the client.
Offer ranks this release: Game 1, Prop 3, Talk 4 (Kite 1 and Cheer 2 come back with the follow-up).

---

## 2. StarterGui.GameGui (DisplayOrder 25, CoreUISafeInsets, ResetOnSpawn false)

Hooks (attributes on GameGui, test only): `GameId` (""), `RoundPhase` ("", "Gathering", "Countdown", "Playing", "Result").

### 2.1 Panel: one card, two layouts
`Panel` is the round's card (Shadow, Face, PopScale; constraints named `Aspect` and `Bounds`). Each game's subframe carries
its layout as attributes. **At a round's start (FairRound turns to the game), apply the game's layout:**

```lua
local function applyLayout(panel: Frame, layout: Frame)
	panel.AnchorPoint = layout:GetAttribute("PanelAnchor")
	panel.Position = layout:GetAttribute("PanelPosition")
	panel.Size = layout:GetAttribute("PanelSize")
	(panel.Aspect :: UIAspectRatioConstraint).AspectRatio = layout:GetAttribute("PanelAspect")
	(panel.Bounds :: UISizeConstraint).MinSize = layout:GetAttribute("PanelMinSize")
	(panel.Bounds :: UISizeConstraint).MaxSize = layout:GetAttribute("PanelMaxSize")
	local header = layout:GetAttribute("ShowsHeader") == true
	panel.Portrait.Visible, panel.Title.Visible, panel.Line.Visible = header, header, header
	for _, sub in { panel.Regatta, panel.Guess } do sub.Visible = sub == layout end
end
```

| Layout | Where (844x390, measured) | Header |
|---|---|---|
| `Panel.Regatta` | the strip in the GoalChip's place beside the purse (the chip steps aside; the purse stays): 341 x 95 px, its right end 18 px left of Leave | shown |
| `Panel.Guess` | the card left of centre under the purse, so the cart's pumpkin shows on the right: 393 x 243 px | hidden (the question is the title) |

Header: `Portrait` ← `Items.Game_<id>`; `Title` ← FairGames displayName; `Line` ← the round's goal (copy in section 10:
Finish for a punch, or the next pennant's mark, or "3 boats ready" while gathering). Line fits 27 characters at 14 px.

Panel motion: in, `settle` (PopScale 0.9 → 1 with `Visible`) at 0.35 s after the camera starts its `ease-cam`; out, `leave`.

### 2.2 Panel.Regatta
| Name | Shows | Driver |
|---|---|---|
| `PlaceLabel` | "2nd" (Place<n>), "" while gathering or counting down; pops on a change. (RacePlace "{place} · {time}" is the one-line form; the strip splits it over PlaceLabel and TimeLabel) | the own lane's place from the lanes' progress |
| `TimeLabel` | gathering: the gather countdown "0:05"; countdown "3", "2", "1"; racing: the race clock "0:31" from RaceStartsAt; finished: the finish time | MillPond RaceState, GatherEndsAt, RaceStartsAt, Lane<k>FinishDs |
| `Standings.Lane1..Lane6` | one dot per lane: `Visible` = lane filled; `Position.X.Scale` = progress / Regatta.CourseStuds (clamped 0-1, smoothed at render); `BackgroundColor3` = the racer's shirt (FairFolk shirtHex) or, for a player, `PumpkinLook.colors(crop, mutation).body` of their heaviest | Lane<k>Progress, Lane<k>Racer, Lane<k>UserId |
| `Standings.LaneN.You` | the own lane's ring: own dot `Size = {0,0},{1.55,0}`, `ZIndex 7`, `You.Visible = true`; others `{0,0},{1.15,0}`, `ZIndex 5`, `You.Visible = false` | the local player's lane |
| `FinishLine` | a chequered flag at the course's end | static |
| `Steady` (+ `Steady.Label`, `PopScale`) | "Steady!" (RaceSteady), under the strip's right end | pop after Regatta.SteadyStrokes good strokes in a row; leave after 1.5 s or at the next non-good stroke |

### 2.3 Panel.Guess
| Name | Shows | Driver |
|---|---|---|
| `Question` | GuessQuestion "How heavy is this {crop}?" | GuessCrop |
| `HintLabel` | RibbonsHeaviest "Your heaviest: {lbs} lbs {crop}" (crop only, no look), hidden until something is weighed | Heaviest, HeaviestCrop |
| `Steelyard.Weight` (ImageButton, `UiSkipAnim`) | the brass weight; `Position.X.Scale = TravelFrom + (TravelTo - TravelFrom) * lbs / (Guess.MaxNotch * Guess.StepLbs)` with `Steelyard` attributes `TravelFrom` 0.04, `TravelTo` 0.96 | drag (touch or mouse): follow the pointer's x over `Steelyard`, clamp, snap to Guess.StepLbs; A/D ±10; the gamepad's left stick X |
| `Steelyard.Beam`, `Steelyard.Marks.Mark0/500/1000/1500/2000` | the beam and its marks 0 to 2,000 (same travel) | static |
| `LbsLabel` | GuessLbs "{lbs} lbs" | the weight; a 1.08 bump (`pop`) on each change |
| `MinusButton`, `PlusButton` (+ `.Label` "-10", "+10") | ±Guess.StepLbs; hold to repeat after 0.4 s every 0.08 s | ButtonFeel plays UiTap |
| `GuessButton` (+ `.Label` "Guess") | fires `Fair_Guess(notch)` (notch = lbs / Guess.StepLbs, 0..Guess.MaxNotch); then Label "Guessed", Face dimmed (transparency 0.3) until the result | Buy |
| `StatusLabel` | before: "One guess a day · weighed at the next weigh-off" (proposed key GuessHowTo); after: LineGuessed "Revealed at the weigh-off in {time}" | GuessRevealAt |

The camera: the Guess GameCamera should put the PumpkinMark near 70% of the screen's width, so the pumpkin stands right of the
card (world-builder or FairPlay's camera pose; the card covers x 1-53% of the safe area).

### 2.4 BigButton (ImageButton, `UiSkipAnim = true`: FairPlay owns its press feel and sound)
- About 118 px at 844x390 (120 at 667x375, 150 at desktop), its bottom-right corner 10 x 12 px inside the safe area's
  corner: over the touch jump button, which hides for the round.
- `Label` (Luckiest Guy, cream with an ink outline): gathering "Ready" (Face transparency 0.3); countdown "3", "2", "1"
  (each a `pop`); GO "Paddle!" (RaceGo) for 1 s; then "Paddle".
- A press: `PopScale` 1 → 0.9 in 0.06 s, back with `pop`; fires `Fair_Input(1, 0)` (kind Stroke, value 0).
- `Ring` (and `Ring.Stroke`): after each accepted stroke, and from GO, `Ring.Size` shrinks linearly from
  `Ring.FromScale` (1.45) to `Ring.ToScale` (1.0) over Regatta.RingSeconds and rests at 1.0.
  - `Stroke.Color`: `ClosingColor` until Regatta.RushedBelowSeconds (0.70 s), `GoodColor` from 0.70 to
    GoodUpToSeconds (0.95 s), then `ClosingColor` again (a late stroke still moves).
  - A splash (Δ under SplashBelowSeconds): `SplashColor` for 0.25 s, then the ring restarts. One colour change, never a flicker.
- `Face.BackgroundColor3` = the game's colour (regatta #2aa89c, as built).
- Keys: Space or a click; gamepad ButtonA (ContextActionService at high priority, so Space never jumps).

### 2.5 LeaveButton
`Visible` from Gathering to the result; `Fair_Leave`; Backspace or ButtonB (never Escape); UiClose.

### 2.6 Result (Frame, `Aspect`, `Bounds`, `PopScale`; hook `ResultKind`: "Finish", "DNF", "Guessed")
| Name | Shows | Motion and sound |
|---|---|---|
| `Title` | FairGames displayName | with the card: `settle` (PopScale 0.85 → 1) |
| `MarkLabel` | the mark in the game's unit: MarkSeconds "41.2 s"; the guess "420 lbs"; a DNF (row 34, mark 0): ResultOut "Out of time", no count, no pennant, no place | counts up (`count` 0.6-1.2 s) with WeighTick per step, throttled 0.1 s |
| `BestLabel` | ResultBest "Personal best!" (row 34 c = 1) or ResultBestToday "Best today: {mark}"; the guess: LineGuessed | appears with the count's end |
| `PlaceLabel` | regatta only: "{place} of {boats}" (proposed ResultPlace); `Visible = false` for the guess | |
| `Pennant` (+ `Flag`, `Star1..Star3`, `PopScale` each) | a new pennant only (row 33): `Flag.ImageColor3` = the game's colour; stars by tier, x 0.50 (1), 0.36 and 0.64 (2), 0.24, 0.50 and 0.76 (3) | drops in after the count (Position from y −0.3 above home, `settle`), then each star `pop`s 0.12 s apart; PennantFlap, then PennantBell 0.15 s later (never Ribbon: a pennant must not sound like a ribbon, A2) |
| `PunchLine` | on this round's punch (row 31): ResultPunch "Punched!" or, with the count, the proposed ResultPunchCount "Punched! {n} of {total}"; FairCardFirst on the first ever; ResultPunched when already punched today; `Visible = false` otherwise and for the guess | `pop` with PunchClack |
| `AgainButton` | regatta: Again (the next race); guess: `Visible = false` (one guess a day) | UiTap |
| `DoneButton` | ends the moment | UiClose |

---

## 3. StarterGui.CardGui (DisplayOrder 35, CoreUISafeInsets, ResetOnSpawn false)

### 3.1 Panel (ClientState panel "Card"; hook `CardOpen`)
Opened by a tap on the chip's FairCard goal (GoalPicker's source `openPanel`) and by RibbonsPage's `OpenButton`. It stays
under the HUD row, left of the bag button and clear of the touch jump button (measured at 844x390 and 667x375).
Open: UiOpen, `Visible`, PopScale 0.9 → 1 (`settle`). Close (`CloseButton`): UiClose, `leave`.

| Name | Shows | Driver |
|---|---|---|
| `Title` | FairCardTitle "Fair Card" | |
| `NewCard` | FairCardNew "New card in {time}" or FairCardFull "Full! New card in {time}" (hours only; minutes under an hour) | FairDay, the season clock |
| `Holes.Hole1..Hole3` (`Picture`, `Empty`, `PopScale`) | hole i punched (i ≤ CardHoles): `Picture.Visible = true`, `Empty.Visible = false`, `Picture` = `Items.Game_<id>` of a game that punched; else `Empty`. **Order:** `CardPunched` is a bitmask with no order, so on join build the list from its set bits in Content order (the featured game twice, side by side), then append each row-31 punch as it happens, so the punch moment's new hole always shows the game just played | CardHoles, CardPunched, FairFeatured, row 31 |
| `Prize.Portrait`, `Prize.Label`, `Prize.Tomorrow` | the day's prize (a seed: the crop's plain portrait; coins: Items.Coin); FairCardPrize "Full card: {prize}"; FairCardTomorrow "Tomorrow: {prize}" (two lines allowed) | FairPrize, FairRules.prizeFor |
| `Games` (ScrollingFrame, sideways) | one tile per enabled game in Content order: `Tile_guess`, `Tile_ducks`, `Tile_regatta`; three fit with no scroll, five will scroll by themselves | |
| `Tile_<id>.Picture` | the game's picture (set in the template) | |
| `Tile_<id>.Tick` | `Visible` = the game's bit is set in `CardPunched` (a drawn green check) | CardPunched |
| `Tile_<id>.Featured` (+ `.Label` "×2", drawn; FairCardFeatured's "×2 this week" is too long for the badge and is not shown here) | `Visible` = the featured game this week | FairFeatured |
| `Tile_<id>.NameLabel` | the game's displayName (two lines allowed; static in the template) | |
| `Tile_<id>.StatusLabel` | not punched: LineToday "Today: a punch"; punched: "Punched · {best today}" (proposed FairCardTilePunched); a guess waiting: "Revealed at the weigh-off"; ducks: FairCardDucks "{n} of {total} found" (one line; n = the set bits of `DucksFound`, a bitmask for `DuckDay`); paused: LinePaused | Best_*, GuessRevealAt, DucksFound |
| `Tile_<id>.Pennants.P1..P3` | earned (Pennant_<id> ≥ i): ImageTransparency 0; not yet: 0.7; tinted in the game's colour (set). No stars at this size | Pennant_<id> |
| `Tile_ducks.Areas.Area_fair/_farm/_fields/_hill` | lit (0) while a duckling not yet found today hides in that area; dim (0.65) otherwise | DuckDay, DuckSpot1..5, DucksFound |
| `Tile_<id>.ShowMe` (+ `.Label`) | FairCardShowMe "Show me": closes the panel (`leave`) and draws the Trail to the game's GameSign; ducks lead to the NestBox, never to a duckling | UiTap (ButtonFeel) |
| `CloseButton` | closes | UiClose |

### 3.2 Punch: the 1.6 s punch moment (`ClientState.beginMoment("Punch")`; hook `PunchKind`: "Punch", "Full", "")
Waits for `busy()` like every beat: a punch during a round plays after Done.

| t (s) | What | Motion | Sound | FX |
|---|---|---|---|---|
| 0 | `Visible`; Position from the `FromPosition` attribute to `HomePosition` (the event chip's spot, under the HUD row's left end) | `settle` 0.35 | | |
| 0 | `Holes` shows the holes before this punch; the new one(s) still `Empty` | | | |
| 0.35 | the new hole pops (`PopScale` 1.25 → 1) and turns `Empty` → `Picture` | `pop` 0.18 | PunchClack | `Crumbs`: move it onto the new hole, `Visible`, each `Bit1..Bit6` tweens from the centre to its `ToPosition` attribute (`pop`) while its BackgroundTransparency goes to 1 (`leave`) |
| 0.35 | `Title` "Punch! {n} of {total}" (proposed PunchTitle), or FairCardFirst "Your Fair Card! {n} of {total}"; `Line` the game's name | | | |
| 0.47 | featured (+2): the second hole pops 0.12 s after the first | `pop` | PunchClack | crumbs again |
| 0.35-1.25 | hold (FairCard.PunchHoldSeconds 0.9); the chip's bar counts up (Hud "punch" beat) | `count` 0.6 | | |
| 1.25 | out to FromPosition, then `Visible = false` | `leave` 0.2 | | |

**The full card** (row 31 d = 1, PunchKind "Full"): after the hold, `Glow` fades in (`settle`) with the **Sparkle sound**
(`Balance.Audio.Sparkle`; there is no Sparkle FX, the glow is the light); `Title` "Full card!", `Line` "+{prize}"; the prize
(row 32: b coins, c crop index, d seeds) flies as the gift does in Satchel: seeds
`Fx.fly(Fx.guiPoint(Punch), Hud.bagButton(), ClientState.cropImage(cropId), 1, Balance.WeighIn.CoinFlySeconds)`, coins
`Fx.fly(Fx.guiPoint(Punch), Hud.purseIcon(), nil, <coin sprites>, Balance.WeighIn.CoinFlySeconds)` with Coins on arrival;
GoalDone, then Claim; hold 1.2 s more; out. Then `GoalPicker.noteFairCardFull(prizeText)`.

---

## 4. SatchelGui.Satchel.Pages.RibbonsPage.FairCard and the page's card layout

`FairCard` (Face, `Holes.Hole1..Hole3`, `TitleLabel`, `PrizeLabel`, `OpenButton`) sits at the page's top. The page is full,
so **the rows move only while the card shows** (renderCompact):

```lua
local function cardLayout(page: Frame, on: boolean)
	page.FairCard.Visible = on
	for _, row in page:GetChildren() do
		if row:GetAttribute("CardPosition") then
			row.Position = row:GetAttribute(if on then "CardPosition" else "RestPosition")
			row.Size = row:GetAttribute(if on then "CardSize" else "RestSize")
		end
		if row:GetAttribute("CardVisible") == false then row.Visible = not on end
	end
end
```
- Rows with Card* and Rest*: `Ladder`, `Rosettes`, `Heaviest`. Rest* is today's exact layout; with the card the ladder and
  rosettes keep their full width (labels 14 px or more: "1,000 lbs" and "Entered ×12" fit) and the heaviest line keeps its row.
- `BestTitle` and `ContestTitle` (`CardVisible = false`) step out while the card shows: the page is 191 px tall at 844x390,
  and nothing else fits. The pictures carry the two sections.
- Holes as the panel's. `TitleLabel` FairCardTitle; `PrizeLabel` FairCardPrize, or "Full card!" when it is full. No countdown here.
- `OpenButton` (+ `.Label`, proposed key RibbonsCardOpen "Open card"): closes the satchel, then opens CardGui.Panel (one panel
  at a time).

---

## 5. Assets.Ui.GrowerSign.Panel.StoryLabel (217 F1)

- GrowerBeds.build: `StoryLabel.Text = ClientState.copy(person.story)`; `Visible = Text ~= ""` while FairOpen.
- The panel is re-laid in the template: owner 10-66 px (52), mark 72-106 (32), story 112-144 (30), days 150-196 (44).
  Measured on a real bed sign: every owner, days and story line fits; the widest story ("Once a day, never Sundays") is
  287 of 440 px, so `Folk.SignStoryMaxChars = 26` holds and need not change.
- Copy review: all six drafts keep their words (each names its row's schedule; the sign voice speaks about its grower, so
  Pip's "on his break" reads right on "Pip's Prize Pumpkin").

---

## 6. ReplicatedStorage.Assets.Games (client clones; outside the arrival preload)

| Template | Parts | Pivot and attachments | Use |
|---|---|---|---|
| `PumpkinBoat` (Model, PrimaryPart Body) | `Body` (rind, UsePartColor), `Ribs` (grooves, UsePartColor), `Fittings` (cut flesh, stem, seat; baked colours) | pivot = the base centre; `Fittings.RiderSeat` (0, 2, 0.5) facing −Z: the rider's hips; `Fittings.PaddleGrip` (1.5, 3.25, −0.75); `Body.Bow` (0, 0.3, −4.6), `Body.Stern` (0, 0.3, 4.6) | the player's boat: `PumpkinLook.apply(boat, crop, mutation)` with HeaviestCrop and HeaviestMutation paints Body and Ribs (Moonlit ribs glow Neon) |
| `RacerBoat_mabel`, `_theo`, `_rosie`, `_fern`, `_bert` | `Body`, `Ribs` pre-painted in the racer's crop (jarrahdale, cinderella, lumina, sugarpie, patch), `Fittings` with the racer seated (their 4.1.3 voxel head, hat, torso; arms forward) | as above, no RiderSeat; attributes `RacerId`, `CropId` | the racers' lanes; never repaint them |
| `Paddle` (UnionOperation) | 1 | pivot at the grip, hanging along −Y; `BladeTip` at the blade | one per boat, pivoted to `PaddleGrip` |
| `Duckling` (UnionOperation) | 1 | pivot at its feet's centre, bill toward −Z | followers, homes |

Boat rules:
- **Draft** (190 #1): the base pivot at y −0.25 in the pond (surface y 0); idle bob ±0.15 (`float`, 2.5 s Sine InOut
  looping); never below −0.4, or the pond shows inside the hull.
- **Heading:** the bow is −Z; lanes run +X, so yaw −90° (`CFrame.Angles(0, math.rad(-90), 0)` turns −Z to +X).
- **Finish** (190b #5): a finished boat stops with its centre on x 162, bow under the banner, and never glides past.
- **Looks:** a Golden, Frosted, Moonlit or Jack boat may carry its look's FX on Body through `Fx.attach` (GoldSparkle,
  FrostFlecks, MoonMotes, JackGlow) capped at 2 per second: your Golden Jarrahdale sparkles on the water.
- **Paddle strokes:** on each accepted good stroke, swing the paddle about its grip in 0.35 s (blade out over the side by
  25°, sweeping from 30° forward to 40° back), recover in 0.3 s (`settle`); burst WaterSplash (10) and play PaddleSplash at
  `BladeTip` as the blade passes the waterline. Rushed: a 60% swing and 6. A splash (too early): a short flick, a soft plop
  (PaddleSplash at 0.5 volume, 0.8 speed), no burst. Racers stroke at their pace's rhythm (about pace / 47 s).
- **The surge** on a good stroke: the boat's nose lifts 2° and settles (`pop` then `settle`); WaterSplash (8) at `Bow`.
- **Budget:** a boat is 4 parts (Body, Ribs, Fittings, Paddle), so 6 boats are 24 client-local parts, not board #3's 18:
  +6 on the 290 line, against the 30 the S1 and S2 cut frees. Each racer's Fittings is one union of 215-304 voxel boxes.

Duckling rules: followers 2 studs apart (Ducks.FollowGapStuds) along the leader's path, facing their heading; a waddle of
±6° about the forward axis at a 0.5 s period while moving; the join hop: up 0.6 stud (`pop`), down (`settle`), with
`Fx.burst("DuckHop", feet)`; they hop when you jump and wait at a game's edge; home: each hops into the water in a 0.5 s arc
to its mother and fades behind the nest (`leave`).

---

## 7. Assets.Fx.DuckHop and Assets.Ui.DuckPeep

- `Fx.DuckHop` (Attachment; `BurstDefault` 6; `Puff` share 0.67, `Down` share 0.33): a soft dust puff and two bits of yellow
  down at a duckling's feet when it joins your line. `Fx.burst("DuckHop", cframe)`.
- `Ui.DuckPeep` (BillboardGui, `Enabled = false`, 104 x 46 px, `MaxDistance` 40 = Ducks.PeepStuds, `AlwaysOnTop = false`
  so hedges and walls hide it; `Card.Picture` the duckling, `Card.Label` "Peep!", `PopScale`): **report 222 found no
  licensed duckling peep, so the peep is seen first and heard as the pitched-up pond quack (DucklingPeep, section 9).** Keep
  one pooled clone per hidden duckling within 40 studs, its Adornee the spot; every 4-6 s (Ducks.PeepEverySeconds)
  `Enabled`, PopScale 0 → 1 (`pop`), hold 1.2 s, out (`leave`), with DucklingPeep at the spot.

Reused (all present under Assets.Fx): Confetti (the finish 40; a duck parade 12), WaterSplash (strokes 10, the surge 8,
ducklings home 8, the pond splash 12), PondRipple (home), TrailSparkle (Show me), GoldSparkle, FrostFlecks, MoonMotes and
JackGlow (a boat's look). CartDust is not used this release. The full card has no 3D burst: its glow and the Sparkle sound.

---

## 8. The moments (MUST)

Motion tokens are Balance.Motion's: `pop` 0.18 Back Out, `settle` 0.35 Quad Out, `leave` 0.2 Quad In, `count` 0.6-1.2
Quad Out, `float` 2.5 Sine InOut, `ease-cam` 0.6 Sine InOut. Nothing flashes faster than 3 times a second.

| Moment | t | What the player sees and does | Motion | Sound | FX |
|---|---|---|---|---|---|
| Walk up to the dock or the cart | — | the bubble beside the sign: the game's picture, "Race" or "Guess", today's line | the bubble's `pop` | none | |
| Tap Race or Guess | 0 | controls pause (thumbstick and jump hide) | | UiTap (ButtonFeel), then GameStart when FairRound turns | |
| | 0-0.6 | the camera eases to the GameCamera; the chip, marker and event chip step aside; the purse stays | `ease-cam`; `leave` | | |
| | 0.35 | the Panel (its layout applied) settles in; BigButton and Leave pop in | `settle`; `pop` | | |
| Race gathering | ≤ 8 | "3 boats ready", the gather countdown; the racers' boats bob at the start | `float` | | |
| Countdown | 3 s | "3", "2", "1" on the big button | `pop` each | WeighTick each | |
| GO | 0 | "Paddle!" | `pop` | WeighOffBell (3D at the dock) | |
| A good stroke | per tap | the ring is green as it meets the button; the boat surges; "Steady!" after three | button bump, ring restart, nose `pop`/`settle` | PaddleSplash (3D, pitch ±6%) | WaterSplash 10 at BladeTip, 8 at Bow |
| A splash (too early) | per tap | the ring turns red for 0.25 s and restarts; no headway | one colour change | soft plop (PaddleSplash 0.5 vol, 0.8 speed) | none |
| Finish | 0 | your bow at the banner; the big button leaves | `leave` | Claps | Confetti 40 at the banner |
| Result | +3 s | the card: the time counts up, your place, a pennant drops in, its stars pop, the punch line | `settle`, `count`, `settle`, `pop` | WeighTick, PennantFlap + PennantBell, PunchClack | |
| Done | 0-0.6 | the camera eases back; controls and the HUD return; then the punch card | `ease-cam`; `settle` | UiClose | |
| Guess: drag the weight | live | the brass weight follows your thumb in 10-lb steps; the lbs number bumps | `pop` 1.08 on change | UiTap per 100 lbs (throttled) | |
| Guess: tap Guess | 0 | "Guessed"; the result card: "420 lbs · Revealed at the weigh-off in 6:10" | `settle` | Buy | |
| Guess reveal (weigh-off end, row 35) | 0 | the notice card for you alone; near the cart your stake's "?" card turns over to the true weight (StakeGui, section 11) and counts up | Question `leave` (Size X to 0), RevealLabel `pop` (Size X from 0), `count` | WeighTick, then PennantFlap + PennantBell (a pennant) or GoalDone (a punch) | |
| Duckling heard (and seen) | every 4-6 s in 40 studs | "Peep!" over its hiding place, hidden by walls | `pop`, `leave` | DucklingPeep (the pitched-up quack, 3D, section 9) | |
| Duckling found | 0 | it hops out and falls in behind you; "2 of 5" floats over it | hop `pop`/`settle` | DuckJoin | DuckHop 6 |
| Ducklings home | 0 | they hop into the pond to their mother | 0.5 s arc, `leave` | CountryQuack | WaterSplash 8, PondRipple |
| All five home | 0 | the punch card | (section 3.2) | GoalDone, PunchClack | |
| Duck parade (two parades within 10 s) | 0 | "Duck parade!" over the pond | `pop` | Claps | Confetti 12 |
| Pat a cow | 0 | the cow turns its head to you and nods | CountrysideLife.react | UiTap; CountryMoo when a take exists (none now) | |
| Splash at the pond | 0 | the ducks scatter 3 studs and regroup over 3 s | react | CountryQuack, Water | WaterSplash 12 at the PondReactAnchor |
| Sit | 0 | you walk onto the seat and sit; a jump or a move stands you up | | UiTap | |
| The card's introduction | ~min 5 | the host's line at the gate; the chip shows "Fair Card · 0 of 3" | chip `pop` | the host's line | |
| Open the card | 0 | the panel settles in; Show me draws the gold trail and closes it | `settle`; `leave` | UiOpen; UiTap; UiClose | TrailSparkle (existing) |

---

## 9. Sound rows (the five 222 rows are in Balance.Audio already, written by luau-scripter step 1, report 226; nobody has listened yet)

| Key | Row in Balance.Audio (id, volume, speed, regionEnd, looped) | Group | How it plays |
|---|---|---|---|
| PunchClack | 9118826892 (Scissors Snap 1), 0.35, 1, 0.3, false | Ui | the first snap only, once per new hole |
| PennantFlap | 9113818130 (Cloth Flap 3, 222's 1a), 0.3, 1, 0.3, false | Ui | one flag flick as the pennant drops in |
| PennantBell | 9116223604 (Large Metal Triangle Single Ringing Hits 1, 222's 1b), 0.25, 1, 0 (whole), false | Ui | the country-fair triangle, 0.15 s after the flick (222's pair). The existing Ribbon (a synth bell) stays the ribbons' own sound, so a pennant never sounds like a ribbon. The take mutes itself; if its tail rings past about 0.6 s, set regionEnd 0.6 at the ear check |
| GameStart | 9119976843 (Temple Blocks Single Soft Strikes 11), 0.35, 1, 0 (whole), false | Ui | one soft knock when FairRound turns to the game. 222 says one hit: slice at the ear check if the take holds more |
| PaddleSplash | 9117137917 (Oars Fast Rowing In Water 2), 0.3, 1, 0.4, false | World (3D at BladeTip) | one dip per accepted stroke; jitter the pitch ±6%; a splash (too early) plays it at 0.5 volume and 0.8 speed |
| DucklingPeep | proposed: 1845012569 (CountryQuack's take), 0.15, **1.45**, 0.8, false | World (3D at the hiding spot, RollOffMaxDistance 40 = Ducks.PeepStuds) | report 222 found no licensed duckling peep; the pond's quack pitched up reads as a small one (about 0.55 s), as PodiumHop and Boost reuse takes. Plays with the DuckPeep bubble. If the ear check says no, drop the row and the bubble alone is the cue |
| DuckJoin | proposed: 1845012569, 0.3, 1.3, 0.8, false | Ui | a found duckling's answer when it falls in behind you (else that moment is silent) |
| CountryMoo | absent | | no licensed take ("Bull Bellows" only) |
| PedalCreak, WheelSpin, KiteFlutter | not this release | | S1, S2 (follow-up) |

No new loop this release. Every Drop 5 sound is a short one-shot except the reused Claps and WeighOffBell. All seven rows
use licensed takes already listed in content/assets.json (222's picks, PreloadAsync Success 2026-10-23, and Drop 3's
CountryQuack). The five 222 rows are written; the two quack rows (DucklingPeep, DuckJoin) are this report's proposal, not
222's, and wait for the scripter to add them and the Game Master's ear check.

---

## 10. Copy: the keys this build shows, and proposed new keys (the scripter owns Content; words may change, keys may not)

Used as written (the keys in Content now, report 226; the Fair Card's own keys start with FairCard because the weigh-in
already owns CardNew and CardFirst): ButtonPlay (GameButton's fallback), ButtonRace, ButtonGuess, ButtonPat, ButtonSplash,
ButtonSit, LineToday, LinePunched, LineNextRace, LineBoats, LineGuessed, LinePaused, RaceGo, RaceSteady, RacePlace
(one-line form only), Place1..Place6 ("1st" to "6th"), GuessQuestion ("How heavy is this {crop}?"), GuessLbs,
RibbonsHeaviest, ResultBestToday, ResultBest, ResultPunch, ResultPunched, ResultOut, ResultAgain, ResultDone,
GoalFairCard, DoneFairCard, FairCardTitle, FairCardPrize, FairCardTomorrow, FairCardNew, FairCardFull, FairCardShowMe,
FairCardFirst, FairCardDucks ("{n} of {total} found"), GuessReveal ({actual}, {guess}, {off}, {band}), GuessRevealExact,
DuckParade; for the signs (Text): TodayBest, TodayBestNone ("Be the first today!"), SignClear_guess, SignClear_ducks,
SignClear_regatta, SignPaused, SignRacers, MarkSeconds, MarkLbsOff, NestCount ("%s of %s home today"). Not shown by this
build: FairCardFeatured (the tiles' badge is a drawn "×2").

Proposed (each fits its label at 14 px on both phones; length in characters):
| Key | Words | Where |
|---|---|---|
| GuessHowTo | "One guess a day · weighed at the next weigh-off" (47) | Panel.Guess.StatusLabel before the guess |
| RaceGoalPunch | "Finish for a punch" (18) | Panel.Line while racing, today's punch still open |
| RaceGoalPennant | "Pennant: under {time}" (≤ 22) | Panel.Line when punched: the next pennant's mark |
| ResultPlace | "{place} of {boats}" (≤ 10) | Result.PlaceLabel |
| ResultPunchCount | "Punched! {n} of {total}" (≤ 16) | Result.PunchLine |
| PunchTitle | "Punch! {n} of {total}" (≤ 14) | CardGui.Punch.Title |
| PunchFull | "Full card!" (10) | CardGui.Punch.Title on the full card |
| FairCardTilePunched | "Punched · {mark}" (≤ 22) | Tile StatusLabel |
| FairCardTileWaiting | "Revealed at the weigh-off" (25) | Tile_guess StatusLabel while a guess waits |
| RibbonsCardOpen | "Open card" (9) | RibbonsPage.FairCard.OpenButton.Label (not "CardOpen": that is CardGui.Panel's test hook) |
| DuckCount | "{n} of {total}" (6) | the FloatText over a found duckling |
| SignMarkUnder (Text) | "under %s" (≤ 12) | the regatta sign's Mark1..3 ("under 50 s"), with MarkSeconds |
| SignMarkWithin (Text) | "within %s%%" (≤ 11) | the guess sign's Mark1..3 ("within 10%") |
| DockIdle | "Race any time" (13) | DockBoard.TitleLabel when no race is gathering |
| DockRacing | "Race on!" (8) | DockBoard.TitleLabel while a race runs |
| StakeLbs | "{lbs} lbs" (≤ 9) | StakeGui.RevealLabel (GuessLbs's words serve too) |

Word changes proposed (keys kept): **SignFeatured "This week: counts double" → "×2"**: on the signs it sits in the red badge on
the game's picture, the Fair Card tiles' symbol (the host's HostFeatured line says it in words).

Glyphs: "·" and "×" are in Luckiest Guy and Nunito (the shipped "×{n}" proves ×); "-10" uses the ASCII hyphen, not U+2212;
no ★ text anywhere (stars are images); the tick and cross are drawn frames.

---

## 11. The world GUIs: templates in Assets.Ui, cloned onto the pieces at boot

The Drop 5 pieces stand in the Map without GUIs (read 2026-10-24: RegattaSign, GuessSign, NestBox.Box, the Stake and the
DockBoardAnchor have no children). The Map is the world-builder's area this run, so the GUIs are **templates** under
`ReplicatedStorage.Assets.Ui` (replay file 08), each `Enabled = false`, with attributes `CloneAs` (the name the clone takes),
`Target` (the piece) and `Writer`. Nothing in the Map changes, so a publish mid-build shows nothing new.

**Who clones what (one place each):**

```lua
-- FairCardService.init (server), once, after resolving the GameSign-tagged parts:
local template = Assets.Ui:FindFirstChild("SignGui_" .. gameId)   -- guess, regatta, ducks (the follow-up adds pull, kite)
local gui = template:Clone(); gui.Name = "SignGui"; gui.Parent = signPart   -- the GameSign part itself (ducks: NestBox.Box)
-- then write it (below) and keep gui.Enabled = FairOpen.
-- Client.Regatta.init: Assets.Ui.DockBoard:Clone() → Parent = MillPond.Dock.Planks.DockBoardAnchor (Enabled = FairOpen).
-- Client.GuessStand.init: Assets.Ui.StakeGui:Clone() → Parent = FestivalField.GuessStand.Stake (Enabled only for the guesser).
```
So the UI Brief's paths hold at run time: `<GameSign>.SignGui...`, `DockBoardAnchor.DockBoard...`, `Stake.StakeGui...`.

| Template (class) | Names the code writes | What it shows (sample in the template) | Notes |
|---|---|---|---|
| `SignGui_guess` (SurfaceGui, Front, 100 px a stud: 600 x 400 on the 6 x 4 board) | `TitleLabel` (static), `ClearLabel`, `Marks.Mark1..3`, `TodayLabel`, `Featured` (`Visible`) and `Featured.Label`; `Picture` and `Marks.Star1..3` are drawn | "Guess the Weight" · "Within 20% for a punch" · three gold pennants (1, 2, 3 stars) over "within 10%", "within 5%", "within 2%" · "Today's best here: Sunny · 4 lbs off" | ClearLabel ← SignClear_guess, or SignPaused while paused; Mark_i ← SignMarkWithin with the tier's percent; TodayLabel ← TodayBest (name, MarkLbsOff) or TodayBestNone |
| `SignGui_regatta` (the same, tighter) | as above + `RacersLabel` | "Pumpkin Regatta" · "Finish for a punch" · teal pennants over "under 50 s", "under 44 s", "under 40 s" · today's best · "Mabel 39 s · Theo 43.5 s · Rosie 46 s · Fern 49 s · Bert 53 s" | Mark_i ← SignMarkUnder with MarkSeconds; RacersLabel ← SignRacers (or built from FairRacers paces) |
| `SignGui_ducks` (BillboardGui, 4.6 x 2.3 studs, its bottom 0.1 stud above the nest's roof; MaxDistance 70) | `CountLabel`, `ClearLabel`, `Featured`; `TitleLabel` and `Picture` drawn. **No Marks and no TodayLabel** (A2: the nest shows today's count) | "Lost Ducklings" · "3 of 5 home today" · "Bring all five home for a punch" | the duck house is a 2.5 x 1-stud box with its door, too small for a painted sign; CountLabel ← NestCount ("%s of %s home today" with Balance.Ducks.Count). The ducks are each player's own (`DucksHome` is on the Player), so this one label is best written by Client.Ducklings on its local copy from the local player's DucksHome, and never by the server (question 7) |
| `DockBoard` (BillboardGui, 5.6 x 1.9 studs at the anchor (93, 5, 79); MaxDistance 90) | `TitleLabel`, `CountLabel` | "Next race in 0:05" · "3 boats ready" | gathering: LineNextRace from GatherEndsAt and LineBoats; racing: DockRacing "Race on!" and LineBoats; no race: DockIdle "Race any time", CountLabel "" (hidden). Write on change, at most once a second |
| `StakeGui` (SurfaceGui, Front, 50 px a stud over the 2.5 x 2.5-stud tag) | `Question` (`Visible`), `RevealLabel` (`Text`, `Visible`) | a crisp red "?" on cream, exactly over the voxel "?" | the guesser's clone only: Enabled while their guess waits; at the reveal (row 35) `Question` folds (`Size.X` 0.952 → 0, `leave`), then `RevealLabel` unfolds (0 → 0.952, `pop`) with "412 lbs" counting up (`count`, WeighTick) |

Measured with TextService on the worst words (report 228): every text is 0.30 studs or taller (14 px from 6 studs on a
390-px phone), the longest names wrap to two lines inside their boxes ("Today's best here: MegaWeighWonder_2012 · 1,999 lbs
off", the five racers), and nothing overlaps. No eye has seen them rendered yet: the first look is the play check.

**Still open: the gate rail's Pennants row** (`PatchN.Gate.RibbonRail.RailBoard.<RailFront, RailBack>.Pennants.Pennant_<id>`;
S5's cut keeps the row and drops only its pop). The 8 x 2-stud rail faces are full: the four ribbon slots (Ribbon, First,
Second, Third) are 88 px each in 400 px with 8-px gaps, and their pictures are a fixed 74 px square, so a pennant row needs
the rail's own Items re-laid on the Map (slots about 0.17 wide, pictures 0.6 tall, a Pennants frame on the right third with
three 40-px flags, and the keepsake slot build 2 reserves). That is Map work in another owner's area; it waits for the GM
to place it (section 13, question 1). The result card, the card tiles and the signs already show pennants.

---

## 12. What the follow-up (S1, S2, S3-S6) adds back

- Bubble: `LookButton` (kite looks, WIDTH 84, F) and `CheerButton` (S4, a drawn clapping glyph); ranks Kite 1, Cheer 2.
- GameGui: `Panel.Pull` (Dial, FeetLabel, PullLabel) and `Panel.Kite` (HeightLabel, TimeLabel, GustCue) with their own Panel*
  layout attributes; `GameGui.Slider` (Track, Band, Thumb).
- The card: `Hole4` in the panel, the punch and the compact card (each hole's width 0.31 → 0.23 so four fit); `Tile_pull`
  and `Tile_kite` (the Games list scrolls sideways by itself).
- Assets.Games: PedalTractor, PullSled, SledPumpkin, Kite; Assets.Fx: GustStreaks, CheerPuff; Audio: PedalCreak, WheelSpin,
  KiteFlutter.
- Assets.Ui: `SignGui_pull` and `SignGui_kite` (copies of `SignGui_guess`'s layout, red and sky-blue pennants, marks "3
  pumpkins" / "400 ft" already measured to fit); the rail's Pennants row with five flags if it is not in this release.

---

## 13. Open questions

1. (GM) The gate rail's Pennants row (section 11) needs the RailFront and RailBack Items re-laid on the Map: who, and in this
   release or the follow-up?
2. (scripter) The R15 rider pose on `RiderSeat`: the hip offset from HumanoidRootPart is the rig's; measure it in the first
   play check (the hips on the plank top, the head about 5.35 above the hull's base, 0.15 under the banner).
3. (answered) `ClientState.setPicture` takes `Crops.<id>.plain` (the `^Crops%.([^%.]+)%.([^%.]+)$` key) and `Items.Coin`, so
   `Prize.Portrait` needs no new key.
4. (GM) Halloween week: the hub folk wear costumes until Mon 2 Nov, while the racers' boats carry their plain outfits.
   Accepted as minor (the race views never hold the people's places); a costume variant is a follow-up if wanted.
5. (GM) The Hub signpost already carries `Board_Pull` "Tractor Pull" and `Board_Kite` "Kite Hill" faces. With S1 cut, the
   Tractor Pull board points at nothing this release: hide that board (or let FairCardService word it) until the follow-up.
   Kite Hill still ships as a lookout, so its board can stay.
6. (scripter) LABEL_COPY must not list LookButton or CheerButton (section 1): 185's hunk lists all four and would stop the
   client at init now that two are not built.
7. (scripter) Whose count does the nest sign show? The blueprint calls the signs server-written, but each player finds and
   brings home their own ducklings. The proposal is that FairCardService writes everything on the nest sign except
   `CountLabel`, which Client.Ducklings writes on its local copy ("3 of 5 home today" = your ducklings). If the server
   wrote it, everyone would see one stranger's count.
