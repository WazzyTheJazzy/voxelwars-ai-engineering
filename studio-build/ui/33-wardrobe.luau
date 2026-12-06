-- 33-wardrobe.luau (VoxelWars Release 2 "Wardrobe", 2a, Juniper's Dressing Room; experience-designer build, 2026-11-11).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: destroys and rebuilds only its four names,
--   StarterGui.HubPanels.LockerPanel.WardrobeList, .StageControls, .WardrobeOffer and StarterGui.HubPanels.Templates.WardrobeCard.
-- Instances only, no scripts. Contract: architecture-wardrobe.md section 6 (ui/33), from the locked board (reports/v1/
-- experience-designer-wardrobe-board.md, spec sections 5 and 16, and wardrobe-board/index.html's desktop and phone frames).
-- Needs ui/00-ui/32 replayed first (HubPanels, LockerPanel restyled by ui/20, Templates.ItemCard, MatchHud.KillFeed by ui/27);
-- it uses UIKit in Edit for the kit look (as ui/20 and ui/31 do), not _G.VWUI.
--
-- Saved state: the desktop ("Side") layout, every room container Visible = false. Controllers.WardrobeLayout applies the
-- Theme.Wardrobe.Layout rows (Side / Sheet Collapsed / Sheet Expanded) at run time and restores LockerPanel exactly.
-- Rules this chunk keeps (world/47v W2 checks them): no IconKey and no Sample attribute anywhere in the room GUI (icons
-- carry their Image directly, so Icon3D.BindTree mounts nothing and MetaUI's sample sweep finds nothing); no TextBox,
-- Sound, script, KitFamily or KitStandIn; no name from today's Locker recursive lookups (ItemGrid, Tabs, HeadSections,
-- SeenByOthers, PreviewWorld, AccountLevel, Hint, Footer, Body, TitleBar, HeadTab, NameColorTab, TitleTab, FrameTab,
-- KillMessageTab, DropTrailTab, CapeTab); every button at least 44 x 44; every text at least 14 px.
-- Today's Locker must not change: every existing LockerPanel and Templates instance is fingerprinted before and after.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "33-wardrobe: wrong place")
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"33-wardrobe: run in Studio, in Edit mode"
)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()
local SG = game:GetService("StarterGui")
local TS = game:GetService("TextService")

local hp = SG:FindFirstChild("HubPanels")
assert(hp, "33-wardrobe: StarterGui.HubPanels missing (ui/02)")
local lp = hp:FindFirstChild("LockerPanel")
assert(lp and lp:FindFirstChild("TitleBar") and lp:FindFirstChild("Body"), "33-wardrobe: LockerPanel missing (ui/04)")
for _, n in { "TitleBarFill", "HeaderLine", "UIGradient", "UICorner", "Border", "StudOverlay" } do
	assert(lp:FindFirstChild(n), "33-wardrobe: LockerPanel." .. n .. " missing (run ui/20-restyle first)")
end
local templates = hp:FindFirstChild("Templates")
assert(templates and templates:FindFirstChild("ItemCard"), "33-wardrobe: HubPanels.Templates.ItemCard missing (ui/04)")
local matchHud = SG:FindFirstChild("MatchHud")
local feedSource = matchHud and matchHud:FindFirstChild("KillFeed") and matchHud.KillFeed:FindFirstChild("Line1")
assert(feedSource, "33-wardrobe: MatchHud.KillFeed.Line1 missing (ui/27)")

local ROOM = { "WardrobeList", "StageControls", "WardrobeOffer" }
local OLD_LOOKUPS = {
	"ItemGrid", "Tabs", "HeadSections", "SeenByOthers", "PreviewWorld", "AccountLevel", "Hint", "Footer", "Body", "TitleBar",
	"HeadTab", "NameColorTab", "TitleTab", "FrameTab", "KillMessageTab", "DropTrailTab", "CapeTab",
}

-- Fingerprint of everything that is not ours, before and after ------------------------------------------------------
local function ours(d: Instance): boolean
	for _, n in ROOM do
		local c = lp:FindFirstChild(n)
		if c and (d == c or d:IsDescendantOf(c)) then
			return true
		end
	end
	local card = templates:FindFirstChild("WardrobeCard")
	return card ~= nil and (d == card or d:IsDescendantOf(card))
end
local function describe(d: Instance): string
	local s = d:GetFullName() .. "|" .. d.ClassName
	if d:IsA("GuiObject") then
		s ..= string.format("|%s|%s|%s|%s|%d|%s|%.3f", tostring(d.Position), tostring(d.Size), tostring(d.AnchorPoint),
			tostring(d.Visible), d.ZIndex, d.BackgroundColor3:ToHex(), d.BackgroundTransparency)
	end
	if d:IsA("TextLabel") or d:IsA("TextButton") then
		s ..= "|" .. d.Text .. "|" .. d.TextSize
	end
	if d:IsA("ImageLabel") or d:IsA("ImageButton") then
		s ..= "|" .. d.Image
	end
	local a = {}
	for k, v in d:GetAttributes() do
		table.insert(a, k .. "=" .. tostring(v))
	end
	table.sort(a)
	return s .. "|" .. table.concat(a, ",")
end
local function fingerprint(): (number, string)
	local rows = { describe(lp) }
	for _, root in { lp, templates } do
		for _, d in root:GetDescendants() do
			if not ours(d) then
				table.insert(rows, describe(d))
			end
		end
	end
	table.sort(rows)
	return #rows, table.concat(rows, "\n")
end
local hubBefore = #hp:GetDescendants()
local beforeCount, beforePrint = fingerprint()

for _, n in ROOM do
	local old = lp:FindFirstChild(n)
	if old then
		old:Destroy()
	end
end
local oldCard = templates:FindFirstChild("WardrobeCard")
if oldCard then
	oldCard:Destroy()
end
local hubBase = #hp:GetDescendants()

-- Look tokens -------------------------------------------------------------------------------------------------------
local BORDER = Theme.Colors.Border
local WHITE = Theme.Colors.TextWhite
local PILL = Theme.Colors.Pill
local DIM = Color3.fromHex("#C6D7DF") -- secondary text on the Locker blue (the board's "dim")
local BADGE = Color3.fromHex("#E5372F")
local GOLD = Color3.fromHex("#F5C033")
local OFF = Color3.fromHex("#5B6375") -- the switch track when off (board)
local BODY = Theme.Fonts.Body.Face

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for k, v in props do
		(inst :: any)[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function corner(inst: Instance, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, inst)
end
local function pill(inst: Instance)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, inst)
end
local function border(inst: Instance, thickness: number?, color: Color3?)
	make("UIStroke", { Name = "Border", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = color or BORDER,
		LineJoinMode = Enum.LineJoinMode.Round, Thickness = thickness or 3 }, inst)
end
local function frame(name: string, parent: Instance?, props: { [string]: any }): Frame
	local p = { Name = name, BorderSizePixel = 0, BackgroundTransparency = 1 }
	for k, v in props do
		p[k] = v
	end
	return make("Frame", p, parent)
end
-- Fixed-size text in the body font: TextScaled off, the contract's px size (never under 14), black outline.
local function text(name: string, parent: Instance?, value: string, size: number, props: { [string]: any }?): TextLabel
	local p = { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = BODY, Text = value,
		TextSize = math.max(size, 14), TextScaled = false, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center }
	for k, v in props or {} do
		p[k] = v
	end
	local l = make("TextLabel", p)
	make("UIStroke", { Name = "TextOutline", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Color = Theme.Colors.TextStroke,
		LineJoinMode = Enum.LineJoinMode.Round, Thickness = 1.5 }, l)
	l.Parent = parent
	return l
end
-- An icon with its picture and no IconKey: UIKit.SetIcon resolves the Theme row, then the key comes off again.
local function image(name: string, parent: Instance?, key: string?, props: { [string]: any }?): ImageLabel
	local i = make("ImageLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit })
	for k, v in props or {} do
		(i :: any)[k] = v
	end
	if key then
		UIKit.SetIcon(i, key)
	end
	i:SetAttribute("IconKey", nil)
	i.Parent = parent
	return i
end
-- The Locker panel's own surface (blue gradient, 12 px corner, 3 px border, studs), copied from LockerPanel.
local function surface(inst: GuiObject)
	inst.BackgroundColor3 = Color3.new(1, 1, 1)
	inst.BackgroundTransparency = 0
	for _, n in { "UIGradient", "UICorner", "Border", "StudOverlay" } do
		lp[n]:Clone().Parent = inst
	end
end
-- The kit's thick text, centred on a button's face (the CloseX layout: face middle 0.466, height 0.66).
local function label(button: Instance, value: string, tier: string?, props: { [string]: any }?): TextLabel
	local p = { Name = "Label", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.466),
		Size = UDim2.fromScale(0.92, 0.66), SizeTier = tier or "Small", Text = value, ZIndex = 2 }
	for k, v in props or {} do
		p[k] = v
	end
	return UIKit.ThickText(button, p)
end
-- A kit button, as ui/20-restyle's kitButton makes one: state gradient, corner, border, studs, TouchMin, KitPress.
local function kitButton(name: string, parent: Instance?, state: string, pos: UDim2, size: UDim2, value: string?, tier: string?, props: { [string]: any }?): TextButton
	local b = make("TextButton", { Name = name, Text = "", AutoButtonColor = true, BorderSizePixel = 0, Position = pos, Size = size })
	for k, v in props or {} do
		(b :: any)[k] = v
	end
	UIKit.SetButtonState(b, state)
	b.BackgroundTransparency = 0
	corner(b, Theme.Corners.Button)
	border(b, Theme.Strokes.Border.Button)
	for _, overlay in UIKit.Overlays(b, Theme.Kit.Price.Surface, Theme.Corners.Button) do
		overlay.Size = UDim2.fromScale(1, 1 - Theme.Kit.Price.LipLight)
	end
	make("UISizeConstraint", { Name = "TouchMin", MinSize = Vector2.new(44, 44), MaxSize = Vector2.new(math.huge, math.huge) }, b)
	b:SetAttribute("KitPress", true)
	if value then
		label(b, value, tier)
	end
	b.Parent = parent
	return b
end
-- The NEW dot on a group button or a chip (Wardrobe shows it while that group or chip holds a NEW card).
local function dot(parent: Instance)
	local d = frame("Dot", parent, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = BADGE, BackgroundTransparency = 0, Visible = false, ZIndex = 4 })
	pill(d)
	border(d, 1.5, WHITE)
end
local function textWidth(value: string, size: number): number
	local ok, v = pcall(function()
		return TS:GetTextSize(value, size, Enum.Font.FredokaOne, Vector2.new(2000, 200)).X
	end)
	return if ok then v else #value * size * 0.6
end

-- WardrobeList: the desktop column / the phone sheet, moved as one ---------------------------------------------------
local list = frame("WardrobeList", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8),
	Size = UDim2.new(0.31, 0, 1, -16), Visible = false, Active = true, ZIndex = 4 })
