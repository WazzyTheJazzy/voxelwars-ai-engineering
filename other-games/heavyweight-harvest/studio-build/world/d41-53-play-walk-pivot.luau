assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-53-play-walk-pivot.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1, task item 1; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock)
-- On the staged clones of d41-52 (Workspace.WB141Test, client-local):
--   WALK      the natural ground speed of each walk track at AdjustSpeed 1: the root is anchored and the feet move relative to it; while a foot is on the ground (its lowest 0.12 stud) it moves backwards
--             at the speed the body would have to travel for the foot not to slide. Per foot, least squares of the foot's local Z against time over each run of ground frames; median of the runs; both
--             feet averaged. Folk.WalkAnimStudsPerSecond (16 by default) is that number for the rig of scale 1; the fresh character's Animate script plays "walk" at speed / 16.
--   PIVOT     HumanoidRootPart height above the lowest sole (a foot's lowest bounding-box corner) while Idle plays, over 4 s, and in the walk: PivotAboveFeet for FairFolk (3.03 for the six rigs)
--   HAT       the everyday hat's Handle against the Head over a Wave: the largest change of its position in the head's space (studs)
--   MOVE      the root moved 5 studs/s for 3 s by workspace:BulkMoveTo (FireCFrameChanged), Idle playing: the largest distance of the Head from where it would be if the rig were rigid; and the same with
--             Model:PivotTo (the scripter's fallback)
--   COSTUME   the costume hat Accessory of the template put on the clone (Attachment1 = clone.Head.HatAttachment, Handle at the head by HeadOffset): attachment drift and the Handle's change in the head's space over a Wave
local TEMPLATES = { "Rosie", "Bert", "FolkParent", "FolkChild" }
local TRACKS = { Idle = 507766388, Wave = 507770239, WalkFolk = 507777826, WalkFresh = 913402848 }
local RunService = game:GetService("RunService")
local stage = workspace:WaitForChild("WB141Test")
local src = workspace:WaitForChild("WB141Scratch"):WaitForChild("Templates")
local out = {}
local function load(animator: Animator, id: number): AnimationTrack
	local anim = Instance.new("Animation")
	anim.AnimationId = `rbxassetid://{id}`
	local track = animator:LoadAnimation(anim)
	local t0 = os.clock()
	while track.Length <= 0 and os.clock() - t0 < 10 do
		task.wait(0.1)
	end
	return track
end
local function soleY(c: Model): number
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
local function median(t: { number }): number
	table.sort(t)
	return if #t == 0 then 0 else t[math.ceil(#t / 2)]
end
for _, tn in TEMPLATES do
	local c = stage:FindFirstChild(tn) :: Model
	if not c then
		table.insert(out, tn .. ": no clone (run d41-52 first)")
		continue
	end
	local root = c.PrimaryPart :: BasePart
	local head = c:FindFirstChild("Head") :: BasePart
	local animator = c:FindFirstChildWhichIsA("Animator", true) :: Animator
	local hatHandle = (c:FindFirstChild("Handle", true) :: BasePart)
	-- WALK
	local speeds = {}
	local sole = {}
	for _, wn in { "WalkFolk", "WalkFresh" } do
		local track = load(animator, TRACKS[wn])
		track.Looped = true
		track:Play(0)
		task.wait(0.3)
		local feet = { LeftFoot = { t = {}, z = {}, y = {} }, RightFoot = { t = {}, z = {}, y = {} } }
		local t0 = os.clock()
		local runFor = math.max(3, track.Length * 3)
		local lowest = math.huge
		while os.clock() - t0 < runFor do
			RunService.Heartbeat:Wait()
			local now = os.clock() - t0
			for fn, rec in feet do
				local f = c:FindFirstChild(fn) :: BasePart
				local p = root.CFrame:PointToObjectSpace(f.Position)
				table.insert(rec.t, now)
				table.insert(rec.z, p.Z)
				table.insert(rec.y, p.Y)
			end
			lowest = math.min(lowest, root.Position.Y - soleY(c))
		end
		local perFoot = {}
		for fn, rec in feet do
			local minY = math.huge
			for _, y in rec.y do
				minY = math.min(minY, y)
			end
			local slopes = {}
			local run: { number } = {}
			local function flush()
				if #run >= 4 then
					local n, st, sz, stt, stz = #run, 0, 0, 0, 0
					for _, i in run do
						st += rec.t[i]
						sz += rec.z[i]
						stt += rec.t[i] * rec.t[i]
						stz += rec.t[i] * rec.z[i]
					end
					local den = n * stt - st * st
					if math.abs(den) > 1e-9 then
						table.insert(slopes, math.abs((n * stz - st * sz) / den))
					end
				end
				run = {}
			end
			for i, y in rec.y do
				if y < minY + 0.12 then
					table.insert(run, i)
				else
					flush()
				end
			end
			flush()
			table.insert(perFoot, median(slopes))
		end
		local v = (perFoot[1] + perFoot[2]) / 2
		speeds[wn] = v
		sole[wn] = lowest
		table.insert(out, string.format("%-10s %-9s walk length %.2f s: natural ground speed %.2f studs/s (feet %.2f / %.2f); pivot above the lowest sole during the walk %.3f", tn, wn, track.Length, v, perFoot[1], perFoot[2], lowest))
		track:Stop(0)
		track:Destroy()
		task.wait(0.2)
	end
	-- PIVOT in Idle, and the HAT over a Wave
	local idle = load(animator, TRACKS.Idle)
	idle.Looped = true
	idle:Play(0)
	task.wait(0.3)
	local lo, hiP, sum, n = math.huge, -math.huge, 0, 0
	local t0 = os.clock()
	while os.clock() - t0 < 4 do
		RunService.Heartbeat:Wait()
		local pv = root.Position.Y - soleY(c)
		lo, hiP, sum, n = math.min(lo, pv), math.max(hiP, pv), sum + pv, n + 1
	end
	table.insert(out, string.format("%-10s PivotAboveFeet in Idle (4 s, %d frames): max %.3f (the lowest sole), mean %.3f, min %.3f; the attribute now says %s; rest pose %.3f", tn, n, hiP, sum / n, lo, tostring(c:GetAttribute("PivotAboveFeet")), root.Position.Y - soleY(c)))
	local wave = load(animator, TRACKS.Wave)
	wave.Looped = false
	local relRest = head.CFrame:ToObjectSpace(hatHandle.CFrame)
	wave:Play(0)
	task.wait(0.1)
	local worstHat = 0
	t0 = os.clock()
	while os.clock() - t0 < math.min(wave.Length, 2.5) do
		RunService.Heartbeat:Wait()
		local rel = head.CFrame:ToObjectSpace(hatHandle.CFrame)
		worstHat = math.max(worstHat, (rel.Position - relRest.Position).Magnitude)
	end
	wave:Stop(0)
	table.insert(out, string.format("%-10s HAT: the everyday hat's Handle moved at most %.4f stud in the head's space over a Wave", tn, worstHat))
	-- MOVE: BulkMoveTo of the root only, then PivotTo of the model
	local headRest = root.CFrame:ToObjectSpace(head.CFrame)
	local start = root.CFrame
	for _, mode in { "BulkMoveTo(root)", "PivotTo(model)" } do
		local worst = 0
		t0 = os.clock()
		local last = t0
		local travelled = 0
		while os.clock() - t0 < 3 do
			local dt = RunService.Heartbeat:Wait()
			travelled += 5 * dt
			local target = start + Vector3.new(travelled, 0, 0)
			if mode == "BulkMoveTo(root)" then
				workspace:BulkMoveTo({ root }, { target }, Enum.BulkMoveMode.FireCFrameChanged)
			else
				c:PivotTo(target)
			end
			local expected = root.CFrame * headRest
			worst = math.max(worst, (head.Position - expected.Position).Magnitude)
		end
		table.insert(out, string.format("%-10s MOVE %s 5 studs/s for 3 s, Idle playing: the head was at most %.3f stud from where a rigid rig would have it", tn, mode, worst))
		c:PivotTo(start)
		task.wait(0.3)
	end
	idle:Stop(0)
	-- COSTUME hat on a fresh clone
	local costume = (src:FindFirstChild(tn .. "CostumeHat") :: Accessory):Clone()
	local c2 = (src:FindFirstChild(tn) :: Model):Clone()
	c2.Name = tn .. "_Costume"
	c2.Parent = stage
	c2:PivotTo(CFrame.new(60, 150 + c2:GetPivot().Y, 0))
	task.wait(0.3)
	for _, d in c2:GetChildren() do
		if d:IsA("Accessory") then
			d:Destroy()
		end
	end
	local handle = costume:FindFirstChild("Handle") :: BasePart
	local rcn = handle:FindFirstChildOfClass("RigidConstraint") :: RigidConstraint
	local head2 = c2:FindFirstChild("Head") :: BasePart
	rcn.Attachment1 = head2:FindFirstChild("HatAttachment") :: Attachment
	handle.CFrame = head2.CFrame * (costume:GetAttribute("HeadOffset") :: CFrame)
	costume.Parent = c2
	task.wait(0.4)
	local att = handle:FindFirstChild("HatAttachment") :: Attachment
	local drift0 = (att.WorldPosition - head2.HatAttachment.WorldPosition).Magnitude
	local animator2 = c2:FindFirstChildWhichIsA("Animator", true) :: Animator
	local wave2 = load(animator2, TRACKS.Wave)
	wave2.Looped = false
	local rel0 = head2.CFrame:ToObjectSpace(handle.CFrame)
	wave2:Play(0)
	task.wait(0.1)
	local worstC = 0
	t0 = os.clock()
	while os.clock() - t0 < math.min(wave2.Length, 2.5) do
		RunService.Heartbeat:Wait()
		worstC = math.max(worstC, (head2.CFrame:ToObjectSpace(handle.CFrame).Position - rel0.Position).Magnitude)
	end
	table.insert(out, string.format("%-10s COSTUME %s on a clone: attachment drift %.4f at once, the Handle moved at most %.4f stud in the head's space over a Wave; Handle CanCollide %s CanQuery %s Massless %s", tn, costume.Name, drift0, worstC, tostring(handle.CanCollide), tostring(handle.CanQuery), tostring(handle.Massless)))
	wave2:Stop(0)
	c2:Destroy()
end
return table.concat(out, "\n")
