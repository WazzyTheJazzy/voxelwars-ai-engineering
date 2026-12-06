assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ moves), chunk 1: solves the eight FD4 DJ clips with the Phase 3
-- solver (world/p3-dj-clips-2-solve-write.luau: the same stance, two-bone IK and design checks, with
-- new rows in CLIPS) and writes them as KeyframeSequences into the Clip Editor's own RBX_ANIMSAVES entry
-- for the authoring rig, found by its ObjectValue.Value (report 10 finding 38), next to the four
-- published DJ clips. DJ_GrooveRm is derived from the stored DJ_Groove keyframes: half the dip, sway and
-- nod (and of the hunch, tilt and jog scratch that ride with them). Run in execute_luau, datamodel_type
-- "Edit". The rig may stay in ServerStorage.AuthoringRigs: the solver reads only its attachments and
-- part sizes. Rerunnable: it replaces only these eight sequences and never touches DJ_Groove, DJ_ArmsUp,
-- DJ_Point, DJ_Hush or any other entry. WRITE = false solves, reports and compares each solved sequence
-- with the one the entry holds (keyframe times, every pose's CFrame, Weight and easing, Loop, Priority,
-- AuthoredHipHeight) without writing anything: run S1 wrote with WRITE = true, then left it false.
local WRITE = false

local ServerStorage = game:GetService("ServerStorage")

local NEW_KEYS = { "DJ_GrooveRm", "DJ_HeadBang", "DJ_Scratch", "DJ_CrowdPump", "DJ_Wave", "DJ_Spin", "DJ_VictoryPose", "DJ_Bow" }
local PUBLISHED = { "DJ_Groove", "DJ_ArmsUp", "DJ_Point", "DJ_Hush" }

local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
local rig = (rigs and rigs:FindFirstChild("DJ_R15Rig")) or workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "DJ_R15Rig is missing from ServerStorage.AuthoringRigs")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
assert(humanoid, "DJ_R15Rig has no Humanoid")

-- the Clip Editor's entry for this rig: the one ObjectValue whose Value is the rig (not found by name)
local saves = ServerStorage:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
local entry = nil
for _, child in saves:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == rig then
		assert(entry == nil, "two RBX_ANIMSAVES entries point at DJ_R15Rig")
		entry = child
	end
end
assert(entry, "no RBX_ANIMSAVES entry has Value = DJ_R15Rig")
local grooveSource = entry:FindFirstChild("DJ_Groove")
assert(grooveSource and grooveSource:IsA("KeyframeSequence"), "the DJ entry has no DJ_Groove")

local rad, deg = math.rad, math.deg

-- 1. Where the DJ stands in game (Phase 3, unchanged). Poses are solved in the root's own space (x right,
-- y up, -z forward). Root: placeAtDeck = DeckSpot (cx, 4.5, -28) + Stage.RootHeightOffset 3, facing +Z.
-- Deck: DeckBody x -4..4, y 4..8, z -26..-23, plateau 7.65, knobs and faders to 8.0; JogL top
-- (cx - 2.28, 7.84, -24.5).
local ROOT_IN_GAME = CFrame.new(0, 4.5 + 3, -28) * CFrame.Angles(0, math.pi, 0)
local JOG_L_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-2.28, 7.84, -24.5)) -- right hand rests here
local MIXER_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(0, 7.95, -24.5)) -- left hand, on the faders
local deckCornerA = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-4, 4, -26))
local deckCornerB = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(4, 8, -23))
local DECK_MIN, DECK_MAX = deckCornerA:Min(deckCornerB), deckCornerA:Max(deckCornerB)

-- 2. The stance every deck clip shares (Phase 3, unchanged), so a cross-fade never slides the feet.
local STANCE = Vector3.new(0.6, -0.08, -1.2) -- hips: 0.6 right (between jog and mixer), 0.08 down, 1.2 forward
local HIP_PITCH, WAIST_PITCH = 6, 6 -- lean over the decks, degrees
local REACH = Vector3.new(0, 0.03, -0.5) -- shoulders slide forward onto the decks (torso frame)
local FOOT_Z = -0.75 -- ankles stand a little behind the hips
local TOE_OUT = 8 -- degrees
local ELBOW_POLE = Vector3.new(1, 0.15, 0.2) -- elbows wing out and up, clear of the deck top (x mirrored for the left)
local PLATEAU_TOP, KNOB_TOP, MIXER_HALF_WIDTH, MIXER_Z_MIN, MIXER_Z_MAX = 7.65 - 7.5, 8.0 - 7.5, 1.3, -4.5, -2.5
-- the jog discs (JogL, JogR: MeshParts 2 x 0.18 x 2 at cx -/+ 2.28, tops at 7.84): radius 1, root space
local JOG_CENTRES = { Vector3.new(JOG_L_TOP.X, 0, JOG_L_TOP.Z), Vector3.new(-JOG_L_TOP.X, 0, JOG_L_TOP.Z) }
local JOG_RADIUS, JOG_HEIGHT = 1, 0.18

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
local REST_ANKLE = { Right = (REST.RightFoot * c1.RightFoot).Position, Left = (REST.LeftFoot * c1.LeftFoot).Position }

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

