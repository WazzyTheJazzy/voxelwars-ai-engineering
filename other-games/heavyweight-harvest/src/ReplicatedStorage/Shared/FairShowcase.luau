--!strict
-- FairShowcase: the loading programme's page (architecture-v2-drop4-1 A1, Scripts Detail). Pure: it
-- reads no clock, touches no world Instance and keeps no state; the time t is an argument (the
-- caller passes its season clock, server time plus the Studio-only SeasonClockOffset). It requires
-- Balance, Content, Portraits, SeasonCalendar, DayMath and, since Drop 5, FairRules.
-- ReplicatedFirst.LoadingScreen draws what programmeAt returns, and the playtester's Test 6 checks
-- Rules and configProblems. Drop 5's one outside read: unless options.fairOpen says, the fair's
-- games count as open only while ReplicatedStorage's FairOpen attribute (FairCardService) is true,
-- so a live server's page never shows a game before Balance.Fair.LiveEnabled.
--
-- programmeAt(t) evaluates every Content.LoadingCards row's rule at t, keeps the rows that show,
-- sorts them by priority (a row shown "soon" takes its prioritySoon; ties keep row order) and keeps
-- the first Loading.MaxRows. Each row carries its pictures as images (Portraits.Loading for the
-- lead, a Portraits key for the 32 px icon), and its name, when and lead as Content.Copy lines
-- filled from the rule's {key} values. A row whose words cannot be filled is left out. Dates are
-- the player's own time zone and locale (LocalizationService.RobloxLocaleId, as
-- ClientState.localTime does), with SeasonPage's formats; options.universal formats in UTC instead
-- (the unit cases).
-- The rules (Rules, frozen, by the names the rows use):
-- - eveningNow: an evening runs now. eveningNext: openAt <= t < endsAt, none runs, a next one
--   exists.
-- - beforeOpen: before the current or next season's openAt. seasonOpen: openAt <= t < finaleAt and
--   not on the finale's local day. finaleDay: the finale's local day, before finaleAt. finaleDone:
--   finaleAt <= t < endsAt. afterEnd: no season holds t and none is to come.
-- - weekRace and weekEncore: openAt <= t < finaleAt and this week's race is one crop, or every crop
--   of the season.
-- - window: the row's Seasons dressing window holds t, or opens within its leadSeconds ("soon").
-- - dates: the row's from <= t < to. always: every time.
-- - Drop 5 (rebase 185 B6): featuredGame: the row's game (a FairGames id) is
--   FairRules.featuredAt(t) and the fair is not paused; dayGame: it is FairRules.dayGameAt(t).
--   Both fill {game} with its displayName and need the fair's games open; a row with
--   whileFairOpen (the fairgames row) needs them open too, whatever its rule.
-- Days to go are local calendar days from today to the finale's day (1: the row's whenOne).

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Portraits = require(ReplicatedStorage.Shared.Config.Portraits)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)

type LoadingCard = Content.LoadingCard
type Season = Content.Season

-- One row of the page: its pictures as images ("" when a portrait is missing) with the
-- Config.Portraits keys they show, and its words filled.
export type Row = {
	id: string,
	icon: string,
	iconKey: string,
	picture: string,
	pictureKey: string,
	name: string,
	when: string,
	lead: string,
	soon: boolean,
	priority: number,
}

export type Programme = { heading: string, rows: { Row } }

-- locale: a Roblox locale id (default LocalizationService.RobloxLocaleId); universal: UTC dates;
-- fairOpen (Drop 5): whether the fair's games count as open (default ReplicatedStorage FairOpen).
export type Options = { locale: string?, universal: boolean?, fairOpen: boolean? }

export type Values = { [string]: string | number }

-- What a rule saw at t: the season row (current or next) and its state, the evenings, and the
-- formatter and calendar day of the shown time zone.
export type Clock = {
	t: number,
	row: Season?,
	state: string,
	event: number, -- the running FairEvents index, 0 = none
	nextEvent: number, -- the next FairEvents index, 0 = none
	nextEventAt: number,
	format: (at: number, pattern: string) -> string,
	dayOf: (at: number) -> number,
	fairOpen: boolean, -- Drop 5: the fair's games are open
}

