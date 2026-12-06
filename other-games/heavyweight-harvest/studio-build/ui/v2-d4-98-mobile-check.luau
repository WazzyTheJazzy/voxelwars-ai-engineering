-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15): the mobile arithmetic check (read-only for the place). Device
-- frames in CoreGui (not saved, not replicated, destroyed at the end) at 844x390, 667x375 and 1920x1080 hold clones of the new
-- and changed elements, filled with worst-case English samples; the HUD row is laid out by Hud's own rule (handoff 1). It measures
-- rects in screen pixels and reports: overlaps with the top 58 px band, the bottom-right jump zone (180 px at 390, scaled), the
-- thumbstick zone (ActionBubble's model: x < 0.4 W, y > 58 + 0.33 (H - 58)) and the HUD neighbours; targets under 44 px (faces
-- under 64); labels whose sample does not fit (TextFits false); the tab row against the CloseButton; the Season page's height.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local old = CoreGui:FindFirstChild("ZZ_D4MobileCheck")
if old then old:Destroy() end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D4MobileCheck"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.Enabled = true
root.Parent = CoreGui

local INSET = 58
local DEVICES = { { 844, 390, true }, { 667, 375, true }, { 1920, 1080, false } }
local out, issues = {}, 0
local function note(ok: boolean, text: string)
	if not ok then issues += 1 end
	table.insert(out, (if ok then "  ok   " else "  FAIL ") .. text)
