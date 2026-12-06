--[[
	LeaderboardService — two global boards by the spawn: Most Fish Caught and Heaviest Catch.
	Uses OrderedDataStores. If they're unavailable (unpublished place / Studio without API
	access) it shows the best players in THIS server instead, so the boards never look broken.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)

local DataService = require(script.Parent.DataService)
local WorldBuilder = require(script.Parent.WorldBuilder)

local LeaderboardService = {}

type Board = {
	key: string,
	title: string,
	store: OrderedDataStore?,
	value: (any) -> number, -- data -> integer score
	format: (number) -> string,
}

local boards: { Board } = {
	{
		key = "Power",
		title = "⚡ HIGHEST POWER",
		value = function(data)
			return math.floor(data.bestPower)
		end,
		format = function(v)
			return Formulas.short(v)
		end,
	},
	{
		key = "Income",
		title = "💰 RICHEST AQUARIUM",
		value = function(data)
			local total = 0
			for _, f in data.aquarium.fish do
				total += Formulas.fishIncome(f.id, f.kg, f.n == true, f.m)
			end
			return math.floor(total)
		end,
		format = function(v)
			return "$" .. Formulas.short(v) .. "/s"
		end,
	},
}

local lastWritten: { [string]: { [number]: number } } = {}
local nameCache: { [number]: string } = {}

local function nameOf(userId: number): string
	if nameCache[userId] then
		return nameCache[userId]
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		nameCache[userId] = player.DisplayName
		return player.DisplayName
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	nameCache[userId] = if ok and name then name else ("Player " .. userId)
	return nameCache[userId]
end

local function render(board: Board, rows: { { name: string, value: number } }, isGlobal: boolean)
	local gui = WorldBuilder.Info.leaderboards[board.key]
	if not gui then
		return
	end
	gui.Title.Text = board.title .. (if isGlobal then "" else "  (this server)")
	for i = 1, Config.LEADERBOARD_SIZE do
		local label = gui.Rows:FindFirstChild("Row" .. i) :: TextLabel?
		if label then
			local r = rows[i]
			label.Text = if r then string.format("%d. %s — %s", i, r.name, board.format(r.value)) else ""
		end
	end
end

local function writeScores(board: Board)
	local store = board.store
	if not store then
		return
	end
	lastWritten[board.key] = lastWritten[board.key] or {}
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			local v = board.value(data)
			if v > 0 and lastWritten[board.key][player.UserId] ~= v then
				local ok = pcall(function()
					store:SetAsync(tostring(player.UserId), v)
				end)
				if ok then
					lastWritten[board.key][player.UserId] = v
				end
			end
		end
	end
end

local function localRows(board: Board): { { name: string, value: number } }
	local rows = {}
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			local v = board.value(data)
			if v > 0 then
				table.insert(rows, { name = player.DisplayName, value = v })
			end
		end
	end
	table.sort(rows, function(a, b)
		return a.value > b.value
	end)
	return rows
end

function LeaderboardService.refresh()
	for _, board in boards do
		writeScores(board)
		local rows = nil
		if board.store then
			local store = board.store
			local ok, result = pcall(function()
				local pages = store:GetSortedAsync(false, Config.LEADERBOARD_SIZE)
				return pages:GetCurrentPage()
			end)
			if ok then
				rows = {}
				for _, entry in result do
					table.insert(rows, { name = nameOf(tonumber(entry.key) or 0), value = entry.value })
				end
			end
		end
		if rows then
			render(board, rows, true)
		else
			render(board, localRows(board), false)
		end
	end
end

function LeaderboardService.init()
	for _, board in boards do
		local ok, store = pcall(function()
			return DataStoreService:GetOrderedDataStore("HAD_LB_" .. board.key)
		end)
		board.store = if ok then store else nil
	end
	task.spawn(function()
		task.wait(5)
		while true do
			LeaderboardService.refresh()
			task.wait(Config.LEADERBOARD_INTERVAL)
		end
	end)
end

return LeaderboardService
