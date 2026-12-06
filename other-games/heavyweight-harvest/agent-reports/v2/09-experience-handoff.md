# Giant Pumpkin v2 Drop 1: experience handoff (client wiring)

Run: giant-pumpkin v2 drop 1, build step 3a (experience-designer, Mode build). Covers both build runs: run 1
(built now: the five ScreenGuis, `Assets.Fx`, `Assets.Ui`, the WeightTag contents) and run 2 (world sign repaints
and the seven CrateGuis, marked **lands in run 2**).
For: luau-scripter, client half (FairClient and the 15 Client modules, architecture-v2 B9). Every Name below is
architecture-v2 C1/B5/C2 exactly; extra Names this build added are marked *(added)* and are optional to use.
Source of truth for timings, copy keys and rules: `architecture-v2.md` (A1-A7, B3, B5, B12, C1). This file says
which element each rule drives. Copy always comes from `Content.Copy` / `Content.Lines` / `Content.Messages` by key;
every Text and Image in the templates is a realistic sample only and must be overwritten at init or clone time.

---

## 0. Read first: how the templates are built

**Painted kit (Aiden's pick 1A).** Every painted piece is a transparent holder with two decorative children:
`Shadow` (ink plate offset 3-5 px down, ZIndex 1) and `Face` (the colour, stroke and corner, ZIndex 2); content
sits at ZIndex 3+. Round buttons use `DiscShadow` + `Disc`. Never put a background on a holder: the Face is the look.

**Who owns what.**

| Property | Owner |
|---|---|
| `Size`, `AnchorPoint` and `Position` of templates | the template, except: Bubble (ActionBubble sets Position, AnchorPoint, the aspect and the Tail every frame), Purse/GoalChip X position (Hud centring rule, section 1), CartIcon X (Stall), banners during their slide (WeighIn) |
| `Visible` of every element | the presenter named in each table; the template's hidden/shown state is only the first frame |
| `Text`, `Image`, colours named in section 9 | the presenter, from Content/Portraits/attributes |
| UIStroke, UICorner, UIGradient, fonts, text constraints | the template (ui-designer may polish; scripts never change them) |

**UIScale names (one UIScale per element, never add a second).**
- `PressScale`: on every GuiButton. ButtonFeel owns it (press `Ui.ButtonPressScale`). The GoalChip's done pop also uses it.
- `PopScale`: on containers that pop or settle: Purse, Bubble, RibbonBanner, CardBanner, Plaque, NoticeCard, Stall,
  Satchel, the Stall/Seeds/Treats RowTemplate cards, BagButton.CountBadge, each Gift tile's Check, `Assets.Ui.RibbonPin.Image`,
  and the WeightTag's `Paper.Details`. The presenter of that element owns it.
- `CompactScale`: the WeightTag's `Paper` (PatchView).

**ButtonFeel contract.** All buttons are transparent holders (`AutoButtonColor = false`), so hover lift must tween
the child named `Face` or `Disc` (whichever exists), not the button's own background. Press = `PressScale` to
`Ui.ButtonPressScale` and back. Play `UiTap` (pitch jitter `Sfx.PitchJitter`). Skip anything under a `RowTemplate`
and anything with attribute `UiSkipAnim = true`. A button with `UiSkipHover = true` (its presenter owns the face
colour, as Satchel does for the four tabs) keeps the press and `UiTap` and skips only the hover colour (Game Master,
2026-10-12, re-review 15 #2). Never add UIAnimations LocalScripts (B9).

**Sizing.** Every top-level element is Scale-sized from the 844 x 390 phone design (safe area 844 x 332 under the
58 px Roblox bar), held in shape by `UIAspectRatioConstraint`, and capped at 1.35x by `UISizeConstraint.MaxSize`
(desktop is the same layout, a little larger). Inner elements are Scale of their parent. Text is `TextScaled` with
`UITextSizeConstraint` (MinTextSize 14 everywhere); never set `TextSize` on a scaled label. World GUIs
(BillboardGui/SurfaceGui) use fixed `TextSize` on purpose (a TextScaled world label can stay blank, cycle 12 #40,
and a counting number must not change size).

**Scrolling lists.** `Stall.Cards`, `SeedsPage.List`, `TreatsPage.List` (sideways) and `IndexPage.Rows` (down) have
`AutomaticCanvasSize = None` on purpose: Studio measured the automatic canvas at 406 px for 549 px of cards
(aspect-sized cards confuse it). Set it yourself whenever the layout changes:
`list.CanvasSize = UDim2.fromOffset(layout.AbsoluteContentSize.X + 8, 0)` (sideways) or
`UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 4)` (Rows), on `layout:GetPropertyChangedSignal("AbsoluteContentSize")`.
Clones: `RowTemplate:Clone()`, set `Name`, `LayoutOrder`, `Visible = true`, fill, parent to the list. The
`RowTemplate` stays hidden.

**Motion tokens** (`Balance.Motion`; TweenInfo): `pop` 0.18 s Back Out, `settle` 0.35 s Quad Out, `leave` 0.2 s Quad In,
`count` 0.6-1.2 s Quad Out, `float` 2.5 s Sine InOut, RepeatCount -1, Reverses true (under 6% scale, sway ±2°),
`ease-cam` 0.6 s Sine InOut. Nothing flashes faster than 3 times a second (`Motion.MaxFlashHz`).

**Screen-space flights (Fx.fly).** Parent CoinSprite / SeedSprite clones to `MomentGui.FlyLayer` *(added; always
visible, never blocks input)*; during a full weigh-in you may use `MomentGui.WeighIn.CoinLayer` instead. MomentGui
ignores the GUI inset, so a world point maps with `Camera:WorldToViewportPoint(p)` straight into FlyLayer offsets,
and a HUD target maps as `target.AbsolutePosition + target.AbsoluteSize / 2 - FlyLayer.AbsolutePosition`. Prove it
once in play: a CoinSprite placed at the purse's computed point must sit on `Purse.CoinIcon`.

---

## 1. HudGui (ScreenGui, CoreUISafeInsets, DisplayOrder 10; board A1 top)

| Name | Driver | Behaviour | Motion | Sound | Fx | Test |
|---|---|---|---|---|---|---|
| `HudGui.Purse` | `PumpkinsSold >= 1 or Coins > 0` (Hud) | Hidden for a brand-new player; appears with the first sale: `Visible = true`, `PopScale` 0 to 1. Holds its displayed value during a full weigh-in until 2.4 s. | pop | Coins (the moment plays it) | — | `Purse.Visible` (walkthrough step 1 expects false, step 5 true) |
| `Purse.CoinsLabel` | displayed coins (`ClientState.formatWhole`) | On a gain: `PopScale` 1 to 1.1 to 1 (pop), then count from the old to the new value (count, 0.6 s, longer for big gains up to `CountMaxSeconds`). A spend counts down, no sound, no float. | pop, count | Coins (gains only) | — | — |
| `Purse.GainLabel` *(added)* | each gain | `Text = Copy.PurseGain` (`+{coins}`), `Visible = true`, tween Position Y down 0.4 scale lower and `TextTransparency` 0 to 1 over 0.9 s (settle), then hide. Sample "+49". | settle | — | — | — |
| `Purse.CoinIcon` | static (Portraits.Items.Coin) | Target of every coin flight. | — | — | — | — |
| `HudGui.GoalChip` (TextButton) | GoalPicker | Writes attributes `GoalKind` ("FirstRibbon", "Ribbon", "Plot", "Index", "ComeBack"), `GoalProgress` (0-100), `GoalTarget` (rung lbs, plot price, `Idx_<crop>_<column>` name, or "") on every pick. Tap: the A5 tap action. During a full weigh-in it steps aside: tween up by its height and hide (leave); at 3.0 s it slides back with the next goal (settle). | leave, settle | UiTap (ButtonFeel) | — | attrs; walkthrough reads GoalKind |
| `GoalChip.Icon` | goal kind | Ribbon: `Rosette_<ribbonId>` of the target rung; Plot: `Pass_ExtraSlot`; Index: `Portraits.Crops[crop][column]` of the missing card; FirstRibbon: `Rosette_White`; ComeBack: the crop portrait or `GiftBox`. | — | — | — | — |
| `GoalChip.GoalLabel` | Copy goal keys (A5) | One or two lines (14-17 px). Done: `DoneRibbon` / `DonePlot` / `DoneCard` / `DoneCardPlain` / `DoneRow` for `Goals.DoneShowSeconds`. | — | — | — | — |
| `GoalChip.Progress` + `.Fill` | Ribbon, Plot | `Progress.Visible` only for Ribbon and Plot. `Fill.Size = UDim2.fromScale(p, 1)` (tween with count on change, settle on a new goal). `Fill.BackgroundColor3`: Ribbon = `Content.Ribbons[rung].colorHex`; Plot = `#e2c25a`. | count | — | — | `GoalProgress` |
| `GoalChip.Pips.Pip1..Pip4` | Index | `Pips.Visible` only for Index. Found = `#5c9a3c` (transparency 0); missing = `#4a2e1a` at transparency 0.78. | — | — | — | — |
| `GoalChip.DoneGlow` | goal done | `Visible = true` with `PressScale` 1 to 1.12 to 1 (pop) for 2 s (`Goals.DoneShowSeconds`), then hide; the next goal settles in. | pop, settle | GoalDone | — | — |
| `HudGui.BagButton` (ImageButton) | Satchel | Tap opens the satchel on Seeds. | pop | UiTap, UiOpen | — | walkthrough clicks it |
| `BagButton.CountBadge.CountLabel` | Σ `Seeds_<id>` | Text = total seeds; `CountBadge.Visible = total > 0`. On a change `CountBadge.PopScale` pop. | pop | — | — | — |
| `BagButton.BagIcon` | seed gained (FreeSeed notify, Buy, gift seeds) | Wiggle: `Rotation` 0 to -10 to 8 to 0 (two pops). | pop | — | — | — |
| `BagButton.Glow` | standing at an empty own plot holding seeds, or TutorialStep 0 with the free seed | `Visible`, transparency 0.45 to 0.7 on a float loop (2.2 s, `Motion.PlotInvitePulseSeconds`). | float | — | — | — |

**Top-row centring rule (Hud).** Template positions centre the pair on a phone; recompute on every visibility or
AbsoluteSize change so the pair is centred everywhere: with `gap = 10 * scale` (`scale = Purse.AbsoluteSize.Y / 50`),
both visible: `total = purseW + gap + chipW`; `Purse.AnchorPoint = (0, 0)`, `Purse.Position = UDim2.new(0.5, -total/2, Y)`;
`GoalChip.Position = UDim2.new(0.5, -total/2 + purseW + gap, Y)`. Purse hidden: `GoalChip.Position = UDim2.new(0.5, -chipW/2, Y)`.
`Y` stays the template's (`0.0181` scale). When the purse first appears the chip slides to its new X (settle).

## 2. ActionGui (ScreenGui, CoreUISafeInsets, DisplayOrder 20; board A1, Aiden's pick 2A)

**`ActionGui.Bubble`** (Frame, attrs `SlotIndex` number and `Mode` string, both written by ActionBubble).
- `Mode` values: `"EmptyPlot"`, `"Pumpkin"`, `"NextPlot"`, `"PassPlot"`, `"Stall"`, and `""` when hidden. `SlotIndex` is the
  focused slot (0 for the stall).
- Open: `Visible = true`, `PopScale` 0.7 to 1 (pop) + UiTap. Close (walked off, focus lost, moment lock): `PopScale` to 0.85
  (leave), then hide.
- Width: set `Bubble.UIAspectRatioConstraint.AspectRatio = (Σw + 6 * (n - 1) + 20) / 96` over the n visible buttons,
  with w = 58 for Water, Boost, Stall and w = 66 for Plant, Weigh, NewPlot, Treat, FindSeeds (1 button: 0.8125 for a
  58 button, 0.896 for a 66 button; the Pumpkin sample with 3 buttons: 2.229). The height is fixed by the template.
- Placement (every RenderStepped, C1 rule): place the holder beside the projected target; clamp inside the ActionGui area
  minus `Bubble.EdgeMarginPx`; never over the move zone or the jump zone on touch; off-screen targets pin to the nearest
  safe edge. `Tail` sits on the edge facing the target: right `UDim2.new(1, 0, 0.5, 0)`, left `UDim2.new(0, 0, 0.5, 0)`,
  bottom `UDim2.new(0.5, 0, 1, 0)`, top `UDim2.new(0.5, 0, 0, 0)` (you may slide it along that edge toward the target;
  `Rotation` stays 45).
- `Buttons` has a UIListLayout: hidden buttons collapse, order Plant, Water, Boost, Weigh, NewPlot, Treat, Stall, FindSeeds.

| Button (`Bubble.Buttons.*`) | Mode | Visible when | Fires (exact path) | Feel | Sound | Fx |
|---|---|---|---|---|---|---|
| `PlantButton` + `.SeedPortrait` | EmptyPlot | own empty unlocked slot and the bag holds seeds | one seed kind: `Remotes.Garden_Plant:FireServer(slot, seedIndex)`; several kinds: open the Satchel on Seeds with `PlantSlot = slot` | `SeedPortrait.Image` = `Portraits.Crops[cropId].plain` (one kind) or `Items.SeedBag` (several). `PlantButton.Glow` *(added)* on during onboarding step 0 (float). The Plant moment (section 6). | Plant (on confirm) | DirtPuff (12) |
| `WaterButton` + `.RefillRing` | Pumpkin | always in Pumpkin mode | `Remotes.Garden_Water:FireServer(slot)` only when `now >= WaterReadyAt` | Refilling: `RefillRing.Visible = true` and `RefillRing.Level.LevelStroke.LevelGradient.Offset = Vector2.new(0, 0.5 - p)` with `p = clamp(1 - (WaterReadyAt - now) / Garden.WaterCooldownSeconds, 0, 1)` (fills from the bottom, never seconds), once per server second. Ready: ring hidden. `WaterButton.Glow` *(added)* on right after the first plant ("Water glowing", A1/A4). Tapped while refilling: UiTap and a ring pop only, no fire. | Water (on confirm) | WaterSplash (16) |
| `BoostButton` + `.CountBadge.CountLabel` | Pumpkin | `GrowTokens >= 1` and slot `InstantGrows < 3` | `Remotes.Garden_Boost:FireServer(slot)` | `CountLabel.Text = GrowTokens`. On confirm: swell + FloatText "+N lbs". | open question 2 | — |
| `WeighButton` + `.Glow` | Pumpkin | slot `Ripe` | `Remotes.Garden_Harvest:FireServer(slot)` | The main button; `Glow` transparency 0.4 to 0.7 on a float loop while shown. The moment starts on the server's Harvest group, not on the tap. | (moment) | (moment) |
| `NewPlotButton` + `.PriceLabel` `.CoinIcon` | NextPlot | the next bought slot is locked | `Remotes.Shop_BuySlot:FireServer()` only when `Coins >= SlotPrices[slot]` | `PriceLabel.Text = formatWhole(SlotPrices[slot])`. Unaffordable: `Icon.ImageTransparency 0.45`, `PriceLabel.TextTransparency 0.35`, `Disc.BackgroundTransparency 0.3`; a tap then wiggles the button (Rotation ±6°, pop), no fire. Label = `Copy.ButtonNewPlot`. | UiTap | — |
| `TreatButton` + `.Portrait` | PassPlot | after the first weigh-in and `Pass_ExtraSlot` not owned | none: opens the Satchel on Treats and pops `Treat_ExtraSlot` | Brass disc, plot picture. Label: open question 1 (sample "+1 Plot"). | UiOpen | — |
| `StallButton` | Stall | within `Stall.OpenStuds` of `SeedStall.CustomerMark` | none: opens `StallGui.Stall` | Label = `Copy.ButtonStall`. | UiOpen | — |
| `FindSeedsButton` | EmptyPlot | own empty slot and an empty bag | none: `Trail.show(SeedStall.CustomerMark, "FindSeeds")` | Label = `Copy.ButtonFindSeeds`. | UiTap | TrailSparkle |
| every button `.KeyHint` | — | keyboard input (`UserInputService.KeyboardEnabled` and the last input was keyboard or mouse) | — | Keycap text is in the template (Plant E, Water R, Boost F, Weigh E, NewPlot E, Treat E, Stall E, FindSeeds E). Hidden on touch. | — | — |

Labels: `Label.Text` = `Copy.ButtonPlant / ButtonWater / ButtonBoost / ButtonWeigh / ButtonNewPlot / ButtonStall / ButtonFindSeeds`.
Mirror every server rule before firing (as v1) and never assume success: confirmations are attribute changes (A1 triggers).

## 3. MomentGui (ScreenGui, IgnoreGuiInset true, ScreenInsets None, DisplayOrder 40; weigh-in frames 0.0-3.0)

**`MomentGui.WeighIn`** (Frame, attrs `MomentKind` "Full" | "Quick" | "", `MomentCount` number, `LastRibbons` number;
WeighIn writes them, `MomentKind = ""` at boot). Full version, times from the Harvest group (A2):

| t (s) | Elements | Motion | Sound | Fx |
|---|---|---|---|---|
| 0.0 | `WeighIn.Visible = true`, `MomentKind = "Full"`, `MomentCount += 1`. `SkipButton.Visible = true`. `SkipHint.Visible` only when `PumpkinsSold` is 2-4 (`WeighIn.SkipHintFromHarvest/ToHarvest`), `SkipHint.Text = Copy.WeighSkip`. HudGui.GoalChip steps aside; ActionGui.Bubble closes. | pop | Harvest + the mutation's `soundKey` | DirtPuff + LeafBurst at the slot soil |
| 0.0-0.6 | camera, proxy flight (no GUI) | ease-cam | — | — |
| 0.6 | landing (no GUI) | pop (squash) | WeighThud, Claps (stage, 3D) | ScaleDust (20) on ScalePlatform |
| 0.9-1.9 | `Assets.Ui.ScaleCount` clone (section 5): count `WeightLabel` 0 to lbs | count (1.0 s) | WeighTick ×≤12, speed 0.9 to 1.15 | — |
| 2.0 | `Assets.Ui.RibbonPin` on the proxy (tier rosette, `Image.PopScale` 0 to 1). `RibbonBanner` per RibbonEarned fact. `Plaque` for PersonalBest / FairRecord. `CardBanner` for mutation / row / new card. | pop, settle | Ribbon (each rung), Record + Claps (best or record) | Confetti (≤40) above the pumpkin |
| 2.4 | 8 CoinSprites fly from the display to `HudGui.Purse.CoinIcon` (0.5 s); the purse is released and counts. | count | Coins | — |
| 3.0 | Banners and plaque leave; `SkipButton`/`SkipHint` hide; `WeighIn.Visible = false`; `MomentKind = ""`; chip settles back. | leave, ease-cam, settle | — | — |

| Name | Driver | Behaviour | Motion | Sound | Test |
|---|---|---|---|---|---|
| `WeighIn.SkipButton` | full moment | `Activated`: pop the remaining ribbons at once (one Ribbon sound), fly the coins, return. Hidden in quick moments. | — | Ribbon, Coins | walkthrough Names |
| `WeighIn.SkipHint` | `PumpkinsSold` 2-4 | dark pill at the bottom centre | settle | — | — |
| `WeighIn.RibbonBanner` (`.RibbonIcon` `.TitleLabel` `.DetailLabel`) | RibbonEarned (a ordinal, b lbs, c bonus) | `RibbonIcon.Image` = `Rosette_<Content.Ribbons[rung].id>` (Gold for repeats); `TitleLabel = Copy.RibbonNew`; `DetailLabel = Copy.RibbonDetail` (`{lbs}`, `{coins}`). Enter: Position X from -0.4 to 0.065 (settle) + `PopScale` pop. Next rung after `WeighIn.RibbonGapSeconds` (0.33): swap contents with a pop. Past `MaxRibbonPops` (5): `DetailLabel = Copy.RibbonMore`. `LastRibbons` = rungs this harvest. | settle, pop | Ribbon per rung | `LastRibbons` |
| `WeighIn.Plaque` (`.PlaqueLabel`) | PersonalBest / FairRecord facts | `PlaqueLabel = Copy.PlaqueBest` or `Copy.PlaqueRecord`; drops in from Y -0.2 to 0.305 (settle). | settle | Record + Claps | — |
| `WeighIn.CardBanner` (`.CardPortrait` `.TitleLabel` `.DetailLabel`) | mutation (Harvest d), RowComplete, IndexNew | Priority mutation > row complete > new card; on the first weigh-in the plain new-card banner is suppressed. `CardPortrait = Portraits.Crops[crop][look]`. Mutation: `CardMutation` + `CardMutationDetail` (or `CardMutationNewDetail` when it also fills a card); row: `CardRow` + `CardRowDetail`; plain new card: title per open question 4 (proposal `Copy.CardNew` "{crop}!") + `CardNewDetail`. Enters from the left like the ribbon banner. | settle | (mutation soundKey at 0.0) | — |
| `WeighIn.CoinLayer` | 2.4 s | parent for the moment's CoinSprites | — | — | — |
| `MomentGui.FlyLayer` *(added)* | any flight | parent for CoinSprite / SeedSprite outside the weigh-in (seed packets, gift coins, plant seed hop) | — | — | — |

**Quick version** (`MomentKind = "Quick"`, about 1.0 s): no camera, no SkipButton. Clone `Assets.Ui.WeighStamp` over the
plot (Adornee = the slot's soil), `WeightLabel.Text = Copy.StampLbs`, `TierRosette.Image` = the tier rosette; pop by
tweening the BillboardGui `Size` from `UDim2.fromOffset(90, 29)` to `(150, 48)`; hold `WeighIn.StampSeconds`; leave
(Size to 0) and destroy. 3-5 CoinSprites fly from the stamp to the purse. Sounds Harvest, Coins; Fx DirtPuff.

**Notices.**

| Name | Driver | Behaviour | Motion | Sound |
|---|---|---|---|---|
| `MomentGui.NoticeCard` (`.Portrait` `.NoticeLabel` `.CloseButton`) | Ui_Notify NotSaved (1), PurchaseThanks (9), PassActive (10) | `NoticeLabel.Text` = the filled Messages row; `Portrait.Image` = the product/pass portrait (`Product_<Key>` / `Pass_<Key>`), NotSaved: `Items.SeedBag` (open question 5). Drops in from Y -0.2 to 0.3, `PopScale` pop; leaves after `Ui.NoticeSeconds` or on `CloseButton`. Waits for the moment lock. PassActive for ExtraSlot also plays the plot-5 unlock beat. | settle, leave | UiOpen / UiClose |
| `MomentGui.WaitingCard` (`.WaitingLabel`, `.Picture` *(added)*) | Ui_Notify PatchWaiting (17) | `WaitingLabel.Text` = Messages.PatchWaiting; visible until `PatchIndex > 0`. No close button (it is not a choice). | settle, leave | UiOpen |

## 4. StallGui (ScreenGui, CoreUISafeInsets, DisplayOrder 30; board A2)

**`StallGui.Stall`** (Frame, attr `Restocking` boolean, written by Stall). Opens by ShopPrompt E, the bubble's
StallButton, a tap on the keeper or crates, or once by itself at TutorialStep 3 on reaching CustomerMark.
Open: `Visible = true`, `PopScale` 0.94 to 1 and Position Y +0.04 to the template (settle), UiOpen. Close: leave, UiClose.
Panel top sits at y 120 on a phone so the purse stays readable while shopping (the board's top-108 frame covered it).

| Name | Driver | Behaviour | Motion | Sound | Fx | Test |
|---|---|---|---|---|---|---|
| `Stall.Title.TitleLabel` | static | `Copy.StallTitle` | — | — | — | — |
| `Stall.Cards.RowTemplate` → `Card_<cropId>` | one per `Content.Crops` row | `LayoutOrder` = crop index; sold-out cards stay in place. Set the canvas (section 0). | — | — | — | `Stall.Cards.Card_patch.BuyButton` |
| `Card.RarityBand` (+ `.BandBottom`), `Card.RarityPill` (+ `.RarityLabel`) | crop rarity | colour = `Content.RarityColors[rarity]` on RarityBand, BandBottom and RarityPill; `RarityLabel = Content.Rarities[rarity]` | — | — | — | — |
| `Card.Portrait`, `Card.NameLabel`, `Card.MoonBadge` | crop | `Portraits.Crops[id].plain`; `displayName`; `MoonBadge.Visible = crop.moon` | — | — | — | — |
| `Card.StockDots.Dot1..Dot6` | `Stock_<id>`, `ShopBought_<id>` (counted when `ShopWindowSeen == ShopWindow`) | `listed = Stock_<id>`, `left = listed - bought`. `DotN.Visible = N <= listed`; filled (`#8a5a35`, transparency 0) for `N <= left`, empty (`#4a2e1a`, transparency 0.8) above. Never a number. | pop (on change) | — | — | — |
| `Card.BuyButton` (+ `.PriceLabel` `.CoinIcon`) | price, Coins, left | `PriceLabel = Copy.PriceCoins` (`{coins}` = seedPrice). `Visible = left > 0`. Unaffordable: `Face.BackgroundTransparency 0.45`, `PriceLabel.TextTransparency 0.3`, `CoinIcon.ImageTransparency 0.4`; a tap wiggles the button, no fire. Affordable tap: `Remotes.Shop_BuySeed:FireServer(stockIndex)`. Confirmed by `Seeds_<id>` +1 within 2 s: SeedSprite (Image = the crop portrait) hops from `Card.Portrait` to `HudGui.BagButton` (0.4 s, pop), the bag wiggles, dots drop. The keeper's KeeperThanks once per visit. | pop | Buy | — | walkthrough |
| `Card.SoldOut` | left == 0 | `Visible = true`, `Text = Copy.StallSoldOut`, `Portrait.ImageTransparency 0.35`, BuyButton hidden | — | — | — | — |
| card `PopScale` *(added)* | restock refresh | after the dim, each card hops (0.04 s apart): 0.9 to 1 (pop) | pop | — | — | — |
| `Stall.RestockDim` *(added)* | Restock notify while open | `Visible = true` and `Restocking = true` for `Stall.RefreshDelaySeconds` (1.0), then refresh the cards and hide it (no swap under a finger) | — | Restock (SeedCart plays it) | — | `Restocking` |
| `Stall.CartRoad.Road`, `.CartIcon`, `.NextLabel` *(added)*, `.StallMark` *(added)* | `NextRestockAt`, server time | `NextLabel = Copy.StallNextCart`. `p = clamp(1 - (NextRestockAt - serverNow) / Shop.WindowSeconds, 0, 1)`; `CartIcon.Position = UDim2.fromScale(0.4 + 0.47 * p, 0.62)` once per server second. You may spin `CartIcon.WheelLeft/WheelRight.Rotation` while it moves. Never a number. | — | — | — | — |
| `Stall.CloseButton` | — | close | leave | UiClose | — | walkthrough |

## 5. SatchelGui (ScreenGui, CoreUISafeInsets, DisplayOrder 30; board B3-B6 in A's painted look)

**`SatchelGui.Satchel`** (Frame, attrs `OpenTab` "Seeds" | "Index" | "Treats" | "Gift" and `PlantSlot` number, 0 = view
mode, written by Satchel). Opened by BagButton (Seeds), GoalChip (Index or Gift), TreatButton (Treats) and the gift
pop rule (Gift, A4). Open: settle + UiOpen; close: leave + UiClose. Same top line as the stall (y 120).

**Tabs** (`Tabs.SeedsTab`, `IndexTab`, `TreatsTab`, `GiftTab`; each has `Face` (+ `BottomCover`), `Icon`, `Label` (+ `Outline`)).
Selected: `Face` and `BottomCover` `#f3e3c3`, `Label.TextColor3 #4a2e1a`, `Label.Outline.Enabled = false`. Unselected:
`#6e4527`, `#fff3dc`, Outline enabled. Tap: switch `Pages.<X>Page.Visible`, set `OpenTab`, UiTap.
`Label.Text = Copy.TabSeeds / TabIndex / TabTreats / TabGift`. `GiftTab.Dot.Visible = GiftReady`.

| Page / Name | Driver | Behaviour | Motion | Sound | Test |
|---|---|---|---|---|---|
| `SeedsPage.List.RowTemplate` → `Seed_<cropId>` | crops with `Seeds_<id> > 0`, Crops order | `Portrait` plain; `NameLabel` displayName; `CountBadge.CountLabel = Copy.SeedCount` (`×{n}`); `MoonBadge.Visible = crop.moon`; `PlantButton.Label = Copy.ButtonPlant`. | pop (card PopScale on gain) | — | `...SeedsPage.List.Seed_<cropId>.PlantButton` |
| `Seed_<id>.PlantButton` | PlantSlot / reach | Plant mode: `Remotes.Garden_Plant:FireServer(PlantSlot, seedIndex)`; view mode: the nearest empty own plot in reach, else `Trail.show` to it and close. Close the satchel after a plant (the Plant moment plays in the world). | leave | UiTap, Plant (on confirm) | — |
| `SeedsPage.EmptyCard` (`.EmptyLabel`, `.FindSeedsButton`, `.Picture` *(added)*) | no seeds | `Visible` when the bag is empty; `EmptyLabel = Copy.SeedsEmpty`; `FindSeedsButton.Label = Copy.ButtonFindSeeds` → Trail to CustomerMark + close. | settle | UiTap | — |
| `IndexPage.FoundLabel` | Idx_* | `Copy.IndexFound` (`{found}` of `{total}`, total 28 = 7 crops × 4 columns; the festival column is not counted) | — | — | — |
| `IndexPage.Header.Col_plain / Col_frosted / Col_golden / Col_moonlit / Col_jack` *(added)* | static | `Copy.IndexPlain`; the three mutation `displayName`s; `Copy.IndexFestival` (wraps to two lines, fits at 15 px) | — | — | — |
| `IndexPage.Rows.RowTemplate` → `Row_<cropId>` | 7 crops, Crops order | `RarityBar` *(added)* colour = RarityColors; `NameLabel` displayName; `BonusLabel = Copy.IndexBonus` (`{coins}` = seedPrice × `Index.RowRewardMultiplier`) or `Copy.IndexComplete` when all 4 are found. | — | — | — |
| `Row.Card_<column>` (`plain`, `frosted`, `golden`, `moonlit`, `jack`) `.Portrait` `.LbsLabel` `.NotYet` | `Idx_<crop>_<column>` | `Portrait.Image = Portraits.Crops[crop][column]` (the real blend art, never a silhouette). Found: `ImageTransparency 0`, `LbsLabel.Text` = `Text.WeightLbs` with formatWhole, `LbsLabel.Visible`, NotYet hidden. Missing: `ImageTransparency 0.62`, `NotYet.Visible`, `NotYet.Text = Copy.IndexNotYet` (festival column after `Mutation.FestivalEndsAt`: `Copy.IndexFestivalOver`). | — | — | — |
| `Row.Highlight` | chip tap (Index goal) or IndexNew | `Visible` for 2 s with a float pulse on its transparency; scroll `Rows.CanvasPosition` so the row is in view. | float | — | — |
| `TreatsPage.List.RowTemplate` → `Treat_<Key>` | `Content.TreatsOrder`, rows with a real id | `Portrait = Portraits.Items["Pass_" .. key]` or `["Product_" .. key]`; `NameLabel` displayName; `BlurbLabel` blurb (Products, Aiden's lines); `BuyButton.PriceLabel = Copy.TreatPrice` (`{robux}` = `Price_<Key>`; no attribute yet → hide BuyButton, never a placeholder price). Owned pass (`Pass_<Key>`): `OwnedBadge.Visible`, `OwnedLabel = Copy.TreatOwned`, BuyButton hidden. No timers, no "best value". | pop (card PopScale when TreatButton opens it) | UiTap | — |
| `Treat_<Key>.BuyButton` | — | `MarketplaceService:PromptGamePassPurchase` / `PromptProductPurchase` only; nothing runs on purchase-finished. | — | UiTap | — |
| `GiftPage.Tiles.Tile1..Tile7` (`.Portrait` `.DayLabel` `.AmountLabel` `.Check` `.TodayGlow`) | `GiftReady`, `GiftTile`, `Content.GiftTiles` | `DayLabel = Copy.GiftDay`. Portrait: coin tiles `Product_CoinsS` (< 1,000), `Product_CoinsM` (< 5,000), `Product_CoinsL` (else); seed tiles `Portraits.Crops[cropId].plain`. `AmountLabel`: coins = formatWhole(coins), seeds = `Copy.SeedCount` (`×{n}`). Next tile = `GiftTile % 7 + 1`. Tiles before it in this loop: `Check.Visible`, `Portrait.ImageTransparency 0.35`. Today (GiftReady): `TodayGlow.Visible`, tile colour `#fff6d8`, `Size` Y scale 1.0 and stroke transparency 0; other tiles `#fbf3df`, Y 0.94, stroke transparency 0.45. | pop (Check.PopScale on claim) | — | — |
| `GiftPage.ClaimButton` (+ `.Icon` `.Label`) | `GiftReady` | `Label = Copy.GiftCollect`; `Remotes.Gift_Claim:FireServer()`. On GiftClaimed: today's Portrait wiggles (Rotation), coin sprites fly to the purse or seed sprites to the bag (FlyLayer), the Check pops. Hidden (or dimmed) when no gift is ready. | pop | Claim (+ Coins) | `...GiftPage.ClaimButton` |
| `GiftPage.TodayLabel` *(added)* | today's tile | the filled `Copy.GiftCoins` / `GiftSeeds` / `GiftSeed`; after the claim `Copy.GiftTomorrow` | — | — | — |
| `GiftPage.WaitsLabel` | static | `Copy.GiftWaits` | — | — | — |
| `Satchel.CloseButton` | — | close | leave | UiClose | walkthrough |

## 6. World UI, tags and the other moments

**WeightTag v2** (`ServerStorage.Templates.Pumpkin.Body.WeightTag`; the BillboardGui object, its Size 180×64 px,
MaxDistance 150 and offsets are unchanged and stay server-written).

| Name | Writer | What |
|---|---|---|
| `Paper.WeightLabel` | server | `Text.WeightLbs` with commas (fixed 20 px; fits "123,456 lbs") |
| `Paper.Details.GrowBar` (Visible), `.GrowBar.Fill` (Size X scale = pct, BackgroundColor3) | server | until ripe; growing colour `Visual.RipeBarGrowingHex` (the template sample is `#d9a92c`) |
| `Paper.Details.RipeBadge` (Visible; Text = `Text.TagRipe` at init) | server | ripe |
| `Paper.Details.TierRosette` (Image from Portraits by `RibbonLadder.tierFor(lbs)`; Visible when ripe) | server | ripe |
| `Paper.Details.Visible`, `Paper.CompactScale.Scale` | client (PatchView) | beyond `Tags.CompactBeyondStuds` (60): Details hidden and Scale 0.8; checked every `Tags.CheckSeconds` |
| `Paper.Details.PopScale` *(added)* | client | own pumpkins only: pop when Ripe turns true |
| `Paper.WaterDrop` | client | own pumpkins with `now >= WaterReadyAt` |

Decorative, untouched by scripts: `Paper.TagShadow`, the drop's `Tip`/`Bulb`/`Shine`.

**`ReplicatedStorage.Assets.Ui`** (client clones; parent world GUIs to PlayerGui or `Workspace.ClientFx` with `Adornee` set).

| Template | Used by | How |
|---|---|---|
| `ScaleCount` (SurfaceGui: `NameLabel`, `KindLabel`, `WeightLabel`; decorative `Board`, `Trim`) | WeighIn 0.9-3.0 s | `Adornee = Map.Hub.WeighStage.ScaleDisplay`, Face Front, ZOffset 1 (template). Opaque, so it covers the server display. `NameLabel` = the owner's DisplayName (fixed template), `KindLabel` = look + crop name ("Golden Lumina", "Patch Pumpkin"), `WeightLabel` counts with `Text.WeightLbs`. Set the texts before parenting. Fixed sizes 44/50/100 px sized for the 14×6 display at 64 px per stud. Destroy at 3.0 s. |
| `RibbonPin` (BillboardGui: `Image` + `Image.PopScale`) | WeighIn 2.0 s | `Adornee` = the proxy's Body; `StudsOffset = Vector3.new(0, 0.1 * D, 0.5 * D)` (front of a D-stud pumpkin); `Image.Image` = tier rosette; PopScale 0 to 1 (pop). World-sized (3.2 studs), AlwaysOnTop. |
| `WeighStamp` (BillboardGui: `WeightLabel`, `TierRosette`; decorative `Paper`, `Shadow`) | quick weigh-in | section 3 |
| `FloatText` (BillboardGui: `FloatLabel`) | Water "+N lbs" (`Copy.FloatLbs`), welcome back (`Copy.FloatAway`), Boost | Pool them. Adornee = the pumpkin Body; start at the tag height; tween `StudsOffsetWorldSpace` up 2 studs and `FloatLabel.TextTransparency` 0 to 1 over 1.2 s (settle); welcome-back floats `WelcomeBack.FloatGapSeconds` apart, 1.5 s each. |
| `PlotInvite` (BillboardGui: `SeedBag`, `Glow`) | PatchView, empty own plots | `Adornee` = the slot soil; bob `StudsOffsetWorldSpace` Y 3.0 to 3.4 (float); `Glow.BackgroundTransparency` 0.62 to 0.8 with `Motion.PlotInvitePulseSeconds`. Pairs with `Assets.Props.GlowRing` (world-builder). |
| `CoinSprite`, `SeedSprite` (ImageLabel) | Fx.fly | Clone into FlyLayer (or CoinLayer); `SeedSprite.Image` may be set to the crop portrait for packets. Tween Position along a small arc and Size to 70% on arrival (0.4-0.5 s). |
| `CrateGui` (SurfaceGui: `Picture`; decorative `Tag`) | Stall, SeedCart | **lands in run 2**: copies on `SeedStall.Crates.Crate1..4` and `FairPaths.SeedCart.CartCrate1..3`. `Picture.Image` = the crop portrait; a crate with no crop: `CrateGui.Enabled = false`. Counter crates: Stock_* in Crops order, rarest first, at most 4; they hop (pop on the crate part's scale is the world-builder's model; or tween the SurfaceGui's `Picture.Size`) at the cart's arrival. |

**`ReplicatedStorage.Assets.Fx`** (14 Attachments; every emitter `Enabled = false`). Attributes: on each Attachment
`BurstDefault` (the n to use when a caller gives none), `Emission` ("Point" or "Area") and `Use` (where it goes); on
each emitter `BurstShare` (its fraction of a burst; the shares in a template sum to 1). Fx.burst(key, cframe, n):
clone or reuse a pooled Attachment at `cframe` (parent it to a part or `Workspace.Terrain`), then for each emitter
`:Emit(math.max(1, math.round(n * BurstShare)))`; never more than 40 in one burst. "On" use: set `Enabled = true`
on its emitters (template Rates already respect B13). Textures are engine built-ins only
(`rbxasset://textures/particles/smoke_main.dds`, `sparkles_main.dds`, `SquareParticle.png`): no asset id.

| Key | Emitters (Rate) | BurstDefault | Use |
|---|---|---|---|
| DirtPuff | Puff (6), Clods (4) | 12 | plant, lift (soil level) |
| WaterSplash | Drops (6), Mist (3) | 16 | water |
| LeafBurst | LeavesWarm (2), LeavesGreen (2) | 12 | lift |
| ScaleDust | Dust (8) | 20 | landing on ScalePlatform's top |
| Confetti | PaperRed, PaperGold, PaperGreen, PaperBlue, PaperCream (2 each) | 40 | ribbon pop, best, record |
| GoldSparkle | Sparkle (8) | 20 | Golden; unlock layer |
| FrostFlecks | Flecks (8) | 20 | Frosted |
| MoonMotes | Motes (6) | 16 | Moonlit |
| JackGlow | Embers (5) | 16 | Jack-o'-Lantern |
| RipeHalo | Motes (4) | 10 | ripe own pumpkin (at the soil centre; 5 halos × 4 = 20/s) |
| PlotSparkle | Sparkle (3) | 20 | affordable next-plot sign (on), unlock (burst 20) |
| TrailSparkle | Sparkle (1) | 4 | one per trail dot (16 dots = 16/s) |
| CartDust | Dust (3) | 8 | one per cart wheel while moving (2 × 3 = 6/s) |
| DriftLeaves | LeavesOrange (1), LeavesRed (1) | 0 | Area: move the two emitters onto each LeafSource part (Box volume); 3 sources × 2 = 6/s; never burst |

Mutation FX on the server's show model and the owner's copy: clone the template Attachment into the pumpkin's Body
and enable it (Rate ≤ 10). The emitters are tuned for a point at the centre of a 7-12 stud pumpkin (speed carries
them past the surface, `ZOffset 3` draws them in front); their `Shape = Sphere/Surface` applies only if you parent the
emitters to the Body part instead. Continuous total stays within B13's 60/s (leaves 6, halos 20, show 10, cart 6, trail 16).

**Other moments (A1) and the elements they touch.**

| Moment | Trigger | Elements | Motion | Sound | Fx |
|---|---|---|---|---|---|
| Plant | own slot `Crop` "" to a crop within 2 s of the tap | SeedSprite (crop portrait) hops from `BagButton` or the bubble's `PlantButton` to the plot (FlyLayer, 0.25 s); `BagButton.CountBadge` -1; bubble switches to Pumpkin with `WaterButton.Glow` | pop | Plant | DirtPuff (12) |
| Water | `WaterReadyAt` rises; `WeightLbs` step within 1.5 s | FloatText "+N lbs" (`Copy.FloatLbs`); `WaterButton.RefillRing` starts | pop, settle | Water | WaterSplash (16) |
| Grow step | own `WeightLbs` step ≥ `Motion.SwellMinStepFraction` | proxy swell (no GUI) | pop | GrowStep (throttled) | — |
| Ripe | own slot `Ripe` false to true | tag `Details.PopScale` pop; `WeighButton` shows with its glow | settle, float | Ripe once | RipeHalo + Props.GlowRing |
| Coins | `Coins` rises outside a held moment | `Purse.PopScale`, `CoinsLabel` count, `Purse.GainLabel` | pop, count, settle | Coins (gains only) | — |
| Buy a seed | `Seeds_<id>` +1 within 2 s of a Buy tap | SeedSprite card → bag; bag wiggle; dots drop | pop, count | Buy | — |
| Unlock a plot | SlotUnlocked (a = slot) | the sign lift is world (run 2 signs); the chip shows `DonePlot` | leave, settle | Unlock, Sparkle at 0.2 | PlotSparkle (20) |
| Claim the gift | GiftClaimed (a = tile) | section 5 Gift rows | pop | Claim (+ Coins) | — |
| Goal done | GoalPicker | `GoalChip.DoneGlow`, PressScale pop, next goal settles | pop, settle | GoalDone | — |
| Restock | `Restock` notify / server time | `Stall.RestockDim`, cards hop, CartIcon resets, counter CrateGuis (run 2) | pop | Restock, CartWheels (spot) | CartDust |
| Welcome back | WelcomeBack (a slot, b lbs) | FloatText `Copy.FloatAway` per pumpkin, 0.4 s apart; then the gift pop | settle | GoalDone (once) | — |
| Panel open / close | any panel | Stall, Satchel, NoticeCard | settle / leave | UiOpen / UiClose | — |
| Tap | any button | PressScale | pop | UiTap | — |

## 7. Run 2: world sign repaints (lands in run 2)

Built by experience-designer in run 2, after world-builder finishes rotating signs and adding crates. SignGui Names
are kept; the C1/B5 children are added. Server writes stay as B10 says; the client adds glow and sparkle only.

| World GUI | Names after run 2 | Server writes | Client writes |
|---|---|---|---|
| 24 × `PatchN.SlotK.PriceSign.SignGui` (slot 5 in brass) | `Title`, `PriceLabel`, `CoinIcon`, `Picture`, `Glow` | `Title = Text.PlotSignTitle`, `PriceLabel = Text.PlotSignPrice` (slot 5: `Text.PassSlotSign`) once at init; sign and `PriceSignStakes` visibility (GardenService) | PatchView: owner's next sign when `Coins >= price`: `Glow.Visible` + transparency pulse (float, `Motion.PlotInvitePulseSeconds`), PlotSparkle on; unlock: a local sign copy lifts and fades (leave); slot 5 tap opens Treats |
| 6 × OwnerSign `SignGui` | `OwnerLabel` (kept), `SubLabel` | `Text.OwnerSign` / `Text.OwnerSignEmpty` and `Text.OwnerSignEmptySub` (free patch) | — |
| `Hub.WeighStage.ScaleDisplay.DisplayGui` | `NameLabel`, `KindLabel` (new), `WeightLabel` | the show texts; after `Visual.DisplayIdleAfterSeconds` the idle record or `Text.DisplayIdleEmpty` | none (the owner overlays ScaleCount; same look as ScaleCount) |
| `Hub.RecordsBoard.BoardFace.BoardGui` | `Title`, `Row1..Row3` | `Text.BoardTitle`, rows | — |
| `Hub.SeedStall.StallSign.SignGui` | `StallLabel` | `Text.StallSign` | — |
| 4 counter + 3 cart crates | `CrateGui.Picture` | — | Stall / SeedCart: crop portraits (section 6) |

## 8. Test hooks (principle 9: agents read these, never visible text)

- Attributes written by the client: `HudGui.GoalChip` GoalKind, GoalProgress, GoalTarget; `ActionGui.Bubble` SlotIndex,
  Mode; `MomentGui.WeighIn` MomentKind, MomentCount, LastRibbons; `StallGui.Stall` Restocking; `SatchelGui.Satchel`
  OpenTab, PlantSlot. Initialise each at boot (`MomentKind = ""`, `Mode = ""`, `SlotIndex = 0`, `Restocking = false`,
  `OpenTab = ""`, `PlantSlot = 0`) so a test can tell "never ran" from "idle".
- Walkthrough Names: `HudGui.Purse`, `HudGui.GoalChip`, `HudGui.BagButton`, `ActionGui.Bubble.Buttons.<PlantButton |
  WaterButton | BoostButton | WeighButton | NewPlotButton | TreatButton | StallButton | FindSeedsButton>`,
  `MomentGui.WeighIn.SkipButton`, `StallGui.Stall.Cards.Card_<cropId>.BuyButton`, `StallGui.Stall.CloseButton`,
  `SatchelGui.Satchel.Tabs.<SeedsTab | IndexTab | TreatsTab | GiftTab>`, `...Pages.SeedsPage.List.Seed_<cropId>.PlantButton`,
  `...Pages.GiftPage.ClaimButton`, `SatchelGui.Satchel.CloseButton`.
- A test clicks by path, so every button is a GuiButton at that exact Name (holders are the buttons; Face/Disc are not).

## 9. Palette and fonts (for data-driven writes)

Ink `#4a2e1a` · wood `#8a5a35` (gradient `#94613b` to `#7c5030`) · dark wood `#6e4527` · cream `#f3e3c3` · paper
`#fbf3df` · light text `#fff3dc` · soft text `#ffe7b5` · muted text `#6b5240` · ribbon red `#c8473a` · leaf `#5c9a3c`
(button gradient `#74b24f` to `#5c9a3c`; go disc `#93d36c` to `#5c9a3c`) · brass `#c9a13b` (`#e3c35e` light, `#a8842c`
dark) · coin `#ffd35c` · glow `#ffd65a` / `#fff4b0` · water `#59a9e8` · moon badge `#2e3a6b`.
Rarity: `Content.RarityColors` (`#c9a46a`, `#4fa84a`, `#3d7bd9`, `#8a5cc8`, `#f2c230`). Ribbons: `Content.Ribbons[].colorHex`.
Fonts: Luckiest Guy (`Enum.Font.LuckiestGuy`) for titles, numbers and buttons; Nunito Heavy/Bold
(`rbxasset://fonts/families/Nunito.json`) for names and body. Both verified to load (GetTextBoundsAsync); `·` and `×`
render in Luckiest Guy (Studio capture). Close buttons are drawn crosses, never U+2715.

## 10. Open questions (none blocks wiring)

1. **TreatButton label.** C1 has no Copy key for it. Proposal: add `Copy.ButtonTreat = "+1 Plot"` (the template
   sample); `Products` displayName "+1 Patch Slot" is too long for a 66 px bubble button. Owner: luau-scripter (Content row).
2. **Boost sound.** `Balance.Audio` has no Boost key. Proposal: play `GrowStep` at speed 1.2 plus the swell and the
   "+N lbs" float, or add a key from the verified library at Aiden's release review. Owner: architect.
3. **TodayLabel.** There is no "Today:" copy, so the label shows the bare `GiftCoins` / `GiftSeeds` / `GiftSeed` line
   ("2,500 coins") and `GiftTomorrow` after the claim.
4. **New-card banner title.** CardBanner has `CardMutation` for mutations and `CardRow` for rows, but no title key for a
   plain new card (only `CardNewDetail`). Proposal: `Copy.CardNew = "{crop}!"`. Owner: luau-scripter (Content row).
5. **NotSaved portrait.** No product picture applies; the proposal is `Items.SeedBag`.
6. **StallMoonHint** ("Grows big overnight") has no element in C1; the MoonBadge carries the meaning. If wanted, show it
   once as the NameLabel's second line on the first moon card a player sees.
7. **Particle textures.** Engine built-ins are used (no ids). Optional polish later: the Game Master renders and uploads
   `Leaf` and `ConfettiBit` (Portraits.Items) and the templates switch textures.

---

## 11. Run 2: the world GUIs as built (2026-10-11, experience-designer build run 2)

Section 7's items are built in Studio (place 94361761899405; not saved, not published). This section changes **no Name**
from section 7 or architecture-v2 C1/C2. It adds a few behaviour and property details, and three corrections where run 1
promised something that run 2 had to change (marked **supersedes**). Read it with sections 6 and 7.

- Rebuild chunks (idempotent, `execute_luau` Edit): `ui/v2-r2-01-price-signs.luau`, `-02-owner-signs`, `-03-scale-display`,
  `-04-board-and-stall`, `-05-crates`.
- Read-only check: `ui/v2-r2-99-verify.luau`. It uses GardenService's own lookups (recursive `FindFirstChild` plus class) and
  covers Name uniqueness, one modifier per type, no TextScaled, TextSize 14-100, TextFits and no TextBox. Result: 42 GUIs,
  402 elements, 1,358 checks, 0 problems.
- Looks: `reports/v2/10-build-captures/mock-*.png`. These are offline renders of the read-back geometry, fonts and portraits.
  The Studio viewport did not render during this run, so no engine capture exists.

### 11.1 Where the Names sit

| World GUI | Script-facing Names (unchanged) | Structure note | Decorative (never script these) |
|---|---|---|---|
| 24 × `PatchN.SlotK.PriceSign.SignGui` (K 2-5) | `Title`, `PriceLabel`, `CoinIcon`, `Picture`, `Glow` | all five are **direct children** of SignGui | `Board`, `Nail1..4`, `PanelShadow`, `Panel` |
| 6 × `PatchN.Gate.OwnerSign.SignGui` | `OwnerLabel`, `SubLabel` | both inside **`SignGui.Words`** (a UIListLayout holder). GardenService finds them recursively, as verified. No client writes. | `Board`, `Nail1..4`, `PanelShadow`, `Panel`, `Words.List` |
| `Hub.WeighStage.ScaleDisplay.DisplayGui` | `NameLabel`, `KindLabel`, `WeightLabel` | direct children | `Board`, `Trim` |
| `Assets.Ui.ScaleCount` | `NameLabel`, `KindLabel`, `WeightLabel` | direct children, the same layout as DisplayGui | `Board`, `Trim` |
| `Hub.RecordsBoard.BoardFace.BoardGui` | `Title`, `Row1`, `Row2`, `Row3` | direct children. The v1 `TitleRule` is gone. | `Board`, `Nail1..4`, `PanelShadow`, `Panel`, `TitleShadow`, `TitleBand`, `RosetteLeft/Right`, `RowStrip1..3` |
| `Hub.SeedStall.StallSign.SignGui` | `StallLabel` | direct child | `Board`, `Nail1..4`, `BandShadow`, `Band`, `SeedBagLeft/Right` |
| `CrateGui` on `SeedStall.Crates.Crate1..4` and `FairPaths.SeedCart.CartCrate1..3` | `Picture` | direct child, plus a UIAspectRatioConstraint named `Aspect` | `Tag` (+ `Aspect`, `Corner`, `Stroke`) |

Every world label has a **fixed TextSize** and TextScaled false (cycle 12 #40). The single exception to fixed boxes is
`OwnerLabel`: `AutomaticSize = Y`. It grows to two lines for a long DisplayName and the Words list re-centres it. This was
measured in Edit with the viewport not rendering, so it works off-screen. Samples in Edit match what GardenService writes:
"New plot" with "300 coins", "3,000 coins", "50,000 coins" or "+1 Patch Slot"; "Free patch" with "for the next grower";
"Seed Stall"; "Fair Records" with rows. The display shows a sample weigh-in that the server's idle text replaces at init.

### 11.2 Behaviour and property details for the client half

| Item | Detail | Client action |
|---|---|---|
| `PriceSign.SignGui.Glow` (section 7) | A gold gradient Frame over the whole face, behind the cream `Panel`, `Visible = false`. When shown, the sign's wood border turns gold. | PatchView: owner's next bought slot (2-4) with `Coins >= SlotPrices[k]`: `Glow.Visible = true`, then pulse **`Glow.BackgroundTransparency` 0 ↔ 0.45** (float: `Motion.PlotInvitePulseSeconds`, Sine InOut, repeat, reverses). Hide it when unaffordable. Slot 5 never glows. The v1 GardenController's `glow.Visible = ready` still works meanwhile. |
| PlotSparkle on the glowing sign | Every SignGui is on the part's **Front** face (−Z local), set by world-builder for all 24. | Clone `Assets.Fx.PlotSparkle` into the PriceSign part at `Position = Vector3.new(0, 0, -0.6)`, so it sits in front of the face. Set its emitters `Enabled` while the glow shows. On unlock, burst 20. |
| Slot 5 (brass pass sign) | `CoinIcon.Visible = false` in the build. `Picture` is `Portraits.Items.Pass_ExtraSlot`. There is no Robux price on the sign. | Never show CoinIcon there. A tap opens Treats (section 7). |
| Unlock lift (section 7 "a local sign copy lifts and fades") | A SurfaceGui has no group transparency. | Recipe: clone the PriceSign part, with its SignGui, into `Workspace.ClientFx` (anchored, CanCollide, CanQuery and CanTouch false). Tween the clone's CFrame up 3 studs over 0.4 s (two `leave` lengths, Quad In). Over the same time, tween the part's `Transparency` and every descendant to 1: `BackgroundTransparency` (Frames that start below 1), `TextTransparency`, `ImageTransparency` and each `UIStroke.Transparency`. Then destroy the clone. That is about 25 tweens, once per unlock. |
| OwnerSign | **Interim Face:** `Back` on patches 1, 2, 4, 5 and `Front` on 3 and 6, the broad face toward the plaza. It was `Right`/`Left`, the plank's 1 × 2 stud end face, a 100 × 200 canvas where v1's "Welcome" was clipped. **PixelsPerStud 100 → 80** (640 × 160). | None. Server only; see open question 8. |
| DisplayGui and ScaleCount (**supersedes** section 6's "fixed sizes 44/50/100 px … at 64 px per stud") | Both are now **PixelsPerStud 50** (700 × 300 on the 14 × 6 display), with one layout: `NameLabel` Nunito Heavy 38, `KindLabel` Luckiest Guy 40 wrapping to two lines (the idle "name · kind" line), `WeightLabel` Luckiest Guy 100. TextSize caps at 100, and 50 pps makes the weight 2 studs tall instead of 1.56. ScaleCount keeps Face Front, ZOffset 1, LightInfluence 0 and its opaque Board. | WeighIn: no code change (same Names and classes). Set the texts before parenting, as before. The overlay and the server display now match pixel for pixel, so removing ScaleCount at 3.0 s causes no jump. |
| CrateGui copies (**supersedes** section 6's crate note on how to hop) | Face per copy: **Back** on the counter crates (the plaza side) and **Right** on the cart crates. Right faces the plaza when the cart stands at CartStop heading east, and the hub side on WestPath; patch players see bare crate backs. The template has `Tag` (1, 0.88) + Aspect 0.92 and `Picture` (1, 0.72) + Aspect 1, so the picture is the same 69 px square on 1.5 × 1.5 and 2 × 1.5 faces. LightInfluence 0.3, Brightness 1.1. | Set `Picture.Image` to the crop portrait, or `CrateGui.Enabled = false` for no crop. The hop is **`Picture.Position` Y scale 0.5 → 0.44 → 0.5** (pop) as the image swaps. Do not tween Size, because the aspect constraint holds it. |
| Board rows | Nunito Heavy 40 with TextWrapped, so a long row ("1. Name: 123,456 lbs Jack-o'-Lantern Atlantic Giant") takes two lines. | None. |

### 11.3 Open questions (run 2; none blocks wiring)

8. **OwnerSign orientation** (world-builder). Each `Gate.OwnerSign` (8 × 2 × 1, unrotated) runs along X, through the gate
   arch, while the arch runs along Z. Its broad faces therefore look along the path, not out of the gate, and v1 put the
   GUI on the end face. Fix: rotate the part 90° about Y in place (Orientation (0, 90, 0)). Then set `SignGui.Face = Back`
   on patches 1-3 and `Front` on 4-6, so the GUI looks at the path (+X west, −X east). Until then, the interim faces in
   11.2 read along the paths and from the plaza for patches 1, 3, 4 and 6. The middle patches 2 and 5 are edge-on from the
   plaza.
9. **Price legibility on phones** (architect, optional). From the arrival camera to the next-plot sign (about 24 studs),
   the price digits are about 5.5 px tall on an 844 × 390 phone. They are 15 px on 1920 × 1080, and about 13 px from
   10 studs. The bubble's NewPlotButton and the Plot goal chip carry the price in screen space, so no change is proposed.
   A bigger sign, about 10 × 4 studs, is the lever if wanted.
10. **WeighIn camera** (architect or luau-scripter; supports world-builder issue #1). On a phone, the WeightLabel cap is
   11.8 px from `WeighCameraMark` but 6.5 px from the B4 pose (mark + 16 + 1.5 D, D = 8). The name and kind lines are not
   readable on a phone at either distance; the CardBanner carries them for the owner.
