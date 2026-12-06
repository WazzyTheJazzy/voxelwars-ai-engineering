--!strict
-- UIAnimations: hover and press feedback for the 9 buttons in ShipHud (ReturnButton, ActionButton,
-- SailUpButton, SailDownButton, RudderLeftButton, RudderCenterButton, RudderRightButton,
-- AnchorButton, LeaveHelmButton). Visual only, safe to delete; HudController owns Visible/Text/wiring.
-- Its four numbers are Balance.Ui's Button* rows (cycle 6, bug #8), with no fallback: if Balance
-- cannot load, only this feedback stops (HudController is a separate script).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local HOVER_LIFT, PRESS_SCALE = Balance.Ui.ButtonHoverLift, Balance.Ui.ButtonPressScale
local HOVER_INFO =
	TweenInfo.new(Balance.Ui.ButtonHoverSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PRESS_INFO =
	TweenInfo.new(Balance.Ui.ButtonPressSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local screenGui = script.Parent
local wired: { [GuiButton]: boolean } = {}

local function wire(button: GuiButton)
	if wired[button] or button:GetAttribute("UiSkipAnim") == true then
		return
	end
	wired[button] = true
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
	local rest = button.BackgroundColor3
	local hover = Color3.new(
		math.min(rest.R + HOVER_LIFT, 1),
		math.min(rest.G + HOVER_LIFT, 1),
		math.min(rest.B + HOVER_LIFT, 1)
	)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = hover }):Play()
	end)
	button.MouseLeave:Connect(function()
		setScale(1)
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = rest }):Play()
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
