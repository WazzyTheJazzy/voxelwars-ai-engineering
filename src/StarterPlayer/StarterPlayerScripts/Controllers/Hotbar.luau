--!strict
--[[
	Hotbar
	======
	Renders the 9-slot hotbar, health and currency, and sends slot selection
	(1-9 keys, mouse wheel, clicking a slot) to the server. MatchHud mirrors the
	same state (Hotbar.Changed / GetState) and hides this legacy bar in a match.
	Hotbar.Init(false) keeps the state, input and remotes but builds no legacy UI
	(HubHud and MatchHud own the screen).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("UI"))

local player = Players.LocalPlayer
local SLOT_COUNT = Config.Inventory.SlotCount
local SLOT_SIZE = 52

local KEYS: { [Enum.KeyCode]: number } = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
}

local CURRENCIES = {
	{ Name = "Iron" },
	{ Name = "Gold" },
	{ Name = "Diamond" },
	{ Name = "Emerald" },
}

local Hotbar = {}

type SlotData = { Id: string, Count: number }
type SlotUi = {
	Frame: TextButton,
	Stroke: UIStroke,
	Swatch: Frame,
	SwatchCorner: UICorner,
	Count: TextLabel,
}

local slots: { [number]: SlotData? } = {}
local selected = 1
local slotUi: { SlotUi } = {}
local nameLabel: TextLabel
local healthFill: Frame
local healthText: TextLabel
local armorText: TextLabel
local currencyLabels: { [string]: TextLabel } = {}
local holder: Frame
local legacyBuilt = false
local selectRemote = Net.Get("Inventory_SelectSlot")
local changed = Instance.new("BindableEvent")

-- Fires after every slot or selection change; read the state with GetState.
Hotbar.Changed = changed.Event

function Hotbar.GetSelected(): string?
	local s = slots[selected]
	return if s then s.Id else nil
end

-- A copy of the slots (index -> { Id, Count }) and the selected index.
function Hotbar.GetState(): ({ [number]: SlotData }, number)
	local copy: { [number]: SlotData } = {}
	for i, s in slots do
		if s then
			copy[i] = { Id = s.Id, Count = s.Count }
		end
	end
	return copy, selected
end

-- Shows or hides the legacy bar, health, armour and currency (MatchHud replaces them).
function Hotbar.SetLegacyVisible(visible: boolean)
	if holder then
		holder.Visible = visible
	end
end

local function render()
	if not legacyBuilt then
		changed:Fire()
		return
	end
	for i = 1, SLOT_COUNT do
		local ui = slotUi[i]
		local s = slots[i]
		local item = if s then Items[s.Id] else nil
		ui.Frame.BackgroundTransparency = if i == selected then 0.05 else 0.35
		ui.Stroke.Color = if i == selected then Color3.new(1, 1, 1) else Color3.fromRGB(40, 40, 46)
		ui.Stroke.Thickness = if i == selected then 3 else 2
		if item then
			ui.Swatch.Visible = true
			ui.Swatch.BackgroundColor3 = item.Color
			-- Blocks render as squares, tools as tall bars, food as circles.
			if item.Kind == "Block" then
				ui.Swatch.Size = UDim2.fromOffset(28, 28)
				ui.SwatchCorner.CornerRadius = UDim.new(0, 2)
				ui.Swatch.Rotation = 0
			elseif item.Kind == "Food" then
				ui.Swatch.Size = UDim2.fromOffset(24, 24)
				ui.SwatchCorner.CornerRadius = UDim.new(1, 0)
				ui.Swatch.Rotation = 0
			else
				ui.Swatch.Size = UDim2.fromOffset(8, 32)
				ui.SwatchCorner.CornerRadius = UDim.new(0, 2)
				ui.Swatch.Rotation = 45
			end
			ui.Count.Text = if s and s.Count > 1 then tostring(s.Count) else ""
		else
			ui.Swatch.Visible = false
			ui.Count.Text = ""
		end
	end
	changed:Fire()
end

