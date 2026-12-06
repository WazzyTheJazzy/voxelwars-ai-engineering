assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 5: the satchel's six tabs (architecture-v2-drop4
-- UI Brief: "six tabs at 44 px or more at both phone sizes, icons only where labels don't fit, clear of the close button").
-- SatchelGui.Satchel.Tabs.SeasonTab is a clone of RibbonsTab (Face + BottomCover, Icon, Label + Outline, Dot, 44 px minimum,
-- PressScale) with the Prize Pumpkin (Items.Prize, PortraitKey) and the static word "Season" (Copy.TabSeason).
-- Six labelled tabs need about 505 px at 14 px and the row is 420.2 px at 667x375 (441 at 844x390), so the four tabs whose
-- word teaches the most keep it (Seeds, Index, Season, Treats; 22 px icons) and the two with the clearest pictures go
-- icon-only (Gift's box, Ribbons' rosette; 44 px squares, icon 26 px; their Label hidden, their Dot kept). Order: the labelled
-- tabs first, then the icon tabs: Seeds 1, Index 2, Season 3, Treats 4, Gift 5, Ribbons 6. Widths are Scale of the row, set
-- from each word's width at 14 px plus 32 px (icon and air) at 420.2 px: 75, 72, 84, 81, 44, 44 + five 0.009 gaps = 0.997 of the
-- row; the row still ends 9.7 px (667x375) and 12.3 px (844x390) left of the CloseButton. One execute_luau call, Edit.
-- Refuses to run twice.
local tabs = game:GetService("StarterGui").SatchelGui.Satchel.Tabs
assert(tabs:FindFirstChild("SeasonTab") == nil, "SeasonTab already built")
local portraitsSource = game:GetService("ReplicatedStorage").Shared.Config.Portraits.Source
local prizeId = string.match(portraitsSource, "\n%s*Prize = (%d+)")
assert(prizeId, "Portraits.Items.Prize not found")

local before = {}
for _, tab in tabs:GetChildren() do
	if tab:IsA("GuiButton") then table.insert(before, tab.Name .. "=" .. tab.LayoutOrder) end
end

local season = tabs.RibbonsTab:Clone()
season.Name = "SeasonTab"
season.Icon.Image = "rbxassetid://" .. prizeId
season.Icon:SetAttribute("PortraitKey", "Items.Prize")
season.Label.Text = "Season" -- Copy.TabSeason (Satchel writes it again at init)
season.Label.Visible = true
season.Dot.Visible = false
season.Face.BackgroundColor3 = Color3.fromHex("#6e4527")
season.Face.BottomCover.BackgroundColor3 = Color3.fromHex("#6e4527")
season.Label.TextColor3 = Color3.fromHex("#fff3dc")
season.Label.Outline.Enabled = true
season.Parent = tabs

local ROW = 420.2 -- the tab row at 667x375 (0.9 of a 466.9 px satchel)
local LAYOUT = {
	{ name = "SeedsTab", order = 1, w = 75, label = true },
	{ name = "IndexTab", order = 2, w = 72, label = true },
	{ name = "SeasonTab", order = 3, w = 84, label = true },
	{ name = "TreatsTab", order = 4, w = 81, label = true },
	{ name = "GiftTab", order = 5, w = 44, label = false },
	{ name = "RibbonsTab", order = 6, w = 44, label = false },
}
for _, row in LAYOUT do
	local tab = tabs[row.name]
	local w = row.w
	tab.LayoutOrder = row.order
	tab.Size = UDim2.new(w / ROW, 0, 1, 0)
	local icon = tab.Icon
	local label = tab.Label
	if row.label then
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(2 / w, 0, 0.52, 0)
		icon.Size = UDim2.new(0, 0, 0.5, 0)
		label.Visible = true
		label.AnchorPoint = Vector2.new(0, 0.5)
		label.Position = UDim2.new(27 / w, 0, 0.55, 0)
		label.Size = UDim2.new((w - 30) / w, 0, 0.4, 0)
	else
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.new(0.5, 0, 0.52, 0)
		icon.Size = UDim2.new(0, 0, 0.6, 0)
		label.Visible = false
	end
end
return "tabs before: " .. table.concat(before, ", ") .. " | SeasonTab built (" .. #season:GetDescendants() .. " descendants)"