end
local function frame(parent: Instance, w: number, h: number, y: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(w, h)
	f.Position = UDim2.fromOffset(0, y)
	f.Parent = parent
	return f
end
local function setText(gui: Instance, path: { string }, text: string): TextLabel
	local cur: Instance = gui
	for _, name in path do cur = (cur :: any)[name] end
	(cur :: TextLabel).Text = text
	return cur :: TextLabel
end
type Rect = { x0: number, y0: number, x1: number, y1: number }
local function rect(g: GuiObject, dy: number?): Rect
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X, y0 = p.Y + (dy or 0), x1 = p.X + s.X, y1 = p.Y + s.Y + (dy or 0) }
end
local function hits(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 and a.x1 > b.x0 and a.y0 < b.y1 and a.y1 > b.y0
end
local function fmt(r: Rect): string
	return string.format("x %.1f-%.1f y %.1f-%.1f (%.1f x %.1f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0)
end

local rigs = {}
for _, d in DEVICES do
	local W, H, phone = d[1], d[2], d[3]
	local dev = frame(root, W, H, 0)
	local safe = frame(dev, W, H - INSET, INSET)
	local rig: any = { W = W, H = H, phone = phone }
	-- HUD
	local hud = frame(safe, W, H - INSET, 0)
	for _, name in { "Purse", "GoalChip", "RoundMarker", "BagButton", "EventChip" } do
		local c = SG.HudGui[name]:Clone()
		c.Visible = true
		c.Parent = hud
		rig[name] = c
	end
	rig.Purse.AnchorPoint = Vector2.zero
	rig.RoundMarker.Caption.Visible = true
	setText(rig.RoundMarker, { "Caption", "Face", "CaptionLabel" }, "Weigh-off in 10:00")
	setText(rig.EventChip, { "NameLabel" }, "Lantern Night")
	setText(rig.EventChip, { "TimeLabel" }, "Starts in 1:59")
	-- the bubble in Prize mode, both buttons
	local action = frame(safe, W, H - INSET, 0)
	local bubble = SG.ActionGui.Bubble:Clone()
	bubble.Visible = true
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Position = UDim2.fromScale(0.5, 0.6)
	bubble:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = (208 + 6 + 84 + 20) / 96
	for _, b in bubble.Buttons:GetChildren() do
		if b:IsA("GuiButton") then b.Visible = b.Name == "TendButton" or b.Name == "FaceButton" end
	end
	setText(bubble.Buttons.TendButton, { "Label" }, "Tended today")
	setText(bubble.Buttons.TendButton, { "StatusLabel" }, "Next tend in 23h 59m")
	setText(bubble.Buttons.FaceButton, { "Label" }, "Lantern face")
	bubble.Parent = action
	rig.Bubble = bubble
	-- MomentGui (full screen, no inset)
	local moment = frame(dev, W, H, 0)
	local banner = SG.MomentGui.PrizeBanner:Clone()
	banner.Visible = true
	setText(banner, { "TitleLabel" }, "Champion medal reached!")
	setText(banner, { "DetailLabel" }, "Tend it once a day · Grand Weigh-Off Sat 28 Nov")
	banner.Parent = moment
	rig.Banner = banner
	-- SeasonGui
	local seasonArea = frame(safe, W, H - INSET, 0)
	local picker = SG.SeasonGui.FacePicker:Clone()
	picker.Visible = true
	picker.Parent = seasonArea
	rig.Picker = picker
	-- the satchel on Season
	local satchelArea = frame(safe, W, H - INSET, 0)
	local satchel = SG.SatchelGui.Satchel:Clone()
	satchel.Visible = true
	for _, p in satchel.Pages:GetChildren() do
		if p:IsA("GuiObject") then p.Visible = p.Name == "SeasonPage" end
	end
	local page = satchel.Pages.SeasonPage
	setText(page, { "Header", "TitleLabel" }, "Prize Pumpkin Season")
	setText(page, { "Header", "FinaleLabel" }, "Grand Weigh-Off · Sat 28 Nov, 1:00 PM")
	setText(page, { "Header", "DaysLeftLabel" }, "44 days to go").Visible = true
	page.ResultCard.Visible = true
	setText(page, { "ResultCard", "ResultLabel" }, "36,260 lbs · Champion medal · +36,260 coins")
	setText(page, { "PrizeCard", "WeightLabel" }, "36,260 lbs")
	setText(page, { "PrizeCard", "DaysLabel" }, "Tended 37 days")
	setText(page, { "PrizeCard", "NextMedalLabel" }, "Champion at 30,000 lbs")
	setText(page, { "PrizeCard", "StatusLabel" }, "It waits for you when a patch is free")
	page.PrizeCard.ShowMeButton.Visible = true
	for _, tier in { "Bronze", "Silver", "Gold", "Champion" } do setText(page.Medals, { tier, "LbsLabel" }, "30,000 lbs") end
	for k = 1, 3 do
		setText(page.Evenings, { "Evening" .. k, "NameLabel" }, "Lantern Night")
		setText(page.Evenings, { "Evening" .. k, "LookLabel" }, "More Jack-o'-Lantern pumpkins")
		setText(page.Evenings, { "Evening" .. k, "TimeLabel" }, "Now · 19:59 left")
	end
	setText(page, { "WeekCard", "NameLabel" }, "Every fall variety is back")
	setText(page, { "WeekCard", "UntilLabel" }, "Until Fri 30 Oct, 4:00 PM")
	setText(page, { "WeekCard", "NextLabel" }, "Next: Black Futsu · Fri 30 Oct")
	setText(page, { "WeekRace", "Title" }, "This week's heaviest Porcelain Doll")
	setText(page, { "WeekRace", "YouLabel" }, "Your best: 12,345 lbs · #10")
	setText(page, { "WeekRace", "EndsLabel" }, "Race ends Fri 30 Oct, 4:00 PM")
	setText(page, { "WeekRace", "NoteLabel" }, "Boosts and passes count in the weekly race")
	setText(page, { "PrizeRace", "Title" }, "Top Prize Pumpkins")
	setText(page, { "PrizeRace", "YouLabel" }, "You: 36,260 lbs · #10")
	for _, race in { "WeekRace", "PrizeRace" } do
		for k = 1, 10 do
			setText(page[race], { "Row" .. k, "RankLabel" }, tostring(k))
			setText(page[race], { "Row" .. k, "NameLabel" }, "Sophisticated_Gardener")
			setText(page[race], { "Row" .. k, "LbsLabel" }, "123,456 lbs")
		end
	end
	satchel.Parent = satchelArea
	rig.Satchel = satchel
	-- the stall card
	local stallArea = frame(safe, W, H - INSET, 0)
	local stall = SG.StallGui.Stall:Clone()
	stall.Visible = true
	local card = stall.Cards.RowTemplate
	card.Visible = true
	card.NewBadge.Visible = true
	card.UntilLabel.Visible = true
	setText(card, { "NewBadge", "Label" }, "New this week")
	setText(card, { "UntilLabel" }, "Until Fri 12:00 PM")
	setText(card, { "NameLabel" }, "Porcelain Doll").TextYAlignment = Enum.TextYAlignment.Top
	stall.Parent = stallArea
	rig.Card = card
	table.insert(rigs, rig)
end
task.wait()
task.wait()
-- Hud.layoutTop, then the chip under the row (handoff 1); the Season page's canvas from its layout
for _, rig in rigs do
	local purse, chip, marker = rig.Purse, rig.GoalChip, rig.RoundMarker
	local pw, cw, mw = purse.AbsoluteSize.X, chip.AbsoluteSize.X, marker.AbsoluteSize.X
	local gap = 10 * purse.AbsoluteSize.Y / 50
	local total = pw + gap + cw + gap + mw
	local rowY = chip.Position.Y
	purse.Position = UDim2.new(UDim.new(0.5, -total / 2), rowY)
	chip.Position = UDim2.new(UDim.new(0.5, -total / 2 + pw + gap), rowY)
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = UDim2.new(0.5, -total / 2 + pw + gap + cw + gap + mw / 2, rowY.Scale, rowY.Offset + marker.AbsoluteSize.Y / 2)
	local rowH = math.max(purse.AbsoluteSize.Y, chip.AbsoluteSize.Y, marker.AbsoluteSize.Y)
	rig.EventChip.Position = UDim2.new(0.019, 0, rowY.Scale, rowY.Offset + rowH + 6)
	local page = rig.Satchel.Pages.SeasonPage
	page.CanvasSize = UDim2.fromOffset(0, page.UIListLayout.AbsoluteContentSize.Y + 8)
end
task.wait()
task.wait()
for _, rig in rigs do
	local page = rig.Satchel.Pages.SeasonPage
	page.CanvasSize = UDim2.fromOffset(0, page.UIListLayout.AbsoluteContentSize.Y + 8)
end
task.wait()

local function checkText(label: TextLabel, what: string)
	note(label.TextFits, string.format("%s fits: %q (bounds %d x %d in %d x %d)", what, label.Text, label.TextBounds.X, label.TextBounds.Y, label.AbsoluteSize.X, label.AbsoluteSize.Y))
end
for _, rig in rigs do
	local W, H, phone = rig.W, rig.H, rig.phone
	table.insert(out, string.format("DEVICE %dx%d%s", W, H, if phone then " (phone)" else ""))
	local jump = 180 * H / 390
	local jumpZone: Rect = { x0 = W - jump, y0 = H - jump, x1 = W, y1 = H }
	local moveZone: Rect = { x0 = 0, y0 = INSET + 0.33 * (H - INSET), x1 = 0.4 * W, y1 = H }
	local band: Rect = { x0 = 0, y0 = 0, x1 = W, y1 = INSET }
	-- HUD
	local chipR = rect(rig.EventChip)
	local purseR, goalR, markerR, bagR = rect(rig.Purse), rect(rig.GoalChip), rect(rig.RoundMarker), rect(rig.BagButton)
	local captionR = rect(rig.RoundMarker.Caption.Face)
	table.insert(out, "  EventChip " .. fmt(chipR) .. " | Purse " .. fmt(purseR) .. " | GoalChip " .. fmt(goalR) .. " | Marker " .. fmt(markerR) .. " | Caption face " .. fmt(captionR) .. " | Bag " .. fmt(bagR))
	note(chipR.y1 - chipR.y0 >= 44, "EventChip at least 44 px tall")
	for name, r in { Purse = purseR, GoalChip = goalR, RoundMarker = markerR, Caption = captionR, BagButton = bagR } do
		note(not hits(chipR, r), "EventChip clear of " .. name)
	end
	note(not hits(captionR, bagR), "marker caption clear of the BagButton")
	note(not hits(chipR, band), "EventChip below the top band")
	if phone then
		note(not hits(chipR, moveZone), string.format("EventChip clear of the thumbstick zone (top %.1f)", moveZone.y0))
		note(not hits(chipR, jumpZone), "EventChip clear of the jump zone")
		note(not hits(captionR, jumpZone), "caption clear of the jump zone")
	end
	checkText(rig.RoundMarker.Caption.Face.CaptionLabel, "Caption")
	checkText(rig.EventChip.NameLabel, "EventChip.NameLabel")
	checkText(rig.EventChip.TimeLabel, "EventChip.TimeLabel")
	-- bubble
	local tend, face = rig.Bubble.Buttons.TendButton, rig.Bubble.Buttons.FaceButton
	table.insert(out, "  Bubble " .. fmt(rect(rig.Bubble)) .. " | TendButton " .. fmt(rect(tend)) .. " | FaceButton " .. fmt(rect(face)))
	note(tend.AbsoluteSize.Y >= 44 and face.AbsoluteSize.Y >= 44 and face.AbsoluteSize.X >= 44, "Tend and Face buttons at least 44 px")
	checkText(tend.Label, "TendButton.Label")
	checkText(tend.StatusLabel, "TendButton.StatusLabel")
	checkText(face.Label, "FaceButton.Label")
	-- banner (MomentGui coordinates are screen coordinates)
	local bannerR = rect(rig.Banner)
	local shadowR: Rect = { x0 = bannerR.x0, y0 = bannerR.y0, x1 = bannerR.x1, y1 = bannerR.y1 + 4 }
	local portraitR = rect(rig.Banner.Portrait)
	table.insert(out, "  PrizeBanner " .. fmt(bannerR) .. " | its Portrait " .. fmt(portraitR))
	note(not hits(portraitR, band) and not hits(bannerR, band), "PrizeBanner and its portrait below the top band")
	local purseScreen: Rect = { x0 = purseR.x0, y0 = purseR.y0, x1 = purseR.x1, y1 = purseR.y1 } -- AbsolutePosition is already screen space
	note(not hits(portraitR, purseScreen), "PrizeBanner portrait clear of the purse")
	if phone then
		note(not hits(shadowR, moveZone), string.format("PrizeBanner (with its 4 px shadow, bottom %.1f) clear of the thumbstick zone (top %.1f)", shadowR.y1, moveZone.y0))
	end
	checkText(rig.Banner.TitleLabel, "PrizeBanner.TitleLabel")
	checkText(rig.Banner.DetailLabel, "PrizeBanner.DetailLabel")
	-- face picker
	local pickerR = rect(rig.Picker)
	table.insert(out, "  FacePicker " .. fmt(pickerR))
	for k = 1, 6 do
		local f = rig.Picker.Faces["Face" .. k]
		note(f.AbsoluteSize.X >= 64 and f.AbsoluteSize.Y >= 64, string.format("Face%d at least 64 px (%.1f x %.1f)", k, f.AbsoluteSize.X, f.AbsoluteSize.Y))
	end
	local closeR = rect(rig.Picker.CloseButton)
	note(closeR.x1 - closeR.x0 >= 44 and closeR.y1 - closeR.y0 >= 44, "FacePicker.CloseButton at least 44 px " .. fmt(closeR))
	note(not hits(closeR, rect(rig.Picker.Title)), "FacePicker.CloseButton clear of its Title")
	checkText(rig.Picker.Title, "FacePicker.Title")
	if phone then note(not hits(pickerR, jumpZone), "FacePicker clear of the jump zone") end
	-- tabs
	local tabs = rig.Satchel.Tabs
	local closeTab = rect(rig.Satchel.CloseButton)
	local rightmost = 0
	for _, name in { "SeedsTab", "IndexTab", "SeasonTab", "TreatsTab", "GiftTab", "RibbonsTab" } do
		local tab = tabs[name]
		local r = rect(tab)
		rightmost = math.max(rightmost, r.x1)
		note(r.x1 - r.x0 >= 44 and r.y1 - r.y0 >= 44, string.format("%s %.1f x %.1f", name, r.x1 - r.x0, r.y1 - r.y0))
		if tab.Label.Visible then checkText(tab.Label, name .. ".Label") end
	end
	note(rightmost < closeTab.x0, string.format("tab row ends %.1f px left of the CloseButton", closeTab.x0 - rightmost))
	-- season page
	local page = rig.Satchel.Pages.SeasonPage
	table.insert(out, string.format("  SeasonPage %.1f x %.1f, content %.1f px tall (%.1f screens)", page.AbsoluteSize.X, page.AbsoluteSize.Y,
		page.UIListLayout.AbsoluteContentSize.Y, page.UIListLayout.AbsoluteContentSize.Y / page.AbsoluteSize.Y))
	for _, d in page:GetDescendants() do
		if d:IsA("TextLabel") and d.Text ~= "" and d.Visible then
			local visible = true
			local cur: Instance? = d
			while cur and cur ~= page do
				if cur:IsA("GuiObject") and not cur.Visible then visible = false end
				cur = cur.Parent
			end
			if visible and not d.TextFits then
				note(false, "SeasonPage " .. d:GetFullName():gsub("^.-SeasonPage%.", "") .. string.format(" does not fit: %q (%d x %d in %d x %d)", d.Text, d.TextBounds.X, d.TextBounds.Y, d.AbsoluteSize.X, d.AbsoluteSize.Y))
			end
		end
	end
	note(page.PrizeCard.ShowMeButton.AbsoluteSize.Y >= 44, string.format("ShowMeButton %.1f x %.1f", page.PrizeCard.ShowMeButton.AbsoluteSize.X, page.PrizeCard.ShowMeButton.AbsoluteSize.Y))
	local row = page.WeekRace.Row1
	table.insert(out, string.format("  WeekRace row %.1f px tall; NameLabel shows %q at 15 px (fits %s)", row.AbsoluteSize.Y, row.NameLabel.Text, tostring(row.NameLabel.TextFits)))
	-- stall card
	local card = rig.Card
	table.insert(out, "  stall card " .. fmt(rect(card)) .. " | NewBadge " .. fmt(rect(card.NewBadge)) .. " | MoonBadge " .. fmt(rect(card.MoonBadge)) .. " | Portrait " .. fmt(rect(card.Portrait)))
	note(not hits(rect(card.NewBadge), rect(card.MoonBadge)), "NewBadge clear of the MoonBadge")
	local pill, badge = rect(card.RarityPill), rect(card.NewBadge)
	note(math.abs(pill.x0 - badge.x0) < 0.5 and math.abs(pill.y0 - badge.y0) < 0.5 and math.abs(pill.x1 - badge.x1) < 0.5 and math.abs(pill.y1 - badge.y1) < 0.5,
		"NewBadge lies exactly over the RarityPill (no new overlap with the portrait): pill " .. fmt(pill))
	checkText(card.NewBadge.Label, "Card.NewBadge.Label")
	checkText(card.UntilLabel, "Card.UntilLabel")
	note(card.NameLabel.TextBounds.Y + card.NameLabel.AbsolutePosition.Y <= card.UntilLabel.AbsolutePosition.Y + 1,
		string.format("the name's first line ends above UntilLabel (%.1f <= %.1f)", card.NameLabel.AbsolutePosition.Y + card.NameLabel.TextBounds.Y, card.UntilLabel.AbsolutePosition.Y))
end
root:Destroy()
table.insert(out, 1, string.format("v2-d4-98-mobile-check: %d problem(s)", issues))
return table.concat(out, "\n")
