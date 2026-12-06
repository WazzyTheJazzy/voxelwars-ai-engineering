<!-- Filed by the Game Master from the designer's final message, 2026-11-10. Verified in Studio: MenuButton saved Visible=false at (0,14,0,56) 52x52, four MiniIcons keyed, HubHud 7 children / 231 descendants, 127 scripts, no lock. -->

=== EXPERIENCE REPORT ===
Run: voxelwars, phone layout fix after Gate C (live v451, private): MenuButton build
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-phone-build.md (not written: the harness forbids report .md files, so the Game Master files this text)
Architecture: none given. The spec is reports/v1/experience-designer-phone-look.md, HUB HUD block (the Game Master accepted it).
Mode: build
Inputs:
- Aiden's design pick: none quoted. This build adds no new direction or art; it applies the hub's approved kit (art/board-hub) to the phone fix the Game Master accepted.
- Place guard: none given. I used the ui/ chunks' own line verbatim: assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704).

SUMMARY: StarterGui.HubHud.MenuButton is built and saved hidden, exactly as the spec describes, and nothing else in the place changed.
- What it is: a 52x52 dark-chip tile showing the four station icons, labelled "Menu", with an empty hidden badge.
- On desktop: it never shows.
- On phones: the scripter's Theme.Phone row turns it on.
- Checks: it reads back exactly, passes the phone arithmetic check at both phone widths (772 and 844), and in a play look the four icons read clearly at 20 px.

