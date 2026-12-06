--!strict
-- ChartService [cycle 12]: the daily chart. The ChartBoard's take prompt (ChartPrompt), the
-- session-only map, the dig prompts (DigPrompt, one per DigSpot mound), the board text and the day
-- tick. Only writer of ChartState, ChartSpot, ChartPoint, the ChartGui labels and
-- ChartPrompt.ObjectText. It never calls PlayerData.update (BankService.grantChart writes
-- dailyClaims.Chart). No remote: both verbs are ProximityPrompts, and the map, the spot and the
-- grant are server state. The server never reads ChartState, ChartSpot or ChartPoint back as
-- authority. One map per UTC day (PlayerData.today()); a map digs its own spot through
-- Charts.MapGraceDays more days. Nothing here is sold, random or tradeable.
-- Requires BankService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and
-- Content. Only Main requires it.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BankService = require(script.Parent.BankService)
local BoardingService = require(script.Parent.BoardingService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)

-- Tags and names (the world-builder builds and tags them).
local CHART_BOARD_TAG = "ChartBoard"
local DIG_SPOT_TAG = "DigSpot"
local CHEST_SPAWN_TAG = "ChestSpawn"
local CHART_PROMPT_NAME = "ChartPrompt"
local DIG_PROMPT_NAME = "DigPrompt"
local CHART_GUI_NAME = "ChartGui"
local ISLE_LABEL_NAME = "IsleLabel"
local CHEST_LABEL_NAME = "ChestLabel"
local FRAME_NAME = "Frame" -- the Board's sibling: the ChartBoard's posts, backing and roof
-- Attributes. There is no Carrying constant: a carry never blocks the dig.
local DIG_SPOT_ID_ATTRIBUTE = "DigSpotId"
local STATE_ATTRIBUTE = "ChartState"
local SPOT_ATTRIBUTE = "ChartSpot"
local POINT_ATTRIBUTE = "ChartPoint"
local DATA_STATE_ATTRIBUTE = "DataState"
local DATA_UNSAVED = "Unsaved" -- terminal: the tick drops a map held by an unsaved session
local SINKING_ATTRIBUTE = "Sinking"
-- Rate-limit keys (Balance.RemoteCooldowns).
local CHART_KEY = "ChartPrompt"
local DIG_KEY = "DigPrompt"
-- ChartState values.
local STATE_NONE = ""
local STATE_OPEN = "Open"
local STATE_HELD = "Held"
local STATE_DONE = "Done"
-- Others.
local CHART_CLAIM_ID = "Chart" -- the dailyClaims key BankService.grantChart writes
local LANDING_ISLE = "Isle" -- BoardingService.landingOf at the isle
local HARBOR_MODE = "Harbor"
local CHEST_GLYPH = "🧰"
-- [cycle 13, bug #42] The chart chest's value reads as a find you win, never a price.
local WORTH_FORMAT = "Chest worth %s 🟡"
local HORIZONTAL = Vector3.new(1, 0, 1)
-- Boot checks only: the board beacon may sit this far (flat) from the Board's centre.
local BOARD_BEACON_TOLERANCE_STUDS = 2
-- A leave's late cleanup waits Charts.ReadyToastDelaySeconds plus this: any pending toast is void.
local LEAVE_CLEANUP_SLACK_SECONDS = 1
-- BankService.grantChart's five results (the same literal strings).
local CHART_GRANTED = "granted"
local CHART_RACK_FULL = "rackFull"
local CHART_DONE = "done"
local CHART_NOT_SAVING = "notSaving"
local CHART_REFUSED = "refused"

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ChartService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

type ChartMap = { day: number, spotId: string, bonusTypeId: string }

local ChartService = {}

local _maps: { [Player]: ChartMap } = {} -- session only; never a Tool, never replicated as authority
local _invited: { [Player]: boolean } = {} -- restored-complete at join, or complete at a day change
local _readyToken: { [Player]: number } = {} -- the latest ChartReady toast per player; monotonic per session
local _warned: { [Player]: boolean } = {} -- one refresh warning per player (the CourseService pattern)
local _spots: { [string]: BasePart } = {} -- DigSpotId -> mound (the server holds the whole map)
local _board: BasePart? = nil
local _boardPrompt: ProximityPrompt? = nil
local _lastDay: number? = nil
local _accumulator = 0
local _warnedBoard = false -- renderBoard warns once
local _warnedTick = false -- the day change warns once
local _initialized = false

local function findPrompt(parent: Instance, name: string): ProximityPrompt?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("ProximityPrompt") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function setIfChanged(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- The post-tutorial gate grantGift uses: the fight done and at least one chest banked.
local function treasureComplete(profile: PlayerData.Profile): boolean
	return profile.fightComplete and profile.stats.chestsBanked >= 1
end

-- The DailyCharts row for a UTC day: DayMod == day % #DailyCharts.
local function rowFor(day: number): Content.DailyChart?
	local count = #Content.DailyCharts
	if count == 0 then
		return nil
	end
	local dayMod = day % count
	for _, row in Content.DailyCharts do
		if row.DayMod == dayMod then
			return row
		end
	end
	return nil
end

local function flat(v: Vector3): number
	return (v * HORIZONTAL).Magnitude
end

local function stateFor(player: Player, today: number): string
	if _maps[player] ~= nil then
		return STATE_HELD
	end
	local profile = PlayerData.get(player)
	if profile == nil or not PlayerData.canWrite(player) or not treasureComplete(profile) then
		return STATE_NONE
	end
	if (profile.dailyClaims[CHART_CLAIM_ID] or 0) >= today then
		return STATE_DONE
	end
	return if _invited[player] then STATE_OPEN else STATE_NONE
end

-- Spot and point first, so the client sees the point when the state turns Held. A turn to Open
-- schedules one ChartReady toast after Charts.ReadyToastDelaySeconds (the gift toast goes first).
local function refresh(player: Player, today: number)
	if player.Parent ~= Players then
		return
	end
	local map = _maps[player]
	local mound = if map then _spots[map.spotId] else nil
	setIfChanged(player, SPOT_ATTRIBUTE, if map then map.spotId else "")
	setIfChanged(player, POINT_ATTRIBUTE, if mound then mound.Position else nil)
	local before = player:GetAttribute(STATE_ATTRIBUTE)
	local state = stateFor(player, today)
	setIfChanged(player, STATE_ATTRIBUTE, state)
	if state == STATE_OPEN and before ~= STATE_OPEN then
		local token = (_readyToken[player] or 0) + 1
		_readyToken[player] = token
		task.delay(Balance.Charts.ReadyToastDelaySeconds, function()
			if
				_readyToken[player] == token
				and player.Parent == Players
				and player:GetAttribute(STATE_ATTRIBUTE) == STATE_OPEN
			then
				notify(player, "ChartReady")
			end
		end)
	end
end

local function warnBoard(what: string)
	if not _warnedBoard then
		_warnedBoard = true
		warn("ChartService: " .. what .. "; the board text is not written")
	end
end

-- Today's chart on the board: "🏝 Treasure Isle" / "🧰 Chest worth 150 🟡", and the same value
-- text in the take prompt's ObjectText, where a phone can read it.
local function renderBoard(today: number)
	local row = rowFor(today)
	local isle = if row then Content.Isles[row.IsleId] else nil
	local bonus = if row then Content.TreasureTypes[row.BonusTypeId] else nil
	if row == nil or isle == nil or bonus == nil then
		warnBoard("no DailyCharts row for day " .. today)
		return
	end
	local board = _board
	local prompt = _boardPrompt
	local gui = if board then board:FindFirstChild(CHART_GUI_NAME) else nil
	local isleLabel = if gui then gui:FindFirstChild(ISLE_LABEL_NAME) else nil
	local chestLabel = if gui then gui:FindFirstChild(CHEST_LABEL_NAME) else nil
	if board == nil or prompt == nil then
		warnBoard("the ChartBoard or its ChartPrompt is missing")
	elseif gui == nil or not gui:IsA("SurfaceGui") then
		warnBoard("ChartBoard.Board." .. CHART_GUI_NAME .. " is missing")
	elseif
		isleLabel
		and chestLabel
		and isleLabel:IsA("TextLabel")
		and chestLabel:IsA("TextLabel")
	then
		local valueText = string.format(WORTH_FORMAT, tostring(bonus.Value))
		isleLabel.Text = isle.Icon .. " " .. isle.DisplayName
		chestLabel.Text = CHEST_GLYPH .. " " .. valueText
		prompt.ObjectText = valueText
	else
		warnBoard("a ChartGui label is missing")
	end
end

-- ChartPrompt (the take). The checks run in order and are silent unless noted.
local function onChartPrompt(player: Player, board: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, CHART_KEY) then -- 1) rate limit first
		return
	end
	local parts = BoardingService.getCharacter(player) -- 2) alive, not seated
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if not BoardingService.inReach(parts.root, board, prompt.MaxActivationDistance) then -- 3) server reach
		return
	end
	if ShipRegistry.serverMode() ~= HARBOR_MODE then -- 4) Harbor mode (M5 revisits)
		return
	end
	if not PlayerData.canWrite(player) then -- 5) a savable session, else the toast
		notify(player, "NotSavingChart")
		return
	end
	local profile = PlayerData.get(player) -- 6) the profile gate (never the attribute)
	if profile == nil or not treasureComplete(profile) then
		return
	end
	local today = PlayerData.today()
	local row = rowFor(today) -- 7) today's row and its mound exist (init warned otherwise)
	if row == nil or _spots[row.DigSpotId] == nil then
		return
	end
	if (profile.dailyClaims[CHART_CLAIM_ID] or 0) >= today then -- 8) today already claimed
		refresh(player, today)
		notify(player, "ChartDone")
		return
	end
	local held = _maps[player] -- 9) idempotent the same day; an older day's map is replaced
	if held == nil or held.day ~= today then
		_maps[player] = { day = today, spotId = row.DigSpotId, bonusTypeId = row.BonusTypeId }
	end
	refresh(player, today)
	notify(player, "ChartTaken")
