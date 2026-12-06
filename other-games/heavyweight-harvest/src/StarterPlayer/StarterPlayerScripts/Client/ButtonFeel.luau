--!strict
-- ButtonFeel: hover and press feedback for every button of the five ScreenGuis and their clones
-- (architecture-v2 B9; v1's UIAnimations as one module). The buttons are transparent holders, so a
-- hover lifts the colour of the painted Face or Disc; a press tweens the button's PressScale to
-- Ui.ButtonPressScale and back; every press plays UiTap (pitch jitter in Sfx). It skips anything
-- named RowTemplate or inside one, and any button with the attribute UiSkipAnim = true; a button
-- with UiSkipHover = true (its presenter owns the face colour) keeps the press and UiTap only.
-- It writes only those colours and the UIScale; presenters own Visible, Text and the dimming
-- transparencies.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Sfx = require(script.Parent.Sfx)

local Ui = Balance.Ui

local TEMPLATE_NAME = "RowTemplate" -- the hidden prototypes presenters clone
local SKIP_ATTRIBUTE = "UiSkipAnim"
local SKIP_HOVER_ATTRIBUTE = "UiSkipHover" -- the presenter owns the face colour: press and tap only
local PRESS_SCALE = "PressScale"
local PAINTED = { "Face", "Disc" } -- the child that carries a button's colour

local HOVER_INFO =
	TweenInfo.new(Ui.ButtonHoverSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO =
	TweenInfo.new(Ui.ButtonPressSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ButtonFeel = {}

-- Weak keys: a destroyed clone drops out instead of leaking.
local _wired: { [GuiButton]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function lift(color: Color3): Color3
	return Color3.new(
		math.min(color.R + Ui.ButtonHoverLift, 1),
		math.min(color.G + Ui.ButtonHoverLift, 1),
		math.min(color.B + Ui.ButtonHoverLift, 1)
	)
end

local function insideTemplate(instance: Instance): boolean
	local current: Instance? = instance
	while current and not current:IsA("LayerCollector") do
		if current.Name == TEMPLATE_NAME then
			return true
		end
		current = current.Parent
	end
	return false
end

local function painted(button: GuiButton): GuiObject?
	for _, name in PAINTED do
		local child = button:FindFirstChild(name)
		if child and child:IsA("GuiObject") then
			return child
		end
	end
	return nil
end

local function wire(button: GuiButton)
	if _wired[button] or insideTemplate(button) or button:GetAttribute(SKIP_ATTRIBUTE) == true then
		return
	end
	_wired[button] = true
	local found = button:FindFirstChild(PRESS_SCALE)
	local scale: UIScale
	if found and found:IsA("UIScale") then
		scale = found
	else
		scale = Instance.new("UIScale")
		scale.Name = PRESS_SCALE
		scale.Parent = button
	end
	-- No hover colour where the presenter owns the face colour (UiSkipHover, the satchel tabs): a
	-- colour read on enter would come back over the presenter's on leave. Press and UiTap stay.
	local hover = button:GetAttribute(SKIP_HOVER_ATTRIBUTE) ~= true
	local rest: Color3? = nil -- read on enter
	local function press(target: number)
		TweenService:Create(scale, PRESS_INFO, { Scale = target }):Play()
	end
	button.MouseButton1Down:Connect(function()
		press(Ui.ButtonPressScale)
	end)
	button.MouseButton1Up:Connect(function()
		press(1)
	end)
	button.Activated:Connect(function()
		Sfx.play("UiTap")
	end)
	button.MouseEnter:Connect(function()
		local face = if hover then painted(button) else nil
		if face then
			rest = rest or face.BackgroundColor3
			TweenService:Create(face, HOVER_INFO, { BackgroundColor3 = lift(rest :: Color3) })
				:Play()
		end
	end)
	button.MouseLeave:Connect(function()
		press(1)
		local face = if hover then painted(button) else nil
		local color = rest
		if face and color then
			TweenService:Create(face, HOVER_INFO, { BackgroundColor3 = color }):Play()
		end
		rest = nil
	end)
end

local function wireTree(root: Instance)
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("GuiButton") then
			wire(descendant)
		end
	end
	root.DescendantAdded:Connect(function(descendant: Instance)
		if descendant:IsA("GuiButton") then
			task.defer(wire, descendant) -- clones are renamed from RowTemplate before parenting
		end
	end)
end

function ButtonFeel.init(guis: { ScreenGui })
	for _, gui in guis do
		wireTree(gui)
	end
end

return ButtonFeel
