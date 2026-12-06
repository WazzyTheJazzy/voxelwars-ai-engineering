assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 20: play-session check of the six PUBLISHED ids. world/p3-play-check-published.luau UNCHANGED except the
-- JOBS rows and the folder name: run through execute_luau with datamodel_type "Client" while a play session runs (start_stop_play). Each clip
-- plays on its own local clone of its template (Assets.Rigs.Hoopla / Knox) with the real Animator in real time, all six at once, for one full
-- pass; every Heartbeat it measures limb-side flips (legs, shoulders, hands, feet along Root.RightVector against the clone's rest pose), the
-- head direction against the facing, and toe-backward frames. Clones live in Workspace.C5_PlayCheck (client-local) and are destroyed at the end.
-- The control for this method is Phase 3's: the mirrored imports showed legs -0.43 at rest and +0.43 playing on every clip; in this run the
-- mirrored originals flipped legs, shoulders, hands and feet on every keyframe in Edit mode (chunk 9).
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local JOBS = {
	{
		template = "Rigs.Hoopla",
		clips = {
			{ "Hoopla_Talk", 121400055266415 },
			{ "Hoopla_Gasp", 126774037730998 },
			{ "Hoopla_Hype", 134121348724829 },
		},
	},
	{
		template = "Rigs.Knox",
		clips = {
			{ "Knox_Block", 105144906381429 },
			{ "Knox_Talk", 87832088869712 },
			{ "Knox_Yes", 97484469602842 },
		},
	},
}
local PAIRS = {
	legs = { "LeftUpLeg", "RightUpLeg" },
	shoulders = { "LeftShoulder", "RightShoulder" },
	hands = { "LeftHand", "RightHand" },
	feet = { "LeftFoot", "RightFoot" },
}
local PAIR_ORDER = { "legs", "shoulders", "hands", "feet" }
local TOE_BACKWARD_COS = -0.1
local STAGE = Vector3.new(400, 80, 400)
local SLOT_SPACING = 12
local EXTRA_SECONDS = 1.5

local folder = workspace:FindFirstChild("C5_PlayCheck")
if folder then
	folder:Destroy()
end
folder = Instance.new("Folder")
folder.Name = "C5_PlayCheck"
folder.Parent = workspace

local function check(template: Model, clipName: string, id: number, slot: number): string
	local rig = template:Clone()
	rig.Name = "PlayCheck_" .. clipName
	rig.Parent = folder
	rig:PivotTo(CFrame.new(STAGE + Vector3.new(slot * SLOT_SPACING, 0, 0)) * template:GetPivot().Rotation)
	local rootPart = rig.PrimaryPart :: BasePart
	local forward, right = rootPart.CFrame.LookVector, rootPart.CFrame.RightVector
	local bones: { [string]: Bone } = {}
	for _, descendant in rig:GetDescendants() do
		if descendant:IsA("Bone") then
			bones[descendant.Name] = descendant
		end
	end
	local function at(name: string): Vector3
		return bones[name].TransformedWorldCFrame.Position
	end
	local restSeparation: { [string]: number } = {}
	for key, pair in PAIRS do
		restSeparation[key] = (at(pair[1]) - at(pair[2])):Dot(right)
	end

	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. id
	local track = animator:LoadAnimation(animation)
	track:Play(0, 1, 1)
	local waited = 0
	while track.Length <= 0 and waited < 10 do
		waited += task.wait()
	end
	if track.Length <= 0 then
		rig:Destroy()
		return string.format("%s %d: NEVER LOADED", clipName, id)
	end

	local flips = { legs = 0, shoulders = 0, hands = 0, feet = 0 }
	local frames, toeBackward, headMinCos = 0, 0, 1
	local legMin, legMax = math.huge, -math.huge
	local feetMin, feetMax = math.huge, -math.huge
	local timeMin, timeMax = math.huge, -math.huge
	local feetFlipTimes: { string } = {}
	local length = track.Length
	local started = os.clock()
	local done = false
	local connection = RunService.Heartbeat:Connect(function()
		if done then
			return
		end
		if not track.IsPlaying or os.clock() - started > length + EXTRA_SECONDS then
			done = true
			return
		end
		frames += 1
		timeMin, timeMax = math.min(timeMin, track.TimePosition), math.max(timeMax, track.TimePosition)
		for _, key in PAIR_ORDER do
			local pair = PAIRS[key]
			local separation = (at(pair[1]) - at(pair[2])):Dot(right)
			if key == "legs" then
				legMin, legMax = math.min(legMin, separation), math.max(legMax, separation)
			elseif key == "feet" then
				feetMin, feetMax = math.min(feetMin, separation), math.max(feetMax, separation)
			end
			if separation * restSeparation[key] < 0 then
				flips[key] += 1
				if key == "feet" and #feetFlipTimes < 12 then
					table.insert(feetFlipTimes, string.format("%.2f", track.TimePosition))
				end
			end
		end
		headMinCos = math.min(headMinCos, (at("headfront") - at("Head")).Unit:Dot(forward))
		for _, side in { "Left", "Right" } do
			if (at(side .. "ToeBase") - at(side .. "Foot")).Unit:Dot(forward) < TOE_BACKWARD_COS then
				toeBackward += 1
			end
		end
	end)
	while not done do
		task.wait()
	end
	connection:Disconnect()
	track:Stop(0)
	animation:Destroy()
	rig:Destroy()
	return string.format(
		"%s %d: Length %.2f, Looped %s, %d frames over t %.2f..%.2f | flips legs %d, shoulders %d, hands %d, feet %d%s | legs separation rest %.2f, playing %.2f..%.2f | feet separation rest %.2f, playing %.2f..%.2f | head cos min %.2f | toe-backward frames %d",
		clipName, id, length, tostring(track.Looped), frames, timeMin, timeMax, flips.legs, flips.shoulders, flips.hands, flips.feet,
		if #feetFlipTimes > 0 then " (feet cross at t " .. table.concat(feetFlipTimes, ", ") .. ")" else "",
		restSeparation.legs, legMin, legMax, restSeparation.feet, feetMin, feetMax, headMinCos, toeBackward
	)
end

local results: { [number]: string } = {}
local pending, slot = 0, 0
for _, job in JOBS do
	local template: Instance = RS.Assets
	for segment in string.gmatch(job.template, "[^%.]+") do
		template = template:FindFirstChild(segment) :: Instance
	end
	for _, clip in job.clips do
		slot += 1
		pending += 1
		local mySlot = slot
		task.spawn(function()
			local ok, result = pcall(check, template :: Model, clip[1], clip[2], mySlot)
			results[mySlot] = if ok then result else string.format("%s ERROR %s", clip[1], tostring(result))
			pending -= 1
		end)
	end
end
local waited = 0
while pending > 0 and waited < 30 do
	waited += task.wait()
end
folder:Destroy()
local out = {}
for index = 1, slot do
	table.insert(out, results[index] or string.format("slot %d TIMED OUT", index))
end
return table.concat(out, "\n")
