=== REVIEW REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; review round 1, client core and HUD scope)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-reviewer-1-client-core.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1); an RB block beats rev 3, rev 3 beats rev 2
Task: First review of the new client core and HUD: DropClient, Client.{ClientState, BeatInput, MusicSync, CameraRig, Notify, ButtonFeel, Sfx, Hud, Panels} and the TapGui / DropGui / YouTag tree they drive
Scope: FULL — 10 scripts read in full (6,477 lines), 14 integration points checked; out of scope: StageFx, CrowdFx, AnimSync and HoloShop (parallel reviewer; HoloShop read only at its HoloTagButton contract), the server services and shared config (parallel reviewer; read only where a client contract is at stake)
Completeness: every in-scope script read to its last line, counts matched (manifest: DropClient 297, ClientState 2096, BeatInput 305, MusicSync 407, CameraRig 331, Notify 465, ButtonFeel 138, Sfx 221, Hud 1177, Panels 1040); every cited line re-read in Studio with script_read (identical to the mirror)
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 13 (CRITICAL 0, HIGH 0, MEDIUM 8, LOW 5)

#1 [MEDIUM]: The movement controls are never disabled when PlayerModule is not in PlayerScripts within 10 s (the GM's boot-check warning)
Location: StarterPlayer.StarterPlayerScripts.DropClient:80-97 (mirror: StarterPlayer/StarterPlayerScripts/DropClient.client.luau:84); StarterPlayer.DevTouchMovementMode / DevComputerMovementMode (both UserChoice today)
Expected: A:476 and the Mobile Checklist (A:1332): the PlayerModule controls are disabled and touch controls are off, because the avatar never moves.   Actual: one WaitForChild("PlayerModule", 10); on timeout it warns "movement controls stay on" and gives up for the whole session, so GetControls():Disable() never runs, and a module that arrives after 10 s is never disabled. GuiService.TouchControlsEnabled = false (line 82) is the only other layer.
Impact: On desktop and gamepad the movement controller stays live. Today that is inert: the root is anchored, WalkSpeed is 0, and Space / ButtonA are sunk by DropTap. On phones, TouchControlsEnabled = false should already make the ControlModule hide its TouchGui and turn its touch controller off, but that is not confirmed (see verification). If the thumbstick and jump button do show, they cover the bottom-left BoostBar and the bottom-right zone and take the touches there, so taps in those corners never reach TapZone.
Fix: luau-scripter — (a) replace disableControls with the block below: no cut-off, and the controls are disabled whenever the module lands; (b) run the edit-time chunk below once, so that no movement controller is ever made on any device whatever the lookup does. The open place-save gate keeps it, so no new gate is needed. Verify: a play session in Studio's device emulator on a phone profile shows no PlayerGui.TouchGui (or it is Enabled false), and no DropClient PlayerModule warning.
Current code:
```lua
-- Controls: the server anchors the DJ on the deck; Space and taps belong to BeatInput.
local function disableControls()
	GuiService.TouchControlsEnabled = false
	local playerScripts = player:WaitForChild("PlayerScripts")
	local playerModule = playerScripts:WaitForChild("PlayerModule", PLAYER_MODULE_WAIT_SECONDS)
	if playerModule == nil or not playerModule:IsA("ModuleScript") then
		warn("DropClient: PlayerScripts.PlayerModule not found; movement controls stay on")
		return
	end
	local ok, err = pcall(function()
		local module = require(playerModule) :: any
		module:GetControls():Disable()
	end)
	if not ok then
		warn("DropClient: could not turn the controls off: " .. tostring(err))
	end
end
task.spawn(disableControls)
```
Replacement code (complete block, paste as-is):
```lua
-- Controls: the server anchors the DJ on the deck; Space, ButtonA and every tap belong to BeatInput.
-- Three layers, so no single one decides it: GuiService.TouchControlsEnabled = false (the
-- ControlModule hides its TouchGui and turns its touch controller off while it is false);
-- StarterPlayer DevTouchMovementMode / DevComputerMovementMode = Scriptable, set at edit time (no
-- movement controller is ever made); and the PlayerModule's controls, disabled whenever the engine
-- puts the module in PlayerScripts. It can land after this script starts, so there is no cut-off.
local PLAYER_MODULE_NAME = "PlayerModule"

local function disableControls()
	GuiService.TouchControlsEnabled = false
	local playerScripts = player:WaitForChild("PlayerScripts")
	local settled = false -- the controls are off, or the module failed and said so
	local connection: RBXScriptConnection? = nil
	local function tryDisable(candidate: Instance)
		if settled or candidate.Name ~= PLAYER_MODULE_NAME or not candidate:IsA("ModuleScript") then
			return
		end
		settled = true
		if connection then
			connection:Disconnect()
		end
		local ok, err = pcall(function()
			local module = require(candidate) :: any
			module:GetControls():Disable()
		end)
		if not ok then
			warn("DropClient: could not turn the movement controls off: " .. tostring(err))
		end
	end
	connection = playerScripts.ChildAdded:Connect(tryDisable)
	local existing = playerScripts:FindFirstChild(PLAYER_MODULE_NAME)
	if existing then
		tryDisable(existing)
	end
	task.delay(PLAYER_MODULE_WAIT_SECONDS, function()
		if not settled then
			warn(
				"DropClient: PlayerScripts.PlayerModule has not arrived after "
					.. PLAYER_MODULE_WAIT_SECONDS
					.. " s; touch controls stay off and its controls go off when it lands"
			)
		end
	end)
end
task.spawn(disableControls)
```
Edit-time chunk (luau-scripter, execute_luau, datamodel_type "Edit"; expected return "Enum.DevTouchMovementMode.Scriptable / Enum.DevComputerMovementMode.Scriptable"):
```lua
-- HYPE DROP: the DJ never walks, so no movement controller on any device (thumbstick, jump button, WASD).
local StarterPlayer = game:GetService("StarterPlayer")
StarterPlayer.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
StarterPlayer.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
return tostring(StarterPlayer.DevTouchMovementMode) .. " / " .. tostring(StarterPlayer.DevComputerMovementMode)
```

