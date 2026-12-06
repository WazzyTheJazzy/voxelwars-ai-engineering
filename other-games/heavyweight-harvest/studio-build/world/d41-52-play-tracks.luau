assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-52-play-tracks.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1, task item 1; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock)
-- "A play test on a client clone must show the five tracks in Balance.NpcAnimations and the walk driving the rig." For each template of ONLY (read from SOURCE: Workspace.WB141Scratch.Templates, where d41-50
-- left them, or ReplicatedStorage.Assets.People once the install is in; the same objects): clone it on the client high above the green (clones in Workspace.WB141Test, client-local, kept between calls),
-- load every track of Balance.NpcAnimations (Idle, Wave, Cheer, Point), the walk of Balance.Folk.WalkAnimationId (or 507777826 when the row is not there yet) and the fresh character's own walk
-- (913402848, the one a new R15 Animate script registers), play each for its length (at most 2.5 s) and measure how far the rig's limbs move relative to the root (max displacement of hands, feet and
-- head from the rest pose, studs) and whether the track reports playing with a moving TimePosition. A track "drives" the rig when a limb moves 0.05 stud (Idle) or 0.5 stud (an emote or a walk).
local ONLY = { "Rosie", "Bert", "FolkParent", "FolkChild" }
local SOURCE = "scratch"
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local out = {}
local renders = 0
local rc = RunService.RenderStepped:Connect(function()
	renders += 1
end)
local hb = 0
local hc = RunService.Heartbeat:Connect(function()
	hb += 1
end)
task.wait(0.5)
table.insert(out, string.format("RenderStepped %d, Heartbeat %d in 0.5 s", renders, hb))
local Balance = require(RS.Shared.Config.Balance)
local ANIMS: { { string | number } } = {}
for name, id in Balance.NpcAnimations do
	table.insert(ANIMS, { name, id })
end
table.sort(ANIMS, function(a, b)
	return (a[1] :: string) < (b[1] :: string)
end)
local folk = (Balance :: any).Folk
local walkId = if folk and folk.WalkAnimationId then folk.WalkAnimationId else 507777826
table.insert(ANIMS, { "WalkFolk", walkId })
table.insert(ANIMS, { "WalkFresh", 913402848 })
local names = {}
for _, a in ANIMS do
	table.insert(names, `{a[1]}={a[2]}`)
end
table.insert(out, "tracks under test: " .. table.concat(names, ", "))
local src = if SOURCE == "scratch" then workspace:WaitForChild("WB141Scratch"):WaitForChild("Templates") else RS:WaitForChild("Assets"):WaitForChild("People")
local stage = workspace:FindFirstChild("WB141Test") or Instance.new("Folder")
stage.Name = "WB141Test"
stage.Parent = workspace
local LIMBS = { "RightHand", "LeftHand", "RightFoot", "LeftFoot", "Head" }
local ORDER = { Rosie = 1, Bert = 2, FolkParent = 3, FolkChild = 4 }
local function cloneOf(tn: string): Model
	local have = stage:FindFirstChild(tn)
	if have then
		return have :: Model
	end
	local c = (src:WaitForChild(tn) :: Model):Clone()
	c.Parent = stage
	c:PivotTo(CFrame.new(-30 + ORDER[tn] * 12, 150 + c:GetPivot().Y, 0))
	return c
end
local function restOf(c: Model): { [string]: CFrame }
	local root = c.PrimaryPart :: BasePart
	local r = {}
	for _, ln in LIMBS do
		r[ln] = root.CFrame:ToObjectSpace((c:FindFirstChild(ln) :: BasePart).CFrame)
	end
	return r
end
for _, tn in ONLY do
	local c = cloneOf(tn)
	task.wait(0.3)
	local root = c.PrimaryPart :: BasePart
	local animator = c:FindFirstChildWhichIsA("Animator", true) :: Animator
	table.insert(out, string.format("%s clone: Animator %s under %s; HumanoidRootPart anchored %s; descendants %d", tn, tostring(animator ~= nil), if animator then animator.Parent.ClassName else "-", tostring(root.Anchored), #c:GetDescendants()))
	local rest = restOf(c)
	for _, a in ANIMS do
		local anim = Instance.new("Animation")
		anim.AnimationId = `rbxassetid://{a[2]}`
		local ok, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		if not ok then
			table.insert(out, `{tn} {a[1]}: LoadAnimation failed: {tostring(track)}`)
			continue
		end
		local t0 = os.clock()
		while track.Length <= 0 and os.clock() - t0 < 10 do
			task.wait(0.1)
		end
		local length = track.Length
		local isIdle = a[1] == "Idle"
		track.Looped = isIdle or string.sub(a[1] :: string, 1, 4) == "Walk"
		track:Play(0)
		task.wait(0.1)
		local playing0 = track.IsPlaying
		local tp0 = track.TimePosition
		local maxMove, maxLimb = 0, ""
		local samples = 0
		local tEnd = os.clock() + math.min(math.max(length, 1), 2.5)
		while os.clock() < tEnd do
			RunService.Heartbeat:Wait()
			samples += 1
			for _, ln in LIMBS do
				local cur = root.CFrame:ToObjectSpace((c:FindFirstChild(ln) :: BasePart).CFrame)
				local d = (cur.Position - rest[ln].Position).Magnitude
				if d > maxMove then
					maxMove, maxLimb = d, ln
				end
			end
		end
		local tp1 = track.TimePosition
		local need = if isIdle then 0.05 else 0.5
		table.insert(out, string.format("%-10s %-9s id %-10d length %.2f s | playing %s | TimePosition %.2f -> %.2f | max limb move %.2f (%s) over %d frames | drives the rig: %s", tn, a[1], a[2], length, tostring(playing0), tp0, tp1, maxMove, maxLimb, samples, if maxMove >= need and playing0 then "YES" else "NO"))
		track:Stop(0)
		track:Destroy()
		task.wait(0.1)
	end
end
rc:Disconnect()
hc:Disconnect()
return table.concat(out, "\n")