-- Two-bone IK (Phase 3, unchanged): the end joint (wrist or ankle) of upper > lower > tip lands where a
-- tip part at tipCF has it. The middle joint is a hinge about its own X axis (sign 1 bends the lower bone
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
-- middle hinge `bendDeg` forward and gives the tip the joint transform `tipRel` (Phase 3, unchanged).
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

-- Geometry for the checks (Phase 3's section 5 helpers, moved up because DJ_GrooveRm measures with them).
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
-- signed distance to the deck (< 0 inside): plateau top 7.65, and with knobs, 8.0 over the mixer; the jog
-- discs stand on it
local function deckClearance(p: Vector3, withKnobs: boolean): number
	local onMixer = withKnobs and math.abs(p.X) < MIXER_HALF_WIDTH and p.Z > MIXER_Z_MIN and p.Z < MIXER_Z_MAX
	local top = if onMixer then KNOB_TOP else PLATEAU_TOP
	local hi = Vector3.new(DECK_MAX.X, top, DECK_MAX.Z)
	local q = p:Max(DECK_MIN):Min(hi)
	local best = if q == p
		then -math.min(p.X - DECK_MIN.X, hi.X - p.X, p.Y - DECK_MIN.Y, hi.Y - p.Y, p.Z - DECK_MIN.Z, hi.Z - p.Z)
		else (p - q).Magnitude
	for _, centre in JOG_CENTRES do
		local dr = Vector3.new(p.X - centre.X, 0, p.Z - centre.Z).Magnitude - JOG_RADIUS
		local dy = math.abs(p.Y - (JOG_L_TOP.Y - JOG_HEIGHT / 2)) - JOG_HEIGHT / 2
		best = math.min(best, Vector3.new(math.max(dr, 0), math.max(dy, 0), 0).Magnitude + math.min(math.max(dr, dy), 0))
	end
	return best
end
-- signed distance from a point to an oriented box (< 0 inside)
local function boxDepth(p: Vector3, frame: CFrame, s: Vector3): number
	local q = frame:PointToObjectSpace(p)
	local d = Vector3.new(math.abs(q.X), math.abs(q.Y), math.abs(q.Z)) - s / 2
	local outside = Vector3.new(math.max(d.X, 0), math.max(d.Y, 0), math.max(d.Z, 0)).Magnitude
	return outside + math.min(math.max(d.X, d.Y, d.Z), 0)
end
-- The deck's top edges on the DJ's side and the jog rims, every 0.1: a box sampled at 27 points can lean
-- over an edge with no sampled point inside the deck, so these edges are also tested inside each part.
local EDGE_POINTS = {}
for i = 0, 80 do
	table.insert(EDGE_POINTS, Vector3.new(DECK_MIN.X + i * 0.1, PLATEAU_TOP, DECK_MAX.Z)) -- the plateau's back-top edge
end
for i = 0, 26 do
	table.insert(EDGE_POINTS, Vector3.new(-MIXER_HALF_WIDTH + i * 0.1, KNOB_TOP, MIXER_Z_MAX)) -- the knob block's back-top edge
end
for i = 0, 20 do
	table.insert(EDGE_POINTS, Vector3.new(-MIXER_HALF_WIDTH, KNOB_TOP, MIXER_Z_MIN + i * 0.1)) -- its side-top edges
	table.insert(EDGE_POINTS, Vector3.new(MIXER_HALF_WIDTH, KNOB_TOP, MIXER_Z_MIN + i * 0.1))
end
for _, centre in JOG_CENTRES do
	for i = 0, 62 do -- the jog rims
		local a = i * 0.1
		table.insert(EDGE_POINTS, Vector3.new(centre.X + JOG_RADIUS * math.cos(a), JOG_L_TOP.Y, centre.Z + JOG_RADIUS * math.sin(a)))
	end
end
-- the smallest signed gap between these parts and the deck (< 0: overlapping), and the part it is on
local function bodyClearance(cf, parts, withKnobs: boolean): (number, string)
	local worst, worstPart = math.huge, ""
	for _, name in parts do
		for _, point in boxPoints(cf[name], size[name]) do
			local c = deckClearance(point, withKnobs)
			if c < worst then
				worst, worstPart = c, name
			end
		end
		for _, point in EDGE_POINTS do
			if withKnobs or point.Y < KNOB_TOP - 1e-6 then
				local c = boxDepth(point, cf[name], size[name])
				if c < worst then
					worst, worstPart = c, name .. " (a deck edge inside it)"
				end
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
local function lowestY(frame: CFrame, s: Vector3): number
	local m = math.huge
	for _, point in boxPoints(frame, s) do
		m = math.min(m, point.Y)
	end
	return m
end
local function partGap(cf, a: string, b: string): number -- smallest signed distance of a's box points to b's box
	local worst = math.huge
	local frame, s = cf[a], size[a]
	local points = {}
	for _, x in { -0.5, -0.25, 0, 0.25, 0.5 } do
		for _, y in { -0.5, -0.25, 0, 0.25, 0.5 } do
			for _, z in { -0.5, -0.25, 0, 0.25, 0.5 } do
				table.insert(points, frame:PointToWorldSpace(Vector3.new(x * s.X, y * s.Y, z * s.Z)))
			end
		end
	end
	for _, p in points do
		worst = math.min(worst, boxDepth(p, cf[b], size[b]))
	end
	return worst
end
local SOLE_Y = math.min(lowestY(REST.RightFoot, size.RightFoot), lowestY(REST.LeftFoot, size.LeftFoot))

-- Legs. nil: planted on the shared stance (Phase 3). "rest": the rest pose under the hips (the spin's
-- pivoting feet). { blend, lift }: ankles between the rest spot (0) and the stance plant (1), lifted.
local function plantAnkle(side: string): Vector3
	local s = if side == "Right" then 1 else -1
	return Vector3.new(STANCE.X + s * HIP_HALF_SPAN, ANKLE_Y, FOOT_Z)
end
local function legs(T, cf, feet)
	if feet == "rest" then
		return
	end
	for _, side in { "Right", "Left" } do
		local s = if side == "Right" then 1 else -1
		local ankle, toe = plantAnkle(side), TOE_OUT
		if type(feet) == "table" then
			ankle = REST_ANKLE[side]:Lerp(ankle, feet.blend) + Vector3.new(0, feet.lift, 0)
			toe = TOE_OUT * feet.blend
		end
		local footCF = CFrame.new(ankle) * rot(0, s * toe, 0) * c1[side .. "Foot"]:Inverse()
		solveLimb(T, cf, side .. "UpperLeg", side .. "LowerLeg", side .. "Foot", footCF, Vector3.new(s * 0.2, 0, -1), -1)
	end
end

-- A hand resting flat on a deck surface point (plus a nudge), its front along the reach (Phase 3). A hand
-- lifted off the deck (a nudge up) may tilt its front edge up by `tilt` degrees and turn it `yaw` degrees
-- to the DJ's right, which turn it toward the forearm and keep the wrist under 90 degrees, and may raise its
-- elbow (`elbowPole`, x mirrored for the left). `armReach` replaces the shoulder slide REACH for one pose.
local function handOnDeck(T, cf, side: string, surface: Vector3, nudge: Vector3?, tilt: number?, elbowPole: Vector3?, yaw: number?, armReach: Vector3?): number
	local s = if side == "Right" then 1 else -1
	local upper = side .. "UpperArm"
	local reach = armReach or REACH
	local center = surface + Vector3.new(0, size[side .. "Hand"].Y / 2, 0) + (nudge or Vector3.zero)
	local S = jointFrame(cf, upper, reach).Position
	local heading = Vector3.new(center.X - S.X, 0, center.Z - S.Z)
	local handCF = CFrame.lookAt(center, center + heading) * CFrame.Angles(0, -rad(yaw or 0), 0) * CFrame.Angles(rad(tilt or 0), 0, 0)
	local p = elbowPole or ELBOW_POLE
	local pole = Vector3.new(s * p.X, p.Y, p.Z)
	return solveLimb(T, cf, upper, side .. "LowerArm", side .. "Hand", handCF, pole, 1, reach)
end

-- An open hand: the plate lies along the forearm line with its palm (the -Y face) toward `palm`.
local function palmRot(cf, side: string, palm: Vector3): CFrame
	local along = -cf[side .. "LowerArm"].UpVector -- elbow to wrist
	local y = -palm.Unit
	local z = -(along - y * along:Dot(y)).Unit
	return CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
end

-- One keyframe's joint transforms. Arms: `on` a deck surface (IK, Phase 3); `aim` a direction with a
-- bend (Phase 3); or a wrist target, `wristAt` (root space), `fromShoulder` (root space, from the shoulder
-- pivot) or `onChest` (UpperTorso space), reached by IK toward `pole` with a relaxed (straight) wrist.
-- `palm` opens the hand toward a direction. `turn`
-- rotates the whole body about the root's vertical axis (DJ_Spin; the root pose stays Weight 0).
local function build(spec)
	local T, cf = {}, {}
	torso(T, cf, spec)
	legs(T, cf, spec.feet)
	local bends, wristMiss = {}, {}
	for _, side in { "Right", "Left" } do
		local arm = spec[side]
		local hand = side .. "Hand"
		if arm.on then
			bends[side] = handOnDeck(T, cf, side, arm.on, arm.nudge, arm.tilt, arm.pole, arm.yaw, arm.reach)
		elseif arm.fromShoulder or arm.onChest or arm.wristAt then
			local W = if arm.onChest
				then cf.UpperTorso:PointToWorldSpace(arm.onChest)
				elseif arm.wristAt then arm.wristAt
				else jointFrame(cf, side .. "UpperArm", arm.reach).Position + arm.fromShoulder
			local tipCF = CFrame.new(W) * c1[hand]:Inverse()
			bends[side] = solveLimb(T, cf, side .. "UpperArm", side .. "LowerArm", hand, tipCF, arm.pole, 1, arm.reach)
			local palm = arm.palm or (arm.palmLocal and cf.UpperTorso:VectorToWorldSpace(arm.palmLocal))
			if palm then
				place(T, cf, hand, palmRot(cf, side, palm))
			else
				T[hand] = CFrame.identity
				cf[hand] = cf[side .. "LowerArm"] * c0[hand] * c1[hand]:Inverse()
			end
			wristMiss[side] = ((cf[side .. "LowerArm"] * c0[hand]).Position - W).Magnitude
		else
			aimLimb(T, cf, side .. "UpperArm", side .. "LowerArm", hand, arm.aim, arm.front, arm.bend, arm.wrist or CFrame.identity, arm.reach)
			if arm.palm then
				place(T, cf, hand, palmRot(cf, side, arm.palm))
			end
			bends[side] = arm.bend
		end
	end
	if spec.turn then
		T.LowerTorso = rot(0, spec.turn, 0) * T.LowerTorso
	end
	return T, fk(T), bends, wristMiss
end

-- 4. The clips (FD4; 120 BPM reference, 1 beat = 0.5 s: L 1.0 = 2 beats, L 2.0 = 4 beats).
local function deckPose(o)
	local sway, lean = o.sway or 0, o.lean or 0
	return {
		hips = STANCE + Vector3.new(0, o.dip or 0, o.back or 0),
		hipPitch = HIP_PITCH,
		hipRoll = sway + lean / 2,
		waistPitch = WAIST_PITCH + (o.hunch or 0),
		waistRoll = -sway / 2 + lean / 2,
		headPitch = o.nod or 0,
		headYaw = o.look,
		headRoll = o.tilt or 0,
		Right = { on = JOG_L_TOP, nudge = o.jog, tilt = o.jogTilt, pole = o.jogPole, yaw = o.jogYaw, reach = o.jogReach },
		Left = { on = MIXER_TOP, nudge = o.fader, tilt = o.faderTilt, pole = o.faderPole, yaw = o.faderYaw, reach = o.faderReach },
	}
end
local DECK_UP = deckPose({ nod = -2 }) -- Phase 3's deck pose between beats: hands on the decks, head up
local LIFT_POLE = Vector3.new(1, 0.6, 0.2) -- the elbow of a hand lifted off the deck: higher than ELBOW_POLE

-- DJ_GrooveRm: DJ_Groove's own stored keyframes, measured, at half amplitude (Reduced Motion at weight 1).
local function storedPoses(keyframe: Instance): { [string]: CFrame }
	local T = {}
	for _, d in keyframe:GetDescendants() do
		if d:IsA("Pose") and d.Name ~= "HumanoidRootPart" then
			T[d.Name] = d.CFrame
		end
	end
	return T
end
local grooveKeyframes = {}
for _, kf in grooveSource:GetChildren() do
	if kf:IsA("Keyframe") then
		table.insert(grooveKeyframes, kf)
	end
end
table.sort(grooveKeyframes, function(a, b)
	return a.Time < b.Time
end)
local lines = {
	string.format("rest: ankleY=%.3f hipHalfSpan=%.3f soleY=%.3f handH=%.4f deck root-space min=%s max=%s; entry %s (Value %s)", ANKLE_Y, HIP_HALF_SPAN, SOLE_Y, size.RightHand.Y, tostring(DECK_MIN), tostring(DECK_MAX), entry:GetFullName(), rig:GetFullName()),
}
local GROOVE_RM = {}
for _, kf in grooveKeyframes do
	local T = storedPoses(kf)
	local cf = fk(T)
	local hipP, _, hipR = T.LowerTorso:ToOrientation()
	local waistP = T.UpperTorso:ToOrientation()
	local headP, _, headR = cf.Head:ToOrientation()
	local m = {
		dip = T.LowerTorso.Position.Y - STANCE.Y,
		shift = Vector3.new(T.LowerTorso.Position.X - STANCE.X, 0, T.LowerTorso.Position.Z - STANCE.Z).Magnitude,
		sway = -deg(hipR),
		hipPitch = -deg(hipP),
		hunch = -deg(waistP) - WAIST_PITCH,
		nod = -deg(headP),
		tilt = -deg(headR),
		jog = handContact(cf, "Right") - JOG_L_TOP,
		fader = handContact(cf, "Left") - MIXER_TOP,
	}
	table.insert(lines, string.format(
		"DJ_Groove t=%.2f measured: dip %+.3f sway %+.2f hunch %+.2f nod %+.2f tilt %+.2f jog (%+.3f, %+.3f, %+.3f) | hips shift %.3f hip pitch %.2f left off mixer %.3f -> DJ_GrooveRm: dip %+.3f sway %+.2f hunch %+.2f nod %+.2f tilt %+.2f jog (%+.3f, %+.3f, %+.3f)",
		kf.Time, m.dip, m.sway, m.hunch, m.nod, m.tilt, m.jog.X, m.jog.Y, m.jog.Z, m.shift, m.hipPitch, m.fader.Magnitude,
		m.dip / 2, m.sway / 2, m.hunch / 2, m.nod / 2, m.tilt / 2, m.jog.X / 2, m.jog.Y / 2, m.jog.Z / 2
	))
	table.insert(GROOVE_RM, { kf.Time, deckPose({ dip = m.dip / 2, sway = m.sway / 2, hunch = m.hunch / 2, nod = m.nod / 2, tilt = m.tilt / 2, jog = m.jog / 2 }) })
end

-- DJ_HeadBang: on each beat (0, 0.5) the head pitches 24 degrees down and the chest 8 more, the hips
-- settling back and a little down so the leaning chest stays clear of the deck's back edge; back up between
-- (0.3, 0.8: a quick drop onto the beat, a slower rise). Hands on the decks.
local BANG_DOWN = deckPose({ dip = -0.05, back = 0.15, hunch = 8, nod = 24 })
local BANG_UP = deckPose({ nod = -2 })
local HEADBANG = { { 0, BANG_DOWN }, { 0.3, BANG_UP }, { 0.5, BANG_DOWN }, { 0.8, BANG_UP }, { 1, BANG_DOWN } }

-- DJ_Scratch: quarter-beat strokes (0.125 s) on the jog, leaning 6 degrees toward it (the DJ's right) with
-- the hips a touch back (the leaning chest clears the deck's back edge) and the shoulders sliding forward by
-- as much (the arms keep their reach), eyes on the record; the left hand cuts the crossfader in time. Back
-- to the deck pose at 1.0.
local SCRATCH_BACK = 0.06
local SCRATCH_REACH = REACH + Vector3.new(0, 0, -SCRATCH_BACK)
local STROKE_BACK, STROKE_OUT = Vector3.new(-0.28, 0, 0.12), Vector3.new(0.1, 0, -0.02)
local FADER_OPEN, FADER_CUT = Vector3.new(0.08, 0, 0), Vector3.new(-0.08, 0, 0)
local SCRATCH = {}
for stroke = 0, 7 do
	local pullBack = stroke % 2 == 0
	table.insert(SCRATCH, {
		stroke * 0.125,
		deckPose({
			back = SCRATCH_BACK,
			jogReach = SCRATCH_REACH,
			faderReach = SCRATCH_REACH,
			lean = 6,
			hunch = 3,
			nod = if stroke % 4 == 0 then 20 else 17,
			look = 14,
			tilt = 4,
			jog = if pullBack then STROKE_BACK else STROKE_OUT,
			fader = if pullBack then FADER_OPEN else FADER_CUT,
		}),
	})
end
table.insert(SCRATCH, { 1, DECK_UP })

-- DJ_CrowdPump: the left hand stays on the mixer; the right fist pumps up and out toward the crowd on
-- each of 4 beats (0.25, 0.75, 1.25, 1.75; hit 0.25), pulled back by the shoulder between, and is back
-- on the jog at 2.0.
local function pumpPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip, 0),
		hipPitch = HIP_PITCH,
		waistPitch = o.waist,
		headPitch = o.look,
		Right = { aim = o.dir, front = o.front, bend = o.bend, reach = o.reach },
		Left = { on = MIXER_TOP },
	}
end
local PUMP_OUT = pumpPose({ dip = -0.04, waist = 5, look = -8, dir = Vector3.new(0.2, 0.75, -0.65), front = Vector3.new(0, 1, 0.2), bend = 10, reach = Vector3.new(0, 0.1, -0.2) })
local PUMP_BACK = pumpPose({ dip = 0, waist = 6, look = -4, dir = Vector3.new(0.65, 0.05, -0.35), front = Vector3.new(0, 1, 0), bend = 110, reach = Vector3.new(0, 0, -0.1) })
local CROWD_PUMP = { { 0, DECK_UP } }
for beat = 0, 3 do
	table.insert(CROWD_PUMP, { 0.25 + beat * 0.5, PUMP_OUT })
	if beat < 3 then
		table.insert(CROWD_PUMP, { 0.5 + beat * 0.5, PUMP_BACK })
	end
end
table.insert(CROWD_PUMP, { 2, DECK_UP })

-- DJ_Wave: the right hand lifts straight up off the jog, palm down with its front edge tilted up (0.1), comes
-- up beside the shoulder (0.25), waves side to side twice (out 0.5, the hit; in 0.75, out 1.0, in 1.25) with
-- the palm to the crowd, comes down palm-down high over the jog the same way (1.5), lies almost flat just
-- above it (1.65) and is back on it by 1.75. The left hand stays on the mixer. The elbow stays out to the
-- side, and the hand leaves and reaches the jog vertically while it is palm-down, so neither the arm nor the
-- hand drags across the jog or dips into the deck on the way.
local function wavePose(wrist: Vector3, tilt: number, pole: Vector3?)
	return {
		hips = STANCE,
		hipPitch = HIP_PITCH - 1,
		hipRoll = -1,
		waistPitch = 5,
		waistRoll = -1,
		headPitch = -5,
		headRoll = tilt,
		Right = { fromShoulder = wrist, pole = pole or Vector3.new(1, -0.7, -0.1), palm = Vector3.new(0, 0, -1), reach = Vector3.new(0, 0.1, -0.1) },
		Left = { on = MIXER_TOP },
	}
end
local WAVE_OUT = wavePose(Vector3.new(0.8, 1.15, -0.25), 4)
local WAVE_IN = wavePose(Vector3.new(0.4, 1.3, -0.25), 1)
local WAVE_LIFT = deckPose({ nod = -2, jog = Vector3.new(0, 0.65, 0), jogTilt = 30, jogPole = LIFT_POLE }) -- high over the jog
local WAVE = {
	{ 0, DECK_UP },
	{ 0.1, WAVE_LIFT },
	{ 0.25, wavePose(Vector3.new(0.7, 0.45, -0.45), 2, Vector3.new(1, 0.3, 0)) },
	{ 0.5, WAVE_OUT },
	{ 0.75, WAVE_IN },
	{ 1, WAVE_OUT },
	{ 1.25, WAVE_IN },
	{ 1.5, WAVE_LIFT },
	{ 1.65, deckPose({ nod = -2, jog = Vector3.new(0, 0.12, 0), jogTilt = 8 }) }, -- almost flat, just above the jog
	{ 1.75, DECK_UP },
	{ 2, DECK_UP },
}

-- DJ_Spin: a hop back over the root (0 -> 0.5) with the arms coming up and in, one full turn to the DJ's
-- right on the spot (0.5 -> 1.5: the root pose eases in, turns at a steady 540 deg/s, eases out; no step
-- of the turn is 180 degrees or more, so each one interpolates the right way round), facing the crowd
-- again on the hit (1.5), then a hop forward onto the decks (2.0). The feet turn with the hips; the hops
-- lift them 0.3.
local SPIN_RIGHT_ARM = { aim = Vector3.new(0.2, 1, -0.2), front = Vector3.new(-1, 0, 1), bend = 30, reach = Vector3.new(0, 0.08, 0) }
local SPIN_LEFT_ARM = { aim = Vector3.new(-0.2, 1, -0.2), front = Vector3.new(1, 0, 1), bend = 30, reach = Vector3.new(0, 0.08, 0) }
local function spinPose(turn: number, dip: number, feet)
	return {
		hips = Vector3.new(0, dip, 0),
		hipPitch = 0,
		waistPitch = -2,
		headPitch = -6,
		feet = feet,
		turn = turn,
		Right = SPIN_RIGHT_ARM,
		Left = SPIN_LEFT_ARM,
	}
end
local HOP = { -- halfway between the deck stance and the spot over the root, both feet 0.3 off the floor
	hips = STANCE / 2 + Vector3.new(0, 0.08, 0),
	hipPitch = 3,
	waistPitch = 1,
	headPitch = -3,
	feet = { blend = 0.5, lift = 0.3 },
	Right = { aim = Vector3.new(0.35, 0.2, -0.75), front = Vector3.new(-0.2, 1, 0), bend = 75, reach = Vector3.zero },
	Left = { aim = Vector3.new(-0.35, 0.2, -0.75), front = Vector3.new(0.2, 1, 0), bend = 75, reach = Vector3.zero },
}
local SPIN_EASE_IN = { Enum.PoseEasingStyle.CubicV2, Enum.PoseEasingDirection.In, "root" }
local SPIN_STEADY = { Enum.PoseEasingStyle.Linear, Enum.PoseEasingDirection.In, "root" }
local SPIN_EASE_OUT = { Enum.PoseEasingStyle.CubicV2, Enum.PoseEasingDirection.Out, "root" }
local SPIN = {
	{ 0, DECK_UP },
	{ 0.25, HOP },
	{ 0.5, spinPose(0, 0, "rest"), SPIN_EASE_IN },
	{ 0.75, spinPose(45, 0, "rest"), SPIN_STEADY },
	{ 0.875, spinPose(112.5, 0, "rest"), SPIN_STEADY },
	{ 1, spinPose(180, 0, "rest"), SPIN_STEADY },
	{ 1.125, spinPose(247.5, 0, "rest"), SPIN_STEADY },
	{ 1.25, spinPose(315, 0, "rest"), SPIN_EASE_OUT },
	{ 1.5, spinPose(360, -0.06, { blend = 0, lift = 0 }) },
	{ 1.75, HOP },
	{ 2, DECK_UP },
}

-- DJ_VictoryPose: from the decks to both fists up in a wide V, chest out, chin up on the hit (0.5); it
-- settles a touch (0.75) and holds to the end with one slow breath (1.375).
local function victoryPose(o)
	return {
		hips = STANCE + Vector3.new(0, o.dip, 0),
		hipPitch = 2,
		waistPitch = o.chest,
		headPitch = o.chin,
		Right = { aim = Vector3.new(o.spread, 1, -0.1), front = Vector3.new(-0.3, 0, 1), bend = o.bend, reach = Vector3.new(0, o.shrug, 0) },
		Left = { aim = Vector3.new(-o.spread, 1, -0.1), front = Vector3.new(0.3, 0, 1), bend = o.bend, reach = Vector3.new(0, o.shrug, 0) },
	}
end
local VICTORY_HOLD = victoryPose({ dip = -0.04, chest = -6, chin = -15, spread = 0.38, bend = 10, shrug = 0.15 })
local VICTORY = {
	{ 0, DECK_UP },
	{ 0.5, victoryPose({ dip = 0, chest = -8, chin = -18, spread = 0.42, bend = 6, shrug = 0.2 }) },
	{ 0.75, VICTORY_HOLD },
	{ 1.375, victoryPose({ dip = -0.02, chest = -8, chin = -16, spread = 0.4, bend = 8, shrug = 0.17 }) },
	{ 2, VICTORY_HOLD },
}

-- DJ_Bow: the hands lift off the decks with their front edges tilted up, the left one turned in (0.1: the
-- wrists stay under 90 degrees); the right hand is drawn back high in front of the chest, elbow out at
-- shoulder height, while the left arm sweeps out to the side at shoulder height, the hips going back over
-- the planted feet (0.3). The left arm comes down by the side (0.4) to hang there while the right hand
-- settles on the chest (0.5); a 30 degree bow on the hit (1.0: the chest pitched 30 degrees; the hips go
-- back and the knees soften so the arms stay above the deck), back up (1.5), and the same way back onto
-- the decks (1.6, 1.7, 1.9, 2.0). Off the deck the arms stay above it, and the left arm moves only out to
-- the side and down, never forward over it. 0.3 -> 0.5, the bow (0.5 -> 1.0 -> 1.5) and 1.5 -> 1.7 each
-- pass through a mid keyframe with CubicV2 In then Out easing, so each is one smooth move with no stop.
local BOW_HAND = Vector3.new(0.55, 0.5, -0.7) -- right wrist on the upper right chest, elbow tucked (UpperTorso space)
local function bowPose(hipsZ: number, dip: number, hip: number, waist: number, head: number)
	return {
		hips = Vector3.new(STANCE.X, STANCE.Y + 0.04 + dip, hipsZ),
		hipPitch = hip,
		waistPitch = waist,
		headPitch = head,
		Right = { onChest = BOW_HAND, pole = Vector3.new(1, -1, 0.5), reach = Vector3.zero },
		Left = { aim = Vector3.new(-0.15, -1, 0.15), front = Vector3.new(0, 0, -1), bend = 12, reach = Vector3.zero },
	}
end
local BOW_UP = bowPose(-0.6, 0, 1, 1, 2)
local BOW_MID = bowPose(-0.25, -0.175, 8.5, 7.5, 16) -- halfway down: hips, knees, chest and head
local BOW_LIFT = deckPose({ -- both hands lifted, front edges up, the left one turned in (chunk 4's probe)
	nod = -3,
	jog = Vector3.new(0, 0.65, 0),
	fader = Vector3.new(0, 0.5, 0),
	jogTilt = 30,
	faderTilt = 30,
	faderYaw = 30,
	jogPole = LIFT_POLE,
	faderPole = LIFT_POLE,
})
local BOW_DRAW = { -- the right hand drawn back high in front of the chest; the left arm out to the side
	hips = Vector3.new(STANCE.X, STANCE.Y + 0.02, -0.6),
	hipPitch = 2,
	waistPitch = 2,
	headPitch = 0,
	Right = { onChest = Vector3.new(0.5, 0.85, -0.85), pole = Vector3.new(1, 0.1, 0.1), reach = Vector3.zero },
	Left = { aim = Vector3.new(-1, 0.05, 0.15), front = Vector3.new(0, 0, -1), bend = 15, reach = Vector3.zero },
}
local BOW_SIDE = { -- the right hand settling on the chest; the left arm coming down by the side
	hips = Vector3.new(STANCE.X, STANCE.Y + 0.04, -0.6),
	hipPitch = 1,
	waistPitch = 1,
	headPitch = 1,
	Right = { onChest = BOW_HAND, pole = Vector3.new(1, -0.7, 0.45), reach = Vector3.zero },
	Left = { aim = Vector3.new(-0.7, -0.7, 0.1), front = Vector3.new(0, 0, -1), bend = 10, reach = Vector3.zero },
}
local EASE_IN_ALL = { Enum.PoseEasingStyle.CubicV2, Enum.PoseEasingDirection.In, "all" }
local EASE_OUT_ALL = { Enum.PoseEasingStyle.CubicV2, Enum.PoseEasingDirection.Out, "all" }
local BOW = {
	{ 0, DECK_UP },
	{ 0.1, BOW_LIFT },
	{ 0.3, BOW_DRAW, EASE_IN_ALL },
	{ 0.4, BOW_SIDE, EASE_OUT_ALL },
	{ 0.5, BOW_UP, EASE_IN_ALL },
	{ 0.75, BOW_MID, EASE_OUT_ALL },
	{ 1, bowPose(0.1, -0.35, 16, 14, 30), EASE_IN_ALL },
	{ 1.25, BOW_MID, EASE_OUT_ALL },
	{ 1.5, BOW_UP, EASE_IN_ALL },
	{ 1.6, BOW_SIDE, EASE_OUT_ALL },
	{ 1.7, BOW_DRAW },
	{ 1.9, BOW_LIFT },
	{ 2, DECK_UP },
}

-- key, Loop, Priority, Length (s), keyframes: FD4's table
local CLIPS = {
	{ "DJ_GrooveRm", true, Enum.AnimationPriority.Action, 1, GROOVE_RM },
	{ "DJ_HeadBang", true, Enum.AnimationPriority.Action, 1, HEADBANG },
	{ "DJ_Scratch", false, Enum.AnimationPriority.Action2, 1, SCRATCH },
	{ "DJ_CrowdPump", false, Enum.AnimationPriority.Action2, 2, CROWD_PUMP },
	{ "DJ_Wave", false, Enum.AnimationPriority.Action2, 2, WAVE },
	{ "DJ_Spin", false, Enum.AnimationPriority.Action2, 2, SPIN },
	{ "DJ_VictoryPose", false, Enum.AnimationPriority.Action2, 2, VICTORY },
	{ "DJ_Bow", false, Enum.AnimationPriority.Action2, 2, BOW },
}

-- 5. Design checks on every solved keyframe (root space, the root at its in-game height).
local TORSO_HEAD = { "LowerTorso", "UpperTorso", "Head" }
local LEGS = { "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg" }
local UPPER_ARMS = { "RightUpperArm", "LeftUpperArm" }
local FOREARMS = { "RightLowerArm", "LeftLowerArm" }
-- plausible R15 limits: the rotation angle of each joint transform, degrees; elbows and knees must be
-- pure hinges bending the natural way (elbow forward, knee back), at most HINGE_MAX
local LIMITS = { Root = 35, Waist = 40, Neck = 50, RightShoulder = 180, LeftShoulder = 180, RightHip = 100, LeftHip = 100, RightAnkle = 45, LeftAnkle = 45 }
local WRIST = { RightWrist = true, LeftWrist = true }
local WRIST_SWING, WRIST_TWIST = 90, 90 -- bend off the forearm line; turn about it (pronation and supination)
local HINGE = { RightElbow = 1, LeftElbow = 1, RightKnee = -1, LeftKnee = -1 }
local HINGE_MAX = 150
local wristText = nil
local function jointReport(T, turning: boolean, deckHands): (string, string)
	local worst, worstText, bad = -1, "", {}
	wristText = nil
	for _, row in JOINTS do
		local child, jointName = row[1], row[2]
		local t = T[child] or CFrame.identity
		local angle, limit
		local sign = HINGE[jointName]
		if WRIST[jointName] then
			local swing = deg(math.acos(math.clamp(t.UpVector.Y, -1, 1)))
			local axis, a = t:ToAxisAngle()
			local twist = math.abs(deg(2 * math.atan2(axis.Y * math.sin(a / 2), math.cos(a / 2))))
			if twist > 180 then
				twist = 360 - twist
			end
			angle, limit = math.max(swing / WRIST_SWING, twist / WRIST_TWIST) * 90, 90
			wristText = (wristText or "") .. string.format(" %s swing %.0f twist %.0f", jointName, swing, twist)
		elseif sign then
			local rx, ry, rz = t:ToEulerAnglesXYZ()
			angle, limit = sign * deg(rx), HINGE_MAX
			if angle < -2 or math.max(math.abs(deg(ry)), math.abs(deg(rz))) > 1 then
				table.insert(bad, string.format("%s not a natural hinge (%.0f, %.1f, %.1f)", jointName, deg(rx), deg(ry), deg(rz)))
			end
		else
			if jointName == "Root" and turning then
				angle = deg(math.acos(math.clamp(t.UpVector.Y, -1, 1))) -- the turn is free; its tilt is not
			else
				local _, a = t:ToAxisAngle()
				a = math.abs(a)
				if a > math.pi then
					a = 2 * math.pi - a
				end
				angle = deg(a)
			end
			limit = LIMITS[jointName]
		end
		local inherited = WRIST[jointName] and deckHands and deckHands[string.sub(jointName, 1, -6)]
		if angle > limit + 1e-6 and not inherited then
			table.insert(bad, if WRIST[jointName] then jointName .. " past swing/twist 90" else string.format("%s %.0f > %.0f", jointName, angle, limit))
		end
		if angle / limit > worst then
			worst, worstText = angle / limit, string.format("%s %.0f/%.0f", jointName, angle, limit)
		end
	end
	return (if #bad == 0 then "ok" else table.concat(bad, "; ")), worstText
end
local function hasNaN(T): boolean
	for _, t in T do
		for _, v in { t:GetComponents() } do
			if v ~= v then
				return true
			end
		end
	end
	return false
end
local function heading(look: Vector3): number -- degrees to the DJ's right of forward
	return deg(math.atan2(look.X, -look.Z))
end
-- a hand resting on its deck surface: its wrist is the Phase 3 deck wrist, reported apart from the limits
local function resting(arm): boolean
	return arm.on ~= nil and arm.tilt == nil and arm.yaw == nil and (arm.nudge == nil or math.abs(arm.nudge.Y) < 0.01)
end

local built = {}
local solved = {} -- clip name -> { { time, T, easing } } for the in-between check
for _, clip in CLIPS do
	local name, loop, priority, length, frames = clip[1], clip[2], clip[3], clip[4], clip[5]
	assert(table.find(NEW_KEYS, name) and not table.find(PUBLISHED, name), "not an FD4 key: " .. name)
	assert(math.abs(frames[#frames][1] - length) < 1e-6, name .. ": the last keyframe is not at its Length")
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = name
	sequence.Loop = loop
	sequence.Priority = priority
	local hipOk = pcall(function()
		sequence.AuthoredHipHeight = humanoid.HipHeight
	end)
	local worstTorso, worstFoot, worstMiss, jointFailures = math.huge, 0, 0, 0
	solved[name] = {}
	for _, frame in frames do
		local time, spec, easing = frame[1], frame[2], frame[3]
		local T, cf, bends, wristMiss = build(spec)
		table.insert(solved[name], { time, T, easing })
		local torsoClear = bodyClearance(cf, TORSO_HEAD, true)
		worstTorso = math.min(worstTorso, torsoClear)
		local feetText
		if spec.feet == nil then
			local err = 0
			for _, side in { "Right", "Left" } do
				err = math.max(err, ((cf[side .. "Foot"] * c1[side .. "Foot"]).Position - plantAnkle(side)).Magnitude)
			end
			worstFoot = math.max(worstFoot, err)
			feetText = string.format("feet planted err %.3f", err)
		else
			feetText = string.format("feet free, soles %+.3f vs rest", math.min(lowestY(cf.RightFoot, size.RightFoot), lowestY(cf.LeftFoot, size.LeftFoot)) - SOLE_Y)
		end
		local jointsText, worstJoint = jointReport(T, spec.turn ~= nil, { Right = resting(spec.Right), Left = resting(spec.Left) })
		worstJoint ..= " |" .. (wristText or "")
		if jointsText ~= "ok" then
			jointFailures += 1
		end
		local line = string.format(
			"%s t=%.3f | torso+head %+.2f legs %+.2f | arms vs the deck without its knobs upper %+.2f fore %+.2f | head %+.1f chest %+.1f lean %+.1f facing %+.1f | %s | joints %s (worst %s)%s",
			name, time, torsoClear, bodyClearance(cf, LEGS, true), bodyClearance(cf, UPPER_ARMS, false), bodyClearance(cf, FOREARMS, false),
			deg(math.asin(cf.Head.LookVector.Y)), deg(math.asin(cf.UpperTorso.LookVector.Y)), -deg(math.asin(cf.UpperTorso.RightVector.Y)),
			heading(cf.LowerTorso.LookVector), feetText, jointsText, worstJoint, if hasNaN(T) then " | NaN" else ""
		)
		local headTop = -math.huge
		for _, point in boxPoints(cf.Head, size.Head) do
			headTop = math.max(headTop, point.Y)
		end
		for _, side in { "Right", "Left" } do
			local arm = spec[side]
			local hand = cf[side .. "Hand"]
			if arm.on and resting(arm) then
				local miss = handContact(cf, side) - (arm.on + (arm.nudge or Vector3.zero))
				worstMiss = math.max(worstMiss, miss.Magnitude)
				line ..= string.format(" | %s on deck miss %.3f (dy %+.3f) bend %.0f", side, miss.Magnitude, miss.Y, bends[side])
			elseif arm.on then
				line ..= string.format(" | %s lifted off the deck: lowest point %+.2f above its surface, tilt %.0f, bend %.0f, hand vs deck %+.2f",
					side, handContact(cf, side).Y - arm.on.Y, arm.tilt or 0, bends[side], (bodyClearance(cf, { side .. "Hand" }, true)))
			else
				local shoulder = jointFrame(cf, side .. "UpperArm", arm.reach).Position
				line ..= string.format(" | %s bend %.0f hand-headTop %+.2f ahead %+.2f gaps torso upper %+.2f fore %+.2f hand %+.2f, head %+.2f", side, bends[side], hand.Position.Y - headTop, shoulder.Z - hand.Position.Z,
					partGap(cf, side .. "UpperArm", "UpperTorso"), partGap(cf, side .. "LowerArm", "UpperTorso"), partGap(cf, side .. "Hand", "UpperTorso"),
					math.min(partGap(cf, side .. "UpperArm", "Head"), partGap(cf, side .. "LowerArm", "Head"), partGap(cf, side .. "Hand", "Head")))
				if wristMiss[side] then
					worstMiss = math.max(worstMiss, wristMiss[side])
					line ..= string.format(" wrist miss %.3f", wristMiss[side])
				end
				if arm.palm then
					line ..= string.format(" palm.dir %.2f", -hand.UpVector:Dot(arm.palm.Unit))
				end
			end
		end
		table.insert(lines, line)
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = time
		local function makePose(partName: string, parent: Instance)
			local pose = Instance.new("Pose")
			pose.Name = partName
			pose.CFrame = T[partName] or CFrame.identity
			local own = if easing and (easing[3] == "all" or partName == "LowerTorso") then easing else nil
			pose.EasingStyle = if own then own[1] else Enum.PoseEasingStyle.Cubic
			pose.EasingDirection = if own then own[2] else Enum.PoseEasingDirection.InOut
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
	table.insert(lines, string.format(
		"%s: %d keyframes, Length %.3f, Loop %s, %s, AuthoredHipHeight %s | worst: torso+head %+.2f, planted foot err %.3f, hand/wrist miss %.3f, keyframes with a joint outside its limit %d",
		name, #sequence:GetChildren(), frames[#frames][1], tostring(sequence.Loop), tostring(sequence.Priority),
		if hipOk then string.format("%.3f", sequence.AuthoredHipHeight) else "NOT SET", worstTorso, worstFoot, worstMiss, jointFailures
	))
	table.insert(built, sequence)
end

-- In-between check: the joint transforms interpolated between keyframes the way the Animator does (each
-- pose eases from its keyframe to the next with that keyframe's easing; position linear, rotation slerp),
-- sampled every 0.025 s, then the same deck and feet checks as the playback check (chunk 2).
local ON = { -- time ranges in which a hand rests on its deck surface (FD4)
	DJ_GrooveRm = { Right = { { 0, 1 } }, Left = { { 0, 1 } } },
	DJ_HeadBang = { Right = { { 0, 1 } }, Left = { { 0, 1 } } },
	DJ_Scratch = { Right = { { 0, 1 } }, Left = { { 0, 1 } } },
	DJ_CrowdPump = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 2 } } },
	DJ_Wave = { Right = { { 0, 0 }, { 1.75, 2 } }, Left = { { 0, 2 } } },
	DJ_Spin = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 0 }, { 2, 2 } } },
	DJ_VictoryPose = { Right = { { 0, 0 } }, Left = { { 0, 0 } } },
	DJ_Bow = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 0 }, { 2, 2 } } },
}
local function eased(u: number, style, direction): number
	if style == Enum.PoseEasingStyle.Linear then
		return u
	elseif style == Enum.PoseEasingStyle.CubicV2 and direction == Enum.PoseEasingDirection.In then
		return u * u * u
	elseif style == Enum.PoseEasingStyle.CubicV2 and direction == Enum.PoseEasingDirection.Out then
		return 1 - (1 - u) ^ 3
	end
	return if u < 0.5 then 4 * u * u * u else 1 - (-2 * u + 2) ^ 3 / 2 -- Cubic InOut