-- A rule's answer for a row that shows: the {key} values, and what it replaces on the row.
export type Shown = {
	values: Values,
	soon: boolean,
	icon: string?, -- a Portraits key in place of the row's icon token
	whenKey: string?, -- a Copy key in place of the row's when
}

export type Rule = (card: LoadingCard, clock: Clock) -> Shown?

local States = SeasonCalendar.States

local FORMAT_DATE = "ddd D MMM" -- SeasonPage's formats
local FORMAT_DATE_TIME = "ddd D MMM, h:mm A"
local FORMAT_TIME = "h:mm A"
local FORMAT_DAY_TIME = "ddd h:mm A" -- an evening on another local day, half a day or more off
local DEFAULT_LOCALE = "en-us"
local SECONDS_PER_MINUTE = 60 -- a calendar fact, not a tunable
local PLACEHOLDER_PATTERN = "{(%w+)}"
local ITEMS_PREFIX, CROPS_PREFIX, LOADING_PREFIX = "Items.", "Crops.", "Loading."
local CROP_KEY_PATTERN = "^Crops%.([^%.]+)%.([^%.]+)$"
local PLAIN_LOOK = "plain"
local TOKEN_PREFIX = "@" -- an icon a rule supplies: "@event", "@nextEvent", "@raceCrop"
local HEADING_KEY = "LoadHeading"

local FairShowcase = {}

-- Words ------------------------------------------------------------------------------------------

-- Whole numbers with thousands commas, as ClientState.formatWhole: 1234 -> "1,234".
local function formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local sign = ""
	if string.sub(digits, 1, 1) == "-" then
		sign, digits = "-", string.sub(digits, 2)
	end
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return sign .. grouped
end

-- A Copy line with each {key} filled; nil when the key or a value is missing, so a half-filled line
-- never shows.
local function fill(copyKey: string, values: Values): string?
	local template = Content.Copy[copyKey]
	if template == nil then
		return nil
	end
	local complete = true
	local filled = string.gsub(template, PLACEHOLDER_PATTERN, function(key: string): string
		local value = values[key]
		if value == nil then
			complete = false
			return ""
		end
		return if type(value) == "number" then formatWhole(value) else value
	end)
	return if complete then filled else nil
end

