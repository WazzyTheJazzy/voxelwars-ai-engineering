assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 15: READ-ONLY verification of every new asset id (temporary instances only, never parented).
--   1. Typed ContentProvider:PreloadAsync (report 07 finding 9: a bare id is fetched as an image) on the template's own Body MeshPart for
--      the two meshes (MeshId is not writable at plugin security, so no temporary MeshPart), an
--      ImageLabel for the eight SurfaceAppearance maps, and an Animation for the six published clips; each preload runs in task.spawn with
--      a 30 s limit (report 11 finding 44) and records its AssetFetchStatus.
--   2. KeyframeSequenceProvider:GetKeyframeSequenceAsync on each animation id, compared pose by pose with the local sequence that was
--      published (keyframe count and times, every pose present, rotation and translation, easing, weight, Loop, Priority) and with a CONTROL
--      sequence (the other variant: _Fixed for a _FixedLegs publish, the mirrored original for Hoopla_Hype_Fixed), which must differ.
-- The templates are read from wherever they are (editor stage in Workspace, or Assets.Rigs).
local ContentProvider = game:GetService("ContentProvider")
local KSP = game:GetService("KeyframeSequenceProvider")
local saves = game.ServerStorage.RBX_ANIMSAVES

local function template(name: string): Model
	return (workspace:FindFirstChild(name) or game.ReplicatedStorage.Assets.Rigs:FindFirstChild(name)) :: Model
end
local function entryOf(rig: Model): ObjectValue
	for _, e in saves:GetChildren() do
		if e:IsA("ObjectValue") and e.Value == rig then
			return e
		end
	end
	error("no entry for " .. rig.Name)
end

local CLIPS = {
	{ key = "Hoopla_Talk", id = 121400055266415, rig = "Hoopla", published = "Hoopla_Talk_FixedLegs", control = "Hoopla_Talk_Fixed" },
	{ key = "Hoopla_Gasp", id = 126774037730998, rig = "Hoopla", published = "Hoopla_Gasp_FixedLegs", control = "Hoopla_Gasp_Fixed" },
	{ key = "Hoopla_Hype", id = 134121348724829, rig = "Hoopla", published = "Hoopla_Hype_Fixed", control = "Hoopla_Hype" },
	{ key = "Knox_Block", id = 105144906381429, rig = "Knox", published = "Knox_Block_FixedLegs", control = "Knox_Block_Fixed" },
	{ key = "Knox_Talk", id = 87832088869712, rig = "Knox", published = "Knox_Talk_FixedLegs", control = "Knox_Talk_Fixed" },
	{ key = "Knox_Yes", id = 97484469602842, rig = "Knox", published = "Knox_Yes_FixedLegs", control = "Knox_Yes_Fixed" },
}

-- 1. preloads
local probes = {}
for _, name in { "Hoopla", "Knox" } do
	local body = template(name).Body :: MeshPart
	local sa = body:FindFirstChildOfClass("SurfaceAppearance") :: SurfaceAppearance
	-- MeshId cannot be written at plugin security, so the mesh is probed on the template's own Body (its callback for the MeshId is kept)
	table.insert(probes, { label = name .. " mesh " .. body.MeshId, instance = body, contentId = body.MeshId, keep = true, setup = function() end })
	for _, map in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
		local image = Instance.new("ImageLabel")
		local id = (sa :: any)[map]
		table.insert(probes, { label = name .. " " .. map .. " " .. id, instance = image, setup = function()
			image.Image = id
		end })
	end
end
for _, clip in CLIPS do
	local animation = Instance.new("Animation")
	table.insert(probes, { label = clip.key .. " animation rbxassetid://" .. clip.id, instance = animation, setup = function()
		animation.AnimationId = "rbxassetid://" .. clip.id
	end })
end
local results = {}
local pending = #probes
for i, probe in probes do
	probe.setup()
	task.spawn(function()
		local status = "no callback"
		local ok, err = pcall(function()
			ContentProvider:PreloadAsync({ probe.instance }, function(contentId, fetchStatus)
				if probe.contentId == nil or contentId == probe.contentId then
					status = fetchStatus.Name
				end
			end)
		end)
		results[i] = if ok then status else "error " .. tostring(err)
		pending -= 1
	end)
