<!-- Filed by the Game Master from the reviewer's final message, 2026-11-10. -->

=== REVIEW REPORT ===
Cycle: voxelwars PH-1, phone layout fix after Gate C (live v451, private), review round 1
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I listed the studios again and the id has not changed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-phone-layout.md. I did not write it, because the harness forbids report .md files. The Game Master files this text.
Architecture: T-Interactive/games/voxelwars/reports/v1/experience-designer-phone-look.md (the accepted phone layout spec) and reports/v1/experience-designer-phone-build.md (the MenuButton build)
Task: First review of the PH-1 phone layout code. One script created (Controllers.PhoneLayout) and ten modified (Theme, Config, MetaConfig, UIKit, MetaUI, AudioToggles, Stance, ModeStatues, MatchHud, ClientMain), plus ui/99-mobile-check.luau. All of it is client display code; no remote or server code changed.
Scope: MEDIUM — 2 scripts read in full (PhoneLayout 260 lines, AudioToggles 121 lines). The other 9 were read as their full diff hunks (git diff 9a121f05..5bff3031) plus the regions they touch, about 2,700 lines in all. 16 integration points checked. Out of scope: server code, except the spawn paths read to judge scripter issue #5. Also out of scope: the ui/ chunk's measuring logic (the designer owns the check).
Completeness: GAP: UIKit (2943 lines), MetaUI (2055), MatchHud (769), Theme (1197), Config (2376) and MetaConfig (2817) were not read end to end. For those I read every changed hunk plus these regions:
- UIKit 60-200, 1880-2020, 2071-2440 and 2832-2860
- MetaUI 1420-1540, 1826-1880 and 2018-2050
- MatchHud 214-330, 370-700 and 606-700
- Stance 110-520
- ModeStatues 100-310 and 380-654
For all 11 scripts, the line count, byte count and --!strict header in Studio equal the mirror manifest (for example UIKit 2943 lines / 87394 bytes, PhoneLayout 260 / 7874). Every line quoted below was confirmed with script_read in Studio.
Play session: none. get_studio_state shows Edit only, and DevPlayLock is nil. I started no session and read the Edit datamodel only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- I re-ran Selene on the 11 changed mirror files (pipeline/vendor/selene.exe with games/voxelwars/selene.toml): 0 errors, 0 warnings, 0 parse errors.
- I re-ran StyLua (pipeline/vendor/stylua.exe --check with games/voxelwars/stylua.toml): clean, exit 0.

ISSUES: 9 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 7)

