assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-48-proof-c2-signs.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, READ ONLY)
-- Game Master decision 12 / F Test 4 c: how much of the 844 x 390 arrival frame (camera = SpawnCameraMark, vertical FOV 70) each price sign (slots 2-5, all six patches)
-- covers, two ways: RECT = the screen-space bounding rectangle of the near-clipped projected box (conservative: what stage A reported as 10.7%), FILL = the true
-- silhouette by 211 x 98 pixel-centre rays against the oriented box. Also: the sign faces the ArrivalPoint (dot), its distance to its PromptAnchor, and its stakes.
local map = workspace.Map
local W, H = 844, 390
local tanHalf = math.tan(math.rad(35))
local NX, NY = 211, 98
local function boxHit(o: Vector3, d: Vector3, cf: CFrame, size: Vector3): boolean
	local lo, ld = cf:PointToObjectSpace(o), cf:VectorToObjectSpace(d)
	local h = size / 2
	local t0, t1 = 0, math.huge
	for _, ax in { "X", "Y", "Z" } do
		local p, v, e = (lo :: any)[ax], (ld :: any)[ax], (h :: any)[ax]
		if math.abs(v) < 1e-9 then
			if math.abs(p) > e then
				return false
			end
		else
			local a, b = (-e - p) / v, (e - p) / v
			if a > b then
				a, b = b, a
			end
			t0, t1 = math.max(t0, a), math.min(t1, b)
			if t0 > t1 then
				return false
			end
		end
	end
	return true
end
local function rectCoverage(cam: CFrame, cf: CFrame, size: Vector3): number
	local pts = {}
	local h = size / 2
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(pts, cam:PointToObjectSpace(cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))))
			end
		end
	end
	local NEAR = 0.05
	local xs, ys = {}, {}
	local function add(v: Vector3)
		local d = -v.Z
		table.insert(xs, (v.X / d) / (tanHalf * W / H))
		table.insert(ys, (v.Y / d) / tanHalf)
	end
	-- near-clip the 12 edges
	local edges = { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
	for i, p in pts do
		if -p.Z >= NEAR then
			add(p)
		end
	end
	for _, e in edges do
		local a, b = pts[e[1]], pts[e[2]]
		local ina, inb = -a.Z >= NEAR, -b.Z >= NEAR
		if ina ~= inb then
			local t = (-NEAR - a.Z) / (b.Z - a.Z)
			add(a:Lerp(b, t))
		end
	end
	if #xs == 0 then
		return 0
	end
	local x0, x1 = math.max(math.min(table.unpack(xs)), -1), math.min(math.max(table.unpack(xs)), 1)
	local y0, y1 = math.max(math.min(table.unpack(ys)), -1), math.min(math.max(table.unpack(ys)), 1)
	if x1 <= x0 or y1 <= y0 then
		return 0
	end
	return (x1 - x0) * (y1 - y0) / 4
end
local function fillCoverage(cam: CFrame, cf: CFrame, size: Vector3): number
	local n = 0
	for j = 0, NY - 1 do
		local ny = 1 - (j + 0.5) / NY * 2
		for i = 0, NX - 1 do
			local nx = -1 + (i + 0.5) / NX * 2
			local dir = cam:VectorToWorldSpace(Vector3.new(nx * tanHalf * W / H, ny * tanHalf, -1))
			if boxHit(cam.Position, dir, cf, size) then
				n += 1
			end
		end
	end
	return n / (NX * NY)
end
local out, worstRect, worstFill, allOK = {}, 0, 0, true
for n = 1, 6 do
	local patch = map.Patches["Patch" .. n]
	local gate = patch.Gate
	local cam = gate.SpawnCameraMark.CFrame
	local arrival = gate.ArrivalPoint.Position
	local row = {}
	for k = 2, 5 do
		local slot = patch["Slot" .. k]
		local sign, stakes, anchor = slot.PriceSign, slot.PriceSignStakes, slot.PromptAnchor
		local toArrival = Vector3.new(arrival.X - sign.Position.X, 0, arrival.Z - sign.Position.Z).Unit
		local dot = sign.CFrame.LookVector:Dot(toArrival)
		local rect, fill = rectCoverage(cam, sign.CFrame, sign.Size), fillCoverage(cam, sign.CFrame, sign.Size)
		local srect = rectCoverage(cam, stakes.CFrame, stakes.Size)
		local dist = (Vector3.new(sign.Position.X, 0, sign.Position.Z) - Vector3.new(anchor.Position.X, 0, anchor.Position.Z)).Magnitude
		worstRect, worstFill = math.max(worstRect, rect, srect), math.max(worstFill, fill)
		local ok = rect <= 0.03 and dot >= 0.7 and dist >= 3
		allOK = allOK and ok
		table.insert(row, string.format("slot%d rect %.2f%% fill %.2f%% (stakes rect %.2f%%) dot %.2f anchor %.1f%s", k, rect * 100, fill * 100, srect * 100, dot, dist, if ok then "" else " FAIL"))
	end
	table.insert(out, string.format("Patch%d: %s", n, table.concat(row, " | ")))
end
table.insert(out, string.format("RESULT: worst rect %.2f%%, worst fill %.2f%% (limit 3%% by the conservative measure) -> %s", worstRect * 100, worstFill * 100, if allOK then "PASS" else "FAIL"))
return table.concat(out, "\n")
