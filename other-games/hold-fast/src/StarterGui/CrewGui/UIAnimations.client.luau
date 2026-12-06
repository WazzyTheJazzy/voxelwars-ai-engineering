--!strict
-- UIAnimations: hover and press feedback for CrewGui's buttons (CloseButton, GoButton, StayButton
-- and every friend tile CrewController clones from FriendTemplate). Visual only, safe to delete;
-- CrewController owns Enabled, Visible, Interactable, every Text and the tile clones, and this
-- script writes none of them. It tweens only a button's BackgroundColor3, its UIStroke colour and
-- its own UIScale. Its four tween numbers are Balance.Ui's Button* rows, like ShipHud's and
-- ShipwrightGui's copies (cycle 6, bug #8).
-- Friend tiles are destroyed and re-cloned on every new list, so `wired` is weak-keyed
-- (setmetatable __mode "k") and its values are plain colours that never point back at the
-- button: a destroyed tile drops out of it instead of leaking.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local HOVER_LIFT, PRESS_SCALE = Balance.Ui.ButtonHoverLift, Balance.Ui.ButtonPressScale
local HOVER_INFO =
	TweenInfo.new(Balance.Ui.ButtonHoverSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO =
	TweenInfo.new(Balance.Ui.ButtonPressSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- The hidden prototype CrewController clones: it is never wired itself, its clones are.
local TEMPLATE_NAME = "FriendTemplate"
-- A button hidden while hovered or pressed gets no MouseLeave, so when the panel closes every
-- wired button is snapped back to rest this long after the last hover tween would have ended.
local RESTORE_SLACK_SECONDS = 0.05
local foundGui = script:FindFirstAncestorOfClass("ScreenGui")
assert(foundGui, "UIAnimations must sit inside the CrewGui ScreenGui")
local screenGui: ScreenGui = foundGui

type Rest = { fill: Color3, stroke: Color3? }
local wired = setmetatable({}, { __mode = "k" }) :: { [GuiButton]: Rest }

local function lift(c: Color3): Color3
	return Color3.new(
		math.min(c.R + HOVER_LIFT, 1),
		math.min(c.G + HOVER_LIFT, 1),
		math.min(c.B + HOVER_LIFT, 1)
	)
end

local function restore(button: GuiButton, rest: Rest)
	local uiScale = button:FindFirstChild("PressScale")
	if uiScale and uiScale:IsA("UIScale") then
		uiScale.Scale = 1
	end
	button.BackgroundColor3 = rest.fill
	local stroke = button:FindFirstChildOfClass("UIStroke")
	local restStroke = rest.stroke
	if stroke and restStroke then
		stroke.Color = restStroke
	end
end

local function wire(button: GuiButton)
	if
		wired[button] ~= nil
		or button.Name == TEMPLATE_NAME
		or button:GetAttribute("UiSkipAnim") == true
	then
		return
	end
	local stroke = button:FindFirstChildOfClass("UIStroke")
	local restStroke = if stroke then stroke.Color else nil
	local rest: Rest = { fill = button.BackgroundColor3, stroke = restStroke }
	wired[button] = rest
	local uiScale: UIScale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	if uiScale.Parent ~= button then
		uiScale.Name = "PressScale"
		uiScale.Parent = button
	end
	local function setScale(s: number)
		TweenService:Create(uiScale, PRESS_INFO, { Scale = s }):Play()
	end
	button.MouseButton1Down:Connect(function()
		setScale(PRESS_SCALE)
	end)
	button.MouseButton1Up:Connect(function()
		setScale(1)
	end)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = lift(rest.fill) }):Play()
		if stroke and restStroke then
			TweenService:Create(stroke, HOVER_INFO, { Color = lift(restStroke) }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		setScale(1)
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = rest.fill }):Play()
		if stroke and restStroke then
			TweenService:Create(stroke, HOVER_INFO, { Color = restStroke }):Play()
		end
	end)
end

for _, inst in ipairs(screenGui:GetDescendants()) do
	if inst:IsA("GuiButton") then
		wire(inst)
	end
end
screenGui.DescendantAdded:Connect(function(inst)
	if inst:IsA("GuiButton") then
		task.defer(wire, inst)
	end
end)
screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if screenGui.Enabled then
		return
	end
	task.delay(HOVER_INFO.Time + RESTORE_SLACK_SECONDS, function()
		for button, rest in wired do
			restore(button, rest)
		end
	end)
end)
