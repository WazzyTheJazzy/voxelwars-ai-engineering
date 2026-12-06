=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 "Wardrobe", build step 2a (the dressing room), Build Order step 2
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), re-listed at start, Edit mode
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-wardrobe-build.md
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md (sections 5, 6 and the Build Order); design source is the locked board and spec, reports/v1/experience-designer-wardrobe-board.md (Aiden approved it "as shown", 2026-11-11), and wardrobe-board/render/stage.py room_a
Mode: build

SUMMARY: Juniper's Dressing Room now exists in the place, and nothing in it is live. ReplicatedStorage.Assets.Wardrobe holds the enclosed room, the turntable, the mannequin, the easel with its TOP KILLS rows, the dummy and the lights, all built from WorldKit pieces and plain Parts (153 parts, 12 WorldKit pieces). LockerPanel has three new hidden containers (the Locker list / phone sheet, the stage controls and K2's empty offer sheet), and Templates has a new WardrobeCard. Every existing Locker instance is byte-identical before and after. Both chunks are idempotent. The ui/33 chunk ran twice and gave the same tree; world/47 rebuilds by construction.

BUILT:
- Stage: ReplicatedStorage.Assets.Wardrobe (Model, PrimaryPart Origin): 153 BaseParts, 12 WorldKit pieces, the shell closed on all six sides, 0 lights enabled, 0 scripts/Sounds/Kit* attributes/tags. File: T-Interactive/games/voxelwars/world/47_wardrobe_stage.luau
- GUI: no new ScreenGuis. The new containers sit in HubPanels (CoreUISafeInsets), under LockerPanel: WardrobeList (Side layout), StageControls and WardrobeOffer, all Visible = false, plus HubPanels.Templates.WardrobeCard (Visible = false). File: T-Interactive/games/voxelwars/ui/33-wardrobe.luau
- Elements: 479 instances (163 GuiObjects), 31 buttons, 84 text labels.   FX templates: 0 (sparkle and ring use existing pieces)   Templates edited: none (WardrobeCard is new; ItemCard is untouched)
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 2   Console clean: yes (0 errors or warnings outside another session's VWDUMP mirror lines)

CHUNK RUNS (verbatim):
world/47_wardrobe_stage.luau, run once in Edit:
```
parts 153 worldkit 12 anchors ok shell closed
shell 30, curtain 20, podium 16, turntable 32, ring 24, mannequin 4, easel 4, lights 2, props 15 parts in 11 pieces, dummy 1, anchors 5 | board rows: MapleMauler 121px, You 34px, PixelPike 81px | problems: none
```
This differs from the contract's expected `parts ~160 worldkit 14` in two ways:
- **parts 153, not ~160.** The turntable is row-merged into 32 parts, not ~39: each row is a rim run, a velvet run and a rim run, and the two end rows are all rim. The WorldKit pieces also lose their four invisible Collision_* boxes, because CanCollide is off in the room, so those boxes would only cost parts.
- **worldkit 12, not 14.** The contract's own list has 11 props plus the Training_Post dummy, which is 12. No piece the contract names is missing.

ui/33-wardrobe.luau, second run (the first run gave the same tree without TraySpacer, 2009 -> 2486):
```
created 4/4: LockerPanel.WardrobeList, LockerPanel.StageControls, LockerPanel.WardrobeOffer, Templates.WardrobeCard
HubPanels descendants 2486 before, 2009 without the room, 2488 after (+479): WardrobeList 318, StageControls 58, WardrobeOffer 81, WardrobeCard 22; 31 buttons, 84 text labels
LockerPanel/Templates existing rows 283 before, 283 after, byte-identical
Side layout: 1920x1022 small 0 outside 0 | 1280x662 small 0 outside 0
problems: none
```
That run's own checks:
- the fingerprint of every existing LockerPanel and Templates instance;
- no IconKey or Sample attribute;
- no TextBox, Sound, script, KitFamily or KitStandIn;
- none of the 17 old-Locker lookup names;
- every room container hidden;
- the K2 child names;
- every text at least 14 px;
- the Side layout at two desktop content sizes: every button at least 44 x 44, and every shown box inside the content.

INSTANCE TREES (paths; decor children such as UIGradient, UICorner, Border, StudOverlay, GlossStripe, TouchMin, TextOutline and the kit Label are left out):
```
ReplicatedStorage.Assets.Wardrobe                Model, PrimaryPart Origin (0,0,0) = floor-top centre; front (camera side) -Z
  Origin, Anchor_Clone (0,1,0) look -Z, Anchor_Dummy (-5.6,0,-1.2) look at podium, Anchor_Board (-8.5,0,3), Anchor_Mannequin (8,0,5) look -Z
  Shell (Folder, 30)        Floor (VW_Planks), BaseCourse_Back/_Left/_Right (VW_Stone), WallBack/WallLeft/WallRight/WallFront (#E6D2A8),
                            Ceiling (#5A3A22), Beam_BackPost_1..6, Beam_BackRail_Low/High, Beam_LeftPost_1..3, Beam_RightPost_1..3,
                            Beam_LeftRail_Low/High, Beam_RightRail_Low/High, Beam_Ceiling_1..3 (#4A2E1B)
  Curtain (Folder, 20)      Strip_01..16, Valance, ValanceLip, Column_Left, Column_Right
  PodiumBase (Folder, 16)   Base_R01_1 .. Base_R16_1 (r 4, y 0..0.5)
  Turntable (Model, 32)     Top_Rnn_s (r 3.25, y 0.5..1.0, gold rim); PrimaryPart Top_R07_1 with PivotOffset, GetPivot() == Origin
  WearRing (Folder, 24)     Cube_1..Cube_24, 0.5 cubes #FFC83D, Transparency 1, r 4.3, y 1.0; Cube_1 at -Z (front), then toward +X every 15 deg
  Mannequin (Model, 4)      Base, Post, Torso (1.5 x 2.25 x 0.75 at (8, 4.125, 5), identity rotation = faces -Z), Neck; GetPivot() == Anchor_Mannequin
  Easel (Model, 4)          Board (4 x 3 x 0.2, centre (-8.5, 4.4, 3), tilted back 8 deg, front -Z), Leg_Left, Leg_Right, Leg_Back; GetPivot() == Anchor_Board
    Board.BoardGui          SurfaceGui Front, PixelsPerStud 50 (200 x 150), LightInfluence 0: Face, Header "TOP KILLS",
                            Row1..Row3 (Frame: UICorner, FrameStroke UIStroke 3 px #000308, Name 22 px, Value 22 px)
  Lights (Folder, 2)        KeyLight.Key (SpotLight #FFE7C4, 42 deg, 26, 0.6), RimLight.Rim (SpotLight #FFC46B, 40 deg, 22, 0.5), both Enabled false
  Props (Folder, 11 pieces, 15 parts)
                            Wardrobe_8_Left (11.5,0,8.4), Wardrobe_8_Right (-11.5,0,8.4), Bookshelf_Tall (+X wall, z -6), Mirror_Wall (-X wall, z -7.5),
                            Rug_Woven_10 (0,0,-8), Sconce_Candle_1..4 (back wall; each Sconce_Candle_Pane.Glow PointLight, Enabled false),
                            Fabric_Rack (-X wall, z 1.5), Chair_Wood (13.5,0,0.5 facing the podium)
  Dummy (Model, 1)          Training_Post mesh; GetPivot() == Anchor_Dummy.CFrame (LookVector toward the podium)

StarterGui.HubPanels.LockerPanel.WardrobeList    Frame, hidden, Active, Z4, Side: AnchorPoint (1,0) Pos (1,-8,0,8) Size (0.31,0,1,-16);
                                                 UISizeConstraint 380..560 x 0..10000; Locker surface (gradient, 12 px corner, border, studs)
  Handle (TextButton 64x44, hidden, Pos (0.5,-32,0,-28)) > Grip (Frame 40x5)
  HeaderFill, Header (the Locker title bar look: Icon, Title "LOCKER", WalletPills.Gold.{Icon,Amount}, WalletPills.Gems.{Icon,Amount}), HeaderLine
  Groups (Frame 48, UIListLayout H) > LookTab, NameTab, EffectsTab (TextButton: Icon, Label, Dot)
  Sections (ScrollingFrame 48, X) > SkinChip, HairChip, EyesChip, HeadChip, OutfitChip, CapeChip (shown),
                                    NameColorChip, TitleChip, FrameChip, KillMessageChip, DropTrailChip, KillFxChip, AuraChip, WinFxChip (hidden)
                                    (TextButton 44 tall, >= 52 wide: Label, Dot)
  RoomHint (TextLabel 15 px)
  CardGrid (ScrollingFrame, UIPadding 4, UIGridLayout CellSize (0.5,-4,0,86), CellPadding 8x8)   run time: ItemCard_<Id>
  TryOnTray (Frame 52, UIListLayout H) > TraySpacer (LayoutOrder 999, UIFlexItem Fill), WearAllButton (LayoutOrder 1000)   run time: TrayChip_<Slot>
  ActionBar (Frame 132) > ItemName (17 px), ItemLine (14 px), ItemNote (14 px, wraps), MainButton (56 tall), SecondaryButton (44 tall)
StarterGui.HubPanels.LockerPanel.StageControls   Frame, hidden, full panel, BackgroundTransparency 1, Active false, Z6
  CloseButton (UIKit.CloseX 46x44, AnchorPoint (1,0), Pos (1,-14,0,14)), FrontButton, SideButton, BackButton (96x44),
  MatchLookToggle (220x44: State TextLabel "Off", Label "In a match as Brawler"), TurnHint (TextLabel 16 px), FeedLine (copy of KillFeed.Line1, hidden)
StarterGui.HubPanels.LockerPanel.WardrobeOffer   Frame, hidden, Active, Z5, WardrobeList's footprint; attributes OfferSource "", OfferId "", Prompted true, OpenedFrom ""
  BackButton (44x44), OfferName (17 px), OfferLine (14 px), Chips > Chip1..Chip4 (Frame 44: Icon, Label, State),
  PriceRow > GemButton, RobuxButton (56 tall), AltLink (44 tall), all hidden, each with Label
StarterGui.HubPanels.Templates.WardrobeCard      TextButton 189x86, hidden: Icon (ImageLabel, UIAspectRatioConstraint 1) > Lock (hidden),
                                                 ItemName, Rarity, State, NewBadge ("NEW", hidden), Border (UIStroke); inner layout in Scale
```
Counts: HubPanels 2009 -> 2488 descendants (+479). WardrobeList 318, StageControls 58, WardrobeOffer 81, WardrobeCard 22 (each count includes its root). The stage has 153 BaseParts (under the 200 target and the 300 cap); Workspace.Map is unchanged.

LOOK (one capture each, recorded):
- **Stage.** A temporary clone under the Edit camera, removed afterwards, seen from the Full shot's side. The warm room reads as the board's room: the velvet turntable with its gold rim, the curtain, the wardrobes, the bookshelf, the mirror side, the mannequin, the dummy and the rug. The easel's TOP KILLS rows read cleanly at 22 px.
- **Room GUI.** A temporary preview ScreenGui with six sample cards, over the stage. While it was up, HubHud.Enabled was set false; it was restored to true and the preview deleted (0 leftovers). The desktop list matches the board's Cape frame: Look, Name and Effects with icons, the chips, the hint, two columns of cards with lock and NEW marks, the tray, the action bar with Wear and Back to mine, and Close at the header's end. The stage shows Front, Side and Back and the "In a match as" switch.

PRINCIPLES CHECK:
- 1 World first: PASS — the Locker becomes a place: an enclosed room in the town's own pieces and materials. The list holds only the real list of items, and every stage control sits over the stage.
- 2 Show, don't tell: PASS — the turntable, mannequin, easel rows, dummy and feed line are the places where each slot is shown. Card wells carry no IconKey and are left for Icon3D/KitAssets to fill at run time, so no voxel model can mount on them by accident.
- 3 Every action answers back: PASS (structure) — a kit button gets KitPress (UIKit's press motion), and the WearRing's 24 cubes are in place. The sounds are rows the Game Master adds; the keys stay silent until then, as the contract says.
- 4 One clear goal: PASS — the ActionBar's MainButton is the one "next" (Wear, or a source). The HUD goal chip is hidden by the room (M6).
- 5 The fair is alive: PASS (structure) — four candle Glow lights, the key and rim lights and the mannequin are ready. Flicker, idle variety and RoomTone are run-time work.
- 6 Players' words: PASS — the saved copy reads "Wear", "Back to mine", "Wear all (2)", "Common · owned", "Drag to turn you", "In a match as Brawler" and "You sent Practice Dummy flying". No engine words appear, and K2's price labels are saved empty rather than guessed.
- 7 Phone first: PASS (Side arithmetic run; Sheet is from the contract's rows). Every button is 44 x 44 or more and every text 14 px or more. HubPanels uses CoreUISafeInsets, so nothing sits in the top band. The phone sheet numbers are as follows:
  - Collapsed cover is 39.3% at 772 and 39.0% at 844 (budget 40%).
  - The free stage is 64% (at least 55% needed).
  - MainButton sits in the freed jump corner, and Front/Side/Back sit on the freed left edge. That is allowed because touch controls are off in the room.
  - ui/99's room block (luau-scripter, step 7) proves all of this on the real WardrobeLayout.
- 8 Calm, kind and honest: PASS — no countdown and no price is saved. The Robux and Gem buttons are hidden and empty until K2 loads a live price, and Close is as large as any action.
- 9 Test hooks never shape the UI: PASS — every element a script or test touches has a stable Name and attributes (contract section 6). No visible text is a hook.

HANDOFF:
- none written to a separate file (no `Handoff out:` was given); this block is the handoff. 4 containers, 9 moments wired by the contract, 4 open questions (ISSUES #2-#5).
- **Paths, not recursive names.** These names repeat inside the room: `BackButton` (StageControls.BackButton turns to Back; WardrobeOffer.BackButton leaves the offer), `Icon`, `Label`, `State`, `Dot` and `TouchMin`. Always address an element by its full path from LockerPanel, never with FindFirstChild(name, true).
- **Kit look at run time.** Write text through UIKit.SetText and states through UIKit.SetButtonState, using "Normal" (lime) for the selected item and "Owned" (blue) for the rest. Header.Title is in the Title font, so SetText upper-cases it. Card wells and offer chip icons are saved with Image "", and no saved ImageLabel carries IconKey.

Stage (ReplicatedStorage.Assets.Wardrobe):
- Wardrobe <- WardrobeStage.Load : clone once, PivotTo(Theme.Wardrobe.StagePosition) (pivot = Origin) | motion none | sound RoomTone | fx none
- Turntable <- WardrobeStage.TurnTo/TurnBy : PivotTo(stage:GetPivot() * CFrame.Angles(0, yaw, 0)); its pivot is Origin, so it turns in place | motion ease-cam 0.6 s (buttons), glide 0.35 s (drag) | sound TurnTick, Swish | fx none
- Anchor_Clone <- WardrobeStage.Enter : the clone's feet (y 1 = turntable top), facing -Z | motion ease-cam (open pull-in) | sound none | fx none
- WearRing.Cube_1..24 <- WardrobeStage.Ring : saved Transparency 1, Cube_i at angle (i-1)*15 deg, radius 4.3, y 1.0; up 1.5 and back in 0.6 s | motion pop | sound Wear | fx none
- Mannequin <- WardrobeStage.Load : Wear.Attach(Mannequin, "Cape", Meta.Wardrobe.MannequinCape); Mannequin.Torso is a rig-sized torso facing -Z, and "Torso" is its exact name | motion float (cape sway) | sound none | fx none
- Dummy <- SetChip (Fx shots) : parented only on the Fx chips; GetPivot() already equals Anchor_Dummy.CFrame (LookVector to the podium), so PivotTo(Anchor_Dummy.CFrame) is a no-op | motion none | sound Kill (reused) | fx none
- Easel.Board.BoardGui.Row2 <- SetFrame : Row2.Name.Text = DisplayName, and UIKit.SetFrameStroke(Row2, frame.Color) recolours `FrameStroke`. SetFrameStroke(row, nil) destroys the stroke, so pass the neutral #000308 to reset rather than nil | motion pop | sound TryOn | fx none
- Easel.Board.BoardGui rows: 22 px text on a 130 px name column, so DisplayNames over ~12 characters truncate with "...". Theme.Wardrobe.Board.RowStuds 0.44 matches 22 px / 50 pps exactly.
- Lights.KeyLight.Key, Lights.RimLight.Rim, Props.Sconce_Candle_1..4.Sconce_Candle_Pane.Glow <- WardrobeStage.Enter/Leave : Enabled true at the cut, false at Leave; saved Brightness Key 0.6 and Rim 0.5; candles get Theme.Wardrobe.Lights.Candle 0.5 and range 8 | motion candle wobble (Meta.Hub.World.Glow.Wobble) | sound RoomTone | fx none
- Room frame for SolveShot: interior X -18..18, Y 0..22, Z -18..11; walls' inner faces are at x +-17.6, z -17.6 and z 10.2; the beams' faces are at x +-17.0 and z 9.6. Props: the bookshelf at x 15.2..17.0 (z -9.15..-2.85, y 0..9), the mirror at x -17.0..-16.4 (z -10.3..-4.7, y 2.2..9.8), and the wardrobes' fronts at z 6.0 (x +-7.2..+-15.8, y 0..8).

GUI (StarterGui.HubPanels.LockerPanel):
- WardrobeList <- WardrobeLayout.Enter/Apply : Visible, and the Side / Sheet rows; Side is saved | motion settle in, leave out | sound UiOpen/UiClose | fx none
- WardrobeList.Handle <- Sheet layouts only : tap toggles LockerPanel attribute Sheet | motion settle | sound UiClick | fx none
- WardrobeList.Header.WalletPills.Gold.Amount / .Gems.Amount <- WalletDisplay.Shown("HubGold"/"Gems") : as renderHubWallet does for the HUD | motion count | sound none | fx none
- WardrobeList.Groups.LookTab/NameTab/EffectsTab <- Wardrobe.Render : SetButtonState Normal (selected) or Owned, and .Dot.Visible while the group holds a NEW card. On the Sheet layouts they are icon-only buttons, 44 x 44 at x 8..152: hide .Label and centre .Icon (AnchorPoint 0.5,0.5 at 0.5,0.466); the saved Label has no room at 44 px | motion pop | sound UiTab | fx none
- WardrobeList.Sections.<Slot>Chip <- Wardrobe.Render : Visible = chip in the current group and WardrobeRules.ChipShown. KillFx, Aura and WinFx stay hidden in 2a. Label from Meta.Wardrobe.ChipLabels; Normal/Owned; .Dot | motion pop | sound UiTab | fx none
- WardrobeList.RoomHint <- Wardrobe.Render : Meta.Wardrobe.Hints[chip] (Notes go to ActionBar.ItemNote) | motion none | sound none | fx none
- WardrobeList.CardGrid.ItemCard_<Id> <- Wardrobe.Render : clones of Templates.WardrobeCard, as follows | motion stagger on open, pop on try-on | sound TryOn | fx RaritySparkle x12 at the seat
  - children: Icon (Icon3D target), Icon.Lock, NewBadge, ItemName, Rarity (the rarity colour), State;
  - the Border colour is cyan #3FE6FF while trying, Colors.SelectedSlot while worn, and the frame's colour on Frame cards;
  - on phones, at 134 x 56 with an icon, hide Rarity (board), and use the CellSize the contract gives.
- WardrobeList.TryOnTray : the run-time TrayChip_<Slot> children need LayoutOrder below 999; TraySpacer (999, UIFlexItem Fill) keeps WearAllButton (1000) at the right end. In the expanded pill, hide the chips and the spacer.
- WardrobeList.TryOnTray.WearAllButton <- Wardrobe.Render : Label is Copy.WearAll, or Copy.TrayPill in the expanded pill | motion pop | sound Equip + Wear (each) | fx WearRing once at the end
- WardrobeList.ActionBar.{ItemName, ItemLine, ItemNote, MainButton, SecondaryButton} <- WardrobeRules.ActionCase | motion pop | sound Equip + Wear (Wear), TakeOff | fx WearRing
  - ItemNote.Visible only when Note is set;
  - MainButton.Label plus SetButtonState, with Kind None hiding it;
  - SecondaryButton is hidden for None.
- StageControls.CloseButton <- Wardrobe.Close("close") : on both layouts | motion leave + wipe | sound UiClose, WardrobeClose | fx none
- StageControls.FrontButton/SideButton/BackButton <- TurnTo 0/90/180 : SetButtonState Normal on the facing one. The phone rows are 44 round (set UICorner.CornerRadius UDim.new(0.5,0) if you want the board's pills; the saved corner is 8 px) | motion ease-cam | sound UiClick + Swish | fx none
- StageControls.MatchLookToggle <- Wardrobe (Look group only) : State.Text "Off"/"On" and State.BackgroundColor3 #5B6375 off or Theme.Colors.ButtonLime on; Label.Text = Copy.MatchLook with the class Name | motion pop | sound UiClick | fx none
- StageControls.TurnHint <- the first open in a session : hide it after the first drag or Times.HintSeconds | motion leave | sound none | fx none
- StageControls.FeedLine <- KillMessage chip : Text from the row ({killer} DisplayName, {victim} Meta.Wardrobe.Feed.Victim); SetFrameStroke for a Frame try-on; on phones, Position/AnchorPoint from Theme.Phone.MatchHud.KillFeed | motion pop (push in) | sound none | fx none
- WardrobeOffer <- K2 (ShowOffer/HideOffer and the hook's Fill) : the attributes and children are exactly as the contract gives them; PriceRow buttons are hidden with empty Labels | motion settle/leave | sound UiOpen/UiClick | fx none

Names the contract left open, and the ones chosen:
- MatchLookToggle.State: a TextLabel "Off"/"On" on a pill, matching the other State labels.
- TryOnTray.TraySpacer: a new Frame with a UIFlexItem.
- Header decor siblings: HeaderFill and HeaderLine.
- Stage part names:
  - Shell: Floor, BaseCourse_*, Wall*, Ceiling and Beam_*, with "Left" = +X (screen left) and "Right" = -X;
  - Curtain: Strip_nn, Valance, ValanceLip, Column_*;
  - discs: Base_Rnn_s and Top_Rnn_s;
  - Easel legs: Leg_Left, Leg_Right, Leg_Back;
  - BoardGui background: Face;
  - Props: Wardrobe_8_Left/_Right, Sconce_Candle_1..4 (1 and 2 inner, 3 and 4 outer), and the rest by WorldKit key.

ISSUES:
#1 [LOW]: The contract's expected return line does not match its own piece list
Location: architecture-wardrobe.md section 5 and Build Order step 2 ("parts ~160 worldkit 14")
Expected: parts ~160, worldkit 14   Actual: parts 153, worldkit 12
Impact: none for the player. The section 5 table lists 11 props plus the dummy (12 pieces). The turntable merges its rim runs per row (32 parts, not ~39), and the four invisible WorldKit Collision_* boxes are dropped.
Fix: architect — world/47v W1 should expect "worldkit 12" and accept 153 parts (it checks only "<= 300"); no build change.

#2 [LOW]: Two of the four sconces cannot sit where the contract puts them
Location: ReplicatedStorage.Assets.Wardrobe.Props.Sconce_Candle_3 / _4
Expected: sconces at x +-15.5 with flames at about y 8, as in the board.   Actual: Wardrobe_8 is 8.6 studs wide at x +-11.5, so it covers x +-7.2..15.8 below y 8. A sconce at x +-15.5 would sit inside the wardrobe. The outer pair is raised above the wardrobes (flames at y 11.2); the inner pair keeps the board's flame height (y 7.6, as stage.py lights them).
Impact: small. The board's candles beside narrow wardrobes become candles above the two wide WorldKit wardrobes. They show in only the widest shots.
Fix: architect — accept, or narrow the wardrobes to ±10 with a 6-wide piece if the board's exact line matters. Nothing to change if accepted.

#3 [LOW]: TurnHint position: the contract's row and the approved board differ
Location: StarterGui.HubPanels.LockerPanel.StageControls.TurnHint; architecture-wardrobe.md section 6 layout table ("TurnHint | centre of the free area")
Expected (board, desktop Cape frame): "Drag to turn you" sits just above Front/Side/Back, below the clone.   Actual: it is saved at the contract's spot, the centre of the free area (0.345,-4,0.5,-30), which is over the clone's torso. WardrobeLayout's rows decide at run time.
Impact: for its first 4 seconds the hint covers the thing the player is looking at.
Fix: architect — choose. My recommendation is the board's spot, the bottom of the free area just above Front/Side/Back (AnchorPoint (0.5,1), Y offset H-68 on desktop). It is not a stated deviation, so I did not pick it myself.

#4 [LOW]: Theme.Wardrobe.Room.CameraBox reaches into two props
Location: Theme.Wardrobe.Room.CameraBox X -16.5..16.5 (contract Config) against Props.Bookshelf_Tall (x 15.2..17.0, z -9.15..-2.85) and Props.Mirror_Wall (x -17.0..-16.4, z -10.3..-4.7)
Expected: a clamped camera never sits inside furniture.   Actual: a camera clamped to the box's X faces at those Z ranges would be inside the bookshelf or 0.1 stud into the mirror. My projections of the Full, Trail and Frame shots stay clear, so only an extreme Zoom or clamp reaches them.
Impact: an edge-case shot through a bookshelf.
Fix: architect — CameraBox X -15..15 (the walls' beams are at +-17), or keep it and add "camera not inside a Props bounding box" to C133 Shots.

#5 [LOW]: The easel can show three ranked rows only without rank numbers
Location: Easel.Board.BoardGui (4 x 3 studs at 50 pps = 200 x 150 px; rows 22 px = Theme.Wardrobe.Board.RowTextSize)
Expected (board sketch): "1  MapleMauler  42" with a rank number.   Actual: Name + Value only. At 22 px a 130 px name column holds about 12 characters ("MapleMauler" measures 121 px); a rank number would cut that to about 9.
Impact: minor. A long DisplayName truncates with "...", and the board's rank digits are missing.
Fix: architect — accept, or make the board 5 x 3 studs (the shots' Board box would grow). Not changed here.

#6 [LOW]: The saved room GUI is larger than the contract's estimate
Location: HubPanels: +479 instances (163 GuiObjects) against architecture-wardrobe.md "StarterGui (saved GUI objects) ~75"
Expected: about 75.   Actual: 163 GuiObjects. Each kit button carries the house decor (UIGradient, studs, gloss, border, corner, TouchMin, thick label with outline and constraint), as every restyled HubPanels button does.
Impact: none in play (it is hidden and copied once into PlayerGui).
Fix: none needed; ui-designer may trim the decor in its polish pass.

#7 [LOW]: The Sections strip clips its chips' strokes by 1 px
Location: WardrobeList.Sections (ScrollingFrame 48 tall; chips 44 tall with a 3 px outside Border)
Expected: a full stroke.   Actual: 1 px of stroke is clipped top and bottom.
Impact: cosmetic.
Fix: ui-designer — Sections 50 tall (the contract says 48), or a 2 px stroke on chips.

WAITING ON AIDEN:
- None (no new gate). The architect's two studio_ui asks still stand: save the place after review and play proof, and the frames session.

Run notes:
- No play session was started.
- Nothing was saved, published or committed (the Game Master commits world/47_wardrobe_stage.luau and ui/33-wardrobe.luau).
- No upload, insert or generate call was made.
- The two temporary previews (a stage clone under the Edit camera and a preview ScreenGui in StarterGui) were deleted, with 0 leftovers.
- HubHud.Enabled was restored to true.

READY FOR REVIEW