surface(list)
make("UISizeConstraint", { MinSize = Vector2.new(380, 0), MaxSize = Vector2.new(560, 10000) }, list)

local handle = make("TextButton", { Name = "Handle", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.5, -32, 0, -28), Size = UDim2.fromOffset(64, 44), Visible = false, ZIndex = 6 }, list)
local grip = frame("Grip", handle, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 5),
	BackgroundColor3 = WHITE, BackgroundTransparency = 0.15 })
pill(grip)

-- Header: the Locker title bar's own look (a copy), LOCKER and the wallet; StageControls.CloseButton sits at its right end
local fill = lp.TitleBarFill:Clone()
fill.Name = "HeaderFill"
fill.ZIndex = 1
fill.Parent = list
local header = lp.TitleBar:Clone()
header.Name = "Header"
header.CloseButton:Destroy()
header.Position = UDim2.fromOffset(0, 0)
header.Size = UDim2.new(1, 0, 0, 56)
header.ZIndex = 2
for _, d in header:GetDescendants() do
	d:SetAttribute("IconKey", nil)
	d:SetAttribute("Sample", nil)
end
header.Icon.AnchorPoint = Vector2.new(0, 0.5)
header.Icon.Position = UDim2.new(0, 6, 0.4285, 0)
header.Title.AnchorPoint = Vector2.new(0, 0.5)
header.Title.Position = UDim2.new(0, 56, 0.4285, 0)
header.Title.Size = UDim2.new(1, -298, 0.72, 0)
local wallet = header.WalletPills
wallet.AnchorPoint = Vector2.new(1, 0.5)
wallet.Position = UDim2.new(1, -58, 0.4285, 0)
wallet.Size = UDim2.fromOffset(176, 34)
for _, row in { { "Gold", "37,604" }, { "Gems", "2,680" } } do
	local pillFrame = wallet[row[1]]
	pillFrame.Icon.AnchorPoint = Vector2.new(0, 0.5)
	pillFrame.Icon.Position = UDim2.new(0, 4, 0.5, 0)
	pillFrame.Icon.Size = UDim2.fromOffset(24, 24)
	pillFrame.Amount.Position = UDim2.fromOffset(30, 3)
	pillFrame.Amount.Size = UDim2.new(1, -34, 1, -6)
	pillFrame.Amount.Text = row[2]
