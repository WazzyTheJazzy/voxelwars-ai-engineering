=== EXPERIENCE REPORT ===
Run: voxelwars PH-2, phone Locker (dressing room) redesign board
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), read only: 155 scripts counted at the start and at the end, no writes, no play session
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-ph2-locker-board.md
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md (sections 6 and 7), with reports/v1/experience-designer-wardrobe-board.md (the approved, locked board and spec) and reports/v1/experience-designer-phone-look.md (the CROWDING BUDGET)
Mode: board

SUMMARY: On a phone held sideways the Locker puts every control in one 120 point strip on the bottom edge. Opening that strip covers about 65% of the screen and shrinks the player to a 106 point strip. Card names get 83 points, so 15 of 114 names wrap. A leftover strip from the PC header (HeaderFill and HeaderLine) also draws across the sheet. On a sideways phone the standing clone is limited by the screen's height, not its width, so the list belongs on the side. Recommended: A "Side column", a full-height 400 point list on the right with the player on the left, built from layout rows only. B "Rail and shelf" makes the player 13 to 19% taller, but it splits the controls across both edges and needs a new layout primitive.

BOARD:
- File: T-Interactive/games/voxelwars/reports/v1/ph2-locker-board/index.html   Frames: 12 (2 today, 5 A, 5 B) plus a comparison table   Directions: A and B
- Pick box (top): one question, "Which phone Locker should we build?", with A (recommended) and B and the reason in one line. Aiden's own words are quoted above it.
- Today, closed (Cape): today's sheet drawn from the live Theme rows over a render with the camera solved for that layout. It shows the 120 point strip, the 134 point cards with a wrapped "Wood or Gem Chest", Front/Side/Back at the top left, the leftover header strip, and the clone 125 points tall.
- Today, opened (Cape): the 210 point sheet and the 106 point strip with the tag running up under Roblox's bar. The chip row is 172 points and the Cape chip is scrolled out of sight. The match switch and the tray pill share row 1, and Thunder Cape wraps.
- A1 Look, Cape (Phoenix Cape tried on): the column, the clone 157 points tall, Gem Chest: 0.50% per open, Front/Side/Back and the match switch on the stage floor, Close in place, Wear all (1) in the header.
- A2 Effects, Drop Trail: the clone jogging the lap with the Ember trail, the trail cards with their icons, Gem Chest in the thumb corner.
- A3 Name, Frame: the easel push-in with TOP KILLS rows at 22 points and your row in the Diamond frame, then Back to mine and Wear, and Wear all (2).
- A4 Look, Hats (Crown tried on): Wear all (2), then what Wear all does (gold in turn, the ring, locked try-ons kept), and Wear.
- A5 Knight Kit offer: the offer takes the column, with the outfit stand-in on the clone, "Same stats as earning the Knight", three chips, 220 Gems in the thumb corner, and Back and Close.
- B1 to B5: the same five moments in B. The tabs have names down the left rail, Front/Side/Back sit under them, and the match switch is in the shelf's top row. In the offer the rail empties to Front/Side/Back and the match switch hides.
- Side by side: a table of the stage size at 772 and 844, the clone's height, the trail lap, the dummy, the easel rows, the Aura, the cards in view, the wrapping names, the bottom edge, the thumbs, the cover and the build cost.
- Also weighed, not offered: A with a slide-away column (the stage widens but the clone does not grow), a big list (3 card columns; the trail, dummy and aura no longer fit) and a slimmer bottom sheet.
- What stays the same, the sound and motion table (no new sounds or motion), how we will know it is fixed, and a footer that names the renders and cameras.
- Every frame is 844 x 390. The top band is 58 points and the notch insets are 36 points a side, both marked. A "Show where the camera frames you" toggle draws each layout's free rect, and a 1:1 toggle shows the frames at 844 px. The page reads upright on a phone with no horizontal scroll, checked at 375 wide; turned sideways, each frame shows at about 94% of real size.
- Renders: 12 new stills in ph2-locker-board/img/, each made with the camera that WardrobeRules.SolveShot returned in Studio for that layout. The Blender camera matches the game's projection: the clone's feet and head land within 1 point of the Studio numbers. Images are 61-104 KB each, 1.4 MB in all.

DIRECTIONS:
- A "Side column" (recommended): the list becomes a full-height 400 point column on the right, like the PC Locker but compact, and you stand on the left at full height. Everything you pick is under the right thumb, and the left thumb turns you. Close and Wear stay where they are today, and there is nothing to open or close. Trade-off: the column covers 53 to 56% of the screen and shows 4 cards at a time (they scroll). The Aura shot needs one phone-only camera row.
- B "Rail and shelf": the tabs, with their names, and Front/Side/Back go down a left rail. The cards and Wear sit on the same 400 point shelf on the right, and you stand in the middle, 13 to 19% taller than in A (186 against 157 points in the Cape shot). Trade-off: the controls split across both edges. The Kill Message dummy shot is smaller (124 against 151). The tabs live inside the list, so a new WardrobeLayout primitive is needed. The trail camera needs one margin row at 772.

