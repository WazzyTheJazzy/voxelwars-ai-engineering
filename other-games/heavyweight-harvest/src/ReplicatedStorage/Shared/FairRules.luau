--!strict
-- FairRules: the fair's games on paper (architecture-v2-drop5 Scripts Detail "FairRules", rebase
-- 185 B6, the Game Master's scope of 2026-10-24: the core games; Drop 5.1, report 239 section 4.3:
-- the pull and the kite, the card's full rule and the graded rushed stroke). Pure: every function
-- takes its time, marks and rows as arguments; it reads no clock, touches no Instance and keeps no
-- state, so the server and every client agree on the day, the featured game, the pause, the
-- prize, the marks, the regatta's judge, the duckling spots, the pull's needle and the kite's
-- wind. It requires Balance, Content, SeasonCalendar and DayMath only. Its callers are FairShowcase
-- (the loading rows) and the fair's services and client modules; the playtester's Test 6 reads
-- configProblems. The one fact it inherits is Balance's Drop 5.1 switch: the pull's and the kite's
-- rows' enabled, FairCard.Holes and Regatta.RushedGapSeconds follow Balance.Fair.Drop51Open.
--
-- Games. Content.FairGames order is the game index (bit g - 1 of a card's punched mask is game
-- g). A row that is not enabled never starts, punches, features or speaks: while Drop 5.1 is dark,
-- S1 (the Tractor Pull) and S2 (Kite Hill) are such rows.
--
-- Days and the card (A1, A9). The card's day is the UTC day of the season clock (dayOf).
-- - featuredAt: the featured game counts FairCard.FeaturedPunches holes. Before
--   Content.FairFeatured.anchor it is the first enabled game of its order; from the anchor the
--   turn moves every everySeconds through that order, the disabled games left out.
-- - pausedAt: from the Grand Weigh-Off's finaleAt - FairCard.FinalePauseBeforeSeconds to finaleAt
--   + FinalePauseAfterSeconds no round or guess starts.
-- - dayGameAt (rebase 185 B6): one of the other enabled games, in Content order, by the UTC day;
--   nil while paused.
-- - prizeFor: day d prints FairPrizes[d % #FairPrizes + 1]. A "race" row pays seeds of the race
--   variety that runs at the day's last second (so the printed prize holds all day, and on a
--   Friday it is the new week's), one of the season's varieties by the day in the encore week,
--   and its fallback outside the race weeks.
-- - cardFull (report 239 section 3.2): a card is full when its prize was paid today, or when it
--   holds FairCard.Holes holes (the two differ only on the release day, for a card filled at 3).
--
-- Marks (A2). A result's mark is in its game's unit; it clears (the punch) and reaches each
-- pennant tier by the row's better ("higher": at least the mark; "lower": above 0 and at most the
-- mark). The kept best follows bestBetter, and markText words a best for signs and cards.
--
-- The regatta's judge (A4). strokeQuality judges the gap between a stroke's arrival and the last
-- stroke the server took (the first after GO is good). Each stroke moves its quality x
-- Regatta.StrokeStuds over StrokeGlideSeconds on a Quad Out curve (progressAt); finishTime finds
-- the moment the bow reaches the course, and toDeciseconds floors it, so "under 40 s" is 399 or
-- less. With good strokes every 0.80 s the bow reaches 60 studs 37.19 s after the first one. A
-- racer (racerProgress) eases in over one glide, then holds the speed that finishes at its
-- published pace. While Drop 5.1 is open (J), a rushed stroke dt after the last one carries
-- dt / Regatta.RushedGapSeconds of a good one, so rushing never outpaces a good rhythm; while dark
-- it carries Regatta.RushedShare.
--
-- Guess the Weight (A7). notchToLbs turns the steelyard's notch into lbs; bandFor is the last
-- GuessBands row whose share the guess is within (0 for none); revealAt is the end of the first
-- weigh-off round that ends Guess.MinRevealSeconds or more after the guess; guessCropFor is the
-- day's mystery crop, one of the crops released at the day's start.
--
-- Lost Ducklings (A8). spotsFor shuffles the DuckSpot indexes with a Random seeded by the day and
-- Ducks.SpotSalt, the same on every machine, and keeps the first that hold A8's rule: at least
-- one "fair" spot, at least one other, at most one "hill" spot.
--
-- The Tractor Pull (A5; Drop 5.1). The pedal is a state, held or not. needleAfter moves the rev
-- needle (fast up to Pull.NeedleKnee, then slowly; it falls when let go); greenBand is a load's
-- green band ft feet down the lane, narrowing to the full pull and widened by a grace on each side
-- (the server's Pull.GraceShare, 0 drawn); pullStep is one stretch with the pedal as given, judged
-- at its start: in the band the sled moves at the load's speed, outside it at Pull.CrawlShare of
-- it, and not at all at needle 0 or while the wheels spin (Pull.RedHoldSeconds in the red spins
-- them). pullAdvance takes a pull along its grid of Pull.StepSeconds from GO, each step cut at
-- every PedalEvent inside it, so a pull's mark depends only on when the pedal changed, never on
-- when its caller advances it (the server's tick, a client's frame and a drill agree). pullMarks
-- gives a round's marks: the heaviest load pulled the whole way and the round's whole feet.
--
-- Kite Hill (A6; Drop 5.1). windAt is the wind at server time t, the same for everyone: the lift
-- band's centre (a share of the slider), the gust's share and the gust's warning; a flight holds
-- exactly four periods. inBand takes a notch as in the band when it lies inside it at t, t - lag/3,
-- t - 2 lag/3 or t - lag (board #2: a phone's lag never takes a lift away). kiteStep is one
-- stretch: in the band the kite climbs (Kite.GustClimbFtPerSecond while the gust's share is
-- Kite.GustFrom or more), outside it sinks, never below 0 ft. kiteAdvance takes a flight along its
-- grid of Kite.StepSeconds from GO, step k flying with the slider's last KiteEvent at or before its
-- start. kiteLookOwned is the look rule: the plain look is everyone's, the others need that column
-- in the profile's Index.
--
-- configProblems lists every inconsistency in these rows and tunables, the pull's and the kite's
-- while Drop 5.1 is open; empty when they agree.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)

type FairPrize = Content.FairPrize

-- A judged stroke: when it arrived (seconds, on the race's clock) and its quality (0..1).
export type Stroke = { at: number, quality: number }

-- A pedal change on a pull's clock (seconds from its GO).
export type PedalEvent = { at: number, held: boolean }

-- A pull's state: the load (1..Pull.Pulls) picks the band and the speed.
export type PullState = {
	load: number,
	needle: number, -- the rev needle, 0..1
	ft: number, -- feet pulled, 0..Pull.FullPullFt
	redFor: number, -- seconds the needle has stood in the red
	stallLeft: number, -- seconds left of a wheel spin (0: none)
	full: boolean, -- the sled came Pull.FullPullFt (a full pull)
}

-- A pull on its grid: its state, the grid steps done (Pull.StepSeconds each), the pedal, the next
-- PedalEvent to apply, the wheel spins and when the last one ends (on the pull's clock; 0: none).
export type PullRun = {
	state: PullState,
	step: number,
	held: boolean,
	cursor: number,
	spins: number,
	stallUntil: number,
}

-- A slider change on a flight's clock (seconds from its GO; one before GO sets the notch it starts
-- with).
export type KiteEvent = { at: number, notch: number }

-- A flight on its grid: the grid steps done (Kite.StepSeconds each), the next KiteEvent to apply,
-- the notch in use and the height.
export type KiteRun = { step: number, cursor: number, notch: number, ft: number }

local Card = Balance.FairCard
local Regatta = Balance.Regatta
local Guess = Balance.Guess
local Ducks = Balance.Ducks
local Pull = Balance.Pull
local Kite = Balance.Kite

local SECONDS_PER_DAY = 86400 -- a calendar fact, not a tunable
local DS_PER_SECOND = 10 -- the regatta's mark is in deciseconds
local DS_EPSILON = 1e-6 -- a time that is a whole decisecond in decimals (37.7 s) floors to it
local FINISH_STEPS = 60 -- the finish search halves its window this often (far below 1 ds)
local PENNANT_TIERS = 3 -- A2: three pennants per game
local MAX_GAMES = 31 -- a card's punched mask holds one bit per game
local FULL_STROKE = 1 -- a good stroke's quality; the rushed and late shares are of it
local MAX_STANDING = 1 -- a goal's standing on the chip is 0..1 (GoalPicker)
local HIGHER, LOWER = "higher", "lower"
local UNIT_DS = "ds" -- the regatta's unit: its clear is any finish
local AREA_FAIR, AREA_HILL = "fair", "hill" -- A8's rule names these Content.DuckAreas ids
local MAX_HILL_SPOTS = 1 -- A8: at most one hill spot a day
local MAX_SHARE = 1 -- the rev needle and a slider share run 0..1
local TIME_EPSILON = 1e-9 -- a sum of grid steps that is a whole duration in decimals counts as it
local FEET_EPSILON = 1e-6 -- feet that are whole in decimals (150 in three full pulls) floor to it
local ROUND_HALF = 0.5 -- rounds a count of grid steps to the nearest whole
local WHOLE_TOLERANCE = 1e-6 -- seconds over a step (or a period) count as whole within it
local TWO_PI = 2 * math.pi
local LAG_SAMPLES = 4 -- inBand looks at t, t - lag/3, t - 2 lag/3 and t - lag (report 239 4.3)
local KITE_PERIODS = 4 -- A6: a flight holds exactly four wind periods
local PLAIN_COLUMN = 1 -- Balance.Index.Columns[1] is the no-mutation column: everyone's kite
local INDEX_KEY_SEPARATOR = ":" -- the profile's Index keys are "cropId:column" (GardenService)
local INPUT_PEDAL, INPUT_SLIDER = "Pedal", "Slider" -- Content.FairInputs ids
local PEDAL_MAX_VALUE = 1 -- a Pedal input carries 0 (let go) or 1 (held)
local MAX_START_OPTION = 31 -- Fair_Start's option is 0..31 (FairRoundService's OPTION_MAX)

local KIND = table.freeze({ Guess = "Guess", Ducks = "Ducks", Round = "Round" })
local PRIZE = table.freeze({ Seed = "seed", Coins = "coins", Race = "race" })
local STROKE = table.freeze({ Splash = "splash", Rushed = "rushed", Good = "good", Late = "late" })
local BEST_UNIT = table.freeze({ LbsOff = "lbsOff", Days = "days", Ds = "ds", Ft = "ft" })
local UNITS: { [string]: boolean } =
	table.freeze({ band = true, days = true, ds = true, loads = true, ft = true })
local KNOWN_KINDS: { [string]: boolean } =
	table.freeze({ [KIND.Guess] = true, [KIND.Ducks] = true, [KIND.Round] = true })
local BEST_UNITS: { [string]: boolean } = table.freeze({
	[BEST_UNIT.LbsOff] = true,
	[BEST_UNIT.Days] = true,
	[BEST_UNIT.Ds] = true,
	[BEST_UNIT.Ft] = true,
})

local FairRules = {}

-- The kinds of a FairGames row, of a FairPrizes row and of a judged stroke.
FairRules.Kinds = KIND
FairRules.PrizeKinds = PRIZE
FairRules.StrokeKinds = STROKE

local function isWhole(value: number): boolean
	return value == value and value % 1 == 0
end

-- A finite number (NaN and the infinities are not times).
local function isTime(t: number): boolean
	return t == t and t > -math.huge and t < math.huge
end

local function isColour(hex: string): boolean
	return (pcall(Color3.fromHex, hex))
end

-- Whole numbers with thousands commas, as ClientState.formatWhole: 1250 -> "1,250".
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

-- Seconds in words: "39" for a whole number, else one decimal ("43.5").
local function secondsWords(seconds: number): string
	return if seconds % 1 == 0 then string.format("%d", seconds) else string.format("%.1f", seconds)
end

-- Games ------------------------------------------------------------------------------------------

-- The FairGames index of a game id, 0 for none.
function FairRules.gameIndex(id: string): number
	return Content.FairGameIndex[id] or 0
end

-- Whether game index is a FairGames row that is enabled.
function FairRules.isEnabled(index: number): boolean
	local fairGame = Content.FairGames[index]
	return fairGame ~= nil and fairGame.enabled
end

-- The enabled games' indexes, in Content order.
function FairRules.enabledGames(): { number }
	local indexes: { number } = {}
	for index, fairGame in Content.FairGames do
		if fairGame.enabled then
			table.insert(indexes, index)
		end
	end
	return indexes
end

-- Days and the card -------------------------------------------------------------------------------

-- The card's day: the UTC day of the season clock t.
function FairRules.dayOf(t: number): number
	return DayMath.utcDay(t)
end

-- When UTC day starts (00:00 UTC); its card ends when the next day starts.
function FairRules.dayStartsAt(day: number): number
	return day * SECONDS_PER_DAY
end

-- The featured game's turn order: Content.FairFeatured.order's enabled games as indexes.
local function featuredOrder(): { number }
	local order: { number } = {}
	for _, id in Content.FairFeatured.order do
		local index = Content.FairGameIndex[id]
		if index ~= nil and Content.FairGames[index].enabled then
			table.insert(order, index)
		end
	end
	return order
end

-- The featured game at t (a FairGames index), 0 when no game is enabled.
function FairRules.featuredAt(t: number): number
	local order = featuredOrder()
	if #order == 0 then
		return 0
	end
	local rotation = Content.FairFeatured
	if not isTime(t) or t < rotation.anchor then
		return order[1]
	end
	local turns = (t - rotation.anchor) // rotation.everySeconds
	return order[turns % #order + 1]
end

-- True during the finale's pause of the season at t (A9).
function FairRules.pausedAt(t: number): boolean
	local row = SeasonCalendar.seasonAt(t)
	if row == nil then
		return false
	end
	return t >= row.finaleAt - Card.FinalePauseBeforeSeconds
		and t < row.finaleAt + Card.FinalePauseAfterSeconds
end

-- The day's game at t (rebase 185 B6): among the enabled games other than the featured one, in
-- Content order, the one at utcDay % count + 1; nil while paused or when no other game is enabled.
function FairRules.dayGameAt(t: number): number?
	if not isTime(t) or FairRules.pausedAt(t) then
		return nil
	end
	local featured = FairRules.featuredAt(t)
	local others: { number } = {}
	for index, fairGame in Content.FairGames do
		if fairGame.enabled and index ~= featured then
			table.insert(others, index)
		end
	end
	if #others == 0 then
		return nil
	end
	return others[DayMath.utcDay(t) % #others + 1]
end

-- The FairPrizes index day prints (0 for a day that is not a whole number).
function FairRules.prizeIndexFor(day: number): number
	local count = #Content.FairPrizes
	if count == 0 or not isWhole(day) then
		return 0
	end
	return day % count + 1
end

-- The race variety a "race" prize pays on day: the race that runs at the day's last second; in the
-- encore week (an ANY_CROP_PREFIX entry) one of the season's varieties by the day; nil outside
-- the race weeks.
local function raceCropOn(day: number): string?
	local at = FairRules.dayStartsAt(day + 1) - 1
	local row = SeasonCalendar.seasonAt(at)
	local entry = SeasonCalendar.raceCropAt(row, at)
	if row == nil or entry == nil then
		return nil
	end
	local prefix = SeasonCalendar.ANY_CROP_PREFIX
	if string.sub(entry, 1, #prefix) ~= prefix then
		return if Content.CropById[entry] ~= nil then entry else nil
	end
	local varieties: { string } = {}
	for _, crop in Content.Crops do
		if crop.season == row.key then
			table.insert(varieties, crop.id)
		end
	end
	if #varieties == 0 then
		return nil
	end
	return varieties[day % #varieties + 1]
end

-- What a full card pays on day: the FairPrizes row, then the crop and its seeds (a seed or race
-- row), or the coins (a coins row); nil, nil, 0, 0 when there is no row.
function FairRules.prizeFor(day: number): (FairPrize?, string?, number, number)
	local prize = Content.FairPrizes[FairRules.prizeIndexFor(day)]
	if prize == nil then
		return nil, nil, 0, 0
	end
	if prize.kind == PRIZE.Coins then
		return prize, nil, 0, prize.coins or 0
	elseif prize.kind == PRIZE.Race then
		local cropId = raceCropOn(day)
		if cropId ~= nil then
			return prize, cropId, prize.seeds or 0, 0
		end
		return prize, prize.fallbackCropId, prize.fallbackSeeds or 0, 0
	end
	return prize, prize.cropId, prize.seeds or 0, 0
end

-- The bit of game index in a card's punched mask (bit index - 1).
function FairRules.gameBit(index: number): number
	if not isWhole(index) or index < 1 or index > MAX_GAMES then
		return 0
	end
	return bit32.lshift(1, index - 1)
end

-- Whether mask has game index punched.
function FairRules.isPunched(mask: number, index: number): boolean
	local bit = FairRules.gameBit(index)
	return bit ~= 0 and bit32.band(mask, bit) ~= 0
end

-- The holes a first clear of game index punches when featured is the featured game (the card caps
-- them at FairCard.Holes).
function FairRules.punchesFor(index: number, featured: number): number
	return if index == featured then Card.FeaturedPunches else 1
end

-- Whether a card with holes holes, whose prize was paid on prizeDay, is full on day (report 239
-- section 3.2): its prize was paid that day, or it holds FairCard.Holes holes. On one server the
-- two are the same, since the update that fills a card pays it; they differ only on the release
-- day, for a card a dark server filled at 3.
function FairRules.cardFull(holes: number, prizeDay: number, day: number): boolean
	return (day ~= 0 and prizeDay == day) or holes >= Card.Holes
end

-- Marks ----------------------------------------------------------------------------------------

-- Whether mark meets threshold the better way ("lower" needs a mark above 0).
local function meets(better: string, mark: number, threshold: number): boolean
	if better == LOWER then
		return mark > 0 and mark <= threshold
	end
	return mark >= threshold
end

-- The pennant tier (0..3) a mark reaches in game index: the hardest of its marks it meets.
function FairRules.tiersFor(index: number, mark: number): number
	local fairGame = Content.FairGames[index]
	if fairGame == nil or mark ~= mark then
		return 0
	end
	local tier = 0
	for position, threshold in fairGame.marks do
		if meets(fairGame.better, mark, threshold) then
			tier = position
		end
	end
	return tier
end

-- Whether a mark clears game index (the day's punch).
function FairRules.cleared(index: number, mark: number): boolean
	local fairGame = Content.FairGames[index]
	return fairGame ~= nil and mark == mark and meets(fairGame.better, mark, fairGame.clearMark)
end

-- The better of the kept best and a new mark in game index's bestBetter; nil means none (a 0
-- best, such as "0 lbs off", is a best).
function FairRules.betterBest(index: number, kept: number?, new: number?): number?
	if new == nil or new ~= new then
		return kept
	elseif kept == nil then
		return new
	end
	local fairGame = Content.FairGames[index]
	if fairGame ~= nil and fairGame.bestBetter == LOWER then
		return math.min(kept, new)
	end
	return math.max(kept, new)
end

-- Whether new is a new personal best over kept in game index.
function FairRules.isNewBest(index: number, kept: number?, new: number?): boolean
	if new == nil or new ~= new then
		return false
	end
	return kept == nil or (new ~= kept and FairRules.betterBest(index, kept, new) == new)
end

-- A best mark of game index in words for signs and cards ("41.2 s", "4 lbs off", "128 ft"); ""
-- for a game whose sign shows no mark (the ducks).
function FairRules.markText(index: number, mark: number): string
	local fairGame = Content.FairGames[index]
	if fairGame == nil or mark ~= mark then
		return ""
	elseif fairGame.bestUnit == BEST_UNIT.Ds then
		return string.format(
			Content.Text.MarkSeconds,
			string.format("%.1f", math.floor(mark) / DS_PER_SECOND)
		)
	elseif fairGame.bestUnit == BEST_UNIT.LbsOff then
		return string.format(Content.Text.MarkLbsOff, formatWhole(mark))
	elseif fairGame.bestUnit == BEST_UNIT.Ft then
		return string.format(Content.Text.MarkFeet, formatWhole(mark))
	end
	return ""
end

-- The regatta -----------------------------------------------------------------------------------

-- The judge (A4): a stroke dt seconds after the last stroke the server took (nil: the first after
-- GO). It returns the quality and the kind: a splash (no headway), rushed, good or late. A rushed
-- stroke carries dt / Regatta.RushedGapSeconds while that key is set (Drop 5.1 open, J), else
-- Regatta.RushedShare.
function FairRules.strokeQuality(dt: number?): (number, string)
	if dt == nil then
		return FULL_STROKE, STROKE.Good
	elseif not (dt >= Regatta.SplashBelowSeconds) then
		return 0, STROKE.Splash
	elseif dt < Regatta.RushedBelowSeconds then
		local gap = Regatta.RushedGapSeconds
		return if gap then dt / gap else Regatta.RushedShare, STROKE.Rushed
	elseif dt <= Regatta.GoodUpToSeconds then
		return FULL_STROKE, STROKE.Good
	end
	return Regatta.LateShare, STROKE.Late
end

-- A stroke's glide done after elapsed seconds: Quad Out over StrokeGlideSeconds, 0..1.
local function glide(elapsed: number): number
	local u = math.clamp(elapsed / Regatta.StrokeGlideSeconds, 0, 1)
	return 1 - (1 - u) * (1 - u)
end

-- How far a boat has come at t (studs, uncapped): each stroke's quality x StrokeStuds, glided.
function FairRules.progressAt(strokes: { Stroke }, t: number): number
	local studs = 0
	for _, stroke in strokes do
		if t > stroke.at and stroke.quality > 0 then
			studs += stroke.quality * Regatta.StrokeStuds * glide(t - stroke.at)
		end
	end
	return studs
end

-- When the bow reaches course studs (on the strokes' clock), or nil while it cannot yet: the
-- progress only rises, so halving the window FINISH_STEPS times finds the crossing.
function FairRules.finishTime(strokes: { Stroke }, course: number): number?
	local first, last = math.huge, -math.huge
	for _, stroke in strokes do
		if stroke.quality > 0 then
			first = math.min(first, stroke.at)
			last = math.max(last, stroke.at)
		end
	end
	if last < first then
		return nil
	end
	local low, high = first, last + Regatta.StrokeGlideSeconds
	if FairRules.progressAt(strokes, high) < course then
		return nil
	end
	for _ = 1, FINISH_STEPS do
		local middle = (low + high) / 2
		if FairRules.progressAt(strokes, middle) >= course then
			high = middle
		else
			low = middle
		end
	end
	return high
end

-- A time in seconds as the regatta's mark: whole deciseconds, floored.
function FairRules.toDeciseconds(seconds: number): number
	return math.floor(seconds * DS_PER_SECOND + DS_EPSILON)
end

-- A racer's boat elapsed seconds after GO (studs, at most the course): it eases in over one
-- StrokeGlideSeconds, then holds the speed that reaches the course at pace seconds.
function FairRules.racerProgress(pace: number, elapsed: number): number
	local course = Regatta.CourseStuds
	local ease = Regatta.StrokeGlideSeconds
	if not (elapsed > 0) or not (pace > ease / 2) then
		return 0
	end
	local speed = course / (pace - ease / 2)
	local studs = if elapsed < ease
		then speed * elapsed * elapsed / (2 * ease)
		else speed * (elapsed - ease / 2)
	return math.min(studs, course)
end

-- Guess the Weight --------------------------------------------------------------------------------

-- The steelyard's notch in lbs.
function FairRules.notchToLbs(notch: number): number
	return notch * Guess.StepLbs
end

-- The band (0..#GuessBands) a guess earns against the true weight: the last GuessBands row whose
-- share of the true weight it is within, so exactly 20 % off is still Near enough.
function FairRules.bandFor(guessLbs: number, trueLbs: number): number
	if not (trueLbs > 0) or guessLbs ~= guessLbs then
		return 0
	end
	local share = math.abs(guessLbs - trueLbs) / trueLbs
	local band = 0
	for index, row in Content.GuessBands do
		if share <= row.share then
			band = index
		end
	end
	return band
end

-- When a guess made at guessAt is revealed: the end of the first weigh-off round ending
-- Guess.MinRevealSeconds or more after it. roundEndsAt is the open round's end and roundSeconds
-- the round's length, on the guess's clock; 0 when the round is unknown.
function FairRules.revealAt(guessAt: number, roundEndsAt: number, roundSeconds: number): number
	local earliest = guessAt + Guess.MinRevealSeconds
	if not isTime(earliest) or not isTime(roundEndsAt) then
		return 0
	elseif roundEndsAt >= earliest then
		return roundEndsAt
	elseif not (roundSeconds > 0) then
		return 0
	end
	return roundEndsAt + math.ceil((earliest - roundEndsAt) / roundSeconds) * roundSeconds
end

-- The day's mystery crop (rebase 185 A7: the crop is the day's, there is no grower): one of the
-- crops released at the day's start, in Content order, by the day.
function FairRules.guessCropFor(day: number): string?
	if not isWhole(day) then
		return nil
	end
	local at = FairRules.dayStartsAt(day)
	local released: { string } = {}
	for _, crop in Content.Crops do
		if SeasonCalendar.isReleased(crop, at) then
			table.insert(released, crop.id)
		end
	end
	if #released == 0 then
		return nil
	end
	return released[day % #released + 1]
end

-- Lost Ducklings ----------------------------------------------------------------------------------

-- Day's duckling spots (A8): up to Ducks.Count indexes of areaOf (a DuckSpot index -> its Area),
-- the same on every machine; the order is the ducklings' (duckling i hides at the i-th). Fewer
-- only when the spots cannot hold A8's rule.
function FairRules.spotsFor(day: number, areaOf: { [number]: string }): { number }
	local indexes: { number } = {}
	for index in areaOf do
		table.insert(indexes, index)
	end
	table.sort(indexes)
	local random = Random.new(day * Ducks.SpotSalt)
	for position = #indexes, 2, -1 do
		local other = random:NextInteger(1, position)
		indexes[position], indexes[other] = indexes[other], indexes[position]
	end
	local picked: { number } = {}
	local count = math.min(Ducks.Count, #indexes)
	local hasFair, hasOther, hills = false, false, 0
	for _, index in indexes do
		if #picked >= count then
			break
		end
		local area = areaOf[index]
		local isFair = area == AREA_FAIR
		local isHill = area == AREA_HILL
		-- the places left after this one must still hold the rule's missing kinds
		local missing = (if hasFair or isFair then 0 else 1)
			+ (if hasOther or not isFair then 0 else 1)
		if not (isHill and hills >= MAX_HILL_SPOTS) and count - #picked - 1 >= missing then
			table.insert(picked, index)
			hasFair = hasFair or isFair
			hasOther = hasOther or not isFair
			if isHill then
				hills += 1
			end
		end
	end
	return picked
end

-- The Tractor Pull --------------------------------------------------------------------------------

-- A load as a Pull row index: whole, 1..Pull.Pulls.
local function loadOf(load: number): number
	if load ~= load then
		return 1
	end
	return math.clamp(math.floor(load), 1, Pull.Pulls)
end

-- The rev needle seconds on (A5): held, it rises at Pull.NeedleRiseFast up to Pull.NeedleKnee and
-- at NeedleRiseSlow above it; let go, it falls at NeedleFall. It stays within 0..1.
function FairRules.needleAfter(needle: number, held: boolean, seconds: number): number
	if not (seconds > 0) then
		return needle
	end
	if not held then
		return math.max(0, needle - Pull.NeedleFall * seconds)
	end
	local value = needle
	local left = seconds
	if value < Pull.NeedleKnee then
		local toKnee = (Pull.NeedleKnee - value) / Pull.NeedleRiseFast
		if toKnee >= left then
			return value + Pull.NeedleRiseFast * left
		end
		value = Pull.NeedleKnee
		left -= toKnee
	end
	return math.min(MAX_SHARE, value + Pull.NeedleRiseSlow * left)
end

-- A load's green band ft feet down the lane (A5): Pull.GreenStart[load] at the start narrowing
-- linearly to GreenEnd[load] at a full pull, then grace wider on each side (the server's
-- Pull.GraceShare; a client draws it with 0).
function FairRules.greenBand(load: number, ft: number, grace: number): (number, number)
	local row = loadOf(load)
	local from, to = Pull.GreenStart[row], Pull.GreenEnd[row]
	local share = math.clamp(ft / Pull.FullPullFt, 0, 1)
	local low = from[1] + (to[1] - from[1]) * share
	local high = from[2] + (to[2] - from[2]) * share
	return low - grace, high + grace
end

-- A pull of load pumpkins at its GO: the needle at rest, nothing pulled.
function FairRules.pullStart(load: number): PullState
	return { load = loadOf(load), needle = 0, ft = 0, redFor = 0, stallLeft = 0, full = false }
end

-- One stretch of seconds with the pedal held or not (A5), judged at its start: in the green band
-- (grace wider on each side) the sled moves at Pull.SpeedFtPerSecond[load], outside it at
-- CrawlShare of that, and not at all at needle 0 or while the wheels spin. The needle follows the
-- pedal, also while they spin. Pull.RedHoldSeconds with the needle at RedFrom or more spins them:
-- the sled stops for SpinStallSeconds and the needle drops to SpinDropTo. The sled stops at
-- FullPullFt, a full pull. A new state.
function FairRules.pullStep(
	state: PullState,
	held: boolean,
	seconds: number,
	grace: number
): PullState
	local after = table.clone(state)
	if state.full or not (seconds > 0) then
		return after
	end
	local spinning = state.stallLeft > TIME_EPSILON
	if not spinning and state.needle > 0 then
		local low, high = FairRules.greenBand(state.load, state.ft, grace)
		local speed = Pull.SpeedFtPerSecond[loadOf(state.load)]
		if not (state.needle >= low and state.needle <= high) then
			speed *= Pull.CrawlShare
		end
		after.ft = math.min(state.ft + speed * seconds, Pull.FullPullFt)
		after.full = after.ft >= Pull.FullPullFt
	end
	after.needle = FairRules.needleAfter(state.needle, held, seconds)
	after.stallLeft = if spinning then math.max(0, state.stallLeft - seconds) else 0
	if not spinning and state.needle >= Pull.RedFrom then
		after.redFor = state.redFor + seconds
		if after.redFor >= Pull.RedHoldSeconds - TIME_EPSILON then
			after.redFor = 0
			after.stallLeft = Pull.SpinStallSeconds
			after.needle = Pull.SpinDropTo
		end
	else
		after.redFor = 0
	end
	return after
end

-- A round's marks (A2, A5) from its pulls, by load: the tier is the heaviest load pulled the whole
-- way (0..Pull.Pulls) and the best the round's feet, whole (0..Pulls x FullPullFt).
function FairRules.pullMarks(
	full: { [number]: boolean },
	feet: { [number]: number }
): (number, number)
	local tier = 0
	local total = 0
	for load = 1, Pull.Pulls do
		if full[load] then
			tier = load
		end
		total += feet[load] or 0
	end
	return tier, math.floor(total + FEET_EPSILON)
end

-- The grid steps of a whole pull: Pull.PullSeconds of Pull.StepSeconds.
function FairRules.pullSteps(): number
	return math.floor(Pull.PullSeconds / Pull.StepSeconds + ROUND_HALF)
end

-- A pull at its GO on its grid, with the pedal as it stood then.
function FairRules.pullRunStart(load: number, held: boolean): PullRun
	return {
		state = FairRules.pullStart(load),
		step = 0,
		held = held,
		cursor = 1,
		spins = 0,
		stallUntil = 0,
	}
end

-- The pull taken along its grid to step toStep (never past pullSteps(), and no further once full).
-- Each step of Pull.StepSeconds is cut at every PedalEvent inside it, in order (one at a step's
-- start applies to that step), and each piece is one pullStep, so the result depends only on the
-- events' times, never on when the caller advances it. A wheel spin that starts counts in spins,
-- and stallUntil is when it ends (on the pull's clock). A new run; run and events are left as they
-- are.
function FairRules.pullAdvance(
	run: PullRun,
	events: { PedalEvent },
	toStep: number,
	grace: number
): PullRun
	local stepSeconds = Pull.StepSeconds
	local last = math.min(toStep, FairRules.pullSteps())
	local current = run
	while current.step < last and not current.state.full do
		local walk = table.clone(current)
		local at = walk.step * stepSeconds
		local stepEnd = (walk.step + 1) * stepSeconds
		local function stretch(untilAt: number)
			local before = walk.state
			local after = FairRules.pullStep(before, walk.held, untilAt - at, grace)
			if before.stallLeft <= TIME_EPSILON and after.stallLeft > TIME_EPSILON then
				walk.spins += 1
				walk.stallUntil = untilAt + after.stallLeft
			end
			walk.state = after
			at = untilAt
		end
		while true do
			local event = events[walk.cursor]
			if event == nil or not (event.at < stepEnd) then
				break
			end
			if event.at > at then
				stretch(event.at)
			end
			walk.held = event.held
			walk.cursor += 1
		end
		if stepEnd > at then
			stretch(stepEnd)
		end
		walk.step += 1
		current = walk
	end
	return current
end

-- Whether a pull is over: a full pull, or Pull.PullSeconds gone.
function FairRules.pullOver(run: PullRun): boolean
	return run.state.full or run.step >= FairRules.pullSteps()
end

-- Kite Hill ---------------------------------------------------------------------------------------

-- The gust's share (0..1) phase seconds into a wind period (A6): it ramps up over
-- Kite.GustRampInSeconds from GustAtShare of the period, holds GustSeconds and ramps down over
-- GustRampOutSeconds.
local function gustAt(phase: number): number
	local into = phase - Kite.GustAtShare * Kite.WindPeriodSeconds
	if into <= 0 then
		return 0
	elseif into < Kite.GustRampInSeconds then
		return into / Kite.GustRampInSeconds
	end
	into -= Kite.GustRampInSeconds
	if into < Kite.GustSeconds then
		return 1
	end
	into -= Kite.GustSeconds
	if into < Kite.GustRampOutSeconds then
		return 1 - into / Kite.GustRampOutSeconds
	end
	return 0
end

-- The wind at server time t (A6), the same for everyone: the lift band's centre as a share of the
-- slider (Kite.BandBase + BandSwing sin(2 pi t / period) + GustRise x the gust's share), the gust's
-- share (0..1), and the warning (true for Kite.GustWarnSeconds before a gust's ramp starts). A
-- time that is not finite gives the base band and no gust.
function FairRules.windAt(t: number): (number, number, boolean)
	if not isTime(t) then
		return Kite.BandBase, 0, false
	end
	local period = Kite.WindPeriodSeconds
	local phase = t - period * math.floor(t / period)
	local gust = gustAt(phase)
	local start = Kite.GustAtShare * period
	local warn = phase >= start - Kite.GustWarnSeconds and phase < start
	local centre = Kite.BandBase
		+ Kite.BandSwing * math.sin(TWO_PI * phase / period)
		+ Kite.GustRise * gust
	return centre, gust, warn
end

-- Whether notch (0..Kite.Notches on the slider) is in the lift band at t (A6, board #2): within
-- Kite.BandHalfWidth of the band's centre at t, t - lag/3, t - 2 lag/3 or t - lag.
function FairRules.inBand(notch: number, t: number, lag: number): boolean
	local share = notch / Kite.Notches
	local window = math.max(0, lag)
	for sample = 0, LAG_SAMPLES - 1 do
		local centre = FairRules.windAt(t - window * sample / (LAG_SAMPLES - 1))
		if math.abs(share - centre) <= Kite.BandHalfWidth then
			return true
		end
	end
	return false
end

-- The height seconds on (A6): in the band it climbs at Kite.ClimbFtPerSecond, at
-- GustClimbFtPerSecond while the gust's share is GustFrom or more; outside it, it sinks at
-- SinkFtPerSecond, never below 0 ft.
function FairRules.kiteStep(height: number, inBand: boolean, gust: number, seconds: number): number
	if not (seconds > 0) then
		return height
	end
	if inBand then
		local rate = if gust >= Kite.GustFrom
			then Kite.GustClimbFtPerSecond
			else Kite.ClimbFtPerSecond
		return height + rate * seconds
	end
	return math.max(0, height - Kite.SinkFtPerSecond * seconds)
end

-- The grid steps of a whole flight: Kite.RoundSeconds of Kite.StepSeconds.
function FairRules.kiteSteps(): number
	return math.floor(Kite.RoundSeconds / Kite.StepSeconds + ROUND_HALF)
end

-- A flight at its GO on its grid: the slider at Kite.StartNotch, no height.
function FairRules.kiteRunStart(): KiteRun
	return { step = 0, cursor = 1, notch = Kite.StartNotch, ft = 0 }
end

-- The flight taken along its grid to step toStep (never past kiteSteps()); startsAt is its GO on
-- server time (the wind's clock). Step k flies from startsAt + k x Kite.StepSeconds with the
-- slider's last KiteEvent at or before its start, in the band by inBand over Kite.LagWindowSeconds
-- and with the gust's share at its start, so the result depends only on the events' times. A new
-- run; run and events are left as they are.
function FairRules.kiteAdvance(
	run: KiteRun,
	events: { KiteEvent },
	toStep: number,
	startsAt: number
): KiteRun
	local stepSeconds = Kite.StepSeconds
	local last = math.min(toStep, FairRules.kiteSteps())
	local current = run
	while current.step < last do
		local at = current.step * stepSeconds
		local cursor, notch = current.cursor, current.notch
		while true do
			local event = events[cursor]
			if event == nil or not (event.at <= at) then
				break
			end
			notch = event.notch
			cursor += 1
		end
		local t = startsAt + at
		local _, gust = FairRules.windAt(t)
		local inBand = FairRules.inBand(notch, t, Kite.LagWindowSeconds)
		current = {
			step = current.step + 1,
			cursor = cursor,
			notch = notch,
			ft = FairRules.kiteStep(current.ft, inBand, gust, stepSeconds),
		}
	end
	return current
end

-- Whether a flight is over: Kite.RoundSeconds gone.
function FairRules.kiteOver(run: KiteRun): boolean
	return run.step >= FairRules.kiteSteps()
end

-- A flight's mark (A2, A6): its height at the end, whole feet.
function FairRules.kiteMark(ft: number): number
	return math.floor(ft + FEET_EPSILON)
end

-- Whether a profile's Index (its "cropId:column" -> heaviest lbs map) unlocks Content.KiteLooks[look]
-- (A6): the plain look (Balance.Index.Columns[1]) is everyone's; the others need any crop in their
-- column, more than 0 lbs.
function FairRules.kiteLookOwned(look: number, index: { [string]: number }): boolean
	local row = Content.KiteLooks[look]
	if row == nil then
		return false
	elseif row.column == Balance.Index.Columns[PLAIN_COLUMN] then
		return true
	end
	local suffix = INDEX_KEY_SEPARATOR .. row.column
	for key, lbs in index do
		if
			type(key) == "string"
			and #key > #suffix
			and string.sub(key, -#suffix) == suffix
			and type(lbs) == "number"
			and lbs > 0
		then
			return true
		end
	end
	return false
end

-- The config check ------------------------------------------------------------------------------

-- Every inconsistency in the fair's rows and tunables, one line each; empty when they agree.
function FairRules.configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	local function positiveWhole(value: number?): boolean
		return value ~= nil and isWhole(value) and value > 0
	end

	-- The card and the switch.
	check(positiveWhole(Card.Holes), "FairCard.Holes must be whole and at least 1")
	check(
		positiveWhole(Card.FeaturedPunches),
		"FairCard.FeaturedPunches must be whole and at least 1"
	)
	check(
		#Card.PennantCoins == PENNANT_TIERS,
		"FairCard.PennantCoins needs one row per pennant tier"
	)
	for tier, coins in Card.PennantCoins do
		check(
			positiveWhole(coins),
			"FairCard.PennantCoins[" .. tier .. "] must be whole and above 0"
		)
	end
	check(
		Card.GoalBase >= 0
			and Card.GoalPerHole >= 0
			and Card.GoalBase + Card.GoalPerHole * (Card.Holes - 1) <= MAX_STANDING,
		"FairCard: the chip's standing must stay within 0..1 before the card is full"
	)
	check(
		Card.FinalePauseBeforeSeconds >= 0 and Card.FinalePauseAfterSeconds >= 0,
		"FairCard: the finale pause's seconds must be 0 or more"
	)
	check(type(Balance.Fair.LiveEnabled) == "boolean", "Fair.LiveEnabled must be true or false")

	-- The games.
	local enabled = 0
	check(#Content.FairGames <= MAX_GAMES, "FairGames: a card's punched mask holds 31 games")
	for _, fairGame in Content.FairGames do
		local name = "FairGames " .. fairGame.id
		check(KNOWN_KINDS[fairGame.kind] == true, name .. ": kind must be Guess, Ducks or Round")
		check(
			(fairGame.better == HIGHER or fairGame.better == LOWER)
				and (fairGame.bestBetter == HIGHER or fairGame.bestBetter == LOWER),
			name .. ": better and bestBetter must be higher or lower"
		)
		check(#fairGame.marks == PENNANT_TIERS, name .. ": needs one mark per pennant tier")
		local previous = fairGame.clearMark
		for _, mark in fairGame.marks do
			local harder = if fairGame.better == LOWER then mark <= previous else mark >= previous
			check(harder, name .. ": each pennant mark must be at least as hard as the one before")
			previous = mark
		end
		check(UNITS[fairGame.unit] == true, name .. ": unit is not band, days, ds, loads or ft")
		check(
			BEST_UNITS[fairGame.bestUnit] == true,
			name .. ": bestUnit is not lbsOff, days, ds or ft"
		)
		check(isColour(fairGame.colorHex), name .. ": colorHex is not a colour")
		check(fairGame.portrait ~= "", name .. ": needs a portrait")
		check(
			if fairGame.kind == KIND.Ducks
				then fairGame.reachStuds == 0
				else fairGame.reachStuds > 0,
			name .. ": reachStuds must be above 0 for a game with a start, 0 for the ducks"
		)
		if fairGame.unit == UNIT_DS then
			check(
				fairGame.clearMark == Regatta.RaceMaxSeconds * DS_PER_SECOND,
				name .. ": clearMark must be Regatta.RaceMaxSeconds in ds (any finish clears)"
			)
		end
		if fairGame.enabled then
			enabled += 1
		end
	end
	check(
		enabled >= 1 and enabled + Card.FeaturedPunches - 1 >= Card.Holes,
		"FairCard.Holes cannot be filled by the enabled games"
	)

	-- The featured turn.
	local rotation = Content.FairFeatured
	check(
		isWhole(rotation.anchor) and positiveWhole(rotation.everySeconds),
		"FairFeatured: anchor and everySeconds must be whole (everySeconds above 0)"
	)
	local listed: { [string]: boolean } = {}
	for _, id in rotation.order do
		check(
			Content.FairGameById[id] ~= nil,
			"FairFeatured.order: " .. id .. " is not a FairGames id"
		)
		check(not listed[id], "FairFeatured.order: " .. id .. " is listed twice")
		listed[id] = true
	end
	for _, fairGame in Content.FairGames do
		check(listed[fairGame.id] == true, "FairFeatured.order: " .. fairGame.id .. " is missing")
	end

	-- The prizes.
	check(#Content.FairPrizes >= 1, "FairPrizes is empty")
	for _, prize in Content.FairPrizes do
		local name = "FairPrizes " .. prize.id
		if prize.kind == PRIZE.Coins then
			check(positiveWhole(prize.coins), name .. ": a coins row needs whole coins above 0")
		elseif prize.kind == PRIZE.Seed then
			check(
				Content.CropById[prize.cropId or ""] ~= nil and positiveWhole(prize.seeds),
				name .. ": a seed row needs a Crops id and whole seeds above 0"
			)
		elseif prize.kind == PRIZE.Race then
			check(
				positiveWhole(prize.seeds)
					and Content.CropById[prize.fallbackCropId or ""] ~= nil
					and positiveWhole(prize.fallbackSeeds),
				name .. ": a race row needs seeds, a fallback Crops id and fallback seeds"
			)
		else
			check(false, name .. ": kind must be seed, coins or race")
		end
	end

	-- The regatta.
	check(
		Regatta.SplashBelowSeconds > 0
			and Regatta.SplashBelowSeconds < Regatta.RushedBelowSeconds
			and Regatta.RushedBelowSeconds <= Regatta.GoodUpToSeconds,
		"Regatta: needs 0 < SplashBelowSeconds < RushedBelowSeconds <= GoodUpToSeconds"
	)
	check(
		Regatta.RushedShare > 0
			and Regatta.RushedShare <= FULL_STROKE
			and Regatta.LateShare > 0
			and Regatta.LateShare <= FULL_STROKE,
		"Regatta: RushedShare and LateShare must be in (0, 1]"
	)
	check(
		Regatta.CourseStuds > 0 and Regatta.StrokeStuds > 0 and Regatta.StrokeGlideSeconds > 0,
		"Regatta: CourseStuds, StrokeStuds and StrokeGlideSeconds must be above 0"
	)
	local lanes: { [number]: boolean } = {}
	for _, lane in Regatta.LaneOrder do
		check(
			isWhole(lane) and lane >= 1 and lane <= Regatta.Lanes and not lanes[lane],
			"Regatta.LaneOrder must list each lane 1..Lanes once"
		)
		lanes[lane] = true
	end
	check(#Regatta.LaneOrder == Regatta.Lanes, "Regatta.LaneOrder must list every lane")
	for _, racer in Content.FairRacers do
		local name = "FairRacers " .. racer.id
		local person = Content.FairFolkById[racer.id]
		local grower = if person then Content.FairGrowers[person.growerIndex] else nil
		local shown = if person then person.name or (if grower then grower.name else nil) else nil
		check(shown ~= nil, name .. ": needs a FairFolk row with a name (its own or its grower's)")
		check(
			racer.paceSeconds > Regatta.StrokeGlideSeconds
				and racer.paceSeconds <= Regatta.RaceMaxSeconds,
			name .. ": paceSeconds must be above one glide and within Regatta.RaceMaxSeconds"
		)
		check(Content.CropById[racer.cropId] ~= nil, name .. ": cropId is not a Crops id")
		if shown then
			local printed = shown
				.. " "
				.. string.format(Content.Text.MarkSeconds, secondsWords(racer.paceSeconds))
			check(
				string.find(Content.Text.SignRacers, printed, 1, true) ~= nil,
				name .. ": Text.SignRacers does not print " .. printed
			)
		end
	end

	-- Guess the Weight.
	check(
		positiveWhole(Guess.StepLbs)
			and positiveWhole(Guess.MinLbs)
			and Guess.MinLbs < Guess.MaxLbs
			and Guess.MinLbs % Guess.StepLbs == 0
			and Guess.MaxLbs % Guess.StepLbs == 0,
		"Guess: needs whole StepLbs and MinLbs < MaxLbs, both on StepLbs"
	)
	check(
		positiveWhole(Guess.MaxNotch)
			and Guess.MaxNotch * Guess.StepLbs >= Guess.MaxLbs
			and isWhole(Guess.StartNotch)
			and Guess.StartNotch >= 0
			and Guess.StartNotch <= Guess.MaxNotch,
		"Guess: MaxNotch must reach MaxLbs and StartNotch lie in 0..MaxNotch"
	)
	check(Guess.MinRevealSeconds >= 0, "Guess.MinRevealSeconds must be 0 or more")
	local previousShare = math.huge
	for _, band in Content.GuessBands do
		check(
			band.share > 0 and band.share < previousShare and band.displayName ~= "",
			"GuessBands " .. band.id .. ": shares must fall from the widest band, each with words"
		)
		previousShare = band.share
	end

	-- Lost Ducklings.
	check(
		positiveWhole(Ducks.Count) and Ducks.Count <= MAX_GAMES,
		"Ducks.Count must be whole, 1..31 (the found and home masks)"
	)
	check(positiveWhole(Ducks.SpotSalt), "Ducks.SpotSalt must be whole and above 0")
	check(
		Content.DuckAreaById[AREA_FAIR] ~= nil and Content.DuckAreaById[AREA_HILL] ~= nil,
		"DuckAreas must hold the fair and hill areas A8's rule names"
	)
	for _, area in Content.DuckAreas do
		check(area.portrait ~= "", "DuckAreas " .. area.id .. ": needs a portrait")
	end

	-- Drop 5.1: the regatta's graded rushed stroke (J).
	local rushedGap = Regatta.RushedGapSeconds
	check(
		rushedGap == nil or rushedGap >= Regatta.GoodUpToSeconds,
		"Regatta.RushedGapSeconds must be at least GoodUpToSeconds when set"
	)

	-- Drop 5.1's own rows (the pull, the kite, their inputs and looks) are checked only while
	-- 5.1 is open (review 244 #2): dark, they are off, and a slip in one of them must never stop
	-- the live fair, whose FairCardService.checkConfig asserts this list at every server's init.
	-- Studio opens 5.1, so the drills and the playtester's Test 6 still check them all.
	if not Balance.Fair.Drop51Open then
		return problems
	end

	-- Drop 5.1: the Tractor Pull.
	local function wholeMultiple(value: number, step: number): boolean
		if not (value > 0 and step > 0) then
			return false
		end
		local count = value / step
		return math.abs(count - math.floor(count + ROUND_HALF)) <= WHOLE_TOLERANCE
	end
	local function inputMax(id: string): number?
		local inputIndex = Content.FairInputIndex[id]
		local input = if inputIndex then Content.FairInputs[inputIndex] else nil
		return if input then input.maxValue else nil
	end
	check(
		positiveWhole(Pull.Lanes) and positiveWhole(Pull.Pulls),
		"Pull.Lanes and Pulls must be whole and at least 1"
	)
	check(
		#Pull.GreenStart == Pull.Pulls
			and #Pull.GreenEnd == Pull.Pulls
			and #Pull.SpeedFtPerSecond == Pull.Pulls,
		"Pull: GreenStart, GreenEnd and SpeedFtPerSecond need one row per load"
	)
	check(
		wholeMultiple(Pull.PullSeconds, Pull.StepSeconds),
		"Pull.PullSeconds must be a whole number of StepSeconds"
	)
	check(
		Pull.FullPullFt > 0
			and Pull.StudsPerFt > 0
			and Pull.CountdownSeconds >= 0
			and Pull.ResetSeconds >= 0,
		"Pull: FullPullFt and StudsPerFt above 0, CountdownSeconds and ResetSeconds 0 or more"
	)
	check(
		Pull.NeedleKnee > 0
			and Pull.NeedleKnee < MAX_SHARE
			and Pull.NeedleRiseFast > 0
			and Pull.NeedleRiseSlow > 0
			and Pull.NeedleFall > 0,
		"Pull: the needle's knee must lie in (0, 1) and its rates be above 0"
	)
	check(
		Pull.RedFrom > 0
			and Pull.RedFrom <= MAX_SHARE
			and Pull.RedHoldSeconds > 0
			and Pull.SpinStallSeconds > 0
			and Pull.SpinDropTo >= 0
			and Pull.SpinDropTo < Pull.RedFrom,
		"Pull: RedFrom in (0, 1], the red's hold and the spin above 0, SpinDropTo under RedFrom"
	)
	check(
		Pull.GraceShare >= 0 and Pull.CrawlShare >= 0 and Pull.CrawlShare <= 1,
		"Pull: GraceShare 0 or more, CrawlShare in 0..1"
	)
	local widest = math.huge
	for load = 1, Pull.Pulls do
		local from, to = Pull.GreenStart[load], Pull.GreenEnd[load]
		local speed = Pull.SpeedFtPerSecond[load]
		local fromWidth = if from then from[2] - from[1] else 0
		local toWidth = if to then to[2] - to[1] else 0
		check(
			from ~= nil
				and to ~= nil
				and from[1] >= 0
				and to[1] >= 0
				and fromWidth > 0
				and toWidth > 0
				and toWidth <= fromWidth
				and fromWidth <= widest
				and math.max(from[2], to[2]) + Pull.GraceShare < Pull.RedFrom,
			"Pull: load " .. load .. "'s band must narrow down the lane and by load, under the red"
		)
		widest = fromWidth
		check(speed ~= nil and speed > 0, "Pull.SpeedFtPerSecond[" .. load .. "] must be above 0")
	end
	check(
		inputMax(INPUT_PEDAL) == PEDAL_MAX_VALUE,
		"FairInputs needs a Pedal row whose maxValue is 1 (0 let go, 1 held)"
	)

	-- Drop 5.1: Kite Hill.
	local period = Kite.WindPeriodSeconds
	check(
		wholeMultiple(Kite.RoundSeconds, Kite.StepSeconds)
			and math.abs(Kite.RoundSeconds - KITE_PERIODS * period) <= WHOLE_TOLERANCE,
		"Kite.RoundSeconds must be four wind periods and a whole number of StepSeconds"
	)
	check(
		positiveWhole(Kite.Flyers)
			and positiveWhole(Kite.Notches)
			and isWhole(Kite.StartNotch)
			and Kite.StartNotch >= 0
			and Kite.StartNotch <= Kite.Notches
			and Kite.CountdownSeconds >= 0,
		"Kite: Flyers and Notches whole and at least 1, StartNotch in 0..Notches"
	)
	local gustStart = Kite.GustAtShare * period
	check(
		Kite.GustRampInSeconds > 0
			and Kite.GustRampOutSeconds > 0
			and Kite.GustSeconds >= 0
			and gustStart - Kite.GustWarnSeconds >= 0
			and gustStart
					+ Kite.GustRampInSeconds
					+ Kite.GustSeconds
					+ Kite.GustRampOutSeconds
				<= period,
		"Kite: a gust, its warning and its ramps must fit inside one wind period"
	)
	check(Kite.GustFrom > 0 and Kite.GustFrom <= 1, "Kite.GustFrom must lie in (0, 1]")
	check(
		Kite.BandHalfWidth > 0
			and Kite.LagWindowSeconds >= 0
			and Kite.BandBase - Kite.BandSwing - Kite.BandHalfWidth >= 0
			and Kite.BandBase + Kite.BandSwing + Kite.GustRise + Kite.BandHalfWidth <= MAX_SHARE,
		"Kite: the lift band must stay inside the slider at its extremes"
	)
	check(
		Kite.ClimbFtPerSecond >= 0
			and Kite.GustClimbFtPerSecond >= Kite.ClimbFtPerSecond
			and Kite.SinkFtPerSecond >= 0,
		"Kite: the climb, the gust's climb (at least the climb) and the sink must be 0 or more"
	)
	check(
		inputMax(INPUT_SLIDER) == Kite.Notches,
		"FairInputs needs a Slider row whose maxValue is Kite.Notches"
	)
	local columns: { [string]: boolean } = { [Balance.Index.FestivalColumn] = true }
	for _, column in Balance.Index.Columns do
		columns[column] = true
	end
	local firstLook = Content.KiteLooks[1]
	check(
		firstLook ~= nil and firstLook.column == Balance.Index.Columns[PLAIN_COLUMN],
		"KiteLooks' first row must be the plain look everyone has"
	)
	check(
		#Content.KiteLooks <= MAX_START_OPTION,
		"KiteLooks: Fair_Start's option carries a look index of 31 or less"
	)
	for _, look in Content.KiteLooks do
		local name = "KiteLooks " .. look.id
		check(columns[look.column] == true, name .. ": column must be an Index column")
		check(isColour(look.sailHex), name .. ": sailHex is not a colour")
		check(
			look.portrait ~= "" and look.displayName ~= "",
			name .. ": needs a portrait and words"
		)
	end
	check(
		type(Content.Text.MarkFeet) == "string",
		"Text.MarkFeet words the pull's and kite's bests"
	)
	return problems
end

return table.freeze(FairRules)
