--!strict
-- RhythmMath: the pure maths both sides run (architecture.md revision 2 A:442-471). Client
-- prediction (BeatInput, Hud, HoloShop) and server authority (RhythmService, SetService,
-- ProgressionService) call the same functions, so a prediction can differ from the verdict only by
-- timing. Requires only Balance and Content; touches no Instance, attribute, clock or remote and
-- never yields. Beat k of a track is at TrackStartTime + k x 60 / bpm on the
-- workspace:GetServerTimeNow() time base.
-- Beside the spec's list it adds pure helpers both sides need: beatAt, windowsFor, difficultyFor,
-- offsetIndexFor, coopMult, crowdTarget, fansForHeadline, bossFans and the Judgements names.
-- selfTest() backs DevHooks MathCheck: it returns (passed, nil) when every case passes, or (passed
-- so far, the first failure). It never throws.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)

type GearRow = Content.Gear
type VenueRow = Content.Venue
type TrackRow = Content.Track

-- Gear effects summed over every owned piece: each is sum(perLevel x level) for its effect kind.
export type Sums = { hit: number, passive: number, meter: number, drop: number, length: number }

local SECONDS_PER_MINUTE = 60
local SECONDS_PER_HOUR = 3600
local MS_PER_SECOND = 1000
local THOUSAND = 1000
local ROUND_HALF = 0.5 -- rounding to the nearest whole (a beat slot spans half a period each side)
local TUG_CENTRE = 0.5
local FLOOR_EPSILON = 1e-9 -- absorbs binary rounding before a floor (0.29 x 100 = 28.999999999999996)
local DECIMAL_SCALE = 10 -- formatNumber shows one decimal
local TAP_CHAR = "1"
local AUDIO_OFFSET_KEY = "audioOffset"
local TEST_TOLERANCE = 1e-9
local TEST_LARGE = 1e6 -- a gear sum far past every cap
local TEST_NAN = math.sqrt(-1)

local PERFECT = "Perfect"
local GOOD = "Good"
local MISS = "Miss"

local Effects = Content.GearEffects

local RhythmMath = {}

-- The judgement names judge() returns.
RhythmMath.Judgements = table.freeze({ Perfect = PERFECT, Good = GOOD, Miss = MISS })

local function floorSafe(value: number): number
	return math.floor(value + FLOOR_EPSILON)
end

-- Timing ------------------------------------------------------------------------------------------

-- Seconds per beat.
function RhythmMath.period(bpm: number): number
	return SECONDS_PER_MINUTE / bpm
end

-- The time of beat k of a track that started at start.
function RhythmMath.beatTime(start: number, bpm: number, k: number): number
	return start + k * RhythmMath.period(bpm)
end

-- The fractional beat at time t (beat k is exactly k).
function RhythmMath.beatAt(t: number, start: number, bpm: number): number
	return (t - start) / RhythmMath.period(bpm)
end

-- The beat slot of t: its nearest beat.
function RhythmMath.slotOf(t: number, start: number, bpm: number): number
	return math.floor((t - start) / RhythmMath.period(bpm) + ROUND_HALF)
end

