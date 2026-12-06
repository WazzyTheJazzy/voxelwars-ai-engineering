--[[
	DevTools (client) — Studio only:
	  • DEV button (bottom-left): +1000 coins, skip to night/day, Lurker strike, fill bag, reset save
	  • Error bar: any client OR server script error pops up on screen with its stack trace,
	    so a broken game never fails silently while you test.
]]

local RunService = game:GetService("RunService")
local ScriptContext = game:GetService("ScriptContext")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))
local UI = require(script.Parent.UI)

local DevTools = {}
DevTools.toggleLog = function() end
DevTools.addError = function(_source: string, _message: string, _trace: string?) end

if not RunService:IsStudio() then
	return DevTools
end

local new, button, label, corner = UI.new, UI.button, UI.label, UI.corner

---------------------------------------------------------------------------
-- command panel
---------------------------------------------------------------------------
local devPanel = new("Frame", {
	Name = "DevPanel",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 96, 1, -12),
	Size = UDim2.fromOffset(180, 504),
	BackgroundColor3 = Color3.fromRGB(30, 30, 30),
	BackgroundTransparency = 0.1,
	Visible = false,
	Parent = UI.hud,
}, { corner(10), new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
UI.scaled(devPanel)

local COMMANDS = {
	{ "coins", "+1,000 coins" },
	{ "power", "Power → next zone" },
	{ "rainbow", "Give a Rainbow fish" },
	{ "jump", "Jump → next ledge" },
	{ "raid", "Start a Lurker Raid" },
	{ "collect", "+1,000 on my pad" },
	{ "night", "Skip to night" },
	{ "day", "Skip to day" },
	{ "lurker", "Lurker strike here" },
	{ "fillbag", "Fill bag" },
	{ "frenzy", "Light all beacons" },
	{ "reset", "Reset my save" },
}
for i, c in COMMANDS do
	button({ Name = "Dev_" .. c[1], Size = UDim2.new(1, 0, 0, 36), LayoutOrder = i, BackgroundColor3 = Color3.fromRGB(70, 70, 80), Text = c[2], Parent = devPanel }, function()
		Remotes.DevCommand:FireServer(c[1])
	end)
end

UI.scaled(button({
	Name = "DevButton",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -12),
	Size = UDim2.fromOffset(78, 40),
	BackgroundColor3 = Color3.fromRGB(60, 60, 60),
	Text = "DEV",
	Parent = UI.hud,
}, function()
	devPanel.Visible = not devPanel.Visible
end))

---------------------------------------------------------------------------
-- error console
---------------------------------------------------------------------------
local errors = {}
local errorBar = UI.scaled(button({
	Name = "ErrorBar",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 10, 0, 8),
	Size = UDim2.fromOffset(260, 34),
	BackgroundColor3 = Color3.fromRGB(200, 40, 40),
	Text = "",
	Visible = false,
	Parent = UI.fx,
}, function()
	DevTools.toggleLog()
end))

local logFrame = new("ScrollingFrame", {
	Name = "ErrorLog",
	Position = UDim2.new(0, 10, 0, 48),
	Size = UDim2.new(0.6, 0, 0.6, 0),
	BackgroundColor3 = Color3.fromRGB(20, 0, 0),
	BackgroundTransparency = 0.1,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
	Visible = false,
	Parent = UI.fx,
}, { new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

function DevTools.toggleLog()
	logFrame.Visible = not logFrame.Visible
end

local function addError(source: string, message: string, trace: string?)
	table.insert(errors, { source = source, message = message })
	errorBar.Text = "⚠ " .. #errors .. " script error" .. (if #errors == 1 then "" else "s") .. " (click)"
	errorBar.Visible = true
	label({
		Size = UDim2.new(1, -12, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextScaled = false,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(255, 200, 200),
		Font = Enum.Font.Code,
		Text = "[" .. source .. "] " .. message .. "\n" .. string.sub(trace or "", 1, 600),
		LayoutOrder = #errors,
		Parent = logFrame,
	})
end
DevTools.addError = addError

ScriptContext.Error:Connect(function(message, trace)
	addError("client", message, trace)
end)
Remotes.DevLog.OnClientEvent:Connect(function(source: string, message: string, trace: string?)
	addError(source, message, trace)
end)

return DevTools