end
header.Parent = list
local line = lp.HeaderLine:Clone()
line.ZIndex = 3
line.Parent = list

-- Groups: Look, Name, Effects (TextButton: Icon, Label, Dot)
local groups = frame("Groups", list, { Position = UDim2.fromOffset(8, 62), Size = UDim2.new(1, -16, 0, 48), ZIndex = 3 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center }, groups)
for i, g in { { "LookTab", "Look", "Slot_Head" }, { "NameTab", "Name", "Slot_NameColor" }, { "EffectsTab", "Effects", "Slot_DropTrail" } } do
	local tab = kitButton(g[1], nil, if i == 1 then "Normal" else "Owned", UDim2.new(), UDim2.new(1 / 3, -4, 1, 0), nil, nil,
		{ LayoutOrder = i, ZIndex = 3 })
	image("Icon", tab, g[3], { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.466, 0), Size = UDim2.fromOffset(26, 26), ZIndex = 2 })
	label(tab, g[2], "Small", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 40, 0.466, 0), Size = UDim2.new(1, -46, 0.66, 0),
		TextXAlignment = Enum.TextXAlignment.Left })
	dot(tab)
	tab.Parent = groups
end

-- Sections: the 14 chips, one horizontal strip that scrolls (TextButton 44 tall, min 52 wide: Label, Dot)
local sections = make("ScrollingFrame", { Name = "Sections", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 114),
	Size = UDim2.new(1, -16, 0, 48), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 3, ScrollBarImageColor3 = WHITE,
	ScrollBarImageTransparency = 0.4, VerticalScrollBarInset = Enum.ScrollBarInset.None, ZIndex = 3 }, list)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center }, sections)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, sections)
