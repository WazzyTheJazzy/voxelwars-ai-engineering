=== EXPERIENCE REPORT ===
Run: voxelwars PH-2b, look pass on the live phone Locker (v752) and a fix spec for its cut-off text
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Read only: 155 scripts at the start and at the end, no writes, no play session, no VW_MobileCheck host or kit left behind.
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-ph2b-look.md (filed by the Game Master from the hand-back; the transcript file held no copy)
Architecture: reports/v1/experience-designer-ph2-locker-board.md (sections 1 and 3, plus the Game Master amendments), architecture-wardrobe.md section 6, reports/v1/experience-designer-phone-look.md (CROWDING BUDGET)
Mode: look
Aiden's words (2026-11-22, live v752, phone held sideways, Locker): "Looks better. Fix the cutoff text or find your own solution that looks good."
Capture: art/look-phone/aiden-phone-locker-v752.webp

SUMMARY: Aiden's screenshot confirms the side column works: he stands full height on the left, all six chips fit, the cards read, and Close and Wear sit under the right thumb. Two things look broken. (1) The three group tabs show "L", "N" and "E", because the saved Label is -2 px wide in a 44 px tab. (2) His phone is taller than the 332 we design for, so the column has about 27 points of empty panel under the buttons. The fix: the tab you are on shows its picture and its full name (104 px), the other two show only their pictures (44 px), and Wear all keeps its place in row 1 at 112 px. The cards and buttons are pinned to the column's bottom so the cards take any extra height. The Crates odds get a wider rarity column on phones. ui/99 gains width-and-fit checks and taller phone sizes, each with a control that fails on today's build.

