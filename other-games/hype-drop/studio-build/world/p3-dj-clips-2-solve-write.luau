assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, chunk 2: solves the four DJ clips (report 06 E3, report 09 #F9) on
-- Workspace.DJ_R15Rig's own joint geometry and writes them as KeyframeSequences into
-- ServerStorage.RBX_ANIMSAVES.DJ_R15Rig, an ObjectValue whose Value is the rig, so the Animation
-- Editor's Load menu lists them for that rig. Run in execute_luau, datamodel_type "Edit", after
-- chunk 1. Rerunnable: it replaces only these four KeyframeSequences. WRITE = false solves and
-- reports without writing anything.
local WRITE = true

local ServerStorage = game:GetService("ServerStorage")

local rig = workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "Workspace.DJ_R15Rig is missing: run chunk 1 first")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
assert(humanoid, "Workspace.DJ_R15Rig has no Humanoid")

local rad, deg = math.rad, math.deg

-- 1. Where the DJ stands in game. Poses are solved in the root's own space (x right, y up, -z
-- forward), so the booth x cancels and cx = 0 here. Root: architecture A:397 placeAtDeck =
-- DeckSpot.CFrame + (0, Stage.RootHeightOffset 3, 0), DeckSpot (cx, 4.5, -28) facing +Z (A:1003).
-- Deck: report 09 RB3/RB4 and #F9 (DeckBody x -4..4, y 4..8, z -26..-23, plateau 7.65, knobs and
-- faders to 8.0; JogL top (cx - 2.28, 7.84, -24.5)).
local ROOT_IN_GAME = CFrame.new(0, 4.5 + 3, -28) * CFrame.Angles(0, math.pi, 0)
local JOG_L_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-2.28, 7.84, -24.5)) -- right hand rests here
local MIXER_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(0, 7.95, -24.5)) -- left hand, on the faders
local deckCornerA = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-4, 4, -26))
local deckCornerB = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(4, 8, -23))
local DECK_MIN, DECK_MAX = deckCornerA:Min(deckCornerB), deckCornerA:Max(deckCornerB)

-- 2. The stance every clip shares, so a cross-fade never slides the feet. The default R15 arm
-- reaches 1.78 studs from the shoulder pivot to the hand centre and the jog centre is 3.5 studs
-- ahead of the root, so the hips stand closer to the deck than the anchored root and the torso
-- leans in.
local STANCE = Vector3.new(0.6, -0.08, -1.2) -- hips: 0.6 right (between jog and mixer), 0.08 down, 1.2 forward
local HIP_PITCH, WAIST_PITCH = 6, 6 -- lean over the decks, degrees
local REACH = Vector3.new(0, 0.03, -0.5) -- shoulders slide forward onto the decks (torso frame)
local FOOT_Z = -0.75 -- ankles stand a little behind the hips
local TOE_OUT = 8 -- degrees
local ELBOW_POLE = Vector3.new(1, 0.15, 0.2) -- elbows wing out and up, clear of the deck top (x mirrored for the left)
-- deck top in root space for the clearance check: plateau 7.65; knobs and faders reach 8.0 only on
-- the mixer between the jog wells (x within 1.3 of the centre, inset 0.5 from the front and back)
local PLATEAU_TOP, KNOB_TOP, MIXER_HALF_WIDTH, MIXER_Z_MIN, MIXER_Z_MAX = 7.65 - 7.5, 8.0 - 7.5, 1.3, -4.5, -2.5

-- 3. The rig's joints: child part, joint name, parent part (parents listed before children).
local JOINTS = {
	{ "LowerTorso", "Root", "HumanoidRootPart" },
	{ "UpperTorso", "Waist", "LowerTorso" },
	{ "Head", "Neck", "UpperTorso" },
	{ "RightUpperArm", "RightShoulder", "UpperTorso" },
	{ "RightLowerArm", "RightElbow", "RightUpperArm" },
	{ "RightHand", "RightWrist", "RightLowerArm" },
	{ "LeftUpperArm", "LeftShoulder", "UpperTorso" },
	{ "LeftLowerArm", "LeftElbow", "LeftUpperArm" },
	{ "LeftHand", "LeftWrist", "LeftLowerArm" },
	{ "RightUpperLeg", "RightHip", "LowerTorso" },
	{ "RightLowerLeg", "RightKnee", "RightUpperLeg" },
	{ "RightFoot", "RightAnkle", "RightLowerLeg" },
	{ "LeftUpperLeg", "LeftHip", "LowerTorso" },
	{ "LeftLowerLeg", "LeftKnee", "LeftUpperLeg" },
	{ "LeftFoot", "LeftAnkle", "LeftLowerLeg" },
}
local parentOf, c0, c1, size = {}, {}, {}, {}
for _, row in JOINTS do
	local child, jointName, parent = row[1], row[2], row[3]
	local part = rig:FindFirstChild(child)
	local joint = part and part:FindFirstChild(jointName)
	assert(part and part:IsA("BasePart") and joint, "DJ_R15Rig is missing " .. child .. "." .. jointName)
	parentOf[child] = parent
	if joint:IsA("Motor6D") then
		c0[child], c1[child] = joint.C0, joint.C1
	else -- AnimationConstraint: Attachment0 on the parent, Attachment1 on the child
		c0[child], c1[child] = joint.Attachment0.CFrame, joint.Attachment1.CFrame
	end
	size[child] = part.Size