local CHIPS = { -- Meta.Wardrobe.Groups order and ChipLabels; Look shows in the saved state (DefaultGroup Look, DefaultChip Skin)
	{ "Skin", "Skin", "Look" }, { "Hair", "Hair", "Look" }, { "Eyes", "Eyes", "Look" }, { "Head", "Hats", "Look" },
	{ "Outfit", "Outfit", "Look" }, { "Cape", "Cape", "Look" }, { "NameColor", "Name Color", "Name" }, { "Title", "Title", "Name" },
	{ "Frame", "Frame", "Name" }, { "KillMessage", "Kill Message", "Name" }, { "DropTrail", "Drop Trail", "Effects" },
	{ "KillFx", "Kill Effect", "Effects" }, { "Aura", "Aura", "Effects" }, { "WinFx", "Win Effect", "Effects" },
}
for i, c in CHIPS do
	local width = math.max(52, math.ceil(textWidth(c[2], 16) / 0.92) + 14)
	local chip = kitButton(c[1] .. "Chip", nil, if i == 1 then "Normal" else "Owned", UDim2.new(), UDim2.fromOffset(width, 44), c[2], "Small",
		{ LayoutOrder = i, Visible = c[3] == "Look", ZIndex = 3 })
	chip.TouchMin.MinSize = Vector2.new(52, 44)
	chip.Label.UITextSizeConstraint.MaxTextSize = 16
	dot(chip)
	chip.Parent = sections
end

text("RoomHint", list, "Your body and clothes", 15, { Position = UDim2.fromOffset(12, 164), Size = UDim2.new(1, -24, 0, 24), TextColor3 = DIM, ZIndex = 3 })

-- CardGrid: two columns of ItemCard_<Id> at run time (cloned from Templates.WardrobeCard)
local grid = make("ScrollingFrame", { Name = "CardGrid", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 192),
	Size = UDim2.new(1, -16, 1, -388), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = WHITE, ScrollBarImageTransparency = 0.4,
	ZIndex = 3 }, list)
