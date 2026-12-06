assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), chunk 51b (Edit): the mobile audit of the Drop 4 screen UI, pass 2. READ-ONLY for the place.
-- Chunk 51 (pass 1) with three corrections found by reading its result:
--   * dates: the widest date text is now taken over the REAL season instants (the finale, the week ends and starts, the sale ends, every evening start of a
--     week) for each client format, in 19 locales and 39 emulated time zones (DateTime:FormatUniversalTime on the instant shifted by the zone's offset, so the
--     minutes :30 and :45 and the day changes are real), and the stall's "ddd h A" / "ddd h:mm A" rule is applied as Client.Stall applies it (pass 1 used a
--     string the client never shows, "Sat 12:00 AM", and arbitrary days);
--   * contrast: a label's own background counts as its backdrop (the pills), and a label in a ScrollingFrame is judged against what is behind the scroll
--     window (pass 1 reported the cards below the fold as "no backdrop"); the text colour is mixed with the backdrop by TextTransparency, and the dimmed
--     TendButton label (DIM_PRICE 0.35) is checked too;
--   * a label whose text is wider than its box at the 14 px floor wraps and the second line is dropped; TextFits false then reports the bounds of the visible
--     part only (measured in chunk 51a), so a TextFits failure is a real clip.
-- Device frames in CoreGui (not saved, not replicated, destroyed at the end) at 844x390, 812x375, 667x375 and 1920x1080 hold CLONES of the new elements; the HUD
-- row follows Hud.layoutTop's arithmetic. Every label a script writes is filled in turn with the real strings (Content.Copy and Content.Text from the module's
-- Source, the worst-case numbers) and must keep TextFits. Also per device: targets (44 px; the face buttons 64), the top 58 px band, the bottom-right 180 px jump
-- zone and ActionBubble's thumbstick zone, the HUD neighbours, the tab row against the CloseButton; and at 844x390 the contrast of every label.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TextService")

-- strings -------------------------------------------------------------------------------------------------------------------------------
local COPY: { [string]: string } = {}
for line in string.gmatch(RS.Shared.Config.Content.Source, "[^\n]+") do
	local key, value = string.match(line, '^%s*([%w_]+)%s*=%s*"(.-)",')
	if key and COPY[key] == nil then COPY[key] = value end
end
local function C(key: string, args: { [string]: any }?): string
	local s = COPY[key]
	assert(s, "missing Content key " .. key)
	if args then
		for k, v in args do s = string.gsub(s, "{" .. k .. "}", function() return tostring(v) end) end
	end
	return s
end
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local LOCALES = { "en-us", "en-gb", "es-es", "es-mx", "fr-fr", "de-de", "it-it", "pt-br", "id-id", "pl-pl", "ru-ru", "tr-tr", "vi-vn", "th-th", "ja-jp", "ko-kr", "zh-cn", "zh-tw", "nl-nl" }
local ZONES = { -12, -11, -10, -9.5, -9, -8, -7, -6, -5, -4, -3.5, -3, -2, -1, 0, 1, 2, 3, 3.5, 4, 4.5, 5, 5.5, 5.75, 6, 6.5, 7, 8, 8.75, 9, 9.5, 10, 10.5, 11, 12, 12.75, 13, 13.75, 14 }
local FINALE = 1795888800 -- Sat 28 Nov 2026 18:00 UTC
local WEEK_STARTS = { 1792771200, 1793376000, 1793980800, 1794585600, 1795190400 } -- Fri 23 Oct, 30 Oct, 6 Nov, 13 Nov, 20 Nov, 16:00 UTC
local WEEK_ENDS = { 1793376000, 1793980800, 1794585600, 1795190400, FINALE }
local EVENING_STARTS = {} -- every evening start (:07:30 UTC) of one week, so every weekday and hour
for d = 0, 6 do
	for h = 0, 23 do table.insert(EVENING_STARTS, 1793059200 + d * 86400 + h * 3600 + 450) end
