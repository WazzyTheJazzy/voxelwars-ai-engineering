-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), read chunk 52: the longest real words of the loading programme.
-- The Edit VM's require cache holds a pre-fix Balance (no Loading.EveningWeekdayAfterSeconds), so FairShowcase.programmeAt
-- errors here (luau-notes gotcha). This chunk mirrors programmeAt from the current Source (reports/v2/149 fix round) with
-- the fix round's 43200 as a local, using the real FairShowcase.Rules for every rule but eveningNext (mirrored from the
-- Source). It sweeps the whole season (every 30 minutes in the machine's time zone and locale, UTC as well, then every
-- 3 hours in 14 other locales for the date and time forms), collects every distinct heading, name, when and lead, and
-- measures the longest in the shipped label's font and size (labels in CoreGui, destroyed at the end). It prints the
-- widest strings per slot and any string over A1's limits (name 24, when 30, lead 60 characters). Read-only for the place.
local RS = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local Content = require(RS.Shared.Config.Content) :: any
local FairShowcase = require(RS.Shared.FairShowcase) :: any
local SeasonCalendar = require(RS.Shared.SeasonCalendar) :: any
local DayMath = require(RS.Shared.DayMath) :: any
local EVENING_WEEKDAY_AFTER_SECONDS = 43200 -- Balance.Loading.EveningWeekdayAfterSeconds in the Source (line 584)
local MAX_ROWS = 5 -- Balance.Loading.MaxRows
local FORMAT_DATE, FORMAT_DATE_TIME, FORMAT_TIME, FORMAT_DAY_TIME = "ddd D MMM", "ddd D MMM, h:mm A", "h:mm A", "ddd h:mm A"
local States = SeasonCalendar.States
local out: { string } = {}

local function formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return grouped
end
local function fill(copyKey: string, values: { [string]: any }): string?
	local template = Content.Copy[copyKey]
	if template == nil then
		return nil
	end
	local complete = true
	local filled = string.gsub(template, "{(%w+)}", function(key: string): string
		local value = values[key]
		if value == nil then
			complete = false
			return ""
		end
		return if type(value) == "number" then formatWhole(value) else value
	end)
	return if complete then filled else nil
end
local function clockAt(t: number, locale: string?, universal: boolean): any
	local loc = locale or LocalizationService.RobloxLocaleId
	local function format(at: number, pattern: string): string
		local ok, text = pcall(function(): string
			local stamp = DateTime.fromUnixTimestamp(at)
			return if universal then stamp:FormatUniversalTime(pattern, loc) else stamp:FormatLocalTime(pattern, loc)
		end)
		return if ok and typeof(text) == "string" then text else ""
	end
	local function dayOf(at: number): number
		if universal then
			return DayMath.utcDay(at)
		end
		local date = DateTime.fromUnixTimestamp(at):ToLocalTime()
		return DayMath.utcDay(DateTime.fromUniversalTime(date.Year, date.Month, date.Day).UnixTimestamp)
	end
	local row, state = SeasonCalendar.seasonAt(t)
	local event = SeasonCalendar.fairEvent(row, t)
	local nextEvent, nextEventAt = SeasonCalendar.nextFairEvent(row, t)
	return { t = t, row = row, state = state, event = event, nextEvent = nextEvent, nextEventAt = nextEventAt, format = format, dayOf = dayOf }
end
local function eveningNext(_card: any, clock: any): any
	local row = clock.row
	if row == nil or clock.t < row.openAt or clock.t >= row.endsAt or clock.event > 0 then
		return nil
	end
	local event = Content.FairEvents[clock.nextEvent]
	if event == nil then
		return nil
	end
	local look = Content.MutationById[event.lookId]
	local at = clock.nextEventAt
	local sameDay = clock.dayOf(at) == clock.dayOf(clock.t)
	local soon = at - clock.t < EVENING_WEEKDAY_AFTER_SECONDS
	local time = clock.format(at, if sameDay or soon then FORMAT_TIME else FORMAT_DAY_TIME)
	return { values = { event = event.displayName, look = if look then look.displayName else "", time = time }, soon = false }
end
local function programmeAt(t: number, locale: string?, universal: boolean): any
	local clock = clockAt(t, locale, universal)
	local entries: { any } = {}
	for order, card in Content.LoadingCards do
		local rule = if card.rule == "eveningNext" then eveningNext else FairShowcase.Rules[card.rule]
		local result = if rule then rule(card, clock) else nil
		if result then
			local priority = if result.soon and card.prioritySoon then card.prioritySoon else card.priority
			table.insert(entries, { card = card, shown = result, order = order, priority = priority })
		end
	end
	table.sort(entries, function(a: any, b: any): boolean
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.order < b.order
	end)
	local rows: { any } = {}
	for _, entry in entries do
		if #rows >= MAX_ROWS then
			break
		end
		local card, result = entry.card, entry.shown
		local nameKey = if result.soon and card.nameSoon then card.nameSoon else card.name
		local whenKey = result.whenKey or (if result.soon and card.whenSoon then card.whenSoon else card.when)
		local name, when, lead = fill(nameKey, result.values), fill(whenKey, result.values), fill(card.lead, result.values)
		if name and when and lead then
			table.insert(rows, { id = card.id, name = name, when = when, lead = lead })
		end
	end
	return { heading = fill("LoadHeading", { date = clock.format(t, FORMAT_DATE) }) or "", rows = rows }
end