make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, grid)
make("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 86), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	FillDirection = Enum.FillDirection.Horizontal }, grid)

-- TryOnTray: TrayChip_<Slot> at run time, then WearAllButton
local tray = frame("TryOnTray", list, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -140), Size = UDim2.new(1, -16, 0, 52),
	BackgroundColor3 = PILL, BackgroundTransparency = 0.08, ZIndex = 3 })
corner(tray, 10)
border(tray, Theme.Strokes.Border.Pill)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Center }, tray)
make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, tray)
-- TraySpacer grows into the free width, so the chips sit left and Wear all sits at the tray's right end (the board's tray)
local spacer = frame("TraySpacer", tray, { LayoutOrder = 999, Size = UDim2.fromOffset(0, 44) })
make("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }, spacer)
kitButton("WearAllButton", tray, "Normal", UDim2.new(), UDim2.fromOffset(132, 44), "Wear all (2)", "Small", { LayoutOrder = 1000, ZIndex = 3 })

-- ActionBar: what this item is and what to do now
local bar = frame("ActionBar", list, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 132), ZIndex = 3 })
text("ItemName", bar, "Red Cape", 17, { Position = UDim2.fromOffset(4, 6), Size = UDim2.new(0.5, -12, 0, 24), ZIndex = 3 })
text("ItemLine", bar, "Common · owned", 14, { Position = UDim2.fromOffset(4, 32), Size = UDim2.new(0.5, -12, 0, 20), TextColor3 = DIM, ZIndex = 3 })
text("ItemNote", bar, "", 14, { Position = UDim2.fromOffset(4, 54), Size = UDim2.new(0.5, -12, 0, 72), TextColor3 = DIM, TextWrapped = true,
	TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3 })
kitButton("MainButton", bar, "Normal", UDim2.new(1, 0, 0, 8), UDim2.new(0.5, -4, 0, 56), "Wear", "Body", { AnchorPoint = Vector2.new(1, 0), ZIndex = 3 })
kitButton("SecondaryButton", bar, "Owned", UDim2.new(1, 0, 0, 72), UDim2.new(0.5, -4, 0, 44), "Back to mine", "Small", { AnchorPoint = Vector2.new(1, 0), ZIndex = 3 })

-- WardrobeOffer: K2's sheet, built empty and hidden; it takes WardrobeList's footprint --------------------------------
local offer = frame("WardrobeOffer", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0.31, 0, 1, -16),
	Visible = false, Active = true, ZIndex = 5 })
surface(offer)
make("UISizeConstraint", { MinSize = Vector2.new(380, 0), MaxSize = Vector2.new(560, 10000) }, offer)
offer:SetAttribute("OfferSource", "")
offer:SetAttribute("OfferId", "")
offer:SetAttribute("Prompted", true)
offer:SetAttribute("OpenedFrom", "")
kitButton("BackButton", offer, "Owned", UDim2.fromOffset(8, 8), UDim2.fromOffset(44, 44), "<", "Small", { ZIndex = 3 })
text("OfferName", offer, "", 17, { Position = UDim2.fromOffset(60, 8), Size = UDim2.new(1, -124, 0, 26), ZIndex = 3 })
text("OfferLine", offer, "", 14, { Position = UDim2.fromOffset(60, 34), Size = UDim2.new(1, -124, 0, 20), TextColor3 = DIM, ZIndex = 3 })
local chips = frame("Chips", offer, { Position = UDim2.fromOffset(8, 64), Size = UDim2.new(1, -16, 0, 194), ZIndex = 3 })
make("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chips)
for i = 1, 4 do
	local c = frame("Chip" .. i, chips, { LayoutOrder = i, Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = PILL, BackgroundTransparency = 0.2, ZIndex = 3 })
	corner(c, 8)
	border(c, Theme.Strokes.Border.Pill)
	image("Icon", c, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(34, 34), ZIndex = 3 })
	text("Label", c, "", 15, { Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -136, 1, 0), ZIndex = 3 })
	text("State", c, "", 14, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0, 80, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = DIM, ZIndex = 3 })
