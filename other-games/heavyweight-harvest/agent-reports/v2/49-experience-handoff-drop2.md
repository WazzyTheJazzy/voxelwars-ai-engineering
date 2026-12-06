# Giant Pumpkin v2 Drop 2: experience handoff (client wiring, build step 5)

Run: giant-pumpkin v2 drop 2, build step 4 (experience-designer, Mode build), 2026-10-12. For: luau-scripter, client step 5
(WeighQueue and PlotSigns splits, then Podium, ContestCard, RibbonsPage, then WeighIn, PatchView, Hud, GoalPicker,
ActionBubble, Stall, Satchel, FairLife, Notify, ClientState, FairClient). Built in Studio place 94361761899405 (Edit only;
nothing saved or published). Every Name is architecture-v2-drop2 C4/C5 exactly; extra Names are marked *(added)* and are
optional. Timings, copy keys and rules come from architecture-v2-drop2 (A1-A13, B4, B12) and its Game Master decisions;
this file says which element each rule drives. Drop 1's handoff (`reports/v2/09-experience-handoff.md`) still holds for
everything it covers.

---

## 0. Read first

**Everything a script writes ships empty.** Unlike Drop 1, no runtime label carries a sample and no dynamic picture carries
a placeholder. Fill every Text and Image below before (or as) the element shows. Static words that ship in the template, all
from Copy keys: `RibbonsTab.Label` (TabRibbons), `RibbonsPage.BestTitle` (RibbonsBest), `RibbonsPage.ContestTitle`
(RibbonsContest); write them again from Content at init like the other tabs. Static pictures that ship in the template
(they never change): `RoundMarker.Bell` (Items.Bell), `RoundMarker.EntryIcon` and `PlaceTag.EntryIcon` (Contest_Entry),
`RibbonsTab.Icon` (Contest_1st), the six `Ladder.Ribbon_<id>.Picture` (Rosette_White..Gold) and the four
`Rosettes.*.Picture` (Contest_1st, 2nd, 3rd, Entry). Setting them again from Portraits at init is fine (same ids).

**The medal** (one design everywhere): `Medal` (transparent holder, square) with `Disc` (round, place colour, ink stroke;
decorative child `Centre`, cream) and `PlaceLabel` (Luckiest Guy, ink). For place p in 1..3: `Disc.BackgroundColor3 =
Color3.fromHex(Content.ContestRibbons[p].colorHex)` (#ef7d22, #2aa89c, #e3699b) and `PlaceLabel.Text = tostring(p)`.
Show the Medal only for places 1-3. PlaceLabel ships empty everywhere, the plates too.

**One UIScale per element, as Drop 1.** New UIScales: `RoundMarker.PopScale`, `RoundMarker.Lanterns.PulseScale`,
`ContestCard.PopScale`, `PlaceTag.PopScale` (directly under the BillboardGui, so it scales the whole tag),
`Details.PlaceMedal.PopScale`, `PlateN.PlateGui.Medal.PopScale`, each rail `Items.<Item>.PopScale`.
`RoundMarker` is an ImageButton with attribute **`UiSkipAnim = true`** in the template: ButtonFeel skips it (it would add a
second UIScale named PressScale). The Hud plays `UiTap` and pops `PopScale` itself on Activated (A11 "Marker tap: UiTap, pop").

**Why some boxes are explicit.** A `UIAspectRatioConstraint` with `ScaleWithParentSize` clamps at the parent's height (Drop 1's
Size Y 1.08-1.3 icons all render at 1.0, measured). Pieces that must overhang their parent (the card's Rosette, the Heaviest
Portrait, the WeightTag PlaceMedal, the chip Flag) use an explicit box and `FitWithinMaxSize`; their parents keep a fixed shape,
so the boxes hold at every screen size. Do not convert them back.