end

-- Forward kinematics: part CFrames in root space from joint transforms (Pose.CFrame values).
local function fk(T)
	local cf = { HumanoidRootPart = CFrame.identity }
	for _, row in JOINTS do
		local child = row[1]
		cf[child] = cf[parentOf[child]] * c0[child] * (T[child] or CFrame.identity) * c1[child]:Inverse()
	end
	return cf
end

local REST = fk({})
local ANKLE_Y = (REST.RightFoot * c1.RightFoot).Position.Y
local HIP_HALF_SPAN = (REST.RightUpperLeg * c1.RightUpperLeg).Position.X

-- pitch > 0 leans or looks forward and down, yaw > 0 turns to the DJ's right, roll > 0 tips right
local function rot(pitch: number, yaw: number?, roll: number?): CFrame
	return CFrame.fromOrientation(-rad(pitch), -rad(yaw or 0), -rad(roll or 0))
end
local function hinge(radians: number): CFrame -- about the joint's own X axis
	return CFrame.Angles(radians, 0, 0)
end
local function pairFrame(a: Vector3, b: Vector3): CFrame
	local x = a.Unit
	local y = (b - x * b:Dot(x)).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
end
-- the rotation that turns fromA into toA and, about that axis, fromB toward toB
local function align(fromA: Vector3, fromB: Vector3, toA: Vector3, toB: Vector3): CFrame
	return pairFrame(toA, toB) * pairFrame(fromA, fromB):Inverse()
end

-- The joint frame on the parent side, optionally slid by `offset` (a translated Pose).
local function jointFrame(cf, child: string, offset: Vector3?): CFrame
	return cf[parentOf[child]] * c0[child] * CFrame.new(offset or Vector3.zero)
end
-- Gives `child` the root-space rotation R about its joint and records the joint transform.
local function place(T, cf, child: string, R: CFrame, offset: Vector3?)
	local frame0 = jointFrame(cf, child, offset)
	local rel = frame0.Rotation:Inverse() * R * c1[child].Rotation
	T[child] = CFrame.new(offset or Vector3.zero) * rel
	cf[child] = frame0 * rel * c1[child]:Inverse()
end

-- Two-bone IK: the end joint (wrist or ankle) of upper > lower > tip lands where a tip part at
-- tipCF has it. The middle joint is a hinge about its own X axis (sign 1 bends the lower bone
-- forward, an elbow; -1 back, a knee) and points toward `pole`. Returns the hinge angle in degrees.
local function solveLimb(T, cf, upper: string, lower: string, tip: string, tipCF: CFrame, pole: Vector3, sign: number, offset: Vector3?): number
	local S = jointFrame(cf, upper, offset).Position
	local W = (tipCF * c1[tip]).Position
	local u = c0[lower].Position - c1[upper].Position -- upper bone, joint to joint, upper frame
	local f = c0[tip].Position - c1[lower].Position -- lower bone, joint to joint, lower frame
	local function lowerRot(a: number): CFrame
		return c0[lower].Rotation * hinge(sign * a) * c1[lower].Rotation:Inverse()
	end
	local function span(a: number): number
		return (u + lowerRot(a):VectorToWorldSpace(f)).Magnitude
	end
	local d = (W - S).Magnitude
	local lo, hi = 0, rad(160)
	local a
	if d >= span(lo) then
		a = lo -- out of reach: the limb straightens toward the target
	elseif d <= span(hi) then
		a = hi
	else
		for _ = 1, 40 do
			local mid = (lo + hi) / 2
			if span(mid) > d then
				lo = mid
			else
				hi = mid
			end
		end
		a = (lo + hi) / 2
	end
	local v = u + lowerRot(a):VectorToWorldSpace(f)
	local uPerp = u - v.Unit * u:Dot(v.Unit)
	if uPerp.Magnitude < 1e-4 then
		uPerp = Vector3.new(0, 0, sign)
	end
	local toW = W - S
	local polePerp = pole - toW.Unit * pole:Dot(toW.Unit)
	place(T, cf, upper, align(v, uPerp, toW, polePerp), offset)
	T[lower] = hinge(sign * a)
	cf[lower] = cf[upper] * c0[lower] * T[lower] * c1[lower]:Inverse()
	place(T, cf, tip, tipCF.Rotation)
	return deg(a)
