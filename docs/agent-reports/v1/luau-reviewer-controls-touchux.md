<!-- Filed by the Game Master, 2026-11-10, from workflow wf_c54cc920-029 (touchux lens). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: NEEDS_FIXES

## FINDINGS

### #1 [MEDIUM] StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel:547-554 (WatchPhone hook); ReplicatedStorage.Shared.Theme:1248-1254 (Phone.TrainingHud); ReplicatedStorage.Shared.Config:704-705 (Training.Panel)

The TrainingHud phone rows are fixed offsets that were measured at one content height (332). MatchHud's InfoPanel is RelativeYY: Size (0.59,0.4337) with a UISizeConstraint of 196x144 to 260x190, and the Lobby button sits at (1,6) to its right. The InfoPanel therefore grows on taller phones. Once the content height passes about 341 px, which covers iPhone XR/11, the Plus and Pro Max models and 412 dp Androids, the Training OpenButton (fixed at x 290) covers the right 5-21 px of the Lobby button: at a content height of 356 (iPhone 11) Lobby spans 224..296, and at 382 (16 Pro Max) it spans 239..311. The DpsMeter (fixed at y 152) also covers the bottom 6-18 px of the InfoPanel (the panel ends at 158 at 356 and at 170 at 382). TrainingHud has DisplayOrder 6, so it draws over MatchHud (DisplayOrder 4), and a tap on that strip of Lobby opens Training instead. This breaks the 'no overlap with InfoPanel / Lobby button' rule on common phones. Aiden's 772x332 iPhone is the one size where it is clean, so his phone run will not show it. Control that fails first: start a play session, call UIKit._SetPhone(true) on Studio's desktop viewport (the InfoPanel clamps to 260x190) and go to Training. Today OpenButton starts at X 290 while Lobby ends at 346, and DpsMeter starts at Y 152 while the panel ends at 194. After the fix they start at 354 and 198. At 332 px tall the rows stay exactly as the decision set them.

Fix:

luau-scripter — on a phone, make the Training button and meter follow MatchHud's live InfoPanel and Lobby rects, with the Theme rows as the minimum.

(1) ReplicatedStorage.Shared.Config, Training.Panel. Current:
```lua
			MeterPosition = UDim2.fromOffset(8, 62),
			MeterSize = UDim2.fromOffset(150, 112),
```
Replacement:
```lua
			MeterPosition = UDim2.fromOffset(8, 62),
			MeterSize = UDim2.fromOffset(150, 112),
			-- On a phone the button and the meter follow MatchHud's InfoPanel, which grows with the screen's height;
			-- Theme.Phone.TrainingHud holds their places at 332 px tall, the floor. px right of its Lobby button, px under it.
			PhoneButtonGap = 8,
			PhoneMeterGap = 4,
```

(2) ReplicatedStorage.Shared.Theme, the comment above Phone.TrainingHud. Current:
```lua
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left, so the Training button sits right of its Lobby button on the top line (290..440 x 4..52) and
		-- the meter under the panel (8..158 x 152..236; a Card, not Active, so the thumbstick still starts through it).
```
Replacement:
```lua
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left, so the Training button sits right of its Lobby button on the top line and the meter under the
		-- panel (a Card, not Active, so the thumbstick still starts through it). These are the places at 332 px tall
		-- (290..440 x 4..52 and 8..158 x 152..236) and the floor: the panel grows with the height (196x144 to 260x190), so
		-- TrainingPanel keeps Config.Training.Panel's PhoneButtonGap and PhoneMeterGap clear of it, live.
```

