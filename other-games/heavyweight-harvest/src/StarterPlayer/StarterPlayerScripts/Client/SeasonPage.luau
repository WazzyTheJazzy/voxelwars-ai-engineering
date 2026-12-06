--!strict
-- SeasonPage: the satchel's Season tab (architecture-v2-drop4 Scripts Detail, UI Brief; experience
-- handoff 5.2). Read only: it draws what SeasonService and StandingsService published (sections
-- Season, Prize and Standings) and decides nothing; Satchel shows the page and calls render when
-- the tab opens and once a second while it shows. Dates are the player's local time and locale
-- (ClientState.localTime); countdowns run on the season clock.
-- 1. Header: the season's title, the Grand Weigh-Off's local date (SeasonClosed once it is done),
--    and while the season is open the days to go (one day: SeasonDayLeft; none under a day).
-- 2. ResultCard, once the finale is recorded: the medal (Entry below Bronze), the final lbs, the
--    medal and the coins (the server's rule: lbs x Season.PrizeCoinsPerLb, whole).
-- 3. PrizeCard: the weight and the tend-days once planted, the next medal, and the status: ready to
--    tend, the wait, "plant it", waiting for a patch, or the finale done; Show me (with a bed while
--    the season is open) closes the satchel and draws the trail to the bed's TendAnchor.
-- 4. Medals: reached (bright, ticked), the next (bright, outlined), later ones faded.
-- 5. Evenings: the one running (its time left, glowing) and the next ones in time order, by
--    SeasonCalendar on the season row, each with its look ("More Moonlit pumpkins") and its local
--    start.
-- 6. WeekCard: this week's race crop (the seed bag and WeekEncore for the encore week, Game Master
--    decision 16 Q4), its week's end, and next week's crop and start (not in the last week).
-- 7. WeekRace and 8. PrizeRace: the top Standings.Size rows (the player's own name in fair red, a
--    bump when the player's rank changes), RaceEmpty on the first empty row only, the player's
--    line, the week's end and WeekRaceNote (boosts and passes count, decision 2).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Trail = require(script.Parent.Trail)

type SeasonRow = Content.Season
-- One Evenings row to draw: its FairEvents index, and its start (a later one) or end (the one on).
type EveningSlot = { event: number, at: number, now: boolean }

local Attr = Content.Attributes
local Section = ClientState.Section
local States = SeasonCalendar.States

local EVENING_ROWS = 3 -- Evening1..3
local CANVAS_PAD = 8 -- Satchel's fitCanvas: the content + 8 px
local SCROLL_MARGIN_PX = 8 -- a scroll to a section leaves this much above it
local LATER_MEDAL = 0.62 -- a medal tier not next yet shows faded
local ROW_BUMP_PEAK = 1.06 -- handoff 5.2: the player's row bumps when the rank changes (pop)
local OWN_NAME_COLOR = Color3.fromHex("#c8473a") -- handoff 5.2: the player's own name, fair red
local SECONDS_PER_DAY = 86400
local FINALE_FORMAT = "ddd D MMM, h:mm A" -- handoff 12
local WEEK_UNTIL_FORMAT = "ddd D MMM, h:mm A"
local WEEK_NEXT_FORMAT = "ddd D MMM"
local RACE_ENDS_FORMAT = "ddd h:mm A" -- "Race ends Fri 4:00 PM" (A4)
local EVENING_START_FORMAT = "h:mm A"
local EVENING_DAY_FORMAT = "ddd h:mm A" -- an evening on another local day: "Fri 5:07 PM"
local ENCORE_ITEM = "SeedBag" -- decision 16 Q4: the encore week's picture
local PRIZE_ITEM = "Prize"
local TRAIL_PRIZE = "Prize"
local WEEK_RACE = "WeekRace" -- the page's race sections (and the keys of the ranks last drawn)
local PRIZE_RACE = "PrizeRace"

local localPlayer = Players.LocalPlayer

local SeasonPage = {}

local _page: ScrollingFrame? = nil
local _close: () -> () = function() end -- Satchel.close (Satchel requires this module)
local _nameColor = Color3.new() -- a race row name's authored colour
local _ranks: { [string]: number } = {} -- the player's rank last drawn, per race

local function setText(parent: Instance?, name: string, text: string)
	local label = ClientState.find(parent, name, "TextLabel")
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setShown(parent: Instance?, name: string, shown: boolean)
	local element = ClientState.find(parent, name, "GuiObject")
	if element and element.Visible ~= shown then
		element.Visible = shown
	end
end

-- Medals.<Name> for a PrizeMedals id: "bronze" -> "Bronze" (the handoff's frame names).
local function medalFrameName(id: string): string
	return string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2)
end

-- 1. Header -------------------------------------------------------------------------------------

local function renderHeader(page: Instance, season: ClientState.SeasonInfo, now: number)
	local header = ClientState.find(page, "Header", "GuiObject")
	setText(header, "TitleLabel", ClientState.copy("SeasonTitle"))
	local row = season.row
	setText(
		header,
		"FinaleLabel",
		if row and season.state ~= States.Closed
			then ClientState.copy(
				"SeasonFinale",
				{ date = ClientState.localTime(row.finaleAt, FINALE_FORMAT) }
			)
			else ClientState.copy("SeasonClosed")
	)
	local days = if row and season.state == States.Open
		then math.floor((row.finaleAt - now) / SECONDS_PER_DAY)
		else 0
	setShown(header, "DaysLeftLabel", days >= 1)
	if days >= 1 then
		setText(
			header,
			"DaysLeftLabel",
			if days == 1
				then ClientState.copy("SeasonDayLeft")
				else ClientState.copy("SeasonDaysLeft", { n = days })
		)
	end
end

-- 2. ResultCard ---------------------------------------------------------------------------------

local function renderResult(page: Instance, prize: ClientState.PrizeInfo)
	local card = ClientState.find(page, "ResultCard", "GuiObject")
	local recorded = prize.resultLbs > 0
	setShown(page, "ResultCard", recorded)
	if not recorded then
		return
	end
	local medal = SeasonCalendar.medalRow(prize.resultMedal)
	ClientState.setPicture(
		ClientState.find(card, "Picture", "ImageLabel"),
		ClientState.itemKey(medal.portrait)
	)
	local coins = math.floor(prize.resultLbs * Balance.Season.PrizeCoinsPerLb)
	setText(
		card,
		"ResultLabel",
		if prize.resultMedal >= 1
			then ClientState.copy(
				"ResultDetail",
				{ lbs = prize.resultLbs, medal = medal.displayName, coins = coins }
			)
			else ClientState.copy("ResultEntry", { lbs = prize.resultLbs, coins = coins })
	)
end

-- 3. PrizeCard ----------------------------------------------------------------------------------

local function prizeStatus(
	season: ClientState.SeasonInfo,
	prize: ClientState.PrizeInfo,
	now: number
): string
	if prize.resultLbs > 0 or season.row == nil or season.state == States.Closed then
		return ClientState.copy("SeasonClosed")
	elseif season.state ~= States.Open then
		return ""
	elseif ClientState.patchIndex() == 0 then
		return ClientState.copy("PrizeWaiting")
	elseif prize.tendDays <= 0 then
		return ClientState.copy("PrizeNone")
	elseif prize.ready then
		return ClientState.copy("PrizeReady")
	elseif prize.nextTendAt > 0 then
		return ClientState.copy(
			"TendNext",
			{ time = ClientState.formatWait(prize.nextTendAt - now) }
		)
	end
	return ""
end

local function renderPrize(
	page: Instance,
	season: ClientState.SeasonInfo,
	prize: ClientState.PrizeInfo,
	now: number
)
	local card = ClientState.find(page, "PrizeCard", "GuiObject")
	local planted = prize.tendDays > 0
	setText(
		card,
		"WeightLabel",
		if planted then ClientState.copy("PrizeWeight", { lbs = prize.lbs }) else ""
	)
	setText(
		card,
		"DaysLabel",
		if not planted
			then ""
			elseif prize.tendDays == 1 then ClientState.copy("PrizeDay")
			else ClientState.copy("PrizeDays", { n = prize.tendDays })
	)
	local following = Content.PrizeMedals[prize.medal + 1]
	setShown(card, "NextMedalLabel", planted and following ~= nil)
	if planted and following then
		setText(
			card,
			"NextMedalLabel",
			ClientState.copy("MedalNext", { medal = following.displayName, lbs = following.lbs })
		)
	end
	setText(card, "StatusLabel", prizeStatus(season, prize, now))
	local showMe = season.state == States.Open
		and prize.resultLbs <= 0
		and ClientState.prizeBed() ~= nil
	setShown(card, "ShowMeButton", showMe)
end

-- 4. Medals -------------------------------------------------------------------------------------

local function renderMedals(page: Instance, prize: ClientState.PrizeInfo)
	local medals = ClientState.find(page, "Medals", "GuiObject")
	for tier, medal in Content.PrizeMedals do
		local cell = ClientState.find(medals, medalFrameName(medal.id), "GuiObject")
		local reached = tier <= prize.medal
		local isNext = tier == prize.medal + 1
		local picture = ClientState.find(cell, "Picture", "ImageLabel")
		if picture then
			picture.ImageTransparency = if reached or isNext then 0 else LATER_MEDAL
		end
		setShown(cell, "Check", reached)
		setShown(cell, "NextOutline", isNext)
	end
end

-- 5. Evenings -----------------------------------------------------------------------------------

-- The evening on now (if any), then the next ones in time order, EVENING_ROWS at most.
local function eveningSlots(row: SeasonRow?, now: number): { EveningSlot }
	local slots: { EveningSlot } = {}
	if row == nil then
		return slots
	end
	local running, endsAt = SeasonCalendar.fairEvent(row, now)
	if running > 0 then
		table.insert(slots, { event = running, at = endsAt, now = true })
	end
	local cursor = now
	while #slots < EVENING_ROWS do
		local nextEvent, startsAt = SeasonCalendar.nextFairEvent(row, cursor)
		if nextEvent == 0 or startsAt <= cursor then
			break
		end
		table.insert(slots, { event = nextEvent, at = startsAt, now = false })
		cursor = startsAt
	end
	return slots
end

-- An evening's local start in an Evenings row: "5:07 PM" when it starts on the player's local
-- today, else with its day ("Fri 5:07 PM"). Before the opening the first evenings are a day or
-- more away, and a bare time would read as today's.
local function eveningStart(at: number, now: number): string
	local ok, sameDay = pcall(function(): boolean
		local starts = DateTime.fromUnixTimestamp(at):ToLocalTime()
		local today = DateTime.fromUnixTimestamp(now):ToLocalTime()
		return starts.Year == today.Year and starts.Month == today.Month and starts.Day == today.Day
	end)
	return ClientState.localTime(
		at,
		if ok and sameDay then EVENING_START_FORMAT else EVENING_DAY_FORMAT
	)
end

local function renderEvenings(page: Instance, season: ClientState.SeasonInfo, now: number)
	local evenings = ClientState.find(page, "Evenings", "GuiObject")
	local slots = eveningSlots(season.row, now)
	-- No evening left (after the season's end): the section goes instead of standing empty.
	setShown(page, "Evenings", #slots > 0)
	for index = 1, EVENING_ROWS do
		local cell = ClientState.find(evenings, "Evening" .. index, "GuiObject")
		local slot = slots[index]
		local event = if slot then Content.FairEvents[slot.event] else nil
		if cell then
			cell.Visible = event ~= nil
		end
		if slot and event then
			ClientState.setPicture(
				ClientState.find(cell, "Icon", "ImageLabel"),
				ClientState.itemKey(event.portrait)
			)
			setText(cell, "NameLabel", event.displayName)
			local look = Content.MutationById[event.lookId]
			setText(
				cell,
				"LookLabel",
				ClientState.copy("EventLook", { look = if look then look.displayName else "" })
			)
			setText(
				cell,
				"TimeLabel",
				if slot.now
					then ClientState.copy(
						"EventLeft",
						{ time = ClientState.formatClock(slot.at - now) }
					)
					else eveningStart(slot.at, now)
			)
			setShown(cell, "NowGlow", slot.now)
		end
	end
end

-- 6. WeekCard -----------------------------------------------------------------------------------

-- The race week shown: this week, the last one from the finale on, the first before the opening.
local function shownWeek(row: SeasonRow, now: number): number
	local week = SeasonCalendar.weekOf(row, now)
	if week > 0 then
		return week
	end
	return if now >= row.finaleAt then #row.raceCrops else 1
end

-- A raceCrops entry's words and picture: a crop's, or every fall variety's (the encore).
local function raceEntry(entry: string?): (string, string)
	local crop = if entry then Content.CropById[entry] else nil
	if crop then
		return crop.displayName, ClientState.cropKey(crop.id, nil)
	end
	return ClientState.copy("WeekEncore"), ClientState.itemKey(ENCORE_ITEM)
end

local function renderWeek(page: Instance, season: ClientState.SeasonInfo, now: number)
	local card = ClientState.find(page, "WeekCard", "GuiObject")
	local row = season.row
	-- From the Grand Weigh-Off on the race weeks are over and the encore's varieties are off the
	-- stall, so the card ("Every fall variety is back") goes; before the opening it shows week 1,
	-- as the field's week board does.
	local shown = row ~= nil and season.state ~= States.Closed
	setShown(page, "WeekCard", shown)
	if row == nil or not shown then
		return
	end
	local week = shownWeek(row, now)
	local name, picture = raceEntry(row.raceCrops[week])
	ClientState.setPicture(ClientState.find(card, "Portrait", "ImageLabel"), picture)
	setText(card, "NameLabel", name)
	local open = season.state == States.Open
	local endsAt = SeasonCalendar.weekEndsAt(row, week)
	setShown(card, "UntilLabel", open)
	setText(
		card,
		"UntilLabel",
		if open
			then ClientState.copy(
				"StallUntil",
				{ date = ClientState.localTime(endsAt, WEEK_UNTIL_FORMAT) }
			)
			else ""
	)
	local nextEntry = row.raceCrops[week + 1]
	local hasNext = open and nextEntry ~= nil
	setShown(card, "NextLabel", hasNext)
	if hasNext then
		local nextName = raceEntry(nextEntry)
		local startsAt = SeasonCalendar.weekStartsAt(row, week + 1)
		setText(
			card,
			"NextLabel",
			ClientState.copy(
				"WeekNext",
				{ crop = nextName, date = ClientState.localTime(startsAt, WEEK_NEXT_FORMAT) }
			)
		)
	end
end

-- 7-8. The races -------------------------------------------------------------------------------

-- A race's rows: rank, DisplayName (the player's own in fair red) and lbs; RaceEmpty on the first
-- empty row only, blank strips after it; the player's row bumps when the rank changes.
local function renderRows(section: Instance?, prefix: string, ownRank: number, raceKey: string)
	local firstEmpty = true
	for rank = 1, Balance.Standings.Size do
		local cell = ClientState.find(section, "Row" .. rank, "GuiObject")
		local entry = ClientState.raceRow(prefix, rank)
		local filled = entry.lbs > 0 and entry.name ~= ""
		local nameLabel = ClientState.find(cell, "NameLabel", "TextLabel")
		if filled then
			setText(cell, "RankLabel", tostring(rank))
			setText(cell, "NameLabel", entry.name)
			setText(cell, "LbsLabel", ClientState.copy("PrizeWeight", { lbs = entry.lbs }))
		else
			setText(cell, "RankLabel", "")
			setText(cell, "NameLabel", if firstEmpty then Content.Text.RaceEmpty else "")
			setText(cell, "LbsLabel", "")
			firstEmpty = false
		end
		if nameLabel then
			local own = filled and entry.userId == localPlayer.UserId
			nameLabel.TextColor3 = if own then OWN_NAME_COLOR else _nameColor
		end
	end
	local last = _ranks[raceKey]
	_ranks[raceKey] = ownRank
	if ownRank > 0 and last ~= nil and last ~= ownRank then
		local cell = ClientState.find(section, "Row" .. ownRank, "GuiObject")
		Fx.bump(ClientState.find(cell, "PopScale", "UIScale"), ROW_BUMP_PEAK)
	end
end

local function youLine(rank: number, lbs: number, key: string): string
	if rank > 0 then
		return ClientState.copy(key, { lbs = lbs, n = rank })
	end
	return ClientState.copy("RaceOut", { total = Balance.Standings.Size })
end

local function renderRaces(
	page: Instance,
	season: ClientState.SeasonInfo,
	prize: ClientState.PrizeInfo,
	now: number
)
	local weekRank = ClientState.pnum(Attr.WeekRank)
	local prizeRank = ClientState.pnum(Attr.PrizeRank)
	local weekRace = ClientState.find(page, WEEK_RACE, "GuiObject")
	local crop = Content.Crops[ClientState.num(ReplicatedStorage, Attr.WeekRaceCrop)]
	setText(
		weekRace,
		"Title",
		if crop
			then string.format(Content.Text.WeekRaceTitle, crop.displayName)
			else Content.Text.WeekRaceAny
	)
	renderRows(weekRace, Attr.WeekRacePrefix, weekRank, WEEK_RACE)
	setText(weekRace, "YouLabel", youLine(weekRank, ClientState.pnum(Attr.WeekBestLbs), "RaceYou"))
	local row = season.row
	local open = row ~= nil and season.state == States.Open
	setText(
		weekRace,
		"EndsLabel",
		if row and open
			then ClientState.copy("RaceEnds", {
				date = ClientState.localTime(
					SeasonCalendar.weekEndsAt(row, shownWeek(row, now)),
					RACE_ENDS_FORMAT
				),
			})
			else ""
	)
	setText(weekRace, "NoteLabel", ClientState.copy("WeekRaceNote"))
	local prizeRace = ClientState.find(page, PRIZE_RACE, "GuiObject")
	setText(prizeRace, "Title", Content.Text.PrizeRaceTitle)
	renderRows(prizeRace, Attr.PrizeRacePrefix, prizeRank, PRIZE_RACE)
	setText(prizeRace, "YouLabel", youLine(prizeRank, prize.lbs, "PrizeRaceYou"))
end

-- Public ------------------------------------------------------------------------------------------

-- Draws the whole page from the published attributes (cheap: labels are written on change only).
function SeasonPage.render()
	local page = _page
	if page == nil then
		return
	end
	local season = ClientState.season()
	local prize = ClientState.prize()
	local now = ClientState.seasonNow()
	renderHeader(page, season, now)
	renderResult(page, prize)
	renderPrize(page, season, prize, now)
	renderMedals(page, prize)
	renderEvenings(page, season, now)
	renderWeek(page, season, now)
	renderRaces(page, season, prize, now)
end

-- Scrolls the page to a section (the event chip's tap: "Evenings"), after the satchel's pop has
-- settled: CanvasPosition and AbsolutePosition are drawn pixels.
function SeasonPage.scrollTo(sectionName: string)
	local page = _page
	local section = ClientState.find(page, sectionName, "GuiObject")
	if page == nil or section == nil then
		return
	end
	local y = page.CanvasPosition.Y
		+ (section.AbsolutePosition.Y - page.AbsolutePosition.Y)
		- SCROLL_MARGIN_PX
	page.CanvasPosition = Vector2.new(0, math.max(0, y))
end

-- page: SatchelGui.Satchel.Pages.SeasonPage; close: Satchel.close (Show me closes the satchel).
function SeasonPage.init(page: ScrollingFrame, close: () -> ())
	_page = page
	_close = close
	local layout = page:FindFirstChildOfClass("UIListLayout")
	if layout then
		-- AutomaticCanvasSize is None (handoff 5.2): the canvas is the content + CANVAS_PAD.
		local function fit()
			page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + CANVAS_PAD)
		end
		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
		fit()
	end
	local prizeCard = ClientState.find(page, "PrizeCard", "GuiObject")
	ClientState.setPicture(
		ClientState.find(prizeCard, "Portrait", "ImageLabel"),
		ClientState.itemKey(PRIZE_ITEM)
	)
	local showMe = ClientState.find(prizeCard, "ShowMeButton", "GuiButton")
	if showMe then
		setText(showMe, "Label", ClientState.copy("PrizeShowMe"))
		showMe.Activated:Connect(function()
			local bed = ClientState.prizeBed()
			_close()
			if bed then
				Trail.show(bed.anchor, TRAIL_PRIZE)
			end
		end)
	end
	local medals = ClientState.find(page, "Medals", "GuiObject")
	for _, medal in Content.PrizeMedals do
		local cell = ClientState.find(medals, medalFrameName(medal.id), "GuiObject")
		ClientState.setPicture(
			ClientState.find(cell, "Picture", "ImageLabel"),
			ClientState.itemKey(medal.portrait)
		)
		setText(cell, "LbsLabel", ClientState.copy("PrizeWeight", { lbs = medal.lbs }))
	end
	setText(
		ClientState.find(page, "Evenings", "GuiObject"),
		"Title",
		ClientState.copy("EveningsTitle")
	)
	setText(
		ClientState.find(page, "WeekCard", "GuiObject"),
		"TitleLabel",
		ClientState.copy("WeekThis")
	)
	local firstRow =
		ClientState.find(ClientState.find(page, WEEK_RACE, "GuiObject"), "Row1", "GuiObject")
	local firstName = ClientState.find(firstRow, "NameLabel", "TextLabel")
	if firstName then
		_nameColor = firstName.TextColor3
	end
	for _, section in { Section.Season, Section.Prize, Section.Standings, Section.Patch } do
		ClientState.on(section, SeasonPage.render)
	end
	SeasonPage.render()
end

return SeasonPage