end

-- DigPrompt (the dig). spotId, mound and prompt are bound in the closure when the prompt is bound,
-- never read from an attribute at trigger time.
local function onDigPrompt(player: Player, spotId: string, mound: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, DIG_KEY) then -- 1) rate limit first
		return
	end
	local parts = BoardingService.getCharacter(player) -- 2) alive, not seated
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if ShipRegistry.serverMode() ~= HARBOR_MODE then -- 3) Harbor mode
		return
	end
	local map = _maps[player] -- 4) a held map naming this spot (another spot's prompt never showed)
	if map == nil or map.spotId ~= spotId then
		return
	end
	local today = PlayerData.today()
	if map.day < today - Balance.Charts.MapGraceDays then -- 5) an expired map is dropped
		_maps[player] = nil
		refresh(player, today)
		return
	end
	if not BoardingService.inReach(parts.root, mound, prompt.MaxActivationDistance) then -- 6)
		return
	end
	-- 7) anti-teleport: your own ship anchored at the isle, fresh (a carry never blocks the dig)
	local ship = ShipRegistry.getShip(player)
	if ship == nil or ship:GetAttribute(SINKING_ATTRIBUTE) == true then
		return -- silent: the ShipSinking and ShipBack toasts already speak
	end
	if BoardingService.landingOf(ship) ~= LANDING_ISLE then
		notify(player, "ChartAnchorFirst")
		return
	end
	-- 8) canWrite, the profile gate, a free slot, the claim and the stow
	local result = BankService.grantChart(player, map.bonusTypeId)
	if result == CHART_GRANTED then
		_maps[player] = nil
		refresh(player, today)
		notify(player, "ChartDug")
	elseif result == CHART_RACK_FULL then
		notify(player, "RackFull") -- nothing granted, no claim; the map stays held
	elseif result == CHART_DONE then
		_maps[player] = nil
		refresh(player, today)
		notify(player, "ChartDone")
	elseif result == CHART_NOT_SAVING then
		notify(player, "NotSavingChart")
	elseif result == CHART_REFUSED then
		return -- silent (BankService warned); the map stays held
	end
