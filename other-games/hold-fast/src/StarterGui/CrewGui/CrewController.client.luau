--!strict
-- CrewController [cycle 15, M5b]: wires StarterGui.CrewGui (the voyage and friends panel),
-- StarterGui.VoyageCurtain and StarterGui.VoyageBeacon (UI Brief, "M5b voyages and friends UI").
-- Everything it does is a client-only visual, and the server decides every voyage.
-- - Dark gate: it waits for game.Loaded and returns before anything else unless
--   ReplicatedStorage.VoyagesLive is exactly true (a missing attribute is dark). No web call and
--   no remote send happens on a dark server.
-- - Curtain: VoyageCurtain shows while the Handoff attribute reads "Sailing" (PlayerData), for at
--   most Voyage.CurtainMaxSeconds; the listener is connected before anything waits on DataState.
-- - Hint: on every DataState edge to Ready (the first state counts) and on a panel open when the
--   last hint is older than the server's Harbor_FriendHint cooldown, it sends the ids of its
--   online friends in this place (live), or the synthetic DevFriendNames ids (Studio, which never
--   calls a friends or thumbnail web API). Names come from that same data, never from the server.
-- - List: Harbor_FriendList is range-checked, then one Friend<index> tile per entry is cloned from
--   FriendTemplate. A full harbor's tile is dimmed and not interactable.
-- - Panel: the local VoyagePrompt trigger opens CrewGui; it stays open only while the server's
--   VoyageOpen reads true (closed if unconfirmed within Voyage.OpenConfirmSeconds). CloseButton,
--   StayButton, AtHelm, AtCannon and the character's removal close it. While open, the
--   VoyagePrompt is disabled on this client only.
-- - Two taps: the first tap on GoButton or a friend tile arms it (ConfirmRing, a check); a second
--   tap on the same one within Voyage.ConfirmSeconds sends, and every send closes the panel.
-- - Beacon: over the board while you are graduated, Ready, the board is here, the panel has not
--   been opened this session, and neither the Shipwright nor the Chart beacon shows.
-- It sends an index (and a list version) or the hint ids only: never a code, an outcome or a place.

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local VOYAGES_LIVE_ATTRIBUTE = "VoyagesLive"

-- 1. The dark gate, before any statement with an effect.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
if ReplicatedStorage:GetAttribute(VOYAGES_LIVE_ATTRIBUTE) ~= true then
	return
end

local function waitFor(parent: Instance, name: string, className: string): Instance
	local child = parent:WaitForChild(name)
	assert(child:IsA(className), "CrewGui: " .. child:GetFullName() .. " is not a " .. className)
	return child
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {
	Voyage_Request = waitFor(remotesFolder, "Voyage_Request", "RemoteEvent") :: RemoteEvent,
	Harbor_FriendHint = waitFor(remotesFolder, "Harbor_FriendHint", "RemoteEvent") :: RemoteEvent,
	Harbor_Join = waitFor(remotesFolder, "Harbor_Join", "RemoteEvent") :: RemoteEvent,
	Harbor_FriendList = waitFor(remotesFolder, "Harbor_FriendList", "RemoteEvent") :: RemoteEvent,
	Ui_Notify = waitFor(remotesFolder, "Ui_Notify", "RemoteEvent") :: RemoteEvent,
}

local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))

