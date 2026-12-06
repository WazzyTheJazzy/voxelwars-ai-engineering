--!strict
-- UIAnimations: hover and press feedback for ShipwrightGui's buttons (the 4 SlotTabs slot
-- buttons, CloseButton, and every cloned Options tile). Visual only, safe to delete;
-- ShipwrightController owns Enabled, the tile clones, wiring and the Selected attribute
-- value -- it writes no visual property. Its four tween numbers are Balance.Ui's Button*
-- rows, like ShipHud's copy (cycle 6, bug #8).
-- Tiles are destroyed and re-cloned on every tab switch, so `wired` is weak-keyed
-- (setmetatable __mode "k") rather than holding a strong reference to a dead button.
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

-- The selected-tab look: amber fill/stroke with dark text, over the tab's own Edit-time
-- (unselected) fill/stroke/text. ShipwrightController sets only the boolean attribute;
-- this script is the one writer of every visual property below.
local SELECTED_FILL = Color3.fromRGB(255, 180, 59) -- #FFB43B
local SELECTED_STROKE = Color3.fromRGB(224, 165, 38) -- #E0A526
local SELECTED_TEXT = Color3.fromRGB(35, 38, 42) -- #23262A

local wired = setmetatable({}, { __mode = "k" }) :: { [GuiButton]: boolean }

local function hoverColor(c: Color3): Color3
	return Color3.new(
		math.min(c.R + HOVER_LIFT, 1),
		math.min(c.G + HOVER_LIFT, 1),
		math.min(c.B + HOVER_LIFT, 1)
	)
end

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

	local stroke = button:FindFirstChildOfClass("UIStroke")
	local rest, restStroke, restText =
		button.BackgroundColor3, if stroke then stroke.Color else nil, button.TextColor3

	if button:GetAttribute("Selected") ~= nil then
		-- A SlotTabs button: capture its Edit-time unselected look once, then react to
		-- every Selected flip for the rest of this button's life.
		local unselectedFill, unselectedStroke, unselectedText = rest, restStroke, restText
		local function refresh()
			local isSelected = button:GetAttribute("Selected") == true
			if isSelected then
				rest, restStroke, restText = SELECTED_FILL, SELECTED_STROKE, SELECTED_TEXT
			else
				rest, restStroke, restText = unselectedFill, unselectedStroke, unselectedText
			end
			button.BackgroundColor3 = rest
			if stroke and restStroke then
				stroke.Color = restStroke
			end
			button.TextColor3 = restText
			button.TextStrokeTransparency = if isSelected then 1 else 0.6
		end
		button:GetAttributeChangedSignal("Selected"):Connect(refresh)
		refresh()
	end

	button.MouseButton1Down:Connect(function()
		setScale(PRESS_SCALE)
	end)
	button.MouseButton1Up:Connect(function()
		setScale(1)
	end)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = hoverColor(rest) }):Play()
		if stroke and restStroke then
			TweenService:Create(stroke, HOVER_INFO, { Color = hoverColor(restStroke) }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		setScale(1)
		TweenService:Create(button, HOVER_INFO, { BackgroundColor3 = rest }):Play()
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