-- sanity: the mirrored programme at the walkthrough clock (Thu 29 Oct 12:30 UTC) must read as the Game Master's table
local lo, hi = math.huge, 0
for _, season in Content.Seasons do
	lo = math.min(lo, season.openAt)
	hi = math.max(hi, season.endsAt)
end
local sample = programmeAt(1793363400, "en-us", true)
local ids: { string } = {}
for _, row in sample.rows do
	table.insert(ids, row.id)
end
table.insert(out, string.format("mirror check at 1793363400 (UTC): %s | heading %q | LoadingCards %d", table.concat(ids, ","), sample.heading, #Content.LoadingCards))
local T0, T1 = lo - 3 * 86400, hi + 3 * 86400
table.insert(out, string.format("sweep t %d .. %d (%.1f days)", T0, T1, (T1 - T0) / 86400))
local slots: { [string]: { [string]: string } } = { heading = {}, name = {}, when = {}, lead = {} }
local function take(programme: any, tag: string)
	slots.heading[programme.heading] = slots.heading[programme.heading] or tag
	for _, row in programme.rows do
		slots.name[row.name] = slots.name[row.name] or (row.id .. "/" .. tag)
		slots.when[row.when] = slots.when[row.when] or (row.id .. "/" .. tag)
		slots.lead[row.lead] = slots.lead[row.lead] or (row.id .. "/" .. tag)
	end
end
local calls = 0
local t = T0
while t < T1 do
	take(programmeAt(t, nil, false), "local")
	take(programmeAt(t, nil, true), "utc")
	t += 1800
	calls += 1
	if calls % 300 == 0 then
		task.wait()
	end
end
local LOCALES = { "es-es", "pt-br", "fr-fr", "de-de", "it-it", "ru-ru", "ja-jp", "ko-kr", "zh-cn", "vi-vn", "tr-tr", "id-id", "pl-pl", "th-th" }
local usable: { string } = {}
for _, loc in LOCALES do
	local ok, text = pcall(function(): string
		return DateTime.fromUnixTimestamp(T0):FormatLocalTime("ddd D MMM, h:mm A", loc)
	end)
	if ok and text ~= "" then
		table.insert(usable, loc)
		t = T0
		while t < T1 do
			take(programmeAt(t, loc, false), loc)
			t += 10800
			calls += 1
			if calls % 300 == 0 then
				task.wait()
			end
		end
	end
end
table.insert(out, "locales swept: en (local + utc), " .. table.concat(usable, " ") .. string.format(" (%d programmeAt calls)", calls))
-- measure
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCKIEST = "rbxasset://fonts/families/LuckiestGuy.json"
local root = Instance.new("ScreenGui")
root.Name = "ZZ_D41UiDesigner"
root.Parent = CoreGui
type Spec = { slot: string, label: string, font: Font, size: number }
local SPECS: { Spec } = {
	{ slot = "heading", label = "Heading LuckiestGuy 18", font = Font.new(LUCKIEST), size = 18 },
	{ slot = "name", label = "Row name Nunito ExtraBold 17", font = Font.new(NUNITO, Enum.FontWeight.ExtraBold), size = 17 },
	{ slot = "name", label = "Lead headline LuckiestGuy 24", font = Font.new(LUCKIEST), size = 24 },
	{ slot = "when", label = "Row when Nunito Bold 15", font = Font.new(NUNITO, Enum.FontWeight.Bold), size = 15 },
	{ slot = "when", label = "Lead chip Nunito Heavy 15", font = Font.new(NUNITO, Enum.FontWeight.Heavy), size = 15 },
	{ slot = "lead", label = "Lead line Nunito Heavy 16", font = Font.new(NUNITO, Enum.FontWeight.Heavy), size = 16 },
}
local LIMIT = { name = 24, when = 30, lead = 60 }
for _, spec in SPECS do
	local strings: { string } = {}
	for text in slots[spec.slot] do
		table.insert(strings, text)
	end
	table.sort(strings, function(a: string, b: string): boolean
		return utf8.len(a) > utf8.len(b) or (utf8.len(a) == utf8.len(b) and a < b)
	end)
	-- measure the 60 longest by characters (width follows length; the widest is among them)
	local labels: { [string]: TextLabel } = {}
	for i = 1, math.min(#strings, 60) do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.TextWrapped = false
		label.FontFace = spec.font
		label.TextSize = spec.size
		label.Text = strings[i]
		label.Position = UDim2.fromOffset(0, i * 30)
		label.Parent = root
		labels[strings[i]] = label
	end
	task.wait()
	task.wait()
	local widths: { { text: string, w: number } } = {}
	for text, label in labels do
		table.insert(widths, { text = text, w = label.TextBounds.X })
	end
	table.sort(widths, function(a: any, b: any): boolean
		return a.w > b.w
	end)
	local over = 0
	local limit = LIMIT[spec.slot]
	if limit then
		for text in slots[spec.slot] do
			if (utf8.len(text) or 0) > limit then
				over += 1
			end
		end
	end
	local distinct = 0
	for _ in slots[spec.slot] do
		distinct += 1
	end
	table.insert(out, string.format("%s: %d distinct, longest %d chars%s", spec.label, distinct, utf8.len(strings[1]) or 0, if limit then string.format(", %d over the %d-char limit", over, limit) else ""))
	for i = 1, math.min(5, #widths) do
		table.insert(out, string.format("   %5.1f px  %2d ch  [%s]  %q", widths[i].w, utf8.len(widths[i].text) or 0, slots[spec.slot][widths[i].text], widths[i].text))
	end
	for _, label in labels do
		label:Destroy()
	end
end
root:Destroy()
return table.concat(out, "\n")
