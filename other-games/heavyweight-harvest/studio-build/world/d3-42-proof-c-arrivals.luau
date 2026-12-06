assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-42-proof-c-arrivals.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- F Test 4 c, all six arrivals, projected into 844 x 390 with the camera at SpawnCameraMark (vertical FOV 70, the game's frame):
--   plot 1's soil centre at x 0.30-0.47 (Patches 1-3) or 0.53-0.70 (4-6) and y 0.40-0.62; rays from the mark to the soil centre, the PromptAnchor and the HostMark clear;
--   the gate opening's centre in frame; no gate post within 8 studs of the camera. Rays cast against everything that answers queries (CanQuery) except the target's own parts.
local map = workspace.Map
local W, H = 844, 390
local tanHalf = math.tan(math.rad(35))
local out, allOK = {}, true
local function project(cf: CFrame, p: Vector3): (number?, number?, number)
	local v = cf:PointToObjectSpace(p)
	if v.Z >= 0 then
		return nil, nil, v.Z
	end
	local nx = (v.X / -v.Z) / (tanHalf * W / H)
	local ny = (v.Y / -v.Z) / tanHalf
	return 0.5 + 0.5 * nx, 0.5 - 0.5 * ny, -v.Z
end
local function clear(from: Vector3, to: Vector3, ignore: { Instance }): (boolean, string)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local dir = to - from
	local hit = workspace:Raycast(from, dir.Unit * math.max(dir.Magnitude - 0.05, 0), params)
	if hit then
		return false, hit.Instance:GetFullName():gsub("^Workspace%.", "")
	end
	return true, "-"
end
for n = 1, 6 do
	local patch = map.Patches["Patch" .. n]
	local gate = patch.Gate
	local mark = gate.SpawnCameraMark
	local cf = mark.CFrame
	local soil = patch.Slot1.Soil
	local anchor = patch.Slot1.PromptAnchor
	local host = gate.HostMark
	local north = n <= 3
	local lo, hi = if north then 0.30 else 0.53, if north then 0.47 else 0.70
	local sx, sy, sd = project(cf, soil.Position)
	local tx, ty = project(cf, Vector3.new(soil.Position.X, soil.Position.Y + soil.Size.Y / 2, soil.Position.Z))
	local posts = gate.GatePosts
	-- the opening's centre: midway between the posts (the union's centre), 7.5 up, on the gate plane
	local centre = Vector3.new(posts.Position.X, 7.5, posts.Position.Z)
	local gx, gy = project(cf, centre)
	local ok1 = sx ~= nil and sx >= lo and sx <= hi and sy >= 0.40 and sy <= 0.62
	local c1, h1 = clear(mark.Position, soil.Position + Vector3.new(0, soil.Size.Y / 2 + 0.05, 0), { soil, gate })
	local c2, h2 = clear(mark.Position, anchor.Position, { anchor, gate })
	-- the HostMark ray at three heights: the mark itself (feet), mid body, head
	local c3, h3 = true, "-"
	for _, dy in { 0.05, 1, 5 } do
		local c, h = clear(mark.Position, host.Position + Vector3.new(0, dy, 0), { host, gate })
		if not c then
			c3, h3 = false, h
		end
	end
	local inFrame = gx ~= nil and gx >= 0 and gx <= 1 and gy >= 0 and gy <= 1
	-- posts: two posts 1 x 16 x 1 at +-6.5 across the gate; the union's centre is the gate centre
	local across = if math.abs(posts.CFrame.RightVector.X) > 0.5 then Vector3.new(posts.CFrame.RightVector.X, 0, 0) else Vector3.new(0, 0, posts.CFrame.RightVector.Z)
	if posts.Size.X < posts.Size.Z then
		across = if math.abs(posts.CFrame.LookVector.X) > 0.5 then Vector3.new(posts.CFrame.LookVector.X, 0, 0) else Vector3.new(0, 0, posts.CFrame.LookVector.Z)
	end
	local pA, pB = posts.Position + across * 6.5, posts.Position - across * 6.5
	local dA = (Vector3.new(pA.X, mark.Position.Y, pA.Z) - mark.Position).Magnitude
	local dB = (Vector3.new(pB.X, mark.Position.Y, pB.Z) - mark.Position).Magnitude
	local postMin = math.min((Vector3.new(pA.X, 8, pA.Z) - mark.Position).Magnitude, (Vector3.new(pB.X, 8, pB.Z) - mark.Position).Magnitude)
	local ok = ok1 and c1 and c2 and c3 and inFrame and postMin >= 8
	allOK = allOK and ok
	table.insert(out, string.format("Patch%d (%s row): soil centre screen (%.3f, %.3f) needs x %.2f-%.2f y 0.40-0.62 [top face (%.3f, %.3f)] %s | rays soil %s (%s) anchor %s (%s) host %s (%s) | opening centre screen (%.3f, %.3f) in frame %s | nearest post %.1f studs | camera %s, plot 1 depth %.1f -> %s", n, if north then "north" else "south", sx or -1, sy or -1, lo, hi, tx or -1, ty or -1, if ok1 then "ok" else "OUT", tostring(c1), h1, tostring(c2), h2, tostring(c3), h3, gx or -1, gy or -1, tostring(inFrame), postMin, tostring(mark.Position), sd, if ok then "PASS" else "FAIL"))
end
table.insert(out, "RESULT: " .. (if allOK then "PASS (6 of 6)" else "FAIL"))
return table.concat(out, "\n")