end
local waited = 0
while pending > 0 and waited < 30 do
	waited += task.wait(0.1)
end
local out = {}
local successes = 0
for i, probe in probes do
	local status = results[i] or "TIMED OUT"
	if status == "Success" then
		successes += 1
	end
	table.insert(out, string.format("preload %-60s %s", probe.label, status))
	if not probe.keep then
		probe.instance:Destroy()
	end
end
table.insert(out, string.format("PRELOAD: %d of %d Success", successes, #probes))

-- 2. fetch-back
local function byTime(a: Keyframe, b: Keyframe): boolean
	return a.Time < b.Time
end
local function flatten(seq: KeyframeSequence): { { time: number, poses: { [string]: Pose } } }
	local keyframes = seq:GetKeyframes()
	table.sort(keyframes, byTime)
	local list = {}
	for _, kf in keyframes do
		local poses = {}
		local function walk(p: Pose)
			poses[p.Name] = p
			for _, s in p:GetSubPoses() do
				walk(s)
			end
		end
		for _, p in (kf :: Keyframe):GetPoses() do
			walk(p)
		end
		table.insert(list, { time = (kf :: Keyframe).Time, poses = poses })
	end
	return list
end
local function compare(a: KeyframeSequence, b: KeyframeSequence)
	local la, lb = flatten(a), flatten(b)
	local r = { count = #la == #lb, dt = 0, missing = 0, extra = 0, rot = 0, pos = 0, easing = 0, weight = 0, poses = 0, differing = 0 }
	for i = 1, math.min(#la, #lb) do
		r.dt = math.max(r.dt, math.abs(la[i].time - lb[i].time))
		for name, pa in la[i].poses do
			local pb = lb[i].poses[name]
			if not pb then
				r.missing += 1
			else
				r.poses += 1
				local _, angle = (pa.CFrame.Rotation:Inverse() * pb.CFrame.Rotation):ToAxisAngle()
				local deg = math.deg(math.abs(angle))
				local d = (pa.CFrame.Position - pb.CFrame.Position).Magnitude
				r.rot = math.max(r.rot, deg)
				r.pos = math.max(r.pos, d)
				if deg > 0.5 or d > 1e-3 then
					r.differing += 1
				end
				if pa.EasingStyle ~= pb.EasingStyle or pa.EasingDirection ~= pb.EasingDirection then
					r.easing += 1
				end
				r.weight = math.max(r.weight, math.abs(pa.Weight - pb.Weight))
			end
		end
		for name in lb[i].poses do
			if not la[i].poses[name] then
				r.extra += 1
			end
		end
	end
	return r, #la, #lb
end
for _, clip in CLIPS do
	local entry = entryOf(template(clip.rig))
	local published = entry:FindFirstChild(clip.published) :: KeyframeSequence
	local control = entry:FindFirstChild(clip.control) :: KeyframeSequence
	local ok, fetched = pcall(function()
		return KSP:GetKeyframeSequenceAsync("rbxassetid://" .. clip.id)
	end)
	if not ok then
		table.insert(out, clip.key .. ": FETCH FAILED " .. tostring(fetched))
		continue
	end
	local r, nf, nl = compare(fetched, published)
	local c = compare(fetched, control)
	local equal = r.count and r.dt < 1e-4 and r.missing == 0 and r.extra == 0 and r.differing == 0 and r.easing == 0 and r.weight < 1e-6
		and fetched.Loop == published.Loop and fetched.Priority == published.Priority
	table.insert(out, string.format("%s %d = %s: %s | fetched %d kf vs local %d, times max diff %.1e s, %d poses compared, missing %d, extra %d, worst rotation %.3f deg, worst translation %.1e, easing mismatches %d, weight diff %.1e, Loop %s/%s, Priority %s/%s | control %s: %d of %d poses differ (worst %.1f deg)",
		clip.key, clip.id, clip.published, if equal then "EQUAL" else "DIFFERENT", nf, nl, r.dt, r.poses, r.missing, r.extra, r.rot, r.pos, r.easing, r.weight,
		tostring(fetched.Loop), tostring(published.Loop), fetched.Priority.Name, published.Priority.Name, clip.control, c.differing, c.poses, c.rot))
	fetched:Destroy()
end
return table.concat(out, "\n")
