--!strict
-- FairFolk: the fair's people, wave 1 (architecture-v2-drop4-1 B1, B2, B4's motion, B7; Scripts
-- Detail; the experience handoff 143 sections 4 and 5). It moves every Content.FairFolk row with a
-- rig: the four Hub fairgoers it adopts from FairLife (FairLife.release; Map rigs, never
-- re-parented) and client-local clones of the Assets.People templates in Workspace.ClientFx.People
-- (which carry no tag: FairLife sets up every FairNpc-tagged model, so init stops on a tagged one
-- before it adopts anything).
-- - Routines on server time (B2): tau is the weigh-off round's time (server time - ContestStartsAt,
--   or ContestRound.bounds while that reads 0), plus Studio's client-local DevRoundOffset on the
--   People folder. Each route is compiled once by FolkRules from the real FolkMarks (Attachments
--   tagged FolkMark: feet and yaw), and every person stands where FolkRules.poseAt puts it, at its
--   feet + its PivotAboveFeet (Folk.PivotAboveFeetStuds without the attribute). A round that is not
--   Contest.RoundSeconds long (Studio's short rounds) holds everyone at its anchor. A route that
--   does not compile is warned once and its person stands at its anchor or home.
-- - Routes change at the anchor across the round boundary: before the field opens, or while a
--   player holds its bed (GrowerBeds), Rosie and Bert walk their away routes; a bed taken
--   mid-round fades its grower out (Npc.FadeSeconds, a DirtPuff) and back in on the away route.
-- - The growers' rota (S1): each round FolkRules.rotaFor(the round's index) names the one Hub
--   grower that walks its rota route (its tend trip to its bed, home again by anchorArrive, before
--   the bell) while the field is open and its bed is free; the other two stay on the row. While it
--   is away, an Assets.Ui.TrolleyCard ("Back for the bell", Copy TrolleyAway) shows on its
--   trolley's Cart (Hub.GrowerTrolleys, by GrowerIndex). A bed taken mid-trip fades it home.
-- - The walk: Folk.WalkAnimationId, played at the ground speed / the rig's WalkStudsPerSecond
--   (Folk.WalkAnimStudsPerSecond without it), so the feet never slide, at AnimationPriority
--   Movement over Idle (Core, still playing under it): at one priority the two blended, the soles
--   sank and the feet skated (playtest 154 #1). An emote (Core) does not show over the walk, so a
--   walker greets with its head glance (S5) and spends no wave (decision 30). Walkers face their
--   way (FolkRules turns them through corners); the child trails the parent on the same line and
--   steps aside where the two would meet (CHILD_* below; FolkRules' follower crosses its leader
--   at a there-and-back and at a pair walk past a standing leader).
-- - Tiers (B7), ranked once a second by camera distance: Near (within Folk.NearStuds, on screen:
--   every track, glances, waves, lines), Mid (to Folk.FarStuds, or off screen: Idle and the walk),
--   Far (a clone fades out and parks, an adopted rig's tracks stop). At most
--   Folk.MaxAnimatedOnScreen rigs animate on screen with the host and the keeper (the farthest
--   stop first), at most Folk.MaxWalking walkers move every frame (the rest once a second) and at
--   most Folk.MaxTurning people turn at once (the rest wait their turn); every frame's moves go in
--   one workspace:BulkMoveTo of the roots.
-- - Noticing (B4): a standing person in the Near tier turns to the player inside
--   Folk.GlanceStuds and Folk.GlanceConeDegrees of its facing (a tender within
--   Folk.TendNoticeStuds, any direction), holds Folk.GlanceSeconds and turns back, at most once
--   per Folk.GlanceRepeatSeconds; the glance's first wave per Folk.WaveRepeatSeconds plays Wave
--   (a walker turns its head instead, decision 30), never two folk waves within
--   Folk.WaveGapSeconds. A walker whose next Folk.YieldStuds pass within Folk.YieldStuds of the
--   character eases up to Folk.YieldSideStuds aside and back. FolkTalk hears of every notice.
-- - Head glances (S5): a Near-tier walker that sees the player ahead within Folk.GlanceStuds also
--   turns its head to the player, at most once per Folk.GlanceRepeatSeconds: its Head.Neck's
--   Transform eases at Folk.HeadTurnDegrees per Motion.SettleSeconds to the player's bearing (at
--   most HeadTurnDegrees), holds Folk.GlanceSeconds while the player stays within GlanceStuds in
--   front of it, and eases back to rest. It goes over the Animator's pose after the animation
--   step (RunService.PreSimulation); a frame the Animator did not evaluate (EvaluationThrottled)
--   keeps its last pose, the turn already in it, and is skipped, so the turn never compounds.
--   A walker the player asks (FolkTalk's tap: turnToward) answers with the same glance, started
--   past GlanceRepeatSeconds and held for Motion.SettleSeconds + the answer's seconds; play()
--   plays no emote on a walker, and canAnswer tells FolkTalk whether its head can turn to the
--   player now (decision 31).
-- - Reactions: FairLife.onWatch turns standing folk within Folk.ReactStuds of a landing to watch
--   it for Npc.WatchSeconds; FairLife.onCheer cheers them, staggered by up to
--   Folk.CheerStaggerSeconds (the child CHILD_CHEER_DELAY after its parent): "Podium" the gathered
--   crowd and the growers, "Best" the Folk.BestCheerers nearest standers to the scale and the
--   nearest grower (FolkTalk says its line), "Record" everyone shown; the player's tend (Prize
--   section, PrizeTendsToday rising) cheers a standing grower within Folk.TendCheerStuds.
-- - The gathering: from the call (the bell at Contest.LanternAtShare's last share of the round)
--   the gathered crowd turns to the PodiumMark and holds, turning back to the scale just before
--   it leaves at anchorLeave.
-- - Acts at stands (handoff 4.1): Point plays Point on arrival; Chat plays the parent's Point and
--   the child's Wave in turn every Folk.ChatGestureEverySeconds; Tend plays Point every
--   Folk.TendPointEverySeconds and at the grower's own tend (GrowerBeds.onTend).
-- - Halloween (S4): in the Halloween dressing each clone wears its template's costume hat
--   (Assets.People.<template>CostumeHat, report 141 section 2's recipe) with its everyday hats set
--   aside, and swaps back when the dressing ends; its badge refits to the hat it wears. The adopted
--   rigs' costume hats stay SeasonService's (FairLife refits their badges).
-- Hooks on Workspace.ClientFx.People: Shown, Animated, Walking, Gathered, LastNotice, LastCheer;
-- on each person FolkId, FolkState ("Walk", "Pause", "Linger", "Tend", "Gather", "Home",
-- "Parked") and FolkTier ("Near", "Mid", "Far"). Every CFrame here is client-local: no other
-- player sees it and the server never moves these rigs.
-- Drop 4.1.3 (buglist #94, experience handoff 200 H8): a person's badge stands aside while it meets
-- the speaker's line or the Say hello target (FolkTalk.onRender sets tagAsideUntil), so a fade
-- that runs meanwhile keeps it hidden until then.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ContestRound = require(ReplicatedStorage.Shared.ContestRound)
local FolkRules = require(ReplicatedStorage.Shared.FolkRules)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local GrowerBeds = require(script.Parent.GrowerBeds)

type FolkPerson = Content.FolkPerson
type Timeline = FolkRules.Timeline
type Pose = FolkRules.Pose
type Mark = FolkRules.Mark
type Npc = FairLife.Npc

-- A standing person's turn toward a point: it waits for a turning slot (Folk.MaxTurning), turns in
-- over Motion.SettleSeconds from the yaw it shows, holds, and turns back to its own yaw from backAt
-- (a gather turn from its round time untilTau).
type Turn = {
	kind: string,
	yaw: number,
	hold: number,
	untilTau: number?,
	startAt: number?,
	fromYaw: number,
	backAt: number,
}

type Fade = { from: number, to: number, startAt: number, done: (() -> ())? }

-- One step's clock: the round time, whether the routines run, the step's seconds, os.clock and the
-- player's character (nil without one).
type Clock = { tau: number, live: boolean, dt: number, now: number, player: Vector3? }

-- A hat a clone wears (report 141 section 2): the Accessory, its Handle and the Handle's CFrame in
-- the head's space.
type Hat = { accessory: Accessory, handle: BasePart, offset: CFrame }

-- A clone's Halloween costume (S4): the costume hat it wears in the dressing, the everyday hats it
-- sets aside meanwhile, and whether it is dressed.
type Costume = { hat: Hat, everyday: { Hat }, worn: boolean }

export type Person = {
	id: string,
	row: FolkPerson,
	model: Model,
	root: BasePart,
	head: BasePart?,
	neck: AnimationConstraint?, -- Head.Neck: its Transform turns the head (S5)
	adopted: boolean,
	npc: Npc?,
	animator: Animator?,
	tracks: { [string]: AnimationTrack },
	tracksLoaded: boolean,
	phased: boolean,
	walkNatural: number,
	lift: number,
	visuals: { BasePart | Decal },
	badge: BillboardGui?,
	tagAsideUntil: number, -- Drop 4.1.3 (#94): its badge stands aside until this os.clock()
	costume: Costume?, -- a clone's Halloween costume (S4)
	trolleyCard: SurfaceGui?, -- a rota grower's "Back for the bell" card (S1)
	leader: Person?,
	routes: { [string]: Timeline },
	routeId: string,
	homeFeet: Vector3,
	homeYaw: number,
	-- live
	tier: string,
	still: boolean, -- over the on-screen animation cap: shown and moving, no track
	everyFrame: boolean,
	parked: boolean,
	alpha: number,
	fade: Fade?,
	switching: boolean,
	pose: Pose?,
	feet: Vector3,
	yaw: number,
	placed: CFrame?,
	state: string,
	turn: Turn?,
	yieldAxis: Vector3?,
	yieldAmount: number,
	sideAxis: Vector3?,
	sideAmount: number,
	roomAmount: number,
	offset: Vector3,
	arrivedStep: number,
	nextGestureAt: number,
	chatTurn: boolean,
	lastGlanceAt: number,
	lastWaveAt: number,
	headYaw: number, -- S5: the head's turn over the walk's pose, radians (0: at rest)
	headUntil: number, -- the head glance's end (os.clock; 0 when none runs)
	headAt: number, -- the head step's last os.clock
	lastHeadAt: number, -- the last head glance's start
	neckBase: CFrame?, -- the pose under the last turn the head step wrote ...
	neckWritten: CFrame?, -- ... and the Transform it wrote (both nil at rest)
	walking: boolean,
	onScreen: boolean,
	distance: number,
}

local Folk = Balance.Folk
local Motion = Balance.Motion
local Contest = Balance.Contest
local NpcTuning = Balance.Npc
local Attr = Content.Attributes
local Kinds = FolkRules.Kinds

local ROLE_FAIRGOER = "Fairgoer" -- FairLife's role of the four Hub fairgoers it releases
local ROLE_HOST, ROLE_KEEPER = "Host", "Keeper"
local ASSETS, PEOPLE = "Assets", "People"
local ROOT, HEAD = "HumanoidRootPart", "Head"
local NECK = "Neck" -- the head's AnimationConstraint, UpperTorso to Head (S5)
local ANIMATION_FORMAT = "rbxassetid://%d"
local TRACK_IDLE, TRACK_WALK = "Idle", "Walk"
local EMOTE_WAVE, EMOTE_CHEER, EMOTE_POINT = "Wave", "Cheer", "Point"
local TRACK_FADE_SECONDS = 0.2 -- the walk blends in and out over this
local TIER = table.freeze({ Near = "Near", Mid = "Mid", Far = "Far" })
local STATE = table.freeze({
	Walk = "Walk",
	Pause = "Pause",
	Linger = "Linger",
	Tend = "Tend",
	Gather = "Gather",
	Home = "Home",
	Parked = "Parked",
})
local MARK_GATHER = "Gather" -- a FolkMark's Kind: an anchor there is a gather spot
local ACT_POINT, ACT_CHAT, ACT_TEND = "Point", "Chat", "Tend"
local TURN_GLANCE, TURN_WATCH, TURN_GATHER, TURN_ASKED = "Glance", "Watch", "Gather", "Asked"
-- A turn request replaces a turn of its rank or below: the player's own request (Asked) holds over
-- the person's notice glance for its line (review 161 #1); a landing and the gathering still win.
local TURN_RANK: { [string]: number } =
	table.freeze({ Glance = 1, Asked = 2, Watch = 3, Gather = 4 })
local CHEER_PODIUM, CHEER_BEST, CHEER_RECORD, CHEER_TEND = "Podium", "Best", "Record", "Tend"
local REACT_NOTICE, REACT_BEST = "Notice", "Best"
local PODIUM_MARK_PATH = { "Hub", "Podium", "PodiumMark" }
local SCALE_PATH = { "Hub", "WeighStage", "ScalePlatform" }
local HALLOWEEN = "halloween" -- the Content.Seasons dressing window of Halloween week (S4)
local COSTUME_SUFFIX = "CostumeHat" -- Assets.People.<template>CostumeHat, beside each template
local HANDLE, HAT_ATTACHMENT = "Handle", "HatAttachment"
local HAT_CONSTRAINT = "AccessoryRigidConstraint" -- a hat's RigidConstraint (report 141 section 2)
local HEAD_OFFSET = "HeadOffset" -- a costume hat's attribute: its Handle in the head's space
local ASSETS_UI, TROLLEY_CARD = "Ui", "TrolleyCard" -- Assets.Ui.TrolleyCard (S1, handoff 143 3.4)
local TROLLEYS_PATH = { "Hub", "GrowerTrolleys" } -- Trolley1..3 by GrowerIndex (report 141 s. 9)
local CART, CARD, LABEL = "Cart", "Card", "Label"
local TROLLEY_CARD_FORMAT = "TrolleyCard_%s"
local COPY_TROLLEY_AWAY = "TrolleyAway" -- "Back for the bell"
-- The gathering (handoff 143 4.3): the crowd turns to the PodiumMark at the call (Podium's bell at
-- Contest.LanternAtShare's last share of the round, 540 of 600) and back before it leaves.
local GATHER_TURN_SHARE = Contest.LanternAtShare[#Contest.LanternAtShare]
local CHILD_CHEER_DELAY = 0.2 -- handoff 143 4.3: the child cheers a beat after its parent
-- The child's room (FolkRules' follower trails on the leader's own line, so it walks through the
-- parent where the line turns back on itself, cuts close at corners and passes it at a pair walk).
-- Head-on (facings below CHILD_HEAD_ON_DOT) it eases aside, away from the parent on an axis fixed
-- for the pass, by up to Folk.YieldSideStuds as their head-on gap over the next
-- CHILD_LOOK_SECONDS falls from CHILD_CLEAR_STUDS to CHILD_TOUCH_STUDS; otherwise it is pushed out
-- to CHILD_ROOM_STUDS from the parent. Both ease at the yield's rate (Folk.YieldSideStuds per
-- Motion.SettleSeconds). Measured on the family route at 60 Hz: under 1.9 studs only once a round,
-- for 0.2 s (1.53), where FolkRules alone reaches 0.07.
local CHILD_LOOK_SECONDS = 0.8
local CHILD_LOOK_SAMPLES = 3
local CHILD_CLEAR_STUDS = 2.4 -- below the trail gap (Folk.GroupGapStuds 2.5): no step at a stop
local CHILD_TOUCH_STUDS = 1
local CHILD_HEAD_ON_DOT = -0.5
local CHILD_ROOM_STUDS = 2 -- report 145 3.6: two bodies need 2 studs
local MIN_SPEED = 0.1 -- a slower walker's look ahead uses this speed
local MIN_DT = 1e-3 -- a frame's seconds, at least, for the sidestep's speed
local SECOND = 1 -- the once-a-second step's seconds
local PLACE_EPSILON = 1e-3 -- a root closer than this to its last placing is left where it is
local YAW_EPSILON = 1e-4
local TURN = 2 * math.pi

local FairFolk = {}

local _folder: Folder? = nil
local _people: { Person } = {}
local _byId: { [string]: Person } = {}
local _markKinds: { [string]: string } = {}
local _podiumMark: BasePart? = nil
local _scale: BasePart? = nil
local _reactionHandlers: { (Person, string) -> () } = {}
local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}
local _rng = Random.new()
local _lastFolkWave = -math.huge
local _lastTends = -1 -- the player's PrizeTendsToday last read (-1: not read yet)
local _rotaId: string? = nil -- the FairFolk id of this round's walking grower (S1)
local _warned: { [string]: boolean } = {}
local _handlerWarned = false
local _isStudio = RunService:IsStudio()

-- Small helpers --------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("FairFolk: " .. message)
	end
end

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

local function facing(yaw: number): Vector3
	return Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
end

local function leftOf(yaw: number): Vector3
	return Vector3.new(-math.cos(yaw), 0, math.sin(yaw))
end

local function turnYaw(from: number, to: number, alpha: number): number
	local delta = (to - from + math.pi) % TURN - math.pi
	return from + delta * math.clamp(alpha, 0, 1)
end

local function easeOut(alpha: number): number
	local a = math.clamp(alpha, 0, 1)
	return 1 - (1 - a) * (1 - a)
end

local function smooth(alpha: number): number
	local a = math.clamp(alpha, 0, 1)
	return a * a * (3 - 2 * a)
end

local function between(range: { number }): number
	return _rng:NextNumber(range[1], range[2])
end

local function approach(value: number, target: number, step: number): number
	if value < target then
		return math.min(target, value + step)
	end
	return math.max(target, value - step)
end

local function setHook(name: string, value: any)
	local folder = _folder
	if folder then
		ClientState.setHook(folder, name, value)
	end
end

-- The round clock -----------------------------------------------------------------------------

-- The weigh-off round's bounds at now: ContestStartsAt and ContestEndsAt, or ContestRound.bounds
-- while they read 0 at boot.
local function roundBounds(now: number): (number, number)
	local contest = ClientState.contest()
	local startsAt, endsAt = contest.startsAt, contest.endsAt
	if startsAt <= 0 or endsAt <= startsAt then
		startsAt, endsAt = ContestRound.bounds(now, Contest.RoundSeconds, Contest.OffsetSeconds)
	end
	return startsAt, endsAt
end

-- The weigh-off round's time now (with Studio's DevRoundOffset) and whether the routines run: a
-- round of Contest.RoundSeconds (Studio's short rounds hold everyone at its anchor).
local function roundClock(): (number, boolean)
	local now = ClientState.serverNow()
	local startsAt, endsAt = roundBounds(now)
	local offset = 0
	local folder = _folder
	if _isStudio and folder then
		offset = ClientState.finite(folder:GetAttribute(Attr.DevRoundOffset)) or 0
	end
	return now - startsAt + offset, endsAt - startsAt == Contest.RoundSeconds
end

-- The FairFolk id of the grower who walks its rota route this round (S1), or nil.
local function rotaNow(): string?
	local startsAt = roundBounds(ClientState.serverNow())
	return FolkRules.rotaFor(FolkRules.roundIndex(startsAt))
end

-- Whether the Prize Pumpkin Field has opened (SeasonService's rule: any season's openAt has come).
local function fieldOpen(): boolean
	local t = ClientState.seasonNow()
	for _, row in Content.Seasons do
		if t >= row.openAt then
			return true
		end
	end
	return false
end

-- Poses -----------------------------------------------------------------------------------------

local function timelineOf(person: Person): Timeline?
	local leader = person.leader
	local id = if leader then leader.routeId else person.routeId
	return if id ~= "" then person.routes[id] else nil
end

-- The round time a held person stands at: the middle of its anchor's stand.
local function heldTau(timeline: Timeline): number
	return (timeline.anchorArrive + timeline.roundSeconds + timeline.anchorLeave) / 2
end

-- Where the person stands by its route at tau (nil without a route: it stays home).
local function routePose(person: Person, tau: number, live: boolean): Pose?
	local timeline = timelineOf(person)
	if timeline == nil then
		return nil
	end
	local at = if live then tau else heldTau(timeline)
	return FolkRules.poseAt(timeline, at, if person.leader then Folk.GroupGapStuds else nil)
end

local function stateOf(person: Person): string
	if person.parked then
		return STATE.Parked
	end
	local pose = person.pose
	if pose == nil then
		return STATE.Home
	end
	local kind = pose.kind
	if kind == Kinds.Walk then
		return STATE.Walk
	elseif kind == Kinds.Pause then
		return STATE.Pause
	elseif kind == Kinds.Linger then
		return STATE.Linger
	elseif kind == Kinds.Tend then
		return STATE.Tend
	end
	local timeline = timelineOf(person)
	local route = if timeline then Content.FolkRouteById[timeline.id] else nil
	local anchor = if route then route.steps[1] else nil
	local mark = if anchor
		then (if person.leader then anchor.pairMark else nil) or anchor.mark
		else nil
	return if mark and _markKinds[mark] == MARK_GATHER then STATE.Gather else STATE.Home
end

-- Tracks ----------------------------------------------------------------------------------------

local function loadTrack(person: Person, name: string, id: number): AnimationTrack?
	local animator = person.animator
	if animator == nil then
		return nil
	end
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = string.format(ANIMATION_FORMAT, id)
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if not ok or track == nil then
		warnOnce("track" .. name, "the " .. name .. " animation did not load: " .. tostring(track))
		return nil
	end
	return track
end

-- A clone's tracks load once it is in the workspace (an Animator outside it cannot load); an
-- adopted rig keeps FairLife's and adds the walk.
local function ensureTracks(person: Person)
	if person.tracksLoaded then
		return
	end
	person.tracksLoaded = true
	if not person.adopted then
		for name, id in Balance.NpcAnimations do
			local track = loadTrack(person, name, id)
			if track then
				person.tracks[name] = track
				if name ~= TRACK_IDLE then
					track.Looped = false
					track.DidLoop:Connect(function()
						track:Stop()
					end)
				end
			end
		end
	end
	local walk = loadTrack(person, TRACK_WALK, Folk.WalkAnimationId)
	if walk then
		walk.Looped = true
		walk.Priority = Enum.AnimationPriority.Movement -- over Idle, never blended with it (154 #1)
		person.tracks[TRACK_WALK] = walk
	end
end

local function startIdle(person: Person)
	local idle = person.tracks[TRACK_IDLE]
	if idle and not idle.IsPlaying then
		idle.Looped = true
		idle:Play()
		person.phased = false
	end
end

-- Idle starts at its own random point once its animation has loaded (FairLife's #14).
local function phaseIdle(person: Person)
	local idle = person.tracks[TRACK_IDLE]
	if idle == nil then
		person.phased = true
	elseif idle.IsPlaying and idle.Length > 0 then
		idle.TimePosition = _rng:NextNumber(0, idle.Length)
		person.phased = true
	end
end

local function stopTracks(person: Person, keepIdle: boolean)
	for name, track in person.tracks do
		if track.IsPlaying and not (keepIdle and (name == TRACK_IDLE or name == TRACK_WALK)) then
			track:Stop(TRACK_FADE_SECONDS)
		end
	end
	if not keepIdle then
		person.walking = false
	end
end

local function animates(person: Person): boolean
	return not person.parked and not person.still and person.tier ~= TIER.Far
end

-- An emote over Idle, in the Near tier only (Mid plays Idle and the walk).
local function emote(person: Person, name: string): boolean
	local track = person.tracks[name]
	if track == nil or person.tier ~= TIER.Near or not animates(person) then
		return false
	end
	track.Looped = false
	track:Play()
	return true
end

-- Fades and parking --------------------------------------------------------------------------

local function setAlpha(person: Person, alpha: number)
	person.alpha = alpha
	for _, visual in person.visuals do
		visual.LocalTransparencyModifier = alpha
	end
	local badge = person.badge
	if badge then
		badge.Enabled = alpha < 1 and os.clock() >= person.tagAsideUntil -- aside for #94 (H8)
	end
end

local function fadeTo(person: Person, to: number, done: (() -> ())?)
	person.fade = { from = person.alpha, to = to, startAt = os.clock(), done = done }
end

local function place(person: Person, frame: CFrame)
	person.placed = frame
	table.insert(_moveParts, person.root)
	table.insert(_moveFrames, frame)
end

local function frameOf(person: Person): CFrame
	local feet = person.feet + person.offset
	return CFrame.new(feet + Vector3.new(0, person.lift, 0)) * CFrame.Angles(0, person.yaw, 0)
end

local function park(person: Person)
	if person.adopted or person.parked then
		return
	end
	person.parked = true
	stopTracks(person, false)
	person.model.Parent = nil
end

local function unpark(person: Person)
	if not person.parked then
		return
	end
	person.parked = false
	setAlpha(person, 1)
	local frame = frameOf(person)
	person.model:PivotTo(frame) -- every part, so the rig arrives whole
	person.placed = frame
	person.model.Parent = _folder
	ensureTracks(person)
	startIdle(person)
	fadeTo(person, 0, nil)
end

-- Turns -----------------------------------------------------------------------------------------

local function requestTurn(
	person: Person,
	kind: string,
	point: Vector3,
	hold: number,
	untilTau: number?
)
	local current = person.turn
	if current and TURN_RANK[current.kind] > TURN_RANK[kind] then
		return
	end
	local offset = flat(point - person.feet)
	if offset.Magnitude < PLACE_EPSILON then
		return
	end
	person.turn = {
		kind = kind,
		yaw = yawOf(offset),
		hold = hold,
		untilTau = untilTau,
		startAt = nil,
		fromYaw = person.yaw,
		backAt = math.huge,
	}
end

-- Whether a started turn is turning in or back at now (a held turn is not).
local function turning(turn: Turn?, now: number): boolean
	local startAt = if turn then turn.startAt else nil
	if turn == nil or startAt == nil then
		return false
	end
	local settle = Motion.SettleSeconds
	return now < startAt + settle or (now >= turn.backAt and now < turn.backAt + settle)
end

-- The yaw a turn shows at now over the person's own yaw (base), or nil without one. A person who
-- walks on drops a turn still waiting for its slot and turns back from where it faces.
local function turnedYaw(person: Person, base: number, now: number, moving: boolean): number?
	local turn = person.turn
	if turn == nil then
		return nil
	end
	if turn.startAt == nil then
		if moving then
			person.turn = nil
		end
		return nil
	end
	local settle = Motion.SettleSeconds
	if moving and now < turn.backAt then
		turn.yaw = person.yaw
		turn.startAt = now - settle
		turn.backAt = now
	end
	local startAt = turn.startAt :: number
	if now < startAt + settle then
		return turnYaw(turn.fromYaw, turn.yaw, easeOut((now - startAt) / settle))
	elseif now < turn.backAt then
		return turn.yaw
	elseif now < turn.backAt + settle then
		return turnYaw(turn.yaw, base, easeOut((now - turn.backAt) / settle))
	end
	person.turn = nil
	return nil
end

-- Head glances (S5) ------------------------------------------------------------------------------

-- A walker that sees the player ahead turns its head to the player (notice), at most once per
-- Folk.GlanceRepeatSeconds.
local function glanceHead(person: Person, now: number)
	if person.neck == nil or now - person.lastHeadAt < Folk.GlanceRepeatSeconds then
		return
	end
	person.lastHeadAt = now
	person.headUntil = now + Motion.SettleSeconds + Folk.GlanceSeconds
	person.headAt = now
end

-- The player asked a walker (FolkTalk's tap, decision 31): its head answers with the same glance,
-- started past Folk.GlanceRepeatSeconds and held for Motion.SettleSeconds + seconds.
local function answerHead(person: Person, now: number, seconds: number)
	person.lastHeadAt = now
	person.headUntil = now + Motion.SettleSeconds + seconds
	person.headAt = now
end

-- Whether the person walks as the head glance reads it: on a moving pose, its walk playing, under
-- the animation cap.
local function walksNow(person: Person): boolean
	local pose = person.pose
	return pose ~= nil and pose.moving and person.walking and not person.still
end

-- Whether a walker's head can turn to point: in the Near tier, point within Folk.GlanceStuds in
-- front of it (Folk.HeadTurnDegrees then limits the turn).
local function headReaches(person: Person, point: Vector3): boolean
	local toPoint = flat(point - person.root.Position)
	return person.tier == TIER.Near
		and toPoint.Magnitude <= Folk.GlanceStuds
		and facing(person.yaw):Dot(toPoint) > 0
end

-- The head's turn wanted now (radians from the walker's way, within limit): toward the player
-- while the glance runs and the player stays within Folk.GlanceStuds in front of a Near-tier
-- walker that animates; 0 otherwise, and the glance is over.
local function headTarget(person: Person, player: Vector3?, now: number, limit: number): number
	if
		player == nil
		or now >= person.headUntil
		or not walksNow(person)
		or not headReaches(person, player)
	then
		person.headUntil = 0
		return 0
	end
	local toPlayer = flat(player - person.root.Position)
	local bearing = turnYaw(person.yaw, yawOf(toPlayer), 1) - person.yaw -- -pi..pi
	return math.clamp(bearing, -limit, limit)
end

-- One person's head after the animation step: its turn eases toward headTarget at
-- Folk.HeadTurnDegrees per Motion.SettleSeconds, written over the Animator's pose (or, for a neck
-- no playing track keys, over the pose under the last turn). A frame the Animator did not evaluate
-- keeps its last pose, the turn already in it, and is skipped.
local function stepHead(person: Person, player: Vector3?, now: number)
	local neck, animator = person.neck, person.animator
	if neck == nil or animator == nil or (person.headYaw == 0 and person.headUntil <= now) then
		return
	end
	if animator.EvaluationThrottled then
		return
	end
	local current = neck.Transform
	local written = person.neckWritten
	local base = if written and current == written then person.neckBase or current else current
	local limit = math.rad(Folk.HeadTurnDegrees)
	local elapsed = math.min(now - person.headAt, Motion.SettleSeconds)
	person.headAt = now
	local target = headTarget(person, player, now, limit)
	person.headYaw = approach(person.headYaw, target, limit / Motion.SettleSeconds * elapsed)
	local rest = person.headYaw == 0
	neck.Transform = if rest then base else base * CFrame.Angles(0, person.headYaw, 0)
	person.neckBase = if rest then nil else base
	person.neckWritten = if rest then nil else neck.Transform -- as the joint holds it
end

-- After the animation step, before physics: the walkers' head glances.
local function onSimulation()
	local root = ClientState.root()
	local player = if root then root.Position else nil
	local now = os.clock()
	for _, person in _people do
		stepHead(person, player, now)
	end
end

-- People -----------------------------------------------------------------------------------------

local function sayNotice(person: Person, kind: string)
	for _, handler in _reactionHandlers do
		local ok, err = pcall(handler, person, kind)
		if not ok and not _handlerWarned then
			_handlerWarned = true
			warn("FairFolk: a reaction handler failed: " .. tostring(err))
		end
	end
end

local function wave(person: Person, now: number): boolean
	if
		now - person.lastWaveAt < Folk.WaveRepeatSeconds
		or now - _lastFolkWave < Folk.WaveGapSeconds
	then
		return false
	end
	if emote(person, EMOTE_WAVE) then
		person.lastWaveAt = now
		_lastFolkWave = now
		return true
	end
	return false
end

-- Whether the child and its parent walk into each other (facings below CHILD_HEAD_ON_DOT).
local function headOn(child: Pose, leader: Pose): boolean
	return child.moving
		and leader.moving
		and facing(child.yaw):Dot(facing(leader.yaw)) < CHILD_HEAD_ON_DOT
end

-- The child's sidestep: how far aside it wants to be (0..1 of Folk.YieldSideStuds) from the
-- closest head-on gap to its parent over the next CHILD_LOOK_SECONDS, so it starts to make room
-- before the parent turns back into it.
local function childWant(timeline: Timeline, tau: number): number
	local closest = math.huge
	for k = 0, CHILD_LOOK_SAMPLES do
		local at = tau + CHILD_LOOK_SECONDS * k / CHILD_LOOK_SAMPLES
		local child = FolkRules.poseAt(timeline, at, Folk.GroupGapStuds)
		local leader = FolkRules.poseAt(timeline, at)
		if headOn(child, leader) then
			closest = math.min(closest, flat(child.position - leader.position).Magnitude)
		end
	end
	return smooth((CHILD_CLEAR_STUDS - closest) / (CHILD_CLEAR_STUDS - CHILD_TOUCH_STUDS))
end

-- This frame's offset from the route line: the child's sidestep and a walker's yield to the
-- player's character, each eased at Folk.YieldSideStuds per Motion.SettleSeconds.
local function offsetOf(
	person: Person,
	tau: number,
	live: boolean,
	dt: number,
	player: Vector3?
): Vector3
	local pose = person.pose
	local rate = Folk.YieldSideStuds / Motion.SettleSeconds * dt
	local timeline = timelineOf(person)
	local leader = person.leader
	local leaderPose = if leader then leader.pose else nil
	local offset = Vector3.zero
	if pose and leaderPose and timeline and live then
		-- the child: aside (a frozen axis) where it would walk head-on into its parent, and
		-- pushed out to CHILD_ROOM_STUDS from it otherwise (corners, pair walks past it)
		local sideWant = childWant(timeline, tau)
		if sideWant > 0 and person.sideAxis == nil then
			local axis = leftOf(pose.yaw)
			local fromLeader = flat(pose.position - leaderPose.position)
			person.sideAxis = if axis:Dot(fromLeader) < 0 then -axis else axis
		end
		person.sideAmount = approach(person.sideAmount, sideWant * Folk.YieldSideStuds, rate)
		local sideAxis = person.sideAxis
		if sideAxis then
			offset += sideAxis * person.sideAmount
		end
		local away = flat(pose.position + offset - leaderPose.position)
		local gap = away.Magnitude
		local room = if headOn(pose, leaderPose) then 0 else math.max(0, CHILD_ROOM_STUDS - gap)
		person.roomAmount = approach(person.roomAmount, room, rate)
		if gap > PLACE_EPSILON then
			offset += away.Unit * person.roomAmount
		end
	else
		person.sideAmount = approach(person.sideAmount, 0, rate)
		person.roomAmount = 0
		local sideAxis = person.sideAxis
		if sideAxis then
			offset += sideAxis * person.sideAmount
		end
	end
	if person.sideAmount <= 0 then
		person.sideAxis = nil
	end
	local yieldWant = 0
	if pose and pose.moving and player and timeline and live then
		local here = flat(pose.position)
		local target = flat(player)
		if (target - here).Magnitude <= Folk.YieldStuds * 2 + Folk.YieldSideStuds then
			local soon = tau + Folk.YieldStuds / math.max(pose.speed, MIN_SPEED)
			local ahead =
				FolkRules.poseAt(timeline, soon, if leader then Folk.GroupGapStuds else nil)
			local finish = flat(ahead.position)
			local span = finish - here
			local share = if span.Magnitude > 0
				then math.clamp((target - here):Dot(span) / span:Dot(span), 0, 1)
				else 0
			if (here + span * share - target).Magnitude < Folk.YieldStuds then
				yieldWant = Folk.YieldSideStuds
				if person.yieldAxis == nil then
					local axis = leftOf(pose.yaw)
					person.yieldAxis = if axis:Dot(here - target) < 0 then -axis else axis
				end
			end
		end
	end
	person.yieldAmount = approach(person.yieldAmount, yieldWant, rate)
	local yieldAxis = person.yieldAxis
	if yieldAxis then
		offset += yieldAxis * person.yieldAmount
	end
	if person.yieldAmount <= 0 then
		person.yieldAxis = nil
	end
	return offset
end

-- The walk track at the person's ground speed: the route's speed and the sidestep's.
local function stepWalk(person: Person, moving: boolean, speed: number)
	local walk = person.tracks[TRACK_WALK]
	if walk == nil then
		return
	end
	if moving and animates(person) then
		if not person.walking then
			person.walking = true
			walk:Play(TRACK_FADE_SECONDS)
		end
		walk:AdjustSpeed(speed / person.walkNatural)
	elseif person.walking then
		person.walking = false
		walk:Stop(TRACK_FADE_SECONDS)
	end
end

-- One person this frame: its pose, offset and turn; moved when it has changed. slots counts the
-- turns that may still start this frame (Folk.MaxTurning less those turning now).
local function stepPerson(person: Person, clock: Clock, slots: { number }): boolean
	local now = clock.now
	local pose = routePose(person, clock.tau, clock.live)
	person.pose = pose
	local moving = pose ~= nil and pose.moving
	local before = person.offset
	person.feet = if pose then pose.position else person.homeFeet
	person.offset = offsetOf(person, clock.tau, clock.live, clock.dt, clock.player)
	local base = if pose then pose.yaw else person.homeYaw
	local turn = person.turn
	if turn and turn.startAt == nil and not moving and slots[1] > 0 then
		slots[1] -= 1
		turn.startAt = now
		turn.fromYaw = person.yaw
		turn.backAt = if turn.untilTau then math.huge else now + Motion.SettleSeconds + turn.hold
	end
	person.yaw = turnedYaw(person, base, now, moving) or base
	local drift = (person.offset - before).Magnitude / math.max(clock.dt, MIN_DT)
	local speed = if moving and pose then math.sqrt(pose.speed * pose.speed + drift * drift) else 0
	stepWalk(person, moving, speed)
	local frame = frameOf(person)
	local placed = person.placed
	if placed and (placed.Position - frame.Position).Magnitude < PLACE_EPSILON then
		local _, placedYaw = placed:ToOrientation()
		local _, frameYaw = frame:ToOrientation()
		if math.abs(turnYaw(placedYaw, frameYaw, 1) - placedYaw) < YAW_EPSILON then
			return moving
		end
	end
	place(person, frame)
	return moving
end

-- The turns that may start now: Folk.MaxTurning less the people turning in or back, written into
-- slots (one cell, reused, so the frame step allocates no table for it).
local function turnSlots(now: number, slots: { number }): { number }
	local busy = 0
	for _, person in _people do
		if turning(person.turn, now) then
			busy += 1
		end
	end
	slots[1] = Folk.MaxTurning - busy
	return slots
end

local _frameClock: Clock = { tau = 0, live = false, dt = 0, now = 0, player = nil }
local _frameSlots: { number } = { 0 }

-- Every frame: fades, poses, sidesteps, yields and turns, in one BulkMoveTo.
function FairFolk.onRender(dt: number)
	if #_people == 0 then
		return
	end
	local now = os.clock()
	local tau, live = roundClock()
	local root = ClientState.root()
	local clock = _frameClock
	clock.tau, clock.live, clock.dt, clock.now = tau, live, dt, now
	clock.player = if root then root.Position else nil
	local slots = turnSlots(now, _frameSlots)
	table.clear(_moveParts)
	table.clear(_moveFrames)
	for _, person in _people do
		local fade = person.fade
		if fade then
			local alpha = math.clamp((now - fade.startAt) / NpcTuning.FadeSeconds, 0, 1)
			setAlpha(person, fade.from + (fade.to - fade.from) * alpha)
			if alpha >= 1 then
				person.fade = nil
				if fade.done then
					fade.done()
				end
			end
		end
		if not person.parked and person.everyFrame then
			stepPerson(person, clock, slots)
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Halloween for the clones (S4) ----------------------------------------------------------------

-- A hat goes on as report 141 section 2 wears one: its Handle at the head's CFrame times its
-- offset, its constraint's Attachment1 on the head's HatAttachment, then into the rig.
local function putOn(person: Person, hat: Hat)
	local head = person.head
	local attachment = if head then head:FindFirstChild(HAT_ATTACHMENT) else nil
	if head == nil or attachment == nil or not attachment:IsA("Attachment") then
		return
	end
	hat.handle.CFrame = head.CFrame * hat.offset
	local constraint = hat.accessory:FindFirstChild(HAT_CONSTRAINT, true)
	if constraint and constraint:IsA("RigidConstraint") then
		constraint.Attachment1 = attachment
	end
	hat.accessory.Parent = person.model
end

-- In the Halloween dressing a clone wears its costume hat and sets its everyday hats aside (Parent
-- nil); when the dressing ends they swap back. Its badge refits to the hat it wears.
local function dress(person: Person, halloween: boolean)
	local costume = person.costume
	if costume == nil or costume.worn == halloween then
		return
	end
	costume.worn = halloween
	if halloween then
		for _, hat in costume.everyday do
			hat.accessory.Parent = nil
		end
		putOn(person, costume.hat)
	else
		costume.hat.accessory.Parent = nil
		for _, hat in costume.everyday do
			putOn(person, hat)
		end
	end
	local badge = person.badge
	if badge then
		FairLife.fitBadge(badge, person.model)
	end
end

local function hatOf(accessory: Accessory, offset: CFrame): Hat?
	local handle = accessory:FindFirstChild(HANDLE)
	if handle == nil or not handle:IsA("BasePart") then
		return nil
	end
	return { accessory = accessory, handle = handle, offset = offset }
end

-- A clone's costume: a copy of its template's costume hat (whose HeadOffset attribute places its
-- Handle in the head's space) and its everyday hats as they sit on the fresh clone. The costume
-- hat's pieces join the clone's visuals, so they fade with it whether worn or set aside.
local function costumeOf(person: Person, template: Accessory): Costume?
	local head = person.head
	local offset = template:GetAttribute(HEAD_OFFSET)
	if head == nil or typeof(offset) ~= "CFrame" then
		return nil
	end
	local hat = hatOf(template:Clone(), offset :: CFrame)
	if hat == nil then
		return nil
	end
	local everyday: { Hat } = {}
	for _, child in person.model:GetChildren() do
		local handle = if child:IsA("Accessory") then child:FindFirstChild(HANDLE) else nil
		if handle and handle:IsA("BasePart") then
			local worn = hatOf(child :: Accessory, head.CFrame:ToObjectSpace(handle.CFrame))
			if worn then
				table.insert(everyday, worn)
			end
		end
	end
	for _, descendant in hat.accessory:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(person.visuals, descendant)
		end
	end
	return { hat = hat, everyday = everyday, worn = false }
end

-- Once a second ----------------------------------------------------------------------------------

-- The route a person should walk now (and whether a player holds its bed): the rota's grower its
-- rota route while the field is open and its bed is free (S1), the other Hub growers their own;
-- Rosie and Bert their away route before the field opens or while a player holds the bed, else
-- their own.
local function wantedRoute(person: Person, open: boolean): (string, boolean)
	local row = person.row
	local rota = row.rota
	if rota and person.routes[rota] then
		local bed = GrowerBeds.bedOf(row.id)
		local taken = bed ~= nil and bed.taken
		return if open and not taken and _rotaId == row.id then rota else row.route, taken
	end
	local away = row.away
	if person.leader or away == nil or person.routes[away] == nil then
		return person.routeId, false
	end
	local bed = GrowerBeds.bedOf(row.id)
	local taken = bed ~= nil and bed.taken
	return if not open or taken then away else row.route, taken
end

-- A route changes where it and the new one both stand at the anchor (home without a route), so no
-- one jumps: a grower at home starts its rota trip only from the trip's own anchor.
local function switchRoutes(person: Person, open: boolean, tau: number, live: boolean)
	local want, taken = wantedRoute(person, open)
	if
		want == person.routeId
		or person.switching
		or (want ~= "" and person.routes[want] == nil)
	then
		return
	end
	local pose = person.pose
	local atAnchor = pose == nil or pose.kind == Kinds.Anchor or not live
	local target = person.routes[want]
	local gap = if person.leader then Folk.GroupGapStuds else nil
	local targetAtAnchor = target == nil
		or not live
		or FolkRules.poseAt(target, tau, gap).kind == Kinds.Anchor
	if (atAnchor and targetAtAnchor) or person.parked then
		person.routeId = want
	elseif taken then
		-- B2: a player took its bed mid-round: it fades out where it stands and back in on the away
		-- route, or at home for the rota's grower (FairFolk's onRender poses it there meanwhile).
		person.switching = true
		Fx.burst("DirtPuff", person.feet, nil)
		fadeTo(person, 1, function()
			person.routeId = want
			person.switching = false
			person.placed = nil
			fadeTo(person, 0, nil)
		end)
	end
end

-- The tiers, the animation cap and the per-frame walker budget.
local function rankTiers(camera: Camera, tau: number, live: boolean)
	local eye = camera.CFrame.Position
	local onScreenCount = 0
	for _, role in { ROLE_HOST, ROLE_KEEPER } do
		local model = FairLife.npc(role)
		if model then
			local _, visible = camera:WorldToViewportPoint(model:GetPivot().Position)
			if visible then
				onScreenCount += 1
			end
		end
	end
	local animated: { Person } = {}
	local walkers: { Person } = {}
	for _, person in _people do
		if person.parked then
			person.pose = routePose(person, tau, live)
			local pose = person.pose
			person.feet = if pose then pose.position else person.homeFeet
			person.yaw = if pose then pose.yaw else person.homeYaw
		end
		local center = person.feet + Vector3.new(0, person.lift, 0)
		person.distance = (center - eye).Magnitude
		local _, visible = camera:WorldToViewportPoint(center)
		person.onScreen = visible
		local tier = if person.distance > Folk.FarStuds
			then TIER.Far
			elseif person.distance <= Folk.NearStuds and visible then TIER.Near
			else TIER.Mid
		if tier ~= person.tier then
			if person.tier == TIER.Near then
				stopTracks(person, true) -- Mid and Far play no emote
			end
			person.tier = tier
		end
		if tier == TIER.Far then
			if not person.adopted and not person.parked and person.fade == nil then
				fadeTo(person, 1, function()
					park(person)
				end)
			elseif person.adopted then
				stopTracks(person, false)
			end
		else
			if person.parked then
				unpark(person)
			elseif person.fade and person.fade.to == 1 and not person.switching then
				fadeTo(person, 0, nil) -- came back before it parked
			end
			if visible then
				table.insert(animated, person)
			end
			local pose = person.pose
			if pose and pose.moving then
				table.insert(walkers, person)
			end
		end
		ClientState.setHook(person.model, Attr.FolkTier, tier)
	end
	table.sort(animated, function(a: Person, b: Person): boolean
		return a.distance < b.distance
	end)
	local allowance = Folk.MaxAnimatedOnScreen - onScreenCount
	for index, person in animated do
		local still = index > allowance
		if still and not person.still then
			stopTracks(person, false)
		end
		person.still = still
	end
	for _, person in _people do
		if person.tier ~= TIER.Far and not person.still and not person.parked then
			ensureTracks(person)
			startIdle(person)
			if not person.phased then
				phaseIdle(person)
			end
		end
	end
	table.sort(walkers, function(a: Person, b: Person): boolean
		return a.distance < b.distance
	end)
	for _, person in _people do
		local pose = person.pose
		local standing = pose == nil or not pose.moving
		person.everyFrame = standing or table.find(walkers, person) ~= nil
	end
	for index, person in walkers do
		person.everyFrame = index <= Folk.MaxWalking
	end
	return onScreenCount + math.min(#animated, math.max(allowance, 0))
end

-- A person notices the player (B4): a stander's glance, a tender looking up, a walker's head turn.
local function notice(person: Person, player: Vector3, now: number)
	local pose = person.pose
	if person.tier ~= TIER.Near or person.parked or person.switching then
		return
	end
	local toPlayer = flat(player - person.feet)
	local distance = toPlayer.Magnitude
	local ahead = distance > 0
		and facing(person.yaw):Dot(toPlayer.Unit) >= math.cos(math.rad(Folk.GlanceConeDegrees))
	if pose and pose.moving then
		if distance <= Folk.GlanceStuds and ahead then
			glanceHead(person, now)
		end
		return
	end
	local tending = pose ~= nil and pose.kind == Kinds.Tend
	local sees = (distance <= Folk.GlanceStuds and ahead)
		or (tending and distance <= Folk.TendNoticeStuds)
	if not sees or now - person.lastGlanceAt < Folk.GlanceRepeatSeconds then
		return
	end
	local turn = person.turn
	if turn and TURN_RANK[turn.kind] > TURN_RANK[TURN_GLANCE] then
		return -- the player's request (its line), the gathering and a landing keep their faces
	end
	person.lastGlanceAt = now
	requestTurn(person, TURN_GLANCE, player, Folk.GlanceSeconds, nil)
	wave(person, now)
	setHook(Attr.LastNotice, person.id)
	sayNotice(person, REACT_NOTICE)
end

-- The acts at stands (handoff 143 4.1): Point on arrival, Chat's turns, Tend's points.
local function gesture(person: Person, now: number)
	local pose = person.pose
	if pose == nil or pose.moving then
		person.arrivedStep = 0
		return
	end
	local arrived = person.arrivedStep ~= pose.stepIndex
	person.arrivedStep = pose.stepIndex
	local act = pose.act
	if arrived then
		person.nextGestureAt = now
			+ between(
				if act == ACT_TEND then Folk.TendPointEverySeconds else Folk.ChatGestureEverySeconds
			)
		if act == ACT_POINT then
			emote(person, EMOTE_POINT)
		end
		return
	end
	if now < person.nextGestureAt then
		return
	end
	if act == ACT_TEND then
		emote(person, EMOTE_POINT)
		person.nextGestureAt = now + between(Folk.TendPointEverySeconds)
	elseif act == ACT_CHAT and person.leader == nil then
		-- the parent leads the pair's turns: its Point, then the child's Wave, never together
		local child: Person? = nil
		for _, other in _people do
			if other.leader == person then
				child = other
			end
		end
		if person.chatTurn and child and child.pose and not (child.pose :: Pose).moving then
			emote(child, EMOTE_WAVE)
		else
			emote(person, EMOTE_POINT)
		end
		person.chatTurn = not person.chatTurn
		person.nextGestureAt = now + between(Folk.ChatGestureEverySeconds)
	end
end

-- The gathering: from the call the gathered crowd faces the PodiumMark, and turns back to the
-- scale just before it leaves.
local function gatherTurns(tau: number)
	local mark = _podiumMark
	if mark == nil then
		return
	end
	local roundTau = tau % Contest.RoundSeconds
	local callAt = Contest.RoundSeconds * GATHER_TURN_SHARE
	for _, person in _people do
		local timeline = timelineOf(person)
		if
			timeline
			and person.state == STATE.Gather
			and roundTau >= callAt
			and (person.turn == nil or person.turn.kind ~= TURN_GATHER)
		then
			requestTurn(
				person,
				TURN_GATHER,
				mark.Position,
				0,
				timeline.anchorLeave - Motion.SettleSeconds
			)
		end
		local turn = person.turn
		if turn and turn.kind == TURN_GATHER and turn.startAt and turn.backAt == math.huge then
			local untilTau = turn.untilTau or 0
			if roundTau >= untilTau and roundTau < callAt then
				turn.backAt = os.clock()
			end
		end
	end
end

-- Once per server second: routes, the Halloween costumes, tiers and caps, noticing, gestures, the
-- gathering, the hooks.
function FairFolk.onSecond()
	local camera = workspace.CurrentCamera
	if #_people == 0 or camera == nil then
		return
	end
	local now = os.clock()
	local tau, live = roundClock()
	local open = fieldOpen()
	local t = ClientState.seasonNow()
	local season = SeasonCalendar.seasonAt(t)
	local halloween = SeasonCalendar.dressingOn(season, HALLOWEEN, t)
	_rotaId = rotaNow()
	for _, person in _people do
		switchRoutes(person, open, tau, live)
		dress(person, halloween)
	end
	local animatedCount = rankTiers(camera, tau, live)
	local root = ClientState.root()
	local clock: Clock = {
		tau = tau,
		live = live,
		dt = SECOND,
		now = now,
		player = if root then root.Position else nil,
	}
	local slots = turnSlots(now, { 0 })
	local shown, walking, gathered = 0, 0, 0
	table.clear(_moveParts)
	table.clear(_moveFrames)
	for _, person in _people do
		if not person.everyFrame and not person.parked then
			stepPerson(person, clock, slots) -- over the walker budget: moved once a second
		end
		person.state = stateOf(person)
		if root then
			notice(person, root.Position, now)
		end
		gesture(person, now)
		if not person.parked and person.alpha < 1 then
			shown += 1
		end
		if person.state == STATE.Walk and not person.parked then
			walking += 1
		elseif person.state == STATE.Gather then
			gathered += 1
		end
		ClientState.setHook(person.model, Attr.FolkState, person.state)
		-- S1: "Back for the bell" while the rota's grower is out on its trip
		local card = person.trolleyCard
		if card then
			local pose = person.pose
			local away = person.routeId == person.row.rota
				and pose ~= nil
				and pose.kind ~= Kinds.Anchor
			if card.Enabled ~= away then
				card.Enabled = away
			end
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	gatherTurns(tau)
	setHook(Attr.Shown, shown)
	setHook(Attr.Animated, animatedCount)
	setHook(Attr.Walking, walking)
	setHook(Attr.Gathered, gathered)
end

-- Reactions ------------------------------------------------------------------------------------

local function isGrower(person: Person): boolean
	return person.row.bed > 0
end

-- Each cheers after its own stagger, the child CHILD_CHEER_DELAY after its parent.
local function cheerAll(list: { Person })
	local delays: { [Person]: number } = {}
	for _, person in list do
		if person.leader == nil then
			delays[person] = _rng:NextNumber(0, Folk.CheerStaggerSeconds)
		end
	end
	for _, person in list do
		local leader = person.leader
		if leader then
			delays[person] = (delays[leader] or _rng:NextNumber(0, Folk.CheerStaggerSeconds))
				+ CHILD_CHEER_DELAY
		end
	end
	for person, delay in delays do
		task.delay(delay, emote, person, EMOTE_CHEER)
	end
end

local function nearest(list: { Person }, point: Vector3, count: number, within: number): { Person }
	local found: { Person } = {}
	for _, person in list do
		if flat(person.feet - point).Magnitude <= within then
			table.insert(found, person)
		end
	end
	table.sort(found, function(a: Person, b: Person): boolean
		return flat(a.feet - point).Magnitude < flat(b.feet - point).Magnitude
	end)
	while #found > count do
		table.remove(found)
	end
	return found
end

local function shownPeople(): { Person }
	local list: { Person } = {}
	for _, person in _people do
		if not person.parked and person.alpha < 1 then
			table.insert(list, person)
		end
	end
	return list
end

local function standers(): { Person }
	local list: { Person } = {}
	for _, person in shownPeople() do
		local pose = person.pose
		if pose == nil or not pose.moving then
			table.insert(list, person)
		end
	end
	return list
end

local function growers(list: { Person }): { Person }
	local found: { Person } = {}
	for _, person in list do
		if isGrower(person) then
			table.insert(found, person)
		end
	end
	return found
end

local function onCheer(kind: string)
	setHook(Attr.LastCheer, kind)
	if kind == CHEER_PODIUM then
		local list: { Person } = {}
		for _, person in shownPeople() do
			if person.state == STATE.Gather or person.row.growerIndex > 0 then
				table.insert(list, person)
			end
		end
		cheerAll(list)
	elseif kind == CHEER_RECORD then
		cheerAll(shownPeople())
	elseif kind == CHEER_BEST then
		local scale = _scale
		local at = if scale then scale.Position else Vector3.zero
		local list = nearest(standers(), at, Folk.BestCheerers, Folk.ReactStuds)
		local grower = nearest(growers(shownPeople()), at, 1, Folk.ReactStuds)[1]
		if grower and not table.find(list, grower) then
			table.insert(list, grower)
		end
		cheerAll(list)
		if grower then
			sayNotice(grower, REACT_BEST)
		end
	end
end

local function onWatch(position: Vector3)
	for _, person in standers() do
		if flat(person.feet - position).Magnitude <= Folk.ReactStuds then
			requestTurn(person, TURN_WATCH, position, NpcTuning.WatchSeconds, nil)
		end
	end
end

-- The player's tend (PrizeTendsToday rising): a standing grower within Folk.TendCheerStuds cheers
-- (a walker's Cheer, Core, would not show over its Movement walk; review 161 #2).
local function onPrize()
	if not ClientState.prizePublished() then
		return
	end
	local tends = ClientState.prize().tendsToday
	local before = _lastTends
	_lastTends = tends
	local root = ClientState.root()
	if before < 0 or tends <= before or root == nil then
		return
	end
	local grower = nearest(growers(standers()), root.Position, 1, Folk.TendCheerStuds)[1]
	if grower then
		setHook(Attr.LastCheer, CHEER_TEND)
		cheerAll({ grower })
	end
end

-- A grower at its bed points at its own scheduled tend (GrowerBeds' splash).
local function onTend(id: string)
	local person = _byId[id]
	local pose = if person then person.pose else nil
	if person and pose and pose.kind == Kinds.Tend then
		emote(person, EMOTE_POINT)
	end
end

-- Public ---------------------------------------------------------------------------------------

function FairFolk.people(): { Person }
	return _people
end

function FairFolk.person(id: string): Person?
	return _byId[id]
end

-- Turns a standing person to face point for seconds, then back (another module's beat): an Asked
-- turn, which outranks the person's own notice glance, so it holds for the line (review 161 #1),
-- and counts as that glance: Folk.GlanceRepeatSeconds runs from it, so no notice re-greets the
-- player right after the answer. A walker answers with its head toward the player instead
-- (decision 31), held for Motion.SettleSeconds + seconds and past Folk.GlanceRepeatSeconds.
function FairFolk.turnToward(person: Person, point: Vector3, seconds: number)
	local now = os.clock()
	if walksNow(person) then
		answerHead(person, now, seconds)
		return
	end
	person.lastGlanceAt = now
	requestTurn(person, TURN_ASKED, point, seconds, nil)
end

-- Plays an emote (Wave, Cheer, Point) over Idle when the person is in the Near tier; never on a
-- walker, whose walk (Movement) would hide it (decision 31).
function FairFolk.play(person: Person, name: string): boolean
	if walksNow(person) then
		return false
	end
	return emote(person, name)
end

-- Whether the person can answer the player at point now (FolkTalk's offer and tap targets,
-- decision 31): a standing person always (its Asked turn); a walker only while its head can turn
-- to point (a neck, the head glance's walk, the Near tier, point within Folk.GlanceStuds in front).
function FairFolk.canAnswer(person: Person, point: Vector3): boolean
	local pose = person.pose
	if pose == nil or not pose.moving then
		return true
	end
	return person.neck ~= nil and walksNow(person) and headReaches(person, point)
end

-- handler(person, kind): "Notice" when a person noticed the player (a glance or a tender's look
-- up), "Best" for the grower who cheers a personal best (FolkTalk's lines).
function FairFolk.onReaction(handler: (Person, string) -> ())
	table.insert(_reactionHandlers, handler)
end

-- Init -------------------------------------------------------------------------------------------

local function marksFromWorld(): { [string]: Mark }
	local marks: { [string]: Mark } = {}
	for _, tagged in CollectionService:GetTagged(Content.Tags.FolkMark) do
		local id = tagged:GetAttribute(Attr.MarkId)
		if tagged:IsA("Attachment") and typeof(id) == "string" then
			if marks[id] then
				warnOnce(
					"mark" .. id,
					"FolkMark " .. id .. " is tagged twice; the first one counts"
				)
			else
				local frame = tagged.WorldCFrame
				local _, yaw = frame:ToOrientation()
				marks[id] = { position = frame.Position, yaw = yaw }
				local kind = tagged:GetAttribute(Attr.Kind)
				_markKinds[id] = if typeof(kind) == "string" then kind else ""
			end
		end
	end
	return marks
end

local function hasTag(model: Instance): boolean
	if #CollectionService:GetTags(model) > 0 then
		return true
	end
	for _, descendant in model:GetDescendants() do
		if #CollectionService:GetTags(descendant) > 0 then
			return true
		end
	end
	return false
end

local function visualsOf(model: Model): { BasePart | Decal }
	local list: { BasePart | Decal } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(list, descendant)
		end
	end
	return list
end

local function newPerson(row: FolkPerson, model: Model, adopted: boolean): Person?
	local root = model:FindFirstChild(ROOT)
	if root == nil or not root:IsA("BasePart") then
		warnOnce("root" .. row.id, row.id .. "'s rig has no HumanoidRootPart; it stays out")
		return nil
	end
	local head = model:FindFirstChild(HEAD)
	local neck = if head then head:FindFirstChild(NECK) else nil
	if neck == nil or not neck:IsA("AnimationConstraint") then
		warnOnce(
			"neck" .. row.id,
			row.id .. "'s rig has no Head.Neck AnimationConstraint: no head glance"
		)
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local controller = model:FindFirstChildOfClass("AnimationController")
	local owner: Instance? = humanoid or controller
	local frame = root.CFrame
	local _, yaw = frame:ToOrientation()
	local lift = ClientState.finite(model:GetAttribute(Attr.PivotAboveFeet))
		or Folk.PivotAboveFeetStuds
	local natural = ClientState.finite(model:GetAttribute(Attr.WalkStudsPerSecond))
		or Folk.WalkAnimStudsPerSecond
	return {
		id = row.id,
		row = row,
		model = model,
		root = root,
		head = if head and head:IsA("BasePart") then head else nil,
		neck = if neck and neck:IsA("AnimationConstraint") then neck else nil,
		adopted = adopted,
		npc = nil,
		animator = if owner then owner:FindFirstChildOfClass("Animator") else nil,
		tracks = {},
		tracksLoaded = false,
		phased = false,
		walkNatural = if natural > 0 then natural else Folk.WalkAnimStudsPerSecond,
		lift = lift,
		visuals = visualsOf(model),
		badge = nil,
		tagAsideUntil = 0,
		costume = nil,
		leader = nil,
		routes = {},
		routeId = "",
		homeFeet = frame.Position - Vector3.new(0, lift, 0),
		homeYaw = yaw,
		tier = TIER.Mid,
		still = false,
		everyFrame = true,
		parked = not adopted,
		alpha = if adopted then 0 else 1,
		fade = nil,
		switching = false,
		pose = nil,
		feet = frame.Position - Vector3.new(0, lift, 0),
		yaw = yaw,
		placed = if adopted then frame else nil,
		state = if adopted then STATE.Home else STATE.Parked,
		turn = nil,
		yieldAxis = nil,
		yieldAmount = 0,
		sideAxis = nil,
		sideAmount = 0,
		roomAmount = 0,
		offset = Vector3.zero,
		arrivedStep = 0,
		nextGestureAt = 0,
		chatTurn = false,
		lastGlanceAt = -math.huge,
		lastWaveAt = -math.huge,
		headYaw = 0,
		headUntil = 0,
		headAt = 0,
		lastHeadAt = -math.huge,
		neckBase = nil,
		neckWritten = nil,
		walking = false,
		onScreen = false,
		distance = math.huge,
	}
end

-- The Hub fairgoer a row adopts: the Fairgoer whose GrowerIndex is its growerIndex, or whose Home
-- is its hubHome.
local function hubRigFor(row: FolkPerson): Model?
	for _, tagged in CollectionService:GetTagged(Content.Tags.FairNpc) do
		if tagged:IsA("Model") and tagged:GetAttribute(Attr.Role) == ROLE_FAIRGOER then
			local index = tagged:GetAttribute(Attr.GrowerIndex)
			local home = tagged:GetAttribute(Attr.Home)
			if
				(row.growerIndex > 0 and index == row.growerIndex)
				or (row.hubHome ~= nil and home == row.hubHome and index == nil)
			then
				return tagged
			end
		end
	end
	return nil
end

-- S1: a rota grower's TrolleyCard on its trolley's Cart (the Hub.GrowerTrolleys trolley whose
-- GrowerIndex is its own), hidden until it walks; nil without the template or the trolley.
local function trolleyCardFor(
	person: Person,
	template: SurfaceGui?,
	trolleys: Instance?
): SurfaceGui?
	local index = person.row.growerIndex
	if template == nil or trolleys == nil or index <= 0 then
		return nil
	end
	for _, trolley in trolleys:GetChildren() do
		local cart = trolley:FindFirstChild(CART)
		if trolley:GetAttribute(Attr.GrowerIndex) == index and cart and cart:IsA("BasePart") then
			local card = template:Clone()
			card.Name = string.format(TROLLEY_CARD_FORMAT, person.id)
			card.Adornee = cart
			card.Enabled = false
			local label: TextLabel? =
				ClientState.find(card:FindFirstChild(CARD), LABEL, "TextLabel")
			if label then
				label.Text = ClientState.copy(COPY_TROLLEY_AWAY)
			end
			card.Parent = _folder
			return card
		end
	end
	warnOnce("trolley" .. person.id, "no Hub.GrowerTrolleys trolley for " .. person.id)
	return nil
end

local function compile(person: Person, routeId: string?, marks: { [string]: Mark })
	if routeId == nil or routeId == "" or person.routes[routeId] then
		return
	end
	local route = Content.FolkRouteById[routeId]
	if route == nil then
		warnOnce(
			"route" .. routeId,
			person.id .. "'s route " .. routeId .. " is not a FolkRoutes row"
		)
		return
	end
	local timeline, problem = FolkRules.compileRoute(route, marks, Contest.RoundSeconds)
	if timeline then
		person.routes[routeId] = timeline
	else
		warnOnce(
			"route" .. routeId,
			"route " .. routeId .. " does not compile: " .. tostring(problem)
		)
	end
end

-- Adopts the four Hub fairgoers (FairLife.release), clones the four templates (parked), compiles
-- every route on the real FolkMarks, fits the growers' badges and registers the reactions. Every
-- check runs before the release, so a FairFolk that cannot start leaves the fairgoers to FairLife.
function FairFolk.init(folder: Folder)
	_folder = folder
	for _, problem in FolkRules.configProblems() do
		warn("FairFolk: " .. problem)
	end
	local templates =
		ClientState.need(ClientState.need(ReplicatedStorage, ASSETS, "Folder"), PEOPLE, "Folder")
	for _, template in templates:GetChildren() do
		assert(
			not hasTag(template),
			"FairFolk: Assets.People." .. template.Name .. " carries a tag"
		)
	end
	local marks = marksFromWorld()
	_podiumMark = ClientState.mapPart(PODIUM_MARK_PATH)
	_scale = ClientState.mapPart(SCALE_PATH)
	local people: { Person } = {}
	local adoptedModels: { [Model]: Person } = {}
	for _, row in Content.FairFolk do
		local person: Person? = nil
		if row.template then
			local template = templates:FindFirstChild(row.template)
			if template and template:IsA("Model") then
				local clone = template:Clone()
				assert(
					not hasTag(clone),
					"FairFolk: a clone of " .. template.Name .. " carries a tag"
				)
				person = newPerson(row, clone, false)
				if person then
					-- S2: a tap's ray finds a clone by its root (decision 12 #9); it never collides
					person.root.CanQuery = true
				end
				local costume = templates:FindFirstChild(row.template .. COSTUME_SUFFIX)
				if person and costume and costume:IsA("Accessory") then
					person.costume = costumeOf(person, costume)
				end
				if person and person.costume == nil then
					warnOnce("costume" .. row.id, row.id .. " has no costume hat for Halloween")
				end
			else
				warnOnce(
					"template" .. row.id,
					"no Assets.People." .. row.template .. " for " .. row.id
				)
			end
		elseif row.growerIndex > 0 or row.hubHome then
			local rig = hubRigFor(row)
			if rig then
				person = newPerson(row, rig, true)
				if person then
					adoptedModels[rig] = person
				end
			else
				warnOnce("rig" .. row.id, "no Hub fairgoer for " .. row.id)
			end
		end
		if person then
			compile(person, row.route, marks)
			compile(person, row.away, marks)
			compile(person, row.rota, marks)
			person.routeId = if person.routes[row.route] then row.route else ""
			table.insert(people, person)
		end
	end
	for _, person in people do
		local follows = person.row.follows
		if follows then
			for _, other in people do
				if other.id == follows then
					person.leader = other
					person.routes = other.routes
				end
			end
		end
	end
	-- Nothing below can fail on the config: the fairgoers become FairFolk's here.
	for _, npc in FairLife.release(ROLE_FAIRGOER) do
		local person = adoptedModels[npc.model]
		if person then
			person.npc = npc
			person.visuals = npc.visuals -- FairLife's bookkeeping keeps it current (costume hats)
			for name, track in npc.tracks do
				person.tracks[name] = track
			end
			person.phased = npc.phased
		end
	end
	for _, person in people do
		_byId[person.id] = person
		table.insert(_people, person)
		local row = person.row
		local grower = Content.FairGrowers[row.growerIndex]
		local name = row.name or (if grower then grower.name else nil)
		local role = row.role
		if name and role then
			local badge = FairLife.makeBadge(person.model, name, ClientState.copy(role), true)
			person.badge = badge
			local npc = person.npc
			if npc then
				npc.badge = badge -- FairLife refits it when a costume hat swaps in
			end
			local humanoid = person.model:FindFirstChildOfClass("Humanoid")
			if badge and humanoid then
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
		ClientState.setHook(person.model, Attr.FolkId, person.id)
		ClientState.setHook(person.model, Attr.FolkState, person.state)
		ClientState.setHook(person.model, Attr.FolkTier, person.tier)
		if person.adopted then
			ensureTracks(person)
		end
	end
	-- S1: the rota's grower starts this round where every client sees it (on its trip, if it walks)
	-- and each rota grower's trolley gets its card
	local ui = ClientState.find(ReplicatedStorage:FindFirstChild(ASSETS), ASSETS_UI, "Folder")
	local trolleyTemplate: SurfaceGui? = ClientState.find(ui, TROLLEY_CARD, "SurfaceGui")
	local trolleys = ClientState.mapChild(TROLLEYS_PATH)
	local open = fieldOpen()
	_rotaId = rotaNow()
	for _, person in _people do
		local rota = person.row.rota
		if rota and person.routes[rota] then
			person.routeId = (wantedRoute(person, open))
			person.trolleyCard = trolleyCardFor(person, trolleyTemplate, trolleys)
		end
	end
	-- S5: a head glance goes over the Animator's pose, so it runs after the animation step (every
	-- FairClient render step runs before it); a failure warns once and the walks go on.
	RunService.PreSimulation:Connect(function()
		local ok, err = pcall(onSimulation)
		if not ok then
			warnOnce("head", "the head glance step failed: " .. tostring(err))
		end
	end)
	FairLife.onWatch(onWatch)
	FairLife.onCheer(onCheer)
	GrowerBeds.onTend(onTend)
	ClientState.on(ClientState.Section.Prize, onPrize)
	setHook(Attr.Shown, 0)
	setHook(Attr.Gathered, 0)
	setHook(Attr.Walking, 0)
end

return FairFolk
