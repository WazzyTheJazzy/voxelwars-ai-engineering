assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-54-districts.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, swapped state; needs d3-20-lib, d3-21-lib2, d3-22-models)
-- B5 the four reserved districts: Workspace.Map.MorePatches.{Plot7, Plot8}, MarketLane, FestivalField, GlasshouseGarden. Each district folder holds Bounds (an invisible inert Part: the
-- build volume, y 0..60), Connection (an inert 2 x 0.2 x 2 Part whose LookVector points into the district) and Edge (the quiet edge: closed FarmGate, split-rail runs, corn ring,
-- low hedges, bales), plus the folder attributes District, Status "Reserved" and PartSlice 75, and a CameraPoint each (MorePatches shares one). No words, no dates, nothing half-built.
-- Fences are custom lengths of the SplitRailFence design (same boxes and colours, posts every 6.5 studs or closer) so they meet the Bounds edge and the gate exactly.
-- MODE "morepatches" | "market" | "festival" | "glasshouse".
local MODE = "morepatches"
local B = _G.D3B
local V = Vector3.new
local map = workspace.Map
assert(B and B.place and map:GetAttribute("Layout") == "Drop3", "load d3-20-lib, d3-22-models, d3-21-lib2 and apply the swap first")
local BOX = Enum.CollisionFidelity.Box
local t0 = os.clock()

local function district(parent: Instance, name: string, rect: { number }, connPos: Vector3, connDir: Vector3): (Folder, Folder)
	local f = B.folder(parent, name, true)
	assert(#f:GetChildren() == 0, name .. " already built")
	f:SetAttribute("District", name)
	f:SetAttribute("Status", "Reserved")
	f:SetAttribute("PartSlice", 75)
	local w, d = rect[3] - rect[1], rect[4] - rect[2]
	B.mark(f, "Bounds", V(w, 60, d), CFrame.new((rect[1] + rect[3]) / 2, 30, (rect[2] + rect[4]) / 2), {})
	B.mark(f, "Connection", V(2, 0.2, 2), CFrame.lookAt(connPos, connPos + connDir), {})
	return f, B.folder(f, "Edge", true)
end
-- a split-rail fence of any length along local +X (centred), 3 tall, posts at both ends and every <= 6.5 studs, two rails
local function fenceBoxes(L: number): { any }
	local n = math.max(1, math.ceil(L / 6.5))
	local pitch = (L - 1) / n
	local boxes = {}
	for i = 0, n do
		table.insert(boxes, { "#6e4527", -L / 2 + i * pitch, 0, -0.25, 1, 3, 0.5 })
	end
	table.insert(boxes, { "#936a41", -L / 2 + 0.5, 1, -0.25, L - 1, 0.5, 0.5 })
	table.insert(boxes, { "#a67c52", -L / 2 + 0.5, 2, -0.25, L - 1, 0.5, 0.5 })
	return boxes
end
local function frameOf(axis: string, fixed: number, lo: number, hi: number): CFrame
	local mid = (lo + hi) / 2
	return if axis == "x" then CFrame.new(mid, 0, fixed) else CFrame.new(fixed, 0, mid) * CFrame.Angles(0, math.rad(90), 0)
end
local function fence(parent: Instance, name: string, axis: string, fixed: number, lo: number, hi: number)
	return B.fuse(parent, name, frameOf(axis, fixed, lo, hi), fenceBoxes(hi - lo), { collision = BOX, cc = true, cq = true, ct = false })
end
local function gate(parent: Instance, pos: Vector3)
	return B.place("FarmGate", { parent = parent, name = "FarmGate", pos = pos, yaw = 0, all = { CanCollide = true, CanTouch = false } })
end
local function bale(parent: Instance, name: string, pos: Vector3, yaw: number)
	return B.place("HayBaleRound", { parent = parent, name = name, pos = pos, yaw = yaw, all = { CanCollide = false, CanTouch = false }, tags = { "SeasonalDecor" } })
end
local function baleGroup(parent: Instance, name: string, pos: Vector3, yaw: number)
	local boxes = {}
	for k = -1, 1 do
		for _, b in B.boxesOf("HayBaleRound", "Bale", 0, 0, k * 3.2) do
			table.insert(boxes, b)
		end
	end
	return B.fuse(parent, name, CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw), 0), boxes, { collision = BOX, cc = false, cq = true, ct = false, tags = { "SeasonalDecor" } })
end
local function cameraPoint(parent: Instance, zone: string, pos: Vector3, look: Vector3, fov: number)
	B.mark(parent, "CameraPoint", V(1, 1, 1), CFrame.lookAt(pos, look), { tags = { "CameraPoint" }, attrs = { ZoneName = zone, FieldOfView = fov, LookAt = look } })
end
local function cornRun(boxes: { any }, model: string, n: number, pitch: number, shift: number)
	-- n CornRow segments along local +X centred on `shift`
	for i = 0, n - 1 do
		for _, b in B.boxesOf(model, "Corn", shift + (i - (n - 1) / 2) * pitch, 0, 0) do
			table.insert(boxes, b)
		end
	end
