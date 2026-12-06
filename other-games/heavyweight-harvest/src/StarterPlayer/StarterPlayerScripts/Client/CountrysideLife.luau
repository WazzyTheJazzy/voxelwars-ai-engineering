--!strict
-- CountrysideLife: the countryside's motion, FX and sounds (architecture-v2-drop3 A4, C4), all on
-- this client, pooled and distance-gated, with no remote and no server write. It needs
-- Workspace.Map.Countryside (the Drop 2 layout has none, and then it does nothing). It finds the
-- CountryMover models under Map by tag, each moving by its MoverKind's row in KINDS, and their
-- routes: holder Parts in a Routes folder, Loop on the holder, RouteIndex on its Attachments.
-- The tractor, the ducks, the balloon and the flock on BirdLoop follow their routes as a pure
-- function of workspace:GetServerTimeNow(), and the sails turn on it, so every player sees the
-- same world. Cows graze and turn, the corn sways with the gusts and the scarecrows' hats sway, on
-- the float token. Every frame the active movers go in one BulkMoveTo. Every server second the
-- near movers are ranked by their distance from the camera (the MaxNearMovers nearest within
-- AnimateWithinStuds animate; the sails and the balloon always do), a gust may start, and at most
-- one Country one-shot plays under A4's rules. The FX come from the pooled Fx API: ChimneySmoke at
-- each ChimneyTop, PondRipple on each duck, DriftLeaves in the belt LeafSources, CartDust on the
-- tractor while it drives. An FX template, the Bird prop or an Audio row that is not there yet is
-- skipped without a word; a mover with a missing part or route is left out and named in one
-- warning. Movers never collide, so none moves a part a player stands on. Test hooks on
-- Workspace.ClientFx.Country: ActiveMovers (the CountryMover models animating; the flock is not
-- one of them) and LastCountrySound.
-- Drop 5.1 (architecture-v2-drop5 A10 props 1, 2 and 5, Script Modifications "CountrysideLife";
-- report 239 4.3 and H; handoff 228b section 8; reports 231c #1, 234b #2 (c) and 235 #1):
-- react(model, kind, towards), PropLife's hook (PropLife calls it only while Balance.Fair
-- .Drop51Open), so the props answer back on this client alone. "Cow" (Pat, 234b's C2): the cow
-- eases round toward towards on the float token, at most Prop.CowLookDegrees off its home
-- heading, nods (its grazing dip) as the turn lands, looks Prop.CowLookSeconds, then grazes on.
-- "Pond" (Splash): the ducks on the loop nearest towards dart Prop.ScatterStuds away from it over
-- Prop.ScatterSeconds, facing away, and swim back onto their loop over Prop.RegroupSeconds.
-- "Scarecrow": its hat tips Prop.HatTipDegrees toward towards and back over Motion.FloatSeconds.
-- A reaction whose Prop rows are not in Balance yet does nothing, and a mover the ranking left
-- still animates for its reaction.
-- Drop 5.1 (report 239 4.3, S2 and S3): setSailBoost(multiplier), Client.KiteHill's hook: the
-- windmill's sails turn multiplier times as fast while it holds (the extra turn adds up, so they
-- never jump back when it ends); isAnimating(model), whether the mover a model is (or holds a part
-- of) animates now; and lapSeconds(model), the tractor's lap out and back, 2 x (its route /
-- TractorStudsPerSecond + TractorPauseSeconds), which is how long PropLife's trailer ride lasts.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

-- A route from its holder's Attachments in RouteIndex order.
type Route = {
	points: { Vector3 },
	along: { number }, -- the distance from the first point to each point
	total: number, -- the whole length, a loop's closing leg included
	loop: boolean,
}

type Mover = {
	kind: string,
	model: Model,
	step: (Mover, number, number) -> (),
	near: boolean, -- distance-gated (the sails and the balloon always run)
	active: boolean,
	alive: boolean, -- false once its model has left the world
	home: CFrame, -- the upright pose at its pivot that every offset is taken from
	parts: { BasePart }, -- the parts that follow the pose (a posed kind)
	offsets: { CFrame },
	joint: BasePart?, -- the part that turns about its own pivot (Head, Hat, Sails)
	jointPivot: CFrame, -- the joint's pivot, from home
	jointInverse: CFrame, -- the joint's PivotOffset, inverted
	voice: BasePart?, -- where its one-shot plays
	position: Vector3, -- where it is now (the ranking)
	axis: Vector3, -- a row's long axis in home space: a corn row leans about it
	phase: number, -- its sway's own phase, in seconds
	route: Route?,
	start: number, -- its place along the route (the ducks keep their built spacing)
	lift: number, -- its pivot's height over the route
	yaw: number, -- its heading now (a route mover)
	dipAt: number, -- a cow: its head dip began (os.clock())
	nextDipAt: number,
	turnFrom: number, -- a cow: its turn from home, in radians
	turnTo: number,
	turnAt: number,
	nextTurnAt: number,
	dust: Attachment?, -- the tractor: CartDust, on while it drives
	dusting: boolean,
	-- Drop 5.1 (react): its Route attribute ("" for none), the reaction that keeps it animating
	-- until reactUntil (os.clock()), a duck's dart (a ground offset at its peak, from
	-- scatterAt) and a hat's tip (tipAngle about tipAxis in the joint's frame, from tipAt)
	routeName: string,
	reactUntil: number,
	scatter: Vector3,
	scatterAt: number,
	tipAxis: Vector3,
	tipAngle: number,
	tipAt: number,
}

-- How a MoverKind moves (KINDS).
type KindRow = {
	joint: string?,
	posed: boolean,
	routed: boolean,
	near: boolean,
	step: (Mover, number, number) -> (),
}

type Bird = { model: PVInstance, parts: { BasePart }, offsets: { CFrame }, shown: number }

-- A Country one-shot (A4): the MoverKind it plays from (none: 2D), its roll-off and its own
-- minimum gap; a gust key plays only as a gust begins.
type OneShot = { key: string, kind: string?, hear: number?, gap: number, gust: boolean }

