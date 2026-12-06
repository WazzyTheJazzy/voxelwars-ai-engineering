--!strict
-- CatRules: Marmalade's rounds on paper (Drop 4.1.4 "Marmalade's rounds": experience report 206's
-- LUAU-SCRIPTER CONTRACT, art/board-cat/marks.json; GM decisions 55 and 59). Pure: every function
-- takes its time, marks and rows as arguments; it reads no clock, touches no Instance and keeps no
-- state, so every client draws the same cat at the same server time. It requires Balance and
-- Content only. Its callers are Client.StallCat (the cat, Pip's beat) and Client.FairLife
-- (rotation, Pip's stroke).
-- - The clock: t is the server's (workspace:GetServerTimeNow(), plus Studio's DevCatOffset); cycle
--   n = floor(t / Cat.CycleSeconds) and u = t - n * CycleSeconds. Random.new(Cat.Seed + n) draws,
--   in this order, the round by its Content.CatRoutes weight, whether he goes to Pip (NextNumber()
--   < Cat.PetChance) and the outing's start, OutingWindow[1] + NextNumber() * (the window's length
--   - the outing's seconds), so every outing lies inside the window, clear of the seed cart's yard
--   time at each Shop.WindowSeconds boundary (a whole number of cycles; configProblems checks).
-- - The outing (CatState): Seat > Rise > HopDown > Walk / Stop (CatAct Sniff, Rub, Look, Wash) >
--   HopUp > (Loaf > Stretch, with Pip) > Settle > Seat. compile lays it out once per round as a
--   timeline of stretches, so his pose is a function of the seconds into the outing and a late
--   joiner sees the same cat. He rises off his seat, turns to the landing, crouches and hops down
--   on an arc (Cat.HopDown: the straight line plus 4 * Lift * s * (1 - s)). On his round a walk or
--   a rub turns in place at Cat.TurnDegreesPerSecond where its corner is sharper than
--   CornerMaxDegrees and through a gentler one over CornerStuds; a stop or a sit turns in place to
--   its mark's facing first, and a sit sits down and stands up over Motion.SettleSeconds each way.
--   At CAT_TAKEOFF he turns to his seat and hops up (Cat.HopUp). Without Pip he turns to the
--   customers and sits; with Pip he lies along the counter on CAT_LOAF (Pet.LieSeconds), his eyes
--   shut for the strokes, stands as Pip steps away, stretches (Pet.StretchSeconds), turns and sits.
-- - Poses: Content.CatPoses rows as CFrames (stances), blended Sine InOut (a crouch Quad In, his
--   lying down Quad Out). His walk is Content.CatGait over a stride of 4 * Cat.LegStuds *
--   sin(StrideDegrees) (RubStrideDegrees on a rub): its phase is the studs he has walked in that run
--   over the stride, so his paws never skate, and it eases in and out over Motion.SettleSeconds
--   where a run starts and stops. A still pose (StallCat's once-a-second tier) keeps his legs still.
-- - Pip's beat (pipAt), in seconds from the cat's landing on the counter: Pip.StartSeconds later he
--   turns and steps back to KEEPER_LANE_HOME (Pip.TurnSeconds), walks the lane to KEEPER_LANE_END at
--   Pip.WalkStudsPerSecond, turns and steps to KEEPER_PET, leans in (Motion.SettleSeconds), strokes
--   Pet.Strokes times (A > B over Pip.StrokeReachSeconds, B > A for the rest of Pet.StrokeSeconds),
--   straightens and walks home the same way: phases Going, Stroking, Back (FairLife's KeeperPet).
--   His walk track runs on the lane only, let go Pip.WalkFadeSeconds before each end so its fade
--   is over before he turns: he turns and steps by the counter in his Idle (speed 0), where the
--   walk's arm swing reached up to a stud into it (report 210).
-- Marks are plain data: a feet position and a yaw in radians (CFrame.Angles(0, yaw, 0); 0 faces -Z),
-- as FolkRules' are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)

type CatRoute = Content.CatRoute
type CatStep = Content.CatStep
type CatTurn = Content.CatTurn

-- A CatMark as plain data: where his paws (or Pip's feet) stand and the yaw faced, in radians.
export type Mark = { position: Vector3, yaw: number }

-- A pose row ready to draw: each joint's rotation (about its pivot, in its parent's axes) and how
-- far his pivot drops. Shared stances are frozen; a pose that changes one is a copy.
export type Stance = { joints: { [string]: CFrame }, drop: number }

-- One stretch of an outing, in seconds from its start. kind says how it moves: hold (still), blend
-- (stance, place and facing eased together), turn (facing and place eased, stance kept), leg (a
-- walk or a rub along a line), arc (a hop) or bump (stance out and back, the stretch).
type Segment = {
	kind: string,
	state: string,
	act: string,
	startsAt: number,
	endsAt: number,
	from: Vector3,
	to: Vector3,
	fromYaw: number,
	toYaw: number,
	stance: Stance, -- a blend's or an arc's start, a leg's lean, a hold's and a bump's pose
	stanceTo: Stance, -- a blend's end, an arc's leap, a bump's peak
	stanceEnd: Stance, -- an arc's landing
	ease: string,
	lift: number, -- an arc's extra height at its middle
	glance: boolean, -- he may glance at the player (StallCat)
	floor: number, -- 1 on the yard floor (the local yield may move him), 0 on the counter
	floorRamp: number, -- an arc's floor share: 1 in on the way down, -1 out on the way up, 0 none
	lands: Vector3?, -- the hop down's landing, until he has landed
	-- a leg
	length: number,
	speed: number,
	gaitDegrees: number,
	stride: number, -- studs per gait cycle
	phaseFrom: number, -- the gait's phase where the leg starts
	walkLook: boolean, -- a walk's head nod and tail sway (not a rub's)
	runStartsAt: number, -- the run of legs it belongs to (the gait eases in and out there)
	runEndsAt: number,
	inYaw: number, -- the facing it eases from over inReach studs, and to over outReach at its end
	inReach: number,
	outYaw: number,
	outReach: number,
	-- a hold's licks (the wash)
	licks: number,
	lickDegrees: number,
}

-- A landing for StallCat's bell (and, on the floor, its dust), in seconds from the outing's start.
export type Landing = { at: number, floor: boolean }

-- One round laid out, with Pip or without.
export type Timeline = {
	routeId: string,
	pet: boolean,
	duration: number,
	seat: Mark,
	segments: { Segment },
	landings: { Landing },
	strokes: { number }, -- each stroke's start (a heart each)
	eyesShutAt: number, -- his eyes are shut for the strokes, from here ...
	eyesOpenAt: number, -- ... to here (both 0 without Pip)
	landedAt: number, -- the hop up's end: Pip's beat counts from here ...
	pipSeconds: number, -- ... and lasts this long (0 without Pip)
}

-- Every round's timelines by id: plain, and pet when Pip can come.
export type Plans = { [string]: { plain: Timeline, pet: Timeline? } }

-- One cycle's draw and its timeline.
export type Cycle =
	{ n: number, routeId: string, pet: boolean, startsAt: number, timeline: Timeline }

-- His pose at a moment: the state and act (the hooks), where his pivot (the paws' centre) stands,
-- the way he faces, the stance, whether he may glance, how much of the local yield applies, his
-- ground speed, his eyes, and the hop down's landing until he has landed.
export type Pose = {
	state: string,
	act: string,
	position: Vector3,
	yaw: number,
	stance: Stance,
	glance: boolean,
	floor: number,
	speed: number,
	eyesShut: boolean,
	lands: Vector3?,
}

-- Pip's walk: his home, the lane's two ends and the petting spot.
export type Lane = { home: Mark, laneHome: Mark, laneEnd: Mark, pet: Mark }

-- Pip's beat at a moment: its phase (KeeperPet), where his feet stand and the way he faces, the
-- ground speed his walk track keeps pace with (0 while he turns and steps), his lean into the
-- stroke (0..1) and the stroke's reach (0 at A, 1 at B).
export type PipPose = {
	phase: string,
	feet: Vector3,
	yaw: number,
	speed: number,
	lean: number,
	reach: number,
}

type PipTimes = {
	go: number,
	stepped: number,
	atEnd: number,
	arrive: number,
	strokes: number,
	strokesEnd: number,
	straight: number,
	backStepped: number,
	backAtLane: number,
	home: number,
}

local Cat = Balance.Cat
local Motion = Balance.Motion
local HopDown = Cat.HopDown
local HopUp = Cat.HopUp
local Pet = Cat.Pet
local Pip = Cat.Pip
local Gait = Content.CatGait

local MARK = table.freeze({
	Seat = "CAT_SEAT",
	Loaf = "CAT_LOAF",
	Land = "CAT_LAND",
	Takeoff = "CAT_TAKEOFF",
	LaneHome = "KEEPER_LANE_HOME",
	LaneEnd = "KEEPER_LANE_END",
	Pet = "KEEPER_PET",
})
local STATE = table.freeze({
	Seat = "Seat",
	Rise = "Rise",
	HopDown = "HopDown",
	Walk = "Walk",
	Stop = "Stop",
	HopUp = "HopUp",
	Loaf = "Loaf",
	Stretch = "Stretch",
	Settle = "Settle",
})
local PHASE = table.freeze({ Going = "Going", Stroking = "Stroking", Back = "Back" })
local STEP = table.freeze({ Walk = "walk", Rub = "rub", Stop = "stop", Sit = "sit" })
local KIND = table.freeze({
	Hold = "hold",
	Blend = "blend",
	Turn = "turn",
	Leg = "leg",
	Arc = "arc",
	Bump = "bump",
})
local EASE = table.freeze({ Sine = "sine", QuadIn = "quadIn", QuadOut = "quadOut" })
local POSE = table.freeze({
	Stand = "Stand",
	Sit = "Sit",
	Crouch = "Crouch",
	LeapDown = "LeapDown",
	Land = "Land",
	LeapUp = "LeapUp",
	Loaf = "Loaf",
	Wash = "Wash",
	Stretch = "Stretch",
	Sniff = "Sniff",
	Rub = "Rub",
})
local ACT_RUB = "Rub"
local JOINT_ROOT, JOINT_NECK, JOINT_TAIL = "Root", "Neck", "Tail"
local JOINTS = { "Root", "Neck", "Tail", "FrontLeft", "FrontRight", "HindLeft", "HindRight" }
local LEGS = { "FrontLeft", "FrontRight", "HindLeft", "HindRight" }
-- A still stop with his head free glances at the player (the board's "while he sits or stands
-- still"): the sniff and the look; not the wash, whose head is on his paw.
local GLANCE_ACTS: { [string]: boolean } = { Sniff = true, Look = true }
local TURN = 2 * math.pi
local MIN_HEADING = 1e-3 -- a flat step shorter than this has no heading (FolkRules')
local AIR_MIDDLE = 0.5 -- a hop's stance: crouch to leap, then leap to land, at its middle
local CORNER_MIDDLE = 0.5 -- a walker faces halfway round a corner as he passes its mark (FolkRules')
local HALF = 0.5
local STRIDE_LEGS = 4 -- a stride is 4 * leg * sin(swing): each paw's arc twice over, front and back
local NOD_CYCLES = 2 -- the head nods twice a stride ...
local SWAY_CYCLES = 0.5 -- ... and the tail sways once every two strides (marks.json "Walk(phase)")
local DEGREES_EPSILON = 0.01 -- a dial and its pose row agree within this (configProblems)

local CatRules = {}

CatRules.Marks = MARK
CatRules.States = STATE
CatRules.Phases = PHASE

-- Helpers ---------------------------------------------------------------------------------------

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- The yaw whose CFrame.Angles(0, yaw, 0) looks along direction.
local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

-- The signed turn from a to b, -pi..pi.
local function turnBetween(a: number, b: number): number
	return (b - a + math.pi) % TURN - math.pi
end

-- From a toward b by alpha (0..1) along the shorter turn.
local function turnToward(a: number, b: number, alpha: number): number
	return a + turnBetween(a, b) * math.clamp(alpha, 0, 1)
end

local function sine(alpha: number): number
	local w = math.clamp(alpha, 0, 1)
	return (1 - math.cos(math.pi * w)) / 2
end

local function eased(ease: string, alpha: number): number
	local w = math.clamp(alpha, 0, 1)
	if ease == EASE.QuadIn then
		return w * w
	elseif ease == EASE.QuadOut then
		return 1 - (1 - w) * (1 - w)
	end
	return sine(w)
end

-- A joint's turns as one CFrame: CFrame.Angles about each listed axis, in order (degrees).
function CatRules.rotation(turn: CatTurn?): CFrame
	local frame = CFrame.identity
	if turn == nil then
		return frame
	end
	for index = 1, #turn.axes do
		local axis = string.sub(turn.axes, index, index)
		local angle = math.rad(turn.degrees[index] or 0)
		if axis == "x" then
			frame *= CFrame.Angles(angle, 0, 0)
		elseif axis == "y" then
			frame *= CFrame.Angles(0, angle, 0)
		elseif axis == "z" then
			frame *= CFrame.Angles(0, 0, angle)
		end
	end
	return frame
end

-- Content.CatPoses as stances, built once (frozen).
local STANCES: { [string]: Stance } = {}
for name, row in Content.CatPoses do
	local joints: { [string]: CFrame } = {}
	for joint, turn in row.joints do
		joints[joint] = CatRules.rotation(turn)
	end
	STANCES[name] = table.freeze({ joints = table.freeze(joints), drop = row.drop })
end
table.freeze(STANCES)

local REST: Stance = table.freeze({ joints = table.freeze({}), drop = 0 })

local function stance(name: string): Stance
	return STANCES[name] or REST
end

-- a toward b by w (0..1), joint by joint (a missing joint is at rest).
local function blend(a: Stance, b: Stance, w: number): Stance
	if w <= 0 then
		return a
	elseif w >= 1 then
		return b
	end
	local joints: { [string]: CFrame } = {}
	for _, name in JOINTS do
		local from, to = a.joints[name], b.joints[name]
		if from or to then
			joints[name] = (from or CFrame.identity):Lerp(to or CFrame.identity, w)
		end
	end
	return { joints = joints, drop = a.drop + (b.drop - a.drop) * w }
end

-- A stance whose joints the caller may change: a copy of a shared one.
local function own(source: Stance): Stance
	return { joints = table.clone(source.joints), drop = source.drop }
end

local function turnJoint(target: Stance, joint: string, frame: CFrame)
	target.joints[joint] = (target.joints[joint] or CFrame.identity) * frame
end

-- The seconds an in-place turn from a to b takes.
local function turnSeconds(a: number, b: number): number
	return math.deg(math.abs(turnBetween(a, b))) / Cat.TurnDegreesPerSecond
end

local function strideOf(degrees: number): number
	return STRIDE_LEGS * Cat.LegStuds * math.sin(math.rad(degrees))
end

-- The stance a stop or a sit holds for its act (a Look is a plain sit).
local function actStance(step: CatStep): string
	local act = step.act
	if act and Content.CatPoses[act] then
		return act
	end
	return if step.kind == STEP.Sit then POSE.Sit else POSE.Stand
end

-- Pip's beat times, in seconds from the cat's landing.
local function pipTimes(laneHome: Mark, laneEnd: Mark): PipTimes
	local walk = flat(laneEnd.position - laneHome.position).Magnitude / Pip.WalkStudsPerSecond
	local go = Pip.StartSeconds
	local stepped = go + Pip.TurnSeconds
	local atEnd = stepped + walk
	local arrive = atEnd + Pip.TurnSeconds
	local strokes = arrive + Motion.SettleSeconds
	local strokesEnd = strokes + Pet.Strokes * Pet.StrokeSeconds
	local straight = strokesEnd + Motion.SettleSeconds
	local backStepped = straight + Pip.TurnSeconds
	local backAtLane = backStepped + walk
	return {
		go = go,
		stepped = stepped,
		atEnd = atEnd,
		arrive = arrive,
		strokes = strokes,
		strokesEnd = strokesEnd,
		straight = straight,
		backStepped = backStepped,
		backAtLane = backAtLane,
		home = backAtLane + Pip.TurnSeconds,
	}
end

-- Compiling -------------------------------------------------------------------------------------

-- A stretch with its defaults: still, at rest, off the floor.
local function segment(kind: string, state: string, startsAt: number, seconds: number): Segment
	return {
		kind = kind,
		state = state,
		act = "",
		startsAt = startsAt,
		endsAt = startsAt + math.max(seconds, 0),
		from = Vector3.zero,
		to = Vector3.zero,
		fromYaw = 0,
		toYaw = 0,
		stance = REST,
		stanceTo = REST,
		stanceEnd = REST,
		ease = EASE.Sine,
		lift = 0,
		glance = false,
		floor = 0,
		floorRamp = 0,
		lands = nil,
		length = 0,
		speed = 0,
		gaitDegrees = 0,
		stride = 1,
		phaseFrom = 0,
		walkLook = false,
		runStartsAt = startsAt,
		runEndsAt = startsAt,
		inYaw = 0,
		inReach = 0,
		outYaw = 0,
		outReach = 0,
		licks = 0,
		lickDegrees = 0,
	}
end

-- The gait's runs: each leg learns the run of touching legs it is in (its start and end, where the
-- gait eases in and out) and the phase it starts at (the studs walked in the run so far / stride).
local function linkRuns(segments: { Segment })
	local index = 1
	while index <= #segments do
		local first = segments[index]
		if first.kind ~= KIND.Leg then
			index += 1
			continue
		end
		local last = index
		while segments[last + 1] and segments[last + 1].kind == KIND.Leg do
			last += 1
		end
		local phase = 0
		for k = index, last do
			local leg = segments[k]
			leg.runStartsAt = first.startsAt
			leg.runEndsAt = segments[last].endsAt
			leg.phaseFrom = phase
			phase += leg.length / leg.stride
		end
		index = last + 1
	end
end

-- Lays out one round, with Pip (pet) or without, over the marks (by MarkId): the timeline, or nil
-- and the problem.
function CatRules.compile(
	route: CatRoute,
	pet: boolean,
	marks: { [string]: Mark }
): (Timeline?, string?)
	local seat, loaf, land, takeoff =
		marks[MARK.Seat], marks[MARK.Loaf], marks[MARK.Land], marks[MARK.Takeoff]
	if seat == nil or loaf == nil or land == nil or takeoff == nil then
		return nil, "a CatMark the hops need is missing"
	end
	local laneHome, laneEnd = marks[MARK.LaneHome], marks[MARK.LaneEnd]
	if pet and (laneHome == nil or laneEnd == nil or marks[MARK.Pet] == nil) then
		return nil, "a KEEPER_ mark is missing"
	end
	local segments: { Segment } = {}
	local landings: { Landing } = {}
	local t = 0
	local function add(item: Segment): Segment
		table.insert(segments, item)
		t = item.endsAt
		return item
	end
	local settle = Motion.SettleSeconds
	local sit, stand = stance(POSE.Sit), stance(POSE.Stand)
	local crouch, landing = stance(POSE.Crouch), stance(POSE.Land)

	-- Rise, and the hop down to CAT_LAND
	local rise = add(segment(KIND.Blend, STATE.Rise, t, HopDown.Rise))
	rise.from, rise.to, rise.fromYaw, rise.toYaw = seat.position, seat.position, seat.yaw, seat.yaw
	rise.stance, rise.stanceTo = sit, stand
	local leapYaw = yawOf(flat(land.position - seat.position))
	local face = add(segment(KIND.Turn, STATE.HopDown, t, HopDown.Turn))
	face.from, face.to, face.fromYaw, face.toYaw = seat.position, seat.position, seat.yaw, leapYaw
	face.stance, face.lands = stand, land.position
	local ready = add(segment(KIND.Blend, STATE.HopDown, t, HopDown.Crouch))
	ready.from, ready.to, ready.fromYaw, ready.toYaw =
		seat.position, seat.position, leapYaw, leapYaw
	ready.stance, ready.stanceTo, ready.ease, ready.lands =
		stand, crouch, EASE.QuadIn, land.position
	local down = add(segment(KIND.Arc, STATE.HopDown, t, HopDown.Air))
	down.from, down.to, down.fromYaw, down.toYaw = seat.position, land.position, leapYaw, leapYaw
	down.stance, down.stanceTo, down.stanceEnd = crouch, stance(POSE.LeapDown), landing
	down.lift, down.floorRamp, down.lands = HopDown.Lift, 1, land.position
	table.insert(landings, { at = t, floor = true })
	local settleDown = add(segment(KIND.Blend, STATE.HopDown, t, HopDown.Land))
	settleDown.from, settleDown.to, settleDown.fromYaw, settleDown.toYaw =
		land.position, land.position, leapYaw, leapYaw
	settleDown.stance, settleDown.stanceTo, settleDown.floor = landing, stand, 1

	-- The round
	local here, yaw = land.position, leapYaw
	local cornerMax = math.rad(Cat.CornerMaxDegrees)
	for index, step in route.steps do
		local mark = marks[step.mark]
		if mark == nil then
			return nil, string.format("%s step %d: no CatMark %s", route.id, index, step.mark)
		end
		if step.kind == STEP.Walk or step.kind == STEP.Rub then
			local rub = step.kind == STEP.Rub
			local state = if rub then STATE.Stop else STATE.Walk
			local act = if rub then ACT_RUB else ""
			local offset = flat(mark.position - here)
			local length = offset.Magnitude
			if length < MIN_HEADING then
				continue
			end
			local heading = yawOf(offset)
			local previous = segments[#segments]
			local inYaw, inReach = yaw, math.min(Cat.CornerStuds, length)
			if math.abs(turnBetween(yaw, heading)) > cornerMax then
				local turn = add(segment(KIND.Turn, state, t, turnSeconds(yaw, heading)))
				turn.act, turn.from, turn.to, turn.fromYaw, turn.toYaw =
					act, here, here, yaw, heading
				turn.stance, turn.floor = stand, 1
				inYaw, inReach = heading, 0
			elseif previous.kind == KIND.Leg then
				-- a gentle corner: the last leg and this one share it, half the reach each side
				local middle = turnToward(yaw, heading, CORNER_MIDDLE)
				previous.outYaw = middle
				previous.outReach = math.min(Cat.CornerStuds * HALF, previous.length * HALF)
				inYaw, inReach = middle, math.min(Cat.CornerStuds * HALF, length * HALF)
			end
			local speed = if rub then Cat.RubStudsPerSecond else Cat.WalkStudsPerSecond
			local leg = add(segment(KIND.Leg, state, t, length / speed))
			leg.act, leg.from, leg.to, leg.fromYaw, leg.toYaw =
				act, here, mark.position, heading, heading
			leg.stance = if rub then stance(POSE.Rub) else stand
			leg.floor, leg.length, leg.speed = 1, length, speed
			leg.gaitDegrees = if rub then Cat.RubStrideDegrees else Cat.StrideDegrees
			leg.stride, leg.walkLook = strideOf(leg.gaitDegrees), not rub
			leg.inYaw, leg.inReach, leg.outYaw, leg.outReach = inYaw, inReach, heading, 0
			here, yaw = mark.position, heading
		elseif step.kind == STEP.Stop or step.kind == STEP.Sit then
			local act = step.act or ""
			local seconds = step.seconds or 0
			local glance = GLANCE_ACTS[act] == true
			local held = stance(actStance(step))
			local turn = add(segment(KIND.Turn, STATE.Stop, t, turnSeconds(yaw, mark.yaw)))
			turn.act, turn.from, turn.to, turn.fromYaw, turn.toYaw = act, here, here, yaw, mark.yaw
			turn.stance, turn.floor = stand, 1
			yaw = mark.yaw
			-- a sit sits down and stands up over Motion.SettleSeconds besides its seconds; a stop's
			-- own seconds hold both blends
			local blendSeconds = if step.kind == STEP.Sit
				then settle
				else math.min(settle, seconds * HALF)
			local holdSeconds = if step.kind == STEP.Sit
				then seconds
				else seconds - 2 * blendSeconds
			local inTo = add(segment(KIND.Blend, STATE.Stop, t, blendSeconds))
			inTo.act, inTo.from, inTo.to, inTo.fromYaw, inTo.toYaw = act, here, here, yaw, yaw
			inTo.stance, inTo.stanceTo, inTo.glance, inTo.floor = stand, held, glance, 1
			local hold = add(segment(KIND.Hold, STATE.Stop, t, holdSeconds))
			hold.act, hold.from, hold.to, hold.fromYaw, hold.toYaw = act, here, here, yaw, yaw
			hold.stance, hold.glance, hold.floor = held, glance, 1
			local row = Content.CatPoses[actStance(step)]
			if row then
				hold.licks, hold.lickDegrees = row.licks or 0, row.lickDegrees or 0
			end
			local out = add(segment(KIND.Blend, STATE.Stop, t, blendSeconds))
			out.act, out.from, out.to, out.fromYaw, out.toYaw = act, here, here, yaw, yaw
			out.stance, out.stanceTo, out.glance, out.floor = held, stand, glance, 1
		else
			return nil, string.format("%s step %d: unknown kind %s", route.id, index, step.kind)
		end
	end
	if flat(here - takeoff.position).Magnitude > MIN_HEADING then
		return nil, route.id .. " does not end on " .. MARK.Takeoff
	end

	-- The hop up to his seat
	local upYaw = yawOf(flat(seat.position - here))
	local aim = add(segment(KIND.Turn, STATE.HopUp, t, HopUp.Turn))
	aim.from, aim.to, aim.fromYaw, aim.toYaw = here, here, yaw, upYaw
	aim.stance, aim.floor = stand, 1
	local gather = add(segment(KIND.Blend, STATE.HopUp, t, HopUp.Crouch))
	gather.from, gather.to, gather.fromYaw, gather.toYaw = here, here, upYaw, upYaw
	gather.stance, gather.stanceTo, gather.ease, gather.floor = stand, crouch, EASE.QuadIn, 1
	local up = add(segment(KIND.Arc, STATE.HopUp, t, HopUp.Air))
	up.from, up.to, up.fromYaw, up.toYaw = here, seat.position, upYaw, upYaw
	up.stance, up.stanceTo, up.stanceEnd = crouch, stance(POSE.LeapUp), landing
	up.lift, up.floorRamp = HopUp.Lift, -1
	table.insert(landings, { at = t, floor = false })
	local settleUp = add(segment(KIND.Blend, STATE.HopUp, t, HopUp.Land))
	settleUp.from, settleUp.to, settleUp.fromYaw, settleUp.toYaw =
		seat.position, seat.position, upYaw, upYaw
	settleUp.stance, settleUp.stanceTo = landing, stand
	local landedAt = t
	here, yaw = seat.position, upYaw

	-- With Pip: the loaf, his strokes, the stand as Pip steps away and the stretch
	local strokes: { number } = {}
	local eyesShutAt, eyesOpenAt, pipSeconds = 0, 0, 0
	if pet and laneHome and laneEnd then
		local times = pipTimes(laneHome, laneEnd)
		local loafPose = stance(POSE.Loaf)
		local lie = add(segment(KIND.Blend, STATE.Loaf, t, Pet.LieSeconds))
		lie.from, lie.to, lie.fromYaw, lie.toYaw = seat.position, loaf.position, upYaw, loaf.yaw
		lie.stance, lie.stanceTo, lie.ease = stand, loafPose, EASE.QuadOut
		local standAt = landedAt + times.backStepped -- he gets up as Pip steps away
		local lying = add(segment(KIND.Hold, STATE.Loaf, t, standAt - t))
		lying.from, lying.to, lying.fromYaw, lying.toYaw =
			loaf.position, loaf.position, loaf.yaw, loaf.yaw
		lying.stance = loafPose
		local getUp = add(segment(KIND.Blend, STATE.Stretch, t, settle))
		getUp.from, getUp.to, getUp.fromYaw, getUp.toYaw =
			loaf.position, loaf.position, loaf.yaw, loaf.yaw
		getUp.stance, getUp.stanceTo = loafPose, stand
		local stretch = add(segment(KIND.Bump, STATE.Stretch, t, Pet.StretchSeconds))
		stretch.from, stretch.to, stretch.fromYaw, stretch.toYaw =
			loaf.position, loaf.position, loaf.yaw, loaf.yaw
		stretch.stance, stretch.stanceTo = stand, stance(POSE.Stretch)
		for k = 0, Pet.Strokes - 1 do
			table.insert(strokes, landedAt + times.strokes + k * Pet.StrokeSeconds)
		end
		eyesShutAt, eyesOpenAt = landedAt + times.strokes, landedAt + times.strokesEnd
		pipSeconds = times.home
		here, yaw = loaf.position, loaf.yaw
	end

	-- Back to his seat: he turns to the customers and sits
	local turnHome = add(segment(KIND.Turn, STATE.Settle, t, turnSeconds(yaw, seat.yaw)))
	turnHome.from, turnHome.to, turnHome.fromYaw, turnHome.toYaw =
		here, seat.position, yaw, seat.yaw
	turnHome.stance = stand
	local sitDown = add(segment(KIND.Blend, STATE.Settle, t, settle))
	sitDown.from, sitDown.to, sitDown.fromYaw, sitDown.toYaw =
		seat.position, seat.position, seat.yaw, seat.yaw
	sitDown.stance, sitDown.stanceTo = stand, sit

	linkRuns(segments)
	return {
		routeId = route.id,
		pet = pet,
		duration = t,
		seat = seat,
		segments = segments,
		landings = landings,
		strokes = strokes,
		eyesShutAt = eyesShutAt,
		eyesOpenAt = eyesOpenAt,
		landedAt = landedAt,
		pipSeconds = pipSeconds,
	},
		nil
end

-- The seconds from an outing's start until both are done: his timeline, or Pip's walk home when it
-- ends later (review 212 #3), so the window check and the draw cover Pip's beat too. With today's
-- Balance Pip is home 0.16 s before the cat sits, so this is the timeline's duration.
local function outingSeconds(timeline: Timeline): number
	return math.max(timeline.duration, timeline.landedAt + timeline.pipSeconds)
end

-- Every round's timelines over the marks (pet ones only while Pip can come), and every problem:
-- a round that does not compile, or an outing (Pip's beat included) longer than Cat.OutingWindow.
function CatRules.compileAll(marks: { [string]: Mark }, withPip: boolean): (Plans, { string })
	local plans: Plans = {}
	local problems: { string } = {}
	local window = Cat.OutingWindow[2] - Cat.OutingWindow[1]
	for _, route in Content.CatRoutes do
		local plain, problem = CatRules.compile(route, false, marks)
		local withPet: Timeline? = nil
		if withPip and plain then
			withPet, problem = CatRules.compile(route, true, marks)
		end
		if plain == nil or problem then
			table.insert(problems, route.id .. ": " .. tostring(problem))
		else
			plans[route.id] = { plain = plain, pet = withPet }
			for _, timeline in { plain, withPet } :: { Timeline? } do
				if timeline and outingSeconds(timeline) > window then
					table.insert(
						problems,
						string.format(
							"%s%s lasts %.2f s, more than Cat.OutingWindow's %.2f",
							route.id,
							if timeline.pet then " with Pip" else "",
							outingSeconds(timeline),
							window
						)
					)
				end
			end
		end
	end
	return plans, problems
end

-- The clock and the draw --------------------------------------------------------------------------

-- The cycle n at server time t and the seconds u into it.
function CatRules.clock(t: number): (number, number)
	local n = math.floor(t / Cat.CycleSeconds)
	return n, t - n * Cat.CycleSeconds
end

-- Cycle n's draw over the plans: the round by weight, Pip or not, and the outing's start (the three
-- NextNumber() calls of Random.new(Cat.Seed + n), in that order). Studio's DevCatForce may name the
-- round (forceRoute) and bring Pip (forcePet); the draw keeps its order either way. nil without
-- plans.
function CatRules.cycle(n: number, plans: Plans, forceRoute: string?, forcePet: boolean): Cycle?
	local rng = Random.new(Cat.Seed + n)
	local total = 0
	for _, route in Content.CatRoutes do
		total += route.weight
	end
	local pick = rng:NextNumber() * total
	local chosen: CatRoute? = nil
	for _, route in Content.CatRoutes do
		pick -= route.weight
		if pick < 0 then
			chosen = route
			break
		end
	end
	chosen = chosen or Content.CatRoutes[#Content.CatRoutes]
	local drawnPet = rng:NextNumber() < Cat.PetChance
	local share = rng:NextNumber()
	local routeId = if forceRoute and plans[forceRoute]
		then forceRoute
		elseif chosen then chosen.id
		else ""
	local plan = plans[routeId]
	if plan == nil then
		return nil
	end
	local timeline = if (drawnPet or forcePet) and plan.pet then plan.pet else plan.plain
	local window = Cat.OutingWindow
	local slack = math.max(0, window[2] - window[1] - outingSeconds(timeline))
	return {
		n = n,
		routeId = routeId,
		pet = timeline.pet,
		startsAt = window[1] + share * slack,
		timeline = timeline,
	}
end

-- Poses -------------------------------------------------------------------------------------------

local function seatPose(seat: Mark): Pose
	return {
		state = STATE.Seat,
		act = "",
		position = seat.position,
		yaw = seat.yaw,
		stance = stance(POSE.Sit),
		glance = true,
		floor = 0,
		speed = 0,
		eyesShut = false,
		lands = nil,
	}
end

-- A leg's facing d studs along it: its heading, eased in from inYaw over inReach and out to
-- outYaw over outReach.
local function legYaw(leg: Segment, d: number): number
	local heading = leg.toYaw
	if leg.inReach > 0 and d < leg.inReach then
		return turnToward(leg.inYaw, heading, sine(d / leg.inReach))
	elseif leg.outReach > 0 and d > leg.length - leg.outReach then
		return turnToward(
			heading,
			leg.outYaw,
			sine((d - (leg.length - leg.outReach)) / leg.outReach)
		)
	end
	return heading
end

-- A leg's stance d studs along it at tau: a rub leans into its post (eased in and out over
-- Motion.SettleSeconds), and unless still the gait swings his legs, a walk also nodding his head
-- and swaying his tail, all eased in and out where the run starts and stops.
local function legStance(leg: Segment, tau: number, d: number, still: boolean): Stance
	local settle = Motion.SettleSeconds
	local lean = math.min(tau - leg.startsAt, leg.endsAt - tau) / settle
	local base = if leg.walkLook then leg.stance else blend(REST, leg.stance, sine(lean))
	if still or leg.gaitDegrees <= 0 then
		return base
	end
	local run = sine(math.min(tau - leg.runStartsAt, leg.runEndsAt - tau) / settle)
	local phase = leg.phaseFrom + d / leg.stride
	local result = own(base)
	for _, joint in LEGS do
		local swing = leg.gaitDegrees * run * math.sin(TURN * (phase + (Gait.offsets[joint] or 0)))
		turnJoint(result, joint, CFrame.Angles(math.rad(swing), 0, 0))
	end
	if leg.walkLook then
		local nod = Gait.neckNodDegrees * run * math.sin(TURN * NOD_CYCLES * phase)
		turnJoint(result, JOINT_NECK, CFrame.Angles(math.rad(nod), 0, 0))
		local sway = Gait.tailSwayDegrees * run * math.sin(TURN * SWAY_CYCLES * phase)
		turnJoint(
			result,
			JOINT_TAIL,
			CFrame.Angles(math.rad(Gait.tailLiftDegrees * run), 0, 0)
				* CFrame.Angles(0, 0, math.rad(sway))
		)
	end
	return result
end

-- The pose seconds into a stretch (tau from the outing's start).
local function segmentPose(item: Segment, tau: number, still: boolean): Pose
	local seconds = item.endsAt - item.startsAt
	local alpha = if seconds > 0 then math.clamp((tau - item.startsAt) / seconds, 0, 1) else 1
	local position, yaw, current = item.from, item.fromYaw, item.stance
	local floor, speed = item.floor, 0
	if item.kind == KIND.Leg then
		local d = math.clamp((tau - item.startsAt) * item.speed, 0, item.length)
		position = item.from:Lerp(item.to, if item.length > 0 then d / item.length else 1)
		yaw = legYaw(item, d)
		current = legStance(item, tau, d, still)
		speed = item.speed
	elseif item.kind == KIND.Arc then
		position = item.from:Lerp(item.to, alpha)
			+ Vector3.new(0, 4 * item.lift * alpha * (1 - alpha), 0)
		yaw = item.toYaw
		current = if alpha < AIR_MIDDLE
			then blend(item.stance, item.stanceTo, sine(alpha / AIR_MIDDLE))
			else blend(
				item.stanceTo,
				item.stanceEnd,
				sine((alpha - AIR_MIDDLE) / (1 - AIR_MIDDLE))
			)
		floor = if item.floorRamp > 0 then alpha elseif item.floorRamp < 0 then 1 - alpha else floor
	elseif item.kind == KIND.Blend or item.kind == KIND.Turn then
		local w = eased(item.ease, alpha)
		position = item.from:Lerp(item.to, w)
		yaw = turnToward(item.fromYaw, item.toYaw, w)
		if item.kind == KIND.Blend then
			current = blend(item.stance, item.stanceTo, w)
		end
	elseif item.kind == KIND.Bump then
		current = blend(item.stance, item.stanceTo, math.sin(math.pi * alpha))
	elseif item.kind == KIND.Hold and item.licks > 0 and item.lickDegrees ~= 0 then
		local lick = math.sin(math.pi * item.licks * alpha)
		current = own(current)
		turnJoint(
			current,
			JOINT_NECK,
			CFrame.Angles(math.rad(item.lickDegrees * lick * lick), 0, 0)
		)
	end
	return {
		state = item.state,
		act = item.act,
		position = position,
		yaw = yaw,
		stance = current,
		glance = item.glance,
		floor = floor,
		speed = speed,
		eyesShut = false,
		lands = item.lands,
	}
end

-- His pose u seconds into cycle's cycle: on his seat outside the outing, else its stretch's.
-- still keeps his legs still (no gait).
function CatRules.poseAt(cycle: Cycle, u: number, still: boolean): Pose
	local timeline = cycle.timeline
	local tau = u - cycle.startsAt
	if tau < 0 or tau >= timeline.duration then
		return seatPose(timeline.seat)
	end
	local found = timeline.segments[#timeline.segments]
	for _, item in timeline.segments do
		if tau < item.endsAt then
			found = item
			break
		end
	end
	local pose = segmentPose(found, tau, still)
	pose.eyesShut = timeline.pet and tau >= timeline.eyesShutAt and tau < timeline.eyesOpenAt
	return pose
end

-- Pip's beat -----------------------------------------------------------------------------------

local function pipPose(
	phase: string,
	feet: Vector3,
	yaw: number,
	speed: number,
	lean: number,
	reach: number
): PipPose
	return { phase = phase, feet = feet, yaw = yaw, speed = speed, lean = lean, reach = reach }
end

-- The stroke's reach seconds into the strokes: A to B over Pip.StrokeReachSeconds, back over the
-- rest of each Pet.StrokeSeconds.
local function strokeReach(seconds: number): number
	local within = seconds % Pet.StrokeSeconds
	local out = Pip.StrokeReachSeconds
	if within < out then
		return sine(within / out)
	end
	return 1 - sine((within - out) / (Pet.StrokeSeconds - out))
end

-- Pip turning from fromYaw to toYaw while he steps from one place to another, over Pip.TurnSeconds
-- from startAt, in his Idle (speed 0): these steps face the counter, and the walk's arm swing
-- would reach into it (report 210).
local function pipStep(
	since: number,
	startAt: number,
	from: Vector3,
	to: Vector3,
	fromYaw: number,
	toYaw: number,
	phase: string
): PipPose
	local w = sine((since - startAt) / Pip.TurnSeconds)
	return pipPose(phase, from:Lerp(to, w), turnToward(fromYaw, toYaw, w), 0, 0, 0)
end

-- His walk track's ground speed on a lane that ends at endsAt: the walk's, until
-- Pip.WalkFadeSeconds before the end, then 0, so the walk has faded out by the turn (report 210).
local function laneSpeed(since: number, endsAt: number): number
	return if endsAt - since > Pip.WalkFadeSeconds then Pip.WalkStudsPerSecond else 0
end

-- Pip since seconds after the cat's landing on the counter, or nil while he is home.
function CatRules.pipAt(lane: Lane, since: number): PipPose?
	local times = pipTimes(lane.laneHome, lane.laneEnd)
	if since < times.go or since >= times.home then
		return nil
	end
	local home, laneHome, laneEnd, spot = lane.home, lane.laneHome, lane.laneEnd, lane.pet
	local along = flat(laneEnd.position - laneHome.position)
	local laneYaw, backYaw = yawOf(along), yawOf(-along)
	if since < times.stepped then
		local to = laneHome.position
		return pipStep(since, times.go, home.position, to, home.yaw, laneYaw, PHASE.Going)
	elseif since < times.atEnd then
		local share = (since - times.stepped) / (times.atEnd - times.stepped)
		local feet = laneHome.position:Lerp(laneEnd.position, share)
		return pipPose(PHASE.Going, feet, laneYaw, laneSpeed(since, times.atEnd), 0, 0)
	elseif since < times.arrive then
		local from = laneEnd.position
		return pipStep(since, times.atEnd, from, spot.position, laneYaw, spot.yaw, PHASE.Going)
	elseif since < times.strokes then
		local lean = sine((since - times.arrive) / Motion.SettleSeconds)
		return pipPose(PHASE.Stroking, spot.position, spot.yaw, 0, lean, 0)
	elseif since < times.strokesEnd then
		return pipPose(
			PHASE.Stroking,
			spot.position,
			spot.yaw,
			0,
			1,
			strokeReach(since - times.strokes)
		)
	elseif since < times.straight then
		local lean = 1 - sine((since - times.strokesEnd) / Motion.SettleSeconds)
		return pipPose(PHASE.Stroking, spot.position, spot.yaw, 0, lean, 0)
	elseif since < times.backStepped then
		local to = laneEnd.position
		return pipStep(since, times.straight, spot.position, to, spot.yaw, backYaw, PHASE.Back)
	elseif since < times.backAtLane then
		local share = (since - times.backStepped) / (times.backAtLane - times.backStepped)
		local feet = laneEnd.position:Lerp(laneHome.position, share)
		return pipPose(PHASE.Back, feet, backYaw, laneSpeed(since, times.backAtLane), 0, 0)
	end
	local from = laneHome.position
	return pipStep(since, times.backAtLane, from, home.position, backYaw, home.yaw, PHASE.Back)
end

-- The config --------------------------------------------------------------------------------------

-- Every inconsistency in the cat's tunables and rows, one line each; empty when they agree.
function CatRules.configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	local window = Cat.OutingWindow
	check(
		Cat.CycleSeconds > 0 and Balance.Shop.WindowSeconds % Cat.CycleSeconds == 0,
		"Cat: Shop.WindowSeconds must be a whole number of CycleSeconds (the cart's restock)"
	)
	check(
		window[1] >= 0 and window[1] < window[2] and window[2] <= Cat.CycleSeconds,
		"Cat: needs 0 <= OutingWindow[1] < OutingWindow[2] <= CycleSeconds"
	)
	check(Cat.PetChance >= 0 and Cat.PetChance <= 1, "Cat: PetChance must be 0..1")
	check(
		Cat.WalkStudsPerSecond > 0 and Cat.RubStudsPerSecond > 0 and Cat.TurnDegreesPerSecond > 0,
		"Cat: WalkStudsPerSecond, RubStudsPerSecond and TurnDegreesPerSecond above 0"
	)
	check(
		Cat.LegStuds > 0 and Cat.StrideDegrees > 0 and Cat.RubStrideDegrees > 0,
		"Cat: LegStuds, StrideDegrees and RubStrideDegrees above 0"
	)
	check(
		Pip.WalkStudsPerSecond > 0
			and Pip.TurnSeconds > 0
			and Pip.StrokeReachSeconds > 0
			and Pip.StrokeReachSeconds < Pet.StrokeSeconds,
		"Cat.Pip: needs WalkStudsPerSecond and TurnSeconds above 0, "
			.. "and 0 < StrokeReachSeconds < Pet.StrokeSeconds"
	)
	check(
		Pip.LiftLean > 0
			and Pip.LiftLean < Pip.OverLean
			and Pip.OverLean < 1
			and Pip.WalkFadeSeconds >= 0,
		"Cat.Pip: needs 0 < LiftLean < OverLean < 1 and WalkFadeSeconds of 0 or more"
	)
	check(
		Pet.Strokes >= 1
			and Pet.Strokes % 1 == 0
			and Cat.HeartsAtOnce >= 1
			and Cat.HeartsAtOnce % 1 == 0,
		"Cat: Pet.Strokes and HeartsAtOnce must be whole and at least 1"
	)
	for _, name in POSE do
		check(Content.CatPoses[name] ~= nil, "Content.CatPoses has no " .. name)
	end
	local sitPose, washPose, loafPose =
		Content.CatPoses[POSE.Sit], Content.CatPoses[POSE.Wash], Content.CatPoses[POSE.Loaf]
	for _, row in { sitPose, washPose } do
		local root = if row then row.joints[JOINT_ROOT] else nil
		check(
			row ~= nil
				and math.abs(row.drop - Cat.SitDropStuds) < DEGREES_EPSILON
				and root ~= nil
				and root.axes == "x"
				and math.abs((root.degrees[1] or 0) - Cat.SitTiltDegrees) < DEGREES_EPSILON,
			"Content.CatPoses Sit and Wash: Root x must be Cat.SitTiltDegrees, drop Cat.SitDropStuds"
		)
	end
	check(
		loafPose ~= nil and math.abs(loafPose.drop - Cat.LoafDropStuds) < DEGREES_EPSILON,
		"Content.CatPoses Loaf: drop must be Cat.LoafDropStuds"
	)
	local seen: { [string]: boolean } = {}
	for _, route in Content.CatRoutes do
		check(not seen[route.id], "Content.CatRoutes: " .. route.id .. " twice")
		seen[route.id] = true
		check(route.weight > 0, "Content.CatRoutes " .. route.id .. ": weight above 0")
		for index, step in route.steps do
			local where = string.format("Content.CatRoutes %s step %d: ", route.id, index)
			if step.kind == STEP.Stop or step.kind == STEP.Sit then
				check(
					(step.seconds or 0) > 0 and step.act ~= nil,
					where .. "a stop or a sit needs seconds and an act"
				)
			else
				check(
					step.kind == STEP.Walk or step.kind == STEP.Rub,
					where .. "unknown kind " .. step.kind
				)
			end
		end
	end
	return problems
end

return CatRules
