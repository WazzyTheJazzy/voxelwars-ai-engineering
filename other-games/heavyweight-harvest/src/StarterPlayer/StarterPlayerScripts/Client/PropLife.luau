--!strict
-- PropLife: the props that answer back (architecture-v2-drop5 A10, Scripts Detail "Client.PropLife";
-- rebase 185 A3 and A10; experience handoff 228b sections 1 and 8; report 231a's SHELL API). Life,
-- never a reward: no remote, no server write, nothing granted.
-- - The ActionBubble provider for mode Prop (rank Bubble.OfferRank.Prop, after the games and
--   before Talk): the nearest PropReaction or SitSpot mark within Ui.PromptDistanceStuds whose
--   Prop.ReactCooldownSeconds is over, while ReplicatedStorage FairOpen is true, no moment runs
--   and the player is not seated here. The view is one PropButton: Pat (a cow, the heart glyph),
--   Splash (the pond at the nest box, the drops) or Sit (a bench, a stack or a blanket, the bale),
--   with the mark's ReactPrompt or SitPrompt as E. The offer's clearStuds is its prop's half-width
--   (the model's extents, read once; a seat's at most Prop.SitClearMaxStuds, since one union can
--   hold two benches), so the bubble stands beside the cow or seat, never over it (buglist #95).
-- - Pat: the cow turns its head to the player and nods through CountrysideLife's hook, with
--   CountryMoo (silent until Balance.Audio has a licensed take). Splash: WaterSplash at the anchor,
--   CountryQuack and Water, and the pond's ducks scatter through the same hook. Scarecrows within
--   Prop.HatTipStuds tip their hats, each at most once per Prop.HatTipEverySeconds.
--   CountrysideLife.react(model, kind, towards) is the blueprint's hook (Script Modifications,
--   CountrysideLife); until that module has it, no cow offers Pat (a button that does nothing:
--   review 234b), Splash answers with its sound and FX alone and the hats stay as they are.
-- - Sit (no Seat parts; Drop 5.2 B1 below): the character walks to the seat's front, hops onto
--   the mark's pose Prop.SitRootLiftStuds up and is held there with Humanoid.Sit while it sits; a
--   jump, a move after Prop.SitGraceSeconds, or the fair closing stands it up. Nobody is grabbed
--   by walking past: only a press starts a sit.
-- Hook: PropSeated (the seated mark's SitGroup, "Ride" on the trailer, "" standing) on
-- Workspace.ClientFx.Games.
-- Drop 5.1 (report 239 H and 2.2; the Game Master's ruling): the props' answers are a 5.1 feature,
-- so Pat's offer, the pond's scatter and the scarecrows' hat tips also need Balance.Fair.Drop51Open
-- (absent reads false): dark on a live server until the release's last write, open in Studio.
-- Splash keeps its sound and FX and Sit is unchanged either way.
-- Drop 5.1 (S3, report 239 4.3; world-builder 241b's B14): the trailer ride, only while
-- Balance.Fair.Drop51Open. The RideSpot mark (tag RideSpot, on the big tractor's Trailer) offers
-- Ride (the trailer glyph, its RidePrompt as E) within Ui.PromptDistanceStuds while
-- CountrysideLife.isAnimating(its tractor). The press hops the character onto the RideSpot's pose
-- (Prop.SitRootLiftStuds over it, as a seat's) over Prop.RideHopSeconds, then pins it there each
-- frame, seated, as the tractor laps. It ends after CountrysideLife.lapSeconds(the tractor) (one
-- lap out and back, 36 s), on a jump, on a move after Prop.SitGraceSeconds, when the tractor stops
-- animating here or the fair closes, setting the rider down Prop.RideOffStuds beyond the trailer's
-- side, on the ground under that point (a ray); a respawn ends it with no move. Client only: no
-- remote, nothing granted.
-- Drop 5.2 (report 260 B1; lit, no switch: the shipped Sit offer made to seat the player): the old
-- walk aimed at the mark itself, so a hay stack's or a bench's side stopped the root 2.2-3 studs
-- out, short of its 2-stud reach, and the sit gave up. A sit now has three phases, with the hook
-- SitPhase ("", "Walk", "Hop", "Seated") on Workspace.ClientFx.Games:
-- - Walk: to the seat's front, Prop.SitApproachStuds beyond its host part's face along the mark's
--   facing (flattened), on the collidable ground a ray finds there; a seat whose top is within
--   Prop.SitWalkOnStuds of that ground (the Orchard's blankets) is walked onto, its mark the aim.
--   It ends within Prop.SitArriveStuds (flat) of the aim, or where it stalls (less than
--   Prop.SitStallStuds closer in Prop.SitStallSeconds) within Prop.SitHopFromStuds (flat) of the
--   mark (Stack03's planner guard); a press that close skips it. A heading more than 60 degrees
--   off the way to the aim (Humanoid.MoveDirection, Prop.SitKeepDot; report 266), a jump, another
--   walk or Prop.SitWalkSeconds cancels it: the player is free. Heading toward it does not.
-- - Hop: from where the walk ended onto the pose over Prop.SitHopSeconds, plus
--   Prop.SitHopPerStudSeconds for each stud of rise, eased (Sine InOut) and lifted
--   Prop.SitHopArcStuds at its middle. Inputs wait out the hop (a fraction of a second); a
--   respawn ends it with no move. The ride's hop shares its frame (hopFrame), unchanged.
-- - Seated: Humanoid.Sit and the pin on the pose, as shipped.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ActionBubble = require(script.Parent.ActionBubble)
local ClientState = require(script.Parent.ClientState)
local CountrysideLife = require(script.Parent.CountrysideLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Offer = ActionBubble.Offer
type OfferView = ActionBubble.OfferView

-- A mark that answers (a cow, the pond) or seats (a SitSpot), with its reused offer.
type Prop = {
	anchor: Attachment,
	kind: string,
	model: Instance?, -- what answers: the cow's Model, the nest box's; a seat's part
	readyAt: number, -- os.clock() its cooldown ends
	offer: Offer,
	view: OfferView,
}

-- The character walking to a seat, hopping onto it, or sitting on it (Drop 5.2, B1).
type Seat = {
	prop: Prop,
	humanoid: Humanoid, -- the character that pressed: a respawn ends the seat with no move
	phase: string, -- PHASE.Walk, PHASE.Hop or PHASE.Seated
	startAt: number, -- os.clock() the phase began
	aim: Vector3, -- the walk's goal: the seat's front on the ground, or a walk-on seat's mark
	checkAt: number, -- os.clock() the walk's stall window began ...
	checkStuds: number, -- ... and the flat studs to the aim then
	from: CFrame, -- the root where the hop began
	hopSeconds: number,
	steered: boolean?, -- the player steered toward the seat on the walk's last frame (report 266)
}

-- Drop 5.1 (S3): the trailer ride, from the press: the hop from where the root was, then the pin.
type Ride = { prop: Prop, humanoid: Humanoid, startAt: number, from: CFrame, endsAt: number }

local Prop = Balance.Prop
local Attr = Content.Attributes
local Tags = Content.Tags

local KIND = table.freeze({ Cow = "Cow", Pond = "Pond", Sit = "Sit", Ride = "Ride" })
local LABEL_COPY: { [string]: string } =
	{ Cow = "ButtonPat", Pond = "ButtonSplash", Sit = "ButtonSit", Ride = "ButtonRide" }
-- PropButton.Glyphs' child for each kind (Drop 5.1: the hay trailer, Ride)
local GLYPH: { [string]: string } = { Cow = "Pat", Pond = "Splash", Sit = "Sit", Ride = "Ride" }
local PROMPT_OF: { [string]: string } =
	{ Cow = "ReactPrompt", Pond = "ReactPrompt", Sit = "SitPrompt", Ride = "RidePrompt" }
local MODE_PROP = "Prop" -- ActionBubble's mode for these offers (Bubble.OfferRank.Prop)
local OFFER_LIFT_STUDS = 3 -- the bubble beside the prop at about head height (FairPlay's lift)
local SCARECROW = "Scarecrow" -- a CountryMover's MoverKind
local POND_SPLASH = 12 -- handoff 228b section 8: WaterSplash 12 at the PondReactAnchor
local MOO_KEY = "CountryMoo" -- A13's cow row: none yet, so Pat is silent without a warning
local SEATED_HOOK = "PropSeated"
-- Drop 5.1 (S3): the ride
local RIDE_HOOK = "Ride" -- PropSeated while riding
local RIDE_HOP_STUDS = 1.5 -- the hop's arc over its straight line onto the trailer
local RIDE_RAY_UP_STUDS = 2 -- the set-down's ground ray starts this far over the RideSpot ...
local RIDE_RAY_DOWN_STUDS = 14 -- ... and looks this far down
local MIN_LOOK = 1e-3
-- Drop 5.2 (B1): the sit's phases (the hook SitPhase), and the ground ray at a seat's front
local PHASE = table.freeze({ None = "", Walk = "Walk", Hop = "Hop", Seated = "Seated" })
local SIT_RAY_UP_STUDS = 3 -- the ray starts this far over the mark's height ...
local SIT_RAY_DOWN_STUDS = 12 -- ... and looks this far down

local PropLife = {}

local _games: Folder? = nil
local _props: { [Attachment]: Prop } = {}
local _marks: { Attachment } = {}
local _seat: Seat? = nil
local _ride: Ride? = nil -- Drop 5.1 (S3)
local _hatAt: { [Instance]: number } = {}
local _open = false
local _warned: { [string]: boolean } = {}
local _groundParams = RaycastParams.new() -- Drop 5.1 (S3): the set-down's ground, collidable
_groundParams.FilterType = Enum.RaycastFilterType.Exclude
_groundParams.RespectCanCollide = true

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("PropLife: " .. message)
	end
end

local function seatedHook(value: string)
	local games = _games
	if games then
		ClientState.setHook(games, SEATED_HOOK, value)
	end
end

-- Drop 5.2 (B1): the sit's phase.
local function phaseHook(value: string)
	local games = _games
	if games then
		ClientState.setHook(games, Attr.SitPhase, value)
	end
end

-- CountrysideLife's reaction hook, when it has one (see the header).
local function react(model: Instance?, kind: string, towards: Vector3)
	local hook = (CountrysideLife :: any).react
	if model == nil or typeof(hook) ~= "function" then
		return
	end
	local ok, problem = pcall(hook, model, kind, towards)
	if not ok then
		warnOnce(
			"react" .. kind,
			"CountrysideLife.react failed for " .. kind .. ": " .. tostring(problem)
		)
	end
end

-- Drop 5.1 (239 H): the props' answers are open (Balance.Fair.Drop51Open; absent reads false).
local function answersOpen(): boolean
	return (Balance.Fair :: any).Drop51Open == true
end

-- Drop 5.1 (S3): CountrysideLife's ride hooks, when it has them: whether the prop's tractor
-- animates on this client now, and its lap in seconds (0 without one).
local function tractorAnimating(prop: Prop): boolean
	local hook = (CountrysideLife :: any).isAnimating
	local model = prop.model
	if model == nil or typeof(hook) ~= "function" then
		return false
	end
	local ok, animating = pcall(hook, model)
	return ok and animating == true
end

local function lapSeconds(prop: Prop): number
	local hook = (CountrysideLife :: any).lapSeconds
	local model = prop.model
	if model == nil or typeof(hook) ~= "function" then
		return 0
	end
	local ok, seconds = pcall(hook, model)
	return if ok and typeof(seconds) == "number" and seconds > 0 then seconds else 0
end

-- A cow answers only through CountrysideLife's hook (the head turn and nod; CountryMoo has no
-- take): until that module has it, no Pat is offered, so no button does nothing (review 234b);
-- Drop 5.1: and only while the answers are open (239 H). The ride (S3) also needs its tractor
-- animating here with a lap to ride.
local function answers(prop: Prop): boolean
	if prop.kind == KIND.Ride then
		return answersOpen() and tractorAnimating(prop) and lapSeconds(prop) > 0
	elseif prop.kind ~= KIND.Cow then
		return true
	end
	return answersOpen() and typeof((CountrysideLife :: any).react) == "function"
end

-- The prop's half-width on the ground: its model's extents (a seat: its part's).
local function halfWidth(model: Instance?): number
	if model and model:IsA("Model") then
		local _, size = model:GetBoundingBox()
		return math.max(size.X, size.Z) / 2
	elseif model and model:IsA("BasePart") then
		return math.max(model.Size.X, model.Size.Z) / 2
	end
	return 0
end

-- How far a part reaches from its centre along a world direction (its box's half extent; Drop
-- 5.1's ride set-down, and from Drop 5.2 a seat's front).
local function reach(part: BasePart, direction: Vector3): number
	local frame, size = part.CFrame, part.Size
	return math.abs(direction:Dot(frame.RightVector)) * size.X / 2
		+ math.abs(direction:Dot(frame.UpVector)) * size.Y / 2
		+ math.abs(direction:Dot(frame.LookVector)) * size.Z / 2
end

local function propOf(mark: Attachment): Prop?
	local existing = _props[mark]
	if existing then
		return existing
	end
	local kind = if CollectionService:HasTag(mark, Tags.SitSpot)
		then KIND.Sit
		elseif CollectionService:HasTag(mark, Tags.RideSpot) then KIND.Ride
		else mark:GetAttribute(Attr.ReactKind)
	if kind ~= KIND.Cow and kind ~= KIND.Pond and kind ~= KIND.Sit and kind ~= KIND.Ride then
		return nil
	end
	local model: Instance? = if kind == KIND.Sit
		then mark.Parent
		else mark:FindFirstAncestorOfClass("Model")
	local view: OfferView = { label = ClientState.copy(LABEL_COPY[kind]), glyph = GLYPH[kind] }
	local prop: Prop = {
		anchor = mark,
		kind = kind,
		model = model,
		readyAt = 0,
		view = view,
		offer = {
			distance = math.huge,
			point = mark.WorldPosition,
			mode = MODE_PROP,
			view = view,
			prompt = ClientState.find(mark, PROMPT_OF[kind], "ProximityPrompt"),
			id = mark:GetFullName(),
			clearStuds = if kind == KIND.Sit
				then math.min(halfWidth(model), Prop.SitClearMaxStuds)
				elseif kind == KIND.Ride then halfWidth(mark.Parent) -- the trailer, not the tractor
				else halfWidth(model),
		},
	}
	_props[mark] = prop
	return prop
end

-- The nearest ready prop within reach, refreshed in place (the bubble reads it each frame). Drop
-- 5.1 (S3): none while riding, and the RideSpot's bubble stands at the mark itself (it already
-- stands at a rider's hips over the hay).
local function offer(): Offer?
	if not _open or _seat ~= nil or _ride ~= nil or ClientState.busy() then
		return nil
	end
	local root = ClientState.root()
	if root == nil then
		return nil
	end
	local now = os.clock()
	local best: Prop? = nil
	local bestDistance = Balance.Ui.PromptDistanceStuds
	for _, mark in _marks do
		local prop = propOf(mark)
		if prop and now >= prop.readyAt and answers(prop) then
			local distance = (root.Position - mark.WorldPosition).Magnitude
			if distance <= bestDistance then
				best, bestDistance = prop, distance
			end
		end
	end
	if best == nil then
		return nil
	end
	local found = best.offer
	found.distance = bestDistance
	found.point = if best.kind == KIND.Ride
		then best.anchor.WorldPosition
		else best.anchor.WorldPosition + Vector3.new(0, OFFER_LIFT_STUDS, 0)
	return found
end

-- A hop's frame at share (0..1) of its time: from's way to to, along share (or along the eased
-- share a sit passes), lifted arc studs at the middle. The ride's hop (Drop 5.1, S3) is linear;
-- Drop 5.2 (B1) moved it here to share it with the sit's.
local function hopFrame(
	from: CFrame,
	to: CFrame,
	share: number,
	arc: number,
	along: number?
): CFrame
	return from:Lerp(to, along or share) + Vector3.new(0, arc * math.sin(math.pi * share), 0)
end

local function poseOf(prop: Prop): CFrame
	return prop.anchor.WorldCFrame * CFrame.new(0, Prop.SitRootLiftStuds, 0)
end

-- Sitting ------------------------------------------------------------------------------------------

-- Drop 5.2 (B1): horizontal studs along an offset.
local function flat(offset: Vector3): number
	return Vector3.new(offset.X, 0, offset.Z).Magnitude
end

-- Drop 5.2 (B1): Sine InOut, so the hop leaves and lands softly.
local function sineInOut(alpha: number): number
	return (1 - math.cos(math.pi * alpha)) / 2
end

-- Drop 5.2 (B1; report 266): whether a heading turns more than 60 degrees off the way to the aim,
-- both flat: the cosine between them is below Prop.SitKeepDot (ActionBubble's tapped-slot rule, by
-- the angle alone, so a stick pushed part way toward the seat keeps it). No heading, or no way
-- left to go, never turns off.
local function headsOff(heading: Vector3, toward: Vector3): boolean
	local headingLength, towardLength = flat(heading), flat(toward)
	return headingLength > 0
		and towardLength > 0
		and heading.X * toward.X + heading.Z * toward.Z
			< Prop.SitKeepDot * headingLength * towardLength
end

-- Drop 5.2 (B1): the seat is let go with nothing moved (a respawn, or the player took over).
local function letGo()
	_seat = nil
	seatedHook("")
	phaseHook(PHASE.None)
end

-- The seat is given up (a stand-up, a walk that gives up, the fair closing): for the same living
-- character, a walk stops where it is and a sitter stands up; a hop just ends (Drop 5.2, B1).
local function standUp()
	local seat = _seat
	if seat == nil then
		return
	end
	letGo()
	local humanoid, root = seat.humanoid, ClientState.root()
	if humanoid ~= ClientState.humanoid() or humanoid.Health <= 0 or root == nil then
		return
	end
	if seat.phase == PHASE.Walk then
		humanoid:MoveTo(root.Position) -- the walk stops where it is
	elseif seat.phase == PHASE.Seated and humanoid.Sit then
		humanoid.Sit = false
	end
end

-- Drop 5.2 (B1): where the walk to a seat aims. Its front: Prop.SitApproachStuds beyond the host
-- part's face along the mark's facing (flattened), on the collidable ground a ray finds there
-- (every character and ClientFx left out; at the root's height with no ground). A seat whose top
-- (its mark) stands within Prop.SitWalkOnStuds of that ground is walked onto: its mark is the aim.
local function seatAim(prop: Prop, root: BasePart): Vector3
	local mark = prop.anchor
	local at = mark.WorldPosition
	local facing = mark.WorldCFrame.LookVector
	local look = Vector3.new(facing.X, 0, facing.Z)
	if look.Magnitude < MIN_LOOK then
		return at
	end
	look = look.Unit
	local host = mark.Parent
	local beyond = if host and host:IsA("BasePart")
		then math.max(0, reach(host, look) - (at - host.Position):Dot(look))
		else 0
	local front = at + look * (beyond + Prop.SitApproachStuds)
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(ignore, character)
		end
	end
	local fx = workspace:FindFirstChild("ClientFx")
	if fx then
		table.insert(ignore, fx)
	end
	_groundParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(
		front + Vector3.new(0, SIT_RAY_UP_STUDS, 0),
		Vector3.new(0, -SIT_RAY_DOWN_STUDS, 0),
		_groundParams
	)
	if hit == nil then
		return Vector3.new(front.X, root.Position.Y, front.Z)
	elseif at.Y - hit.Position.Y <= Prop.SitWalkOnStuds then
		return at
	end
	return Vector3.new(front.X, hit.Position.Y, front.Z)
end

-- Drop 5.2 (B1): the hop begins where the root is, onto the pose, over Prop.SitHopSeconds plus
-- Prop.SitHopPerStudSeconds for each stud the pose stands above the root.
local function startHop(seat: Seat, root: BasePart, now: number)
	seat.humanoid:MoveTo(root.Position) -- the walk is done
	seat.phase = PHASE.Hop
	seat.startAt = now
	seat.from = root.CFrame
	local rise = math.max(0, poseOf(seat.prop).Y - root.Position.Y)
	seat.hopSeconds = Prop.SitHopSeconds + rise * Prop.SitHopPerStudSeconds
	phaseHook(PHASE.Hop)
end

-- The press (Drop 5.2, B1): within Prop.SitHopFromStuds (flat) of the mark the hop starts at once;
-- farther, the walk to the seat's aim comes first.
local function sit(prop: Prop)
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	if humanoid == nil or root == nil or humanoid.Sit then
		return
	end
	local now = os.clock()
	local aim = seatAim(prop, root)
	local seat: Seat = {
		prop = prop,
		humanoid = humanoid,
		phase = PHASE.Walk,
		startAt = now,
		aim = aim,
		checkAt = now,
		checkStuds = flat(root.Position - aim),
		from = root.CFrame,
		hopSeconds = 0,
	}
	_seat = seat
	if flat(root.Position - prop.anchor.WorldPosition) <= Prop.SitHopFromStuds then
		startHop(seat, root, now)
	else
		phaseHook(PHASE.Walk)
		humanoid:MoveTo(aim)
	end
end

-- Drop 5.2 (B1; report 266, with review 264 #2): every frame of the walk. Both PlayerModule
-- layouts, the classic one (PlayerScripts.PlayerModule) and the Input-Action one
-- (StarterPlayer.PlayerModule), pass the keys, a stick and their own click- or tap-to-move (its
-- pather steers through that move vector, never Humanoid:MoveTo) to Player:Move every frame before
-- this step, so each check reads alike under both:
-- - Humanoid.MoveDirection is that move; a script's MoveTo leaves it at zero (report 265). A
--   heading more than 60 degrees off the way to the aim lets the seat go (headsOff); a heading
--   toward it does not. A move ends the humanoid's MoveTo, so once that heading stops the walk is
--   asked for again.
-- - Another script's walk (the humanoid's WalkToPoint off the aim: Season's walk to the bed, a
--   tapped slot's walk) lets the seat go.
-- - A jump, or Prop.SitWalkSeconds without arriving, stops the walk where it is.
-- - The arrival, or a stall near the mark, starts the hop.
local function stepWalk(seat: Seat, root: BasePart, now: number)
	local humanoid = seat.humanoid
	local heading = humanoid.MoveDirection
	if humanoid.WalkToPoint ~= seat.aim or headsOff(heading, seat.aim - root.Position) then
		letGo()
		return
	elseif humanoid.Jump or now - seat.startAt > Prop.SitWalkSeconds then
		standUp()
		return
	end
	local steered = flat(heading) > 0
	if seat.steered and not steered then
		humanoid:MoveTo(seat.aim) -- the heading toward the seat stopped: the walk goes on
	end
	seat.steered = steered
	local toAim = flat(root.Position - seat.aim)
	if toAim <= Prop.SitArriveStuds then
		startHop(seat, root, now)
	elseif now - seat.checkAt >= Prop.SitStallSeconds then
		local near = flat(root.Position - seat.prop.anchor.WorldPosition) <= Prop.SitHopFromStuds
		if near and seat.checkStuds - toAim < Prop.SitStallStuds then
			startHop(seat, root, now) -- stalled against the seat, or something before it
		else
			seat.checkAt, seat.checkStuds = now, toAim
		end
	end
end

-- Every frame while a seat is taken: the walk there, the hop onto it, then the hold on its pose.
local function stepSeat(now: number)
	local seat = _seat
	if seat == nil then
		return
	end
	local humanoid, root = seat.humanoid, ClientState.root()
	if root == nil or not _open or ClientState.humanoid() ~= humanoid or humanoid.Health <= 0 then
		standUp()
		return
	end
	if seat.phase == PHASE.Walk then
		stepWalk(seat, root, now)
		return
	elseif seat.phase == PHASE.Hop then
		local share = (now - seat.startAt) / seat.hopSeconds
		local pose = poseOf(seat.prop)
		if share < 1 then
			pose = hopFrame(seat.from, pose, share, Prop.SitHopArcStuds, sineInOut(share))
		else
			seat.phase = PHASE.Seated
			seat.startAt = now
			humanoid.Sit = true
			phaseHook(PHASE.Seated)
			local group = seat.prop.anchor:GetAttribute(Attr.SitGroup)
			seatedHook(if typeof(group) == "string" then group else seat.prop.anchor.Name)
		end
		root.CFrame = pose
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		return
	end
	local grace = now - seat.startAt < Prop.SitGraceSeconds
	if
		not humanoid.Sit
		or humanoid.Jump
		or (not grace and humanoid.MoveDirection.Magnitude > 0)
	then
		standUp()
		return
	end
	root.CFrame = poseOf(seat.prop)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- The ride (Drop 5.1, S3) ----------------------------------------------------------------------------

-- Where a rider is set down: Prop.RideOffStuds beyond the trailer's side the RideSpot faces (else
-- the other side), on the collidable ground a ray finds under that point, stood up by the
-- character's hip height and facing away from the trailer; nil with no ground on either side.
local function rideOff(prop: Prop, root: BasePart, humanoid: Humanoid): CFrame?
	local spot = prop.anchor.WorldCFrame
	local look = Vector3.new(spot.LookVector.X, 0, spot.LookVector.Z)
	if look.Magnitude < MIN_LOOK then
		return nil
	end
	look = look.Unit
	local trailer = prop.anchor.Parent
	local ignore: { Instance } = { root.Parent :: Instance }
	local fx = workspace:FindFirstChild("ClientFx")
	for _, instance in { fx, prop.model } :: { Instance? } do
		if instance then
			table.insert(ignore, instance)
		end
	end
	_groundParams.FilterDescendantsInstances = ignore
	local stand = Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
	for _, side in { look, -look } do
		local beyond = if trailer and trailer:IsA("BasePart") then reach(trailer, side) else 0
		local over = spot.Position + side * (beyond + Prop.RideOffStuds)
		local hit = workspace:Raycast(
			over + Vector3.new(0, RIDE_RAY_UP_STUDS, 0),
			Vector3.new(0, -RIDE_RAY_DOWN_STUDS, 0),
			_groundParams
		)
		if hit then
			local at = hit.Position + stand
			return CFrame.lookAt(at, at + side)
		end
	end
	return nil
end

-- The ride ends: the rider stands up and, when released (not a respawn), is set down beside the
-- trailer.
local function endRide(release: boolean)
	local ride = _ride
	if ride == nil then
		return
	end
	_ride = nil
	seatedHook("")
	local humanoid, root = ride.humanoid, ClientState.root()
	if not release or root == nil or ClientState.humanoid() ~= humanoid then
		return
	end
	if humanoid.Sit then
		humanoid.Sit = false
	end
	local at = rideOff(ride.prop, root, humanoid)
	if at then
		root.CFrame = at
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

-- The press: sat down at once (Humanoid.Sit), for the tractor's lap from now.
local function startRide(prop: Prop)
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	local lap = lapSeconds(prop)
	if humanoid == nil or root == nil or humanoid.Sit or lap <= 0 or not tractorAnimating(prop) then
		return
	end
	local now = os.clock()
	_ride =
		{ prop = prop, humanoid = humanoid, startAt = now, from = root.CFrame, endsAt = now + lap }
	humanoid.Sit = true
	seatedHook(RIDE_HOOK)
end

-- Every frame while riding: the hop onto the RideSpot's pose over Prop.RideHopSeconds (an arc of
-- RIDE_HOP_STUDS), then the pin on the moving trailer; the lap's end, a jump, a move after the
-- grace, the tractor stopping here, the fair closing or 5.1 dark end it, and a respawn ends it
-- with no move.
local function stepRide(now: number)
	local ride = _ride
	if ride == nil then
		return
	end
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	if humanoid == nil or humanoid ~= ride.humanoid or root == nil or humanoid.Health <= 0 then
		endRide(false)
		return
	end
	local since = now - ride.startAt
	local grace = since < Prop.SitGraceSeconds
	if
		not _open
		or not answersOpen()
		or now >= ride.endsAt
		or not humanoid.Sit
		or humanoid.Jump
		or (not grace and humanoid.MoveDirection.Magnitude > 0)
		or not tractorAnimating(ride.prop)
	then
		endRide(true)
		return
	end
	local pose = poseOf(ride.prop)
	if since < Prop.RideHopSeconds then
		pose = hopFrame(ride.from, pose, since / Prop.RideHopSeconds, RIDE_HOP_STUDS)
	end
	root.CFrame = pose
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- The answers -------------------------------------------------------------------------------------

local function use(prop: Prop)
	local root = ClientState.root()
	if root == nil then
		return
	end
	local at = prop.anchor.WorldPosition
	if prop.kind == KIND.Sit then
		sit(prop)
		return
	elseif prop.kind == KIND.Ride then
		startRide(prop) -- Drop 5.1 (S3)
		return
	end
	prop.readyAt = os.clock() + Prop.ReactCooldownSeconds
	if prop.kind == KIND.Cow then
		if Balance.Audio[MOO_KEY] ~= nil then -- CountrysideLife's rule: no row, no sound, no word
			Sfx.playAt(MOO_KEY, at)
		end
		react(prop.model, KIND.Cow, root.Position)
	else
		Fx.burst("WaterSplash", at, POND_SPLASH)
		Sfx.playAt("CountryQuack", at)
		Sfx.playAt("Water", at)
		if answersOpen() then
			react(prop.model, KIND.Pond, at) -- Drop 5.1: the ducks' scatter (239 H)
		end
	end
end

local function activate(taken: Offer, _button: string)
	for _, prop in _props do
		if prop.offer == taken then
			use(prop)
			return
		end
	end
end

-- The scarecrows' hat tips, each at most once per Prop.HatTipEverySeconds (Drop 5.1: only while
-- the answers are open, 239 H).
local function tipHats(now: number)
	local root = ClientState.root()
	if root == nil or not answersOpen() or typeof((CountrysideLife :: any).react) ~= "function" then
		return
	end
	for _, mover in CollectionService:GetTagged(Content.Tags.CountryMover) do
		if mover:GetAttribute(Attr.MoverKind) == SCARECROW and mover:IsA("PVInstance") then
			local near = (mover:GetPivot().Position - root.Position).Magnitude <= Prop.HatTipStuds
			if near and now >= (_hatAt[mover] or 0) then
				_hatAt[mover] = now + Prop.HatTipEverySeconds
				react(mover, SCARECROW, root.Position)
			end
		end
	end
end

-- Steps -------------------------------------------------------------------------------------------

function PropLife.onRender(_dt: number)
	local now = os.clock()
	stepSeat(now)
	stepRide(now) -- Drop 5.1 (S3): after CountrysideLife's step, so on this frame's trailer
end

-- Once per server second: the marks (Drop 5.1: the RideSpot too), the switch and the hats.
function PropLife.onSecond(_dt: number)
	table.clear(_marks)
	for _, tag in { Tags.PropReaction, Tags.SitSpot, Tags.RideSpot } do
		for _, mark in CollectionService:GetTagged(tag) do
			if mark:IsA("Attachment") then
				table.insert(_marks, mark)
			end
		end
	end
	_open = ClientState.fairOpen()
	if not _open then
		standUp()
		endRide(true)
		return
	end
	tipHats(os.clock())
end

function PropLife.init(games: Folder)
	_games = games
	seatedHook("")
	phaseHook(PHASE.None) -- Drop 5.2 (B1)
	ActionBubble.addProvider({
		offer = offer,
		activate = activate,
	})
	ClientState.on(ClientState.Section.FairShared, function()
		_open = ClientState.fairOpen()
	end)
	_open = ClientState.fairOpen()
	PropLife.onSecond(0)
end

return PropLife
