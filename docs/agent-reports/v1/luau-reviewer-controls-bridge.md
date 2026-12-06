<!-- Filed by the Game Master, 2026-11-10, from workflow wf_c54cc920-029 (bridge lens). The agent could not write report files; the text below is its returned result, verbatim. -->

## VERDICT: NEEDS_FIXES

## FINDINGS

### #1 [MEDIUM] ReplicatedStorage.Shared.Theme:1248-1254 (Theme.Phone.TrainingHud; not in the mirror yet, which is at 209a6c3b), applied by StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel:547-554

The new TrainingHud phone rows only clear MatchHud's InfoPanel when the content height is exactly 332 px. On a taller phone the Training button covers part of the Lobby button, and the DPS meter overlaps the InfoPanel. In Studio, StarterGui.MatchHud.InfoPanel is SizeConstraint RelativeYY, Size (0.59,0,0.4337,0), with a UISizeConstraint from 196x144 to 260x190. So on a phone (IsPhone: viewport height 500 or less) the panel grows to 0.59H x 0.4337H. The Lobby button's phone row (AnchorPoint 0, Position (1,6,0,0), 72x44) puts its right edge at 86 + panel width, which is 282 at H 332, about 306 at H 372 (a 932x430 phone) and 346 at the cap. The Training button is fixed at x 290, and its gui (TrainingHud, DisplayOrder 6) draws over MatchHud. Above a content height of about 346 px it covers 15 to 56 px of Lobby, the button that leaves Training. The meter, fixed at y 152, sits under a panel whose bottom reaches 4 + 0.4337H: about 165 at H 372 and 194 at the cap. The Theme comment says (290..440) and (152..236) are clear, but that was measured at 772/844 x 332 only.

Fix:

Owner: experience-designer chooses the numbers (any pair that clears the InfoPanel at its UISizeConstraint maximum of 260x190 works). luau-scripter then applies them in one multi_edit on ReplicatedStorage.Shared.Theme. The mobile check needs a MatchHud + TrainingHud run at a content height of 372 or more (for example 932x372) to prove the result. TrainingPanel needs no change.

Current code (Theme.luau 1248-1254):
```lua
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left, so the Training button sits right of its Lobby button on the top line (290..440 x 4..52) and
		-- the meter under the panel (8..158 x 152..236; a Card, not Active, so the thumbstick still starts through it).
		TrainingHud = {
			OpenButton = { Position = UDim2.fromOffset(290, 4) },
			DpsMeter = { Position = UDim2.fromOffset(8, 152), Size = UDim2.fromOffset(150, 84) },
		} :: { [string]: { [string]: any } },
```
Replacement code (paste as-is):
```lua
		-- Training's HUD on a phone (Controllers.TrainingPanel applies these while UIKit.IsPhone()): MatchHud's InfoPanel
		-- holds the top left and grows with the content height (RelativeYY 0.59H x 0.4337H, UISizeConstraint 196x144 up to
		-- 260x190), so both rows clear its largest size. The Training button sits right of the Lobby button at its farthest
		-- (Lobby ends at 8 + 260 + 6 + 72 = 346; button 354..504 x 4..52). The meter sits under the panel at its tallest
		-- (ends at 194; meter 8..158 x 198..282, a Card, not Active, so the thumbstick still starts through it).
		TrainingHud = {
			OpenButton = { Position = UDim2.fromOffset(354, 4) },
			DpsMeter = { Position = UDim2.fromOffset(8, 198), Size = UDim2.fromOffset(150, 84) },
		} :: { [string]: { [string]: any } },
```
Checked by arithmetic against the MatchHud phone rows:
- The meter's bottom (282) fits at H 302.
- The meter clears the hotbar, XpBar and hearts at 772 and wider.
- The button stays above the centre window and out of the thumb zone.
- At 772 the kill feed (TextLabels, not Active) starts at x 504. Below 772 a feed line can draw over the button, but only visually; the decision's own row had the same issue at 667.

### #2 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:419-436 and 701-702 (build report issue #5: the crouched hold-back on the top of his own block)

Judged acceptable. ownTop needs the hovered top within FootSlack (0.5) of his feet, and his middle within 2.0 studs of the block's centre on both axes. It does not block pillaring while crouched. Crouch leaves jumps alone, and JumpHeight is 4.3. The server's box (0.96 x B = 2.88) needs his feet 2.94 above the top before the cell is clear, and by then ownTop is false. The generic path sends as soon as bodyIn sees the cell clear, then repeats every PlaceRepeat. In every other ownTop case the server's own occupancy box would refuse the place too, because his body (R6 depth half 0.5, width up to 2.0) overlaps the cell above. The one exception is a band of 0.06 stud or less: his middle 1.94 to 2.0 studs from the centre of an adjacent or diagonal block he is facing. That case is negligible. The edge guard keeps his own support within 1.9.