#2 [MEDIUM]: The preload passes animation ids to PreloadAsync as bare strings, so they are fetched as images and fail (the GM's boot-check defect)
Location: StarterPlayer.StarterPlayerScripts.DropClient:276-288 (mirror: StarterPlayer/StarterPlayerScripts/DropClient.client.luau:281)
Expected: rev 3 A4 says the shared assets are preloaded after your booth (Perf.PreloadOwnFirst), with each id fetched as its own asset type.   Actual: every Assets.Animations id (12 non-empty) goes in as a string next to the Assets.Images ids. PreloadAsync treats a string as an image, so each animation fails with "ContentId ... failed due to: Asset type does not match requested type".
Impact: The 12 clips are never preloaded, so AnimSync's first LoadAnimation of each one fetches it cold and the first cue can play late. Every client boot also logs 12 failure lines (32 in the GM's log), which bury real errors in every play-test output.
Fix: luau-scripter — wrap each animation id in an unparented Animation instance. Image ids stay strings, which PreloadAsync already fetches as images (the correct type).
Current code:
```lua
	local sharedAssets: { any } = {}
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if assetsFolder then
		table.insert(sharedAssets, assetsFolder)
	end
	for _, list in { Assets.Animations, Assets.Images } do
		for _, contentId in list do
			if contentId ~= "" then
				table.insert(sharedAssets, contentId)
			end
		end
	end
	preload(sharedAssets, "the shared assets")
```
Replacement code (complete block, paste as-is):
```lua
	local sharedAssets: { any } = {}
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if assetsFolder then
		table.insert(sharedAssets, assetsFolder)
	end
	-- PreloadAsync fetches a bare content-id string as an image: right for Assets.Images (the
	-- impostor decals), wrong for an animation ("Asset type does not match requested type"). Each
	-- animation id goes in as an unparented Animation, which PreloadAsync fetches as an animation.
	for key, contentId in Assets.Animations do
		if contentId ~= "" then
			local animation = Instance.new("Animation")
			animation.Name = key
			animation.AnimationId = contentId
			table.insert(sharedAssets, animation)
		end
	end
	for _, contentId in Assets.Images do
		if contentId ~= "" then
			table.insert(sharedAssets, contentId)
		end
	end
	preload(sharedAssets, "the shared assets")
```

#3 [MEDIUM]: Tap batches are spaced only 50 ms over the server's Rhythm_TapBatch cooldown, so network jitter drops whole batches; beat-0 taps reach the server during the Gap
Location: StarterPlayer.StarterPlayerScripts.Client.BeatInput:32-33 and 116-128 (mirror: StarterPlayer/StarterPlayerScripts/Client/BeatInput.luau:121); contract: ServerScriptService.Services.RhythmService:698 (RateLimiter.allow) and :722 (`not track.playing`), Balance.RemoteCooldowns.Rhythm_TapBatch 0.1 vs Balance.Rhythm.BatchSeconds 0.15
Expected: each tap the client judges and sends reaches scoreTap. ClientState already spaces every other remote by RemoteCooldowns plus Ui.SendGapMarginSeconds (0.1, "network jitter").   Actual: BeatInput spaces batches by BatchSeconds (0.15 s, timed on the client) against the server's 0.1 s RateLimiter gap (timed on the server at arrival). A batch arriving less than 0.1 s after the last accepted one is dropped whole, so any 50 ms of relative delay drops a batch. A lost-and-resent packet delivers the next batch together with it and always drops it. Separately, a tap made in the half beat before TrackStartTime is judged for slot 0 and sent at once; if it arrives before the server's Heartbeat flips `_playing`, RhythmService:722 drops the batch.
Impact: On mobile links (A:600 itself cites 30-100 ms jitter), taps the screen showed as PERFECT or GOOD never score: no Cheers, meter, crowd hit or drop hit. Combos survive one lost beat (ComboGraceBeats 2) but not two, and the first beat of every track is lost for anyone who taps slightly early.
Fix: luau-scripter — space batches by max(BatchSeconds, the cooldown + Ui.SendGapMarginSeconds), which is 0.2 s with today's values. Hold a pre-start tap until TrackStartTime plus the margin. Ages stay well inside MaxTapAgeSeconds 0.8 and the 2-beat ScoreLag. For the server reviewer: lowering RemoteCooldowns.Rhythm_TapBatch to about 0.05 would also do; MaxTapsPerSecond 12, MaxTapsPerBatch 8 and `t > lastTapTime` already bound a spammer. Not confirmed at run time, because Studio's loopback has no jitter. To confirm: on a phone over cellular, tap steadily for 2 minutes, then compare the client's Perfect+Good predictions (TapGui LastJudgement changes) with the server's Hits delta. A gap beyond the Extra taps means dropped batches.
Current code (constants):
```lua
local ACTION_TAP = "DropTap"
local ACTION_GEAR = "DropGear"
```
Replacement code (constants):
```lua
local ACTION_TAP = "DropTap"
local ACTION_GEAR = "DropGear"
local REMOTE_TAP_BATCH = "Rhythm_TapBatch" -- the server's RateLimiter key
```
Current code (queueTap):
```lua
local function queueTap(t: number)
	if #_queue >= Rhythm.MaxTapsPerBatch then
		return -- the rest of this batch window is dropped
	end
	table.insert(_queue, t)
	local wait = _lastSendAt + Rhythm.BatchSeconds - os.clock()
	if wait <= 0 then
		flush()
	elseif not _flushScheduled then
		_flushScheduled = true
		task.delay(wait, scheduledFlush)
	end
end
```
Replacement code (complete block, paste as-is):
```lua
-- Seconds kept between two batches: Rhythm.BatchSeconds, and never less than the server's
-- RemoteCooldowns.Rhythm_TapBatch plus Ui.SendGapMarginSeconds (the jitter margin ClientState keeps
-- for every other remote). RateLimiter.allow drops a whole batch that lands inside the cooldown, so
-- two batches the network bunches together (jitter, a resent packet) must still clear it.
local function batchGap(): number
	local cooldowns = Balance.RemoteCooldowns
	local cooldown = cooldowns[REMOTE_TAP_BATCH] or cooldowns.Default
	return math.max(Rhythm.BatchSeconds, cooldown + Balance.Ui.SendGapMarginSeconds)
end

local function queueTap(t: number)
	if #_queue >= Rhythm.MaxTapsPerBatch then
		return -- the rest of this batch window is dropped
	end
	table.insert(_queue, t)
	-- A tap judged for beat 0 but made just before TrackStartTime would reach RhythmService while
	-- the track is still in its Gap (a batch is dropped unless the track is playing): it waits for
	-- the start, plus the same margin for the server's next Heartbeat.
	local untilStart = ClientState.trackStart()
		+ Balance.Ui.SendGapMarginSeconds
		- workspace:GetServerTimeNow()
	local wait = math.max(_lastSendAt + batchGap() - os.clock(), untilStart)
	if wait <= 0 then
		flush()
	elseif not _flushScheduled then
		_flushScheduled = true
		task.delay(wait, scheduledFlush)
	end
end
```