(3) StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel, inside Init. Current:
```lua
	-- Theme.Phone.TrainingHud while the viewport is a phone's: clear of MatchHud's InfoPanel at the top left.
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(root, Theme.Phone.TrainingHud)
		else
			UIKit.RestorePhoneRows(root)
		end
	end)
```
Replacement (paste as-is):
```lua
	-- Theme.Phone.TrainingHud while the viewport is a phone's: clear of MatchHud's InfoPanel at the top left. That
	-- panel grows with the screen's height (RelativeYY, 196x144 up to 260x190), so on a phone the Training button stays
	-- PANEL.PhoneButtonGap right of its Lobby button and the meter PANEL.PhoneMeterGap under the panel, measured live.
	-- The rows are the floor: 332 px tall, the live places are the rows. RestorePhoneRows puts the desktop places back.
	local followToken = 0
	local following: { RBXScriptConnection } = {}
	local function followInfoPanel()
		followToken += 1
		local token = followToken
		for _, connection in following do
			connection:Disconnect()
		end
		table.clear(following)
		if not UIKit.PhoneApplied(root) then
			return
		end
		task.spawn(function()
			local playerGui = player:WaitForChild("PlayerGui")
			local hud = playerGui:FindFirstChild("MatchHud")
				or playerGui:WaitForChild("MatchHud", Config.Meta.UI.BindWaitSeconds)
			local info = if hud then hud:FindFirstChild("InfoPanel") else nil
			local lobby = if info then info:FindFirstChild("LobbyButton") else nil
			local meter = root:FindFirstChild("DpsMeter")
			if
				token ~= followToken
				or not (hud and hud:IsA("ScreenGui"))
				or not (info and info:IsA("GuiObject"))
				or not (lobby and lobby:IsA("GuiObject"))
				or not (meter and meter:IsA("GuiObject"))
			then
				return
			end
			local hudGui = hud :: ScreenGui
			local panelBox = info :: GuiObject
			local lobbyBox = lobby :: GuiObject
			local meterBox = meter :: GuiObject
			local phoneRows = Theme.Phone.TrainingHud
			local openFloor: UDim2 = phoneRows.OpenButton.Position
			local meterFloor: UDim2 = phoneRows.DpsMeter.Position
			local function place()
				if token ~= followToken or not UIKit.PhoneApplied(root) then
					return
				end
				local openX, meterY = openFloor.X.Offset, meterFloor.Y.Offset
				if UIKit.PhoneApplied(hudGui) then
					local origin = hudGui.AbsolutePosition
					local lobbyAt, lobbySize = lobbyBox.AbsolutePosition, lobbyBox.AbsoluteSize
					local panelAt, panelSize = panelBox.AbsolutePosition, panelBox.AbsoluteSize
					local lobbyRight = lobbyAt.X + lobbySize.X - origin.X
					local panelBottom = panelAt.Y + panelSize.Y - origin.Y
					openX = math.max(openX, math.ceil(lobbyRight) + PANEL.PhoneButtonGap)
					meterY = math.max(meterY, math.ceil(panelBottom) + PANEL.PhoneMeterGap)
				end
				open.Position = UDim2.fromOffset(openX, openFloor.Y.Offset)
				meterBox.Position = UDim2.fromOffset(meterFloor.X.Offset, meterY)
			end
			for _, watched in { panelBox, lobbyBox } do
				local moved = watched:GetPropertyChangedSignal("AbsolutePosition")
				local resized = watched:GetPropertyChangedSignal("AbsoluteSize")
				table.insert(following, moved:Connect(place))
				table.insert(following, resized:Connect(place))
			end
			place()
		end)
	end
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(root, Theme.Phone.TrainingHud)
		else
			UIKit.RestorePhoneRows(root)
		end
		followInfoPanel()
	end)
```
Notes: `open` (the OpenButton) and `root` are the locals already in scope at that point in Init. ApplyPhoneRows has already kept the desktop Position values before place() writes, so RestorePhoneRows still returns them exactly. Run Selene and StyLua (column_width 100) on the local copy before the write, then repeat the control above. A row-only alternative is OpenButton (354,4) and DpsMeter (8,198), sized for the largest InfoPanel (260x190), but it leaves a 64 px gap on a 332-tall phone and touches the kill feed (which starts at 504) at 772.

### #2 [LOW] T-Interactive/games/voxelwars/ui/99-mobile-check.luau:217 (jump-zone test) and its crowd() touch-zone count; reports/v1/experience-designer-phone-look.md:199 (CROWDING BUDGET touch-control zone)