end

-- Points `upper`'s long axis (its own -Y) along `dir` with its front (-Z) toward `front`, bends the
-- middle hinge `bendDeg` forward and gives the tip the joint transform `tipRel`.
local function aimLimb(T, cf, upper: string, lower: string, tip: string, dir: Vector3, front: Vector3, bendDeg: number, tipRel: CFrame, offset: Vector3?)
	place(T, cf, upper, align(Vector3.new(0, -1, 0), Vector3.new(0, 0, -1), dir, front), offset)
	T[lower] = hinge(rad(bendDeg))
	cf[lower] = cf[upper] * c0[lower] * T[lower] * c1[lower]:Inverse()
	T[tip] = tipRel
	cf[tip] = cf[lower] * c0[tip] * tipRel * c1[tip]:Inverse()
end

local function torso(T, cf, p)
	T.LowerTorso = CFrame.new(p.hips) * rot(p.hipPitch, p.hipYaw, p.hipRoll)
	T.UpperTorso = rot(p.waistPitch, p.waistYaw, p.waistRoll)
	for name, frame in fk(T) do
		cf[name] = frame
	end
	-- the head's angles are against the upright root: the neck takes up the torso's lean
	place(T, cf, "Head", rot(p.headPitch, p.headYaw, p.headRoll))
end

local function legs(T, cf)
	for _, side in { "Right", "Left" } do
		local s = if side == "Right" then 1 else -1
		local ankle = Vector3.new(STANCE.X + s * HIP_HALF_SPAN, ANKLE_Y, FOOT_Z)
		local footCF = CFrame.new(ankle) * rot(0, s * TOE_OUT, 0) * c1[side .. "Foot"]:Inverse()
		solveLimb(T, cf, side .. "UpperLeg", side .. "LowerLeg", side .. "Foot", footCF, Vector3.new(s * 0.2, 0, -1), -1)
	end
end

-- A hand resting flat on a deck surface point (plus a nudge), its front along the reach.
local function handOnDeck(T, cf, side: string, surface: Vector3, nudge: Vector3?): number
	local s = if side == "Right" then 1 else -1
	local upper = side .. "UpperArm"
	local center = surface + Vector3.new(0, size[side .. "Hand"].Y / 2, 0) + (nudge or Vector3.zero)
	local S = jointFrame(cf, upper, REACH).Position
	local heading = Vector3.new(center.X - S.X, 0, center.Z - S.Z)
	local handCF = CFrame.lookAt(center, center + heading)
	local pole = Vector3.new(s * ELBOW_POLE.X, ELBOW_POLE.Y, ELBOW_POLE.Z)
	return solveLimb(T, cf, upper, side .. "LowerArm", side .. "Hand", handCF, pole, 1, REACH)
end

local function build(spec)
	local T, cf = {}, {}
	torso(T, cf, spec)
	legs(T, cf)
	local bends = {}
	for _, side in { "Right", "Left" } do
		local arm = spec[side]
		if arm.on then
			bends[side] = handOnDeck(T, cf, side, arm.on, arm.nudge)
		else
			aimLimb(T, cf, side .. "UpperArm", side .. "LowerArm", side .. "Hand", arm.aim, arm.front, arm.bend, arm.wrist or CFrame.identity, arm.reach)
			bends[side] = arm.bend
		end
	end
	return T, fk(T), bends
end

-- 4. The clips (report 06 E3; 120 BPM reference, 1 beat = 0.5 s; every clip is 1.0 s).
local function deckPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip or 0, 0),
		hipPitch = HIP_PITCH,
		hipRoll = o.sway or 0,
		waistPitch = WAIST_PITCH + (o.hunch or 0),
		waistRoll = -(o.sway or 0) / 2,
		headPitch = o.nod or 0,
		headRoll = o.tilt or 0,
		Right = { on = JOG_L_TOP, nudge = o.jog },
		Left = { on = MIXER_TOP },
	}