local SERVER_MODE_ATTRIBUTE = "ServerMode"
local FRIEND_NAMES_ATTRIBUTE = "DevFriendNames" -- MatchmakingService, Studio only
local HANDOFF_ATTRIBUTE = "Handoff" -- PlayerData: "Sailing" while a voyage's handoff runs
local HANDOFF_SAILING = "Sailing"
local OPEN_ATTRIBUTE = "VoyageOpen" -- MatchmakingService's confirmation (player attribute)
local GRADUATED_ATTRIBUTE = "Graduated" -- MatchmakingService (derived, never saved)
local DATA_STATE_ATTRIBUTE = "DataState"
local DATA_READY = "Ready"
local CARRYING_ATTRIBUTE = "Carrying"
local CARGO_COUNT_ATTRIBUTE = "CargoCount"
local IN_SAFE_ZONE_ATTRIBUTE = "InSafeZone"
local AT_HELM_ATTRIBUTE = "AtHelm"
local AT_CANNON_ATTRIBUTE = "AtCannon"
local OPEN_SEA_MODE = "OpenSea"
local PROMPT_NAME = "VoyagePrompt"
local MAP_NAME = "Map"
local COVE_NAME = "HarborCove"
local BOARD_NAME = "VoyageBoard"
local SHIPS_FOLDER_NAME = "Ships"
local SHIP_ID_PREFIX = "Ship_"
local BEACON_POINT_NAME = "VoyageBeaconPoint"
local SHIPWRIGHT_BEACON_NAME = "ShipwrightBeacon"
local CHART_BEACON_NAME = "ChartBeacon"
local FRIEND_TILE_PREFIX = "Friend"
local ARMED_GLYPH = "✓"
local CARGO_BADGE = "🧰"
local MOOR_BADGE = "⚓"
local BERTHS_FORMAT = "⚓ %d"
local ONLINE_FRIENDS_MAX = 200 -- the engine's largest GetFriendsOnlineAsync page
-- A panel-open re-hint waits this long past the server's Harbor_FriendHint cooldown, so it is
-- never rate-limited away (not a tunable).
local HINT_SLACK_SECONDS = 1
local MAX_USER_ID = 2 ^ 53

-- The Content.Voyages row fields this script reads.
type VoyageRow = {
	Id: string,
	DisplayName: string,
	Glyph: string,
	FromMode: string,
	NeedsGraduation: boolean,
}

-- One verified friend's harbor, as the server sent it.
type Entry = { userId: number, freeBerths: number }

type NameRow = { id: number, name: string }

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local crewGui = script:FindFirstAncestorOfClass("ScreenGui")
assert(crewGui, "CrewController must sit inside the CrewGui ScreenGui")
local panel = waitFor(crewGui, "VoyagePanel", "Frame") :: Frame
local header = waitFor(panel, "Header", "Frame") :: Frame
local statusIcon = waitFor(header, "StatusIcon", "TextLabel") :: TextLabel
local closeButton = waitFor(header, "CloseButton", "TextButton") :: TextButton
local voyageRow = waitFor(panel, "VoyageRow", "Frame") :: Frame
local goButton = waitFor(voyageRow, "GoButton", "TextButton") :: TextButton
local goGlyph = waitFor(goButton, "Glyph", "TextLabel") :: TextLabel
local goName = waitFor(goButton, "NameLabel", "TextLabel") :: TextLabel
local goBadge = waitFor(goButton, "Badge", "TextLabel") :: TextLabel
local goDim = waitFor(goButton, "Dim", "Frame") :: Frame
local goRing = waitFor(goButton, "ConfirmRing", "Frame") :: Frame
local stayButton = waitFor(voyageRow, "StayButton", "TextButton") :: TextButton
local friendsRow = waitFor(panel, "FriendsRow", "Frame") :: Frame
local friendsList = waitFor(friendsRow, "FriendsList", "ScrollingFrame") :: ScrollingFrame
local friendTemplate = waitFor(friendsList, "FriendTemplate", "TextButton") :: TextButton
local curtain = waitFor(playerGui, "VoyageCurtain", "ScreenGui") :: ScreenGui
local shipGlyph = waitFor(curtain, "ShipGlyph", "TextLabel") :: TextLabel
local beacon = waitFor(playerGui, "VoyageBeacon", "BillboardGui") :: BillboardGui

