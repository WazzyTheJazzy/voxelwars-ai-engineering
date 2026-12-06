--!strict
--[[
	MapRows
	=======
	Release 4 Wave B (scratchpad r4wb/contract.md section 4): the one reader of Config.MapFit's map rows, and the one
	place a map's cells are laid out from them. Server only. Pure: nothing happens at require and nothing is cached
	there; every function reads Config at its call.
	  On()                             Config.MapFit.Enabled, read at each call
	  Pin(match)                       the variant ("A" or "B") a match builds, read once as its Build starts; it writes
	                                   match.Data.MapFit and match.Data.MapMerge, which every later reader reads
	  VariantOf(match), MergeOf(match) the pinned variant ("A" with no pin or no B rows) and whether it is merged
	  Rows(modeId, variant)            Config.MapFit.Maps[modeId][variant], or nil
	  ForMatch(match)                  the pinned variant's rows
	  Ring(n, rows, angle)             Sky Wars island centres (Kit.Ring) and the ring's radius
	  Layout(modeId, rows, n, angle)   every island, pad, shopkeeper, chest and non-placed block a Build makes
	  Records(layout)                  the non-placed block records that layout leaves (simulated; MapHarness C173)
	  DeriveDecor(modeId, rows, base)  a Meta.ArenaDecor mode row whose keep-out and zones follow the rows
	  DecorRows(modeId, variant)       the decor row a variant's map is dressed and validated against
	  Store(modeId, variant)           the ServerStorage store that holds that variant's decor set
	  StoreModes()                     the modes whose B maps wear the B store's sets
	Cells are arena-local. Zone boxes are Meta.ArenaDecor's decor-frame studs (cell c spans 3c - 1.5 .. 3c + 1.5).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Kit = require(script.Parent:WaitForChild("Kit"))

export type Island = {
	Name: string, -- Bed Wars "Team1".."Team4", "Diamond1".."Diamond4", "Centre"; Sky Wars "Island1".., "Centre";
	--               Training "Main", "Void"
	Centre: Vector3, -- arena-local cell of the island's top centre (Y = its top layer: 0 on every map here)
	Radius: number,
	Depth: number,
	Top: string,
	Under: string,
}
export type Pad = { Cell: Vector3, Resource: string, Team: number? } -- a generator's cell (Y 0); Team = TeamOrder index
export type Kiosk = { Cell: Vector3, Faces: Vector3 } -- a shopkeeper's cell (Y as the Build uses) and the cell it faces
export type Chest = { Cell: Vector3, Facing: Vector3, Island: boolean } -- a chest's cell; Facing = addChest's facing
export type Team = {
	Index: number, -- the TeamOrder index (Sky Wars: the island's ring index)
	Island: Island,
	Spawn: Vector3, -- Bed Wars: team.Data.SpawnCell (Y 0); Sky Wars: the island centre (Y 0); Training: Arena.Spawn
	Beds: { Vector3 }, -- Bed Wars: { bed A, bed B } at Y 1; Training: Arena.BedCells; Sky Wars: {}
	Iron: Vector3?, -- Bed Wars: the team's pads and shopkeeper (Y 0)
	Gold: Vector3?,
	Kiosk: Vector3?,
	Chest: Vector3?, -- Sky Wars: the island chest (Y 1)
	Tree: Vector3?, -- Sky Wars: the tree's lowest Log (Y 1); Logs at Y 1..3, Leaves at Y 4
	Cage: Vector3?, -- Sky Wars: Kit.Cage's (x, y, z), the cage floor's centre (Y = CageY)
}
export type Op = {
	Kind: string, -- "Island" | "Block" | "Fill" | "Cage"
	Island: Island?, -- Island
	Cell: Vector3?, -- Block: its cell; Cage: Kit.Cage's (x, y, z)
	Min: Vector3?, -- Fill: inclusive box
	Max: Vector3?,
	Type: string?, -- Block, Fill: the block id
	Team: number?, -- Block of a Bed: the TeamOrder index (Training's practice bed: 0)
}
export type Layout = {
	Mode: string,
	N: number, -- teams (Bed Wars), players (Sky Wars), 1 (Training)
	Angle: number, -- Sky Wars: the ring angle used; 0 elsewhere
	Radius: number?, -- Sky Wars: the R passed to Kit.Ring
	Teams: { Team },
	Islands: { Island }, -- build order
	Pads: { Pad }, -- addGenerator order
	Kiosks: { Kiosk }, -- CreateKiosk order
	Chests: { Chest }, -- addChest order
	Ops: { Op }, -- every non-placed block the Build makes, in the Build's order
	BuildMin: Vector3,
	BuildMax: Vector3,
}
export type CellRecord = { Cell: Vector3, Type: string, Team: number? } -- arena-local
export type Box = { Min: Vector3, Max: Vector3 } -- decor-frame studs, as Meta.ArenaDecor's box()
export type Zone = { Class: string, Groups: { string }, Box: Box } -- as Meta.ArenaDecor's zone()

-- Config.Modes.BedWars.MaxTeams (Config.luau:1088): BED_WARS_DIRECTIONS has one row a team.
local MAX_TEAMS = 4
-- Modes.BedWars' DIRECTIONS (BedWars.luau:284-285), in TeamOrder order: team i's island lies this way from the middle.
local BED_WARS_DIRECTIONS =
	{ Vector3.new(0, 0, -1), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) }
-- The diamond islands' diagonals, in Modes.BedWars Build's order (BedWars.luau:331-336).
local DIAGONALS =
	{ Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, -1) }
-- StoreModes' fixed order: the modes whose B rows may name the B decor store.
local STORE_ORDER = { "BedWars", "SkyWars", "Training" }
-- Decor zones (Meta.ArenaDecor; MetaConfig.luau:3414-3437, 3465-3468): a pad's Inlay reaches INLAY_HALF studs each
-- side of its cell's centre, and each class keeps its own height band (decor-frame studs: every floor top at y 0).
local INLAY_HALF = 2.4
local INLAY_Y0, INLAY_Y1 = 0, 0.15
local SKIN_Y0, SKIN_Y1 = -0.1, 2.6
local UNDER_Y0, UNDER_Y1 = -60, -6

local MapRows = {}

-- The switch, the pin and the rows ---------------------------------------------------------------

-- The variant this match builds, read once as its Build starts. Every later reader of the match reads this pin
-- (match.Data.MapFit, match.Data.MapMerge), never the switch.
function MapRows.Pin(match: any): string
	local data: { [string]: any } = match.Data
	local modeId: string = match.Mode.Id
	local fit = Config.MapFit
	local maps = (fit.Maps :: any)[modeId]
	local v = if fit.Enabled then "B" else "A"
	if Config.IsStudio and (data.MapFit == "A" or data.MapFit == "B") then
		v = data.MapFit -- Studio only: a harness start named its map (MatchService.Start merges opts.Data in Studio only)
	end
	if not (maps and maps.B) then
		v = "A"
	end
	local merge: boolean = v == "B" and fit.Merge.Enabled and fit.Merge.Modes[modeId] == true
	if Config.IsStudio and v == "B" and type(data.MapMerge) == "boolean" then
		merge = data.MapMerge -- Studio only: a merged or an unmerged B build on purpose (C177, C173's R8 control)
	end
	-- Interlock (the design's D3): a Wave B Bed Wars map is only ever built merged; unmerged, it fails decor
	-- admission from 2 teams.
	if
		v == "B"
		and modeId == "BedWars"
		and not merge
		and not (Config.IsStudio and data.MapMerge == false)
	then
		v = "A"
	end
	data.MapFit, data.MapMerge = v, merge
	return v
end

function MapRows.On(): boolean
	return Config.MapFit.Enabled
end

function MapRows.Rows(modeId: string, variant: string): any?
	local maps = (Config.MapFit.Maps :: any)[modeId]
	return if maps then maps[variant] else nil
end

function MapRows.VariantOf(match: any): string
	local data = match.Data
	if data and data.MapFit == "B" and MapRows.Rows(match.Mode.Id, "B") ~= nil then
		return "B"
	end
	return "A"
end

function MapRows.MergeOf(match: any): boolean
	return MapRows.VariantOf(match) == "B" and match.Data.MapMerge == true
end

function MapRows.ForMatch(match: any): any?
	return MapRows.Rows(match.Mode.Id, MapRows.VariantOf(match))
end

-- Layout -----------------------------------------------------------------------------------------

-- Sky Wars island centres: Kit.Ring(max(n, 1), R, angle), R unrounded. A rows: R = RingFixed (22, SkyWars.luau:300's
-- ISLAND_RING). B rows: R(n) = R_c for n <= 1, else max(chord / (2 sin(pi / n)), R_c), with
-- chord = RingGapBlocks + 2 IslandRadius + 1 and R_c = IslandRadius + CentreRadius + 1 + CentreGapBlocks.
function MapRows.Ring(n: number, rows: any, angle: number): ({ Vector3 }, number)
	local radius: number
	if rows.RingFixed then
		radius = rows.RingFixed
	else
		local floor = rows.IslandRadius + rows.CentreRadius + 1 + rows.CentreGapBlocks
		radius = floor
		if n > 1 then
			local chord = rows.RingGapBlocks + 2 * rows.IslandRadius + 1
			radius = math.max(chord / (2 * math.sin(math.pi / n)), floor)
		end
	end
	return Kit.Ring(math.max(n, 1), radius, angle), radius
end

local function island(
	name: string,
	centre: Vector3,
	radius: number,
	depth: number,
	top: string,
	under: string
): Island
	return { Name = name, Centre = centre, Radius = radius, Depth = depth, Top = top, Under = under }
end

-- A layout with every list empty; BuildMin/BuildMax are the rows' (the same Vector3s the B Build's bounds pass).
local function newLayout(modeId: string, n: number, angle: number, rows: any): Layout
	return {
		Mode = modeId,
		N = n,
		Angle = angle,
		Teams = {},
		Islands = {},
		Pads = {},
		Kiosks = {},
		Chests = {},
		Ops = {},
		BuildMin = rows.BuildMin,
		BuildMax = rows.BuildMax,
	}
end

-- An island in build order and its Kit.Island op.
local function addIsland(layout: Layout, isl: Island)
	table.insert(layout.Islands, isl)
	table.insert(layout.Ops, { Kind = "Island", Island = isl })
end

local function addBlock(layout: Layout, cell: Vector3, blockId: string, team: number?)
	table.insert(layout.Ops, { Kind = "Block", Cell = cell, Type = blockId, Team = team })
end

local function addFill(layout: Layout, min: Vector3, max: Vector3, blockId: string)
	table.insert(layout.Ops, { Kind = "Fill", Min = min, Max = max, Type = blockId })
end

-- Bed Wars (rows: Config.BedWarsMapRows; n = #match.TeamOrder; no angle). The A rows give BedWars.luau:288-346's
-- cells (spawn c, bed c + 3d and + perp, Iron c + 5d, Gold + 2 perp, kiosk c - 4 perp + d); a B Build places these.
local function bedWarsLayout(rows: any, n: number): Layout
	assert(rows.KioskFaces == "Spawn", "MapRows.Layout: a Bed Wars row's KioskFaces must be Spawn")
	local teams = math.min(n, MAX_TEAMS)
	local layout = newLayout("BedWars", teams, 0, rows)
	for i = 1, teams do
		local d = BED_WARS_DIRECTIONS[i]
		local perp = Vector3.new(-d.Z, 0, d.X) -- BedWars.luau:294
		local c = d * rows.IslandDistance
		-- An island-axis row (X out from the team island centre, away from the middle; Z across) as an arena cell.
		local function at(o: Vector3): Vector3
			return c + d * o.X + perp * o.Z
		end
		local spawn = at(rows.Spawn)
		local bedA, bedB = at(rows.BedA) + Vector3.yAxis, at(rows.BedB) + Vector3.yAxis
		local iron, gold, kiosk = at(rows.Iron), at(rows.Gold), at(rows.Kiosk)
		local isl = island("Team" .. i, c, rows.TeamRadius, rows.TeamDepth, "Grass", "Dirt")
		table.insert(layout.Teams, {
			Index = i,
			Island = isl,
			Spawn = spawn,
			Beds = { bedA, bedB },
			Iron = iron,
			Gold = gold,
			Kiosk = kiosk,
		})
		addIsland(layout, isl)
		addBlock(layout, bedA, "Bed", i)
		addBlock(layout, bedB, "Bed", i)
		table.insert(layout.Pads, { Cell = iron, Resource = "Iron", Team = i })
		table.insert(layout.Pads, { Cell = gold, Resource = "Gold", Team = i })
		table.insert(layout.Kiosks, { Cell = kiosk, Faces = spawn })
	end
	for j = 1, #DIAGONALS do
		local centre = DIAGONALS[j] * rows.DiamondCell
		addIsland(
			layout,
			island("Diamond" .. j, centre, rows.DiamondRadius, rows.DiamondDepth, "Grass", "Dirt")
		)
		table.insert(layout.Pads, { Cell = centre, Resource = "Diamond" })
	end
	addIsland(
		layout,
		island("Centre", Vector3.zero, rows.CentreRadius, rows.CentreDepth, "Stone", "Stone")
	)
	for _, e in rows.Emeralds do
		table.insert(layout.Pads, { Cell = Vector3.new(e.X, 0, e.Z), Resource = "Emerald" })
	end
	return layout
end

-- Sky Wars (rows: Config.SkyWarsMapRows; n = #match.TeamOrder; angle = the match's Data.RingAngle). The chest, tree
-- and cage cells are SkyWars.luau:305-306, :317 and :323's rules with the rows' offsets.
local function skyWarsLayout(rows: any, n: number, angle: number): Layout
	local points, radius = MapRows.Ring(n, rows, angle)
	local layout = newLayout("SkyWars", n, angle, rows)
	layout.Radius = radius
	for i = 1, n do
		local p = points[i]
		local out = if p.Magnitude > 0 then p.Unit else Vector3.new(1, 0, 0)
		local chest = Vector3.new(
			p.X + math.round(out.X * rows.ChestOffset),
			1,
			p.Z + math.round(out.Z * rows.ChestOffset)
		)
		local tree = Vector3.new(
			p.X - math.round(out.Z * rows.TreeOffset),
			1,
			p.Z + math.round(out.X * rows.TreeOffset)
		)
		local cage = Vector3.new(p.X, rows.CageY, p.Z)
		local isl = island("Island" .. i, p, rows.IslandRadius, rows.IslandDepth, "Grass", "Dirt")
		table.insert(layout.Teams, {
			Index = i,
			Island = isl,
			Spawn = p,
			Beds = {},
			Chest = chest,
			Tree = tree,
			Cage = cage,
		})
		addIsland(layout, isl)
		addBlock(layout, chest, "Chest")
		addBlock(layout, tree, "Log")
		addBlock(layout, tree + Vector3.new(0, 1, 0), "Log")
		addBlock(layout, tree + Vector3.new(0, 2, 0), "Log")
		addBlock(layout, tree + Vector3.new(0, 3, 0), "Leaves")
		table.insert(layout.Ops, { Kind = "Cage", Cell = cage })
		table.insert(layout.Chests, {
			Cell = chest,
			Facing = Vector3.new(p.X - chest.X, 0, p.Z - chest.Z),
			Island = true,
		})
	end
	addIsland(
		layout,
		island("Centre", Vector3.zero, rows.CentreRadius, rows.CentreDepth, "Grass", "Stone")
	)
	for _, c in rows.CentreChests do
		local cell = Vector3.new(c.X, 1, c.Z)
		addBlock(layout, cell, "Chest")
		table.insert(layout.Chests, { Cell = cell, Facing = c, Island = false })
	end
	addFill(layout, Vector3.new(0, 1, 0), Vector3.new(0, rows.PillarHeight, 0), "Stone")
	return layout
end

-- Training (rows: Config.TrainingMapRows; one player, no angle). Every item but the islands, the backstop and the
-- ledge comes from Config.Training.Arena's rows, as Training.luau:140-177 places them; the mine row is placed blocks
-- (Training.luau:108), so it is no op.
local function trainingLayout(rows: any): Layout
	local arena = Config.Training.Arena
	local layout = newLayout("Training", 1, 0, rows)
	local main = island("Main", Vector3.zero, rows.IslandRadius, rows.IslandDepth, "Grass", "Dirt")
	local voidX = rows.IslandRadius + rows.VoidGap + rows.VoidRadius + 1
	local void = island(
		"Void",
		Vector3.new(voidX, 0, rows.VoidZ),
		rows.VoidRadius,
		rows.VoidDepth,
		"Grass",
		"Dirt"
	)
	addIsland(layout, main)
	addIsland(layout, void)
	local back = rows.Backstop
	addFill(
		layout,
		Vector3.new(-back.HalfWidth, 1, back.Z),
		Vector3.new(back.HalfWidth, back.Height, back.Z),
		back.Block
	)
	for _, c in rows.LedgeCells do
		addBlock(layout, Vector3.new(c.X, 0, c.Z), "Grass")
		addBlock(layout, Vector3.new(c.X, -1, c.Z), "Dirt")
	end
	for _, cell in arena.BedCells do
		addBlock(layout, cell, "Bed", 0)
	end
	addBlock(layout, arena.ChestCell, "Chest")
	table.insert(layout.Teams, {
		Index = 1,
		Island = main,
		Spawn = arena.Spawn,
		Beds = table.clone(arena.BedCells),
	})
	for _, row in arena.Generators do
		table.insert(layout.Pads, { Cell = Vector3.new(row.X, 0, row.Z), Resource = row.Resource })
	end
	for _, cell in { arena.ShopCell, arena.UpgradesCell } do -- kioskFrame (Training.luau:87-92) faces the spawn
		table.insert(
			layout.Kiosks,
			{ Cell = cell, Faces = Vector3.new(arena.Spawn.X, cell.Y, arena.Spawn.Z) }
		)
	end
	table.insert(
		layout.Chests,
		{ Cell = arena.ChestCell, Facing = arena.Spawn - arena.ChestCell, Island = false }
	)
	return layout
end

-- Exactly what a mode's Build places from these rows: a new table at each call. n and angle as each mode's Build
-- passes them (Bed Wars and Sky Wars: #match.TeamOrder; Sky Wars: the match's ring angle). Errors for a mode with no
-- layout.
function MapRows.Layout(modeId: string, rows: any, n: number, angle: number): Layout
	if modeId == "BedWars" then
		return bedWarsLayout(rows, n)
	elseif modeId == "SkyWars" then
		return skyWarsLayout(rows, n, angle)
	elseif modeId ~= "Training" then
		error("MapRows.Layout: no layout for mode " .. tostring(modeId))
	end
	return trainingLayout(rows)
end

-- The non-placed block records a Build of this layout leaves, keyed by Grid.Key(local cell): its ops in order, each
-- overwriting the cell as SetBlock does (VoxelService.luau:190-192). An island is Kit.IslandPick's cells in Fill's
-- order (x, then y, then z: VoxelService.luau:268-271); a cage is Kit.Cage's Glass (Kit.luau:90-102) only where no
-- block stands yet.
function MapRows.Records(layout: Layout): { [string]: CellRecord }
	local out: { [string]: CellRecord } = {}
	local function set(cell: Vector3, blockId: string, team: number?)
		out[Grid.Key(cell)] = { Cell = cell, Type = blockId, Team = team }
	end
	for _, op in layout.Ops do
		if op.Kind == "Island" then
			local isl = op.Island :: Island
			local c = isl.Centre
			local lo, hi, pick =
				Kit.IslandPick(c.X, c.Y, c.Z, isl.Radius, isl.Top, isl.Under, isl.Depth)
			for x = lo.X, hi.X do
				for y = lo.Y, hi.Y do
					for z = lo.Z, hi.Z do
						local cell = Vector3.new(x, y, z)
						local id = pick(cell)
						if id then
							set(cell, id)
						end
					end
				end
			end
		elseif op.Kind == "Block" then
			set(op.Cell :: Vector3, op.Type :: string, op.Team)
		elseif op.Kind == "Fill" then
			local a, b = op.Min :: Vector3, op.Max :: Vector3
			for x = math.min(a.X, b.X), math.max(a.X, b.X) do
				for y = math.min(a.Y, b.Y), math.max(a.Y, b.Y) do
					for z = math.min(a.Z, b.Z), math.max(a.Z, b.Z) do
						set(Vector3.new(x, y, z), op.Type :: string)
					end
				end
			end
		elseif op.Kind == "Cage" then
			local at = op.Cell :: Vector3
			for dx = -1, 1 do
				for dz = -1, 1 do
					for dy = 0, 3 do
						local wall = dx ~= 0 or dz ~= 0
						if (dy == 0) or (dy == 3) or wall then
							local cell = Vector3.new(at.X + dx, at.Y + dy, at.Z + dz)
							if out[Grid.Key(cell)] == nil then
								set(cell, "Glass")
							end
						end
					end
				end
			end
		else
			error("MapRows.Records: unknown op " .. tostring(op.Kind))
		end
	end
	return out
end

-- Decor rows -------------------------------------------------------------------------------------

-- A square of cells r around c (x, z), as decor-frame studs from y0 to y1.
local function square(c: Vector3, r: number, y0: number, y1: number): Box
	local b = Config.BLOCK
	local half = b / 2
	return {
		Min = Vector3.new(b * (c.X - r) - half, y0, b * (c.Z - r) - half),
		Max = Vector3.new(b * (c.X + r) + half, y1, b * (c.Z + r) + half),
	}
end

-- The pads' Inlay: their cells' centres (x, z) widened by INLAY_HALF studs, from y0 to y1.
local function hull(cells: { Vector3 }, y0: number, y1: number): Box
	local b = Config.BLOCK
	local x0, z0, x1, z1 = math.huge, math.huge, -math.huge, -math.huge
	for _, c in cells do
		x0, x1 = math.min(x0, b * c.X), math.max(x1, b * c.X)
		z0, z1 = math.min(z0, b * c.Z), math.max(z1, b * c.Z)
	end
	return {
		Min = Vector3.new(x0 - INLAY_HALF, y0, z0 - INLAY_HALF),
		Max = Vector3.new(x1 + INLAY_HALF, y1, z1 + INLAY_HALF),
	}
end

-- Whether a box overlaps cell c's square (x, z), strictly.
local function overlapsXZ(box: Box, c: Vector3): boolean
	local b = Config.BLOCK
	local half = b / 2
	local x, z = b * c.X, b * c.Z
	return box.Min.X < x + half
		and x - half < box.Max.X
		and box.Min.Z < z + half
		and z - half < box.Max.Z
end

local function zone(class: string, groups: { string }, box: Box): Zone
	return { Class = class, Groups = groups, Box = box }
end

-- Bed Wars' zones from the four-team layout: per team its pads' Inlay (one joint Inlay unless it would overlap a bed,
-- the spawn or the shopkeeper; then one for each pad), its CellSkin and its Underside; then the diamond pads' Inlays
-- and islands' Undersides; then the emerald Inlay and the centre's Underside (MetaConfig.luau:3414-3437's order).
local function bedWarsZones(rows: any): { Zone }
	local layout = MapRows.Layout("BedWars", rows, MAX_TEAMS, 0)
	local zones: { Zone } = {}
	for i, team in layout.Teams do
		local name = "Team" .. i
		local iron, gold = team.Iron :: Vector3, team.Gold :: Vector3
		local joint = hull({ iron, gold }, INLAY_Y0, INLAY_Y1)
		local split = false
		for _, cell in { team.Beds[1], team.Beds[2], team.Spawn, team.Kiosk :: Vector3 } do
			if overlapsXZ(joint, cell) then
				split = true
				break
			end
		end
		if split then
			table.insert(zones, zone("Inlay", { name }, hull({ iron }, INLAY_Y0, INLAY_Y1)))
			table.insert(zones, zone("Inlay", { name }, hull({ gold }, INLAY_Y0, INLAY_Y1)))
		else
			table.insert(zones, zone("Inlay", { name }, joint))
		end
		local centre = team.Island.Centre
		table.insert(
			zones,
			zone("CellSkin", { name .. "Extra" }, square(centre, rows.TeamRadius, SKIN_Y0, SKIN_Y1))
		)
		table.insert(
			zones,
			zone(
				"Underside",
				{ name, name .. "Extra" },
				square(centre, rows.TeamRadius, UNDER_Y0, UNDER_Y1)
			)
		)
	end
	for j = 1, #DIAGONALS do
		table.insert(
			zones,
			zone(
				"Inlay",
				{ "Always" },
				hull({ DIAGONALS[j] * rows.DiamondCell }, INLAY_Y0, INLAY_Y1)
			)
		)
	end
	for j = 1, #DIAGONALS do
		local centre = DIAGONALS[j] * rows.DiamondCell
		table.insert(
			zones,
			zone("Underside", { "Always" }, square(centre, rows.DiamondRadius, UNDER_Y0, UNDER_Y1))
		)
	end
	table.insert(zones, zone("Inlay", { "Always" }, hull(rows.Emeralds, INLAY_Y0, INLAY_Y1)))
	table.insert(
		zones,
		zone(
			"Underside",
			{ "Always", "AlwaysExtra" },
			square(Vector3.zero, rows.CentreRadius, UNDER_Y0, UNDER_Y1)
		)
	)
	return zones
end

-- Training's zones: the main island's Underside, then the void isle's (MetaConfig.luau:3465-3468's order).
local function trainingZones(rows: any): { Zone }
	local voidX = rows.IslandRadius + rows.VoidGap + rows.VoidRadius + 1
	return {
		zone(
			"Underside",
			{ "Core", "Extra" },
			square(Vector3.zero, rows.IslandRadius, UNDER_Y0, UNDER_Y1)
		),
		zone(
			"Underside",
			{ "Core", "Extra" },
			square(Vector3.new(voidX, 0, rows.VoidZ), rows.VoidRadius, UNDER_Y0, UNDER_Y1)
		),
	}
end

-- A copy of a Meta.ArenaDecor mode row (base) whose keep-out is the rows' build bounds and whose zones follow the
-- rows' islands. The A rows give MetaConfig's own rows back (C173 Bounds' known answer).
function MapRows.DeriveDecor(modeId: string, rows: any, base: any): any
	local out = table.clone(base)
	out.KeepOutCells = { Min = rows.BuildMin, Max = rows.BuildMax }
	if modeId == "BedWars" then
		out.Zones = bedWarsZones(rows)
	elseif modeId == "Training" then
		out.Zones = trainingZones(rows)
	end -- any other mode keeps base.Zones (Sky Wars: {})
	return out
end

function MapRows.DecorRows(modeId: string, variant: string): any?
	local decor = (Config.Meta :: any).ArenaDecor
	local base = if decor then decor.Modes[modeId] else nil
	if variant ~= "B" or base == nil then
		return base -- A: the very table Meta.ArenaDecor.Modes holds (ArenaDecor's ROWS.Modes[modeId])
	end
	local rows = MapRows.Rows(modeId, "B")
	if rows == nil or rows.DecorSet ~= "B" then
		return base -- Sky Wars B wears the A set: its keep-out equals the B bounds (C173 Bounds proves it)
	end
	return MapRows.DeriveDecor(modeId, rows, base) -- a new table at each call
end

-- The ServerStorage store holding this variant's decor set: the B store when the variant is B and the mode's B rows
-- say DecorSet "B"; else Meta.ArenaDecor's own (a mode with no B rows gives the A store, never an error).
function MapRows.Store(modeId: string, variant: string): string
	local rows = if variant == "B" then MapRows.Rows(modeId, "B") else nil
	local decor = (Config.Meta :: any).ArenaDecor
	return if rows and rows.DecorSet == "B"
		then Config.MapFit.DecorStore
		elseif decor then decor.StoreName
		else "ArenaDecor"
end

-- The modes whose B rows wear the B store's sets (DecorSet "B"), in the fixed order BedWars, SkyWars, Training.
function MapRows.StoreModes(): { string }
	local out = {}
	for _, modeId in STORE_ORDER do
		local rows = MapRows.Rows(modeId, "B")
		if rows and rows.DecorSet == "B" then
			table.insert(out, modeId)
		end
	end
	return out
end

return MapRows