end
local DECK_UP = deckPose({ nod = -2 }) -- the groove between beats: hands on the decks, head up

-- DJ_Groove: dip, sway and nod on every beat (t 0 and 0.5); the right hand works the jog between.
local GROOVE_BEAT_1 = deckPose({ dip = -0.15, sway = 4, hunch = 3, nod = 14, tilt = 5 })
local GROOVE = {
	{ 0, GROOVE_BEAT_1 },
	{ 0.25, deckPose({ nod = -3, jog = Vector3.new(-0.15, 0, 0.05) }) },
	{ 0.5, deckPose({ dip = -0.15, sway = -4, hunch = 3, nod = 14, tilt = -5 }) },
	{ 0.75, deckPose({ nod = -3, jog = Vector3.new(0.12, 0, 0.1) }) },
	{ 1, GROOVE_BEAT_1 }, -- equal to the first keyframe: a seamless loop
}

-- DJ_ArmsUp: both arms up in a V on the hit (0.25), a pump on the next beat (0.75), held.
local function armsUpPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip, 0),
		hipPitch = 4,
		waistPitch = o.arch,
		headPitch = o.look,
		Right = { aim = Vector3.new(o.spread, 1, -0.15), front = Vector3.new(0, 0, -1), bend = o.bend, reach = Vector3.new(0, o.shrug, 0) },
		Left = { aim = Vector3.new(-o.spread, 1, -0.15), front = Vector3.new(0, 0, -1), bend = o.bend, reach = Vector3.new(0, o.shrug, 0) },
	}
end
local ARMS_UP_HIT = armsUpPose({ dip = 0, arch = -6, look = -14, spread = 0.35, bend = 8, shrug = 0.12 })
local ARMS_UP = {
	{ 0, DECK_UP },
	{ 0.25, ARMS_UP_HIT },
	{ 0.5, armsUpPose({ dip = -0.08, arch = -2, look = -6, spread = 0.45, bend = 26, shrug = 0.04 }) },
	{ 0.75, ARMS_UP_HIT },
	{ 1, armsUpPose({ dip = -0.04, arch = -4, look = -10, spread = 0.4, bend = 16, shrug = 0.08 }) },
}

-- DJ_Point: the right arm points out to the crowd (+Z, toward the DJ's right) on the hit (0.2),
-- pumps on the next beat (0.7) and returns to the jog; the left hand stays on the mixer.
local POINT_DIR = Vector3.new(0.45, 0.29, -0.84) -- 28 degrees out to the DJ's right, 17 up
local POINT_WRIST = hinge(rad(90)) -- the hand plate lies flat along the arm line
local function pointPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip, 0),
		hipPitch = HIP_PITCH,
		waistPitch = WAIST_PITCH,
		waistYaw = -4, -- the right shoulder comes forward
		headPitch = o.look,
		headYaw = 16, -- looks along the point
		Right = { aim = o.dir, front = Vector3.new(0, 1, 0), bend = o.bend, wrist = POINT_WRIST, reach = Vector3.new(0, 0, -0.15) },
		Left = { on = MIXER_TOP },
	}
end
local POINT = {
	{ 0, DECK_UP },
	{ 0.2, pointPose({ dip = -0.04, look = 4, dir = POINT_DIR, bend = 4 }) },
	{ 0.45, pointPose({ dip = -0.12, look = 9, dir = POINT_DIR + Vector3.new(0, -0.08, 0), bend = 12 }) },
	{ 0.7, pointPose({ dip = -0.04, look = 4, dir = POINT_DIR + Vector3.new(0, 0.04, 0), bend = 4 }) },
	{ 1, DECK_UP },
}

-- DJ_Hush: hands lift off the decks and the head drops at once (hit 0), held 0.4 s, then the DJ
-- rises into the arms-up V so a late hand-off to DJ_ArmsUp still reads as the drop.
local function hushPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip, 0),
		hipPitch = o.hip,
		waistPitch = o.waist,
		headPitch = o.head,
		Right = { on = JOG_L_TOP, nudge = Vector3.new(0.15, o.lift, 0.5) },
		Left = { on = MIXER_TOP, nudge = Vector3.new(-0.15, o.lift, 0.5) },
	}
