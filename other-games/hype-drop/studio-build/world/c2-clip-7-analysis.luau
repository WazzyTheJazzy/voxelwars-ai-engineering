assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 7: READ-ONLY, REUSABLE motion-analysis LIBRARY. Running this file only installs
-- shared.C2Lib (an in-memory table of functions, no instance is created or changed in the place; the Luau VM keeps `shared` between execute_luau
-- calls). Afterwards one-line calls do the analysis:
--     return shared.C2Lib.analyze({ clip = "Crowd_Run", signals = { "handsDist", "RHT.y" }, seams = { minLen = 12, maxLen = 230, iLo = 1, iHi = 329, jLo = 1, jHi = 329, top = 20 } })
--     return shared.C2Lib.describe("Crowd_Run", 153, 191)           -- the seam and the signal extrema of one window
--     local d = shared.C2Lib.load("Crowd_Run")                      -- d.N, d.times, d.P[k][point] (body-local studs), d.pose[k][bone], d.steps
-- A clip is analysed through <key>_Fixed (the sequence written by chunk 5). Forward kinematics: world(bone) = world(parent) * Bone.CFrame * pose
-- (rotation only: the fixed poses carry no translation), Hips pose identity (the Animator never applies it); chunk 6 proves the real Animator agrees
-- with the written poses to 0.04 degrees. Positions are body-local (x right, y up, z forward of the template's Root) relative to the Hips at rest,
-- in studs at the template's scale (FanRig_A 0.034615, Volt 0.035294). lib.reset() forgets the cache (do it after rewriting a _Fixed sequence).
-- Points: 12 bone points plus the two hand tips (0.35 stud along the hand bone's own +Y: the skeleton has no finger bones, so a wrist wave would
-- otherwise move nothing).
-- Seam cost = J + 0.5 V: J the largest distance between the 14 points of the first and last keyframe, V the largest difference between the first
-- step (i -> i+1) and the last step (j-1 -> j) of those points (velocity match), both in studs.
local lib = shared.C2Lib or {}
shared.C2Lib = lib
lib.cache = {}
lib.rigs = {}

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local STAGE = Vector3.new(-900, 80, -900)
local HAND_TIP = 0.35
local POINTS = { "LeftHand", "RightHand", "LeftForeArm", "RightForeArm", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftLeg", "RightLeg", "Head", "headfront", "LeftHandTip", "RightHandTip" }
local UPPER = { "LeftHand", "RightHand", "LeftForeArm", "RightForeArm", "Head", "headfront", "LeftHandTip", "RightHandTip" }
local LOWER = { "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftLeg", "RightLeg" }
lib.POINTS, lib.UPPER, lib.LOWER = POINTS, UPPER, LOWER

function lib.reset()
	lib.cache = {}
end

-- rest frames of one template: rest[name] = Bone.CFrame, children[name] = { names }, plus the body CFrame and axes (taken from a temporary clone)
function lib.rig(templateName)
	if lib.rigs[templateName] then
		return lib.rigs[templateName]
	end
	local template = if templateName == "Volt" then RS.Assets.Rigs.Volt else RS.Assets.Crowd.FanRig_A
	local old = workspace:FindFirstChild("C2_Analysis")
	if old then
		old:Destroy()
	end
	local clone = template:Clone()
	clone.Name = "C2_Analysis"
	clone.Parent = workspace
	clone:PivotTo(CFrame.new(STAGE) * template:GetPivot().Rotation)
	local rootPart = clone.PrimaryPart
	local info = { rest = {}, children = {}, scale = template:GetScale(), template = template }
	local hips
	for _, d in clone:GetDescendants() do
		if d:IsA("Bone") then
			info.rest[d.Name] = d.CFrame
			info.children[d.Name] = {}
			if not d.Parent:IsA("Bone") then
				hips = d
			end
		end
	end
	for _, d in clone:GetDescendants() do
		if d:IsA("Bone") and d.Parent:IsA("Bone") then
			table.insert(info.children[d.Parent.Name], d.Name)
		end
	end
	info.hips = hips.Name
	info.bodyCF = hips.Parent.CFrame
	info.right, info.up, info.forward = rootPart.CFrame.RightVector, rootPart.CFrame.UpVector, rootPart.CFrame.LookVector
	info.hipsRest = (info.bodyCF * hips.CFrame).Position
	clone:Destroy()
	lib.rigs[templateName] = info
	return info
end

local function entryOf(template)
	for _, child in SS.RBX_ANIMSAVES:GetChildren() do
		if child:IsA("ObjectValue") and child.Value == template then
			return child
		end
	end
	error("no RBX_ANIMSAVES entry for " .. template:GetFullName())
end

function lib.load(clip, sequenceName)
	local name = sequenceName or (clip .. "_Fixed")
	if lib.cache[name] then
		return lib.cache[name]
	end
	local templateName = if string.sub(clip, 1, 5) == "Crowd" then "FanRig_A" else "Volt"
	local rig = lib.rig(templateName)
	local sequence = entryOf(rig.template):FindFirstChild(name)
	assert(sequence and sequence:IsA("KeyframeSequence"), "missing " .. name)
	local keyframes = sequence:GetKeyframes()
	table.sort(keyframes, function(a, b)
		return a.Time < b.Time
	end)
	local data = { clip = clip, name = name, N = #keyframes, times = {}, pose = {}, P = {}, rig = rig, loop = sequence.Loop, priority = sequence.Priority.Name }
	for k, keyframe in keyframes do
		data.times[k] = keyframe.Time
		local map = {}
		local function collect(pose)
			if pose.Name ~= "Hips" then
				map[pose.Name] = CFrame.new(pose.CFrame.Position * rig.scale) * pose.CFrame.Rotation
			end
			for _, sub in pose:GetSubPoses() do
				collect(sub)
			end
		end
		for _, pose in keyframe:GetPoses() do
			collect(pose)
		end
		data.pose[k] = map
		local world = {}
		local function visit(boneName, parentCF)
			local cf = parentCF * rig.rest[boneName] * (map[boneName] or CFrame.identity)
			world[boneName] = cf
			for _, child in rig.children[boneName] do
				visit(child, cf)
			end
		end
		visit(rig.hips, rig.bodyCF)
		local row = {}
		for boneName, cf in world do
			local d = cf.Position - rig.hipsRest
			row[boneName] = Vector3.new(d:Dot(rig.right), d:Dot(rig.up), d:Dot(rig.forward))
		end
		for _, side in { "Left", "Right" } do
			local d = (world[side .. "Hand"] * CFrame.new(0, HAND_TIP, 0)).Position - rig.hipsRest
			row[side .. "HandTip"] = Vector3.new(d:Dot(rig.right), d:Dot(rig.up), d:Dot(rig.forward))
		end
		data.P[k] = row
	end
	data.steps = {}
	for k = 1, data.N - 1 do
		table.insert(data.steps, lib.distance(data, POINTS, k, k + 1))
	end
	local sorted = table.clone(data.steps)
	table.sort(sorted)
	data.median = sorted[math.ceil(#sorted / 2)]
	data.p90 = sorted[math.ceil(#sorted * 0.9)]
	lib.cache[name] = data
	return data
end

function lib.distance(d, set, i, j)
	local worst = 0
	for _, name in set do
		worst = math.max(worst, (d.P[i][name] - d.P[j][name]).Magnitude)
	end
	return worst
end

function lib.velocityMismatch(d, i, j)
	if i + 1 > d.N or j - 1 < 1 then
		return 0
	end
	local worst = 0
	for _, name in POINTS do
		worst = math.max(worst, ((d.P[i + 1][name] - d.P[i][name]) - (d.P[j][name] - d.P[j - 1][name])).Magnitude)
	end
	return worst
end

function lib.boneAngles(d, i, j)
	local worst, sum, n, worstName = 0, 0, 0, ""
	for name, a in d.pose[i] do
		local b = d.pose[j][name]
		if b then
			local _, angle = (a.Rotation:Inverse() * b.Rotation):ToAxisAngle()
			local degrees = math.deg(math.abs(angle))
			if degrees > worst then
				worst, worstName = degrees, name
			end
			sum += degrees
			n += 1
		end
	end
	return worst, sum / math.max(n, 1), worstName
end

lib.SIGNALS = {
	handsDist = function(d, k) return (d.P[k].LeftHand - d.P[k].RightHand).Magnitude end,
	tipsDist = function(d, k) return (d.P[k].LeftHandTip - d.P[k].RightHandTip).Magnitude end,
	["LH.x"] = function(d, k) return d.P[k].LeftHand.X end,
	["LH.y"] = function(d, k) return d.P[k].LeftHand.Y end,
	["LH.z"] = function(d, k) return d.P[k].LeftHand.Z end,
	["RH.x"] = function(d, k) return d.P[k].RightHand.X end,
	["RH.y"] = function(d, k) return d.P[k].RightHand.Y end,
	["RH.z"] = function(d, k) return d.P[k].RightHand.Z end,
	["LHT.x"] = function(d, k) return d.P[k].LeftHandTip.X end,
	["LHT.y"] = function(d, k) return d.P[k].LeftHandTip.Y end,
	["LHT.z"] = function(d, k) return d.P[k].LeftHandTip.Z end,
	["RHT.x"] = function(d, k) return d.P[k].RightHandTip.X end,
	["RHT.y"] = function(d, k) return d.P[k].RightHandTip.Y end,
	["RHT.z"] = function(d, k) return d.P[k].RightHandTip.Z end,
	["LE.y"] = function(d, k) return d.P[k].LeftForeArm.Y end,
	["RE.y"] = function(d, k) return d.P[k].RightForeArm.Y end,
	["LF.y"] = function(d, k) return d.P[k].LeftFoot.Y end,
	["RF.y"] = function(d, k) return d.P[k].RightFoot.Y end,
	["LF.z"] = function(d, k) return d.P[k].LeftFoot.Z end,
	["RF.z"] = function(d, k) return d.P[k].RightFoot.Z end,
	["head.x"] = function(d, k) return d.P[k].Head.X end,
	["head.y"] = function(d, k) return d.P[k].Head.Y end,
	["head.z"] = function(d, k) return d.P[k].Head.Z end,
	["headfront.x"] = function(d, k) return d.P[k].headfront.X end,
	leftHandToHead = function(d, k) return (d.P[k].LeftHandTip - d.P[k].Head).Magnitude end,
	rightHandToHead = function(d, k) return (d.P[k].RightHandTip - d.P[k].Head).Magnitude end,
	leftHandFromFirst = function(d, k) return (d.P[k].LeftHandTip - d.P[1].LeftHandTip).Magnitude end,
	rightHandFromFirst = function(d, k) return (d.P[k].RightHandTip - d.P[1].RightHandTip).Magnitude end,
	leftHandFromLast = function(d, k) return (d.P[k].LeftHandTip - d.P[d.N].LeftHandTip).Magnitude end,
	rightHandFromLast = function(d, k) return (d.P[k].RightHandTip - d.P[d.N].RightHandTip).Magnitude end,
	motion = function(d, k)
		local a, b = math.max(k - 1, 1), math.min(k + 1, d.N)
		local total = 0
		for _, name in POINTS do
			total += (d.P[b][name] - d.P[a][name]).Magnitude
		end
		return total
	end,
}

-- values over [from, to] (default the whole clip), the digit row and the zig-zag extrema (hysteresis = fraction of the range, default 0.3)
function lib.series(d, signal, from, to, hysteresis)
	from, to = from or 1, to or d.N
	local f = lib.SIGNALS[signal]
	assert(f, "unknown signal " .. signal)
	local values = {}
	local lo, hi = math.huge, -math.huge
	for k = from, to do
		values[k] = f(d, k)
		lo, hi = math.min(lo, values[k]), math.max(hi, values[k])
	end
	local digits = {}
	for k = from, to do
		digits[k] = tostring(if hi > lo then math.floor(9.999 * (values[k] - lo) / (hi - lo)) else 0)
	end
	local h = (hysteresis or 0.3) * (hi - lo)
	local extrema = {}
	local dir = 0
	local extIndex, extValue = from, values[from]
	for k = from + 1, to do
		local v = values[k]
		if dir >= 0 and v > extValue then
			extIndex, extValue = k, v
			if dir == 0 then
				dir = 1
			end
		elseif dir <= 0 and v < extValue then
			extIndex, extValue = k, v
			if dir == 0 then
				dir = -1
			end
		end
		if dir == 1 and extValue - v > h then
			table.insert(extrema, { kind = "max", k = extIndex, t = d.times[extIndex], v = extValue })
			dir, extIndex, extValue = -1, k, v
		elseif dir == -1 and v - extValue > h then
			table.insert(extrema, { kind = "min", k = extIndex, t = d.times[extIndex], v = extValue })
			dir, extIndex, extValue = 1, k, v
		end
	end
	return { values = values, digits = digits, lo = lo, hi = hi, extrema = extrema }
end

local function seriesText(d, signal, from, to, hysteresis)
	local s = lib.series(d, signal, from, to, hysteresis)
	local parts = {}
	for _, e in s.extrema do
		table.insert(parts, string.format("%s@%d(%.2fs)=%.2f", e.kind, e.k, e.t, e.v))
	end
	local lines = { string.format("-- %s: range %.2f..%.2f; extrema: %s", signal, s.lo, s.hi, table.concat(parts, " ")) }
	for first = (from or 1), (to or d.N), 24 do
		table.insert(lines, string.format("f%03d %5.2fs %s", first, d.times[first], table.concat(s.digits, "", first, math.min(first + 23, to or d.N))))
	end
	return table.concat(lines, "\n")
end
lib.seriesText = seriesText

function lib.seamLine(d, i, j)
	local worstAngle, meanAngle, worstName = lib.boneAngles(d, i, j)
	local e, v = lib.distance(d, POINTS, i, j), lib.velocityMismatch(d, i, j)
	return string.format("%3d -> %3d  (%.3fs -> %.3fs, length %.3fs, %d frames)  cost %.3f  J %.3f  V %.3f | upper %.3f lower %.3f | bones max %.1f (%s) mean %.1f deg",
		i, j, d.times[i], d.times[j], d.times[j] - d.times[i], j - i, e + 0.5 * v, e, v, lib.distance(d, UPPER, i, j), lib.distance(d, LOWER, i, j), worstAngle, worstName, meanAngle)
end

function lib.seams(d, s)
	local candidates = {}
	for i = s.iLo, s.iHi do
		for j = math.max(i + s.minLen, s.jLo), math.min(i + s.maxLen, s.jHi, d.N) do
			local e = lib.distance(d, POINTS, i, j)
			table.insert(candidates, { i = i, j = j, e = e, v = 0, cost = e })
		end
	end
	-- the velocity term only for the best 400 by J (it is the more expensive part)
	table.sort(candidates, function(a, b)
		return a.e < b.e
	end)
	for rank = 1, math.min(#candidates, 400) do
		local c = candidates[rank]
		c.v = lib.velocityMismatch(d, c.i, c.j)
		c.cost = c.e + 0.5 * c.v
	end
	local head = {}
	for rank = 1, math.min(#candidates, 400) do
		head[rank] = candidates[rank]
	end
	table.sort(head, function(a, b)
		return a.cost < b.cost
	end)
	return head, #candidates
end

function lib.analyze(config)
	local d = lib.load(config.clip)
	local out = {}
	table.insert(out, string.format("%s: %d keyframes, %.4f..%.4f s (step %.5f s), template scale %.6f; per-keyframe step of the 14 points: median %.3f, p90 %.3f studs",
		d.name, d.N, d.times[1], d.times[d.N], (d.times[d.N] - d.times[1]) / (d.N - 1), d.rig.scale, d.median, d.p90))
	for _, signal in config.signals or {} do
		table.insert(out, seriesText(d, signal, config.from, config.to))
	end
	if config.seams then
		local s = config.seams
		local head, total = lib.seams(d, s)
		table.insert(out, string.format("-- seams: %d candidate pairs (length %d..%d, first %d..%d, last %d..%d); best %d by cost = J + 0.5 V:", total, s.minLen, s.maxLen, s.iLo, s.iHi, s.jLo, s.jHi, math.min(s.top, #head)))
		for rank = 1, math.min(s.top, #head) do
			table.insert(out, string.format("#%d  %s", rank, lib.seamLine(d, head[rank].i, head[rank].j)))
		end
	end
	return table.concat(out, "\n")
end

function lib.describe(clip, i, j, signals)
	local d = lib.load(clip)
	local out = { string.format("%s window %d..%d: %s", d.name, i, j, lib.seamLine(d, i, j)) }
	table.insert(out, string.format("   clip median step %.3f, p90 %.3f studs", d.median, d.p90))
	for _, signal in signals or {} do
		table.insert(out, seriesText(d, signal, i, j))
	end
	return table.concat(out, "\n")
end

-- mean pose distance D(lag) = mean over k of (mean over the 14 points of |P_k - P_(k+lag)|); the dominant period is the lag of the first prominent local minimum
-- usage: return shared.C2Lib.periodicity("Crowd_HandWave", 1, 71, 4, 40)   (clip, first keyframe, last keyframe, smallest lag, largest lag)
function lib.periodicity(clip, from, to, minLag, maxLag, sequenceName)
	local d = lib.load(clip, sequenceName)
	from, to = from or 1, to or d.N
	local D = {}
	for lag = 1, maxLag do
		local sum, n = 0, 0
		for k = from, to - lag do
			local s = 0
			for _, name in POINTS do
				s += (d.P[k][name] - d.P[k + lag][name]).Magnitude
			end
			sum += s / #POINTS
			n += 1
		end
		D[lag] = if n > 0 then sum / n else math.huge
	end
	local dt = (d.times[to] - d.times[from]) / (to - from)
	local sorted = {}
	for lag = minLag, maxLag do
		table.insert(sorted, D[lag])
	end
	table.sort(sorted)
	local median = sorted[math.ceil(#sorted / 2)]
	local parts = {}
	for lag = math.max(minLag, 2), maxLag - 1 do
		if D[lag] < D[lag - 1] and D[lag] <= D[lag + 1] then
			table.insert(parts, string.format("%d=%.3fs: %.3f (%.2f)", lag, lag * dt, D[lag], D[lag] / median))
		end
	end
	return string.format("%s %d..%d: mean pose distance by lag (median over lags %.3f studs); local minima (lag frames = seconds: D, ratio to median):\n%s", d.name, from, to, median, table.concat(parts, " | "))
end

return "C2Lib installed: " .. table.concat((function() local names = {} for name in lib do table.insert(names, name) end table.sort(names) return names end)(), ", ")
