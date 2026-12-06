-- Giant Pumpkin v2 Drop 5, experience-designer build (2026-10-24): the mobile arithmetic check (read-only for the place).
-- Device rigs in CoreGui (not saved, not replicated, destroyed at the end): 844x390 (notch 47 a side, home bar 21), 667x375,
-- 1920x1080; each holds a Safe frame the size of the CoreUISafeInsets area with clones of the Drop 5 GUIs (and the HUD row,
-- the bag button and the satchel for overlaps), filled with worst-case copy. It measures in device px: every new element
-- inside the safe area and under the 58 px band; no overlap with the purse, the chip, the round marker or the bag button;
-- the real touch jump button (70 px at W-95, H-90 on these phones) covered only by GameGui's in-round pieces (the jump
-- button hides for a round); targets 44 px or more; TextFits on every filled label (a fit under UITextSizeConstraint
-- min 14 means 14 px or more); the card's tiles 64 px or more; the Games list needing no scroll for three tiles.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local old = CoreGui:FindFirstChild("ZZ_XD5MobileCheck")
if old then
	old:Destroy()
end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_XD5MobileCheck"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui
type Device = { name: string, w: number, h: number, l: number, r: number, t: number, b: number, phone: boolean }
local DEVICES: { Device } = {
	{ name = "844x390", w = 844, h = 390, l = 47, r = 47, t = 58, b = 21, phone = true },
	{ name = "667x375", w = 667, h = 375, l = 0, r = 0, t = 58, b = 0, phone = true },
	{ name = "1920x1080", w = 1920, h = 1080, l = 0, r = 0, t = 58, b = 0, phone = false },
}
local out: { string } = {}
local issues = 0
local function note(ok: boolean, text: string)
	if not ok then
		issues += 1
		table.insert(out, "  FAIL " .. text)
	end
