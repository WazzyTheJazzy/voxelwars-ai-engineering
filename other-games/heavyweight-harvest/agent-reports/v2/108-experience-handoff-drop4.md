# Giant Pumpkin v2 Drop 4 "Prize Pumpkin Season": experience handoff for build step 5

Run: giant-pumpkin v2 drop 4, build step 4 (experience-designer, Mode build), 2026-10-15.
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697). Nothing was saved or published.
Architecture: `T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md` (A1-A7, Clarity fixes, UI Brief, Data Flow, Script Modifications).
Replay files, under `T-Interactive/games/giant-pumpkin/ui/`:
- writes: `v2-d4-01` … `v2-d4-20`;
- reads: `v2-d4-00a` … `00w`;
- checks: `98` (mobile check), `98b` (scroller check), `99b` (verify);
- records: `91` (capture calls), `92`-`94` (probes);
- `97` (rollback, not run).
Captures: `reports/v2/107-design-captures/01` … `11`.

This is the contract luau-scripter wires in build step 5. Each element below says what drives it, what it does, its motion token, its sound key (`Balance.Audio.<Key>`), its FX key (`ReplicatedStorage.Assets.Fx.<Key>`) and its test hook. Where something is a proposal and not a decision, it says so. Section 13 lists the open questions. Ask them; do not guess.

## 0. Rules that hold everywhere

- **Names are the contract.** `ClientState.find` and `ClientState.need` use a non-recursive `FindFirstChild`, so each path below is an exact chain of direct children. Visible text is never a hook.
- **Ship state.** Every label a script writes ships empty. Every element shown at runtime ships hidden. Dynamic pictures ship with `Image = ""` and a default `PortraitKey` attribute. Static pictures already hold their `Config.Portraits` id, also with a `PortraitKey`.
  - Presenters write `.Image` through `ClientState.itemImage(key)` or `ClientState.cropImage(cropId, look)`.
  - Gameplay never reads `PortraitKey`. It records what the picture shows, and the verify chunk reads it.
- **Screen text** is `TextScaled` with one `UITextSizeConstraint` (minimum 14). Do not set `TextWrapped = false` on a scaled label: Studio then turns `TextScaled` off too (measured; replay file 18).
- **World text** (SurfaceGuis, BillboardGuis) uses a fixed `TextSize`. Never switch it to scaled.
- **One UIScale per element.**
  - Buttons carry `PressScale`. ButtonFeel reuses an existing PressScale and never adds a second one.
  - Popping elements carry `PopScale`.
  - `HudGui.EventChip` has `UiSkipAnim = true`, so ButtonFeel leaves it alone. Its presenter plays `UiTap` and the bump itself.
- **Motion tokens** are `Fx.info(token)`, with `Balance.Motion`:
  - `pop` 0.18 s Back Out;
  - `settle` 0.35 s Quad Out;
  - `leave` 0.2 s Quad In;
  - `count` 0.6-1.2 s;
  - `float` 2.5 s Sine InOut;
  - `easeCam` 0.6 s.
  - Nothing flashes faster than 3 times a second, and idle loops stay under 6% scale.
- **Sound.** Every key named here exists in `Balance.Audio`; section 10 has the check. No new audio is needed.

## 1. HUD

### 1.1 `HudGui.EventChip` (ImageButton), the fair-evening chip (A3, UI Brief)

Tree:
- `PopScale` (UIScale);
- `Shadow`, `Face` (paper);
- `Accent` (circle);
- `Icon` (ImageLabel, PortraitKey `Items.Event_GoldenHour`);
- `NameLabel` (Luckiest Guy, 14-18);
- `TimeLabel` (Nunito Heavy, muted brown, 14-16);
- a UIAspectRatioConstraint (3.9) and a UISizeConstraint (min 171.6 x 44, max 234 x 60).

Attributes: `UiSkipAnim = true`, and the hooks `EventKind = ""` and `LeftSeconds = 0`.

**Placement (Hud).** It goes under the top row on the left. Extend `Hud.layoutTop` so that, after the row is placed, it sets:

```lua
local rowH = math.max(purseSize.Y, chipSize.Y, if withMarker then markerSize.Y else 0)
_eventChip.Position = UDim2.new(0.019, 0, _rowY.Scale, _rowY.Offset + rowH + 6 * purseSize.Y / DESIGN_ROW_PX)
```

- AnchorPoint is (0, 0), so this places the chip's top-left corner.
- Use the unscaled sizes that `layoutTop` already computes.
- Measured with the 6 px gap (pass 3, 0 problems):

| Screen | Chip rect | Clearance |
|---|---|---|
| 844x390 | x 16-187.6, y 120-164 | thumbstick zone top is 167.6 |
| 667x375 | x 12.7-184.3, y 113.7-157.7 | zone top is 162.6 |
| 1920x1080 | 234 x 60 at y 149.5 | — |

- It clears the purse, the GoalChip, the marker, its caption, the BagButton and the top 58 px band.

**Driver** (Client.FairEvents), from the ReplicatedStorage attributes `FairEvent`, `FairEventEndsAt`, `FairEventNext` and `FairEventNextAt`, against `ClientState.seasonNow()`:
- **On.** `FairEvent > 0`. Show `Content.FairEvents[FairEvent]`:
  - `Icon.Image = ClientState.itemImage(row.portrait)`;
  - `Accent.BackgroundColor3 = Color3.fromHex(row.tintHex)`;
  - `NameLabel = row.displayName`;
  - `TimeLabel = Copy.EventLeft` with `{time}` as `m:ss` of `FairEventEndsAt − now`;
  - hooks `EventKind = row.id`, `LeftSeconds = whole seconds left`.
- **Preview.** `FairEvent == 0` and `FairEventNextAt − now <= Season.EventPreviewSeconds` (120). The same, with the next row and `Copy.EventSoon`.
- Update the text once a second, and only on change.
- Shown only from `PumpkinsSold >= Season.EventChipMinPumpkinsSold` (1).