BUILT:
- ScreenGuis: none new. HubHud (CoreUISafeInsets) gained one child.   Elements: 21 (MenuButton plus 20 descendants; HubHud went from 210 to 231 descendants, 6 to 7 children).   FX templates: 0.   Templates edited: none.
- Mobile check (MenuButton forced visible only inside the check's temporary clone, phone rest state): 772x332 issues 0, 844x332 issues 0, 1920x1022 issues 0 (hidden), passes 1.   Console clean: yes.
- Replay chunk: T-Interactive/games/voxelwars/ui/31-phone-menu.luau.
  - Edit mode, idempotent (destroys and rebuilds MenuButton only).
  - Needs ui/20-restyle.luau first; asserts it.
  - Copies LeftGrid.ClassesButton, takes GoalChip's colour, and keys icons through UIKit.SetIcon as 20-restyle does.
  - Same style as 30-icon3d.luau.

Tree (saved; absolute sizes measured at the phone content size 772x332 and 844x332, which are identical):
MenuButton (TextButton): P{0,14,0,56} S{0,52,0,52}, AnchorPoint (0,0), RelativeXY, Visible=false, BackgroundColor3 #0f2a3a (GoalChip's), BackgroundTransparency 0, Text "", AutoButtonColor true, @KitPress=true. At phone size: 52x52 at (14,56).
  Border (UIStroke): 3.0, #000308, Border mode (the tile's own)
  UIAspectRatioConstraint: 1
  UICorner: (0,10)
  Layers (Frame): full size, Z -6
    StudOverlay (ImageLabel): rbxassetid://71741001214360, Tile 21x21, ImageTransparency 0.60 (the station tiles use 0.25 on a bright face; 0.6 keeps the studs quiet on the dark chip), Z -5
      UICorner: (0,10)
  MiniIcons (Frame): P{0,0,0,0} S{1,0,1,0}, transparent, Z 1. At phone size: 52x52.
    Icon_Classes (ImageLabel): P(0.08,0.08) S(0.4,0.4), Fit, @IconKey=Classes, rbxassetid://17368087730. At phone size: 20x20 at (18,60).
    Icon_Locker: P(0.52,0.08), @IconKey=Locker, rbxassetid://15402958715. At phone size: 20x20 at (41,60).
    Icon_Upgrades: P(0.08,0.52), @IconKey=Upgrades, rbxassetid://110770057885112. At phone size: 20x20 at (18,83).
    Icon_Index: P(0.52,0.52), @IconKey=Index, rbxassetid://127110909372919. At phone size: 20x20 at (41,83).
  Label (TextLabel): P{0.5,0,1,1} S{1.4,0,0.3,0}, AnchorPoint (0.5,0), FredokaOne, TextScaled, UITextSizeConstraint 14-15, TextOutline 1.5 black. Text "Menu". At phone size: 72x15 at (3,109), 15 pt, fits.
  Badge (Frame): P{1,0,0,0} S{0.42,0,0.42,0}, AnchorPoint (0.65,0.35), #e5372f, Z 4, Visible=false, Border 2.0 #000308, UICorner 0.5
    Count (TextLabel): Text "", UITextSizeConstraint 14-18, Z 5. With a sample "3": 21x21 at (51,48), fits.
The source LeftGrid.ClassesButton is unchanged after the build: Icon, gradient, "Classes", badge and #ffffff all still read as before.

Verification:
- Read-back: every property above was read back after the build.
- Play look (DevPlayLock "phone-build", set and cleared; this client only; nothing saved):
  - MenuButton shown with a sample badge "3".
  - BindTree gave it its press UIScale, from the cloned KitPress.
  - All four icons IsLoaded=true.
  - They stay flat images: no Assets.Models exist for Classes/Locker/Upgrades/Index, so Icon3D does not mount them.
  - Capture judged: the icons read clearly (swords, backpack, green arrow, blue book), the stud texture is quiet, and the "Menu" label and badge are readable.
- After play: Studio is back in Edit, the lock is cleared, the saved MenuButton is still Visible=false, LeftGrid is untouched, and the console is clean.

PRINCIPLES CHECK:
- 1 World first: PASS — on phones one tile replaces four plus two toggles; the stations still stand in the town.
- 2 Show, don't tell: PASS — the tile shows the four station pictures it opens; "Menu" only confirms.
- 3 Every action answers back: PASS — the kit press scale (KitPress) and the kit click sound are already bound. The tray's pop and leave motion is the scripter's, per the handoff.
- 4 One clear goal: PASS — not affected; GoalChip is unchanged.
- 5 The fair is alive: PASS — it frees the left third of the phone screen at rest (once the phone rows land).
- 6 Players' words: PASS — "Menu", plus a badge number.
- 7 Phone first: PASS — 52x52 target, 15 pt label, inside the content at 772 and 844, out of the jump zone and the thumbstick start area. One cosmetic edge case is in ISSUES #1.
- 8 Calm, kind and honest: PASS — nothing paid; the badge shows only real counts.
- 9 Test hooks never shape the UI: PASS — stable Names (MenuButton, MiniIcons, Icon_<Station>); state belongs in the HubHud attributes PhoneTray and PhoneLayout (scripter).

HANDOFF:
- none (no Handoff out given). These lines are for luau-scripter: 1 element, 1 moment (the tray), 0 open questions.
- HubHud.MenuButton <- Theme.Phone HubHud row "MenuButton" { Visible = true }, phone only : a tap toggles the tray (LeftGrid at (0,88,0,56) plus AudioToggles at (0,226,0,56), vertical); sets HubHud attribute PhoneTray. MetaUI.wireHud does not know it (it is not in HUD_BUTTONS, MetaUI.luau:83), so wire it explicitly near :1460 | motion pop (tray in), leave (tray out) | sound UiClick (kit click, automatic) | fx none
- HubHud.MenuButton.Badge / Badge.Count <- Badge_Classes + Badge_Upgrades + Badge_Index (sum), in the renderHud badge loop (MetaUI.luau:1359) : shown when the sum > 0, hidden while the tray is open; write the count with UIKit.SetText; RewardFx.Bump on a rise with Polish | motion pop (Bump) | sound none | fx none
- HubHud.MenuButton.MiniIcons.Icon_Classes / Icon_Locker / Icon_Upgrades / Icon_Index <- static IconKey : no run-time work; flat images (no 3D models for these keys) | none | none | none
- HubHud.MenuButton.Label <- static "Menu" | none | none | none

ISSUES:
#1 [LOW]: The Menu badge's top edge touches the wallet's border on a phone
Location: StarterGui.HubHud.MenuButton.Badge (at phone size, y 48..70) vs HubHud.Wallet (bottom at y 48, plus its 2 pt stroke)
Expected: a clear gap.   Actual: the badge, when shown, overlaps the wallet's bottom stroke by about 2-4 pt. The tile and its label do not overlap anything (checked at 772 and 844).
Impact: cosmetic only. The badge is drawn on top (Z 4), as the Chests badge overlaps its neighbours. This only happens on desktop-size wallets in the capture; Menu never shows on desktop.
Fix: architect / luau-scripter — optional: if Aiden's phone shows it, set the MenuButton row's Position to (0,14,0,60). The saved Position stays (0,14,0,56) as specified.

WAITING ON AIDEN:
- None

READY FOR REVIEW