end

if MODE == "morepatches" then
	local mp = B.folder(map, "MorePatches", true)
	assert(#mp:GetChildren() == 0, "already built")
	mp:SetAttribute("District", "MorePatches")
	mp:SetAttribute("Status", "Reserved")
	mp:SetAttribute("PartSlice", 75)
	for _, p in { { "Plot7", { -107, -98, -69, -48 }, -1 }, { "Plot8", { -107, 48, -69, 98 }, 1 } } do
		local sgn = p[3] -- -1: north plot (gate on its south side z = -48), +1: south plot (gate on z = 48)
		local gateZ = if sgn < 0 then -48.5 else 48.5
		local _, edge = district(mp, p[1], p[2], V(-88, 1.1, if sgn < 0 then -45 else 45), V(0, 0, sgn))
		gate(edge, V(-88, 0, gateZ))
		fence(edge, "FenceRun_FrontLeft", "x", gateZ, -107, -94)
		fence(edge, "FenceRun_FrontRight", "x", gateZ, -82, -69)
		bale(edge, "Bale", V(-100, 0, gateZ + 5 * sgn), 0)
	end
	cameraPoint(mp, "MorePatches", V(-150, 70, 0), V(-88, 5, 0), 90) -- y 70 (was 60): moved up in the B5 zone-5 fixes
	return string.format("MorePatches %d parts, %.2fs", B.parts(mp), os.clock() - t0)
end

if MODE == "market" then
	local f, edge = district(map, "MarketLane", { -190, -30, -124, 60 }, V(-124, 0.1, 15), V(-1, 0, 0))
	fence(edge, "FenceRun_NorthPlot", "x", 2, -190, -124)
	fence(edge, "FenceRun_SouthPlot", "x", 28, -190, -124)
	baleGroup(edge, "Bales_NorthPlot", V(-170, 0, -6), 0)
	baleGroup(edge, "Bales_SouthPlot", V(-170, 0, 34), 0)
	cameraPoint(f, "MarketLane", V(-110, 25, 90), V(-157, 2, 15), 70)
	return string.format("MarketLane %d parts, %.2fs", B.parts(f), os.clock() - t0)
end

if MODE == "festival" then
	local f, edge = district(map, "FestivalField", { 78, -186, 208, -58 }, V(90, 1.1, -58), V(0, 0, -1))
	gate(edge, V(90, 0, -58.5))
	-- the corn ring: west, north and east sides in full, the south side either side of the gate (one union with the gap in it); 5.5 tall, never collides
	local OPEN = { collision = BOX, cc = false, cq = false, ct = false, tags = { "SeasonalDecor" } }
	local function ring(name: string, frame: CFrame, runs: { { number } })
		local boxes = {}
		for _, r in runs do
			cornRun(boxes, "CornRow", r[1], 8, r[2])
		end
		return B.fuse(edge, name, frame, boxes, OPEN)
	end
	ring("CornRing_West", CFrame.new(80, 0, -122) * CFrame.Angles(0, math.rad(90), 0), { { 16, 0 } })
	ring("CornRing_North", CFrame.new(143, 0, -184.5), { { 16, 0 } })
	ring("CornRing_East", CFrame.new(206.5, 0, -122) * CFrame.Angles(0, math.rad(90), 0), { { 16, 0 } })
	ring("CornRing_South", CFrame.new(151.5, 0, -61), { { 14, 0 } })
	baleGroup(edge, "Bales", V(98, 0, -68), 0)
	cameraPoint(f, "FestivalField", V(60, 40, -20), V(143, 2, -122), 70)
	return string.format("FestivalField %d parts, %.2fs", B.parts(f), os.clock() - t0)
end

if MODE == "glasshouse" then
	local f, edge = district(map, "GlasshouseGarden", { 78, 58, 178, 150 }, V(90, 1.1, 58), V(0, 0, 1))
	gate(edge, V(90, 0, 58.5))
	fence(edge, "FenceRun_FrontLeft", "x", 58.5, 78, 84)
	fence(edge, "FenceRun_FrontRight", "x", 58.5, 96, 178)
	fence(edge, "FenceRun_East", "z", 177.5, 58, 150)
	fence(edge, "FenceRun_Back", "x", 149.5, 78, 178)
	local H = { collision = BOX, cc = false, cq = true, ct = false }
	B.run(edge, "Hedge_West", "Hedgerow", "Hedge", 5, 16, frameOf("z", 81, 62, 142), H)
	B.run(edge, "Hedge_InnerEast", "Hedgerow", "Hedge", 5, 16, frameOf("z", 174, 62, 142), H)
	cameraPoint(f, "GlasshouseGarden", V(60, 40, 25), V(128, 2, 104), 70)
	return string.format("GlasshouseGarden %d parts, %.2fs", B.parts(f), os.clock() - t0)
end
error("MODE must be morepatches, market, festival or glasshouse")
