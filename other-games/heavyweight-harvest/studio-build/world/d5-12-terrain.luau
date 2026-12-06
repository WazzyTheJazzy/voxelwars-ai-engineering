assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-12-terrain.luau (world-builder, giant-pumpkin v2 drop 5 "The fair's games", step 0 DRAFT: repo only, never run in Studio; Edit via execute_luau)
-- The Terrain of architecture-v2-drop5 World Layout and of the layout plan (reports/v2/192), in the d3-12 recipe's own rules (world/d3-12-terrain.luau header, Game Master decision 10): eight pieces and nothing else.
--   KiteTrack  STAGE A  Ground, 8 wide, (100, 0) > (155, 50) > (160, 54) > (182, 54) > (274, 150): from the East stubble gate through the field and out of its south gap, along the lane between the stubble's south fence
--              and the Glasshouse Garden's front fence (painted 6 wide there: one voxel row, which reads as the lane's 8), then across the meadow to the Windmill hill's west foot, ~236 studs, flat. Report 197 (Aiden, 2026-10-21, "Only 1 spot had a pathway
--              blocked"): the first draft ran straight from the gap (155, 50) to (274, 150), through the garden's two north-east fences (see KITE_PATH below); the lane is the way a player can actually walk
--   PullTrack  STAGE A  Ground, 8 wide, (73, -48) > (73, -122): from the North Walk's east end to the tractor field's south fence gap (x 68..78), 74 studs
--   FarmLane   STAGE A  (layout plan) Ground, 8 wide, (-69, -48) > (-69, -142): the farm lane from the North Walk's edge to the yard's south gap, joining the farm track, 94 studs, axis-aligned (report 194c)
--   FieldEdgeTidy STAGE A (layout plan) LeafyGrass over the Mud pumpkin field's strip x 72..188, z -216..-200: the striped Middle field that pokes inside the north boundary run (cells 4 studs, 16 deep; the row z -216..-212 is the run's band, report 194c)
--   RoadGaps   STAGE A  (report 197b, GM decision 41) Ground, 12 wide like the road: two stretches of d3-12's road that never took their paint (a turned FillBlock whose top face rounds above the voxel centres), (-200, 15)
--              > (-240, 22) just west of the arch and (-344, 38) > (-362, 41) at the lane's end before the closed gate, as short legs on the road's own line whose lookAt vectors paint (see ROAD_GAPS below)
--   GuessSpur  STAGE B  (layout plan) Ground, 8 wide, (94, -82) > (110, -82): the spur east of the Field path to the Guess stand's anchor
--   NestPath   STAGE B  (layout plan) Ground, 8 wide, (-69, -98) > (-5, -137): from the farm lane to the duck pond's south bank; its region overlaps FarmLane's, so every record also keeps a hash of the
--              CHANGED CELLS only (CellsHash0 and CellsHash1): a later piece that changes other cells of a shared region leaves an earlier piece's state readable
--   MillPond   STAGE B  the pond's water, x 96..168, z 68..136 (72 x 68), surface y 0, 4 deep (one water cell layer, bed at y -4), and a two-cell (8 stud) Sand bank round it,
--              x 88..176, z 60..144. The blueprint says x 98..170; 98 and 170 are cell centres (cells are 4 studs, boundaries at multiples of 4), where the FillBlock "cells whose
--              centres lie inside" rule meets a tie, so both edges are snapped the same way, ties down: 98 > 96 and 170 > 168 (the 72-stud width is kept, the pond sits 2 studs
--              west of the blueprint's rectangle). Dock x 90..96 then ends exactly where the water begins; the bank's east edge 176 stays inside the fence at x 177.5.
-- WHAT EACH MODE DOES
--   MODE "status"    per piece: absent | applied | bad, the record (hashes before and after, changed cells), the cell count; reads only.
--   MODE "build"     NAME = a piece or "all" (all = the eight pieces, stage A first). For each piece that is absent: READ AND RECORD the old region first (Terrain:ReadVoxels, four 4-stud
--                    layers y -12..4, the whole bounding box of the piece), hash it (Hash0), do the fills, wait 1 s (rule 5: a raycast right after an edit can read the old terrain), read the
--                    region again (Hash1), keep ONLY the cells that changed, as run-length text, in ServerStorage.Drop5Stage.TerrainOld.<piece> (a StringValue; no tag), with Hash0, Hash1,
--                    Region and Cells as attributes. A piece that is already applied is left alone; one that is bad is an error before anything changes.
--   MODE "clear"     NAME as above (all: newest first). Reads the region now, writes the recorded old cells back into that array (Terrain:WriteVoxels), waits 1 s, hashes again and asserts the CHANGED
--                    cells equal CellsHash0 and the whole region equals Hash0 (the cell-sample hash of the old region: every cell's material and occupancy; a region another applied piece shares is
--                    excused from the second), then removes the record. A piece with no record is an error, never a guess.
--   MODE "selftest"  NAME = one piece (default MillPond): build, clear, assert the hash equals the one before. Proves WriteVoxels works at this security level and that clear restores
--                    exactly; the world is as it was afterwards. (Terrain:WriteVoxels is NOT used anywhere else in this repo: unproven here until this has run once.)
--   If WriteVoxels is refused or the hash differs, the fallback is exact because the terrain is the d3-12 recipe and nothing else: Terrain:Clear(), `_G.D3Terrain.build()` (d3-12) and
--   `build` of the pieces that were applied.
-- Rules measured in Studio on 2026-10-14 and kept (d3-12 header): a FillBlock makes its surface 2 studs ABOVE its top, so every surface S is filled with top = S - 2; WATER is the
-- exception (surface = top); it fills the cells whose centres lie inside; it never lowers an occupancy, so a cell that must go down is carved with Air first; Ground over a LeafyGrass or
-- Sand top cell (both 0.5) is Ground (an equal occupancy replaces the material).
-- Cache: running this file leaves _G.D5Terrain = { names, pieces, state(name), build(name), clear(name), selftest(name), status() }; d5-90-install.luau calls it for its terrain rows.
local MODE = "status" -- "status" | "build" | "clear" | "selftest"
local NAME = "all" -- "KiteTrack" | "PullTrack" | "MillPond" | "all"

