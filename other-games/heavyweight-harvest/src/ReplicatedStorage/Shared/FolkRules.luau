--!strict
-- FolkRules: the fair's people on paper (architecture-v2-drop4-1 B2-B5, Scripts Detail). Pure:
-- every function takes its time, marks and rows as arguments; it reads no clock, touches no
-- Instance and keeps no state, so every client draws the same fair at the same server time. It
-- requires Balance, Content, SeasonCalendar and DayMath only. Its callers are FairFolk, GrowerBeds
-- and FolkTalk, and the playtester's Test 6 (legSpeeds, slack, growerLbs, configProblems).
--
-- Routes (B2). A Content.FolkRoutes row is a loop of steps over FolkMarks, anchored on the
-- weigh-off round (tau, round seconds from ContestStartsAt):
-- - The person stands at its anchor, the first step's mark, from anchorArrive (by default
--   Contest.RoundSeconds - Folk.GatherLeadSeconds) across the round boundary to anchorLeave (by
--   default Folk.GatherHoldSeconds); the last step comes back to that mark.
-- - In between it walks every leg at Folk.StrollStudsPerSecond and stands each pause for its
--   seconds (at most Folk.CorridorPauseSeconds). The slack left gives the lingers and tends their
--   time, by share. With no linger the walk slows, and with a negative slack it hurries, within
--   Folk.MinStrollStudsPerSecond .. MaxStrollStudsPerSecond; past those the route does not compile.
-- - A step on the same mark as the step before it is a stand there, not a leg.
-- - A walker faces its way, turning through corners over Folk.TurnReachStuds, and turns to a
--   stand's own yaw over the same reach as it arrives and leaves. A follower (the child) trails
--   behind on the same line and takes a stand's pairMark when the stand lasts long enough to walk
--   there and back.
-- Marks are plain data: a feet position and a yaw in radians (CFrame.Angles(0, yaw, 0); 0 faces -Z,
-- half a turn faces +Z).
--
-- Growers' giants (B3). growerLbs applies the players' own Prize rules (SeasonService's tend rule)
-- to a FairFolk row's schedule: the planting at openAt + plantDelaySeconds is tend-day 1; a UTC
-- day's first tend at one of its tendHours adds SeasonCalendar.dayGain(k); a later one, at least
-- Season.ExtraTendGapSeconds after the last and at most Season.TendsPerDay a day, adds
-- extraTendGain(k); a whole UTC day with no tend (a rest weekday) adds Season.NeglectLbsPerDay once
-- it has passed, never on the finale's day; tends close at finaleAt and the weight then holds.
--
-- Lines (B5). lineAllowed gates a Lines key by Content.FolkLineWhen: "seasonOpen", "beforeOpen",
-- "gather", "evening:<FairEvents id>", a Seasons dressing id ("halloween"), and since Drop 5
-- (rebase 185 B5) "fair" (the fair's games are open and not paused) and "game:<FairGames id>"
-- ("fair" holds and that game is enabled). lineContext takes the fair's state as its third
-- argument (FairLines; nil means nothing is open), so a closed fair keeps every game line unsaid.
-- A key with no entry is always allowed and an unknown condition never holds. nextLine draws a
-- pool in order, greeting first, skipping the keys already used and those not allowed now.
--
-- The rota (S1): round n's walking grower is Folk.GrowerRota[n % #rota + 1], with
-- n = floor((startsAt - Contest.OffsetSeconds) / Contest.RoundSeconds) (roundIndex).
-- configProblems lists every inconsistency in the people's rows; its callers check it at init.
-- Since Drop 5 (report 217 F1) it also checks each giant's story: a row with a bed names a Copy
-- line of Folk.SignStoryMaxChars characters or fewer, with no placeholder.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)

type FolkRoute = Content.FolkRoute
type FolkStep = Content.FolkStep
type FolkPerson = Content.FolkPerson
type Season = Content.Season

-- A FolkMark as plain data: where the feet stand and the yaw it faces, in radians.
export type Mark = { position: Vector3, yaw: number }

-- A stand on a compiled route: a pause, linger or tend, or the anchor across the round boundary
-- (its endsAt runs past roundSeconds into the next round).
export type Stand = {
	kind: string,
	stepIndex: number,
	startsAt: number,
	endsAt: number,
	at: number, -- studs along the loop
	position: Vector3,
	yaw: number,
	act: string?,
	pair: Mark?, -- where a follower stands meanwhile (the step's pairMark)
}

-- A walked leg. A walker on it faces heading, turning from startYaw over the first startReach studs
-- and into endYaw over the last endReach: a stand's own yaw where it starts or ends at a stand, or
-- the middle of the corner it shares with the leg before or after it (a there-and-back turns half
-- round each side of its corner).
export type Leg = {
	stepIndex: number, -- the step it walks to
	startsAt: number,
	endsAt: number,
	fromAt: number, -- studs along the loop at its start and its end
	toAt: number,
	heading: number,
	startYaw: number,
	startReach: number,
	endYaw: number,
	endReach: number,
}

-- One stretch of the round in time order: a leg or a stand.
export type Event = { startsAt: number, endsAt: number, leg: Leg?, stand: Stand? }

export type Timeline = {
	id: string,
	roundSeconds: number,
	anchorArrive: number,
	anchorLeave: number,
	speed: number, -- studs per second on every leg
	slack: number, -- at Folk.StrollStudsPerSecond: the time the lingers share (Test 6: >= 0)
	total: number, -- the loop's length in studs
	pauseSeconds: number,
	points: { Vector3 }, -- each step's feet point, the last back at the anchor
	along: { number }, -- studs along the loop at each step
	legs: { Leg },
	stands: { Stand }, -- in time order, the anchor's last
	events: { Event }, -- legs and stands in time order, anchorLeave to roundSeconds + anchorLeave
}

export type Pose = {
	position: Vector3, -- the feet
	yaw: number,
	moving: boolean,
	speed: number, -- studs per second, 0 while standing
	stepIndex: number,
	kind: string, -- "walk", or the stand's kind ("pause", "linger", "tend", "anchor")
	act: string?, -- the stand's act ("Watch", "Look", "Point", "Chat", "Tend")
}

-- A grower's giant at t (B3). nextTendAt is the next tend that will add weight (the planting before
-- it), 0 when none is left before the finale.
export type GrowerWeight = {
	lbs: number,
	tendDays: number,
	lastTendAt: number,
	nextTendAt: number,
	planted: boolean,
}

-- What a line's condition is checked against (lineContext builds it from a season time).
export type LineContext = {
	seasonOpen: boolean,
	beforeOpen: boolean,
	evening: string, -- the running FairEvents id, "" for none
	dressings: { [string]: boolean }, -- the Seasons dressing windows holding now
	gather: boolean, -- the people are gathered for the weigh-off
	fair: boolean, -- Drop 5: the fair's games are open (FairOpen) and not paused (FairPaused)
	games: { [string]: boolean }, -- Drop 5: the enabled FairGames ids, while fair holds
}

-- Drop 5 (rebase 185 B5): the fair's state a line context takes (ClientState.fairLines builds
-- it): fair as LineContext's, and games the FairGames ids it counts as on.
export type FairLines = { fair: boolean, games: { [string]: boolean } }