end
type Rect = { x0: number, y0: number, x1: number, y1: number }
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 - 0.5 and a.x1 > b.x0 + 0.5 and a.y0 < b.y1 - 0.5 and a.y1 > b.y0 + 0.5
end
local function fmt(r: Rect): string
	return string.format("x %.0f-%.0f y %.0f-%.0f (%.0fx%.0f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0)
end
local function apply(panel: GuiObject, layout: Instance)
	panel.AnchorPoint = layout:GetAttribute("PanelAnchor")
	panel.Position = layout:GetAttribute("PanelPosition")
	panel.Size = layout:GetAttribute("PanelSize")
	local aspect = panel:FindFirstChild("Aspect") :: UIAspectRatioConstraint
	aspect.AspectRatio = layout:GetAttribute("PanelAspect")
	local bounds = panel:FindFirstChild("Bounds") :: UISizeConstraint
	bounds.MinSize = layout:GetAttribute("PanelMinSize")
	bounds.MaxSize = layout:GetAttribute("PanelMaxSize")
	local header = layout:GetAttribute("ShowsHeader") == true
	for _, n in { "Portrait", "Title", "Line" } do
		(panel:FindFirstChild(n) :: GuiObject).Visible = header
	end
end
local function setText(parent: Instance, path: { string }, text: string)
	local cur: Instance = parent
	for _, n in path do
		cur = cur:FindFirstChild(n) :: Instance
	end
	(cur :: TextLabel).Text = text
end
type Rig = { d: Device, dev: Frame, safe: Frame, el: { [string]: GuiObject } }
local rigs: { Rig } = {}
local x = 0
for _, d in DEVICES do
	local dev = Instance.new("Frame")
	dev.Name = "Device_" .. d.name
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(d.w, d.h)
	dev.Position = UDim2.fromOffset(x, 0)
	dev.Parent = root
	x += d.w + 40
	local function safeFrame(name: string): Frame
		local s = Instance.new("Frame")
		s.Name = name
		s.BackgroundTransparency = 1
		s.Position = UDim2.fromOffset(d.l, d.t)
		s.Size = UDim2.fromOffset(d.w - d.l - d.r, d.h - d.t - d.b)
		s.Parent = dev
		return s
	end
	local safe = safeFrame("Safe")
	local el: { [string]: GuiObject } = {}
	local function put(name: string, src: Instance, layer: Frame?): GuiObject
		local c = src:Clone() :: GuiObject
		c.Visible = true
		c.Parent = layer or safe
		el[name] = c
		return c
	end
	-- the HUD row and the bag button (the purse stays in a round; the chip and marker step aside, but a card or punch may meet them)
	put("Purse", SG.HudGui.Purse)
	put("GoalChip", SG.HudGui.GoalChip)
	put("RoundMarker", SG.HudGui.RoundMarker)
	put("BagButton", SG.HudGui.BagButton)
	-- GameGui: the regatta strip, the guess card (each on its own layer), the big button, leave, the result card
	local layerR = safeFrame("LayerRegatta")
	local pr = put("PanelR", SG.GameGui.Panel, layerR)
	apply(pr, pr:FindFirstChild("Regatta") :: Instance)
	;(pr:FindFirstChild("Regatta") :: GuiObject).Visible = true
	;(pr:FindFirstChild("Guess") :: GuiObject).Visible = false
	local steady = pr:FindFirstChild("Regatta"):FindFirstChild("Steady") :: GuiObject
	steady.Visible = true
	el.Steady = steady
	setText(pr, { "Title" }, "Pumpkin Regatta")
	setText(pr, { "Line" }, "Punched today · best 41.2 s")
	setText(pr, { "Regatta", "PlaceLabel" }, "6th")
	setText(pr, { "Regatta", "TimeLabel" }, "2:30")
	local layerG = safeFrame("LayerGuess")
	local pg = put("PanelG", SG.GameGui.Panel, layerG)
	apply(pg, pg:FindFirstChild("Guess") :: Instance)
	;(pg:FindFirstChild("Regatta") :: GuiObject).Visible = false
	;(pg:FindFirstChild("Guess") :: GuiObject).Visible = true
	setText(pg, { "Guess", "Question" }, "How heavy is this Porcelain Doll?")
	setText(pg, { "Guess", "HintLabel" }, "Your heaviest: 12,345 lbs Porcelain Doll")
	setText(pg, { "Guess", "LbsLabel" }, "2,000 lbs")
	setText(pg, { "Guess", "StatusLabel" }, "Revealed at the weigh-off in 6:10")
	put("BigButton", SG.GameGui.BigButton, layerR)
	put("LeaveButton", SG.GameGui.LeaveButton, layerR)
	local layerRes = safeFrame("LayerResult")
	local res = put("Result", SG.GameGui.Result, layerRes)
	;(res:FindFirstChild("Pennant") :: GuiObject).Visible = true
	setText(res, { "Title" }, "Guess the Weight")
	setText(res, { "MarkLabel" }, "1,230 lbs off")
	setText(res, { "BestLabel" }, "Revealed at the weigh-off in 6:10")
	setText(res, { "PlaceLabel" }, "6th of 6 · 2:30.0")
	setText(res, { "PunchLine" }, "Your Fair Card! 1 of 3")
	-- CardGui: the card panel and the punch
	local layerC = safeFrame("LayerCard")
	local cp = put("CardPanel", SG.CardGui.Panel, layerC)
	setText(cp, { "NewCard" }, "Full! New card in 40 min")
	setText(cp, { "Prize", "Label" }, "Full card: 1 Porcelain Doll seed")
	setText(cp, { "Prize", "Tomorrow" }, "Tomorrow: 1 Porcelain Doll seed")
	setText(cp, { "Games", "Tile_guess", "StatusLabel" }, "Revealed at the weigh-off")
	setText(cp, { "Games", "Tile_regatta", "StatusLabel" }, "Punched · 41.2 s")
	setText(cp, { "Games", "Tile_ducks", "StatusLabel" }, "4 of 5 found")
	local layerP = safeFrame("LayerPunch")
	local pu = put("Punch", SG.CardGui.Punch, layerP)
	setText(pu, { "Title" }, "Your Fair Card! 1 of 3")
	setText(pu, { "Line" }, "Guess the Weight")
	-- ActionGui: the bubble with the GameButton alone, and with the PropButton alone (placed at a fixed point)
	local function bubble(name: string, button: string, width: number, label: string, status: string?): GuiObject
		local layer = safeFrame("Layer" .. name)
		local b = put(name, SG.ActionGui.Bubble, layer)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(0.5, 0.5)
		;(b:FindFirstChildOfClass("UIAspectRatioConstraint") :: UIAspectRatioConstraint).AspectRatio = (width + 20) / 96
		for _, c in (b:FindFirstChild("Buttons") :: Instance):GetChildren() do
			if c:IsA("GuiButton") then
				c.Visible = c.Name == button
			end
		end
		local btn = b:FindFirstChild("Buttons"):FindFirstChild(button) :: GuiObject
		;(btn:FindFirstChild("Label") :: TextLabel).Text = label
		if status then
			(btn:FindFirstChild("StatusLabel") :: TextLabel).Text = status
		end
		local glyphs = btn:FindFirstChild("Glyphs")
		if glyphs then
			(glyphs:FindFirstChild("Splash") :: GuiObject).Visible = true
		end
		el[name .. "Button"] = btn
		return b
	end
	bubble("BubbleGame", "GameButton", 228, "Guess", "Revealed at the weigh-off in 6:10")
	bubble("BubbleGame2", "GameButton", 228, "Race", "Punched today · best 18 lbs off")
	bubble("BubbleProp", "PropButton", 58, "Splash", nil)
	-- the satchel's Ribbons tab in the card layout, with the compact card
	local layerS = safeFrame("LayerSatchel")
	local sat = put("Satchel", SG.SatchelGui.Satchel, layerS)
	local pages = sat:FindFirstChild("Pages") :: Instance
	for _, p in pages:GetChildren() do
		if p:IsA("GuiObject") then
			p.Visible = p.Name == "RibbonsPage"
		end
	end
	local page = pages:FindFirstChild("RibbonsPage") :: GuiObject
	for _, d2 in page:GetDescendants() do
		if d2:GetAttribute("CardPosition") then
			(d2 :: GuiObject).Position = d2:GetAttribute("CardPosition")
			;(d2 :: GuiObject).Size = d2:GetAttribute("CardSize")
		end
		if d2:GetAttribute("CardVisible") == false then
			(d2 :: GuiObject).Visible = false
		end
	end
	local fc = page:FindFirstChild("FairCard") :: GuiObject
	fc.Visible = true
	el.FairCard = fc
	setText(fc, { "PrizeLabel" }, "Full card: 1 Porcelain Doll seed")
	for _, cell in (page:FindFirstChild("Ladder") :: Instance):GetChildren() do
		local lbs = cell:FindFirstChild("LbsLabel")
		if lbs then
			(lbs :: TextLabel).Text = "1,000 lbs"
		end
		local count = cell:FindFirstChild("CountLabel")
		if count then
			(count :: TextLabel).Text = "12"
		end
	end
	for _, cell in (page:FindFirstChild("Rosettes") :: Instance):GetChildren() do
		local count = cell:FindFirstChild("CountLabel")
		if count then
			(count :: TextLabel).Text = "Entered ×12"
		end
	end
	setText(page, { "Heaviest", "HeaviestLabel" }, "Your heaviest: 12,345 lbs Jack-o'-Lantern Porcelain Doll")
	setText(page, { "BestTitle" }, "Personal best")
	setText(page, { "ContestTitle" }, "Weigh-off rosettes")
	table.insert(rigs, { d = d, dev = dev, safe = safe, el = el })
end
-- the grower sign: the six stories, the longest owner and days lines, on a real bed sign (adornee only; nothing in the Map changes)
local signs = {}
local bedSign = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("FestivalField") and workspace.Map.FestivalField:FindFirstChild("PrizeBeds")
	and workspace.Map.FestivalField.PrizeBeds:FindFirstChild("Bed4") and workspace.Map.FestivalField.PrizeBeds.Bed4:FindFirstChild("BedSign")
local STORIES = { "Once a day, on his break", "Once a day, with a song", "Twice a day, by the chart", "Three tends a day", "Once a day, never Sundays", "Four tends a day" }
if bedSign then
	for i, story in STORIES do
		local g = RS.Assets.Ui.GrowerSign:Clone()
		g.Adornee = bedSign
		g.Panel.OwnerLabel.Text = (if i % 2 == 0 then "Mabel" else "Rosie") .. "'s Prize Pumpkin"
		g.Panel.GrowerMark.Text = "Fair grower"
		g.Panel.StoryLabel.Text = story
		g.Panel.StoryLabel.Visible = true
		g.Panel.DaysLabel.Text = if i % 2 == 0 then "Tended 36 days · Champion" else "Final weight: 35,880 lbs"
		g.Parent = root
		table.insert(signs, g)
	end
end
for _ = 1, 4 do
	task.wait()
end
local function rectOf(g: GuiObject, dev: Frame): Rect
	local o = dev.AbsolutePosition
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X - o.X, y0 = p.Y - o.Y, x1 = p.X + s.X - o.X, y1 = p.Y + s.Y - o.Y }
end
local function shownIn(g: Instance, stop: Instance): boolean
	local cur: Instance? = g
	while cur and cur ~= stop do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return true
