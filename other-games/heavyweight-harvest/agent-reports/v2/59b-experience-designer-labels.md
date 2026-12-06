<!-- Drop 2 (2026-10-13): experience-designer, a short build pass re-laying two label boxes (finisher 59 #1/#2); filed verbatim by
     the Game Master from its handback. LOW #1-#2 accepted, #3 to the buglist (#25). -->
=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 2, a short build pass (Mode build): two label boxes that clip their Drop 2 copy
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697. This is the LIVE game's place: Edit only, no play session, nothing saved or published)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/59b-experience-designer-labels.md (returned here only; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (A12 #19, C4). Findings: reports/v2/59-ui-designer-drop2.md ISSUES #1 and #2, captures 05 and 06
Mode: build
(Mode extras: Place guard given. Board, Spec, Portraits and Handoff out were not given. This is a fix pass inside the approved Drop 2 build, like sizing micro-run 19, so no handoff file was written.)

SUMMARY: Both Drop 2 lines now read whole, and the Content copy is unchanged.
- Index: every row shows its whole reward: one name line, then "Fill row: +3,750 coins" on two lines at 14-15 px. This holds at 844x390, 667x375 and 1920x1080, for all seven crops and for "Complete".
- Stall: the header now has two rows. "Fresh seeds coming" sits on one line (15 / 14 / 21 px) above the cart road. The cart still runs from the road's start to the bag, and its road is longer than before (131 px at 667x375, was 69). No code changed.
- What it costs: at 667x375 "Peanut Pumpkin" now ends "Peanut Pump..." (ISSUE #1); before this pass it wrapped onto two lines there. The cart and bag are about 25% smaller, so two rows fit in the header.

SPEC: none

BUILT:
- ScreenGuis: none new. Edits are inside SatchelGui (panels, CoreUISafeInsets) and StallGui (panels, CoreUISafeInsets)   Elements: 6 edited (14 properties), 0 created, 0 deleted   FX templates: 0   Templates edited: SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate (NameLabel, BonusLabel); StallGui.Stall.CartRoad (CartRoad, NextLabel, Road, StallMark)
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 1 after the write (three candidate rounds ran on rig clones before it). 667x375 issues 1 (ISSUE #1). Nothing is in the top 58 px band; at 844x390 the header sits at device y 124-161 and CartRoad ends at x 644, so nothing reaches the 180x180 jump zone.   Console clean: yes. No line came from this pass; the log holds only lines from earlier sessions (the PlayerData Memory note, Assistant camera resets, the old VirtualInput note, the finisher's rig errors, one ChatWindowConfiguration read).
- What Client.Stall reads (read-only; lines 51, 336-345 and 439-444): fixed scales, not the Road.
  - It finds CartRoad, CartIcon and NextLabel by Name (direct children; ClientState.find is FindFirstChild).
  - It writes NextLabel.Text = Copy.StallNextCart once, at init.
  - Once a second while the stall is open it sets CartIcon.Position = UDim2.fromScale(0.52 + 0.35 * p, 0.62), with p = clamp(1 - (NextRestockAt - serverNow) / Shop.WindowSeconds, 0, 1).
  - No script reads Road or StallMark, or the AbsolutePosition or Size of anything on the road.
  - So the cart's centre always runs from 52% to 87% of CartRoad's width.
- Why the stall layout differs from the suggested one (widen NextLabel, shorten the Road, same row):
  - One line of "Fresh seeds coming" needs 144 px at 14 px. The strip right of the title plate is 196.7 px at 667x375.
  - Beside the label, the road would keep about 16 px of cart travel.
  - With the fixed 0.52/0.35, the cart would also start on top of the text: the stop condition.
  - The two-row layout keeps the fixed numbers valid. CartRoad's box was re-derived so 0.52 lands on the cart's left edge at the road's start (p = 0) and 0.87 lands on the road's end (p = 1).
  - Because the Stall keeps a 1.5659 aspect at every size, this holds everywhere. Measured at five sizes: the cart's left edge at p = 0 is within 0.01 px of the road start, and its centre at p = 1 is within 0.01 px of the road end.
  - CartRoad (invisible, Active false, ZIndex 4) now starts at the panel's left edge, behind the title plate (ZIndex 6), so the road can start 38 px after the title.
- Why the Index layout differs a little from the finisher's suggestion:
  - The column is 3.5% wider: 84.8 px at 667x375, was 81.9. Without that, "+150,000 coins" and "+400,000 coins" (82 px at 14 px) would sit right at the edge of the column there, and "Peanut Pumpkin" would not fit whole at 844x390.
  - The name is bottom-aligned and the bonus top-aligned, so the three lines read as one block centred on the rarity bar.
  - SplitWord truncation gives "Peanut Pump..." where AtEnd gave "Peanut..." (both captured).
- Every property changed, before -> after (UDim2 as {xScale, xOffset, yScale, yOffset}):
  - RowTemplate.NameLabel.Position {0.024336, 0, 0.066667, 0} -> {0.0175, 0, 0.06, 0}
  - RowTemplate.NameLabel.Size {0.190265, 0, 0.5, 0} -> {0.1972, 0, 0.32, 0}
  - RowTemplate.NameLabel.TextYAlignment Center -> Bottom
  - RowTemplate.NameLabel.TextTruncate None -> SplitWord
  - RowTemplate.BonusLabel.Position {0.024336, 0, 0.6, 0} -> {0.0175, 0, 0.4, 0}
  - RowTemplate.BonusLabel.Size {0.190265, 0, 0.3, 0} -> {0.1972, 0, 0.56, 0}
  - RowTemplate.BonusLabel.TextYAlignment Center -> Top
  - CartRoad.Position {0.40099, 0, 0.034884, 0} -> {0, 0, 0.1017, 0}
  - CartRoad.Size {0.509901, 0, 0.100775, 0} -> {0.9709, 0, 0.0756, 0}
  - CartRoad.NextLabel.Position {0, 2, 0.5, 1} -> {0.413, 2, -0.7236, 0} (AnchorPoint (0, 0.5) kept; the box is -1.1336 to -0.3135 of CartRoad, above the road row)
  - CartRoad.NextLabel.Size {0.42, 0, 0.615385, 0} -> {0.4097, 0, 0.8201, 0}
  - CartRoad.Road.Position {0.44, 0, 0.62, 0} -> {0.4899, 0, 0.62, 0} (= 0.52 minus half a cart)
  - CartRoad.Road.Size {0.43, 0, 0.153846, 0} -> {0.3801, 0, 0.2, 0} (ends at 0.87; the dashes stay about 3.7 px thick at 667x375)
  - CartRoad.StallMark.Position {0.95, 0, 0.45, 0} -> {0.9001, 0, 0.28, 0} (centred on the cart's right edge at p = 1)
- Unchanged and checked after the write:
  - Every Name, Text ("Lumina", "+3,750 coins", "Next cart" stay as samples), Visible, Image, FontFace (Nunito Heavy, Luckiest Guy), TextColor3 and ZIndex.
  - Every UITextSizeConstraint (14/15, 14/21) and the NextLabel Outline.
  - StallMark Size {0, 0, 1.05, 0}: its ScaleWithParentSize aspect caps it at CartRoad's height.
  - CartIcon: Size, AnchorPoint (0.5, 0.85), pieces, rest X 0.7146.
  - The ten dashes, the RowTemplate's children and its Visible false.
- Measured fits. The rig rebuilt from the changed templates: device frames, the 58 px top inset, the Rows scroll bar showing as in play, the real strings, and carts placed by the script's formula at p = 0 and 1:
  - Index 844x390 (row 452x60, column 86.0 -> 89.1 px):
    - Before: all 7 "Fill row" lines failed (TextFits false; the unit dropped).
    - After: all 8 strings fit. The bonus is 15 px on two lines; names are 15 px ("Peanut Pumpkin" whole at 14 px). Text is 2.9 px from the rarity bar and at least 4.1 px from the first card. The text block runs 7.8-54.0 of 60.
  - Index 667x375 (row 430.2x57.1, column 81.9 -> 84.8 px):
    - Before: all 7 failed.
    - After: every bonus fits at 15 px on two lines. Every name fits except "Peanut Pumpkin" (needs 88 px), which shows "Peanut Pump...". Block 6.7-52.8 of 57.1.
  - Index 1920x1080 (row 613.2x81.4, column 116.7 -> 120.9 px):
    - Before: the 15,000 / 50,000 / 150,000 / 400,000 lines failed.
    - After: all fit at 15 px. 100 / 750 / 3,750 sit on one line, the rest on two.
  - Stall 844x390 (panel 404x258):
    - Before: NextLabel 86.5x16 px, failed ("Fresh" only); cart travel 72.1 px.
    - After: 15 px on one line, fits, ends 6.7 px inside its box.
    - Road x 192.2-341.3; travel 137.3 px; the bag is 7.2 px from the close button; caption glyphs are 3.5 px above the cart; the cart is 1.0 px above the cream body.
  - Stall 667x375 (385.7x246.3):
    - Before: failed ("Fresh"); travel 68.9 px.
    - After: 14 px, fits (9.4 px spare). Travel 131.1 px; the bag is 4.9 px from close; glyphs are 3.5 px above the cart.
  - Stall 1920x1080 (544.9x348):
    - Before: failed ("Fresh seeds"); travel 97.2 px.
    - After: 21 px, fits (3.8 px spare). Travel 185.2 px; the bag is 9.7 px from close.
  - Outside the contract, for information:
    - 800x360 (every 360-pt Android: the panels are height-limited, so all sizes match). The caption fits (2.2 px spare). The Index bonus still drops "coins" for 150,000 and 400,000, and the Peanut ellipsis shows (ISSUE #2).
    - 844x390 with notch and home-bar insets (750x311): only the Peanut ellipsis.
- ui-designer step 8 snippet, run literally:
  - SatchelGui: 14 flags (10 NO BACKDROP OR STROKE, 4 LOW CONTRAST), none on this pass's elements.
  - StallGui: 5 flags (NO BACKDROP OR STROKE), one on CartRoad.NextLabel. That is the known false positive (report 59 #6): the snippet ignores UIStroke outlines and the kit's sibling Face backdrops. It was present before too; no backdrop, stroke or parent changed.
- Files:
  - T-Interactive/games/giant-pumpkin/ui/v2-d2-09-labels.luau: the write chunk. The guard is line 1. It checks all values first, then writes. It is idempotent: a second run reported "already" for all 14 properties.
  - T-Interactive/games/giant-pumpkin/reports/v2/59b-experience-designer-labels-captures/ (7 JPGs, 468 KB):
    - 01, 02 and 05: the stall at 844x390, 667x375 and 1920x1080.
    - 03, 04 and 06: the Index at 844x390, 667x375 and 1920x1080.
    - 07: the Edit viewport after cleanup.
  - Before frames are report 59's captures 05 and 06.
- Temporary rigs:
  - StarterGui.ZZ_LabelsProbe (150 text-width probes) and StarterGui.ZZ_LabelsRig (device frames and clones) were both destroyed.
  - StarterGui now holds only ActionGui, HudGui, MomentGui, SatchelGui and StallGui, with 0 scripts and 0 rig attributes.
  - Every write chunk began with the place guard.
- Rollback (Studio, one execute_luau, Edit): set the 14 "before" values listed above (for example `row.NameLabel.Position = UDim2.new(0.024336, 0, 0.066667, 0)` ... `road.StallMark.Position = UDim2.new(0.95, 0, 0.45, 0)`; enums back to Center/None/Center). The edits live only in the open Studio session (the MCP cannot save); the live place is unchanged until Aiden publishes.

PRINCIPLES CHECK:
- 1 World first: PASS — no panel added; the stall's little road keeps doing its job (the next cart shown as a picture) and now runs about twice as far.
- 2 Show, don't tell: PASS — the cart rolling to the seed bag still carries the meaning; "Fresh seeds coming" only confirms it; every Index row still shows its five crop pictures beside the words.
- 3 Every action answers back: PASS — no action, sound or motion changed (the panels' settle/leave and the cart's once-a-second step are as before).
- 4 One clear goal: PASS — each Index row states its goal in full again ("Fill row: +50,000 coins"), unit included.
- 5 The fair is alive: PASS — the cart moves farther per minute (131 vs 69 px over a window at 667x375), so the stall reads as on its way.
- 6 Players' words: PASS — copy untouched (Content's IndexBonus and StallNextCart); no number on the road (A12 "never a number").
- 7 Phone first: RISK — the bonus and the caption read whole at 14 px or more at 844x390, 667x375 and 1920x1080. "Peanut Pumpkin" ends "Peanut Pump..." at 667x375 (ISSUE #1), and two bonuses lose "coins" on 360-pt Androids outside the contract (ISSUE #2). Nothing sits in the top band or the jump zone.
- 8 Calm, kind and honest: PASS — no purchase surface touched; no countdown or pressure; Treats, prices and close buttons unchanged.
- 9 Test hooks never shape the UI: PASS — every Name and the tree are unchanged, NextLabel and CartIcon are still direct children of CartRoad (ClientState.find), and no attribute or hook changed.

HANDOFF:
- none (build micro-pass: no Handoff out line and no scripted behaviour changed, so 49-experience-handoff-drop2.md was not appended): 6 elements, 0 moments, 0 open questions
- SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate.NameLabel <- Client.Satchel.buildIndex (crop.displayName, unchanged) : one line, bottom-aligned on the bonus; a name too long ends mid-word with "..." | motion none (the satchel's settle/leave, unchanged) | sound none | fx none
- SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate.BonusLabel <- Client.Satchel.renderIndex (Copy.IndexBonus {coins} or Copy.IndexComplete, unchanged) : up to two lines, top-aligned under the name | motion none | sound none | fx none
- StallGui.Stall.CartRoad <- Client.Stall.init, found by Name : the invisible road row whose box carries the cart's fixed travel (0.52 to 0.87 of its width) | motion none (the stall's settle/leave, unchanged) | sound none | fx none
- StallGui.Stall.CartRoad.NextLabel <- Client.Stall.init (Copy.StallNextCart, unchanged) : one line above the road row, starting where CartRoad used to start | motion none | sound none | fx none
- StallGui.Stall.CartRoad.CartIcon <- Client.Stall.onSecond (fromScale(0.52 + 0.35 p, 0.62), unchanged and untouched) : starts with its left edge on the first dash, ends with its centre on the road's end covering half the bag | motion none (one step a second) | sound none | fx none
- StallGui.Stall.CartRoad.Road, StallGui.Stall.CartRoad.StallMark <- none (static; no script reads them) : the dashes and the seed bag at the road's end | motion none | sound none | fx none

ISSUES:
#1 [LOW]: "Peanut Pumpkin" reads "Peanut Pump..." on the Index at 667x375
Location: StarterGui.SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate.NameLabel (clone Row_<peanut id>)
Expected: the whole name.   Actual: it needs 88 px at 14 px and the column has 84.8 px (83.4 px on a notched 844x390 with the home bar, 80.9 px at 800x360). Before this pass it wrapped onto two lines there. A two-line name over a two-line bonus needs 56 px of a 57.1 px row, and any layout that reserves room for it puts every other row's text low, below the rarity bar. The column cannot widen further without moving the cards.
Impact: one late-game row on the smallest phones; the row's five portraits still show the crop; every other name fits at all three sizes.
Fix: architect — choose one: (a) accept; (b) experience-designer — trim the five Index cards from 0.146 to 0.144 of the row and shift them and the Header's Col_* labels 0.010 right, which gives the column 89 px at 667x375 and also fixes ISSUE #2 (re-measure the cards' "lbs" labels first); (c) a shorter Index display name (Game Master copy call).

#2 [LOW]: On 360-pt-tall Android phones (outside the contract) the two largest bonuses lose "coins"
Location: StarterGui.SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate.BonusLabel at 800x360 (640x360 and 720x360 give the same panel)
Expected: "Fill row: +150,000 coins" and "+400,000 coins" whole.   Actual: column 80.9 px; "+150,000 coins" needs 82 px at 14 px, so the line wraps to three lines and the third drops.
Impact: two late-game rows on many Android phones held sideways; the other five rows and "Complete" fit.
Fix: experience-designer — the card trim in ISSUE #1 (b).

#3 [LOW]: The cart's travel lives in two places: fixed scales in Client.Stall and a CartRoad box derived to fit them
Location: StarterGui.StallGui.Stall.CartRoad and StarterPlayer.StarterPlayerScripts.Client.Stall line 51 (ROAD_FROM 0.52, ROAD_SPAN 0.35, ROAD_Y 0.62)
Expected: the travel read from the layout.   Actual: CartRoad now spans from the panel's left edge, behind the title plate, so the fixed 52%-87% lands on the road. The derivation is written in the header of v2-d2-09-labels.luau. Separately, reports/v2/09-experience-handoff.md line 182 still says 0.4 + 0.47p; the code has used 0.52 + 0.35p since buglist #6.
Impact: none for players. Anyone who later moves CartRoad, Road or the cart's size without re-deriving gets a cart that starts off the road, as in buglist #6.
Fix: luau-scripter (optional, later) — compute the cart's start and span from Road's AbsolutePosition and Size (start at Road's left edge plus half an icon, end at Road's right edge, in CartRoad scale). CartRoad could then shrink back to the strip right of the title. Not needed now.

WAITING ON AIDEN:
- None

READY FOR REVIEW