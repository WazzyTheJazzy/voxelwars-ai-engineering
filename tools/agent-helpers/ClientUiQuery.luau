-- ClientUiQuery — what the computer-player can click.
--
-- Not a module: run this whole chunk through execute_luau with
-- datamodel_type = "Client" while a play session is running. It returns a JSON
-- string listing every button and text box in the local player's PlayerGui with
-- the full instance path (what user_mouse_input targets), its on-screen
-- rectangle, and whether it is actually visible. TextBoxes are listed because a
-- box that carries player-to-player text is a kid-safety finding (Free-Form
-- User Creation forces 16+), not because the agent should type into it.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
if not player then
	return HttpService:JSONEncode({
		error = 'no LocalPlayer: run this with datamodel_type = "Client" during play',
	})
end
local playerGui = player:FindFirstChildOfClass("PlayerGui")
if not playerGui then
	return HttpService:JSONEncode({ error = "PlayerGui not ready yet; wait a second and retry" })
end

local function effectivelyVisible(gui)
	local cur = gui
	while cur and cur ~= playerGui do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		if cur:IsA("ScreenGui") and not cur.Enabled then
			return false
		end
		cur = cur.Parent
	end
	return true
end

local buttons, textBoxes, screenGuis = {}, {}, {}
for _, gui in playerGui:GetChildren() do
	if gui:IsA("ScreenGui") then
		table.insert(
			screenGuis,
			{ path = gui:GetFullName(), enabled = gui.Enabled, displayOrder = gui.DisplayOrder }
		)
	end
end
for _, inst in playerGui:GetDescendants() do
	if inst:IsA("TextButton") or inst:IsA("ImageButton") then
		local size = inst.AbsoluteSize
		local pos = inst.AbsolutePosition
		table.insert(buttons, {
			path = inst:GetFullName(),
			className = inst.ClassName,
			text = inst:IsA("TextButton") and inst.Text or nil,
			visible = effectivelyVisible(inst),
			active = inst.Active,
			center = { x = math.round(pos.X + size.X / 2), y = math.round(pos.Y + size.Y / 2) },
			size = { x = math.round(size.X), y = math.round(size.Y) },
			touchTargetOk = size.X >= 44 and size.Y >= 44,
		})
	elseif inst:IsA("TextBox") then
		table.insert(textBoxes, {
			path = inst:GetFullName(),
			placeholder = inst.PlaceholderText,
			visible = effectivelyVisible(inst),
			editable = inst.TextEditable,
			kidSafetyNote = "free-text input: confirm it is not a player-to-player channel",
		})
	end
end

local camera = workspace.CurrentCamera
return HttpService:JSONEncode({
	format = "t-interactive-uiquery/1",
	player = player.Name,
	viewport = camera and { x = camera.ViewportSize.X, y = camera.ViewportSize.Y } or nil,
	screenGuis = screenGuis,
	buttons = buttons,
	textBoxes = textBoxes,
})