end

-- At a UTC day change: the board text, then every player already past the chain is invited.
local function onDayChange(today: number)
	renderBoard(today)
	for _, player in Players:GetPlayers() do
		if player.Parent == Players then
			local profile = PlayerData.get(player)
			if profile ~= nil and treasureComplete(profile) then
				_invited[player] = true
			end
		end
	end
end

-- The day tick (Charts.CheckHz): a day change, then each player's map expiry and ChartState.
local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Charts.CheckHz then
		return
	end
	_accumulator = 0
	local today = PlayerData.today()
	if today ~= _lastDay then
		_lastDay = today
		local ok, err = pcall(onDayChange, today)
		if not ok and not _warnedTick then
			_warnedTick = true
			warn("ChartService: the day change failed: " .. tostring(err))
		end
	end
	for _, player in Players:GetPlayers() do
		local map = _maps[player]
		if
			map ~= nil
			and (
				map.day < today - Balance.Charts.MapGraceDays
				or player:GetAttribute(DATA_STATE_ATTRIBUTE) == DATA_UNSAVED
			)
		then
			_maps[player] = nil -- expired, or an unsaved session that could never dig it
		end
		local ok, err = pcall(refresh, player, today)
		if not ok and not _warned[player] then
			_warned[player] = true -- one line per player, never a per-tick flood
			warn("ChartService: refresh failed for " .. player.Name .. ": " .. tostring(err))
		end
	end
