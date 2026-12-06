<!-- Filed by the Game Master, 2026-11-10, from workflow wf_c54cc920-029 (touch-button placement). The agent could not write report files; the text below is its returned result, verbatim. -->

## DECISION

Phones: the five touch controls form one arc around the engine's jump button, which stays where the engine puts it at (1,-95,1,-90), in the BedWars style. This covers 772 and 844 x 332 and the common Android sizes from 780 to 915 wide and 302 to 354 tall. Action is 72 pt because it is the busiest button (tap to swing, hold to break or draw the bow), and it sits up-left of jump, where the right thumb rests. Sprint (56) moves under Action, left of jump. Crouch (56) moves above jump. Use (64) sits at the right edge above Crouch. Bridging is then: tap Crouch, slide up 12 pt, hold Use. In a fight, jump, Sprint, Crouch and Use are each one roll of the thumb from Action. Every gap between controls is 12 pt or more, and nothing touches the hotbar or the centre window. To give Use the right edge, the match InfoPanel (beds, stats, resources) moves to the top left, its Lobby button moves onto the top line to its right, and the kill feed moves to the top right. The hub layout stays as it is, and the new Sprint and Crouch places pass there. Two consequences: (1) Training's own HUD is built in code at the top left, so it needs the phone rows below, applied through a 6-line TrainingPanel hook (luau-scripter). (2) When a player opens the Roblox chat window, it now covers the team panel instead of the kill feed. I rejected keeping the panel in place with a squeezed three-button row under it. That row passes at 332 tall but lands on the panel on 302-tall Galaxy S phones (780 and 800 x 302 measured). Tablets (not IsPhone): Sprint and Crouch stay where the engine puts them, so Action and Use form one line at the right edge. Action is left of Use, as on a phone. The line sits just above the engine's two ContextActionService slots, about 85 pt lower than the build's places and closer to a thumb on the jump button. Not proven on a device: a PC session cannot draw touch controls, so the engine-button geometry is modelled. It matches the v451 phone screenshot within 6 pt. Aiden's phone run has to confirm it, and nothing is verified on a tablet.

## THEME ROWS

All in ReplicatedStorage.Shared.Theme (src-mirror Theme.luau, line numbers at 209a6c3b). Tabs as in the file. StyLua column 100: every code line below fits.

1) Theme.Touch, tablet places (lines 1135-1148)
CURRENT:
	-- The two touch buttons (Controllers.TouchActions), in MatchHud's TouchActions frame on phones and tablets. These
	-- are a tablet's places: the right edge under the InfoPanel and above the engine's ContextButtonFrame (its right 30%
	-- and lower half: jump, Sprint, Crouch). A phone takes Theme.Phone.MatchHud's TouchActions rows. Sizes are points.
	Touch = {
		Action = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -24, 0.5, -36),
			Size = UDim2.fromOffset(72, 72),
		},
		Use = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -108, 0.5, -40), -- left of Action, centred on the same line
			Size = UDim2.fromOffset(64, 64),
		},
NEW:
	-- The two touch buttons (Controllers.TouchActions), in MatchHud's TouchActions frame on phones and tablets. These
	-- are a tablet's places: one line at the right edge, Action left of Use as on a phone, under the InfoPanel and just
	-- above the two slots the engine gives Sprint and Crouch in its ContextButtonFrame (right 30%, lower half; slots
	-- 60 and 70 px below its top), so a thumb on the jump button reaches them. A phone takes Theme.Phone.MatchHud's
	-- TouchActions rows. Sizes are points.
	Touch = {
		Action = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -104, 0.5, 50),
			Size = UDim2.fromOffset(72, 72),
		},
		Use = {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -28, 0.5, 46), -- right of Action, centred on the same line
			Size = UDim2.fromOffset(64, 64),
		},

2) Theme.Touch.IconPosition (line 1155). This fixes a 1 px icon/label overlap that P.check flags in both buttons today, at 56 pt too.
CURRENT:
		IconPosition = UDim2.fromScale(0.5, 0.42),
NEW:
		IconPosition = UDim2.fromScale(0.5, 0.4), -- ends at 0.66, where the label starts

