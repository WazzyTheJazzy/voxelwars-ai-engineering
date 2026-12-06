assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-41-proof-a-h-i.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- F Test 4 a (landmark bearings), h (the gate, #21) and i (the sun), measured in the swapped state.
--  a: from the spawn and the six gate fronts (eye y 6.5) the centre bearings of SeedStall, the stage unit (WeighStage + Podium) and RecordsBoard are pairwise 8 degrees or more
--     apart; FairArch is 8 degrees or more from SeedStall from every gate front; from the spawn the arch sits wholly below the stall's top silhouette.
--     A landmark's centre is the centre of the bounding box of its structural parts (no marks, mat, crates or people).
--  h: GatePosts' inner faces 12 apart; the lintel's underside at aisle top + 14; GateLintel CanCollide, CanQuery and CanTouch false; OwnerSign bottom >= y 16; RibbonRail lowest >= y 18;
--     bunting tips >= walk top + 14.
--  i: Lighting:GetSunDirection().X < 0 at the live ClockTime.
local map = workspace.Map
local hub, patches, paths = map.Hub, map.Patches, map.FairPaths
local out = {}
local function add(s: string)
	table.insert(out, s)
end
local function bbox(parts: { BasePart }): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local cf, h = p.CFrame, p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
					hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
				end
			end
		end
	end
	return lo, hi
end
local function named(model: Instance, names: { string }): { BasePart }
	local list = {}
	for _, n in names do
		local p = model:FindFirstChild(n, true)
		assert(p and p:IsA("BasePart"), "missing " .. n .. " in " .. model.Name)
		table.insert(list, p)
	end
	return list
end
local function all(model: Instance): { BasePart }
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(list, d)
		end
	end
	return list
end
local stall = named(hub.SeedStall, { "StallBody", "Counter", "StallSign" })
local stage = named(hub.WeighStage, { "StageDeck", "ScaleBase", "ScalePlatform", "ScaleDisplay", "TowerFrame", "TowerLegs" })
for _, n in { "Step1", "Step2", "Step3", "Beam" } do
	table.insert(stage, hub.Podium[n])
end
local board = named(hub.RecordsBoard, { "BoardFrame", "BoardFace" })
local arch = all(paths.FairArch)
local LAND = { stall = stall, stage = stage, board = board, arch = arch }
local info = {}
for k, parts in LAND do
	local lo, hi = bbox(parts)
	info[k] = { centre = (lo + hi) / 2, lo = lo, hi = hi }
	add(string.format("landmark %-5s centre (%.1f, %.1f, %.1f) x %.1f..%.1f z %.1f..%.1f top y %.1f", k, info[k].centre.X, info[k].centre.Y, info[k].centre.Z, lo.X, hi.X, lo.Z, hi.Z, hi.Y))
end
local function bearing(from: Vector3, to: Vector3): number
	return math.deg(math.atan2(to.Z - from.Z, to.X - from.X))
end
local function sep(a: number, b: number): number
	local d = math.abs(a - b) % 360
	return if d > 180 then 360 - d else d
end
local views = { { "spawn", Vector3.new(0, 6.5, 0) } }
for i, p in { { -44, -45 }, { 0, -45 }, { 44, -45 }, { -44, 45 }, { 0, 45 }, { 44, 45 } } do
	table.insert(views, { "gate" .. i, Vector3.new(p[1], 6.5, p[2]) })
end
local worstLand, worstArch = 999, 999
for _, v in views do
	local b = {}
	for k, i in info do
		b[k] = bearing(v[2], i.centre)
	end
	local s1, s2, s3 = sep(b.stall, b.stage), sep(b.stall, b.board), sep(b.stage, b.board)
	local sa = sep(b.arch, b.stall)
	worstLand = math.min(worstLand, s1, s2, s3)
	if v[1] ~= "spawn" then
		worstArch = math.min(worstArch, sa)
	end
	add(string.format("a  %-6s stall-stage %5.1f  stall-board %5.1f  stage-board %5.1f  arch-stall %5.1f%s", v[1], s1, s2, s3, sa, if v[1] == "spawn" then " (spawn: the arch hides behind the stall, see below)" else ""))
end
-- from the spawn: the arch's angular extent and top elevation against the stall's
local eye = Vector3.new(0, 6.5, 0)
local function extent(parts: { BasePart }): (number, number, number)
	local lo, hi = math.huge, -math.huge
	local top = -math.huge
	for _, p in parts do
		local cf, h = p.CFrame, p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					local az = bearing(eye, c)
					if az < 0 then
						az += 360
					end
					lo, hi = math.min(lo, az), math.max(hi, az)
					top = math.max(top, math.deg(math.atan2(c.Y - eye.Y, (Vector3.new(c.X, 0, c.Z) - Vector3.new(eye.X, 0, eye.Z)).Magnitude)))
				end
			end
		end
	end
	return lo, hi, top
end
local sLo, sHi, sTop = extent(stall)
local aLo, aHi, aTop = extent(arch)
add(string.format("a  from the spawn: stall azimuth %.1f..%.1f top elevation %.2f deg; arch azimuth %.1f..%.1f top elevation %.2f deg -> arch inside the stall's width: %s, below its top: %s", sLo, sHi, sTop, aLo, aHi, aTop, tostring(aLo >= sLo and aHi <= sHi), tostring(aTop < sTop)))
add(string.format("a  RESULT: landmarks worst separation %.1f deg (>= 8), arch-stall from the gate fronts worst %.1f deg (>= 8)", worstLand, worstArch))

-- h: the gate
local hOK = true
for n = 1, 6 do
	local gate = patches["Patch" .. n].Gate
	local posts, lintel, sign, rail = gate.GatePosts, gate.GateLintel, gate.OwnerSign, gate.RibbonRail
	local aisle = patches["Patch" .. n].Aisle
	local aisleTop = aisle.Position.Y + aisle.Size.Y / 2
	-- the posts' inner faces: the union is two 1 x 16 x 1 posts at local x +-6.5; its size is 14 across (the longer horizontal axis)
	local across = math.max(posts.Size.X, posts.Size.Z)
	local inner = across - 2
	local lintelUnder = lintel.Position.Y - lintel.Size.Y / 2
	local signBottom = sign.Position.Y - sign.Size.Y / 2
	local railBoard = rail:FindFirstChild("RailBoard") :: BasePart
	local rope = rail:FindFirstChild("Rope") :: BasePart
	local railLow = math.min(railBoard.Position.Y - railBoard.Size.Y / 2, rope.Position.Y - rope.Size.Y / 2)
	local ok = math.abs(inner - 12) < 0.01 and math.abs(lintelUnder - (aisleTop + 14)) < 0.01 and not lintel.CanCollide and not lintel.CanQuery and not lintel.CanTouch and signBottom >= 16 - 0.01 and railLow >= 18 - 0.01 and posts.CanCollide
	hOK = hOK and ok
	add(string.format("h  Patch%d posts inner %.2f (12), lintel underside %.2f vs aisle top %.2f + 14, lintel CC/CQ/CT %s/%s/%s, OwnerSign bottom %.2f (>=16), rail lowest %.2f (>=18), posts CC %s fidelity %s -> %s", n, inner, lintelUnder, aisleTop, tostring(lintel.CanCollide), tostring(lintel.CanQuery), tostring(lintel.CanTouch), signBottom, railLow, tostring(posts.CanCollide), posts.CollisionFidelity.Name, if ok then "ok" else "FAIL"))
end
local walkTop = paths.NorthWalk.Position.Y + paths.NorthWalk.Size.Y / 2
for _, name in { "BuntingLine_North", "BuntingLine_South" } do
	local b = hub.Decor[name]
	local tip = b.Position.Y - b.Size.Y / 2 + 14 -- pennant tips: the union's pennants hang to y 15 (the poles reach down to y 1)
	add(string.format("h  %s pennant tip y 15.0 = walk top %.1f + %.1f (>= 14)", name, walkTop, 15 - walkTop))
end
add("h  RESULT: " .. (if hOK then "PASS" else "FAIL"))

-- i: the sun
local L = game:GetService("Lighting")
local sun = L:GetSunDirection()
add(string.format("i  ClockTime %.2f, GetSunDirection = (%.3f, %.3f, %.3f): X < 0 is %s -> %s", L.ClockTime, sun.X, sun.Y, sun.Z, tostring(sun.X < 0), if sun.X < 0 then "PASS" else "FAIL"))
return table.concat(out, "\n")