end
for _, rig in rigs do
	local d, dev, el = rig.d, rig.dev, rig.el
	table.insert(out, string.format("DEVICE %s%s", d.name, if d.phone then " (phone)" else ""))
	local safeR: Rect = { x0 = d.l, y0 = d.t, x1 = d.w - d.r, y1 = d.h - d.b }
	local jump: Rect? = if d.phone then { x0 = d.w - 95, y0 = d.h - 90, x1 = d.w - 25, y1 = d.h - 20 } else nil
	local R: { [string]: Rect } = {}
	for name, g in el do
		R[name] = rectOf(g, dev)
	end
	for _, name in { "PanelR", "Steady", "PanelG", "BigButton", "LeaveButton", "Result", "CardPanel", "Punch", "FairCard" } do
		table.insert(out, string.format("  %-11s %s", name, fmt(R[name])))
	end
	-- 1. inside the safe area and under the band
	for _, name in { "PanelR", "Steady", "PanelG", "BigButton", "LeaveButton", "Result", "CardPanel", "Punch" } do
		local r = R[name]
		note(r.x0 >= safeR.x0 - 0.5 and r.x1 <= safeR.x1 + 0.5 and r.y0 >= safeR.y0 - 0.5 and r.y1 <= safeR.y1 + 0.5, name .. " outside the safe area: " .. fmt(r))
		note(r.y0 >= 58 - 0.5, name .. " reaches into the top 58 px band")
	end
	-- 2. no overlap with the HUD pieces that stay or may show
	local function clear(a: string, bs: { string })
		for _, b in bs do
			note(not hits(R[a], R[b]), string.format("%s overlaps %s: %s vs %s", a, b, fmt(R[a]), fmt(R[b])))
		end
	end
	clear("PanelR", { "Purse", "LeaveButton", "BagButton" })
	clear("Steady", { "Purse", "LeaveButton", "BagButton", "BigButton" })
	clear("PanelG", { "Purse", "LeaveButton", "BagButton", "BigButton" })
	clear("Result", { "Purse", "LeaveButton", "BagButton", "BigButton" })
	clear("CardPanel", { "Purse", "GoalChip", "RoundMarker", "BagButton" })
	clear("Punch", { "Purse", "GoalChip", "RoundMarker", "BagButton" })
	-- 3. the real jump button: only GameGui's in-round pieces may cover it (it hides for a round); the card panel and the punch never
	if jump then
		for _, name in { "CardPanel", "Punch" } do
			note(not hits(R[name], jump), name .. " covers the touch jump button: " .. fmt(R[name]))
		end
		table.insert(out, string.format("  BigButton over the hidden jump button: %s (jump %s)", tostring(hits(R.BigButton, jump)), fmt(jump)))
	end
	-- 4. targets and text, under each new element
	local roots = { el.PanelR, el.PanelG, el.BigButton, el.LeaveButton, el.Result, el.CardPanel, el.Punch, el.BubbleGameButton, el.BubbleGame2Button, el.BubblePropButton, el.FairCard }
	local small, unfit, checked = 0, 0, 0
	for _, r0 in roots do
		local list = r0:GetDescendants()
		table.insert(list, r0)
		for _, g in list do
			if not g:IsA("GuiObject") or not shownIn(g, dev) then
				continue
			end
			if g:IsA("GuiButton") then
				local s = g.AbsoluteSize
				if s.X < 43.5 or s.Y < 43.5 then
					small += 1
					note(false, string.format("target %s is %.0fx%.0f", g:GetFullName():match("ZZ_XD5MobileCheck%.[^%.]+%.[^%.]+%.(.+)$") or g.Name, s.X, s.Y))
				end
			elseif g:IsA("TextLabel") and g.Text ~= "" then
				checked += 1
				if not g.TextFits then
					unfit += 1
					note(false, string.format("text %q does not fit in %s (%.0fx%.0f, bounds %.0fx%.0f)", g.Text,
						g:GetFullName():match("ZZ_XD5MobileCheck%.[^%.]+%.[^%.]+%.(.+)$") or g.Name, g.AbsoluteSize.X, g.AbsoluteSize.Y, g.TextBounds.X, g.TextBounds.Y))
				end
			end
		end
	end
	table.insert(out, string.format("  %d labels checked, %d do not fit; %d targets under 44 px", checked, unfit, small))
	-- 5. the card: tiles 64 px or more, three tiles with no scroll
	local games = el.CardPanel:FindFirstChild("Games") :: ScrollingFrame
	local tile = games:FindFirstChild("Tile_guess") :: GuiObject
	note(tile.AbsoluteSize.X >= 63.5 and tile.AbsoluteSize.Y >= 63.5, string.format("tile %.0fx%.0f under 64 px", tile.AbsoluteSize.X, tile.AbsoluteSize.Y))
	note(games.AbsoluteCanvasSize.X <= games.AbsoluteWindowSize.X + 0.5, string.format("Games scrolls with three tiles: canvas %.0f window %.0f", games.AbsoluteCanvasSize.X, games.AbsoluteWindowSize.X))
	table.insert(out, string.format("  tile %.0fx%.0f; Games canvas %.0f of window %.0f; hole %.0f px", tile.AbsoluteSize.X, tile.AbsoluteSize.Y,
		games.AbsoluteCanvasSize.X, games.AbsoluteWindowSize.X, (el.CardPanel:FindFirstChild("Holes"):FindFirstChild("Hole1") :: GuiObject).AbsoluteSize.X))
	-- 6. the Ribbons tab's card layout: the rows never meet
	local page = el.FairCard.Parent :: Instance
	local rows = { "FairCard", "Ladder", "Rosettes", "Heaviest" }
	for i = 1, #rows do
		for j = i + 1, #rows do
			local a, b = rectOf(page:FindFirstChild(rows[i]) :: GuiObject, dev), rectOf(page:FindFirstChild(rows[j]) :: GuiObject, dev)
			note(not hits(a, b), string.format("Ribbons card layout: %s meets %s", rows[i], rows[j]))
		end
	end
	local rlabels = 0
	for _, g in (page :: Instance):GetDescendants() do
		if g:IsA("TextLabel") and g.Text ~= "" and shownIn(g, dev) then
			rlabels += 1
			note(g.TextFits, string.format("Ribbons card layout: %q does not fit in %s (%.0fx%.0f)", g.Text, g.Name, g.AbsoluteSize.X, g.AbsoluteSize.Y))
		end
	end
	table.insert(out, string.format("  Ribbons card layout: page %s, %d labels checked", fmt(rectOf(page :: GuiObject, dev)), rlabels))