### #3 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:404-471 (bridgeAim), 474-488 (showGhost), 727-738 (resend guard)

The ghost and the assist can name cells that the server's mode rule refuses: Bed Wars spawn columns (local Y 1-2, BedWars.CanPlace:256), Training posts and its MaxPlacedBlocks, Sky Wars before Released, build bounds, or a cell another character's body is in. The ghost then promises a block that never comes, and a held button asks again once per ResendSeconds (2/s). Each refusal happens before Take, so no block is lost, and the server decides correctly. Mode.PlaceRules (Reserved/Open, which AudioEvents already publishes) could hide the ghost for reserved cells.

### #4 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:474-488 (showGhost) and 945-961 (Init)

The ghost part and SelectionBox are created once and parented to workspace.CurrentCamera. showGhost reparents them when the camera changes, but if a camera holding them is Destroyed, ghostPart.Parent is locked. `ghostPart.Parent = camera` (line 483) would then throw on every frame that finds a bridge, before the placement code runs. No script replaces the workspace camera today (Icon3D, MetaUI and RigPreview create only ViewportFrame cameras), so this is latent.

Fix:

In showGhost, when ghostPart.Parent ~= camera, do the reparent through pcall. If it fails, rebuild ghostPart and ghostBox with the Init properties.

### #5 [LOW] ReplicatedStorage.Shared.Config Input.Bridge.OccupancyScale (Config.luau ~524) and ServerScriptService.Server.Services.VoxelService:35

The client's crouched hold-back copies the server's occupancy box through a duplicated constant: OccupancyScale = 0.96 in Config.Input.Bridge, and the server-local OCCUPANCY_SCALE = 0.96 in VoxelService. If either changes alone, the client starts holding back places the server would accept, or sending ones it refuses. The server constant was already a magic number before this change.

### #6 [LOW] StarterPlayer.StarterPlayerScripts.Controllers.Interact:412 (`local axis = Grid.SnapNormal(flat)`)

At a block corner, with the view near 45 degrees, Grid.SnapNormal (X wins ties) can flip the heading between X and Z from frame to frame. The ghost then flickers between the two side cells, and a held Use can fill both. Both cells are legitimate places the server accepts (it snaps every normal to one axis, so a diagonal cell can never be named). This is UX only. A small hysteresis on the heading would steady it.

### #7 [LOW] ReplicatedStorage.Shared.Theme:1235 (comment on the TouchActions phone rows)

The comment says "bridging is tap Crouch, slide up, hold Use". A touch that starts on the engine's Crouch button and slides onto Use does not press Use: TouchActions presses only on the button's own InputBegan (TouchActions:306-311). The player has to lift the finger and press Use. The phone test may read the comment as a gesture that is supposed to work.

Fix:

Reword line 1235 to: `-- H-236..H-172), so bridging is tap Crouch, then press and hold Use. With Config.Stance.Phone every gap is 12 px or`

### #8 [LOW] ServerScriptService.Server.Services.VoxelService:446 (handlePlace CanSee); this was already there before the change and is unchanged

Placement checks CanSee on the clicked block (any one face visible), not on the face the request names. So any client can name a hidden face of a visible block, such as the inner side of a wall, within BlockReach + B (18 studs). The bridge assist only names the block under his feet, inside geometry he can see, and the bots depend on this leniency. It is listed for the backlog as a security control: a face-visibility check for player requests, with bots exempt.

## VERIFIED CORRECT

Studio and hashes (re-listed: id bdf0a278-d263-42d3-86b0-806352972559, place 102398406188704; Edit mode, no play session; 129 scripts; DevPlayLock nil; no AnimationData_New in Workspace):
- These Studio scripts match the mirror at 209a6c3b by bytes and djb2: VoxelService (17713/4052637486), Modes.BedWars, Modes.SkyWars, RateLimiter, Grid, Interact (34176/3350362004) and TouchActions (13689/2919204604).
- The 4 placement scripts in Studio equal the linted work copies: Theme 48948/1843888662, Config 77127/268185665, MetaConfig 97411/4264821644, TrainingPanel 19566/3399052135.
- The work copies' originals equal the mirror. Their diffs hold exactly the 7 Theme rows, the Config Sprint/Crouch pair, 1 MetaConfig comment and 2 TrainingPanel edits.

Server authority (lens):
- No server file changed between 17c3bbb1 and 209a6c3b. The Config diff only adds rows (Input.Touch, Input.Bridge, Stance CrouchCameraDrop/Seconds, RootMaxDegCrouch), and only the client reads them.
- Block_Action handler (VoxelService:585-602): action and key must be strings, key length at most 40, and the Place normal must be a Vector3 with a NaN guard.
- Request (VoxelService:544-580):
  - the 14/s sliding-window rate check runs first, and refused requests are not logged;
  - the match must be Playing and the player alive.