local _open = false
local _openToken = 0 -- a newer open or a close cancels the pending open confirm
local _openedThisSession = false
local _armed: GuiButton? = nil -- the button a first tap armed
local _armToken = 0
local _sending = false -- one send in flight: until Handoff returns to nil or a toast arrives
local _handoffSeen = false
local _lastHintAt = -math.huge
local _hintPendingUntil = 0 -- friend tiles wait for a hinted list until this os.clock()
local _listVersion = 0
local _list: { Entry } = {}
local _tiles: { TextButton } = {}
local _names: { [number]: string } = {}
local _hiddenPrompts: { ProximityPrompt } = {}
local _curtainToken = 0
local _bobTween: Tween? = nil
local _wasReady = false
local _accumulator = 0
local _glyphRest = shipGlyph.Position

-- Helpers ---------------------------------------------------------------------------------------

local function isWhole(value: unknown, minimum: number, maximum: number): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= minimum and n <= maximum
end

local function reducedMotionOn(): boolean
	local readOk, reducedMotion = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return readOk and reducedMotion == true
end

local function childOf(parent: Instance, name: string, className: string): Instance?
	local child = parent:FindFirstChild(name)
	if child and child:IsA(className) then
		return child
	end
	return nil
end

-- The Content.Voyages row that sails from this server's mode, or nil.
local function currentRow(): VoyageRow?
	local mode = ReplicatedStorage:GetAttribute(SERVER_MODE_ATTRIBUTE)
	for _, row: VoyageRow in Content.Voyages do
		if row.FromMode == mode then
			return row
		end
	end
	return nil
end

local function ownShip(): Instance?
	local ships = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	return if ships then ships:FindFirstChild(SHIP_ID_PREFIX .. localPlayer.UserId) else nil
end

local function boardPresent(): boolean
	local map = workspace:FindFirstChild(MAP_NAME)
	local cove = if map then map:FindFirstChild(COVE_NAME) else nil
	return cove ~= nil and cove:FindFirstChild(BOARD_NAME) ~= nil
end

local function beaconShown(name: string): boolean
	local gui = playerGui:FindFirstChild(name)
	return gui ~= nil and gui:IsA("BillboardGui") and gui.Enabled
end

-- Drawing ---------------------------------------------------------------------------------------

-- GoButton: the row for this mode (hidden when it needs a graduation you do not have), the armed
-- check, and the pre-dim badges from replicated state (the server still decides).
local function refreshGo()
	local row = currentRow()
	local shown = row ~= nil
		and (not row.NeedsGraduation or localPlayer:GetAttribute(GRADUATED_ATTRIBUTE) == true)
	goButton.Visible = shown
	if row == nil then
		return
	end
	local armed = _armed == goButton
	goGlyph.Text = if armed then ARMED_GLYPH .. row.Glyph else row.Glyph
	goName.Text = row.DisplayName
	goRing.Visible = armed
	goDim.Visible = _sending
	goButton.Interactable = not _sending
	local ship = ownShip()
	local cargoCount = if ship then ship:GetAttribute(CARGO_COUNT_ATTRIBUTE) else nil
	local hasCargo = localPlayer:GetAttribute(CARRYING_ATTRIBUTE) == true
		or (type(cargoCount) == "number" and cargoCount > 0)
	local awayFromHome = ReplicatedStorage:GetAttribute(SERVER_MODE_ATTRIBUTE) == OPEN_SEA_MODE
		and (ship == nil or ship:GetAttribute(IN_SAFE_ZONE_ATTRIBUTE) ~= true)
	if hasCargo then
		goBadge.Text = CARGO_BADGE
		goBadge.Visible = true
	elseif awayFromHome then
		goBadge.Text = MOOR_BADGE
		goBadge.Visible = true
	else
		goBadge.Visible = false
	end
	statusIcon.Visible = localPlayer:GetAttribute(DATA_STATE_ATTRIBUTE) ~= DATA_READY
end

