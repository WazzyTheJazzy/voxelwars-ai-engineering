--!strict
--[[
	UI
	==
	Tiny helpers for building GUI in code, plus the shared ScreenGui root.
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))

local MAX_ATTRIBUTE = Theme.Text.FitMaxAttribute
local POLISH = Theme.Polish.Enabled
local FIT_SLACK = 1.5 -- px; a scaled size rounds, and that is not a resize

local UI = {}

UI.Title = Theme.Fonts.Title.Face
UI.Body = Theme.Fonts.Body.Face
UI.Panel = Theme.Colors.BodyDark
-- Every face the HUDs draw with; preloaded at start so no frame shows the thin fallback font.
UI.PreloadFaces = { UI.Title, UI.Body }

-- Loads the font faces before the HUD shows text; a failed load is harmless.
function UI.PreloadFonts()
	local labels = {}
	for _, face in UI.PreloadFaces do
		local label = Instance.new("TextLabel")
		label.FontFace = face
		label.Text = "Ag"
		table.insert(labels, label)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, labels)
	for _, label in labels do
		label:Destroy()
	end
end

local fitLimits: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local fitSeen: { [Instance]: Vector2 } = setmetatable({}, { __mode = "k" }) :: any

-- What every UIScale from here to its ScreenGui multiplies to. A motion's scale is not a new size for what is inside it.
function UI.ScaleAbove(gui: Instance): number
	local total = 1
	local node: Instance? = gui
	while node and not node:IsA("LayerCollector") do
		local scale = node:FindFirstChildOfClass("UIScale")
		if scale then
			total *= scale.Scale
		end
		node = node.Parent
	end
	return total
end

-- The largest size that fits the label's box, from Theme's floor up to its FitTextMax attribute,
-- or else the TextSize it was saved with.
local function fitNow(label: TextLabel | TextButton, onlyIfResized: boolean?)
	local bounds = label.AbsoluteSize
	if bounds.X <= 0 or bounds.Y <= 0 then
		return
	end
	if POLISH then
		-- Fits the size it has at rest, so text neither shrinks twice nor steps while a panel or card scales.
		local scale = UI.ScaleAbove(label)
		if scale > 0 then
			bounds /= scale
		end
		local seen = fitSeen[label]
		if
			onlyIfResized
			and seen
			and math.abs(seen.X - bounds.X) <= FIT_SLACK
			and math.abs(seen.Y - bounds.Y) <= FIT_SLACK
		then
			return
		end
		fitSeen[label] = bounds
	end
	local cap = label:GetAttribute(MAX_ATTRIBUTE)
	local limit = if type(cap) == "number" then cap else fitLimits[label] or label.TextSize
	local frame = Vector2.new(if label.TextWrapped then bounds.X else math.huge, math.huge)
	local low: number = Theme.Text.MinSize
	local high = math.max(low, math.floor(limit))
	while low < high do
		local size = math.ceil((low + high) / 2)
		local ok, text = pcall(function()
			return TextService:GetTextSize(label.Text, size, label.Font, frame)
		end)
		if ok and text.X <= bounds.X and text.Y <= bounds.Y then
			low = size
		else
			high = size - 1
		end
	end
	label.TextSize = low
end

-- Keeps a label that is not TextScaled fitted as it resizes or changes text.
-- Not an attribute: Clone copies attributes but not the connections they stand for.
function UI.FitText(label: TextLabel | TextButton)
	if label.TextScaled or fitLimits[label] then
		return
	end
	fitLimits[label] = label.TextSize
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		fitNow(label, true)
	end)
	label:GetPropertyChangedSignal("Text"):Connect(function()
		fitNow(label)
	end)
	label:GetAttributeChangedSignal(MAX_ATTRIBUTE):Connect(function()
		fitNow(label)
	end)
	fitNow(label)
end

-- Every label in a Theme font under `root`, now and as cards are cloned in later.
function UI.FitTree(root: Instance)
	local function visit(inst: Instance)
		if inst:IsA("TextLabel") or inst:IsA("TextButton") then
			local family = inst.FontFace.Family
			if family == UI.Title.Family or family == UI.Body.Family then
				UI.FitText(inst)
			end
		end
	end
	for _, inst in root:GetDescendants() do
		visit(inst)
	end
	root.DescendantAdded:Connect(function(inst)
		task.defer(function()
			if inst:IsDescendantOf(root) then
				visit(inst)
			end
		end)
	end)
end

function UI.Make(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)
	if props then
		for k, v in props do
			if k ~= "Parent" then
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function UI.Corner(radius: number?): UICorner
	return UI.Make("UICorner", { CornerRadius = UDim.new(0, radius or 6) })
end

function UI.Stroke(color: Color3?, thickness: number?, transparency: number?): UIStroke
	return UI.Make("UIStroke", {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function UI.Padding(px: number): UIPadding
	local u = UDim.new(0, px)
	return UI.Make(
		"UIPadding",
		{ PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u }
	)
end

function UI.Label(props: { [string]: any }): TextLabel
	local defaults = {
		BackgroundTransparency = 1,
		TextColor3 = Color3.new(1, 1, 1),
		FontFace = UI.Body,
		TextSize = 16,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do
		defaults[k] = v
	end
	return UI.Make("TextLabel", defaults)
end

function UI.Button(props: { [string]: any }): TextButton
	local defaults = {
		AutoButtonColor = true,
		BackgroundColor3 = Color3.fromRGB(60, 160, 70),
		TextColor3 = Color3.new(1, 1, 1),
		FontFace = UI.Body,
		TextSize = 18,
	}
	for k, v in props do
		defaults[k] = v
	end
	local b = UI.Make("TextButton", defaults)
	UI.Corner(4).Parent = b
	UI.Stroke(Color3.new(0, 0, 0), 2, 0.2).Parent = b
	return b
end

local root: ScreenGui? = nil
function UI.Root(): ScreenGui
	if root then
		return root
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "VoxelWarsHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	root = gui
	return gui
end

return UI
