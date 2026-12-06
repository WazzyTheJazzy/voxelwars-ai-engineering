<!-- Filed by the Game Master from the designer's final message, 2026-11-10. -->

=== EXPERIENCE REPORT ===
Run: voxelwars, phone layout fix after Gate C (live v451, private)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-phone-look.md (not written: the harness forbids report .md files, so the Game Master files this text)
Architecture: none given. I judged against the live v451 build, the script mirror (src-mirror, Gate C commit) and the nine principles.
Mode: look
Captures: art/look-phone/aiden-phone-hub-v451.png (Aiden's iPhone, hub, first session). Board: none given.

SUMMARY: On Aiden's phone the hub HUD covers 32% of the screen area we control and 28% of its centre. Sprint sits on top of the jump button. Three 320x88 px statue labels pile up over the plaza. In a match, hearts and armour sit in the middle of the screen, and on a notched iPhone the kill feed runs into the Lobby button.
The spec below fixes this on phones only (desktop is untouched):
- Hub drops to about 19% cover with nothing in the centre.
- Station tiles and audio toggles fold behind one Menu tile.
- Sprint and Crouch move off the jump button.
- Only one compact statue label shows at a time.
- The match HUD's centre is cleared.

HOW I MEASURED (so the numbers can be trusted)
- Coordinates. Every number is in points. "Content" means the area inside the ScreenGuis' CoreUISafeInsets. On Aiden's iPhone (844x390) that area is 772x332, starting at screen (36,58). On a phone with no side insets it is 844x332 at (0,58). W is the content width and H = 332. Positions below are UDim2 values, so they hold at both widths. The 772-pt width comes from the screenshot (2.37 px per pt, PLAY centred at 422, Shop's right edge at 794) and is confirmed by the engine jump button landing at W-95..W-25.
- Play session. I ran one play session (about 6 min) with DevPlayLock = "phone-look", then stopped it and cleared the lock. Studio is back in Edit, with no stray instances and a clean console. I cloned the live HubHud and MatchHud into 772x332 and 844x332 frames inside the play session only, applied the proposed phone values, and read AbsolutePosition, AbsoluteSize and TextFits.
- Cover. Cover is the union of drawn rectangles (visible GuiObjects with a background, text or image) on a 2 px raster. It excludes Roblox core UI, touch controls and world billboards. Text widths come from the real fonts through TextBounds.
- Not measurable from a PC. The MCP cannot emulate touch, so no ContextActionService (CAS) buttons or thumbstick exist in a PC session. Their sizes come from the screenshot plus the engine's TouchJump layout (small screen: 70x70 at (1,-95,1,-90)), which matches the screenshot. Aiden's phone has to confirm the touch buttons after the build.
- Statues at spawn. Every statue label is 68-118 studs from the camera, beyond MaxDistance 55, so none draws at spawn. Aiden's shot was taken after walking about 15 studs up the plaza, where BedWars, SkyWars and TNTRun come within reach together.

PUNCH LIST:
#1 [HIGH]: Sprint sits on the jump button
Location: screenshot, bottom right; Stance.luau:295-310 bindActions (no SetPosition or size set)
Expected: Sprint and Crouch clear of the jump button.   Actual: the Sprint circle (content 657..698 x 231..272) overlaps the jump button (677..747 x 242..312) by 21x30 pt.
Impact: a thumb going for jump hits Sprint, and the other way round, mid-fight.
Fix: luau-scripter — CAS phone placement, under TOUCH BUTTONS below.

#2 [HIGH]: The hub HUD covers most of the town on a phone
Location: StarterGui.HubHud at 772x332
Expected: the town readable around the player.   Actual: 32.1% of the content covered (30.5% at 844). The centre (x 22-78%, y 18-68%) is 28.1% covered by GoalChip (193..579 x 156..184), ClassStrip (246..526 x 201..248) and the toggles. Desktop is 9.5% with 0% in the centre.
Impact: "Hardly can see the screen". The character's legs, the plaza and the statues sit under panels.
Fix: luau-scripter + ui-designer — HUB HUD rows below.

#3 [HIGH]: Statue labels pile up and become unreadable
Location: ModeStatues.luau:250 makeLabel, MetaConfig.luau:1985 Statues.Label
Expected: one readable sign for the statue you are walking to.   Actual: 320x88 px fixed-pixel labels; three were on screen at once and overlapped ("TNT RU" under "Bots fill in", "Bots fil2-8 · 0 playing"). Each label is 38% of the screen width and 23% of its height.
Impact: noise in the top half and broken words.
Fix: luau-scripter — STATUE LABELS below.

#4 [MEDIUM]: Music and Sound toggles sit in the right-middle of the view
Location: AudioToggles.luau:61-77 (TouchLift 150, Config.luau:2161)
Actual: content 528..758 x 124..168, 230x44, in the view and 16 pt into the touch-control zone.
Fix: luau-scripter — move them into the Menu tray.

#5 [MEDIUM]: Station tiles occupy the left thumb's movement area
Location: HubHud.LeftGrid (14,66) 118x148
Actual: Upgrades and Index (content y 146..214) sit inside the engine thumbstick's start area (left 40%, lower two-thirds), so a thumb that means to walk opens a panel.
Fix: luau-scripter + ui-designer — fold the tiles behind the Menu tile.

#6 [MEDIUM]: "Crouch" wraps mid-word as "Crouc / h"
Location: Stance.luau:295-310, CAS default button (about 42 pt)
Actual: "Crouch" is 47 px wide in SourceSansBold 18; the button is about 42 pt.
Fix: luau-scripter — make the buttons 56x56.

#7 [MEDIUM]: Hearts and armour sit in the middle of a phone screen during matches
Location: MatchHud.ArmorRow (content y 182..202), MatchHud.Hearts (y 211..233)
Actual: the match HUD covers 14.3% of the centre; desktop covers 0%.
Fix: luau-scripter — MATCH HUD rows below.

#8 [MEDIUM]: The kill feed runs into the Lobby button on a notched iPhone
Location: MatchHud.KillFeed (top centre, 256..516) and InfoPanel.LobbyButton (490..562), both y 4..48 at W=772
Actual: 26 pt of overlap. The kill text draws over Lobby.
Fix: luau-scripter — kill feed to the top left, 2 lines.

#9 [MEDIUM]: Your own name tag sits in the dead centre
Location: Workspace.<player>.Head.NameTag (CosmeticService.luau:322, 220x44 px, MaxDistance 60)
Actual: "VIP / Partydude896 / Voxel Myth" floats over your own head in the middle of a 390-pt-tall screen.
Fix: luau-scripter — hide your own tag locally on phones.

#10 [LOW]: Team names clip in the phone InfoPanel (exists today)
Location: MatchHud.InfoPanel.Teams.TeamRowN.TeamName (68 px at the phone size 196x144)
Actual: "Yellow (you)" needs 74 px at 14 pt, so TextFits is false. It fits on desktop (90 px).
Fix: luau-scripter — change the row shares on phones.

#11 [LOW] (tablets, not phones): Music and Sound sit on the tablet jump button
Location: Config.luau:2161 TouchLift 150
Actual: the large-screen jump button is 120x120 at (1,-170,1,-210), covering y H-210..H-90. The lifted toggles (H-208..H-164, x W-244..W-14) sit on it.
Fix: luau-scripter — on touch devices that are not phones, lift 220 (bottom at H-234). Outside this phone fix; flagged only.

#12 [LOW]: The mobile check never measured crowding and assumes an 844-wide screen
Location: ui/99-mobile-check.luau:87 (hard-coded x > 664, y > 152; one run at 844 only)
Fix: ui-designer — the CHECK block below.

PHONE LAYOUT SPEC (phone = UIKit.IsPhone(): running, and viewport height ≤ Theme.Kit.PhoneMaxHeight 500. Desktop and tablets keep today's values exactly.)

Mechanism (one place, data-driven):
- Theme.Phone holds rows per ScreenGui: dotted path → properties.
- UIKit.ApplyPhoneRows(root, rows) applies a ScreenGui's rows and keeps the originals.
- UIKit.RestorePhoneRows(root) puts the originals back when the viewport stops being a phone.
- Both re-run on CurrentCamera.ViewportSize changes.
- Each ScreenGui gets the attribute PhoneLayout = true/false, so tests read state rather than text (principle 9).
- The check chunk applies the same rows to its clones in Edit, so code and check cannot drift.
- Visible rows never touch GoalChip or badges; renderHud owns those.

HUB HUD (StarterGui.HubHud). "Now" is content at W=772; the phone value is what to set.

| Element | Now | Decision | Phone values |
|---|---|---|---|
| Wallet | 14..353 x 4..48 | keep | no change |
| LeftGrid (Classes, Locker, Upgrades, Index) | 3..142 x 66..214 with labels | fold into the Menu tray | at rest Visible=false; tray Position (0,88,0,56); size unchanged (118x148 at H=332, its designed minimum); tiles keep their handlers |
| MenuButton (new) | — | add, built saved and hidden | Position (0,14,0,56), Size (0,52,0,52), SizeConstraint RelativeXY, AspectRatio 1; Label "Menu", Size (1.4,0,0.3,0) (15.6 px); 2x2 mini icons of the four stations; Badge |
| RightColumn (Shop, Chests) | 706..758 x 4..150 | keep | no change. It ends at y 150.6, above the touch zone (y > 152) |
| AudioToggles | 528..758 x 124..168 | move into the Menu tray | at rest Visible=false; tray AnchorPoint (0,0), Position (0,226,0,56), Size (0,112,0,94), its UIListLayout FillDirection Vertical, Padding 6; buttons stay 112x44 ("MUSIC: ON" is 96 px wide) |
| GoalChip | 193..579 x 156..184 | keep, move down out of the centre | Position (0.5,0,1,-70), so 234..262; 6 pt above PLAY; width unchanged (0.5W, min 300) |
| ClassStrip | 246..526 x 201..248 | hide on phones | Visible=false. Display only; the Classes panel and the match hotbar show the same |
| PlayButton | 285..486 x 268..324 | keep | no change |

How the Menu works:
- Opening and closing:
  - A tap on MenuButton opens or closes the tray (LeftGrid plus AudioToggles).
  - The tray closes when a tray tile is pressed, when any panel opens (openPanelNamed), when the cutscene hides the HUD, or when Mode is set.
  - A toggle press does not close it, so both toggles can be flipped in one visit.
  - The tray starts closed every time the hub shows.
- Motion and sound:
  - Opening plays motion `pop` (0.18 s Back Out, UIScale 0.85 to 1 from the Menu corner, plus a fade).
  - Closing plays `leave` (0.2 s Quad In).
  - With reduced motion, it changes instantly.
  - Sound is the kit click, UiClick, which is already automatic.
- Badge:
  - The MenuButton badge shows Badge_Classes + Badge_Upgrades + Badge_Index (Locker has none).
  - It is hidden while the tray is open, because the tiles then show their own badges.
  - With Polish, it bumps (RewardFx.Bump) when the sum rises.
- Test hooks: HubHud.MenuButton, and the attribute HubHud.PhoneTray (bool).

Every hub action stays reachable:
- The four stations are one tap away through Menu, or in the town.
- Shop: the Shop tile and the wallet "+".
- Chests: its tile.
- Music and Sound: Menu.
- PLAY: unchanged.
- Your class: the Classes panel.

Resulting hub at rest (arithmetic from the measured element sizes):
- Cover is about 19.0% at 772 and 18.1% at 844 (today 32.1% / 30.5%).
- The centre window is 0%, the touch zone 0, and the thumb zone holds only PlayButton's left 24 pt.
- My simulated variant with 44-pt Shop and Chests and a 300-wide wallet measured 17.2% / 16.6%. I chose to keep those two unchanged for fewer edits.
- The tray when open measures 27%. That is a menu state and is not budgeted.

TOUCH BUTTONS (Stance.luau:295-310; set again after setCrouchTitle at :109; Config.luau:500 Stance.Phone)

| Button | Now | Phone values |
|---|---|---|
| Sprint | about 42 pt at 657..698 x 231..272, on the jump button | GetButton(SPRINT_ACTION).Size = (0,56,0,56); SetPosition(SPRINT_ACTION, UDim2.new(1,-88,1,-156)), so W-88..W-32 x H-156..H-100 |
| Crouch | about 42 pt at 569..611 x 221..261; title wraps | Size (0,56,0,56); SetPosition(CROUCH_ACTION, UDim2.new(1,-164,1,-83)), so W-164..W-108 x H-83..H-27 |
| ActionTitle (both) | SourceSansBold 18 in about 42 pt | TextSize 18 kept; it fits in 56: Crouch 47, Stand 39, Sprint 42 px |
| Jump (engine) | (1,-95,1,-90), 70x70 | no change: W-95..W-25 x H-90..H-20 |

- Sprint sits 10 pt above the jump button and Crouch 13 pt to its left. Both line up with the jump button's centre, in the usual arc around the right thumb.
- At W=772: Sprint is 684..740 x 176..232 and Crouch 608..664 x 249..305. That clears the GoalChip (ends at x 579), the hotbar (ends at 592) and the Chests label (ends at y 150.6).
- SetPosition is relative to the engine's ContextButtonFrame (the right 30% and bottom 50% of the content), so Scale 1 is the same right and bottom edge the jump button uses.
- GetButton can return nil until the button exists. Use task.defer and retry for up to 10 frames.

STATUE LABELS (ModeStatues.luau:250 makeLabel, :236 labelReach, :151 render, :474 Init; MetaConfig.luau:1985 Statues.Label.Phone)

| Property | Now | Phone |
|---|---|---|
| Size | fromOffset(320, 88) | fromOffset(232, 48): Title 22 + Status 14 + 2 x 6 padding |
| Title | 30 px | 22 px ("MURDER MYSTERY" is 184 px) |
| Status line | 20 px | 14 px (the longest, "Finding players 10:59 · starting in 10s", is 216 px) |
| Players line ("2-8 · 0 playing") | shown | Visible=false on phones; the mode picker shows it |
| MaxDistance | 55 studs (TownMaxDistance) | 45 studs, camera to LabelPoint |
| How many | every label in reach | the nearest one only: checked every 0.25 s, the nearest label within 45 studs of the camera; switch only when another is 4 or more studs nearer; Enabled written on change only (6 distance checks, no tweens) |

- Keep pixel sizing, not studs. A studs-sized billboard needs TextScaled, which is the known blank-label trap (#40), and its text drops under 14 px at range.
- From spawn no label shows. About 25 studs up the plaza, the nearest statue's label appears.
- ModeStatues.Debug() gains phone = { nearest = modeId, reach = 45 }.

NAME TAGS (phone only, this client only; CosmeticService.luau:322 on the server is not touched)
- Your own Head.NameTag: Enabled=false. Re-apply on CharacterAdded and Head.ChildAdded, because the server rebuilds the tag on a cosmetic change.
- Other players' and bots' NameTag: MaxDistance 60 → 30.

MATCH HUD (StarterGui.MatchHud, from the saved layout; MatchHud.luau:637 Init applies the rows)

| Element | Now (W=772) | Decision | Phone values |
|---|---|---|---|
| Hotbar | 179..592 x 276..320 | keep | no change (9 slots, 44 pt targets) |
| XpBar | 179..592 x 242..258 | move down | Position (0.5,0,1,-60), so 256..272 |
| Hearts | 179..410 x 211..233 | one row with armour, left half | AnchorPoint (0,1), Position (0.5,-206,1,-80), Size (0,206,0,20), SizeConstraint RelativeXY, UISizeConstraint MinSize (0,0); HeartN.Position = fromScale((N-1)*0.1, 0); icons 20 px at a 20.6 px step, so 232..252 |
| ArmorRow | 179..407 x 182..202 | the same row, right half | the same values with Position (0.5,0,1,-80); ArmorN.Position = fromScale((N-1)*0.1, 0) |
| InfoPanel | 568..764 x 4..148 | keep its size (196x144 minimum) | Position (1,-4,0,4), so 572..768, outside the centre window at 772 and 844 |
| TeamRowN | TeamName 68 px (clips) | widen the name | TeamName Size (0.44,0,1,0); BedState Position (0.56,0,0,0), Size (0.44,0,1,0); 79/79 px ("Yellow (you)" 74, "No bed · 3" 58) |
| LobbyButton | 490..562 x 4..48 | keep | moves with the panel to 494..566 |
| KillFeed | 256..516 x 4..70, over Lobby at 772 | top left, 2 lines | AnchorPoint (0,0), Position (0,8,0,4); line count = MetaConfig MatchHud.KillFeedLinesPhone = 2 (renderKillFeed :479 and the trim at :538), so 8..268 x 4..48 ("MapleMauler got bonked by PixelPike" is 222 px) |

Measured with the phone rows applied:
- 27.8% cover at 772 and 25.5% at 844 with two feed lines; the centre window 0%.
- At rest without feed lines, about 24.3%; today it is 24.6%.
- The match fix is about placement, not total area: the centre goes from 14.3% to 0%, and the bottom stack shrinks from 138 to 88 pt tall.

CROWDING BUDGET (what the check enforces, phone only, at W=772 and W=844, H=332)
- Hub at rest ≤ 20% of the content area. Reason: the minimum honest kit at its touch and text minimums (wallet, Menu, Shop, Chests, goal, PLAY) measures 18-19%. The 1-2 points of headroom allow a badge; more than that is clutter coming back. Today: 32.1%.
- Match at rest ≤ 26%, and ≤ 30% with two kill-feed lines. Reason: the hotbar, the team panel and health are the tools of a fight. This budget guards against regressions; the real rule for the match is the centre window. Today: 24.6% / 28.7%.
- Centre window x 28%..72%, y 20%..66% of the content (at 772: 216..556 x 66..219): 0 drawn px at rest, hub and match. Today: hub 28.1%, match 14.3% (measured on the wider 22-78% / 18-68% window).
- Touch-control zone: no HUD drawn with x > W-180 and y > H-180. It holds jump, Sprint and Crouch; since Release 1 it also holds our Action and Use buttons (amended 2026-11-10, see below).
- Thumb zone x < 0.4W, y > H/3: no GuiButton at rest except PlayButton and the Hotbar slots. This follows the engine's DynamicThumbstick start area; confirm on a device.
- AMENDED 2026-11-10 (Release 1 "Controls", reports/v1/experience-designer-touch-placement.md). On touch devices:
  - The budgets above (hub 20, match 26, match with feed 30) are HUD-only. The touch buttons are controls, not HUD, and are left out of the cover, the touch zone and the jump-zone test.
  - The two touch buttons (Action 72, Use 64) have their own cap: 4% of the content area or less (3.62% at 772, 3.31% at 844).
  - HUD plus the two buttons may reach 30% at rest and 34% with two feed lines (budget + 4).
  - Controls are judged by size, gap and fit, not by the touch zone: every control (ours, plus the engine's jump, Sprint and Crouch from Config) is at least 56 px on a side, inside the screen, at least 8 px from every other control (two tap targets need a mis-tap gap) and at least 4 px from every drawn HUD box (a HUD box is not a tap target; Action sits 6 px from the armour row at 772). The centre window stays at 0 px with the buttons counted.
  - Pass/fail runs stay 772x332 and 844x332. A 667x317 run is reported for information only.
  - TrainingHud on a phone: its button clears the Lobby button by at least 8 px and its meter clears the InfoPanel by at least 4 px, at content heights 332, 372 and the 260x190 panel cap (ui/99-mobile-check.luau, P.training).
- World: at most one statue label enabled at a time, and your own name tag hidden.

WHO DOES WHAT
- ui-designer (Edit mode, no script source):
  1. Build StarterGui.HubHud.MenuButton saved with Visible=false: a copy of LeftGrid.ClassesButton (border, Layers, Badge with Visible=false and Count "", Label "Menu"). Use the dark chip surface (C.chip / the GoalChip's look) so it reads as a container, not as Classes. Replace its Icon with a frame "MiniIcons" holding four ImageLabels: Icon_Classes, Icon_Locker, Icon_Upgrades and Icon_Index, each Size fromScale(0.4,0.4) at (0.08,0.08), (0.52,0.08), (0.08,0.52) and (0.52,0.52), with IconKey set through the build chunks' icon setter. No new art.
  2. Extend ui/99-mobile-check.luau:
     - Add a W=772 run next to 844.
     - Make the jump-zone test (:87) W-relative: x > W-180, y > H-180.
     - Add a crowding block: clone the ScreenGui, call UIKit.ApplyPhoneRows with Theme.Phone (call UIKit.ReloadTheme first; Edit require caches), show the rest state, then measure cover (2 px raster), centre window, touch zone and thumb zone against the budgets above. Report one line per ScreenGui per width.
- luau-scripter (code; all phone-gated):
  1. UIKit.luau:180: export UIKit.IsPhone(). Add UIKit._SetPhone(on) next to _SetTouch (:2522) for Studio checks. Add ApplyPhoneRows and RestorePhoneRows (dotted paths, a TeamRow* wildcard, keys Position, Size, AnchorPoint, SizeConstraint, MinSize, Visible, FillDirection, ChildStep). Watch the viewport.
  2. Theme.luau near Kit (:1068): the Theme.Phone rows from the tables above.
  3. MetaUI.luau:
     - :1739, after wireHud: apply the rows and wire MenuButton and the tray.
     - :1359, the renderHud badge loop: the Menu badge sum.
     - :462, openPanelNamed: close the tray.
     - :1460, wireHud: tray tiles close the tray.
  4. AudioToggles.luau:61-77: on phones build at the tray values with Visible=false.
  5. Stance.luau:295-310 and :109, plus Config.luau:500 Stance.Phone: CAS size and position.
  6. ModeStatues.luau:250, :236, :151 and :474, plus MetaConfig.luau:1985 Label.Phone: the compact label and the nearest-only timer.
  7. MatchHud.luau:637, :479 and :538, plus MetaConfig.luau:1037 KillFeedLinesPhone.
  8. Name tags: a small client controller (for example Controllers/PhoneLayout.luau, which can also own the viewport watch).
- luau-reviewer: check that desktop and tablets are untouched (every row behind IsPhone), and that RestorePhoneRows returns the exact originals.
- After the build: Aiden plays one session on his phone (hub at rest, Menu open, a Bed Wars match). The PC session cannot show the touch buttons.

PRINCIPLES CHECK:
- 1 World first: RISK — six tiles, two toggles and a class strip sit over the town at full size on a phone, though the stations also stand in the world. The fix folds the tiles behind one Menu tile.
- 2 Show, don't tell: RISK — the statue labels are three lines of text each and overlap into broken words. The tiles carry pictures (PASS there). The fix keeps one short sign at a time.
- 3 Every action answers back: PASS — not judged from a still. Nothing in this spec removes feedback; the XP gain stays, and the Menu uses the kit click and pop.
- 4 One clear goal: PASS — "Play your first match" plus PLAY reads right. The chip sat over the character's legs mid-screen; it now sits just above PLAY.
- 5 The fair is alive: RISK — the town's life (the plaza, the fountain, the statues) is hidden behind HUD and piled billboards on a phone.
- 6 Players' words: RISK — "Crouc / h" and "Bots fil2-8 · 0 playing" are broken words on screen. The words themselves are fine.
- 7 Phone first: RISK — Sprint overlaps jump; the toggles sit in the right-middle and enter the touch zone; the station tiles sit in the thumbstick area; 32% cover; the kill feed hits Lobby on a notched iPhone.
- 8 Calm, kind and honest: PASS — no pressure on screen. Shop stays visible but quiet; nothing paid changes.
- 9 Test hooks never shape the UI: PASS — the spec adds stable Names (MenuButton, MiniIcons) and state attributes (PhoneLayout, PhoneTray, ModeStatues.Debug phone), and no text hooks.

HANDOFF:
- none (look). The phone layout spec above is the build input: 14 HUD elements, 2 touch buttons, statue labels, name tags, 1 tray moment, 0 open questions.
- HubHud.MenuButton <- tap; Badge_Classes + Badge_Upgrades + Badge_Index : opens and closes the tray; badge shows the sum | motion pop (tray in), leave (out) | sound UiClick (kit) | fx none
- HubHud.LeftGrid <- MenuButton, PhoneTray : tray tiles at (0,88,0,56); a press closes the tray and opens the panel | motion pop/leave | sound UiClick | fx none
- HubHud.AudioToggles <- MenuButton, PhoneTray : tray column at (0,226,0,56), vertical; presses keep the tray open | motion pop/leave | sound UiClick | fx none
- HubHud.GoalChip <- GoalText, GoalProgress (unchanged) : Position (0.5,0,1,-70) on phones | motion none | sound none | fx none
- HubHud.ClassStrip <- IsPhone : Visible=false on phones | none | none | none
- CAS Sprint / Crouch <- Stance.bindActions : 56x56 at (1,-88,1,-156) / (1,-164,1,-83) | none | existing | none
- Workspace ModeStatueLabel <- Lobby_Snapshot + a 0.25 s distance check : 232x48, nearest within 45 studs, Players line hidden | none | none | none
- Head.NameTag <- CharacterAdded : own tag off; others MaxDistance 30 | none | none | none
- MatchHud.XpBar / Hearts / ArmorRow / InfoPanel / TeamRowN / KillFeed <- unchanged drivers : the phone rows in the MATCH HUD table; kill feed 2 lines | existing | existing | existing

ISSUES:
- None beyond the punch list. Process note: the touch-button geometry is inferred from the screenshot and the engine's touch layout, because the MCP cannot emulate touch. Aiden's phone has to confirm it after the build.

WAITING ON AIDEN:
- None

READY FOR REVIEW
