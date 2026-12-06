assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-77-track-walk.luau (world-builder, giant-pumpkin v2, the layout pass, report 197: the blocked path of the published 4.1.2; Edit via execute_luau; READ ONLY on the world: with WRITE (the default) and KITE "fix" it writes
-- ServerStorage.LayoutProof.TrackCrossings and .RanAtTracks and nothing else, which d5-90's LAYOUT GATE line reads (report 197b, GM decision 41: TrackCrossings must be 0); LayoutProof is made when it is missing)
-- The proof the layout gate did not have. d5-76 plans the 19 named routes with the planner and walks what it plans; a painted track is not a route, so a dirt track that runs into a fence passed every gate
-- (Aiden, 2026-10-21: "Only 1 spot had a pathway blocked": the Kite track's second leg ran through the Glasshouse Garden's two north-east fences). This file walks the CENTRE LINE of each painted Ground track:
--   crossings   every collidable part a ray along the centre line enters at body height (0.5 .. 4.5 above the ground: the fences' rails and posts, the hedges, the walls); a crossing is UNEXPECTED unless the
--               part is in KNOWN (the closed lane gate, which stands on purpose, and the buildings the farm yard's east-west apron runs under, which d3-12 painted that way and which no one is led through)
--   width       the clear width to the nearest collidable part on both sides, every 4 studs (rays at 1.25 and 2.25, 15 studs at most): the plan's minimum for a main route is 8
--   paint       the Terrain's top material at the same points: how many read Ground (the track as painted; the walk above is of the declared line, so a track that is not painted yet reads low)
-- Expected on the published 4.1.2 with KITE = "published": 2 unexpected crossings (FenceRun_FrontRight at about (164.8, 58.2), FenceRun_East at about (177.3, 68.7)); with KITE = "fix" before the piece is built: 0
-- crossings, width 8.0, paint low; after D5Terrain.clear("KiteTrack") and build("KiteTrack") with the new d5-12: 0 crossings, width 8.0, paint all of its samples. A track that runs into a part shows here first.
-- The tracks are d5-12-terrain.luau's (KITE_PATH, PULL_PATH, FARM_LANE_PATH: tools/layout-offline/trackcheck.mjs asserts that the numbers below equal them) and d3-12's (the farm yard's two tracks, the road).
local KITE = "fix" -- "fix": d5-12's KITE_PATH, the lane | "published": the straight second leg that 4.1.2 painted (the before; never written to the gate)
local WRITE = true -- true: write LayoutProof.TrackCrossings and RanAtTracks (only with KITE "fix"); false: read only

local MAP = workspace:WaitForChild("Map")
local TERRAIN = workspace.Terrain
local V3 = Vector3.new

local KITE_PATH = { { 100, 0 }, { 155, 50 }, { 160, 54 }, { 182, 54 }, { 274, 150 } }
local KITE_PUBLISHED = { { 100, 0 }, { 155, 50 }, { 274, 150 } }
local PULL_PATH = { { 73, -48 }, { 73, -122 } }
local FARM_LANE_PATH = { { -69, -48 }, { -69, -142 } }
local FARM_NS = { { -65, -142 }, { -65, -176 } }
local FARM_EW = { { -80, -170 }, { -36, -170 } }
local ROAD = { { -60, 15 }, { -200, 15 }, { -240, 22 }, { -280, 34 }, { -320, 40 }, { -344, 38 }, { -364, 42 } } -- from the arch to the lane gate
local TRACKS: { { any } } = {
	{ if KITE == "fix" then "KiteTrack (the lane)" else "KiteTrack (as 4.1.2 painted it)", if KITE == "fix" then KITE_PATH else KITE_PUBLISHED },
	{ "PullTrack", PULL_PATH },
	{ "FarmLane", FARM_LANE_PATH },
	{ "farm yard track, north-south (d3-12)", FARM_NS },
	{ "farm yard track, east-west (d3-12)", FARM_EW },
	{ "the road, arch to the lane gate (d3-12)", ROAD },
}
-- parts a track may meet on purpose (the full names, Workspace.Map.<path> with dots): the closed lane gate at the road's end (way out X18 of the layout plan, closed on purpose) and the two buildings the
-- yard's east-west apron runs under (it is dirt between the barn and the farmhouse, not a way through: v586's recipe, the same since Drop 3)
local KNOWN: { string } = {
	"Boundary.LaneGate", "Boundary.BoundaryHedge_LaneGate",
	"Countryside.Near.Farmstead.Barn", "Countryside.Near.Farmstead.Farmhouse",
}
local function known(name: string): boolean
	for _, k in KNOWN do
		if name == k or string.sub(name, 1, #k + 1) == k .. "." then
			return true
		end
	end
	return false
end

local body = RaycastParams.new()
body.FilterType = Enum.RaycastFilterType.Exclude
local skip: { Instance } = {}
local hub = MAP:FindFirstChild("Hub")
local people = if hub then hub:FindFirstChild("People") else nil
if people then
	table.insert(skip, people)
end
body.FilterDescendantsInstances = skip
body.RespectCanCollide = true
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { TERRAIN }
ground.IgnoreWater = true
local HEIGHTS = { 0.5, 1.25, 1.75, 2.25, 2.75, 4.5 }
local function short(inst: Instance): string
	return (string.gsub(inst:GetFullName(), "^Workspace%.Map%.", ""))
end

-- the parts one leg's centre line enters: { name, distance along the leg of the first ray that meets it, the point }
local function crossingsOf(ax: number, az: number, bx: number, bz: number): { { any } }
	local dx, dz = bx - ax, bz - az
	local len = math.sqrt(dx * dx + dz * dz)
	local ux, uz = dx / len, dz / len
	local first: { [string]: any } = {}
	local order: { string } = {}
	for _, h in HEIGHTS do
		local d = 0.0
		local guard = 0
		while d < len and guard < 80 do
			guard += 1
			local r = workspace:Raycast(V3(ax + ux * d, h, az + uz * d), V3(ux, 0, uz) * (len - d), body)
			if not r then
				break
			end
			local dist = math.sqrt((r.Position.X - ax) ^ 2 + (r.Position.Z - az) ^ 2)
			if not r.Instance:IsA("Terrain") then
				local key = short(r.Instance)
				local seen = first[key]
				if not seen then
					first[key] = { key, dist, r.Position }
					table.insert(order, key)
				elseif dist < seen[2] then
					seen[2], seen[3] = dist, r.Position
				end
			end
			d = dist + 0.6
		end
	end
	local out: { { any } } = {}
	for _, k in order do
		table.insert(out, first[k])
	end
	return out
end
-- the clear width across the centre line at a point whose leg runs along (ux, uz): the nearest part on each side at the two rail heights
local function widthAt(x: number, z: number, ux: number, uz: number): number
	local total = 0
	for _, side in { 1, -1 } do
		local best = 15.0
		for _, h in { 1.25, 2.25 } do
			local r = workspace:Raycast(V3(x, h, z), V3(-uz * side, 0, ux * side) * 15, body)
			if r and not r.Instance:IsA("Terrain") then
				best = math.min(best, math.sqrt((r.Position.X - x) ^ 2 + (r.Position.Z - z) ^ 2))
			end
		end
		total += best
	end
	return total
end
local function paintAt(x: number, z: number): string
	local r = workspace:Raycast(V3(x, 40, z), V3(0, -80, 0), ground)
	return if r then r.Material.Name else "none"
end

local out: { string } = { "d5-77 track walk (read only): the centre line of every painted Ground track, rays at body height" }
local unexpected = 0
for _, t in TRACKS do
	local name, poly = t[1] :: string, t[2] :: { { number } }
	local length, samples, onGround = 0.0, 0, 0
	local minW, minAt = 1e9, V3(0, 0, 0)
	local crossings: { string } = {}
	local expectedNotes: { string } = {}
	for i = 1, #poly - 1 do
		local a, b = poly[i], poly[i + 1]
		local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local ux, uz = (b[1] - a[1]) / len, (b[2] - a[2]) / len
		for _, c in crossingsOf(a[1], a[2], b[1], b[2]) do
			local p = c[3] :: Vector3
			local line = string.format("%s at (%.1f, %.1f), %.1f studs along the leg from (%d, %d)", c[1], p.X, p.Z, c[2], a[1], a[2])
			if known(c[1]) then
				table.insert(expectedNotes, "known, left as it is: " .. line)
			else
				table.insert(crossings, line)
			end
		end
		local d = 0.0
		while d <= len + 1e-6 do
			local x, z = a[1] + ux * d, a[2] + uz * d
			samples += 1
			if paintAt(x, z) == "Ground" then
				onGround += 1
			end
			local w = widthAt(x, z, ux, uz)
			if w < minW then
				minW, minAt = w, V3(x, 0, z)
			end
			d += 4
		end
		length += len
	end
	unexpected += #crossings
	local flags: { string } = {}
	if #crossings > 0 then
		table.insert(flags, "BLOCKED")
	end
	if minW < 8 - 1e-6 then
		table.insert(flags, "NARROW")
	end
	table.insert(out, string.format("%s: %.0f studs, %d unexpected crossing(s), clear width min %.2f at (%.1f, %.1f), paint: %d of %d samples read Ground%s", name, length, #crossings, minW, minAt.X, minAt.Z, onGround, samples, if #flags > 0 then "  <== " .. table.concat(flags, " ") else ""))
	for _, l in crossings do
		table.insert(out, "    CROSSES " .. l)
	end
	for _, l in expectedNotes do
		table.insert(out, "    " .. l)
	end
end
table.insert(out, string.format("TrackCrossings (unexpected) = %d", unexpected))
if WRITE and KITE == "fix" then
	local SS = game:GetService("ServerStorage")
	local proof = SS:FindFirstChild("LayoutProof")
	if not proof then
		proof = Instance.new("Folder")
		proof.Name = "LayoutProof"
		proof.Parent = SS
	end
	local target: Instance = proof :: Instance
	target:SetAttribute("TrackCrossings", unexpected)
	target:SetAttribute("RanAtTracks", os.date("%Y-%m-%d %H:%M:%S"))
	table.insert(out, string.format("LayoutProof.TrackCrossings = %d, RanAtTracks %s (written)", unexpected, tostring(target:GetAttribute("RanAtTracks"))))
end
return table.concat(out, "\n")