**Hidden while any of these is true** (each one also covers the chip's rectangle):
- `Satchel.currentTab() == "Treats"` (Clarity fix 3, MUST);
- a full moment runs: `ClientState.momentRunning()`, the weigh-in, which is Hud's existing aside;
- the moment slot is in use. `MomentGui.PrizeBanner` and `MomentGui.ContestCard` both sit at X 0.065, Y 0.305, on top of the chip: the PrizeBanner is x 54.9-414.7, y 118.9-162.9 at 844x390, and the ContestCard is x 54.9-435, y 119-170;
- **proposal:** any panel is open (`ClientState.openPanelName() ~= nil`). The satchel's left edge (x 166 at 844x390) cuts across the chip, and the FacePicker drawer (x 16-260, y 120-340) sits right over it.

**Motion and sound:**
- **Appears:** `Visible = true`, then `Fx.popIn(PopScale, 0.7)` (pop).
- **The evening starts** (FairEvent goes from 0 to i): play `row.soundKey`, one of `Sparkle`, `Frost`, `Moon` or `Jack`. Do not play it for the preview.
- **Ends:** `Fx.tween(PopScale, "leave", { Scale = 0.85 })`, then `Visible = false` after `Motion.LeaveSeconds` (the Satchel.close timer pattern).
- **Tap:**
  - `Sfx.play("UiTap")` and `Fx.bump(PopScale, 1.06)`;
  - `Satchel.open("Season")`;
  - after `Motion.PopSeconds + Motion.SettleSeconds`, scroll the page to the evenings: `page.CanvasPosition = Vector2.new(0, page.CanvasPosition.Y + (page.Evenings.AbsolutePosition.Y − page.AbsolutePosition.Y) − 8)`. CanvasPosition is in drawn pixels, so scroll after the satchel's pop has settled.

Test hooks: `EventKind`, `LeftSeconds`.

### 1.2 `HudGui.RoundMarker.Caption` (Clarity fix 1)

- The text label's path is `RoundMarker.Caption.Face.CaptionLabel`. Hud already finds it that way.
- Replay file 1 widened Caption from {1.4, 0, 0.66, 0} to {1.4, 16, 0.66, 0}. "Weigh-off in 10:00" then fits one line:

| Screen | Size | Width used |
|---|---|---|
| 844x390 | 16 px | 152 of 157 px |
| 667x375 | 14 px | 133 of 139 px |

- The caption face (x 560-730 at 844) clears the BagButton (x 762).
- New kinds:
  - `CaptionKind = "Countdown"`: `Copy.MarkerCountdown`, `{time}` = `m:ss` to `ContestEndsAt` against server time;
  - `CaptionKind = "Now"`: `Copy.MarkerNow`.
- Newcomer captions (Next, Place, Entered) replace it for `MarkerCaptionSeconds`, then the countdown comes back.
- **Hide it** while the satchel shows Treats (MUST).
- **Proposal:** hide it while any panel is open. At 844x390 the open satchel covers the caption's left part, and its right end peeks out beside the satchel's CloseButton.

### 1.3 ActionBubble's HUD-row clamp must include the chip and work per element

Today `hudRow()` returns one bounding box over the visible row items. With the chip at the far left, that box would span x 16-730, and every bubble in the middle of the screen would be pushed under y 164. Instead, clamp per element, with no table and no closure per frame:

```lua
-- module level
local function pushBelow(element: GuiObject?, x: number, y: number, halfX: number, halfY: number, margin: number, origin: Vector2): number
	if element and element.Visible then
		local position, size = element.AbsolutePosition, element.AbsoluteSize
		local left = position.X - origin.X
		if x + halfX > left and x - halfX < left + size.X then
			return math.max(y, position.Y - origin.Y + size.Y + margin + halfY)
		end
	end
	return y
end

-- in place(), replacing the rowShows/rowLeft/rowRight/rowBottom block
local origin = _gui.AbsolutePosition
for _, element in _hudRow do
	y = pushBelow(element, x, y, half.X, half.Y, margin, origin)
end
if _marker and _caption and _marker.Visible and _caption.Visible then
	y = pushBelow(_captionFace, x, y, half.X, half.Y, margin, origin)
end
y = pushBelow(_eventChip, x, y, half.X, half.Y, margin, origin) -- HudGui.EventChip, found in init
```

- The touch-zone check that follows still wins.
- A bubble beside a target at the far left may then overlap the chip. That is accepted, because the action matters more than the chip.
- `FairLife.hudBottom` gets the chip the same way: only where it is horizontally relevant, not as a new row-wide bottom.

## 2. The Prize bubble: `ActionGui.Bubble.Buttons.TendButton` and `.FaceButton` (Mode "Prize", A2, A5)

Both buttons ship hidden, after FindSeedsButton (LayoutOrder 9 and 10). Add them to ActionBubble's tables:
- `WIDTH`: `TendButton = 208`, `FaceButton = 84`.
- `LABEL_COPY`: `FaceButton = "ButtonFace"` only. TendButton's Label is written by the Prize mode, per state.
- Bubble size: (208 + 6 + 84 + 20) / 96 gives 318 x 96 at 844x390 with both buttons, and 228 x 96 with TendButton alone.

Measured:

| Screen | TendButton | FaceButton |
|---|---|---|
| 844x390 | 208 x 82 | 84 x 82 |
| 667x375 | 197 x 77.7 | 79.6 x 77.7 |

**TendButton** tree (ImageButton):
- `PressScale`;
- `Glow` (hidden, gold ring);
- `DiscShadow`;
- `Disc` (green gradient #93d36c → #5c9a3c);
- `Portrait` (static `Items.Prize`);
- `Label` (Luckiest Guy, 14-24, bottom-aligned in the upper half);
- `StatusLabel` (Nunito Heavy, 14-16, top-aligned in the lower half);
- `KeyHint` "E" (hidden).

TendButton states, written by the Prize mode presenter (`Season.focus`) from `PrizeTendDays`, `PrizeReady`, `PrizeTendsToday` and `PrizeNextTendAt`:

| State | Label | StatusLabel | Look |
|---|---|---|---|
| Not planted, season Open | `ButtonPrizePlant` "Plant" | "" | Glow on; full colour. With an empty StatusLabel, centre the Label: `Position {0.345, 0, 0.29, 0}`, `TextYAlignment Center`. Put the shipped `{0.345, 0, 0.1, 0}` and Bottom back when the status has text. |
| Planted, `PrizeReady` | `ButtonTend` "Tend" | `FloatLbs` "+{lbs} lbs" (the gain this tend gives: `SeasonCalendar.dayGain(k)` for the day's first, `floor(dayGain(k) × ExtraTendShare)` for an extra) | Glow on; full colour |
| Planted, not ready | `ButtonTended` "Tended today" | `TendNext` "Next tend in {time}". `{time}` is hours and minutes ("2h 40m"; "40m" under an hour), never seconds. | Dimmed (below); Glow off |
| Just after an extra tend | "Tended today" | `TendCount` "{n} of {total} today" for 3 s, then `TendNext` | dimmed |

- **Glow** uses ActionBubble's existing glow: `BackgroundTransparency = GLOW_FROM` (0.4), then `Fx.tween(glow, "float", { BackgroundTransparency = GLOW_TO })` (0.7).
- **Dim values** are ActionBubble's own constants:
  - `Disc.BackgroundTransparency = DIM_DISC` (0.3);
  - `Portrait.ImageTransparency = DIM_ICON` (0.45);
  - `Label.TextTransparency = DIM_PRICE` (0.35).
  - **StatusLabel stays at 0**: it carries the reason.
  - Put each value back to 0 when ready. `DiscShadow` stays as is.
- **A tap while not ready** sends no remote. It plays `Fx.wiggle(TendButton, WIGGLE_DEGREES)` and `UiTap` (from ButtonFeel), like a refused NewPlot.
- **A tap when ready, or E on the TendPrompt:** `Season.tend()`, which fires `Remotes.Season_Tend:FireServer()` with no arguments.
- **Fit check (pass 3):**

| Text | 844x390 | 667x375 |
|---|---|---|
| "Tended today" | 18 px, 126 of 133 | 126 of 126 |
| "Next tend in 23h 59m" | 131 of 133 | 122 of 126 |

**FaceButton** tree (ImageButton):
- `PressScale`, `DiscShadow`;
- `Disc` (orange gradient #f7a04a → #ef7d22);
- `Portrait` (dynamic, PortraitKey `Items.Face_smile`);
- `Label` (Luckiest Guy, `Copy.ButtonFace` "Lantern face", 97 of 105 px at 844x390);
- `KeyHint` "F" (hidden).

FaceButton behaviour:
- **Shown only when** `Dressing == "halloween"`, the Prize is planted (`PrizeTendDays > 0`), and the focus is your own bed.
- **Portrait** is `ClientState.itemImage("Face_" .. Content.LanternFaces[PrizeFace].id)`. `PrizeFace == 0` (unpicked) shows `Face_smile`; see section 13 Q1.
- **Tap or F:** `Season.openFaces()` (section 4). The F binding is new: bind it only while Mode is "Prize" and the FaceButton shows.
- **KeyHints:** show both on keyboard input, like the other buttons.

Test hook: `ActionGui.Bubble` `Mode = "Prize"`.

## 3. `MomentGui.PrizeBanner` (A2; the CardBanner's style; the ContestCard and RibbonBanner slot)

Tree:
- `PopScale`;
- `Shadow` (ink, 4 px down);
- `Face` (paper, #6e4527 stroke);
- `Portrait` (dynamic, overhanging at the left; PortraitKey `Items.Prize`);
- `TitleLabel` (Luckiest Guy, 14-22);
- `DetailLabel` (Nunito Heavy, muted, 14-16).

Hook: `BannerKind` (`"Planted"`, `"Tend"`, `"Medal"`, `""`).

Size and fit (pass 3):
- 844x390: 360 x 44 at y 118.9-162.9. With the shadow it ends at 166.9, above the thumbstick zone (167.6).
- 667x375: 333.5 x 40.8, ending at 159.1 (zone top 162.6).
- The detail "Tend it once a day · Grand Weigh-Off Sat 28 Nov" fits: 273 of 286 px and 259 of 265 px.

**It runs under the moment lock:**
1. Wait until `not ClientState.busy()`.
2. `ClientState.beginMoment("PrizeBanner")`.
3. Show the banner.
4. `endMoment` when it leaves.

So it never overlaps the ContestCard, a weigh-in or the RibbonBanner. ActionBubble already hides while a moment runs, so after the banner the bubble returns in its new state. The event chip steps aside meanwhile (1.1).

Driver: `Ui_Notify` row 29 `PrizeTended` (a = tend-days, b = lbs added, c = total lbs, d = tends today), presented by `Season.prizeTended`.

| Case | BannerKind | Portrait | TitleLabel | DetailLabel | Hold | Sound | FX and world |
|---|---|---|---|---|---|---|---|
| Plant: a = 1, d = 1 | Planted | `Items.Prize` | `PrizeBannerPlanted` "Your Prize Pumpkin!" | `PrizeBannerPlantedDetail`, `{date}` the local finale date "Sat 28 Nov" (`ddd D MMM`) | 3 s | `Plant`, then `Ripe` 0.4 s later | `Fx.burst("DirtPuff", soil top)`; the sprout pops at 3.5 studs (server model) |
| Day's first tend: a > 1, d = 1 | Tend | `Items.Prize` | `PrizeBannerTend` "Day {n} · {lbs} lbs" (n = a, lbs = c) | `MedalNext` "{medal} at {lbs} lbs" (the next medal); `DonePrizeTend` once Champion is reached | 2 s | `Water`, then `GrowStep` with `{ volume = 3 }` (0.45: "full volume", the moment level) | `Fx.burst("WaterSplash", the giant's foot)` + `Fx.burst("TendBurst", the giant's top, 24)`; `Fx.float(prizePart, FloatLbs "+{b} lbs", ...)` |
| Extra tend: d = 2..4 | (no banner) | — | — | — | — | `Water` | `WaterSplash`; the float "+{b} lbs"; the bubble's StatusLabel `TendCount` for 3 s |
| Medal: c crosses a `PrizeMedals` row | Medal | `Items.<row.portrait>` (Medal_Bronze …) | `PrizeBannerMedal` "{medal} medal reached!" | the next `MedalNext`, or `SeasonFinale` after Champion | 3 s | `Record` + `Claps` | `Fx.burst("Confetti", the giant's top)` (40 at most). It replaces that tend's day banner: one banner, the bigger news. The float still shows. |

- **Motion:**
  - in: `Visible = true`, then `Fx.popIn(PopScale, 0.7)` (pop). The medal banner uses `settle` (A7): `PopScale` from 0.85 to 1 with `Fx.tween(…, "settle")`.
  - out: `Fx.tween(PopScale, "leave", { Scale = 0.85 })`, then hide after `Motion.LeaveSeconds`, then `BannerKind = ""`.
- The result card (row 30 `SeasonResult`) stays on the existing `MomentGui.NoticeCard` (A6), as written. The Season page's ResultCard also shows it (5.3).

## 4. `StarterGui.SeasonGui` and `SeasonGui.FacePicker` (S1)

SeasonGui is a new ScreenGui:
- DisplayOrder 30, ResetOnSpawn false, IgnoreGuiInset false;
- ScreenInsets CoreUISafeInsets, ZIndexBehavior Sibling.

It sits in the panel layer: the same DisplayOrder as SatchelGui and StallGui, above HudGui (10) and ActionGui (20), below MomentGui (40).

It must be added to the places that list the ScreenGuis:
- FairClient's `guis` table: `SeasonGui = screenGui("SeasonGui")`, so `ClientState.guis().SeasonGui` exists;
- FairClient line 168: `ButtonFeel.init({ guis.HudGui, guis.ActionGui, guis.MomentGui, guis.SatchelGui, guis.StallGui, guis.SeasonGui })`. ButtonFeel wires only the ScreenGuis it is given; without this, Face1..6 and the CloseButton get no press feel and no UiTap. ButtonFeel reuses their PressScale. The face buttons' painted child is `Face`, so hover lifts the paper plate.

FacePicker (Frame, hidden) tree:
- `PopScale`, `Shadow`, `Face`;
- `CloseButton` (44 px);
- `Title` (static `Copy.FaceTitle` "Pick a lantern face", one line at 15 px);
- `Inner` (cream backdrop);
- `Faces` (UIGridLayout 3 x 2) holding `Face1..Face6`, in order smile, wink, stars, kitty, wow, sleepy = `Content.LanternFaces`. Each face is an ImageButton with attribute `FaceIndex = k` and children `PressScale`, `Shadow`, `Face`, `Portrait` (static `Items.Face_<id>`), `PickedRing` (hidden).

Measured:
- 844x390: 244 x 220 at x 16-260, y 120-340, a drawer on the left under the HUD row, so your giant stays in view. Faces 65.4 x 66.6.
- 1920x1080: 329 x 297; faces 88 x 90.
- It clears the jump zone. It is a panel, so it may sit over the thumbstick zone like the satchel.

The `Selected` ring was renamed `PickedRing`. `FaceN.Selected` is the GuiObject property, not the ring.

Behaviour (Client.Season):
- **Open** (`Season.openFaces()` from the FaceButton or F):
  - `ClientState.openPanel("Faces")`, which closes the satchel and the stall;
  - `FacePicker.Visible = true`, `Fx.popIn(PopScale, 0.7)` (pop), `UiOpen`;
  - `PickedRing.Visible` only on `Face[PrizeFace]` (none when 0).
- **Pick** (Face<k> Activated): `Remotes.Season_Face:FireServer(button:GetAttribute("FaceIndex"))`. The client sends the index only.
  - The ring moves when the server's `PrizeFace` attribute changes. Then play `Jack` and `Fx.bump(Face<k>.PressScale, 1.08)`, and `Fx.burst("JackGlow", the giant's face)`.
  - The picker stays open, so a player can try another face (RateLimiter 1 s).
- **Close:**
  - triggers: the CloseButton; opening another panel; the bubble focus leaving the bed; the Halloween dressing ending;
  - effects: `ClientState.closePanel("Faces")`, `Fx.tween(PopScale, "leave", { Scale = 0.85 })`, `UiClose`, hide after `LeaveSeconds`.
- Kid safety: six fixed faces, pick-from-list only, no text input.

## 5. The satchel's Season tab

### 5.1 `SatchelGui.Satchel.Tabs`: six tabs (replay file 5)

Satchel's `TABS` gains "Season": `{ "Seeds", "Index", "Season", "Treats", "Gift", "Ribbons" }`. The order in this list is iteration only; LayoutOrder sets the row.

| Tab | LayoutOrder | Width (Scale of the 420.2 px row) | Label |
|---|---|---|---|
| SeedsTab | 1 | 75 | shown |
| IndexTab | 2 | 72 | shown |
| SeasonTab | 3 | 84 | "Season" (static `Copy.TabSeason`) |
| TreatsTab | 4 | 81 | shown |
| GiftTab | 5 | 44 | hidden: icon only |
| RibbonsTab | 6 | 44 | hidden: icon only |

- Measured at 844x390: 78.7, 75.6, 88.2, 85.0, 46.2 and 46.2 px wide, all 44 tall. The row ends 8.4 px before the CloseButton (5.9 at 667x375, 11.3 at 1920x1080).
- `selectTab` colours the SeasonTab like the others. Satchel's init writes every tab's Label text (`Copy.Tab<name>`, so "Season" comes from `TabSeason`) and sets `UiSkipHover`. Neither touches `Label.Visible`, so Gift and Ribbons stay icon-only. Nothing may set their `Label.Visible` back to true.
- **`SeasonTab.Dot`**, proposal: visible while `PrizeReady` is true and the Season tab is not the open tab (a tend is waiting), like the Gift tab's dot.

### 5.2 `SatchelGui.Satchel.Pages.SeasonPage` (ScrollingFrame, hidden)

Rendered by Client.SeasonPage.
- **Canvas:** `AutomaticCanvasSize` is None. Size the canvas with Satchel's own `fitCanvas(page, false)`: `CanvasSize = (0, UIListLayout.AbsoluteContentSize.Y + CANVAS_PAD)`, re-fit on the AbsoluteContentSize signal. Toggling `ResultCard.Visible` re-fits by itself.
- **Measured:** content 1235 px, about 6.1 screens of 204 px at 844x390 (1154 px without the ResultCard).
- **Layout:**
  - every section is `Size {1, 0, 0, 0}` held by a width-dominant UIAspectRatioConstraint, so it reads the same at 460 and 438 px content width;
  - race rows are 22 and 20.9 px tall, with 15 px fixed name text that truncates `AtEnd`.
- **Dates** come from `DateTime.fromUnixTimestamp(t):FormatLocalTime(fmt, locale)`. Section 12 lists the formats.

Section order (LayoutOrder) and contents:

1. **Header**
   - `TitleLabel`: `SeasonTitle`.
   - `FinaleLabel`: `SeasonFinale`, with `{date}` as "Sat 28 Nov, 1:00 PM". After the finale it reads `SeasonClosed`.
   - `DaysLeftLabel`: a dark-wood pill, hidden. While `SeasonState == "Open"` it shows `SeasonDaysLeft`, or `SeasonDayLeft` when n is 1, and hides when n < 1.
2. **ResultCard** (hidden). Shown when `PrizeResultLbs > 0`.
   - `Picture`: `itemImage(PrizeMedals[PrizeResultMedal].portrait)`, or `Medal_Entry` for medal 0.
   - `ResultLabel`: `ResultDetail` or `ResultEntry`.
3. **PrizeCard**
   - `Portrait`: static `Items.Prize`.
   - `WeightLabel`: `PrizeWeight` "{lbs} lbs".
   - `DaysLabel`: `PrizeDays` or `PrizeDay`.
   - `NextMedalLabel`: `MedalNext`, the next tier "{medal} at {lbs} lbs". Hidden after Champion.
   - `StatusLabel`: `PrizeReady`, or `TendNext` with {time}.
   - `ShowMeButton` (hidden; static Label "Show me"). Shown while you have a bed and the season is Open. A tap does `Satchel.close()` and `Trail.show(Bed<PatchIndex>.TendAnchor, "Prize")`.
   - Unplanted: `WeightLabel` "", `DaysLabel` "", `StatusLabel` `PrizeNone`, ShowMe shown.
   - No patch (`PatchIndex == 0`): `StatusLabel` `PrizeWaiting`, ShowMe hidden.
   - After the finale: `StatusLabel` `SeasonClosed`, ShowMe hidden.
4. **Medals**: `Bronze`, `Silver`, `Gold`, `Champion`, each with `Picture` (static), `LbsLabel` (`PrizeWeight` with the tier's lbs, from `Content.PrizeMedals`), `Check` (a drawn tick, hidden) and `NextOutline` (hidden).
   - Reached tiers: `Picture.ImageTransparency 0` and `Check` shown.
   - The next tier: `ImageTransparency 0` and `NextOutline` shown, so the goal looks bright.
   - Later tiers: `ImageTransparency 0.62`.
5. **Evenings**: `Title` (static "Fair evenings") and `Evening1..3`, each with `NowGlow` (hidden), `Icon`, `NameLabel`, `LookLabel` and `TimeLabel`.
   - The rows are the current evening, if one is on, then the next ones in time order, through `SeasonCalendar.nextFairEvent`.
   - `Icon`: `itemImage(row.portrait)`.
   - `NameLabel`: `row.displayName`.
   - `LookLabel`: `EventLook`, with `{look}` = the look's displayName.
   - `TimeLabel`: the current row shows `EventLeft` (`{time}` m:ss) with `NowGlow` shown. Later rows show the local start time "5:07 PM" (`h:mm A`).
6. **WeekCard**
   - `Portrait`: `cropImage(raceCrop, "plain")`. For the week-5 encore (`*fall`): `itemImage("SeedBag")` (proposal, Q4).
   - `TitleLabel`: static "This week".
   - `NameLabel`: the crop's displayName; `WeekEncore` in week 5.
   - `UntilLabel`: `StallUntil` "Until {date}", the week's end.
   - `NextLabel`: `WeekNext`. Hidden in week 5.
7. **WeekRace**: `Title` (`WeekRaceTitle` or `WeekRaceAny`), `Row1..Row10`, `YouLabel`, `EndsLabel` (`RaceEnds`) and `NoteLabel` (`Copy.WeekRaceNote`, GM decision 2).
   - Each row holds `PopScale`, `RankLabel`, `NameLabel` and `LbsLabel`, all fixed at 15 px.
   - Rows come from the ReplicatedStorage attributes `WeekRace<i>Name` and `WeekRace<i>Lbs`: RankLabel `"{i}"`, NameLabel the DisplayName, LbsLabel `"{lbs} lbs"` (formatted whole).
   - Your own row's NameLabel is fair red (#c8473a). On a rank change, `Fx.bump(Row.PopScale, 1.06)` (pop, A7).
   - The first empty row shows `RaceEmpty`. Later empty rows stay as blank strips.
   - `YouLabel`: `RaceYou` when `WeekRank > 0`, else `RaceOut`.
8. **PrizeRace**: the same, from `PrizeRace<i>*`, with Title `PrizeRaceTitle`. `YouLabel` is `PrizeRaceYou`, or `RaceOut`.

`SatchelGui.Satchel` `OpenTab = "Season"` is the existing hook. The satchel is not shown as a panel during a weigh-in (unchanged).

## 6. The stall card: `StallGui.Stall.Cards.RowTemplate.NewBadge(.Label)` and `.UntilLabel` (Clarity fix 2)

- **`NewBadge`** is a fair-red pill laid exactly over the `RarityPill`, so it never covers the portrait or the MoonBadge. The rarity still shows in the card's top band. Its `Label` is Nunito Heavy, cream, 14-15.
  - Visible while the card's crop has `season` and is on sale (`ClientState.isCropOnSale`). Label: `Copy.StallNew`.
- **`UntilLabel`** is muted brown, 14-15, on the name's second line, 0.98 of the card wide (file 20). Visible with a sale end: `StallUntil`, with `{date}` in local time.
  - **Format:** minutes only when they are not zero: `ddd h A` ("Until Fri 4 PM", "Until Sat 12 AM"), else `ddd h:mm A` ("Until Fri 9:30 PM").
  - Why: after file 19 the card is 104 px wide at 667x375. "Until Sat 12:00 AM", which a UTC+8 player would see, is 103 px at 14 px and does not fit. The shorter forms are 74-91 px (v2-d4-00w).
- **While UntilLabel shows, set `NameLabel.TextYAlignment = Top`**, so the name's first line ends above it: 269.8 ≤ 271.8 at 844x390 and 260.9 ≤ 262.1 at 667x375. Restore the shipped alignment otherwise.
- **`showMoonHint` must skip cards whose UntilLabel shows.** It writes "Grows overnight" as the name's second line, which is exactly where UntilLabel sits, and Black Futsu and Kabocha are moon crops.
- Fall cards on sale sort first; the ordering is the Stall's.
- Fit after files 19 and 20 (pass 5):
  - 844x390: "New this week" 83 of 92 px; "Until Fri 12:00 PM" 101 of 107 px.
  - 667x375: 83 of 87 px; 101 of 101 px.
- Encore week: Q3.

### 6.1 Scrollbar insets (file 19, the Game Master's fix for the Seeds flicker): nothing to wire

Aiden saw the satchel's Seeds cards flicker between two sizes with 4 seed kinds.
- **Cause:** a list scrolling on X with `HorizontalScrollBarInset = ScrollBar` lost 6 px of height while its bar showed. Its cards (Scale height 1, aspect ratio from Height) then shrank, the row fit, the bar hid, the cards grew, and the row overflowed again.
- **Reproduced in Edit** with `v2-d4-98b`: two card sizes within 30 frames at all three screen sizes (105.8 x 180.1 and 109.3 x 186.1 at 844x390).

All five ScrollingFrames under StarterGui now set the scrolling axis's inset to None and reserve the bar's 6 px strip with their own UIPadding:

| ScrollingFrame | Axis | Inset | UIPadding |
|---|---|---|---|
| `StallGui.Stall.Cards` | X | None | PaddingBottom 11 (was 5) |
| `SatchelGui.Satchel.Pages.SeedsPage.List` | X | None | PaddingBottom 11 |
| `.TreatsPage.List` | X | None | PaddingBottom 11 |
| `.IndexPage.Rows` | Y | None | PaddingRight 8 (was 2) |
| `.SeasonPage` | Y | None | PaddingRight 10 (was 4) |

Effects:
- Every card and row keeps one size whether or not the bar shows. That size is today's bar-showing size, so cards are about 6 px shorter than today's no-bar size.
- The bar never covers a button or a line of text: cards with their shadow end 2 px above the strip, rows 2 px left of it, Season sections 4 px left of it.
- `v2-d4-98b` after the fix: one size over 30 frames on every list at all three sizes, the 44 px buttons still at least 44, every label fits, 0 problems. The full mobile check `v2-d4-98` passes too (pass 5: 0 problems).

For the scripter:
- Satchel's `fitCanvas` and the Stall's canvas rule (content + 8 px) stay as they are. Never set a ScrollBarInset back to ScrollBar.
- A list's `AbsoluteWindowSize` still reports 6 px less while its bar shows. Lay out from `AbsoluteSize` or the layout's `AbsoluteContentSize`, as today.
- Section 5.2's Season page widths are unchanged: content width is the page minus 14 px, as before while it scrolled.

The Game Master confirms the flicker is gone in a play session.

## 7. World GUIs (server-written; they ship empty and carry no attributes)

They sit under the world-builder's parts, `Face Front`, `SizingMode PixelsPerStud`, LightInfluence 0.2, Brightness 1.05. They ride with their D4 units through `world/d4-90-install.luau`. SeasonService and StandingsService find the labels with a recursive `findLabel` and only write `.Text`.

| GUI | Labels (fixed TextSize) | Writer | Legibility on an 844x390 phone (Classic camera, pitch 10/15/20°) |
|---|---|---|---|
| `FestivalField.Entrance.ArchSign.SignGui` (50 px/stud, 500 x 125) | `TitleLabel`: Luckiest Guy 50, fair red, ink outline, wraps to "Prize Pumpkin" / "Field" | `writeArchSign`: `Text.FieldTitle` | 1-stud letters: 17-21 px at the gate front, 13-16 px 11 studs out on the walk |
| `PrizeBeds.Bed<k>.BedSign.SignGui` (80 px/stud, 480 x 240), replay files 11 + 17 | `OwnerLabel`: Nunito Heavy 72, red, two lines, `AtEnd`. `DaysLabel`: Nunito ExtraBold 46, ink. | `writeBed`: `PrizeBedOwner`, `PrizeBedFree`, `PrizeBedPlant`, `PrizeBedDays` and `PrizeBedDay`, `PrizeBedFinal` | owner 12.5-13.4 px from the walk centre, 14.3-15.8 px two studs in front; days 8-10 px (detail) |
| `WeekRaceBoard` and `PrizeRaceBoard` `.RaceFace.RaceGui` (60 px/stud, 600 x 420) | `Title`: Luckiest Guy 30, cream on a red band, wraps to two lines. `Sub`: Nunito ExtraBold 28. `Row1..Row5`: Nunito Heavy 54, left, `AtEnd`. | `writeBoard`: `WeekRaceTitle` or `PrizeRaceTitle`; Sub `WeekRaceNote` (week board only); rows `BoardRow` or `RaceEmpty` | rows 11.9 px from the FieldPath centre, 14.1 from its east edge, 17 px two studs from the face |

Bed sign layout (file 17):
- The sign stands at centre y 1.5, bottom y 0; the architecture says y 2. It is one stud behind the BedWalk's edge (top y 1).
- From a player's camera on the walk, the walk hides the sign below world y 0.40-0.63. Every glyph now sits above that:

| Piece | Canvas px (of 240) | Note |
|---|---|---|
| Panel | 12-200 | |
| OwnerLabel box | 18-162 | |
| DaysLabel box | 150-196 | baseline at world y 0.70 |

- "Final weight: 136,260 lbs" fits: 417 of 432 px.
- Capture 09 shows "Partydude896's / Prize Pumpkin / Tended 2 days" whole from the walk.

Proposals for the server text, not built (section 11): the race-row format and `RaceEmpty` on the first empty row only.

## 8. Templates

### 8.1 `ReplicatedStorage.Assets.Ui.RipeBeacon` (S3, PatchView)

- **Spec:** a non-interactive BillboardGui, 84 x 104 px. AlwaysOnTop, MaxDistance 600, LightInfluence 0, `SizeOffset (0, 0.5)` so the tail tip sits on its attachment, `Active` false.
- **Tree:** `Glow` (gold ring), `Disc` (paper), `Portrait` (dynamic, PortraitKey `Crops.patch.plain`), `Tail`, `Tag` (green) and `Tag.RipeLabel` (Luckiest Guy 18, empty).
- **Rule:**
  - When an own pumpkin turns ripe and you are more than `Season.RipeCallBeyondStuds` (40) from your ArrivalPoint, clone it client-locally.
  - Parent it to an Attachment under `Workspace.Terrain` at the pumpkin's top (Terrain is at the origin with no rotation, so Attachment.Position is the world position), or set Adornee to that attachment.
  - Fill it: `Portrait.Image = ClientState.cropImage(crop, look)`, `RipeLabel.Text = Text.TagRipe`.
  - Remove it when you come back within 40 studs, or when the slot is weighed or empty. One per ripe slot, five at most.
- **Motion:** appear with a tween of `Size` from 70% to 100% (pop), then bob `StudsOffsetWorldSpace.Y` by ±0.3 studs on `float`. No sound: the Ripe sound already plays when it ripens.

### 8.2 `ReplicatedStorage.Assets.Ui.MoonBillboard` (S4, Client.FairEvents)

- **Spec:** an 80 x 80 stud BillboardGui (Scale size), AlwaysOnTop false so the windmill's blades cross it. LightInfluence 0, **Brightness 2** (file 17: at 1.15 the Atmosphere greyed it 700 studs out; capture 11).
- **Tree:** `Halo` (#c9b6f2 at 0.8, 1.3x) and `Moon` (static `Items.Moon`).
- **Placement:**
  - An Attachment under `Workspace.Terrain` at world **(656.6, 118.6, 288.7)**, with `Adornee` = that attachment and offsets left at zero.
  - That point is 700 studs from `Hub.WeighStage.WeighCameraMark` (19, 14, 0), along the bearing of `Countryside.Middle.Windmill`'s bounding box (360.2, 41, 154.5), 8.5° up. In the weigh-in shot it stands just above the windmill, and the top blade crosses it.
  - **Gotcha (measured):** a BillboardGui's `StudsOffsetWorldSpace` turned with its rotated Adornee here. The Windmill.Window part is turned 65.5°, and an offset from it landed 1066 px away from where it pointed (`ui/v2-d4-92-moon-probes.luau`). Adorn to the Terrain attachment and keep the offsets zero.
- **Rule:** shown only while `FairEvent` is the `harvestmoon` row.
- **Motion:**
  - fade in: `Moon.ImageTransparency` 1 → 0 and `Halo.BackgroundTransparency` 1 → 0.8 over `Fx.info("float")` (2.5 s, once);
  - fade out the same way at the end.
  - Sound: the evening's `Moon` key at the start (1.1).

### 8.3 `ReplicatedStorage.Assets.Fx.TendBurst` (A7)

- **Spec:** an Attachment with `BurstDefault 24`, `Emission "Point"`, and two disabled emitters at `BurstShare 0.5` each:
  - `Leaves`: green squares thrown up and falling;
  - `Glints`: warm sparkles rising slowly.
- Engine textures only.
- **Use:** `Fx.burst("TendBurst", <the giant's top>, 24)` on the day's first tend, beside `WaterSplash` at its foot. Fx pools it, 40 particles at most.

`Assets.Fx.JackGlow` already exists (Drop 1). Use it for the face pick (section 4).

## 9. Moments, end to end (A7)

| Action | Sound (`Balance.Audio`) | Motion | Number | FX |
|---|---|---|---|---|
| Plant the Prize | Plant, Ripe | banner pop; sprout pop | the Prize's lbs on the Season page | DirtPuff |
| Day's first tend | Water, GrowStep `{ volume = 3 }` | banner pop; giant re-scale (server) | float "+N lbs"; banner "Day n · lbs" | WaterSplash + TendBurst |
| Extra tend | Water | — | float "+N lbs"; bubble "n of 4 today" | WaterSplash |
| Medal | Record + Claps | banner settle | the medal; the Medals row ticks | Confetti (40 at most) |
| Evening starts / ends | the row's soundKey (Sparkle, Frost, Moon, Jack) at the start | chip pop / leave | "12:34 left" | sky tint (EventGrade), motes / FrostFlecks, the moon |
| Race standing changes | — | row bump (pop) on the Season page | the rank | — |
| Pick a lantern face | UiTap (ButtonFeel), then Jack on the server's PrizeFace | face pop; ring moves | — | JackGlow on the giant |
| Result card | Prize, Coins | NoticeCard settle (existing) | coins fly to the purse | — |

## 10. Sound check (A7 keys against `Balance.Audio`, mirror read 2026-10-15)

| Key | id | Volume | Note |
|---|---|---|---|
| Plant | 9114083746 | 0.5 | |
| Ripe | 9117042092 | 0.45 | |
| Water | 9120566187 | 0.5 | |
| GrowStep | 9120548220 | 0.15 | the moment wants `{ volume = 3 }` |
| Record | 9119447936 | 0.45 | |
| Claps | 9113137529 | 0.25 | |
| Sparkle | 9116394545 | | |
| Frost | 9120296573 | | |
| Moon | 9116394876 | | |
| Jack | 9116224467 | | |
| UiTap | 9120917813 | | |
| UiOpen | 9119195254 | | |
| UiClose | 9119196006 | | |
| Prize | 9126073318 | | |
| Coins | 9113849492 | | |

Every A7 key exists. **No key is missing, so no `search_asset` candidates are proposed and nothing was inserted.**

## 11. Proposals (words and small server changes; keys unchanged unless named)

- **Copy word changes.** `Content.Copy` takes new words under the same keys ("the designer may change words, never keys"). The scripter edits the module.
  - `EventLeft` "{event} · {time} left" becomes **"{time} left"**. The chip and the Evenings row show the name in their own NameLabel; with the old words the TimeLabel would say "Golden Hour · 12:34 left" beside "Golden Hour".
  - `EventSoon` "{event} in {time}" becomes **"Starts in {time}"**, for the same reason.
  - `WeekNext` "{crop} · {date}" becomes **"Next: {crop} · {date}"**, so the card's second line says what it is.
- **Race board rows.** `BoardRow` "%d. %s: %s lbs" puts the weight last, so `AtEnd` cuts the lbs first. "1. Partydude896: 12,345 lbs" is 555 of 568 px at 54; a DisplayName longer than about 12 letters loses the weight. Proposal (architect: a Text row; scripter: `StandingsService.boardRow`): a field-board row "%d. %s lbs · %s" (rank, lbs, name), so truncation eats the end of the name.
- **`RaceEmpty`.** Write it on the first empty board row only; leave later rows "". Today all five rows say "Your pumpkin could be here" on an empty board.
- **The medal on the bed sign** (A2: "the bed sign shows the medal"). `writeBed` has no medal and the 6 x 3 sign has no room. Proposal: put the medal into the days line, e.g. "Tended 12 days · Gold" (about 370 of 432 px at 46), or drop it from A2. Architect's call.
- **World-builder (optional).** Raise `Bed<k>.BedSign` by 0.5 stud to the architecture's y 2. The walk then hides at most the sign's bottom 10 px, and the owner line could go back to 76.

## 12. Formats and gotchas

- **Local dates:**

| Where | Format | Example |
|---|---|---|
| Finale | `ddd D MMM, h:mm A` | "Sat 28 Nov, 1:00 PM" |
| Banner date | `ddd D MMM` | "Sat 28 Nov" |
| Stall until | `ddd h A`, or `ddd h:mm A` when the minutes are not zero | "Fri 4 PM", "Fri 9:30 PM" |
| Week until | `ddd D MMM, h:mm A` | — |
| Evening start | `h:mm A` | — |

  - Countdowns: `m:ss` under an hour. Tend waits: "2h 40m" (never seconds).
- **The caption's text is `Caption.Face.CaptionLabel`**, not `Caption.CaptionLabel`. The UI Brief shortens the path.
- **`PickedRing`, not `Selected`.** A child named like a GuiObject property shadows nothing: `parent.Selected` returns the property. The verify chunk now checks every new tree for that collision.
- **`TextWrapped = false` turns `TextScaled` off.** It happened to the FacePicker Title (file 17), and file 18 put it back. If a scaled label must stay on one line, cap its `MaxTextSize` instead.
- **CanvasPosition and AbsolutePosition are drawn pixels.** Under the satchel's PopScale they shrink while it pops, so scroll after the pop settles.
- **ButtonFeel only wires the ScreenGuis it is given.** Add SeasonGui (section 4).
- **The BillboardGui offset gotcha** is in 8.2.
- **Studio:** `ContentProvider:PreloadAsync` fails in the Edit datamodel for every image (GM decision 13). Check the new portraits in a play session.

## 13. Open questions

- **Q1 (scripter / architect).** What does an unpicked Prize (`PrizeFace == 0`) show on the FaceButton in Halloween week? Deviation 6 gives it the Jack-o'-Lantern face in the world. The handoff shows `Face_smile`, the closest of the six, until told otherwise.
- **Q2 (architect).** The race-row format and the bed-sign medal (section 11).
- **Q3 (architect).** In the encore week (from Fri 20 Nov), the four fall varieties are back on sale but are not new. Should the stall card's NewBadge stay hidden then (UntilLabel only), or get a new key such as `StallBack` "Back this week"? The handoff hides it in the encore unless told otherwise.
- **Q4 (architect).** The WeekCard picture for the encore week: `Items.SeedBag` (proposed) or another portrait.
- **Q5 (Game Master).** The capture rig puts the bed signs' sample names in place; the live ones are server-written. The playtester's Test 5 should look at one real bed sign and one real board in a play session.