local Folk = Balance.Folk
local SeasonTuning = Balance.Season
local Contest = Balance.Contest
local States = SeasonCalendar.States

local SECONDS_PER_DAY = 86400 -- calendar facts, not tunables
local SECONDS_PER_HOUR = 3600
local HOURS_PER_DAY = 24
local DAYS_PER_WEEK = 7
local EPOCH_WEEKDAY = 4 -- UTC day 0 (1 Jan 1970) was a Thursday; weekday 0 is Sunday
local TURN = 2 * math.pi
local MIN_HEADING = 1e-3 -- a flat heading shorter than this has no direction (a there-and-back)
local CORNER_MIDDLE = 0.5 -- a walker faces halfway round a corner as it passes the corner's mark
local EVENING_PREFIX = "evening:"
local GAME_PREFIX = "game:" -- Drop 5
local WHEN_SEASON_OPEN = "seasonOpen"
local WHEN_BEFORE_OPEN = "beforeOpen"
local WHEN_GATHER = "gather"
local WHEN_FAIR = "fair" -- Drop 5
local PLACEHOLDER = "{" -- a folk line never carries a placeholder (no names, B5)

local KIND = table.freeze({
	Anchor = "anchor",
	Walk = "walk",
	Pause = "pause",
	Linger = "linger",
	Tend = "tend",
})

local FolkRules = {}

-- The step kinds of a FolkRoutes row.
FolkRules.Kinds = KIND

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- The yaw whose CFrame.Angles(0, yaw, 0) looks along direction.
local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

-- From a toward b by alpha (0..1) along the shorter turn.
local function turnToward(a: number, b: number, alpha: number): number
	local delta = (b - a + math.pi) % TURN - math.pi
	return a + delta * math.clamp(alpha, 0, 1)
end

local function isWhole(value: number): boolean
	return value == value and value % 1 == 0
end

-- Routes ----------------------------------------------------------------------------------------