-- The friend tiles' text and state: the name (or the armed check), the free berths, and dimmed
-- and not interactable when full; none is interactable while a send is in flight or a hinted list
-- is still on its way.
local function refreshTiles()
	local pending = os.clock() < _hintPendingUntil
	for index, tile in _tiles do
		local entry = _list[index]
		if entry ~= nil then
			local full = entry.freeBerths <= 0
			local armed = _armed == tile
			local nameLabel = childOf(tile, "NameLabel", "TextLabel") :: TextLabel?
			local berths = childOf(tile, "Berths", "TextLabel") :: TextLabel?
			local dim = childOf(tile, "Dim", "GuiObject") :: GuiObject?
			local ring = childOf(tile, "ConfirmRing", "GuiObject") :: GuiObject?
			if nameLabel then
				nameLabel.Text = if armed then ARMED_GLYPH else (_names[entry.userId] or "")
			end
			if berths then
				berths.Text = string.format(BERTHS_FORMAT, entry.freeBerths)
			end
			if dim then
				dim.Visible = full
			end
			if ring then
				ring.Visible = armed
			end
			tile.Interactable = not full and not _sending and not pending
		end
	end
end

local function refreshBeacon()
	local wanted = localPlayer:GetAttribute(GRADUATED_ATTRIBUTE) == true
		and localPlayer:GetAttribute(DATA_STATE_ATTRIBUTE) == DATA_READY
		and boardPresent()
		and not _openedThisSession
		and not beaconShown(SHIPWRIGHT_BEACON_NAME)
		and not beaconShown(CHART_BEACON_NAME)
	if beacon.Enabled ~= wanted then
		beacon.Enabled = wanted
	end
end

local function disarm()
	_armToken += 1
	_armed = nil
	refreshGo()
	refreshTiles()
end

-- The first tap: this button's ring shows for Voyage.ConfirmSeconds (any other button's clears).
local function arm(button: GuiButton)
	_armToken += 1
	local token = _armToken
	_armed = button
	refreshGo()
	refreshTiles()
	task.delay(Balance.Voyage.ConfirmSeconds, function()
		if _armToken == token then
			disarm()
		end
	end)
end

-- Headshots are live only, for a real user id, in a pcall; Studio and a failed thumbnail keep the
-- Fallback glyph.
local function loadHeadshot(tile: TextButton, userId: number)
	local headshot = childOf(tile, "Headshot", "ImageLabel") :: ImageLabel?
	local fallback = childOf(tile, "Fallback", "GuiObject") :: GuiObject?
	if headshot then
		headshot.Image = ""
	end
	if fallback then
		fallback.Visible = true
	end
	if RunService:IsStudio() or userId <= 0 or headshot == nil then
		return
	end
	local image: ImageLabel = headshot
	task.spawn(function()
		local ok, content = pcall(
			Players.GetUserThumbnailAsync,
			Players,
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size48x48
		)
		if ok and type(content) == "string" and content ~= "" and tile.Parent ~= nil then
			image.Image = content
			if fallback then
				fallback.Visible = false
			end
		end
	end)
end

-- Sending ---------------------------------------------------------------------------------------

local closePanel: () -> () -- forward declaration (every send closes the panel)

local function markSending()
	_sending = true
	_armToken += 1
	_armed = nil
end

local function onGoActivated()
	local row = currentRow()
	if not _open or _sending or row == nil then
		return
	end
	if _armed ~= goButton then
		arm(goButton)
		return
	end
	markSending()
	Remotes.Voyage_Request:FireServer(Content.VoyageIndex[row.Id])
	closePanel()
end

local function onTileActivated(tile: TextButton, index: number)
	if not _open or _sending or not tile.Interactable or _tiles[index] ~= tile then
		return
	end
	if _armed ~= tile then
		arm(tile)
		return
	end
	local listVersion = _listVersion
	markSending()
	Remotes.Harbor_Join:FireServer(index, listVersion)
	closePanel()
end

