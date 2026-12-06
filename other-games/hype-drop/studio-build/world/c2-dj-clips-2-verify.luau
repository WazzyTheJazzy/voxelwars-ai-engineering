assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, run S1 (FD4 DJ moves), chunk 2: playback check of the eight FD4 DJ clips (Phase 3
-- chunk 3, adapted). The authoring rig moves from ServerStorage.AuthoringRigs to Workspace at the in-game
-- spot (DeckSpot (200, 4.5, -28) + Stage.RootHeightOffset 3, facing +Z); every clip in the Clip Editor's
-- entry is registered (KeyframeSequenceProvider:RegisterKeyframeSequence), loaded on the rig's own Animator,
-- waited on until its Length > 0 (report 10 finding 34) and stepped (Animator:StepAnimations) every 0.025 s
-- and at every keyframe. Checks, in root space as chunk 1 designs them: hands on the jog and mixer, feet
-- planted, torso and head clear of the deck box, joint limits, NaN, Length/Loop/Priority, the loop seam, and
-- each clip's accent. DJ_Groove plays as the reference (read-only). Whatever happens, the rig ends the
-- way chunk 3 leaves it (the same steps, at the end of this chunk): no track playing, a throwaway identity
-- pose stepped and every part read in Workspace, every joint Transform identity, standing at home (200,
-- HipHeight + RootPart.Size.Y / 2, 0) facing +Z, and back in ServerStorage.AuthoringRigs.
-- Edit mode only: no camera, no selection, no play session.
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local ServerStorage = game:GetService("ServerStorage")

local rigs = ServerStorage:FindFirstChild("AuthoringRigs")
assert(rigs, "ServerStorage.AuthoringRigs is missing")
local rig = rigs:FindFirstChild("DJ_R15Rig") or workspace:FindFirstChild("DJ_R15Rig")
assert(rig and rig:IsA("Model"), "DJ_R15Rig is missing")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
assert(humanoid and animator, "DJ_R15Rig has no Humanoid or Animator")
local root = rig:FindFirstChild("HumanoidRootPart")
assert(root and root:IsA("BasePart"), "DJ_R15Rig has no HumanoidRootPart")
local entry = nil
for _, child in ServerStorage.RBX_ANIMSAVES:GetChildren() do
	if child:IsA("ObjectValue") and child.Value == rig then
		assert(entry == nil, "two RBX_ANIMSAVES entries point at DJ_R15Rig")
		entry = child
	end
end
assert(entry, "no RBX_ANIMSAVES entry has Value = DJ_R15Rig")

local deg = math.deg
local CX = 200 -- the authoring rig's own x
local IN_GAME_ROOT = CFrame.new(CX, 4.5 + 3, -28) * CFrame.Angles(0, math.pi, 0)
local JOG = IN_GAME_ROOT:PointToObjectSpace(Vector3.new(CX - 2.28, 7.84, -24.5)) -- JogL top, root space
local MIXER = IN_GAME_ROOT:PointToObjectSpace(Vector3.new(CX, 7.95, -24.5)) -- mixer faders, root space
local cornerA = IN_GAME_ROOT:PointToObjectSpace(Vector3.new(CX - 4, 4, -26))
local cornerB = IN_GAME_ROOT:PointToObjectSpace(Vector3.new(CX + 4, 8, -23))
local DECK_MIN, DECK_MAX = cornerA:Min(cornerB), cornerA:Max(cornerB)
local PLATEAU_TOP, KNOB_TOP, MIXER_HALF_WIDTH, MIXER_Z_MIN, MIXER_Z_MAX = 0.15, 0.5, 1.3, -4.5, -2.5
-- the jog discs (JogL, JogR: MeshParts 2 x 0.18 x 2 at cx -/+ 2.28, tops at 7.84): radius 1, root space
local JOG_CENTRES = { Vector3.new(JOG.X, 0, JOG.Z), Vector3.new(-JOG.X, 0, JOG.Z) }
local JOG_DISC_RADIUS, JOG_HEIGHT = 1, 0.18
local JOG_RADIUS_OK, MIXER_RADIUS_OK, SURFACE_OK = 0.45, 0.35, 0.05 -- a hand "on" a surface: within these
local LEAVING = 0.15 -- seconds after (or before) a hand rests on the deck in which its wrist is still the deck wrist
local LEAVE_PAD = 0.06 -- seconds after (or before) a hand rests on the deck in which its arm is still the deck arm
local STEP = 0.025