-- What is wrong with one step of a route, or nil.
local function stepProblem(step: FolkStep, index: number, count: number): string?
	local kind = step.kind
	local ends = index == 1 or index == count
	if ends then
		return if kind == KIND.Anchor then nil else "must be an anchor step"
	elseif kind == KIND.Anchor then
		return "an anchor step only opens and closes a route"
	elseif kind == KIND.Pause then
		local seconds = step.seconds
		if seconds == nil or not (seconds > 0 and seconds <= Folk.CorridorPauseSeconds) then
			return "a pause needs seconds above 0 and at most Folk.CorridorPauseSeconds"
		end
	elseif kind == KIND.Linger or kind == KIND.Tend then
		local share = step.share
		if share == nil or not (share > 0) then
			return "a " .. kind .. " needs a share above 0"
		end
	elseif kind ~= KIND.Walk then
		return "unknown kind " .. tostring(kind)
	end
	return nil
end

local function pairOf(step: FolkStep, marks: { [string]: Mark }): Mark?
	local pairMark = step.pairMark
	return if pairMark then marks[pairMark] else nil
end

-- Compiles a FolkRoutes row against the marks (by MarkId) for rounds of roundSeconds: the timeline,
-- or nil and the problem.
function FolkRules.compileRoute(
	route: FolkRoute,
	marks: { [string]: Mark },
	roundSeconds: number
): (Timeline?, string?)
	local id = route.id
	local steps = route.steps
	local count = #steps
	if count < 2 then
		return nil, id .. ": needs an anchor step and a way back to it"
	end
	local first, last = steps[1], steps[count]
	if first.mark ~= last.mark then
		return nil, id .. ": must close on its first step's mark"
	end
	local arrive = route.anchorArrive or roundSeconds - Folk.GatherLeadSeconds
	local leave = route.anchorLeave or Folk.GatherHoldSeconds
	if not (leave >= 0 and leave < arrive and arrive <= roundSeconds) then
		return nil, id .. ": needs 0 <= anchorLeave < anchorArrive <= " .. tostring(roundSeconds)
	end

	local points: { Vector3 } = {}
	local along: { number } = {}
	local total, pauseSeconds, shares = 0, 0, 0
	for index, step in steps do
		local mark = marks[step.mark]
		if mark == nil then
			return nil, id .. ": mark " .. step.mark .. " is missing"
		end
		local problem = stepProblem(step, index, count)
		if problem then
			return nil, id .. " step " .. tostring(index) .. " (" .. step.mark .. "): " .. problem
		end
		local pairMark = step.pairMark
		if pairMark and marks[pairMark] == nil then
			return nil, id .. ": pairMark " .. pairMark .. " is missing"
		end
		if index > 1 then
			total += (mark.position - points[index - 1]).Magnitude
		end
		points[index] = mark.position
		along[index] = total
		if step.kind == KIND.Pause then
			pauseSeconds += step.seconds or 0
		elseif step.kind == KIND.Linger or step.kind == KIND.Tend then
			shares += step.share or 0
		end
	end

	local available = arrive - leave
	local slack = available - total / Folk.StrollStudsPerSecond - pauseSeconds
	local speed = Folk.StrollStudsPerSecond
	local lingerSeconds = 0
	if slack >= 0 and shares > 0 then
		lingerSeconds = slack
	elseif total > 0 then
		local walking = available - pauseSeconds
		speed = if walking > 0 then total / walking else math.huge
		if speed < Folk.MinStrollStudsPerSecond or speed > Folk.MaxStrollStudsPerSecond then
			return nil,
				string.format(
					"%s: %.1f studs and %.1f s of pauses need %.2f studs/s, outside %s..%s",
					id,
					total,
					pauseSeconds,
					speed,
					tostring(Folk.MinStrollStudsPerSecond),
					tostring(Folk.MaxStrollStudsPerSecond)
				)
		end
	elseif pauseSeconds > available then
		return nil, id .. ": its pauses outlast the time between anchorLeave and anchorArrive"
	end

	local anchorMark = marks[first.mark]
	local legs: { Leg } = {}
	local stands: { Stand } = {}
	local events: { Event } = {}
	local cursor = leave
	for index = 2, count do
		local step = steps[index]
		local length = along[index] - along[index - 1]
		if length > 0 then
			local seconds = length / speed
			local direction = flat(points[index] - points[index - 1])
			local leg: Leg = {
				stepIndex = index,
				startsAt = cursor,
				endsAt = cursor + seconds,
				fromAt = along[index - 1],
				toAt = along[index],
				heading = if direction.Magnitude >= MIN_HEADING
					then yawOf(direction)
					else anchorMark.yaw,
				startYaw = anchorMark.yaw,
				startReach = 0,
				endYaw = anchorMark.yaw,
				endReach = 0,
			}
			table.insert(legs, leg)
			table.insert(events, { startsAt = leg.startsAt, endsAt = leg.endsAt, leg = leg })
			cursor += seconds
		end
		local seconds: number? = nil
		if step.kind == KIND.Pause then
			seconds = step.seconds
		elseif step.kind == KIND.Linger or step.kind == KIND.Tend then
			seconds = lingerSeconds * (step.share or 0) / shares
		end
		if seconds and index < count then
			local mark = marks[step.mark]
			local stand: Stand = {
				kind = step.kind,
				stepIndex = index,
				startsAt = cursor,
				endsAt = cursor + seconds,
				at = along[index],
				position = points[index],
				yaw = mark.yaw,
				act = step.act,
				pair = pairOf(step, marks),
			}
			table.insert(stands, stand)
			table.insert(
				events,
				{ startsAt = stand.startsAt, endsAt = stand.endsAt, stand = stand }
			)
			cursor += seconds
		end
	end
	local anchor: Stand = {
		kind = KIND.Anchor,
		stepIndex = 1,
		startsAt = cursor,
		endsAt = roundSeconds + leave,
		at = total,
		position = anchorMark.position,
		yaw = anchorMark.yaw,
		act = first.act,
		pair = pairOf(first, marks),
	}
	table.insert(stands, anchor)
	table.insert(events, { startsAt = anchor.startsAt, endsAt = anchor.endsAt, stand = anchor })

	-- Each leg turns from what comes before it and into what comes after: a stand's yaw (the
	-- anchor's before the first leg), or the middle of the corner it shares with the next leg, over
	-- Folk.TurnReachStuds or half the shorter leg.
	local reach = Folk.TurnReachStuds
	for index, event in events do
		local leg = event.leg
		if leg then
			local half = (leg.toAt - leg.fromAt) / 2
			local before, after = events[index - 1], events[index + 1]
			local beforeLeg = if before then before.leg else nil
			local afterLeg = if after then after.leg else nil
			if beforeLeg then
				local beforeHalf = (beforeLeg.toAt - beforeLeg.fromAt) / 2
				leg.startReach = math.min(reach, half, beforeHalf)
				leg.startYaw = turnToward(beforeLeg.heading, leg.heading, CORNER_MIDDLE)
			else
				local stand = if before then before.stand else nil
				leg.startReach = math.min(reach, half)
				leg.startYaw = if stand then stand.yaw else anchorMark.yaw
			end
			if afterLeg then
				local afterHalf = (afterLeg.toAt - afterLeg.fromAt) / 2
				leg.endReach = math.min(reach, half, afterHalf)
				leg.endYaw = turnToward(leg.heading, afterLeg.heading, CORNER_MIDDLE)
			else
				local stand = if after then after.stand else nil
				leg.endReach = math.min(reach, half)
				leg.endYaw = if stand then stand.yaw else anchorMark.yaw
			end
		end
	end

	return {
		id = id,
		roundSeconds = roundSeconds,
		anchorArrive = arrive,
		anchorLeave = leave,
		speed = speed,
		slack = slack,
		total = total,
		pauseSeconds = pauseSeconds,
		points = points,
		along = along,
		legs = legs,
		stands = stands,
		events = events,
	},
		nil