- handlePlace (417-475) checks, in order:
  - AllowBuilding;
  - a Block item in hand;
  - the clicked block is in this arena;
  - the target is cell + SnapNormal(normal). Any client vector snaps to one of the 6 unit axes; a zero vector gives the clicked cell, so "exists".
  - "exists";
  - reach: head to target 18 studs or less;
  - CanSee on the clicked block;
  - inBounds;
  - mode.CanPlace: Bed Wars spawn columns at local Y 1-2, Sky Wars Released, Training posts and its block cap;
  - occupancy over Participant.AllCharacters (players and bots; HeldItem and Hitbox excluded);
  - Take before SetBlock.
- The assist only changes which block key and face the client names, and the block under his feet is one he could already name. Nothing new is trusted.

Edge cases:
- Bridging into another player's or a bot's cell is refused "occupied" by the server. The client's resend guard limits that to one ask per cell per 0.5 s.
- Placement stays at or under 1/PlaceRepeat = 6.25/s, and the assist only lowers it. An "exists" resend during replication never costs a block.
- Diagonal cells cannot be requested.
- Uncrouched targeting is byte-identical: placeKey = the key string, placeNormal = hoverNormal, placeOn = hoverBlock, then FireServer("Place", key, hoverNormal) under the same condition (cellKey is nil, so there is no early return). The click path (secondaryUp) is unchanged.
- Crouched pillaring is not blocked (see #2).

BridgeGhost:
- Client only, under the camera, with CanQuery, CanCollide and CanTouch off and Transparency 1.
- One part and one SelectionBox for the whole session, with no per-frame instances.
- The Adornee is cleared when Interact is disabled, on death and when there is no bridge.
- MatchHud.ResetOnSpawn is false, so the TouchActions frame survives a respawn.

Touch:
- TouchActions sends nothing itself, and a press is refused while the buttons are hidden.
- The Run BindableFunction, forced touch and Interact._SetBridge are Studio-only (RunService:IsStudio).
- SetEnabled, a lost window focus and hiding the buttons all release a held button. Init guards against running twice.

Placement:
- TrainingPanel.Init runs once and TrainingHud has ResetOnSpawn false, so there is a single WatchPhone listener.
- Desktop and tablet are untouched: with nothing kept, RestorePhoneRows writes nothing.
- LobbyButton is a direct child of InfoPanel, and InfoPanel has ClipsDescendants false, so (1,6,0,0) is drawn.
- No code writes the InfoPanel, LobbyButton or KillFeed positions at run time (MatchHud only wires the Lobby click). The probes compare KillFeed with its rest as read at run time.
- The Stance.Phone key names are unchanged.

Kid safety:
- Exactly one ProcessReceipt (ReceiptService:74).
- No client PurchaseFinished handler; PassService handles it on the server only.
- No game TextBox; the only one is a Studio plugin GUI.
- No change to paid random items or trading.
- Handlers take intent only (a block key plus a face).

Foreman: mirror-gate PASSED at 209a6c3b with 0 findings, so there was nothing to judge.

## NOT CONFIRMED

I ran no play session: every judgement here follows from reading the code and from arithmetic against the Studio property values.

Steps for roblox-playtester or computer-player that would confirm it:
1. Crouched pillar: hold Shift, look straight down, jump, and hold right mouse or Use at the top of the jump. Expect "Place ok" on the top of the support block.
2. Bed Wars: crouch-bridge into a spawn column cell at local Y 1. Expect "rule", at no more than about 2 requests a second, with no item taken.
3. Walking backwards at shallow pitches (below about 60 degrees), the crosshair can land on the next block toward the island instead of the support. The ordinary path then names that block's top. At the C161 pitch (78 degrees) it lands on the support. This is UX only; Aiden's phone run judges it.
4. After #1 is fixed: Training on a phone whose content height is 372 or more (for example 932x430). The Lobby button should be fully tappable, and the meter should sit clear of the InfoPanel.

Not yet done:
- ui/99-mobile-check.luau still enforces "nothing drawn with x > W-180 and y > H-180". The new rows place TouchActions.Action (W-176..W-104 x H-176..H-104) and part of Use (H-236..H-172) there on purpose, so the check will report touch-zone hits until the ui-designer applies the decision's exemption.
- The mirror and mirror-gate have not been re-run on the 4 placement scripts, so Studio is now ahead of the mirror at 209a6c3b for Theme, Config, MetaConfig and TrainingPanel. Those changes are data rows plus one client hook, with no remote, DataStore or purchase code, so the gate is expected to stay clean.

Assumed, not measured:
- The phone top-bar inset is taken as 58 px, as the spec used (390 to 332).
- Theme.Touch's tablet places and the engine's tablet Sprint and Crouch slots have not been measured on a device.