end
local priceRow = frame("PriceRow", offer, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 108), ZIndex = 3 })
kitButton("GemButton", priceRow, "AffordableGems", UDim2.new(), UDim2.new(1, 0, 0, 56), "", "Body", { Visible = false, ZIndex = 3 })
kitButton("RobuxButton", priceRow, "Normal", UDim2.new(), UDim2.new(1, 0, 0, 56), "", "Body", { Visible = false, ZIndex = 3 })
local alt = make("TextButton", { Name = "AltLink", Text = "", AutoButtonColor = true, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 0, 44), Visible = false, ZIndex = 3 }, priceRow)
make("UISizeConstraint", { Name = "TouchMin", MinSize = Vector2.new(44, 44), MaxSize = Vector2.new(math.huge, math.huge) }, alt)
label(alt, "", "Small")

-- StageControls: over the free stage, above WardrobeList (inactive, so drags on the stage reach the room) -----------
local controls = frame("StageControls", nil, { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1), Visible = false, Active = false, ZIndex = 6 })
UIKit.CloseX(controls, { Position = UDim2.new(1, -14, 0, 14), ZIndex = 3 }) -- 46 x 44 at the list header's right end
-- Front / Side / Back: desktop 96 x 44 pills, 8 apart, centred under the free area (its centre is about 0.345 W at a 0.31 list)
for k, b in { { "FrontButton", "Front", "Normal" }, { "SideButton", "Side", "Owned" }, { "BackButton", "Back", "Owned" } } do
	kitButton(b[1], controls, b[3], UDim2.new(0.345, -4 + (k - 2) * 104, 1, -60), UDim2.fromOffset(96, 44), b[2], "Small",
		{ AnchorPoint = Vector2.new(0.5, 0), ZIndex = 3 })
end
-- "In a match as <class>": Look group only, off by default. State is the switch: "Off"/"On" on a grey/lime pill.
local matchLook = make("TextButton", { Name = "MatchLookToggle", Text = "", AutoButtonColor = true, BorderSizePixel = 0,
	Position = UDim2.new(0, 16, 1, -60), Size = UDim2.fromOffset(220, 44), BackgroundColor3 = PILL, BackgroundTransparency = 0.25, ZIndex = 3 })
pill(matchLook)
border(matchLook, Theme.Strokes.Border.Pill)
make("UISizeConstraint", { Name = "TouchMin", MinSize = Vector2.new(44, 44), MaxSize = Vector2.new(math.huge, math.huge) }, matchLook)
matchLook:SetAttribute("KitPress", true)
local state = text("State", matchLook, "Off", 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(48, 28),
	BackgroundTransparency = 0, BackgroundColor3 = OFF, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
pill(state)
border(state, 2)
text("Label", matchLook, "In a match as Brawler", 15, { Position = UDim2.fromOffset(64, 0), Size = UDim2.new(1, -72, 1, 0), ZIndex = 4 })
matchLook.Parent = controls
-- TurnHint: the contract's row puts it at the centre of the free area (H/2 - 30 is that centre at the Side free rect)
local hint = text("TurnHint", controls, "Drag to turn you", 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.345, -4, 0.5, -30),
	Size = UDim2.fromOffset(200, 40), BackgroundTransparency = 0.3, BackgroundColor3 = PILL, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
pill(hint)
-- FeedLine: a copy of MatchHud.KillFeed.Line1 at the feed's saved place (top centre), in KillMine yellow
local feed = feedSource:Clone()
feed.Name = "FeedLine"
for k in feed:GetAttributes() do
	feed:SetAttribute(k, nil)
end
feed.Visible = false
feed.AnchorPoint = Vector2.new(0.5, 0)
feed.Position = UDim2.new(0.5, 0, 0, 4)
feed.Size = UDim2.new(0.31, 0, 0, 0)
feed.AutomaticSize = Enum.AutomaticSize.Y
feed.TextColor3 = Theme.Colors.KillMine
feed.Text = "You sent Practice Dummy flying"
feed.ZIndex = 3
make("UISizeConstraint", { MinSize = Vector2.new(260, 0), MaxSize = Vector2.new(480, math.huge) }, feed)
feed.Parent = controls

-- Templates.WardrobeCard: today's ItemCard look (a copy), inner layout in Scale for 189 x 86 and 134 x 56 ------------------
local card = templates.ItemCard:Clone()
card.Name = "WardrobeCard"
card.Visible = false
card.Size = UDim2.fromOffset(189, 86)
for _, d in card:GetDescendants() do
	d:SetAttribute("IconKey", nil)
	d:SetAttribute("Sample", nil)
end
card:SetAttribute("Sample", nil)
local cardIcon = card.Icon
cardIcon.Position = UDim2.fromScale(0.032, 0.07)
cardIcon.Size = UDim2.fromScale(0.28, 0.72)
make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width }, cardIcon)
cardIcon.Lock.Image = cardIcon.Lock.Image -- keeps its picture; only the IconKey went
card.ItemName.Position = UDim2.fromScale(0.34, 0.05)
card.ItemName.Size = UDim2.fromScale(0.62, 0.3)
card.ItemName.Text = "Red Cape"
card.Rarity.Position = UDim2.fromScale(0.34, 0.36)
card.Rarity.Size = UDim2.fromScale(0.62, 0.26)
card.Rarity.Text = "Common"
card.State.Position = UDim2.fromScale(0.34, 0.66)
card.State.Size = UDim2.fromScale(0.62, 0.28)
card.State.Text = "Owned"
card.State.TextColor3 = DIM
local newBadge = text("NewBadge", card, "NEW", 14, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(40, 18),
	BackgroundTransparency = 0, BackgroundColor3 = BADGE, TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ZIndex = 4 })