end

-- The point at studs along the loop: wrapped round it, or held at its ends.
local function pointOn(timeline: Timeline, at: number, wrap: boolean): Vector3
	local points, along, total = timeline.points, timeline.along, timeline.total
	if total <= 0 then
		return points[1]
	end
	local s = if wrap then at % total else math.clamp(at, 0, total)
	for index = 2, #points do
		if s <= along[index] then
			local length = along[index] - along[index - 1]
			local share = if length > 0 then (s - along[index - 1]) / length else 0
			return points[index - 1]:Lerp(points[index], share)
		end
	end
	return points[#points]
end

-- The leg holding studs `at` along the loop (wrapped), or nil on a loop that never walks.
local function legOn(timeline: Timeline, at: number): Leg?
	local total = timeline.total
	local s = if total > 0 then at % total else 0
	for _, leg in timeline.legs do
		if s <= leg.toAt then
			return leg
		end
	end
	return timeline.legs[#timeline.legs]
end

-- Studs along the loop of a leg at time t.
local function legAt(leg: Leg, t: number): number
	local span = leg.endsAt - leg.startsAt
	local share = if span > 0 then math.clamp((t - leg.startsAt) / span, 0, 1) else 1
	return leg.fromAt + (leg.toAt - leg.fromAt) * share
end

-- A walker's yaw at studs `at` on a leg: its heading, turning out of its start and into its end.
local function walkYaw(leg: Leg, at: number): number
	local into, left = at - leg.fromAt, leg.toAt - at
	if into < leg.startReach then
		return turnToward(leg.startYaw, leg.heading, into / leg.startReach)
	elseif left < leg.endReach then
		return turnToward(leg.heading, leg.endYaw, 1 - left / leg.endReach)
	end
	return leg.heading
end

-- The event holding t (t in anchorLeave .. roundSeconds + anchorLeave): the last that starts by t.
local function eventAt(timeline: Timeline, t: number): Event
	local events = timeline.events
	local found = events[1]
	for _, event in events do
		if event.startsAt <= t then
			found = event
		else
			break
		end
	end
	return found
end

local function leaderPose(timeline: Timeline, event: Event, t: number): Pose
	local leg = event.leg
	if leg then
		local at = legAt(leg, t)
		return {
			position = pointOn(timeline, at, false),
			yaw = walkYaw(leg, at),
			moving = true,
			speed = timeline.speed,
			stepIndex = leg.stepIndex,
			kind = KIND.Walk,
			act = nil,
		}
	end
	local stand = event.stand :: Stand
	return {
		position = stand.position,
		yaw = stand.yaw,
		moving = false,
		speed = 0,
		stepIndex = stand.stepIndex,
		kind = stand.kind,
		act = stand.act,
	}
end

-- A follower behind studs: on the leader's line, or at the stand's pair mark when the stand lasts
-- long enough to walk there and back at the route's speed.
local function followerPose(timeline: Timeline, event: Event, t: number, behind: number): Pose
	local leg, stand = event.leg, event.stand
	local leaderAt = if leg then legAt(leg, t) elseif stand then stand.at else 0
	local trailAt = leaderAt - behind
	local trailPoint = pointOn(timeline, trailAt, true)
	local trailLeg = legOn(timeline, trailAt)
	local total = timeline.total
	local trailYaw = if trailLeg and total > 0
		then walkYaw(trailLeg, trailAt % total)
		elseif stand then stand.yaw
		else 0
	local stepIndex = if leg then leg.stepIndex elseif stand then stand.stepIndex else 1
	local pair = if stand then stand.pair else nil
	if stand and pair then
		local offset = pair.position - trailPoint
		local distance = offset.Magnitude
		local walk = distance / timeline.speed
		local into, left = t - stand.startsAt, stand.endsAt - t
		if into + left >= walk + walk then
			if into < walk or left < walk then
				local going = into < walk
				-- the share of the way from the trail point to the pair mark
				local share = if going then into / walk else left / walk
				local flatWay = flat(if going then offset else -offset)
				local heading = if flatWay.Magnitude >= MIN_HEADING
					then yawOf(flatWay)
					else pair.yaw
				-- it turns out of its line and into the pair mark's yaw, and back again
				local walked = (if going then share else 1 - share) * distance
				local turn = math.min(Folk.TurnReachStuds, distance / 2)
				local fromYaw, toYaw =
					if going then trailYaw else pair.yaw, if going then pair.yaw else trailYaw
				local yaw = heading
				if walked < turn then
					yaw = turnToward(fromYaw, heading, walked / turn)
				elseif distance - walked < turn then
					yaw = turnToward(heading, toYaw, 1 - (distance - walked) / turn)
				end
				return {
					position = trailPoint:Lerp(pair.position, share),
					yaw = yaw,
					moving = true,
					speed = timeline.speed,
					stepIndex = stepIndex,
					kind = KIND.Walk,
					act = nil,
				}
			end
			return {
				position = pair.position,
				yaw = pair.yaw,
				moving = false,
				speed = 0,
				stepIndex = stepIndex,
				kind = stand.kind,
				act = stand.act,
			}
		end
	end
	return {
		position = trailPoint,
		yaw = trailYaw,
		moving = leg ~= nil,
		speed = if leg then timeline.speed else 0,
		stepIndex = stepIndex,
		kind = if stand then stand.kind else KIND.Walk,
		act = if stand then stand.act else nil,
	}
end

-- Where a route's person is at round time tau (any number of seconds; it wraps into the round), and
-- with behindStuds (the child: Folk.GroupGapStuds) where its follower is.
function FolkRules.poseAt(timeline: Timeline, tau: number, behindStuds: number?): Pose
	local round = timeline.roundSeconds
	local t = tau % round
	if t < timeline.anchorLeave then
		t += round
	end
	local event = eventAt(timeline, t)
	local behind = behindStuds or 0
	if behind > 0 then
		return followerPose(timeline, event, t, behind)
	end
	return leaderPose(timeline, event, t)
end

-- Each walked leg's speed in studs per second (Test 6: within Folk.MinStrollStudsPerSecond ..
-- MaxStrollStudsPerSecond).
function FolkRules.legSpeeds(timeline: Timeline): { number }
	local speeds: { number } = {}
	for _, leg in timeline.legs do
		local span = leg.endsAt - leg.startsAt
		table.insert(speeds, if span > 0 then (leg.toAt - leg.fromAt) / span else 0)
	end
	return speeds
end

-- The time the lingers share at Folk.StrollStudsPerSecond (Test 6: 0 or more).
function FolkRules.slack(timeline: Timeline): number
	return timeline.slack
end

-- Growers' giants ---------------------------------------------------------------------------------

local function weekdayOf(day: number): number
	return (day + EPOCH_WEEKDAY) % DAYS_PER_WEEK
end

-- A FairFolk row's giant in season row season at t, by the players' own Prize rules (B3).
function FolkRules.growerLbs(person: FolkPerson, season: Season?, t: number): GrowerWeight
	local weight: GrowerWeight =
		{ lbs = 0, tendDays = 0, lastTendAt = 0, nextTendAt = 0, planted = false }
	if season == nil then
		return weight
	end
	local plantAt = season.openAt + person.plantDelaySeconds
	local finaleAt = season.finaleAt
	if plantAt >= finaleAt then
		return weight
	end
	if t < plantAt then
		weight.nextTendAt = plantAt
		return weight
	end
	local resting: { [number]: boolean } = {}
	for _, weekday in person.restWeekdays do
		resting[weekday] = true
	end
	local hours = table.clone(person.tendHours)
	table.sort(hours)
	local lbs = SeasonCalendar.dayGain(1)
	local tendDays, tendsToday, lastTendAt = 1, 1, plantAt
	local plantDay = DayMath.utcDay(plantAt)
	local finaleDay = DayMath.utcDay(finaleAt)
	local nextTendAt = 0
	for day = plantDay, finaleDay do
		local dayStart = day * SECONDS_PER_DAY
		if day > plantDay then
			tendsToday = 0
		end
		if not resting[weekdayOf(day)] then
			for _, hour in hours do
				local at = dayStart + hour * SECONDS_PER_HOUR
				if at > lastTendAt and at < finaleAt then
					local firstOfDay = tendsToday == 0
					local applies = firstOfDay
						or (
							tendsToday < SeasonTuning.TendsPerDay
							and at - lastTendAt >= SeasonTuning.ExtraTendGapSeconds
						)
					if applies and at > t then
						nextTendAt = at
						break
					elseif applies then
						if firstOfDay then
							tendDays += 1
							lbs += SeasonCalendar.dayGain(tendDays)
						else
							lbs += SeasonCalendar.extraTendGain(tendDays)
						end
						tendsToday += 1
						lastTendAt = at
					end
				end
			end
		end
		if nextTendAt > 0 then
			break
		end
		if
			day > plantDay
			and tendsToday == 0
			and day < finaleDay
			and dayStart + SECONDS_PER_DAY <= t
		then
			lbs += SeasonTuning.NeglectLbsPerDay
		end
	end
	return {
		lbs = lbs,
		tendDays = tendDays,
		lastTendAt = lastTendAt,
		nextTendAt = nextTendAt,
		planted = true,
	}
end

-- The rota (S1) ---------------------------------------------------------------------------------

-- The index of the weigh-off round that starts at startsAt.
function FolkRules.roundIndex(startsAt: number): number
	return math.floor((startsAt - Contest.OffsetSeconds) / Contest.RoundSeconds)
end

-- The FairFolk id of the grower who walks its trip in round roundIndex, or nil with no rota.
function FolkRules.rotaFor(roundIndex: number): string?
	local rota = Folk.GrowerRota
	if #rota == 0 then
		return nil
	end
	return rota[math.floor(roundIndex) % #rota + 1]
end

-- Lines -----------------------------------------------------------------------------------------

-- The line context at season time t; gathering says whether the people stand gathered now, and
-- fairLines (Drop 5) the fair's state: nil, or fair false, keeps every "fair" and "game:" line
-- unsaid, and a game counts only while its FairGames row is enabled.
function FolkRules.lineContext(t: number, gathering: boolean, fairLines: FairLines?): LineContext
	local row, state = SeasonCalendar.seasonAt(t)
	local event = Content.FairEvents[SeasonCalendar.fairEvent(row, t)]
	local dressings: { [string]: boolean } = {}
	if row then
		for windowId in row.dressing do
			if SeasonCalendar.dressingOn(row, windowId, t) then
				dressings[windowId] = true
			end
		end
	end
	local fairOpen = fairLines ~= nil and fairLines.fair == true
	local games: { [string]: boolean } = {}
	if fairLines ~= nil and fairOpen then
		for id, on in fairLines.games do
			local fairGame = Content.FairGameById[id]
			if on == true and fairGame ~= nil and fairGame.enabled then
				games[id] = true
			end
		end
	end
	return {
		seasonOpen = state == States.Open,
		beforeOpen = state == States.Before,
		evening = if event then event.id else "",
		dressings = dressings,
		gather = gathering,
		fair = fairOpen,
		games = games,
	}
end

local function conditionHolds(condition: string, context: LineContext): boolean
	if condition == WHEN_SEASON_OPEN then
		return context.seasonOpen
	elseif condition == WHEN_BEFORE_OPEN then
		return context.beforeOpen
	elseif condition == WHEN_GATHER then
		return context.gather
	elseif condition == WHEN_FAIR then
		return context.fair
	elseif string.sub(condition, 1, #GAME_PREFIX) == GAME_PREFIX then
		return context.fair and context.games[string.sub(condition, #GAME_PREFIX + 1)] == true
	elseif string.sub(condition, 1, #EVENING_PREFIX) == EVENING_PREFIX then
		local evening = string.sub(condition, #EVENING_PREFIX + 1)
		return context.evening ~= "" and context.evening == evening
	end
	return context.dressings[condition] == true
end

-- Whether a Lines key may be said in this context (Content.FolkLineWhen; no entry: always).
function FolkRules.lineAllowed(key: string, context: LineContext): boolean
	local condition = Content.FolkLineWhen[key]
	return condition == nil or conditionHolds(condition, context)
end

-- A person's next line: the first key of its pool, in order, not used yet and allowed now; nil when
-- none is (the person then only gestures).
function FolkRules.nextLine(
	pool: { string },
	used: { [string]: boolean },
	context: LineContext
): string?
	for _, key in pool do
		if not used[key] and FolkRules.lineAllowed(key, context) then
			return key
		end
	end
	return nil
end

-- The config check ------------------------------------------------------------------------------

local function isColour(hex: string): boolean
	return (pcall(Color3.fromHex, hex))
end

-- Whether condition names something a line can be gated on.
local function knownCondition(condition: string): boolean
	if
		condition == WHEN_SEASON_OPEN
		or condition == WHEN_BEFORE_OPEN
		or condition == WHEN_GATHER
		or condition == WHEN_FAIR
	then
		return true
	elseif string.sub(condition, 1, #GAME_PREFIX) == GAME_PREFIX then
		return Content.FairGameById[string.sub(condition, #GAME_PREFIX + 1)] ~= nil
	elseif string.sub(condition, 1, #EVENING_PREFIX) == EVENING_PREFIX then
		return Content.FairEventById[string.sub(condition, #EVENING_PREFIX + 1)] ~= nil
	end
	for _, row in Content.Seasons do
		if row.dressing[condition] ~= nil then
			return true
		end
	end
	return false
end

-- Every inconsistency in the people's tunables and rows, one line each; empty when they agree.
function FolkRules.configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	local talk = Balance.FolkTalk

	check(
		Folk.NearStuds > 0 and Folk.NearStuds < Folk.FarStuds,
		"Folk: needs 0 < NearStuds < FarStuds"
	)
	check(
		Folk.MinStrollStudsPerSecond > 0
			and Folk.MinStrollStudsPerSecond <= Folk.StrollStudsPerSecond
			and Folk.StrollStudsPerSecond <= Folk.MaxStrollStudsPerSecond,
		"Folk: needs 0 < MinStrollStudsPerSecond <= StrollStudsPerSecond <= MaxStrollStudsPerSecond"
	)
	check(
		Folk.GatherLeadSeconds > 0
			and Folk.GatherHoldSeconds >= 0
			and Folk.GatherHoldSeconds < Contest.RoundSeconds - Folk.GatherLeadSeconds,
		"Folk: GatherHoldSeconds must come before Contest.RoundSeconds - GatherLeadSeconds"
	)
	check(
		Folk.CorridorPauseSeconds > 0 and Folk.TurnReachStuds >= 0 and Folk.GroupGapStuds >= 0,
		"Folk: CorridorPauseSeconds above 0, TurnReachStuds and GroupGapStuds 0 or more"
	)
	check(
		isWhole(talk.LineMaxChars)
			and talk.LineMaxChars >= 1
			and talk.LineMinSeconds > 0
			and talk.LineMinSeconds <= talk.LineMaxSeconds,
		"FolkTalk: needs a whole LineMaxChars and 0 < LineMinSeconds <= LineMaxSeconds"
	)
	check(
		isWhole(Folk.SignStoryMaxChars) and Folk.SignStoryMaxChars >= 1,
		"Folk.SignStoryMaxChars must be whole and at least 1"
	)

	local function checkLine(owner: string, key: string?)
		if key == nil then
			return
		end
		local text = Content.Lines[key]
		check(text ~= nil, owner .. ": " .. key .. " is not a Lines key")
		if text then
			local length = utf8.len(text) or #text
			check(
				length <= talk.LineMaxChars,
				owner
					.. ": "
					.. key
					.. " has "
					.. tostring(length)
					.. " characters, over FolkTalk.LineMaxChars"
			)
			check(
				string.find(text, PLACEHOLDER, 1, true) == nil,
				owner .. ": " .. key .. " carries a placeholder"
			)
		end
	end

	local beds: { [number]: string } = {}
	for _, person in Content.FairFolk do
		local name = "FairFolk " .. person.id
		local sources = (if person.growerIndex > 0 then 1 else 0)
			+ (if person.hubHome ~= nil then 1 else 0)
			+ (if person.template ~= nil then 1 else 0)
		check(sources <= 1, name .. ": takes at most one of growerIndex, hubHome and template")
		check(
			isWhole(person.growerIndex)
				and person.growerIndex >= 0
				and person.growerIndex <= #Content.FairGrowers,
			name .. ": growerIndex must be 0 or a FairGrowers index"
		)
		for _, field in { person.route, person.away, person.rota } do
			check(
				field == nil or field == "" or Content.FolkRouteById[field] ~= nil,
				name .. ": " .. tostring(field) .. " is not a FolkRoutes id"
			)
		end
		local follows = person.follows
		check(
			follows == nil or (follows ~= person.id and Content.FairFolkById[follows] ~= nil),
			name .. ": follows must name another FairFolk id"
		)
		check(
			isWhole(person.bed) and person.bed >= 0 and person.bed <= Balance.Garden.PatchCount,
			name .. ": bed must be 0 or a PrizeBed index"
		)
		if person.bed > 0 then
			check(beds[person.bed] == nil, name .. ": bed " .. tostring(person.bed) .. " is taken")
			beds[person.bed] = person.id
			-- Drop 5 (report 217 F1): the giant's sign tells its grower's routine, one Copy line
			local story = person.story
			local text = if story then Content.Copy[story] else nil
			check(text ~= nil, name .. ": a row with a bed needs a story that is a Copy key")
			if text then
				local length = utf8.len(text) or #text
				check(
					length >= 1 and length <= Folk.SignStoryMaxChars,
					name
						.. ": story "
						.. tostring(story)
						.. " has "
						.. tostring(length)
						.. " characters, outside 1..Folk.SignStoryMaxChars"
				)
				check(
					string.find(text, PLACEHOLDER, 1, true) == nil,
					name .. ": story " .. tostring(story) .. " carries a placeholder"
				)
			end
		end
		check(
			isWhole(person.plantDelaySeconds) and person.plantDelaySeconds >= 0,
			name .. ": plantDelaySeconds must be whole and 0 or more"
		)
		for _, hour in person.tendHours do
			check(
				isWhole(hour) and hour >= 0 and hour < HOURS_PER_DAY,
				name .. ": tendHours must be whole UTC hours"
			)
		end
		for _, weekday in person.restWeekdays do
			check(
				isWhole(weekday) and weekday >= 0 and weekday < DAYS_PER_WEEK,
				name .. ": restWeekdays must be 0 (Sunday) .. 6"
			)
		end
		local role = person.role
		check(
			role == nil or Content.Copy[role] ~= nil,
			name .. ": role " .. tostring(role) .. " is not a Copy key"
		)
		check(
			role == nil or person.name ~= nil or person.growerIndex > 0,
			name .. ": a role badge needs a name"
		)
		local face = person.face
		local faceFound = face == nil
		for _, row in Content.LanternFaces do
			if row.id == face then
				faceFound = true
			end
		end
		check(faceFound, name .. ": face is not a LanternFaces id")
		local shirt = person.shirtHex
		check(shirt == nil or isColour(shirt), name .. ": shirtHex is not a colour")
		for _, key in person.lines do
			checkLine(name, key)
		end
		checkLine(name, person.bestLine)
		checkLine(name, person.beatenLine)
	end

	for _, route in Content.FolkRoutes do
		local name = "FolkRoutes " .. route.id
		local count = #route.steps
		check(count >= 2, name .. ": needs an anchor step and a way back to it")
		check(
			count < 2 or route.steps[1].mark == route.steps[count].mark,
			name .. ": must close on its first step's mark"
		)
		for index, step in route.steps do
			local problem = stepProblem(step, index, count)
			check(
				problem == nil,
				name
					.. " step "
					.. tostring(index)
					.. " ("
					.. step.mark
					.. "): "
					.. tostring(problem)
			)
		end
	end

	for key, condition in Content.FolkLineWhen do
		check(Content.Lines[key] ~= nil, "FolkLineWhen: " .. key .. " is not a Lines key")
		check(
			knownCondition(condition),
			"FolkLineWhen " .. key .. ": unknown condition " .. condition
		)
	end

	for _, id in Folk.GrowerRota do
		local person = Content.FairFolkById[id]
		check(
			person ~= nil and person.rota ~= nil,
			"Folk.GrowerRota: " .. id .. " is not a FairFolk row with a rota route"
		)
	end
	return problems
end

return table.freeze(FolkRules)