local function flashName()
	if not legacyBuilt then
		return
	end
	local s = slots[selected]
	local item = if s then Items[s.Id] else nil
	nameLabel.Text = if item then item.Name else ""
	nameLabel.TextTransparency = 0
	nameLabel.TextStrokeTransparency = 0.4
	local stamp = os.clock()
	nameLabel:SetAttribute("Stamp", stamp)
	task.delay(1.6, function()
		if nameLabel:GetAttribute("Stamp") == stamp then
			TweenService:Create(
				nameLabel,
				TweenInfo.new(0.4),
				{ TextTransparency = 1, TextStrokeTransparency = 1 }
			):Play()
		end
	end)
end

function Hotbar.Select(i: number)
	if i == selected then
		return
	end
	selected = i
	selectRemote:FireServer(i)
	render()
	flashName()
end

local function updateCurrency()
	for _, c in CURRENCIES do
		local v = player:GetAttribute(c.Name)
		local label = currencyLabels[c.Name]
		if typeof(v) == "number" then
			label.Visible = true
			label.Text = string.format("%s %d", c.Name, v)
		else
			label.Visible = false
		end
	end
	local armor = player:GetAttribute("Armor")
	if typeof(armor) == "number" and armor > 0 then
		armorText.Visible = true
		armorText.Text = string.format("Armor -%d%%", math.floor(armor * 100 + 0.5))
	else
		armorText.Visible = false
	end
end

local function watchHealth(character: Model)
	local found = character:WaitForChild("Humanoid", 5)
	if not found or not found:IsA("Humanoid") then
		return
	end
	local hum: Humanoid = found
	local function update()
		local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		healthFill.Size = UDim2.fromScale(frac, 1)
		healthFill.BackgroundColor3 = if frac > 0.5
			then Color3.fromRGB(220, 50, 50)
			elseif frac > 0.25 then Color3.fromRGB(240, 140, 40)
			else Color3.fromRGB(255, 40, 40)
		healthText.Text = string.format("%d", math.ceil(hum.Health))
	end
	hum.HealthChanged:Connect(update)
	update()
end