-- A new list: one tile per entry, a quarter of the window wide at least (FriendTemplate's Edit
-- width), all in Scale.
local function redrawTiles()
	for _, tile in _tiles do
		tile:Destroy()
	end
	table.clear(_tiles)
	if _armed ~= goButton then
		_armToken += 1
		_armed = nil
	end
	local count = #_list
	friendsRow.Visible = count > 0
	local templateScale = friendTemplate.Size.X.Scale
	local perView = if templateScale > 0 then math.max(1, math.round(1 / templateScale)) else 1
	friendsList.CanvasSize =
		UDim2.fromScale(math.max(1, count / perView) * friendsList.Size.X.Scale, 1)
	for index, entry in _list do
		local tile = friendTemplate:Clone()
		tile.Name = FRIEND_TILE_PREFIX .. index
		tile.Size = UDim2.fromScale(1 / math.max(perView, count), 1)
		tile.LayoutOrder = index
		tile.Visible = true
		tile.Activated:Connect(function()
			onTileActivated(tile, index)
		end)
		tile.Parent = friendsList
		table.insert(_tiles, tile)
		loadHeadshot(tile, entry.userId)
	end
	refreshTiles()
end

-- The synthetic Studio friends MatchmakingService names in DevFriendNames.
local function devFriendRows(): { NameRow }
	local rows: { NameRow } = {}
	local raw = ReplicatedStorage:GetAttribute(FRIEND_NAMES_ATTRIBUTE)
	if type(raw) ~= "string" then
		return rows
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(decoded) ~= "table" then
		return rows
	end
	for _, row in decoded do
		if
			type(row) == "table"
			and isWhole(row.id, 1, MAX_USER_ID)
			and type(row.name) == "string"
		then
			table.insert(rows, { id = row.id, name = row.name })
		end
	end
	return rows
end

-- The hint (yields live): the ids of online friends in this place, at most Harbors.MaxHintIds.
-- Studio never calls a friends web API; its ids and names are DevFriendNames'. The friend tiles
-- wait from the start (no tap races the refresh while the friends read runs) and again for at
-- most Voyage.HintWaitSeconds after the send. A failed live read keeps the names it had.
local function sendHint()
	_lastHintAt = os.clock()
	_hintPendingUntil = _lastHintAt + Balance.Voyage.HintWaitSeconds
	refreshTiles()
	task.delay(Balance.Voyage.HintWaitSeconds, refreshTiles)
	local maxIds = Balance.Harbors.MaxHintIds
	local ids: { number } = {}
	local names: { [number]: string } = {}
	local namesRead = true
	if RunService:IsStudio() then
		for _, row in devFriendRows() do
			if #ids >= maxIds then
				break
			end
			table.insert(ids, row.id)
			names[row.id] = row.name
		end
	else
		local ok, online = pcall(localPlayer.GetFriendsOnlineAsync, localPlayer, ONLINE_FRIENDS_MAX)
		if ok and type(online) == "table" then
			for _, entry in online do
				if #ids >= maxIds then
					break
				end
				if
					type(entry) == "table"
					and entry.PlaceId == game.PlaceId
					and isWhole(entry.VisitorId, 1, MAX_USER_ID)
				then
					table.insert(ids, entry.VisitorId)
					if type(entry.DisplayName) == "string" then
						names[entry.VisitorId] = entry.DisplayName
					end
				end
			end
		else
			namesRead = false
		end
	end
	if namesRead then
		_names = names
	end
	-- The server stamps its Harbor_FriendHint limit when the hint arrives, so the panel-open
	-- re-hint measures from the send, not from the start of a slow friends read.
	_lastHintAt = os.clock()
	_hintPendingUntil = _lastHintAt + Balance.Voyage.HintWaitSeconds
	refreshTiles()
	Remotes.Harbor_FriendHint:FireServer(ids)
	task.delay(Balance.Voyage.HintWaitSeconds, refreshTiles)
end

