<!-- Drop 2 build step 4 (2026-10-13): experience-designer, Mode build; filed verbatim by the Game Master from its handback.
     The handoff it wrote is reports/v2/49-experience-handoff-drop2.md. GM verification and decisions 13-14 follow. -->
=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 2, build step 4 (experience-designer, Mode build)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/48-experience-designer-build-drop2.md (returned here only; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (A1-A13, B4, C1, C3, C4, C5, GM decisions 1-11), on architecture-v2.md C1/C2 and reports/v2/09-experience-handoff.md
Mode: build

SUMMARY: Every item in C5 is now in Studio, using the architecture's exact Names. That covers:
- the round marker beside the goal chip, and the chip's best-so-far ghost and flag;
- the result card in the ribbon banner's slot, with its mini podium beside it;
- the place tag that hangs from the scale display;
- place medals on the quick stamp and on the ripe weight tag;
- the fifth satchel tab (Ribbons) with its page, and the Index's looks note;
- seed packets and "n left" at the stall, and the water gain on the Water button;
- world text for the three podium plates, the podium title and both faces of all six gate rails;
- the wider banners.
Anything a script writes ships empty and hidden. Nothing moves or makes sound until luau-scripter wires step 5 from the handoff.

BUILT:
- ScreenGuis: no new ScreenGui. I edited:
  - HudGui (HUD, CoreUISafeInsets)
  - MomentGui (moments and the result card, ScreenInsets None with IgnoreGuiInset)
  - SatchelGui (panel, CoreUISafeInsets)
  - StallGui (panel, CoreUISafeInsets)
  - ActionGui (action bubble, CoreUISafeInsets)
  Counts:
  - Elements: 402 new GuiObjects. That is 793 instances in all, counting modifiers and the 17 new layer collectors: 3 PlateGui, 1 TitleGui, 12 rail faces and the PlaceTag BillboardGui.
  - FX templates: 0. Confetti and PlotSparkle are reused.
  - Templates edited:
    - Assets.Ui.PlaceTag (new).
    - Assets.Ui.WeighStamp: gains Medal. The WeightLabel box is now left-aligned, so a wider stamp never runs under the medal.
    - ServerStorage.Templates.Pumpkin.Body.WeightTag: gains Paper.Details.PlaceMedal.
    - StallGui.Stall.Cards.RowTemplate: Stall clones it, so the mechanism is unchanged. Dot1..Dot6 are now seed packets, and StockLeft is new. The portrait, pill and name moved up 4 px to make room.
- Mobile check: 844x390 issues 0, 1920x1080 issues 0 (667x375 also 0), passes 3. Console clean: yes; the only lines are the Game Master's D10 PlayerData lines.
  - Method: clones of each ScreenGui's pieces in temporary device frames (58 px bar inset where the GUI uses it), with hidden states shown and worst-case strings. The same was done in canvas-size frames for the world and billboard templates. Every frame was destroyed afterwards.
  - The pass-1 checks found these, all fixed:
    - A ScaleWithParentSize aspect constraint clamps at the parent's height. So the card's rosette, the chip flag, the Heaviest portrait and the WeightTag PlaceMedal rendered at 1.0x. They now use explicit boxes.
    - The water gain wrapped at 667x375.
    - The stamp's text could run under its medal.
  - Pass 2 slimmed the card from aspect 6.9 to 7.4, so it also clears the thumbstick zone on the big iPhones and on iPads.
  - Pass 3 was clean.
  - Look fixes from Edit captures of sample-filled previews:
    - five distinct lanterns;
    - a visible ghost fill;
    - a bigger rosette on the card;
    - the mini podium medal moved beside its portrait;
    - title outline off on the paper card forms;
    - centred PopScales on the plate medals and the ripe tag medal.
  - Final measurements:
    - HUD row with the marker, using the Hud rule extended to three pieces:
      - 844x390: purse x 145-301, chip 311-581, marker 590-700 (110 x 50).
      - 667x375: marker 472.5-569.3 (96.8 x 44, held by its MinSize).
      - 1920x1080: marker 148.5 x 67.5.
      - The marker never overlaps the bag.
    - Card, with the thumbstick zone as ActionBubble models it:
      - 844x390: x 54.9-354.9, y 119-159.5, bottom with shadow 162.5. The zone starts at 167.6.
      - 667x375: bottom 156.4. The zone starts at 162.6.
      - It is exactly as wide as the RibbonBanner on every screen measured.
    - Mini podium (beside the card):
      - 844x390: x 362.9-629, y 119-194.9.
      - 667x375: x 339.8-595.7, y 114.4-187.6.
      - Right of the zone, above the jump zone, left of the bag.
    - Satchel tabs:
      - 844x390: 44 px tall, labels 16-17 px, RibbonsTab ends 7.1 px before the close button.
      - 667x375: labels 14-16 px, gap 4.7 px.
      - 1920x1080: labels 18 px, gap 9.6 px.
    - Nothing new sits in the 58 px band or the bottom-right 180 x 180 jump zone at 844x390.
- Verification:
  - ui/v2-d2-99-verify.luau (read-only) found every C4/C5 path as a direct-child chain with the right class. That is 282 checks with:
    - 0 missing, 0 wrong class or ship state, 0 runtime text not empty, 0 dynamic image set, 0 duplicate names;
    - banners at X 0.45.
  - The ui-designer step 8 rules over all touched trees found 0 issues: 798 GuiObjects, 198 text elements, 25 buttons (all with a 44 px minimum), no TextBox, no U+2715.
  - inspect_instance read-backs: RoundMarker, ContestCard, PlaceTag, RibbonsTab.Label, Plate2.PlateGui.NameLabel, Patch4 RailBack.
- How Studio was handled:
  - Every write chunk began with the Place guard.
  - Twice an Edit call was refused while a play session ran. I waited and retried. I never called start_stop_play.
  - Nothing was saved or published.
  - Studio is in Edit, with no XD2_ temporary objects left.
- Files:
  - Handoff: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\49-experience-handoff-drop2.md
  - Rebuild path (GUI properties are not in the script mirror): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\ui\v2-d2-01-hud.luau to v2-d2-07-fixes.luau. These are the write chunks exactly as run, in order. Each is guarded and refuses to run twice. They have not been re-executed as a set.
  - Check: ui\v2-d2-99-verify.luau (ran clean).
  - Captures: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\giant-pumpkin\reports\v2\48-build-captures\
    - 01 and 02 are previews taken before the last look fixes.
    - 03-final-phone-844x390-placed-result-away-zones-shaded.jpg is the final state. It is an Edit capture of clones with sample content, not a play capture.

PRINCIPLES CHECK:
- 1 World first: PASS — Standings live on world text: the podium plates, the cream "The Weigh-Off" title and the gate rails, both faces, on all six gates. The marker is a small word-free status pill (Aiden's 3B), and the card is a 4 s result in the banner slot. The only panel change is a fifth satchel tab for a real list.
- 2 Show, don't tell: PASS — Rosette and entry-ribbon art appears on the card, rail, tab and page. Crop portraits appear in the mini podium and on the Heaviest row. The place medal (place colour, cream centre, ink digit) appears wherever a place is named. Lantern pips replace a clock, seed packets replace squares, and the water gain is shown as a number on the button.
- 3 Every action answers back: RISK — Every element has a motion token, a Balance.Audio key and an Fx key in the handoff. But nothing answers until step 5 wires it. Two billboard behaviours have not been seen in play: the PlaceTag's SizeOffset sign, and a UIScale directly under a BillboardGui (measured under a ScreenGui only).
- 4 One clear goal: PASS — The marker has no words, bar or done line. The chip is untouched apart from the ghost and flag, which keep its bar honest at a replant (#20).
- 5 The fair is alive: RISK — The plates are ready for both kinds of entrant: grower plates get a straw face and a sun hat, player plates a cream face with name and lbs. Rails and HUD pips mirror the world's lanterns. The life itself (hops, lantern light, bell, confetti, host) is Podium/FairLife step 5 work, so nothing moves yet.
- 6 Players' words: PASS — Every runtime label ships empty and is filled from Copy keys ("3rd so far", "In the weigh-off", "+40 lbs", "5 left", "Entered ×14"). The only static words are TabRibbons, RibbonsBest and RibbonsContest. There are no seconds, percentages or slot numbers.
- 7 Phone first: PASS — All targets are 44 px or more (marker MinSize 96.8 x 44, tabs 44) and all text is 14 px or more. The card and its mini podium clear the thumbstick and jump zones at 844x390 and 667x375, with margins of 5.1 and 6.2 px. On wide touch screens the handoff tells the client to flip the mini podium upward.
- 8 Calm, kind and honest: PASS —
  - No countdown numbers: the lanterns carry the round.
  - No reveal and no wheel, reel or needle shapes.
  - The place tag always says "so far".
  - Coins appear as amounts only.
  - The marker hides on the Treats tab (handoff), so nothing contest-related sits near a Robux price.
  - Growers are marked as growers (straw plate, sun hat).
- 9 Test hooks never shape the UI: PASS — The LanternsLit, MarkerPlace, CardKind and CardCount attributes are on the templates. Every walkthrough path exists: RoundMarker, RibbonsTab, WaterButton.GainLabel, and Card_<cropId>.StockLeft on the clones. No visible text is a hook.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/49-experience-handoff-drop2.md (build): 34 elements, 16 moments, 5 open questions
- HudGui.RoundMarker <- ContestEntered >= 1 or Hud.revealMarker(); ContestPlace; ContestRound.lanternsLit
  - Shows the bell, the place medal or the entry ribbon, plus five pips (Flame per lantern).
  - Glows at the call, steps aside with the chip, hides on Treats.
  - Tap trails to Podium.ViewMark.
  - UiSkipAnim is set, so the Hud plays UiTap and the pop itself.
  - Layout: purse, chip and marker centred with gap 10 x purseH / 50, using unscaled widths.
  - motion pop/settle/leave | sound UiTap | fx none
- HudGui.GoalChip.Progress.Ghost / Flag <- GoalPicker goal.ghost : Ghost Size X = ghost in the Fill colour; Flag Position X = ghost | motion count | sound none | fx none
- MomentGui.ContestCard <- Ui_Notify 26-28
  - Three forms:
    - Placed: red face, cream title with outline on.
    - Thanks and First: paper face, red title with outline off.
  - Shows at 2.4 s or when the moment lock frees, holds 4 s, then leaves into the marker.
  - MiniPodium shows beyond 60 studs. It sits beside the card and grows upward on wide touch screens.
  - motion settle/leave | sound Prize or Thanks, then Coins | fx coin and rosette flights (FlyLayer)
- Assets.Ui.PlaceTag <- ContestEntry fact (full weigh-in, not the first)
  - Adornee is ScaleDisplay. StudsOffsetWorldSpace (-2, -3, -1.2) and SizeOffset (0, -0.5) hang it from the display's bottom edge.
  - Ranks 1-3 show the medal with "Nth so far"; rank 4 and below show the entry ribbon with "In the weigh-off".
  - motion settle drop + one float swing | sound PlaceTag | fx none
- Assets.Ui.WeighStamp.Medal <- ContestEntry rank <= 3 (quick) : medal shows and the stamp widens to max(186, 94 + textWidth) | motion pop | sound (Harvest, Coins) | fx (DirtPuff)
- Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal <- PatchView rankFor (own ripe pumpkins) : the would-be place, right of the Ripe badge | motion pop | sound none | fx none
- SatchelGui.Satchel.Tabs.RibbonsTab / Pages.RibbonsPage / IndexPage.LooksNote
  - Drivers: Heaviest, PumpkinsSold, HeaviestCrop/Mutation, Contest*, noteRosette.
  - Shows the ladder states, rosettes ×N, Entered ×N and your heaviest; the tab dot comes from noteRosette.
  - The row is re-laid for five tabs: widths 84/81/90/70/100 px at 844x390.
  - motion settle | sound UiOpen, UiTap | fx none
- StallGui.Stall.Cards.Card_<cropId>.StockDots.Dot1..Dot6 / StockLeft <- Stock_*, ShopBought_*
  - Packets: tan #d9b878 with Band shown when left, ink at 0.84 with Band hidden when gone.
  - StockLeft reads StallLeft.
  - motion pop | sound none | fx none
- ActionGui.Bubble.Buttons.WaterButton.GainLabel <- WaterGainLbs : WaterGain when watering is ready and the gain is above 0 | motion none | sound (Water) | fx none
- Hub.Podium.Plate1..3.PlateGui <- Podium* attributes, FairGrowers
  - Shows medal, name (Nunito 46 with an ellipsis) and lbs.
  - Growers get a straw face and the SunHat; an empty place shows EmptyLabel *(added)*.
  - The medal pops at 0.4/0.9/1.4 s.
  - motion pop | sound PodiumHop, Claps | fx Confetti 10/12/18
- Hub.Podium.TitleBoard.TitleGui.TitleLabel <- StageService.init : Text.PodiumTitle once | motion none | sound none | fx none
- PatchN.Gate.RibbonRail.RailBoard.RailFront / RailBack <- GardenService.writeRail; PlotSigns for the pop
  - Ships disabled and empty. The server fills the ladder ribbon and the rosettes with RailCount.
  - The owner's new rosette pops when the rail is in view.
  - motion pop | sound GateSparkle | fx PlotSparkle 12

ISSUES:
#1 [LOW]: The mini podium sits beside the result card, not under it as the board drew it
Location: StarterGui.MomentGui.ContestCard.MiniPodium
Expected: the board's mini podium under the card. Actual:
- Under the card is the thumbstick zone at 844x390 and 667x375. So it hangs to the card's right: Position {1, 8, 0, 0}, Size {0.887, 0, 1.8, 0} of the card. It is clear on phones.
- On touch screens wider than about 1230 px (1366x1024, 1920x1080 touch), a downward panel would enter the zone.
- Also, on a 1133x744 iPad mini the card's 3 px shadow touches the zone by 0.2 px; the card face is clear.
Impact: none on phones; a 4 s overlap of a non-interactive panel on big touch screens if the client skips the rule.
Fix:
- luau-scripter: at show time, flip MiniPodium to AnchorPoint (0, 1) and Position {1, 8, 1, 0} when its rect would meet the move zone (handoff section 2).
- Game Master: judge the look on the before/after board.

#2 [LOW]: Two billboard behaviours have not been seen in play
Location: ReplicatedStorage.Assets.Ui.PlaceTag (SizeOffset (0, -0.5); PopScale directly under the BillboardGui)
Expected: the tag's top edge on the display's bottom edge, and PopScale scaling the whole tag. Actual:
- A UIScale under a LayerCollector was measured on a ScreenGui only (a 100 px frame went to 50 px at 0.5).
- The SizeOffset sign assumes Y+ is up in billboard space.
Impact: the tag could sit above the edge, or pop without scaling.
Fix: luau-scripter — one play capture at 2.0 s in step 5. Flip the SizeOffset sign if needed, or tween the BillboardGui Size as the stamp does.

#3 [LOW]: Podium plate names are small on phones
Location: Workspace.Map.Hub.Podium.Plate1..3.PlateGui.NameLabel
Expected: C4 "never below a 14 px equivalent". Actual:
- The name is fixed at 46 canvas px (0.58 stud) with an ellipsis and never shrinks.
- On a 5 x 1.5 stud plate it reads at about 8-12 px on a phone from the ViewMark, with the camera about 20 studs away. It is about 14 px or more on desktop and close up.
Impact: phone players at the stage read places by medal colour and number. The names reach them through the host's winners line and, away from the stage, the mini podium.
Fix: architect / world-builder — only if wanted, bigger plates (for example 6 x 2 studs) and a matching PixelsPerStud. Otherwise accept.

#4 [LOW]: The stamp needs a width rule in step 5
Location: ReplicatedStorage.Assets.Ui.WeighStamp (WeighIn STAMP_FROM/STAMP_TO)
Expected: the medal and any weight fit. Actual:
- The WeightLabel is now left-aligned from x 52.
- WeighIn still tweens to a fixed 150 x 48, so 4-5 digit weights run past the paper, as in Drop 1, and a placed stamp has no room for its medal.
Impact: cosmetic overflow on big quick weigh-ins until step 5.
Fix: luau-scripter — STAMP_TO = (max(150, 60 + w), 48) plain and (max(186, 94 + w), 48) placed. w = TextService:GetTextSize(text, 24, Enum.Font.LuckiestGuy, ...).X. STAMP_FROM = 0.6 x STAMP_TO.

#5 [LOW]: A rail item's pop re-flows its neighbours
Location: Workspace.Map.Patches.PatchN.Gate.RibbonRail.RailBoard.RailFront/RailBack.Items.<Item>.PopScale
Expected: one rosette pops in place. Actual: the items sit in a centred UIListLayout, so scaling one shifts the others for 0.18 s.
Impact: a slight wobble of the neighbouring pictures.
Fix: luau-scripter — pop the item's Picture size instead if it reads badly in play.

#6 [LOW]: Grower names must stay short on the plates
Location: ReplicatedStorage.Shared.Config.Content (FairGrowers); PlateGui.SunHat at the plate's top right
Expected: the name and the sun hat never meet. Actual: at about 9 characters or more a grower's name reaches the hat. Mabel ends at x 216 of 400; the hat starts at 330.
Impact: a live-ops visiting champion with a long name would collide with the hat.
Fix: architect / luau-scripter — a ContestService.checkConfig assert (#name <= 9), or a note on the FairGrowers row.

WAITING ON AIDEN:
- None

READY FOR REVIEW