assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 (clip fix), chunk 13b: DIAGNOSTIC (read-only on the templates and clips; a temporary clone in Workspace.P3_FixCheck).
-- Where is the head pointing at the lowest-cosine keyframes of a _Fixed clip? headfront - Head in the rig's own axes (right, up, forward).
-- Result (2026-10-23): Crowd_FistPump_Fixed keyframes 12-16 (t 0.46-0.62 s) the head points straight DOWN (up -1.00, forward 0.03..0.09):
-- the source animation bends Spine02 27 + Spine01 6 + neck 23 + Head 32 = 88 degrees forward (chunk 14 / gt_fistpump.py match the glb to
-- 0.14 degrees). Crowd_Groove_Fixed turns the head 53 degrees to the figure's left (right -0.80); Rival_Bow_Fixed bows it 51 degrees down.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local STAGE = Vector3.new(400, 80, 400)
local JOBS = {
	{ template = RS.Assets.Crowd.FanRig_A, entryValue = RS.Assets.Crowd.FanRig_A, clip = "Crowd_FistPump_Fixed" },
	{ template = RS.Assets.Crowd.FanRig_A, entryValue = RS.Assets.Crowd.FanRig_A, clip = "Crowd_Groove_Fixed" },
	{ template = RS.Assets.Rigs.Volt, entryValue = RS.Assets.Rigs.Volt, clip = "Rival_Bow_Fixed" },
}
local folder = workspace:FindFirstChild("P3_FixCheck")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "P3_FixCheck"
folder.Parent = workspace
local out = {}
local ok, err = pcall(function()
	for _, job in ipairs(JOBS) do
		local entry
		for _, c in ipairs(SS.RBX_ANIMSAVES:GetChildren()) do
			if c:IsA("ObjectValue") and c.Value == job.entryValue then entry = c end
		end
		local seq = entry[job.clip]
		local rig = job.template:Clone()
		rig.Parent = folder
		rig:PivotTo(CFrame.new(STAGE) * job.template:GetPivot().Rotation)
		local forward, right, up = rig.PrimaryPart.CFrame.LookVector, rig.PrimaryPart.CFrame.RightVector, Vector3.yAxis
		local animator = rig:FindFirstChildWhichIsA("Animator", true)
		local bones = {}
		for _, d in ipairs(rig:GetDescendants()) do
			if d:IsA("Bone") then bones[d.Name] = d d.Transform = CFrame.identity end
		end
		local function at(n) return bones[n].TransformedWorldCFrame.Position end
		local restDir = (at("headfront") - at("Head")).Unit
		local anim = Instance.new("Animation")
		anim.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(seq)
		local track = animator:LoadAnimation(anim)
		track:Play(0, 1, 1)
		local waited = 0
		while track.Length <= 0 and waited < 8 do waited += task.wait() end
		local kfs = seq:GetKeyframes()
		table.sort(kfs, function(a, b) return a.Time < b.Time end)
		local rows = {}
		for i, kf in ipairs(kfs) do
			track.TimePosition = math.min(kf.Time, track.Length - 0.0005)
			animator:StepAnimations(0)
			local d = (at("headfront") - at("Head")).Unit
			rows[#rows + 1] = { i = i, t = kf.Time, cos = d:Dot(forward), r = d:Dot(right), u = d:Dot(up), f = d:Dot(forward),
				hipsY = at("Hips").Y - STAGE.Y, headY = at("Head").Y - STAGE.Y }
		end
		table.sort(rows, function(a, b) return a.cos < b.cos end)
		out[#out + 1] = string.format("%s: rest head dir (right %.2f, up %.2f, fwd %.2f); lowest-cosine keyframes:", job.clip, restDir:Dot(right), restDir:Dot(up), restDir:Dot(forward))
		for k = 1, 5 do
			local r = rows[k]
			out[#out + 1] = string.format("   kf %3d t=%.3f cos %.3f dir(right %.2f, up %.2f, fwd %.2f) hipsY %.2f headY %.2f", r.i, r.t, r.cos, r.r, r.u, r.f, r.hipsY, r.headY)
		end
		track:Stop(0)
		animator:StepAnimations(0)
		track:Destroy()
		anim:Destroy()
		rig:Destroy()
	end
end)
folder:Destroy()
if not ok then out[#out + 1] = "ERROR " .. tostring(err) end
return table.concat(out, "\n")
