-- VoxelWars UI replay, chunk 10: fixes from the look pass (reports/v1/experience-designer-look.md #4 #5 #6 #14 #16).
-- Runs after 00-09 (standalone: no helpers needed). Layout and visual properties only; it never changes a Name or
-- nesting, because MetaUI finds card children by direct FindFirstChild. Idempotent.
-- Icons in cards: each icon gets a box (Scale X and Y of the card) plus UIAspectRatioConstraint 1, so the square
-- fits inside the box at every card shape and the text column, which starts at the box's right edge plus padding,
-- can never be overlapped (the old RelativeYY icons grew wider than their column on tall desktop cards).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local SG = game:GetService("StarterGui")
local HP = SG:WaitForChild("HubPanels")
local MO = SG:WaitForChild("Moments")
local XY = Enum.SizeConstraint.RelativeXY
local log = {}

local function place(inst: Instance?, x: number, y: number, w: number, h: number)
	if not inst or not inst:IsA("GuiObject") then table.insert(log, "missing " .. tostring(inst)) return end
	inst.Position = UDim2.fromScale(x, y)
	inst.Size = UDim2.fromScale(w, h)
end
local function iconBox(inst: Instance?, x: number, y: number, w: number, h: number)
	if not inst or not inst:IsA("GuiObject") then table.insert(log, "missing icon") return end
	inst.SizeConstraint = XY
	place(inst, x, y, w, h)
	local a = inst:FindFirstChildOfClass("UIAspectRatioConstraint") or Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = 1
	a.AspectType = Enum.AspectType.FitWithinMaxSize
	a.DominantAxis = Enum.DominantAxis.Width
	a.Parent = inst
end
local function textMin(lbl: Instance?, minSize: number, maxSize: number)
	if not lbl then return end
	local c = lbl:FindFirstChildOfClass("UITextSizeConstraint")
	if c then c.MinTextSize = minSize c.MaxTextSize = maxSize end
end

-- #4 soft glow and full-screen dims -------------------------------------------------------------
-- Overscan past the 58 px top bar and side insets so the top band dims too (layout rect stays CoreUISafeInsets;
-- ScreenGuis do not clip, so the negative offset reaches the screen edge). Names and parents unchanged.
local OVER = UDim2.new(0, -80, 0, -100)
local OVER_SIZE = UDim2.new(1, 160, 1, 200)
local scrim = HP:FindFirstChild("Scrim") :: GuiObject
scrim.Position, scrim.Size = OVER, OVER_SIZE
local cr = MO:FindFirstChild("CrateReveal") :: GuiObject
local dim = cr:FindFirstChild("Dim") :: GuiObject
dim.Position, dim.Size = OVER, OVER_SIZE
local glow = cr:FindFirstChild("Glow") :: ImageLabel
glow:SetAttribute("IconKey", nil) -- not an atlas cell any more (the 16 px cell read as a stepped square)
glow.ImageRectOffset = Vector2.zero
glow.ImageRectSize = Vector2.zero
glow.ResampleMode = Enum.ResamplerMode.Default
glow.Image = glow:GetAttribute("SoftGlowId") or "" -- set to the uploaded art/icons/glow-soft.png
glow.ImageTransparency = 0.1
-- Interim soft glow with no upload: four nested round layers, white, fading outward. Delete GlowRings once the
-- soft image id is in (MetaUI tints Glow.ImageColor3 with the rarity colour; the rings stay neutral).
local rings = glow:FindFirstChild("GlowRings")
if rings then rings:Destroy() end
if glow.Image == "" then
	rings = Instance.new("Frame")
	rings.Name = "GlowRings"
	rings.BackgroundTransparency = 1
	rings.Size = UDim2.fromScale(1, 1)
	rings.Parent = glow
	for i, row in { { 1.0, 0.93 }, { 0.78, 0.9 }, { 0.56, 0.86 }, { 0.36, 0.8 } } do
		local f = Instance.new("Frame")
		f.Name = "Ring" .. i
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(row[1], row[1])
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		f.BackgroundTransparency = row[2]
		f.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		f.Parent = rings
	end
end

-- #5 Classes cards ------------------------------------------------------------------------------
-- icon box top-left, name and a 3-line perk to its right, kit icons bottom-left beside a narrower buy button
for _, card in (HP.ClassesPanel :: any).Body:GetChildren() do
	if not card.Name:match("^ClassCard_") then continue end
	iconBox(card:FindFirstChild("Icon"), 0.03, 0.03, 0.3, 0.4)
	place(card:FindFirstChild("ClassName"), 0.36, 0.03, 0.62, 0.16)
	local perk = card:FindFirstChild("Perk")
	place(perk, 0.36, 0.2, 0.62, 0.42)
	if perk then (perk :: TextLabel).TextYAlignment = Enum.TextYAlignment.Top; textMin(perk, 14, 16) end
	local kit = card:FindFirstChild("Kit")
	place(kit, 0.03, 0.66, 0.38, 0.3)
	if kit then
		for k = 1, 3 do
			local ic = kit:FindFirstChild("Kit" .. k)
			if ic and ic:IsA("GuiObject") then
				ic.SizeConstraint = XY
				iconBox(ic, (k - 1) * 0.34, 0.1, 0.31, 0.8)
			end
		end
	end
	place(card:FindFirstChild("BuyButton"), 0.43, 0.635, 0.54, 0.36)
end

-- #5 Upgrades cards -----------------------------------------------------------------------------
for _, card in (HP.UpgradesPanel :: any).Body:GetChildren() do
	if not card.Name:match("^UpgradeCard_") then continue end
	iconBox(card:FindFirstChild("Icon"), 0.03, 0.05, 0.18, 0.36)
	place(card:FindFirstChild("UpgradeName"), 0.24, 0.04, 0.73, 0.19)
	place(card:FindFirstChild("Pips"), 0.24, 0.26, 0.55, 0.12) -- under the name, right of the icon
	place(card:FindFirstChild("Effect"), 0.03, 0.43, 0.94, 0.19)
	place(card:FindFirstChild("BuyButton"), 0.03, 0.635, 0.94, 0.36)
end

-- #5 Shop: packs and featured card --------------------------------------------------------------
local shopBody = (HP.ShopPanel :: any).Body
for _, card in shopBody:GetChildren() do
	if not card.Name:match("^PackCard_") then continue end
	iconBox(card:FindFirstChild("Icon"), 0.04, 0.06, 0.3, 0.44)
	place(card:FindFirstChild("Amount"), 0.38, 0.08, 0.58, 0.4)
	place(card:FindFirstChild("BuyButton"), 0.04, 0.54, 0.92, 0.42)
end
local feat = shopBody:FindFirstChild("FeaturedCard")
iconBox(feat:FindFirstChild("Icon"), 0.05, 0.17, 0.38, 0.4)
place(feat:FindFirstChild("ItemName"), 0.47, 0.17, 0.5, 0.14)
place(feat:FindFirstChild("Rarity"), 0.47, 0.32, 0.5, 0.1)
place(feat:FindFirstChild("Slot"), 0.47, 0.43, 0.5, 0.1)

-- #6 Crate cards: picture column left, odds right, pity/refund full width, full-width open button ------
for _, card in (HP.CratesPanel :: any).Body:GetChildren() do
	if not card.Name:match("^CrateCard_") then continue end
	iconBox(card:FindFirstChild("Picture"), 0.02, 0.03, 0.32, 0.42)
	place(card:FindFirstChild("CrateName"), 0.02, 0.47, 0.32, 0.1)
	place(card:FindFirstChild("OddsTable"), 0.36, 0.03, 0.62, 0.55)
	place(card:FindFirstChild("PityLine"), 0.02, 0.6, 0.96, 0.1)
	place(card:FindFirstChild("RefundLine"), 0.02, 0.7, 0.96, 0.08)
	place(card:FindFirstChild("OpenButton"), 0.02, 0.79, 0.96, 0.19)
	place(card:FindFirstChild("BlockedNote"), 0.02, 0.79, 0.96, 0.19)
	-- #16 darker odds rows: the rarity hues read better on #171b26 than on slate3
	local odds = card:FindFirstChild("OddsTable")
	if odds then
		for _, row in odds:GetChildren() do
			if row.Name:match("^Row_") and row:IsA("Frame") then row.BackgroundColor3 = Color3.fromHex("#171b26") end
		end
	end
end

-- #14 Mode cards: bigger icon, players on one line, 16 pt status ---------------------------------
for _, card in (HP.ModePicker :: any).Body:GetChildren() do
	if not card.Name:match("^ModeCard_") then continue end
	iconBox(card:FindFirstChild("Icon"), 0.03, 0.06, 0.3, 0.5)
	place(card:FindFirstChild("ModeName"), 0.36, 0.08, 0.62, 0.24)
	local pl = card:FindFirstChild("Players")
	place(pl, 0.36, 0.34, 0.62, 0.18)
	if pl then
		local t = (pl :: TextLabel).Text
		if t:find(" players") then (pl :: TextLabel).Text = t:gsub(" players", "") end -- sample only; MetaUI sets it
	end
	local st = card:FindFirstChild("Status")
	place(st, 0.03, 0.6, 0.94, 0.2)
	textMin(st, 16, 20)
	place(card:FindFirstChild("Tag"), 0.03, 0.8, 0.94, 0.17)
end

-- #16 rarity labels: thicker outline (2 -> 2.5) on every Rarity label in panels and templates ----------
local n16 = 0
for _, d in HP:GetDescendants() do
	if d:IsA("TextLabel") and d.Name == "Rarity" then
		local s = d:FindFirstChild("TextOutline")
		if s and s:IsA("UIStroke") then s.Thickness = 2.5 n16 += 1 end
	end
end

return "look-1 fixes applied; rarity outlines=" .. n16 .. (#log > 0 and (" | " .. table.concat(log, ", ")) or "")
