assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (the story, "The Forever Loop"), luau-scripter run S6, UI chunk 1 of 3:
-- StarterGui.TitleGui exactly per the story spec's UI Brief (reports/c4/roblox-architect-story.md):
-- the Backdrop, the Title (Logo, StoryButton, ArenaButton, TourButton, Status), the StoryMenu
-- (Heading, Status, Cards > CardTemplate, Footer) and the TourLog (Heading, BackButton, Tabs >
-- TabTemplate, Pages > PageTemplate > Panels > PanelTemplate, Records > RecordsList > RecordTemplate).
-- Replaces TitleGui whole (StoryClient wires it and shows it; it ships Enabled false). Glass style
-- from Balance.Ui, words from Content.Copy (StoryClient writes them again), Scale sizes at the
-- 844x390 reference with UISizeConstraint caps, fixed TextSize >= Ui.MinTextPx (TextScaled false),
-- every button at least Ui.MinTargetPx square, no TextBox, the top 58 px band and the bottom-right
-- 180 x 180 zone (x >= 0.787, y >= 0.538) clear. Two notes against the brief: Title.Status is 0.56
-- wide (0.6 would cross the reserved corner by 0.013), and StoryMenu has a Status line too (the
-- menu's LIVE ARENA reports "connecting" or "door stuck" while DropGui's toasts are off). A Tour Log
-- page's rows are pixel heights inside the scrolling Pages list (AutomaticSize). Idempotent.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- A fresh require (the Edit VM caches a module required before an edit).
local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Ui = Balance.Ui
local Palette = Content.Palette

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
local function copy(key)
	local text = Content.Copy[key]
	assert(type(text) == "string", "Content.Copy." .. key .. " is missing")
	return text
end
local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local GLASS = Color3.fromHex(Ui.GlassColor)
local STROKE = Color3.fromHex(Ui.GlassStroke)
local TEXT = Color3.fromHex(Ui.TextColor)
local BOLD = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local REGULAR = Font.new(Ui.FontLabels, Enum.FontWeight.Regular)
local LOGO = Font.new(Ui.FontNumbers, Enum.FontWeight.Regular)
local MIN_TARGET = Vector2.new(Ui.MinTargetPx, Ui.MinTargetPx)
local BIG = Vector2.new(math.huge, math.huge)
-- The UI Brief's sizes (px at 844x390) and the menu's layout.
local LOGO_SIZE = 40
local BUTTON_LABEL_SIZE = 24
local SUB_SIZE = 14
local LABEL_SIZE = 16
local HEADING_SIZE = 22
local SMALL_SIZE = 14
local BACKDROP_TRANSPARENCY = 0.35
local LOGO_STROKE = 2
local BUTTON_MAX = Vector2.new(460, 72)
local PAGE_GAP_PX = 6
local PANEL_HEIGHT_PX = 48
local PORTRAIT_PX = 40
local ROW_PX = 22
for _, size in { SUB_SIZE, SMALL_SIZE, LABEL_SIZE } do
	assert(size >= Ui.MinTextPx, "a TitleGui text size is below Ui.MinTextPx")
end

local function corner(object, radius)
	new("UICorner", { Name = "Corner", CornerRadius = radius or UDim.new(0, Ui.CornerPx) }, object)
	return object
end
local function stroke(object, colour)
	new("UIStroke", {
		Name = "Stroke",
		Color = colour or STROKE,
		Thickness = Ui.GlassStrokeThickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end
local function glass(object, colour)
	object.BackgroundColor3 = GLASS
	object.BackgroundTransparency = Ui.GlassTransparency
	object.BorderSizePixel = 0
	corner(object)
	stroke(object, colour)
	return object
end
local function frame(name, props, parent)
	local object = new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local function label(name, text, font, size, props, parent)
	local object = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Text = text,
		FontFace = font,
		TextSize = size,
		TextScaled = false,
		TextWrapped = true,
		RichText = false,
		TextColor3 = TEXT,
	})
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local function button(name, text, size, props, parent, strokeColour)
	local object = glass(new("TextButton", {
		Name = name,
		AutoButtonColor = false,
		Text = text,
		FontFace = BOLD,
		TextSize = size,
		TextScaled = false,
		TextWrapped = true,
		RichText = false,
		TextColor3 = TEXT,
		Selectable = true,
	}), strokeColour)
	new("UISizeConstraint", { Name = "SizeLimit", MinSize = MIN_TARGET, MaxSize = BIG }, object)
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local function list(parent, direction, padding, horizontal)
	return new("UIListLayout", {
		Name = "Layout",
		FillDirection = direction,
		Padding = padding,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = horizontal or Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, parent)
end

local old = StarterGui:FindFirstChild("TitleGui")
if old then
	old:Destroy()
end
local gui = new("ScreenGui", {
	Name = "TitleGui",
	DisplayOrder = 5,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
})
gui:SetAttribute("TitleState", "Hidden") -- StoryClient's test hook

-- Backdrop: eats every tap, so none reaches TapGui.TapZone under it.
frame("Backdrop", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = BACKDROP_TRANSPARENCY,
	Active = true,
	ZIndex = 1,
}, gui)

