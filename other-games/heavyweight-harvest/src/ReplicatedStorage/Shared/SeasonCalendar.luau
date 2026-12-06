--!strict
-- SeasonCalendar: the season maths (architecture-v2-drop4, Scripts Detail), shared by the server
-- (SeasonService and StandingsService, and through them GardenService and ShopService) and the
-- client (Season, FairEvents, SeasonPage, ClientState). Pure: every function takes the time t in
-- Unix seconds as an argument (the server passes SeasonService.now(), a client its season clock);
-- it reads no clock, touches no Instance and keeps no state, so the server and every client agree.
-- It requires Balance, Content and DayMath only.
--
-- The calendar is Content.Seasons, and every window holds t when from <= t < to.
-- - A season is "Before" until openAt, "Open" (planting and tends) until finaleAt, the Grand
--   Weigh-Off, and "Closed" until endsAt; with no season holding t or opening after it, "".
-- - Week k (1..#raceCrops) starts at openAt + (k - 1) x weekSeconds; the last week runs on to
--   finaleAt. A raceCrops entry is a Crops id, or ANY_CROP_PREFIX and a word ("*fall"): every crop
--   whose season is the row's key.
-- - Fair evenings run from openAt to endsAt. Hour slot s starts at openAt + s x everySeconds and
--   its evening runs from offsetSeconds to offsetSeconds + lengthSeconds into the slot. It shows
--   rotation[s mod #rotation + 1], from the evenings window holding the slot's start (else the
--   row's default rotation). An evening multiplies its look's share at the weigh-in
--   (lookMultiplier); the chance of any look is unchanged.
-- - A crop is released (its held seeds plant, forever) from availableFrom, and on sale inside one
--   of its sales windows, or by v1's availableFrom / availableUntil when the row has no sales.
-- - A race value (the OrderedDataStores) is whole lbs x Season.TieBreakScale + a tie in
--   0 .. TieBreakScale - 1; among equal weights the higher tie ranks first, and prizeTie gives the
--   earlier planter the higher tie.
-- configProblems lists every inconsistency in these rows; the season's services assert it is empty
-- at boot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)

type Crop = Content.Crop
type PrizeMedal = Content.PrizeMedal
type Season = Content.Season
type TimeWindow = Content.TimeWindow

local Tuning = Balance.Season

local STATE_BEFORE = "Before"
local STATE_OPEN = "Open"
local STATE_CLOSED = "Closed"
local STATE_NONE = ""
local ANY_CROP_PREFIX = "*"
local KEEPSAKE_SEPARATOR = "_"

local SeasonCalendar = {}

-- The SeasonState values (the ReplicatedStorage attribute SeasonService writes).
SeasonCalendar.States = table.freeze({
	Before = STATE_BEFORE,
	Open = STATE_OPEN,
	Closed = STATE_CLOSED,
	None = STATE_NONE,
})
SeasonCalendar.ANY_CROP_PREFIX = ANY_CROP_PREFIX

local function holds(window: TimeWindow, t: number): boolean
	return t >= window.from and t < window.to
end

-- A whole number of at least 0: NaN, +inf and anything below 1 give 0.
local function wholeOrZero(value: number): number
	if value ~= value or value == math.huge or value < 1 then
		return 0
	end
	return math.floor(value)
end

-- Seasons and weeks -----------------------------------------------------------------------------

-- The season at t and its state: the row whose [openAt, endsAt) holds t ("Open" before its
-- finaleAt, "Closed" from it), else the next row to open ("Before"), else nil and "".
function SeasonCalendar.seasonAt(t: number): (Season?, string)
	local nextRow: Season? = nil
	for _, row in Content.Seasons do
		if t >= row.openAt and t < row.endsAt then
			return row, if t < row.finaleAt then STATE_OPEN else STATE_CLOSED
		end
		if t < row.openAt then
			local best = nextRow
			if best == nil or row.openAt < best.openAt then
				nextRow = row
			end
		end
	end
	if nextRow == nil then
		return nil, STATE_NONE
	end
	return nextRow, STATE_BEFORE
end

-- The race week at t: 1..#raceCrops from openAt, 0 before it, from finaleAt and for a t that is
-- not a time (the range test is written so that NaN fails it).
function SeasonCalendar.weekOf(row: Season?, t: number): number
	if row == nil or not (t >= row.openAt and t < row.finaleAt) then
		return 0
	end
	return math.min((t - row.openAt) // row.weekSeconds + 1, #row.raceCrops)
end

-- When week k starts.
function SeasonCalendar.weekStartsAt(row: Season, week: number): number
	return row.openAt + (week - 1) * row.weekSeconds
end

-- When week k ends: a week after it starts; the last week ends at finaleAt.
function SeasonCalendar.weekEndsAt(row: Season, week: number): number
	if week >= #row.raceCrops then
		return row.finaleAt
	end
	return math.min(row.openAt + week * row.weekSeconds, row.finaleAt)
end

-- This week's race crop at t: a Crops id or an ANY_CROP_PREFIX entry; nil outside the weeks.
function SeasonCalendar.raceCropAt(row: Season?, t: number): string?
	if row == nil then
		return nil
	end
	local week = SeasonCalendar.weekOf(row, t)
	if week == 0 then
		return nil
	end
	return row.raceCrops[week]
end

-- True when crop counts in the row's race at t: it is this week's crop, or this week takes every
-- crop of the season and crop.season is the row's key.
function SeasonCalendar.countsForRace(row: Season?, crop: Crop, t: number): boolean
	if row == nil then
		return false
	end
	local entry = SeasonCalendar.raceCropAt(row, t)
	if entry == nil then
		return false
	end
	if string.sub(entry, 1, #ANY_CROP_PREFIX) == ANY_CROP_PREFIX then
		return crop.season == row.key
	end
	return entry == crop.id
end

-- Fair evenings ---------------------------------------------------------------------------------

-- The rotation of the hour slot that starts at slotStart.
local function rotationAt(row: Season, slotStart: number): { string }
	for _, window in row.evenings.windows do
		if slotStart >= window.from and slotStart < window.to then
			return window.rotation
		end
	end
	return row.evenings.rotation
end

-- The FairEvents index shown in hour slot s; 0 for an empty rotation or an unknown id.
local function eventIndexAt(row: Season, slot: number, slotStart: number): number
	local rotation = rotationAt(row, slotStart)
	if #rotation == 0 then
		return 0
	end
	return Content.FairEventIndex[rotation[slot % #rotation + 1]] or 0
end

-- The evening running at t: its FairEvents index and its end, or 0, 0 when none runs.
function SeasonCalendar.fairEvent(row: Season?, t: number): (number, number)
	if row == nil or t < row.openAt or t >= row.endsAt then
		return 0, 0
	end
	local evenings = row.evenings
	local slot = (t - row.openAt) // evenings.everySeconds
	local slotStart = row.openAt + slot * evenings.everySeconds
	local startsAt = slotStart + evenings.offsetSeconds
	local endsAt = math.min(startsAt + evenings.lengthSeconds, row.endsAt)
	if t < startsAt or t >= endsAt then
		return 0, 0
	end
	local index = eventIndexAt(row, slot, slotStart)
	return index, if index > 0 then endsAt else 0
end

-- The next evening to start after t: its FairEvents index and its start, or 0, 0 when the season
-- has no evening left.
function SeasonCalendar.nextFairEvent(row: Season?, t: number): (number, number)
	if row == nil or t >= row.endsAt then
		return 0, 0
	end
	local evenings = row.evenings
	local slot = 0
	if t >= row.openAt then
		slot = (t - row.openAt) // evenings.everySeconds
		if row.openAt + slot * evenings.everySeconds + evenings.offsetSeconds <= t then
			slot += 1
		end
	end
	local slotStart = row.openAt + slot * evenings.everySeconds
	local startsAt = slotStart + evenings.offsetSeconds
	if startsAt >= row.endsAt then
		return 0, 0
	end
	local index = eventIndexAt(row, slot, slotStart)
	return index, if index > 0 then startsAt else 0
end

-- The share multiplier of the look mutationId at t: the running evening's shareMultiplier when it
-- favours that look, else 1.
function SeasonCalendar.lookMultiplier(row: Season?, mutationId: string, t: number): number
	local index = SeasonCalendar.fairEvent(row, t)
	local event = Content.FairEvents[index]
	if event ~= nil and event.lookId == mutationId then
		return event.shareMultiplier
	end
	return 1
end

-- Crops -----------------------------------------------------------------------------------------

-- Released from availableFrom on (0 = always): a released crop's held seeds plant at any time,
-- whatever its sale windows (buglist #1).
function SeasonCalendar.isReleased(crop: Crop, t: number): boolean
	return crop.availableFrom == 0 or t >= crop.availableFrom
end

-- On sale: inside one of the crop's sales windows; a row with no sales keeps v1's rule
-- (availableFrom and availableUntil, 0 = open).
function SeasonCalendar.isOnSale(crop: Crop, t: number): boolean
	local sales = crop.sales
	if sales == nil then
		return (crop.availableFrom == 0 or t >= crop.availableFrom)
			and (crop.availableUntil == 0 or t < crop.availableUntil)
	end
	for _, window in sales do
		if holds(window, t) then
			return true
		end
	end
	return false
end

-- When the sale holding t ends (a window that meets the next one runs on to that one's end), or
-- availableUntil for a row with no sales; 0 when the crop is not on sale at t or its sale has no
-- end.
function SeasonCalendar.saleEndsAt(crop: Crop, t: number): number
	local sales = crop.sales
	if sales == nil then
		return if SeasonCalendar.isOnSale(crop, t) then crop.availableUntil else 0
	end
	local endsAt = 0
	for _, window in sales do
		if holds(window, t) then
			endsAt = math.max(endsAt, window.to)
		end
	end
	local extended = endsAt > 0
	while extended do
		extended = false
		for _, window in sales do
			if window.from <= endsAt and window.to > endsAt then
				endsAt = window.to
				extended = true
			end
		end
	end
	return endsAt
end

-- True while the row's dressing window windowId ("halloween") holds t.
function SeasonCalendar.dressingOn(row: Season?, windowId: string, t: number): boolean
	if row == nil then
		return false
	end
	local window = row.dressing[windowId]
	return window ~= nil and holds(window, t)
end

-- The Prize Pumpkin ------------------------------------------------------------------------------

-- A day's first tend on tend-day k (k counts the tend-days, this one included): TendBaseLbs +
-- TendStepLbs x (k - 1), whole; 0 below tend-day 1 and for a k that is not a finite number.
function SeasonCalendar.dayGain(k: number): number
	if not (k >= 1 and k < math.huge) then
		return 0
	end
	return math.floor(Tuning.TendBaseLbs + Tuning.TendStepLbs * (math.floor(k) - 1))
end

-- An extra tend on tend-day k: floor(dayGain(k) x ExtraTendShare).
function SeasonCalendar.extraTendGain(k: number): number
	return math.floor(SeasonCalendar.dayGain(k) * Tuning.ExtraTendShare)
end

-- The Prize Pumpkin's diameter in studs: PrizeStudsPerCbrtLb x cbrt(lbs), kept within
-- PrizeMinDiameterStuds .. PrizeMaxDiameterStuds (3.5 at planting, 20 near 36,000 lbs).
function SeasonCalendar.prizeDiameter(lbs: number): number
	local root = if lbs > 0 then lbs ^ (1 / 3) else 0
	return math.clamp(
		Tuning.PrizeStudsPerCbrtLb * root,
		Tuning.PrizeMinDiameterStuds,
		Tuning.PrizeMaxDiameterStuds
	)
end

-- The medal tier reached at lbs: the last PrizeMedals row whose lbs it reaches (1..4), else 0.
function SeasonCalendar.medalFor(lbs: number): number
	local tier = 0
	for index, medal in Content.PrizeMedals do
		if lbs >= medal.lbs then
			tier = index
		end
	end
	return tier
end

-- The medal of a tier: PrizeMedals[tier], or PrizeMedalEntry for tier 0.
function SeasonCalendar.medalRow(tier: number): PrizeMedal
	return Content.PrizeMedals[tier] or Content.PrizeMedalEntry
end

-- The keepsake of a Grand Weigh-Off result: "<season key>_<medal id>" ("fall2026_gold",
-- "fall2026_entry").
function SeasonCalendar.keepsakeId(row: Season, tier: number): string
	return row.key .. KEEPSAKE_SEPARATOR .. SeasonCalendar.medalRow(tier).id
end

-- Races -----------------------------------------------------------------------------------------

-- An OrderedDataStore value: whole lbs x TieBreakScale + the tie, whole and at most
-- TieBreakScale - 1. Among equal weights the higher tie ranks first.
function SeasonCalendar.raceValue(lbs: number, tie: number): number
	local scale = Tuning.TieBreakScale
	return wholeOrZero(lbs) * scale + math.min(wholeOrZero(tie), scale - 1)
end

-- The lbs and the tie of a race value.
function SeasonCalendar.decodeRace(value: number): (number, number)
	local scale = Tuning.TieBreakScale
	local whole = wholeOrZero(value)
	return whole // scale, whole % scale
end

-- The Prize race's tie for a planting day (a UTC day, DayMath): TieBreakScale - 1 on the season's
-- opening day and one less each day after, so the earlier planter ranks first among equal weights.
function SeasonCalendar.prizeTie(row: Season, startDay: number): number
	local daysIn = math.max(0, startDay - DayMath.utcDay(row.openAt))
	return math.max(0, Tuning.TieBreakScale - 1 - daysIn)
end

-- The config check ------------------------------------------------------------------------------

local function isWhole(value: number): boolean
	return value == value and value % 1 == 0
end

local function isWindow(window: TimeWindow): boolean
	return isWhole(window.from) and isWhole(window.to) and window.from < window.to
end

local function isColour(hex: string): boolean
	return (pcall(Color3.fromHex, hex))
end

-- Every inconsistency in the season's tunables and rows, one line each; empty when they agree.
function SeasonCalendar.configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end

	check(
		isWhole(Tuning.TendBaseLbs)
			and Tuning.TendBaseLbs > 0
			and isWhole(Tuning.TendStepLbs)
			and Tuning.TendStepLbs >= 0
			and isWhole(Tuning.NeglectLbsPerDay)
			and Tuning.NeglectLbsPerDay >= 0,
		"Season: TendBaseLbs, TendStepLbs and NeglectLbsPerDay must be whole (the base above 0)"
	)
	check(
		isWhole(Tuning.TendsPerDay) and Tuning.TendsPerDay >= 1,
		"Season.TendsPerDay must be whole and at least 1"
	)
	check(
		Tuning.ExtraTendGapSeconds > 0 and Tuning.ExtraTendShare >= 0 and Tuning.ExtraTendShare <= 1,
		"Season: ExtraTendGapSeconds must be above 0 and ExtraTendShare in 0..1"
	)
	check(
		Tuning.PrizeStudsPerCbrtLb > 0
			and Tuning.PrizeMinDiameterStuds > 0
			and Tuning.PrizeMinDiameterStuds <= Tuning.PrizeMaxDiameterStuds,
		"Season: the Prize diameter needs PrizeStudsPerCbrtLb > 0 and 0 < min <= max"
	)
	check(
		isWhole(Tuning.TieBreakScale) and Tuning.TieBreakScale >= 2,
		"Season.TieBreakScale must be whole and at least 2"
	)

	local seasonKeys: { [string]: boolean } = {}
	local previous: Season? = nil
	for _, row in Content.Seasons do
		local name = "Seasons " .. row.key
		seasonKeys[row.key] = true
		check(isWhole(row.id) and row.id >= 1, name .. ": id must be whole and at least 1")
		check(
			isWhole(row.openAt)
				and isWhole(row.finaleAt)
				and isWhole(row.endsAt)
				and row.openAt < row.finaleAt
				and row.finaleAt <= row.endsAt,
			name .. ": needs whole openAt < finaleAt <= endsAt"
		)
		check(
			isWhole(row.weekSeconds) and row.weekSeconds > 0,
			name .. ": weekSeconds must be whole and above 0"
		)
		check(#row.raceCrops >= 1, name .. ": needs a race crop for each week")
		check(
			SeasonCalendar.weekStartsAt(row, #row.raceCrops) < row.finaleAt,
			name .. ": the last week must start before finaleAt"
		)
		for week, entry in row.raceCrops do
			check(
				string.sub(entry, 1, #ANY_CROP_PREFIX) == ANY_CROP_PREFIX
					or Content.CropById[entry] ~= nil,
				name .. ": week " .. tostring(week) .. "'s race crop " .. entry .. " is not a crop"
			)
		end

		local evenings = row.evenings
		local every = evenings.everySeconds
		check(
			isWhole(every)
				and every > 0
				and isWhole(evenings.offsetSeconds)
				and evenings.offsetSeconds >= 0
				and isWhole(evenings.lengthSeconds)
				and evenings.lengthSeconds > 0
				and evenings.offsetSeconds + evenings.lengthSeconds <= every,
			name .. ": an evening must fit inside its hour slot"
		)
		-- lastEnd: the latest end of an evening using the rotation. An evening that favours a
		-- festival look (the Jack-o'-Lantern) must end by Mutation.FestivalEndsAt.
		local function checkRotation(rotation: { string }, label: string, lastEnd: number)
			check(#rotation >= 1, name .. ": " .. label .. " is empty")
			for _, id in rotation do
				local event = Content.FairEventById[id]
				check(
					event ~= nil,
					name .. ": " .. label .. " names " .. id .. ", not a FairEvents id"
				)
				local look = if event then Content.MutationById[event.lookId] else nil
				if look and look.festival then
					check(
						lastEnd <= Balance.Mutation.FestivalEndsAt,
						name
							.. ": "
							.. label
							.. " can run "
							.. id
							.. " after Mutation.FestivalEndsAt"
					)
				end
			end
		end
		checkRotation(evenings.rotation, "the default rotation", row.endsAt)
		for index, window in evenings.windows do
			local label = "evenings window " .. tostring(index)
			check(isWindow(window), name .. ": " .. label .. " needs whole from < to")
			local lastSlot = math.ceil((window.to - row.openAt) / every) - 1
			local lastEnd = row.openAt
				+ lastSlot * every
				+ evenings.offsetSeconds
				+ evenings.lengthSeconds
			checkRotation(window.rotation, label, lastEnd)
		end
		for windowId, window in row.dressing do
			check(isWindow(window), name .. ": dressing " .. windowId .. " needs whole from < to")
		end
		local before = previous
		if before then
			check(row.openAt >= before.endsAt, name .. ": opens before " .. before.key .. " ends")
		end
		previous = row
	end

	local shopWindow = Balance.Shop.WindowSeconds
	for _, crop in Content.Crops do
		local name = "Crops " .. crop.id
		local season = crop.season
		if season ~= nil then
			check(
				seasonKeys[season] == true,
				name .. ": season " .. season .. " is not a Seasons key"
			)
		end
		local sales = crop.sales
		if sales ~= nil then
			check(#sales >= 1, name .. ": sales is empty")
			local earliest = math.huge
			for index, sale in sales do
				check(
					isWindow(sale) and sale.from % shopWindow == 0 and sale.to % shopWindow == 0,
					name
						.. ": sales window "
						.. tostring(index)
						.. " needs whole from < to on Shop.WindowSeconds boundaries"
				)
				earliest = math.min(earliest, sale.from)
			end
			check(
				crop.availableFrom <= earliest,
				name .. ": must be released (availableFrom) by its first sale"
			)
		end
	end

	for _, event in Content.FairEvents do
		local name = "FairEvents " .. event.id
		check(Content.MutationById[event.lookId] ~= nil, name .. ": lookId is not a Mutations id")
		check(event.shareMultiplier > 0, name .. ": shareMultiplier must be above 0")
		check(
			event.tintStrength >= 0 and event.tintStrength <= 1,
			name .. ": tintStrength must be in 0..1"
		)
		check(isColour(event.tintHex), name .. ": tintHex is not a colour")
		check(Balance.Audio[event.soundKey] ~= nil, name .. ": soundKey is not a Balance.Audio row")
		check(Content.Lines[event.lineKey] ~= nil, name .. ": lineKey is not a Lines key")
	end

	local previousLbs = 0
	for _, medal in Content.PrizeMedals do
		local name = "PrizeMedals " .. medal.id
		check(
			isWhole(medal.lbs) and medal.lbs > previousLbs,
			name .. ": needs whole lbs above the tier before it"
		)
		check(isColour(medal.colorHex), name .. ": colorHex is not a colour")
		previousLbs = medal.lbs
	end

	local faceIds: { [string]: boolean } = {}
	for _, face in Content.LanternFaces do
		check(not faceIds[face.id], "LanternFaces: duplicate id " .. face.id)
		check(
			face.portrait ~= "" and face.templateName ~= "",
			"LanternFaces " .. face.id .. ": needs a portrait and a templateName"
		)
		faceIds[face.id] = true
	end
	return problems
end

return table.freeze(SeasonCalendar)
