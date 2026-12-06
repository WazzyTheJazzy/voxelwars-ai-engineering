-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 4 of 7: the satchel's five-tab row and
-- RibbonsTab, Pages.RibbonsPage, and IndexPage.LooksNote, exactly as run in Studio (one execute_luau call, Edit; split at
-- the do-blocks if a call times out). Run after files 1-3; v2-d2-07-fixes.luau sets the Heaviest portrait box.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 8: the five-tab row (board #4): 14-18 px labels, 24 px icons, 44 px targets, clear of the close button
	local satchel = game.StarterGui.SatchelGui.Satchel
	local tabs = satchel.Tabs
	assert(tabs:FindFirstChild("RibbonsTab") == nil, "RibbonsTab exists")
	tabs.Position = UDim2.new(0.0163, 0, tabs.Position.Y.Scale, tabs.Position.Y.Offset)
	tabs.Size = UDim2.new(0.9, 0, tabs.Size.Y.Scale, tabs.Size.Y.Offset)
	tabs:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0.009, 0)
	local gift = tabs.GiftTab
	local rib = gift:Clone()
	rib.Name = "RibbonsTab"
	rib.LayoutOrder = 5
	rib.Icon.Image = "rbxassetid://82205969881683" -- Portraits.Items.Contest_1st
	rib.Label.Text = "Ribbons" -- Copy.TabRibbons
	rib.Dot.Visible = false
	rib.Face.BackgroundColor3 = Color3.fromHex("#6e4527")
	rib.Face.BottomCover.BackgroundColor3 = Color3.fromHex("#6e4527")
	rib.Label.TextColor3 = Color3.fromHex("#fff3dc")
	rib.Label.Outline.Enabled = true
	rib.Parent = tabs
	local widths = { SeedsTab = 84, IndexTab = 81, TreatsTab = 90, GiftTab = 70, RibbonsTab = 100 }
	local ROW = 441
	for name, w in widths do
		local tab = tabs[name]
		tab.Size = UDim2.new(w / ROW, 0, 1, 0)
		local icon = tab.Icon
		icon.Size = UDim2.new(0, 0, 0.545, 0)
		icon.Position = UDim2.new(3 / w, 0, 0.52, 0)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		local label = tab.Label
		label.Position = UDim2.new(30 / w, 0, 0.55, 0)
		label.Size = UDim2.new((w - 34) / w, 0, 0.4, 0)
		label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 18
	end
end

