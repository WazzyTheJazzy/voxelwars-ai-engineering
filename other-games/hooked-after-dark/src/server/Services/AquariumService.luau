--[[
	AquariumService — each player gets a plot with display tanks. Fish on display earn coins
	every second into the plot's collect pad; step on the pad to collect. Offline earnings are
	added (capped) when the player comes back. Visible to everyone: other players see your
	collection (that's the flex that makes people grind).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FishData = require(Shared.FishData)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Assets = require(Shared.Assets)

local DataService = require(script.Parent.DataService)
local WorldBuilder = require(script.Parent.WorldBuilder)
local QuestService = require(script.Parent.QuestService)
local Util = require(script.Parent.Util)

local AquariumService = {}

local owners: { [number]: Player } = {} -- plot index -> player
local plotOf: { [Player]: any } = {}
local lastCollect: { [Player]: number } = {}

local function slotsFor(player: Player, data: any): number
	return Formulas.aquariumSlots(data.aquarium.upgrades, player:GetAttribute("Pass_BiggerAquarium") == true)
end

function AquariumService.incomePerSecond(player: Player, data: any): number
	local total = 0
	for _, f in data.aquarium.fish do
		total += Formulas.fishIncome(f.id, f.kg, f.n == true, f.m)
	end
	return total * Formulas.moneyMult(data.rebirths, player:GetAttribute("Pass_DoubleMoney") == true)
end

function AquariumService.plotOf(player: Player)
	return plotOf[player]
end

---------------------------------------------------------------------------
-- visuals
---------------------------------------------------------------------------
local function clearSlot(slot)
	for _, c in slot.pedestal:GetChildren() do
		if c:GetAttribute("FishId") or c.Name == "SlotInfo" then
			c:Destroy()
		end
	end
	local info = slot.pedestal:FindFirstChild("InfoAnchor")
	if info then
		info:Destroy()
	end
end

local function rarityLabelText(fish, entry): string
	local rarity = Config.Rarities[fish.tier]
	local m = Formulas.mutation(entry.m)
	return (if m then (m.id:upper() .. " ") else "") .. rarity.name:upper()
end

local function renderPlot(player: Player)
	local plot = plotOf[player]
	local data = DataService.get(player)
	if not plot or not data then
		return
	end
	local unlocked = slotsFor(player, data)
	local bySlot = {}
	for _, f in data.aquarium.fish do
		bySlot[f.s] = f
	end
	local mult = Formulas.moneyMult(data.rebirths, player:GetAttribute("Pass_DoubleMoney") == true)
	for _, slot in plot.slots do
		clearSlot(slot)
		local entry = bySlot[slot.index]
		local anchor = Instance.new("Part")
		anchor.Name = "InfoAnchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = slot.cframe * CFrame.new(0, 9, 0)
		anchor.Parent = slot.pedestal
		local gui = Instance.new("BillboardGui")
		gui.Name = "SlotInfo"
		gui.Size = UDim2.fromOffset(170, 60)
		gui.AlwaysOnTop = false
		gui.MaxDistance = 70
		gui.LightInfluence = 0
		gui.Parent = anchor
		local function line(name: string, y: number, h: number, text: string, color: Color3)
			local l = Instance.new("TextLabel")
			l.Name = name
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromScale(0, y)
			l.Size = UDim2.fromScale(1, h)
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.Text = text
			l.TextColor3 = color
			local st = Instance.new("UIStroke")
			st.Thickness = 2
			st.Parent = l
			l.Parent = gui
			return l
		end
		if slot.index > unlocked then
			line("Locked", 0.3, 0.4, "🔒", Color3.new(1, 1, 1))
		elseif entry then
			local fish = FishData.byId[entry.id]
			if fish then
				local model = Assets.fish(entry.id, 3.6, slot.fishCFrame, entry.m)
				model.Parent = slot.pedestal
				model:AddTag("AquariumFish")
				local rarity = Config.Rarities[fish.tier]
				local m = Formulas.mutation(entry.m)
				local r = line("Rarity", 0, 0.3, rarityLabelText(fish, entry), if m then m.color else rarity.color)
				if rarity.rainbow or (m and m.rainbow) then
					r.TextColor3 = Color3.new(1, 1, 1)
					local grad = Instance.new("UIGradient")
					grad:AddTag("RainbowGradient")
					grad.Parent = r
				end
				line("Name", 0.3, 0.35, fish.name, Color3.new(1, 1, 1))
				line("Income", 0.65, 0.35, "$" .. Formulas.short(Formulas.fishIncome(entry.id, entry.kg, entry.n == true, entry.m) * mult) .. "/s", Color3.fromRGB(120, 255, 120))
			end
		else
			line("Empty", 0.3, 0.4, "empty", Color3.fromRGB(200, 200, 200))
		end
	end
end
AquariumService.render = renderPlot

local function updatePad(player: Player)
	local plot = plotOf[player]
	local data = DataService.get(player)
	if plot and data then
		plot.padLabel.Text = "$" .. Formulas.short(data.pending) .. "\nstep here to collect"
	end
end

---------------------------------------------------------------------------
-- assignment
---------------------------------------------------------------------------
local function assign(player: Player)
	for i, plot in WorldBuilder.Info.plots do
		if not owners[i] then
			owners[i] = player
			plotOf[player] = plot
			plot.sign.Text = player.DisplayName .. "'s Aquarium"
			player:SetAttribute("Plot", i)
			renderPlot(player)
			updatePad(player)
			return plot
		end
	end
	return nil
end

local function release(player: Player)
	local plot = plotOf[player]
	if not plot then
		return
	end
	for i, p in owners do
		if p == player then
			owners[i] = nil
		end
	end
	for _, slot in plot.slots do
		clearSlot(slot)
	end
	plot.sign.Text = "Empty Plot"
	plot.padLabel.Text = "$0"
	plotOf[player] = nil
end

---------------------------------------------------------------------------
-- actions
---------------------------------------------------------------------------
function AquariumService.collect(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local now = os.clock()
	if lastCollect[player] and now - lastCollect[player] < 0.5 then
		return
	end
	lastCollect[player] = now
	local amount = math.floor(data.pending)
	if amount <= 0 then
		return
	end
	data.pending -= amount
	data.coins += amount
	data.stats.collected += 1
	data.lifetimeCoins += amount
	DataService.push(player)
	updatePad(player)
	Remotes.Collected:FireClient(player, amount, false)
	Util.economy(player, true, amount, data.coins, Enum.AnalyticsEconomyTransactionType.Gameplay, "Aquarium")
end

local function onDisplay(player: Player, bagIndex: any)
	if not Util.allow(player, "Display", 0.15) or typeof(bagIndex) ~= "number" or bagIndex % 1 ~= 0 then
		return
	end
	local data = DataService.get(player)
	if not data or not plotOf[player] then
		return
	end
	local fish = data.bag[bagIndex]
	if not fish then
		return
	end
	local used = {}
	for _, f in data.aquarium.fish do
		used[f.s] = true
	end
	local free = nil
	for s = 1, slotsFor(player, data) do
		if not used[s] then
			free = s
			break
		end
	end
	if not free then
		-- full: swap with the weakest displayed fish, if the new one earns more
		local weakestIndex, weakestIncome = nil, math.huge
		for i, f in data.aquarium.fish do
			local inc = Formulas.fishIncome(f.id, f.kg, f.n == true, f.m)
			if inc < weakestIncome then
				weakestIndex, weakestIncome = i, inc
			end
		end
		if not weakestIndex or Formulas.fishIncome(fish.id, fish.kg, fish.n == true, fish.m) <= weakestIncome then
			Util.notify(player, "Your aquarium is full of better fish! Upgrade it for more slots.", "error")
			return
		end
		local old = data.aquarium.fish[weakestIndex]
		data.aquarium.fish[weakestIndex] = { s = old.s, id = fish.id, kg = fish.kg, n = fish.n, m = fish.m }
		data.bag[bagIndex] = { id = old.id, kg = old.kg, n = old.n, m = old.m }
		QuestService.progress(player, "display", 1)
		DataService.push(player)
		renderPlot(player)
		return
	end
	table.remove(data.bag, bagIndex)
	table.insert(data.aquarium.fish, { s = free, id = fish.id, kg = fish.kg, n = fish.n, m = fish.m })
	QuestService.progress(player, "display", 1)
	DataService.push(player)
	renderPlot(player)
	Util.custom(player, "Display")
end

local function onUndisplay(player: Player, slot: any)
	if not Util.allow(player, "Undisplay", 0.15) or typeof(slot) ~= "number" then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local capacity = Formulas.capacity(data.bagLevel, player:GetAttribute("Pass_BiggerBag") == true)
	if #data.bag >= capacity then
		Util.notify(player, "Your bag is full — sell some fish first.", "error")
		return
	end
	for i, f in data.aquarium.fish do
		if f.s == slot then
			table.remove(data.aquarium.fish, i)
			table.insert(data.bag, { id = f.id, kg = f.kg, n = f.n, m = f.m })
			DataService.push(player)
			renderPlot(player)
			return
		end
	end
end

local function onBuyAquarium(player: Player)
	if not Util.allow(player, "BuyAquarium", 0.3) then
		return
	end
	local data = DataService.get(player)
	if not data then
		return
	end
	local price = Config.AQUARIUM_SLOT_PRICES[data.aquarium.upgrades + 1]
	if not price or Config.AQUARIUM_BASE_SLOTS + (data.aquarium.upgrades + 1) * 2 > Config.AQUARIUM_MAX_SLOTS then
		Util.notify(player, "Your aquarium is fully upgraded!")
		return
	end
	if data.coins < price then
		Util.notify(player, "Not enough coins (need " .. Formulas.short(price) .. ").", "error")
		return
	end
	data.coins -= price
	data.aquarium.upgrades += 1
	DataService.push(player)
	renderPlot(player)
	Util.notify(player, "🐠 Aquarium upgraded: +2 slots!", "success")
	Util.economy(player, false, price, data.coins, Enum.AnalyticsEconomyTransactionType.Shop, "AquariumSlots")
end

---------------------------------------------------------------------------
function AquariumService.tick(dt: number)
	local now = os.time()
	for player, plot in plotOf do
		local data = DataService.get(player)
		if data and plot then
			data.pending += AquariumService.incomePerSecond(player, data) * dt
			data.lastSeen = now
			updatePad(player)
		end
	end
end

function AquariumService.init()
	Remotes.Display.OnServerEvent:Connect(onDisplay)
	Remotes.Undisplay.OnServerEvent:Connect(onUndisplay)
	Remotes.BuyAquarium.OnServerEvent:Connect(onBuyAquarium)

	DataService.onLoaded(function(player)
		local data = DataService.get(player)
		if not data then
			return
		end
		-- offline earnings
		if data.lastSeen > 0 then
			local away = math.clamp(os.time() - data.lastSeen, 0, Config.OFFLINE_CAP_SECONDS)
			local earned = math.floor(AquariumService.incomePerSecond(player, data) * away * Config.OFFLINE_RATE)
			if earned > 0 then
				data.pending += earned
				task.delay(2, function()
					if player.Parent then
						Remotes.Collected:FireClient(player, earned, true)
					end
				end)
			end
		end
		data.lastSeen = os.time()
		if not assign(player) then
			Util.notify(player, "All aquarium plots are taken in this server.", "error")
		end
		DataService.push(player)
	end)

	for _, plot in WorldBuilder.Info.plots do
		plot.pad.Touched:Connect(function(hit)
			local character = hit:FindFirstAncestorOfClass("Model")
			local player = character and Players:GetPlayerFromCharacter(character)
			if player and plotOf[player] == plot then
				AquariumService.collect(player)
			end
		end)
	end

	Players.PlayerRemoving:Connect(function(player)
		release(player)
		lastCollect[player] = nil
	end)

	-- re-render when passes change slot counts
	Players.PlayerAdded:Connect(function(player)
		player:GetAttributeChangedSignal("Pass_BiggerAquarium"):Connect(function()
			renderPlot(player)
		end)
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			AquariumService.tick(1)
		end
	end)
end

return AquariumService
