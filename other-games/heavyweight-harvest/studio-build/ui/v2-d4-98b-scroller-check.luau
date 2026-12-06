-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the scroller check (read-only for the place), run before and
-- after replay file 19 (the scrollbar-inset fix). Device frames in CoreGui (not saved, not replicated, destroyed at the end) at
-- 844x390, 667x375 and 1920x1080 hold clones of the five ScrollingFrames' panels filled like the game fills them: Seeds with 4 seed
-- kinds, Treats with 4 cards, the stall with 4 cards, the Index with 11 rows, the Season page whole. Each list sizes its canvas the
-- way Satchel.fitCanvas and Stall do (content + 8 px, re-fitted when AbsoluteContentSize changes). Then it samples the first
-- card's size over 30 frames: more than one size is the flicker. It reports, per list: the sizes seen, whether the bar shows,
-- the gap between the content and the bar's 6 px strip, the 44 px targets on the cards and the labels that do not fit.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local old = CoreGui:FindFirstChild("ZZ_D4ScrollerCheck")
if old then old:Destroy() end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D4ScrollerCheck"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.Parent = CoreGui

local INSET, PAD = 58, 8
local DEVICES = { { 844, 390 }, { 667, 375 }, { 1920, 1080 } }
local out, issues = {}, 0
local function note(ok: boolean, text: string)
	if not ok then issues += 1 end
	table.insert(out, (if ok then "    ok   " else "    FAIL ") .. text)