end
-- the widest text the format gives (rule may choose the format per instant), over the locales and zones, measured at 15 px Nunito Heavy
local function widest(format: string, instants: { number }, rule: ((DateTime) -> string)?): string
	local candidates: { [string]: boolean } = {}
	for _, locale in LOCALES do
		for _, zone in ZONES do
			for _, t in instants do
				local dt = DateTime.fromUnixTimestamp(t + math.floor(zone * 3600))
				local ok, text = pcall(function() return dt:FormatUniversalTime(if rule then rule(dt) else format, locale) end)
				if ok then candidates[text] = true end
			end
		end
	end
	local list = {}
	for text in candidates do table.insert(list, text) end
	table.sort(list, function(a, b) return (utf8.len(a) or #a) > (utf8.len(b) or #b) end)
	local best, bestWidth = "", -1
	for i = 1, math.min(#list, 250) do
		local p = Instance.new("GetTextBoundsParams")
		p.Text = list[i]
		p.Font = NH
		p.Size = 15
		p.Width = 100000
		local width = TS:GetTextBoundsAsync(p).X
		if width > bestWidth then best, bestWidth = list[i], width end
	end
	return best
end
local function stallRule(dt: DateTime): string
	return if dt:ToUniversalTime().Minute == 0 then "ddd h A" else "ddd h:mm A" -- Client.Stall: UNTIL_HOUR_FORMAT, UNTIL_MINUTE_FORMAT
end
local D = {
	finale = widest("ddd D MMM, h:mm A", { FINALE }), -- FINALE_FORMAT, FINALE_TIME_FORMAT
	weekUntil = widest("ddd D MMM, h:mm A", WEEK_ENDS), -- WEEK_UNTIL_FORMAT
	banner = widest("ddd D MMM", { FINALE }), -- FINALE_DATE_FORMAT
	weekNext = widest("ddd D MMM", WEEK_STARTS), -- WEEK_NEXT_FORMAT
	raceEnds = widest("ddd h:mm A", WEEK_ENDS), -- RACE_ENDS_FORMAT
	evDay = widest("ddd h:mm A", EVENING_STARTS), -- EVENING_DAY_FORMAT
	evTime = widest("h:mm A", EVENING_STARTS), -- EVENING_START_FORMAT
	stall = widest("", WEEK_ENDS, stallRule), -- Stall's until text
}
local EVENINGS = { "Golden Hour", "First Frost", "Harvest Moon", "Lantern Night" }
local LOOKS = { "Golden", "Frosted", "Moonlit", "Jack-o'-Lantern" }
local CROPS = { "Porcelain Doll", "Black Futsu", "Fairytale", "Kabocha", "Atlantic Giant" }

-- rig -----------------------------------------------------------------------------------------------------------------------------------
local old = CoreGui:FindFirstChild("ZZ_UiDesigner117Audit")
if old then old:Destroy() end
local root = Instance.new("ScreenGui")
root.Name = "ZZ_UiDesigner117Audit"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.ResetOnSpawn = false
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.Parent = CoreGui

local INSET = 58
local DEVICES = { { 844, 390, true }, { 812, 375, true }, { 667, 375, true }, { 1920, 1080, false } }
local out, problems = {}, 0
local function note(ok: boolean, text: string)
	if not ok then
		problems += 1
		table.insert(out, "  FAIL " .. text)
	end
end
local function info(text: string) table.insert(out, "  " .. text) end
local function frame(parent: Instance, w: number, h: number, y: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(w, h)
	f.Position = UDim2.fromOffset(0, y)
	f.Parent = parent
	return f
end
type Rect = { x0: number, y0: number, x1: number, y1: number }
local function rect(g: GuiObject): Rect
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return { x0 = p.X, y0 = p.Y, x1 = p.X + s.X, y1 = p.Y + s.Y }
end
local function hits(a: Rect, b: Rect): boolean return a.x0 < b.x1 and a.x1 > b.x0 and a.y0 < b.y1 and a.y1 > b.y0 end
local function fmt(r: Rect): string return string.format("x %.1f-%.1f y %.1f-%.1f (%.1f x %.1f)", r.x0, r.x1, r.y0, r.y1, r.x1 - r.x0, r.y1 - r.y0) end

local rigs = {}
for _, d in DEVICES do
	local W, H, phone = d[1], d[2], d[3]
	local dev = frame(root, W, H, 0)
	local safe = frame(dev, W, H - INSET, INSET)
	local rig: any = { W = W, H = H, phone = phone }
	local hud = frame(safe, W, H - INSET, 0)
	for _, name in { "Purse", "GoalChip", "RoundMarker", "BagButton", "EventChip" } do
		local c = SG.HudGui[name]:Clone()
		c.Visible = true
		c.Parent = hud
		rig[name] = c
	end
	rig.Purse.AnchorPoint = Vector2.zero
	rig.RoundMarker.Caption.Visible = true
	local action = frame(safe, W, H - INSET, 0)
	local bubble = SG.ActionGui.Bubble:Clone()
	bubble.Visible = true
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Position = UDim2.fromScale(0.5, 0.6)
	bubble:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = (208 + 6 + 84 + 20) / 96
	for _, b in bubble.Buttons:GetChildren() do
		if b:IsA("GuiButton") then b.Visible = b.Name == "TendButton" or b.Name == "FaceButton" end
	end
	bubble.Buttons.TendButton.KeyHint.Visible = true
	bubble.Buttons.FaceButton.KeyHint.Visible = true
	bubble.Parent = action
	rig.Bubble = bubble
	local moment = frame(dev, W, H, 0)
	local banner = SG.MomentGui.PrizeBanner:Clone()
	banner.Visible = true
	banner.Parent = moment
	rig.Banner = banner
	local seasonArea = frame(safe, W, H - INSET, 0)
	local picker = SG.SeasonGui.FacePicker:Clone()
	picker.Visible = true
	picker.Parent = seasonArea
	rig.Picker = picker
	local satchelArea = frame(safe, W, H - INSET, 0)
	local satchel = SG.SatchelGui.Satchel:Clone()
	satchel.Visible = true
	for _, p in satchel.Pages:GetChildren() do
		if p:IsA("GuiObject") then p.Visible = p.Name == "SeasonPage" end
	end
	local page = satchel.Pages.SeasonPage
	page.Header.DaysLeftLabel.Visible = true
	page.ResultCard.Visible = true
	page.PrizeCard.ShowMeButton.Visible = true
	satchel.Parent = satchelArea
	rig.Satchel = satchel
	local stallArea = frame(safe, W, H - INSET, 0)
	local stall = SG.StallGui.Stall:Clone()
	stall.Visible = true
	local card = stall.Cards.RowTemplate
	card.Visible = true
	card.NewBadge.Visible = true
	card.UntilLabel.Visible = true
	card.NameLabel.TextYAlignment = Enum.TextYAlignment.Top
	stall.Parent = stallArea
	rig.Card = card
	table.insert(rigs, rig)
end

-- label probes: { label, name, texts, truncates }
local function probes(rig: any): { any }
	local list = {}
	local function add(label: TextLabel, name: string, texts: { string }, truncates: boolean?)
		table.insert(list, { label = label, name = name, texts = texts, truncates = truncates })
	end
	local chip, cap = rig.EventChip, rig.RoundMarker.Caption.Face.CaptionLabel
	add(chip.NameLabel, "EventChip.NameLabel", EVENINGS)
	add(chip.TimeLabel, "EventChip.TimeLabel", { C("EventLeft", { time = "20:00" }), C("EventLeft", { time = "19:59" }), C("EventSoon", { time = "2:00" }), C("EventSoon", { time = "1:59" }) })
	add(cap, "Caption.CaptionLabel", { C("MarkerCountdown", { time = "10:00" }), C("MarkerCountdown", { time = "9:59" }), C("MarkerNow"), C("MarkerCaptionCall"), C("MarkerCaptionNext"), C("PlaceSoFar", { place = "1st" }), C("PlaceSoFar", { place = "3rd" }), C("PlaceEntered") })
	local tend, face = rig.Bubble.Buttons.TendButton, rig.Bubble.Buttons.FaceButton
	add(tend.Label, "TendButton.Label", { C("ButtonPrizePlant"), C("ButtonTend"), C("ButtonTended") })
	add(tend.StatusLabel, "TendButton.StatusLabel", { "", C("FloatLbs", { lbs = "920" }), C("TendNext", { time = "2h 40m" }), C("TendCount", { n = 4, total = 4 }), C("TendNext", { time = "23h 59m" }) })
	add(tend.KeyHint, "TendButton.KeyHint", { "E" })
	add(face.Label, "FaceButton.Label", { C("ButtonFace") })
	add(face.KeyHint, "FaceButton.KeyHint", { "F" })
	local b = rig.Banner
	add(b.TitleLabel, "PrizeBanner.TitleLabel", { C("PrizeBannerPlanted"), C("PrizeBannerTend", { n = 37, lbs = "36,260" }), C("PrizeBannerTend", { n = 9, lbs = "2,520" }), C("PrizeBannerMedal", { medal = "Champion" }), C("PrizeBannerMedal", { medal = "Bronze" }) })
	add(b.DetailLabel, "PrizeBanner.DetailLabel", { C("PrizeBannerPlantedDetail", { date = D.banner }), C("PrizeBannerPlantedDetail", { date = "Sat 28 Nov" }), C("PrizeBannerPlantedDetail", { date = "Sun 29 Nov" }), C("MedalNext", { medal = "Champion", lbs = "30,000" }), C("DonePrizeTend", { lbs = "920" }), C("SeasonFinale", { date = D.finale }), C("SeasonFinale", { date = "Sat 28 Nov, 1:00 PM" }) })
	add(rig.Picker.Title, "FacePicker.Title", { C("FaceTitle") })
	for _, name in { "SeedsTab", "IndexTab", "SeasonTab", "TreatsTab" } do
		add(rig.Satchel.Tabs[name].Label, name .. ".Label", { C("Tab" .. string.sub(name, 1, -4)) })
	end
	local p = rig.Satchel.Pages.SeasonPage
	add(p.Header.TitleLabel, "Season.Header.TitleLabel", { C("SeasonTitle") })
	add(p.Header.FinaleLabel, "Season.Header.FinaleLabel", { C("SeasonFinale", { date = D.finale }), C("SeasonFinale", { date = "Sat 28 Nov, 1:00 PM" }), C("SeasonClosed") })
	add(p.Header.DaysLeftLabel, "Season.Header.DaysLeftLabel", { C("SeasonDaysLeft", { n = 44 }), C("SeasonDaysLeft", { n = 38 }), C("SeasonDayLeft") })
	add(p.ResultCard.ResultLabel, "Season.ResultCard.ResultLabel", { C("ResultDetail", { lbs = "36,260", medal = "Champion", coins = "36,260" }), C("ResultEntry", { lbs = "2,499", coins = "2,499" }), C("ResultDetail", { lbs = "2,500", medal = "Bronze", coins = "2,500" }) })
	add(p.PrizeCard.WeightLabel, "Season.PrizeCard.WeightLabel", { C("PrizeWeight", { lbs = "36,260" }), C("PrizeWeight", { lbs = "470" }) })
	add(p.PrizeCard.DaysLabel, "Season.PrizeCard.DaysLabel", { C("PrizeDays", { n = 37 }), C("PrizeDay") })
	add(p.PrizeCard.NextMedalLabel, "Season.PrizeCard.NextMedalLabel", { C("MedalNext", { medal = "Champion", lbs = "30,000" }), C("MedalNext", { medal = "Bronze", lbs = "2,500" }) })
	add(p.PrizeCard.StatusLabel, "Season.PrizeCard.StatusLabel", { C("PrizeReady"), C("TendNext", { time = "23h 59m" }), C("PrizeNone"), C("PrizeWaiting"), C("SeasonClosed") })
	add(p.PrizeCard.ShowMeButton.Label, "Season.ShowMeButton.Label", { "Show me" })
	for _, tier in { { "Bronze", "2,500" }, { "Silver", "7,500" }, { "Gold", "15,000" }, { "Champion", "30,000" } } do
		add(p.Medals[tier[1]].LbsLabel, "Season.Medals." .. tier[1] .. ".LbsLabel", { C("PrizeWeight", { lbs = tier[2] }) })
	end
	add(p.Evenings.Title, "Season.Evenings.Title", { "Fair evenings" })
	for k = 1, 3 do
		local row = p.Evenings["Evening" .. k]
		add(row.NameLabel, "Season.Evening" .. k .. ".NameLabel", EVENINGS)
		local looks = {}
		for _, look in LOOKS do table.insert(looks, C("EventLook", { look = look })) end
		add(row.LookLabel, "Season.Evening" .. k .. ".LookLabel", looks)
		add(row.TimeLabel, "Season.Evening" .. k .. ".TimeLabel", { C("EventLeft", { time = "20:00" }), D.evDay, D.evTime, "Fri 12:37 AM" })
	end
	add(p.WeekCard.TitleLabel, "Season.WeekCard.TitleLabel", { "This week" })
	add(p.WeekCard.NameLabel, "Season.WeekCard.NameLabel", { "Porcelain Doll", "Black Futsu", "Fairytale", "Kabocha", C("WeekEncore") })
	add(p.WeekCard.UntilLabel, "Season.WeekCard.UntilLabel", { C("StallUntil", { date = D.weekUntil }), C("StallUntil", { date = "Fri 30 Oct, 4:00 PM" }), C("StallUntil", { date = "Sat 28 Nov, 1:00 PM" }) })
	add(p.WeekCard.NextLabel, "Season.WeekCard.NextLabel", { C("WeekNext", { crop = "Black Futsu", date = D.weekNext }), C("WeekNext", { crop = "Fairytale", date = D.weekNext }), C("WeekNext", { crop = "Kabocha", date = "Fri 13 Nov" }) })
	local week = { "This week's heaviest Porcelain Doll", "This week's heaviest Black Futsu", "This week's heaviest fall pumpkin" }
	add(p.WeekRace.Title, "Season.WeekRace.Title", week)
	add(p.WeekRace.YouLabel, "Season.WeekRace.YouLabel", { C("RaceYou", { lbs = "123,456", n = 10 }), C("RaceOut", { total = 10 }) })
	add(p.WeekRace.EndsLabel, "Season.WeekRace.EndsLabel", { C("RaceEnds", { date = D.raceEnds }), C("RaceEnds", { date = "Fri 4:00 PM" }) })
	add(p.WeekRace.NoteLabel, "Season.WeekRace.NoteLabel", { C("WeekRaceNote") })
	add(p.PrizeRace.Title, "Season.PrizeRace.Title", { "Top Prize Pumpkins" })
	add(p.PrizeRace.YouLabel, "Season.PrizeRace.YouLabel", { C("PrizeRaceYou", { lbs = "36,260", n = 10 }), C("RaceOut", { total = 10 }) })
	for _, race in { "WeekRace", "PrizeRace" } do
		for k = 1, 10 do
			local row = p[race]["Row" .. k]
			add(row.RankLabel, "Season." .. race .. ".Row" .. k .. ".RankLabel", { tostring(k) })
			add(row.NameLabel, "Season." .. race .. ".Row" .. k .. ".NameLabel", { "Sophisticated_Garden", "Partydude896" }, true)
			add(row.LbsLabel, "Season." .. race .. ".Row" .. k .. ".LbsLabel", { C("PrizeWeight", { lbs = "999,999" }), C("PrizeWeight", { lbs = "123,456" }) })
		end
	end
	local card = rig.Card
	add(card.NewBadge.Label, "StallCard.NewBadge.Label", { C("StallNew") })
	add(card.UntilLabel, "StallCard.UntilLabel", { C("StallUntil", { date = D.stall }), C("StallUntil", { date = "Fri 4 PM" }), C("StallUntil", { date = "Fri 9:30 PM" }), C("StallUntil", { date = "Fri 12:30 PM" }), C("StallUntil", { date = "Sat 12 AM" }) })
	add(card.NameLabel, "StallCard.NameLabel (top aligned)", CROPS)
	return list
end

task.wait()
task.wait()
-- Hud.layoutTop's arithmetic, and the Season page's canvas from its layout
for _, rig in rigs do
	local purse, chip, marker, eventChip = rig.Purse, rig.GoalChip, rig.RoundMarker, rig.EventChip
	local pw, cw, mw = purse.AbsoluteSize.X, chip.AbsoluteSize.X, marker.AbsoluteSize.X
	local gap = 10 * purse.AbsoluteSize.Y / 50
	local total = pw + gap + cw + gap + mw
	local rowY = chip.Position.Y
	purse.Position = UDim2.new(UDim.new(0.5, -total / 2), rowY)
	chip.Position = UDim2.new(UDim.new(0.5, -total / 2 + pw + gap), rowY)
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = UDim2.new(0.5, -total / 2 + pw + gap + cw + gap + mw / 2, rowY.Scale, rowY.Offset + marker.AbsoluteSize.Y / 2)
	local rowHeight = math.max(purse.AbsoluteSize.Y, chip.AbsoluteSize.Y, marker.AbsoluteSize.Y)
	eventChip.AnchorPoint = Vector2.zero
	eventChip.Position = UDim2.new(0.019, 0, rowY.Scale, rowY.Offset + rowHeight + 6 * purse.AbsoluteSize.Y / 50)
	local page = rig.Satchel.Pages.SeasonPage
	page.CanvasSize = UDim2.fromOffset(0, page.UIListLayout.AbsoluteContentSize.Y + 8)
end
task.wait()
task.wait()

-- A. text fit, every probe, every variant; B/C. targets and zones
for _, rig in rigs do
	local list = probes(rig)
	local worst = 0
	for _, pr in list do worst = math.max(worst, #pr.texts) end
	local failed: { [any]: string } = {}
	local unmeasured: { [any]: boolean } = {}
	for v = 1, worst do
		for _, pr in list do pr.label.Text = pr.texts[math.min(v, #pr.texts)] end
		task.wait()
		for _, pr in list do
			local text = pr.label.Text
			if text ~= "" and pr.label.TextBounds.X == 0 and pr.label.TextBounds.Y == 0 then
				unmeasured[pr] = true
			elseif text ~= "" and not pr.label.TextFits and not pr.truncates and failed[pr] == nil then
				failed[pr] = string.format("%q (visible bounds %d x %d in %d x %d)", text, pr.label.TextBounds.X, pr.label.TextBounds.Y, pr.label.AbsoluteSize.X, pr.label.AbsoluteSize.Y)
			end
		end
	end
	table.insert(out, string.format("DEVICE %dx%d%s: %d labels probed", rig.W, rig.H, if rig.phone then " (phone)" else "", #list))
	for _, pr in list do
		if failed[pr] then note(false, "text does not fit: " .. pr.name .. " " .. failed[pr]) end
		if unmeasured[pr] then note(false, "text not measured (TextBounds 0): " .. pr.name) end
	end
	local W, H, phone = rig.W, rig.H, rig.phone
	local jump = 180 * H / 390
	local jumpZone: Rect = { x0 = W - jump, y0 = H - jump, x1 = W, y1 = H }
	local moveZone: Rect = { x0 = 0, y0 = INSET + 0.33 * (H - INSET), x1 = 0.4 * W, y1 = H }
	local band: Rect = { x0 = 0, y0 = 0, x1 = W, y1 = INSET }
	local chipR = rect(rig.EventChip)
	local captionR = rect(rig.RoundMarker.Caption.Face)
	info("EventChip " .. fmt(chipR) .. " | Caption face " .. fmt(captionR) .. " | Purse " .. fmt(rect(rig.Purse)) .. " | GoalChip " .. fmt(rect(rig.GoalChip)) .. " | Marker " .. fmt(rect(rig.RoundMarker)))
	note(chipR.y1 - chipR.y0 >= 44, "EventChip at least 44 px tall")
	for name, r in { Purse = rect(rig.Purse), GoalChip = rect(rig.GoalChip), RoundMarker = rect(rig.RoundMarker), Caption = captionR, BagButton = rect(rig.BagButton) } do
		note(not hits(chipR, r), "EventChip clear of " .. name)
	end
	note(not hits(captionR, rect(rig.BagButton)), "marker caption clear of the BagButton")
	note(not hits(chipR, band) and not hits(captionR, band), "EventChip and caption below the top 58 px band")
	if phone then
		note(not hits(chipR, moveZone), string.format("EventChip clear of the thumbstick zone (chip bottom %.1f, zone top %.1f)", chipR.y1, moveZone.y0))
		note(not hits(chipR, jumpZone) and not hits(captionR, jumpZone), "EventChip and caption clear of the jump zone")
		info(string.format("EventChip bottom %.1f against the thumbstick zone top %.1f (%.1f px clear)", chipR.y1, moveZone.y0, moveZone.y0 - chipR.y1))
	end
	local tendR, faceR = rect(rig.Bubble.Buttons.TendButton), rect(rig.Bubble.Buttons.FaceButton)
	info("TendButton " .. fmt(tendR) .. " | FaceButton " .. fmt(faceR))
	note(tendR.y1 - tendR.y0 >= 44 and tendR.x1 - tendR.x0 >= 44 and faceR.y1 - faceR.y0 >= 44 and faceR.x1 - faceR.x0 >= 44, "TendButton and FaceButton at least 44 px")
	local bannerR = rect(rig.Banner)
	local shadowR: Rect = { x0 = bannerR.x0, y0 = bannerR.y0, x1 = bannerR.x1, y1 = bannerR.y1 + 4 }
	local portraitR = rect(rig.Banner.Portrait)
	info("PrizeBanner " .. fmt(bannerR) .. " | its Portrait " .. fmt(portraitR))
	note(not hits(portraitR, band) and not hits(bannerR, band), "PrizeBanner and its portrait below the top 58 px band")
	if phone then
		note(not hits(shadowR, moveZone), string.format("PrizeBanner with its shadow (bottom %.1f) clear of the thumbstick zone (top %.1f)", shadowR.y1, moveZone.y0))
		note(not hits(shadowR, jumpZone), "PrizeBanner clear of the jump zone")
	end
	local pickerR = rect(rig.Picker)
	info("FacePicker " .. fmt(pickerR))
	for k = 1, 6 do
		local f = rig.Picker.Faces["Face" .. k]
		note(f.AbsoluteSize.X >= 64 and f.AbsoluteSize.Y >= 64, string.format("Face%d at least 64 px (%.1f x %.1f)", k, f.AbsoluteSize.X, f.AbsoluteSize.Y))
	end
	local closeR = rect(rig.Picker.CloseButton)
	note(closeR.x1 - closeR.x0 >= 44 and closeR.y1 - closeR.y0 >= 44, "FacePicker.CloseButton at least 44 px " .. fmt(closeR))
	note(not hits(closeR, rect(rig.Picker.Title)), "FacePicker.CloseButton clear of its Title")
	if phone then note(not hits(pickerR, jumpZone), "FacePicker clear of the jump zone") end
	local closeTab, rightmost = rect(rig.Satchel.CloseButton), 0
	local tabWidths = {}
	for _, name in { "SeedsTab", "IndexTab", "SeasonTab", "TreatsTab", "GiftTab", "RibbonsTab" } do
		local r = rect(rig.Satchel.Tabs[name])
		rightmost = math.max(rightmost, r.x1)
		table.insert(tabWidths, string.format("%s %.1f", string.sub(name, 1, -4), r.x1 - r.x0))
		note(r.x1 - r.x0 >= 44 and r.y1 - r.y0 >= 44, string.format("%s at least 44 px (%.1f x %.1f)", name, r.x1 - r.x0, r.y1 - r.y0))
	end
	info("tab widths: " .. table.concat(tabWidths, ", ") .. string.format("; the tab row ends %.1f px before the CloseButton", closeTab.x0 - rightmost))
	note(rightmost < closeTab.x0, "tab row clear of the Satchel CloseButton")
	note(closeTab.x1 - closeTab.x0 >= 44 and closeTab.y1 - closeTab.y0 >= 44, "Satchel CloseButton at least 44 px " .. fmt(closeTab))
	local page = rig.Satchel.Pages.SeasonPage
	note(page.PrizeCard.ShowMeButton.AbsoluteSize.Y >= 44 and page.PrizeCard.ShowMeButton.AbsoluteSize.X >= 44, string.format("ShowMeButton at least 44 px (%.1f x %.1f)", page.PrizeCard.ShowMeButton.AbsoluteSize.X, page.PrizeCard.ShowMeButton.AbsoluteSize.Y))
	info(string.format("SeasonPage %.1f x %.1f, content %.1f px (%.1f screens); race row %.1f px tall", page.AbsoluteSize.X, page.AbsoluteSize.Y, page.UIListLayout.AbsoluteContentSize.Y, page.UIListLayout.AbsoluteContentSize.Y / page.AbsoluteSize.Y, page.WeekRace.Row1.AbsoluteSize.Y))
	local card = rig.Card
	note(not hits(rect(card.NewBadge), rect(card.MoonBadge)), "NewBadge clear of the MoonBadge")
	local pill, badge = rect(card.RarityPill), rect(card.NewBadge)
	note(math.abs(pill.x0 - badge.x0) < 0.5 and math.abs(pill.y0 - badge.y0) < 0.5 and math.abs(pill.x1 - badge.x1) < 0.5 and math.abs(pill.y1 - badge.y1) < 0.5, "NewBadge lies exactly over the RarityPill")
	card.NameLabel.Text = "Porcelain Doll"
	task.wait()
	note(card.NameLabel.AbsolutePosition.Y + card.NameLabel.TextBounds.Y <= card.UntilLabel.AbsolutePosition.Y + 1, string.format("the card name's first line ends above UntilLabel (%.1f <= %.1f)", card.NameLabel.AbsolutePosition.Y + card.NameLabel.TextBounds.Y, card.UntilLabel.AbsolutePosition.Y))
end

-- D. contrast, 844x390 only: the backdrop of each label by the draw order (its own background first, then the painted objects drawn before it)
local function lin(c: number): number return if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4 end
local function lum(c: Color3): number return 0.2126 * lin(c.R) + 0.7152 * lin(c.G) + 0.0722 * lin(c.B) end
local function ratio(a: Color3, b: Color3): number
	local la, lb = lum(a), lum(b)
	if la < lb then la, lb = lb, la end
	return (la + 0.05) / (lb + 0.05)
end
local function simple(c: Color3): number return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B end
local function gradientColor(g: UIGradient, t: number): Color3
	local k = g.Color.Keypoints
	t = math.clamp(t, 0, 1)
	for i = 1, #k - 1 do
		if t <= k[i + 1].Time then
			local a, b = k[i], k[i + 1]
			local f = if b.Time == a.Time then 0 else (t - a.Time) / (b.Time - a.Time)
			return a.Value:Lerp(b.Value, f)
		end
	end
	return k[#k].Value
end
local function paint(o: GuiObject, px: number, py: number): Color3
	local base = o.BackgroundColor3
	local g = o:FindFirstChildOfClass("UIGradient")
	if g and g.Enabled then
		local pos, size = o.AbsolutePosition, o.AbsoluteSize
		local u, v = (px - pos.X) / math.max(size.X, 1), (py - pos.Y) / math.max(size.Y, 1)
		local rot = math.rad(g.Rotation)
		local t = 0.5 + (u - 0.5) * math.cos(rot) + (v - 0.5) * math.sin(rot)
		local gc = gradientColor(g, t)
		base = Color3.new(base.R * gc.R, base.G * gc.G, base.B * gc.B)
	end
	return base
end
local function drawOrder(rootObj: GuiObject): { GuiObject }
	local list = {}
	local function visit(o: GuiObject)
		if not o.Visible then return end
		table.insert(list, o)
		local kids = {}
		for i, c in o:GetChildren() do
			if c:IsA("GuiObject") then table.insert(kids, { c, i }) end
		end
		table.sort(kids, function(a, b)
			if a[1].ZIndex ~= b[1].ZIndex then return a[1].ZIndex < b[1].ZIndex end
			return a[2] < b[2]
		end)
		for _, kid in kids do visit(kid[1]) end
	end
	visit(rootObj)
	return list
end
local function inside(c: GuiObject, x: number, y: number): boolean
	local p, s = c.AbsolutePosition, c.AbsoluteSize
	return x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y
end
local function judge(o: TextLabel, order: { GuiObject }, index: number, textTransparency: number, results: any)
	local cx, cy = o.AbsolutePosition.X + o.AbsoluteSize.X / 2, o.AbsolutePosition.Y + o.AbsoluteSize.Y / 2
	local scroller = o:FindFirstAncestorWhichIsA("ScrollingFrame")
	local sy = cy
	if scroller then
		local p, s = scroller.AbsolutePosition, scroller.AbsoluteSize
		sy = math.clamp(cy, p.Y + 1, p.Y + s.Y - 1) -- behind the scroll window: what it shows once scrolled into view
	end
	local back: GuiObject? = nil
	for i = index, 1, -1 do
		local c = order[i]
		if c.BackgroundTransparency < 0.5 then
			local useY = if scroller and c ~= scroller and not c:IsDescendantOf(scroller) then sy else cy
			if c == o or inside(c, cx, useY) then
				back = c
				break
			end
		end
	end
	local tcolor = o.TextColor3
	local outline = nil
	for _, ch in o:GetChildren() do
		if ch:IsA("UIStroke") and ch.Enabled and ch.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and ch.Transparency < 0.5 and ch.Thickness >= 1 then outline = ch.Color end
	end
	local name = string.gsub(o:GetFullName(), "^.-ZZ_UiDesigner117Audit%.", "")
	name = string.gsub(name, "^Frame%.Frame%.Frame%.", "")
	if back == nil then
		if outline == nil then table.insert(results.noBackdrop, name) end
		return
	end
	local bg = paint(back, cx, if back == o or (scroller and (back:IsDescendantOf(scroller))) then cy else sy)
	local effective = tcolor:Lerp(bg, math.clamp(textTransparency, 0, 1))
	local r = ratio(effective, bg)
	local diff = math.abs(simple(effective) - simple(bg))
	local ro = if outline then ratio(effective, outline) else 0
	local okPlain = r >= 3 or diff >= 0.4
	local okOutline = outline ~= nil and (ro >= 3 or math.abs(simple(effective) - simple(outline)) >= 0.4)
	if textTransparency >= 0.9 then table.insert(results.lows, name .. " INVISIBLE (TextTransparency " .. textTransparency .. ")") end
	if not okPlain and not okOutline then
		table.insert(results.lows, string.format("%s: text #%s (transparency %.2f) on %s #%s = %.2f:1 (lumDiff %.2f)%s", name, tcolor:ToHex(), textTransparency, back.Name, bg:ToHex(), r, diff, if outline then string.format(", outline #%s %.2f:1", outline:ToHex(), ro) else ", no outline"))
	elseif r < 4.5 then
		table.insert(results.weak, string.format("%s %.2f:1%s", name, r, if outline then " +outline" else ""))
	end
end
do
	local rig = rigs[1]
	local trees = { rig.EventChip, rig.RoundMarker, rig.Bubble, rig.Banner, rig.Picker, rig.Satchel, rig.Card }
	local results = { lows = {}, weak = {}, noBackdrop = {} }
	local checked = 0
	for _, tree in trees do
		local order = drawOrder(tree)
		for index, o in order do
			if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" then
				checked += 1
				judge(o, order, index, o.TextTransparency, results)
			end
		end
	end
	-- the dimmed TendButton (ActionBubble's DIM_PRICE 0.35 on the Label; the StatusLabel stays at 0)
	do
		local order = drawOrder(rig.Bubble)
		for index, o in order do
			if o == rig.Bubble.Buttons.TendButton.Label then
				checked += 1
				local before = #results.lows
				judge(o, order, index, 0.35, results)
				if #results.lows > before then results.lows[#results.lows] = "(dimmed, 0.35) " .. results.lows[#results.lows] end
			end
		end
	end
	table.insert(out, string.format("CONTRAST (844x390, backdrop by draw order): %d labels checked; %d below 3:1 with no outline; %d between 3:1 and 4.5:1; %d with no backdrop and no outline", checked, #results.lows, #results.weak, #results.noBackdrop))
	for _, l in results.lows do note(false, "contrast " .. l) end
	for _, l in results.noBackdrop do note(false, "no backdrop and no outline: " .. l) end
	if #results.weak > 0 then
		table.insert(out, "  weak but passing (3:1 to 4.5:1): " .. table.concat(results.weak, "; "))
	end
end

root:Destroy()
table.insert(out, 1, string.format("v2-d4-51b-audit-screen-pass2: %d problem(s)", problems))
local summary = {}
for key, text in D do table.insert(summary, key .. "=" .. text) end
table.sort(summary)
table.insert(out, 2, "widest dates (real instants, 19 locales, 39 time zones): " .. table.concat(summary, " | "))
return table.concat(out, "\n")
