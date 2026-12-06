--!strict
-- StandingsService: the Prize Pumpkin Season's two global races (architecture-v2-drop4 A4, Scripts
-- Detail). The Prize race (Standings.PrizeStorePrefix .. season key) and this week's race
-- (Standings.RaceStorePrefix .. season key .. "_w" .. week) are OrderedDataStores keyed by UserId
-- holding SeasonCalendar.raceValue(lbs, tie); a write only ever raises a value (UpdateAsync keeps
-- the maximum). The top Standings.Size rows of each are read every Standings.RefreshSeconds, and at
-- once when the season or the week changes, into the ReplicatedStorage attributes
-- PrizeRace<i>UserId / Lbs / Name and WeekRace<i>... with WeekRaceCrop (a Crops index, 0 = every
-- fall crop) and StandingsAt (the season clock at the read), and the first Standings.BoardRows onto
-- the field's two boards (RaceFace.RaceGui, written only once it exists). A committed write also
-- lands in the shown rows at once, so a weigh on this server moves the board before the next read.
-- Each present player's WeekBestLbs, PrizeRank and WeekRank (0 = not in the shown rows) follow.
--
-- Names: DisplayNames only, inside the fixed Content.Text.RaceBoardRow template (rank, lbs, then
-- the name, so a long name is cut and never the weight): a present player's own, else
-- UserService:GetUserInfosByUserIdsAsync, batched and cached Standings.NameCacheSeconds. A failed
-- lookup keeps the last shown rows; an id the lookup does not return (a closed account) is left
-- out. A board's first empty row invites (Text.RaceEmpty) and the rows after it stay blank.
--
-- Writes never yield a caller: each runs in task.spawn as pcall(store.UpdateAsync, store, key,
-- transform) inside withRetry, at most one per player per store every Standings.WriteMinGapSeconds
-- (a higher value asked for meanwhile goes in the next write, after the gap). The profile stays the
-- truth: SeasonService mirrors the Prize weight at every tend and join, so a lost write back-fills.
--
-- Stores: a live server opens the real stores lazily, inside pcall, and never reads a Dev
-- attribute. Studio never opens a live store. It follows PlayerData's Studio modes, read from the
-- same ServerStorage attributes with the same rules: Memory (an in-module stand-in with the
-- OrderedDataStore calls used here) unless DevDataMode is "Store" with a valid DevStoreTag, and
-- then every name ends in Data.StudioStoreSuffix .. tag
-- ("GiantPumpkinRace_fall2026_w1_Studio_d16"). A Studio name without that suffix is refused before
-- any DataStoreService call; a suffixed name over the 50-character limit puts the races in Memory.
-- Every live name is asserted to fit at init.
--
-- It requires Balance, Content and SeasonCalendar only and handles no remote. SeasonService hands
-- in its season clock (setClock) and the race-entry analytics hook (setEntryHook) at its init,
-- records through recordPrize and recordRace, and calls onJoin and clear. Studio only: dev(op)
-- answers DevHooks Standings (State, Refresh, FailNext <n>).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local UserService = game:GetService("UserService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)

type SeasonRow = Content.Season

-- One row of a race: the player, the weight and tie of the stored value, and the DisplayName.
type Row = { userId: number, lbs: number, tie: number, name: string }

-- A race the boards show: its store, its season row and week (0 for the Prize race), its rows.
type Shown = { storeName: string, row: SeasonRow?, week: number, rows: { Row } }

-- One player's writes to one store: the highest value asked for, the highest written, the last
-- write's start (os.clock()), and whether a write runs or waits for the gap.
type Slot = {
	player: Player,
	week: number, -- the race week (0 for the Prize race)
	pending: number,
	written: number,
	lastAt: number,
	busy: boolean,
	scheduled: boolean,
}

type CachedName = { name: string, at: number }

local Tuning = Balance.Standings
local Attr = Content.Attributes
local Text = Content.Text

local MODE_MEMORY = "Memory"
local MODE_DATASTORE = "DataStore"
local STUDIO_STORE_REQUEST = "Store" -- PlayerData's rule: the only DevDataMode that opens a store
local DEV_DATA_MODE_ATTRIBUTE = "DevDataMode" -- Studio only (PlayerData's)
local DEV_STORE_TAG_ATTRIBUTE = "DevStoreTag" -- Studio only (PlayerData's)
local MAX_STORE_NAME_LENGTH = 50 -- the engine's DataStore name limit
local MAX_STORE_TAG_LENGTH = 20 -- PlayerData's
local STORE_TAG_PATTERN = "^[%w_]+$" -- PlayerData's
local WEEK_SEPARATOR = "_w"
local ANY_CROP_INDEX = 0
-- The board pieces, by exact path under Workspace.Map.FestivalField.
local NAME = table.freeze({
	Map = "Map",
	Field = "FestivalField",
	PrizeBoard = "PrizeRaceBoard",
	WeekBoard = "WeekRaceBoard",
	RaceFace = "RaceFace",
	RaceGui = "RaceGui",
	Title = "Title",
	Sub = "Sub",
	RowPrefix = "Row",
})
local DEV = table.freeze({
	State = "State",
	Refresh = "Refresh",
	FailNext = "FailNext",
})

local StandingsService = {}

local _initialized = false
local _mode = MODE_MEMORY
local _suffix = "" -- Studio Store mode: Data.StudioStoreSuffix .. DevStoreTag
local _stores: { [string]: any } = {}
local _unavailable: { [string]: boolean } = {}
local _memory: { [string]: { [string]: number } } = {} -- Memory mode: store -> key -> value
local _failNext = 0 -- Studio only (dev FailNext): store calls that fail on purpose
local _slots: { [string]: { [number]: Slot } } = {}
local _names: { [number]: CachedName } = {}
local _prize: Shown = { storeName = "", row = nil, week = 0, rows = {} }
local _week: Shown = { storeName = "", row = nil, week = 0, rows = {} }
local _weekBest: { [Player]: number } = {}
local _requestedKey = ""
local _refreshing = false
local _refreshAgain = false
local _checkAccumulator = 0
local _refreshAccumulator = 0
local _warned: { [string]: boolean } = {}
local _clock: () -> number = os.time
local _entryHook: (Player, number) -> () = function(_player: Player, _week: number) end

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("StandingsService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function findLabel(parent: Instance?, name: string): TextLabel?
	local child = if parent then parent:FindFirstChild(name, true) else nil
	if child and child:IsA("TextLabel") then
		return child
	end
	return nil
end

local function formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local sign = ""
	if string.sub(digits, 1, 1) == "-" then
		sign = "-"
		digits = string.sub(digits, 2)
	end
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return sign .. grouped
end

-- luau-notes' withRetry with no wait after the last attempt; the attempt holds the literal pcall.
local function withRetry(label: string, attempt: () -> (boolean, any)): (boolean, any)
	local data = Balance.Data
	local lastError: any = "no attempt ran"
	for tryIndex = 1, data.RetryAttempts do
		local ok, result = attempt()
		if ok then
			return true, result
		end
		lastError = result
		warn(
			"StandingsService: " .. label .. " try " .. tryIndex .. " failed: " .. tostring(result)
		)
		if tryIndex < data.RetryAttempts then
			task.wait(data.RetryBaseSeconds * 2 ^ (tryIndex - 1))
		end
	end
	return false, lastError
end

-- Stores ------------------------------------------------------------------------------------------

local function prizeStoreName(row: SeasonRow): string
	return Tuning.PrizeStorePrefix .. row.key .. _suffix
end

local function raceStoreName(row: SeasonRow, week: number): string
	return Tuning.RaceStorePrefix .. row.key .. WEEK_SEPARATOR .. tostring(week) .. _suffix
end

-- The longest store name the season rows give with suffix (week numbers up to #raceCrops).
local function longestStoreName(suffix: string): number
	local longest = 0
	for _, row in Content.Seasons do
		longest = math.max(longest, #(Tuning.PrizeStorePrefix .. row.key .. suffix))
		longest = math.max(
			longest,
			#(
					Tuning.RaceStorePrefix
					.. row.key
					.. WEEK_SEPARATOR
					.. tostring(#row.raceCrops)
					.. suffix
				)
		)
	end
	return longest
end

-- Studio Memory mode: a module-local stand-in with the OrderedDataStore calls this module uses
-- (UpdateAsync with a nil result cancelling the write, GetAsync, GetSortedAsync and its page). It
-- yields like a DataStore. The functions are table fields, so every caller writes
-- pcall(store.UpdateAsync, store, ...) as with a real store.
local function memoryStore(name: string): any
	local entries = _memory[name]
	if entries == nil then
		entries = {}
		_memory[name] = entries
	end
	local data: { [string]: number } = entries
	return {
		UpdateAsync = function(_self: any, key: string, transform: (unknown) -> number?): number?
			task.wait()
			local result = transform(data[key])
			if result ~= nil then
				data[key] = result
			end
			task.wait()
			return result
		end,
		GetAsync = function(_self: any, key: string): number?
			task.wait()
			return data[key]
		end,
		GetSortedAsync = function(_self: any, ascending: boolean, pageSize: number): any
			task.wait()
			local list: { { key: string, value: number } } = {}
			for key, value in data do
				table.insert(list, { key = key, value = value })
			end
			table.sort(list, function(a, b): boolean
				if a.value ~= b.value then
					return if ascending then a.value < b.value else a.value > b.value
				end
				return a.key < b.key
			end)
			local page = {}
			for index = 1, math.min(pageSize, #list) do
				page[index] = list[index]
			end
			return {
				GetCurrentPage = function(_pages: any): any
					return page
				end,
			}
		end,
	}
end

-- The store for name, resolved lazily and cached; nil when it cannot open (the race then shows
-- what it showed and records nothing until the next server).
local function resolveStore(name: string): any
	local cached = _stores[name]
	if cached ~= nil then
		return cached
	end
	if _unavailable[name] then
		return nil
	end
	if _mode == MODE_MEMORY then
		local store = memoryStore(name)
		_stores[name] = store
		return store
	end
	if #name > MAX_STORE_NAME_LENGTH then
		warnOnce(name, "store name " .. name .. " is too long; this race is not recorded")
		_unavailable[name] = true
		return nil
	end
	if RunService:IsStudio() and (_suffix == "" or string.sub(name, -#_suffix) ~= _suffix) then
		warnOnce(
			name,
			"Studio never opens a live store (" .. name .. "); this race is not recorded"
		)
		_unavailable[name] = true
		return nil
	end
	local ok, store = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, name)
	if not ok or store == nil then
		warnOnce(name, "could not open store " .. name .. ": " .. tostring(store))
		_unavailable[name] = true
		return nil
	end
	_stores[name] = store
	return store
end

-- The top Standings.Size rows of a store, best first; nil when the read failed.
local function readTop(name: string): { Row }?
	local store = resolveStore(name)
	if store == nil then
		return nil
	end
	local ok, pages = withRetry("read " .. name, function(): (boolean, any)
		return pcall(store.GetSortedAsync, store, false, Tuning.Size)
	end)
	if not ok or pages == nil then
		return nil
	end
	local pageOk, page = pcall(pages.GetCurrentPage, pages)
	if not pageOk or type(page) ~= "table" then
		return nil
	end
	local rows: { Row } = {}
	for _, entry in page do
		local userId = if type(entry) == "table" then tonumber(entry.key) else nil
		local value = if type(entry) == "table" then entry.value else nil
		if userId and type(value) == "number" then
			local lbs, tie = SeasonCalendar.decodeRace(value)
			if lbs > 0 then
				table.insert(rows, { userId = userId, lbs = lbs, tie = tie, name = "" })
			end
		end
	end
	return rows
end

-- The shown races --------------------------------------------------------------------------------

local function rowValue(row: Row): number
	return SeasonCalendar.raceValue(row.lbs, row.tie)
end

local function better(a: Row, b: Row): boolean
	local aValue, bValue = rowValue(a), rowValue(b)
	if aValue ~= bValue then
		return aValue > bValue
	end
	return a.userId < b.userId
end

local function rankIn(rows: { Row }, userId: number): number
	for index, row in rows do
		if row.userId == userId then
			return index
		end
	end
	return 0
end

-- The season the boards show: the one whose window holds t, else the latest that has opened (its
-- final standings stay up until the next season), else the next one to open.
local function displayRow(t: number): SeasonRow?
	local row, state = SeasonCalendar.seasonAt(t)
	if row and state ~= SeasonCalendar.States.Before then
		return row
	end
	local latest: SeasonRow? = nil
	for _, candidate in Content.Seasons do
		local best = latest
		if candidate.openAt <= t and (best == nil or candidate.openAt > best.openAt) then
			latest = candidate
		end
	end
	return latest or row
end

-- The week the boards show: this week, the last week from the finale on, week 1 before the opening.
local function displayWeek(row: SeasonRow, t: number): number
	local week = SeasonCalendar.weekOf(row, t)
	if week > 0 then
		return week
	end
	if t >= row.finaleAt then
		return #row.raceCrops
	end
	return 1
end

local function displayKey(t: number): string
	local row = displayRow(t)
	if row == nil then
		return ""
	end
	return row.key .. WEEK_SEPARATOR .. tostring(displayWeek(row, t))
end

local function raceCropIndex(row: SeasonRow, week: number): number
	local entry = row.raceCrops[week]
	if entry == nil then
		return ANY_CROP_INDEX
	end
	return Content.CropIndex[entry] or ANY_CROP_INDEX
end

local function weekTitle(row: SeasonRow, week: number): string
	local crop = Content.Crops[raceCropIndex(row, week)]
	if crop == nil then
		return Text.WeekRaceAny
	end
	return string.format(Text.WeekRaceTitle, crop.displayName)
end

-- A field board row: "1. 12,345 lbs · Name" (the weight before the name, decision 16).
local function boardRow(rank: number, row: Row): string
	return string.format(Text.RaceBoardRow, rank, formatWhole(row.lbs), row.name)
end

-- The board's title, its sub-line (each board's note: PrizeRaceNote on the Prize board,
-- WeekRaceNote on the week board) and its rows: the shown rows, then Text.RaceEmpty on the first
-- empty row only and "" on the rows after it (decision 16 #5).
local function writeBoard(
	field: Instance?,
	boardName: string,
	title: string,
	sub: string?,
	rows: { Row }
)
	local board = if field then field:FindFirstChild(boardName) else nil
	local face = if board then board:FindFirstChild(NAME.RaceFace) else nil
	local gui = if face then face:FindFirstChild(NAME.RaceGui) else nil
	if gui == nil then
		return
	end
	setText(findLabel(gui, NAME.Title), title)
	if sub then
		setText(findLabel(gui, NAME.Sub), sub)
	end
	for rank = 1, Tuning.BoardRows do
		local row = rows[rank]
		local text = ""
		if row then
			text = boardRow(rank, row)
		elseif rank == #rows + 1 then
			text = Text.RaceEmpty
		end
		setText(findLabel(gui, NAME.RowPrefix .. tostring(rank)), text)
	end
end

local function writeBoards()
	local map = workspace:FindFirstChild(NAME.Map)
	local field = if map then map:FindFirstChild(NAME.Field) else nil
	-- Decision 19: the Prize race is purchase-proof (tends and days only), and its board says so in
	-- plain words, the twin of the week board's note.
	writeBoard(field, NAME.PrizeBoard, Text.PrizeRaceTitle, Text.PrizeRaceNote, _prize.rows)
	local weekRow = _week.row
	if weekRow then
		-- Decision 2: the weekly race counts boosts and passes, and its board says so in plain
		-- words.
		writeBoard(
			field,
			NAME.WeekBoard,
			weekTitle(weekRow, _week.week),
			Content.Copy.WeekRaceNote or "",
			_week.rows
		)
	end
end

local function publishRace(prefix: string, rows: { Row })
	for index = 1, Tuning.Size do
		local row = rows[index]
		local key = prefix .. tostring(index)
		setAttr(ReplicatedStorage, key .. Attr.UserId, if row then row.userId else 0)
		setAttr(ReplicatedStorage, key .. Attr.Lbs, if row then row.lbs else 0)
		setAttr(ReplicatedStorage, key .. Attr.NameSuffix, if row then row.name else "")
	end
end

local function publishRanks(player: Player)
	setAttr(player, Attr.PrizeRank, rankIn(_prize.rows, player.UserId))
	setAttr(player, Attr.WeekRank, rankIn(_week.rows, player.UserId))
end

-- Every standings attribute, every present player's ranks and both boards.
local function publishAll()
	publishRace(Attr.PrizeRacePrefix, _prize.rows)
	publishRace(Attr.WeekRacePrefix, _week.rows)
	local weekRow = _week.row
	setAttr(
		ReplicatedStorage,
		Attr.WeekRaceCrop,
		if weekRow then raceCropIndex(weekRow, _week.week) else ANY_CROP_INDEX
	)
	for _, player in Players:GetPlayers() do
		publishRanks(player)
	end
	writeBoards()
end

-- A committed value into a shown race: the player's row raised (or added), re-sorted and cut to
-- Standings.Size. False when the shown row already held as much.
local function mergeRow(shown: Shown, player: Player, value: number): boolean
	local rows = shown.rows
	for index, row in rows do
		if row.userId == player.UserId then
			if rowValue(row) >= value then
				return false
			end
			table.remove(rows, index)
			break
		end
	end
	local lbs, tie = SeasonCalendar.decodeRace(value)
	table.insert(rows, { userId = player.UserId, lbs = lbs, tie = tie, name = player.DisplayName })
	table.sort(rows, better)
	while #rows > Tuning.Size do
		table.remove(rows)
	end
	return true
end

-- Names -------------------------------------------------------------------------------------------

-- Fills every row's DisplayName: a present player's own, a fresh cached one, else one batched
-- GetUserInfosByUserIdsAsync for the rest. False when that lookup failed.
local function resolveNames(lists: { { Row } }): boolean
	local now = os.clock()
	local missing: { number } = {}
	local asked: { [number]: boolean } = {}
	for _, list in lists do
		for _, row in list do
			local present = Players:GetPlayerByUserId(row.userId)
			local cached = _names[row.userId]
			if present then
				row.name = present.DisplayName
				_names[row.userId] = { name = present.DisplayName, at = now }
			elseif cached and now - cached.at < Tuning.NameCacheSeconds then
				row.name = cached.name
			elseif not asked[row.userId] then
				asked[row.userId] = true
				table.insert(missing, row.userId)
			end
		end
	end
	if #missing > 0 then
		local ok, infos = withRetry("names", function(): (boolean, any)
			return pcall(UserService.GetUserInfosByUserIdsAsync, UserService, missing)
		end)
		if not ok or type(infos) ~= "table" then
			return false
		end
		for _, info in infos do
			if
				type(info) == "table"
				and type(info.Id) == "number"
				and type(info.DisplayName) == "string"
			then
				_names[info.Id] = { name = info.DisplayName, at = now }
			end
		end
		for _, list in lists do
			for _, row in list do
				local cached = _names[row.userId]
				if row.name == "" and cached then
					row.name = cached.name
				end
			end
		end
	end
	for userId, cached in _names do
		if now - cached.at >= Tuning.NameCacheSeconds then
			_names[userId] = nil
		end
	end
	return true
end

-- The rows that have a name (an id the lookup did not return is a closed account).
local function named(rows: { Row }): { Row }
	local kept: { Row } = {}
	for _, row in rows do
		if row.name ~= "" then
			table.insert(kept, row)
		end
	end
	return kept
end

-- The week's bests -------------------------------------------------------------------------------

-- A present player's best in the shown week, from the store (a write landing meanwhile keeps its
-- own).
local function readWeekBest(player: Player, name: string)
	local store = resolveStore(name)
	if store == nil then
		return
	end
	local key = tostring(player.UserId)
	local ok, value = withRetry("read " .. name .. " " .. key, function(): (boolean, any)
		return pcall(store.GetAsync, store, key)
	end)
	if not ok or player.Parent ~= Players or _week.storeName ~= name then
		return
	end
	local lbs = if type(value) == "number" then SeasonCalendar.decodeRace(value) else 0
	local best = math.max(_weekBest[player] or 0, lbs)
	_weekBest[player] = best
	setAttr(player, Attr.WeekBestLbs, best)
end

-- A new week (or season) is shown: every present player's best restarts from the new store.
local function restartWeekBests(name: string)
	for _, player in Players:GetPlayers() do
		_weekBest[player] = 0
		setAttr(player, Attr.WeekBestLbs, 0)
		task.spawn(readWeekBest, player, name)
	end
end

-- Refresh -----------------------------------------------------------------------------------------

-- Both races read and named, then published. A failed read keeps that race's shown rows; a failed
-- name lookup keeps both.
local function refreshBody()
	local t = _clock()
	local row = displayRow(t)
	if row == nil then
		return
	end
	local week = displayWeek(row, t)
	local prizeName = prizeStoreName(row)
	local weekName = raceStoreName(row, week)
	local prizeRows = readTop(prizeName)
	local weekRows = readTop(weekName)
	local lists: { { Row } } = {}
	if prizeRows then
		table.insert(lists, prizeRows)
	end
	if weekRows then
		table.insert(lists, weekRows)
	end
	if not resolveNames(lists) then
		warnOnce(
			"names",
			"a DisplayName lookup failed; the boards keep their rows until the next read"
		)
		return
	end
	if prizeRows then
		_prize = { storeName = prizeName, row = row, week = 0, rows = named(prizeRows) }
	end
	if weekRows then
		local newWeek = _week.storeName ~= weekName
		_week = { storeName = weekName, row = row, week = week, rows = named(weekRows) }
		if newWeek then
			restartWeekBests(weekName)
		end
	end
	setAttr(ReplicatedStorage, Attr.StandingsAt, t)
	publishAll()
end

local function refresh()
	if _refreshing then
		_refreshAgain = true
		return
	end
	_refreshing = true
	task.spawn(function()
		repeat
			_refreshAgain = false
			local ok, err = pcall(refreshBody)
			if not ok then
				warnOnce("refresh", "a refresh failed: " .. tostring(err))
			end
		until not _refreshAgain
		_refreshing = false
	end)
end

local function onHeartbeat(dt: number)
	_checkAccumulator += dt
	_refreshAccumulator += dt
	if _checkAccumulator >= Balance.Season.CheckSeconds then
		_checkAccumulator = 0
		local key = displayKey(_clock())
		if key ~= _requestedKey then
			_requestedKey = key
			_refreshAccumulator = 0
			refresh()
			return
		end
	end
	if _refreshAccumulator >= Tuning.RefreshSeconds then
		_refreshAccumulator = 0
		refresh()
	end
end

-- Writes ------------------------------------------------------------------------------------------

local kick: (name: string, userId: number, slot: Slot) -> ()

-- After a committed write: the race-entry hook on a first entry this week, then the player's week
-- best and the shown rows.
local function onWritten(name: string, slot: Slot, stored: number, first: boolean)
	local player = slot.player
	if slot.week > 0 and first then
		local ok, err = pcall(_entryHook, player, slot.week)
		if not ok then
			warnOnce("entry hook", "the race-entry hook failed: " .. tostring(err))
		end
	end
	if player.Parent ~= Players then
		return
	end
	local changed = false
	if name == _prize.storeName then
		changed = mergeRow(_prize, player, stored)
	end
	if name == _week.storeName then
		local lbs = SeasonCalendar.decodeRace(stored)
		local best = math.max(_weekBest[player] or 0, lbs)
		_weekBest[player] = best
		setAttr(player, Attr.WeekBestLbs, best)
		changed = mergeRow(_week, player, stored) or changed
	end
	if changed then
		publishAll()
	end
end

-- One write in its own thread: UpdateAsync keeps the higher of the stored and the pending value.
local function writeBody(name: string, userId: number, slot: Slot)
	local store = resolveStore(name)
	if store == nil then
		slot.busy = false
		return
	end
	local value = slot.pending
	local key = tostring(userId)
	local stored = 0
	local first = false
	local function transform(old: unknown): number?
		first = type(old) ~= "number"
		local previous = if type(old) == "number" then old else 0
		stored = math.max(previous, value)
		if previous >= value then
			return nil -- the store already holds as much: nothing to write
		end
		return value
	end
	local ok = withRetry("write " .. name .. " " .. key, function(): (boolean, any)
		if _failNext > 0 then
			_failNext -= 1
			return false, "dev FailNext"
		end
		return pcall(store.UpdateAsync, store, key, transform)
	end)
	slot.busy = false
	if ok then
		slot.written = math.max(slot.written, stored)
		onWritten(name, slot, stored, first)
	end
	local byUser = _slots[name]
	local present = slot.player.Parent == Players
	if slot.pending > slot.written and (ok or present) then
		-- A higher value arrived during the write, or every retry failed while its player is still
		-- here: kick waits out the gap since this write started, then asks again (the weekly race
		-- has no copy in the profile, so nothing else would back-fill it).
		kick(name, userId, slot)
	elseif not present and not slot.scheduled and byUser then
		byUser[userId] = nil
	end
end

-- Starts the slot's write now, or after the gap since its last write; nothing when one runs or
-- waits.
function kick(name: string, userId: number, slot: Slot)
	if slot.busy or slot.scheduled or slot.pending <= slot.written then
		return
	end
	local waitSeconds = slot.lastAt + Tuning.WriteMinGapSeconds - os.clock()
	if waitSeconds > 0 then
		slot.scheduled = true
		task.delay(waitSeconds, function()
			slot.scheduled = false
			kick(name, userId, slot)
		end)
		return
	end
	slot.busy = true
	slot.lastAt = os.clock()
	task.spawn(writeBody, name, userId, slot)
end

local function queueWrite(name: string, player: Player, value: number, week: number)
	if value <= 0 then
		return
	end
	local byUser = _slots[name]
	if byUser == nil then
		byUser = {}
		_slots[name] = byUser
	end
	local slot = byUser[player.UserId]
	if slot == nil then
		slot = {
			player = player,
			week = week,
			pending = 0,
			written = 0,
			lastAt = -math.huge,
			busy = false,
			scheduled = false,
		}
		byUser[player.UserId] = slot
	end
	-- A rejoin on this server keeps the UserId's slot (its gap, its write in flight) for the new Player
	-- object, so the write lands on the boards and in WeekBestLbs, and clear finds it.
	slot.player = player
	if value > slot.pending then
		slot.pending = value
	end
	-- kick writes only what is new; after a failed write the same value asks again (after the gap).
	kick(name, player.UserId, slot)
end

-- The player's Prize Pumpkin weight in the season's Prize race (tie: SeasonCalendar.prizeTie, so
-- the earlier planter ranks first among equal weights). Never yields.
function StandingsService.recordPrize(player: Player, row: SeasonRow, lbs: number, tie: number)
	queueWrite(prizeStoreName(row), player, SeasonCalendar.raceValue(lbs, tie), 0)
end

-- A race-eligible weigh in the season's week race (SeasonService decides eligibility and the tie).
-- Never yields.
function StandingsService.recordRace(
	player: Player,
	row: SeasonRow,
	week: number,
	lbs: number,
	tie: number
)
	if week < 1 then
		return
	end
	queueWrite(raceStoreName(row, week), player, SeasonCalendar.raceValue(lbs, tie), week)
end

-- The player's shown ranks: (Prize race, this week's race), 0 = not in the shown rows.
function StandingsService.rankOf(userId: number): (number, number)
	return rankIn(_prize.rows, userId), rankIn(_week.rows, userId)
end

-- Join (SeasonService.onJoin): the player's ranks and, from the store, this week's best.
function StandingsService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	publishRanks(player)
	setAttr(player, Attr.WeekBestLbs, _weekBest[player] or 0)
	if _week.storeName ~= "" then
		task.spawn(readWeekBest, player, _week.storeName)
	end
end

-- Leave (SeasonService.clear): idle write slots go; one still writing or waiting goes when done.
function StandingsService.clear(player: Player)
	_weekBest[player] = nil
	for name, byUser in _slots do
		local slot = byUser[player.UserId]
		if slot and slot.player == player and not slot.busy and not slot.scheduled then
			byUser[player.UserId] = nil
		end
		if next(byUser) == nil then
			_slots[name] = nil
		end
	end
end

function StandingsService.setClock(clock: () -> number)
	_clock = clock
end

function StandingsService.setEntryHook(hook: (Player, number) -> ())
	_entryHook = hook
end

-- Studio --------------------------------------------------------------------------------------

local function devState(): string
	local slots = {}
	for name, byUser in _slots do
		local list = {}
		for userId, slot in byUser do
			list[tostring(userId)] = {
				pending = slot.pending,
				written = slot.written,
				busy = slot.busy,
				scheduled = slot.scheduled,
			}
		end
		slots[name] = list
	end
	local opened: { string } = {}
	for name in _stores do
		table.insert(opened, name)
	end
	table.sort(opened)
	return HttpService:JSONEncode({
		mode = _mode,
		suffix = _suffix,
		clock = _clock(),
		stores = opened,
		prize = { store = _prize.storeName, rows = _prize.rows },
		week = { store = _week.storeName, week = _week.week, rows = _week.rows },
		failNext = _failNext,
		slots = slots,
		memory = if _mode == MODE_MEMORY then _memory else nil,
	})
end

-- Studio only; only Main's DevHooks (op Standings) reaches it. State: the mode, the stores, the
-- shown races and the write slots as JSON; Refresh: a read now (it yields), then State; FailNext n:
-- the next n store calls fail.
function StandingsService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("StandingsService.dev is Studio only")
	end
	if op == DEV.State then
		return devState()
	elseif op == DEV.Refresh then
		local ok, err = pcall(refreshBody)
		if not ok then
			return "error: " .. tostring(err)
		end
		return devState()
	elseif op == DEV.FailNext then
		if typeof(first) ~= "number" then
			return "bad arguments"
		end
		local count = first :: number
		if count ~= count or count % 1 ~= 0 or count < 0 then
			return "bad arguments"
		end
		_failNext = count
		return "failing next " .. tostring(count)
	end
	return "unknown op"
end

-- Init -------------------------------------------------------------------------------------------

local function checkConfig()
	assert(
		Tuning.Size >= 1 and Tuning.BoardRows >= 1 and Tuning.BoardRows <= Tuning.Size,
		"StandingsService: Standings needs 1 <= BoardRows <= Size"
	)
	assert(
		Tuning.RefreshSeconds > 0
			and Tuning.WriteMinGapSeconds > 0
			and Tuning.NameCacheSeconds > 0
			and type(Tuning.RaceAllowsInstantGrow) == "boolean",
		"StandingsService: bad Standings timings or RaceAllowsInstantGrow"
	)
	assert(
		Tuning.PrizeStorePrefix ~= ""
			and Tuning.RaceStorePrefix ~= ""
			and Tuning.PrizeStorePrefix ~= Tuning.RaceStorePrefix,
		"StandingsService: the two races need distinct store prefixes"
	)
	assert(
		longestStoreName("") <= MAX_STORE_NAME_LENGTH,
		"StandingsService: a race store name passes the 50-character DataStore limit"
	)
end

-- PlayerData's Studio modes (PlayerData.init), read from the same attributes with the same rules.
local function resolveMode()
	if not RunService:IsStudio() then
		_mode = MODE_DATASTORE
		_suffix = ""
		return
	end
	_mode = MODE_MEMORY
	local requested = ServerStorage:GetAttribute(DEV_DATA_MODE_ATTRIBUTE)
	if requested == nil then
		requested = Balance.Dev.StudioDataMode
	end
	if requested ~= STUDIO_STORE_REQUEST then
		return
	end
	local tag = ServerStorage:GetAttribute(DEV_STORE_TAG_ATTRIBUTE)
	if tag == nil then
		tag = Balance.Dev.StudioStoreTag
	end
	if
		type(tag) ~= "string"
		or #tag > MAX_STORE_TAG_LENGTH
		or string.match(tag, STORE_TAG_PATTERN) == nil
	then
		return -- PlayerData warns about the tag and uses Memory too
	end
	local suffix = Balance.Data.StudioStoreSuffix .. tag
	if longestStoreName(suffix) > MAX_STORE_NAME_LENGTH then
		warn(
			"StandingsService: DevStoreTag "
				.. tag
				.. " makes a race store name longer than 50 characters; the races use Memory"
		)
		return
	end
	_mode = MODE_DATASTORE
	_suffix = suffix
end

-- Checks the config and picks the store mode; never touches a store. The first read follows on the
-- first Heartbeat check, with SeasonService's clock (setClock at its init). Main runs it after
-- StageService.init and before SeasonService.init.
function StandingsService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	resolveMode()
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(StandingsService)