local JOINTS = { -- child part, joint, parent part (parents first)
	{ "LowerTorso", "Root", "HumanoidRootPart" }, { "UpperTorso", "Waist", "LowerTorso" }, { "Head", "Neck", "UpperTorso" },
	{ "RightUpperArm", "RightShoulder", "UpperTorso" }, { "RightLowerArm", "RightElbow", "RightUpperArm" }, { "RightHand", "RightWrist", "RightLowerArm" },
	{ "LeftUpperArm", "LeftShoulder", "UpperTorso" }, { "LeftLowerArm", "LeftElbow", "LeftUpperArm" }, { "LeftHand", "LeftWrist", "LeftLowerArm" },
	{ "RightUpperLeg", "RightHip", "LowerTorso" }, { "RightLowerLeg", "RightKnee", "RightUpperLeg" }, { "RightFoot", "RightAnkle", "RightLowerLeg" },
	{ "LeftUpperLeg", "LeftHip", "LowerTorso" }, { "LeftLowerLeg", "LeftKnee", "LeftUpperLeg" }, { "LeftFoot", "LeftAnkle", "LeftLowerLeg" },
}
local LIMITS = { Root = 35, Waist = 40, Neck = 50, RightShoulder = 180, LeftShoulder = 180, RightHip = 100, LeftHip = 100, RightAnkle = 45, LeftAnkle = 45 }
local HINGE = { RightElbow = 1, LeftElbow = 1, RightKnee = -1, LeftKnee = -1 }
local HINGE_MAX, WRIST_SWING, WRIST_TWIST = 150, 90, 90
local constraintOf, parts = {}, {}
for _, row in JOINTS do
	local part = rig:FindFirstChild(row[1])
	local joint = part and part:FindFirstChild(row[2])
	assert(part and joint and joint.ClassName == "AnimationConstraint", "DJ_R15Rig is missing " .. row[1] .. "." .. row[2])
	constraintOf[row[2]] = joint
	parts[row[1]] = part
end

-- SPECS: FD4's table. on = time ranges in which a hand rests on its deck surface.
local SPECS = {
	{ key = "DJ_GrooveRm", length = 1, loop = true, priority = Enum.AnimationPriority.Action, on = { Right = { { 0, 1 } }, Left = { { 0, 1 } } }, planted = true },
	{ key = "DJ_HeadBang", length = 1, loop = true, priority = Enum.AnimationPriority.Action, on = { Right = { { 0, 1 } }, Left = { { 0, 1 } } }, planted = true },
	{ key = "DJ_Scratch", length = 1, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 1 } }, Left = { { 0, 1 } } }, planted = true },
	{ key = "DJ_CrowdPump", length = 2, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 2 } } }, planted = true },
	{ key = "DJ_Wave", length = 2, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 0 }, { 1.75, 2 } }, Left = { { 0, 2 } } }, planted = true },
	{ key = "DJ_Spin", length = 2, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 0 }, { 2, 2 } } }, planted = false },
	{ key = "DJ_VictoryPose", length = 2, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 0 } }, Left = { { 0, 0 } } }, planted = true },
	{ key = "DJ_Bow", length = 2, loop = false, priority = Enum.AnimationPriority.Action2, on = { Right = { { 0, 0 }, { 2, 2 } }, Left = { { 0, 0 }, { 2, 2 } } }, planted = true },
}

local lines = {}
local function add(s: string)
	table.insert(lines, s)
end

-- geometry (root space)
local function boxPoints(frame: CFrame, s: Vector3, n: number): { Vector3 }
	local steps = if n == 5 then { -0.5, -0.25, 0, 0.25, 0.5 } else { -0.5, 0, 0.5 }
	local points = {}
	for _, x in steps do
		for _, y in steps do
			for _, z in steps do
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
	for _, centre in JOG_CENTRES do -- the jog discs stand on the plateau
		local dr = Vector3.new(p.X - centre.X, 0, p.Z - centre.Z).Magnitude - JOG_DISC_RADIUS
		local dy = math.abs(p.Y - (JOG.Y - JOG_HEIGHT / 2)) - JOG_HEIGHT / 2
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
-- The deck's top edges on the DJ's side and the jog rims, every 0.1: a box sampled at 27 points can lean over
-- an edge with no sampled point inside the deck, so the edges are also tested inside each body part.
local EDGE_POINTS = {}
for _, centre in JOG_CENTRES do
	for i = 0, 62 do -- the jog rims
		local a = i * 0.1
		table.insert(EDGE_POINTS, Vector3.new(centre.X + JOG_DISC_RADIUS * math.cos(a), JOG.Y, centre.Z + JOG_DISC_RADIUS * math.sin(a)))
	end
end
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
-- the smallest signed gap between these parts and the deck (< 0: overlapping), and where it is
local function deckGap(cf, names: { string }, edges: boolean?): (number, string)
	local worst, where = math.huge, ""
	for _, name in names do
		for _, p in boxPoints(cf[name], parts[name].Size, 3) do
			local c = deckClearance(p)
			if c < worst then
				worst, where = c, string.format("%s point in the deck at (%.2f, %.2f, %.2f)", name, p.X, p.Y, p.Z)
			end
		end
		if edges ~= false then
			for _, p in EDGE_POINTS do
				local c = boxDepth(p, cf[name], parts[name].Size)
				if c < worst then
					worst, where = c, string.format("deck edge inside %s at (%.2f, %.2f, %.2f)", name, p.X, p.Y, p.Z)
				end
			end
		end
	end
	return worst, where