The decision put Action entirely inside the old touch-control zone (x > W-180, y > H-180: Action spans W-176..W-104 x H-176..H-104), and Use's bottom 8 px are in it too. The repo's mobile check and the phone spec still forbid anything there. Until the ui-designer's edit lands, C160's 'mobile check passes' fails on both MatchHud phone runs. The placement's own check-run.luau already uses the new rule: controls are kept out of the HUD zone test and checked against the engine rects with minGap 8.

### #3 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.MatchHud:481

This comment is now stale. It says the phone kill feed 'sits in the top left corner', but Theme.Phone.MatchHud.KillFeed now anchors it to the top right.

Fix:

luau-scripter, on the next touch of MatchHud: change `-- How many lines the feed shows: fewer on a phone, where it sits in the top left corner.` to `-- How many lines the feed shows: fewer on a phone, where it sits in the top right corner.`

### #4 [LOW] ReplicatedStorage.Shared.Theme:1140-1150 (Theme.Touch tablet rows)

The tablet rows are anchored to the vertical middle (0.5H), while the engine's tablet jump button is anchored to the bottom (120 px at (1,-170,1,-210)). The big jump applies when the TouchGui's short side is over 500 px. For TouchGui heights of about 501-519 (viewport about 559-577 pt), Action's bottom (0.5H+50) falls below the jump's top (H-210) by up to 9.5 px, with 66 px of horizontal overlap. Use overlaps by up to 5.5 px below a content height of 512. Viewports of 600 or more are clear (11 px or more), and so is every height between 443 and 500, where the engine draws its small jump. Only a device can confirm this; the CAS slot sizes on tablets are not measurable from a PC.

### #5 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.TouchActions:313-316 (ensureBuilt)

With no MatchHud (the legacy fallback gui TouchActionsHud), the buttons never get their phone rows. hostGui's WatchPhone applies rows to the empty `own` gui before the frame exists, and the late apply in ensureBuilt is gated on `gui.Name == HUD_NAME`. A phone on the legacy HUD therefore keeps the tablet places. This place ships a MatchHud, so the bug is latent.

Fix:

luau-scripter: replace `if gui.Name == HUD_NAME and UIKit.PhoneApplied(gui) then` with `if UIKit.PhoneApplied(gui) then`, and change the comment under it to `-- The host (MatchHud or our own fallback gui) took its phone rows before these buttons existed: give them theirs.`

### #6 [LOW] ReplicatedStorage.Shared.Theme:1218-1224 (Phone.MatchHud InfoPanel and InfoPanel.LobbyButton rows)

On phones the InfoPanel (bed states, timer) and the Lobby button now sit top left. TextChatService's chat window is enabled with HorizontalAlignment Left and VerticalAlignment Top, so when a player opens chat it covers them. In v460 only the non-interactive kill feed sat there. This is a design trade-off for Aiden's phone run to judge: open chat mid-match and check that the beds and Lobby are still readable and reachable, or close chat.

### #7 [LOW] Theme.Phone.MatchHud and Phone.TrainingHud at content sizes below the decision's measured floor (780x302)

At 667x317 (iPhone SE 2/3) in Training, a kill-feed line (399..659 x 4..48) covers the right 41 px of the Training button, and the DpsMeter (8..158 x 152..236) meets the Hearts row (127..333 x 217..237) at any width under 728. At a 568x320-class viewport (content H 262), Use (W-92..W-28 x 26..90) sits under the kill feed and Action enters the centre window. This extends the scripter's open LOW #3 (667 already failed before these buttons). Owner: experience-designer, if small phones matter.

### #8 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:611-615 and 474-488

A per-frame tidy-up, optional (this predates the change). update() allocates a RaycastParams and a filter table every RenderStepped. bridgeAim and bodyIn reassign FilterDescendantsInstances with fresh tables each frame, and showGhost rewrites ghostPart.CFrame and Adornee every frame while bridging, even when the target cell has not changed. Measured cost is small (2 rays and 2 small box queries per frame, crouched with a block), so this is only for a low-end-phone pass: reuse one RaycastParams, and write the ghost only when Grid.Key(bridge.Cell) changes.

