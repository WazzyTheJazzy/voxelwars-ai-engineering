--[[
	ShopService — selling, rods, bag upgrades, rebirth, daily rewards, bag rescue.
	Every handler re-checks everything on the server: prices come from Config, never the client.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)
local FishingService = require(script.Parent.FishingService)
local WorldBuilder = require(script.Parent.WorldBuilder)
local Util = require(script.Parent.Util)
local QuestService = require(script.Parent.QuestService)

local ShopService = {}

local TX = Enum.AnalyticsEconomyTransactionType

local function hasPass(player: Player, name: string): boolean
	return player:GetAttribute("Pass_" .. name) == true
end

---------------------------------------------------------------------------
-- Sell
---------------------------------------------------------------------------
function ShopService.sellAll(player: Player)
	if not Util.allow(player, "Sell", 0.25) then
		return
	end
	local data = DataService.get(player)
	local root = Util.getRoot(player)
	if not data or not root then
		return
	end
	if (root.Position - WorldBuilder.Info.sellPosition).Magnitude > Config.SELL_RANGE then
		Util.notify(player, "Walk to the 💰 Fish Market to sell.")
		return
	end
	if #data.bag == 0 then
		Util.notify(player, "Your bag is empty — go catch something!")
		return
	end
	local mult = Formulas.moneyMult(data.rebirths, hasPass(player, "DoubleMoney"))
	local total = 0
	for _, fish in data.bag do
		total += Formulas.sellValue(fish.id, fish.kg, fish.n == true, mult, fish.m)
	end
	local count = #data.bag
	data.bag = {}
	data.coins += total
	data.lifetimeCoins += total
	data.stats.sold += count
	Util.funnel(player, data, 4)
	QuestService.progress(player, "sellCoins", total)
	DataService.push(player)
	Remotes.Sold:FireClient(player, total, count)
	Util.economy(player, true, total, data.coins, TX.Gameplay, "SellFish")
end

---------------------------------------------------------------------------
-- Rods & bags
---------------------------------------------------------------------------
local function onBuyRod(player: Player, rodIndex: any)
	if not Util.allow(player, "BuyRod", 0.3) then
		return
	end
	if typeof(rodIndex) ~= "number" or rodIndex % 1 ~= 0 then
		return
	end
	local rod = Config.Rods[rodIndex]
	local data = DataService.get(player)
	if not rod or not data then
		return
	end

	if table.find(data.ownedRods, rodIndex) then
		data.rod = rodIndex -- already owned: just equip
		DataService.push(player)
		FishingService.updateRodLook(player)
		return
	end
	if data.coins < rod.price then
		Util.notify(player, "Not enough coins for the " .. rod.name .. " (" .. Formulas.short(rod.price) .. ").", "error")
		return
	end
	data.coins -= rod.price
	table.insert(data.ownedRods, rodIndex)
	data.rod = rodIndex
	Util.funnel(player, data, 5)
	DataService.push(player)
	FishingService.updateRodLook(player)
	Util.notify(player, "🎣 " .. rod.name .. "! Power gain is now x" .. rod.powerMult, "success")
	Util.economy(player, false, rod.price, data.coins, TX.Shop, "Rod_" .. rodIndex)
end

local function onBuyBag(player: Player)
	if not Util.allow(player, "BuyBag", 0.3) then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local nextBag = Config.Bags[data.bagLevel + 1]
	if not nextBag then
		Util.notify(player, "Your bag is already maxed out!")
		return
	end
	if data.coins < nextBag.price then
		Util.notify(player, "Not enough coins for a bigger bag.", "error")
		return
	end
	data.coins -= nextBag.price
	data.bagLevel += 1
	Util.funnel(player, data, 5)
	DataService.push(player)
	Util.notify(player, "🎒 Bag upgraded to " .. nextBag.capacity .. " slots!", "success")
	Util.economy(player, false, nextBag.price, data.coins, TX.Shop, "Bag_" .. data.bagLevel)
end

---------------------------------------------------------------------------
-- Rebirth ("Tall Tale")
---------------------------------------------------------------------------
local function onRebirth(player: Player)
	if not Util.allow(player, "Rebirth", 1) then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local need = Formulas.rebirthPower(data.rebirths)
	if data.power < need then
		Util.notify(player, "You need " .. Formulas.short(need) .. " Power to Rebirth.", "error")
		return
	end
	FishingService.cancel(player)
	Util.economy(player, false, data.coins, 0, TX.Gameplay, "Rebirth")
	data.coins = 0
	data.power = 0
	data.rod = 1
	data.ownedRods = { 1 }
	data.bagLevel = 1
	data.rebirths += 1
	DataService.push(player)
	FishingService.updateRodLook(player)
	Util.announce(string.format("🌈 %s REBIRTHED! (x%d Power, +%d%% money forever)", player.DisplayName, 1 + data.rebirths, math.floor(data.rebirths * Config.REBIRTH_INCOME_BONUS * 100 + 0.5)), Color3.fromRGB(255, 220, 120))
	if data.rebirths == 1 then
		Util.notify(player, "🤖 Free Auto-Reel unlocked! Toggle it with the AUTO button.", "success")
	end
	Util.custom(player, "Rebirth", data.rebirths)
end

---------------------------------------------------------------------------
-- Daily reward
---------------------------------------------------------------------------
local function onClaimDaily(player: Player)
	if not Util.allow(player, "Daily", 1) then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local today = Formulas.today()
	local daily = data.daily
	if daily.last == today then
		Util.notify(player, "Already claimed today — come back tomorrow!")
		return
	end
	local streak
	if daily.last == today - 1 then
		streak = (daily.streak % #Config.DailyRewards) + 1
	else
		streak = math.max(1, daily.streak - 1) -- missed a day: step back one tier, don't reset
	end
	daily.last = today
	daily.streak = streak

	local reward = Config.DailyRewards[streak]
	local coins = reward.coins or 0
	local power = reward.power or 0
	local bait = reward.bait or 0
	if hasPass(player, "VIP") then
		bait += Config.VIP_DAILY_BAIT
	end
	if player.MembershipType == Enum.MembershipType.Premium then
		bait += Config.PREMIUM_DAILY_BAIT
	end
	data.coins += coins
	data.lifetimeCoins += coins
	data.goldenBait += bait
	data.power += power
	DataService.push(player)

	local parts = {}
	if coins > 0 then
		table.insert(parts, Formulas.short(coins) .. " coins")
	end
	if bait > 0 then
		table.insert(parts, bait .. " Golden Bait")
	end
	if power > 0 then
		table.insert(parts, Formulas.comma(power) .. " Power")
	end
	Util.notify(player, "🎁 Day " .. streak .. " reward: " .. table.concat(parts, " + "), "success")
	if coins > 0 then
		Util.economy(player, true, coins, data.coins, TX.TimedReward, "Daily_" .. streak)
	end
end

---------------------------------------------------------------------------
-- Bag rescue (after the Lurker eats your bag)
---------------------------------------------------------------------------
-- Returns true if a bag was restored. `paid` = called from a Robux purchase.
function ShopService.restoreBag(player: Player, paid: boolean): boolean
	local data = DataService.get(player)
	if not data or #data.lostBag == 0 then
		return false
	end
	if not paid then
		if os.time() - data.lostAt > Config.RESCUE_WINDOW then
			Util.notify(player, "Too late — the Lurker has digested it.", "error")
			return false
		end
		if data.freeRescueDay == Formulas.today() then
			return false
		end
		data.freeRescueDay = Formulas.today()
	end
	local capacity = Formulas.capacity(data.bagLevel, hasPass(player, "BiggerBag"))
	for _, fish in data.lostBag do
		if #data.bag >= capacity then
			break
		end
		table.insert(data.bag, fish)
	end
	data.lostBag = {}
	data.lostAt = 0
	DataService.push(player)
	Util.notify(player, "🎣 You pried your bag out of the Lurker's jaws!", "success")
	return true
end

---------------------------------------------------------------------------
function ShopService.init()
	Remotes.Sell.OnServerEvent:Connect(ShopService.sellAll)
	Remotes.BuyRod.OnServerEvent:Connect(onBuyRod)
	Remotes.BuyBag.OnServerEvent:Connect(onBuyBag)
	Remotes.Rebirth.OnServerEvent:Connect(onRebirth)
	Remotes.ClaimDaily.OnServerEvent:Connect(onClaimDaily)
	Remotes.Rescue.OnServerEvent:Connect(function(player)
		if Util.allow(player, "Rescue", 1) then
			ShopService.restoreBag(player, false)
		end
	end)

	local sellPrompt = WorldBuilder.Info.sellPrompt
	if sellPrompt then
		sellPrompt.Triggered:Connect(ShopService.sellAll)
	end
	local shopPrompt = WorldBuilder.Info.shopPrompt
	if shopPrompt then
		shopPrompt.Triggered:Connect(function(player)
			Remotes.OpenPanel:FireClient(player, "Shop")
		end)
	end

	Players.PlayerMembershipChanged:Connect(function(player)
		DataService.push(player)
	end)
end

return ShopService