end

-- Main's joinData, after grantGift: a first bank restored at join invites at once.
function ChartService.onJoin(player: Player)
	local profile = PlayerData.get(player)
	_invited[player] = profile ~= nil and treasureComplete(profile)
	refresh(player, PlayerData.today())
end

-- Main's leave, right after CargoService.clear. A DevHooks Rejoin keeps the Player, so the token is
-- bumped, never reset: a ChartReady still pending from before the Rejoin can never match.
function ChartService.clear(player: Player)
	_maps[player] = nil
	_invited[player] = nil
	_warned[player] = nil
	_readyToken[player] = (_readyToken[player] or 0) + 1
	if player.Parent == Players then
		player:SetAttribute(SPOT_ATTRIBUTE, "")
		player:SetAttribute(POINT_ATTRIBUTE, nil)
		player:SetAttribute(STATE_ATTRIBUTE, STATE_NONE)
	end
end

-- Studio DevHooks "Chart" only: a read-only JSON view of one player's chart.
function ChartService.devState(player: Player): string
	if not RunService:IsStudio() then
		error("ChartService.devState is Studio only")
	end
	local today = PlayerData.today()
	local row = rowFor(today)
	local profile = PlayerData.get(player)
	local map = _maps[player]
	return HttpService:JSONEncode({
		today = today,
		rowSpot = if row then row.DigSpotId else nil,
		state = stateFor(player, today),
		map = if map then { day = map.day, spotId = map.spotId } else nil,
		claim = if profile then profile.dailyClaims[CHART_CLAIM_ID] or 0 else -1,
		invited = _invited[player] == true,
	})
end