#4 [MEDIUM]: A quick "change, then change back" on a setting ends on the value the player left
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:1164-1215 (mirror: StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:1178)
Expected: the server ends on the value of the last control the player pressed (Settings_Set A:607 through requestSetting).   Actual: pumpSettings settles a request once Set_<key> equals it, even while a different value of that key is still in flight. Example: Off is sent, then the player presses On again within one round trip. On equals the still-published On, so it is cleared without a send, and the server then applies the in-flight Off.
Impact: A double tap on CameraKick, BeatHelper or BeatClick, or an Up-then-Down on Music, Sfx or Offset (common on phones), leaves the server holding a value the player did not choose; the panel flips to it by itself a moment later. The same holds for Reduced Motion (a photosensitivity setting) and the audio offset, which changes scoring.
Fix: luau-scripter — track the value in flight per key. Settle only when Set_<key> equals the request and nothing else is in flight; otherwise send the request so it lands after the in-flight one (remote events from one client arrive in order).
Current code:
```lua
-- Sends requested settings one at a time (the server rate-limits Settings_Set per player), sends a
-- request again when Set_<key> has not echoed it within Ui.SendAckSeconds, and gives up after
-- Ui.SendRetries sends (the server refused: its own value shows again).
local function pumpSettings()
	if next(_wanted) == nil then
		return
	end
	local now = os.clock()
	local dropped = false
	for key, wanted in table.clone(_wanted) do
		local row = Content.SettingByKey[key]
		local published =
			ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
		local sentAt = _wantedSentAt[key]
		if published == wanted then
			_wanted[key] = nil
			_wantedTries[key] = nil
			_wantedSentAt[key] = nil
		elseif sentAt == nil or now - sentAt >= Ui.SendAckSeconds then
			local tries = _wantedTries[key] or 0
			if tries >= Ui.SendRetries then
				_wanted[key] = nil
				_wantedTries[key] = nil
				_wantedSentAt[key] = nil
				dropped = true
			elseif claimSend(REMOTE_SETTINGS_SET) then
				_wantedTries[key] = tries + 1
				_wantedSentAt[key] = now
				ClientState.Remotes.Settings_Set:FireServer(Content.SettingIndex[key], wanted)
			end
		end
	end
	if dropped then
		settingsChanged()
	end
end

-- Asks the server to set a Content.Settings row (Settings_Set(settingIndex, valueIndex)). The value
-- applies here at once (setting(), quality(), reducedMotion() and the Setting signal) and stays
-- until the server echoes it in Set_<key> or refuses it. False for a key or value out of range.
function ClientState.requestSetting(key: string, value: number): boolean
	local row = Content.SettingByKey[key]
	if row == nil or ClientState.whole(value, row.min, row.max) == nil then
		return false
	end
	_wanted[key] = value
	_wantedTries[key] = 0
	_wantedSentAt[key] = nil
	settingsChanged()
	pumpSettings()
	return true
end
```
Replacement code (complete block, paste as-is):
```lua
-- The value last sent per key, until Set_<key> echoes the request or the request is dropped.
local _inFlight: { [string]: number } = {}

local function clearWanted(key: string)
	_wanted[key] = nil
	_wantedTries[key] = nil
	_wantedSentAt[key] = nil
	_inFlight[key] = nil
end

-- Sends requested settings one at a time (the server rate-limits Settings_Set per player), sends a
-- request again when Set_<key> has not echoed it within Ui.SendAckSeconds, and gives up after
-- Ui.SendRetries sends (the server refused: its own value shows again). A request is settled only
-- when Set_<key> equals it and no other value of that key is still on its way: after a quick
-- "On, Off, On" the published On is stale while Off is in flight, so On is sent again and lands
-- after Off (one client's remote events arrive in order).
local function pumpSettings()
	if next(_wanted) == nil then
		return
	end
	local now = os.clock()
	local dropped = false
	for key, wanted in table.clone(_wanted) do
		local row = Content.SettingByKey[key]
		local published =
			ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
		local inFlight = _inFlight[key]
		local sentAt = _wantedSentAt[key]
		if published == wanted and (inFlight == nil or inFlight == wanted) then
			clearWanted(key)
		elseif sentAt == nil or now - sentAt >= Ui.SendAckSeconds then
			local tries = _wantedTries[key] or 0
			if tries >= Ui.SendRetries then
				clearWanted(key)
				dropped = true
			elseif claimSend(REMOTE_SETTINGS_SET) then
				_wantedTries[key] = tries + 1
				_wantedSentAt[key] = now
				_inFlight[key] = wanted
				ClientState.Remotes.Settings_Set:FireServer(Content.SettingIndex[key], wanted)
			end
		end
	end
	if dropped then
		settingsChanged()
	end
end

-- Asks the server to set a Content.Settings row (Settings_Set(settingIndex, valueIndex)). The value
-- applies here at once (setting(), quality(), reducedMotion() and the Setting signal) and stays
-- until the server echoes it in Set_<key> or refuses it. False for a key or value out of range.
-- Asking again for the value already requested keeps that request's retries and timing.
function ClientState.requestSetting(key: string, value: number): boolean
	local row = Content.SettingByKey[key]
	if row == nil or ClientState.whole(value, row.min, row.max) == nil then
		return false
	end
	if _wanted[key] ~= value then
		_wanted[key] = value
		_wantedTries[key] = 0
		_wantedSentAt[key] = nil
	end
	settingsChanged()
	pumpSettings()
	return true
end
```

