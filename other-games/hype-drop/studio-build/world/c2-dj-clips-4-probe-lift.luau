assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ moves), chunk 4: read-only probe for DJ_Bow's lift keyframe. A hand
-- lifted 0.5 off its deck surface with its front edge tilted up 30 degrees (chunk 1's handOnDeck): the
-- wrist swing and twist and the arm's clearance from the deck, over a grid of the torso's lean (deckPose
-- `lean`), the hand's heading turned off the reach line (`yaw`, degrees to the DJ's right) and the elbow
-- pole's height. The solver is chunk 1's (sections 1-3 and its check geometry), trimmed to the torso and
-- arms. Reads only the rig's attachments and part sizes; writes nothing. Run in execute_luau, "Edit".
local ServerStorage = game:GetService("ServerStorage")
local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
local rig = (rigs and rigs:FindFirstChild("DJ_R15Rig")) or workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "DJ_R15Rig is missing from ServerStorage.AuthoringRigs")
local rad, deg = math.rad, math.deg

local ROOT_IN_GAME = CFrame.new(0, 4.5 + 3, -28) * CFrame.Angles(0, math.pi, 0)
local JOG_L_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-2.28, 7.84, -24.5))
local MIXER_TOP = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(0, 7.95, -24.5))
local deckCornerA = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(-4, 4, -26))
local deckCornerB = ROOT_IN_GAME:PointToObjectSpace(Vector3.new(4, 8, -23))
local DECK_MIN, DECK_MAX = deckCornerA:Min(deckCornerB), deckCornerA:Max(deckCornerB)
local STANCE = Vector3.new(0.6, -0.08, -1.2)
local HIP_PITCH, WAIST_PITCH = 6, 6
local REACH = Vector3.new(0, 0.03, -0.5)
local PLATEAU_TOP, KNOB_TOP, MIXER_HALF_WIDTH, MIXER_Z_MIN, MIXER_Z_MAX = 7.65 - 7.5, 8.0 - 7.5, 1.3, -4.5, -2.5
local JOG_CENTRES = { Vector3.new(JOG_L_TOP.X, 0, JOG_L_TOP.Z), Vector3.new(-JOG_L_TOP.X, 0, JOG_L_TOP.Z) }
local JOG_RADIUS, JOG_HEIGHT = 1, 0.18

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
	else
		c0[child], c1[child] = joint.Attachment0.CFrame, joint.Attachment1.CFrame
	end
	size[child] = part.Size
end
local function fk(T)
	local cf = { HumanoidRootPart = CFrame.identity }
	for _, row in JOINTS do
		local child = row[1]
		cf[child] = cf[parentOf[child]] * c0[child] * (T[child] or CFrame.identity) * c1[child]:Inverse()
	end
	return cf
end
local function rot(pitch: number, yaw: number?, roll: number?): CFrame
	return CFrame.fromOrientation(-rad(pitch), -rad(yaw or 0), -rad(roll or 0))
end
local function hinge(radians: number): CFrame
	return CFrame.Angles(radians, 0, 0)
end
local function pairFrame(a: Vector3, b: Vector3): CFrame
	local x = a.Unit
	local y = (b - x * b:Dot(x)).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
end
local function align(fromA: Vector3, fromB: Vector3, toA: Vector3, toB: Vector3): CFrame
	return pairFrame(toA, toB) * pairFrame(fromA, fromB):Inverse()
end
local function jointFrame(cf, child: string, offset: Vector3?): CFrame
	return cf[parentOf[child]] * c0[child] * CFrame.new(offset or Vector3.zero)
end
local function place(T, cf, child: string, R: CFrame, offset: Vector3?)
	local frame0 = jointFrame(cf, child, offset)
	local rel = frame0.Rotation:Inverse() * R * c1[child].Rotation
	T[child] = CFrame.new(offset or Vector3.zero) * rel
	cf[child] = frame0 * rel * c1[child]:Inverse()
end
local function solveLimb(T, cf, upper: string, lower: string, tip: string, tipCF: CFrame, pole: Vector3, sign: number, offset: Vector3?): number
	local S = jointFrame(cf, upper, offset).Position
	local W = (tipCF * c1[tip]).Position
	local u = c0[lower].Position - c1[upper].Position
	local f = c0[tip].Position - c1[lower].Position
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
		a = lo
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

-- check geometry (chunk 1)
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
local function deckClearance(p: Vector3): number
	local onMixer = math.abs(p.X) < MIXER_HALF_WIDTH and p.Z > MIXER_Z_MIN and p.Z < MIXER_Z_MAX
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
local function boxDepth(p: Vector3, frame: CFrame, s: Vector3): number
	local q = frame:PointToObjectSpace(p)
	local d = Vector3.new(math.abs(q.X), math.abs(q.Y), math.abs(q.Z)) - s / 2
	local outside = Vector3.new(math.max(d.X, 0), math.max(d.Y, 0), math.max(d.Z, 0)).Magnitude
	return outside + math.min(math.max(d.X, d.Y, d.Z), 0)
