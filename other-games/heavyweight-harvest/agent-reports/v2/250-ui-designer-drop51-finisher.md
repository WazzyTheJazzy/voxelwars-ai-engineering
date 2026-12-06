=== UI REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 step 4b, the UI finisher (fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/250-ui-designer-drop51-finisher.md (filed verbatim by the Game Master from the hand-back)
Architecture: reports/v2/239-roblox-architect-drop51-delta.md (4.9, 6.7), reports/v2/243b-experience-handoff-drop51.md with 243's ISSUES, architecture-v2-drop5.md (UI Brief, Mobile Checklist), reports 228/228b (palette and rules), buglist.md for the sweep texts
Reviewer verdict seen: none for 5.1 yet (the last one filed is 245, NEEDS FIXES; two reviews are reading now). This pass runs beside them by the Game Master's instruction and writes no script, data, remote or world part. The only objects outside StarterGui it touched are two labels on the race boards (visual size and position).

UI DESIGNED: 58 existing elements modified (+ the Cheer glyph rebuilt: 17 GuiObjects replace 9). Nothing renamed, re-parented or deleted among the GuiObjects the code looks up; 0 new Visible/Enabled changes; 0 TextBoxes; nothing saved or published.

THE GAME MASTER'S LIST, ONE LINE EACH
- 243 #4 tile names (live today): FIXED, 5 of 5 tiles (chunk 01).
- 243 #9 punch card at four: IMPROVED (hole 28.8 -> 33.3 px at 844x390) with one attribute on the card (chunk 04). Used Punch.Size4 instead of Holes/Title/Line attributes: the whole card grows with its proportions, so every title and line still fits.
- 239 #94 name tags: FIXED, verified in a play client in this build (below).
- 239 #87 "one word on the restock chip": NO CHANGE. The chip is not a restock chip: it is HudGui.RoundMarker (the weigh-off round marker); no word fits its pill (issue #2).
- 239 #88 the evening chip's reason line: NEEDS CODE; I did not build an unwired element. The words already exist (issue #1).
- Sweep: #44 podium plates NOT FIXABLE by UI properties (issue #3). #48 signposts and Records Board: ALREADY FIXED, measured. #7 and #8: ALREADY FIXED, measured and seen (BANNER_FROM_X is a script constant, not a property, and it is already -0.5, WeighIn line 94). #9 FIXED (chunk 02). #10 FIXED (chunks 02 and 05). #26 FIXED at 844x390 and 667x375 (chunk 03). #62 FIXED (chunk 02; the note was already 32 px, its box is now 32 px).
- 243 #10 Cheer glyph: REDRAWN (chunk 06), seen at 1x and 4x in a play client.
- Extra, same class: 228 #7 (the bubble's word boxes were 13.9 px for 14 px text at 844x390; chunk 07) and 360-pt phones' clipped tab words "Seed/Treat/Seaso" and "10,00" (chunk 05).
- Buglist closures I can vouch for: #7, #8, #48, #62 (text part) were already fixed in the tree; #94 FIXED; #9, #10, #26, #62 fixed by this pass.

THEME:
- Source: established theme (repeat pass; Drop 5/5.1 direction B "Country Games", the experience-designer's kit). No colour or font of an existing element was changed.
- Palette: ink RGB(74,46,26), brown RGB(110,69,39), cream RGB(243,227,195), card RGB(251,243,223), paper RGB(255,243,220), red RGB(200,71,58), leaf RGB(92,154,60), gold RGB(242,194,48), glow RGB(255,214,90) (the new glove fill), pull RGB(208,69,58), kite sky RGB(111,183,230)
- Fonts: Luckiest Guy (titles, button words), Nunito Heavy/ExtraBold/Bold (body)   Corners: buttons 10-12 px, panels 8-16 px   Stroke: 1.5-3 px ink (the new glyph: 1.5 px, Border mode, Round joins)
- Animation: none by me (ButtonFeel owns press feedback; the brief allows no script Source, so no UIAnimations)   Polish pass: incremental (finisher)

ELEMENT MAP:
- HudGui (Enabled true, DisplayOrder 10, buttons 4): all POLISHED, byte-identical to before (snapshot digest). RoundMarker examined for #87, no change.
- ActionGui (true, 20, buttons 16): Bubble.Buttons word labels x12 NEWLY POLISHED (box height); CheerButton.Glyph NEWLY POLISHED (redrawn; the button stays Visible false); the rest POLISHED.
- MomentGui (true, 40, buttons 2): WeighIn.SkipHint NEWLY POLISHED (padding); RibbonBanner and CardBanner POLISHED (verified, no change).
- StallGui (true, 30, buttons 2): POLISHED, byte-identical.
- SatchelGui (true, 30, buttons 13): Index RowTemplate and Header NEWLY POLISHED; GiftPage Tile1..7 Day and Amount labels NEWLY POLISHED; Tabs labels (Seeds, Index, Treats, Season) NEWLY POLISHED; the rest POLISHED.
- SeasonGui (true, 30, buttons 7): POLISHED, byte-identical.
- GameGui (Enabled false, 25, buttons 9): POLISHED, byte-identical (the hidden 5.1 pull and kite pieces seen in rigs, no change).
- CardGui (Enabled false, 35, buttons 6): Panel.Games tile labels x6 NEWLY POLISHED; Punch NEWLY POLISHED (attributes).
- Workspace.Map.FestivalField: WeekRaceBoard and PrizeRaceBoard RaceGui.Sub NEWLY POLISHED.
- Runtime-created UI: none (script_grep for Instance.new of ScreenGui, Frame, TextLabel, TextButton, ImageButton: 0 hits).

MODIFICATIONS:
- Colours: 0 existing (the new glyph uses glow RGB(255,214,90)); Fonts 0; UICorners +6 net (15 new in the glyph, 9 old removed; total 601); UIStrokes +8 net (15 new, 7 old removed; total 472); UIGradients +0 (21); UIPaddings +0 (1 value changed; 11); UISizeConstraints +0 (73); UITextSizeConstraints +0 (236, every TextScaled label clamped at 14 or more); Offset-to-Scale 0.
- Layout values changed on existing elements: 58 instances, 111 property differences (list below); attributes added: Punch Size3, Size4.
- UIAnimations created/updated: 0   Check passes: 3 (tile names, then the sweep, then the glyph/tabs round; the last run is clean at both contract phones)   Already polished, skipped: 1,197 of the 1,255 GuiObjects that were in StarterGui.

CHANGES, BEFORE -> AFTER (each read back; replay files are in ui/)
01 Fair Card tiles, 243 #4 (live today):
- CardGui.Panel.Games.Tile_guess, Tile_ducks, Tile_regatta, Tile_pull, Tile_kite NameLabel: Position {0.5,0},{0.285,0} -> {0.5,0},{0.28,0}; Size {0.92,0},{0.145,0} -> {0.92,0},{0.155,0}. Label height at 667x375 27.4 -> 29.3 px: "Guess the Weight" drew only its first line (bounds 72x14, TextFits false on 4 of 5) and now draws both (72x28, 5 of 5 fit); 844x390 30.9 -> 33.1; 640x360 26.2 -> 28.0; 1920x1080 43.7 -> 46.7. StatusLabel still starts at 0.44 (name ends 0.435, gap 0.9-1.1 px at the phones). 568x320 is 0.2 px short (below the contract).
- Tile_ducks.StatusLabel Size {0.92,0},{0.075,0} -> {0.92,0},{0.08,0} ("1 of 5 found": 13.6 -> 14.5 px at 640x360).
02 Sweep:
- #9 MomentGui.WeighIn.SkipHint UIPadding top and bottom (0,6) -> (0,3): text area 11.7 -> 17.7 px at 667x375 (TextFits false -> true), 18 -> 24 at 844x390 (text stays at its 18 px maximum, nothing moves on large phones), 10.7 -> 16.7 at 640x360, 8.2 -> 14.2 at 568x320.
- #10 SatchelGui.Satchel.Pages.GiftPage.Tiles.Tile1..7 DayLabel Size {0.94,0},{0.14035,0} -> {0.94,0},{0.16,0}: 14.0 -> 16.0 px at 844x390 (TextFits false -> true), 14.2 -> 16.2 at 667x375, 13.5 -> 15.4 at 640x360.
- #62 Workspace.Map.FestivalField.WeekRaceBoard and PrizeRaceBoard RaceFace.RaceGui.Sub: Position Y 0.18095 -> 0.17857, Size Y 0.07143 -> 0.07619 (the 32 px note's box 30 -> 32 px, canvas rows 76-106 -> 75-107 of 420). "Boosts and passes count in the weekly race" is 496 of 560 px on one line (0.53 studs).
03 Index name column, #26 (59b's option b, re-measured on clones first):
- SatchelGui.Satchel.Pages.IndexPage.Rows.RowTemplate: NameLabel and BonusLabel Size X 0.1972 -> 0.2116; Card_plain/frosted/golden/moonlit/jack Position X 0.22124/0.37611/0.53097/0.68584/0.84071 -> 0.2356/0.3905/0.5454/0.7002/0.8551 and Size X 0.14602 -> 0.143; every card's LbsLabel and NotYet Size X 0.96 -> 0.98; IndexPage.Header Position X 0.22785 -> 0.24184 (the column titles follow the cards; they line up in the capture).
- Name column 83.4 -> 89.5 px at 844x390, 84.8 -> 91.0 at 667x375 (80.9 -> 86.8 at 640x360). "Peanut Pumpkin" is 88 px at 14 px: it ended "Peanut Pump..." at both phones and is whole now. "12,345 lbs" (57 px) still fits (label 59.2 / 60.3 / 57.5 px). The real bonus line "Fill row: +150,000 coins" takes two lines and fits.
04 Punch card at four, 243 #9: CardGui.Punch attributes Size3 {0.4,0},{0.27,0} (today's value) and Size4 {0.44,0},{0.33,0}. FairCard.applyHoleLayout applies Size<Card.Holes> under CardGui; seen in the play client: PlayerGui.CardGui.Punch.Size = {0.44,0},{0.33,0}. Four holes 28.8 -> 33.3 px at 844x390 (card 285x84 -> 330x97), 26.9 -> 29.6 at 667x375 (267x78 -> 293x86), 25.8 -> 28.4 at 640x360, 36.3 on desktop (already at the card's 360x106 maximum). Titles "Punch! 3 of 4", "Punch! 4 of 4", "Full card!" and eight lines (five game names, "+3 Lumina seeds", "+2,500 coins", "+1 Atlantic Giant") all fit. A dark server (Holes 3) never moves.
05 Satchel tabs and gift amounts (360-pt phones):
- Tabs.SeedsTab, IndexTab, TreatsTab, SeasonTab Label Size X 0.60 -> 0.64, 0.58333 -> 0.625, 0.62963 -> 0.66667, 0.64286 -> 0.67857 (each now runs to the tab's right edge, left-aligned text so nothing moves on larger phones). At 640x360 the words lost their last letter ("Seed", "Treat", "Seaso"); capture 09 shows before and after.
- GiftPage Tile1..7 AmountLabel Size X 0.94 -> 1.0 ("10,000" lost its last zero at 640x360; 47.8 -> 50.8 px).
06 Cheer glyph, 243 #10: CheerButton.Glyph children replaced. Before: two cream mittens (11 x 22 px at 53 px) with red cuffs, a thumb bump and three sparks: two white shapes. After: two raised yellow gloves, each a palm, three fingers of three lengths, an outer thumb and a red cuff, 1.5 px ink outlines, the three gold sparks above. Names kept: HandLeft, HandRight (now transparent holders; each holds Palm, Finger1..3, Thumb, Cuff), Spark1..3. Tried first and dropped: thumbs-in (reads as praying hands) and the roof shape (reads as a tent). The fingers read at 53 px (captures 05, 08, 12). The code reads only the Disc (the press cooldown's dim), which is untouched.
07 Bubble word boxes, 228 #7: Label Size Y 0.1829/0.19 -> 0.195 on Plant, Water, Boost, Weigh, NewPlot, Treat, Stall, FindSeeds, Face, Prop, Look, Cheer: 13.9 -> 14.8 px at 844x390 (TextFits false -> true), 14.2 -> 15.2 at 667x375, 13.4 -> 14.2 at 640x360. The box top (0.805) stays clear of the disc (ends 0.7317).

MOBILE SAFETY:
- Major elements Scale-sized: yes (two documented Offset exceptions, both hidden 5.1 pieces from 243: GameGui.Slider 64 px column and Slider.Cue 104 px)
- Min effective text size: 14   TextScaled elements clamped to 14: 236 of 236 (310 text objects; fixed text 14 or more)
- Min interactive height at 375 pt: 44 px   UISizeConstraint 44x44 on 51 of 59 buttons (the other 8 fill their parent or a grid: TagHello.Button 44x44, HelloFloat.Button 128x44, FacePicker Face1..6 65x67, measured)
- Touch targets all >= 44: yes   Device emulation: not available through the MCP; the check is arithmetic on rigs (CoreGui for numbers, the play client's PlayerGui for pictures).
- The phone check (ui/v2-d51-250-98-phone-check.luau, 129 visible labels with the worst real words): 844x390 and 667x375: 0 misfits. 640x360: 2 ("Peanut Pumpkin" 86.8 of 88 px; the Index header's sample word "Harvest Festival", whose real word is "Festival"). 568x320 (below the contract): 106 misfits; I did not chase them.
- Seen (play client rigs at true pixel size, 1651x1153 window): the Fair Card tiles, Index, Gift, WeighIn banners and SkipHint, the punch card at four, the bubble with Ride, Look and Cheer, the HUD row, the pull round and the kite round at 844x390 and 667x375, the tabs at 640x360. 12 captures: reports/v2/250-captures/. NOT seen by any eye: the 3D world (it draws white here, display hold): podium plates, signposts, Records Board, race boards, name tags, the gate rail; and the live HUD's own row layout (the rigs use the template positions).

KID SAFETY:
- Free-text TextBoxes found: 0 (6,372 instances in StarterGui, Assets.Ui and the 83 world GUIs): none created, none styled to invite typing
- Gambling look (reels, wheels, roulette, flashing jackpot): none in anything I touched (the glyph is hands and sparks; the pull's dial was judged in 243)
- Purchase nudges (fake timers, "last chance", pre-ticked upsell, hidden close): none; I touched no purchase screen (only the Treats tab's word box widened)
- Purchase buttons honest (price visible, says what you get, looks like a purchase): not touched
- Theme keeps the Minimal label reachable (no fear-driven or casino aesthetics): yes

ISSUES:
#1 [LOW]: #88 the evening chip's reason line needs code
Location: HudGui.EventChip (172 x 44 px at 844x390); Client.FairEvents.renderChip (writes only NameLabel and TimeLabel)
Expected: a short reason on the chip   Actual: name and countdown only. The words exist: Content.Copy.EventLook = "More {look} pumpkins" (the Season page and the loading card use it) and each FairEvents row has lookId
Impact: a new player cannot tell what an evening does
Fix: luau-scripter — in renderChip write ClientState.copy("EventLook", { look = ClientState.lookName(event.lookId) }) to a new label and show it; experience-designer — build that label first, as a hanging tag under the chip (the RoundMarker.Caption pattern: Cord, Shadow, Face, CaptionLabel, PopScale; the marker's tag is 153 x 29 px for "Weigh-off in 4:52"; a 172 x 29 px tag holds "More golden pumpkins", about 140 px at 14 px; "More Jack-o'-Lantern pumpkins" needs two lines, 172 x 44). I did not build it: it would be an unwired element in a live HUD unit that Hud fades piece by piece, and it is Tier L. About 10 minutes once the code half is agreed.
#2 [LOW]: #87's chip is the weigh-off round marker, and no word fits it
Location: HudGui.RoundMarker (98 x 44 px at 844x390: a 30 px Bell or Entry icon and five Lanterns 53 x 13 px) and its caption tag
Expected: a word on a restock chip   Actual: there is no restock chip in HudGui (NextRestockAt is read by Stall and SeedCart only). Report 171's "5-slot chip with a seed-sack icon" lit 1, 2, 3 slots over 8 minutes and sat beside "Weigh-off in 4:52": the marker's lanterns follow the round, and the 30 px bell reads as a small sack (capture 06). The free strip above the lanterns is 53 px wide and "Weigh-off" is about 64 px at 14 px; the caption tag "Weigh-off in m:ss" already names it whenever the marker shows with no panel open (Hud header, Drop 4 clarity fix 1)
Impact: a new player may still not link the lanterns to the weigh-off
Fix: architect or Game Master — choose: (a) accept, the caption carries it; (b) luau-scripter keeps the caption on for a newcomer's first appearances (the Contest.MarkerCaptionEntries rule exists; raise it); (c) a clearer bell picture (a new asset; Aiden's spending gate if bought). I changed nothing.
#3 [LOW]: #44 the podium plates cannot be read from the weigh-in camera
Location: Workspace.Map.Hub.Podium.Plate1..3 PlateGui (80 px a stud: names 46 px = 0.575 studs, weights 38 px = 0.475, GrowerMark 32 px, 22 px on Plate3 = 0.275 studs)
Expected: 14 px at 844x390   Actual: from WeighCameraMark (19,14,0) the plates stand 31-38 studs away: names 4.3-5.1 px, weights 3.5-4.2 px. From the ViewMark (37,1.1,-19), 8-10 studs: names 16-20 px, weights 13-16 px (legible). The GrowerMark labels are already on the plates (hidden until written)
Impact: the weigh-in shot's podium text is unreadable on a phone; legible when the player stands at the ViewMark
Fix: world-builder or architect — a closer or higher weigh-in pose, or plates about 3x taller; no text property can do it (a name already fills its 552 px box).
#4 [LOW]: an orphan word on the tiles' status lines at 667x375
Location: CardGui.Panel.Games.Tile_regatta, Tile_pull, Tile_kite StatusLabel ("Punched · 41.2 s", "Punched · 150 ft", "Punched · 535 ft": 87-89 px at 14 px in an 85.2 px label)
Expected: one line   Actual: "Punched · 41.2" then "s", "Punched · 150" then "ft" (capture 01). At 0.98 width it would fit but touch the tile's border, so I left it
Impact: cosmetic
Fix: luau-scripter or Game Master — shorter copy (a Punched tick, then "41.2 s"), or accept.
#5 [LOW]: Leave touches the bag button's seed badge during a round
Location: GameGui.LeaveButton (x 736-789, y 62-115 at 844x390) and HudGui.BagButton (x 724-781, y 116-173; its badge hangs 8 px up and left)
Expected: clear   Actual: 1 px apart (4 px at 667x375); the badge's corner sits under Leave by about 7 x 8 px (capture 10). Both stay 44 px or more and Leave wins the tap
Impact: crowded corner
Fix: luau-scripter — Hud: nudge the bag down 8 px or hide it while a round shows; or accept.
#6 [LOW]: the punch card at four starts with 40 px on screen on a notch phone
Location: CardGui.Punch FromPosition {-0.45,0} with Size4 {0.44,0},{0.33,0}
Expected: hidden before its slide-in   Actual: its right edge starts at -7.5 px in the safe area, 39.5 px on screen at 844x390 (47 px inset); the old card started 5 px off-screen. The first frame of the 0.35 s slide shows 40 px at the edge, then it moves; not a flash
Impact: negligible
Fix: ui-designer — FromPosition X -0.52 hides it; it is also the dark servers' start, so I left it. Say if you want it.
#7 [LOW]: 360-pt phones (640x360, 720x360, 800x360) still end "Peanut Pump..." in the Index
Location: Index name column 86.8 px, the word needs 88
Expected: whole   Actual: 1.2 px short; the cards' weight labels have no more room to give
Impact: outside the contract
Fix: Game Master — accept, or a shorter display name (copy).

VERIFICATION:
- #94 (name tags), checked in this build in a play client (the 3D view draws white, so I read hooks and projected rects, not pixels). I stood 3.6 studs from Fern (Say hello target "fern", dock Right); Mabel's tag is 16 studs behind. At the normal view their 150x62 tag rects do not meet and nothing steps aside. With the camera's field of view at 120 (a phone's scale on this 1,153 px window) the raw rects overlap (Fern x 853-1003, y 491-553; Mabel x 836-986, y 455-517): within 1.0 s Mabel's tag is Enabled false with TagAside true while Fern's stays on; restoring the view brings Mabel back within 1.5 s. Earlier rendered proof: report 205c item 8b (162 frames meeting, all aside but one 16 ms frame, captures 4 and 6). Theo was 170 studs away on his route, so the three-person group was not recreated. VERDICT: #94 FIXED. The test moved the camera's FOV and walked the character; both restored.
- Script-managed elements: SkipHint, banners, the bubble, Satchel rows, FairCard; Visible/Enabled/Text/BackgroundTransparency untouched: yes (snapshot diff: 6,350 instances before, 6,372 after; 71 changed instances, 0 differences in Visible, Active, Text, ZIndex, LayoutOrder, AnchorPoint, ClipsDescendants, Image, Enabled, DisplayOrder outside the rebuilt Cheer glyph; 4 removed and 22 added instances, all inside that glyph); no animation on load: yes
- Digests of unchanged ScreenGuis, before and after: HudGui 3339915560, StallGui 529465171, SeasonGui 3473995598, GameGui 3927800867: identical. Changed: ActionGui, MomentGui, SatchelGui, CardGui. The only root outside StarterGui that differs: the two RaceGuis.
- Baseline diff (ClassName, Visible, Active, Text, Enabled and the rest above) empty: yes   Baseline attribute removed: yes (no attribute was written; the snapshot lived in memory and is cleared: _G designer entries left: none)
- No invisible text: yes   No low contrast: yes (no text colour or backdrop changed)   No default fonts: yes   No Offset on major elements: yes (the two hidden exceptions above)
- UIAnimations: 0 scripts; no remotes, no requires, no script Source written: yes
- Console clean after edits: yes (only the engine's UIBlox FoundationProvider warnings and PlayerData's Memory line)   Play session: two solo sessions (about 12 and 3 minutes) under DevPlayLock "ui-designer-250 2026-10-26T07:40:55Z" and "...T07:57:47Z"; I stopped both, cleared the lock each time (it reads nil now), and Studio is in Edit.
- No duplicate modifiers: yes   Screen capture: taken (12, play client; the 3D view is white, the GUI draws)
- Rollback proven: ui/v2-d51-250-97-rollback.luau, dry-run on a clone of the four ScreenGuis and the two boards: 2,264 instances compared with the pre-change snapshot, 0 mismatches.
- Engine fact re-met: the Cheer button's glyph needs no UIScale, and I added no UIScale anywhere (each GuiObject applies only its first).
- Scratch: CoreGui.ZZ_UI250Rig, ReplicatedStorage.ZZ_UI250Dry and every PlayerGui rig are gone; _G.UI250* cleared.

FILES (all new, uncommitted; nothing tracked changed)
- T-Interactive/games/giant-pumpkin/ui/: v2-d51-250-00-snapshot-kit, 01-tile-names, 02-sweep-small-fixes, 03-index-name-column, 04-punch-card-four, 05-satchel-tabs-gift-amounts, 06-cheer-glyph, 07-bubble-label-height, 97-rollback, 98-phone-check, 99-clear (.luau; each write file starts with the place guard and is idempotent; replay order 00, 01-07, 98, 99).
- T-Interactive/games/giant-pumpkin/reports/v2/250-captures/ (12 jpg).

FOR THE PLAYTESTER AND REVIEWERS
- Paths that differ from 243b section 1: CheerButton.Glyph.HandLeft and HandRight are now transparent holders (no UICorner or UIStroke of their own) with children Palm, Finger1..3, Thumb, Cuff; Spark1..3 unchanged in name. CardGui.Punch carries the attributes Size3 and Size4. No script reads any of these.
- Live today after the next publish (shipped screens): tile names, SkipHint, Gift page, Index, tabs, bubble word boxes, the two race boards' notes. 5.1 only: the punch card's larger four-hole size (Holes 4 servers), the Cheer glyph.

WAITING ON AIDEN:
- None

ROLLBACK:
- Run T-Interactive/games/giant-pumpkin/ui/v2-d51-250-97-rollback.luau through execute_luau (Edit). It puts back every value above and rebuilds the Cheer glyph as 243 built it. It does not touch the 5.1 build's own undo (ui/v2-d51-97-rollback.luau). Nothing was saved or published.

READY FOR REVIEW

GAME MASTER (2026-10-26): verified in Studio: the five tiles' NameLabel at {0.5,0},{0.28,0} / {0.92,0},{0.155,0}; Punch at its shipped Size with Size3 and Size4 attributes; the Cheer glyph rebuilt (HandLeft, HandRight, Spark1..3); every 5.1 piece still Visible false; 0 TextBox; no scratch rig; no ServerStorage attribute. Rulings: #1 (#88 needs code) and #3 (#44 the podium plates, world) to the next polish drop; #2 accept (a), the caption carries it; #4, #5, #6 and #7 accepted.