#5 [MEDIUM]: ClientState.canAct treats an Unsaved session as one the server accepts; PlayerData.canWrite refuses it
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:726-729 and 1299-1301 (mirror: StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:728); contract: ServerScriptService.Services.PlayerData:1216-1223 (canWrite needs DataState "Ready"), :917-929 and :934-955 (live Unsaved sessions), RhythmService:717, ProgressionService:304/368/418/444/469
Expected: the client's copy of the server rule, in its own words ("Loaded and standing at a booth: the server accepts intents only then"), matches canWrite, which is step 5 of every handler and of the tap batch.   Actual: canAct uses loaded(), which is true for "Unsaved", and canSelectGlow does the same.
Impact: A live Unsaved session comes from a load that failed or a session lock that was lost. In it, BeatInput still judges and plays every tap (PERFECT pops, tap sounds) and sends it, and the panels still send buys, bookings, boosts and glows. The server drops all of them silently, so the screen shows a working game that never pays anything.
Fix: luau-scripter — make canAct and canSelectGlow require DataState Ready, exactly as canWrite does (blocks below). Architect / server reviewer question, not a client fix: should an Unsaved session score and buy in memory with saving off? The NotSaved copy ("your stage is still here") suggests yes. If the server changes that, canAct follows it.
Current code (canAct):
```lua
-- Loaded and standing at a booth: the server accepts intents only then.
function ClientState.canAct(): boolean
	return ClientState.loaded() and ClientState.boothIndex() > 0
end
```
Replacement code (complete function):
```lua
-- Ready and standing at a booth: the server accepts taps and intents only then. Unsaved is not
-- enough: PlayerData.canWrite (step 5 of every handler, and of RhythmService's tap batch) needs
-- DataState "Ready", so every tap and intent of an Unsaved session is refused.
function ClientState.canAct(): boolean
	return ClientState.dataState() == States.DataReady and ClientState.boothIndex() > 0
end
```
Current code (inside canSelectGlow):
```lua
	if not ClientState.loaded() then
		return false, Refusals.NotReady
	end
```
Replacement code:
```lua
	if ClientState.dataState() ~= States.DataReady then
		return false, Refusals.NotReady -- Style_SelectGlow needs PlayerData.canWrite (Ready)
	end
```

#6 [MEDIUM]: Under Reduced Motion, a quick tap on HOLD leaves the camera stuck on the lineup
Location: StarterPlayer.StarterPlayerScripts.Client.CameraRig:269-282 (mirror: StarterPlayer/StarterPlayerScripts/Client/CameraRig.luau:279)
Expected: HOLD holds the wide shot while pressed and returns when released (A:1132; CameraRig header line 17).   Actual: under Reduced Motion, moveTo(Lineup) is a cross-fade that cuts only at its middle (Camera.RmFadeSeconds / 2 = 0.15 s). A release before then (a phone tap is about 0.1 s) finds mode Booth and does nothing. stepFade then cuts to Lineup, `_lineup` is false, and nothing ever moves the camera back; closing Settings does not help either, because releaseLineup returns early.
Impact: For players with Reduced Motion on (the default "Auto" follows the device), the booth view is lost until HOLD is pressed and held again. Meanwhile the ring stays parked, the HoloShop tag is hidden (mode is not Booth), and headline wide shots and the drop punch are skipped.
Fix: luau-scripter — when the hold flips, drop a pending Reduced Motion cut aimed at the other side. Without Reduced Motion `_fadeTo` is always nil, so that path is unchanged.
Current code:
```lua
-- Holds the wide shot while held is true (SettingsPanel's LineupButton), returns when false.
function CameraRig.setLineup(held: boolean)
	if held == _lineup then
		return
	end
	_lineup = held
	if held then
		if _mode ~= Modes.NoBooth and _mode ~= Modes.Lineup then
			moveTo(Modes.Lineup)
		end
	elseif _mode == Modes.Lineup then
		moveTo(homeMode())
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- Holds the wide shot while held is true (SettingsPanel's LineupButton), returns when false. Under
-- Reduced Motion a move is a cross-fade that cuts at its middle (Camera.RmFadeSeconds / 2 later), so
-- a quick tap on HOLD can release before the cut: a cut still pending toward the other side is
-- dropped, or the camera would cut to the lineup after the release and stay there.
function CameraRig.setLineup(held: boolean)
	if held == _lineup then
		return
	end
	_lineup = held
	local target = if held then Modes.Lineup else homeMode()
	if _fadeTo ~= nil and _fadeTo ~= target then
		_fadeTo = nil -- the overlay still dips and clears, with no cut
	end
	if held then
		if _mode ~= Modes.NoBooth and _mode ~= Modes.Lineup and _fadeTo == nil then
			moveTo(Modes.Lineup)
		end
	elseif _mode == Modes.Lineup then
		moveTo(target)
	end
end
```