## VERIFIED CORRECT

- Studio and inputs. list_roblox_studios still gives bdf0a278-d263-42d3-86b0-806352972559 (VoxelWars, 102398406188704). get_studio_state is Edit with no play session, DevPlayLock is nil, there is no AnimationData_New, and the place has 129 scripts. In Studio, Theme is 48948 bytes with djb2 1843888662, Config 77127 / 268185665, MetaConfig 97411 / 4264821644 and TrainingPanel 19566 / 3399052135. These equal the linted work copies byte for byte. `--!strict` is on line 1 and the line counts are 1269, 2411, 2818 and 630. The orig-to-work diff is exactly the 7 Theme rows, the Stance.Phone swap, the MetaConfig comment and the TrainingPanel require and hook. The other touch scripts (TouchActions 2919204604, Interact 3350362004, Stance, UIKit, MatchHud, ClientMain, AnimationPlayer) equal the mirror at 209a6c3b.
- Phone geometry, from the saved MatchHud (CoreUISafeInsets, IgnoreGuiInset false, ResetOnSpawn false), its constraints and the engine formulas:
  - Positions: Action W-176..W-104 x H-176..H-104 (72 pt); Use W-92..W-28 x H-236..H-172 (64 pt); Sprint W-164..W-108 x H-83..H-27 and Crouch W-88..W-32 x H-160..H-104 (56 pt); jump W-95..W-25 x H-90..H-20.
  - Gaps: Use to Crouch 12, Use to Action 12, Action to Crouch 16, Action to Sprint 21, Action to jump diagonal (9 and 14, 16.6 px), Crouch to jump 14, Sprint to jump 13. Every target is 56 pt or more.
  - Hotbar: clamp(1.241H, 412, 538) wide, centred, and 48 px below Action. The armour row is 4 px below Action with no overlap; the round button's drawn gap is about 21 px.
  - At 772x332: Action starts at x 596, so the centre window (216..556 x 66..219) is clear, and the thumbstick area (x < 0.4W) is clear. The kill feed (clamp(0.31W, 260, 480), right-anchored) is at 504..764 x 4..48, and Use's top is at 96. The InfoPanel is at 8..204 x 4..148 and the Lobby button at 210..282 x 4..48.
  - In MatchHud only the LobbyButton and the hotbar slots are Active, so the DynamicThumbstick starts through the InfoPanel.
  - The TrainingHud OpenButton (AnchorPoint 0, 150x48) and the DpsMeter (a Card Frame, Active false) are direct children of the TrainingHud gui, which uses the same default insets.
  - IsPhone (viewport Y ≤ 500) implies the engine's small jump, so the phone rows never meet the 120 px tablet jump.
- Multi-touch:
  - The buttons are Active TextButtons, so a touch on them is sunk. The engine's CameraInput ignores sunk touches, so holding Action or Use never turns the camera. MatchCamera uses the engine camera (Custom, LockFirstPerson) with no touch code of its own.
  - The thumbstick touch and a separate camera finger stay independent.
  - Each row tracks its own InputObject, through a UserInputState End/Cancel watch plus an identity match in UIS.InputEnded. A finger that slides off keeps the hold, and lifting it releases. A second finger on a held button is ignored.
  - Releases also happen on WindowFocusReleased, a modal, the cutscene, TouchControlsEnabled turning off and a Mode change. ClientMain.applyModal disables Interact before TouchActions releases, so nothing is sent twice.
  - The holder frame is full size with Active false. A Hotbar/Moments/HubHud check: HubHud is disabled in matches.
- Hold semantics (Interact 842-900):
  - Action tap: swings or hits. Action hold: mines block after block. With the bow, the draw starts in stepDraw and a release at MinDrawSeconds or later shoots; anything shorter cancels.
  - Use hold: secondaryDown(true) sets pressFree to false and places every 0.16 s. The 25° turn guard stops placing until release, as on desktop.
  - Use tap: eats once (onSecondary runs only at the press). Aim comes from the screen centre while touchAiming().
  - Crouch on touch is a toggle (Stance 375-388), so 'tap Crouch, then hold Use' needs only one thumb.
