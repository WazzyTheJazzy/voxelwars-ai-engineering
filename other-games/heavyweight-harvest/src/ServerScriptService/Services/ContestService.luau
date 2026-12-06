--!strict
-- ContestService: the fair's weigh-off (architecture-v2-drop2 B3, B4, B6). Rounds of
-- Contest.RoundSeconds on server time from Contest.OffsetSeconds (ContestRound.bounds), the same on
-- every server. Entries come only from committed harvests: GardenService.onHarvest calls enter through
-- the harvest hook registered at init, with the server's weight. The standings sort by lbs, then by
-- seq, so the earlier weigh keeps the higher place and a player must beat a grower, not tie one. The
-- fair's growers (Content.FairGrowers) are seeded at every round's open with seq 1..n; players take
-- seq from a server counter above them, one entry each per round (a heavier weigh raises it). At each
-- boundary with a player entry still here comes the ceremony: ContestCeremony to every client, the
-- podium frozen on the closed round for Contest.CeremonySeconds, the display's weigh-off line
-- (StageService; a weigh still on the scale keeps its own line), and one grant per entrant
-- (ContestRound.prizeFor; one PlayerData.update with the coins and the contest block, once per
-- weigh-off per profile through contest.lastRound). Growers are never granted anything. From Drop
-- 5.1 (P1, report 217; report 239 section 4.3), while Balance.Fair.Drop51Open the seeded growers
-- count too, so every boundary has its ceremony and the growers bow; ContestCeremony's b (the
-- player entrants) is then 0 when no player entered, and the grants stay player entrants' only.
--
-- Attributes (Content.Attributes; this module is their one writer, each written on change only):
-- ReplicatedStorage ContestStartsAt, ContestEndsAt, ContestEntrants, ContestCeremonyUntil (0 = none),
-- PodiumRoundEndsAt and Podium<1-3><Lbs|CropIndex|MutationIndex|UserId|Grower>; each player's
-- ContestEntryLbs and ContestPlace (session only, 0 = no entry). Ui_Notify (no new remote): a boundary
-- sends ContestCeremony to every client, then to each entrant [ContestFirstEntry] and ContestResult
-- once its grant commits; GardenService sends ContestEntry in the harvest group.
--
-- closeRound, grant, enter and advance never yield: PlayerData.update and GardenService.publish do
-- not, and Analytics runs in its own thread. There is no remote handler: a client reaches this module
-- only through a validated Garden_Harvest, and nothing a client sends is a weight, a place, a round or
-- a name. Studio only: the ServerStorage attribute DevContestRoundSeconds (whole, 30-3600, read at
-- init) replaces the round length for drills, and dev("State") answers DevHooks Contest.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ContestRound = require(ReplicatedStorage.Shared.ContestRound)
local Analytics = require(script.Parent.Analytics)
local GardenService = require(script.Parent.GardenService)
local PlayerData = require(script.Parent.PlayerData)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile

-- One entry of a round's standings.
type Entry = {
	player: Player?, -- nil for a fair grower
	userId: number, -- GROWER_USER_ID for a grower
	grower: number, -- the grower's Content.FairGrowers index; NO_GROWER for a player
	lbs: number,
	cropIndex: number,
	mutationIndex: number, -- NO_INDEX = none
	seq: number, -- growers 1..n at each open; players from the server counter, above them
}

-- An entrant at a boundary: a player still here, with the rank of the final standings.
type Result = { player: Player, rank: number, entry: Entry }

-- A ceremony's frozen podium: the closed round's end and its final top three.
type Frozen = { endsAt: number, top: { Entry } }

local Tuning = Balance.Contest
local Attr = Content.Attributes