-- Title ---------------------------------------------------------------------------------------------
local title = frame("Title", { Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 2 }, gui)
local logo = label("Logo", copy("TitleLogo"), LOGO, LOGO_SIZE, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.24),
	Size = UDim2.fromScale(0.6, 0.14),
	TextColor3 = hex("ChromeWhite"),
	TextWrapped = false,
	ZIndex = 3,
}, title)
new("UIStroke", {
	Name = "Stroke",
	Color = hex("AuraMagenta"),
	Thickness = LOGO_STROKE,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
}, logo)

local function bigButton(name, y, labelKey, subKey, strokeColour)
	local object = button(name, "", BUTTON_LABEL_SIZE, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, y),
		Size = UDim2.fromScale(0.42, 0.16),
		ZIndex = 3,
	}, title, strokeColour)
	object.SizeLimit.MaxSize = BUTTON_MAX
	label("Label", copy(labelKey), BOLD, BUTTON_LABEL_SIZE, {
		Position = UDim2.fromScale(0.04, 0.04),
		Size = UDim2.fromScale(0.92, 0.56),
		TextWrapped = false,
		ZIndex = 4,
	}, object)
	label("Sub", copy(subKey), REGULAR, SUB_SIZE, {
		Position = UDim2.fromScale(0.04, 0.6),
		Size = UDim2.fromScale(0.92, 0.36),
		TextColor3 = hex("ChromeShade"),
		TextWrapped = false,
		ZIndex = 4,
	}, object)
	return object
end
bigButton("StoryButton", 0.47, "TitleStoryStart", "TitleStorySub", hex("PerfectGold"))
bigButton("ArenaButton", 0.66, "TitleArena", "TitleArenaSub", nil)
button("TourButton", copy("TitleTour"), LABEL_SIZE, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.82),
	Size = UDim2.fromScale(0.22, 0.11),
	ZIndex = 3,
}, title)
label("Status", copy("TitleConnecting"), REGULAR, SMALL_SIZE, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.93),
	Size = UDim2.fromScale(0.56, 0.06),
	Visible = false,
	ZIndex = 3,
}, title)

-- StoryMenu ------------------------------------------------------------------------------------------
local function panel(name)
	local object = glass(frame(name, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.43, 0.5),
		Size = UDim2.fromScale(0.7, 0.62),
		Visible = false,
		Active = true,
		ZIndex = 2,
	}, gui))
	label("Heading", "", BOLD, HEADING_SIZE, {
		Position = UDim2.fromScale(0.03, 0.03),
		Size = UDim2.fromScale(0.5, 0.11),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = false,
		ZIndex = 3,
	}, object)
	return object