-- The ChartBoard: exactly one ChartBoard-tagged BasePart (the first is used), and its ChartPrompt.
local function bindBoard()
	local boards: { BasePart } = {}
	for _, tagged in CollectionService:GetTagged(CHART_BOARD_TAG) do
		if tagged:IsA("BasePart") then
			table.insert(boards, tagged)
		end
	end
	if #boards ~= 1 then
		warn(string.format("ChartService: %d ChartBoard-tagged BaseParts, expected 1", #boards))
	end
	local board = boards[1]
	if board == nil then
		return
	end
	_board = board
	local prompt = findPrompt(board, CHART_PROMPT_NAME)
	if prompt then
		local takePrompt: ProximityPrompt = prompt
		_boardPrompt = takePrompt
		takePrompt.HoldDuration = 0
		takePrompt.MaxActivationDistance = Balance.Charts.BoardPromptMaxDistance
		takePrompt.RequiresLineOfSight = false
		takePrompt.Triggered:Connect(function(player: Player)
			onChartPrompt(player, board, takePrompt)
		end)
	else
		warn("ChartService: " .. board:GetFullName() .. " has no " .. CHART_PROMPT_NAME)
	end
end

-- The mounds: each DigSpot-tagged BasePart with a non-empty DigSpotId and a DigPrompt child.
local function bindMounds()
	for _, tagged in CollectionService:GetTagged(DIG_SPOT_TAG) do
		local id = tagged:GetAttribute(DIG_SPOT_ID_ATTRIBUTE)
		local prompt = findPrompt(tagged, DIG_PROMPT_NAME)
		if tagged:IsA("BasePart") and type(id) == "string" and id ~= "" and prompt ~= nil then
			local mound: BasePart = tagged
			local spotId: string = id
			local digPrompt: ProximityPrompt = prompt
			if _spots[spotId] ~= nil then
				warn(
					"ChartService: duplicate DigSpotId " .. spotId .. " on " .. mound:GetFullName()
				)
			else
				_spots[spotId] = mound
				digPrompt.HoldDuration = Balance.Charts.DigHoldSeconds
				digPrompt.MaxActivationDistance = Balance.Charts.DigPromptMaxDistance
				digPrompt.RequiresLineOfSight = false
				digPrompt.Triggered:Connect(function(player: Player)
					onDigPrompt(player, spotId, mound, digPrompt)
				end)
			end
		else
			warn("ChartService: " .. tagged:GetFullName() .. " is not a valid DigSpot; skipped")
		end
	end
end

-- Boot warnings (the TreasureSpawner pattern): they warn and never stop the boot.
local function checkWorld()
	for _, row in Content.DailyCharts do
		if _spots[row.DigSpotId] == nil then
			warn("ChartService: DailyCharts names " .. row.DigSpotId .. ", which has no mound")
		end
	end
	-- Pick up and Dig must never show together.
	local clearance = Balance.Cargo.PickupPromptMaxDistance + Balance.Charts.DigPromptMaxDistance
	for spotId, mound in _spots do
		for _, chestSpawn in CollectionService:GetTagged(CHEST_SPAWN_TAG) do
			if
				chestSpawn:IsA("BasePart")
				and flat(chestSpawn.Position - mound.Position) <= clearance
			then
				warn(
					string.format(
						"ChartService: %s is within %.0f studs of %s",
						spotId,
						clearance,
						chestSpawn.Name
					)
				)
			end
		end
	end
	-- The beacon reaches from every HarborBounds corner to every target, plus the camera zoom.
	local bounds = Balance.World.HarborBounds
	local corners = {
		Vector3.new(bounds.MinX, 0, bounds.MinZ),
		Vector3.new(bounds.MinX, 0, bounds.MaxZ),
		Vector3.new(bounds.MaxX, 0, bounds.MinZ),
		Vector3.new(bounds.MaxX, 0, bounds.MaxZ),
	}
	local targets: { Vector3 } = { Balance.Charts.BoardBeaconPosition }
	for _, mound in _spots do
		table.insert(targets, mound.Position)
	end
	local farthest = 0
	for _, corner in corners do
		for _, target in targets do
			farthest = math.max(farthest, flat(target - corner))
		end
	end
	local needed = farthest + StarterPlayer.CameraMaxZoomDistance
	if Balance.Charts.BeaconMaxStuds < needed then
		warn(
			string.format(
				"ChartService: Charts.BeaconMaxStuds %.0f is below the %.0f the beacon needs",
				Balance.Charts.BeaconMaxStuds,
				needed
			)
		)
	end
	-- The map glyph floats over the board, above its roof (a moved board would leave it over pier).
	local board = _board
	if board then
		local beacon = Balance.Charts.BoardBeaconPosition
		local frame = if board.Parent then board.Parent:FindFirstChild(FRAME_NAME) else nil
		if flat(beacon - board.Position) > BOARD_BEACON_TOLERANCE_STUDS then
			warn("ChartService: Charts.BoardBeaconPosition is not over the ChartBoard")
		end
		if frame == nil or not frame:IsA("BasePart") then
			warn("ChartService: the ChartBoard has no " .. FRAME_NAME)
		elseif beacon.Y <= frame.Position.Y + frame.Size.Y / 2 then
			warn("ChartService: Charts.BoardBeaconPosition is not above the ChartBoard's roof")
		end
	end
end

-- Idempotent. Binds the ChartPrompt and the DigPrompts, writes the board text, starts the day tick.
function ChartService.init()
	if _initialized then
		return
	end
	_initialized = true
	assert(
		Balance.Charts.ReadyToastDelaySeconds
			>= Balance.Streak.GiftToastDelaySeconds + Balance.Ui.ToastSeconds,
		"ChartService: Charts.ReadyToastDelaySeconds would overwrite the gift toast"
	)
	bindBoard()
	bindMounds()
	checkWorld()
	local today = PlayerData.today()
	_lastDay = today
	renderBoard(today)
	RunService.Heartbeat:Connect(onHeartbeat)
	-- A day tick that ran in the leave frame can re-create _invited: the late cleanup drops every
	-- entry once any pending toast is void, and only for a player who really left.
	Players.PlayerRemoving:Connect(function(player: Player)
		task.delay(Balance.Charts.ReadyToastDelaySeconds + LEAVE_CLEANUP_SLACK_SECONDS, function()
			if player.Parent ~= Players then
				_readyToken[player] = nil
				_invited[player] = nil
				_maps[player] = nil
				_warned[player] = nil
			end
		end)
	end)
end

return table.freeze(ChartService)