do -- chunk 9: Pages.RibbonsPage: titles and the six-ribbon Ladder (A10)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
	local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local pages = game.StarterGui.SatchelGui.Satchel.Pages
	assert(pages:FindFirstChild("RibbonsPage") == nil, "RibbonsPage exists")
	local page = make("Frame", { Name = "RibbonsPage", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, nil)
	local function title(name, text, y)
		local t = make("TextLabel", { Name = name, Text = text, FontFace = NH, TextScaled = true, TextColor3 = hex("#6b5240"), TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.new(0.5, 0, 0.083, 0), Position = UDim2.new(0.021, 0, y, 0) }, page)
		make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 17 }, t)
	end
	title("BestTitle", "Personal best", 0.02) -- Copy.RibbonsBest
	title("ContestTitle", "Weigh-off rosettes", 0.441) -- Copy.RibbonsContest
	local ladder = make("Frame", { Name = "Ladder", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.new(0.976, 0, 0.304, 0), Position = UDim2.new(0.012, 0, 0.113, 0) }, page)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.0087, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, ladder)
	local cell = make("Frame", { Name = "Ribbon_white", LayoutOrder = 1, Size = UDim2.new(0.1594, 0, 1, 0), BackgroundColor3 = hex("#fbf3df"),
		BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 5 }, ladder)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, cell)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#6e4527"), Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, cell)
	local pic = make("ImageLabel", { Name = "Picture", Image = "rbxassetid://87780080099727", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0, 0, 0.62, 0), Position = UDim2.new(0.5, 0, 0.04, 0), AnchorPoint = Vector2.new(0.5, 0) }, cell)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, pic)
	local lbs = make("TextLabel", { Name = "LbsLabel", Text = "", FontFace = NXB, TextScaled = true, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0.94, 0, 0.27, 0), Position = UDim2.new(0.5, 0, 0.69, 0), AnchorPoint = Vector2.new(0.5, 0) }, cell)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 15 }, lbs)
	local cnt = make("TextLabel", { Name = "CountLabel", Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#4a2e1a"), TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 1, ZIndex = 7, Size = UDim2.new(0.42, 0, 0.3, 0), Position = UDim2.new(0.96, 0, 0.03, 0), AnchorPoint = Vector2.new(1, 0) }, cell)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 17 }, cnt)
	local nxt = make("Frame", { Name = "NextOutline", Visible = false, BackgroundTransparency = 1, ZIndex = 7, Size = UDim2.fromScale(1, 1) }, cell)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, nxt)
	make("UIStroke", { Name = "Stroke", Thickness = 2.5, Color = hex("#c8473a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, nxt)
	local rest = { { "green", 128393161709330 }, { "red", 89881819872672 }, { "blue", 77356863063927 }, { "purple", 85466637020537 }, { "gold", 88928224188100 } }
	for i, row in rest do
		local c = cell:Clone()
		c.Name = "Ribbon_" .. row[1]
		c.LayoutOrder = i + 1
		c.Picture.Image = "rbxassetid://" .. row[2]
		c.Parent = ladder
	end
	page.Parent = pages
end

do -- chunk 10: RibbonsPage.Rosettes.{First, Second, Third, Entry} and Heaviest
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local NB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local page = game.StarterGui.SatchelGui.Satchel.Pages.RibbonsPage
	assert(page:FindFirstChild("Rosettes") == nil, "Rosettes exists")
	local ros = make("Frame", { Name = "Rosettes", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.new(0.976, 0, 0.304, 0), Position = UDim2.new(0.012, 0, 0.534, 0) }, page)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.0108, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, ros)
	local first = make("Frame", { Name = "First", LayoutOrder = 1, Size = UDim2.new(0.2419, 0, 1, 0), BackgroundColor3 = hex("#fbf3df"),
		BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 5 }, ros)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, first)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#6e4527"), Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, first)
	local pic = make("ImageLabel", { Name = "Picture", Image = "rbxassetid://82205969881683", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0, 0, 0.62, 0), Position = UDim2.new(0.5, 0, 0.04, 0), AnchorPoint = Vector2.new(0.5, 0) }, first)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, pic)
	local cnt = make("TextLabel", { Name = "CountLabel", Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0.94, 0, 0.27, 0), Position = UDim2.new(0.5, 0, 0.69, 0), AnchorPoint = Vector2.new(0.5, 0) }, first)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 17 }, cnt)
	for i, row in { { "Second", 95854351314127 }, { "Third", 137694057435688 }, { "Entry", 111271483259202 } } do
		local c = first:Clone()
		c.Name = row[1]
		c.LayoutOrder = i + 1
		c.Picture.Image = "rbxassetid://" .. row[2]
		c.Parent = ros
	end
	local heav = make("Frame", { Name = "Heaviest", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.new(0.976, 0, 0.123, 0), Position = UDim2.new(0.012, 0, 0.858, 0) }, page)
	local por = make("ImageLabel", { Name = "Portrait", Image = "", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0, 0, 1.25, 0), Position = UDim2.new(0.008, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) }, heav)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, por)
	local hl = make("TextLabel", { Name = "HeaviestLabel", Text = "", FontFace = NB, TextScaled = true, TextColor3 = hex("#4a2e1a"), TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1, ZIndex = 6, Size = UDim2.new(0.9, 0, 0.9, 0), Position = UDim2.new(0.085, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) }, heav)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 16 }, hl)
end

do -- chunk 11: IndexPage.LooksNote under the headings (#19); the Rows list moves down to make room
	local NB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local index = game.StarterGui.SatchelGui.Satchel.Pages.IndexPage
	assert(index:FindFirstChild("LooksNote") == nil, "LooksNote exists")
	local note = make("TextLabel", { Name = "LooksNote", Text = "", FontFace = NB, TextScaled = true, TextColor3 = hex("#4a2e1a"),
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = hex("#fff6d8"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 6,
		Size = UDim2.new(0.975, 0, 0.11, 0), Position = UDim2.new(0.0127, 0, 0.19, 0) }, index)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, note)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#6e4527"), Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, note)
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, note)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 15 }, note)
	local rows = index.Rows
	rows.Position = UDim2.new(rows.Position.X.Scale, rows.Position.X.Offset, 0.31, 0)
	rows.Size = UDim2.new(rows.Size.X.Scale, rows.Size.X.Offset, 0.67, 0)
end

return "v2-d2-04-satchel: five tabs, RibbonsPage " .. #game.StarterGui.SatchelGui.Satchel.Pages.RibbonsPage:GetDescendants() .. " descendants, LooksNote"
