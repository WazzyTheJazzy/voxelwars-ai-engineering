assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 9 (Client play session, temporary clones in Workspace.C5_PlayCheck2): the MAGNITUDE of the hand crossing in Rival_Spin and of the feet
-- crossing in Rival_Challenge / Crowd_Dance on Hoopla (Knox as the comparison), the question chunk 8's flip counter leaves open: a side swap, or two limbs meeting on the centre line?
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local STAGE = Vector3.new(400, 80, 400)
local folder = workspace:FindFirstChild("C5_PlayCheck2")
if folder then folder:Destroy() end
folder = Instance.new("Folder")
folder.Name = "C5_PlayCheck2"
folder.Parent = workspace
local ROWS = {
	{ "Hoopla", "Rival_Spin", 81315086784648, "LeftHand", "RightHand" },
	{ "Knox", "Rival_Spin", 81315086784648, "LeftHand", "RightHand" },
	{ "Hoopla", "Rival_Challenge", 124452580362960, "LeftFoot", "RightFoot" },
	{ "Knox", "Rival_Challenge", 124452580362960, "LeftFoot", "RightFoot" },
	{ "Hoopla", "Crowd_Dance", 113694513312937, "LeftFoot", "RightFoot" },
	{ "Knox", "Crowd_Dance", 113694513312937, "LeftFoot", "RightFoot" },
}
local results, pending = {}, 0
for index, row in ROWS do
	pending += 1
	task.spawn(function()
		local rig = RS.Assets.Rigs[row[1]]:Clone()
		rig.Parent = folder
		rig:PivotTo(CFrame.new(STAGE + Vector3.new(index * 12, 0, 0)) * rig:GetPivot().Rotation)
		local root = rig.PrimaryPart :: BasePart
		local right, forward = root.CFrame.RightVector, root.CFrame.LookVector
		local bones = {}
		for _, d in rig:GetDescendants() do if d:IsA("Bone") then bones[d.Name] = d end end
		local function at(n: string): Vector3 return bones[n].TransformedWorldCFrame.Position end
		local restSep = (at(row[4]) - at(row[5])):Dot(right)
		local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. row[3]
		local track = animator:LoadAnimation(anim)
		track:Play(0, 1, 1)
		local waited = 0
		while track.Length <= 0 and waited < 10 do waited += task.wait() end
		local started, length = os.clock(), track.Length
		local frames, crossed = 0, 0
		local sepMin, sepMax, worstCross, worstAt, spanStart, spanEnd = math.huge, -math.huge, 0, 0, math.huge, -math.huge
		local fwdAtCross, hipsToHand = {}, math.huge
		local done = false
		local conn = RunService.Heartbeat:Connect(function()
			if not track.IsPlaying or os.clock() - started > length + 1.5 then done = true return end
			frames += 1
			local sep = (at(row[4]) - at(row[5])):Dot(right)
			sepMin, sepMax = math.min(sepMin, sep), math.max(sepMax, sep)
			if sep * restSep < 0 then
				crossed += 1
				if math.abs(sep) > worstCross then worstCross, worstAt = math.abs(sep), track.TimePosition end
				spanStart, spanEnd = math.min(spanStart, track.TimePosition), math.max(spanEnd, track.TimePosition)
				table.insert(fwdAtCross, (at(row[4]) + at(row[5])) / 2 - at("Hips"))
			end
		end)
		while not done do task.wait() end
		conn:Disconnect()
		local fwdMean = 0
		local heightMean = 0
		for _, v in fwdAtCross do fwdMean += v:Dot(forward); heightMean += v.Y end
		track:Stop(0)
		rig:Destroy()
		results[index] = string.format("%s %s %s/%s: rest separation %.2f, playing %.2f..%.2f, crossed %d of %d frames (t %.2f..%.2f), worst crossing %.2f studs at t %.2f; while crossed the pair's midpoint is %.2f studs in front of the hips and %.2f above them (means)",
			row[1], row[2], row[4], row[5], restSep, sepMin, sepMax, crossed, frames, if crossed > 0 then spanStart else 0, if crossed > 0 then spanEnd else 0, worstCross, worstAt, if crossed > 0 then fwdMean / #fwdAtCross else 0, if crossed > 0 then heightMean / #fwdAtCross else 0)
		pending -= 1
	end)
end
local waited = 0
while pending > 0 and waited < 40 do waited += task.wait() end
folder:Destroy()
local out = {}
for i = 1, #ROWS do table.insert(out, results[i] or ("row " .. i .. " TIMED OUT")) end
return table.concat(out, "\n")