CHOICES FOR AIDEN:
- Which phone Locker should we build?: A Side column (recommended) | B Rail and shelf

SPEC: T-Interactive/games/voxelwars/reports/v1/experience-designer-ph2-locker-board.md (below the === EXPERIENCE SPEC === line)

PRINCIPLES CHECK:
- 1 World first: PASS — the stage gets the whole height (264 or 316 of 332 points against 196 today), and the list sits beside you instead of over the room. The list holds only the real list of items.
- 2 Show, don't tell: PASS — every frame is a real render at the solved camera. In A the clone is 157 points tall in the Cape shot (125 today). Cards are as wide as on PC, so the pictures and names read. The easel rows read at 22 points (A) or 19 points (B), against 11 in today's opened sheet.
- 3 Every action answers back: PASS — nothing in the room's feedback changes: the try-on pop and sparkle, the Wear bell and ring, the turn ticks, the lap. No new sounds.
- 4 One clear goal: PASS — the action line and the main button still name the next step. Wear all shows its count in the header (A) or the shelf (B).
- 5 The fair is alive: PASS — the room is unchanged. The bigger stage shows more of the candles, the curtain and the mannequin.
- 6 Players' words: PASS — all copy is today's live copy ("Gem Chest: 0.50% per open", "Wear all (2)", "Back to mine", "Same stats as earning the Knight", "220 Gems"). No copy changes are proposed.
- 7 Phone first: PASS — designed at 772 x 332 and 844 x 332. Nothing is in the top band. Close is 46 x 44 at (W-62..W-16, 10..54). Every target is 44 points or larger and all text is 14 points or larger. The main and buy buttons are centred in the right thumb corner. RISK on today's live build: the sheet piles everything on the bottom edge, and 15 names wrap (issues #1-#4).
- 8 Calm, kind and honest: PASS — prices, offers and chances are unchanged and the odds lines stay. Close is as easy to see as the buy button, and nothing opens by itself.
- 9 Test hooks never shape the UI: PASS — the K2 names (LockerPanel.WardrobeOffer and its children and attributes, WardrobeList.Sections.OutfitChip and HeadChip, StageControls.CloseButton) and the ItemCard_ prefix stay. A adds no instances. The new state is the Layout attribute value "PhoneSide" (or "PhoneRail"), and none of the old Locker names appear.