3) Theme.Touch.LabelSize (line 1158, comment only)
CURRENT:
		LabelSize = UDim2.fromScale(0.86, 0.3), -- 16.8 px on the smallest, 56 px button
NEW:
		LabelSize = UDim2.fromScale(0.86, 0.3), -- 19.2 px on the smaller, 64 px button

4) Theme.Phone.MatchHud.InfoPanel (line 1216), one row becomes two
CURRENT:
			InfoPanel = { Position = UDim2.new(1, -4, 0, 4) }, -- outside the centre window at 772 and 844
NEW:
			-- Top left on a phone, so the right edge belongs to the thumb (touch buttons, Sprint, Crouch, jump): 8..204 x
			-- 4..148, outside the centre window from 772 wide. Its Lobby button moves to its right on the top line (210..282).
			InfoPanel = { AnchorPoint = Vector2.zero, Position = UDim2.fromOffset(8, 4) },
			["InfoPanel.LobbyButton"] = {
				AnchorPoint = Vector2.zero,
				Position = UDim2.new(1, 6, 0, 0),
			},
(The TeamRow*.TeamName and TeamRow*.BedState rows stay as they are.)

5) Theme.Phone.MatchHud.KillFeed (lines 1223-1224)
CURRENT:
			-- Top left, clear of the Lobby button on a notched iPhone; MetaConfig MatchHud.KillFeedLinesPhone lines.
			KillFeed = { AnchorPoint = Vector2.zero, Position = UDim2.fromOffset(8, 4) },
NEW:
			-- Top right, above the touch buttons (Use starts at H - 236); MetaConfig MatchHud.KillFeedLinesPhone lines.
			KillFeed = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4) },

6) Theme.Phone.MatchHud TouchActions rows (lines 1225-1238)
CURRENT:
			-- The touch buttons (TouchActions) on the top line, about the middle, above the centre window and out of the
			-- touch and thumb zones: the right side is the InfoPanel down to y 148 and the touch zone from 152. The Lobby
			-- button's left edge is W - 82 - 0.59H and the kill feed ends at x 268, so at 772 x 332 the pair spans 321..441
			-- (53 px short of Lobby), and even at 667 x 317 it fits between the two.
			["TouchActions.Action"] = {
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.new(0.5, -1, 0, 6),
				Size = UDim2.fromOffset(56, 56),
			},
			["TouchActions.Use"] = {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(0.5, -9, 0, 6),
				Size = UDim2.fromOffset(56, 56),
			},
NEW:
			-- The touch buttons (TouchActions) round the jump button, Bed Wars style. Action (72) sits up-left of jump where
			-- the right thumb rests (W-176..W-104 x H-176..H-104); Use (64) sits at the right edge over Crouch (W-92..W-28 x
			-- H-236..H-172), so bridging is tap Crouch, slide up, hold Use. With Config.Stance.Phone every gap is 12 px or
			-- more and nothing reaches the centre window or the hotbar, at every phone size measured down to 780 x 302.
			["TouchActions.Action"] = {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -104, 1, -104),
				Size = UDim2.fromOffset(72, 72),
			},
			["TouchActions.Use"] = {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -28, 1, -172),
				Size = UDim2.fromOffset(64, 64),
			},

7) NEW table Theme.Phone.TrainingHud. Insert after MatchHud's closing line 1239 "		} :: { [string]: { [string]: any } }," and before Phone's closing "	},".
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left, so the Training button sits right of its Lobby button on the top line (290..440 x 4..52) and
		-- the meter under the panel (8..158 x 152..236; a Card, not Active, so the thumbstick still starts through it).
		TrainingHud = {
			OpenButton = { Position = UDim2.fromOffset(290, 4) },
			DpsMeter = { Position = UDim2.fromOffset(8, 152), Size = UDim2.fromOffset(150, 84) },
		} :: { [string]: { [string]: any } },
It needs code (luau-scripter). TrainingPanel.luau does not require Theme yet, so add local Theme = require(Shared:WaitForChild("Theme")). After UIKit.BindHoverTree(root) in its Init, add:
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(root, Theme.Phone.TrainingHud)
		else
			UIKit.RestorePhoneRows(root)
		end
	end)