end
local function partGap(cf, a: string, b: string): number
	local worst = math.huge
	for _, p in boxPoints(cf[a], parts[a].Size, 5) do
		worst = math.min(worst, boxDepth(p, cf[b], parts[b].Size))
	end
	return worst
end
local function contact(cf, side: string): Vector3 -- centre of the hand's lowest face or edge
	local points = boxPoints(cf[side .. "Hand"], parts[side .. "Hand"].Size, 3)
	local minY = math.huge
	for _, p in points do
		minY = math.min(minY, p.Y)
	end
	local sum, n = Vector3.zero, 0
	for _, p in points do
		if p.Y < minY + 0.02 then
			sum += p
			n += 1
		end
	end
	return sum / n
end
local function lowest(cf, name: string): number
	local m = math.huge
	for _, p in boxPoints(cf[name], parts[name].Size, 3) do
		m = math.min(m, p.Y)
	end
	return m
end
local function highest(cf, name: string): number
	local m = -math.huge
	for _, p in boxPoints(cf[name], parts[name].Size, 3) do
		m = math.max(m, p.Y)
	end
	return m
end
local function pitchOf(frame: CFrame): number -- degrees, negative = looking or leaning down
	return deg(math.asin(math.clamp(frame.LookVector.Y, -1, 1)))
end
local function leanOf(frame: CFrame): number -- degrees, positive = tipped to the DJ's right
	return -deg(math.asin(math.clamp(frame.RightVector.Y, -1, 1)))
end
local function headingOf(frame: CFrame): number -- degrees to the DJ's right of facing the crowd
	return deg(math.atan2(frame.LookVector.X, -frame.LookVector.Z))
end
local function ankle(side: string): Vector3
	local a = parts[side .. "Foot"]:FindFirstChild(side .. "AnkleRigAttachment") :: Attachment
	return IN_GAME_ROOT:PointToObjectSpace(a.WorldPosition)
end

-- one sample of the posed rig: part frames in root space and joint transforms from the attachments
local function sample()
	local cf, T, nan = {}, {}, false
	for name, part in parts do
		cf[name] = IN_GAME_ROOT:ToObjectSpace(part.CFrame)
		local p = part.Position
		if p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z then
			nan = true
		end
	end
	for jointName, joint in constraintOf do
		T[jointName] = joint.Attachment0.WorldCFrame:Inverse() * joint.Attachment1.WorldCFrame
	end
	return cf, T, nan
end
-- the joint limits of chunk 1, on the played transforms; deckHands marks wrists of hands resting on the deck
local function jointCheck(T, turning: boolean, deckHands)
	local worst, worstText, bad, wrist = -1, "", {}, {}
	for jointName, t in T do
		local angle, limit
		if jointName == "RightWrist" or jointName == "LeftWrist" then
			local swing = deg(math.acos(math.clamp(t.UpVector.Y, -1, 1)))
			local axis, a = t:ToAxisAngle()
			local twist = math.abs(deg(2 * math.atan2(axis.Y * math.sin(a / 2), math.cos(a / 2))))
			if twist > 180 then
				twist = 360 - twist
			end
			wrist[jointName] = { swing, twist }
			if deckHands[string.sub(jointName, 1, -6)] then
				continue -- the Phase 3 hand-on-deck wrist, reported apart
			end
			angle, limit = math.max(swing / WRIST_SWING, twist / WRIST_TWIST) * 90, 90
		elseif HINGE[jointName] then
			local rx, ry, rz = t:ToEulerAnglesXYZ()
			angle, limit = HINGE[jointName] * deg(rx), HINGE_MAX
			if angle < -2 or math.max(math.abs(deg(ry)), math.abs(deg(rz))) > 1 then
				bad[jointName] = string.format("%s not a natural hinge (%.0f, %.1f, %.1f)", jointName, deg(rx), deg(ry), deg(rz))
			end
		else
			if jointName == "Root" and turning then
				angle = deg(math.acos(math.clamp(t.UpVector.Y, -1, 1)))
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
		if angle > limit + 0.5 then
			bad[jointName] = string.format("%s %.0f > %.0f", jointName, angle, limit)
		end
		if angle / limit > worst then
			worst, worstText = angle / limit, string.format("%s %.0f/%.0f", jointName, angle, limit)
		end
	end
	return worst, worstText, bad, wrist
end
local function inRanges(ranges, t: number, pad: number?): boolean
	local e = pad or 0.0015
	for _, r in ranges do
		if t >= r[1] - e and t <= r[2] + e then
			return true
		end
	end
	return false
end

