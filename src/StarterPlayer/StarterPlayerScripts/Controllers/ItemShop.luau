--!strict
--[[
	ItemShop (client)
	=================
	The Bed Wars item shop on StarterGui.ItemShop. The server opens it with Shop_Toggle and a
	catalog; a cost button sends Shop_Purchase with the entry id, and the server checks the price
	and hands over the item. There is no scrim, so the player can still move while shopping.
	With Theme.Polish.Enabled the panel scales in and leaves, dead from the moment it closes: only the look waits.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local Icon3D = if Theme.Voxel3D.Enabled then require(script.Parent:WaitForChild("Icon3D")) else nil

local player = Players.LocalPlayer
local RESOURCES = { "Iron", "Gold", "Diamond", "Emerald" }
local CELL_ICON = { Static = true } -- it runs in a match, so an icon moves only under the pointer
local CELL_PREFIXES = { "ItemCell_" }

local ItemShop = {}

local gui: ScreenGui? = nil
local catalog: { any } = {}
local category: string? = nil
local shopOpen = false
local costButtons: { { Button: Instance, Entry: any } } = {}
local onModal: (boolean) -> () = function(_open: boolean) end

local function balance(currency: string): number
	local value = player:GetAttribute(currency)
	return if type(value) == "number" then value else 0
end

local function renderBalance()
	local panel = gui and gui:FindFirstChild("Panel")
	local bar = panel and panel:FindFirstChild("TitleBar")
	local counts = bar and bar:FindFirstChild("Balance")
	for _, currency in RESOURCES do
		local row = counts and counts:FindFirstChild(currency)
		UIKit.SetText(row and row:FindFirstChild("Count"), balance(currency))
	end
	for _, entry in costButtons do
		local canAfford = balance(entry.Entry.Currency) >= entry.Entry.Cost
		UIKit.SetButtonState(entry.Button, if canAfford then "Normal" else "Short")
	end
end

local function clearClones(frame: Instance)
	if Icon3D then
		Icon3D.ReleaseTree(frame)
	end
	for _, child in frame:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local render: () -> ()

-- On an open or a tab change, never on a refresh.
local function popCells()
	local panel = gui and gui:FindFirstChild("Panel")
	local grid = panel and panel:FindFirstChild("Grid")
	if panel and grid and Theme.Polish.Enabled then
		UIKit.Stagger(panel, UIKit.Cards(grid, CELL_PREFIXES))
	end
end

local function renderTabs(tabs: Instance, template: Instance, categories: { string })
	clearClones(tabs)
	for order, name in categories do
		local tab = template:Clone()
		tab.Name = "Tab_" .. name
		UIKit.SetText(tab:FindFirstChild("Label"), name)
		UIKit.SetButtonState(tab, if name == category then "Normal" else "Owned")
		if tab:IsA("GuiButton") then
			tab.LayoutOrder = order
			tab.Visible = true
			tab.Activated:Connect(function()
				local changed = category ~= name or UIKit.Broken("SameTabMoves")
				category = name
				Sfx.Play("UiTab")
				local panel = gui and gui:FindFirstChild("Panel")
				local grid = panel and panel:FindFirstChild("Grid")
				if changed and grid and grid:IsA("GuiObject") then
					UIKit.GhostCards(
						grid,
						UIKit.Cards(grid, CELL_PREFIXES),
						if Icon3D then Icon3D.ReleaseTree else nil
					)
				end
				render()
				if changed then
					popCells()
				end
			end)
		end
		tab.Parent = tabs
	end
end

local function renderCell(grid: Instance, template: Instance, entry: any, order: number)
	local cell = template:Clone()
	cell.Name = "ItemCell_" .. tostring(entry.Id)
	if cell:IsA("GuiObject") then
		cell.LayoutOrder = order
		cell.Visible = true
	end
	local itemKey = if entry.Item
		then "Item_" .. tostring(entry.Item)
		else Theme.ItemShopIcons[entry.Id] or ""
	local icon = cell:FindFirstChild("Icon")
	local hasIcon = UIKit.SetIcon(icon, itemKey)
	if Icon3D and itemKey ~= "" then
		hasIcon = Icon3D.Mount(icon :: any, itemKey, CELL_ICON) or hasIcon
	end
	local swatch = cell:FindFirstChild("Swatch")
	if swatch and swatch:IsA("GuiObject") then
		swatch.Visible = not hasIcon
		if not hasIcon and typeof(entry.Color) == "Color3" then
			swatch.BackgroundColor3 = entry.Color
		end
	end
	UIKit.SetText(cell:FindFirstChild("ItemName"), entry.Name)
	local amount = cell:FindFirstChild("Amount")
	if amount and amount:IsA("TextLabel") then
		amount.Text = "x" .. tostring(entry.Amount)
		amount.Visible = entry.Amount > 1
	end
	local cost = cell:FindFirstChild("CostButton")
	if cost then
		if entry.Cost == 0 then
			UIKit.SetPrice(cost, Config.Training.Copy.FreePrice, "") -- Training's Upgrades keeper
		else
			UIKit.SetPrice(cost, entry.Cost, "Res_" .. tostring(entry.Currency))
		end
		table.insert(costButtons, { Button = cost, Entry = entry })
		if cost:IsA("GuiButton") then
			cost.Activated:Connect(function()
				Net.Get("Shop_Purchase"):FireServer(entry.Id)
			end)
		end
	end
	cell.Parent = grid
end

render = function()
	local root = gui
	local panel = root and root:FindFirstChild("Panel")
	local templates = root and root:FindFirstChild("Templates")
	local tabs = panel and panel:FindFirstChild("Tabs")
	local grid = panel and panel:FindFirstChild("Grid")
	local tabTemplate = templates and templates:FindFirstChild("TabTemplate")
	local cellTemplate = templates and templates:FindFirstChild("ItemCell")
	if not tabs or not grid or not tabTemplate or not cellTemplate then
		return
	end
	local categories: { string } = {}
	for _, entry in catalog do
		if not table.find(categories, entry.Category) then
			table.insert(categories, entry.Category)
		end
	end
	if not category or not table.find(categories, category) then
		category = categories[1]
	end
	renderTabs(tabs, tabTemplate, categories)
	if category then
		UIKit.SelectTab(tabs, tabs:FindFirstChild("Tab_" .. category))
	end
	clearClones(grid)
	table.clear(costButtons)
	local order = 0
	for _, entry in catalog do
		if entry.Category == category then
			order += 1
			renderCell(grid, cellTemplate, entry, order)
		end
	end
	renderBalance()
end

local function setOpen(open: boolean)
	shopOpen = open
	local root = gui
	if root then
		local panel = root:FindFirstChild("Panel")
		local function gone()
			if not shopOpen then
				root.Enabled = false
				local grid = root:FindFirstChild("Grid", true)
				if Icon3D and grid then
					Icon3D.ReleaseTree(grid)
				end
			end
		end
		if not Theme.Polish.Enabled or not panel or not panel:IsA("GuiObject") then
			root.Enabled = open
			if not open then
				gone()
			end
		elseif open then
			root.Enabled = true
			UIKit.OpenPanel(panel)
		else
			UIKit.ClosePanel(panel, gone)
		end
	end
	onModal(open)
end

-- modalChanged: told when the shop opens or closes. Returns whether the GUI was found.
function ItemShop.Init(modalChanged: (boolean) -> ()): boolean
	onModal = modalChanged
	local playerGui = player:WaitForChild("PlayerGui")
	local found = playerGui:WaitForChild("ItemShop", Config.Meta.UI.BindWaitSeconds)
	if not found or not found:IsA("ScreenGui") then
		warn("[ItemShop] missing PlayerGui.ItemShop")
		return false
	end
	gui = found
	UIKit.BindTree(found)
	UIKit.BindHoverTree(found)
	local panel = found:FindFirstChild("Panel")
	local bar = panel and panel:FindFirstChild("TitleBar")
	local close = bar and bar:FindFirstChild("CloseButton")
	if close and close:IsA("GuiButton") then
		close.Modal = true -- frees the mouse in first person while the shop is open
		close.Activated:Connect(function()
			Sfx.Play("UiClose")
			setOpen(false)
		end)
	end
	Net.Get("Shop_Toggle").OnClientEvent:Connect(function(open: unknown, entries: unknown)
		if open == true and type(entries) == "table" then
			catalog = entries :: { any }
			local fresh = not shopOpen
			setOpen(true)
			render()
			if fresh then
				popCells()
			end
		else
			setOpen(false)
		end
	end)
	for _, currency in RESOURCES do
		player:GetAttributeChangedSignal(currency):Connect(function()
			if shopOpen then
				renderBalance()
			end
		end)
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		local key = input.KeyCode
		if
			not processed
			and shopOpen
			and (key == Enum.KeyCode.Q or key == Enum.KeyCode.Backspace)
		then
			setOpen(false)
		end
	end)
	player.CharacterAdded:Connect(function()
		if shopOpen then
			setOpen(false)
		end
	end)
	return true
end

-- Whether it is open for every purpose, which is not the same as on screen while it leaves. Studio's checks read it.
function ItemShop.IsOpen(): boolean
	return shopOpen
end

function ItemShop._Close()
	setOpen(false)
end

return ItemShop