PUNCH LIST:
#1 [MEDIUM]: The three group tabs show one cut-off letter each
Location: the column's row 1. StarterGui.HubPanels.LockerPanel.WardrobeList.Groups.LookTab / NameTab / EffectsTab.Label: saved Size (1,-46,0.66,0) at (0,40,0.466,0), TextScaled, TextWrapped, UITextSizeConstraint 14-18. Theme.Wardrobe.Layout Elements "WardrobeList.Groups" PhoneSide Size (0,144,0,44) has no row for the tabs or their Labels.
Expected: a picture, plus a whole word wherever a word shows (the board's A frames drew picture-only tabs). Actual: each tab is 44 wide, so the Label box is -2 px; the 14 px floor wraps "Look", "Name" and "Effects" to "L", "N", "E", drawn over the tab's right border. The old phone sheet (Collapsed Groups 144) has had the same flaw since 2a.
Fix: experience-designer (the PH-2 section 3 table had no row for the tab Labels) + luau-scripter — THE TAB FIX.

#2 [MEDIUM]: On Aiden's phone the column ends in an empty strip under the buttons (R2-PH2-COLUMNFILL)
Location: Theme rows WardrobeList.CardGrid PhoneSide Size (1,-8,0,126) and WardrobeList.ActionBar PhoneSide AnchorPoint (0,0), Position (0,8,0,226).
Expected: the buttons 6 above the column's bottom and the cards take any spare height. Actual: the column is about 345 tall; the buttons end at column y 318, leaving about 27 points of empty panel; the cards show exactly 2 rows.
Fix: luau-scripter — COLUMN FILL.

#3 [LOW]: Aiden's phone is not the 772 x 332 the checks judge
Measured from the screenshot (tab spacing 50, Front/Side/Back spacing 50, card spacing 195, MainButton 196 plus 3 px strokes): 2.24 image px per GUI point, so Roblox gives his phone about 893 x 412 and the content is about 810 x 353 at (41, 58), not 844 x 390 / 772 x 332 (the 2.37 px per point used since 10 Nov). One image cannot tell whether the phone changed or the earlier scale was off.
Fix: luau-scripter — add PhoneAiden 810 x 353 and two taller sizes to the room and Crates checks.

#4 [LOW]: ui/99's room block never measures a text's width
Location: ui/99-mobile-check.luau measureRoom (about :879) and R9: only the box height and a fixed TextSize are checked, so a TextScaled box 29 tall and -2 wide passes. The release board's stills (a 1920 x 866 viewport forced to phone mode) showed "L N E" and the empty column too, but at that size did not read as a phone.
Fix: luau-scripter — R11, R12, R13 and C1. Process note: the next phone board includes one frame at real phone size.

#5 [LOW]: Crates odds: "Uncommon" does not fit on a 772 phone (R2-UI99-CRATESUNCOMMON)
Location: HubPanels.CratesPanel.Body.CrateCard_Wood / CrateCard_Gem.OddsTable.Row_*.Rarity: saved GUI built by ui/05-crates-index.luau:33 (Size (0.32,0,1,0)), placed by ui/10-fix-look1.luau:130, restyled by ui/20-restyle.luau:260; at run time MetaUI writes only the Chance text (MetaUI.luau:2003).
Actual: the box is 66.0 at 772 (panel 695, card 332.8, odds 206.3 x 0.32); "Uncommon" needs 67 at 14 px (FredokaOne, TextService). At 667 the box is 56.8, so Uncommon (67) and Legendary (63) both fail.
Fix: luau-scripter — CRATES ODDS (a Theme.Phone row plus one apply call; no saved-GUI change).

#6 [LOW]: "Wearing" looks like a button you can press
Location: Wardrobe.renderActionBar:971: Kind "Wearing" gets state "Owned", the same blue as "Take off"; onMain has no branch for it, so a tap does nothing.
Fix: ui-designer — later, not part of PH-2b (same on PC; Aiden did not raise it).

Compared with the board: the A frames drew picture-only tabs; the build kept the saved Label because the spec gave it no row. Everything else matches A: stage height, chips in one row, cards at 189, item lines, Close at (W-62..W-16, 4..48), match switch with Front/Side/Back on the stage floor.

THE TAB FIX (chosen): "the tab you are on says its name"
- Row 1, column points, y 6..50:
  - The tab you are on is 104 x 44: its icon where it is today (x 8..34) and its name at 18 px in the saved Label (x 40..98; "Effects" at 18 is 55 wide).
  - The other two tabs are 44 x 44 tiles showing only their picture.
  - Order Look, Name, Effects, 6 apart, so Groups spans x 8..212 whichever tab is chosen.
  - The Wear all tray is 112 x 44 at x 222..334; its button 100 x 44 at 228..328: "Wear all (9)" fits at 18 px, "(12)" at 17.
  - Close unchanged at 346..392, y 0..44.
  - Gaps: tabs to tray 10, tray to Close 12 (button to Close 18). Nothing in the top band, every target 44 or more, text 17-18 px, Close at least 8 from every button.
- Tapping a tab: it widens and its name appears at once, the other shrinks to a picture, and the existing white underline slides under the new tab (TabSlide, UiTab). The width does not tween, because the underline reads the tab's final size one Heartbeat later.
- Why: picture-only tiles name nothing; three named tabs (106 each) leave Wear all no home (the button row holds Back to mine and Wear while trying on, and there is no height to spare at 332); picture-over-name tabs put the name where the underline draws. The chosen design names the group you are in, keeps Wear all where Aiden approved it, and fills row 1 in balance.
- Trade-off: the inactive tabs shift sideways when you change group; the chips under them name each group's contents.
- Touches PhoneSide rows only, plus one small function (a static row cannot follow the selection). Unchanged: K2 names, Side (desktop), Collapsed/Expanded (the sheet), every Shots row. No new instances, remotes, data or ScreenGuis.

COLUMN FILL (rows confirmed as proposed; row 1 keeps its height)
- WardrobeList.CardGrid PhoneSide: Position (0,4,0,100) unchanged, Size UDim2.new(1, -8, 1, -198).
- WardrobeList.ActionBar PhoneSide: AnchorPoint Vector2.new(0, 1), Position UDim2.new(0, 8, 1, -6), Size (1,-16,0,92) unchanged.
- Column heights (Hc = H - 8): 324 (332): grid 100..226 (2 rows), bar 226..318, identical to v752. 345 (Aiden, 353): grid 100..247, bar 247..339. 364 (372): grid 100..266, bar 266..358. 309 (667 x 317, info): grid 100..211, bar 211..303 (v752 puts the bar 9 points below that column's bottom, so this fixes it too).

CRATES ODDS
- Theme.Phone.CratesPanel (new):
  - ["Body.CrateCard_*.OddsTable.Row_*.Rarity"] = { Size = UDim2.fromScale(0.39, 1) } (Position stays 0.03; box 0.03..0.42).
  - ["Body.CrateCard_*.OddsTable.Row_*.Chance"] = { Position = UDim2.fromScale(0.42, 0), Size = UDim2.fromScale(0.56, 1) } (0.42..0.98, right-aligned as saved).
- Widths (Rarity / Chance; needs Uncommon 67 at 14, 71 at 15; "not in this chest" 97 at 14, 100 at 15): 667: 69.3 / 99.5; 772: 80.5 / 115.5; 810: 84.5 / 121.4; 844: 88.1 / 126.6. The desktop takes no row.
- Applied in MetaUI.setKitPhone (UIKit.WatchPhone): ApplyPhoneRows on phones, RestorePhoneRows otherwise. No saved-GUI edit.

UI/99 CHECKS (ui/99-mobile-check.luau)
- Sizes judged, as content: Phone772 772x332, Phone844 844x332, PhoneAiden 810x353, Phone844Tall 844x372, Phone932Tall 932x372 (camera viewport / origin: 844x390 / (36,58), 844x390 / (0,58), 893x412 / (41,58), 844x430 / (0,58), 932x430 / (0,58)). 667x317 info only. R1-R10 stay judged at the two 332 sizes; at the taller sizes R2-R4 reported only.
- R11 Words fit (room block, PhoneSide): for each group Layout.Apply then Layout.Choose(lockerCopy, <Id>Tab); show the TryOnTray with "Wear all (12)"; fill worst-case samples (widest cosmetic Name; widest Line, Main.Label and Secondary.Label from Rules.ActionCase over every row, owned/unowned, TryingOn and OnYou true/false, PaidRandomAllowed true/false; every ChipLabels value; MatchLookToggle "In a match as Forager"). For every shown TextLabel/TextButton with Text under WardrobeList and StageControls (and WardrobeOffer on the offer run): box = AbsoluteSize less UIPadding; floor = UITextSizeConstraint.MinTextSize when TextScaled (must be 14 or more), else TextSize; need = TextService:GetTextSize(Text, floor, label.Font, Vector2.new(1e4, 1e4)) (Enum font; a Font struct throws in the Edit sandbox). Single-line box (box.Y < 2 x need.Y): pass if box.X > 0 and box.X >= need.X - SLACK and box.Y >= need.Y - SLACK. Wrapped box: every word fits box.X and the wrapped height fits box.Y. Control: Phone772 with the PH-2b tab rows undone (today's v752) must report the three tab Labels (box -2 against need 28 / 34 / 43).
- R12 Column fill (all five sizes): MainButton bottom 6 ± 1 above WardrobeList's bottom; CardGrid bottom = ActionBar top (± 1); CardGrid inner height ≥ 56, rows in view reported; at 332 the CardGrid and ActionBar rects equal v752's ((4,100) 392x126, (8,226) 384x92). Control: v752's fixed rows at Phone844Tall must fail (46 under the buttons).
- R13 Tabs (each group, judged sizes): chosen tab 104x44 with its Label visible and fitting; the other two 44x44 with Labels hidden; Groups spans column x 8..212; the shown tray at least 8 from Groups and Close. Control: Choose skipped (rows only) must fail "no named tab".
- C1 Crates odds: stage HubPanels' CratesPanel at Phone772, Phone844, PhoneAiden (judged) and 667x317 (info) with Theme.Phone.CratesPanel applied through UIKit.ApplyPhoneRows; run-time Chance texts as MetaUI builds them ("not in this chest" for a missing rarity); every Row_* Rarity and Chance box > 0 and ≥ need at 14; Rarity's right edge ≤ Chance's left edge + 1; the desk clone keeps Rarity at (0.32,0,1,0). Control: without the CratesPanel rows at Phone772 must report Row_Uncommon.Rarity (66.0 against 67).
- Verdict: WardrobeUi99 gains labelFaults, tabsChosen, underButtons (px) and gridRows per size; the Crates line reported beside the HubPanels line.
- C133 (WardrobeProbe.c133PhoneSide, after the first SETTLE): the current group's tab is 104 wide with its Label visible, the other two 44 with Labels hidden; after act("Group", "Name") and TRY_WAIT, NameTab 104 and LookTab 44; with Polish on, WardrobeList.TabRail_Groups.Underline's centre within 2 px of NameTab's centre; then restore the group. Control: breakRule("ChosenOff", true), act("Group", "Effects"): no tab is 104, the mark must fail; then turn the break off.

THE ROWS AND CODE
Theme.Wardrobe.Layout.Elements:
```lua
{ Path = "WardrobeList.Groups", Collapsed = { --[[unchanged]] },
	PhoneSide = { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(204, 44) } }, -- PH-2b: 104 + 44 + 44 + 2 x 6
-- PH-2b: the side column's group tabs are picture-only 44 x 44 tiles; Layout.Chosen widens the one you are on.
{ Path = "WardrobeList.Groups.LookTab", PhoneSide = { Size = UDim2.new(0, 44, 1, 0) } },
{ Path = "WardrobeList.Groups.NameTab", PhoneSide = { Size = UDim2.new(0, 44, 1, 0) } },
{ Path = "WardrobeList.Groups.EffectsTab", PhoneSide = { Size = UDim2.new(0, 44, 1, 0) } },
{ Path = "WardrobeList.Groups.LookTab.Label", PhoneSide = { Visible = false } },
{ Path = "WardrobeList.Groups.NameTab.Label", PhoneSide = { Visible = false } },
{ Path = "WardrobeList.Groups.EffectsTab.Label", PhoneSide = { Visible = false } },
-- TryOnTray PhoneSide: Position UDim2.fromOffset(222, 6), Size UDim2.fromOffset(112, 44) (Visible, AnchorPoint as now)
-- CardGrid PhoneSide: Size UDim2.new(1, -8, 1, -198) (Position (4, 100) and the scrolling rows as now)
-- ActionBar PhoneSide: AnchorPoint Vector2.new(0, 1), Position UDim2.new(0, 8, 1, -6) (Size as now)
```
Theme.Wardrobe.Layout (new field):
```lua
-- PH-2b: the chosen group tab (WardrobeLayout.Choose, from Wardrobe.renderGroups): its picture and its name. Paths are
-- under the tab; each property also has a PhoneSide row on every tab above, so Enter keeps it and Leave restores it.
Chosen = {
	Strip = "WardrobeList.Groups",
	PhoneSide = {
		[""] = { Size = UDim2.new(0, 104, 1, 0) }, -- "Effects" at 18 px is 55 of the Label's 58
		Label = { Visible = true },
	},
},
```
Controllers.WardrobeLayout:
```lua
function WardrobeLayout.Choose(panel: Instance, chosen: string)
	local spec = (LAYOUT :: any).Chosen
	local mode = panel:GetAttribute(ATTR.Layout)
	local rows = if spec and type(mode) == "string" then spec[mode] else nil
	if not rows or not kept[panel] then
		return -- Side and the sheet have no Chosen rows: the desktop is untouched
	end
	local prefix = spec.Strip .. "."
	local none = { X = 0, Y = 0, W = 0, H = 0 }
	for _, element in LAYOUT.Elements do -- every tab back to the mode's own row first
		local own = element[mode]
		local inst = if own and string.sub(element.Path, 1, #prefix) == prefix then resolve(panel, element.Path) else nil
		if inst then
			applyRows(inst, own, none)
		end
	end
	local tab = resolve(panel, prefix .. chosen)
	for path, tabRows in if tab then rows else {} do
		local inst = resolve(tab :: Instance, path)
		if inst then
			applyRows(inst, tabRows, none)
		end
	end
end
```

FOR THE RELEASE BOARD (plain words for Aiden)
Locker on your phone, held sideways. PC is unchanged.
- The three buttons at the top of the list showed a cut-off letter ("L", "N", "E"). Now the one you are on shows its picture and its full name (Look, Name or Effects), and the other two show just their pictures. Tap one: its name appears and the white line slides under it. Wear all stays in that row, a little narrower.
- Your phone's screen is a bit taller than the one we designed for, so an empty strip sat under the Wear button. The list now reaches the bottom of the panel. The cards get the extra room (you can see the top of the next row, so you know it scrolls), and Wear sits in the corner as before.
- In Chests, the odds list's rarity column is a little wider on phones, so "Uncommon" fits.

PRINCIPLES CHECK:
- 1 World first: PASS.
- 2 Show, don't tell: RISK today (tabs carry meaning only in pictures plus a stray letter); the fix adds the chosen group's name.
- 3 Every action answers back: PASS (nothing removes feedback). Note #6: Wearing is a dead tap.
- 4 One clear goal: PASS.
- 5 The fair is alive: PASS.
- 6 Players' words: RISK today ("L", "N", "E" are not words).
- 7 Phone first: RISK today (#2, #3); the fix keeps nothing in the top band, 44 targets, 14 text.
- 8 Calm, kind and honest: PASS; every odds word readable on phones.
- 9 Test hooks never shape the UI: PASS (no renames, no new instances; the C133 control uses a _Break flag).

HANDOFF (for luau-scripter):
- ReplicatedStorage.Shared.Theme: the Elements rows above (Groups 204; three tab Size rows; three Label Visible rows; TryOnTray (222,6) 112x44; CardGrid (1,-8,1,-198); ActionBar anchor (0,1) at (0,8,1,-6)), plus Layout.Chosen and Theme.Phone.CratesPanel. No Side, Collapsed, Expanded or Shots row changes (the reviewer diffs Theme.luau: only PhoneSide keys, Chosen and Phone.CratesPanel).
- Controllers.WardrobeLayout: add Choose and its header line; it no-ops without a Chosen table for the panel's Layout attribute or before Enter.
- Controllers.Wardrobe.renderGroups (about :629): after the tab loop and before UIKit.SelectTab, `local panel = lockerPanel(); if panel and not breaks.ChosenOff then WardrobeLayout.Choose(panel, group .. ROOM_META.GroupTabSuffix) end`. applyLayout already calls render() after every Apply, so the choice survives a re-Apply. Add "ChosenOff" to the _Break list in the header.
- Shared.WardrobeRules.ValidateRows: when Layout.Chosen exists, check Strip is a string; mode keys among Side, Collapsed, Expanded, PhoneSide; no FreeAt or Copy in Chosen rows; for every tab under Strip, each Chosen property also has an Elements row of the same mode on the same path.
- Controllers.MetaUI.setKitPhone (about :1694): after the Shop rows, the Crates panel: ApplyPhoneRows(crates, Theme.Phone.CratesPanel) on phones, RestorePhoneRows otherwise.
- ui/99-mobile-check.luau: the sizes, R11, R12, R13, C1, controls and verdict fields.
- Controllers.WardrobeProbe c133PhoneSide (about :1382): the tab mark and its ChosenOff control.

ISSUES (beyond the punch list):
#7 [LOW]: The tab underline's rail (UIKit tabBarOf, about :1691) copies the strip's Position and Size once; after a layout change across the phone line the underline can sit in the old place or be clipped. Not seen on Aiden's phone; PH-2b does not change the strip's size after the first Apply. Fix (optional, shared UIKit): follow the strip's Position, Size and AnchorPoint.
#8 [LOW]: The Sheet rollback keeps the one-letter tabs (Collapsed Groups 144). No impact while PhoneMode is "PhoneSide". Fix only if the rollback is used: Chosen.Collapsed and matching Collapsed tab and Label rows.
Note: Close is at column x 346..392 (Theme row (1,-16,0,4)), not 338..384; the usable span for the tabs and the pill is 8..338.

WAITING ON AIDEN:
- None

READY FOR REVIEW