end
local menu = panel("StoryMenu")
menu.Heading.Text = copy("MenuTitle")
label("Status", "", REGULAR, SMALL_SIZE, {
	Position = UDim2.fromScale(0.55, 0.03),
	Size = UDim2.fromScale(0.42, 0.11),
	TextXAlignment = Enum.TextXAlignment.Right,
	Visible = false,
	ZIndex = 3,
}, menu)
local cards = frame("Cards", {
	Position = UDim2.fromScale(0.03, 0.16),
	Size = UDim2.fromScale(0.94, 0.62),
	ZIndex = 3,
}, menu)
list(cards, Enum.FillDirection.Horizontal, UDim.new(0.01, 0))
local card = glass(frame("CardTemplate", {
	Size = UDim2.fromScale(0.18, 1),
	Visible = false,
	ZIndex = 3,
}, cards))
label("ChapterLabel", "", BOLD, SMALL_SIZE, {
	Position = UDim2.fromScale(0.06, 0.03),
	Size = UDim2.fromScale(0.88, 0.12),
	TextColor3 = hex("PerfectGold"),
	TextWrapped = false,
	ZIndex = 4,
}, card)
label("NameLabel", "", BOLD, LABEL_SIZE, {
	Position = UDim2.fromScale(0.06, 0.16),
	Size = UDim2.fromScale(0.88, 0.17),
	ZIndex = 4,
}, card)
label("StateLabel", "", REGULAR, SMALL_SIZE, {
	Position = UDim2.fromScale(0.06, 0.34),
	Size = UDim2.fromScale(0.88, 0.32),
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 4,
}, card)
button("PlayButton", copy("MenuPlay"), LABEL_SIZE, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.97),
	Size = UDim2.fromScale(0.86, 0.28),
	Visible = false,
	ZIndex = 4,
}, card, hex("PerfectGold"))
local footer = frame("Footer", {
	Position = UDim2.fromScale(0.03, 0.8),
	Size = UDim2.fromScale(0.94, 0.18),
	ZIndex = 3,
}, menu)
list(footer, Enum.FillDirection.Horizontal, UDim.new(0.02, 0), Enum.HorizontalAlignment.Center)
for order, row in { { "FreePlayButton", "MenuFreePlay" }, { "TourButton", "TitleTour" }, { "ArenaButton", "MenuArena" } } do
	button(row[1], copy(row[2]), LABEL_SIZE, {
		Size = UDim2.fromScale(0.3, 1),
		LayoutOrder = order,
		ZIndex = 4,
	}, footer)
end

