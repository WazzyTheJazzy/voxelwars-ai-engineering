--!strict
-- StallCat: Marmalade, the seed stall's cat (Drop 4.1.4 "Marmalade's rounds": experience report
-- 206's LUAU-SCRIPTER CONTRACT; his template and CatMarks are report 209's, his heart report 211's).
-- It clones ReplicatedStorage.Assets.People.Marmalade into Workspace.ClientFx.Cat and draws him from
-- CatRules on the server clock, so every client sees the same cat and nothing goes over the
-- network. Each frame (FairClient's render list, right after FairLife) it works out his cycle, his
-- pose and Pip's beat:
-- - His eight parts by forward kinematics from the template's pivots (Body about HipPivot, Head and
--   Eyes about NeckPivot, Tail about TailPivot, each leg about its own), in one workspace:BulkMoveTo
--   while he is within Folk.NearStuds of the camera and on screen (CatTier Near); off screen or out
--   to Folk.FarStuds (Mid) his place once a second with still legs; beyond that (Far) nothing. His
--   pose is a function of the clock, so nothing ever needs catching up.
-- - Near only, over the schedule and all local: the glance (Cat.GlanceStuds, HeadTurnDegrees,
--   WatchSeconds, LookAwaySeconds; only where CatRules allows it: on his seat and in a still stop),
--   measured from where his head is and the way it faces now; a slow blink (Cat.BlinkSeconds every
--   BlinkEverySeconds) while he watches; his tail's flick on his seat (TailSwingDegrees over
--   Motion.FloatSeconds after TailRestSeconds); and the yield: your own avatar within Cat.YieldStuds
--   of him, of his way ahead or of his landing eases him up to YieldSideStuds aside (over
--   Motion.SettleSeconds), on your screen only.
-- - His eyes shut (Pip's strokes, a blink) by tinting Eyes the fur's colour (Content.CatLook, with
--   UsePartColor), or, where the engine refuses UsePartColor at run time, by hiding Eyes.
-- - Each landing rings Audio.CatBell at his Body (Sfx.playAt, heard within Cat.BellHearStuds); a
--   floor landing puffs Cat.LandDust DirtPuff specks (Near); each of Pip's strokes sends up one
--   Assets.Ui.CatHeart (report 211: Cat.HeartsAtOnce pooled on Terrain anchors), Near only.
-- - Pip's beat: CatRules.pipAt, from the cat's landing on the counter, goes to FairLife.keeperPet
--   every frame while the camera is within Folk.FarStuds of the cat; farther away he goes home.
-- - GuiService.ReducedMotionEnabled (read once a second): he sits still on CAT_SEAT, Pip stays home.
-- With no template nothing happens and nothing is reported. A template that lacks a part or a
-- pivot, a missing CatMark, or the 4.1.3 cat still on the counter (Hub.SeedStall.Marmalade, which
-- report 209 parks) is reported once and he stays out; without Pip's marks or Pip he never lies
-- down for him. A config problem (CatRules.configProblems, an outing longer than its window)
-- stops init with an error, which FairClient reports.
-- Hooks (local attributes, written on change): on the clone CatState, CatAct, CatRoute, CatCycle,
-- CatPet, CatWatching and CatTier; Studio only, on Workspace.ClientFx.Cat, DevCatOffset (seconds
-- added to the clock) and DevCatForce (a round's id and/or "pet", comma-separated) steer him.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local CatRules = require(ReplicatedStorage.Shared.CatRules)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Cycle = CatRules.Cycle
type Lane = CatRules.Lane
type Mark = CatRules.Mark
type Plans = CatRules.Plans
type Pose = CatRules.Pose

-- One of his parts: its rest CFrame in his pivot's space, its joint, and that joint's pivot as
-- CFrame.new(p) (into) and CFrame.new(-p) (outOf), read once from the template.
type Piece = { part: BasePart, rest: CFrame, joint: string, into: CFrame, outOf: CFrame }

-- A pooled heart (report 211): its Terrain anchor, its clone, the clone's CanvasGroup and UIScale,
-- its use count (an older end timer leaves a reused heart alone), when it showed and its tweens.
type Heart = {
	anchor: Attachment,
	gui: BillboardGui,
	group: CanvasGroup?,
	pop: UIScale?,
	uses: number,
	shownAt: number,
	busy: boolean,
	tweens: { Tween },
}

local Cat = Balance.Cat
local Folk = Balance.Folk
local Motion = Balance.Motion
local Attr = Content.Attributes
local Marks = CatRules.Marks
local States = CatRules.States

local ASSETS, PEOPLE, ASSETS_UI = "Assets", "People", "Ui"
local TEMPLATE = "Marmalade"
local HEART_TEMPLATE, HEART_GROUP, HEART_POP = "CatHeart", "Heart", "PopScale"
local HEART_ANCHOR = "CatHeartAnchor%d"
local SOUND_BELL = "CatBell"
local FX_DUST = "DirtPuff"
local LEGACY_CAT_PATH = { "Hub", "SeedStall", "Marmalade" } -- 4.1.3's cat, parked by report 209
local BODY, HEAD, EYES = "Body", "Head", "Eyes"
local JOINT_ROOT, JOINT_NECK, JOINT_TAIL = "Root", "Neck", "Tail"
-- Each part's joint and its pivot Attachment (report 209); Eyes turns with the Head. Body first:
-- the others hang off it.
local RIG = {
	{ part = "Body", joint = "Root", pivotPart = "Body", pivot = "HipPivot" },
	{ part = "Head", joint = "Neck", pivotPart = "Head", pivot = "NeckPivot" },
	{ part = "Eyes", joint = "Neck", pivotPart = "Head", pivot = "NeckPivot" },
	{ part = "Tail", joint = "Tail", pivotPart = "Tail", pivot = "TailPivot" },
	{ part = "LegFL", joint = "FrontLeft", pivotPart = "LegFL", pivot = "ShoulderPivot" },
	{ part = "LegFR", joint = "FrontRight", pivotPart = "LegFR", pivot = "ShoulderPivot" },
	{ part = "LegHL", joint = "HindLeft", pivotPart = "LegHL", pivot = "HipPivot" },
	{ part = "LegHR", joint = "HindRight", pivotPart = "LegHR", pivot = "HipPivot" },
}
local TIER = table.freeze({ Near = "Near", Mid = "Mid", Far = "Far" })
local FORCE_PET = "pet" -- DevCatForce's word for Pip
local FORCE_TOKENS = "[%w_]+"
local SECOND = 1
local VIEW_RADIUS_STUDS = 2 -- his bounding sphere for the on-screen test (3 studs long, 3 high)
local VIEW_LIFT_STUDS = 1 -- its centre above his paws
local EVENT_LATE_SECONDS = 0.25 -- a landing or a stroke found later than this is let go
local MIN_SPEED = 0.1 -- a slower cat's look ahead uses this speed
local EASE_PARTS = 3 -- the glance eases with a time constant of Motion.SettleSeconds / 3 (4.1.3's)
local STILL_RADIANS = 1e-4 -- a glance or a flick smaller than this is at rest
local PLACE_EPSILON = 1e-4 -- a part closer than this to its last placing is not written again
local IDENTITY = CFrame.identity

local StallCat = {}

local _folder: Folder? = nil
local _isStudio = RunService:IsStudio()
local _rng = Random.new()
local _started = false
local _model: Model? = nil
local _plans: Plans = {}
local _lane: Lane? = nil
local _body: Piece? = nil
local _neck: Piece? = nil -- the Head's piece: the glance turns from its pivot
local _head: BasePart? = nil
local _pieces: { Piece } = {} -- the other seven, in RIG's order
local _parts: { BasePart } = {} -- the eight, Body first, for BulkMoveTo
local _frames: { CFrame } = {}
local _written: { CFrame } = {}
local _eyes: BasePart? = nil
local _eyesTint = true -- UsePartColor takes at run time (else Transparency)
local _eyesShut = false
local _eyesOpenTransparency = 0
local _hearts: { Heart } = {}
local _cycle: Cycle? = nil
local _cycleForce = ""
local _reduced = false
local _reducedPlaced = false
local _secondAt = 0
local _midAt = 0
local _tier = ""
local _lastTau: number? = nil
local _lastCycleN: number? = nil
-- the glance, the blink, the flick and the yield (Near only)
local _glance = 0
local _inRange = false
local _watching = false
local _spellUntil = 0
local _blinkAt: number? = nil -- the next slow blink is due; its timer runs while you are in range
local _blinkUntil = 0 -- a blink under way keeps his eyes shut until this os.clock()
local _swing = 0
local _flickAt = 0
local _flickFrom: number? = nil
local _seated = false
local _yieldAxis: Vector3? = nil
local _yieldAmount = 0
local _warned: { [string]: boolean } = {}

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("StallCat: " .. message)
	end
end

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- A random time within a Balance { low, high } range.
local function between(range: { number }): number
	return _rng:NextNumber(range[1], range[2])
end

local function approach(value: number, target: number, step: number): number
	if value < target then
		return math.min(value + step, target)
	end
	return math.max(value - step, target)
end

-- Reduced motion, read defensively as Hud and LoadingScreen read it.
local function readReducedMotion(): boolean
	return GuiService.ReducedMotionEnabled
end

local function reducedMotion(): boolean
	local ok, on = pcall(readReducedMotion)
	return ok and on == true
end

local function setHook(name: string, value: any)
	local model = _model
	if model then
		ClientState.setHook(model, name, value)
	end
end

-- Setup -------------------------------------------------------------------------------------------

-- The CatMarks by MarkId (Attachments tagged CatMark: where the paws stand and the yaw faced).
local function marksFromWorld(): { [string]: Mark }
	local marks: { [string]: Mark } = {}
	for _, tagged in CollectionService:GetTagged(Content.Tags.CatMark) do
		local id = tagged:GetAttribute(Attr.MarkId)
		if tagged:IsA("Attachment") and typeof(id) == "string" then
			if marks[id] then
				warnOnce("mark" .. id, "CatMark " .. id .. " is tagged twice; the first one counts")
			else
				local frame = tagged.WorldCFrame
				local _, yaw = frame:ToOrientation()
				marks[id] = { position = frame.Position, yaw = yaw }
			end
		end
	end
	return marks
end

-- The marks his hops and rounds need that are not in the world.
local function missingMarks(marks: { [string]: Mark }): { string }
	local missing: { string } = {}
	local function need(id: string)
		if marks[id] == nil and not table.find(missing, id) then
			table.insert(missing, id)
		end
	end
	for _, id in { Marks.Seat, Marks.Loaf, Marks.Land, Marks.Takeoff } do
		need(id)
	end
	for _, route in Content.CatRoutes do
		for _, step in route.steps do
			need(step.mark)
		end
	end
	return missing
end

-- Pip's lane from his home and the KEEPER_ marks, or nil without Pip or a mark.
local function laneOf(marks: { [string]: Mark }): Lane?
	local feet, yaw = FairLife.keeperHome()
	local laneHome, laneEnd, spot = marks[Marks.LaneHome], marks[Marks.LaneEnd], marks[Marks.Pet]
	if feet == nil or laneHome == nil or laneEnd == nil or spot == nil then
		return nil
	end
	return {
		home = { position = feet, yaw = yaw },
		laneHome = laneHome,
		laneEnd = laneEnd,
		pet = spot,
	}
end

-- His rig from a template: every part and pivot RIG names (a part's point read through its CFrame,
-- so it works outside the Workspace), in his pivot's space; false and the first problem otherwise.
local function readRig(model: Model): (boolean, string?)
	local pivot = model:GetPivot()
	table.clear(_pieces)
	table.clear(_parts)
	for _, row in RIG do
		local part: BasePart? = ClientState.find(model, row.part, "BasePart")
		local host: BasePart? = ClientState.find(model, row.pivotPart, "BasePart")
		local attachment: Attachment? = ClientState.find(host, row.pivot, "Attachment")
		if part == nil or host == nil or attachment == nil then
			return false, row.part .. " or " .. row.pivotPart .. "." .. row.pivot
		end
		local at = pivot:PointToObjectSpace(host.CFrame:PointToWorldSpace(attachment.Position))
		local piece: Piece = {
			part = part,
			rest = pivot:ToObjectSpace(part.CFrame),
			joint = row.joint,
			into = CFrame.new(at),
			outOf = CFrame.new(-at),
		}
		table.insert(_parts, part)
		if row.part == BODY then
			_body = piece
		else
			table.insert(_pieces, piece)
		end
		if row.part == HEAD then
			_neck, _head = piece, part
		end
	end
	return true, nil
end

-- His eyes: tinted the fur's colour to shut them (UsePartColor at run time), checked once; where the
-- engine refuses, they hide instead.
local function setupEyes(eyes: BasePart)
	_eyes = eyes
	_eyesOpenTransparency = eyes.Transparency
	local fur = Color3.fromHex(Content.CatLook.furHex)
	_eyesTint = eyes:IsA("UnionOperation")
		and pcall(function()
			local union = eyes :: UnionOperation
			union.Color = fur
			union.UsePartColor = true
			union.UsePartColor = false
		end)
end

local function setEyes(shut: boolean)
	local eyes = _eyes
	if eyes == nil or shut == _eyesShut then
		return
	end
	_eyesShut = shut
	if _eyesTint then
		local ok = pcall(function()
			(eyes :: UnionOperation).UsePartColor = shut
		end)
		if ok then
			return
		end
		_eyesTint = false -- refused after all: hide them from here on
	end
	eyes.Transparency = if shut then 1 else _eyesOpenTransparency
end

-- Report 211's pool: Cat.HeartsAtOnce clones of Assets.Ui.CatHeart, each on its own Terrain anchor
-- (at the origin, unrotated, so Position is the world point), off until a stroke. No template, no
-- hearts, and nothing said.
local function setupHearts()
	local ui = ClientState.find(ReplicatedStorage:FindFirstChild(ASSETS), ASSETS_UI, "Folder")
	local template: BillboardGui? = ClientState.find(ui, HEART_TEMPLATE, "BillboardGui")
	if template == nil then
		return
	end
	for index = 1, Cat.HeartsAtOnce do
		local anchor = Instance.new("Attachment")
		anchor.Name = string.format(HEART_ANCHOR, index)
		local gui = template:Clone()
		gui.Enabled = false
		gui.MaxDistance = Folk.NearStuds
		gui.Adornee = anchor
		local group: CanvasGroup? = ClientState.find(gui, HEART_GROUP, "CanvasGroup")
		gui.Parent = anchor
		anchor.Parent = workspace.Terrain
		table.insert(_hearts, {
			anchor = anchor,
			gui = gui,
			group = group,
			pop = ClientState.find(group, HEART_POP, "UIScale"),
			uses = 0,
			shownAt = -math.huge,
			busy = false,
			tweens = {},
		})
	end
end

-- Drawing ---------------------------------------------------------------------------------------

-- The frame his head turns from: the neck's pivot as his stance holds it, before the glance.
local function neckFrame(pose: Pose, body: CFrame): CFrame
	local neck = _neck :: Piece
	return body * neck.into * (pose.stance.joints[JOINT_NECK] or IDENTITY)
end

-- His body's frame: his pivot (the paws' centre) where the pose and the yield put it, facing his
-- way, dropped, and turned about his hips by the Root joint.
local function bodyFrame(pose: Pose, offset: Vector3): CFrame
	local body = _body :: Piece
	local stance = pose.stance
	local model = CFrame.new(pose.position + offset)
		* CFrame.Angles(0, pose.yaw, 0)
		* CFrame.new(0, -stance.drop, 0)
	return model * body.into * (stance.joints[JOINT_ROOT] or IDENTITY) * body.outOf
end

-- Every part's frame for the pose, the glance's turn (radians about the head's up axis) and the
-- tail's flick (about its own z), written in one BulkMoveTo unless nothing moved.
local function draw(pose: Pose, offset: Vector3, glance: number, flick: number)
	local body = _body :: Piece
	local joints = pose.stance.joints
	local frame = bodyFrame(pose, offset)
	_frames[1] = frame * body.rest
	for index, piece in _pieces do
		local rotation = joints[piece.joint] or IDENTITY
		if piece.joint == JOINT_NECK and glance ~= 0 then
			rotation *= CFrame.Angles(0, glance, 0)
		elseif piece.joint == JOINT_TAIL and flick ~= 0 then
			rotation *= CFrame.Angles(0, 0, flick)
		end
		_frames[index + 1] = frame * piece.into * rotation * piece.outOf * piece.rest
	end
	local moved = #_written ~= #_frames
	if not moved then
		for index, placed in _frames do
			if not placed:FuzzyEq(_written[index], PLACE_EPSILON) then
				moved = true
				break
			end
		end
	end
	if moved then
		workspace:BulkMoveTo(_parts, _frames, Enum.BulkMoveMode.FireCFrameChanged)
		table.move(_frames, 1, #_frames, 1, _written)
	end
end

-- The local overlays (Near only) -----------------------------------------------------------------

-- The glance (4.1.3's spells: watch for Cat.WatchSeconds, look away for LookAwaySeconds) while the
-- pose allows it and the player is within Cat.GlanceStuds of his neck (flat), toward the player at
-- most HeadTurnDegrees, measured in the head's own frame; eased. Returns the turn and whether he
-- watches (CatWatching).
local function stepGlance(pose: Pose, neck: CFrame, now: number, dt: number): (number, boolean)
	local root = ClientState.root()
	local inRange = pose.glance
		and root ~= nil
		and ClientState.flatDistance(neck.Position) <= Cat.GlanceStuds
	if inRange and not _inRange then
		_watching, _spellUntil = true, now + Cat.WatchSeconds
	elseif inRange and now >= _spellUntil then
		_watching = not _watching
		_spellUntil = now + (if _watching then Cat.WatchSeconds else between(Cat.LookAwaySeconds))
	end
	_inRange = inRange
	local watching = inRange and _watching
	local target = 0
	if watching and root then
		local toward = neck:PointToObjectSpace(root.Position)
		local limit = math.rad(Cat.HeadTurnDegrees)
		target = math.clamp(math.atan2(-toward.X, -toward.Z), -limit, limit)
	end
	local ease = 1 - math.exp(-dt / (Motion.SettleSeconds / EASE_PARTS))
	_glance += (target - _glance) * ease
	if target == 0 and math.abs(_glance) < STILL_RADIANS then
		_glance = 0
	end
	return _glance, watching
end

-- A slow blink every Cat.BlinkEverySeconds while you are in his range (the board: he watches you
-- within GlanceStuds, and while he does, a slow blink every 8 to 14 s), his eyes shut for
-- BlinkSeconds. The timer runs while _inRange (stepGlance's, this frame), not per watch spell: a
-- spell lasts Cat.WatchSeconds, shorter than the gap, so a timer restarted with each spell never
-- came due (review 212 #1). A blink shows only while he looks at you (one due while he looks away
-- waits for his next look), and one under way runs its BlinkSeconds out.
local function stepBlink(watching: boolean, now: number): boolean
	if now < _blinkUntil then
		return true
	end
	if not _inRange then
		_blinkAt = nil
		return false
	end
	local blinkAt = _blinkAt
	if blinkAt == nil then
		_blinkAt = now + between(Cat.BlinkEverySeconds)
		return false
	end
	if watching and now >= blinkAt then
		_blinkUntil = now + Cat.BlinkSeconds
		_blinkAt = _blinkUntil + between(Cat.BlinkEverySeconds)
		return true
	end
	return false
end

-- On his seat his tail flicks Cat.TailSwingDegrees out and back over Motion.FloatSeconds after each
-- rest of TailRestSeconds; off it, a flick still running eases out.
local function stepFlick(seated: boolean, now: number, dt: number): number
	if seated and not _seated then
		_flickAt, _flickFrom = now + between(Cat.TailRestSeconds), nil
	end
	_seated = seated
	local flickFrom = _flickFrom
	if seated and flickFrom == nil and now >= _flickAt then
		flickFrom = now
		_flickFrom = now
	end
	local seconds = Motion.FloatSeconds
	if seated and flickFrom and now - flickFrom < seconds then
		_swing = math.rad(Cat.TailSwingDegrees) * math.sin(math.pi * (now - flickFrom) / seconds)
	else
		if flickFrom then
			_flickFrom = nil
			_flickAt = now + between(Cat.TailRestSeconds)
		end
		_swing -= _swing * (1 - math.exp(-dt / (Motion.SettleSeconds / EASE_PARTS)))
		if math.abs(_swing) < STILL_RADIANS then
			_swing = 0
		end
	end
	return _swing
end

-- The yield: while he is on the floor (or about to land on it), your own avatar within
-- Cat.YieldStuds of him, of his way over the next YieldStuds or of his landing eases him up to
-- YieldSideStuds aside, away from you on his left-right axis (fixed for the pass), at
-- YieldSideStuds per Motion.SettleSeconds, and back once clear. The offset applies by the pose's
-- floor share (0 on the counter, eased over a hop's air).
local function stepYield(cycle: Cycle, u: number, pose: Pose, dt: number): Vector3
	local root = ClientState.root()
	local want = 0
	local here = flat(pose.position)
	local target = if root then flat(root.Position) else here
	local lands = pose.lands
	if root and (pose.floor > 0 or lands) then
		local near = pose.floor > 0 and (target - here).Magnitude < Cat.YieldStuds
		if not near and lands then
			near = (target - flat(lands)).Magnitude < Cat.YieldStuds
		elseif not near and pose.speed > 0 then
			local soon = u + Cat.YieldStuds / math.max(pose.speed, MIN_SPEED)
			local span = flat(CatRules.poseAt(cycle, soon, true).position) - here
			local share = if span.Magnitude > 0
				then math.clamp((target - here):Dot(span) / span:Dot(span), 0, 1)
				else 0
			near = (here + span * share - target).Magnitude < Cat.YieldStuds
		end
		if near then
			want = Cat.YieldSideStuds
		end
	end
	if want > 0 and _yieldAxis == nil then
		local left = Vector3.new(-math.cos(pose.yaw), 0, math.sin(pose.yaw))
		local from = (if lands then flat(lands) else here) - target
		_yieldAxis = if left:Dot(from) < 0 then -left else left
	end
	_yieldAmount = approach(_yieldAmount, want, Cat.YieldSideStuds / Motion.SettleSeconds * dt)
	local axis = _yieldAxis
	if _yieldAmount <= 0 then
		_yieldAxis = nil
		return Vector3.zero
	end
	return if axis then axis * _yieldAmount * pose.floor else Vector3.zero
end

-- Off the Near tier the overlays rest at once.
local function restOverlays()
	_glance, _inRange, _watching, _blinkAt, _blinkUntil = 0, false, false, nil, 0
	_swing, _flickFrom, _seated = 0, nil, false
	_yieldAxis, _yieldAmount = nil, 0
end

-- Hearts, the bell, the dust ---------------------------------------------------------------------

local function cancelTweens(heart: Heart)
	for _, tween in heart.tweens do
		tween:Cancel()
	end
	table.clear(heart.tweens)
end

-- One heart for a stroke (report 211): the free entry, else the one shown longest; it starts
-- Cat.HeartAboveStuds over the top of his Head as it stands this frame, pops in from HeartPopFrom,
-- rises HeartRiseStuds over HeartSeconds (settle easing), holds its opacity for the first half and
-- fades over the second (leave easing), then goes back to the pool. Drop 5.1 (buglist #114,
-- report 213b #1): it goes back only once its fade has ended (the fade's own Completed, clear
-- then), so the heart never vanishes at about 18% opacity when the half-way delay runs late.
local function sendHeart(head: BasePart, now: number)
	local chosen: Heart? = nil
	for _, heart in _hearts do
		if not heart.busy then
			chosen = heart
			break
		elseif chosen == nil or heart.shownAt < chosen.shownAt then
			chosen = heart
		end
	end
	if chosen == nil then
		return
	end
	local heart = chosen
	cancelTweens(heart)
	heart.uses += 1
	local uses = heart.uses
	heart.busy, heart.shownAt = true, now
	heart.anchor.Position = head.Position + Vector3.new(0, head.Size.Y / 2 + Cat.HeartAboveStuds, 0)
	heart.gui.StudsOffsetWorldSpace = Vector3.zero
	local group = heart.group
	if group then
		group.GroupTransparency = 0
	end
	heart.gui.Enabled = true
	local pop = heart.pop
	if pop then
		pop.Scale = Cat.HeartPopFrom
		table.insert(heart.tweens, Fx.tween(pop, "pop", { Scale = 1 }))
	end
	local seconds = Cat.HeartSeconds
	local rise = Vector3.new(0, Cat.HeartRiseStuds, 0)
	table.insert(
		heart.tweens,
		Fx.tween(heart.gui, "settle", { StudsOffsetWorldSpace = rise }, seconds)
	)
	local function retire(_state: Enum.PlaybackState?)
		if heart.uses == uses then
			if group then
				group.GroupTransparency = 1
			end
			heart.gui.Enabled = false
			heart.busy = false
		end
	end
	task.delay(seconds / 2, function()
		if heart.uses ~= uses then
			return
		elseif group == nil then
			task.delay(seconds / 2, retire)
			return
		end
		local fade = Fx.tween(group, "leave", { GroupTransparency = 1 }, seconds / 2)
		table.insert(heart.tweens, fade)
		fade.Completed:Once(retire)
	end)
end

-- The landings and the strokes between the last frame and this one (tau, seconds into the outing):
-- the bell at each landing (and a floor landing's dust, Near), a heart at each stroke (Near). A
-- new cycle, a clock that went back (Studio's offset) or an event found too late starts nothing.
local function playEvents(cycle: Cycle, tau: number, near: boolean, at: Vector3)
	local last, lastN = _lastTau, _lastCycleN
	_lastTau, _lastCycleN = tau, cycle.n
	if last == nil or lastN ~= cycle.n or tau < last then
		return
	end
	local timeline = cycle.timeline
	local body = _parts[1]
	for _, landing in timeline.landings do
		if landing.at > last and landing.at <= tau and tau - landing.at < EVENT_LATE_SECONDS then
			Sfx.playAt(SOUND_BELL, if near then body else at, { rollOff = Cat.BellHearStuds })
			if near and landing.floor then
				Fx.burst(FX_DUST, at, Cat.LandDust)
			end
		end
	end
	local head = _head
	if not near or head == nil then
		return
	end
	for _, strokeAt in timeline.strokes do
		if strokeAt > last and strokeAt <= tau and tau - strokeAt < EVENT_LATE_SECONDS then
			sendHeart(head, os.clock())
		end
	end
end

-- The cycle ---------------------------------------------------------------------------------------

-- Studio's DevCatForce, parsed: a round's id and whether "pet" is on.
local function forceOf(text: string): (string?, boolean)
	local route: string? = nil
	local pet = false
	for token in string.gmatch(text, FORCE_TOKENS) do
		if token == FORCE_PET then
			pet = true
		elseif _plans[token] then
			route = token
		end
	end
	return route, pet
end

-- Cycle n's draw (with Studio's DevCatForce), worked out once per cycle and force.
local function cycleFor(n: number): Cycle?
	local folder = _folder
	local force = ""
	if _isStudio and folder then
		local value = folder:GetAttribute(Attr.DevCatForce)
		force = if typeof(value) == "string" then value else ""
	end
	local cycle = _cycle
	if cycle and cycle.n == n and _cycleForce == force then
		return cycle
	end
	local route, pet = forceOf(force)
	_cycle, _cycleForce = CatRules.cycle(n, _plans, route, pet), force
	return _cycle
end

-- The server's time on the cat's clock (plus Studio's DevCatOffset).
local function clockNow(): number
	local offset = 0
	local folder = _folder
	if _isStudio and folder then
		offset = ClientState.finite(folder:GetAttribute(Attr.DevCatOffset)) or 0
	end
	return ClientState.serverNow() + offset
end

-- Whether his bounding sphere is in the camera's view.
local function inView(camera: Camera, centre: Vector3): boolean
	local point = camera:WorldToViewportPoint(centre)
	if point.Z <= -VIEW_RADIUS_STUDS then
		return false
	end
	local size = camera.ViewportSize
	local depth = math.max(point.Z, VIEW_RADIUS_STUDS)
	local margin = VIEW_RADIUS_STUDS
		* size.Y
		/ (2 * depth * math.tan(math.rad(camera.FieldOfView) / 2))
	return point.X >= -margin
		and point.X <= size.X + margin
		and point.Y >= -margin
		and point.Y <= size.Y + margin
end

local function tierOf(camera: Camera?, position: Vector3): string
	if camera == nil then
		return TIER.Far
	end
	local centre = position + Vector3.new(0, VIEW_LIFT_STUDS, 0)
	local distance = (centre - camera.CFrame.Position).Magnitude
	if distance > Folk.FarStuds then
		return TIER.Far
	elseif distance <= Folk.NearStuds and inView(camera, centre) then
		return TIER.Near
	end
	return TIER.Mid
end

-- Pip's beat for this cycle at u, or nil (no Pip, the cat's not lying for him, or not yet / over).
local function pipFor(cycle: Cycle, u: number): CatRules.PipPose?
	local lane = _lane
	if lane == nil or not cycle.pet then
		return nil
	end
	local timeline = cycle.timeline
	local since = u - cycle.startsAt - timeline.landedAt
	if since < 0 or since >= timeline.pipSeconds then
		return nil
	end
	return CatRules.pipAt(lane, since)
end

local function setHooks(cycle: Cycle, pose: Pose, watching: boolean)
	setHook(Attr.CatState, pose.state)
	setHook(Attr.CatAct, pose.act)
	setHook(Attr.CatRoute, cycle.routeId)
	setHook(Attr.CatCycle, cycle.n)
	setHook(Attr.CatPet, cycle.pet)
	setHook(Attr.CatWatching, watching)
	setHook(Attr.CatTier, _tier)
end

-- Public ---------------------------------------------------------------------------------------

-- Every frame (after FairLife): his cycle, his tier, his pose and Pip's beat.
function StallCat.onRender(dt: number)
	if not _started then
		return
	end
	local now = os.clock()
	if now >= _secondAt then
		_secondAt = now + SECOND
		_reduced = reducedMotion()
	end
	local n, u = CatRules.clock(clockNow())
	local cycle = cycleFor(n)
	if cycle == nil then
		return
	end
	if _reduced then
		-- he sits still on his seat; Pip stays home
		FairLife.keeperPet(nil)
		restOverlays()
		setEyes(false)
		local seated = CatRules.poseAt(cycle, -math.huge, true)
		if not _reducedPlaced then
			_reducedPlaced = true
			draw(seated, Vector3.zero, 0, 0)
		end
		_lastTau = nil
		setHooks(cycle, seated, false)
		return
	end
	_reducedPlaced = false
	local pose = CatRules.poseAt(cycle, u, false)
	local camera = workspace.CurrentCamera
	local tier = tierOf(camera, pose.position)
	if tier ~= _tier then
		_tier = tier
		_midAt = 0 -- a tier change writes his place at once
	end
	if tier == TIER.Far then
		FairLife.keeperPet(nil)
		restOverlays()
		_lastTau = nil
		setHooks(cycle, pose, false)
		return
	end
	FairLife.keeperPet(pipFor(cycle, u))
	local tau = u - cycle.startsAt
	local watching = false
	local at = pose.position
	if tier == TIER.Near then
		local offset = stepYield(cycle, u, pose, dt)
		local glance
		glance, watching = stepGlance(pose, neckFrame(pose, bodyFrame(pose, offset)), now, dt)
		local flick = stepFlick(pose.state == States.Seat, now, dt)
		setEyes(pose.eyesShut or stepBlink(watching, now))
		draw(pose, offset, glance, flick)
		at = pose.position + offset
	else
		restOverlays()
		setEyes(pose.eyesShut)
		if now >= _midAt then
			_midAt = now + SECOND
			draw(CatRules.poseAt(cycle, u, true), Vector3.zero, 0, 0)
		end
	end
	playEvents(cycle, tau, tier == TIER.Near, at)
	setHooks(cycle, pose, watching)
end

-- Clones the template into folder (Workspace.ClientFx.Cat) on his seat, reads his marks, lays out
-- the rounds and pools the hearts. Errors on a config problem (FairClient reports it and leaves
-- him out); a missing template, part, pivot or mark leaves him out quietly or with one warning.
function StallCat.init(folder: Folder)
	_folder = folder
	local problems = CatRules.configProblems()
	assert(#problems == 0, "StallCat: " .. table.concat(problems, "; "))
	local people = ClientState.find(ReplicatedStorage:FindFirstChild(ASSETS), PEOPLE, "Folder")
	local template: Model? = ClientState.find(people, TEMPLATE, "Model")
	if template == nil then
		return -- no cat in this build: nothing to draw, nothing to report
	end
	if ClientState.mapChild(LEGACY_CAT_PATH) then
		warnOnce(
			"legacy",
			"Hub.SeedStall.Marmalade still sits on the counter; the walking cat stays out"
		)
		return
	end
	local marks = marksFromWorld()
	local missing = missingMarks(marks)
	if #missing > 0 then
		warnOnce("marks", "no CatMark " .. table.concat(missing, ", ") .. "; Marmalade stays out")
		return
	end
	_lane = laneOf(marks)
	local plans, compileProblems = CatRules.compileAll(marks, _lane ~= nil)
	assert(#compileProblems == 0, "StallCat: " .. table.concat(compileProblems, "; "))
	_plans = plans
	local clone = template:Clone()
	local ok, problem = readRig(clone)
	local eyes: BasePart? = ClientState.find(clone, EYES, "BasePart")
	if not ok or eyes == nil then
		clone:Destroy()
		warnOnce("rig", "Assets.People.Marmalade lacks " .. tostring(problem) .. "; he stays out")
		return
	end
	_model = clone
	setupEyes(eyes)
	setupHearts()
	-- his first pose before he is in the world, so no frame shows him standing on his seat
	local n, u = CatRules.clock(clockNow())
	local cycle = cycleFor(n)
	if cycle then
		local pose = CatRules.poseAt(cycle, u, true)
		local body = _body :: Piece
		local frame = bodyFrame(pose, Vector3.zero)
		body.part.CFrame = frame * body.rest
		for _, piece in _pieces do
			local rotation = pose.stance.joints[piece.joint] or IDENTITY
			piece.part.CFrame = frame * piece.into * rotation * piece.outOf * piece.rest
		end
	end
	clone.Parent = folder
	_started = true
	setHook(Attr.CatWatching, false)
end

return StallCat