local Country = Balance.Country
local Motion = Balance.Motion
local Prop = Balance.Prop
local Attr = Content.Attributes

local COUNTRYSIDE = "Countryside" -- Workspace.Map.Countryside (none in the Drop 2 layout)
local ROUTES = "Routes" -- every BasePart in a folder of this name holds a route
local BIRD_ROUTE = "BirdLoop" -- the flock's route (it has no mover model)
local BIRD_PROP = "Bird" -- ReplicatedStorage.Assets.Props.Bird, the experience-designer's
local BIRD_FORMAT = "Bird%d"
local CHIMNEY_TOP = "ChimneyTop" -- an Attachment on a chimney: ChimneySmoke rises there
local LEAF_SOURCE_PREFIX = "LeafSource" -- inert Parts under Countryside that DriftLeaves fill
local WHEELS = "Wheels" -- the tractor's part that raises CartDust
local FX = table.freeze({
	ChimneySmoke = "ChimneySmoke",
	PondRipple = "PondRipple",
	DriftLeaves = "DriftLeaves",
	CartDust = "CartDust",
})
local TAU = 2 * math.pi
local SWAY_PERIOD = 2 * Motion.FloatSeconds -- the float token: one sway out and back
local MIN_LOOK = 1e-3
local GROUND_REACH_STUDS = 1.5 -- a duck or the tractor turns through a corner this far either side
local BIRD_REACH_STUDS = 6 -- a bird banks through a corner this far either side
local BIRD_SPACING_STUDS = 3 -- the flock's V: each pair this far behind and aside
local BIRD_BOB_STUDS = 0.3 -- a wing beat lifts a bird this much ...
local BIRD_ROLL = math.rad(12) -- ... and rocks it this far
local EXTRA_GAP_SHARE = 1 -- a key plays again 1 to 1 + this of its MinGapSeconds later
-- Drop 5.1 (react): the kinds PropLife names (A10) and the MoverKinds that answer
local REACT = table.freeze({ Cow = "Cow", Pond = "Pond", Scarecrow = "Scarecrow" })
local KIND_COW, KIND_DUCK, KIND_SCARECROW = "Cow", "Duck", "Scarecrow"
local KIND_TRACTOR = "Tractor" -- Drop 5.1 (S3): the mover whose lap lapSeconds gives
local SAIL_SPEED = 1 -- Drop 5.1 (S2): setSailBoost's multiplier for the sails' own speed

-- The Country one-shots. CountryMoo and CountryPutter have no Audio row yet (no licensed take,
-- reports/v2/78), so they stay silent until one is added; nothing else changes then.
local ONE_SHOTS: { OneShot } = {
	{
		key = "CountryMoo",
		kind = "Cow",
		hear = Country.MooHearStuds,
		gap = Country.MooMinGapSeconds,
		gust = false,
	},
	{
		key = "CountryQuack",
		kind = "Duck",
		hear = Country.QuackHearStuds,
		gap = Country.QuackMinGapSeconds,
		gust = false,
	},
	{
		key = "CountryRustle",
		kind = "Corn",
		hear = Country.RustleHearStuds,
		gap = Country.RustleMinGapSeconds,
		gust = true,
	},
	{ key = "CountryGust", gap = Country.GustMinGapSeconds, gust = true },
	{
		key = "CountryCreak",
		kind = "Sails",
		hear = Country.CreakHearStuds,
		gap = Country.CreakMinGapSeconds,
		gust = false,
	},
	{
		key = "CountryPutter",
		kind = "Tractor",
		hear = Country.PutterHearStuds,
		gap = Country.PutterMinGapSeconds,
		gust = false,
	},
}

local CountrysideLife = {}

local _folder: Folder? = nil
local _started = false
local _movers: { Mover } = {}
local _birds: { Bird } = {}
local _birdRoute: Route? = nil
local _flockShown = false
local _flockSlot = -1 -- the flight slot whose seeded delay _flockDelay holds
local _flockDelay = 0
local _rng = Random.new()
local _gustAt = -math.huge -- os.clock() when the last gust began
local _nextGustAt = math.huge
local _lastOneShotAt = -math.huge
local _nextOneShotAt: { [string]: number } = {}
local _quietUntil = 0 -- no one-shot before this os.clock(): a moment ran
local _moveParts: { BasePart } = {} -- this frame's BulkMoveTo, reused
local _moveFrames: { CFrame } = {}
local _sailBoost = SAIL_SPEED -- Drop 5.1 (setSailBoost): the sails' speed now, x their own
local _sailTurns = 0 -- the extra turn the boosts have added, in turns (0 to 1)

-- Small helpers ---------------------------------------------------------------------------------

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- An upright frame at position, looking along look's ground plan.
local function uprightAt(position: Vector3, look: Vector3): CFrame
	local ground = flat(look)
	if ground.Magnitude < MIN_LOOK then
		return CFrame.new(position)
	end
	return CFrame.lookAt(position, position + ground)
end

-- The yaw whose CFrame.Angles(0, yaw, 0) looks along direction.
local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

local function ease(alpha: number): number
	return (1 - math.cos(math.clamp(alpha, 0, 1) * math.pi)) / 2 -- Sine InOut
end

-- A number from a { low, high } Balance range.
local function between(range: { number }): number
	return _rng:NextNumber(range[1], range[2])
end

