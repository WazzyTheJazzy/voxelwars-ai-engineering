--!strict
-- ButtonFeel: hover and press feedback for every button of DropGui and its clones (architecture.md
-- A:572-573; the Giant Pumpkin ButtonFeel port, read only from T-Interactive/games/giant-pumpkin/
-- src-mirror/StarterPlayer/StarterPlayerScripts/Client/ButtonFeel.luau). A hover lifts the colour of
-- the button's painted Face or Disc child, or of the glass button itself; a press tweens the
-- button's UIScale "PressScale" to Ui.ButtonPressScale and back; every press plays UiTap (pitch
-- jitter in Sfx). It skips anything named RowTemplate or inside one, any button with the attribute
-- UiSkipAnim = true (the CalibratePad: no sound over the clicks being timed), and TapGui (TapZone is
-- the beat pad, never a button). A button with UiSkipHover = true (its presenter owns the colour)
-- keeps the press and UiTap only. It writes only those colours and the PressScale; presenters own
-- Visible, Text and every other property. The story's buttons get the same feel (run S6): ShowGui's
-- (Dialogue.SkipButton) and TitleGui's (the title, the chapter menu and the Tour Log, clones too).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

local Ui = Balance.Ui

local TEMPLATE_NAME = "RowTemplate" -- the hidden prototypes presenters clone
local SKIP_ATTRIBUTE = "UiSkipAnim"
local SKIP_HOVER_ATTRIBUTE = "UiSkipHover" -- the presenter owns the face colour: press and tap only
local PRESS_SCALE = "PressScale"
local PAINTED = { "Face", "Disc" } -- a child that carries a button's colour, when it has one
local TAP_SOUND = "UiTap"

local HOVER_INFO =
	TweenInfo.new(Ui.ButtonHoverSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO =
	TweenInfo.new(Ui.ButtonPressSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ButtonFeel = {}

-- Weak keys: a destroyed clone drops out instead of leaking.
local _wired: { [GuiButton]: boolean } = setmetatable({}, { __mode = "k" }) :: any
-- The PressScales held down now. A release that lands while its button is hidden (HOLD hides the
-- SettingsPanel under the finger) never reaches that button's MouseButton1Up, so every pointer
-- release springs these back too.
local _pressed: { [UIScale]: boolean } = setmetatable({}, { __mode = "k" }) :: any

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

local function painted(button: GuiButton): GuiObject
	for _, name in PAINTED do
		local child = button:FindFirstChild(name)
		if child and child:IsA("GuiObject") then
			return child
		end
	end
	return button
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
	-- No hover colour where the presenter owns the face colour (UiSkipHover): a colour read on enter
	-- would come back over the presenter's on leave. Press and UiTap stay.
	local hover = button:GetAttribute(SKIP_HOVER_ATTRIBUTE) ~= true
	local rest: Color3? = nil -- read on enter
	local function press(target: number)
		TweenService:Create(scale, PRESS_INFO, { Scale = target }):Play()
	end
	button.MouseButton1Down:Connect(function()
		_pressed[scale] = true
		press(Ui.ButtonPressScale)
	end)
	button.MouseButton1Up:Connect(function()
		_pressed[scale] = nil
		press(1)
	end)
	button.Activated:Connect(function()
		Sfx.play(TAP_SOUND)
	end)
	button.MouseEnter:Connect(function()
		if hover then
			local face = painted(button)
			rest = rest or face.BackgroundColor3
			TweenService:Create(face, HOVER_INFO, { BackgroundColor3 = lift(rest :: Color3) })
				:Play()
		end
	end)
	button.MouseLeave:Connect(function()
		press(1)
		local color = rest
		if hover and color then
			TweenService:Create(painted(button), HOVER_INFO, { BackgroundColor3 = color }):Play()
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

function ButtonFeel.init(context: ClientState.Context)
	local dropGui = context.dropGui
	if dropGui == nil then
		error("ButtonFeel: PlayerGui.DropGui is missing")
	end
	wireTree(dropGui)
	for _, gui in { context.showGui, context.titleGui } do
		if gui then
			wireTree(gui)
		end
	end
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return
		end
		for scale in _pressed do
			TweenService:Create(scale, PRESS_INFO, { Scale = 1 }):Play()
		end
		table.clear(_pressed)
	end)
end

return ButtonFeel