#1 [MEDIUM]: A viewport that is not being drawn (1x1), or a missing camera, decides the phone layout
Location:
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit:84, 188-196 and 2392-2394 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau:191)
- ReplicatedStorage.Shared.Theme:1069-1071 (mirror: ReplicatedStorage/Shared/Theme.luau:1071)
Expected: Desktop and tablets never take the phone rows, including at boot before ViewportSize settles (spec "Desktop and tablets keep today's values exactly"; review focus 1).
Actual: UIKit.IsPhone() is isPhone(), which tests only `camera.ViewportSize.Y <= 500`.
- Any 1x1 viewport reads as a phone. Studio reports 1x1 while it is minimised, covered or the display sleeps (luau-notes KNOWN GOTCHAS, cycle 5), and a viewport may also read tiny before the first frame.
- A nil CurrentCamera reads as "not a phone". A camera swap on a real phone therefore turns the whole layout off and back on.
Impact:
- In a desktop Studio play test whose window stops drawing (a computer-player run, or the playtester's boot test), every listener switches to the phone layout: LeftGrid tiles and AudioToggles hidden, MenuButton shown, your own name tag hidden, compact statue labels, 2-line kill feed. Instance-path clicks on LeftGrid tiles then land on hidden buttons.
- On live, I could not confirm whether a minimised Windows client or the first frame reports such a viewport. If either does, a desktop flickers into the phone layout and back. Restore is exact, so nothing drifts, but focus 1's guarantee does not hold.
Fix: luau-scripter — make four edits:
1. Add Theme.Kit.ViewportUnsetMax.
2. Move `phoneNow` up next to `forcedPhone`.
3. Make UIKit.IsPhone() keep the layout's last answer (false before there is one) when there is no camera or the viewport is unset.
4. Delete the old `phoneNow` declaration.
isPhone() itself, and the PhoneTileSize that bindSaved derives from it, stay as they are.
Current code (Theme:1069-1071):
```lua
	Kit = {
		TouchMin = 44,
		PhoneMaxHeight = 500, -- viewport height at or under this takes a surface's PhoneTileSize
```
Replacement code:
```lua
	Kit = {
		TouchMin = 44,
		PhoneMaxHeight = 500, -- viewport height at or under this takes a surface's PhoneTileSize
		-- px: a viewport side at or under this is no screen yet (before the first frame) or not drawn (a minimised window;
		-- Studio reads 1x1 while its display sleeps). UIKit.IsPhone() then keeps the answer the layout has.
		ViewportUnsetMax = 100,
```
Current code (UIKit:84):
```lua
local forcedPhone: boolean? = nil
```
Replacement code:
```lua
local forcedPhone: boolean? = nil
local phoneNow: boolean? = nil -- the phone layout's last answer, as UIKit.WatchPhone gave it to its listeners
```
Current code (UIKit:188-196):
```lua
-- The phone layout's one answer (Theme.Phone rows, the Menu tray, statue labels, name tags, touch buttons): a running
-- client whose viewport is a phone's height, or in Studio a check's override (_SetPhone). The overlays' PhoneTileSize
-- keeps to the viewport alone.
function UIKit.IsPhone(): boolean
	if forcedPhone ~= nil then
		return forcedPhone
	end
	return isPhone()
end
```
Replacement code:
```lua
-- A viewport that says nothing about the screen: not laid out yet, or not being drawn.
local function viewportUnset(camera: Camera): boolean
	local size = camera.ViewportSize
	return math.min(size.X, size.Y) <= Theme.Kit.ViewportUnsetMax
end

-- The phone layout's one answer (Theme.Phone rows, the Menu tray, statue labels, name tags, touch buttons): a running
-- client whose viewport is a phone's height, or in Studio a check's override (_SetPhone). With no camera, or a viewport
-- that is not drawn (boot, a minimised window, Studio with its display asleep), it keeps the answer the layout has, and
-- before any answer it is not a phone: a 1x1 viewport never gives a desktop the phone rows, and a camera swap never
-- takes them from a phone. The overlays' PhoneTileSize keeps to the viewport alone (isPhone).
function UIKit.IsPhone(): boolean
	if forcedPhone ~= nil then
		return forcedPhone
	end
	local camera = workspace.CurrentCamera
	if camera == nil or viewportUnset(camera) then
		return phoneNow == true
	end
	return isPhone()
end
```
Current code (UIKit:2392-2394):
```lua
local phoneListeners: { (boolean) -> () } = {}
local phoneNow: boolean? = nil
local phoneWatching = false
```
Replacement code:
```lua
local phoneListeners: { (boolean) -> () } = {}
local phoneWatching = false
```
No other change is needed: phoneCheck already compares `UIKit.IsPhone()` with `phoneNow`, so an unset viewport is never treated as a change. Verify it this way:
1. Start a desktop Studio play session.
2. Cover or minimise Studio until the Client's `workspace.CurrentCamera.ViewportSize` reads 1x1.
3. Run the Client chunk `return game.Players.LocalPlayer.PlayerScripts.Controllers.PhoneLayout.Run:Invoke("State")`. It must show isPhone false, and `PlayerGui.HubHud:GetAttribute("PhoneLayout")` must be false. Before this fix both read true.
4. `Run:Invoke("SetPhone", true)` must still apply the phone rows.
Re-run ui/99-mobile-check.luau afterwards: its fresh UIKit copy needs the new Theme.Kit row, which it gets through ReloadTheme.

#2 [MEDIUM]: PhoneLayout's per-character and per-tag connections outlive a respawn
Location: StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout:43-46 and 53-132 (mirror: StarterPlayer/StarterPlayerScripts/Controllers/PhoneLayout.luau:66, :127)
Expected: Every Connect is disconnected, or its owner destroyed, on every exit (lifecycle rule). Per the scripter's own proof, a respawn parents the old character away and does not destroy it.
Actual:
- `watchCharacter` connects `character.ChildAdded` on every character and never disconnects it. This runs on every client, desktop included.
- On a phone, `styleTag` connects `tag.Destroying:Once(function() kept[tag] = nil end)`. That closure captures the tag. On an old character's tag that is never destroyed, the connection stays, and the tag's own signal keeps the tag alive.
- The scripter's unwatchHead fix drops the `kept` entry, but both connections remain.
Impact: One connection per respawn per character on every client, plus, on phones, one BillboardGui subtree per respawn per watched character. It grows with deaths over a session (a Bed Wars server dies a lot). The memory cost is unmeasured, and it depends on the engine never destroying old characters.
Fix: luau-scripter — make three changes:
- Track character connections in a `characters` table and end them when the character is removed.
- Drop `kept` entries from the Head watch (ChildRemoved and unwatchHead), so no tag carries a connection of its own.
- When a Head leaves the world, give its tag back its own values. A Head that comes back is then styled from its real values.
Current code (PhoneLayout:43-46):
```lua
local initialized = false
local phone = false
local kept: { [BillboardGui]: Kept } = {}
local heads: { [Instance]: { RBXScriptConnection } } = {}
```
Replacement code:
```lua
local initialized = false
local phone = false
local kept: { [BillboardGui]: Kept } = {}
local heads: { [Instance]: { RBXScriptConnection } } = {}
local characters: { [Instance]: { RBXScriptConnection } } = {}
```
Current code (PhoneLayout:53-132, from `-- One tag as the layout says now.` through the end of `watchCharacter`):
```lua
-- One tag as the layout says now. The first phone change keeps what it had; leaving the phone gives that back.
local function styleTag(tag: BillboardGui)
	if not phone then
		local was = kept[tag]
		if was then
			kept[tag] = nil
			tag.Enabled = was.Enabled
			tag.MaxDistance = was.MaxDistance
		end
		return
	end
	if not kept[tag] then
		kept[tag] = { Enabled = tag.Enabled, MaxDistance = tag.MaxDistance }
		tag.Destroying:Once(function()
			kept[tag] = nil
		end)
	end
	if isOwn(tag) then
		tag.Enabled = false
	else
		tag.MaxDistance = TAG.PhoneMaxDistance
	end
end

local function tagOf(head: Instance): BillboardGui?
	local tag = head:FindFirstChild(TAG_NAME)
	return if tag and tag:IsA("BillboardGui") then tag else nil
end

local function unwatchHead(head: Instance)
	local connections = heads[head]
	if connections then
		heads[head] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
	-- A respawn parents the old character away rather than destroying it, so its tag never fires Destroying: forget
	-- that tag here, or a phone session would keep one per death.
	local tag = tagOf(head)
	if tag then
		kept[tag] = nil
	end
end

-- A Head's tag now, and any tag the server puts there later. It stops when the Head leaves the world.
local function watchHead(head: Instance)
	if heads[head] then
		return
	end
	heads[head] = {
		head.ChildAdded:Connect(function(child)
			if child.Name == TAG_NAME and child:IsA("BillboardGui") then
				styleTag(child)
			end
		end),
		head.AncestryChanged:Connect(function()
			if not head:IsDescendantOf(workspace) then
				unwatchHead(head)
			end
		end),
	}
	local tag = tagOf(head)
	if tag then
		styleTag(tag)
	end
end

-- A character's Head, now or when it arrives (streaming, or a rig still being built). The connection ends with it.
local function watchCharacter(character: Instance)
	local head = character:FindFirstChild(HEAD_NAME)
	if head then
		watchHead(head)
	end
	character.ChildAdded:Connect(function(child)
		if child.Name == HEAD_NAME then
			watchHead(child)
		end
	end)
end
```
Replacement code (paste as-is; watchPlayer, watchBots, setPhone, Debug, run and Init stay unchanged):
```lua
-- One tag as the layout says now. The first phone change keeps what it had; leaving the phone gives that back. A kept
-- entry ends with its Head's watch (ChildRemoved, unwatchHead), so no tag holds a connection of its own.
local function styleTag(tag: BillboardGui)
	if not phone then
		local was = kept[tag]
		if was then
			kept[tag] = nil
			tag.Enabled = was.Enabled
			tag.MaxDistance = was.MaxDistance
		end
		return
	end
	if not kept[tag] then
		kept[tag] = { Enabled = tag.Enabled, MaxDistance = tag.MaxDistance }
	end
	if isOwn(tag) then
		tag.Enabled = false
	else
		tag.MaxDistance = TAG.PhoneMaxDistance
	end
end

local function tagOf(head: Instance): BillboardGui?
	local tag = head:FindFirstChild(TAG_NAME)
	return if tag and tag:IsA("BillboardGui") then tag else nil
end

-- A tag gets back the values it had before the phone layout, and is forgotten.
local function releaseTag(tag: BillboardGui)
	local was = kept[tag]
	if was then
		kept[tag] = nil
		tag.Enabled = was.Enabled
		tag.MaxDistance = was.MaxDistance
	end
end

local function unwatchHead(head: Instance)
	local connections = heads[head]
	if connections then
		heads[head] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
	-- A respawn parents the old character away rather than destroying it, so its tag never fires Destroying. It gets
	-- its own values back here: a phone session keeps no entry per death, and a Head that comes back is styled afresh.
	local tag = tagOf(head)
	if tag then
		releaseTag(tag)
	end
end

-- A Head's tag now, and any tag the server puts there later. It stops when the Head leaves the world.
local function watchHead(head: Instance)
	if heads[head] then
		return
	end
	heads[head] = {
		head.ChildAdded:Connect(function(child)
			if child.Name == TAG_NAME and child:IsA("BillboardGui") then
				styleTag(child)
			end
		end),
		head.ChildRemoved:Connect(function(child)
			if child:IsA("BillboardGui") then
				kept[child] = nil -- the server rebuilt the tag: the old one is gone
			end
		end),
		head.AncestryChanged:Connect(function()
			if not head:IsDescendantOf(workspace) then
				unwatchHead(head)
			end
		end),
	}
	local tag = tagOf(head)
	if tag then
		styleTag(tag)
	end
end

local function unwatchCharacter(character: Instance)
	local connections = characters[character]
	if connections then
		characters[character] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- A character's Head, now or when it arrives (streaming, or a rig still being built). The watch ends when the character
-- is removed: a respawn parents it to nil, and a bot is destroyed.
local function watchCharacter(character: Instance)
	if characters[character] then
		return
	end
	local head = character:FindFirstChild(HEAD_NAME)
	if head then
		watchHead(head)
	end
	characters[character] = {
		character.ChildAdded:Connect(function(child)
			if child.Name == HEAD_NAME then
				watchHead(child)
			end
		end),
		character.AncestryChanged:Connect(function()
			if character.Parent == nil then
				unwatchCharacter(character)
			elseif character:IsDescendantOf(workspace) then
				local back = character:FindFirstChild(HEAD_NAME)
				if back then
					watchHead(back) -- moved out of the world and back: its Head is watched again (watchHead is idempotent)
				end
			end
		end),
	}
end
```
Verify it in a play session with `_SetPhone(true)`:
1. Respawn the local player and a second participant five times each.
2. `Run:Invoke("State")`: `tags.kept` and `tags.heads` must equal the number of live characters, not grow per death.
3. The own tag must still come up hidden after each respawn.
4. Bot_1 must read 30 and then 60 across `SetPhone` true/false.

#3 [LOW]: The tray's two columns overlap when the content is about 389 px tall or more (scripter #2)
Location: ReplicatedStorage.Shared.Theme:1147, the Theme.Phone.HubHud AudioToggles row (mirror: ReplicatedStorage/Shared/Theme.luau:1147)
Expected: A gap between LeftGrid and AudioToggles.
Actual: LeftGrid's width is 0.3554 x H (RelativeYY), capped by its UISizeConstraint at MaxSize (148,186), so its right edge reaches 88 + 148 = 236, past the toggles at 226 (Studio: StarterGui.HubHud.LeftGrid.UISizeConstraint).
Impact: At most 10 px of overlap while the tray is open, on rare tall phone viewports.
Fix: luau-scripter, on the next touch, once experience-designer approves moving the spec value 18 px. Change `Position = UDim2.fromOffset(226, 56),` to `Position = UDim2.fromOffset(244, 56), -- 88 + LeftGrid's 148 px MaxSize width + an 8 px gap`. At W=772 the tray then ends at 356.

#4 [LOW]: The XpBar can touch the hotbar's top when the content is about 366 px tall or more (scripter #3)
Location: ReplicatedStorage.Shared.Theme, the Theme.Phone.MatchHud XpBar row `(0.5,0,1,-60)`
Expected: Clear of the hotbar.
Actual: The hotbar is 0.1325 x H tall, so its top passes H-60 on tall viewports: about 1 px at an iPhone Pro Max and up to about 10 px at 500.
Fix: experience-designer / architect — later. Either tie the row's offset to the hotbar's height (a Scale term), or accept it.

#5 [LOW]: The ItemShop panel sits 9 px left of the content at W=772 (scripter #1; this existed before the change)
Location: StarterGui.ItemShop.Panel (600 px wide)
Expected: Inside 0..772.
Actual: The panel starts at x -9 and the title icon at x -2 on a notched iPhone. It is clean at 844 and on desktop.
Fix: Later. experience-designer adds a Theme.Phone.ItemShop row. luau-scripter then wires UIKit.WatchPhone, ApplyPhoneRows and RestorePhoneRows in the ItemShop controller, the same way MatchHud.Init does. This is not a regression from this change.

#6 [LOW]: The tray has no fade (scripter #4)
Location: UIKit.TrayIn / TrayOut (UIKit:2185-2223)
Expected: The spec's "UIScale 0.85 to 1 plus a fade".
Actual: The UIScale pop and leave only.
Fix: experience-designer decides: either wrap LeftGrid and AudioToggles in a CanvasGroup (a structure change), or drop the fade. I agree with the scripter not to fake it by fading descendants: that would fight the kit's own transparency writers.

#7 [LOW]: The phone layout is defined by viewport height alone (a design boundary for the GM)
Location: UIKit.isPhone (UIKit:181-186); StarterGui.ScreenOrientation = Sensor (read in Studio)
Expected (spec): The phone layout applies to phones in landscape; desktops and tablets keep today's layout.
Actual:
- Because ScreenOrientation is Sensor, a phone held in portrait (viewport height about 780) keeps the full desktop HUD, as on v451.
- A desktop window shorter than 500 px takes the phone layout. That is by the spec's definition, and it is the same rule PhoneTileSize already used.
Fix: experience-designer decides: lock StarterGui.ScreenOrientation to LandscapeSensor, or accept portrait as it is. Accepting the short-desktop-window case is my recommendation: the tray works with a mouse.

#8 [LOW]: The mobile check has to run in parts (scripter #6), and its ItemShop samples can stay in the saved place
Location: T-Interactive/games/voxelwars/ui/99-mobile-check.luau:367-394 (this block existed before the change)
Actual:
- One execute_luau call loses its MCP reply.
- Separately, the check parents 5 tabs and 12 cells into the saved StarterGui.ItemShop and destroys them only if `P.check("ItemShop", ...)` returns. An error between lines 373 and 393 leaves them saved in the place.
Fix: ui-designer — split the file into a set-up part and batched P.check / P.crowd runs, and wrap line 391 as `local okShop, shopLine = pcall(P.check, "ItemShop", { "Panel" }, {}); table.insert(out, if okShop then shopLine else "ItemShop: ERROR " .. tostring(shopLine))`, so the sample loop always runs.

#9 [LOW]: A tunable lives in code
Location: StarterPlayer.StarterPlayerScripts.Controllers.PhoneLayout:37, `local BOT_FOLDER_WAIT_SECONDS = 30`
Fix: luau-scripter, on the next touch. Add `BotFolderWaitSeconds = 30, -- seconds PhoneLayout waits for Workspace.VoxelBots` to MetaConfig NameTag (after line 707), then use `local BOT_FOLDER_WAIT_SECONDS = TAG.BotFolderWaitSeconds`.

SCRIPTER'S ISSUES (judged):
- #1 (the ItemShop 9 px at W=772): LOW, later → issue #5 (existed before; not caused by this change).
- #2 (the tray columns touch on tall phones): LOW, later, with the one-line row ready → issue #3.
- #3 (the XpBar touches the hotbar on tall phones): LOW, later → issue #4.
- #4 (no tray fade): LOW, experience-designer's decision → issue #6.
- #5 (a bare LoadCharacter gives no NameTag): NOT A DEFECT, so no issue. Every live player spawn either goes through LobbyService.SendToLobby, which spawns and then calls CosmeticService.Dress (LobbyService:219-232, Dress at :231), or through MatchService, which calls Spawn (:381) and then Dress (:392). SendToLobby covers:
  - PlayerAdded and existing players (LobbyService:419-424)
  - the hub death route (Main.server.luau:143-147, SendToLobby after LobbyRespawnDelay)
  Only a test's direct Player:LoadCharacter() skips the tag.
- #6 (the check needs to run in parts): LOW, process → issue #8.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74; this change touches no purchase code. The only PurchaseFinished handler is on the server: PassService:225/294 re-checks ownership, unchanged.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not affected by this change. No paid random item or trade path was touched.
- Free text between players: none. search_game_tree finds no TextBox in the place; the only one is in Studio's MaterialPicker plugin GUI. Name tags stay server-built (CosmeticService:322); the client changes only Enabled and MaxDistance.
- Client-supplied amount/reward/position/outcome: none. The change adds no remote and no FireServer: I scanned every added line of the diff for FireServer, InvokeServer and OnServerEvent and found none. Existing Queue_Request and Move_Stance calls are unchanged.

VERIFIED CORRECT:
- Security:
  - Every Studio-only surface is unreachable on live:
    - UIKit._SetPhone asserts RunService:IsStudio() (UIKit:2849-2851).
    - PhoneLayout.Run is created only under `RunService:IsStudio()` (PhoneLayout:251).
    - MetaUI._Test, and with it the new MenuPress, HudPress and TrayOpen, asserts Config.IsStudio (MetaUI:2019).
  - Every new effect is local: PlayerGui attributes (PhoneLayout, PhoneTray), local BillboardGui properties, CAS buttons and local labels. Nothing replicates, so no client can affect another.
- Data: no DataStore, schema or attribute-on-Player writes in the change. SCHEMA N/A.
- Memory and lifecycle (apart from #2):
  - UIKit phoneKept is per root with a Destroying cleanup, and the record is cleared on every Restore (UIKit:2366-2381). trays is per gui with a Destroying cleanup. phoneWarned is bounded by the row keys.
  - WatchPhone has exactly 5 listeners. Each comes from an Init that ClientMain runs once (ClientMain:57, 83, 138, 145, 160; it is a StarterPlayerScripts LocalScript, so it never re-runs). viewportWatch is disconnected before it reconnects on a CurrentCamera change (UIKit:2408-2418).
  - ModeStatues keeps one timer per phoneToken, which exits within 0.25 s of phone off (ModeStatues:544-567), and untrack clears `nearest` (ModeStatues:417-419).
  - The Stance retry is bounded by Stance.Phone.RetryFrames = 10 plus a token, and it cannot error: GetButton returns nil or a button, and SetPosition is only called on a returned button (Stance:116-156).
  - PhoneLayout heads are unwatched when they leave the workspace.
  - HubHud and MatchHud are ResetOnSpawn=false (Studio), so roots and records last the session.
- Restore exactness:
  - Apply keeps every replaced value per instance. A second Apply skips recorded instances: AudioToggles.build (AudioToggles:104-106) adds only the toggles and their UIListLayout and leaves LeftGrid's tray Visible alone.
  - Position on a slide reads and writes slide.Rest, after stopSlide cancels the PushDown tween and voids its delayed callback (UIKit:2279-2299, 1901-1908, 1995-2013). The KillFeed therefore rests at the phone spot and returns exactly.
  - Restore runs trayStop on each recorded GuiObject before writing back, which voids TrayOut's delayed `Visible = false`.
  - No other script writes any recorded key at run time. I grepped every row target across the mirror: the only writers are MetaUI's tray Visible on LeftGrid and AudioToggles (which Restore must overwrite), MatchHud's Hearts Rotation shake, and Visible on ArmorRow and TeamRows, which no row touches.
  - Rows target distinct instances, so the per-instance skip never hides a second row.
  - Repeated flips (rotation under ScreenOrientation Sensor, split screen) re-record from restored values and grow nothing.
- Desktop and tablet gating (focus 1):
  - Every new write is behind PhoneApplied or IsPhone. MetaUI.setTray acts only when phoneHub(). Stance writes only with phoneButtons, or restores only what it kept. ModeStatues.setPhone(false) is a no-op from boot. PhoneLayout.styleTag does nothing without a kept entry when not on a phone. MatchHud.feedLines returns KillFeedLines on desktop. AudioToggles applies only if PhoneApplied(hud).
  - On desktop, ModeStatues.styleLabel equals the old makeLabel values: Size 320 x (Title + Status + Players + 3 x LinePadding), labelReach unchanged off a phone, and line() and sizeLine set the same Size and TextSize (ModeStatues:221-278).
  - The desktop renderKillFeed at MatchHud.Init is harmless: MatchHud is disabled in the hub and re-renders at match start (MatchHud:612-627).
  - Calling WatchPhone in MetaUI before FitTree and BindTree is safe. UI.FitText (UI:104-119) only fits label text, and bindSaved (UIKit:2071-2102) only binds press, spin, tile and icon. Neither writes a row key.
  - The remaining exposure is issue #1 (unset viewport) and the design boundary in #7.
- Menu tray (focus 3):
  - It closes on a tray-tile press (pressHudButton, MetaUI:1563-1572), in openPanelNamed (after the Mode and cutscene guard, which already close it), on setCutsceneHidden(true) (instant), on Mode set (onModeChanged, instant), and on a phone-to-desktop flip (setPhoneHub resets trayOpen). A toggle press keeps it open.
  - TrayIn turns around mid-leave. Reduced motion or Polish off makes every change instant.
  - The badge is the sum over the "LeftGrid." HUD_BUTTONS rows with a badge (Classes + Upgrades + Index; Locker has none). It is hidden while the tray is open and bumps only on a rise, with its own badgeShown key "MenuButton".
  - Every hub action stays reachable: the tiles and toggles through Menu, Shop and Chests unchanged, and the stations in the world.
- ModeStatues (focus 4): a 0.25 s timer runs over 6 statues with one Attachment distance each. Enabled is written only on change (render compares). Statues streamed out are untracked and nearest is cleared; labels or rows that are missing are skipped. Prompts are unaffected (all still enabled in the hub).
- Cross-system:
  - Every Theme.Phone path matches a saved instance (Studio): HubHud MenuButton (saved Visible=false), LeftGrid, GoalChip and ClassStrip; MatchHud Hearts (Heart1..10, no layout), ArmorRow (Armor1..10), XpBar, InfoPanel.Teams.TeamRow1..4 (saved, shown and hidden, never created) and KillFeed (Line1..3 plus a UIListLayout).
  - AudioToggles and its UIListLayout are built at run time (AudioToggles:68-86).
  - Every Config key the code reads exists by name: Stance.Phone, Meta NameTag.PhoneMaxDistance, Meta MatchHud.KillFeedLinesPhone, Statues.Label.Phone and Theme.Motion.Tray.FromScale.
- Conventions:
  - --!strict is on line 1 of all 11 scripts. Only task.* is used, with no wait, spawn or delay. Instance.new never takes a parent argument.
  - Tunables are rows in Theme, Config and MetaConfig, apart from #9.
  - Selene reports 0/0/0 and StyLua --check is clean (re-run by me). Studio bytes equal the mirror for all 11 scripts.
  - In Edit: 128 scripts, no AgentHelpers, no VW_MobileCheck or VW_MobileCheckKit, no PhoneLayout.Run, DevPlayLock nil.
- Not confirmed:
  - The CAS Sprint and Crouch size and place, and whether 10 retry frames cover the engine making the buttons at boot and after a respawn. Step: in Aiden's planned phone session, check right after joining and after one death that Sprint sits above the jump button and the "Crouch" title does not wrap.
  - Whether a live desktop's first frame or a minimised Windows client reports a viewport of 500 px or less (#1).
  - Whether the engine destroys old player characters (#2's memory cost).
  - Whether another player's tag that streams out and back in returns at MaxDistance 30 (StreamingEnabled is true). Step: in a phone session, walk 300+ studs away from a second player and back, then `Run:Invoke("State")` otherDistances.
  - I did not run a strict type-check (pipeline/vendor has no luau-analyze).
  - I did not re-run the scripter's play-session proofs (0 differences on _SetPhone(false), desktop baseline). I accepted them as reported.

WAITING ON AIDEN:
- None. The spec's planned phone session on Aiden's device is a test step, not a gate; it carries the touch-button check above.

FIX ORDER: #1 and #2 are independent (#1 is UIKit plus Theme, #2 is PhoneLayout), so do both in one luau-scripter round. Then mirror, run mirror-gate, and send it back to me for a FOCUSED re-review of those two hunks. LOW #3 through #9 wait for the next touch or the named design decision. None of them blocks a PASS.

VERDICT: NEEDS FIXES