local function startsWith(text: string, prefix: string): boolean
	return string.sub(text, 1, #prefix) == prefix
end

-- A sway on the float token at the mover's own phase, -1 to 1.
local function swayWave(mover: Mover, now: number): number
	return math.sin((now + mover.phase) / SWAY_PERIOD * TAU)
end

-- Drop 5.1 (react): the angle share of the way from a to b, the short way round.
local function lerpAngle(a: number, b: number, share: number): number
	return a + ((b - a + math.pi) % TAU - math.pi) * share
end

-- A duck's dart now (react "Pond"), 0 to 1: out over Prop.ScatterSeconds (fast, then slower),
-- back over Prop.RegroupSeconds (Sine InOut); 0 outside it.
local function dartShare(mover: Mover, now: number): number
	local since = now - mover.scatterAt
	local out, back = Prop.ScatterSeconds, Prop.RegroupSeconds
	if since < 0 or since >= out + back then
		return 0
	elseif since < out then
		local alpha = since / out
		return 1 - (1 - alpha) * (1 - alpha)
	end
	return 1 - ease((since - out) / back)
end

-- A hat's tip now (react "Scarecrow"): out to its tipAngle and back over the float token.
local function tipNow(mover: Mover, now: number): number
	local share = (now - mover.tipAt) / Motion.FloatSeconds
	if share <= 0 or share >= 1 then
		return 0
	end
	return mover.tipAngle * math.sin(share * math.pi)
end

-- Drop 5.1 (react): a reaction's Prop row (CowLookDegrees, CowLookSeconds, HatTipDegrees: report
-- 239 4.7), or nil while Balance does not have it yet (that reaction then does nothing).
local function reactRow(key: string): number?
	local value = (Prop :: any)[key]
	return if typeof(value) == "number" then value else nil
end

-- Routes ----------------------------------------------------------------------------------------