end
local EDGE_POINTS = {}
for i = 0, 80 do
	table.insert(EDGE_POINTS, Vector3.new(DECK_MIN.X + i * 0.1, PLATEAU_TOP, DECK_MAX.Z))
end
for i = 0, 26 do
	table.insert(EDGE_POINTS, Vector3.new(-MIXER_HALF_WIDTH + i * 0.1, KNOB_TOP, MIXER_Z_MAX))
end
for i = 0, 20 do
	table.insert(EDGE_POINTS, Vector3.new(-MIXER_HALF_WIDTH, KNOB_TOP, MIXER_Z_MIN + i * 0.1))
	table.insert(EDGE_POINTS, Vector3.new(MIXER_HALF_WIDTH, KNOB_TOP, MIXER_Z_MIN + i * 0.1))
end
for _, centre in JOG_CENTRES do
	for i = 0, 62 do
		local a = i * 0.1
		table.insert(EDGE_POINTS, Vector3.new(centre.X + JOG_RADIUS * math.cos(a), JOG_L_TOP.Y, centre.Z + JOG_RADIUS * math.sin(a)))
	end
end
local function clearance(cf, names: { string }): number
	local worst = math.huge
	for _, name in names do
		for _, point in boxPoints(cf[name], size[name]) do
			worst = math.min(worst, deckClearance(point))
		end
		for _, point in EDGE_POINTS do
			worst = math.min(worst, boxDepth(point, cf[name], size[name]))
		end
	end
	return worst
end
local function wrist(T, side: string): (number, number)
	local t = T[side .. "Hand"]
	local swing = deg(math.acos(math.clamp(t.UpVector.Y, -1, 1)))
	local axis, a = t:ToAxisAngle()
	local twist = math.abs(deg(2 * math.atan2(axis.Y * math.sin(a / 2), math.cos(a / 2))))
	if twist > 180 then
		twist = 360 - twist
	end
	return swing, twist
end

-- the lift: deckPose({ nod = -3, lean = lean }) with a hand 0.5 above its surface, tilted 30, turned `yaw`
local function lift(lean: number, side: string, yaw: number, pole: Vector3): (number, number, number, number)
	local T, cf = {}, {}
	T.LowerTorso = CFrame.new(STANCE) * rot(HIP_PITCH, nil, lean / 2)
	T.UpperTorso = rot(WAIST_PITCH, nil, lean / 2)
	for name, frame in fk(T) do
		cf[name] = frame
	end
	local s = if side == "Right" then 1 else -1
	local surface = if side == "Right" then JOG_L_TOP else MIXER_TOP
	local upper = side .. "UpperArm"
	local center = surface + Vector3.new(0, size[side .. "Hand"].Y / 2, 0) + Vector3.new(0, 0.5, 0)
	local S = jointFrame(cf, upper, REACH).Position
	local heading = Vector3.new(center.X - S.X, 0, center.Z - S.Z)
	local handCF = CFrame.lookAt(center, center + heading) * CFrame.Angles(0, -rad(yaw), 0) * CFrame.Angles(rad(30), 0, 0)
	local bend = solveLimb(T, cf, upper, side .. "LowerArm", side .. "Hand", handCF, Vector3.new(s * pole.X, pole.Y, pole.Z), 1, REACH)
	local swing, twist = wrist(T, side)
	return swing, twist, bend, clearance(cf, { upper, side .. "LowerArm", side .. "Hand" })
end

local POLES = { { "lift (1, 0.6, 0.2)", Vector3.new(1, 0.6, 0.2) }, { "mid (1, 0.35, 0.2)", Vector3.new(1, 0.35, 0.2) }, { "deck (1, 0.15, 0.2)", Vector3.new(1, 0.15, 0.2) } }
local lines = {}
for _, side in { "Left", "Right" } do
	for _, lean in { 0, -2, -4 } do
		for _, pole in POLES do
			local cells = {}
			for _, yaw in { -40, -30, -20, -10, 0, 10, 20, 30, 40 } do
				local swing, twist, bend, clear = lift(lean, side, yaw, pole[2])
				table.insert(cells, string.format("y%+d s%.0f t%.0f b%.0f c%+.2f", yaw, swing, twist, bend, clear))
			end
			table.insert(lines, string.format("%s lean %d elbow %s: %s", side, lean, pole[1], table.concat(cells, " | ")))
		end
	end
end
return table.concat(lines, "\n")
