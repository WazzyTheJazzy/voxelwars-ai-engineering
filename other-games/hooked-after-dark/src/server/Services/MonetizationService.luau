--[[
	MonetizationService — game passes, developer products, Premium.

	ProcessReceipt rules (Roblox will re-call it until we return PurchaseGranted):
	  1. If this PurchaseId is already in the player's saved receipts → PurchaseGranted (no double grant).
	  2. Grant the item, record the PurchaseId, SAVE.
	  3. Only return PurchaseGranted if the save succeeded.
	Paid random items: we sell NONE. Robux buys deterministic things (coins, bait that only
	speeds bites, a server-wide luck timer). All odds are shown in the Fish Index.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)

local DataService = require(script.Parent.DataService)
local ShopService = require(script.Parent.ShopService)
local AquariumService = require(script.Parent.AquariumService)
local PowerService = require(script.Parent.PowerService)
local Util = require(script.Parent.Util)

local MonetizationService = {}

local TX = Enum.AnalyticsEconomyTransactionType

---------------------------------------------------------------------------
-- Game passes → player attributes "Pass_<Name>" (read everywhere else)
---------------------------------------------------------------------------
local function refreshPasses(player: Player)
	for name, id in Config.GamePasses do
		if id ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
			end)
			if ok then
				player:SetAttribute("Pass_" .. name, owns)
			end
		end
	end
	DataService.push(player)
end

---------------------------------------------------------------------------
-- Developer product handlers: (player, data) -> ()
---------------------------------------------------------------------------
local function coinPack(key: string)
	return function(player: Player, data: any)
		-- scales with what the player earns so a pack is always worth it
		local info = Config.ProductInfo[key]
		local income = AquariumService.incomePerSecond(player, data)
		local amount = math.floor(math.max(info.min, income * 60 * info.minutes))
		data.coins += amount
		data.lifetimeCoins += amount
		Util.notify(player, "💰 +" .. Formulas.short(amount) .. " coins. Thank you!", "success")
		Util.economy(player, true, amount, data.coins, TX.IAP, key)
	end
end

local handlers: { [string]: (Player, any) -> () } = {
	CoinsSmall = coinPack("CoinsSmall"),
	CoinsMedium = coinPack("CoinsMedium"),
	CoinsLarge = coinPack("CoinsLarge"),
	PowerBoost = function(player, data)
		local amount = PowerService.perSecond(player, data) * 60 * Config.ProductInfo.PowerBoost.minutes
		PowerService.add(player, amount)
		Util.notify(player, "⚡ +" .. Formulas.short(amount) .. " Power!", "success")
	end,
	GoldenBait5 = function(player, data)
		data.goldenBait += 5
		Util.notify(player, "✨ +5 Golden Bait!", "success")
	end,
	LuckBoost = function(player, _data)
		local current = ReplicatedStorage:GetAttribute("LuckBoostUntil") or 0
		ReplicatedStorage:SetAttribute("LuckBoostUntil", math.max(current, os.time()) + Config.LUCK_BOOST_DURATION)
		Util.announce("🍀 " .. player.DisplayName .. " activated a SERVER LUCK BOOST! x1.5 luck for everyone!", Color3.fromRGB(120, 255, 140))
	end,
	BagRescue = function(player, data)
		if not ShopService.restoreBag(player, true) then
			data.goldenBait += 2 -- nothing to rescue (rare race): don't leave them empty-handed
			Util.notify(player, "Nothing to rescue — here are 2 Golden Bait instead.", "info")
		end
	end,
}

local unsaved: { [string]: boolean } = {} -- purchaseIds granted in memory but not yet saved
local productIdToKey: { [number]: string } = {}
for key, id in Config.Products do
	if id ~= 0 then
		productIdToKey[id] = key
	end
end

local function processReceipt(info): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = DataService.get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseId = tostring(info.PurchaseId)
	if data.receipts[purchaseId] then
		-- Already granted. If the save after granting failed earlier, retry it now and only
		-- confirm to Roblox once the grant is safely on disk.
		if unsaved[purchaseId] then
			if not DataService.saveNow(player) then
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
			unsaved[purchaseId] = nil
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local key = productIdToKey[info.ProductId]
	local handler = key and handlers[key]
	if not handler then
		warn("[Monetization] no handler for product", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local ok, err = pcall(handler, player, data)
	if not ok then
		warn("[Monetization] grant failed", err)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	data.receipts[purchaseId] = os.time()
	DataService.push(player)
	Util.custom(player, "Purchase_" .. key, info.CurrencySpent)

	if DataService.saveNow(player) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- Granted in memory + receipt recorded in memory (so a retry never double-grants).
	-- Roblox will retry; we confirm only after a successful save. If the server dies first,
	-- nothing was saved and the next server grants it fresh.
	unsaved[purchaseId] = true
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function MonetizationService.init()
	MarketplaceService.ProcessReceipt = processReceipt

	DataService.onLoaded(function(player)
		refreshPasses(player)
	end)

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		for name, id in Config.GamePasses do
			if id == passId then
				player:SetAttribute("Pass_" .. name, true)
				Util.notify(player, "⭐ " .. Config.PassInfo[name].title .. " unlocked. Thank you!", "success")
			end
		end
		DataService.push(player)
	end)
end

return MonetizationService
