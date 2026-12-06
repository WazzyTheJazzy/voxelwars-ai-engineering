--[[
	DataService — loads/saves player data with SESSION LOCKING.

	Why session locking? If a player hops servers fast, server A may still be saving while
	server B loads. Without a lock, B loads stale data and A's save gets overwritten (= item
	dupes or lost progress). We store { lock = {job, t}, data = {...} } in one key and only the
	server holding the lock may write. A lock older than LOCK_EXPIRE is treated as dead.

	If you later want a battle-tested library, ProfileStore (by loleris) does this same job;
	the public API below (get/update/saveNow/onLoaded) is all other services use, so swapping is easy.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local DataService = {}

local TEMPLATE = {
	coins = 0,
	lifetimeCoins = 0,
	rod = 1,
	ownedRods = { 1 },
	bagLevel = 1,
	bag = {}, -- array of { id = string, kg = number, n = boolean (caught at night), m = mutation id? }
	goldenBait = 0,
	index = {}, -- [fishId] = { c = count, kg = best kg, m = { [mutationId] = true }? }
	rebirths = 0,
	stats = { caught = 0, sold = 0, mythics = 0, lurkerHits = 0, collected = 0 },
	daily = { last = 0, streak = 0 },
	funnel = 0, -- onboarding funnel step reached (analytics)
	receipts = {}, -- [purchaseId] = os.time()  (makes ProcessReceipt idempotent)
	lostBag = {},
	lostAt = 0,
	freeRescueDay = 0,
	quests = { day = 0, list = {} }, -- list of { id = string, p = progress, done = claimed? }
	beaconsLit = 0,
	power = 0, -- the +1 stat (grows every second online)
	bestPower = 0,
	aquarium = { upgrades = 0, fish = {} }, -- fish = list of { s = slot, id, kg, n, m }
	pending = 0, -- uncollected aquarium cash waiting on the collect pad
	lastSeen = 0, -- os.time() of the last income tick (offline earnings)
}

type Profile = {
	data: any,
	noSave: boolean,
}

-- GetDataStore THROWS in an unpublished place (e.g. a .rbxlx opened from disk). Never let that
-- take the whole server down: fall back to in-memory play with a loud warning.
local store: DataStore? = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DATASTORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[DataService] DataStores unavailable (" .. tostring(result) .. "). Playing WITHOUT saving. Publish the place and enable Studio API access to test saving.")
	end
end
local profiles: { [Player]: Profile } = {}
local loadedEvent = Instance.new("BindableEvent")

---------------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------------
local function deepCopy(t: any): any
	if type(t) ~= "table" then
		return t
	end
	local copy = {}
	for k, v in t do
		copy[k] = deepCopy(v)
	end
	return copy
end

-- Adds keys that exist in TEMPLATE but not in saved data (so new features don't break old saves).
local function reconcile(data: any, template: any)
	for key, value in template do
		if data[key] == nil then
			data[key] = deepCopy(value)
		elseif type(value) == "table" and type(data[key]) == "table" and #value == 0 and next(value) ~= nil then
			reconcile(data[key], value) -- only recurse into non-empty dictionaries (stats, daily)
		end
	end
end

local function pruneReceipts(receipts: { [string]: number })
	local list = {}
	for id, t in receipts do
		table.insert(list, { id = id, t = t })
	end
	if #list <= 100 then
		return
	end
	table.sort(list, function(a, b)
		return a.t < b.t
	end)
	for i = 1, #list - 100 do
		receipts[list[i].id] = nil
	end
end

local function key(player: Player): string
	return "u_" .. player.UserId
end

---------------------------------------------------------------------------
-- leaderstats (shows in the player list — free social proof)
---------------------------------------------------------------------------
local function setupLeaderstats(player: Player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local power = Instance.new("IntValue")
	power.Name = "Power"
	power.Parent = ls
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = ls
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = ls
	ls.Parent = player
end

---------------------------------------------------------------------------
-- public view sent to the client (never send receipts etc.)
---------------------------------------------------------------------------
function DataService.push(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	local d = profile.data
	local hasBagPass = player:GetAttribute("Pass_BiggerBag") == true
	local hasDouble = player:GetAttribute("Pass_DoubleMoney") == true
	local hasAuto = player:GetAttribute("Pass_AutoReel") == true
	local view = {
		coins = d.coins,
		rod = d.rod,
		ownedRods = d.ownedRods,
		bagLevel = d.bagLevel,
		bag = d.bag,
		goldenBait = d.goldenBait,
		index = d.index,
		rebirths = d.rebirths,
		stats = d.stats,
		daily = d.daily,
		funnel = d.funnel,
		capacity = Formulas.capacity(d.bagLevel, hasBagPass),
		sellMult = Formulas.sellMult(d.rebirths, hasDouble),
		rebirthCost = Formulas.rebirthPower(d.rebirths),
		canAuto = hasAuto or d.rebirths >= 1,
		autoChance = if hasAuto then Config.AUTO_REEL_PASS_CHANCE else Config.AUTO_REEL_FREE_CHANCE,
		passes = {
			BiggerBag = hasBagPass,
			DoubleMoney = hasDouble,
			DoublePower = player:GetAttribute("Pass_DoublePower") == true,
			BiggerAquarium = player:GetAttribute("Pass_BiggerAquarium") == true,
			AutoReel = hasAuto,
			VIP = player:GetAttribute("Pass_VIP") == true,
		},
		quests = d.quests,
		power = d.power,
		aquarium = d.aquarium,
		pending = math.floor(d.pending),
		aquariumSlots = Formulas.aquariumSlots(d.aquarium.upgrades, player:GetAttribute("Pass_BiggerAquarium") == true),
		powerPerSecond = Formulas.powerPerSecond(d.rod, d.rebirths, player:GetAttribute("Pass_DoublePower") == true),
		moneyMult = Formulas.moneyMult(d.rebirths, player:GetAttribute("Pass_DoubleMoney") == true),
		lostBagCount = #d.lostBag,
		lostAt = d.lostAt,
		freeRescueAvailable = d.freeRescueDay ~= Formulas.today(),
		serverDay = Formulas.today(),
		serverTime = os.time(),
	}
	Remotes.State:FireClient(player, view)

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		(ls:FindFirstChild("Power") :: IntValue).Value = math.floor(d.power);
		(ls:FindFirstChild("Coins") :: IntValue).Value = d.coins;
		(ls:FindFirstChild("Rebirths") :: IntValue).Value = d.rebirths
	end
end

---------------------------------------------------------------------------
-- load
---------------------------------------------------------------------------
local save: (Player, boolean) -> boolean

local function load(player: Player)
	local data = nil
	local noSave = false
	local lastError = nil

	for attempt = 1, 6 do
		if not store then
			data = {}
			noSave = true
			break
		end
		local activeStore = store :: DataStore
		local status = "error"
		local ok, result = pcall(function()
			return activeStore:UpdateAsync(key(player), function(old)
				old = old or {}
				local lock = old.lock
				if lock and lock.job ~= game.JobId and os.time() - (lock.t or 0) < Config.LOCK_EXPIRE then
					status = "locked"
					return nil -- cancel write; another server still owns this player
				end
				old.lock = { job = game.JobId, t = os.time() }
				status = "ok"
				return old
			end)
		end)

		if ok and status == "ok" then
			data = (result and result.data) or {}
			break
		elseif not ok then
			lastError = result
			warn("[DataService] load error for", player.Name, result)
			-- In Studio without "Enable Studio Access to API Services", play with unsaved data.
			if RunService:IsStudio() then
				data = {}
				noSave = true
				warn("[DataService] Studio: playing WITHOUT saving. Enable API Services in Game Settings > Security to test saving.")
				break
			end
		end
		if not player.Parent then
			return
		end
		task.wait(if attempt <= 2 then 2 else 4)
	end

	if data == nil then
		if player.Parent then
			player:Kick("Your data is still saving from another server. Please rejoin in a moment. " .. tostring(lastError or ""))
		end
		return
	end
	-- (if the player left while we held the lock, the check below releases it)

	reconcile(data, TEMPLATE)
	profiles[player] = { data = data, noSave = noSave }
	if not player.Parent then -- left while we were loading: release the lock immediately
		save(player, true)
		profiles[player] = nil
		return
	end
	setupLeaderstats(player)
	DataService.push(player)
	loadedEvent:Fire(player)
end

---------------------------------------------------------------------------
-- save
---------------------------------------------------------------------------
function save(player: Player, release: boolean): boolean
	local profile = profiles[player]
	if not profile then
		return false
	end
	if profile.noSave or not store then
		return true
	end
	local activeStore = store :: DataStore
	pruneReceipts(profile.data.receipts)
	local snapshot = deepCopy(profile.data)
	local stolen = false
	local ok, err = pcall(function()
		activeStore:UpdateAsync(key(player), function(old)
			old = old or {}
			if old.lock and old.lock.job ~= game.JobId then
				stolen = true -- another server took over (our lock expired); never overwrite its data
				return nil
			end
			old.data = snapshot
			old.lock = if release then nil else { job = game.JobId, t = os.time() }
			return old
		end)
	end)
	if not ok then
		warn("[DataService] save failed for", player.Name, err)
		return false
	end
	if stolen then
		warn("[DataService] session lock lost for", player.Name, "- data not written")
		return false
	end
	return true
end

---------------------------------------------------------------------------
-- public API
---------------------------------------------------------------------------
function DataService.get(player: Player): any
	local profile = profiles[player]
	return profile and profile.data
end

-- Mutate data then replicate. fn receives the data table.
function DataService.update(player: Player, fn: (any) -> ())
	local data = DataService.get(player)
	if not data then
		return
	end
	fn(data)
	DataService.push(player)
end

-- Wipe a player's progress back to a new save (Studio dev tools).
function DataService.resetData(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	local receipts = profile.data.receipts -- keep purchase history so receipts stay idempotent
	profile.data = deepCopy(TEMPLATE)
	profile.data.receipts = receipts
	DataService.push(player)
end

function DataService.saveNow(player: Player): boolean
	return save(player, false)
end

-- Runs callback for every player whose data is loaded (now and in the future).
function DataService.onLoaded(callback: (Player) -> ())
	loadedEvent.Event:Connect(callback)
	for player in profiles do
		task.spawn(callback, player)
	end
end

function DataService.init()
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		save(player, true)
		profiles[player] = nil
	end)

	Remotes.RequestState.OnServerEvent:Connect(function(player)
		DataService.push(player)
	end)

	-- autosave (also refreshes the session lock timestamp)
	task.spawn(function()
		while true do
			task.wait(Config.AUTOSAVE_INTERVAL)
			for player in profiles do
				task.spawn(save, player, false)
			end
		end
	end)

	-- server shutdown: save everyone in parallel, wait (max ~25s) for all to finish
	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				save(player, true)
				pending -= 1
			end)
		end
		local start = os.clock()
		while pending > 0 and os.clock() - start < 25 do
			task.wait(0.1)
		end
	end)
end

return DataService
