-- 20-restyle.luau (VoxelWars cartoon UI round, rollout, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent. Instances only, no scripts.
-- Restyles in place, by name: HubHud, every HubPanels panel but ShopPanel, HubPanels.Templates, and MatchHud but Hotbar,
-- Hearts and ArmorRow. Moments is ui/26-moments.luau. Needs ui/21-backup.luau and ui/22-shop.luau first: every panel's
-- TitleBar is a clone of ShopPanel's, so all panels match it.
-- Keeps every Name, direct child, Border (a UIStroke) and Label. Adds decor only: Layers, StudOverlay, UICorner, UIGradient,
-- TitleBarFill, HeaderLine, FontDrop. Restyled buttons are white surfaces with a gradient: code uses UIKit.SetButtonState.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local SG = game:GetService("StarterGui")
assert(game:GetService("ServerStorage"):FindFirstChild("UIBackup_Pixel"), "run ui/21-backup.luau first")
local hubPanels = SG:WaitForChild("HubPanels")
local shop = hubPanels:FindFirstChild("ShopPanel")
assert(shop and shop:FindFirstChild("TitleBarFill"), "run ui/22-shop.luau first")

local BODY_TOP_PX = shop.Body.Position.Y.Offset
local HEADER_FACE_MIDDLE_PX = 24
local TOUCH = Theme.Kit.TouchMin
local TITLE_NAMES = { Title = true, ModeName = true, ClassName = true, UpgradeName = true, CrateName = true }
local KEEP_COLOR = { Rarity = true }

local function ofClass(parent: Instance, class: string): any
	local found = parent:FindFirstChildOfClass(class)
	if found then
		return found
	end
	local inst = Instance.new(class)
	inst.Parent = parent
	return inst
end

local function corner(inst: Instance, px: number)
	ofClass(inst, "UICorner").CornerRadius = UDim.new(0, px)
end

local function round(inst: Instance)
	ofClass(inst, "UICorner").CornerRadius = UDim.new(Theme.Corners.PillScale, 0)
end

local function border(inst: Instance, thickness: number)
	local stroke = inst:FindFirstChild("Border")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "Border"
		stroke.Parent = inst
	end
	assert(stroke:IsA("UIStroke"), inst.Name .. ".Border must be a UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Theme.Colors.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Thickness = thickness
end

local function paint(inst: GuiObject, key: string)
	inst.BackgroundColor3 = Theme.Colors.GradientBase
	inst.BackgroundTransparency = 0
	local gradient = ofClass(inst, "UIGradient")
	gradient.Color = Theme.Gradients[key]
	gradient.Rotation = Theme.GradientRotation.Default
end

local function card(inst: GuiObject, key: string, surface: string?)
	paint(inst, key)
	corner(inst, Theme.Corners.Card)
	border(inst, Theme.Strokes.Border.Card)
	local old = inst:FindFirstChild("Layers")
	if old then
		old:Destroy()
	end
	if surface then
		local layers = Instance.new("Frame")
		layers.Name = "Layers"
		layers.BackgroundTransparency = 1
		layers.ClipsDescendants = true
		layers.Size = UDim2.fromScale(1, 1)
		layers.ZIndex = Theme.Layers.Decor
		UIKit.Overlays(layers, surface, Theme.Corners.Card)
		layers.Parent = inst
	end
end

-- The Theme button look on an existing button, whatever it carried before. Label stays its child.
local function kitButton(button: GuiButton, state: string)
	UIKit.SetButtonState(button, state)
	button.BackgroundTransparency = 0
	corner(button, Theme.Corners.Button)
	border(button, Theme.Strokes.Border.Button)
	local old = button:FindFirstChild("StudOverlay")
	if old then
		old:Destroy()
	end
	for _, overlay in UIKit.Overlays(button, Theme.Kit.Price.Surface, Theme.Corners.Button) do
		overlay.Size = UDim2.fromScale(1, 1 - Theme.Kit.Price.LipLight)
	end
	local touch = ofClass(button, "UISizeConstraint")
	touch.MinSize = Vector2.new(math.max(touch.MinSize.X, TOUCH), math.max(touch.MinSize.Y, TOUCH))
	button:SetAttribute("KitPress", true)
end

-- A dark or slate backing behind a pixel icon that is itself an ImageLabel. Flat: a UIGradient would tint its image too.
local function imageWell(image: GuiObject, key: string?)
	image.BackgroundColor3 = Theme.Colors[key or "Well"]
	image.BackgroundTransparency = 0
	corner(image, Theme.Corners.Well)
	border(image, Theme.Strokes.Border.Well)
end

local function frameWell(frame: GuiObject)
	paint(frame, "Well")
	corner(frame, Theme.Corners.Well)
	border(frame, Theme.Strokes.Border.Well)
end

local function bar(track: GuiObject, fillKey: string)
	round(track)
	border(track, 2)
	local fill = track:FindFirstChild("Fill")
	if fill then
		paint(fill, fillKey)
		round(fill)
	end
end

local function darkPanel(frame: GuiObject, transparency: number)
	frame.BackgroundColor3 = Theme.Colors.Pill
	frame.BackgroundTransparency = transparency
	corner(frame, Theme.Corners.Card)
	border(frame, Theme.Strokes.Border.Card)
end

local function scrollBar(frame: ScrollingFrame)
	frame.ScrollBarImageColor3 = Theme.Colors.TextWhite
	frame.ScrollBarImageTransparency = 0.4
end

-- Panels -----------------------------------------------------------------------------------------------
local function restylePanel(panel: Frame)
	paint(panel, "Body")
	corner(panel, Theme.Corners.Panel)
	border(panel, Theme.Strokes.Border.Panel)
	local oldOverlay = panel:FindFirstChild("StudOverlay")
	if oldOverlay then
		oldOverlay:Destroy()
	end
	UIKit.Overlays(panel, "PanelBody", Theme.Corners.Panel)

	local oldBar = panel:FindFirstChild("TitleBar")
	local bar2 = shop.TitleBar:Clone()
	UIKit.SetIcon(bar2.Icon, oldBar.Icon:GetAttribute("IconKey"))
	UIKit.SetText(bar2.Title, oldBar.Title.Text)
	for _, name in { "LeaveQueueButton" } do
		local extra = oldBar:FindFirstChild(name)
		if extra then
			extra.Parent = bar2
			extra.AnchorPoint = Vector2.new(0, 0.5)
			extra.Position = UDim2.new(0, extra.Position.X.Offset, 0, HEADER_FACE_MIDDLE_PX)
			extra.ZIndex = 3
			kitButton(extra, "Owned")
		end
	end
	oldBar:Destroy()
	bar2.Parent = panel
	for _, name in { "TitleBarFill", "HeaderLine" } do
		local old = panel:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		shop[name]:Clone().Parent = panel
	end

	local body = panel.Body
	body.Position = UDim2.fromOffset(0, BODY_TOP_PX)
	body.Size = UDim2.new(1, 0, 1, -BODY_TOP_PX)
	body.ZIndex = 1
end

local PANEL_NAMES = { "PanelTemplate", "ModePicker", "ClassesPanel", "UpgradesPanel", "LockerPanel", "CratesPanel", "IndexPanel" }
for _, name in PANEL_NAMES do
	restylePanel(hubPanels[name])
end

for _, inst in hubPanels.ModePicker.Body:GetChildren() do
	if inst.Name:match("^ModeCard_") then
		card(inst, "CardGems", "CardStudded")
		inst:SetAttribute("KitPress", true)
		imageWell(inst.Icon)
	end
end

for _, inst in hubPanels.ClassesPanel.Body:GetChildren() do
	if inst.Name:match("^ClassCard_") then
		card(inst, "CardBlue", "CardStudded")
		imageWell(inst.Icon)
		for _, kit in inst.Kit:GetChildren() do
			if kit:IsA("ImageLabel") then
				imageWell(kit)
				corner(kit, 6)
				border(kit, 2)
			end
		end
		kitButton(inst.BuyButton, "Normal")
	end
end

for _, inst in hubPanels.UpgradesPanel.Body:GetChildren() do
	if inst.Name:match("^UpgradeCard_") then
		card(inst, "CardStarter", "CardStudded")
		imageWell(inst.Icon)
		for _, pip in inst.Pips:GetChildren() do
			if pip:IsA("Frame") then
				round(pip)
				border(pip, 2)
			end
		end
		kitButton(inst.BuyButton, "Normal")
	end
end

-- Locker and Index cards live in saved grids and in Templates. Run-time clones inherit all of this.
local function itemCard(inst: GuiObject)
	card(inst, "Well")
	imageWell(inst.Icon, "Pill")
	if inst:IsA("GuiButton") then
		inst:SetAttribute("KitPress", true)
	end
end
local function indexCell(inst: GuiObject)
	card(inst, "Well")
end

local locker = hubPanels.LockerPanel.Body
scrollBar(locker.Tabs)
scrollBar(locker.ItemGrid)
for _, inst in locker.Tabs:GetChildren() do
	if inst:IsA("GuiButton") then
		kitButton(inst, if inst.Name == "HeadTab" then "Normal" else "Owned")
	end
end
for _, inst in locker.ItemGrid:GetChildren() do
	if inst.Name:match("^ItemCard") then
		itemCard(inst)
	end
end
for _, inst in locker.HeadSections:GetChildren() do
	if inst:IsA("GuiButton") then
		kitButton(inst, "Owned")
	end
end
corner(locker.SeenByOthers, Theme.Corners.Card)
border(locker.SeenByOthers, Theme.Strokes.Border.Card)
itemCard(hubPanels.Templates.ItemCard)
indexCell(hubPanels.Templates.IndexCell)

for _, row in { { "CrateCard_Wood", "CardStarter" }, { "CrateCard_Gem", "CardPurple" } } do
	local inst = hubPanels.CratesPanel.Body[row[1]]
	card(inst, row[2], "CardHalftone")
	kitButton(inst.OpenButton, "Normal")
	for _, line in inst.OddsTable:GetChildren() do
		if line:IsA("Frame") then
			line.BackgroundColor3 = Theme.Colors.Pill
			line.BackgroundTransparency = 0.25
			corner(line, 6)
		end
	end
end

local index = hubPanels.IndexPanel.Body
scrollBar(index.Pages)
scrollBar(index.IndexGrid)
for _, inst in index.Pages:GetChildren() do
	if inst:IsA("GuiButton") then
		kitButton(inst, if inst.Name == "HeadTab" then "Normal" else "Owned")
	end
end
bar(index.Progress.Bar, "CardFeatured")
card(index.PageReward, "CardStarter", "CardStudded")
kitButton(index.PageReward.ClaimButton, "Normal")
local rewardText = index.PageReward.Text -- icon and text sized to the band at desktop
index.PageReward.Icon.Size = UDim2.fromScale(0.7, 0.7)
index.PageReward.Icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
if not index.PageReward.Icon:FindFirstChildOfClass("UISizeConstraint") then
	local iconLimit = Instance.new("UISizeConstraint")
	iconLimit.MaxSize = Vector2.new(42, 42)
	iconLimit.Parent = index.PageReward.Icon
end
rewardText.Position = UDim2.fromOffset(52, 4)
rewardText.Size = UDim2.new(0.68, -52, 1, -8)
for _, inst in index.IndexGrid:GetChildren() do
	if inst.Name:match("^IndexCell") then
		indexCell(inst)
	end
end

-- HubHud -----------------------------------------------------------------------------------------------
local hud = SG:WaitForChild("HubHud")
local wallet = hud.Wallet
wallet.BackgroundColor3 = Theme.Colors.Pill
wallet.BackgroundTransparency = 0
corner(wallet, Theme.Corners.Card)
border(wallet, Theme.Strokes.Border.Card)
kitButton(wallet.Gems.AddButton, "Normal")
wallet.Gems.AddButton.Label.UITextSizeConstraint.MaxTextSize = 34 -- the plus is the button's whole job
hud.LeftGrid.Position = UDim2.fromOffset(14, 66) -- a 58 px wallet at desktop used to overlap the grid at 56
bar(wallet.Level.XpBar, "ButtonLime")

for _, row in {
	{ hud.LeftGrid.ClassesButton, "CardBlue" },
	{ hud.LeftGrid.LockerButton, "CardStarter" },
	{ hud.LeftGrid.UpgradesButton, "HeaderRed" },
	{ hud.LeftGrid.IndexButton, "CardFeatured" },
	{ hud.RightColumn.ShopButton, "CardPurple" },
	{ hud.RightColumn.CratesButton, "CardGems" },
} do
	local button = row[1]
	card(button, row[2], "CardStudded")
	button:SetAttribute("KitPress", true)
	local badge = button.Badge
	round(badge)
	border(badge, 2)
end

local chip = hud.GoalChip
chip.BackgroundColor3 = Theme.Colors.Pill
chip.BackgroundTransparency = 0
round(chip)
border(chip, Theme.Strokes.Border.Pill)
bar(chip.Bar, "ButtonGold")

local strip = hud.ClassStrip
darkPanel(strip, 0)
imageWell(strip.ClassIcon)
for index2 = 1, 3 do
	frameWell(strip["KitSlot" .. index2])
end
kitButton(hud.PlayButton, "Normal")
corner(hud.PlayButton, Theme.Corners.Panel)

-- MatchHud (Hotbar, Hearts and ArmorRow are ui/24) ---------------------------------------------------------
local match = SG:WaitForChild("MatchHud")
local info = match.InfoPanel
darkPanel(info, 0.2)
for _, inst in info.Teams:GetChildren() do
	if inst:IsA("Frame") then
		round(inst.Swatch)
		border(inst.Swatch, 2)
	end
end
kitButton(info.LobbyButton, "Owned")
bar(match.XpBar, "ButtonLime")

-- Text -------------------------------------------------------------------------------------------------
local function tierFor(maxSize: number): string
	for _, tier in Theme.Text.TierOrder do
		if maxSize <= Theme.Text.MaxSize[tier] then
			return tier
		end
	end
	return "Hero"
end

local function chestWords(value: string): string
	local out = value:gsub("CRATE", "CHEST"):gsub("Crate", "Chest"):gsub("crate", "chest")
	return out
end

local function restyleText(label: any)
	if label:IsA("TextButton") and label.Text == "" then
		return
	end
	local isTitle = TITLE_NAMES[label.Name] or (label.Name == "Label" and label.Parent.Name == "PlayButton")
	local font = if isTitle then Theme.Fonts.Title else Theme.Fonts.Body
	label.FontFace = font.Face
	if not KEEP_COLOR[label.Name] then
		label.TextColor3 = Theme.Colors.TextWhite
	end
	local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
	if label.TextScaled and not limit then
		limit = Instance.new("UITextSizeConstraint")
		limit.MinTextSize = Theme.Text.MinSize
		limit.MaxTextSize = Theme.Text.MaxSize.Body
		limit.Parent = label
	end
	if not label.TextScaled then
		label.TextSize = math.max(label.TextSize, Theme.Text.MinSize)
	end
	local maxSize = if label.TextScaled and limit then limit.MaxTextSize else label.TextSize
	local stroke = label:FindFirstChild("TextOutline") or label:FindFirstChildOfClass("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "TextOutline"
		stroke.Parent = label
	end
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Color = Theme.Colors.TextStroke
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Thickness = Theme.Strokes.Text[tierFor(maxSize)]
	local drop = label:FindFirstChild("FontDrop")
	if font.DropScale then
		if not drop then
			drop = Instance.new("UIPadding")
			drop.Name = "FontDrop"
			drop.Parent = label
		end
		drop.PaddingTop = UDim.new(font.DropScale, 0)
		drop.PaddingBottom = UDim.new(-font.DropScale, 0)
	elseif drop then
		drop:Destroy()
	end
	UIKit.SetText(label, chestWords(label.Text))
end

local function restyleIcon(image: ImageLabel)
	local key = image:GetAttribute("IconKey")
	if type(key) == "string" and key ~= "" then
		local visible = image.Visible
		UIKit.SetIcon(image, key)
		image.Visible = visible
		image.ScaleType = Enum.ScaleType.Fit
	end
end

local counts = { Text = 0, Icons = 0 }
local function walk(root: Instance)
	for _, inst in root:GetDescendants() do
		if inst:IsA("TextLabel") or inst:IsA("TextButton") then
			restyleText(inst)
			counts.Text += 1
		elseif inst:IsA("ImageLabel") then
			restyleIcon(inst)
			counts.Icons += 1
		end
	end
end

walk(hud)
for _, name in PANEL_NAMES do
	walk(hubPanels[name])
end
walk(hubPanels.Templates)
restyleText(hubPanels.TestPricesNote)
index.PageReward.Text.UITextSizeConstraint.MaxTextSize = 26
for _, name in { "InfoPanel", "KillFeed", "XpBar" } do
	walk(match[name])
end

return string.format("restyled %d text and %d images", counts.Text, counts.Icons)