end
local HUSH_RISE = { -- half way from the hush to the V
	hips = STANCE + Vector3.new(0, -0.06, 0),
	hipPitch = 7,
	waistPitch = 2,
	headPitch = 2,
	Right = { aim = Vector3.new(0.5, 0.55, -0.6), front = Vector3.new(0, 0.6, -1), bend = 35, reach = Vector3.new(0, 0.05, -0.1) },
	Left = { aim = Vector3.new(-0.5, 0.55, -0.6), front = Vector3.new(0, 0.6, -1), bend = 35, reach = Vector3.new(0, 0.05, -0.1) },
}
local HUSH = {
	{ 0, hushPose({ dip = -0.16, hip = 9, waist = 9, head = 30, lift = 0.7 }) },
	{ 0.4, hushPose({ dip = -0.2, hip = 10, waist = 10, head = 34, lift = 0.75 }) },
	{ 0.65, HUSH_RISE },
	{ 1, ARMS_UP_HIT },
}

local CLIPS = {
	{ "DJ_Groove", true, Enum.AnimationPriority.Action, GROOVE },
	{ "DJ_ArmsUp", false, Enum.AnimationPriority.Action2, ARMS_UP },
	{ "DJ_Point", false, Enum.AnimationPriority.Action2, POINT },
	{ "DJ_Hush", false, Enum.AnimationPriority.Action3, HUSH },
}

-- 5. Design checks on the solved poses (root space, the root at its in-game height).
local function boxPoints(frame: CFrame, s: Vector3): { Vector3 }
	local points = {}
	for _, x in { -0.5, 0, 0.5 } do
		for _, y in { -0.5, 0, 0.5 } do
			for _, z in { -0.5, 0, 0.5 } do
				table.insert(points, frame:PointToWorldSpace(Vector3.new(x * s.X, y * s.Y, z * s.Z)))
			end
		end
	end
	return points
end
-- signed distance to the deck (< 0 inside): plateau top 7.65, and with knobs, 8.0 over the mixer
local function deckClearance(p: Vector3, withKnobs: boolean): number
	local onMixer = withKnobs and math.abs(p.X) < MIXER_HALF_WIDTH and p.Z > MIXER_Z_MIN and p.Z < MIXER_Z_MAX
	local top = if onMixer then KNOB_TOP else PLATEAU_TOP
	local hi = Vector3.new(DECK_MAX.X, top, DECK_MAX.Z)
	local q = p:Max(DECK_MIN):Min(hi)
	if q == p then
		return -math.min(p.X - DECK_MIN.X, hi.X - p.X, p.Y - DECK_MIN.Y, hi.Y - p.Y, p.Z - DECK_MIN.Z, hi.Z - p.Z)
	end
	return (p - q).Magnitude
end
local TORSO_HEAD = { "LowerTorso", "UpperTorso", "Head" }
local LEGS = { "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg" }
local UPPER_ARMS = { "RightUpperArm", "LeftUpperArm" }
local FOREARMS = { "RightLowerArm", "LeftLowerArm" }
local function bodyClearance(cf, parts, withKnobs: boolean): (number, string)
	local worst, worstPart = math.huge, ""
	for _, name in parts do
		for _, point in boxPoints(cf[name], size[name]) do
			local c = deckClearance(point, withKnobs)
			if c < worst then
				worst, worstPart = c, name
			end
		end
	end
	return worst, worstPart
end
local function handContact(cf, side: string): Vector3 -- centre of the hand's lowest face or edge
	local points = boxPoints(cf[side .. "Hand"], size[side .. "Hand"])
	local minY = math.huge
	for _, point in points do
		minY = math.min(minY, point.Y)
	end
	local sum, n = Vector3.zero, 0
	for _, point in points do
		if point.Y < minY + 0.02 then
			sum += point
			n += 1
		end
	end
	return sum / n
end