-- Harbor_FriendList, range-checked: a version above the last seen, at most Harbors.MaxHintIds
-- entries (keys exactly 1..n), each a whole userId above 0 and whole free berths in 0..cap.
local function onFriendList(version: unknown, entries: unknown)
	if not isWhole(version, _listVersion + 1, MAX_USER_ID) or type(entries) ~= "table" then
		return
	end
	local source = entries :: { [unknown]: unknown }
	local count = 0
	for _ in source do
		count += 1
		if count > Balance.Harbors.MaxHintIds then
			return
		end
	end
	local berthCap = #Balance.World.HarborBerthOrder
	local rows: { Entry } = {}
	for index = 1, count do
		local raw = source[index]
		if type(raw) ~= "table" then
			return
		end
		local entry = raw :: { [string]: unknown }
		local userId, freeBerths = entry.userId, entry.freeBerths
		if not isWhole(userId, 1, MAX_USER_ID) or not isWhole(freeBerths, 0, berthCap) then
			return
		end
		table.insert(rows, { userId = userId :: number, freeBerths = freeBerths :: number })
	end
	_listVersion = version :: number
	_list = rows
	_hintPendingUntil = 0
	redrawTiles()
end

-- Panel -----------------------------------------------------------------------------------------

-- While the panel is open, the VoyagePrompt's billboard hides on this client only; the close
-- gives back exactly those it hid.
local function hideVoyagePrompts()
	local map = workspace:FindFirstChild(MAP_NAME)
	local cove = if map then map:FindFirstChild(COVE_NAME) else nil
	local board = if cove then cove:FindFirstChild(BOARD_NAME) else nil
	if board == nil then
		return
	end
	for _, descendant in board:GetDescendants() do
		if
			descendant:IsA("ProximityPrompt")
			and descendant.Name == PROMPT_NAME
			and descendant.Enabled
		then
			descendant.Enabled = false
			table.insert(_hiddenPrompts, descendant)
		end
	end
end

local function restoreVoyagePrompts()
	for _, prompt in _hiddenPrompts do
		if prompt.Parent then
			prompt.Enabled = true
		end
	end
	table.clear(_hiddenPrompts)
end

function closePanel()
	_openToken += 1
	_open = false
	_armToken += 1
	_armed = nil
	if crewGui.Enabled then
		crewGui.Enabled = false
	end
	restoreVoyagePrompts()
	refreshBeacon()
end

local function openPanel()
	if _open then
		return
	end
	_open = true
	_openedThisSession = true
	if localPlayer:GetAttribute(HANDOFF_ATTRIBUTE) == nil then
		_sending = false -- a send the server refused in silence frees the tiles on the next open
	end
	crewGui.Enabled = true
	hideVoyagePrompts()
	disarm()
	refreshBeacon()
	local cooldown = Balance.RemoteCooldowns.Harbor_FriendHint + HINT_SLACK_SECONDS
	if os.clock() - _lastHintAt > cooldown then
		task.spawn(sendHint)
	end
	_openToken += 1
	local token = _openToken
	task.delay(Balance.Voyage.OpenConfirmSeconds, function()
		if _openToken == token and _open and localPlayer:GetAttribute(OPEN_ATTRIBUTE) ~= true then
			closePanel() -- the server refused the open
		end
	end)
end

-- Curtain ---------------------------------------------------------------------------------------

local function stopBob()
	local tween = _bobTween
	if tween then
		tween:Cancel()
		_bobTween = nil
	end
	shipGlyph.Position = _glyphRest
end

-- The ship bobs gently (the ship finder's lift, the buoy's period); off under reduced motion.
local function startBob()
	stopBob()
	if reducedMotionOn() then
		return
	end
	local lift = shipGlyph.Size.Y.Scale * Balance.Ui.MarkerBobScale
	local info = TweenInfo.new(
		Balance.Ui.BuoyBobPeriodSeconds / 2,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		-1,
		true
	)
	local tween =
		TweenService:Create(shipGlyph, info, { Position = _glyphRest - UDim2.fromScale(0, lift) })
	_bobTween = tween
	tween:Play()
end

local function applyHandoff()
	_curtainToken += 1
	if localPlayer:GetAttribute(HANDOFF_ATTRIBUTE) == HANDOFF_SAILING then
		_handoffSeen = true
		curtain.Enabled = true
		startBob()
		local token = _curtainToken
		task.delay(Balance.Voyage.CurtainMaxSeconds, function()
			if _curtainToken == token then
				curtain.Enabled = false
				stopBob()
			end
		end)
		return
	end
	curtain.Enabled = false
	stopBob()
	if _handoffSeen then
		_handoffSeen = false
		_sending = false
		refreshGo()
		refreshTiles()
	end
