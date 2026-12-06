--!strict
-- ShopService: the global seed restock, seed and slot purchases, the daily gift and the never-stuck
-- free seed.
--
-- Restock: window w = os.time() // Shop.WindowSeconds, the same on every server. stockFor(w) is pure
-- (ShopSecrets, Content and w only; crops in array order, never pairs), so every server lists the
-- same stock at the same moment; each player may buy up to the listed count per window, and
-- shopWindow / shopBought are saved, so hopping servers never refills a window. ShopService writes
-- the ReplicatedStorage attributes ShopWindow, NextRestockAt and Stock_<id>, and on each window
-- change fires Restock (and RareRestock for the rarest stocked crop of RareToastMinRarity or more) to
-- every client. It also republishes every player when the UTC day changes (GiftReady).
--
-- Every handler: RateLimiter, type, range, PatchIndex > 0 (seeds, slots), canWrite, state, one
-- update, then GardenService.publish (the one writer of the player attributes). It fails silently.
-- Drop 1 (architecture-v2 B10): Analytics logs each committed purchase and gift (the seed and plot
-- Sinks, the gift coins' TimedReward Source) and the FirstSeedBought funnel step; no logic changes.
-- Drop 4 (architecture-v2-drop4, Script Modifications): a crop is listed while it is on sale
-- (SeasonService.isOnSaleAt at the window start: a fall variety's sales windows, else v1's
-- availableFrom / availableUntil, which keeps the 7 shipped crops' stock unchanged); RareRestock
-- never names an always-stocked crop (report 105 #1); checkConfig asserts that every sales window
-- lies on Shop.WindowSeconds boundaries. In Studio a dev season clock moves the sales, never the
-- windows: the cache keys on the clock offset and a changed stock is published without a toast.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Analytics = require(script.Parent.Analytics)
local GardenService = require(script.Parent.GardenService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local SeasonService = require(script.Parent.SeasonService)
local ShopSecrets = require(script.Parent.ShopSecrets)

type Profile = PlayerData.Profile
type Stock = { [string]: number }

local Shop = Balance.Shop
local Attr = Content.Attributes
local Steps = Content.TutorialSteps

local REMOTE_BUY_SEED = "Shop_BuySeed"
local REMOTE_BUY_SLOT = "Shop_BuySlot"
local REMOTE_GIFT_CLAIM = "Gift_Claim"
local FIRST_BOUGHT_SLOT = 2 -- slot 1 is free; the first bought slot is slot 2
local MAX_SALT = 2 ^ 30
local SKU_SEED = "Seed_"
local SKU_PLOT = "Plot_"
local SKU_GIFT_DAY = "Gift_Day"
local FLOW_SOURCE = Enum.AnalyticsEconomyFlowType.Source
local FLOW_SINK = Enum.AnalyticsEconomyFlowType.Sink
local SHOP = Enum.AnalyticsEconomyTransactionType.Shop
local TIMED_REWARD = Enum.AnalyticsEconomyTransactionType.TimedReward

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ShopService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Shop_BuySeed = remoteEvent(REMOTE_BUY_SEED),
	Shop_BuySlot = remoteEvent(REMOTE_BUY_SLOT),
	Gift_Claim = remoteEvent(REMOTE_GIFT_CLAIM),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local ShopService = {}

local _initialized = false
local _cacheWindow: number? = nil
local _cacheOffset = 0 -- the season clock offset the cached stock was rolled with (Studio only)
local _cacheStock: Stock = table.freeze({})
local _publishedWindow: number? = nil
local _publishedStock: Stock? = nil
local _day: number? = nil
local _accumulator = 0

local function wholeInRange(value: unknown, low: number, high: number): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end

local function windowAt(t: number): number
	return t // Shop.WindowSeconds
end

local function hasPatch(player: Player): boolean
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	return type(patchIndex) == "number" and patchIndex > 0
end

-- The stock of window w: crop id -> seeds listed. Pure: it reads only ShopSecrets, Content, Balance
-- and w (and, in Studio only, the dev season clock's offset), and walks Content.Crops in array
-- order. A crop is listed only while it is on sale at the window's start.
function ShopService.stockFor(window: number): Stock
	local stock: Stock = {}
	local windowStart = window * Shop.WindowSeconds
	for _, crop in Content.Crops do
		if SeasonService.isOnSaleAt(crop, windowStart) then
			local rng = Random.new(window * Shop.SeedMultiplier + crop.shopSeed + ShopSecrets.SALT)
			if crop.always or rng:NextNumber() < crop.shopChance then
				stock[crop.id] = rng:NextInteger(crop.stockMin, crop.stockMax)
			end
		end
	end
	-- The pity crop (the Atlantic Giant) is listed at least once every PityPeriodWindows windows.
	local pity = Content.CropById[Shop.PityCropId]
	if
		pity
		and SeasonService.isOnSaleAt(pity, windowStart)
		and window % Shop.PityPeriodWindows == ShopSecrets.PITY_OFFSET
	then
		stock[pity.id] = math.max(stock[pity.id] or 0, 1)
	end
	-- When only always-stocked crops rolled (the Patch Pumpkin), the fallback crop is added.
	local onlyAlways = true
	for _, crop in Content.Crops do
		if not crop.always and (stock[crop.id] or 0) > 0 then
			onlyAlways = false
		end
	end
	local fallback = Content.CropById[Shop.FallbackCropId]
	if onlyAlways and fallback and SeasonService.isOnSaleAt(fallback, windowStart) then
		stock[fallback.id] = Shop.FallbackStock
	end
	return stock
end

-- The current window's stock (frozen; cached per window and season clock offset) and the window.
function ShopService.currentStock(): (Stock, number)
	local window = windowAt(os.time())
	local offset = SeasonService.clockOffset()
	if _cacheWindow ~= window or _cacheOffset ~= offset then
		_cacheStock = table.freeze(ShopService.stockFor(window))
		_cacheWindow = window
		_cacheOffset = offset
	end
	return _cacheStock, window
end

local function publishStock(window: number, stock: Stock)
	ReplicatedStorage:SetAttribute(Attr.ShopWindow, window)
	ReplicatedStorage:SetAttribute(Attr.NextRestockAt, (window + 1) * Shop.WindowSeconds)
	for _, crop in Content.Crops do
		ReplicatedStorage:SetAttribute(Attr.StockPrefix .. crop.id, stock[crop.id] or 0)
	end
end

local function announceRestock(stock: Stock)
	local restockIndex = Content.MessageIndex.Restock
	if restockIndex then
		Remotes.Ui_Notify:FireAllClients(restockIndex)
	end
	-- An always-stocked crop is listed in every window, so it never "just came in on the cart"
	-- (Drop 4: an always-stocked fall variety would otherwise repeat RareRestock every window).
	local rarest: number? = nil
	local rarestRarity = Shop.RareToastMinRarity - 1
	for index, crop in Content.Crops do
		if not crop.always and (stock[crop.id] or 0) > 0 and crop.rarity > rarestRarity then
			rarest = index
			rarestRarity = crop.rarity
		end
	end
	local rareIndex = Content.MessageIndex.RareRestock
	if rarest and rareIndex then
		Remotes.Ui_Notify:FireAllClients(rareIndex, rarest)
	end
end

-- Never stuck: a player with fewer than FreeSeedBelowCoins coins, no seeds and nothing planted gets
-- one free FreeSeedCropId seed. Called at join, after a harvest and after a slot purchase.
function ShopService.checkNeverStuck(player: Player)
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or profile.coins >= Shop.FreeSeedBelowCoins then
		return
	end
	local granted = false
	local ok = PlayerData.update(player, function(draft: Profile)
		granted = false
		if draft.coins >= Shop.FreeSeedBelowCoins then
			return
		end
		for _, held in draft.seeds do
			if held > 0 then
				return
			end
		end
		for _, slot in draft.slots do
			if slot.crop ~= "" then
				return
			end
		end
		draft.seeds[Shop.FreeSeedCropId] = 1
		granted = true
	end)
	if ok and granted then
		GardenService.notify(player, "FreeSeed")
		GardenService.publish(player)
	end
end

local function onBuySeed(player: Player, stockIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_BUY_SEED) then
		return
	end
	local cropIndex = wholeInRange(stockIndex, 1, #Content.Crops)
	if cropIndex == nil or not hasPatch(player) or not PlayerData.canWrite(player) then
		return
	end
	local crop = Content.Crops[cropIndex]
	local stock, window = ShopService.currentStock()
	local listed = stock[crop.id] or 0
	local profile = PlayerData.get(player)
	if listed <= 0 or profile == nil or profile.coins < crop.seedPrice then
		return
	end
	local endingCoins = 0
	local firstSeed = false
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		endingCoins = 0
		firstSeed = false
		local sameWindow = draft.shopWindow == window
		local bought = if sameWindow then draft.shopBought[crop.id] or 0 else 0
		if bought >= listed or draft.coins < crop.seedPrice then
			return
		end
		if not sameWindow then
			draft.shopBought = {}
			draft.shopWindow = window
		end
		draft.coins -= crop.seedPrice
		draft.seeds[crop.id] = (draft.seeds[crop.id] or 0) + 1
		draft.shopBought[crop.id] = bought + 1
		if draft.tutorialStep == Steps.Harvested then
			draft.tutorialStep = Steps.Bought
			firstSeed = true
		end
		endingCoins = draft.coins
		applied = true
	end)
	if ok and applied then
		GardenService.publish(player)
		Analytics.coins(player, FLOW_SINK, crop.seedPrice, endingCoins, SHOP, SKU_SEED .. crop.id)
		if firstSeed then
			Analytics.onboarding(player, Analytics.Steps.FirstSeedBought)
		end
	end
end

-- The next slot in order (slot FIRST_BOUGHT_SLOT + slotsBought), bought standing at its prompt.
local function onBuySlot(player: Player)
	if not RateLimiter.allow(player, REMOTE_BUY_SLOT) then
		return
	end
	if not hasPatch(player) or not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or profile.slotsBought >= Balance.Slots.MaxBoughtSlots then
		return
	end
	local boughtBefore = profile.slotsBought
	local target = FIRST_BOUGHT_SLOT + boughtBefore
	local price = Balance.Slots.SlotPrices[target]
	if price == nil or profile.coins < price or not GardenService.isWithinReach(player, target) then
		return
	end
	local endingCoins = 0
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		endingCoins = 0
		if draft.slotsBought ~= boughtBefore or draft.coins < price then
			return
		end
		draft.coins -= price
		draft.slotsBought += 1
		endingCoins = draft.coins
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	GardenService.publish(player) -- unlocks the slot and hides its price sign
	GardenService.notify(player, "SlotUnlocked", target)
	Analytics.coins(player, FLOW_SINK, price, endingCoins, SHOP, SKU_PLOT .. target)
	ShopService.checkNeverStuck(player)
end

-- One tile per UTC day played: the claim and the grant land in one update (BankService.grantGift's
-- pattern), so a gift is never granted twice and never lost.
local function onGiftClaim(player: Player)
	if not RateLimiter.allow(player, REMOTE_GIFT_CLAIM) then
		return
	end
	if not PlayerData.canWrite(player) then
		return
	end
	local today = PlayerData.today()
	local tile = 0
	local giftCoins = 0
	local endingCoins = 0
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		giftCoins = 0
		endingCoins = 0
		local daily = draft.daily
		if today <= daily.lastDay then
			return
		end
		tile = daily.tile % #Content.GiftTiles + 1
		local gift = Content.GiftTiles[tile]
		if gift.coins then
			draft.coins += gift.coins
			giftCoins = gift.coins
		end
		local cropId, seeds = gift.cropId, gift.seeds
		if cropId and seeds then
			draft.seeds[cropId] = (draft.seeds[cropId] or 0) + seeds
		end
		daily.lastDay = today
		daily.tile = tile
		endingCoins = draft.coins
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	GardenService.publish(player) -- GiftReady false, GiftTile
	GardenService.notify(player, "GiftClaimed", tile)
	if giftCoins > 0 then
		Analytics.coins(
			player,
			FLOW_SOURCE,
			giftCoins,
			endingCoins,
			TIMED_REWARD,
			SKU_GIFT_DAY .. tile
		)
	end
end

-- Join, after GardenService.onJoin: the free seed when stuck, then every attribute.
function ShopService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	ShopService.checkNeverStuck(player)
	GardenService.publish(player)
end

-- Leave: ShopService keeps no per-player state (the purchase limits live in the profile); the hook
-- stays in Main's leave order so a later per-player cache has its place.
function ShopService.clear(_player: Player) end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < Shop.StockCheckSeconds then
		return
	end
	_accumulator = 0
	local stock, window = ShopService.currentStock()
	if window ~= _publishedWindow then
		_publishedWindow = window
		_publishedStock = stock
		publishStock(window, stock)
		announceRestock(stock)
	elseif stock ~= _publishedStock then
		_publishedStock = stock -- Studio only: the dev season clock moved the sales; no toast
		publishStock(window, stock)
	end
	local today = PlayerData.today()
	if today ~= _day then
		_day = today
		for _, player in Players:GetPlayers() do
			GardenService.publish(player) -- GiftReady
		end
	end
end

local function checkConfig()
	assert(
		ShopSecrets.SALT % 1 == 0 and ShopSecrets.SALT >= 1 and ShopSecrets.SALT <= MAX_SALT,
		"ShopService: ShopSecrets.SALT must be a whole number in 1..2^30"
	)
	assert(
		ShopSecrets.PITY_OFFSET % 1 == 0
			and ShopSecrets.PITY_OFFSET >= 0
			and ShopSecrets.PITY_OFFSET < Shop.PityPeriodWindows,
		"ShopService: ShopSecrets.PITY_OFFSET must be a whole number in 0..PityPeriodWindows - 1"
	)
	for _, cropId in { Shop.PityCropId, Shop.FallbackCropId, Shop.FreeSeedCropId } do
		assert(Content.CropById[cropId] ~= nil, "ShopService: " .. cropId .. " is not a crop")
	end
	for tile, gift in Content.GiftTiles do
		local cropId = gift.cropId
		assert(
			gift.coins ~= nil
				or (cropId ~= nil and gift.seeds ~= nil and Content.CropById[cropId] ~= nil),
			"ShopService: gift tile " .. tile .. " grants nothing valid"
		)
	end
	assert(
		FIRST_BOUGHT_SLOT + Balance.Slots.MaxBoughtSlots - 1 < Balance.Slots.PassSlot,
		"ShopService: bought slots must come before the pass slot"
	)
	-- A sale opens and closes with a restock window (SeasonCalendar.configProblems checks it too).
	for _, crop in Content.Crops do
		for _, sale in crop.sales or {} do
			assert(
				sale.from % Shop.WindowSeconds == 0 and sale.to % Shop.WindowSeconds == 0,
				"ShopService: "
					.. crop.id
					.. "'s sales windows must lie on Shop.WindowSeconds boundaries"
			)
		end
	end
end

-- Publishes the first window (no announcement), hands GardenService the never-stuck check, and
-- binds the remotes and the boundary check. Main runs it after GardenService.init.
function ShopService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	GardenService.setNeverStuckCheck(ShopService.checkNeverStuck)
	local stock, window = ShopService.currentStock()
	_publishedWindow = window
	_publishedStock = stock
	publishStock(window, stock)
	_day = PlayerData.today()
	Remotes.Shop_BuySeed.OnServerEvent:Connect(onBuySeed)
	Remotes.Shop_BuySlot.OnServerEvent:Connect(onBuySlot)
	Remotes.Gift_Claim.OnServerEvent:Connect(onGiftClaim)
	RunService.Heartbeat:Connect(onHeartbeat)
end

-- Studio only; only Main's DevHooks reaches it. Stock(window?): the listed stock of that window (the
-- current one when omitted) as "w=<w> <id>=<n> ...".
function ShopService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("ShopService.dev is Studio only")
	end
	if op ~= "Stock" then
		return "unknown op"
	end
	local window = if first == nil then windowAt(os.time()) else wholeInRange(first, 0, math.huge)
	if window == nil then
		return "bad arguments"
	end
	local stock = ShopService.stockFor(window)
	local parts = { "w=" .. tostring(window) }
	for _, crop in Content.Crops do
		local listed = stock[crop.id]
		if listed then
			table.insert(parts, crop.id .. "=" .. tostring(listed))
		end
	end
	return table.concat(parts, " ")
end

return table.freeze(ShopService)