local lines = {
	string.format("rest: ankleY=%.3f hipHalfSpan=%.3f handH=%.4f deck root-space min=%s max=%s", ANKLE_Y, HIP_HALF_SPAN, size.RightHand.Y, tostring(DECK_MIN), tostring(DECK_MAX)),
}
local built = {}
for _, clip in CLIPS do
	local name, loop, priority, frames = clip[1], clip[2], clip[3], clip[4]
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = name
	sequence.Loop = loop
	sequence.Priority = priority
	local hipOk = pcall(function()
		sequence.AuthoredHipHeight = humanoid.HipHeight
	end)
	for _, frame in frames do
		local time, spec = frame[1], frame[2]
		local T, cf, bends = build(spec)
		local torsoClear = bodyClearance(cf, TORSO_HEAD, true)
		local legsClear = bodyClearance(cf, LEGS, true)
		local upperArmsPlateau = bodyClearance(cf, UPPER_ARMS, false)
		local forearmsPlateau = bodyClearance(cf, FOREARMS, false)
		local upperArmsKnobs = bodyClearance(cf, UPPER_ARMS, true)
		local forearmsKnobs = bodyClearance(cf, FOREARMS, true)
		local headLook = cf.Head.LookVector
		local footErr = 0
		for _, side in { "Right", "Left" } do
			local s = if side == "Right" then 1 else -1
			local ankle = (cf[side .. "Foot"] * c1[side .. "Foot"]).Position
			footErr = math.max(footErr, (ankle - Vector3.new(STANCE.X + s * HIP_HALF_SPAN, ANKLE_Y, FOOT_Z)).Magnitude)
		end
		local line = string.format(
			"%s t=%.2f bend R%.0f L%.0f | clear torso+head %.2f legs %.2f | arms vs plateau upper %.2f fore %.2f, vs knobs upper %.2f fore %.2f | head %+.0f deg foot err %.3f",
			name, time, bends.Right, bends.Left, torsoClear, legsClear, upperArmsPlateau, forearmsPlateau, upperArmsKnobs, forearmsKnobs, deg(math.asin(headLook.Y)), footErr
		)
		local headTop = -math.huge
		for _, point in boxPoints(cf.Head, size.Head) do
			headTop = math.max(headTop, point.Y)
		end
		for _, side in { "Right", "Left" } do
			local arm = spec[side]
			if arm.on then
				local miss = handContact(cf, side) - (arm.on + (arm.nudge or Vector3.zero))
				line ..= string.format(" | %s miss %.3f (dy %+.3f)", side, miss.Magnitude, miss.Y)
			else
				local hand = cf[side .. "Hand"].Position
				local shoulder = jointFrame(cf, side .. "UpperArm", arm.reach).Position
				line ..= string.format(" | %s hand-headTop %+.2f ahead %.2f", side, hand.Y - headTop, shoulder.Z - hand.Z)
			end
		end
		table.insert(lines, line)
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = time
		local function makePose(partName: string, parent: Instance)
			local pose = Instance.new("Pose")
			pose.Name = partName
			pose.CFrame = T[partName] or CFrame.identity
			pose.EasingStyle = Enum.PoseEasingStyle.Cubic
			pose.EasingDirection = Enum.PoseEasingDirection.InOut
			pose.Weight = if partName == "HumanoidRootPart" then 0 else 1
			for _, row in JOINTS do
				if parentOf[row[1]] == partName then
					makePose(row[1], pose)
				end
			end
			pose.Parent = parent
		end
		makePose("HumanoidRootPart", keyframe)
		keyframe.Parent = sequence
	end
	table.insert(lines, string.format("%s: %d keyframes, Loop %s, %s, AuthoredHipHeight %s", name, #sequence:GetChildren(), tostring(sequence.Loop), tostring(sequence.Priority), if hipOk then string.format("%.3f", sequence.AuthoredHipHeight) else "NOT SET"))
	table.insert(built, sequence)
end

if not WRITE then
	for _, sequence in built do
		sequence:Destroy()
	end
	table.insert(lines, "DRY RUN: nothing written")
	return table.concat(lines, "\n")
end

-- 6. Write: ServerStorage.RBX_ANIMSAVES.DJ_R15Rig (ObjectValue -> the rig) > the four sequences.
local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
local holder = saves:FindFirstChild("DJ_R15Rig")
if holder and not holder:IsA("ObjectValue") then
	error("ServerStorage.RBX_ANIMSAVES.DJ_R15Rig exists but is a " .. holder.ClassName)
end
if not holder then
	holder = Instance.new("ObjectValue")
	holder.Name = "DJ_R15Rig"
	holder.Value = rig
	holder.Parent = saves
end
holder.Value = rig -- re-point after a rig rebuild
for _, sequence in built do
	local old = holder:FindFirstChild(sequence.Name)
	if old then
		old:Destroy()
	end
	sequence.Parent = holder
	task.wait()
end
local names = {}
for _, child in holder:GetChildren() do
	table.insert(names, child.Name)
end
table.insert(lines, "WROTE " .. holder:GetFullName() .. " (Value " .. holder.Value:GetFullName() .. "): " .. table.concat(names, ", "))
return table.concat(lines, "\n")