-- play a sequence of the entry; measure(t, cf, T, nan) runs at each time
local function play(key: string, times: { number }, measure)
	local sequence = entry:FindFirstChild(key)
	if not sequence or not sequence:IsA("KeyframeSequence") then
		return nil, key .. ": MISSING"
	end
	local ok, id = pcall(function()
		return KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	end)
	if not ok then
		return nil, key .. ": RegisterKeyframeSequence failed: " .. tostring(id)
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 5 do
		waited += task.wait()
	end
	local info = { length = track.Length, looped = track.Looped, priority = track.Priority, waited = waited }
	if track.Length > 0 then
		for _, t in times do
			track.TimePosition = t
			animator:StepAnimations(0)
			measure(t, sample())
		end
	end
	track:Stop(0)
	animator:StepAnimations(0)
	track:Destroy()
	animation:Destroy()
	if info.length <= 0 then
		return nil, string.format("%s: never loaded (%.1f s)", key, waited)
	end
	return info, nil
end
local function timesFor(sequence: Instance, length: number): { number }
	local set, out = {}, {}
	local function put(t: number)
		t = math.min(t, length - 0.001)
		local k = math.floor(t * 1000 + 0.5)
		if not set[k] then
			set[k] = true
			table.insert(out, t)
		end
	end
	for i = 0, math.floor(length / STEP + 0.5) do
		put(i * STEP)
	end
	for _, kf in sequence:GetChildren() do
		if kf:IsA("Keyframe") then
			put(kf.Time)
		end
	end
	table.sort(out)
	return out
end
local function at(samples, t: number)
	local best, bestD = nil, math.huge
	for _, s in samples do
		local d = math.abs(s.t - t)
		if d < bestD then
			best, bestD = s, d
		end
	end
	return best
end

