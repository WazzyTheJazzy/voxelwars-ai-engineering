-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), chunk 50j (Edit): a flat contact sheet of bed-sign tiles for review. It changes
-- nothing in the place: a ScreenGui in CoreGui (not saved, not replicated) holds up to 12 tiles, each a Frame of the sign's 480 x 240 canvas
-- (clipped, UIScale 0.95) filled with CLONES of Bed1's SignGui children, laid out as a variant (the table in v2-d4-50i, now with the
-- geometry in canvas px) and given sample words. Same text engine and layout as the SurfaceGui. Installs _G.UiSheet(tiles) and
-- _G.UiSheetClear(); the camera is not touched.
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
-- variant = { panelY, panelH, ownerSize, ownerY, ownerH, daysSize, daysY, daysH, labelW } in canvas px (480 x 240) and label width in px
local VARIANTS: { [string]: { number } } = {
	shipped = { 12, 188, 72, 18, 144, 46, 150, 46, 432 },
	A = { 16, 204, 76, 16.8, 153.6, 44, 171.6, 46.8, 440 },
	B = { 14, 208, 76, 19, 153.6, 44, 173, 46, 440 },
	C = { 14, 208, 64, 19, 153.6, 44, 173, 46, 440 },
	D = { 14, 208, 56, 19, 153.6, 44, 173, 46, 440 },
}
_G.UiSheet = function(tiles: { { string } }): string
	local old = CoreGui:FindFirstChild("ZZ_UiDesigner117Sheet")
	if old then old:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ZZ_UiDesigner117Sheet"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.BackgroundColor3 = Color3.fromHex("#2b2b2b")
	back.BorderSizePixel = 0
	back.Size = UDim2.fromScale(1, 1)
	back.Parent = gui
	local source = ff.PrizeBeds.Bed1.BedSign.SignGui
	for i, t in tiles do
		local variant, owner, days = t[1], t[2], t[3]
		local v = VARIANTS[variant]
		assert(v, "unknown variant " .. variant)
		local col, row = (i - 1) % 4, (i - 1) // 4
		local cell = Instance.new("Frame")
		cell.Name = "Tile" .. i
		cell.BackgroundTransparency = 1
		cell.Position = UDim2.fromOffset(col * 480, row * 288)
		cell.Size = UDim2.fromOffset(480, 288)
		cell.Parent = back
		local caption = Instance.new("TextLabel")
		caption.BackgroundTransparency = 1
		caption.Position = UDim2.fromOffset(12, 2)
		caption.Size = UDim2.fromOffset(456, 20)
		caption.TextColor3 = Color3.fromHex("#ffffff")
		caption.TextSize = 15
		caption.Font = Enum.Font.GothamMedium
		caption.TextXAlignment = Enum.TextXAlignment.Left
		caption.Text = string.format("%s   owner %d px / days %d px   %s", variant, v[3], v[6], t[4] or "")
		caption.Parent = cell
		local tile = Instance.new("Frame")
		tile.Name = "Canvas"
		tile.BackgroundTransparency = 1
		tile.ClipsDescendants = true
		tile.Position = UDim2.fromOffset(12, 26)
		tile.Size = UDim2.fromOffset(480, 240)
		tile.Parent = cell
		Instance.new("UIScale", tile).Scale = 0.95
		for _, child in source:GetChildren() do child:Clone().Parent = tile end
		local panel, shadow, ownerLabel, daysLabel = tile.Panel, tile.PanelShadow, tile.OwnerLabel, tile.DaysLabel
		panel.Position = UDim2.new(panel.Position.X.Scale, 0, v[1] / 240, 0)
		panel.Size = UDim2.new(panel.Size.X.Scale, 0, v[2] / 240, 0)
		shadow.Position = UDim2.new(shadow.Position.X.Scale, 0, (v[1] + 4) / 240, 0)
		shadow.Size = UDim2.new(shadow.Size.X.Scale, 0, v[2] / 240, 0)
		ownerLabel.TextSize = v[3]
		ownerLabel.Position = UDim2.new(0.5, 0, v[4] / 240, 0)
		ownerLabel.Size = UDim2.new(v[9] / 480, 0, v[5] / 240, 0)
		daysLabel.TextSize = v[6]
		daysLabel.Position = UDim2.new(0.5, 0, v[7] / 240, 0)
		daysLabel.Size = UDim2.new(v[9] / 480, 0, v[8] / 240, 0)
		ownerLabel.Text = owner
		daysLabel.Text = days
	end
	gui.Parent = CoreGui
	return string.format("sheet of %d tiles built", #tiles)
end
_G.UiSheetClear = function(): string
	local old = CoreGui:FindFirstChild("ZZ_UiDesigner117Sheet")
	if old then old:Destroy() end
	_G.UiSheet = nil
	_G.UiSheetClear = nil
	return "sheet removed"
end
return "sheet helpers installed"