Without this hook, on a phone in Training the TrainingHud (DisplayOrder 6) draws its Training button and meter over the left 150 px of the moved InfoPanel.

## CONFIG ROWS

ReplicatedStorage.Shared.Config, Config.Stance.Phone (Config.luau lines 568-569). Tabs as in the file.
CURRENT:
			SprintPosition = UDim2.new(1, -88, 1, -156), -- 10 px above jump
			CrouchPosition = UDim2.new(1, -164, 1, -83), -- 13 px left of jump
NEW:
			SprintPosition = UDim2.new(1, -164, 1, -83), -- 13 px left of jump, under Action
			CrouchPosition = UDim2.new(1, -88, 1, -160), -- 14 px above jump, under Use
ButtonSize (56x56) and RetryFrames (10) stay as they are. The two buttons swap places, and Crouch sits 4 px higher than Sprint did, giving 14 px clear of jump. In the hub the pair covers the same corner as today and passes.

ReplicatedStorage.Shared.MetaConfig, line 1040 (comment only):
CURRENT:
		KillFeedLinesPhone = 2, -- while UIKit.IsPhone(): the feed sits top left (Theme.Phone.MatchHud)
NEW:
		KillFeedLinesPhone = 2, -- while UIKit.IsPhone(): the feed sits top right (Theme.Phone.MatchHud)

Config.Training.Panel stays as it is (desktop and tablet places). Phones get Theme.Phone.TrainingHud through the TrainingPanel hook.

## BUDGET

Touch-device match budget, phones at 772 and 844 x 332:
- The HUD keeps its budget, measured on the HUD alone: 26% or less at rest, 30% or less with two feed lines.
- The two touch buttons get their own budget as controls: 4% or less of the content area. At 72 and 64 pt they measure 3.62% at 772 and 3.31% at 844.
- Every control is at least 56 pt and at least 8 pt from every other control, including jump, Sprint and Crouch (12 pt measured).
- No control sits on a HUD box, and all stay inside the content area.
- The centre window must stay at 0 px with the buttons counted.
- HUD and buttons together come to at most 30% at rest and 34% with the feed.

Reasons:
- The engine's own touch controls (thumbstick, jump) were never counted as clutter, and these two buttons replace the mouse.
- One raised number, like the scripter's option (a) of 28/32, would let the HUD grow into the buttons' share without anyone seeing which one grew. A separate cap still stops a third button or bigger ones.
- Option (b), hiding the XpBar, is not needed and would remove feedback.

Measured:
- 772: HUD 24.74% at rest and 28.59% with the feed. With the buttons, 28.36% and 32.21%. PASS.
- 844: HUD 22.63% and 26.18%. With the buttons, 25.94% and 29.49%. PASS.

ui/99-mobile-check.luau:
- The BUDGET values stay as they are: { HubRest = 20, MatchRest = 26, MatchFeed = 30 }. On touch they now mean HUD only.
- Add: local CONTROLS = { MinSide = 56, MinGap = 8, MaxShare = 4 }.
- Model the engine controls as rectangles: jump 70x70 at (1,-95,1,-90), plus Sprint and Crouch from Config.Stance.Phone at ButtonSize.
- In measure(), paint descendants of TouchActions to their own grid. Report the HUD cover, HUD plus buttons, and the buttons' share against MaxShare.
- Exempt TouchActions from the touch-zone rule ("nothing drawn") and from P.check's jump-zone rule, and judge them by the CONTROLS rules instead.
- Optionally add a 667x317 run that is reported but not budgeted.
- This is the ui-designer's edit. The working copy that produced these numbers: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\touchlook\check-setup.luau. It has no MaxShare test yet; I checked that by arithmetic.
- The CROWDING BUDGET section of reports/v1/experience-designer-phone-look.md should be amended to match.

## MEASURED