local T = workspace.Terrain
local SS = game:GetService("ServerStorage")
local M = Enum.Material
local V3 = Vector3.new

local Y0, Y1 = -12, 4 -- recorded layers: the cells y -12..-8, -8..-4, -4..0 and 0..4 (the base is LeafyGrass to y -20; nothing here goes below -8)

local function f4(v: number): number
	return math.floor(v / 4 + 1e-9) * 4
end
local function c4(v: number): number
	return math.ceil(v / 4 - 1e-9) * 4
end

-- one axis-aligned slab with its surface at `surf` and `thick` studs of material under the top cell (d3-12's slab)
local function slab(mat: Enum.Material, x0: number, z0: number, x1: number, z1: number, surf: number, thick: number)
	local top = surf - 2
	T:FillBlock(CFrame.new((x0 + x1) / 2, top - thick / 2, (z0 + z1) / 2), V3(x1 - x0, thick, z1 - z0), mat)
end

-- d3-12's run: a Ground strip `width` wide from a to b (a block len + 4 long, y -8..-2), and a square joint under each end so a bend leaves no wedge gap
local function run(a: { number }, b: { number }, width: number)
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(dx * dx + dz * dz)
	local mid = V3((a[1] + b[1]) / 2, -5, (a[2] + b[2]) / 2)
	T:FillBlock(CFrame.lookAt(mid, mid + V3(dx, 0, dz)), V3(width, 6, len + 4), M.Ground)
	local half = width / 2 - 0.5
	for _, p in { a, b } do
		slab(M.Ground, p[1] - half, p[2] - half, p[1] + half, p[2] + half, 0, 6)
	end
end

local function polyRegion(path: { { number } }, width: number): { number }
	local x0, z0, x1, z1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in path do
		x0, z0, x1, z1 = math.min(x0, p[1]), math.min(z0, p[2]), math.max(x1, p[1]), math.max(z1, p[2])
	end
	local pad = width / 2 + 4
	return { f4(x0 - pad), f4(z0 - pad), c4(x1 + pad), c4(z1 + pad) }
end

-- Report 197 (Aiden, 2026-10-21, "Only 1 spot had a pathway blocked"): the drafted second leg ran straight from the stubble's south gap (155, 50) to the hill's foot (274, 150) and met the Glasshouse Garden's two
-- north-east fences: rays along its centre line on the published 4.1.2 hit FenceRun_FrontRight at (164.8, 58.2) and FenceRun_East at (177.3, 68.7); the layout proofs never saw it, because they plan the named
-- routes with the planner and a painted track is not a route. The way a player can walk is the LANE between the stubble's south fence (north face z 50.25) and the garden's front fence (south face z 58.25), 8.0
-- clear (rays from (x, 54) read 3.75 and 4.25 at x 160 .. 176), which ends at the garden's corner (x 178) on the open meadow: it is also the planner's own route (R17). The track now follows it: from the gap (155, 50)
-- to (160, 54), along z 54 to (182, 54), then to the foot (274, 150). KITE_WIDTHS is the width of each leg: the lane leg is painted 6 wide, a block z 51..57, so ONE voxel row (z 54) turns to Ground and the terrain
-- mesh reads it as the 8 studs z 50..58, the lane from fence to fence, with no dirt inside the garden (10 wide would give three rows and 3 studs of dirt in the garden's lawn). A cell's top layer turns when its centre is
-- inside the block or on its edge, its second layer when the centre is 2 studs inside, and a mesh cell reads Ground when 2 of its 4 corner voxels are (all measured on the published 4.1.2: tools/layout-offline/
-- trackcheck.mjs reproduces the live voxel read of the old track, 234 of 234 cell states, its record, 133 of 133 cells, and its 1-stud material map, 943 of 943 points; the new record should list 135 cells). A turned block paints its top layer only when its matrix's yvec.y rounds
-- to 1 or less in single precision (the ROAD's legs (-40, 7), (-76, 14) and (-124, 2) never took, nor did report 194c's first FarmLane): trackcheck.mjs works that out for every leg, and the two short diagonals
-- here, (5, 4) and (92, 96), paint; change an end by a stud and run it again. The path's bounding box is unchanged, so the region is too (92, -8, 284, 160) and the record that stands in the 4.1.2 place clears with
-- this file: clear it, then build the piece again (the engine: undo A20, apply A20).
local KITE_PATH = { { 100, 0 }, { 155, 50 }, { 160, 54 }, { 182, 54 }, { 274, 150 } }
local KITE_WIDTHS = { 8, 8, 6, 8 } -- the width of each leg of KITE_PATH (the lane leg is 6: one voxel row, z 54)
local PULL_PATH = { { 73, -48 }, { 73, -122 } }
-- Report 194c (playtest 195 #1): the lane's first build ran from (-69, -48) to (-66, -142), a FillBlock turned 1.8 degrees by CFrame.lookAt. A turned block's top face (y -2, the tie that lets Ground replace LeafyGrass)
-- loses the top-layer cells, so only the y -8..-4 layer and the two end joints turned to Ground (2 of 24 centre-line samples). The lane is now axis-aligned like PullTrack (x -73..-65, z -146..-44 with the
-- end joints, Ground in the top layer over the whole length). Its REGION is kept at the 194 value (-80, -152, -56, -40), which NestPath's stage B overlap and the 194 record both used.
local FARM_LANE_PATH = { { -69, -48 }, { -69, -142 } }
local FARM_LANE_REGION = { -80, -152, -56, -40 }
local NEST_PATH = { { -69, -98 }, { -5, -137 } }
local SPUR_PATH = { { 94, -82 }, { 110, -82 } }
-- Report 194c (playtest 195 #3): the Mud pumpkin strip's rows are alternate 4-stud rows (z -232..-228, -224..-220, -216..-212, then the field proper); the row z -216..-212 is the North run's own band, but the
-- terrain blends a neighbour's material 2 studs into the next cell, so Mud showed on the field side of the hedge (rays at z -212 and -210 read Mud, x 76..184). The tidy now starts at z -216.
-- (A record made with the 194 region z -212..-200 clears only with that region: clear() asserts the region hash. A place that still holds the 194 record sets Terrain.pieces.FieldEdgeTidy.region to the old rectangle for
-- that one clear, then restores TIDY: report 194c did exactly that once, and the record the new code writes clears with the new region.)
local TIDY = { 72, -216, 188, -200 } -- x0, z0, x1, z1 (cell aligned)
-- Report 197b (GM decision 41, task 2): two stretches of d3-12's road never took their paint, for the reason report 194c found in the first FarmLane: a FillBlock turned by CFrame.lookAt paints its top layer only when
-- the matrix's yvec.y is 1 or less in single precision, and the road's legs (-40, 7) and (-76, 14) round above it, so only their second layer and their end joints turned to Ground (live on the published 4.1.2:
-- 4 of 11 and 4 of 20 centre-line samples read Ground). Two of those stretches are where players walk: the road just west of the arch, (-200, 15) > (-240, 22), grass from x -208 to -232, and the lane's last stretch
-- before the closed gate, (-344, 38) > (-362, 41) (that leg, (-344, 38) > (-420, 52), goes on outside the hedge edge where nobody walks: left alone, as is the road's far leg (-900, 70) > (-1024, 72)). RoadGaps
-- repaints the two stretches 12 wide like the road, as short legs between integer waypoints within 0.35 studs of the road's own line; every leg's vector has a matrix that rounds to exactly 1, so both layers turn
-- (tools/layout-offline/trackcheck.mjs works that out and counts the cells). Only top-layer cells change today (the second layer is Ground there already): the record should list 40 cells.
local ROAD_GAPS = { { { -200, 15 }, { -206, 16 }, { -216, 18 }, { -228, 20 }, { -240, 22 } }, { { -344, 38 }, { -350, 39 }, { -362, 41 } } }
local ROAD_WIDTH = 12
local ROAD_GAP_POINTS: { { number } } = {}
for _, gap in ROAD_GAPS do
	for _, p in gap do
		table.insert(ROAD_GAP_POINTS, p)
	end
end
local POND = { water = { 96, 68, 168, 136 }, bank = 8 } -- x0, z0, x1, z1 of the water; bank width in studs (two cells)

-- sample points along a path every 8 studs (the "looks built" test of state() reads the top cell at each)
local function pathSamples(path: { { number } }): { { number } }
	local s = {}
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		for d = 0, len, 8 do
			table.insert(s, { a[1] + (b[1] - a[1]) * d / len, a[2] + (b[2] - a[2]) * d / len })
		end
	end
	return s
end
-- surface = the material the piece leaves on top of its cells (state() asks whether every sample reads it)
local PIECES: { [string]: any } = {
	KiteTrack = {
		stage = "A",
		surface = M.Ground,
		region = polyRegion(KITE_PATH, 8),
		samples = pathSamples(KITE_PATH),
		fill = function()
			for i = 1, #KITE_PATH - 1 do
				run(KITE_PATH[i], KITE_PATH[i + 1], KITE_WIDTHS[i])
			end
		end,
	},
	PullTrack = {
		stage = "A",
		surface = M.Ground,
		region = polyRegion(PULL_PATH, 8),
		samples = { { 73, -52 }, { 73, -60 }, { 73, -68 }, { 73, -76 }, { 73, -84 }, { 73, -92 }, { 73, -100 }, { 73, -108 }, { 73, -116 } },
		fill = function()
			run(PULL_PATH[1], PULL_PATH[2], 8)
		end,
	},
	FarmLane = {
		stage = "A",
		surface = M.Ground,
		region = FARM_LANE_REGION,
		samples = pathSamples(FARM_LANE_PATH),
		fill = function()
			run(FARM_LANE_PATH[1], FARM_LANE_PATH[2], 8)
		end,
	},
	FieldEdgeTidy = {
		stage = "A",
		surface = M.LeafyGrass,
		region = { TIDY[1], TIDY[2], TIDY[3], TIDY[4] },
		samples = { { 80, -214 }, { 100, -214 }, { 120, -214 }, { 140, -214 }, { 160, -214 }, { 180, -214 }, { 80, -206 }, { 100, -206 }, { 120, -206 }, { 140, -206 }, { 160, -206 }, { 180, -206 } },
		fill = function()
			-- LeafyGrass over the Mud strip at the same height (an equal occupancy replaces the material)
			slab(M.LeafyGrass, TIDY[1], TIDY[2], TIDY[3], TIDY[4], 0, 6)
		end,
	},
	RoadGaps = {
		stage = "A",
		surface = M.Ground,
		region = polyRegion(ROAD_GAP_POINTS, ROAD_WIDTH),
		samples = { { -212, 17 }, { -220, 18 }, { -228, 20 }, { -236, 21 }, { -352, 39 }, { -358, 40 } },
		fill = function()
			for _, gap in ROAD_GAPS do
				for i = 1, #gap - 1 do
					run(gap[i], gap[i + 1], ROAD_WIDTH)
				end
			end
		end,
	},
	GuessSpur = {
		stage = "B",
		surface = M.Ground,
		region = polyRegion(SPUR_PATH, 8),
		samples = pathSamples(SPUR_PATH),
		fill = function()
			run(SPUR_PATH[1], SPUR_PATH[2], 8)
		end,
	},
	NestPath = {
		stage = "B",
		surface = M.Ground,
		region = polyRegion(NEST_PATH, 8),
		samples = pathSamples(NEST_PATH),
		fill = function()
			run(NEST_PATH[1], NEST_PATH[2], 8)
		end,
	},
	MillPond = {
		stage = "B",
		surface = M.Water,
		region = { POND.water[1] - POND.bank, POND.water[2] - POND.bank, POND.water[3] + POND.bank, POND.water[4] + POND.bank },
		samples = { { 134, 102 }, { 100, 72 }, { 164, 132 } },
		fill = function()
			local w = POND.water
			local cx, cz = (w[1] + w[3]) / 2, (w[2] + w[4]) / 2
			-- carve the top cell (y -4..0) and the empty cell above it, then water to y 0 (one cell layer: 4 deep, bed at y -4)
			T:FillBlock(CFrame.new(cx, 0, cz), V3(w[3] - w[1], 8, w[4] - w[2]), M.Air)
			T:FillBlock(CFrame.new(cx, -2, cz), V3(w[3] - w[1], 4, w[4] - w[2]), M.Water)
			-- the two-cell Sand bank: four rectangles round the water (the district's Bounds x 78..178, z 58..150 hold all of it)
			local b = POND.bank
			slab(M.Sand, w[1] - b, w[2] - b, w[1], w[4] + b, 0, 6) -- west, under the Dock's planks
			slab(M.Sand, w[3], w[2] - b, w[3] + b, w[4] + b, 0, 6) -- east
			slab(M.Sand, w[1], w[2] - b, w[3], w[2], 0, 6) -- north
			slab(M.Sand, w[1], w[4], w[3], w[4] + b, 0, 6) -- south
		end,
	},
}
local ORDER = { "KiteTrack", "PullTrack", "FarmLane", "FieldEdgeTidy", "RoadGaps", "MillPond", "GuessSpur", "NestPath" } -- stage A first; clear runs newest first

-- ---------------------------------------------------------------- reading, hashing, recording
local BY_VALUE: { [number]: Enum.Material } = {}
for _, m in Enum.Material:GetEnumItems() do
	BY_VALUE[m.Value] = m
end

local function regionOf(r: { number }): Region3
	return Region3.new(V3(r[1], Y0, r[2]), V3(r[3], Y1, r[4]))
end

-- the cell-sample hash: every cell's material and occupancy (to a hundredth), in x, y, z order; a polynomial hash kept under 2^40 so a double holds it exactly
local function hashOf(mats: any, occ: any): number
	local sz = mats.Size
	local h = 7
	for x = 1, sz.X do
		local mx, ox = mats[x], occ[x]
		for y = 1, sz.Y do
			local my, oy = mx[y], ox[y]
			for z = 1, sz.Z do
				h = (h * 131 + my[z].Value * 101 + math.floor(oy[z] * 100 + 0.5)) % 4294967296
			end
		end
	end
	return h
end

local function snapshot(name: string): (any, any, number)
	local mats, occ = T:ReadVoxels(regionOf(PIECES[name].region), 4)
	return mats, occ, hashOf(mats, occ)
end

-- the material of the top cell (y -4..0) at a point
local function topMaterial(x: number, z: number): Enum.Material
	local fx, fz = f4(x), f4(z)
	local mats = T:ReadVoxels(Region3.new(V3(fx, -4, fz), V3(fx + 4, 0, fz + 4)), 4)
	return mats[1][1][1]
end

local function recordRoot(make: boolean): Folder?
	local stage = SS:FindFirstChild("Drop5Stage")
	if not stage and make then
		stage = Instance.new("Folder")
		stage.Name = "Drop5Stage"
		stage.Parent = SS
	end
	if not stage then
		return nil
	end
	local old = stage:FindFirstChild("TerrainOld")
	if not old and make then
		old = Instance.new("Folder")
		old.Name = "TerrainOld"
		old.Parent = stage
	end
	return old :: Folder?
end
local function recordOf(name: string): StringValue?
	local root = recordRoot(false)
	return if root then root:FindFirstChild(name) :: StringValue? else nil
end

-- the changed cells as run-length text: "x,y,z,len,materialValue,occupancyThousandths;" with 0-based cell indices, runs along z, holding the OLD values
local function encodeDiff(m0: any, o0: any, m1: any, o1: any): (string, number, number)
	local sz = m0.Size
	local parts: { string } = {}
	local cells, runs = 0, 0
	for x = 1, sz.X do
		for y = 1, sz.Y do
			local z = 1
			while z <= sz.Z do
				local mat0, occ0 = m0[x][y][z], o0[x][y][z]
				if mat0 ~= m1[x][y][z] or math.abs(occ0 - o1[x][y][z]) > 0.001 then
					local len = 1
					local key = math.floor(occ0 * 1000 + 0.5)
					while z + len <= sz.Z do
						local zz = z + len
						local changed = m0[x][y][zz] ~= m1[x][y][zz] or math.abs(o0[x][y][zz] - o1[x][y][zz]) > 0.001
						if not changed or m0[x][y][zz] ~= mat0 or math.floor(o0[x][y][zz] * 1000 + 0.5) ~= key then
							break
						end
						len += 1
					end
					table.insert(parts, string.format("%d,%d,%d,%d,%d,%d", x - 1, y - 1, z - 1, len, mat0.Value, key))
					cells += len
					runs += 1
					z += len
				else
					z += 1
				end
			end
		end
	end
	return table.concat(parts, ";"), cells, runs
end

-- the hash of the CHANGED cells only (a record lists them): mix() folds in one cell's material and occupancy (thousandths). Another piece that changes other cells of a shared region (NestPath's strip crosses
-- FarmLane's region) leaves these hashes alone, which the whole-region hash cannot promise. cellsHash(text, mats, occ) reads the cells' values NOW from the region arrays; cellsHash(text) uses the values the
-- record itself holds (the cells as they were before the build).
local function mix(h: number, matValue: number, occKey: number): number
	return (h * 131 + matValue * 1009 + occKey) % 4294967296
end
local function cellsHash(text: string, mats: any?, occ: any?): number
	local h = 11
	for item in string.gmatch(text, "[^;]+") do
		local f = string.split(item, ",")
		local x, y, z, len = tonumber(f[1]) :: number, tonumber(f[2]) :: number, tonumber(f[3]) :: number, tonumber(f[4]) :: number
		for k = 0, len - 1 do
			if mats then
				h = mix(h, mats[x + 1][y + 1][z + k + 1].Value, math.floor(occ[x + 1][y + 1][z + k + 1] * 1000 + 0.5))
			else
				h = mix(h, tonumber(f[5]) :: number, tonumber(f[6]) :: number)
			end
		end
	end
	return h
end
local function regionOfRecord(rec: Instance): { number }
	local r = {}
	for v in string.gmatch(tostring(rec:GetAttribute("Region")), "[^,]+") do
		table.insert(r, tonumber(v) :: number)
	end
	return r
end
-- true when another piece that is applied (has a record) shares part of this piece's region
local function sharesRegion(name: string): boolean
	local mine = PIECES[name].region
	for _, other in ORDER do
		local rec = if other ~= name then recordOf(other) else nil
		if rec then
			local r = regionOfRecord(rec)
			if r[1] < mine[3] and mine[1] < r[3] and r[2] < mine[4] and mine[2] < r[4] then
				return true
			end
		end
	end
	return false
end

local Terrain: any = {}
Terrain.names = ORDER
Terrain.pieces = PIECES

function Terrain.state(name: string): (string, string)
	local piece = PIECES[name]
	assert(piece, "unknown terrain piece " .. tostring(name))
	local rec = recordOf(name)
	if rec then
		local c0, c1 = rec:GetAttribute("CellsHash0"), rec:GetAttribute("CellsHash1")
		if c0 ~= nil and c1 ~= nil then
			-- the changed cells say what state the piece is in, whatever another piece did to the rest of the region
			local mats, occ = T:ReadVoxels(regionOf(piece.region), 4)
			local now = cellsHash(rec.Value, mats, occ)
			if now == c1 then
				return "applied", ""
			elseif now == c0 then
				return "absent", "a record is present and the changed cells are as recorded before the build"
			end
			return "bad", string.format("the changed cells hash %d is neither the recorded before (%s) nor after (%s)", now, tostring(c0), tostring(c1))
		end
		local _, _, now = snapshot(name) -- a record without the cell hashes: the whole-region hash decides
		if now == rec:GetAttribute("Hash1") then
			return "applied", ""
		elseif now == rec:GetAttribute("Hash0") then
			return "absent", "a record is present and the terrain is as recorded before the build"
		end
		return "bad", string.format("the terrain hash %d is neither the recorded before (%s) nor after (%s)", now, tostring(rec:GetAttribute("Hash0")), tostring(rec:GetAttribute("Hash1")))
	end
	-- no record: built if every sample point reads as the piece's own surface
	local built = 0
	for _, s in piece.samples do
		if topMaterial(s[1], s[2]) == piece.surface then
			built += 1
		end
	end
	if built == #piece.samples then
		return "bad", "the piece looks built but has no record in ServerStorage.Drop5Stage.TerrainOld: cannot be cleared exactly"
	end
	return "absent", ""
end

function Terrain.build(name: string): string
	local piece = PIECES[name]
	assert(piece, "unknown terrain piece " .. tostring(name))
	local st, why = Terrain.state(name)
	if st == "applied" then
		return name .. ": already applied"
	end
	assert(st == "absent", name .. ": " .. why)
	local t0 = os.clock()
	local cells0 = T:CountCells()
	local m0, o0, hash0 = snapshot(name) -- the old region, read and recorded first
	piece.fill()
	task.wait(1)
	local m1, o1, hash1 = snapshot(name)
	local text, cells, runs = encodeDiff(m0, o0, m1, o1)
	assert(cells > 0, name .. ": the fills changed no cell")
	assert(#text < 190000, name .. ": the record is too long for a StringValue")
	local old = recordOf(name)
	if old then
		old:Destroy()
	end
	local rec = Instance.new("StringValue")
	rec.Name = name
	rec.Value = text
	rec:SetAttribute("Hash0", hash0)
	rec:SetAttribute("Hash1", hash1)
	rec:SetAttribute("CellsHash0", cellsHash(text, nil))
	rec:SetAttribute("CellsHash1", cellsHash(text, m1, o1))
	rec:SetAttribute("Region", table.concat(piece.region, ","))
	rec:SetAttribute("Cells", cells)
	rec:SetAttribute("Runs", runs)
	rec.Parent = recordRoot(true)
	return string.format("%s: built, %d cells changed in %d runs (%d characters recorded), region hash %d -> %d, terrain cells %d -> %d, %.1f s", name, cells, runs, #text, hash0, hash1, cells0, T:CountCells(), os.clock() - t0)
end

function Terrain.clear(name: string): string
	local piece = PIECES[name]
	assert(piece, "unknown terrain piece " .. tostring(name))
	local rec = recordOf(name)
	if not rec then
		local st = Terrain.state(name)
		assert(st == "absent", name .. ": built but no record: cannot clear exactly (see this file's header for the fallback)")
		return name .. ": not applied"
	end
	local st, why = Terrain.state(name)
	if st == "absent" then
		rec:Destroy()
		return name .. ": already back to the recorded state; the record is removed"
	end
	assert(st == "applied", name .. ": " .. why)
	local t0 = os.clock()
	local mats, occ = T:ReadVoxels(regionOf(piece.region), 4)
	local n = 0
	for item in string.gmatch(rec.Value, "[^;]+") do
		local f = string.split(item, ",")
		local x, y, z, len, mv, ov = tonumber(f[1]) :: number, tonumber(f[2]) :: number, tonumber(f[3]) :: number, tonumber(f[4]) :: number, tonumber(f[5]) :: number, tonumber(f[6]) :: number
		local mat = assert(BY_VALUE[mv], "unknown material value " .. mv)
		for k = 0, len - 1 do
			mats[x + 1][y + 1][z + k + 1] = mat
			occ[x + 1][y + 1][z + k + 1] = ov / 1000
			n += 1
		end
	end
	T:WriteVoxels(regionOf(piece.region), 4, mats, occ)
	task.wait(1)
	local mats2, occ2, now = snapshot(name)
	local c0 = rec:GetAttribute("CellsHash0")
	if c0 ~= nil then
		local cellsNow = cellsHash(rec.Value, mats2, occ2)
		assert(cellsNow == c0, string.format("%s: after the write-back the changed cells hash %d, the recorded old hash is %s: restore with the fallback in this file's header", name, cellsNow, tostring(c0)))
	end
	local sameRegion = now == rec:GetAttribute("Hash0")
	local shared = sharesRegion(name)
	assert(sameRegion or (c0 ~= nil and shared), string.format("%s: after the write-back the region hash is %d, the recorded old hash is %s: restore with the fallback in this file's header", name, now, tostring(rec:GetAttribute("Hash0"))))
	rec:Destroy()
	local proof = if sameRegion then string.format("region hash %d = the recorded old hash", now) else "the changed cells equal the recorded old cells (the region is shared with an applied piece, so its whole-region hash differs)"
	return string.format("%s: cleared, %d cells written back, %s, terrain cells %d, %.1f s", name, n, proof, T:CountCells(), os.clock() - t0)
end

function Terrain.selftest(name: string): string
	local _, _, before = snapshot(name)
	local out = { Terrain.build(name), Terrain.clear(name) }
	local _, _, after = snapshot(name)
	assert(after == before, string.format("%s: selftest failed, hash %d before and %d after", name, before, after))
	table.insert(out, string.format("%s: selftest passed (hash %d before and after); WriteVoxels works here", name, after))
	return table.concat(out, "\n")
end

function Terrain.status(): string
	local out = {}
	for _, name in ORDER do
		local ok, st, why = pcall(Terrain.state, name)
		local rec = recordOf(name)
		table.insert(out, string.format("%-9s stage %s region %s: %s%s%s", name, PIECES[name].stage, table.concat(PIECES[name].region, ","), if ok then st else "ERROR", if ok and why ~= "" then " (" .. why .. ")" else if ok then "" else " " .. tostring(st), if rec then string.format("; record %d cells, %d runs, hashes %s -> %s", rec:GetAttribute("Cells") :: number, rec:GetAttribute("Runs") :: number, tostring(rec:GetAttribute("Hash0")), tostring(rec:GetAttribute("Hash1"))) else ""))
	end
	table.insert(out, "terrain cells now " .. T:CountCells())
	return table.concat(out, "\n")
end

;(_G :: any).D5Terrain = Terrain
local function names(): { string }
	if NAME == "all" then
		return ORDER
	end
	assert(PIECES[NAME], "NAME must be one of " .. table.concat(ORDER, ", ") .. " or all")
	return { NAME }
end
if MODE == "status" then
	return Terrain.status()
elseif MODE == "build" then
	local out = {}
	for _, n in names() do
		table.insert(out, Terrain.build(n))
	end
	return table.concat(out, "\n")
elseif MODE == "clear" then
	local out = {}
	for i = #names(), 1, -1 do
		table.insert(out, Terrain.clear(names()[i]))
	end
	return table.concat(out, "\n")
elseif MODE == "selftest" then
	return Terrain.selftest(if NAME == "all" then "MillPond" else NAME)
end
error("MODE must be status, build, clear or selftest")