end
-- the grower sign
if #signs == 0 then
	note(false, "no BedSign found to adorn the grower sign check")
else
	for _, g in signs do
		local p = g.Panel
		note(p.OwnerLabel.TextFits and p.GrowerMark.TextFits and p.StoryLabel.TextFits and p.DaysLabel.TextFits,
			string.format("GrowerSign %q / %q / %q: owner %d, story %d, days %d of %d px", p.OwnerLabel.Text, p.StoryLabel.Text, p.DaysLabel.Text,
				p.OwnerLabel.TextBounds.X, p.StoryLabel.TextBounds.X, p.DaysLabel.TextBounds.X, p.StoryLabel.AbsoluteSize.X))
	end
	local p = signs[1].Panel
	local rowsY = {}
	for _, n in { "OwnerLabel", "GrowerMark", "StoryLabel", "DaysLabel" } do
		local e = p[n] :: GuiObject
		table.insert(rowsY, string.format("%s %.0f-%.0f", n, e.AbsolutePosition.Y - p.AbsolutePosition.Y, e.AbsolutePosition.Y - p.AbsolutePosition.Y + e.AbsoluteSize.Y))
	end
	local widest = 0
	for _, g in signs do
		widest = math.max(widest, g.Panel.StoryLabel.TextBounds.X)
	end
	table.insert(out, string.format("GrowerSign: panel %s, rows %s; widest story %d px", tostring(p.AbsoluteSize), table.concat(rowsY, ", "), widest))
end
root:Destroy()
table.insert(out, 1, string.format("v2-d5-98-mobile-check: %d problem(s)", issues))
return table.concat(out, "\n")