Method: ui/99-mobile-check.luau set-up plus P.crowd and P.check, Edit only, run on clones. The proposed rows were merged over a fresh Theme.Phone (the P.override hook) and Theme.Touch (P.touchOverride). The engine controls were modelled as rectangles. All temporary instances were destroyed and none remain (VW_MobileCheck and VW_MobileCheckKit are gone, _G.VWUI is cleared). There was no play session, DevPlayLock was not touched, no saved instance or script changed, AnimationData was not touched, and Studio is in Edit. My chunks returned no errors; the visible console tail is an older mirror dump.

Baseline (current build, buttons at the top middle): 772 at 27.19% rest / 31.04% feed, failing; 844 at 24.87% / 28.42%.

PROPOSAL, 772x332:
- Cover: HUD 24.74% at rest, 28.59% with the feed. With the buttons, 28.36% and 32.21%.
- Centre window 0 px, touch zone 0 HUD items, thumb zone 0, control issues 0.
- Boxes:
  - Action 596..668 x 156..228
  - Use 680..744 x 96..160
  - Crouch 684..740 x 172..228
  - Sprint 608..664 x 249..305
  - Jump 677..747 x 242..312
  - InfoPanel 8..204 x 4..148, Lobby 210..282 x 4..48
  - KillFeed 504..764 x 4..44

PROPOSAL, 844x332:
- Cover: HUD 22.63% and 26.18%. With the buttons, 25.94% and 29.49%. All zones 0.
- Boxes: Action 668..740, Use 752..816, Crouch 756..812, Sprint 680..736, Jump 749..819, KillFeed 574..836.

Gaps (the same at every width):
- Action-Use 12, Use-Crouch 12, Jump-Sprint 13, Jump-Crouch 14.
- Action-Crouch 16, Action-Jump 16.6 between box corners (the circles are about 46 apart), Action-Sprint 21, Sprint-Crouch 29.
- Sprint is 16 from the hotbar at 772.

Hub with the new Sprint and Crouch places:
- At rest: 18.31% at 772 and 17.51% at 844. PASS, no control on any HUD box.
- With the Menu tray open: PASS.

Other phones (overlap, centre window and gap check): 780x302, 800x302 (Galaxy S), 915x354 and 814x372 are all clean, minimum gap 12. The rejected rows-only layout, which keeps the panel, fails at 302 tall: Action, Use and Crouch land on the InfoPanel.

667x317 (information only; it fails today too):
- Cover: HUD 29.85% / 34.50%. With the buttons, 34.22% / 38.87%.
- Centre window: 1512 px, against 1176 today. The moved InfoPanel's right 17 px enter it.
- Touch zone: 9 HUD items (hotbar slots 8-9, XpBar, Armor 8-10), against 18 today, because the InfoPanel left the zone.
- Sprint sits on Hotbar.Slot9, the XpBar and Armor 9-10. Today's Crouch has that same rectangle, so this exists already.
- Hub at 667 is unchanged at 21.05%, FAIL.

P.check MatchHud, phone runs:
- At 772 and 844 the only issue is the 1 px icon/label overlap inside both buttons, which the current build has too.
- With IconPosition 0.4 the overlap is 0.00 at 56, 64 and 72 pt. The labels are 16, 19 and 21 px and fit.

Moments: LevelUp, RewardToast, Notice, Countdown, Victory, Defeated and QueueFound are clear of all five controls at 772 and 844.

Training phone rows, checked on a mock:
- OpenButton 290..440 x 4..52, label fits. The kill feed starts at 504 / 532 / 576 (772 / 800 / 844).
- DpsMeter 8..158 x 152..236, Active false, all 3 labels 28 px and fitting at 772, 800 and 844.

Tablets (no phone rows; engine jump 120x120 at (1,-170,1,-210); CAS slots modelled at frame (0.7W, 0.5H) + (123,70) and (30,60), 60 pt):
- 1024x710: Action 848..920 x 333..405, Use 932..996 x 337..401.
- 1180x762: Action 1004..1076 x 359..431.
- 1366x966: Action 1190..1262 x 461..533.
- 0 control issues at all three sizes. HUD 16.58 / 13.61 / 9.50%; with the buttons 17.86 / 14.64 / 10.21%.
- With 70 pt CAS slots, the only issue is the engine's own Sprint slot, 5 pt from jump at 1024.
- The Action centre is 346 pt from the corner, against 431 for the build's tablet rows.