-- The image of a Config.Portraits key: "Items.<key>", "Crops.<id>.<look>" or "Loading.<key>".
local function imageOf(key: string): string
	if string.sub(key, 1, #ITEMS_PREFIX) == ITEMS_PREFIX then
		return Portraits.image(Portraits.Items[string.sub(key, #ITEMS_PREFIX + 1)])
	elseif string.sub(key, 1, #LOADING_PREFIX) == LOADING_PREFIX then
		return Portraits.image(Portraits.Loading[string.sub(key, #LOADING_PREFIX + 1)])
	end
	local cropId, look = string.match(key, CROP_KEY_PATTERN)
	local looks = if cropId then Portraits.Crops[cropId] else nil
	return Portraits.image(if looks and look then looks[look] else nil)
end

local function itemKey(portrait: string): string
	return ITEMS_PREFIX .. portrait
end

local function cropKey(cropId: string): string
	return CROPS_PREFIX .. cropId .. "." .. PLAIN_LOOK
end

-- The clock --------------------------------------------------------------------------------------

local function localeOf(options: Options?): string
	local locale = if options then options.locale else nil
	if locale == nil then
		local ok, found = pcall(function(): string
			return LocalizationService.RobloxLocaleId
		end)
		locale = if ok and typeof(found) == "string" then found else nil
	end
	return if locale and locale ~= "" then locale else DEFAULT_LOCALE
end

local function clockAt(t: number, options: Options?): Clock
	local locale = localeOf(options)
	local universal = options ~= nil and options.universal == true
	local function format(at: number, pattern: string): string
		local ok, text = pcall(function(): string
			local stamp = DateTime.fromUnixTimestamp(at)
			return if universal
				then stamp:FormatUniversalTime(pattern, locale)
				else stamp:FormatLocalTime(pattern, locale)
		end)
		return if ok and typeof(text) == "string" then text else ""
	end
	-- The calendar day (a UTC day number of the date) at `at` in the shown time zone.
	local function dayOf(at: number): number
		if universal then
			return DayMath.utcDay(at)
		end
		local ok, day = pcall(function(): number
			local date = DateTime.fromUnixTimestamp(at):ToLocalTime()
			return DayMath.utcDay(
				DateTime.fromUniversalTime(date.Year, date.Month, date.Day).UnixTimestamp
			)
		end)
		return if ok and typeof(day) == "number" then day else DayMath.utcDay(at)
	end
	local row, state = SeasonCalendar.seasonAt(t)
	local event = SeasonCalendar.fairEvent(row, t)
	local nextEvent, nextEventAt = SeasonCalendar.nextFairEvent(row, t)
	local given = if options then options.fairOpen else nil
	local fairOpen = if given ~= nil
		then given
		else ReplicatedStorage:GetAttribute(Content.Attributes.FairOpen) == true
	return {
		t = t,
		row = row,
		state = state,
		event = event,
		nextEvent = nextEvent,
		nextEventAt = nextEventAt,
		format = format,
		dayOf = dayOf,
		fairOpen = fairOpen,
	}
end

-- The rules --------------------------------------------------------------------------------------

local function shown(values: Values): Shown
	return { values = values, soon = false, icon = nil, whenKey = nil }
end

-- openAt <= t < finaleAt: planting, tends and the weekly races.
local function isOpen(clock: Clock): boolean
	local row = clock.row
	return row ~= nil and clock.t >= row.openAt and clock.t < row.finaleAt
end

local function eventWords(index: number): (Values?, string?)
	local event = Content.FairEvents[index]
	if event == nil then
		return nil, nil
	end
	local look = Content.MutationById[event.lookId]
	return { event = event.displayName, look = if look then look.displayName else "" },
		itemKey(event.portrait)
end

-- An evening's local start: its time on the shown day or within
-- Loading.EveningWeekdayAfterSeconds ("12:07 AM" reads right at 11:40 PM), else with its day
-- ("Fri 5:07 PM"), so the when line keeps A1's 30 characters.
local function eveningStart(clock: Clock, at: number): string
	local sameDay = clock.dayOf(at) == clock.dayOf(clock.t)
	local soon = at - clock.t < Balance.Loading.EveningWeekdayAfterSeconds
	return clock.format(at, if sameDay or soon then FORMAT_TIME else FORMAT_DAY_TIME)
end

-- Drop 5: a game row shows while the fair's games are open and index (a FairGames index, or nil)
-- is the row's enabled game; {game} is its displayName.
local function gameShown(card: LoadingCard, clock: Clock, index: number?): Shown?
	local fairGame = if index then Content.FairGames[index] else nil
	if
		not clock.fairOpen
		or fairGame == nil
		or not fairGame.enabled
		or fairGame.id ~= card.game
	then
		return nil
	end
	return shown({ game = fairGame.displayName })
end

local Rules: { [string]: Rule } = {
	eveningNow = function(_card: LoadingCard, clock: Clock): Shown?
		local values, icon = eventWords(clock.event)
		if values == nil then
			return nil
		end
		local result = shown(values)
		result.icon = icon
		return result
	end,
	eveningNext = function(_card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if row == nil or clock.t < row.openAt or clock.t >= row.endsAt or clock.event > 0 then
			return nil
		end
		local values, icon = eventWords(clock.nextEvent)
		if values == nil then
			return nil
		end
		values.time = eveningStart(clock, clock.nextEventAt)
		local result = shown(values)
		result.icon = icon
		return result
	end,
	beforeOpen = function(_card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if row == nil or clock.t >= row.openAt then
			return nil
		end
		return shown({ datetime = clock.format(row.openAt, FORMAT_DATE_TIME) })
	end,
	seasonOpen = function(card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if row == nil or not isOpen(clock) then
			return nil
		end
		local days = clock.dayOf(row.finaleAt) - clock.dayOf(clock.t)
		if days < 1 then
			return nil -- the finale's own day: finaleDay's row
		end
		local result = shown({ n = days })
		if days == 1 then
			result.whenKey = card.whenOne
		end
		return result
	end,
	finaleDay = function(_card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if
			row == nil
			or clock.t >= row.finaleAt
			or clock.dayOf(clock.t) ~= clock.dayOf(row.finaleAt)
		then
			return nil
		end
		return shown({ time = clock.format(row.finaleAt, FORMAT_TIME) })
	end,
	finaleDone = function(_card: LoadingCard, clock: Clock): Shown?
		return if clock.row ~= nil and clock.state == States.Closed then shown({}) else nil
	end,
	afterEnd = function(_card: LoadingCard, clock: Clock): Shown?
		return if clock.row == nil then shown({}) else nil
	end,
	weekRace = function(_card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if row == nil or not isOpen(clock) then
			return nil
		end
		local crop = Content.CropById[SeasonCalendar.raceCropAt(row, clock.t) or ""]
		if crop == nil then
			return nil
		end
		local endsAt = SeasonCalendar.saleEndsAt(crop, clock.t)
		if endsAt <= 0 then
			endsAt = SeasonCalendar.weekEndsAt(row, SeasonCalendar.weekOf(row, clock.t))
		end
		local result = shown({ crop = crop.displayName, date = clock.format(endsAt, FORMAT_DATE) })
		result.icon = cropKey(crop.id)
		return result
	end,
	weekEncore = function(_card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		if row == nil or not isOpen(clock) then
			return nil
		end
		local entry = SeasonCalendar.raceCropAt(row, clock.t) or ""
		local prefix = SeasonCalendar.ANY_CROP_PREFIX
		if entry == "" or string.sub(entry, 1, #prefix) ~= prefix then
			return nil
		end
		local endsAt = SeasonCalendar.weekEndsAt(row, SeasonCalendar.weekOf(row, clock.t))
		return shown({ date = clock.format(endsAt, FORMAT_DATE) })
	end,
	window = function(card: LoadingCard, clock: Clock): Shown?
		local row = clock.row
		local windowId = card.window
		local window = if row and windowId then row.dressing[windowId] else nil
		if window == nil then
			return nil
		elseif clock.t >= window.from and clock.t < window.to then
			return shown({})
		end
		local lead = card.leadSeconds or 0
		if clock.t < window.from and clock.t >= window.from - lead then
			local result = shown({ date = clock.format(window.from, FORMAT_DATE) })
			result.soon = true
			return result
		end
		return nil
	end,
	dates = function(card: LoadingCard, clock: Clock): Shown?
		local from, to = card.from, card.to
		if from == nil or to == nil or clock.t < from or clock.t >= to then
			return nil
		end
		return shown({})
	end,
	always = function(_card: LoadingCard, _clock: Clock): Shown?
		return shown({ n = Balance.Contest.RoundSeconds // SECONDS_PER_MINUTE })
	end,
	featuredGame = function(card: LoadingCard, clock: Clock): Shown?
		if FairRules.pausedAt(clock.t) then
			return nil
		end
		return gameShown(card, clock, FairRules.featuredAt(clock.t))
	end,
	dayGame = function(card: LoadingCard, clock: Clock): Shown?
		return gameShown(card, clock, FairRules.dayGameAt(clock.t))
	end,
}
table.freeze(Rules)

-- The rule names the LoadingCards rows may use (Test 6), each its function.
FairShowcase.Rules = Rules

-- The page ---------------------------------------------------------------------------------------

type Entry = { card: LoadingCard, shown: Shown, order: number, priority: number }

local function rowOf(entry: Entry): Row?
	local card, result = entry.card, entry.shown
	local values = result.values
	local nameSoon, whenSoon = card.nameSoon, card.whenSoon
	local nameKey = if result.soon and nameSoon then nameSoon else card.name
	local whenKey = result.whenKey or (if result.soon and whenSoon then whenSoon else card.when)
	local name, when, lead = fill(nameKey, values), fill(whenKey, values), fill(card.lead, values)
	if name == nil or when == nil or lead == nil then
		return nil
	end
	local iconKey = result.icon or card.icon
	local pictureKey = LOADING_PREFIX .. card.picture
	return {
		id = card.id,
		icon = if string.sub(iconKey, 1, #TOKEN_PREFIX) == TOKEN_PREFIX
			then ""
			else imageOf(iconKey),
		iconKey = iconKey,
		picture = imageOf(pictureKey),
		pictureKey = pictureKey,
		name = name,
		when = when,
		lead = lead,
		soon = result.soon,
		priority = entry.priority,
	}
end

-- The page at season time t: the heading and up to Loading.MaxRows rows, the lead first.
function FairShowcase.programmeAt(t: number, options: Options?): Programme
	local clock = clockAt(t, options)
	local entries: { Entry } = {}
	for order, card in Content.LoadingCards do
		local rule = Rules[card.rule]
		local open = clock.fairOpen or card.whileFairOpen ~= true
		local result = if rule and open then rule(card, clock) else nil
		if result then
			local prioritySoon = card.prioritySoon
			local priority = if result.soon and prioritySoon then prioritySoon else card.priority
			table.insert(
				entries,
				{ card = card, shown = result, order = order, priority = priority }
			)
		end
	end
	table.sort(entries, function(a: Entry, b: Entry): boolean
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.order < b.order
	end)
	local rows: { Row } = {}
	for _, entry in entries do
		if #rows >= Balance.Loading.MaxRows then
			break
		end
		local row = rowOf(entry)
		if row then
			table.insert(rows, row)
		end
	end
	return {
		heading = fill(HEADING_KEY, { date = clock.format(t, FORMAT_DATE) }) or "",
		rows = rows,
	}
end

-- The config check -------------------------------------------------------------------------------

local KNOWN_TOKENS =
	table.freeze({ ["@event"] = true, ["@nextEvent"] = true, ["@raceCrop"] = true })

-- Every inconsistency in the LoadingCards rows and their words, one line each; empty when none.
function FairShowcase.configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	check(Content.Copy[HEADING_KEY] ~= nil, "Copy: " .. HEADING_KEY .. " is missing")
	check(
		Balance.Loading.MaxRows >= 1 and Balance.Loading.MaxRows % 1 == 0,
		"Loading.MaxRows must be whole and at least 1"
	)
	check(
		Balance.Loading.EveningWeekdayAfterSeconds > 0,
		"Loading.EveningWeekdayAfterSeconds must be above 0"
	)
	for _, card in Content.LoadingCards do
		local name = "LoadingCards " .. card.id
		check(
			Rules[card.rule] ~= nil,
			name .. ": rule " .. card.rule .. " is not in FairShowcase.Rules"
		)
		local keys: { string? } =
			{ card.name, card.when, card.lead, card.nameSoon, card.whenSoon, card.whenOne }
		for _, key in keys do
			if key then
				check(Content.Copy[key] ~= nil, name .. ": " .. key .. " is not a Copy key")
			end
		end
		check(
			Portraits.Loading[card.picture] ~= nil,
			name .. ": picture " .. card.picture .. " is not a Portraits.Loading key"
		)
		local icon = card.icon
		check(
			KNOWN_TOKENS[icon] == true or imageOf(icon) ~= "",
			name .. ": icon " .. icon .. " is neither a known token nor a Config.Portraits key"
		)
		local windowId = card.window
		if card.rule == "window" then
			local found = false
			for _, row in Content.Seasons do
				if windowId and row.dressing[windowId] then
					found = true
				end
			end
			check(found, name .. ": window " .. tostring(windowId) .. " is not a dressing id")
		elseif card.rule == "dates" then
			local from, to = card.from, card.to
			check(from ~= nil and to ~= nil and from < to, name .. ": a dates row needs from < to")
		elseif card.rule == "featuredGame" or card.rule == "dayGame" then
			local gameId = card.game
			check(
				gameId ~= nil and Content.FairGameById[gameId] ~= nil,
				name .. ": a " .. card.rule .. " row needs a FairGames id in game"
			)
		end
	end
	return problems
end

return table.freeze(FairShowcase)
