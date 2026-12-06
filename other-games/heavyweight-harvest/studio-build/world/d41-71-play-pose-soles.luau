assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-71-play-pose-soles.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock; client-local clones, nothing else touched)
-- Architecture Test 4: "Every pose's soles within 0.05 of the floor." For each INSTALLED template (ReplicatedStorage.Assets.People) and each track (Balance.NpcAnimations: Idle, Wave, Cheer, Point; the walk
-- 507777826 that Balance.Folk.WalkAnimationId will name; the fresh character's walk 913402848): clone it high above the green, play the track for its length (at most 3 s, looped for the Idle and the walks),
-- and per frame take h = HumanoidRootPart height above the lowest sole (the lowest bounding-box corner of either foot). The rig stands at floor + PivotAboveFeet, so its lowest sole stands at
-- floor + (PivotAboveFeet - h): positive = hovering, negative = sunk. Prints the range of that over the track (0.00 = on the floor) and whether it is inside +-0.05.
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local out = {}
local Balance = require(RS.Shared.Config.Balance)
local ANIMS: { { string | number } } = {}
for name, id in Balance.NpcAnimations do
	table.insert(ANIMS, { name, id })
end
table.sort(ANIMS, function(a, b)
	return (a[1] :: string) < (b[1] :: string)
end)
table.insert(ANIMS, { "WalkFolk", 507777826 })
table.insert(ANIMS, { "WalkFresh", 913402848 })
local people = RS:WaitForChild("Assets"):WaitForChild("People")
local stage = Instance.new("Folder")
stage.Name = "WB141PoseTest"
stage.Parent = workspace
local function lowestSole(c: Model): number
	local low = math.huge
	for _, n in { "LeftFoot", "RightFoot" } do
		local f = c:FindFirstChild(n) :: BasePart
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					low = math.min(low, f.CFrame:PointToWorldSpace(Vector3.new(sx * f.Size.X / 2, sy * f.Size.Y / 2, sz * f.Size.Z / 2)).Y)
				end
			end
		end
	end
	return low
end
local worst = 0
for i, tn in { "Rosie", "Bert", "FolkParent", "FolkChild" } do
	local c = (people:WaitForChild(tn) :: Model):Clone()
	c.Parent = stage
	c:PivotTo(CFrame.new(-30 + i * 12, 150 + c:GetPivot().Y, 0))
	task.wait(0.3)
	local root = c.PrimaryPart :: BasePart
	local attr = c:GetAttribute("PivotAboveFeet") :: number
	local animator = c:FindFirstChildWhichIsA("Animator", true) :: Animator
	local restOff = attr - (root.Position.Y - lowestSole(c))
	table.insert(out, string.format("%s PivotAboveFeet %.2f: rest pose soles at %+.3f", tn, attr, restOff))
	for _, a in ANIMS do
		local anim = Instance.new("Animation")
		anim.AnimationId = `rbxassetid://{a[2]}`
		local track = animator:LoadAnimation(anim)
		local t0 = os.clock()
		while track.Length <= 0 and os.clock() - t0 < 10 do
			task.wait(0.1)
		end
		local length = track.Length
		local looped = a[1] == "Idle" or string.sub(a[1] :: string, 1, 4) == "Walk"
		track.Looped = looped
		track:Play(0)
		task.wait(0.15)
		local lo, hi, n = math.huge, -math.huge, 0
		local tEnd = os.clock() + math.min(math.max(length, 1), 3)
		while os.clock() < tEnd do
			RunService.Heartbeat:Wait()
			local off = attr - (root.Position.Y - lowestSole(c))
			lo, hi, n = math.min(lo, off), math.max(hi, off), n + 1
		end
		worst = math.max(worst, math.abs(lo), math.abs(hi))
		table.insert(out, string.format("  %-9s id %-10d length %.2f s: soles %+.3f .. %+.3f over %d frames %s", a[1], a[2], length, lo, hi, n, if math.abs(lo) <= 0.05 and math.abs(hi) <= 0.05 then "(within 0.05)" else "(OUTSIDE 0.05)"))
		track:Stop(0)
		track:Destroy()
		task.wait(0.1)
	end
end
stage:Destroy()
table.insert(out, string.format("worst |offset| over every template and track: %.3f", worst))
return table.concat(out, "\n")