#7 [MEDIUM]: Every pointer tap walks DropGui's whole tree to decide whether it was a button press
Location: StarterPlayer.StarterPlayerScripts.Client.BeatInput:198-210 and 264-267 (mirror: StarterPlayer/StarterPlayerScripts/Client/BeatInput.luau:204)
Expected: a hot input path uses cached lookups (performance pass), and the rule that a press on a visible, Active DropGui object is never a beat (A:1058) is kept.   Actual: onDropGui calls dropGui:GetDescendants() on every MouseButton1 or Touch tap and runs IsA and Active on each result. DropGui has 561 descendants at edit time. At run time that grows to about 1,500 once Panels builds its rows (11 gear, 11 checklist, 4 unlock, 7 glow) and their 23 GearPreview ViewportFrame clones of up to 38 instances each, plus ButtonFeel's PressScales.
Impact: Every tap costs one main-thread spike inside the input event, and the spike grows with every row and preview added later. On the low-end phones the game targets that is a frame hitch on every beat tap. The tap time is read first, so scoring is unaffected; the frame is not.
Fix: luau-scripter — keep a set of the only objects that can take a tap: every GuiButton, plus every non-button GuiObject that is Active when it arrives (today the six panels). Maintain it from DescendantAdded and DescendantRemoving, and test those few dozen with the same hitTest. Semantics are unchanged: Active is still read at tap time.
Current code (onDropGui):
```lua
-- A tap at (x, y) lands on a visible, Active DropGui object (a button or an open panel).
local function onDropGui(x: number, y: number): boolean
	local dropGui = _dropGui
	if dropGui == nil or not dropGui.Enabled then
		return false
	end
	for _, object in dropGui:GetDescendants() do
		if object:IsA("GuiObject") and object.Active and hitTest(object, x, y) then
			return true
		end
	end
	return false
end
```
Replacement code (complete block, paste as-is):
```lua
-- DropGui objects that can take a tap: every GuiButton (Active or not: Hud and Panels switch a
-- button's Active at run time) and every non-button GuiObject that is Active when it arrives (the
-- six panels). Kept as DropGui's descendants come and go (RowTemplate clones, toasts, icon
-- previews), so a tap tests these few dozen objects instead of DropGui's whole tree.
local _blockers: { [GuiObject]: boolean } = {}

local function trackBlocker(object: Instance)
	if object:IsA("GuiButton") or (object:IsA("GuiObject") and object.Active) then
		_blockers[object :: GuiObject] = true
	end
end

local function untrackBlocker(object: Instance)
	if object:IsA("GuiObject") then
		_blockers[object] = nil
	end
end

-- A tap at (x, y) lands on a visible, Active DropGui object (a button or an open panel).
local function onDropGui(x: number, y: number): boolean
	local dropGui = _dropGui
	if dropGui == nil or not dropGui.Enabled then
		return false
	end
	for object in _blockers do
		if object.Active and hitTest(object, x, y) then
			return true
		end
	end
	return false
end
```
Current code (start of init):
```lua
function BeatInput.init(context: ClientState.Context)
	_tapGui = context.tapGui
	_dropGui = context.dropGui
	local tapZone = ClientState.find(context.tapGui, TAP_ZONE, "GuiButton")
```
Replacement code (start of init; the rest of init is unchanged):
```lua
function BeatInput.init(context: ClientState.Context)
	_tapGui = context.tapGui
	_dropGui = context.dropGui
	local dropGui = context.dropGui
	if dropGui then
		for _, descendant in dropGui:GetDescendants() do
			trackBlocker(descendant)
		end
		dropGui.DescendantAdded:Connect(trackBlocker)
		dropGui.DescendantRemoving:Connect(untrackBlocker)
	end
	local tapZone = ClientState.find(context.tapGui, TAP_ZONE, "GuiButton")
```