-- True when beat k is a tap beat: the pattern character at (k mod #pattern) + 1 is "1". An empty
-- pattern taps every beat.
function RhythmMath.isTapBeat(pattern: string, k: number): boolean
	local length = #pattern
	if length == 0 then
		return true
	end
	local index = k % length + 1
	return string.sub(pattern, index, index) == TAP_CHAR
end

-- The Perfect and Good windows (seconds either side of the beat) of a difficulty. An unknown
-- difficulty judges as Normal.
function RhythmMath.windows(difficulty: string): (number, number)
	local windows = Balance.Rhythm.Windows
	local window = windows[difficulty] or windows[Content.Values.DifficultyNormal]
	return window.perfect, window.good
end

-- The windows a player is judged with: windows(difficulty), except in the Studio-only DevWindow
-- "slot" mode, where Good spans Balance.Dev.SlotWindowFraction of the period (any tap in the beat
-- slot is at least Good).
function RhythmMath.windowsFor(difficulty: string, bpm: number, slotMode: boolean): (number, number)
	local perfect, good = RhythmMath.windows(difficulty)
	if slotMode then
		good = math.max(good, RhythmMath.period(bpm) * Balance.Dev.SlotWindowFraction)
	end
	return perfect, good
end

-- The difficulty a player is judged on: Easy until the first gear, then the track row's.
function RhythmMath.difficultyFor(tutorialStep: number, trackRow: TrackRow): string
	if tutorialStep < Balance.Tutorial.DoneStep then
		return Content.Values.DifficultyEasy
	end
	return trackRow.difficulty
end

-- "Perfect", "Good" or "Miss" for a tap |absDt| seconds from its beat. Bounds are inclusive; a
-- NaN judges Miss.
function RhythmMath.judge(absDt: number, perfectW: number, goodW: number): string
	if absDt <= perfectW then
		return PERFECT
	elseif absDt <= goodW then
		return GOOD
	end
	return MISS
end

-- The first bar line at or after beat k.
function RhythmMath.nextBar(k: number): number
	local bar = Balance.Meter.BarBeats
	return math.ceil(k / bar) * bar
end

-- The first phrase line at least lead beats after beat k.
function RhythmMath.nextPhrase(k: number, lead: number): number
	local phrase = Balance.Headline.PhraseBeats
	return math.ceil((k + lead) / phrase) * phrase
end

-- Combo ---------------------------------------------------------------------------------------

-- The Content.ComboTiers index of a combo: the last row whose minCombo it has reached.
function RhythmMath.comboTier(combo: number): number
	local tier = 1
	for index, row in Content.ComboTiers do
		if combo >= row.minCombo then
			tier = index
		end
	end
	return tier
end

function RhythmMath.comboMult(combo: number): number
	return Content.ComboTiers[RhythmMath.comboTier(combo)].mult
end

-- Gear -----------------------------------------------------------------------------------------

-- The gear effect sums of a gearId -> level map (the profile's gear). Unknown ids and levels
-- below 1 add nothing.
function RhythmMath.sums(gearLevels: { [string]: number }): Sums
	local result: Sums = { hit = 0, passive = 0, meter = 0, drop = 0, length = 0 }
	for _, row in Content.Gear do
		local level = gearLevels[row.id]
		if type(level) == "number" and level >= 1 then
			local amount = row.perLevel * level
			if row.effect == Effects.Hit then
				result.hit += amount
			elseif row.effect == Effects.Passive then
				result.passive += amount
			elseif row.effect == Effects.Meter then
				result.meter += amount
			elseif row.effect == Effects.Drop then
				result.drop += amount
			elseif row.effect == Effects.Length then
				result.length += amount
			end
		end
	end
	return result
end

-- A gear piece's visual tier: how many Balance.Fx.LevelTierAt entries its level has reached
-- (1..5 for an owned piece, 0 below level 1).
function RhythmMath.levelTier(level: number): number
	local tier = 0
	for _, at in Balance.Fx.LevelTierAt do
		if level >= at then
			tier += 1
		end
	end
	return tier
end

-- The Cheers that raise a gear row from level to level + 1 (level 0 buys it).
function RhythmMath.gearCost(row: GearRow, level: number): number
	return floorSafe(row.baseCost * row.costGrowth ^ level)
end

-- Pay ------------------------------------------------------------------------------------------

-- Cheers per hit before judgement, combo, drop and headline: (base + hit gear) x venue mult x the
-- 2x Cheers pass x today's request track.
function RhythmMath.perHitBase(
	sums: Sums,
	venueRow: VenueRow,
	hasDoubleCheers: boolean,
	isRequestTrack: boolean
): number
	local economy = Balance.Economy
	local passMult = if hasDoubleCheers then economy.DoubleCheersMult else 1
	local requestMult = if isRequestTrack then economy.RequestTrackMult else 1
	return (economy.BaseCheersPerHit + sums.hit) * venueRow.mult * passMult * requestMult
end

-- The (fractional) Cheers one hit pays. A Miss pays 0. The drop and headline multipliers stack up
-- to Balance.Economy.MaxStackMult.
function RhythmMath.perHit(
	base: number,
	judgement: string,
	combo: number,
	inDrop: boolean,
	sums: Sums,
	inHeadline: boolean
): number
	local economy = Balance.Economy
	local judgementMult
	if judgement == PERFECT then
		judgementMult = economy.PerfectMult
	elseif judgement == GOOD then
		judgementMult = economy.GoodMult
	else
		return 0
	end
	local dropMult = if inDrop then Balance.Meter.DropBaseMult + sums.drop else 1
	local headlineMult = if inHeadline then Balance.Headline.Mult else 1
	local stack = math.min(economy.MaxStackMult, dropMult * headlineMult)
	return base * judgementMult * RhythmMath.comboMult(combo) * stack
end

-- The (fractional) Cheers passive gear pays every beat to an active player.
function RhythmMath.passivePerBeat(sums: Sums, venueRow: VenueRow, hasDoubleCheers: boolean): number
	local passMult = if hasDoubleCheers then Balance.Economy.DoubleCheersMult else 1
	return sums.passive * venueRow.mult * passMult
end

-- Meter and drops ------------------------------------------------------------------------------

-- The whole meter points one judged tap adds (0 for a Miss). Meter gear multiplies gain up to
-- Balance.Meter.MaxGainMult; the first drop's meter fills Meter.FirstDropMult times faster.
function RhythmMath.meterGain(judgement: string, sums: Sums, firstDropPending: boolean): number
	local meter = Balance.Meter
	local points
	if judgement == PERFECT then
		points = meter.PerPerfect
	elseif judgement == GOOD then
		points = meter.PerGood
	else
		return 0
	end
	local gearMult = math.min(meter.MaxGainMult, 1 + sums.meter)
	local firstMult = if firstDropPending then meter.FirstDropMult else 1
	return floorSafe(points * gearMult * firstMult)
end

-- How many beats a drop lasts: Meter.DropBeats plus length gear, up to Meter.MaxDropBeats.
function RhythmMath.dropBeats(sums: Sums): number
	local meter = Balance.Meter
	return math.min(meter.MaxDropBeats, meter.DropBeats + floorSafe(sums.length))
end

-- The Fans a drop pays at its end, from the hits counted inside it.
function RhythmMath.fansForDrop(venueRow: VenueRow, dropHits: number): number
	local fans = Balance.Fans
	return floorSafe(venueRow.fanMult * (fans.PerDrop + fans.PerDropHit * dropHits))
end

-- Headline and boss ---------------------------------------------------------------------------

-- The co-op multiplier for n headline contributors.
function RhythmMath.coopMult(contributors: number): number
	local headline = Balance.Headline
	return math.min(headline.CoopMax, 1 + headline.CoopStep * (contributors - 1))
end

-- The Crowd meter target for a number of active players (fixed when a build starts).
function RhythmMath.crowdTarget(activePlayers: number): number
	local headline = Balance.Headline
	return headline.BaseTarget + headline.PerPlayerTarget * activePlayers
end

-- The Fans a headline contributor earns at a co-op multiplier.
function RhythmMath.fansForHeadline(venueRow: VenueRow, coop: number): number
	return floorSafe(venueRow.fanMult * Balance.Fans.PerHeadline * coop)
end

-- The Fans a boss win pays.
function RhythmMath.bossFans(venueRow: VenueRow, trackRow: TrackRow): number
	return floorSafe(venueRow.fanMult * trackRow.fansReward)
end

-- The tug bar knot, 0..1 (0.5 = level with VOLT's pace): your boss hits against clearHits spread
-- evenly over the track's tap beats, full deflection at Balance.Boss.TugSpanHits either way.
function RhythmMath.tugPosition(
	bossHits: number,
	clearHits: number,
	tapBeatsElapsed: number,
	totalTapBeats: number
): number
	if not (totalTapBeats > 0) then
		return TUG_CENTRE
	end
	local pace = clearHits * tapBeatsElapsed / totalTapBeats
	local position = TUG_CENTRE + (bossHits - pace) / (2 * Balance.Boss.TugSpanHits)
	return math.clamp(position, 0, 1)
end

-- Venues -----------------------------------------------------------------------------------------

-- True when the player may book the next venue: one exists, Fans reach its fansRequired, and
-- every gear row sold at or before the current venue is on stage (level >= 1).
function RhythmMath.venueReady(
	fans: number,
	venue: number,
	gearLevels: { [string]: number }
): boolean
	local nextVenue = Content.Venues[venue + 1]
	if venue < 1 or nextVenue == nil then
		return false
	end
	if not (fans >= nextVenue.fansRequired) then
		return false
	end
	for _, row in Content.Gear do
		if row.venueMin <= venue then
			local level = gearLevels[row.id]
			if type(level) ~= "number" or level < 1 then
				return false
			end
		end
	end
	return true
end

-- Calibration, fan mail and numbers -----------------------------------------------------------

-- The audio offset in seconds of an audioOffset setting index (OffsetCenterIndex = 0).
function RhythmMath.offsetSeconds(index: number): number
	local calibration = Balance.Calibration
	return (index - calibration.OffsetCenterIndex) * calibration.OffsetStepMs / MS_PER_SECOND
end

-- The audioOffset index nearest to an offset in seconds, clamped to the setting's range.
function RhythmMath.offsetIndexFor(seconds: number): number
	local calibration = Balance.Calibration
	local row = Content.SettingByKey[AUDIO_OFFSET_KEY]
	local steps = math.floor(seconds * MS_PER_SECOND / calibration.OffsetStepMs + ROUND_HALF)
	return math.clamp(calibration.OffsetCenterIndex + steps, row.min, row.max)
end

-- The fan mail Cheers for awaySeconds offline (capped at FanMail.CapSeconds). The caller checks
-- FanMail.MinAwaySeconds.
function RhythmMath.fanMail(passivePerBeat: number, awaySeconds: number): number
	local fanMail = Balance.FanMail
	local away = math.clamp(awaySeconds, 0, fanMail.CapSeconds)
	local perHour = passivePerBeat * fanMail.BeatsPerHour * fanMail.OfflineFraction
	return floorSafe(perHour * away / SECONDS_PER_HOUR)
end

-- A whole number for the HUD: thousands commas below Ui.NumberPlainBelow ("1,234"), then
-- Ui.NumberSuffixes with one decimal, rounded down so it never shows more than there is ("1.2M").
function RhythmMath.formatNumber(n: number): string
	if n ~= n then
		return "0"
	end
	local sign = if n < 0 then "-" else ""
	local value = math.abs(n)
	if value < Balance.Ui.NumberPlainBelow then
		local reversed = string.reverse(tostring(math.floor(value)))
		local grouped = string.reverse((string.gsub(reversed, "(%d%d%d)", "%1,")))
		if string.sub(grouped, 1, 1) == "," then
			grouped = string.sub(grouped, 2)
		end
		return sign .. grouped
	end
	local suffixes = Balance.Ui.NumberSuffixes
	local tier = 0
	while value >= THOUSAND and tier < #suffixes do
		value /= THOUSAND
		tier += 1
	end
	local shown = floorSafe(value * DECIMAL_SCALE) / DECIMAL_SCALE
	return sign .. string.format("%.1f", shown) .. suffixes[tier]
end

-- Self-test ------------------------------------------------------------------------------------

local function near(a: number, b: number): boolean
	return math.abs(a - b) <= TEST_TOLERANCE * math.max(1, math.abs(a), math.abs(b))
end

local function zeroSums(): Sums
	return { hit = 0, passive = 0, meter = 0, drop = 0, length = 0 }
end

-- Every case derives its expectation from Balance and Content, so a retune never breaks it; the
-- formatNumber cases assume the shipped suffixes (K, M) and the 100,000 threshold.
function RhythmMath.selfTest(): (number, string?)
	local passed = 0
	local failure: string? = nil
	local function check(name: string, ok: boolean, detail: string?)
		if failure ~= nil then
			return
		end
		if ok then
			passed += 1
		else
			failure = if detail then name .. ": " .. detail else name
		end
	end

	local ran, err = pcall(function()
		local meter = Balance.Meter
		local economy = Balance.Economy
		local venue1 = Content.Venues[1]

		-- Timing.
		check("period", near(RhythmMath.period(120), 0.5))
		check("beatTime", near(RhythmMath.beatTime(10, 120, 4), 12))
		check("beatAt", near(RhythmMath.beatAt(11, 10, 120), 2))
		check("slotOf low", RhythmMath.slotOf(12.24, 10, 120) == 4)
		check("slotOf high", RhythmMath.slotOf(12.26, 10, 120) == 5)
		check("slotOf beat0", RhythmMath.slotOf(10, 10, 120) == 0)
		check("isTapBeat 0", RhythmMath.isTapBeat("1101", 0))
		check("isTapBeat rest", not RhythmMath.isTapBeat("1101", 2))
		check("isTapBeat wrap rest", not RhythmMath.isTapBeat("1101", 6))
		check("isTapBeat wrap tap", RhythmMath.isTapBeat("1101", 7))
		check("isTapBeat all", RhythmMath.isTapBeat("1", 5))
		local easyPerfect, easyGood = RhythmMath.windows(Content.Values.DifficultyEasy)
		check("windows easy order", easyPerfect > 0 and easyPerfect < easyGood)
		local normalPerfect, normalGood = RhythmMath.windows(Content.Values.DifficultyNormal)
		local unknownPerfect, unknownGood = RhythmMath.windows("NoSuchDifficulty")
		check(
			"windows unknown is Normal",
			unknownPerfect == normalPerfect and unknownGood == normalGood
		)
		local _, slotGood = RhythmMath.windowsFor(Content.Values.DifficultyNormal, 120, true)
		local slotExpected =
			math.max(normalGood, RhythmMath.period(120) * Balance.Dev.SlotWindowFraction)
		check("windowsFor slot", near(slotGood, slotExpected))
		local _, plainGood = RhythmMath.windowsFor(Content.Values.DifficultyNormal, 120, false)
		check("windowsFor normal", plainGood == normalGood)
		check("judge zero", RhythmMath.judge(0, normalPerfect, normalGood) == PERFECT)
		check("judge edge", RhythmMath.judge(normalPerfect, normalPerfect, normalGood) == PERFECT)
		local between = (normalPerfect + normalGood) / 2
		check("judge good", RhythmMath.judge(between, normalPerfect, normalGood) == GOOD)
		check("judge miss", RhythmMath.judge(normalGood + 0.001, normalPerfect, normalGood) == MISS)
		check("judge nan", RhythmMath.judge(TEST_NAN, normalPerfect, normalGood) == MISS)
		local doneStep = Balance.Tutorial.DoneStep
		check(
			"difficultyFor tutorial",
			RhythmMath.difficultyFor(0, Content.Tracks[1]) == Content.Values.DifficultyEasy
		)
		check(
			"difficultyFor done",
			RhythmMath.difficultyFor(doneStep, Content.Tracks[1]) == Content.Tracks[1].difficulty
		)
		local bar = meter.BarBeats
		for k = 0, 3 * bar do
			local nextBar = RhythmMath.nextBar(k)
			check("nextBar " .. k, nextBar % bar == 0 and nextBar >= k and nextBar - k < bar)
		end
		local phrase = Balance.Headline.PhraseBeats
		local lead = Balance.Headline.CountdownBeats
		for k = 0, 2 * phrase do
			local nextPhrase = RhythmMath.nextPhrase(k, lead)
			check(
				"nextPhrase " .. k,
				nextPhrase % phrase == 0
					and nextPhrase - k >= lead
					and nextPhrase - k < lead + phrase
			)
		end

		-- Every track: a valid pattern, and both windows under half a beat (Main asserts it too).
		for _, track in Content.Tracks do
			local _, rowGood = RhythmMath.windows(track.difficulty)
			local halfBeat = RhythmMath.period(track.bpm) / 2
			check("track windows " .. track.id, easyGood < halfBeat and rowGood < halfBeat)
			check("track pattern " .. track.id, string.find(track.pattern, "[^01]") == nil)
		end

		-- Combo.
		local tiers = Content.ComboTiers
		check("comboTier 0", RhythmMath.comboTier(0) == 1)
		for index, row in tiers do
			check("comboTier at " .. index, RhythmMath.comboTier(row.minCombo) == index)
			if index > 1 then
				check(
					"comboTier below " .. index,
					RhythmMath.comboTier(row.minCombo - 1) == index - 1
				)
			end
		end
		check("comboMult 0", RhythmMath.comboMult(0) == tiers[1].mult)
		check("comboMult top", RhythmMath.comboMult(tiers[#tiers].minCombo) == tiers[#tiers].mult)

		-- Gear.
		local first = Content.Gear[1]
		local sums = RhythmMath.sums({ [first.id] = 2, notAGear = 5 })
		local expected = zeroSums()
		check("sums empty", RhythmMath.sums({}).hit == 0 and RhythmMath.sums({}).passive == 0)
		if first.effect == Effects.Hit then
			expected.hit = first.perLevel * 2
		end
		check("sums one row", near(sums.hit, expected.hit))
		check("sums level 0", RhythmMath.sums({ [first.id] = 0 }).hit == 0)
		local tierAt = Balance.Fx.LevelTierAt
		check("levelTier 0", RhythmMath.levelTier(0) == 0)
		for index, at in tierAt do
			check("levelTier " .. at, RhythmMath.levelTier(at) == index)
		end
		local lastCap = Content.Venues[#Content.Venues].levelCap
		for _, row in Content.Gear do
			check("gearCost base " .. row.id, RhythmMath.gearCost(row, 0) == row.baseCost)
			check(
				"gearCost grows " .. row.id,
				RhythmMath.gearCost(row, 2) > RhythmMath.gearCost(row, 1)
			)
			check(
				"gearCost cap " .. row.id,
				RhythmMath.gearCost(row, lastCap - 1) < economy.CheersCap
			)
		end

		-- Pay.
		local zero = zeroSums()
		local base = RhythmMath.perHitBase(zero, venue1, false, false)
		check("perHitBase", near(base, economy.BaseCheersPerHit * venue1.mult))
		check(
			"perHitBase pass",
			near(RhythmMath.perHitBase(zero, venue1, true, false), base * economy.DoubleCheersMult)
		)
		check(
			"perHitBase request",
			near(RhythmMath.perHitBase(zero, venue1, false, true), base * economy.RequestTrackMult)
		)
		check("perHit miss", RhythmMath.perHit(1, MISS, 0, false, zero, false) == 0)
		check(
			"perHit good",
			near(
				RhythmMath.perHit(1, GOOD, 0, false, zero, false),
				economy.GoodMult * tiers[1].mult
			)
		)
		local comboBase = tiers[1].mult
		check(
			"perHit perfect",
			near(
				RhythmMath.perHit(1, PERFECT, 0, false, zero, false),
				economy.PerfectMult * comboBase
			)
		)
		local dropStack = math.min(economy.MaxStackMult, meter.DropBaseMult)
		check(
			"perHit drop",
			near(
				RhythmMath.perHit(1, GOOD, 0, true, zero, false),
				economy.GoodMult * comboBase * dropStack
			)
		)
		local huge = zeroSums()
		huge.drop = TEST_LARGE
		huge.meter = TEST_LARGE
		huge.length = TEST_LARGE
		local capped = economy.GoodMult * comboBase * economy.MaxStackMult
		check("perHit stack cap", near(RhythmMath.perHit(1, GOOD, 0, true, huge, true), capped))
		local passive = zeroSums()
		passive.passive = 5
		check(
			"passivePerBeat",
			near(
				RhythmMath.passivePerBeat(passive, venue1, true),
				5 * venue1.mult * economy.DoubleCheersMult
			)
		)

		-- Meter and drops.
		check("meterGain miss", RhythmMath.meterGain(MISS, zero, false) == 0)
		check("meterGain perfect", RhythmMath.meterGain(PERFECT, zero, false) == meter.PerPerfect)
		check("meterGain good", RhythmMath.meterGain(GOOD, zero, false) == meter.PerGood)
		check(
			"meterGain first",
			RhythmMath.meterGain(GOOD, zero, true) == floorSafe(meter.PerGood * meter.FirstDropMult)
		)
		check(
			"meterGain cap",
			RhythmMath.meterGain(PERFECT, huge, false)
				== floorSafe(meter.PerPerfect * meter.MaxGainMult)
		)
		check("dropBeats base", RhythmMath.dropBeats(zero) == meter.DropBeats)
		check("dropBeats cap", RhythmMath.dropBeats(huge) == meter.MaxDropBeats)
		check(
			"fansForDrop",
			RhythmMath.fansForDrop(venue1, 4)
				== floorSafe(venue1.fanMult * (Balance.Fans.PerDrop + Balance.Fans.PerDropHit * 4))
		)

		-- Headline and boss.
		check("coopMult 1", near(RhythmMath.coopMult(1), 1))
		check("coopMult cap", near(RhythmMath.coopMult(1000), Balance.Headline.CoopMax))
		check("crowdTarget 0", RhythmMath.crowdTarget(0) == Balance.Headline.BaseTarget)
		check("tug level", near(RhythmMath.tugPosition(0, 10, 0, 10), TUG_CENTRE))
		check("tug ahead", RhythmMath.tugPosition(1000, 10, 0, 10) == 1)
		check("tug behind", RhythmMath.tugPosition(0, 1000, 10, 10) == 0)
		check("tug no beats", RhythmMath.tugPosition(3, 10, 0, 0) == TUG_CENTRE)
		local bossTrack = Content.Tracks[#Content.Tracks]
		check(
			"bossFans",
			RhythmMath.bossFans(venue1, bossTrack)
				== floorSafe(venue1.fanMult * bossTrack.fansReward)
		)

		-- Venues.
		local ready: { [string]: number } = {}
		for _, row in Content.Gear do
			if row.venueMin <= 1 then
				ready[row.id] = 1
			end
		end
		local need = Content.Venues[2].fansRequired
		check("venueReady", RhythmMath.venueReady(need, 1, ready))
		check("venueReady fans", not RhythmMath.venueReady(need - 1, 1, ready))
		local missing = table.clone(ready)
		missing[first.id] = nil
		check("venueReady gear", not RhythmMath.venueReady(need, 1, missing))
		check("venueReady last", not RhythmMath.venueReady(math.huge, #Content.Venues, ready))

		-- Calibration, fan mail and numbers.
		local calibration = Balance.Calibration
		check("offset centre", RhythmMath.offsetSeconds(calibration.OffsetCenterIndex) == 0)
		local offsetRow = Content.SettingByKey[AUDIO_OFFSET_KEY]
		for index = offsetRow.min, offsetRow.max do
			check(
				"offset round trip " .. index,
				RhythmMath.offsetIndexFor(RhythmMath.offsetSeconds(index)) == index
			)
		end
		check("offset clamp", RhythmMath.offsetIndexFor(TEST_LARGE) == offsetRow.max)
		local cap = Balance.FanMail.CapSeconds
		check("fanMail none", RhythmMath.fanMail(0, cap) == 0)
		check("fanMail cap", RhythmMath.fanMail(10, cap * 2) == RhythmMath.fanMail(10, cap))
		check("fanMail negative", RhythmMath.fanMail(10, -5) == 0)
		check("format 0", RhythmMath.formatNumber(0) == "0")
		check("format 999", RhythmMath.formatNumber(999) == "999")
		check("format 1234", RhythmMath.formatNumber(1234) == "1,234")
		check("format 99999", RhythmMath.formatNumber(99999) == "99,999")
		check("format 100000", RhythmMath.formatNumber(100000) == "100.0K")
		check("format 1250000", RhythmMath.formatNumber(1250000) == "1.2M")
		check("format negative", RhythmMath.formatNumber(-1234) == "-1,234")
		check("format nan", RhythmMath.formatNumber(TEST_NAN) == "0")
	end)
	if not ran and failure == nil then
		failure = "selfTest threw: " .. tostring(err)
	end
	return passed, failure
end

return table.freeze(RhythmMath)