end
local function frame(parent: Instance, w: number, h: number, y: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(w, h)
	f.Position = UDim2.fromOffset(0, y)
	f.Parent = parent
	return f
end
local function fit(list: ScrollingFrame, sideways: boolean)
	local layout = list:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	local function go()
		local c = layout.AbsoluteContentSize
		list.CanvasSize = if sideways then UDim2.fromOffset(c.X + PAD, 0) else UDim2.fromOffset(0, c.Y + PAD)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(go)
	go()
end
local function setAll(gui: Instance, texts: { [string]: string })
	for _, d in gui:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and texts[d.Name] then (d :: TextLabel).Text = texts[d.Name] end
	end
end
local function cards(list: Instance, n: number, texts: { [string]: string }): { GuiObject }
	local template = list:FindFirstChild("RowTemplate") :: GuiObject
	local made = {}
	for k = 1, n do
		local c = template:Clone()
		c.Name = "Card_" .. k
		c.LayoutOrder = k
		c.Visible = true
		setAll(c, texts)
		c.Parent = list
		table.insert(made, c)
	end
	return made
end
local function showPage(satchel: Frame, name: string)
	for _, p in satchel.Pages:GetChildren() do
		if p:IsA("GuiObject") then p.Visible = p.Name == name end
	end
end

local rigs = {}
for _, d in DEVICES do
	local W, H = d[1], d[2]
	local dev = frame(root, W, H, 0)
	local lists = {}
	local function satchelOn(page: string): Frame
		local area = frame(dev, W, H - INSET, INSET)
		local s = SG.SatchelGui.Satchel:Clone()
		s.Visible = true
		showPage(s, page)
		s.Parent = area
		return s
	end
	local seeds = satchelOn("SeedsPage")
	local seedList = seeds.Pages.SeedsPage.List
	table.insert(lists, { name = "SeedsPage.List (4 seed kinds)", list = seedList, sideways = true,
		items = cards(seedList, 4, { CountLabel = "×12", NameLabel = "Atlantic Giant", Label = "Plant" }), button = "PlantButton" })
	local treats = satchelOn("TreatsPage")
	local treatList = treats.Pages.TreatsPage.List
	table.insert(lists, { name = "TreatsPage.List (4 cards)", list = treatList, sideways = true,
		items = cards(treatList, 4, { NameLabel = "2x Growth", BlurbLabel = "Grows twice as fast, even while you're away", PriceLabel = "R$ 299", OwnedLabel = "Owned" }), button = "BuyButton" })
	local index = satchelOn("IndexPage")
	local rows = index.Pages.IndexPage.Rows
	table.insert(lists, { name = "IndexPage.Rows (11 rows)", list = rows, sideways = false,
		items = cards(rows, 11, { NameLabel = "Atlantic Giant", BonusLabel = "+3,750 coins", LbsLabel = "12,345 lbs", NotYet = "Not yet" }) })
	local season = satchelOn("SeasonPage")
	local page = season.Pages.SeasonPage
	local sections = {}
	for _, c in page:GetChildren() do
		if c:IsA("GuiObject") and c.Visible then table.insert(sections, c) end
	end
	table.sort(sections, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	table.insert(lists, { name = "SeasonPage (sections)", list = page, sideways = false, items = sections })
	local stallArea = frame(dev, W, H - INSET, INSET)
	local stall = SG.StallGui.Stall:Clone()
	stall.Visible = true
	stall.Parent = stallArea
	table.insert(lists, { name = "Stall.Cards (4 cards)", list = stall.Cards, sideways = true,
		items = cards(stall.Cards, 4, { NameLabel = "Porcelain Doll", RarityLabel = "Uncommon", PriceLabel = "500", StockLeft = "3 left" }), button = "BuyButton" })
	for _, l in lists do fit(l.list, l.sideways) end
	table.insert(rigs, { W = W, H = H, lists = lists })
end
for _ = 1, 3 do task.wait() end

-- sample 30 frames
local seen = {}
for _ = 1, 30 do
	task.wait()
	for r, rig in rigs do
		for i, l in rig.lists do
			local key = r .. ":" .. i
			seen[key] = seen[key] or {}
			local s = l.items[1].AbsoluteSize
			seen[key][string.format("%.1fx%.1f", s.X, s.Y)] = true
		end
	end
end

for r, rig in rigs do
	table.insert(out, string.format("DEVICE %dx%d", rig.W, rig.H))
	for i, l in rig.lists do
		local list = l.list :: ScrollingFrame
		local sizes = {}
		for k in seen[r .. ":" .. i] do table.insert(sizes, k) end
		table.sort(sizes)
		local window, frameSize = list.AbsoluteWindowSize, list.AbsoluteSize
		local bar = if l.sideways then list.AbsoluteCanvasSize.X > frameSize.X + 0.5 else list.AbsoluteCanvasSize.Y > frameSize.Y + 0.5
		table.insert(out, string.format("  %s: frame %.1f x %.1f, window %.1f x %.1f, canvas %.1f x %.1f, bar %s, first item %s",
			l.name, frameSize.X, frameSize.Y, window.X, window.Y, list.AbsoluteCanvasSize.X, list.AbsoluteCanvasSize.Y,
			if bar then "shows" else "hidden", table.concat(sizes, " / ")))
		note(#sizes == 1, l.name .. " holds one size over 30 frames")
		-- the content against the bar's strip (6 px along the frame's bottom or right edge)
		local first = l.items[1]
		local shadow = first:FindFirstChild("Shadow") :: GuiObject?
		local bottom, right = first.AbsolutePosition.Y + first.AbsoluteSize.Y, 0
		for _, item in l.items do right = math.max(right, item.AbsolutePosition.X + item.AbsoluteSize.X) end
		if shadow then bottom = math.max(bottom, shadow.AbsolutePosition.Y + shadow.AbsoluteSize.Y) end
		local edge = list.AbsolutePosition + frameSize
		if l.sideways then
			note(bottom <= edge.Y - list.ScrollBarThickness + 0.5, string.format("%s cards (with shadow) end %.1f px above the bar strip", l.name, edge.Y - list.ScrollBarThickness - bottom))
		else
			local widest = 0
			for _, item in l.items do widest = math.max(widest, item.AbsolutePosition.X + item.AbsoluteSize.X) end
			note(widest <= edge.X - list.ScrollBarThickness + 0.5, string.format("%s rows end %.1f px left of the bar strip", l.name, edge.X - list.ScrollBarThickness - widest))
		end
		if l.button then
			local b = first:FindFirstChild(l.button) :: GuiObject
			note(b.AbsoluteSize.Y >= 44 and b.AbsoluteSize.X >= 44, string.format("%s %s %.1f x %.1f", l.name, l.button, b.AbsoluteSize.X, b.AbsoluteSize.Y))
		end
		for _, item in l.items do
			for _, dsc in item:GetDescendants() do
				if dsc:IsA("TextLabel") and dsc.Text ~= "" then
					local visible = true
					local cur: Instance? = dsc
					while cur and cur ~= item do
						if cur:IsA("GuiObject") and not cur.Visible then visible = false end
						cur = cur.Parent
					end
					if visible and not dsc.TextFits then
						note(false, string.format("%s %s does not fit: %q (%d x %d in %d x %d)", l.name, dsc:GetFullName():gsub("^.-(Card_%d+)", "%1"), dsc.Text, dsc.TextBounds.X, dsc.TextBounds.Y, dsc.AbsoluteSize.X, dsc.AbsoluteSize.Y))
					end
				end
			end
		end
	end
end
root:Destroy()
table.insert(out, 1, string.format("v2-d4-98b-scroller-check: %d problem(s)", issues))
return table.concat(out, "\n")
