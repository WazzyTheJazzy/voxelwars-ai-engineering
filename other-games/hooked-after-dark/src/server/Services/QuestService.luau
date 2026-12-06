--[[
	QuestService — 3 daily quests per player, picked deterministically from the pool
	(same quests all day, even across servers), progress fed by gameplay events.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)
local Util = require(script.Parent.Util)

local QuestService = {}

local questById: { [string]: any } = {}
for _, q in Config.QuestPool do
	questById[q.id] = q
end
QuestService.questById = questById

-- Pick today's quests for this player (deterministic: day + userId).
local function pick(day: number, userId: number): { string }
	local rng = Random.new(day * 7919 + userId % 100000)
	local pool = table.clone(Config.QuestPool)
	local chosen = {}
	for _ = 1, math.min(Config.QUESTS_PER_DAY, #pool) do
		local i = rng:NextInteger(1, #pool)
		table.insert(chosen, pool[i].id)
		table.remove(pool, i)
	end
	return chosen
end

-- Make sure the player has today's quests. Returns true if they were (re)generated.
function QuestService.ensure(player: Player, data: any): boolean
	local today = Formulas.today()
	if data.quests.day == today and #data.quests.list > 0 then
		return false
	end
	data.quests = { day = today, list = {} }
	for _, id in pick(today, player.UserId) do
		table.insert(data.quests.list, { id = id, p = 0, done = false })
	end
	return true
end

-- Add progress to every active quest that tracks `stat`. Call from gameplay code.
function QuestService.progress(player: Player, stat: string, amount: number?)
	local data = DataService.get(player)
	if not data then
		return
	end
	QuestService.ensure(player, data)
	for _, entry in data.quests.list do
		local q = questById[entry.id]
		if q and q.stat == stat and entry.p < q.goal then
			entry.p = math.min(q.goal, entry.p + (amount or 1))
			if entry.p >= q.goal then
				Util.notify(player, "📋 Quest complete: " .. q.text .. " — claim it in QUESTS!", "success")
			end
		end
	end
	-- caller is responsible for DataService.push (they always push after a catch/sell)
end

local function onClaim(player: Player, slot: any)
	if not Util.allow(player, "ClaimQuest", 0.3) or typeof(slot) ~= "number" then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	QuestService.ensure(player, data)
	local entry = data.quests.list[slot]
	local q = entry and questById[entry.id]
	if not q or entry.done or entry.p < q.goal then
		return
	end
	entry.done = true
	local parts = {}
	if q.coins then
		local coins = Formulas.questCoins(q.coins, data.rebirths)
		data.coins += coins
		data.lifetimeCoins += coins
		table.insert(parts, Formulas.comma(coins) .. " coins")
		Util.economy(player, true, coins, data.coins, Enum.AnalyticsEconomyTransactionType.TimedReward, "Quest_" .. q.id)
	end
	if q.bait then
		data.goldenBait += q.bait
		table.insert(parts, q.bait .. " Golden Bait")
	end
	DataService.push(player)
	Util.notify(player, "📋 Quest reward: " .. table.concat(parts, " + "), "success")
	Util.custom(player, "QuestClaimed")
end

function QuestService.init()
	Remotes.ClaimQuest.OnServerEvent:Connect(onClaim)
	DataService.onLoaded(function(player)
		local data = DataService.get(player)
		if data and QuestService.ensure(player, data) then
			DataService.push(player)
		end
	end)
	-- roll over at midnight UTC for players who stay online
	task.spawn(function()
		while true do
			task.wait(60)
			for _, player in game:GetService("Players"):GetPlayers() do
				local data = DataService.get(player)
				if data and QuestService.ensure(player, data) then
					DataService.push(player)
				end
			end
		end
	end)
end

return QuestService