HANDOFF:
- none (board): there is no handoff file before Aiden picks. After the pick, the build list for A is below (spec section 9). B's differences are in spec section 10.
- Theme.luau Theme.Wardrobe.Layout <- new rows: PhoneMode = "PhoneSide" ("Sheet" rolls back to today's sheet), Free.PhoneSide = { Left 8, Top 8, Right 416, Bottom 60 }, a PhoneSide row set on each Elements entry (spec section 3 table), and new entries for WardrobeList.HeaderFill and WardrobeList.HeaderLine (Side Visible true; Collapsed and PhoneSide Visible false) | motion none new | sound none new | fx none
- Theme.luau Theme.Wardrobe.Shots.Wide <- PhoneSide = { Yaw = 20 } (read only in the phone side mode; the desktop never reads it) | - | - | -
- Shared.WardrobeRules <- FreeRect accepts "PhoneSide" (its margins, no list share, Phone true, Detail false, new flag Side true); new ShotRow(row, free) merges a row's PhoneSide table when free.Side; ValidateRows checks the new rows | - | - | -
- Controllers.WardrobeLayout <- Apply and Enter know the key "PhoneSide" (keep and apply its rows; Layout attribute "PhoneSide", Sheet attribute nil) | - | - | -
- Controllers.WardrobeStage <- every place a chip's Shots row reaches BoxFor or SolveShot goes through WardrobeRules.ShotRow(row, free) | - | - | -
- Controllers.Wardrobe <- WatchPhone picks ROOM.Layout.PhoneMode on phones; in PhoneSide the tray pill shows Copy.WearAll with the wearable count, the match switch is allowed, the Handle and the stage tap do nothing, and Debug().sheet is nil | - | existing keys | -
- ui/99-mobile-check.luau room block <- judge PhoneMode at 772x332 and 844x332 with checks R1-R10 and their controls (spec section 11); keep the Sheet runs as the rollback | - | - | -
- Controllers.WardrobeProbe C133 Phone mark and VoxelTest.WardrobeHarness phone fixtures <- expect PhoneMode (spec section 12) | - | - | -

ISSUES:
#1 [MEDIUM]: The PC header's leftover strip draws across today's phone sheet
Location: StarterGui.HubPanels.LockerPanel.WardrobeList.HeaderFill (Frame, y 44, 12 tall, UIGradient 0078EE / 94BCF9 / 00337F, ZIndex 1) and .HeaderLine (Frame, y 56, 3 tall, #000308, ZIndex 3), built by ui/33-wardrobe.luau:232-266. Theme.Wardrobe.Layout.Elements has no row for either (the Collapsed rows hide only WardrobeList.Header).
Expected: on the phone sheet the header and its two pieces are hidden.   Actual: in the Sheet layout (live v746) a 12 point blue band and a 3 point black line run the full width of the sheet at y 44..59. They show between the row 1 buttons, under the action column's item line and in the gap above the cards, both closed and opened.
Impact: a stray stripe through the middle of the phone Locker adds to "completely messed up".
Fix: luau-scripter — add Elements entries { Path = "WardrobeList.HeaderFill", Side = { Visible = true }, Collapsed = { Visible = false }, PhoneSide = { Visible = false } } and the same for WardrobeList.HeaderLine. The Sheet fix is independent of the pick and can ship alone, so the rollback path is clean too.

#2 [MEDIUM]: Card text wraps out of today's 134 point phone cards
Location: HubPanels.Templates.WardrobeCard (ItemName, Rarity and State at 0.62 of the card width, TextScaled with UITextSizeConstraint 14-16, TextWrapped, no truncation) at the Collapsed cell 134x56. The name box is 83 points.
Expected: names fit on one line.   Actual: 15 of 114 cosmetic names are wider than 83 points at 14 points (TextService, FredokaOne), for example Ember Lantern Crown 130, Lamplight Coveralls 119, Champion Cape 91, Thunder Cape 85, Falling Leaves 85. They wrap into the line below, and so does the State "Wood or Gem Chest" (117). The opened sheet's 132 point cards wrap the same way.
Impact: overlapping text in the only row of cards.
Fix: experience-designer (this board): phone cells of 189x56, the PC card width, where only the 2 names that already wrap on PC remain. ui-designer later: the 2 PC wraps (Ember Lantern Crown, Lamplight Coveralls) need truncation or a shorter name. This is out of scope here because the desktop must stay byte-identical.

#3 [MEDIUM]: The opened sheet hides the chip you are on and the easel rows read under 14 points
Location: Theme.Wardrobe.Layout Sections Expanded Size (1,-600,0,44), which is 172 points at 772, with no scroll-into-view in Controllers.Wardrobe. Shots.Frame MinRowPx applies only when not Detail (WardrobeRules.SolveShot:734).
Expected: the active chip stays visible, and the easel rows are 14 points or larger on phones (decision 3).   Actual: on the opened sheet only Skin, Hair and Eyes show, so Hats, Outfit and Cape are scrolled out of sight. The Frame shot's rows measure 11.1 points (Studio, SolveShot on the expanded rect).
Impact: you lose your place after opening the sheet, and the frame sample is too small to judge.
Fix: either direction removes the opened sheet on phones. If the Sheet stays as a rollback, luau-scripter should scroll the active chip into view and apply MinRowPx on the expanded rect too.

#4 [LOW]: ui/99's room block cannot see crowding or stray pieces
Location: ui/99-mobile-check.luau room() (cover ≤ 40%, free stage ≥ 55%). It passes today's sheet with issues #1-#3 present.
Expected: the check fails the layout Aiden called "smashed to the bottom".   Actual: it measures only the total cover and the sheet's top edge.
Impact: the regression shipped green.
Fix: luau-scripter — the checks R1-R10 in spec section 11, each with a control that fails on today's sheet.

#5 [LOW]: Note on the approved spec's motion line
Location: approved spec section 7 ("the list settle 0.35 s (phone: the sheet rises)") against Controllers.Wardrobe open (the list is shown under the wipe; only the cards stagger, UIKit.Stagger).
Expected / Actual: the room has no list slide on either layout. This board keeps it that way and adds no motion.
Impact: none for the player. The board's motion table says "as now" so that no one builds a slide by mistake.
Fix: none needed. architect — note it in architecture-wardrobe.md section 7 when the phone mode is added.

WAITING ON AIDEN:
- board pick (his design gate; not a state.json gate value): "Which phone Locker should we build?" A Side column (recommended) or B Rail and shelf. The Game Master publishes ph2-locker-board/index.html as an Artifact for him.

READY FOR REVIEW

=== EXPERIENCE SPEC ===

# VoxelWars PH-2: the phone Locker (dressing room) on a phone held sideways

**Ask:** Aiden's pick, A "Side column" (recommended) or B "Rail and shelf". This spec gives A in full, then B's differences (section 10). Numbers are measured or design values for the architect and luau-scripter. Where a number is measured, its source is named.

**Inputs:**
- Aiden's words: "Ui on phone is completely messed up. Everything is smashed to the bottom of the screen" / "Sideways" / "The Locker".
- architecture-wardrobe.md sections 6 and 7.
- The approved dressing-room board and its spec (locked 11 Nov).
- The phone-look CROWDING BUDGET.
- The script mirror: Theme.Wardrobe, WardrobeRules, WardrobeLayout, Wardrobe, WardrobeProbe, WardrobeHarness, UIKit.IsPhone/WatchPhone, ui/33, ui/99.
- Studio, read only:
  - the LockerPanel room tree;
  - the WardrobeCard template;
  - SolveShot, Project and BoardRowPx run on candidate free rects;
  - TextService widths of every cosmetic name.

**Phone geometry (unchanged facts):**
- Aiden's iPhone landscape is 844 x 390 points. HubPanels uses CoreUISafeInsets, so the content is 772 x 332 at (36, 58). A phone with no notch gets 844 x 332 at (0, 58).
- `UIKit.IsPhone()` means a viewport height of 500 or less.
- Touch controls are off while the room is open, so the thumbstick and jump zones are free.
- In room mode LockerPanel fills the content area (the Enter rows), so every position below is in content points.

## 0. Why the bottom edge is the wrong place

- On a sideways phone the standing clone is limited by the screen's height. Measured with SolveShot on the phone boxes (FullPhone, 4 x 7 x 3), the full-body shot fills the free rect's height long before its width.
- Today's collapsed sheet leaves a 650 x 196 stage, and the clone is 124-125 points tall in the Full and Cape shots.
- Widening the stage does not make you taller. A free rect of 696 x 264 gives the same 156-157 points as 348 x 264.
- Only height grows you. The list therefore belongs on a side, where it takes width (spare on a sideways phone) and gives back height.

**Today, measured (Studio, at 772):**
- Collapsed:
  - stage 650 x 196 (59% of the height);
  - clone 125 points in the Cape shot;
  - easel rows 19.3 points;
  - cover about 40%;
  - share of the drawn UI in the bottom 40% of the screen about 92%.
- Opened:
  - stage 702 x 106: head and shoulders only, the name tag running up under the top band;
  - easel rows 11.1 points;
  - cover about 65%.
- Cards 134 x 56: 15 names wrap. The header strip (issue #1) draws across the sheet.

## 1. Direction A: "Side column" (mode name `PhoneSide`)

One layout on phones, with nothing to open or close.

- **The column:**
  - `WardrobeList`, AnchorPoint (1,0), Position (1,-8,0,4), Size (0,400,1,-8): content x W-408..W-8, y 4..328.
  - Inside it, in column-local points:
    - row 1, y 6..50: the three group tabs as 44 x 44 icons (x 8..152), the Wear all pill 136 x 44 (x 160..296) when anything is tried on, and Close 46 x 44 (StageControls, x 346..392 of the column);
    - row 2, y 54..98: the chips, 384 wide, so Look (345 with its 5 point padding), Name (332) and Effects (332) all fit without scrolling;
    - cards, y 104..222: two columns of 189 x 56 (the PC card width), 6 points apart, 2 rows in view, scrolling vertically;
    - item, y 226..262: ItemName (17 point label, 18 tall), then ItemLine (14 points, 18 tall), each the full 384 width;
    - buttons, y 268..318: SecondaryButton 180 x 50 on the left, MainButton 196 x 50 on the right. The main button's centre is at content (W-114, 297), inside the right thumb corner.
- **The stage:** the free rect is { 8, 8, W-424, 264 }: 348 x 264 at 772 and 420 x 264 at 844.
- **The stage floor** (content y 280..324, the left thumb):
  - MatchLookToggle 196 x 44 at x 8, Look group only;
  - Front, Side and Back, 44 round, at x 210, 260 and 310.
  - They never move when the group changes.
- **TurnHint:** inside the free rect at its bottom centre, over the turntable, first visit only (4 s or the first drag).
- **FeedLine** (Kill Message): the stage's top right, AnchorPoint (1,0), Position (1,-416,0,8). In a match the feed is at the screen's top right; this is the nearest spot that is not the column.
- **The offer (`WardrobeOffer`)** takes the column's footprint:
  - BackButton 44 at (8, 6);
  - OfferName and OfferLine at their saved places (x 60);
  - Chips as the saved vertical list of four 44 point rows from y 58;
  - PriceRow 196 x 56 at the bottom right (AnchorPoint (1,1), Position (1,-8,1,-6)), with GemButton or RobuxButton 196 x 56;
  - AltLink 160 x 44 to its left.
  - Close stays at the top right. MatchLook stays on the stage floor (Look group).
- **Hidden in PhoneSide:** Handle, Header, HeaderFill, HeaderLine, RoomHint, ItemNote, the tray chips (pill only). The A3 note line stays hidden, as on today's phone.

## 2. The camera in A (measured: SolveShot, viewport 844 x 390, Phone boxes, Detail off)

| Chip | Shot / box | 772 | 844 |
|---|---|---|---|
| Skin, Outfit | Full / FullPhone | fits, FOV 50, clone 156 | same |
| Cape | Back / FullPhone | fits, clone 157 | same |
| Hats | Head / HeadHat | fits | fits |
| Hair, Eyes | Face / Head | fits | fits |
| Name Color, Title | Tag / Tag | fits | fits |
| Drop Trail | Trail / LapPhone | fits, FOV 60, clone 109 on the lap | fits, clone 118 |
| Kill Message, Kill Effect | Fx / FxPhone | fits, clone 151 | fits, clone 166 |
| Frame | Frame / Board push-in | fits, rows 22.2 points | rows 24.4 points |
| Aura | Wide / WidePhone | **does not fit** at FOV 60 | does not fit |
| Aura with `Shots.Wide.PhoneSide = { Yaw = 20 }` | | fits, FOV 54 | fits, FOV 54 |
| Win Effect | Full | as Skin | as Skin |

**Notes:**
- **Lap visibility** (my projection of the clone's body over the whole lap):
  - LapPhone frames the lap's middle band, as on today's phone.
  - The whole clone is on the open stage for 75% of each lap in A and 79% in B. At the front of the lap, nearest the camera, it runs past the left edge.
  - Today the sheet hides it for 35% of each lap.
  - The Trail's PhoneBox is unchanged.
- **Frame push-in:**
  - The Board box fills the free rect, so the clone is out of shot (today's collapsed rect is wider, so a sliver of the clone can show).
  - Decision 3's rule (rows at 14 points or more) holds with room to spare.
  - Open question 1 asks whether a box with the podium edge in it is wanted.
- **No other Shots, Boxes or Solve row changes.** The Wide override is read only in PhoneSide (via `WardrobeRules.ShotRow`), so the desktop shot is untouched.

## 3. A's rows (Theme.Wardrobe.Layout)

- `PhoneMode = "PhoneSide"` (new). `"Sheet"` is today's layout and the one-row rollback.
- `Free.PhoneSide = { Left = 8, Top = 8, Right = 416, Bottom = 60 }` (new).
- Each Elements entry gains a `PhoneSide` table (applied on the kept originals, like Side):

| Path | PhoneSide |
|---|---|
| WardrobeList | AnchorPoint (1,0), Position (1,-8,0,4), Size (0,400,1,-8) |
| WardrobeList.@UISizeConstraint | MinSize (0,0), MaxSize (huge) |
| WardrobeList.Handle | Visible false |
| WardrobeList.Header | Visible false |
| WardrobeList.HeaderFill (new entry) | Visible false (Side: Visible true; Collapsed: Visible false, issue #1) |
| WardrobeList.HeaderLine (new entry) | Visible false (same) |
| WardrobeList.Groups | Position (0,8,0,6), Size (0,144,0,44) |
| WardrobeList.Sections | Position (0,8,0,54), Size (1,-16,0,44) |
| WardrobeList.RoomHint | Visible false |
| WardrobeList.CardGrid | Position (0,8,0,104), Size (1,-16,0,118), ScrollingDirection Y, AutomaticCanvasSize Y, CanvasSize (0,0,0,0) |
| WardrobeList.CardGrid.@UIGridLayout | CellSize (0.5,-3,0,56), CellPadding (0,6,0,6), FillDirection Horizontal, FillDirectionMaxCells 2 |
| WardrobeList.TryOnTray | Visible true, AnchorPoint (0,0), Position (0,160,0,6), Size (0,136,0,44) |
| WardrobeList.TryOnTray.WearAllButton | Size (1,0,1,0) |
| WardrobeList.ActionBar | AnchorPoint (0,0), Position (0,8,0,226), Size (1,-16,0,92) |
| WardrobeList.ActionBar.ItemName | Position (0,0,0,0), Size (1,0,0,18) |
| WardrobeList.ActionBar.ItemLine | Position (0,0,0,18), Size (1,0,0,18) |
| WardrobeList.ActionBar.ItemNote | Visible false |
| WardrobeList.ActionBar.SecondaryButton | AnchorPoint (0,0), Position (0,0,0,42), Size (0,180,0,50) |
| WardrobeList.ActionBar.MainButton | AnchorPoint (0,0), Position (0,188,0,42), Size (0,196,0,50) |
| WardrobeOffer | AnchorPoint (1,0), Position (1,-8,0,4), Size (0,400,1,-8) |
| WardrobeOffer.@UISizeConstraint | MinSize (0,0), MaxSize (huge) |
| WardrobeOffer.Chips | Position (0,8,0,58) (saved size and vertical list kept) |
| WardrobeOffer.PriceRow | AnchorPoint (1,1), Position (1,-8,1,-6), Size (0,196,0,56) |
| WardrobeOffer.PriceRow.GemButton, .RobuxButton | Size (0,196,0,56) |
| WardrobeOffer.PriceRow.AltLink | AnchorPoint (1,0.5), Position (0,-8,0.5,0), Size (0,160,0,44) |
| StageControls.CloseButton | AnchorPoint (1,0), Position (1,-16,0,10) |
| StageControls.FrontButton / SideButton / BackButton | Visible true, AnchorPoint (0,1), Position (0,210,1,-8) / (0,260,1,-8) / (0,310,1,-8), Size (0,44,0,44) |
| StageControls.MatchLookToggle | AnchorPoint (0,1), Position (0,8,1,-8), Size (0,196,0,44) |
| StageControls.MatchLookToggle.State | Position (0,6,0.5,0), Size (0,40,0,28) |
| StageControls.MatchLookToggle.Label | Position (0,50,0,0), Size (1,-56,1,0), TextSize 14 ("In a match as Forager" fits 140) |
| StageControls.TurnHint | AnchorPoint (0.5,1), FreeAt { At (0.5,1), Offset (0,-8) } |
| StageControls.FeedLine | AnchorPoint (1,0), Position (1,-416,0,8) |

- Side rows are untouched, so the desktop Locker and Side layout stay byte-identical in behaviour.
- The Sheet rows are untouched apart from the two new Collapsed `Visible = false` rows (issue #1).

## 4. Moments and timings (A)

| Moment | Seconds | What happens |
|---|---|---|
| Open | 0.00-0.75 | As now: UiOpen and WardrobeOpen. The stud wipe covers by 0.12 and the cut puts the stage, clone and column in place. Uncover at 0.14, the camera eases in (`ease-cam`), and the cards stagger at 0.75. No column slide (there was no sheet rise either; issue #5) |
| Chip or group | 0-0.6 | UiTab; the camera eases to the slot's shot |
| Try on | 0-0.3 | TryOn (material sounds), card `pop`, piece pop-on and sparkle |
| Turn | live | TurnTick every 30°; Front/Side/Back 0.6 s with UiClick and Swish |
| Wear / Wear all | 0-0.6, about 0.3 s each | As now: gold edge `pop`, bell, ring; Wear all paced past the Locker_Equip gap |
| Kit or bundle button | 0-0.35 | As now: the list hides and the offer shows in the column's footprint; the camera goes to Full; no wipe |
| Close | 0-0.35 | As now: UiClose and WardrobeClose, the wipe, the town restored exactly |

## 5. Feedback for every action

This is unchanged from the approved spec section 8. The only difference is where things sit:
- Wear all's count is in the column header.
- The main button and the buy button are in the right thumb corner.
- The turn buttons are on the stage floor.

## 6. First session on a phone (A)

- **10 s:** you tap Locker in the phone Menu, the wipe lifts, and you stand full height on the left, 157 points tall from behind on Cape. A drag anywhere left of the column turns you.
- **60 s:** you tapped a hat card, its name reads in full, and the Crown pops on. The header shows Wear all (1). You tapped Back with the left thumb and the turntable swung you round. You pressed Wear in the bottom right without reaching.
- **5 min:** you built a look across Look, Name and Effects. You watched your trail draw on a lap beside the column, read the easel rows at 22 points and wore it all with Wear all. A Kit offer opened in the same column with Close still at the top right.

## 7. Goal logic, world life, sound kit, VFX kit, motion tokens

- All unchanged from the approved spec, sections 10-14. No new sound keys, VFX or motion tokens.
- What goes away on phones: the Handle and the Collapsed and Expanded states.

## 8. Constraints held

- **The desktop:** the Side rows, the saved GUI, Shots and Boxes are untouched. The new Shots field is read only in PhoneSide.
- **Names:**
  - The K2 contract names are unchanged: `LockerPanel.WardrobeOffer` (BackButton, OfferName, OfferLine, Chips.Chip1-4, PriceRow.RobuxButton, GemButton, AltLink; OfferSource, OfferId, Prompted, OpenedFrom), `WardrobeList.Sections.OutfitChip` and `HeadChip`, and `StageControls.CloseButton`.
  - Run-time cards keep `ItemCard_`.
  - A creates no instance, so none of ItemGrid, Tabs, HeadSections, SeenByOthers, PreviewWorld, AccountLevel, Hint, Footer, Body, TitleBar or the old *Tab names can appear.
- **Sizes:** every target is 44 points or larger (the smallest are 44 x 44 tabs and Front/Side/Back). All text is 14 points or larger, with card lines TextScaled 14-16 at 56 tall. Nothing is in the top band. Close top is at content y 10.
- **What changes:**
  - only Theme rows;
  - the mode choice in Controllers.Wardrobe and Controllers.WardrobeLayout;
  - one pure helper in Shared.WardrobeRules;
  - its call sites in Controllers.WardrobeStage;
  - the checks.
  No remote, data, save or ScreenGui change.

## 9. Build list for A (luau-scripter)

1. **Theme.luau** (Theme.Wardrobe.Layout):
   - `PhoneMode = "PhoneSide"`;
   - `Free.PhoneSide`;
   - the `PhoneSide` tables in section 3;
   - the two new Elements entries (HeaderFill, HeaderLine);
   - Theme.Wardrobe.Shots.Wide `PhoneSide = { Yaw = 20 }`.
2. **Shared.WardrobeRules:**
   - `FreeRect(mode, ...)`: mode "PhoneSide" uses `Layout.Free.PhoneSide` and no ListShare. It returns `Phone = true, Detail = false, Side = true` (a new optional Rect field).
   - New `WardrobeRules.ShotRow(row, free)` returns the row with `row.PhoneSide` merged when `free.Side`.
   - `ValidateRows`:
     - `PhoneMode` is "Sheet" or "PhoneSide";
     - `Free.PhoneSide` exists;
     - every `Shots.*.PhoneSide` key is one of Yaw, Pitch, Fov, Margin, Fill, PhoneBox.
3. **Controllers.WardrobeLayout:**
   - `Enter` keeps PhoneSide properties too (add it to the key list).
   - `Apply` accepts mode "PhoneSide" (keys { "PhoneSide" }) and sets the Layout attribute "PhoneSide" with the Sheet attribute nil.
4. **Controllers.WardrobeStage:** route each Shots row through `WardrobeRules.ShotRow(row, free)` before `BoxFor` and `SolveShot`.
5. **Controllers.Wardrobe:**
   - `WatchPhone`: `mode = if isPhone then (ROOM.Layout.PhoneMode or SHEET) else SIDE`.
   - `renderTray`: pill mode when Sheet Expanded or PhoneSide. In PhoneSide the pill text is `Copy.WearAll` with the wearable count.
   - `renderStageControls`: the match switch is allowed in PhoneSide.
   - `setSheet` and the stage tap already do nothing outside Sheet; keep it so.
   - `Debug().sheet` is nil in PhoneSide.
6. **ui/99 room block:** section 11.
7. **WardrobeProbe C133 Phone mark and WardrobeHarness fixtures:** section 12.
8. **Reviewer check:** `git diff` of Theme.luau touches no `Side =` table and no Shots row other than the added `PhoneSide` field.

## 10. Direction B: "Rail and shelf" (mode name `PhoneRail`), the differences from A

- **Shelf:** the same as A's column, except row 1: MatchLookToggle 220 x 44 (shelf x 8..228; a StageControls child at AnchorPoint (0,0), Position (1,-400,0,10)), the Wear all pill 104 x 44 (shelf x 234..338), then Close.
- **Rail** (content x 8..64):
  - Groups as a vertical list at (8, 8), 56 x 168: tabs 56 x 52, icon on top and the 14 point name below, 6 apart.
  - Front/Side/Back 44 round at (14, 184), (14, 234) and (14, 284).
- **Free rect:** `Free.PhoneRail = { Left = 72, Top = 8, Right = 416, Bottom = 8 }`, which is 284 x 316 at 772 and 356 x 316 at 844. Measured:
  - Full 176 and Cape 186 at both widths;
  - Fx 124 (772) and 155 (844);
  - Frame rows 19.0 and 22.6;
  - Wide fits.
  - Trail: at 772 LapPhone misses its 6% margin by about 2.5 points (fits false), so it needs `Shots.Trail.PhoneRail = { Margin = 0.03 }` (to verify in build). At 844 it fits.
- **New WardrobeLayout primitive `ContentAt = { At, Offset }`:** it places an element at a content point whatever its parent, which the rail tabs need because Groups is a child of WardrobeList. The offset is computed from the parent's measured position at Apply. ui/99 replays the same code.
- **Code:**
  - the match switch hides while `WardrobeOffer` shows, because in the shelf it would sit on the offer's BackButton;
  - Groups' UIListLayout is set Vertical by row;
  - each tab's Icon and Label get rows.
- **Cover** is about 56%. Bottom-heavy share is about 39%.

## 11. ui/99-mobile-check room block: new and changed checks

These checks run on the configured `PhoneMode` at 772 x 332 and 844 x 332. The camera viewport is 844 x 390, with the origin at (36, 58) or (0, 58). Samples are as today: 4 cards, item text and the TurnHint hidden at rest. Each check has a control that must fail, and the verdict's `controlFailed` needs every control.

| Id | Check (pass) | A measured / estimated | Control that must fail |
|---|---|---|---|
| R1 Bottom-heavy | drawn raster cells with y ≥ 0.6H are no more than 50% of all drawn cells | about 46% (Look), 42% otherwise | today's Sheet Collapsed (about 92%) and Sheet Expanded (about 63%) |
| R2 Stage height | free rect H ≥ 0.75 x content H | 264 / 332 = 79.5% | Sheet Collapsed 196 (59%) |
| R3 You are big | in the Skin (Full) and Cape (Back) shots, the projected clone height, feet (0,1,0) to head top (0,7.15,0), is 150 points or more | 156 / 157 | Sheet Collapsed 124 / 125 |
| R4 Shots fit | every shown chip's shot (through `ShotRow`) fits its free rect, all 8 corners inside less Margin; Frame rows ≥ MinRowPx 14 (the existing `shots()` on the PhoneMode rect) | all fit with the Wide row; rows 22.2 / 24.4 | the same rect with `Shots.Wide.PhoneSide` removed: Aura fails |
| R5 Cards read | the CardGrid cell is at least the Side cell width (189), so the count of cosmetic names wider than 0.62 x cell at 14 points is no more than the Side layout's count (2) | 189, 2 names | Sheet Collapsed 134, 15 names |
| R6 No header pieces | WardrobeList.Header, HeaderFill and HeaderLine are not drawn in any phone layout (Sheet included) | none drawn | the PhoneMode rows with the HeaderFill and HeaderLine rows undone (both drawn) |
| R7 Close | CloseButton inside the content, top ≥ 4, right edge within 24 of the content's right edge, at least 44 x 44, and at least 8 from every other shown button | (W-62..W-16, 10..54), 50 from the pill | Close moved to the top band (y -20): fails |
| R8 Thumb corner | MainButton centre, and GemButton and RobuxButton centres on the offer, have x > W-180 and y > H-180 (existing) | (W-114, 297) | as today's control |
| R9 Sizes | buttons at least 44 x 44, text at least 14 points, nothing outside the content (existing) | pass | existing |
| R10 Offer | WardrobeOffer's footprint equals WardrobeList's in the PhoneMode (within 1); Chips inside and clear of PriceRow (existing chipFaults); Gem and Robux 196 x 56 | pass | the existing chip control (Chips rows undone) |

- **Total cover** becomes information in the phone mode: report it, but do not judge it. The 40% cover and 55% free-stage budgets stay as the Sheet (rollback) run's budgets, and that run is still reported.
- **The desktop run stays as it is today.**
- **The verdict** saved on `ServerStorage.VoxelTest.WardrobeUi99` adds the fields `mode`, `bottomShare`, `stageHeightShare`, `cloneFull`, `cloneBack`, `cardCell`, `wrappingNames` and `headerPieces` per width.

## 12. C133 and harness changes

- **WardrobeProbe C133 Phone mark** (around line 1401), with `UIKit._SetPhone(true)`:
  - `layout == ROOM.Layout.PhoneMode`;
  - the Sheet attribute is nil;
  - WardrobeList's absolute height equals the content height minus 8;
  - Handle is not visible;
  - `_Act("Handle")` and `_Act("Stage")` change neither the Sheet attribute nor the camera;
  - touch is off and the touch buttons are hidden;
  - the TouchOn control stays as it is.
  - With `PhoneMode = "Sheet"`, today's assertions run unchanged.
- **WardrobeHarness fixtures:**
  - Phone844 and Phone772 take `Mode = ROOM.Layout.PhoneMode`. With PhoneSide, the SHEETS loop runs once ("Collapsed" ignored), as for Side at line 355.
  - Keep one `Phone772Sheet` fixture so the rollback path's Expanded and Follow marks (line 458) still run.

## 13. Open questions for Aiden

1. **Frame on a phone (both directions).** The easel fills the stage and your clone is out of shot, which is the current phone push-in. The rows read at 22 points (A) or 19 points (B). Keep it, or widen the shot so the podium edge shows at the cost of smaller rows (still 14 or more)? Working default: keep.
2. **Card count.** A and B show 4 cards at a time. A shorter card (48 tall) would show 6, but the template's rarity line would drop under 14 points. Working default: 4 cards at 56 tall.

## Files

- Board: `T-Interactive/games/voxelwars/reports/v1/ph2-locker-board/index.html`, with its renders and copies in `img/`, each under 300 KB.
- Renderer: `render/phone.py` (Blender 5.1, Eevee). It reuses `../wardrobe-board/render/stage.py` read-only.
- Cameras: `render/cams.json` (SolveShot in Studio).
- Overlays: `render/overlays.json`.
- Page generator: `render/board.py` + `render/board.css`.
- README: `ph2-locker-board/README.md`.
- The locked dressing-room board folder was not written: git shows no change under `reports/v1/wardrobe-board/`.

## Game Master amendments (2026-11-22, after luau-reviewer-ph2-a.md VERDICT: PASS)

These win over sections 1 and 3 where they differ; look mode should not flag them.

- **StageControls.CloseButton PhoneSide:** Position (1,-16,0,4), not (1,-16,0,10). At y 10 Close sits 4 px above the chip row and fails R7's 8 px rule; y 4 gives 10 px and equals today's phone Close top.
- **WardrobeList.CardGrid PhoneSide:** Position (0,4,0,100), Size (1,-8,0,126), not (0,8,0,104) / (1,-16,0,118). The grid's saved 4 px UIPadding is inside the frame, so these rows give exactly section 1's 189 x 56 cards at column (8..392, 104..222).
- **WardrobeOffer.BackButton:** keeps its saved (8,8); section 3 has no row for it.
- **Open questions 1 and 2:** the working defaults (Frame push-in kept; 56-tall cards, 4 in view).
