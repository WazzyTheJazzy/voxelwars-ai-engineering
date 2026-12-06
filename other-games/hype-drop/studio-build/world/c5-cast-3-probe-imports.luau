assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 3: READ-ONLY probe of the eight imports (2 rigs, 6 clips) before anything is built.
-- Per clip import: which rig it belongs to (height 170 = HOOPLA, 190 = KNOX), the largest difference between its bone rest frames and
-- the rig import's (position units, rotation degrees), the clip's pose tree (top pose names, poses per keyframe), keyframe count,
-- length and spacing, and the imported Hips pose rotation range. Per rig import: facing (headfront - Head in z) and Body size.
local saves = game.ServerStorage.RBX_ANIMSAVES
local rigs = { [170] = workspace:FindFirstChild("Hoopla_Import"), [190] = workspace:FindFirstChild("Knox_Import") }
assert(rigs[170] and rigs[190], "rig imports missing")

local function boneFrames(model: Instance): { [string]: CFrame }
	local t = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			t[d.Name] = d.CFrame
		end
	end
	return t
end

local out = {}
for h, rig in rigs do
	local bones = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			bones[d.Name] = d
		end
	end
	local face = bones.headfront.WorldPosition - bones.Head.WorldPosition
	local body = rig:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	table.insert(out, string.format("%s: Body %s size %s, headfront-Head (%.2f, %.2f, %.2f), Hips rest %s", rig.Name, body.Name, tostring(body.Size), face.X, face.Y, face.Z, tostring(bones.Hips.CFrame)))
end

for i, entry in saves:GetChildren() do
	if i > 7 and entry:IsA("ObjectValue") and entry.Value then
		local model = entry.Value :: Model
		local _, size = model:GetBoundingBox()
		local h = math.floor(size.Y + 0.5)
		local rig = rigs[h]
		local a, b = boneFrames(model), boneFrames(rig)
		local dp, dr, missing = 0, 0, 0
		for name, cf in a do
			local other = b[name]
			if other then
				dp = math.max(dp, (cf.Position - other.Position).Magnitude)
				local _, ang = (cf.Rotation:Inverse() * other.Rotation):ToAxisAngle()
				dr = math.max(dr, math.deg(math.abs(ang)))
			else
				missing += 1
			end
		end
		for _, seq in entry:GetChildren() do
			if seq:IsA("KeyframeSequence") then
				local kfs = seq:GetKeyframes()
				table.sort(kfs, function(x, y)
					return (x :: Keyframe).Time < (y :: Keyframe).Time
				end)
				local tops, perKf = {}, 0
				for _, p in (kfs[1] :: Keyframe):GetPoses() do
					table.insert(tops, p.Name)
				end
				local function count(p: Pose): number
					local n = 1
					for _, s in p:GetSubPoses() do
						n += count(s)
					end
					return n
				end
				for _, p in (kfs[1] :: Keyframe):GetPoses() do
					perKf += count(p)
				end
				local hipsMin, hipsMax = math.huge, -math.huge
				local minStep, maxStep = math.huge, 0
				for k, kf in kfs do
					local function find(p: Pose): Pose?
						if p.Name == "Hips" then
							return p
						end
						for _, s in p:GetSubPoses() do
							local f = find(s)
							if f then
								return f
							end
						end
						return nil
					end
					for _, p in (kf :: Keyframe):GetPoses() do
						local hp = find(p)
						if hp then
							local _, ang = hp.CFrame.Rotation:ToAxisAngle()
							hipsMin = math.min(hipsMin, math.deg(math.abs(ang)))
							hipsMax = math.max(hipsMax, math.deg(math.abs(ang)))
						end
					end
					if k > 1 then
						local step = (kf :: Keyframe).Time - (kfs[k - 1] :: Keyframe).Time
						minStep, maxStep = math.min(minStep, step), math.max(maxStep, step)
					end
				end
				table.insert(out, string.format("entry %d -> %s (h %d, rig %s): rest vs rig max %.2e units / %.4f deg, %d bones missing | %s: %d kf, %.4f s, step %.5f..%.5f, top poses [%s], %d poses/kf, imported Hips pose angle %.1f..%.1f deg",
					i, model:GetFullName(), h, rig.Name, dp, dr, missing, seq.Name, #kfs, (kfs[#kfs] :: Keyframe).Time, minStep, maxStep, table.concat(tops, ","), perKf, hipsMin, hipsMax))
			end
		end
	end
end
return table.concat(out, "\n")