local function buildLegacy()
	legacyBuilt = true
	local root = UI.Root()
	local width = SLOT_COUNT * SLOT_SIZE + (SLOT_COUNT - 1) * 4
	holder = UI.Make("Frame", {
		Name = "HotbarHud",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local bar = UI.Make("Frame", {
		Name = "Hotbar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(width, SLOT_SIZE),
		BackgroundTransparency = 1,
		Parent = holder,
	}, {
		UI.Make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	for i = 1, SLOT_COUNT do
		local frame = UI.Make("TextButton", {
			Name = "Slot" .. i,
			LayoutOrder = i,
			Size = UDim2.fromOffset(SLOT_SIZE, SLOT_SIZE),
			BackgroundColor3 = Color3.fromRGB(40, 40, 46),
			BackgroundTransparency = 0.35,
			AutoButtonColor = false,
			Text = "",
			Parent = bar,
		})
		UI.Corner(4).Parent = frame
		local stroke = UI.Stroke(Color3.fromRGB(40, 40, 46), 2)
		stroke.Parent = frame
		local swatchCorner = UI.Corner(2)
		local swatch = UI.Make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			BorderSizePixel = 0,
			Visible = false,
			Parent = frame,
		}, { swatchCorner, UI.Stroke(Color3.new(0, 0, 0), 1, 0.3) })
		local count = UI.Label({
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -3, 1, -1),
			Size = UDim2.fromOffset(30, 16),
			TextXAlignment = Enum.TextXAlignment.Right,
			FontFace = UI.Body,
			TextSize = 14,
			TextStrokeTransparency = 0.2,
			Text = "",
			ZIndex = 3,
			Parent = frame,
		})
		UI.Label({
			Position = UDim2.fromOffset(4, 2),
			Size = UDim2.fromOffset(12, 12),
			FontFace = UI.Body,
			TextSize = 10,
			TextTransparency = 0.5,
			Text = tostring(i),
			Parent = frame,
		})
		frame.Activated:Connect(function()
			Hotbar.Select(i)
		end)
		slotUi[i] = {
			Frame = frame,
			Stroke = stroke,
			Swatch = swatch,
			SwatchCorner = swatchCorner,
			Count = count,
		}
	end

	nameLabel = UI.Label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -SLOT_SIZE - 44),
		Size = UDim2.fromOffset(300, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = UI.Body,
		TextSize = 18,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		Parent = holder,
	})

	-- Health bar (left, above hotbar)
	local health = UI.Make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, -width / 2, 1, -SLOT_SIZE - 18),
		Size = UDim2.fromOffset(width / 2 - 6, 14),
		BackgroundColor3 = Color3.fromRGB(30, 10, 10),
		BackgroundTransparency = 0.2,
		Parent = holder,
	}, { UI.Corner(3), UI.Stroke(Color3.new(0, 0, 0), 2, 0.2) })
	healthFill = UI.Make("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(220, 50, 50),
		BorderSizePixel = 0,
		Parent = health,
	}, { UI.Corner(3) })
	healthText = UI.Label({
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = UI.Body,
		TextSize = 12,
		TextStrokeTransparency = 0.3,
		ZIndex = 2,
		Text = "100",
		Parent = health,
	})
	armorText = UI.Label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, -width / 2, 1, -SLOT_SIZE - 36),
		Size = UDim2.fromOffset(200, 16),
		FontFace = UI.Body,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(190, 190, 210),
		TextStrokeTransparency = 0.4,
		Visible = false,
		Parent = holder,
	})

	-- Currency (right, above hotbar)
	local currency = UI.Make("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, width / 2, 1, -SLOT_SIZE - 18),
		Size = UDim2.fromOffset(width / 2 - 6, 18),
		BackgroundTransparency = 1,
		Parent = holder,
	}, {
		UI.Make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, c in CURRENCIES do
		currencyLabels[c.Name] = UI.Label({
			LayoutOrder = i,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 18),
			FontFace = UI.Body,
			TextSize = 14,
			TextColor3 = Theme.Colors.TextWhite,
			TextStrokeTransparency = 0.3,
			Visible = false,
			Parent = currency,
		})
		player:GetAttributeChangedSignal(c.Name):Connect(updateCurrency)
	end
	player:GetAttributeChangedSignal("Armor"):Connect(updateCurrency)
	updateCurrency()
	if player.Character then
		task.spawn(watchHealth, player.Character)
	end
	player.CharacterAdded:Connect(watchHealth)
end

-- Late fallback: builds the legacy bar once (MatchHud failed to bind).
function Hotbar.EnableLegacy()
	if legacyBuilt then
		return
	end
	buildLegacy()
	render()
end

-- legacyUi builds the old bar, health and currency (fallback when HubHud or
-- MatchHud is missing); otherwise only the state, input and remotes run.
function Hotbar.Init(legacyUi: boolean)
	if legacyUi then
		buildLegacy()
	end

	Net.Get("Inventory_Sync").OnClientEvent:Connect(function(payload: unknown, sel: unknown)
		if type(payload) ~= "table" then
			return
		end
		slots = {}
		for i = 1, SLOT_COUNT do
			local s = (payload :: { any })[i]
			if type(s) == "table" and type(s.Id) == "string" and type(s.Count) == "number" then
				slots[i] = { Id = s.Id, Count = s.Count }
			end
		end
		if type(sel) == "number" then
			selected = sel
		end
		render()
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		local i = KEYS[input.KeyCode]
		if i then
			Hotbar.Select(i)
		end
	end)
	UserInputService.InputChanged:Connect(function(input, processed)
		if processed or input.UserInputType ~= Enum.UserInputType.MouseWheel then
			return
		end
		local step = if input.Position.Z > 0 then -1 else 1
		Hotbar.Select((selected - 1 + step) % SLOT_COUNT + 1)
	end)
	render()
end

return Hotbar
