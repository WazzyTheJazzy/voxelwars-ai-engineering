--!strict
-- Trail: the sparkle trail (architecture-v2 A7, B9). Pooled Assets.Props.TrailDot dots, each with a
-- TrailSparkle, every Trail.DotSpacingStuds along a path from the character to one target, computed
-- on the client (PathfindingService, a straight line when no path is found). It recomputes when the
-- character moved Trail.RecomputeStuds (at most every RecomputeSeconds) and hides on arrival within
-- ArriveStuds or when the target changes. Workspace.ClientFx.Trail carries the test hook Target.
-- A player's own Find seeds press (reason FindSeeds: ActionBubble, Satchel) always answers, and
-- a repeat press for the same target too (Game Master, blind play 24 #1): the camera's yaw turns
-- over Trail.FaceSeconds to look along the trail's first stretch when that is more than
-- Trail.FaceMinDegrees off the camera's look (pitch and zoom kept, CameraType stays Custom, never
-- while a moment holds the camera), then the dots pop once. The automatic onboarding, goal and
-- plot trails never turn the camera.
-- Decision 29 (#70): faceToward is the same turn toward a point, for a moment's own subject
-- (Season: the Prize Pumpkin as it is planted or tended). It starts when the point is more than
-- Trail.FaceMinDegrees off the camera's look and stops where the point shows
-- Trail.FaceAsideDegrees beside the avatar on screen, not hidden behind it. That turn belongs to
-- the moment it names: it carries on while that moment holds the lock, stops for any other moment
-- or a camera that is not Custom, and a trail shown or hidden leaves it be.
-- Drop 5.1 (buglist #65, #31 and #118; reports 218 #2 and 238): press(target, reason) is any own
-- press that shows the way (the goal chip's tap) and answers as Find seeds does; the dots' pop is
-- now a pulse along the way (each dot pops with a burst of its TrailSparkle as the ripple passes,
-- from the feet on), and a press where the player already stands (within Trail.ArriveStuds of
-- the target, so no trail draws) bursts PlotSparkle at the target instead of showing nothing.

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)

local Tuning = Balance.Trail
local Attr = Content.Attributes

local START_SKIP_STUDS = 2 -- the first dot sits this far ahead of the feet
local GROUND_PROBE_STUDS = 12 -- how far down from a target the ground is looked for
local MIN_SEGMENT_STUDS = 0.01
local DEFAULT_HIP_STUDS = 2 -- an R15 hip height, when the humanoid is missing
local FIND_SEEDS = "FindSeeds" -- the reason of a player's own Find seeds press (it always answers)
local FACE_STRETCH_STUDS = 12 -- the trail's first stretch: its first 12 studs (about 3 dots)
local MIN_FLAT_LOOK = 0.01 -- a camera looking nearly straight down has no yaw to turn
local DOT_POP_PEAK = 2 -- the press's pop: each dot grows to twice its size and settles back
local DOT_POP_STAGGER_SECONDS = 0.03 -- dot by dot from the feet onward, a ripple along the way
-- Drop 5.1 (#65, #118): the bursts a press gives off, each at its template's BurstDefault: the
-- dots' own sparkle as the pulse passes each, and the plot-unlock sparkle at a target reached
local PULSE_FX, HERE_FX = "TrailSparkle", "PlotSparkle"
local AGENT = {
	AgentRadius = 2,
	AgentHeight = 5,
	AgentCanJump = false,
	WaypointSpacing = Tuning.DotSpacingStuds,
}

-- A camera yaw turn under way: turn radians in all, applied the eased share so far; the moment it
-- belongs to (nil: none, so any moment stops it) and what runs when it lands.
type Face = {
	startAt: number,
	turn: number,
	applied: number,
	moment: string?,
	landed: (() -> ())?,
}

local Trail = {}

local _folder: Folder? = nil
local _dotTemplate: BasePart? = nil
local _dots: { BasePart } = {}
local _target: Instance? = nil
local _goal: Vector3? = nil
local _reason: string? = nil
local _token = 0
local _computing = false
local _computedAt = 0
local _computedFrom: Vector3? = nil
local _points: { Vector3 } = {} -- the polyline the dots lie on
local _dotSize = Vector3.one -- the TrailDot template's size (a pop returns to it)
local _facePending = false -- a Find seeds press waits for the new layout
local _face: Face? = nil -- the camera's yaw turn under way

-- The point on the ground under (or at) a target: a slot's soil top, a part, a model's pivot.
local function goalOf(target: Instance): Vector3?
	local part: BasePart? = nil
	if target:IsA("BasePart") then
		part = target
	elseif target:IsA("Model") then
		local soil = target:FindFirstChild("Soil")
		part = if soil and soil:IsA("BasePart") then soil else target.PrimaryPart
	end
	local position = if part
		then part.Position
		elseif target:IsA("Model") then target:GetPivot().Position
		else nil
	if position == nil then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { target }
	local character = Players.LocalPlayer.Character
	if character then
		table.insert(exclude, character)
	end
	if _folder and _folder.Parent then
		table.insert(exclude, _folder.Parent :: Instance)
	end
	params.FilterDescendantsInstances = exclude
	local origin = position + Vector3.new(0, GROUND_PROBE_STUDS / 2, 0)
	local hit = workspace:Raycast(origin, Vector3.new(0, -GROUND_PROBE_STUDS, 0), params)
	return if hit then hit.Position else position
end

local function feet(root: BasePart): Vector3
	local humanoid = ClientState.humanoid()
	local hip = if humanoid then humanoid.HipHeight else DEFAULT_HIP_STUDS
	return root.Position - Vector3.new(0, hip + root.Size.Y / 2, 0)
end

local function dotAt(index: number): BasePart?
	local existing = _dots[index]
	if existing then
		return existing
	end
	local source = _dotTemplate
	if source == nil then
		return nil
	end
	local dot = source:Clone()
	dot.Name = "TrailDot" .. index
	dot.Anchored = true
	dot.CanCollide = false
	dot.CanQuery = false
	dot.CanTouch = false
	Fx.attach("TrailSparkle", dot)
	_dots[index] = dot
	return dot
end

-- Dots every DotSpacingStuds along the polyline, from START_SKIP_STUDS on, MaxDots at most.
local function layout(points: { Vector3 })
	local placed = 0
	local untilNext = START_SKIP_STUDS
	for index = 1, #points - 1 do
		local from, to = points[index], points[index + 1]
		local segment = to - from
		local length = segment.Magnitude
		if length > MIN_SEGMENT_STUDS then
			local walked = 0
			while length - walked >= untilNext and placed < Tuning.MaxDots do
				walked += untilNext
				untilNext = Tuning.DotSpacingStuds
				placed += 1
				local dot = dotAt(placed)
				if dot then
					local lift = Tuning.HoverStuds + _dotSize.Y / 2
					dot.Position = from + segment.Unit * walked + Vector3.new(0, lift, 0)
					dot.Parent = _folder
				end
			end
			untilNext -= length - walked
		end
		if placed >= Tuning.MaxDots then
			break
		end
	end
	for index = placed + 1, #_dots do
		_dots[index].Parent = nil
	end
end

-- Camera turns: a Find seeds press, a moment's subject -----------------------------------------

-- The flat direction of the trail's first stretch: from its start to FACE_STRETCH_STUDS along it.
local function firstStretch(): Vector3?
	local points = _points
	if #points < 2 then
		return nil
	end
	local reach = points[#points]
	local left = FACE_STRETCH_STUDS
	for index = 1, #points - 1 do
		local segment = points[index + 1] - points[index]
		if segment.Magnitude >= left then
			reach = points[index] + segment.Unit * left
			break
		end
		left -= segment.Magnitude
	end
	local flat = (reach - points[1]) * Vector3.new(1, 0, 1)
	return if flat.Magnitude > MIN_SEGMENT_STUDS then flat.Unit else nil
end

-- The yaw of a flat direction: CFrame.Angles(0, yaw, 0).LookVector points along it.
local function yawOf(direction: Vector3): number
	return math.atan2(-direction.X, -direction.Z)
end

-- Every shown dot pops once (pop up to DOT_POP_PEAK, settle back), a ripple from the feet onward;
-- Drop 5.1 (#65): each bursts its TrailSparkle as the ripple passes, a pulse along the way.
local function popDots()
	local size = _dotSize
	for index, dot in _dots do
		if dot.Parent ~= nil then
			task.delay((index - 1) * DOT_POP_STAGGER_SECONDS, function()
				if dot.Parent == nil then
					return
				end
				Fx.burst(PULSE_FX, dot.Position)
				dot.Size = size
				local grow = Fx.tween(dot, "pop", { Size = size * DOT_POP_PEAK })
				grow.Completed:Once(function(state: Enum.PlaybackState)
					if state == Enum.PlaybackState.Completed then
						Fx.tween(dot, "settle", { Size = size })
					end
				end)
			end)
		end
	end
end

-- A turn may run while the camera is Custom and no moment other than its own holds the lock.
local function faceAllowed(moment: string?): boolean
	return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom
		and not ClientState.momentRunning(moment)
end

-- A yaw turn toward a flat direction that is more than Trail.FaceMinDegrees off the camera's flat
-- look, ending lead radians short of it (0: along it); nil when none is needed. It never turns
-- away from the direction.
local function newFace(
	direction: Vector3,
	lead: number,
	moment: string?,
	landed: (() -> ())?
): Face?
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude <= MIN_FLAT_LOOK then
		return nil
	end
	local off = (yawOf(direction) - yawOf(flat) + math.pi) % (2 * math.pi) - math.pi
	local turn = math.abs(off) - lead
	if math.deg(math.abs(off)) <= Tuning.FaceMinDegrees or turn <= 0 then
		return nil
	end
	return {
		startAt = os.clock(),
		turn = math.sign(off) * turn,
		applied = 0,
		moment = moment,
		landed = landed,
	}
end

-- The answer to a Find seeds press: a yaw turn when the first stretch is more than
-- Trail.FaceMinDegrees off the camera's look (the dots pop when it ends), else the pop at once.
-- Neither while a moment holds the camera (a moment's own turn then carries on).
local function beginFace()
	_facePending = false
	if not faceAllowed(nil) then
		return
	end
	local stretch = firstStretch()
	_face = if stretch then newFace(stretch, 0, nil, popDots) else nil
	if _face == nil then
		popDots()
	end
end

-- The trail's own turn (a Find seeds press's) ends with the trail it looks along; a moment's turn
-- (Trail.faceToward) does not.
local function dropTrailFace()
	local face = _face
	if face and face.moment == nil then
		_face = nil
	end
end

-- One frame of the turn (FairClient runs it just after the camera): the share of the yaw that Sine
-- InOut adds since the last frame, about a vertical axis through the camera's focus, so pitch and
-- zoom stay and the camera scripts carry on from the new look. Player input adds on top.
local function stepFace(face: Face)
	local camera = workspace.CurrentCamera
	if not faceAllowed(face.moment) then
		_face = nil -- another moment took the camera: the turn stops where it is
		return
	end
	local seconds = Tuning.FaceSeconds
	local alpha = if seconds > 0 then math.clamp((os.clock() - face.startAt) / seconds, 0, 1) else 1
	local eased = (1 - math.cos(alpha * math.pi)) / 2
	local step = face.turn * (eased - face.applied)
	face.applied = eased
	local pivot = camera.Focus.Position
	local spin = CFrame.new(pivot) * CFrame.Angles(0, step, 0) * CFrame.new(-pivot)
	camera.CFrame = spin * camera.CFrame
	if alpha >= 1 then
		_face = nil
		local landed = face.landed
		if landed then
			landed()
		end
	end
end

local function compute()
	local target, goal = _target, _goal
	local root = ClientState.root()
	if target == nil or goal == nil or root == nil then
		_facePending = false -- no character: a press is not answered later
		return
	end
	_token += 1
	local token = _token
	_computing = true
	_computedAt = os.clock()
	_computedFrom = root.Position
	local start = feet(root)
	task.spawn(function()
		local points = { start, goal }
		local path = PathfindingService:CreatePath(AGENT)
		local ok = pcall(function()
			path:ComputeAsync(start, goal)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local waypoints = path:GetWaypoints()
			if #waypoints >= 2 then
				points = {}
				for _, waypoint in waypoints do
					table.insert(points, waypoint.Position)
				end
			end
		end
		_computing = false
		if token == _token and _target == target then
			_points = points
			layout(points)
			if _facePending then
				beginFace()
			end
		end
	end)
end

-- The trail to target for reason; for the target already shown it only takes the new reason. A
-- press always answers (the turn and the pop): at once, or when the new layout lands.
local function showFor(target: Instance, reason: string, press: boolean)
	if _target == target then
		_reason = reason
		if press and (_computing or #_points == 0) then
			_facePending = true
		elseif press then
			beginFace()
		end
		return
	end
	_target = target
	_reason = reason
	_goal = goalOf(target)
	_points = {}
	dropTrailFace()
	_facePending = press
	if _folder then
		ClientState.setHook(_folder, Attr.Target, target:GetFullName())
	end
	compute()
end

-- Drop 5.1 (#65, #118): a player's own press that shows the way (a Find seeds press, the goal
-- chip's tap) always answers: the camera's turn along the way, else the dots' pulse; with the
-- player already within Trail.ArriveStuds of the target (no trail draws), PlotSparkle bursts there.
function Trail.press(target: Instance, reason: string)
	local goal = goalOf(target)
	if goal and ClientState.flatDistance(goal) <= Tuning.ArriveStuds then
		Fx.burst(HERE_FX, goal)
		return
	end
	showFor(target, reason, true)
end

-- Shows the trail to target for reason (a Find seeds press is a press: Trail.press).
function Trail.show(target: Instance, reason: string)
	if reason == FIND_SEEDS then
		Trail.press(target, reason)
	else
		showFor(target, reason, false)
	end
end

-- Hides the trail (only when it shows for reason, if one is given).
function Trail.hide(reason: string?)
	if _target == nil or (reason ~= nil and reason ~= _reason) then
		return
	end
	_target = nil
	_goal = nil
	_reason = nil
	_points = {}
	dropTrailFace()
	_facePending = false
	_token += 1
	for _, dot in _dots do
		dot.Parent = nil
	end
	if _folder then
		ClientState.setHook(_folder, Attr.Target, "")
	end
end

function Trail.reason(): string?
	return _reason
end

function Trail.target(): Instance?
	return _target
end

-- Decision 29 (#70), for a moment's own subject (Season: the Prize Pumpkin as it is planted or
-- tended): the camera's yaw turns over Trail.FaceSeconds toward position when its flat bearing from
-- the camera's focus is more than Trail.FaceMinDegrees off the camera's look, and ends where the
-- point shows Trail.FaceAsideDegrees (aside) off the screen's centre, beside the avatar rather than
-- behind it. The camera orbits its focus at the flat zoom, so (law of sines) the turn stops
-- aside + asin(zoom * sin(aside) / reach) short of the bearing, the sine capped at 1 for a point
-- too near the focus for that. The turn belongs to moment: it carries on while that moment holds
-- the lock and stops where it is for any other moment or a camera that is not Custom. Returns
-- whether a turn started (it replaces one under way).
function Trail.faceToward(position: Vector3, moment: string?): boolean
	local camera = workspace.CurrentCamera
	local focus = camera.Focus.Position
	local reach = (position - focus) * Vector3.new(1, 0, 1)
	if not faceAllowed(moment) or reach.Magnitude <= MIN_SEGMENT_STUDS then
		return false
	end
	local zoom = ((focus - camera.CFrame.Position) * Vector3.new(1, 0, 1)).Magnitude
	local aside = math.rad(Tuning.FaceAsideDegrees)
	local lead = aside + math.asin(math.min(1, zoom * math.sin(aside) / reach.Magnitude))
	local face = newFace(reach.Unit, lead, moment, nil)
	if face then
		_face = face
	end
	return face ~= nil
end

-- Every frame (just after the camera): a camera turn under way, arrival, and a recompute once the
-- character has moved far enough.
function Trail.onRender()
	local face = _face
	if face then
		stepFace(face)
	end
	local goal = _goal
	if _target == nil or goal == nil then
		return
	end
	if ClientState.flatDistance(goal) <= Tuning.ArriveStuds then
		Trail.hide(nil)
		return
	end
	local root = ClientState.root()
	local from = _computedFrom
	if
		root
		and not _computing
		and (from == nil or (root.Position - from).Magnitude > Tuning.RecomputeStuds)
		and os.clock() - _computedAt >= Tuning.RecomputeSeconds
	then
		compute()
	end
end

function Trail.init(folder: Folder)
	_folder = folder
	ClientState.setHook(folder, Attr.Target, "")
	local props = ReplicatedStorage:FindFirstChild("Assets")
	local dot = ClientState.find(ClientState.find(props, "Props", "Folder"), "TrailDot", "BasePart")
	_dotTemplate = dot
	if dot == nil then
		warn("Trail: ReplicatedStorage.Assets.Props.TrailDot is missing; the trail shows no dots")
	else
		_dotSize = dot.Size
	end
end

return Trail