end
local function within(ranges, t: number, pad: number): boolean
	for _, r in ranges do
		if t >= r[1] - pad and t <= r[2] + pad then
			return true
		end
	end
	return false
end
for _, clip in CLIPS do
	local name, frames = clip[1], solved[clip[1]]
	local planted = name ~= "DJ_Spin"
	local maxFoot, lowSole, worstTorsoIn, torsoInAt, torsoInPart = 0, math.huge, math.huge, 0, ""
	local worstHandOff, handOffAt, handOffPart, worstArmOff, armOffAt, armOffPart = math.huge, 0, "", math.huge, 0, ""
	local jointFails, firstJointFail = 0, ""
	local maxDy, maxFlat = { Right = 0, Left = 0 }, { Right = 0, Left = 0 }
	for i = 1, #frames - 1 do
		local a, b = frames[i], frames[i + 1]
		local steps = math.max(1, math.floor((b[1] - a[1]) / 0.025 + 0.5))
		for k = 0, steps - 1 do
			local u = k / steps
			local t = a[1] + (b[1] - a[1]) * u
			local T = {}
			for _, row in JOINTS do
				local child = row[1]
				local own = if a[3] and (a[3][3] == "all" or child == "LowerTorso") then a[3] else nil
				local alpha = eased(u, if own then own[1] else Enum.PoseEasingStyle.Cubic, if own then own[2] else Enum.PoseEasingDirection.InOut)
				T[child] = (a[2][child] or CFrame.identity):Lerp(b[2][child] or CFrame.identity, alpha)
			end
			local cf = fk(T)
			local torsoClear, torsoPart = bodyClearance(cf, TORSO_HEAD, true)
			if torsoClear < worstTorsoIn then
				worstTorsoIn, torsoInAt, torsoInPart = torsoClear, t, torsoPart
			end
			-- wrists of hands on or within 0.15 s of resting on the deck are the Phase 3 deck wrist (chunk 2's LEAVING)
			local jointsText = jointReport(T, name == "DJ_Spin", { Right = within(ON[name].Right, t, 0.15), Left = within(ON[name].Left, t, 0.15) })
			if jointsText ~= "ok" then
				jointFails += 1
				if firstJointFail == "" then
					firstJointFail = string.format("%s at t=%.3f", jointsText, t)
				end
			end
			for _, side in { "Right", "Left" } do
				local ankle = (cf[side .. "Foot"] * c1[side .. "Foot"]).Position
				if planted then
					maxFoot = math.max(maxFoot, (ankle - plantAnkle(side)).Magnitude)
				end
				lowSole = math.min(lowSole, lowestY(cf[side .. "Foot"], size[side .. "Foot"]) - SOLE_Y)
				local target = if side == "Right" then JOG_L_TOP else MIXER_TOP
				if within(ON[name][side], t, 0.0015) then
					local c = handContact(cf, side)
					maxDy[side] = math.max(maxDy[side], math.abs(c.Y - target.Y))
					maxFlat[side] = math.max(maxFlat[side], Vector3.new(c.X - target.X, 0, c.Z - target.Z).Magnitude)
				elseif not within(ON[name][side], t, 0.06) then -- off the deck (the first frames leaving it excluded)
					local h, hPart = bodyClearance(cf, { side .. "Hand" }, true)
					if h < worstHandOff then
						worstHandOff, handOffAt, handOffPart = h, t, hPart
					end
					local g, gPart = bodyClearance(cf, { side .. "UpperArm", side .. "LowerArm" }, true)
					if g < worstArmOff then
						worstArmOff, armOffAt, armOffPart = g, t, gPart
					end
				end
			end
		end
	end
	table.insert(lines, string.format(
		"%s in between (every 0.025 s): %s | lowest sole %+.3f vs rest | torso+head min %+.3f (t=%.3f %s) | hands on: R |dy| %.3f off centre %.3f, L |dy| %.3f off centre %.3f | off the deck: hands min %s, arms min %s | joints outside the limits in %d samples%s",
		name, if planted then string.format("planted feet drift max %.3f", maxFoot) else "feet free", lowSole, worstTorsoIn, torsoInAt, torsoInPart, maxDy.Right, maxFlat.Right, maxDy.Left, maxFlat.Left,
		if worstHandOff < math.huge then string.format("%+.3f (t=%.3f %s)", worstHandOff, handOffAt, handOffPart) else "n/a",
		if worstArmOff < math.huge then string.format("%+.3f (t=%.3f %s)", worstArmOff, armOffAt, armOffPart) else "n/a",
		jointFails, if firstJointFail ~= "" then " (first: " .. firstJointFail .. ")" else ""
	))
end

-- the four published clips must come through unchanged: a checksum of every keyframe time and pose
local function checksum(sequence: Instance): string
	local parts = {}
	local keyframes = {}
	for _, kf in sequence:GetChildren() do
		if kf:IsA("Keyframe") then
			table.insert(keyframes, kf)
		end
	end
	table.sort(keyframes, function(a, b)
		return a.Time < b.Time
	end)
	for _, kf in keyframes do
		table.insert(parts, string.format("%.4f", kf.Time))
		local poses = {}
		for _, d in kf:GetDescendants() do
			if d:IsA("Pose") then
				table.insert(poses, d)
			end
		end
		table.sort(poses, function(a, b)
			return a.Name < b.Name
		end)
		for _, pose in poses do
			local comps = { pose.CFrame:GetComponents() }
			for i, v in comps do
				comps[i] = string.format("%.5f", v)
			end
			table.insert(parts, pose.Name .. ":" .. table.concat(comps, ",") .. ":" .. pose.Weight .. ":" .. tostring(pose.EasingStyle))
		end
	end
	local s = table.concat(parts, "|") .. "|" .. tostring((sequence :: any).Loop) .. tostring((sequence :: any).Priority)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (bit32.lshift(h, 24) + h * 403) % 4294967296
	end
	return string.format("%08x", h)
end
local function publishedSums(): string
	local out = {}
	for _, key in PUBLISHED do
		local sequence = entry:FindFirstChild(key)
		table.insert(out, key .. "=" .. (if sequence then checksum(sequence) else "MISSING"))
	end
	return table.concat(out, " ")
end
table.insert(lines, "published clips before: " .. publishedSums())

if not WRITE then
	-- dry run: does this file rebuild exactly the sequences the entry holds?
	local function differences(a: Instance, b: Instance): number
		local count = 0
		if (a :: any).Loop ~= (b :: any).Loop or (a :: any).Priority ~= (b :: any).Priority or math.abs((a :: any).AuthoredHipHeight - (b :: any).AuthoredHipHeight) > 1e-6 then
			count += 1
		end
		local ka, kb = {}, {}
		for _, kf in a:GetChildren() do
			if kf:IsA("Keyframe") then
				table.insert(ka, kf)
			end
		end
		for _, kf in b:GetChildren() do
			if kf:IsA("Keyframe") then
				table.insert(kb, kf)
			end
		end
		table.sort(ka, function(x, y)
			return x.Time < y.Time
		end)
		table.sort(kb, function(x, y)
			return x.Time < y.Time
		end)
		if #ka ~= #kb then
			return count + 1000
		end
		for i, kf in ka do
			if math.abs(kf.Time - kb[i].Time) > 1e-6 then
				count += 1
			end
			local pa, pb = {}, {}
			for _, d in kf:GetDescendants() do
				if d:IsA("Pose") then
					pa[d.Name] = d
				end
			end
			for _, d in kb[i]:GetDescendants() do
				if d:IsA("Pose") then
					pb[d.Name] = d
				end
			end
			for name, pose in pa do
				local other = pb[name]
				if not other or other.Parent.Name ~= pose.Parent.Name or other.Weight ~= pose.Weight or other.EasingStyle ~= pose.EasingStyle or other.EasingDirection ~= pose.EasingDirection then
					count += 1
				else
					local ca, cb = { pose.CFrame:GetComponents() }, { other.CFrame:GetComponents() }
					for j = 1, 12 do
						if math.abs(ca[j] - cb[j]) > 1e-6 then
							count += 1
							break
						end
					end
				end
			end
		end
		return count
	end
	for _, sequence in built do
		local stored = entry:FindFirstChild(sequence.Name)
		local diff = if stored then differences(sequence, stored) else -1
		table.insert(lines, string.format("%s: %s", sequence.Name, if diff == 0 then "rebuilt identical to the stored sequence" elseif diff > 0 then string.format("DIFFERS from the stored sequence in %d places", diff) else "not in the entry"))
		sequence:Destroy()
	end
	table.insert(lines, "DRY RUN: nothing written")
	return table.concat(lines, "\n")
end

-- 6. Write: the eight sequences into the editor's entry, replacing only same-named KeyframeSequences.
for _, sequence in built do
	local old = entry:FindFirstChild(sequence.Name)
	if old then
		assert(old:IsA("KeyframeSequence"), "the entry holds a " .. old.ClassName .. " named " .. sequence.Name)
		old:Destroy()
	end
	sequence.Parent = entry
	task.wait()
end
local names = {}
for _, child in entry:GetChildren() do
	table.insert(names, child.Name)
end
table.insert(lines, "published clips after: " .. publishedSums())
table.insert(lines, "WROTE " .. entry:GetFullName() .. " (Value " .. rig:GetFullName() .. "): " .. table.concat(names, ", "))
return table.concat(lines, "\n")