- Held item changing mid-hold, the same as the mouse:
  - From the bow to another item: endDraw and drawSpent, so a new draw needs a new press. To the bow while held: a draw starts.
  - From a block to a non-block: placing stops, and switching back resumes it.
  - A mining-tool swap keeps the client's first timing. The server recomputes BreakTime with the current item (VoxelService 506-518) and refuses 'time', then the client restarts. Authority is unchanged.
  - Icons repaint on hotbar.Changed.
- Tablets:
  - The Theme.Touch rows are the rest values that RestorePhoneRows returns to. Action is at W-176..W-104 x 0.5H-22..0.5H+50 and Use at W-92..W-28 on the same line.
  - They are clear of the desktop InfoPanel (it ends at 4 + 190 at most, with at least 5.5 px at H 443) and of the bottom-centred hotbar.
  - Outside the band in #4, they are clear of both engine jump sizes.
- Rotation and resize: MatchHud's WatchPhone applies and restores rows on every IsPhone flip, and TouchActions buttons built later get their rows in ensureBuilt. Stance keeps and restores the CAS positions. TrainingPanel's hook is registered once and runs at registration and on every change.
- Per-frame cost:
  - TouchActions does no per-frame work (it is event-driven).
  - Interact's bridge path runs only crouched with a block in hand: at most 2 short down-rays and 2 small GetPartBoundsInBox calls per frame, on top of the existing hover ray.
  - The ghost is one SelectionBox on a CanQuery-false part.
  - Stance's edge guard casts at most 20 short rays while crouch-moving, and updateCameraDrop returns early unless the goal changes.
  - Together this is well under 1 ms on a low-end phone.
- Security and kid safety: no remote, handler, server script, TextBox, purchase path or DataStore is touched. The touch path fires the mouse's existing remotes, and the server still checks reach, line of sight, rules, time and rate.
- Foreman: 0 findings received. The mirror gate passed at 209a6c3b (129 scripts). Nothing in these changes has gate-relevant content: no remotes, no DataStore writes, no ids, no loadstring.

## NOT CONFIRMED

- I started no play session. No runtime fact was reachable that way: a PC has no TouchGui or touch CAS buttons, and the MCP cannot set a phone viewport. I ran no instance-creating chunk, including ui/99-mobile-check and placement/check-run, because both build temporary GUIs, which is outside a read-only review.
- The engine positions come from the engine's PlayerModule and CoreScript formulas, not from a device: jump (1,-95,1,-90) 70 px on phones and (1,-170,1,-210) 120 px above a 500 px short side; ContextButtonFrame covering the right 30% and lower 50%; DynamicThumbstick covering the left 40% and lower two-thirds. Aiden's phone run should confirm:
  - Action, Use, Sprint, Crouch and jump do not touch.
  - The bridging flow works: tap Crouch, then hold Use. Use sits 12 px above the Crouch toggle, so a low press stands him up mid-bridge.
  - Holding Action while a third finger drags the camera never turns the view from the Action thumb.
  - Sliding off Action and lifting releases it.
  - Opening chat mid-match (#6) leaves the beds and Lobby usable.
- Tablet places are unseen on a device (#4, and the scripter's LOW #4).
- PH-5 (ScreenOrientation is Sensor) is still open. In portrait IsPhone is false, so the buttons take the tablet rows.
- I did not check the user-choice movement modes (classic Thumbstick, tap to move) or hybrid touch-and-mouse or gamepad devices, where the buttons show on TouchEnabled alone, which is by plan.
- The mirror and mirror-gate do not yet cover the 4 placement writes. The Game Master's write-mirror plus mirror-gate is due, and I expect it to be clean.
- No Cycle or Report path line was supplied, and the harness says not to write report files, so no report file was written.