local PODIUM_PLACES = 3 -- the podium's places; every other rank is a thank-you
local THANKS_PLACE = 0
local GROWER_USER_ID = 0 -- a grower's entry has no player
local NO_GROWER = 0
local NO_INDEX = 0 -- no mutation (Ui_Notify, the Podium attributes)
local DEV_ROUND_SECONDS_ATTRIBUTE = "DevContestRoundSeconds" -- Studio only, set in Edit
local DEV_ROUND_MIN_SECONDS = 30
local DEV_ROUND_MAX_SECONDS = 3600
local DEV_STATE_OP = "State"
-- The Content.Messages ids this service sends.
local MESSAGE = table.freeze({
	ContestCeremony = "ContestCeremony",
	ContestFirstEntry = "ContestFirstEntry",
	ContestResult = "ContestResult",
})
-- The economy events this service logs (Analytics): a SKU per place and one for a thank-you.
local ECONOMY = table.freeze({
	PlaceSkus = { "WeighOff_1st", "WeighOff_2nd", "WeighOff_3rd" },
	ThanksSku = "WeighOff_Thanks",
	Source = Enum.AnalyticsEconomyFlowType.Source,
	Gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay,
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ContestService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local ContestService = {}

local _initialized = false
local _length = 0 -- this server's round length: Contest.RoundSeconds, or the Studio dev length
local _startsAt = 0
local _endsAt = 0 -- the open round's end; it only ever moves forward
local _entries: { Entry } = {} -- the open round's standings, kept sorted
local _byPlayer: { [Player]: Entry } = {} -- the open round's player entries
local _seq = 0 -- the server counter players' entries take their seq from
local _ceremonyUntil = 0 -- the running ceremony's end (os.time()'s clock, ms); 0 = none
local _frozen: Frozen? = nil -- the closed round's podium while its ceremony runs
local _checkAccumulator = 0

-- Helpers ----------------------------------------------------------------------------------------

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function isWholePositive(value: number): boolean
	return value == value and value % 1 == 0 and value > 0
end

-- The standings order: lbs descending, then seq ascending (the earlier weigh keeps the higher place).
local function before(a: Entry, b: Entry): boolean
	if a.lbs ~= b.lbs then
		return a.lbs > b.lbs
	end
	return a.seq < b.seq
end

-- Standings -------------------------------------------------------------------------------------

-- The shown top three of a sorted list on ReplicatedStorage, then the round they belong to.
local function publishPodium(list: { Entry }, roundEndsAt: number)
	for place = 1, PODIUM_PLACES do
		local entry = list[place]
		local prefix = Attr.PodiumPrefix .. place
		setAttr(ReplicatedStorage, prefix .. Attr.Lbs, if entry then entry.lbs else 0)
		setAttr(
			ReplicatedStorage,
			prefix .. Attr.CropIndex,
			if entry then entry.cropIndex else NO_INDEX
		)
		setAttr(
			ReplicatedStorage,
			prefix .. Attr.MutationIndex,
			if entry then entry.mutationIndex else NO_INDEX
		)
		setAttr(
			ReplicatedStorage,
			prefix .. Attr.UserId,
			if entry then entry.userId else GROWER_USER_ID
		)
		setAttr(ReplicatedStorage, prefix .. Attr.Grower, if entry then entry.grower else NO_GROWER)
	end
	setAttr(ReplicatedStorage, Attr.PodiumRoundEndsAt, roundEndsAt)
end

-- The open round's standings: re-sorted, each entrant's ContestPlace (its rank) and ContestEntryLbs,
-- ContestEntrants, and the podium, unless a ceremony holds it on the closed round.
local function publishStandings()
	table.sort(_entries, before)
	local entrants = 0
	for rank, entry in _entries do
		local player = entry.player
		if player then
			entrants += 1
			setAttr(player, Attr.ContestPlace, rank)
			setAttr(player, Attr.ContestEntryLbs, entry.lbs)
		end
	end
	setAttr(ReplicatedStorage, Attr.ContestEntrants, entrants)
	if _frozen == nil then
		publishPodium(_entries, _endsAt)
	end
end

-- The round that holds now opens: its bounds, the fair's growers seeded in Content.FairGrowers order
-- (seq 1..n), no player entry, and every player's session attributes back to 0. The caller publishes
-- the podium (a ceremony keeps it on the closed round).
local function openRound(now: number)
	_startsAt, _endsAt = ContestRound.bounds(now, _length, Tuning.OffsetSeconds)
	table.clear(_entries)
	table.clear(_byPlayer)
	for index, grower in Content.FairGrowers do
		table.insert(_entries, {
			userId = GROWER_USER_ID,
			grower = index,
			lbs = grower.lbs,
			cropIndex = Content.CropIndex[grower.cropId],
			mutationIndex = NO_INDEX,
			seq = index,
		})
	end
	table.sort(_entries, before)
	for _, player in Players:GetPlayers() do
		setAttr(player, Attr.ContestEntryLbs, 0)
		setAttr(player, Attr.ContestPlace, 0)
	end
	setAttr(ReplicatedStorage, Attr.ContestStartsAt, _startsAt)
	setAttr(ReplicatedStorage, Attr.ContestEndsAt, _endsAt)
	setAttr(ReplicatedStorage, Attr.ContestEntrants, 0)
end

-- The ceremony ----------------------------------------------------------------------------------

-- One entrant's result (B3.5): place 1..3 by rank, else a thank-you. One update lands the coins, the
-- count and lastRound together; a profile this weigh-off already paid (lastRound) or a session that
-- cannot write gets nothing and hears nothing. Then the result rows, then publish (coins, the counts,
-- the gate rail): the rows reach the client before the coins they announce, so ContestCard can hold
-- the purse from the result's arrival (A6), as Drop 1's harvest sends its group before publish. Then
-- the analytics. Never yields.
local function grant(player: Player, endsAt: number, rank: number, entry: Entry)
	local place = if rank <= PODIUM_PLACES then rank else THANKS_PLACE
	local coins = ContestRound.prizeFor(place, entry.lbs)
	local applied, firstEver, ending = false, false, 0
	local ok = PlayerData.update(player, function(draft: Profile)
		applied, firstEver, ending = false, false, 0
		local contest = draft.contest
		if contest.lastRound >= endsAt then
			return -- this weigh-off was granted already: idempotent
		end
		firstEver = contest.entered == 0
		contest.lastRound = endsAt
		contest.entered += 1
		if place == 1 then
			contest.firsts += 1
		elseif place == 2 then
			contest.seconds += 1
		elseif place == 3 then
			contest.thirds += 1
		end
		draft.coins += coins
		ending = draft.coins
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	if firstEver then
		GardenService.notify(player, MESSAGE.ContestFirstEntry)
	end
	GardenService.notify(player, MESSAGE.ContestResult, place, coins, entry.lbs, entry.cropIndex)
	GardenService.publish(player)
	Analytics.coins(
		player,
		ECONOMY.Source,
		coins,
		ending,
		ECONOMY.Gameplay,
		ECONOMY.PlaceSkus[place] or ECONOMY.ThanksSku
	)
	Analytics.custom(player, Analytics.Custom.WeighOffEntered)
	if place ~= THANKS_PLACE then
		Analytics.custom(player, Analytics.Custom.WeighOffPlace, place)
	end
	if firstEver then
		Analytics.custom(player, Analytics.Custom.FirstWeighOff)
	end
end

-- CeremonySeconds after a close: the ceremony ends and the podium shows the open round.
local function endCeremony(token: number)
	if _ceremonyUntil ~= token then
		return -- a later ceremony owns the podium now
	end
	_ceremonyUntil = 0
	_frozen = nil
	setAttr(ReplicatedStorage, Attr.ContestCeremonyUntil, 0)
	publishStandings()
end

-- The boundary (B3.4): the final standings, then the next round opens at once. With no player entry
-- still here it is a quiet reset, unless Drop 5.1 is open and the standings hold any entry (P1: the
-- growers bow at every weigh-off). Otherwise the ceremony: the podium frozen on the final top three,
-- ContestCeremony to every client, the display's weigh-off line, the podium's switch to the open
-- round after CeremonySeconds, then one grant per entrant in rank order. The switch is scheduled
-- before the grants and each grant runs in its own pcall, so one entrant's error never costs the
-- others their grant and never leaves the podium frozen. byHarvest: a harvest's enter closed the
-- round; that harvest's own weigh (StageService.startShow runs just before the hook) came after the
-- boundary, so it keeps the display, as any weigh during the weigh-off line replaces it (B2). Never
-- yields.
local function closeRound(now: number, byHarvest: boolean)
	table.sort(_entries, before)
	local final = table.clone(_entries)
	local closedEndsAt = _endsAt
	openRound(now)
	local entrants: { Result } = {}
	for rank, entry in final do
		local player = entry.player
		if player and player.Parent == Players then
			table.insert(entrants, { player = player, rank = rank, entry = entry })
		end
	end
	if #entrants == 0 and not (Balance.Fair.Drop51Open and #final > 0) then
		if _frozen == nil then
			publishPodium(_entries, _endsAt)
		end
		return
	end
	local top: { Entry } = {}
	for place = 1, math.min(PODIUM_PLACES, #final) do
		table.insert(top, final[place])
	end
	_ceremonyUntil = DateTime.now().UnixTimestampMillis / 1000 + Tuning.CeremonySeconds
	_frozen = { endsAt = closedEndsAt, top = top }
	setAttr(ReplicatedStorage, Attr.ContestCeremonyUntil, _ceremonyUntil)
	publishPodium(final, closedEndsAt)
	Remotes.Ui_Notify:FireAllClients(
		Content.MessageIndex[MESSAGE.ContestCeremony],
		closedEndsAt,
		#entrants
	)
	if not byHarvest then
		StageService.showWeighOff(Tuning.CeremonySeconds)
	end
	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
	for _, result in entrants do
		local granted, err = pcall(grant, result.player, closedEndsAt, result.rank, result.entry)
		if not granted then
			warn(
				"ContestService: the weigh-off grant failed for "
					.. result.player.Name
					.. ": "
					.. tostring(err)
			)
		end
	end
end

-- The boundary check (the Heartbeat accumulator, and enter with byHarvest true): once now reaches the
-- open round's end, the round closes and the round that holds now opens, so an entry never lands in a
-- closed round. A long stall closes once (the skipped rounds had no entries); a clock that steps back
-- moves nothing.
local function advance(now: number, byHarvest: boolean)
	if now >= _endsAt then
		closeRound(now, byHarvest)
	end
end

local function onHeartbeat(dt: number)
	_checkAccumulator += dt
	if _checkAccumulator < Tuning.CheckSeconds then
		return
	end
	_checkAccumulator = 0
	advance(os.time(), false)
end

-- The API -----------------------------------------------------------------------------------------

-- The harvest hook (GardenService.onHarvest, after its update commits; lbs is the server's weight of
-- the settled pumpkin): the player's first entry this round, or a heavier one, takes a new seq and
-- returns its rank; a lighter or equal weigh changes nothing and returns nil. Never yields.
function ContestService.enter(
	player: Player,
	lbs: number,
	cropIndex: number,
	mutationIndex: number
): number?
	if not _initialized or player.Parent ~= Players or not (lbs > 0) then
		return nil
	end
	advance(os.time(), true)
	local current = _byPlayer[player]
	if current and lbs <= current.lbs then
		return nil
	end
	_seq += 1
	local entry: Entry
	if current then
		entry = current
		entry.lbs = lbs
		entry.cropIndex = cropIndex
		entry.mutationIndex = mutationIndex
		entry.seq = _seq
	else
		entry = {
			player = player,
			userId = player.UserId,
			grower = NO_GROWER,
			lbs = lbs,
			cropIndex = cropIndex,
			mutationIndex = mutationIndex,
			seq = _seq,
		}
		_byPlayer[player] = entry
		table.insert(_entries, entry)
	end
	publishStandings()
	return table.find(_entries, entry)
end

-- Join (Main, after ShopService.onJoin): the player's session attributes from the open round, 0 and 0
-- without an entry (a harvest that landed while the join ran keeps its own).
function ContestService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local entry = _byPlayer[player]
	setAttr(player, Attr.ContestEntryLbs, if entry then entry.lbs else 0)
	setAttr(player, Attr.ContestPlace, if entry then table.find(_entries, entry) or 0 else 0)
end

-- Leave (Main, after RateLimiter.clear and before GardenService frees the patch): the player's entry
-- leaves the round and everyone re-ranks. A running ceremony's frozen podium keeps its final standings.
function ContestService.clear(player: Player)
	local entry = _byPlayer[player]
	_byPlayer[player] = nil
	setAttr(player, Attr.ContestEntryLbs, 0)
	setAttr(player, Attr.ContestPlace, 0)
	if entry == nil then
		return
	end
	local at = table.find(_entries, entry)
	if at then
		table.remove(_entries, at)
	end
	publishStandings()
end

-- Studio --------------------------------------------------------------------------------------

local function devRows(list: { Entry }): { any }
	local rows = {}
	for rank, entry in list do
		table.insert(rows, {
			rank = rank,
			userId = entry.userId,
			grower = entry.grower,
			lbs = entry.lbs,
			cropIndex = entry.cropIndex,
			mutationIndex = entry.mutationIndex,
			seq = entry.seq,
		})
	end
	return rows
end

-- Studio only; only Main's DevHooks (op Contest) reaches it. State: the round, the open round's
-- standings, the ceremony and its frozen podium, as JSON.
function ContestService.dev(op: string): string
	if not RunService:IsStudio() then
		error("ContestService.dev is Studio only")
	end
	if op ~= DEV_STATE_OP then
		return "unknown op"
	end
	local frozen = _frozen
	return HttpService:JSONEncode({
		now = os.time(),
		length = _length,
		startsAt = _startsAt,
		endsAt = _endsAt,
		ceremonyUntil = _ceremonyUntil,
		entries = devRows(_entries),
		frozen = if frozen then { endsAt = frozen.endsAt, top = devRows(frozen.top) } else nil,
	})
end

-- Init -------------------------------------------------------------------------------------------

-- This server's round length: Contest.RoundSeconds. In Studio only, a whole DevContestRoundSeconds
-- in 30-3600 on ServerStorage replaces it (any other value is ignored with a warning); a live server
-- never reads the attribute.
local function roundLength(): number
	if RunService:IsStudio() then
		local value = ServerStorage:GetAttribute(DEV_ROUND_SECONDS_ATTRIBUTE)
		if value ~= nil then
			if
				type(value) == "number"
				and value % 1 == 0
				and value >= DEV_ROUND_MIN_SECONDS
				and value <= DEV_ROUND_MAX_SECONDS
			then
				return value
			end
			warn(
				string.format(
					"ContestService: %s %s is not a whole number in %d-%d; ignored",
					DEV_ROUND_SECONDS_ATTRIBUTE,
					tostring(value),
					DEV_ROUND_MIN_SECONDS,
					DEV_ROUND_MAX_SECONDS
				)
			)
		end
	end
	return Tuning.RoundSeconds
end

-- The boot asserts (B3.1). The cart check reads Balance itself, so a Studio dev length never trips it.
local function checkConfig()
	local window = Balance.Shop.WindowSeconds
	assert(
		isWholePositive(Tuning.RoundSeconds)
			and Tuning.OffsetSeconds % 1 == 0
			and Tuning.OffsetSeconds >= 0,
		"ContestService: Contest.RoundSeconds and OffsetSeconds must be whole (a round above 0)"
	)
	assert(
		Tuning.RoundSeconds % window == 0 and Tuning.OffsetSeconds % window == window / 2,
		"ContestService: a weigh-off must land halfway between two cart arrivals (Shop.WindowSeconds)"
	)
	assert(
		Tuning.CheckSeconds > 0 and Tuning.CeremonySeconds > 0 and Tuning.CeremonySeconds < _length,
		"ContestService: Contest.CheckSeconds and CeremonySeconds need a ceremony shorter than a round"
	)
	assert(#Tuning.LanternAtShare > 0, "ContestService: Contest.LanternAtShare is empty")
	local previousShare = -1
	for _, share in Tuning.LanternAtShare do
		assert(
			share > previousShare and share >= 0 and share < 1,
			"ContestService: Contest.LanternAtShare must ascend within [0, 1)"
		)
		previousShare = share
	end
	assert(
		#Tuning.PrizeDivisors == PODIUM_PLACES and #Tuning.PlaceMinCoins == PODIUM_PLACES,
		"ContestService: Contest needs one PrizeDivisors and one PlaceMinCoins row per place"
	)
	-- Ordered prizes: for equal or lower weights, 1st >= 2nd >= 3rd >= a thank-you.
	local previousMin = math.huge
	local previousDivisor = 1
	for place = 1, PODIUM_PLACES do
		local divisor = Tuning.PrizeDivisors[place]
		local minimum = Tuning.PlaceMinCoins[place]
		assert(
			isWholePositive(divisor)
				and isWholePositive(minimum)
				and divisor >= previousDivisor
				and minimum < previousMin,
			"ContestService: Contest place "
				.. place
				.. " needs whole prize rows above 0, divisors ascending and minimums descending"
		)
		previousDivisor = divisor
		previousMin = minimum
	end
	assert(
		isWholePositive(Tuning.ThanksDivisor)
			and isWholePositive(Tuning.ThanksMinCoins)
			and Tuning.ThanksDivisor >= previousDivisor
			and Tuning.ThanksMinCoins < previousMin,
		"ContestService: a thank-you must pay less than 3rd (Contest.ThanksDivisor, ThanksMinCoins)"
	)
	assert(
		#Content.FairGrowers >= PODIUM_PLACES,
		"ContestService: Content.FairGrowers needs a grower per podium place"
	)
	local grownLbs: { [number]: boolean } = {}
	for _, grower in Content.FairGrowers do
		assert(
			Content.CropById[grower.cropId] ~= nil
				and isWholePositive(grower.lbs)
				and not grownLbs[grower.lbs],
			"ContestService: fair grower "
				.. grower.id
				.. " needs a crop and distinct whole lbs above 0"
		)
		grownLbs[grower.lbs] = true
	end
	local places: { [number]: boolean } = {}
	for _, ribbon in Content.ContestRibbons do
		places[ribbon.place] = true
	end
	for place = THANKS_PLACE, PODIUM_PLACES do
		assert(
			places[place],
			"ContestService: Content.ContestRibbons has no row for place " .. place
		)
	end
	-- The podium's re-fill (three hops from RehopAtSeconds) ends before lantern 1 lights.
	assert(
		Tuning.CeremonySeconds
				+ Tuning.RehopAtSeconds
				+ (PODIUM_PLACES - 1) * Tuning.RehopGapSeconds
			< Tuning.LanternOneDelaySeconds + 1,
		"ContestService: the podium's re-fill must end before lantern 1 lights"
	)
	for _, messageId in MESSAGE do
		assert(
			Content.MessageIndex[messageId] ~= nil,
			"ContestService: Content.Messages has no " .. messageId
		)
	end
end

-- Checks the config, registers the harvest hook with GardenService, opens the round that holds now
-- (the growers fill the podium) and starts the boundary check. Main runs it last, after
-- MonetizationService.init and before PlayerAdded connects.
function ContestService.init()
	if _initialized then
		return
	end
	_initialized = true
	_length = roundLength()
	checkConfig()
	_seq = #Content.FairGrowers
	GardenService.setHarvestHook(ContestService.enter)
	openRound(os.time())
	publishPodium(_entries, _endsAt)
	setAttr(ReplicatedStorage, Attr.ContestCeremonyUntil, 0)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(ContestService)