pill(newBadge)
card.Parent = templates

-- Parent last, in draw order: list (4), offer (5), stage controls (6) ---------------------------------------------------
list.Parent = lp
offer.Parent = lp
controls.Parent = lp

-- Verify (read-only) ------------------------------------------------------------------------------------------------------
local problems = {}
local afterCount, afterPrint = fingerprint()
if afterCount ~= beforeCount or afterPrint ~= beforePrint then
	table.insert(problems, string.format("today's Locker changed (%d -> %d rows)", beforeCount, afterCount))
end
local roots = { list, controls, offer, card }
local lookups = {}
for _, n in OLD_LOOKUPS do
	lookups[n] = true
end
local buttons, labels, counts = 0, 0, {}
for _, root in roots do
	counts[root.Name] = #root:GetDescendants()
	for _, d in { root, table.unpack(root:GetDescendants()) } do
		if lookups[d.Name] then
			table.insert(problems, "old lookup name " .. d:GetFullName())
		end
		if d:GetAttribute("IconKey") ~= nil or d:GetAttribute("Sample") ~= nil then
			table.insert(problems, "IconKey/Sample on " .. d:GetFullName())
		end
		if d:IsA("TextBox") or d:IsA("LuaSourceContainer") or d:IsA("Sound") or d.Name == "KitFamily" or d.Name == "KitStandIn" then
			table.insert(problems, "forbidden " .. d.ClassName .. " " .. d:GetFullName())
		end
		if d:IsA("GuiButton") then
			buttons += 1
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			labels += 1
			local c = d:FindFirstChildOfClass("UITextSizeConstraint")
			local least = if d.TextScaled then (if c then c.MinTextSize else 1) else d.TextSize
			if (d.Text ~= "" or d:IsA("TextLabel")) and least < 14 and not (d:IsA("TextButton") and d.Text == "") then
				table.insert(problems, string.format("text %d px: %s", least, d:GetFullName()))
			end
		end
	end
	if root.Visible then
		table.insert(problems, root.Name .. " saved visible")
	end
end
for _, n in { "BackButton", "OfferName", "OfferLine", "Chips", "PriceRow" } do
	if not offer:FindFirstChild(n) then table.insert(problems, "WardrobeOffer." .. n .. " missing") end
end
for i = 1, 4 do
	local c = offer.Chips:FindFirstChild("Chip" .. i)
	if not (c and c:FindFirstChild("Icon") and c:FindFirstChild("Label") and c:FindFirstChild("State")) then
		table.insert(problems, "WardrobeOffer.Chips.Chip" .. i)
	end
end
for _, n in { "RobuxButton", "GemButton", "AltLink" } do
	local b = offer.PriceRow:FindFirstChild(n)
	if not (b and b:FindFirstChild("Label") and not b.Visible) then table.insert(problems, "WardrobeOffer.PriceRow." .. n) end
end