-- TourLog ----------------------------------------------------------------------------------------------
local tour = panel("TourLog")
tour.Heading.Text = copy("TourTitle")
button("BackButton", copy("TourBack"), LABEL_SIZE, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.97, 0.03),
	Size = UDim2.fromScale(0.18, 0.11),
	ZIndex = 3,
}, tour)
local tabs = frame("Tabs", {
	Position = UDim2.fromScale(0.03, 0.16),
	Size = UDim2.fromScale(0.62, 0.18),
	ZIndex = 3,
}, tour)
list(tabs, Enum.FillDirection.Horizontal, UDim.new(0.01, 0))
button("TabTemplate", "", SMALL_SIZE, {
	Size = UDim2.fromScale(0.19, 1),
	Visible = false,
	ZIndex = 4,
}, tabs)
local pages = new("ScrollingFrame", {
	Name = "Pages",
	Position = UDim2.fromScale(0.03, 0.36),
	Size = UDim2.fromScale(0.62, 0.61),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = PAGE_GAP_PX,
	ScrollBarImageColor3 = STROKE,
	Active = true,
	ZIndex = 3,
}, tour)
list(pages, Enum.FillDirection.Vertical, UDim.new(0, PAGE_GAP_PX))
local page = frame("PageTemplate", {
	Size = UDim2.new(1, -PAGE_GAP_PX * 2, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	Visible = false,
	ZIndex = 3,
}, pages)
label("SceneTitle", "", BOLD, LABEL_SIZE, {
	Size = UDim2.new(1, -96, 0, ROW_PX),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextWrapped = false,
	ZIndex = 4,
}, page)
label("UnseenLabel", copy("TourUnseen"), REGULAR, SMALL_SIZE, {
	Position = UDim2.fromOffset(0, ROW_PX + 2),
	Size = UDim2.new(1, 0, 0, ROW_PX),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = hex("ChromeShade"),
	Visible = false,
	ZIndex = 4,
}, page)
button("WatchButton", copy("TourWatch"), SMALL_SIZE, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromOffset(90, Ui.MinTargetPx),
	Visible = false,
	ZIndex = 4,
}, page, hex("PerfectGold"))
label("WatchNote", copy("TourWatchInStory"), REGULAR, SMALL_SIZE, {
	Position = UDim2.fromOffset(0, ROW_PX + 2),
	Size = UDim2.new(1, -96, 0, ROW_PX),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = hex("ChromeShade"),
	Visible = false,
	ZIndex = 4,
}, page)
local panels = frame("Panels", {
	Position = UDim2.fromOffset(0, Ui.MinTargetPx + 4),
	Size = UDim2.fromScale(1, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	ZIndex = 4,
}, page)
new("UIGridLayout", {
	Name = "Grid",
	CellSize = UDim2.new(0.49, 0, 0, PANEL_HEIGHT_PX),
	CellPadding = UDim2.new(0.02, 0, 0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
	FillDirectionMaxCells = 2,
}, panels)
local panelTemplate = corner(frame("PanelTemplate", {
	BackgroundColor3 = GLASS,
	BackgroundTransparency = Ui.GlassTransparency,
	Visible = false,
	ZIndex = 4,
}, panels), UDim.new(0, 6))
corner(frame("Portrait", {
	Position = UDim2.fromOffset(4, 4),
	Size = UDim2.fromOffset(PORTRAIT_PX, PORTRAIT_PX),
	BackgroundColor3 = hex("StagePurple"),
	BackgroundTransparency = 0,
	ClipsDescendants = true,
	ZIndex = 5,
}, panelTemplate), UDim.new(0, 6))
label("Line", "", REGULAR, SMALL_SIZE, {
	Position = UDim2.fromOffset(PORTRAIT_PX + 8, 2),
	Size = UDim2.new(1, -(PORTRAIT_PX + 10), 1, -4),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 5,
}, panelTemplate)
local records = frame("Records", {
	Position = UDim2.fromScale(0.67, 0.16),
	Size = UDim2.fromScale(0.3, 0.81),
	ZIndex = 3,
}, tour)
label("RecordsTitle", copy("TourRecords"), BOLD, SMALL_SIZE, {
	Size = UDim2.new(1, 0, 0, ROW_PX),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = hex("PerfectGold"),
	TextWrapped = false,
	ZIndex = 4,
}, records)
local recordsList = frame("RecordsList", {
	Position = UDim2.fromOffset(0, ROW_PX + 4),
	Size = UDim2.new(1, 0, 1, -(ROW_PX + 4)),
	ZIndex = 4,
}, records)
list(recordsList, Enum.FillDirection.Vertical, UDim.new(0, 4))
label("RecordTemplate", "", REGULAR, SMALL_SIZE, {
	Size = UDim2.new(1, 0, 0, ROW_PX * 2),
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
	ZIndex = 4,
}, recordsList)

gui.Parent = StarterGui

-- Read back: the tree the code binds, no TextBox, every button's minimum target.
local need = {
	"Backdrop", "Title.Logo", "Title.StoryButton.Label", "Title.StoryButton.Sub", "Title.ArenaButton.Label",
	"Title.ArenaButton.Sub", "Title.TourButton", "Title.Status", "StoryMenu.Heading", "StoryMenu.Status",
	"StoryMenu.Cards.CardTemplate.ChapterLabel", "StoryMenu.Cards.CardTemplate.NameLabel",
	"StoryMenu.Cards.CardTemplate.StateLabel", "StoryMenu.Cards.CardTemplate.PlayButton",
	"StoryMenu.Footer.FreePlayButton", "StoryMenu.Footer.TourButton", "StoryMenu.Footer.ArenaButton",
	"TourLog.Heading", "TourLog.BackButton", "TourLog.Tabs.TabTemplate", "TourLog.Pages.PageTemplate.SceneTitle",
	"TourLog.Pages.PageTemplate.UnseenLabel", "TourLog.Pages.PageTemplate.WatchButton",
	"TourLog.Pages.PageTemplate.WatchNote", "TourLog.Pages.PageTemplate.Panels.PanelTemplate.Portrait",
	"TourLog.Pages.PageTemplate.Panels.PanelTemplate.Line", "TourLog.Records.RecordsTitle",
	"TourLog.Records.RecordsList.RecordTemplate",
}
local missing = {}
for _, path in need do
	local node = StarterGui.TitleGui
	for _, name in string.split(path, ".") do
		node = node and node:FindFirstChild(name)
	end
	if node == nil then
		table.insert(missing, path)
	end
end
local buttons, boxes, small = 0, 0, 0
for _, object in StarterGui.TitleGui:GetDescendants() do
	if object:IsA("TextBox") then
		boxes += 1
	elseif object:IsA("GuiButton") then
		buttons += 1
		local limit = object:FindFirstChildOfClass("UISizeConstraint")
		if limit == nil or limit.MinSize.X < Ui.MinTargetPx or limit.MinSize.Y < Ui.MinTargetPx then
			if not (object.Name == "WatchButton" and object.Size.Y.Offset >= Ui.MinTargetPx) then
				small += 1
			end
		end
	end
end
local descendants = #StarterGui.TitleGui:GetDescendants()
return string.format(
	"TitleGui built: %d descendants, %d buttons (%d under 44 px), %d TextBox; missing: %s; Enabled=%s DisplayOrder=%d",
	descendants,
	buttons,
	small,
	boxes,
	if #missing == 0 then "none" else table.concat(missing, ", "),
	tostring(StarterGui.TitleGui.Enabled),
	StarterGui.TitleGui.DisplayOrder
)