#8 [MEDIUM]: The Hype Shot button is offered during the server's Meter.MinGapBeats after each drop, and the server refuses it there
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState:1329-1336 (mirror: StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:1335); contract: ServerScriptService.Services.RhythmService:942-953 (canUseHypeShot)
Expected: A:609 says a Hype Shot needs "not armed, not in a drop, k ≥ lastDropEnd + Meter.MinGapBeats, not a boss row", and canUseBoost claims to be that rule.   Actual: ownDropBusy covers armed and running only. The server keeps the drop until its payout (endBeat + 1) and then refuses until MinGapBeats (8) past DropEndBeat.
Impact: For about 8 beats (3.2-4.8 s) after each of your drops, Hud shows the Hype Shot button enabled. A press sends Boost_Use, the server refuses it silently (the token is kept), and nothing happens. This is a paid item once the pricing gate (#5) delivers ids.
Fix: luau-scripter — keep the own booth's drop busy until MinGapBeats past its end beat on the raw server clock, within the same track. Hud already re-checks on the next watched change, which during play is the next hit.
Current code:
```lua
-- Your drop is armed or running (a Hype Shot would be refused).
local function ownDropBusy(): boolean
	if _ownIndex < 1 then
		return false
	end
	local cue = _dropCues[_ownIndex]
	return cue ~= nil and not cue.carried and cue.stage < STAGE_END
end
```
Replacement code (complete function, paste as-is):
```lua
-- Your drop is armed or running, or ended less than Meter.MinGapBeats ago on the server clock: a
-- Hype Shot would be refused (RhythmService.canUseHypeShot keeps the drop until its payout, then
-- waits MinGapBeats past DropEndBeat).
local function ownDropBusy(): boolean
	if _ownIndex < 1 then
		return false
	end
	local cue = _dropCues[_ownIndex]
	if cue == nil or cue.carried then
		return false
	end
	if cue.stage < STAGE_END then
		return true
	end
	return cue.trackKey == _trackKey and ClientState.rawBeatNow() < cue.endBeat + Meter.MinGapBeats
end
```

#9 [LOW]: A tap on a pattern rest during the tutorial is predicted PERFECT or GOOD; the server ignores it
Location: StarterPlayer.StarterPlayerScripts.Client.BeatInput:65-94 (mirror: StarterPlayer/StarterPlayerScripts/Client/BeatInput.luau:86); contract: RhythmService:546-549
Expected: BeatInput judges "exactly as RhythmService will". RhythmService ignores a rest tap while tutorialStep < Tutorial.DoneStep: no verdict, and the slot is not used.   Actual: the client judges a tutorial rest tap with the timing windows, shows PERFECT or GOOD, and sends it. This happens on a boss row ("1101") before the first gear.
Impact: The screen tells a new player that a rest beat was a hit. Cosmetic.
Fix: luau-scripter — return none(t) for a rest tap in the tutorial: no verdict, nothing sent, the slot untouched, the same as the server.
Current code:
```lua
-- The server's judgement of a tap at time t, as far as this client can see it.
local function predict(t: number): Prediction
	local row = ClientState.trackRow()
	local bpm = ClientState.bpm()
	if row == nil or bpm <= 0 then
		return none(t)
	end
	local start = ClientState.trackStart()
	local adjusted = t - ClientState.audioOffsetSeconds()
	local slot = RhythmMath.slotOf(adjusted, start, bpm)
	if slot < 0 or slot >= ClientState.lengthBeats() then
		return none(t)
	end
	local offset = adjusted - RhythmMath.beatTime(start, bpm, slot)
	local rest = not RhythmMath.isTapBeat(row.pattern, slot)
	if start == _slotTrack and slot <= _lastSlot then
		return { judgement = Judgements.Extra, slot = slot, offset = offset, time = t, rest = rest }
	end
	_slotTrack = start
	_lastSlot = slot
	local judgement
	if rest and ClientState.tutorialStep() >= Balance.Tutorial.DoneStep then
		judgement = Judgements.Miss
	else
		local perfectWindow, goodWindow =
			RhythmMath.windowsFor(ClientState.difficulty(), bpm, ClientState.devSlot())
		judgement = RhythmMath.judge(math.abs(offset), perfectWindow, goodWindow)
	end
	return { judgement = judgement, slot = slot, offset = offset, time = t, rest = rest }
end
```
Replacement code (complete function, paste as-is):
```lua
-- The server's judgement of a tap at time t, as far as this client can see it.
local function predict(t: number): Prediction
	local row = ClientState.trackRow()
	local bpm = ClientState.bpm()
	if row == nil or bpm <= 0 then
		return none(t)
	end
	local start = ClientState.trackStart()
	local adjusted = t - ClientState.audioOffsetSeconds()
	local slot = RhythmMath.slotOf(adjusted, start, bpm)
	if slot < 0 or slot >= ClientState.lengthBeats() then
		return none(t)
	end
	local offset = adjusted - RhythmMath.beatTime(start, bpm, slot)
	local rest = not RhythmMath.isTapBeat(row.pattern, slot)
	if rest and ClientState.tutorialStep() < Balance.Tutorial.DoneStep then
		return none(t) -- RhythmService ignores a rest tap until the first gear: no verdict, not sent
	end
	if start == _slotTrack and slot <= _lastSlot then
		return { judgement = Judgements.Extra, slot = slot, offset = offset, time = t, rest = rest }
	end
	_slotTrack = start
	_lastSlot = slot
	local judgement
	if rest then
		judgement = Judgements.Miss
	else
		local perfectWindow, goodWindow =
			RhythmMath.windowsFor(ClientState.difficulty(), bpm, ClientState.devSlot())
		judgement = RhythmMath.judge(math.abs(offset), perfectWindow, goodWindow)
	end
	return { judgement = judgement, slot = slot, offset = offset, time = t, rest = rest }
end
```

#10 [LOW]: YouTag is looked up once without waiting; if it replicates after DropGui, the wide-shot tag never shows
Location: StarterPlayer.StarterPlayerScripts.Client.Hud:1141-1159 (mirror: StarterPlayer/StarterPlayerScripts/Client/Hud.luau:1145); DropClient:111 (FindFirstChild with no wait)
Expected: rev 3 A1 #12 says YouTag shows over your DJ in the wide shot.   Actual: DropClient waits for TapGui and DropGui but only FindFirstChilds YouTag, and Hud.start retries once with FindFirstChild and never again.
Impact: The tag can be missing for the whole session on a slow join. Cosmetic.
Fix: luau-scripter — adopt YouTag when PlayerGui receives it.
Current code:
```lua
-- After every init: the first render, and YouTag (made by StarterGui, so PlayerGui may get it late).
function Hud.start()
	local playerGui = _playerGui
	if _youTag == nil and playerGui then
		local found = playerGui:FindFirstChild(YOU_TAG)
		if found and found:IsA("BillboardGui") then
			_youTag = found
		end
	end
	local player = _player
	if player then
		player.CharacterAdded:Connect(function()
			task.defer(applyYouTag)
		end)
	end
	renderGoal(ClientState.currentGoal())
	refresh()
	applyYouTag()
end
```
Replacement code (complete function, paste as-is):
```lua
-- After every init: the first render, and YouTag (made by StarterGui, so PlayerGui may get it late:
-- it is adopted whenever it arrives).
function Hud.start()
	local playerGui = _playerGui
	if _youTag == nil and playerGui then
		local function adopt(child: Instance)
			if _youTag == nil and child.Name == YOU_TAG and child:IsA("BillboardGui") then
				_youTag = child
				applyYouTag()
			end
		end
		local found = playerGui:FindFirstChild(YOU_TAG)
		if found then
			adopt(found)
		end
		if _youTag == nil then
			local connection: RBXScriptConnection? = nil
			connection = playerGui.ChildAdded:Connect(function(child: Instance)
				adopt(child)
				if _youTag ~= nil and connection then
					connection:Disconnect()
				end
			end)
		end
	end
	local player = _player
	if player then
		player.CharacterAdded:Connect(function()
			task.defer(applyYouTag)
		end)
	end
	renderGoal(ClientState.currentGoal())
	refresh()
	applyYouTag()
end
```

#11 [LOW]: YouTag.YouLabel is TextScaled inside a BillboardGui (luau-notes KNOWN GOTCHAS, "TextScaled traps")
Location: StarterGui.YouTag.YouLabel (TextLabel, TextScaled true, inside the 72x30 Offset BillboardGui)
Expected: a BillboardGui label has a fixed TextSize (gotcha #40: such labels can render blank, TextBounds 0,0, while Enabled and Text read right).   Actual: TextScaled true. The text is static, so the trap may not fire; not confirmed.
Impact: The wide-shot "YOU" tag could show an empty pill.
Fix: ui-designer (step 4b) — YouLabel TextScaled false, TextWrapped false, a fixed TextSize that fits 72x30 (about 20); keep the accepted Offset sizing. Check TextBounds > 0 in a play session in the wide shot.

#12 [LOW]: The LineupButton stays at the pressed scale after a HOLD (scripter run 5 ISSUE #2)
Location: StarterPlayer.StarterPlayerScripts.Client.ButtonFeel:13-14, 34-37, 89-94, 129-135 (mirror: StarterPlayer/StarterPlayerScripts/Client/ButtonFeel.luau:89)
Expected: a button springs back on release.   Actual: HOLD hides the SettingsPanel under the finger, so the release never reaches the button's MouseButton1Up, and PressScale stays at 0.94 until the pointer next leaves the button.
Impact: Cosmetic.
Fix: luau-scripter — remember the pressed PressScales and spring all of them back on any pointer release (four small blocks).
Current code (services):
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
```
Replacement code:
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
```
Current code (state):
```lua
local ButtonFeel = {}

-- Weak keys: a destroyed clone drops out instead of leaking.
local _wired: { [GuiButton]: boolean } = setmetatable({}, { __mode = "k" }) :: any
```
Replacement code:
```lua
local ButtonFeel = {}

-- Weak keys: a destroyed clone drops out instead of leaking.
local _wired: { [GuiButton]: boolean } = setmetatable({}, { __mode = "k" }) :: any
-- The PressScales held down now. A release that lands while its button is hidden (HOLD hides the
-- SettingsPanel under the finger) never reaches that button's MouseButton1Up, so every pointer
-- release springs these back too.
local _pressed: { [UIScale]: boolean } = setmetatable({}, { __mode = "k" }) :: any
```
Current code (inside wire):
```lua
	button.MouseButton1Down:Connect(function()
		press(Ui.ButtonPressScale)
	end)
	button.MouseButton1Up:Connect(function()
		press(1)
	end)
```
Replacement code:
```lua
	button.MouseButton1Down:Connect(function()
		_pressed[scale] = true
		press(Ui.ButtonPressScale)
	end)
	button.MouseButton1Up:Connect(function()
		_pressed[scale] = nil
		press(1)
	end)
```
Current code (init):
```lua
function ButtonFeel.init(context: ClientState.Context)
	local dropGui = context.dropGui
	if dropGui == nil then
		error("ButtonFeel: PlayerGui.DropGui is missing")
	end
	wireTree(dropGui)
end
```
Replacement code (complete function):
```lua
function ButtonFeel.init(context: ClientState.Context)
	local dropGui = context.dropGui
	if dropGui == nil then
		error("ButtonFeel: PlayerGui.DropGui is missing")
	end
	wireTree(dropGui)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return
		end
		for scale in _pressed do
			TweenService:Create(scale, PRESS_INFO, { Scale = 1 }):Play()
		end
		table.clear(_pressed)
	end)
end
```

#13 [LOW]: "HEADLINE DROP · 1 DJs on beat" in solo play (scripter run 5 ISSUE #3)
Location: StarterPlayer.StarterPlayerScripts.Client.Hud:741-744 (mirror: StarterPlayer/StarterPlayerScripts/Client/Hud.luau:741); ReplicatedStorage.Shared.Config.Content:934 (Copy.HeadlineBanner)
Expected: player words (A:1111).   Actual: the plural copy is used for one DJ, which is the case at every solo headline, including the walkthrough's.
Impact: Wording only.
Fix: luau-scripter — add a singular Copy row and pick it when the count is 1.
Current code (Content.Copy):
```lua
	HeadlineBanner = "HEADLINE DROP · {count} DJs on beat · everyone x{mult}",
```
Replacement code:
```lua
	HeadlineBanner = "HEADLINE DROP · {count} DJs on beat · everyone x{mult}",
	HeadlineBannerSolo = "HEADLINE DROP · 1 DJ on beat · everyone x{mult}",
```
Current code (Hud.onDrop):
```lua
			ui.headlineBanner.Text = ClientState.copy("HeadlineBanner", {
				count = math.max(1, ClientState.activePlayers()),
				mult = multText(Balance.Headline.Mult),
			})
```
Replacement code:
```lua
			local djs = math.max(1, ClientState.activePlayers())
			ui.headlineBanner.Text =
				ClientState.copy(if djs == 1 then "HeadlineBannerSolo" else "HeadlineBanner", {
					count = djs,
					mult = multText(Balance.Headline.Mult),
				})
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (server, parallel review). The client only prompts: Panels.promptPurchase:672-690 calls PromptGamePassPurchase or PromptProductPurchase for Store rows with a real id, and there are none today (gate #5). No client code connects to any PurchaseFinished signal.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464 (script_grep of the place; Main:890 is a comment).
- PolicyService: not applicable. There are no paid random items and no trading (A:120); the Store sells 2 passes and 2 token products by name at a shown price, nothing random.
- Free text between players: none. There is no TextBox in TapGui, DropGui or YouTag (Studio audit) or in any script, and RichText is off on every label. The only player string shown is the server's DisplayName in ShoutVenue (Notify.ShoutBanner; a Roblox-moderated platform name, required to be a string and accepted on the two Shout rows only). YouTag says "YOU", and rival and gear names come from Content.
- Client-supplied amount/reward/position/outcome: none. Every send is an index or an intent: Gear_Buy(gearIndex), Venue_Book(), Settings_Set(settingIndex, valueIndex), Style_SelectGlow(glowIndex), Boost_Use(boostIndex). The one non-index payload is Rhythm_TapBatch: up to 8 strictly increasing GetServerTimeNow tap times, a bounded measurement that RhythmService judges itself (A:597-600).

VERIFIED CORRECT:
- Security:
  - Six FireServer sites, all through ClientState's intents or BeatInput: ClientState:1192 Settings_Set(settingIndex, valueIndex), :1257 Gear_Buy(gearIndex), :1289 Venue_Book(), :1325 Style_SelectGlow(glowIndex), :1379 Boost_Use(boostIndex), and BeatInput:103 Rhythm_TapBatch(batch). Each is written ClientState.Remotes.<Name>:FireServer, so the R1 leaf names pair.
  - Each payload shape equals its handler's: ProgressionService:297/364/406/437/462 and RhythmService:697.
  - Each intent checks its server rule first (canBuyGear, canBookVenue, canSelectGlow, canUseBoost, the setting row's min..max) and is spaced by RemoteCooldowns + Ui.SendGapMarginSeconds (claimSend).
  - The client has no OnServerEvent, InvokeServer, InvokeClient, loadstring or _G.
  - Notify:443 is the place's one OnClientEvent. Before filling, it validates messageIndex (whole, 1..#Messages), a, b and c (nil or finite), the DisplayName (a string, Shout rows only) and every named placeholder's index (rowAt in its Content list, with Passes for PassActive). Each of the 17 messages' slot rule matches run 2's fire sites.
- Data: the client has no DataStore access. Settings are optimistic (the value applies at once), acknowledged by the Set_<key> echo and retried at most Ui.SendRetries times; #4 fixes the one ordering hole.
- Beat clock and prediction against the server's rules:
  - Beat k is at TrackStartTime + k·60/TrackBpm on GetServerTimeNow (ClientState.applyTrack and beatAt).
  - Visuals run on beatNow = server time − offsetSeconds(audioOffset), so the ring closes when the beat is heard. Audio and the BeatClick run on rawBeatNow, and the server judges t − offsetSeconds(Set_audioOffset) (RhythmService:538), so all three agree.
  - Calibration measures click trigger to tap, and offsetIndexFor gives a late tapper a positive index, which is the same sign the server subtracts.
  - The ScoreLagBeats closing beats fire no Beat, no click and no sent tap (slot ≥ TrackLengthBeats gives None).
  - In the Gap, beatNow is negative, so nothing is judged or sent until half a beat before beat 0 (see #3 for that half beat).
  - slotOf, judge, windowsFor, difficultyFor and DevWindow "slot" are the same calls scoreTap makes. Extra mirrors lastScoredSlot, and taps stay strictly increasing (MONOTONIC_STEP).
- Memory and lifecycle:
  - Every connection is session-long, inside modules owned by the PlayerScripts LocalScript.
  - Booth AttributeChanged connections are disconnected on untag (ClientState:1939-1945).
  - ButtonFeel's `_wired` table has weak keys.
  - Toasts are capped at Ui.ToastMax and destroyed after their Leave tween, and card and banner hides are token-guarded.
  - MusicSync's cue, riser and hush tables are cleared at every track.
  - Hud's GoalChip preview is destroyed before it is replaced, and Panels builds its icons once (iconReady).
  - No player-keyed tables exist on the client.
  - Per-frame work stays bounded:
    - ClientState: the clock, at most 9 cues, and a settings pump that returns early.
    - CameraRig: 2 camera writes.
    - Hud: one WorldToScreenPoint, 2 pooled rings, the ticks only on a beat change, and refresh() only after a watched section changed.
    - MusicSync: silent rows return early.
    - Notify and Panels return early when idle.
- Cross-system:
  - Every walkthrough path exists with the right class and wiring (A:1252-1290): TapGui.TapZone (TextButton, Active, Selectable false), Hud.HoloTagButton (TextButton, owned by HoloShop: HoloShop:333-368 and :528-545), Hud.GearButton, GearPanel.List.RowTemplate.BuyButton (cloned as Row_lightbars by Panels.buildGear), Hud.LeftColumn.VenueButton (Hud.refresh shows LeftColumn at TutorialStep ≥ 3), VenuePanel.BookButton (Active only while canBookVenue; sends Venue_Book; VenueBooked closes the panel), VenuePanel.CloseButton and Hud.TugBar (visible while isBossTrack).
  - BoostIndex (1, 2), SettingKey (8 rows) and option Value attributes are present in Studio.
  - All 39 Content.Copy keys the client uses exist, as do the 46 Balance keys and 22 Audio.Sfx keys checked.
  - Ownership holds: Notify alone writes PayoutCard, BossResultCard, FanMailCard, ToastStack and ShoutBanner; Hud writes none of them nor HoloTagButton; Panels:603 and :629 are the only setPanel calls; Hud alone writes YouTag. HoloShop runs before Hud and reads the previous frame's ring rect for its RB16 clamp.
  - Scripter run 3 ISSUE #2 does not occur: RhythmService.armDrop:594 writes -1/-1 for a carried drop and onTrackStart:868 writes the new beats, so every client sees both changes.
- Conventions: all ten files have --!strict as line 1 and use task.* only. Instance.new is always followed by setting Parent, the public APIs are typed, and every tunable is read from Balance. The named constants are sentinels, units and boot timeouts.
- Gambling look: none. The payout count-up shows numbers, not coins; there are no spinning reveals and no "???"; the Store is plain.
- Not confirmed (a static read cannot see these):
  - #1: whether phones show the thumbstick and jump button today, and why PlayerModule was missing. Check with a play session in Studio's device emulator on a phone profile: look for PlayerGui.TouchGui and the DropClient warning.
  - #2: run a play session after the fix and expect no "Asset type does not match" lines.
  - #3: how often batches are lost on a real phone (the step is in #3).
  - #6: with reducedMotion = 2 (On), tap HOLD briefly; ClientState.cameraMode() must be Booth again within 0.3 s.
  - Animated end states (the TAP fade, panel and card leaves) need play mode, because Edit tweens never step.
  - Run 3 choice (g): on a notched phone in landscape, TapZone's AbsoluteSize should equal the full screen. SafeAreaCompatibility FullscreenExtension should extend it; if it does not, set TapGui ScreenInsets to None so that edge taps count.
- Walkthrough note for the Game Master and computer-player (not a code issue; this endorses run 3 ISSUE #1): a click on TapGui.TapZone by instance path lands at the screen centre. From step 5 on, HoloTagButton's RB16 band (Ui.TagBand y 0.37-0.52, tag height 0.1) can cover that point, so a "tap" there buys the Light Bar before steps 6 and 7 expect it. Tap with Space (user_keyboard_input) instead: DropTap takes it at High priority whatever is on screen, and TapGui's TapsSent and LastJudgement attributes confirm each tap.

WAITING ON AIDEN:
- None

FIX ORDER: The issues are independent blocks; apply them file by file.
- DropClient: #1, then #2.
- BeatInput: #9 (predict), #3 (constant and queueTap), #7 (onDropGui block and the start of init).
- ClientState: #4, #5 (both blocks), #8.
- CameraRig: #6.
- Hud: #10, #13, plus #13's Content.Copy row.
- ButtonFeel: #12 (four blocks).
- Then #1's edit-time StarterPlayer chunk. The place save already waiting on Aiden keeps it; there is no new gate.
- ui-designer: #11 in step 4b.
- Then the mirror and mirror-gate. StyLua (F1) runs over every touched file, and nothing touches a remote name, an asset literal or the schema.
- Then one play session for the "Not confirmed" items, followed by review round 2.

VERDICT: NEEDS FIXES