-- Arithmetic check of the saved Side layout (no frames): every button 44 x 44 or more, every shown box inside the content.
local function resolve(obj: GuiObject, at: Vector2, size: Vector2): (Vector2, Vector2)
	local s = obj.Size
	local w, h = s.X.Scale * size.X + s.X.Offset, s.Y.Scale * size.Y + s.Y.Offset
	if obj.SizeConstraint == Enum.SizeConstraint.RelativeYY then
		w = s.X.Scale * size.Y + s.X.Offset
	end
	for _, c in obj:GetChildren() do
		if c:IsA("UISizeConstraint") then
			w, h = math.clamp(w, c.MinSize.X, c.MaxSize.X), math.clamp(h, c.MinSize.Y, c.MaxSize.Y)
		end
	end
	local a = obj:FindFirstChildOfClass("UIAspectRatioConstraint")
	if a then
		if w / h > a.AspectRatio then w = h * a.AspectRatio else h = w / a.AspectRatio end
	end
	local p = obj.Position
	local x = at.X + p.X.Scale * size.X + p.X.Offset - obj.AnchorPoint.X * w
	local y = at.Y + p.Y.Scale * size.Y + p.Y.Offset - obj.AnchorPoint.Y * h
	return Vector2.new(x, y), Vector2.new(w, h)
end
local function check(W: number, H: number): (number, number, string)
	local small, outside, worst = 0, 0, {}
	local function walk(obj: GuiObject, at: Vector2, size: Vector2, laidOut: boolean, shown: boolean)
		local p, s = resolve(obj, at, size)
		if obj:IsA("GuiButton") and (s.X < 44 - 1e-6 or s.Y < 44 - 1e-6) then
			small += 1
			table.insert(worst, string.format("%s %dx%d", obj.Name, s.X, s.Y))
		end
		if shown and obj.Visible and not laidOut and (p.X < -0.5 or p.Y < -0.5 or p.X + s.X > W + 0.5 or p.Y + s.Y > H + 0.5) then
			outside += 1
			table.insert(worst, string.format("%s outside (%d,%d %dx%d)", obj.Name, p.X, p.Y, s.X, s.Y))
		end
		local layout = obj:FindFirstChildOfClass("UIListLayout") or obj:FindFirstChildOfClass("UIGridLayout")
		for _, c in obj:GetChildren() do
			if c:IsA("GuiObject") then
				walk(c, p, s, layout ~= nil, shown and obj.Visible)
			end
		end
	end
	local content = Vector2.new(W, H)
	for _, root in { list, controls } do
		walk(root, Vector2.zero, content, false, true) -- the room shows both containers
	end
	walk(offer, Vector2.zero, content, false, true)
	walk(card, Vector2.zero, content, true, false)
	return small, outside, table.concat(worst, "; ")
end
local checks = {}
for _, vp in { { 1920, 1022 }, { 1280, 662 } } do -- desktop content (CoreUISafeInsets: the top bar band is outside it)
	local small, outside, worst = check(vp[1], vp[2])
	table.insert(checks, string.format("%dx%d small %d outside %d%s", vp[1], vp[2], small, outside, if worst ~= "" then " (" .. worst .. ")" else ""))
	if small + outside > 0 then
		table.insert(problems, "layout " .. vp[1] .. "x" .. vp[2])
	end
end

local made = {}
for _, n in ROOM do
	if lp:FindFirstChild(n) then table.insert(made, "LockerPanel." .. n) end
end
if templates:FindFirstChild("WardrobeCard") then table.insert(made, "Templates.WardrobeCard") end
return string.format(
	"created %d/4: %s\nHubPanels descendants %d before, %d without the room, %d after (+%d): WardrobeList %d, StageControls %d, WardrobeOffer %d, WardrobeCard %d; %d buttons, %d text labels\nLockerPanel/Templates existing rows %d before, %d after, %s\nSide layout: %s\nproblems: %s",
	#made, table.concat(made, ", "), hubBefore, hubBase, #hp:GetDescendants(), #hp:GetDescendants() - hubBase, counts.WardrobeList + 1,
	counts.StageControls + 1, counts.WardrobeOffer + 1, counts.WardrobeCard + 1, buttons, labels, beforeCount, afterCount,
	if afterPrint == beforePrint then "byte-identical" else "CHANGED", table.concat(checks, " | "),
	if #problems == 0 then "none" else table.concat(problems, "; "))