-- A route from its holder: the Attachments that carry a RouteIndex, in that order; Loop closes it.
local function buildRoute(holder: BasePart): Route?
	local stops: { { index: number, point: Vector3 } } = {}
	for _, child in holder:GetChildren() do
		if child:IsA("Attachment") then
			local index = ClientState.finite(child:GetAttribute(Attr.RouteIndex))
			if index then
				table.insert(stops, { index = index, point = child.WorldPosition })
			end
		end
	end
	if #stops < 2 then
		return nil
	end
	table.sort(stops, function(a, b)
		return a.index < b.index
	end)
	local route: Route = { points = {}, along = {}, total = 0, loop = false }
	route.loop = holder:GetAttribute(Attr.Loop) == true
	for _, stop in stops do
		local last = route.points[#route.points]
		if last then
			route.total += (stop.point - last).Magnitude
		end
		table.insert(route.points, stop.point)
		table.insert(route.along, route.total)
	end
	if route.loop then
		route.total += (route.points[1] - route.points[#route.points]).Magnitude
	end
	return if route.total > 0 then route else nil
end

-- The point at a distance along a route: wrapped round a loop, held at the ends of an open one.
local function pointOn(route: Route, distance: number): Vector3
	local points, along = route.points, route.along
	local at = if route.loop then distance % route.total else math.clamp(distance, 0, route.total)
	for index = 2, #points do
		if at <= along[index] then
			local length = along[index] - along[index - 1]
			local share = if length > 0 then (at - along[index - 1]) / length else 0
			return points[index - 1]:Lerp(points[index], share)
		end
	end
	local last = #points
	local closing = route.total - along[last]
	if closing > 0 then
		return points[last]:Lerp(points[1], (at - along[last]) / closing)
	end
	return points[last]
end

-- The direction of travel at a distance, from a point reach behind to one reach ahead, so a mover
-- turns through a corner instead of snapping; level drops the climb. Zero on a degenerate route.
local function headingOn(route: Route, distance: number, reach: number, level: boolean): Vector3
	local direction = pointOn(route, distance + reach) - pointOn(route, distance - reach)
	if level then
		direction = flat(direction)
	end
	return if direction.Magnitude > MIN_LOOK then direction.Unit else Vector3.zero
end

-- The distance along a route of its point nearest to position, on the ground plan.
local function alongNearest(route: Route, position: Vector3): number
	local points = route.points
	local legs = if route.loop then #points else #points - 1
	local target = flat(position)
	local best, bestAt = math.huge, 0
	for leg = 1, legs do
		local from = flat(points[leg])
		local segment = flat(points[leg % #points + 1]) - from
		local length = segment.Magnitude
		local share = 0
		if length > 0 then
			share = math.clamp((target - from):Dot(segment) / (length * length), 0, 1)
		end
		local gap = (from + segment * share - target).Magnitude
		if gap < best then
			best, bestAt = gap, route.along[leg] + length * share
		end
	end
	return bestAt
end

-- Every route holder under Map by name: each BasePart in a Routes folder.
local function routeHolders(map: Instance): { [string]: BasePart }
	local holders: { [string]: BasePart } = {}
	for _, descendant in map:GetDescendants() do
		local parent = descendant.Parent
		if descendant:IsA("BasePart") and parent and parent.Name == ROUTES then
			holders[descendant.Name] = descendant
		end
	end
	return holders
end

-- Moving ----------------------------------------------------------------------------------------

local function push(part: BasePart, frame: CFrame)
	table.insert(_moveParts, part)
	table.insert(_moveFrames, frame)
end

-- The posed parts at pose, then the joint turned by turn about its own pivot.
local function pushMover(mover: Mover, pose: CFrame, turn: CFrame?)
	for index, part in mover.parts do
		push(part, pose * mover.offsets[index])
	end
	local joint = mover.joint
	if joint and turn then
		push(joint, pose * mover.jointPivot * turn * mover.jointInverse)
	end
end

-- A route mover stands on its route (as high over it as it was built), facing yaw.
local function groundPose(mover: Mover, point: Vector3, yaw: number): CFrame
	local lifted = point + Vector3.new(0, mover.lift, 0)
	mover.position = lifted
	mover.yaw = yaw
	return CFrame.new(lifted) * CFrame.Angles(0, yaw, 0)
end

local function setDust(mover: Mover, on: boolean)
	local dust = mover.dust
	if dust == nil or mover.dusting == on then
		return
	end
	mover.dusting = on
	for _, emitter in dust:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = on
		end
	end
end

-- The sails: one turn in SailTurnSeconds about their own axis, on server time, plus the extra
-- turn a kite's gust has added (Drop 5.1, setSailBoost).
local function stepSails(mover: Mover, _now: number, serverNow: number)
	local inTurn = serverNow % Country.SailTurnSeconds
	local turns = inTurn / Country.SailTurnSeconds + _sailTurns
	pushMover(mover, mover.home, CFrame.Angles(0, 0, turns * TAU))
end

-- The balloon: one lap of its route in BalloonLapSeconds on server time, upright, never turning.
local function stepBalloon(mover: Mover, _now: number, serverNow: number)
	local route = mover.route
	if route == nil then
		return
	end
	local at = mover.start + serverNow * route.total / Country.BalloonLapSeconds
	local point = pointOn(route, at) + Vector3.new(0, mover.lift, 0)
	mover.position = point
	pushMover(mover, CFrame.new(point) * mover.home.Rotation, nil)
end

-- A duck: round its loop at DuckStudsPerSecond on server time, turning through the corners.
-- Drop 5.1: a splash's dart (react "Pond") moves it off the loop and back, facing away meanwhile.
local function stepDuck(mover: Mover, now: number, serverNow: number)
	local route = mover.route
	if route == nil then
		return
	end
	local at = mover.start + serverNow * Country.DuckStudsPerSecond
	local heading = headingOn(route, at, GROUND_REACH_STUDS, true)
	local yaw = if heading.Magnitude > 0 then yawOf(heading) else mover.yaw
	local dart = dartShare(mover, now)
	local point = pointOn(route, at)
	if dart > 0 then
		point += mover.scatter * dart
		yaw = lerpAngle(yaw, yawOf(mover.scatter), dart)
	end
	pushMover(mover, groundPose(mover, point, yaw), nil)
end

-- The tractor's lap on route in seconds: out, a turn about, back and a turn (Drop 5.1: lapSeconds
-- gives it too).
local function tractorLap(route: Route): number
	return 2 * (route.total / Country.TractorStudsPerSecond + Country.TractorPauseSeconds)
end

-- The tractor's headland lap on server time: out along its route at TractorStudsPerSecond, a
-- TractorPauseSeconds turn about at the end, back, a turn at the start; CartDust while it drives.
local function stepTractor(mover: Mover, _now: number, serverNow: number)
	local route = mover.route
	if route == nil then
		return
	end
	local speed, pause = Country.TractorStudsPerSecond, Country.TractorPauseSeconds
	local drive = route.total / speed
	local inLap = serverNow % tractorLap(route)
	local at, halfTurns, driving = 0, 0, false
	if inLap < drive then
		at, driving = inLap * speed, true
	elseif inLap < drive + pause then
		at, halfTurns = route.total, ease((inLap - drive) / pause)
	elseif inLap < 2 * drive + pause then
		at, halfTurns, driving = route.total - (inLap - drive - pause) * speed, 1, true
	else
		at, halfTurns = 0, 1 + ease((inLap - 2 * drive - pause) / pause)
	end
	local heading = headingOn(route, at, GROUND_REACH_STUDS, true)
	local yaw = if heading.Magnitude > 0 then yawOf(heading) + halfTurns * math.pi else mover.yaw
	pushMover(mover, groundPose(mover, pointOn(route, at), yaw), nil)
	setDust(mover, driving)
end

-- A cow's turn now, in radians from home.
local function cowYaw(mover: Mover, now: number): number
	local share = ease((now - mover.turnAt) / Motion.FloatSeconds)
	return mover.turnFrom + (mover.turnTo - mover.turnFrom) * share
end

-- A cow grazes: its head dips CowHeadDegrees and back over CowBobSeconds every
-- CowBobEverySeconds, and every CowTurnEverySeconds it turns CowTurnDegrees off home (or back to
-- it) over the float token. Drop 5.1: a Pat's look (react "Cow") is a turn and a dip set ahead.
local function stepCow(mover: Mover, now: number, _serverNow: number)
	if now >= mover.nextDipAt then
		mover.dipAt = now
		mover.nextDipAt = now + Country.CowBobSeconds + between(Country.CowBobEverySeconds)
	end
	if now >= mover.nextTurnAt then
		local side = if _rng:NextInteger(0, 1) == 0 then -1 else 1
		mover.turnFrom = cowYaw(mover, now)
		mover.turnTo = if mover.turnTo == 0 then side * math.rad(Country.CowTurnDegrees) else 0
		mover.turnAt = now
		mover.nextTurnAt = now + between(Country.CowTurnEverySeconds)
	end
	local dip = math.clamp((now - mover.dipAt) / Country.CowBobSeconds, 0, 1)
	local nod = math.rad(Country.CowHeadDegrees) * math.sin(dip * math.pi)
	local pose = mover.home * CFrame.Angles(0, cowYaw(mover, now), 0)
	pushMover(mover, pose, CFrame.Angles(-nod, 0, 0))
end

-- A corn row leans CornSwayDegrees each way on the float token, up to GustSwayDegrees while a gust
-- passes (one sway period).
local function stepCorn(mover: Mover, now: number, _serverNow: number)
	local degrees = Country.CornSwayDegrees
	local sinceGust = now - _gustAt
	if sinceGust >= 0 and sinceGust <= SWAY_PERIOD then
		local surge = math.sin(sinceGust / SWAY_PERIOD * math.pi)
		degrees += (Country.GustSwayDegrees - Country.CornSwayDegrees) * surge
	end
	local lean = math.rad(degrees) * swayWave(mover, now)
	pushMover(mover, mover.home * CFrame.fromAxisAngle(mover.axis, lean), nil)
end

-- A scarecrow's hat rocks ScarecrowSwayDegrees each way on the float token. Drop 5.1: a tip
-- toward a passer-by (react "Scarecrow") tilts it about tipAxis on top of the sway.
local function stepHat(mover: Mover, now: number, _serverNow: number)
	local lean = math.rad(Country.ScarecrowSwayDegrees) * swayWave(mover, now)
	local tip = CFrame.fromAxisAngle(mover.tipAxis, tipNow(mover, now))
	pushMover(mover, mover.home, tip * CFrame.Angles(0, 0, lean))
end

-- How each MoverKind (the world-builder's attribute) moves; a new kind of mover is a row here.
-- joint: the part that turns about its own pivot; posed: the whole model moves; routed: it follows
-- the route its Route attribute names; near: distance-gated (otherwise it always runs).
local KINDS: { [string]: KindRow } = {
	Sails = { joint = "Sails", posed = false, routed = false, near = false, step = stepSails },
	Balloon = { posed = true, routed = true, near = false, step = stepBalloon },
	Tractor = { posed = true, routed = true, near = true, step = stepTractor },
	Duck = { posed = true, routed = true, near = true, step = stepDuck },
	Cow = { joint = "Head", posed = true, routed = false, near = true, step = stepCow },
	Corn = { posed = true, routed = false, near = true, step = stepCorn },
	Scarecrow = { joint = "Hat", posed = false, routed = false, near = true, step = stepHat },
}

-- The long side of a row (its biggest part's longer ground side) in home space.
local function longAxis(parts: { BasePart }, home: CFrame): Vector3
	local biggest: BasePart? = nil
	for _, part in parts do
		if biggest == nil or part.Size.Magnitude > biggest.Size.Magnitude then
			biggest = part
		end
	end
	if biggest == nil then
		return Vector3.xAxis
	end
	local size = biggest.Size
	local side = if size.X >= size.Z then biggest.CFrame.RightVector else biggest.CFrame.LookVector
	local axis = flat(home:VectorToObjectSpace(side))
	return if axis.Magnitude > MIN_LOOK then axis.Unit else Vector3.xAxis
end

-- A mover from its model, or nil: an unknown MoverKind, a missing joint or route, a moving part
-- that collides, or nothing to move.
local function setupMover(model: Model, holders: { [string]: BasePart }): Mover?
	local kind = model:GetAttribute(Attr.MoverKind)
	local row = if typeof(kind) == "string" then KINDS[kind] else nil
	if row == nil then
		return nil
	end
	local route: Route? = nil
	if row.routed then
		local name = model:GetAttribute(Attr.Route)
		local holder = if typeof(name) == "string" then holders[name] else nil
		route = if holder then buildRoute(holder) else nil
		if route == nil then
			return nil
		end
	end
	local joint: BasePart? = nil
	local jointName = row.joint
	if jointName then
		local found = model:FindFirstChild(jointName)
		if found and found:IsA("BasePart") then
			joint = found
		else
			return nil
		end
	end
	local pivot = model:GetPivot()
	local home = uprightAt(pivot.Position, pivot.LookVector)
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	if row.posed then
		for _, descendant in model:GetDescendants() do
			if descendant:IsA("BasePart") and descendant ~= joint then
				table.insert(parts, descendant)
				table.insert(offsets, home:ToObjectSpace(descendant.CFrame))
			end
		end
	end
	local collides = joint ~= nil and joint.CanCollide
	for _, part in parts do
		collides = collides or part.CanCollide
	end
	local still = #parts == 0 and joint == nil
	if collides or still then
		return nil
	end
	local start, lift = 0, 0
	if route then
		start = alongNearest(route, pivot.Position)
		lift = pivot.Position.Y - pointOn(route, start).Y
	end
	local routeName = model:GetAttribute(Attr.Route)
	local now = os.clock()
	return {
		kind = kind,
		model = model,
		step = row.step,
		near = row.near,
		active = not row.near,
		alive = true,
		home = home,
		parts = parts,
		offsets = offsets,
		joint = joint,
		jointPivot = if joint then home:ToObjectSpace(joint:GetPivot()) else CFrame.identity,
		jointInverse = if joint then joint.PivotOffset:Inverse() else CFrame.identity,
		voice = joint or parts[1],
		position = home.Position,
		axis = longAxis(parts, home),
		phase = _rng:NextNumber(0, SWAY_PERIOD),
		route = route,
		start = start,
		lift = lift,
		yaw = yawOf(home.LookVector),
		dipAt = -math.huge,
		nextDipAt = now + between(Country.CowBobEverySeconds),
		turnFrom = 0,
		turnTo = 0,
		turnAt = -math.huge,
		nextTurnAt = now + between(Country.CowTurnEverySeconds),
		dust = nil,
		dusting = false,
		routeName = if typeof(routeName) == "string" then routeName else "",
		reactUntil = -math.huge,
		scatter = Vector3.zero,
		scatterAt = -math.huge,
		tipAxis = Vector3.xAxis,
		tipAngle = 0,
		tipAt = -math.huge,
	}
end

-- The flock ---------------------------------------------------------------------------------------

-- The flock's flight now, on server time: the leader's distance along BirdLoop, or nil between
-- flights. Flights come in slots of one lap plus the mean of BirdPauseSeconds, each after a
-- seeded delay (the same on every client) of up to half the range, so two flights are always
-- BirdPauseSeconds apart.
local function flockAt(route: Route, serverNow: number): number?
	local speed = Country.BirdStudsPerSecond
	local low, high = Country.BirdPauseSeconds[1], Country.BirdPauseSeconds[2]
	local lap = route.total / speed
	local slot = lap + (low + high) / 2
	local index = math.floor(serverNow / slot)
	if index ~= _flockSlot then
		_flockSlot = index
		_flockDelay = Random.new(index):NextNumber(0, (high - low) / 2)
	end
	local since = serverNow - index * slot - _flockDelay
	if since < 0 or since > lap then
		return nil
	end
	return since * speed
end

-- BirdCount inert copies of Assets.Props.Bird (a Model or a part, its front -Z), kept out of the
-- world until a flight shows them; none without the prop or BirdLoop.
local function buildBirds()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local props = if assets then assets:FindFirstChild("Props") else nil
	local found = if props then props:FindFirstChild(BIRD_PROP) else nil
	local template: PVInstance? = if found and found:IsA("PVInstance") then found else nil
	if template == nil or _birdRoute == nil then
		return
	end
	for index = 1, Country.BirdCount do
		local copy = template:Clone()
		copy.Name = string.format(BIRD_FORMAT, index)
		local pivot = copy:GetPivot()
		local pieces = copy:GetDescendants()
		table.insert(pieces, copy)
		local parts: { BasePart } = {}
		local offsets: { CFrame } = {}
		for _, piece in pieces do
			if piece:IsA("BasePart") then
				piece.Anchored = true
				piece.CanCollide = false
				piece.CanQuery = false
				piece.CanTouch = false
				table.insert(parts, piece)
				table.insert(offsets, pivot:ToObjectSpace(piece.CFrame))
			end
		end
		if #parts > 0 then
			table.insert(_birds, { model = copy, parts = parts, offsets = offsets, shown = -1 })
		else
			copy:Destroy()
		end
	end
end

local function showFlock(shown: boolean)
	if shown == _flockShown then
		return
	end
	_flockShown = shown
	for _, bird in _birds do
		bird.model.Parent = if shown then _folder else nil
	end
end

-- The flock while a flight is on and its leader is within AnimateWithinStuds of the camera: a
-- loose V along BirdLoop, fading in and out over the float token, each bird beating at BirdFlapHz
-- a little out of step with the next.
local function stepFlock(now: number, serverNow: number, eye: Vector3)
	local route = _birdRoute
	if route == nil or #_birds == 0 then
		return
	end
	local leader = flockAt(route, serverNow)
	local head = if leader then pointOn(route, leader) else nil
	local shown = head ~= nil and (head - eye).Magnitude <= Country.AnimateWithinStuds
	showFlock(shown)
	if leader == nil or not shown then
		return
	end
	local fadeStuds = Country.BirdStudsPerSecond * Motion.FloatSeconds
	local opacity = math.clamp(math.min(leader, route.total - leader) / fadeStuds, 0, 1)
	local beat = TAU * Country.BirdFlapHz * now
	for index, bird in _birds do
		local place = math.floor(index / 2) -- the leader, then pairs behind it
		local side = if index % 2 == 0 then -1 else 1
		local along = leader - place * BIRD_SPACING_STUDS
		local heading = headingOn(route, along, BIRD_REACH_STUDS, false)
		local aside = flat(heading:Cross(Vector3.yAxis))
		if aside.Magnitude > MIN_LOOK then
			local point = pointOn(route, along) + aside.Unit * (side * place * BIRD_SPACING_STUDS)
			local wing = math.sin(beat + index)
			local lift = CFrame.new(0, BIRD_BOB_STUDS * wing, 0)
			local roll = CFrame.Angles(0, 0, BIRD_ROLL * wing)
			local frame = CFrame.lookAt(point, point + heading) * lift * roll
			for partIndex, part in bird.parts do
				push(part, frame * bird.offsets[partIndex])
			end
		end
		if bird.shown ~= opacity then
			bird.shown = opacity
			for _, part in bird.parts do
				part.LocalTransparencyModifier = 1 - opacity
			end
		end
	end
end

-- FX --------------------------------------------------------------------------------------------

-- The Assets.Fx template, or nil without a word while it is not built (Fx.attach would warn).
local function fxTemplate(key: string): Attachment?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Fx") else nil
	local found = if folder then folder:FindFirstChild(key) else nil
	return if found and found:IsA("Attachment") then found else nil
end

-- DriftLeaves fill a leaf source's volume: the emitters move onto the part (its Box area), as
-- FairLife does for the fair's own sources.
local function fillWithLeaves(source: BasePart)
	local leaves = Fx.attach(FX.DriftLeaves, source)
	if leaves == nil then
		return
	end
	for _, emitter in leaves:GetChildren() do
		emitter.Parent = source
	end
	leaves:Destroy()
end

-- ChimneySmoke at each ChimneyTop and DriftLeaves in each LeafSource under Countryside; PondRipple
-- on each duck at the template's own offset from the duck; CartDust on the tractor's Wheels.
local function attachFx(countryside: Instance)
	local smoke = fxTemplate(FX.ChimneySmoke)
	local leaves = fxTemplate(FX.DriftLeaves)
	for _, descendant in countryside:GetDescendants() do
		if descendant:IsA("Attachment") and descendant.Name == CHIMNEY_TOP then
			local chimney = descendant.Parent
			if smoke and chimney and chimney:IsA("BasePart") then
				Fx.attach(FX.ChimneySmoke, chimney, descendant.CFrame)
			end
		elseif descendant:IsA("BasePart") and startsWith(descendant.Name, LEAF_SOURCE_PREFIX) then
			if leaves then
				fillWithLeaves(descendant)
			end
		end
	end
	local ripple = fxTemplate(FX.PondRipple)
	local dust = fxTemplate(FX.CartDust)
	for _, mover in _movers do
		local body = mover.parts[1]
		if mover.kind == "Duck" and ripple and body then
			Fx.attach(FX.PondRipple, body, ripple.CFrame)
		elseif mover.kind == "Tractor" and dust then
			local wheels = ClientState.find(mover.model, WHEELS, "BasePart")
			mover.dust = if wheels then Fx.attach(FX.CartDust, wheels) else nil
			mover.dusting = true
			setDust(mover, false) -- on while it drives (stepTractor)
		end
	end
end

-- Ranking and sounds ----------------------------------------------------------------------------

-- The near movers within AnimateWithinStuds of the camera animate, the MaxNearMovers nearest; the
-- rest hold still (the tractor's dust stops). A mover whose model left the world is dropped.
-- Drop 5.1: a mover reacting (react) animates until its reactUntil, ranked or not.
local function rankMovers(eye: Vector3)
	local now = os.clock()
	local ranked: { Mover } = {}
	local away: { [Mover]: number } = {}
	for _, mover in _movers do
		mover.alive = mover.alive and mover.model:IsDescendantOf(workspace)
		local distance = (mover.position - eye).Magnitude
		if mover.alive and mover.near and distance <= Country.AnimateWithinStuds then
			table.insert(ranked, mover)
			away[mover] = distance
		end
	end
	table.sort(ranked, function(a: Mover, b: Mover): boolean
		return away[a] < away[b]
	end)
	local chosen: { [Mover]: boolean } = {}
	for index = 1, math.min(#ranked, Country.MaxNearMovers) do
		chosen[ranked[index]] = true
	end
	local active = 0
	for _, mover in _movers do
		local wanted = not mover.near or chosen[mover] == true or now < mover.reactUntil
		mover.active = mover.alive and wanted
		if mover.active then
			active += 1
		else
			setDust(mover, false)
		end
	end
	local folder = _folder
	if folder then
		ClientState.setHook(folder, Attr.ActiveMovers, active)
	end
end

-- The nearest voice of a mover of kind within hear studs of the camera, or nil.
local function nearestVoice(kind: string, eye: Vector3, hear: number): BasePart?
	local best: BasePart? = nil
	local bestDistance = hear
	for _, mover in _movers do
		local voice = mover.voice
		if voice and mover.alive and mover.kind == kind then
			local distance = (voice.Position - eye).Magnitude
			if distance <= bestDistance then
				best, bestDistance = voice, distance
			end
		end
	end
	return best
end

-- At most one Country one-shot (A4): none while a moment runs or within MomentQuietSeconds of
-- one, none within OneShotGapSeconds of the last, a key no sooner than its own gap (then within
-- one more gap, so nothing is metronomic), and only with the camera inside the key's roll-off. A
-- key with no Audio row (no licensed take yet) is skipped without a word.
local function pickOneShot(now: number, eye: Vector3, gust: boolean)
	if ClientState.momentRunning() or now < _quietUntil then
		return
	end
	if now - _lastOneShotAt < Country.OneShotGapSeconds then
		return
	end
	local ready: { OneShot } = {}
	local voices: { [string]: BasePart } = {}
	for _, oneShot in ONE_SHOTS do
		local due = now >= (_nextOneShotAt[oneShot.key] or 0)
		if Balance.Audio[oneShot.key] ~= nil and due and (gust or not oneShot.gust) then
			local kind, hear = oneShot.kind, oneShot.hear
			local voice = if kind and hear then nearestVoice(kind, eye, hear) else nil
			if voice then
				voices[oneShot.key] = voice
				table.insert(ready, oneShot)
			elseif kind == nil then
				table.insert(ready, oneShot)
			end
		end
	end
	if #ready == 0 then
		return
	end
	local chosen = ready[_rng:NextInteger(1, #ready)]
	local voice = voices[chosen.key]
	if voice and chosen.hear then
		Sfx.playAt(chosen.key, voice, { rollOff = chosen.hear })
	else
		Sfx.play(chosen.key)
	end
	local extra = _rng:NextNumber(0, chosen.gap * EXTRA_GAP_SHARE)
	_lastOneShotAt = now
	_nextOneShotAt[chosen.key] = now + chosen.gap + extra
	local folder = _folder
	if folder then
		ClientState.setHook(folder, Attr.LastCountrySound, chosen.key)
	end
end

-- Reactions (Drop 5.1) --------------------------------------------------------------------------

-- Pat (234b's C2): the cow turns toward towards, at most Prop.CowLookDegrees off its home heading,
-- over the float token; it nods as it arrives (a grazing dip already under way finishes instead,
-- never cut short), looks Prop.CowLookSeconds, then grazes on (its next grazing turn takes it
-- home). It animates for the whole look and that turn home.
local function lookAt(mover: Mover, towards: Vector3, now: number)
	local limitDegrees, lookSeconds = reactRow("CowLookDegrees"), reactRow("CowLookSeconds")
	if limitDegrees == nil or lookSeconds == nil then
		return
	end
	local look = flat(mover.home:VectorToObjectSpace(towards - mover.position))
	local limit = math.rad(limitDegrees)
	mover.turnFrom = cowYaw(mover, now)
	mover.turnTo = if look.Magnitude > MIN_LOOK
		then math.clamp(yawOf(look), -limit, limit)
		else mover.turnFrom
	mover.turnAt = now
	mover.nextTurnAt = now + lookSeconds
	if now - mover.dipAt >= Country.CowBobSeconds then
		mover.dipAt = now + Motion.FloatSeconds
	end
	local dipEnds = math.max(mover.dipAt, now) + Country.CowBobSeconds
	mover.nextDipAt = dipEnds + between(Country.CowBobEverySeconds)
	mover.reactUntil = mover.nextTurnAt + Motion.FloatSeconds
end

-- Splash: every duck on the loop of the duck nearest towards darts away from it.
local function scatterFrom(towards: Vector3, now: number)
	local loop: string? = nil
	local nearest = math.huge
	for _, mover in _movers do
		local gap = flat(mover.position - towards).Magnitude
		if mover.kind == KIND_DUCK and mover.alive and gap < nearest then
			loop, nearest = mover.routeName, gap
		end
	end
	if loop == nil then
		return
	end
	for _, mover in _movers do
		if mover.kind == KIND_DUCK and mover.alive and mover.routeName == loop then
			local away = flat(mover.position - towards)
			if away.Magnitude <= MIN_LOOK then
				away = flat(mover.home.LookVector)
			end
			if away.Magnitude > MIN_LOOK then
				mover.scatter = away.Unit * Prop.ScatterStuds
				mover.scatterAt = now
				mover.reactUntil = now + Prop.ScatterSeconds + Prop.RegroupSeconds
			end
		end
	end
end

-- A hat's tip: Prop.HatTipDegrees about the joint's flat axis that tilts its top toward towards.
local function tipToward(mover: Mover, towards: Vector3, now: number)
	local degrees = reactRow("HatTipDegrees")
	local pivot = mover.home * mover.jointPivot
	local toward = flat(pivot:VectorToObjectSpace(towards - pivot.Position))
	if degrees == nil or mover.joint == nil or toward.Magnitude <= MIN_LOOK then
		return
	end
	local unit = toward.Unit
	mover.tipAxis = Vector3.new(unit.Z, 0, -unit.X) -- up x toward: turning about it tips toward
	mover.tipAngle = math.rad(degrees)
	mover.tipAt = now
	mover.reactUntil = now + Motion.FloatSeconds
end

-- Drop 5.1 (S3): the live mover that model is, or holds a part of; nil before init or for none.
local function moverOf(model: Instance): Mover?
	if not _started or typeof(model) ~= "Instance" then
		return nil
	end
	for _, mover in _movers do
		if mover.alive and (mover.model == model or model:IsDescendantOf(mover.model)) then
			return mover
		end
	end
	return nil
end

-- Public ----------------------------------------------------------------------------------------

-- Drop 5.1 (A10; PropLife's hook): a prop answers back, on this client alone and granting nothing.
-- kind "Cow" with the cow's model and the player's position (Pat), "Pond" with the splash's point
-- (Splash: the pond's ducks), "Scarecrow" with its model and the passer-by's position (a hat tip).
-- A model that is not a mover of that kind, or a kind not listed, does nothing.
function CountrysideLife.react(model: Instance, kind: string, towards: Vector3)
	if not _started then
		return
	end
	local now = os.clock()
	if kind == REACT.Pond then
		scatterFrom(towards, now)
	elseif kind == REACT.Cow or kind == REACT.Scarecrow then
		local moverKind = if kind == REACT.Cow then KIND_COW else KIND_SCARECROW
		for _, mover in _movers do
			local mine = mover.model == model or model:IsDescendantOf(mover.model)
			if mover.kind == moverKind and mover.alive and mine then
				if kind == REACT.Cow then
					lookAt(mover, towards, now)
				else
					tipToward(mover, towards, now)
				end
				break
			end
		end
	end
	for _, mover in _movers do
		if mover.alive and now < mover.reactUntil then
			mover.active = true
		end
	end
end

-- Drop 5.1 (S2; Client.KiteHill's hook): the windmill's sails turn multiplier times as fast from
-- now on (1 is their own speed: KiteHill passes Kite.SailBoost while a kite flies and a gust is
-- near, then 1). The extra turn adds up while it holds, so the sails never jump back. A value that
-- is not a finite number of 0 or more reads 1.
function CountrysideLife.setSailBoost(multiplier: number)
	local value = ClientState.finite(multiplier)
	_sailBoost = if value and value >= 0 then value else SAIL_SPEED
end

-- Drop 5.1 (S3; PropLife's ride): whether the mover model is (or holds a part of) animates now:
-- the ranking chose it, it always runs (the sails, the balloon), or a reaction holds it.
function CountrysideLife.isAnimating(model: Instance): boolean
	local mover = moverOf(model)
	return mover ~= nil and mover.active
end

-- Drop 5.1 (S3): the tractor's lap out and back in seconds, stepTractor's own (2 x (its route /
-- TractorStudsPerSecond + TractorPauseSeconds), 36 s on the north headland), which is how long
-- the trailer ride lasts; 0 for a model that is not a tractor's mover.
function CountrysideLife.lapSeconds(model: Instance): number
	local mover = moverOf(model)
	local route = if mover and mover.kind == KIND_TRACTOR then mover.route else nil
	return if route then tractorLap(route) else 0
end

-- folder: Workspace.ClientFx.Country (the birds and the test hooks). With no Map.Countryside (the
-- Drop 2 layout) it sets the hooks and stops there.
function CountrysideLife.init(folder: Folder)
	_folder = folder
	ClientState.setHook(folder, Attr.ActiveMovers, 0)
	ClientState.setHook(folder, Attr.LastCountrySound, "")
	local map = workspace:FindFirstChild("Map")
	local countryside = ClientState.mapChild({ COUNTRYSIDE })
	if map == nil or countryside == nil then
		return
	end
	local holders = routeHolders(map)
	local left: { string } = {}
	for _, tagged in CollectionService:GetTagged(Content.Tags.CountryMover) do
		if tagged:IsA("Model") and tagged:IsDescendantOf(map) then
			local mover = setupMover(tagged, holders)
			if mover then
				table.insert(_movers, mover)
			else
				table.insert(left, tagged:GetFullName())
			end
		end
	end
	local birdHolder = holders[BIRD_ROUTE]
	_birdRoute = if birdHolder then buildRoute(birdHolder) else nil
	buildBirds()
	attachFx(countryside)
	if #left > 0 then
		table.sort(left)
		local names = table.concat(left, ", ")
		warn("CountrysideLife: left out (a part or route is missing): " .. names)
	end
	_nextGustAt = os.clock() + between(Country.GustEverySeconds)
	_started = true
	rankMovers(workspace.CurrentCamera.CFrame.Position)
end

-- Every frame: the active movers and the flock, in one BulkMoveTo. A running moment keeps the
-- one-shots quiet until MomentQuietSeconds after it. Drop 5.1: a sail boost adds its extra turn.
function CountrysideLife.onRender(dt: number)
	if not _started then
		return
	end
	if _sailBoost ~= SAIL_SPEED then
		_sailTurns = (_sailTurns + (_sailBoost - SAIL_SPEED) * dt / Country.SailTurnSeconds) % 1
	end
	local now = os.clock()
	if ClientState.momentRunning() then
		_quietUntil = now + Country.MomentQuietSeconds
	end
	local serverNow = ClientState.serverNow()
	table.clear(_moveParts)
	table.clear(_moveFrames)
	for _, mover in _movers do
		if mover.active then
			mover.step(mover, now, serverNow)
		end
	end
	stepFlock(now, serverNow, workspace.CurrentCamera.CFrame.Position)
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Once per server second: the ranking, a gust when one is due, and at most one one-shot.
function CountrysideLife.onSecond(_dt: number)
	if not _started then
		return
	end
	local now = os.clock()
	local eye = workspace.CurrentCamera.CFrame.Position
	rankMovers(eye)
	local gust = now >= _nextGustAt
	if gust then
		_gustAt = now
		_nextGustAt = now + between(Country.GustEverySeconds)
	end
	pickOneShot(now, eye, gust)
end

return CountrysideLife