**Fonts** (as Drop 1): Luckiest Guy for titles, numbers, the medal digit and tab labels; Nunito Heavy/ExtraBold/Bold for names
and body. Screen text is TextScaled with `UITextSizeConstraint` Min 14, except the mini podium's NameLabel and LbsLabel, which
are fixed 14 px with `TextTruncate.AtEnd` (C4: names never shrink). World and billboard text uses a fixed TextSize (cycle 12 #40).

**Motion tokens** (`Balance.Motion`): pop 0.18 s Back Out, settle 0.35 s Quad Out, leave 0.2 s Quad In, count 0.6-1.2 s Quad Out,
float 2.5 s Sine InOut, ease-cam 0.6 s Sine InOut. Nothing flashes faster than 3 Hz.

---

## 1. HudGui: the round marker (A2, 3B) and the chip's best-so-far (#20)

| Name | Driver | Behaviour | Motion | Sound | Fx | Test |
|---|---|---|---|---|---|---|
| `HudGui.RoundMarker` (ImageButton) | Player `ContestEntered >= 1`, or `Hud.revealMarker()` when the first card leaves into it | Ships `Visible = false`. Show (PopScale 0.01 to 1) on the first card's leave, then at every join with ContestEntered >= 1. Never before the first result (blind-play fail condition). Hide while the satchel is open on Treats (`Satchel.currentTab() == "Treats"`), show again when it closes or changes tab. Steps aside with the chip in a full weigh-in (same tween up by its height + hide, back with settle). | pop, leave, settle | — | — | attrs `LanternsLit`, `MarkerPlace` |
| `RoundMarker.Bell` | MarkerPlace 0 | Visible when the player has no entry this round (ContestEntryLbs 0). | — | — | — | MarkerPlace 0 |
| `RoundMarker.Medal` (+`Disc`, `PlaceLabel`) | Player `ContestPlace` 1-3 (with an entry) | Section 0 medal; Bell and EntryIcon hidden. On a change of place: PopScale bump (1 to 1.12 to 1). | pop | — | — | MarkerPlace 1-3 |
| `RoundMarker.EntryIcon` | ContestPlace >= 4 | The entry ribbon ("in the weigh-off"); Bell and Medal hidden. | pop | — | — | MarkerPlace 4 |
| `RoundMarker.Lanterns.Lantern1..Lantern5` | `ContestRound.lanternsLit(serverNow, ContestStartsAt, ContestEndsAt, ContestCeremonyUntil)` | `LanternN.Flame.Visible = N <= lit`, written on change only (check once per server second). Unlit is the lantern's own body (#5b4a3a, the world's unlit colour); lit is the Flame (#ffc46b with a #fff0b8 Core). | — | — | — | `LanternsLit` = lit |
| `RoundMarker.Glow` | the call: lit goes 4 to 5 | Visible for `Contest.MarkerGlowSeconds` (1.2 s) with a PopScale bump; no sound (the bell is heard from the world). | pop | — | — | — |
| `RoundMarker.Lanterns.PulseScale` *(added)* | ContestCeremony notify (0.0 s) | One pulse 1 to 1.15 to 1 at 0.0; all Flames off at 6.0 (at once when there is no ceremony); pip 1 again 7 s into the round (lanternsLit already says so). | pop | — | — | LanternsLit |
| `RoundMarker` tap | Activated | `Sfx.play("UiTap")`, PopScale bump, `Trail.show(Podium.viewMark(), "Podium")`. | pop | UiTap | trail dots (TrailSparkle) | — |
| `HudGui.GoalChip.Progress.Ghost` | GoalPicker `goal.ghost` (Ribbon goal) | Shown when `ghost > progress + 0.01`: `Size = UDim2.fromScale(ghost, 1)`, `BackgroundColor3` = the Fill's colour (BackgroundTransparency 0.45 in the template: pale). Hidden for every other goal. A replant leaves it in place. Draws under Fill (ZIndex 2 vs 3). | count (with Fill), settle on a new goal | — | — | — |
| `HudGui.GoalChip.Progress.Flag` (+`Pole`, `Pennant`) | same | `Position = UDim2.new(ghost, 0, 0.5, 0)`; the template's AnchorPoint (0.12, 0.6) centres the pole on the point and lifts the pennant above the bar. 10 x 16 px at 844x390. | count | — | — | — |

**Hud.layoutTop with the marker** (extends Drop 1's pair rule). With `gap = 10 * Purse.AbsoluteSize.Y / 50` and the marker
visible: `total = purseW + gap + chipW + gap + markerW`; `Purse.AnchorPoint = (0, 0)`, `Purse.X = 0.5 - total/2`;
`GoalChip.X = Purse.X + purseW + gap`; `RoundMarker.X = GoalChip.X + chipW + gap` (offsets from scale 0.5; Y stays the
template's 0.0181 for all three). Marker hidden: Drop 1's pair rule unchanged. Purse hidden and marker visible (not expected,
the first result pays coins): centre chip + gap + marker the same way. Recompute on AbsoluteSize and Visible changes of all
three; the marker slides to its X with settle when it first appears. Use unscaled widths, `AbsoluteSize / math.max(PopScale.Scale, 0.01)`
(as ActionBubble does), so a marker or purse mid-pop does not shove the row; start pops from 0.01, not 0 (at 0 the
AbsoluteSize is 0 and the unscaled width cannot be recovered). Template sizes: RoundMarker `Size {0.1303, 0.1506}`,
AR 2.2, MinSize (96.8, 44), MaxSize (148.5, 67.5).

Measured with that rule (temporary device frames, HUD area under a 58 px bar):

| Screen | Purse | GoalChip | RoundMarker | BagButton |
|---|---|---|---|---|
| 844x390 | x 145-301, y 64-114 | x 311-581 | x 590-700 (110 x 50) | x 762-826, y 128.5-192.5 |
| 667x375 | x 97.5-220.8, y 63.7-103.3 | x 228.5-466.1 (237.6 x 44) | x 472.5-569.3 (96.8 x 44) | x 602.2-652.8, y 119.8-170.3 |
| 1920x1080 | x 585-796, y 76.5-144.1 | x 809-1174 | x 1187-1335.5 (148.5 x 67.5) | x 1793-1879, y 528.5-614.5 |

No overlaps; the medal digit renders 19 px (844), 16 px (667), 24 px (1920).

---

## 2. MomentGui.ContestCard (A6) and the banners (#7/#8)

`MomentGui.ContestCard` (Frame, ZIndex 5, `Visible = false`, attrs `CardKind` "" and `CardCount` 0) sits in the ribbon
banner's slot: `Position {0.065, 0, 0.305, 0}`, `Size {0.45, 0, 0.10395, 0}`, AR 7.4, MaxSize (405, 54.73). It is exactly
as wide as `WeighIn.RibbonBanner` on every screen measured (300 px at 844x390, 288.5 at 667x375, 318.5 at 896x414, 330.8 at
932x430, 405 capped), and slimmer, so it ends above the thumbstick zone (ActionBubble's model: x < 0.4 W and
y > 58 + 0.33 x (H - 58)):

| Screen | Card | Bottom with shadow | Move zone top | Mini podium (beside) |
|---|---|---|---|---|
| 844x390 | x 54.9-354.9, y 118.9-159.4 (300 x 40.5) | 162.5 | 167.6 | x 362.9-629.0, y 118.9-191.9 (+3 shadow); right of the zone (x > 337.6), above the jump zone (y < 210) |
| 667x375 | x 43.4-331.8, y 114.4-153.4 (288.5 x 39.0) | 156.4 | 162.6 | x 339.8-595.7, y 114.4-184.6; right of the zone (x > 266.8), above the jump zone (y < 201.9), left of the bag (602.2) |

Clear at 812x375, 896x414, 932x430 and 1024x768 too. On 1133x744 the card's 3 px shadow touches the zone by 0.2 px (the face
is clear).

| Name | Driver | Behaviour | Motion | Sound | Fx | Test |
|---|---|---|---|---|---|---|
| `ContestCard` | rows 26 (ContestCeremony a = endsAt), 27 (ContestFirstEntry), 28 (ContestResult a = place, b = coins, c = lbs, d = crop index) | Shows at the ceremony's 2.4 s (Contest.ResultAtSeconds from the row 26 arrival; a row 28 with no ceremony noted in the last 3 s starts its own 2.4 s), or when the moment lock frees. With the stall or satchel open: waits up to `Contest.CardPanelWaitSeconds` (20) for the panel to close, then is dropped (coins already counted, bag still wiggles, tab dot still set). In: Position X from -0.5 to 0.065 (settle) with PopScale 0.94 to 1. Holds `Contest.CardHoldSeconds` (4). Out: tween its centre toward `Hud.markerIcon()`'s centre, mapped into MomentGui the way Drop 1 maps the purse for coin flights (`target.AbsolutePosition + target.AbsoluteSize / 2 - FlyLayer.AbsolutePosition`; the card lives in MomentGui, which ignores the inset), with PopScale to 0.2 (leave), then `Visible = false` and `Hud.revealMarker()` (first time) or a marker pop. On the first result the marker is still hidden: set it `Visible = true` with `PopScale.Scale = 0.01`, run layoutTop, aim the card at it, then pop PopScale 0.01 to 1 as the card arrives. `CardCount += 1` per card shown; `CardKind` = "Placed" / "Thanks" / "First", "" when hidden. | settle, leave | Prize (placed) or Thanks at show; Coins as the coins land | coin flight (CoinSprite x8 card to `Purse.CoinIcon`, FlyLayer); rosette/ribbon flight (copy of the Rosette image to `HudGui.BagButton`, then `Hud.bagPop()`) | CardKind, CardCount |
| `ContestCard.Face` (+`Stroke`) | form | Placed: `#c8473a`, Stroke `#4a2e1a`. Thanks and First: `#fbf3df`, Stroke `#6e4527` (template default). | — | — | — | — |
| `ContestCard.Rosette` | form | Placed: the image of `Content.ContestRibbons` row with `place == a` (`portrait` Contest_1st/2nd/3rd); Thanks and First: the `entry` row (Contest_Entry). Bottom-aligned with the card, overhanging upward only (a box 1.6 x the card's height, 65 px at 844x390; the art fills 53% x 77% of it). | — | — | — | — |
| `ContestCard.TitleLabel` (+`Outline`) | form | Placed: `Copy.CardPlaced` with {place} = `Copy.Place1..3`, TextColor3 `#fff3dc`, `Outline.Enabled = true`. Thanks: `Copy.CardThanks`; First: `Copy.CardFirst`; both TextColor3 `#c8473a`, `Outline.Enabled = false` (template default; the outline muddies red on paper). | — | — | — | — |
| `ContestCard.DetailLabel` | form | Placed: `Copy.CardPlacedDetail` (TextColor3 `#ffe7b5`); Thanks: `Copy.CardThanksDetail`; First: `Copy.CardFirstDetail` (both `#4a2e1a`). {coins} formatWhole(b), {lbs} formatWhole(c), {crop} the crop's displayName (index d). Measured worst case "+1,155 coins · 2,310 lbs Atlantic Giant": 15 px at 844x390, 14 px at 667x375, one line. | — | — | — | — |
| `ContestCard.MiniPodium` (+`Shadow`, `Face`) | the local root more than `Contest.CardMiniPodiumBeyondStuds` (60) from `Hub.Podium.ViewMark` at show time | **Beside the card, not under it**: under the card is the thumbstick zone at 844x390 and 667x375. `Position {1, 8, 0, 0}`, `Size {0.887, 0, 1.8, 0}` of the card. Tablet rule (touch only): if its rect would meet the move zone (bottom below the zone top while its left edge is left of 0.4 W, which happens from about 1230 px wide, e.g. 1366x1024 and 1920x1080 touch screens), set `AnchorPoint = (0, 1)` and `Position = {1, 8, 1, 0}` so it grows upward instead (clear there: the HUD row ends near y 145). | — | — | — | — |
| `MiniPodium.Place1..Place3` (`Portrait`, `Medal`, `NameLabel`, `LbsLabel`) | `Podium.snapshot()` (frozen at the notify) | Place n = the closed round's place n. `Portrait.Image = Portraits.Crops[cropId][look]`; Medal per section 0; `NameLabel.Text` = the player's DisplayName (resolved from the Player by UserId) or `Content.FairGrowers[g].name`; `LbsLabel.Text = Copy.PlateLbs`. The viewer's own row: `NameLabel.TextColor3 = #c8473a`. Names truncate with an ellipsis at 14 px (a 20-character name keeps about 11). Optional on desktop: `TextSize = math.floor(14 * math.clamp(MiniPodium.AbsoluteSize.Y / 72.9, 1, 1.35))` for both labels. | — | — | — | — |

**Purse hold.** `Hud.holdPurse("Contest")` from the row 28 arrival; release when the coin sprites land, never later than
`Contest.PurseHoldMaxSeconds` (3.5). If the card cannot show by then, release and play Coins at once.

**Banners (#7/#8), done here:** `WeighIn.RibbonBanner` and `WeighIn.CardBanner` Size X `0.35545 -> 0.45` (Y, aspect,
MaxSize and Position unchanged). Both stay 300 px wide at 844x390, 812x375 and 800x360 (height-limited) and become 288.5 px at
667x375. Change WeighIn's `BANNER_FROM_X` from -0.4 to -0.5 in step 5 (at -0.4 a 21 px sliver shows at slide start on
667x375); use -0.5 for the ContestCard's slide too.

---

## 3. Billboards and tags: PlaceTag, the stamp medal, the ripe tag medal

| Name | Driver | Behaviour | Motion | Sound | Fx | Test |
|---|---|---|---|---|---|---|
| `ReplicatedStorage.Assets.Ui.PlaceTag` (BillboardGui, 184 x 48 px) | ContestEntry fact (a = rank, b = lbs) in a full weigh-in, not the first weigh-in | At `WeighIn.PlaceTagAtSeconds` (2.0): `ContestCard.placeTag(rank)` clones it, `Adornee = Map.Hub.WeighStage.ScaleDisplay`, parent PlayerGui, destroyed with the moment. Template offsets: `StudsOffsetWorldSpace (-2, -3, -1.2)` (the display's bottom edge, 2 studs to screen-right of centre, in front of the face), `SizeOffset (0, -0.5)` (the tag's top edge on that point; Y+ is up in billboard space: confirm with one play capture and flip the sign if it sits above the edge), AlwaysOnTop, MaxDistance 200, LightInfluence 0. Rank 1-3: `Medal` visible (section 0), `TagLabel = Copy.PlaceSoFar` with {place} = Place1..3. Rank >= 4: `EntryIcon` visible, `TagLabel = Copy.PlaceEntered`. "1st" never shows without "so far". | drop: `SizeOffset` (0, -0.2) to (0, -0.5) with settle while PopScale 0.85 to 1; then one float swing: `SizeOffset.X` 0 to 0.03 to -0.03 to 0 over Motion.FloatSeconds (Sine InOut, once). Skip: PopScale 1 and SizeOffset (0, -0.5) at once. | PlaceTag at 2.0 | — | `MomentGui.WeighIn` LastPlaceTag (0, 1-3, 4) |
| `Assets.Ui.WeighStamp.Medal` (+`Disc`, `PlaceLabel`) | ContestEntry with rank <= 3 in a quick weigh-in (never the first) | `Medal.Visible = true` (section 0) and a wider stamp. The weight now reads left from the rosette (`WeightLabel` Position {0, 52}, Size {1, -58}, TextXAlignment Left), so size the stamp from the text: `w = TextService:GetTextSize(text, 24, Enum.Font.LuckiestGuy, Vector2.new(400, 48)).X`; plain `STAMP_TO = (math.max(150, 60 + w), 48)`, placed `STAMP_TO = (math.max(186, 94 + w), 48)`, `STAMP_FROM = 0.6 x STAMP_TO`. ("104 lbs" 150/186, "1,234 lbs" 159/193, "12,345 lbs" 172/206; this also fixes Drop 1's 4-5 digit overflow.) | pop (the stamp's Size tween) | (Drop 1 Harvest, Coins) | (Drop 1 DirtPuff) | — |
| `ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal` (+`Disc`, `PlaceLabel`, `PopScale`) | PatchView, per viewer, own ripe pumpkins: ContestEntered >= 1, ripe, lbs > ContestEntryLbs, `ContestRound.rankFor(lbs, podium, localUserId) <= 3`, no ceremony running | Ships `Visible = false`; client owns Visible, digit and colour (section 0). Sits just right of the Ripe badge (24 x 24-px Details row; the medal 26 px, centred on the row's right edge + 9 px; it never meets the WaterDrop). Re-evaluate on Contest and slot changes and each server second, write on change. Hidden on compact far tags (Details hides). | pop: `PlaceMedal.PopScale` 1 to 1.15 to 1 when it appears or its place changes | — | — | — |

---

## 4. SatchelGui: five tabs (#4), the Ribbons page (A10), the Index note (#19)

**Tab row as built** (`Satchel.Tabs`): Position X 0.0163 (lines up with Pages), Size X 0.9, UIListLayout padding
`UDim.new(0.009, 0)`. Tab widths are Scale of the row and were set from each label at 14 px plus air, so they also fit
667x375:

| Tab | Width (Scale) | px at 844x390 | Icon | Label box |
|---|---|---|---|---|
| SeedsTab | 0.1905 | 84 | Size Y 0.545 (24 px at 44), X 3/84 | X 30/84, width 50/84, Y 0.55, H 0.4 |
| IndexTab | 0.1837 | 81 | X 3/81 | X 30/81, width 47/81 |
| TreatsTab | 0.2041 | 90 | X 3/90 | X 30/90, width 56/90 |
| GiftTab | 0.1587 | 70 | X 3/70 | X 30/70, width 36/70 |
| RibbonsTab *(new, LayoutOrder 5)* | 0.2268 | 100 | X 3/100, Contest_1st | X 30/100, width 66/100 |

Labels: TextScaled 14-18 (MaxTextSize was 21). Measured: 844x390 labels 16-17 px, tabs 44 px tall, RibbonsTab to CloseButton
7.1 px; 667x375 labels 14-16 px, tabs 44 px, gap 4.7 px; 1920x1080 labels 18 px, tabs 59.3 px, gap 9.6 px. The CloseButton is
unchanged.

| Name | Driver | Behaviour | Motion | Sound | Test |
|---|---|---|---|---|---|
| `Tabs.RibbonsTab` (TextButton, clone of GiftTab) | Satchel TABS + "Ribbons" | Same selected/unselected faces as the other four (UiSkipHover set at init like them); `Label.Text = Copy.TabRibbons`. Tap: selectTab("Ribbons"), RibbonsPage.render(). | — | UiTap | `Satchel.OpenTab = "Ribbons"` |
| `RibbonsTab.Dot` | `Satchel.noteRosette()` (row 28 with a >= 1) | Ships hidden. On while a rosette arrived this session and the tab has not been opened since; opening the tab clears it. Never saved. | pop (optional) | — | — |
| `Pages.RibbonsPage` | Satchel | The fifth page (`Visible` like the others). | — | — | — |
| `RibbonsPage.BestTitle`, `.ContestTitle` | init | `Copy.RibbonsBest`, `Copy.RibbonsContest`. | — | — | — |
| `RibbonsPage.Ladder.Ribbon_<id>` (`white`, `green`, `red`, `blue`, `purple`, `gold`; `Picture`, `LbsLabel`, `CountLabel`, `NextOutline`) | `Heaviest`, `PumpkinsSold`, RibbonLadder | Earned (heaviest >= rung lbs; White from the first weigh-in): `Picture.ImageTransparency = 0`, LbsLabel ink `#4a2e1a`. Next rung: Picture 0.64, `NextOutline.Visible = true` (fair red), LbsLabel ink. Later: Picture 0.64, LbsLabel `#9a8268`. `LbsLabel.Text = Copy.RibbonsNext` with the rung's lbs on every rung except White (proposal: "", White is not a rung). Gold repeats: `CountLabel.Text = Copy.RibbonsCount` with k when k >= 2, else "". | — | — | — |
| `RibbonsPage.Rosettes.First / Second / Third` (`Picture`, `CountLabel`) | `ContestFirsts`, `ContestSeconds`, `ContestThirds` | `CountLabel.Text = Copy.RibbonsCount` {n}. Proposal at 0: Picture 0.64 and CountLabel "×0" in `#9a8268`. | — | — | — |
| `RibbonsPage.Rosettes.Entry` | `ContestEntered` | `CountLabel.Text = Copy.RibbonsEntered` {n} (fits "Entered ×999" at 15 px). | — | — | — |
| `RibbonsPage.Heaviest` (`Portrait`, `HeaviestLabel`) | `Heaviest`, `HeaviestCrop`, `HeaviestMutation` | `Portrait.Image = Portraits.Crops[crop][mutation ~= "" and mutation or "plain"]`; `HeaviestLabel.Text = Copy.RibbonsHeaviest` {lbs, crop}. Before the first weigh-in: `Heaviest.Visible = false`. | — | — | — |
| `Pages.IndexPage.LooksNote` | init | `Text = Copy.IndexLooksNote` (one line: 15 px at 844x390 and 667x375). The Index `Rows` list now starts at Y 0.31 (was 0.194) and is 0.67 tall; it still scrolls (set its canvas as before). | — | — | — |

Page geometry (Scale of Pages, 474 x 204 px at 844x390): BestTitle Y 0.02; Ladder Y 0.113, H 0.304 (six 73.7 x 62 cells);
ContestTitle Y 0.441; Rosettes Y 0.534, H 0.304 (four 112 x 62 cells); Heaviest Y 0.858, H 0.123. Everything fits at 667x375
(page 451.7 x 194.4) and 1920x1080 with the worst-case strings.

---

## 5. StallGui: seed packets and the stock count (#19)

The cards are cloned from `Stall.Cards.RowTemplate` at init (`buildCard`), so the template changed and the mechanism did not.
Template changes: Portrait Y 0.04 and Size 0.33 (was 0.0508 / 0.3503), RarityPill Y 0.385, NameLabel Y 0.447 (4 px up for
the stock row); `StockDots` Position {0.07, 0.672} AnchorPoint (0, 0.5), Size {0.56, 0.06}, list left-aligned with padding
0.03; each `DotN` is a seed packet (AR 0.64, tan body, 1 px stroke, red `Band` across its bottom third).

| Name | Driver | Behaviour | Motion | Sound | Test |
|---|---|---|---|---|---|
| `Card_<cropId>.StockDots.Dot1..Dot6` | `Stock_<id>`, `ShopBought_<id>` | `DotN.Visible = N <= listed` (unchanged). Change the colours: left (N <= left): `BackgroundColor3 #d9b878`, transparency 0, `Band.Visible = true`; gone: `#4a2e1a` at 0.84, `Band.Visible = false` (Drop 1's DOT_FILLED/DOT_EMPTY constants). | pop on change (Drop 1) | — | — |
| `Card_<cropId>.StockLeft` | same | `Text = Copy.StallLeft` {n = left}; `Visible = left > 0` (Sold out replaces the buy button as before). Right-aligned in the stock row; "6 left" is 15 px at 844x390 and 667x375. | — | — | walkthrough step 6 `Card_patch.StockLeft.Visible` |

---

## 6. ActionGui: what watering gives (#19)

| Name | Driver | Behaviour | Motion | Sound | Test |
|---|---|---|---|---|---|
| `Bubble.Buttons.WaterButton.GainLabel` | slot `WaterGainLbs` (`state.waterGain`) | Ships hidden. `Text = Copy.WaterGain` {lbs = formatWhole(gain)}; `Visible` when watering is ready (now >= WaterReadyAt) and gain > 0; hidden while the RefillRing shows. A cream tag with blue Luckiest Guy in the bubble's price-tag slot (the NewPlotButton's PriceBack position, Y 0.64), between the can and the "Water" label: the bubble's height is fixed, and under the label there is no room. "+1,234 lbs" fits at 15 px (844x390) and 14 px (667x375). | — | (Drop 1 Water on confirm) | walkthrough step 3 `GainLabel.Visible == true` |

---

## 7. World UI (SurfaceGuis on world-builder's parts)

| Name | Writer | Behaviour | Motion | Sound | Fx |
|---|---|---|---|---|---|
| `Hub.Podium.Plate1..3.PlateGui` (Face Front toward the plaza, 80 px/stud = 400 x 120, LightInfluence 0.2, Brightness 1.05) | client (Podium), from Podium{N}* and FairGrowers | At init `Medal.PlaceLabel.Text = "N"` (Disc colours are fixed per plate in the template: Plate1 orange, Plate2 teal, Plate3 rose). Player entry: `Face.BackgroundColor3 #fbf3df`, SunHat hidden, `NameLabel = DisplayName`, `LbsLabel = Copy.PlateLbs`. Grower (`Podium{N}Grower > 0`): `Face #f6e7b8` (straw), `SunHat.Visible = true`, `NameLabel = FairGrowers[g].name`. Empty (Lbs 0, e.g. 6.0-7.4 s): NameLabel and LbsLabel hidden, `EmptyLabel` *(added)* visible with `Copy.PlateEmpty` (two lines). Fixed sizes: name Nunito Heavy 46 with an ellipsis (a 20-character name truncates at 272 of 276 px; "SunnyGrower" whole), lbs 38. Grower names must stay short (the hat sits top-right; "Mabel" ends at x 216, the hat starts at 330): keep FairGrowers names to about 9 characters. | ceremony: `Medal.PopScale` 1 to 1.15 (1st: x `Contest.FirstHopScale`) to 1 at 0.4/0.9/1.4 s; re-sort: no tween needed (texts swap as the pumpkins hop) | PodiumHop, Claps at 1st (Podium) | Confetti 10/12/18 at the steps (`Contest.ConfettiByPlace`) |
| `Hub.Podium.TitleBoard.TitleGui.TitleLabel` (60 px/stud = 600 x 120) | server, StageService.init, once | `Text = Content.Text.PodiumTitle`. Cream board, red Luckiest Guy 72, a band in the steps' colours (teal, orange, rose as they stand 2-1-3): distinct from the Records Board's red header (#7). | — | — | — |
| `PatchN.Gate.RibbonRail.RailBoard.RailFront` (Face Front, toward the fair path) and `.RailBack` (Face Back, into the patch), 50 px/stud = 400 x 100, all six patches | server, GardenService.writeRail | Ship `Enabled = false` and empty. Enabled when the patch has an owner and (harvests >= 1 or any count > 0). `Items.Ribbon.Picture.Image` = the Portraits image of `RibbonLadder.tierFor(heaviestLbs)` (its CountLabel stays hidden: it ships hidden). `Items.First/Second/Third`: `Visible = count > 0`, `Picture.Image` = Contest_1st/2nd/3rd, `CountLabel.Text = string.format(Text.RailCount, formatWhole(n))` ("×999" fits). Write both faces the same; on change only. The Items list centres whatever is visible. | client (PlotSigns): the owner's new rosette `Items.<X>.PopScale` 0 to 1 (pop), only when the rail is on screen within `Contest.RailInViewStuds` (60); a pending pop waits until it is (session only). Note: popping a list child re-flows its neighbours for 0.18 s; pop `Picture` only if that reads badly. | GateSparkle | PlotSparkle burst `Contest.RailSparkles` (12) at the RailBoard, offset 0.6 stud along the face's normal toward the viewer |

Free patches show no rail (disabled). A freed patch's rail is disabled before the decor returns (B10).

---

## 8. Moments, by beat (what each A-section rule drives)

| Moment (architecture) | Elements here | Motion | Sound | Fx |
|---|---|---|---|---|
| A1 a lantern lights | `RoundMarker.Lanterns.LanternN.Flame` (HUD); the world lanterns are Podium's | — | (LanternLight is 3D at the podium, within Sfx.LanternHearStuds) | — |
| A1 the call (9:00) | `RoundMarker.Glow` 1.2 s + PopScale bump | pop | (WeighOffBell, world) | — |
| A5 0.0 the weigh-off | `Lanterns.PulseScale` pulse | pop | (WeighOffFanfare, world) | — |
| A5 0.4 / 0.9 / 1.4 places | `Plate3/2/1.PlateGui.Medal.PopScale` | pop (1st x1.15) | PodiumHop (+Claps at 1st) | Confetti 10 / 12 / 18 |
| A5 2.4 results | `ContestCard` (section 2) | settle in, leave to the marker | Prize or Thanks, then Coins | coin and rosette flights |
| A5 6.0 clear / 6.6-7.4 re-hop | plates: EmptyLabel, then the new standings | — | PodiumHop | — |
| A3 2.0 your place tag | `PlaceTag` | settle drop + one float swing | PlaceTag | — |
| A3 quick weigh-in places | `WeighStamp.Medal`, wider stamp | pop | (Harvest, Coins) | (DirtPuff) |
| A4 ripe tag medal | `Details.PlaceMedal` | pop | — | — |
| A2 marker appears (first result) | `RoundMarker` PopScale 0.01 to 1 as the card leaves into it | pop | — | — |
| A2 marker tap | `RoundMarker` | pop | UiTap | trail |
| A10 a rosette joins the rail | `Items.<X>.PopScale` | pop | GateSparkle | PlotSparkle 12 |
| A10 Ribbons tab dot | `RibbonsTab.Dot` | — | — | — |
| #19 water gain | `WaterButton.GainLabel` | — | — | — |
| #19 stall stock | `StockDots.DotN` packets, `StockLeft` | pop (Drop 1) | — | — |
| #20 best so far | `GoalChip.Progress.Ghost`, `Flag` | count | — | — |

No new FX template: Confetti and PlotSparkle are reused. Every sound key above is a `Balance.Audio` row already.

---

## 9. Test hooks (B4; principle 9: agents read these, never visible text)

- `HudGui.RoundMarker`: `LanternsLit` (0-5), `MarkerPlace` (0 bell, 1-3 medal, 4 entry ribbon). Template values 0 and 0;
  initialise them at boot too.
- `MomentGui.ContestCard`: `CardKind` ("Placed", "Thanks", "First", ""), `CardCount`. Template values "" and 0.
- Yours to add at boot (not on templates): `MomentGui.WeighIn` LastPlaceTag, LastHop; `Workspace.Map.Hub.Podium`
  ShownRound, CeremonyPhase; `Workspace.ClientFx.Podium.PodiumPumpkin1..3` Lbs, UserId, Grower.
- Walkthrough Names now present: `HudGui.RoundMarker`, `SatchelGui.Satchel.Tabs.RibbonsTab`,
  `ActionGui.Bubble.Buttons.WaterButton.GainLabel`, `StallGui.Stall.Cards.Card_<cropId>.StockLeft` (on the clones).

## 10. Palette added

Place colours `#ef7d22` / `#2aa89c` / `#e3699b` (Content.ContestRibbons); entry hay `#e8cf8a`. Grower plate straw `#f6e7b8`,
sun hat `#e2c25a` / brim `#d9b84a` / band `#5c9a3c`. Lantern lit `#ffc46b` with core `#fff0b8`, unlit `#5b4a3a`. Water gain
text `#2c6aa6`. Packets `#d9b878` with band `#c8473a`. Mini podium paper `#fff8e6`. Later-rung text `#9a8268`.

## 11. Open questions (none blocks wiring)

1. **Mini podium beside the card** (designer decision). The board drew it under the card; there it would sit in the thumbstick
   zone at 844x390 and 667x375 for 4 s. Beside the card it is clear on phones; on wide touch screens use the upward rule in
   section 2. Game Master: confirm on the before/after board.
2. **White's ladder label**: proposal "" (White is not a rung). **Rosettes at 0**: proposal faded picture and "×0".
3. **PlaceTag in play**: confirm the `SizeOffset` sign and that `PlaceTag.PopScale` (a UIScale directly under a BillboardGui)
   scales the tag as it does under a ScreenGui (measured on a ScreenGui only: a 100 px frame went to 50 px at 0.5).
4. **Plates on phones**: the plate is 5 x 1.5 studs, so a name 0.58 stud tall reads at about 8-12 px on a phone from the
   ViewMark (camera about 20 studs away) and about 14 px or more on desktop. The names are fixed-size and never shrink; the
   mini podium and the host's winners line carry them for phones.
5. **FairGrowers names**: keep a visiting champion's name short (about 9 characters) or the sun hat meets the name. A
   checkConfig line (`#grower.name <= 9`) would hold it.

## 12. Files

- Rebuild path (GUI properties are not in the script mirror): `ui/v2-d2-01-hud.luau` to `ui/v2-d2-07-fixes.luau` are the
  write chunks exactly as run, in order (each file one `execute_luau` call in Edit, place-guarded, refusing to run twice);
  `ui/v2-d2-99-verify.luau` is the read-only check (expected: checked 282, missing 0, wrong 0, not empty 0, dupes 0,
  static issues 0).
- Looks, Edit captures of temporary previews built from clones of these templates with sample content (destroyed after):
  `reports/v2/48-build-captures/01-...`, `02-...` (before the last look fixes) and `03-final-phone-844x390-...` (final; the
  thumbstick and jump zones are shaded).