local function runChecks()
	rig.Parent = workspace
	rig:PivotTo(IN_GAME_ROOT)
	add(string.format("rig at the in-game spot: root %s look %s (expected (200, 7.5, -28), +Z)", tostring(root.Position), tostring(root.CFrame.LookVector)))

	-- reference: the published DJ_Groove, played the same way (read-only)
	local ref = {}
	local refInfo, refErr = play("DJ_Groove", timesFor(entry.DJ_Groove, 1), function(t, cf, T)
		local _, _, _, wrist = jointCheck(T, false, { Right = true, Left = true })
		table.insert(ref, { t = t, cf = cf, wrist = wrist })
	end)
	local stancePlant = nil
	if refInfo then
		local r0, r25, r50 = at(ref, 0), at(ref, 0.25), at(ref, 0.5)
		local maxSwing, maxTwist = 0, 0
		for _, s in ref do
			for _, w in s.wrist do
				maxSwing, maxTwist = math.max(maxSwing, w[1]), math.max(maxTwist, w[2])
			end
		end
		ref.headBeat, ref.dip, ref.sway = pitchOf(r0.cf.Head), r0.cf.LowerTorso.Position.Y - r25.cf.LowerTorso.Position.Y, leanOf(r0.cf.LowerTorso)
		local refTorso, refTorsoWhere, refArms = math.huge, "", math.huge
		for _, s in ipairs(ref) do
			local c, cWhere = deckGap(s.cf, { "LowerTorso", "UpperTorso", "Head" })
			if c < refTorso then
				refTorso, refTorsoWhere = c, string.format("t=%.3f: %s", s.t, cWhere)
			end
			refArms = math.min(refArms, (deckGap(s.cf, { "RightUpperArm", "RightLowerArm", "LeftUpperArm", "LeftLowerArm" })))
		end
		add(string.format("reference DJ_Groove (published): head %+.1f at t=0, %+.1f at 0.5 | hips dip %+.3f (t=0 vs 0.25) | hip sway %+.2f | deck-hand wrists max swing %.0f twist %.0f | torso+head vs the deck min %+.3f (%s) | arms vs the deck min %+.3f",
			ref.headBeat, pitchOf(r50.cf.Head), ref.dip, ref.sway, maxSwing, maxTwist, refTorso, refTorsoWhere, refArms))
	else
		add("reference DJ_Groove: " .. tostring(refErr))
	end

	for _, spec in SPECS do
		local sequence = entry:FindFirstChild(spec.key)
		if not sequence then
			add(spec.key .. ": MISSING")
			continue
		end
		local samples = {}
		local info, err = play(spec.key, timesFor(sequence, spec.length), function(t, cf, T, nan)
			table.insert(samples, { t = t, cf = cf, T = T, nan = nan, ankles = { Right = ankle("Right"), Left = ankle("Left") } })
		end)
		if not info then
			add(err)
			continue
		end
		local keyTimes = {}
		for _, kf in sequence:GetChildren() do
			if kf:IsA("Keyframe") then
				table.insert(keyTimes, kf.Time)
			end
		end
		table.sort(keyTimes)
		local kt = {}
		for _, t in keyTimes do
			table.insert(kt, string.format("%.3g", t))
		end
		add(string.format("%s: %d samples | track Length %.3f (want %.1f) Looped %s (want %s) Priority %s (want %s) | keyframes [%s] | loaded in %.2f s",
			spec.key, #samples, info.length, spec.length, tostring(info.looped), tostring(spec.loop), info.priority.Name, spec.priority.Name, table.concat(kt, ", "), info.waited))

		-- hands on the decks, feet, deck clearance, joints, NaN
		local handText = {}
		for _, side in { "Right", "Left" } do
			local target = if side == "Right" then JOG else MIXER
			local radius = if side == "Right" then JOG_RADIUS_OK else MIXER_RADIUS_OK
			local maxDy, maxFlat, flatAt, n = 0, 0, 0, 0
			for _, s in samples do
				if inRanges(spec.on[side], s.t) then
					local c = contact(s.cf, side)
					maxDy = math.max(maxDy, math.abs(c.Y - target.Y))
					local flat = Vector3.new(c.X - target.X, 0, c.Z - target.Z).Magnitude
					if flat > maxFlat then
						maxFlat, flatAt = flat, s.t
					end
					n += 1
				end
			end
			local ok = maxDy <= SURFACE_OK and maxFlat <= radius
			table.insert(handText, string.format("%s on %s in %d samples: |dy| max %.3f, off centre max %.3f (t=%.3f) -> %s", side, if side == "Right" then "jog" else "mixer", n, maxDy, maxFlat, flatAt, if ok then "ON" else "OFF"))
		end
		add("  hands: " .. table.concat(handText, " | "))

		local first = samples[1]
		local footDev, soleLow = 0, math.huge
		local sole0 = math.min(lowest(first.cf, "RightFoot"), lowest(first.cf, "LeftFoot"))
		for _, s in samples do
			for _, side in { "Right", "Left" } do
				footDev = math.max(footDev, (s.ankles[side] - first.ankles[side]).Magnitude)
			end
			soleLow = math.min(soleLow, lowest(s.cf, "RightFoot") - sole0, lowest(s.cf, "LeftFoot") - sole0)
		end
		if stancePlant == nil then
			stancePlant = first.ankles
		end
		local plantShift = math.max((first.ankles.Right - stancePlant.Right).Magnitude, (first.ankles.Left - stancePlant.Left).Magnitude)
		add(string.format("  feet: %s ankle drift max %.3f from t=0 | lowest sole %+.3f vs the t=0 sole | t=0 ankles vs the first clip's t=0 %.3f",
			if spec.planted then "planted," else "free (spin),", footDev, soleLow, plantShift))

		local torsoMin, torsoAt, torsoWhere, legsMin, armsOnMin = math.huge, 0, "", math.huge, math.huge
		local offMin, offAt, offWhere, awayMin, awayAt, awayWhere = math.huge, 0, "", math.huge, 0, ""
		local worstJoint, worstJointText, jointBad, nanCount = -1, "", {}, 0
		local deckWristSwing, deckWristTwist = 0, 0
		for _, s in samples do
			local c, cWhere = deckGap(s.cf, { "LowerTorso", "UpperTorso", "Head" })
			if c < torsoMin then
				torsoMin, torsoAt, torsoWhere = c, s.t, cWhere
			end
			legsMin = math.min(legsMin, (deckGap(s.cf, { "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg" }, false)))
			for _, side in { "Right", "Left" } do
				if inRanges(spec.on[side], s.t) then
					armsOnMin = math.min(armsOnMin, (deckGap(s.cf, { side .. "UpperArm", side .. "LowerArm" })))
				else
					local g, gWhere = deckGap(s.cf, { side .. "UpperArm", side .. "LowerArm", side .. "Hand" })
					if g < offMin then
						offMin, offAt, offWhere = g, s.t, gWhere
					end
					if g < awayMin and not inRanges(spec.on[side], s.t, LEAVE_PAD) then
						awayMin, awayAt, awayWhere = g, s.t, gWhere
					end
				end
			end
			local deckHands = { Right = inRanges(spec.on.Right, s.t, LEAVING), Left = inRanges(spec.on.Left, s.t, LEAVING) }
			local w, wText, bad, wrist = jointCheck(s.T, spec.key == "DJ_Spin", deckHands)
			if w > worstJoint then
				worstJoint, worstJointText = w, string.format("%s at t=%.3f", wText, s.t)
			end
			for jointName, text in bad do
				jointBad[jointName] = jointBad[jointName] or string.format("%s at t=%.3f", text, s.t)
			end
			for side, isOn in deckHands do
				local wv = wrist[side .. "Wrist"]
				if isOn and wv then
					deckWristSwing, deckWristTwist = math.max(deckWristSwing, wv[1]), math.max(deckWristTwist, wv[2])
				end
			end
			if s.nan then
				nanCount += 1
			end
		end
		local badList = {}
		for _, text in jointBad do
			table.insert(badList, text)
		end
		local windows = {}
		for w = 0, math.ceil(spec.length / 0.25) - 1 do
			local handMin, handAt, handWhere, armMin, armAt, armWhere, n = math.huge, 0, "", math.huge, 0, "", 0
			for _, s in samples do
				if s.t >= w * 0.25 - 1e-4 and s.t <= (w + 1) * 0.25 + 1e-4 then
					for _, side in { "Right", "Left" } do
						if not inRanges(spec.on[side], s.t) then
							local h, hWhere = deckGap(s.cf, { side .. "Hand" })
							if h < handMin then
								handMin, handAt, handWhere = h, s.t, hWhere
							end
							local a, aWhere = deckGap(s.cf, { side .. "UpperArm", side .. "LowerArm" })
							if a < armMin then
								armMin, armAt, armWhere = a, s.t, aWhere
							end
							n += 1
						end
					end
				end
			end
			if n > 0 then
				local text = string.format("%.2f-%.2f hand %+.2f arm %+.2f", w * 0.25, (w + 1) * 0.25, handMin, armMin)
				if handMin < 0 then
					text ..= string.format(" [hand t=%.3f: %s]", handAt, handWhere)
				end
				if armMin < 0 then
					text ..= string.format(" [arm t=%.3f: %s]", armAt, armWhere)
				end
				table.insert(windows, text)
			end
		end
		if #windows > 0 then
			add("  off-deck clearance by window (deck box and its top edges; hands resting on the deck excluded): " .. table.concat(windows, " | "))
		end
		add(string.format("  deck: torso+head min %+.3f (t=%.3f: %s) | legs min %+.3f | arms with the hand on the deck min %+.3f (the Phase 3 deck arm) | arms and hands off the deck min %s; more than %.2f s from resting on it min %s",
			torsoMin, torsoAt, torsoWhere, legsMin, armsOnMin,
			if offMin < math.huge then string.format("%+.3f (t=%.3f: %s)", offMin, offAt, offWhere) else "n/a", LEAVE_PAD,
			if awayMin < math.huge then string.format("%+.3f (t=%.3f: %s)", awayMin, awayAt, awayWhere) else "n/a"))
		add(string.format("  joints: %s; worst %s | deck-hand wrists (Phase 3 stance) max swing %.0f twist %.0f | NaN samples %d",
			if #badList == 0 then "all inside the limits" else "OUTSIDE: " .. table.concat(badList, "; "), worstJointText, deckWristSwing, deckWristTwist, nanCount))

		if spec.loop then
			local a, b = samples[1], samples[#samples]
			local dPos, dRot = 0, 0
			for name in parts do
				dPos = math.max(dPos, (a.cf[name].Position - b.cf[name].Position).Magnitude)
				dRot = math.max(dRot, (a.cf[name].LookVector - b.cf[name].LookVector).Magnitude, (a.cf[name].UpVector - b.cf[name].UpVector).Magnitude)
			end
			add(string.format("  loop seam: t=0 vs t=%.3f max part move %.4f, max axis change %.4f", b.t, dPos, dRot))
		end

		-- the accents
		if spec.key == "DJ_GrooveRm" and ref.headBeat then
			local s0, s25, s50, s75 = at(samples, 0), at(samples, 0.25), at(samples, 0.5), at(samples, 0.75)
			local dip, sway = s0.cf.LowerTorso.Position.Y - s25.cf.LowerTorso.Position.Y, leanOf(s0.cf.LowerTorso)
			add(string.format("  accent: head %+.1f at 0 and %+.1f at 0.5 (DJ_Groove %+.1f: ratio %.2f) | hips dip %+.3f (DJ_Groove %+.3f: ratio %.2f) | sway %+.2f (DJ_Groove %+.2f: ratio %.2f) | head between beats %+.1f / %+.1f",
				pitchOf(s0.cf.Head), pitchOf(s50.cf.Head), ref.headBeat, pitchOf(s0.cf.Head) / ref.headBeat, dip, ref.dip, dip / ref.dip, sway, ref.sway, sway / ref.sway, pitchOf(s25.cf.Head), pitchOf(s75.cf.Head)))
		elseif spec.key == "DJ_HeadBang" then
			local s0, s3, s5, s8 = at(samples, 0), at(samples, 0.3), at(samples, 0.5), at(samples, 0.8)
			add(string.format("  accent: head %+.1f at 0, %+.1f at 0.5 (beats); %+.1f at 0.3, %+.1f at 0.8 | chest %+.1f on the beat vs %+.1f between (%+.1f)",
				pitchOf(s0.cf.Head), pitchOf(s5.cf.Head), pitchOf(s3.cf.Head), pitchOf(s8.cf.Head), pitchOf(s0.cf.UpperTorso), pitchOf(s3.cf.UpperTorso), pitchOf(s0.cf.UpperTorso) - pitchOf(s3.cf.UpperTorso)))
		elseif spec.key == "DJ_Scratch" then
			local strokes = {}
			for i = 0, 8 do
				local s = at(samples, i * 0.125)
				local c = contact(s.cf, "Right")
				table.insert(strokes, string.format("%+.2f", c.X - JOG.X))
			end
			local s0, s1 = at(samples, 0), at(samples, 0.999)
			add(string.format("  accent: right hand across the jog every 0.125 s (x from the centre): %s | lean %+.1f vs %+.1f at the end (%+.1f) | head %+.1f",
				table.concat(strokes, " "), leanOf(s0.cf.UpperTorso), leanOf(s1.cf.UpperTorso), leanOf(s0.cf.UpperTorso) - leanOf(s1.cf.UpperTorso), pitchOf(s0.cf.Head)))
		elseif spec.key == "DJ_CrowdPump" then
			local outs, backs = {}, {}
			for _, t in { 0.25, 0.75, 1.25, 1.75 } do
				local s = at(samples, t)
				local shoulder = IN_GAME_ROOT:PointToObjectSpace((parts.RightUpperArm:FindFirstChild("RightShoulderRigAttachment") :: Attachment).WorldPosition)
				table.insert(outs, string.format("t=%.2f fist %+.2f vs head top, %+.2f toward the crowd", t, s.cf.RightHand.Position.Y - highest(s.cf, "Head"), shoulder.Z - s.cf.RightHand.Position.Z))
			end
			for _, t in { 0.5, 1, 1.5 } do
				local s = at(samples, t)
				table.insert(backs, string.format("%+.2f", s.cf.RightHand.Position.Y - highest(s.cf, "Head")))
			end
			add("  accent: pumps " .. table.concat(outs, "; ") .. " | pulled back (fist vs head top): " .. table.concat(backs, " "))
		elseif spec.key == "DJ_Wave" then
			local wave = {}
			for _, t in { 0.5, 0.75, 1, 1.25 } do
				local s = at(samples, t)
				table.insert(wave, string.format("t=%.2f hand x %+.2f, %+.2f vs head top, palm to the crowd %.2f", t, s.cf.RightHand.Position.X, s.cf.RightHand.Position.Y - highest(s.cf, "Head"), s.cf.RightHand.UpVector.Z))
			end
			add("  accent: " .. table.concat(wave, "; "))
		elseif spec.key == "DJ_Spin" then
			local unwrapped, prev, monotonic, yaws = 0, nil, true, {}
			local hipsOff = 0
			for _, s in samples do
				local h = headingOf(s.cf.LowerTorso)
				if prev then
					local d = h - prev
					if d > 180 then
						d -= 360
					elseif d < -180 then
						d += 360
					end
					if d < -0.5 then
						monotonic = false
					end
					unwrapped += d
				end
				prev = h
				s.yaw = unwrapped
				if s.t >= 0.5 and s.t <= 1.5 then
					hipsOff = math.max(hipsOff, Vector3.new(s.cf.LowerTorso.Position.X, 0, s.cf.LowerTorso.Position.Z).Magnitude)
				end
			end
			for _, t in { 0.5, 0.5625, 0.75, 1, 1.25, 1.4375, 1.5, 1.75, 1.999 } do
				local s = at(samples, t)
				table.insert(yaws, string.format("%.3g:%.1f", s.t, s.yaw))
			end
			local s15, s2 = at(samples, 1.5), at(samples, 1.999)
			add(string.format("  accent: turn (t:degrees to the right, unwrapped) %s | always turning one way %s | hips off the root axis during the turn max %.3f | facing at 1.5 %+.2f, at the end %+.2f",
				table.concat(yaws, " "), tostring(monotonic), hipsOff, headingOf(s15.cf.LowerTorso), headingOf(s2.cf.LowerTorso)))
		elseif spec.key == "DJ_VictoryPose" then
			local minAbove, chin, chest = math.huge, 0, 0
			for _, s in samples do
				if s.t >= 0.5 then
					minAbove = math.min(minAbove, math.min(s.cf.RightHand.Position.Y, s.cf.LeftHand.Position.Y) - highest(s.cf, "Head"))
				end
			end
			local s5 = at(samples, 0.5)
			chin, chest = pitchOf(s5.cf.Head), pitchOf(s5.cf.UpperTorso)
			local v = deg(math.acos(math.clamp((s5.cf.RightHand.Position - s5.cf.RightUpperArm.Position).Unit:Dot((s5.cf.LeftHand.Position - s5.cf.LeftUpperArm.Position).Unit), -1, 1)))
			add(string.format("  accent: at 0.5 chin %+.1f, chest %+.1f, arms V %.0f deg | fists vs head top from 0.5 to the end: min %+.2f", chin, chest, v, minAbove))
		elseif spec.key == "DJ_Bow" then
			local s5, s1, s15 = at(samples, 0.5), at(samples, 1), at(samples, 1.5)
			local chestGap = math.huge
			for _, s in samples do
				if s.t >= 0.5 and s.t <= 1.5 then
					chestGap = math.min(chestGap, partGap(s.cf, "RightHand", "UpperTorso"))
				end
			end
			add(string.format("  accent: chest pitch %+.1f at 0.5, %+.1f at 1.0 (the bow), %+.1f at 1.5 | head %+.1f at 1.0 | right hand on the chest 0.5-1.5: deepest %+.2f",
				pitchOf(s5.cf.UpperTorso), pitchOf(s1.cf.UpperTorso), pitchOf(s15.cf.UpperTorso), pitchOf(s1.cf.Head), chestGap))
		end
	end
end

local ok, err = pcall(runChecks)
if not ok then
	add("CHECK ERROR: " .. tostring(err))
end

-- restore (chunk 3's steps). The joints are kinematic AnimationConstraints: the parts follow a joint only
-- while the rig is in Workspace and when the Animator steps, and the joints make one rigid assembly, so a
-- part's CFrame cannot be set on its own (setting one moves the whole rig). So: no track, the rig at home
-- in Workspace, a throwaway identity pose stepped on its own Animator with every part read there, the
-- joint Transforms set to identity, then back in ServerStorage.AuthoringRigs and measured there.
local HOME = CFrame.new(200, humanoid.HipHeight + root.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)
local function state(): string
	local off, apart = 0, 0
	for _, joint in constraintOf do
		local t = (joint :: any).Transform :: CFrame
		off = math.max(off, t.Position.Magnitude, (t.LookVector - Vector3.new(0, 0, -1)).Magnitude, (t.UpVector - Vector3.new(0, 1, 0)).Magnitude)
		local a0, a1 = joint.Attachment0.WorldCFrame, joint.Attachment1.WorldCFrame
		apart = math.max(apart, (a0.Position - a1.Position).Magnitude, (a0.LookVector - a1.LookVector).Magnitude, (a0.UpVector - a1.UpVector).Magnitude)
	end
	local lowestPart = math.huge
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") and d ~= root then
			for _, p in boxPoints(d.CFrame, d.Size, 3) do
				lowestPart = math.min(lowestPart, p.Y)
			end
		end
	end
	return string.format("parent %s, root %s look %s, joint transforms off identity %.5f, joint attachment pairs apart %.5f, lowest part y %.3f, anchored %s, playing tracks %d",
		if rig.Parent then rig.Parent:GetFullName() else "nil", tostring(root.Position), tostring(root.CFrame.LookVector), off, apart, lowestPart, tostring(root.Anchored), #animator:GetPlayingAnimationTracks())
end
local function settle(label: string)
	-- read every part while the rig is in Workspace, so the joints' poses land on the parts
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			local _ = d.CFrame
		end
	end
	add("restore, " .. label .. ": " .. state())
end
local function restPose(): boolean
	-- a throwaway sequence: rest at 0 and 0.2, the hips turned 2 degrees at 0.1 so the step moves the joints
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = "RestPose"
	for _, time in { 0, 0.1, 0.2 } do
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = time
		local poses = { HumanoidRootPart = Instance.new("Pose") }
		poses.HumanoidRootPart.Name = "HumanoidRootPart"
		poses.HumanoidRootPart.Weight = 0
		for _, row in JOINTS do
			local pose = Instance.new("Pose")
			pose.Name = row[1]
			pose.Weight = 1
			if time == 0.1 and row[1] == "LowerTorso" then
				pose.CFrame = CFrame.Angles(0, math.rad(2), 0)
			end
			pose.Parent = poses[row[3]]
			poses[row[1]] = pose
		end
		poses.HumanoidRootPart.Parent = keyframe
		keyframe.Parent = sequence
	end
	local registered, id = pcall(function()
		return KeyframeSequenceProvider:RegisterKeyframeSequence(sequence)
	end)
	if not registered then
		add("restore: RegisterKeyframeSequence failed: " .. tostring(id))
		sequence:Destroy()
		return false
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 5 do
		waited += task.wait()
	end
	local loaded = track.Length > 0
	if loaded then
		track.TimePosition = 0.1
		animator:StepAnimations(0)
		settle("stepped 2 degrees off rest")
		track.TimePosition = 0
		animator:StepAnimations(0)
		settle("stepped at rest")
	end
	track:Stop(0)
	animator:StepAnimations(0)
	settle("track stopped")
	track:Destroy()
	animation:Destroy()
	sequence:Destroy()
	add(string.format("restore: rest pose %s (waited %.2f s)", if loaded then "played" else "NEVER LOADED", waited))
	return loaded
end

for _, track in animator:GetPlayingAnimationTracks() do
	track:Stop(0)
	track:Destroy()
end
rig.Parent = workspace
rig:PivotTo(HOME)
settle("in Workspace at home")
local restOk, restErr = pcall(restPose)
if not restOk then
	add("REST POSE ERROR: " .. tostring(restErr))
end
for _, joint in constraintOf do
	(joint :: any).Transform = CFrame.identity
end
rig:PivotTo(HOME)
settle("transforms identity, at home, still in Workspace")
rig.Parent = rigs
add("restored: " .. state())
return table.concat(lines, "\n")