end

-- Signals ---------------------------------------------------------------------------------------

local function onDataState()
	local ready = localPlayer:GetAttribute(DATA_STATE_ATTRIBUTE) == DATA_READY
	if ready and not _wasReady then
		task.spawn(sendHint)
	end
	_wasReady = ready
	refreshGo()
	refreshBeacon()
end

local function onPromptTriggered(prompt: ProximityPrompt, player: Player?)
	if player ~= nil and player ~= localPlayer then
		return
	end
	if prompt.Name ~= PROMPT_NAME then
		return
	end
	if
		localPlayer:GetAttribute(AT_HELM_ATTRIBUTE) == true
		or localPlayer:GetAttribute(AT_CANNON_ATTRIBUTE) == true
	then
		return
	end
	openPanel()
end

local function onPlayerAttribute(name: string)
	if name == OPEN_ATTRIBUTE then
		if _open and localPlayer:GetAttribute(OPEN_ATTRIBUTE) ~= true then
			closePanel()
		end
	elseif name == AT_HELM_ATTRIBUTE or name == AT_CANNON_ATTRIBUTE then
		if _open and localPlayer:GetAttribute(name) == true then
			closePanel()
		end
	elseif name == DATA_STATE_ATTRIBUTE then
		onDataState()
	elseif name == GRADUATED_ATTRIBUTE or name == CARRYING_ATTRIBUTE then
		refreshGo()
		refreshBeacon()
	end
end

-- At Voyage.CheckHz: the beacon (the board streams, the other beacons change) and, while open,
-- the badges from your ship's attributes.
local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Voyage.CheckHz then
		return
	end
	_accumulator = 0
	refreshBeacon()
	if _open then
		refreshGo()
	end
end

-- Wiring ----------------------------------------------------------------------------------------

-- 2. The curtain first (a handoff started at join raises it before DataState is Ready), then the
-- beacon's anchor: a local Attachment under Terrain, found or made once.
localPlayer:GetAttributeChangedSignal(HANDOFF_ATTRIBUTE):Connect(applyHandoff)
applyHandoff()

local terrain = workspace.Terrain
local beaconPoint = terrain:FindFirstChild(BEACON_POINT_NAME)
if not (beaconPoint and beaconPoint:IsA("Attachment")) then
	local created = Instance.new("Attachment")
	created.Name = BEACON_POINT_NAME
	created.Position = Balance.Voyage.BeaconPosition
	created.Parent = terrain
	beaconPoint = created
end
beacon.Size = UDim2.fromOffset(Balance.Voyage.BeaconSizePx, Balance.Voyage.BeaconSizePx)
beacon.MaxDistance = Balance.Voyage.BeaconMaxStuds
beacon.Adornee = beaconPoint

goButton.Activated:Connect(onGoActivated)
stayButton.Activated:Connect(closePanel)
closeButton.Activated:Connect(closePanel)
Remotes.Harbor_FriendList.OnClientEvent:Connect(onFriendList)
Remotes.Ui_Notify.OnClientEvent:Connect(function()
	if _sending and localPlayer:GetAttribute(HANDOFF_ATTRIBUTE) == nil then
		_sending = false -- a toast answered the send
		refreshGo()
		refreshTiles()
	end
end)
ProximityPromptService.PromptTriggered:Connect(onPromptTriggered)
localPlayer.AttributeChanged:Connect(onPlayerAttribute)
localPlayer.CharacterRemoving:Connect(closePanel)
RunService.Heartbeat:Connect(onHeartbeat)

crewGui.Enabled = false -- shut until the VoyagePrompt opens it
friendsRow.Visible = false
onDataState() -- 3. a DataState already Ready counts as the first edge
