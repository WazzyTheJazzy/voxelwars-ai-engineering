--!strict
--[[
	MapHarness (Studio only)
	========================
	Release 4 Wave B and Wave C (scratchpad r4wb/contract.md section 9.6): C173 MapFit, the maps fitted to the movement
	(Config.MapFit.Maps, read through ServerScriptService.Server.MapRows), and C177 MergeSame, Wave C's merged ground
	(VoxelService.FillMerged's boxes) played exactly as the single blocks it stands for. Loaded by MetaHarness either
	way and added to BotHarness the way LoadHarness adds C172 and C174. ServerStorage.VoxelTest's MapMarks counts C173's
	three marks and MergeMarks C177's nine; a mark counts once it passed and its control failed as it must.

	Commands (HarnessCall:Invoke(name, args); JSON back):
	  t173Mark { mark = "Rows" | "Bounds" | "Built", background = true? }
	      one C173 mark, its controls first.
	        Rows    pure: rules R1-R6 and R8-R10 on MapRows.Layout of the B rows (Sky Wars at n = 1..8 over 1,440 ring
	                angles), every control (each must fail its rule with its expected value) and the A rows, which must
	                fail R1 (Training), R2, R3, R4 and R5(f)
	        Bounds  pure: each variant's decor keep-out is its build bounds (R7), the A rows duplicate today's Config,
	                and MapRows.DeriveDecor of the A rows is MetaConfig's keep-out and zones
	        Built   real builds, each closed before the next: Bed Wars at 4 teams (B merged, B unmerged, A), Sky Wars at
	                1, 2 and 8 (A and B, ring angle BUILT_ANGLE), Training A and B (the player's own arena: he must be
	                in the hub), Bed Wars and Sky Wars at 2 on the live pin, and the Bed Wars interlock: the pin, every
	                non-placed record against MapRows.Records, the props, the bounds, the real top under every stand
	                point, and the parts at dress
	  t177Mark { mark = "Off" | "Records" | "Cover" | "Look" | "Sight" | "PlaceBreak" | "Unmerge" | "Clear" | "Client",
	             baseline = { BedWars = { lines, digest }, Training = { lines, digest } }?, background = true? }
	      one C177 mark on Bed Wars B builds (baseline: Off only, the B0 readings of the run sheet's step 2).
	        Off         an A Bed Wars at 4 teams and an A Training: their block-part fingerprints equal B0's
	        Records     at 1-4 teams, a merged and an unmerged build hold the same records, cell for cell
	        Cover       at 1-4 teams, the boxes cover every merged record once, one layer, odd extents, as planned
	        Look        each box looks as a single block of its type
	        Sight       VoxelService.CanSeeRecord on the merged build reads as CanSee on the singles build
	        PlaceBreak  five VoxelService.Request reasons, the same on both builds and as expected
	        Unmerge     Remove, SetBlock and Isolate over a box keep every record and make the right singles
	        Clear       a paced close steps once a Part, and both closes leave nothing
	        Client      the server half (rays at every exposed face cell); its client half comes from t177Client
	  t177Client {}
	      the Client mark's client half, read from the client evidence C177Client (MetaHarness's clientEvidence, posted
	      from TouchActions.Run "State" while the computer-player looks at merged ground): hoverBox, an outline on the
	      hovered cell, and that cell a merged record. It starts no match, so his open match never refuses it
	  t173Report {}, t177Report {}
	      every mark's last result, controls included, and busy
	  tMapPrint { mode = "BedWars" | "Training" }
	      the Off fingerprint of a fresh A build at this script state (a debugging read; never judged)
	  check C173, check C177 (BotHarness's check)
	One mark runs at a time across both checks. A mark that starts matches refuses while any match is open or the bot
	template is not ready, and closes every match it starts in a finally step. A harness fault (the player not back in
	the hub, a second build in another slot) is a refusal, never a FAIL. The only Config writes are bounded, each for one
	start and put back in a finally step: Config.MapFit.Enabled (a Training start), Config.MapFit.Merge.Enabled (Built's
	interlock start) and Config.Scale.Build.Enabled (Clear's unpaced start).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local VoxelCell = require(Shared:WaitForChild("VoxelCell"))
local Theme = require(Shared:WaitForChild("Theme"))
local Blocks = require(Shared:WaitForChild("Blocks"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local MapRows = require(Server:WaitForChild("MapRows"))
local Kit = require(Server:WaitForChild("Kit"))
local Modes = Server:WaitForChild("Modes")
local Services = Server:WaitForChild("Services")
local MatchService = require(Services:WaitForChild("MatchService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local BotService = require(Services:WaitForChild("BotService"))
local BuildBudget = require(Services:WaitForChild("BuildBudget"))
local TrainingService = require(Services:WaitForChild("TrainingService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local ArenaDecor = if Theme.Polish.Enabled
	then require(Services:WaitForChild("ArenaDecor")) :: any
	else nil
local BotNav = require(Server:WaitForChild("Bots"):WaitForChild("BotNav"))
local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any

type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type MarkResult = { pass: boolean, controlFailed: boolean, evidence: string, controls: { string } }
type Half = { pass: boolean, evidence: string }
type Top = { set: { [number]: boolean }, xs: { number }, zs: { number } }
type Env = {
	WoolTarget: number,
	GuaranteeBlocks: number,
	RefillEnabled: boolean,
	IslandChestRadius: number,
	Pins: { [string]: number },
}
type Scan = { gap: number, envelope: number, maxAir: number }
type Opened = { match: any, bots: { any }, closed: boolean }
type Real = { Cell: Vector3, Type: string, Team: string? }
type Cells = { { Cell: Vector3, Type: string } }
type Saved = { fit: boolean, merge: boolean, build: boolean }

-- --- C173 constants and metric (scratchpad r4wb/contract.md section 9.6.3) -------------------------

local B = Config.BLOCK
local WALK_HIT = 9.14 -- studs: C170 KnockPlayer's measured walk hit (pinned by R10's rows)
local SPRINT_HIT = 17.55 -- studs: the measured sprint hit (real input, Bed Wars)
local TIER_S = WALK_HIT + B -- 12.14: a contested stand survives a walk hit
local TIER_H = SPRINT_HIT -- 17.55: a home stand survives a sprint hit
local PICKUP = Config.Modes.BedWars.GeneratorPickupRadius -- 4.5
local KIOSK_REACH = Config.Shop.Range - 2 -- 14 (Brains/BedWars.luau:50; ShopService's prompt)
local CHEST_RANGE = Config.Modes.SkyWars.ChestRange -- 10
local CHEST_REACH = Config.Modes.SkyWars.ChestRange - 2 -- 8 (Brains/SkyWars.luau:28)
local CHEST_DY = 1.1 -- studs: a stand's root (cell centre + 4.1) over a chest Part's centre (one cell up)
local HOLD_REACH = 2 * B -- 6: a copy of Brains/BedWars.luau:56 (HOLD_REACH), the rule R4 judges
local KIOSK_PARTS, GEN_PARTS, HUB_PARTS = 9, 2, 1979 -- calibrated (decision 0): 1,979 + 2,337 = 4,316 measured
local HEADROOM, CEILING = 100, 5000 -- Meta.ArenaDecor BedWars/SkyWars GrowthHeadroom, PartCeiling
local SEARCH = 16 -- cells around a point the nearest-void search covers
local ROTATIONS, DIRECTIONS_N, N_MAX = 1440, 3600, 8
local BUILT_ANGLE = 0.3 -- radians: the Built mark's pinned Sky Wars angle
local function jumpReach(): number -- 13.126 at Gravity 115, JumpHeight 4.3, MaxSpeed 24
	local g, jh = Config.Gameplay.Gravity.Value, Config.Character.JumpHeight
	return Config.Stance.MaxSpeed * (math.sqrt(2 * g * jh) / g + math.sqrt(2 * jh / g))
end
local GAP = jumpReach() + B -- 16.126: a gap longer than a sprint jump plus a block

-- --- The rest of MapHarness's rows -----------------------------------------------------------------

local MAP_CHECK, MERGE_CHECK = "C173", "C177"
-- Kept in one table: the main chunk stays far under Luau's 200 locals.
local K = {
	MAP_COMMAND = "t173Mark",
	MERGE_COMMAND = "t177Mark",
	MAP_MARKS = { "Rows", "Bounds", "Built" },
	MERGE_MARKS = {
		"Off",
		"Records",
		"Cover",
		"Look",
		"Sight",
		"PlaceBreak",
		"Unmerge",
		"Clear",
		"Client",
	},
	FAULT = "harness fault: ", -- an error with this prefix is a refusal, not a FAIL
	PURE_MARKS = { Rows = true, Bounds = true } :: { [string]: boolean }, -- they start no match
	POLL = 0.1,
	LOBBY_WAIT = 5, -- seconds for the player to be back in the hub (ArenaHarness.luau:122 and :405-411's rule)
	CLEAR_WAIT = 30, -- seconds for a closed arena's paced clear
	START_WAIT = Config.Bots.Harness.StartWaitSeconds :: number,
	SETTLE = 0.3, -- seconds after a character is moved
	REQUEST_GAP = 0.25, -- seconds between PlaceBreak's requests (under MaxBlockActionsPerSecond)
	RING_YIELD = 60, -- Sky Wars rotations between the Rows mark's yields
	KEY_STRIDE = 65536, -- a 2D cell key: x * KEY_STRIDE + z
	SHOWN = 6, -- differences kept in an evidence line
	TEAMS_FULL = 4, -- Bed Wars' four teams (Config.Modes.BedWars.MaxTeams)
	SKY_BUILT = { 1, 2, 8 }, -- Built's Sky Wars sizes
	PRACTICE_TEAM = "Practice", -- Modes/Training.luau:51: the practice bed's team (Layout's Team 0)
	STAND_HEIGHT = B / 2 + 2.6, -- a root over a cell centre (Match.StandOn; ArenaHarness.luau:132)
	HEAD_RISE = 1.5, -- C177 Sight's head over a stand's root
	-- Sight's own rays: MapHarness's copies of VoxelService.luau:51-52 (FACE_OFFSET, LINE_OF_SIGHT_REACH), and its
	-- FACE_NORMALS in VoxelService's order.
	FACE_OFFSET = 0.49,
	LINE_OF_SIGHT_REACH = 1.02,
	FACE_NORMALS = {
		Vector3.xAxis,
		-Vector3.xAxis,
		Vector3.yAxis,
		-Vector3.yAxis,
		Vector3.zAxis,
		-Vector3.zAxis,
	},
	SEAM_STUDS = 0.01, -- a hit this near a cell plane in its face may name either cell (wavec R2)
	SIGHT_DRAWS = 50,
	SIGHT_SEED = 177,
	CLIENT_PAST = 0.004, -- studs: the Client control's hit past a box's +X edge
	WOOL = "Wool",
	WOOL_GIVEN = 16,
	PLACE_EXPECT = { "ok", "ok", "exists", "los", "rule" },
	LOOK_CELL = Vector3.new(0, 20, 0), -- an empty local cell for Look's reference singles
	MERGE_TYPES = { "Grass", "Dirt", "Stone" },
	DECOR_TIER_ATTRIBUTE = "DecorTier", -- ArenaDecor.luau:83
	BW_SET_BASE = 36, -- the A Bed Wars set's Full parts, 36 + 30t (world/91_arena_bedwars.luau:18)
	BW_SET_TEAM = 30,
	BW_CORE_BASE = 32, -- and its Core parts, 32 + 20t
	BW_CORE_TEAM = 20,
	SW_SET_FULL = 116, -- world/92_arena_skywars.luau:5
	CAGE_PARTS = 34,
	TREE_PARTS = 4,
	MERGED = { MapFit = "B", MapMerge = true },
	UNMERGED = { MapFit = "B", MapMerge = false },
	A_MAP = { MapFit = "A" },
	PIN_ROWS = { -- R10: the rows 9.14 and 17.55 were measured at
		{ name = "BLOCK", want = 3 },
		{ name = "WalkSpeed", want = 16 },
		{ name = "JumpHeight", want = 4.3 },
		{ name = "SprintMult", want = 1.3 },
		{ name = "MaxSpeed", want = 24 },
		{ name = "Gravity", want = 115 },
		{ name = "Horizontal", want = 30 },
		{ name = "Vertical", want = 26 },
		{ name = "SprintBonus", want = 26 },
		{ name = "KeepOld", want = 0.5 },
		{ name = "AirKeepPerSecond", want = 0.15 },
		{ name = "MinHoldSeconds", want = 0.08 },
		{ name = "MaxHoldSeconds", want = 0.45 },
	} :: { { name: string, want: number } },
}

local MapHarness = {}

local handlers: { [string]: Handler } = {}
local mapMarks: { [string]: (args: { [string]: any }) -> MarkResult } = {}
local mergeMarks: { [string]: (args: { [string]: any }) -> MarkResult } = {}
local results: { [string]: { [string]: MarkResult } } = { [MAP_CHECK] = {}, [MERGE_CHECK] = {} }
local refusals: { [string]: { [string]: string } } = { [MAP_CHECK] = {}, [MERGE_CHECK] = {} }
local clientHalf: Half? = nil
local busy: string? = nil
local busyCheck: string? = nil
local busyMark: string? = nil
local scanCache: { [string]: Scan } = {}
local clientEvidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local initialized = false

-- --- Helpers -----------------------------------------------------------------------------------------

local function waitFor(seconds: number, pred: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if pred() then
			return true
		end
		task.wait(K.POLL)
	end
	return pred()
end

local function f2(n: number): string
	return string.format("%.2f", n)
end

local function near(value: number, want: number): boolean
	return math.abs(value - want) <= 0.01
end

local function modeOf(id: string): any
	local mode = require(Modes:WaitForChild(id)) :: any
	assert(type(mode) == "table" and mode.Id == id, "Modes." .. id .. " is not that mode")
	return mode
end

local function rowsOf(modeId: string, variant: string): any
	return assert(
		MapRows.Rows(modeId, variant),
		"no Config.MapFit rows for " .. modeId .. " " .. variant
	)
end

local function withField(rows: any, field: string, value: any): any
	local copy = table.clone(rows)
	copy[field] = value
	return copy
end

local function islandNamed(layout: MapRows.Layout, name: string): MapRows.Island
	for _, island in layout.Islands do
		if island.Name == name then
			return island
		end
	end
	error("the layout has no island " .. name)
end

-- An island like `island`, centred on the arena origin: Sky Wars' rules judge one island alone.
local function atOrigin(island: MapRows.Island): MapRows.Island
	return {
		Name = island.Name,
		Centre = Vector3.zero,
		Radius = island.Radius,
		Depth = island.Depth,
		Top = island.Top,
		Under = island.Under,
	}
end

-- The rule inputs (section 9.6.3), read once per mark from Config; controls clone this, never write Config.
local function readEnv(): Env
	local rows: any = Config
	local knock = rows.Gameplay.Knockback
	return {
		WoolTarget = rows.Bots.BedWars.WoolTarget,
		GuaranteeBlocks = rows.Modes.SkyWars.Guarantee.Blocks,
		RefillEnabled = rows.Gameplay.Refill.Enabled,
		IslandChestRadius = rows.Bots.SkyWars.IslandChestRadius,
		Pins = {
			BLOCK = rows.BLOCK,
			WalkSpeed = rows.Character.WalkSpeed,
			JumpHeight = rows.Character.JumpHeight,
			SprintMult = rows.Stance.SprintMult,
			MaxSpeed = rows.Stance.MaxSpeed,
			Gravity = rows.Gameplay.Gravity.Value,
			Horizontal = knock.Horizontal,
			Vertical = knock.Vertical,
			SprintBonus = knock.SprintBonus,
			KeepOld = knock.KeepOld,
			AirKeepPerSecond = knock.AirKeepPerSecond,
			MinHoldSeconds = knock.MinHoldSeconds,
			MaxHoldSeconds = knock.MaxHoldSeconds,
		},
	}
end

-- --- Geometry (arena-local cells, Y ignored; section 9.6.3) -----------------------------------------

local function ck(x: number, z: number): number
	return x * K.KEY_STRIDE + z
end

local function newTop(): Top
	return { set = {}, xs = {}, zs = {} }
end

local function addTop(top: Top, x: number, z: number)
	local key = ck(x, z)
	if not top.set[key] then
		top.set[key] = true
		table.insert(top.xs, x)
		table.insert(top.zs, z)
	end
end

-- Every cell Kit.IslandPick fills for the island, in VoxelService.Fill's order (x, then y, then z).
local function cellsOf(island: MapRows.Island): Cells
	local c = island.Centre
	local lo, hi, pick =
		Kit.IslandPick(c.X, c.Y, c.Z, island.Radius, island.Top, island.Under, island.Depth)
	local out: Cells = {}
	for x = lo.X, hi.X do
		for y = lo.Y, hi.Y do
			for z = lo.Z, hi.Z do
				local cell = Vector3.new(x, y, z)
				local id = pick(cell)
				if id then
					table.insert(out, { Cell = cell, Type = id })
				end
			end
		end
	end
	return out
end

-- topOf(island): the x, z of Kit.IslandPick's cells on the island's top layer (y == Centre.Y).
local function topOf(island: MapRows.Island): Top
	local c = island.Centre
	local lo, hi, pick =
		Kit.IslandPick(c.X, c.Y, c.Z, island.Radius, island.Top, island.Under, island.Depth)
	local top = newTop()
	for x = lo.X, hi.X do
		for z = lo.Z, hi.Z do
			if pick(Vector3.new(x, c.Y, z)) ~= nil then
				addTop(top, x, z)
			end
		end
	end
	return top
end

-- Studs from (px, pz) to the nearest square not in `top`, over SEARCH cells around it (decision's metric D2).
local function nearestVoid(top: Top, px: number, pz: number): number
	local best = math.huge
	local cx, cz = math.round(px), math.round(pz)
	for x = cx - SEARCH, cx + SEARCH do
		for z = cz - SEARCH, cz + SEARCH do
			if not top.set[ck(x, z)] then
				local dx = math.max(0, math.abs(px - x) - 0.5)
				local dz = math.max(0, math.abs(pz - z) - 0.5)
				best = math.min(best, math.sqrt(dx * dx + dz * dz))
			end
		end
	end
	return best * B
end

local function centreVoid(island: MapRows.Island): number
	return nearestVoid(topOf(island), island.Centre.X, island.Centre.Z)
end

-- Closest approach in studs, square to square, between `a` and `b` moved by (ox, oz); 0 when they touch or overlap.
local function gapBetween(a: Top, b: Top, ox: number, oz: number): number
	local best = math.huge
	for i = 1, #a.xs do
		local ax, az = a.xs[i], a.zs[i]
		for j = 1, #b.xs do
			local dx = math.max(0, math.abs(b.xs[j] + ox - ax) - 1)
			local dz = math.max(0, math.abs(b.zs[j] + oz - az) - 1)
			best = math.min(best, dx * dx + dz * dz)
		end
		if best == 0 then
			return 0
		end
	end
	return math.sqrt(best) * B
end

local function memoGap(memo: { [number]: number }, a: Top, b: Top, ox: number, oz: number): number
	local key = ck(ox, oz)
	local known = memo[key]
	if known then
		return known
	end
	local value = gapBetween(a, b, ox, oz)
	memo[key] = value
	return value
end

-- rim(top): the cells with a 4-neighbour outside it.
local function rimOf(top: Top): Top
	local rim = newTop()
	local set = top.set
	for i = 1, #top.xs do
		local x, z = top.xs[i], top.zs[i]
		if
			not (
				set[ck(x + 1, z)]
				and set[ck(x - 1, z)]
				and set[ck(x, z + 1)]
				and set[ck(x, z - 1)]
			)
		then
			addTop(rim, x, z)
		end
	end
	return rim
end

-- air(union, from, to): BotNav.LineCells(from, to) cells not on the union.
local function air(
	onUnion: (number, number) -> boolean,
	fx: number,
	fz: number,
	tx: number,
	tz: number
): number
	local n = 0
	for _, cell in BotNav.LineCells(Vector3.new(fx, 0, fz), Vector3.new(tx, 0, tz)) do
		if not onUnion(cell.X, cell.Z) then
			n += 1
		end
	end
	return n
end

local function cheb(ax: number, az: number, bx: number, bz: number): number
	return math.max(math.abs(ax - bx), math.abs(az - bz))
end

local function dist(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2) * B
end

-- --- C173 rules: pure functions of the rows (and env) -----------------------------------------------

local Rule = {}

-- The Sky Wars island the rules judge alone, at the origin, and the centre island (Layout's own rows).
function Rule.skyIslands(rows: any): (MapRows.Island, MapRows.Island)
	local layout = MapRows.Layout("SkyWars", rows, 1, 0)
	return atOrigin(layout.Teams[1].Island), islandNamed(layout, "Centre")
end

-- Every Sky Wars ring the rules scan, n = nFrom..nTo and angles k / ROTATIONS * pi, yielding every K.RING_YIELD
-- rotations: the smallest island-centre and island-island rim gap, the envelope and the largest air count from an
-- island centre to (0, 0) over the union of the tops. Kept per ring (the fields that place the islands), so a control
-- that changes only bounds or BridgeMinBlocks reads the same scan.
function Rule.skyScan(rows: any, nFrom: number, nTo: number): Scan
	local key = string.format(
		"%s|%s|%s|%s|%s|%s|%s|%d|%d",
		tostring(rows.IslandRadius),
		tostring(rows.IslandDepth),
		tostring(rows.CentreRadius),
		tostring(rows.CentreDepth),
		tostring(rows.RingFixed),
		tostring(rows.RingGapBlocks),
		tostring(rows.CentreGapBlocks),
		nFrom,
		nTo
	)
	local known = scanCache[key]
	if known then
		return known
	end
	local islandAlone, centreIsland = Rule.skyIslands(rows)
	local island, centre = topOf(islandAlone), topOf(centreIsland)
	local islandRim, centreRim = rimOf(island), rimOf(centre)
	local memoCentre: { [number]: number } = {}
	local memoPair: { [number]: number } = {}
	local scan: Scan = { gap = math.huge, envelope = 0, maxAir = 0 }
	local turns = 0
	for n = nFrom, nTo do
		for k = 0, ROTATIONS - 1 do
			local points = MapRows.Ring(n, rows, k / ROTATIONS * math.pi)
			local function onUnion(x: number, z: number): boolean
				if centre.set[ck(x, z)] then
					return true
				end
				for _, q in points do
					if island.set[ck(x - q.X, z - q.Z)] then
						return true
					end
				end
				return false
			end
			for i, p in points do
				scan.gap = math.min(scan.gap, memoGap(memoCentre, centreRim, islandRim, p.X, p.Z))
				for j = i + 1, #points do
					local q = points[j]
					scan.gap = math.min(
						scan.gap,
						memoGap(memoPair, islandRim, islandRim, q.X - p.X, q.Z - p.Z)
					)
				end
				scan.envelope = math.max(
					scan.envelope,
					math.max(math.abs(p.X), math.abs(p.Z)) + rows.IslandRadius
				)
				scan.maxAir = math.max(scan.maxAir, air(onUnion, p.X, p.Z, 0, 0))
			end
			turns += 1
			if turns % K.RING_YIELD == 0 then
				task.wait()
			end
		end
	end
	scanCache[key] = scan
	return scan
end

-- R1 Gap: Bed Wars at 4 teams, every pair of distinct islands (full tops).
function Rule.gapBedWars(rows: any): number
	local layout = MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0)
	local tops: { Top } = {}
	for _, island in layout.Islands do
		table.insert(tops, topOf(island))
	end
	local best = math.huge
	for i = 1, #tops do
		for j = i + 1, #tops do
			best = math.min(best, gapBetween(tops[i], tops[j], 0, 0))
		end
	end
	return best
end

-- R1 Gap: Training's main island to the void isle.
function Rule.gapTraining(rows: any): number
	local layout = MapRows.Layout("Training", rows, 1, 0)
	return gapBetween(topOf(islandNamed(layout, "Main")), topOf(islandNamed(layout, "Void")), 0, 0)
end

-- R2 Island centre: each island's centre on its own top.
function Rule.centres(modeId: string, rows: any): { number }
	if modeId == "BedWars" then
		local layout = MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0)
		return {
			centreVoid(layout.Teams[1].Island),
			centreVoid(islandNamed(layout, "Centre")),
			centreVoid(islandNamed(layout, "Diamond1")),
		}
	elseif modeId == "SkyWars" then
		local island, centre = Rule.skyIslands(rows)
		return { centreVoid(island), centreVoid(centre) }
	end
	return { centreVoid(islandNamed(MapRows.Layout("Training", rows, 1, 0), "Main")) }
end

-- R3 Home: Bed Wars team 1's spawn, both bed halves, Iron, Gold and kiosk on its top and the emeralds on the
-- centre's; Training's spawn on the main top.
function Rule.homes(modeId: string, rows: any): { number }
	local out: { number } = {}
	if modeId == "BedWars" then
		local layout = MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0)
		local team = layout.Teams[1]
		local top = topOf(team.Island)
		local points: { Vector3 } = {
			team.Spawn,
			team.Beds[1],
			team.Beds[2],
			team.Iron :: Vector3,
			team.Gold :: Vector3,
			team.Kiosk :: Vector3,
		}
		for _, p in points do
			table.insert(out, nearestVoid(top, p.X, p.Z))
		end
		local centre = topOf(islandNamed(layout, "Centre"))
		for _, pad in layout.Pads do
			if pad.Resource == "Emerald" then
				table.insert(out, nearestVoid(centre, pad.Cell.X, pad.Cell.Z))
			end
		end
	else
		local layout = MapRows.Layout("Training", rows, 1, 0)
		local spawn = layout.Teams[1].Spawn
		table.insert(out, nearestVoid(topOf(islandNamed(layout, "Main")), spawn.X, spawn.Z))
	end
	return out
end

local function lowest(values: { number }): number
	local best = math.huge
	for _, v in values do
		best = math.min(best, v)
	end
	return best
end

-- R4 (i): the diamond pad (the diamond island's centre) on its top.
function Rule.diamondPad(rows: any): number
	return centreVoid(islandNamed(MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0), "Diamond1"))
end

-- R4 (ii): the Sky Wars centre chests on the centre top (the lowest).
function Rule.centreChests(rows: any): number
	local _, centreIsland = Rule.skyIslands(rows)
	local top = topOf(centreIsland)
	local best = math.huge
	for _, c in rows.CentreChests do
		best = math.min(best, nearestVoid(top, c.X, c.Z))
	end
	return best
end

-- R4 (iii): the island chest over DIRECTIONS_N directions: the tier-S top cells, the worst use-stand (studs, 3D
-- with CHEST_DY; math.huge without a tier-S cell) and the directions whose chest cell is off the top.
function Rule.chestStand(rows: any): (number, number, number)
	local island = Rule.skyIslands(rows)
	local top = topOf(island)
	local tierX: { number }, tierZ: { number } = {}, {}
	for i = 1, #top.xs do
		if nearestVoid(top, top.xs[i], top.zs[i]) >= TIER_S then
			table.insert(tierX, top.xs[i])
			table.insert(tierZ, top.zs[i])
		end
	end
	local worst, off = 0, 0
	for i = 0, DIRECTIONS_N - 1 do
		local a = i / DIRECTIONS_N * 2 * math.pi
		local cx = math.round(math.cos(a) * rows.ChestOffset)
		local cz = math.round(math.sin(a) * rows.ChestOffset)
		if not top.set[ck(cx, cz)] then
			off += 1
		end
		local use = math.huge
		for j = 1, #tierX do
			use = math.min(use, math.sqrt(dist(tierX[j], tierZ[j], cx, cz) ^ 2 + CHEST_DY ^ 2))
		end
		worst = math.max(worst, use)
	end
	return #tierX, worst, off
end

-- R4 (iv): every point a holding Bed Wars bot can stop at (from a top cell within KIOSK_REACH of the kiosk, or the
-- Iron pad: the start itself within HOLD_REACH of the spawn, else 3.2..6.0 studs from the spawn toward it): the
-- smallest nearest-void and the smallest distance to a pad.
function Rule.holdStops(rows: any): (number, number)
	local team = MapRows.Layout("BedWars", rows, 1, 0).Teams[1]
	local top = topOf(team.Island)
	local spawn, kiosk = team.Spawn, team.Kiosk :: Vector3
	local iron, gold = team.Iron :: Vector3, team.Gold :: Vector3
	local startX: { number }, startZ: { number } = {}, {}
	for i = 1, #top.xs do
		if dist(top.xs[i], top.zs[i], kiosk.X, kiosk.Z) <= KIOSK_REACH then
			table.insert(startX, top.xs[i])
			table.insert(startZ, top.zs[i])
		end
	end
	table.insert(startX, iron.X)
	table.insert(startZ, iron.Z)
	local worst, pad = math.huge, math.huge
	local function stop(x: number, z: number)
		worst = math.min(worst, nearestVoid(top, x, z))
		pad = math.min(pad, dist(x, z, iron.X, iron.Z), dist(x, z, gold.X, gold.Z))
	end
	for i = 1, #startX do
		local sx, sz = startX[i], startZ[i]
		local d = dist(sx, sz, spawn.X, spawn.Z)
		if d <= HOLD_REACH then
			stop(sx, sz)
		else
			for k = 32, 60 do
				local studs = k / 10
				stop(
					spawn.X + (sx - spawn.X) / (d / B) * (studs / B),
					spawn.Z + (sz - spawn.Z) / (d / B) * (studs / B)
				)
			end
		end
	end
	return worst, pad
end

-- R5 (a)-(e), on the rows' island axes (X out, Z across), and the lateral of (d) in studs.
function Rule.layoutClauses(rows: any): { [string]: any }
	local s, bedA, bedB = rows.Spawn :: Vector3, rows.BedA :: Vector3, rows.BedB :: Vector3
	local iron, gold, kiosk = rows.Iron :: Vector3, rows.Gold :: Vector3, rows.Kiosk :: Vector3
	local beds = { bedA, bedB }
	local a = dist(iron.X, iron.Z, s.X, s.Z) > PICKUP and dist(gold.X, gold.Z, s.X, s.Z) > PICKUP
	local b, c = true, true
	for _, p in { s, iron, gold, kiosk } do
		for _, bed in beds do
			if cheb(p.X, p.Z, bed.X, bed.Z) <= 1 then
				b = false
			end
		end
	end
	for _, p in { s, kiosk } do
		for _, bed in beds do
			if cheb(p.X, p.Z, bed.X, bed.Z) < 3 then
				c = false
			end
		end
	end
	local nearer = if dist(bedA.X, bedA.Z, s.X, s.Z) <= dist(bedB.X, bedB.Z, s.X, s.Z)
		then bedA
		else bedB
	local lx, lz = iron.X - s.X, iron.Z - s.Z
	local length = math.sqrt(lx * lx + lz * lz)
	local vx, vz = nearer.X - s.X, nearer.Z - s.Z
	local lateral = math.abs(vx * lz - vz * lx) / length * B
	local along = (vx * lx + vz * lz) / length
	local d = lateral < B / 2 and along > 0 and along < length
	local e = bedA.X - s.X == 3
		and bedA.Z - s.Z == 0
		and bedB.X - s.X == 3
		and bedB.Z - s.Z == 1
		and iron.X - s.X == 5
		and iron.Z - s.Z == 0
	local function letter(v: boolean): string
		return if v then "T" else "F"
	end
	return {
		pass = a and b and c and d and e,
		vector = letter(a) .. letter(b) .. letter(c) .. letter(d) .. letter(e),
		lateral = lateral,
	}
end

-- R5 (f): directions (of DIRECTIONS_N) whose tree is off the island's top, on the chest cell, or within Chebyshev 1
-- of the cage column.
function Rule.treeFaults(rows: any): number
	local top = topOf((Rule.skyIslands(rows)))
	local bad = 0
	for i = 0, DIRECTIONS_N - 1 do
		local a = i / DIRECTIONS_N * 2 * math.pi
		local tx = -math.round(math.sin(a) * rows.TreeOffset)
		local tz = math.round(math.cos(a) * rows.TreeOffset)
		local cx = math.round(math.cos(a) * rows.ChestOffset)
		local cz = math.round(math.sin(a) * rows.ChestOffset)
		if not top.set[ck(tx, tz)] or (tx == cx and tz == cz) or cheb(tx, tz, 0, 0) < 2 then
			bad += 1
		end
	end
	return bad
end

-- R5c4 (real): today's tree, one island on the ring of RingFixed over ROTATIONS angles, inside the cage footprint.
function Rule.treeInCage(rows: any): number
	local inCage = 0
	for k = 0, ROTATIONS - 1 do
		local p = Kit.Ring(1, rows.RingFixed, k / ROTATIONS * math.pi)[1]
		local length = math.sqrt(p.X * p.X + p.Z * p.Z)
		local ox, oz = p.X / length, p.Z / length
		local tx, tz = -math.round(oz * rows.TreeOffset), math.round(ox * rows.TreeOffset)
		if cheb(tx, tz, 0, 0) <= 1 then
			inCage += 1
		end
		if (k + 1) % K.RING_YIELD == 0 then
			task.wait()
		end
	end
	return inCage
end

-- R6 Contain: every Records(Layout) cell inside BuildMin..BuildMax. Cells outside, the extent (the largest |x| or
-- |z|) and the bound it must keep (the smallest side of the bounds).
function Rule.contain(layout: MapRows.Layout): (number, number, number)
	local lo, hi = layout.BuildMin, layout.BuildMax
	local outside, extent = 0, 0
	for _, record in MapRows.Records(layout) do
		local c = record.Cell
		if c.X < lo.X or c.X > hi.X or c.Y < lo.Y or c.Y > hi.Y or c.Z < lo.Z or c.Z > hi.Z then
			outside += 1
		end
		extent = math.max(extent, math.abs(c.X), math.abs(c.Z))
	end
	return outside, extent, math.min(hi.X, hi.Z, -lo.X, -lo.Z)
end

-- R6 for Sky Wars: the envelope over every n and angle against the bounds, the depths and the cage roof.
function Rule.containSky(rows: any): (boolean, number, number)
	local envelope = Rule.skyScan(rows, 1, N_MAX).envelope
	local lo, hi = rows.BuildMin :: Vector3, rows.BuildMax :: Vector3
	local bound = math.min(hi.X, hi.Z, -lo.X, -lo.Z)
	local ok = envelope <= bound
		and -rows.IslandDepth >= lo.Y
		and -rows.CentreDepth >= lo.Y
		and rows.CageY + 3 <= hi.Y
	return ok, envelope, bound
end

-- Kit.IslandPick's cells VoxelService.FillMerged merges (Config.MapFit.Merge.Blocks, no FrontFace, opaque).
local function mergeCellsOf(island: MapRows.Island): Cells
	local merge = Config.MapFit.Merge
	local out: Cells = {}
	for _, row in cellsOf(island) do
		local def = Blocks[row.Type]
		if
			merge.Blocks[row.Type]
			and def
			and def.FrontFace == nil
			and (def.Transparency or 0) == 0
		then
			table.insert(out, row)
		end
	end
	return out
end

local function boxesOf(island: MapRows.Island): number
	return #VoxelService.MergePlan(mergeCellsOf(island), Config.MapFit.Merge.TileParity)
end

local function countOf(map: { [string]: any }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

-- R8 Part budget, Bed Wars at t teams: hub + map parts (merged boxes, or one Part a record) + generators + kiosks + the
-- set's parts + headroom.
function Rule.budgetBedWars(rows: any, teams: number, merged: boolean, setParts: number): number
	local layout = MapRows.Layout("BedWars", rows, teams, 0)
	local mapParts: number
	if merged then
		mapParts = teams * boxesOf(layout.Teams[1].Island)
			+ boxesOf(islandNamed(layout, "Centre"))
			+ 4 * boxesOf(islandNamed(layout, "Diamond1"))
			+ 2 * teams
	else
		mapParts = countOf(MapRows.Records(layout))
	end
	return HUB_PARTS
		+ mapParts
		+ GEN_PARTS * (2 * teams + 6)
		+ KIOSK_PARTS * teams
		+ setParts
		+ HEADROOM
end

-- R8 Part budget, Sky Wars at n: each island with its chest, tree and cage, the centre with its chests and pillar.
function Rule.budgetSkyWars(rows: any, n: number): number
	local island, centre = Rule.skyIslands(rows)
	return HUB_PARTS
		+ n * (#cellsOf(island) + 1 + K.TREE_PARTS + K.CAGE_PARTS)
		+ #cellsOf(centre)
		+ #rows.CentreChests
		+ rows.PillarHeight
		+ K.SW_SET_FULL
		+ HEADROOM
end

local function mergedPin(): boolean
	local merge = Config.MapFit.Merge
	return merge.Enabled and merge.Modes.BedWars == true
end

-- R9: the longest Bed Wars bot route over the union of every top at 4 teams.
function Rule.route(rows: any): number
	local layout = MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0)
	local union = newTop()
	for _, island in layout.Islands do
		local top = topOf(island)
		for i = 1, #top.xs do
			addTop(union, top.xs[i], top.zs[i])
		end
	end
	local function onUnion(x: number, z: number): boolean
		return union.set[ck(x, z)] == true
	end
	local team = layout.Teams[1]
	local kiosk, iron = team.Kiosk :: Vector3, team.Iron :: Vector3
	local out = math.max(
		air(onUnion, team.Spawn.X, team.Spawn.Z, 0, 0),
		air(onUnion, kiosk.X, kiosk.Z, 0, 0),
		air(onUnion, iron.X, iron.Z, 0, 0)
	)
	local leg = 0
	for j = 2, #layout.Teams do
		local spawn = layout.Teams[j].Spawn
		leg = math.max(leg, air(onUnion, 0, 0, spawn.X, spawn.Z))
	end
	return out + leg
end

-- R9: the worst 3D studs from the landed bot (the island centre) to its chest, over DIRECTIONS_N directions.
function Rule.chestReach(rows: any): number
	local worst = 0
	for i = 0, DIRECTIONS_N - 1 do
		local a = i / DIRECTIONS_N * 2 * math.pi
		local cx = math.round(math.cos(a) * rows.ChestOffset)
		local cz = math.round(math.sin(a) * rows.ChestOffset)
		worst = math.max(worst, math.sqrt((math.sqrt(cx * cx + cz * cz) * B) ^ 2 + CHEST_DY ^ 2))
	end
	return worst
end

function Rule.pins(env: Env): number
	local equal = 0
	for _, row in K.PIN_ROWS do
		if env.Pins[row.name] == row.want then
			equal += 1
		end
	end
	return equal
end

-- --- C173 Rows (section 9.6.4) -----------------------------------------------------------------------

mapMarks.Rows = function(): MarkResult
	table.clear(scanCache)
	local env = readEnv()
	local bw, sw, tr = rowsOf("BedWars", "B"), rowsOf("SkyWars", "B"), rowsOf("Training", "B")
	local bwA, swA, trA = rowsOf("BedWars", "A"), rowsOf("SkyWars", "A"), rowsOf("Training", "A")
	local lines: { string } = {}
	local broken: { string } = {}
	local held = 0
	local function control(id: string, failed: boolean, value: string, equal: boolean, want: string)
		local ok = failed and equal
		if ok then
			held += 1
		else
			table.insert(broken, string.format("CONTROL BROKEN: %s %s (want %s)", id, value, want))
		end
		table.insert(
			lines,
			string.format(
				"%s %s: %s (want %s)%s",
				id,
				if ok then "failed as expected" else "BROKEN",
				value,
				want,
				if failed then "" else ", the rule passed"
			)
		)
	end

	-- The A rows (the real-map controls): R1 (Training), R2, R3, R4 and R5(f) must each fail.
	local gapA = Rule.gapTraining(trA)
	local centresA: { number } = {}
	for _, pair in { { "BedWars", bwA }, { "SkyWars", swA }, { "Training", trA } } :: { { any } } do
		for _, v in Rule.centres(pair[1], pair[2]) do
			table.insert(centresA, v)
		end
	end
	local homesA = Rule.homes("BedWars", bwA)
	table.insert(homesA, Rule.homes("Training", trA)[1])
	local homesBedWarsA = lowest(Rule.homes("BedWars", bwA))
	local diamondA, chestsA = Rule.diamondPad(bwA), Rule.centreChests(swA)
	local tierA, useA, offA = Rule.chestStand(swA)
	local holdA, padA = Rule.holdStops(bwA)
	local treeA = Rule.treeFaults(swA)
	local aRules = {
		{ "R1", gapA > GAP },
		{ "R2", lowest(centresA) >= TIER_S },
		{ "R3", lowest(homesA) >= TIER_H },
		{
			"R4",
			diamondA >= TIER_S
				and chestsA >= TIER_S
				and offA == 0
				and useA <= CHEST_RANGE
				and holdA >= TIER_S
				and padA > PICKUP,
		},
		{ "R5f", treeA == 0 },
	}
	local aFailed, aPassed = {}, {}
	for _, row in aRules :: { { any } } do
		table.insert(if row[2] then aPassed else aFailed, row[1])
	end

	-- Controls (run first): each fails its rule with its expected value.
	control("R1c1", not (gapA > GAP), f2(gapA), near(gapA, 6), "6.00")
	local v = Rule.gapTraining(withField(tr, "VoidGap", 5))
	control("R1c2", not (v > GAP), f2(v), near(v, 15), "15.00")
	v = Rule.skyScan(withField(sw, "CentreGapBlocks", -100), 2, 5).gap
	control("R1c3", not (v > GAP), f2(v), near(v, 0), "0.00")
	v = Rule.gapBedWars(withField(bw, "IslandDistance", 23))
	control("R1c4", not (v > GAP), f2(v), near(v, 15), "15.00")
	v = lowest(Rule.centres("SkyWars", swA))
	control("R2c1", v < TIER_S, f2(v), near(v, 8.75), "8.75")
	v = lowest(Rule.centres("SkyWars", withField(sw, "IslandRadius", 4)))
	control("R2c2", v < TIER_S, f2(v), near(v, 11.42), "11.42")
	control("R3c1", homesBedWarsA < TIER_H, f2(homesBedWarsA), near(homesBedWarsA, 2.12), "2.12")
	v = lowest(Rule.homes("BedWars", withField(bw, "Kiosk", Vector3.new(-1, 0, -3))))
	control("R3c2", v < TIER_H, f2(v), near(v, 17.10), "17.10")
	control("R4c1", chestsA < TIER_S, f2(chestsA), near(chestsA, 8.75), "8.75")
	control("R4c2", holdA < TIER_S or padA <= PICKUP, f2(holdA), near(holdA, 11.10), "11.10")
	control(
		"R4c3",
		not (offA == 0 and useA <= CHEST_RANGE),
		string.format("tier-S cells %d, use-stand %s", tierA, f2(useA)),
		tierA == 0 and useA == math.huge,
		"tier-S cells 0, use-stand inf"
	)
	do
		local tierC, useC, offC = Rule.chestStand(withField(sw, "ChestOffset", 5))
		control(
			"R4c4",
			not (offC == 0 and useC <= CHEST_RANGE),
			string.format(
				"use-stand %s, off the island in %d of %d (tier-S %d)",
				f2(useC),
				offC,
				DIRECTIONS_N,
				tierC
			),
			near(useC, 15.04) and offC == 44,
			"use-stand 15.04, off the island in 44 of 3600"
		)
	end
	local clauseControls = {
		{
			"R5c1",
			{
				Spawn = Vector3.new(0, 0, 0),
				BedA = Vector3.new(1, 0, 0),
				BedB = Vector3.new(1, 0, 1),
				Iron = Vector3.new(2, 0, 0),
				Gold = Vector3.new(0, 0, 2),
				Kiosk = Vector3.new(0, 0, -2),
			},
			"TFFTF",
			0,
		},
		{ "R5c2", { Spawn = Vector3.new(-2, 0, 0), Kiosk = Vector3.new(-1, 0, -2) }, "TTFTF", 0 },
		{ "R5c3", { Iron = Vector3.new(1, 0, -2), Gold = Vector3.new(2, 0, 0) }, "TTTFF", 4.02 },
	}
	for _, row in clauseControls :: { { any } } do
		local rows = table.clone(bw)
		for field, value in row[2] do
			rows[field] = value
		end
		local clauses = Rule.layoutClauses(rows)
		control(
			row[1],
			not clauses.pass,
			string.format("(a,b,c,d,e) %s, lateral %s", clauses.vector, f2(clauses.lateral)),
			clauses.vector == row[3] and near(clauses.lateral, row[4]),
			string.format("%s, lateral %s", row[3], f2(row[4]))
		)
	end
	do
		local inCage = Rule.treeInCage(swA)
		control(
			"R5c4",
			inCage > 0,
			string.format("inside the cage in %d of %d", inCage, ROTATIONS),
			inCage == 122,
			"122 of 1440"
		)
	end
	do
		local rows = withField(
			withField(sw, "BuildMin", Vector3.new(-33, -12, -33)),
			"BuildMax",
			Vector3.new(33, 30, 33)
		)
		local ok, envelope, bound = Rule.containSky(rows)
		control(
			"R6c1",
			not ok,
			string.format("envelope %d > %d", envelope, bound),
			envelope == 34,
			"34 > 33"
		)
	end
	do
		local rows = withField(
			withField(bw, "BuildMin", Vector3.new(-43, -12, -43)),
			"BuildMax",
			Vector3.new(43, 24, 43)
		)
		local outside, extent, bound =
			Rule.contain(MapRows.Layout("BedWars", rows, K.TEAMS_FULL, 0))
		control(
			"R6c2",
			outside > 0,
			string.format("%d > %d (%d cells outside)", extent, bound, outside),
			extent == 44,
			"44 > 43"
		)
	end
	v = Rule.budgetBedWars(bw, 3, false, K.BW_CORE_BASE + K.BW_CORE_TEAM * 3)
	control("R8c1", v > CEILING, string.format("%d > %d", v, CEILING), v == 6304, "6304 > 5000")
	v = Rule.budgetSkyWars(withField(sw, "IslandDepth", 3), N_MAX)
	control("R8c2", v > CEILING, string.format("%d > %d", v, CEILING), v == 5039, "5039 > 5000")
	do
		local rows = withField(sw, "BridgeMinBlocks", 12)
		local maxAir = Rule.skyScan(rows, 1, N_MAX).maxAir
		control(
			"R9c1",
			not (rows.BridgeMinBlocks >= maxAir + 2),
			string.format("%d < %d + 2", rows.BridgeMinBlocks, maxAir),
			maxAir == 23,
			"12 < 23 + 2"
		)
	end
	do
		local wool = table.clone(env)
		wool.WoolTarget = 36
		local route = Rule.route(bw)
		control(
			"R9c2",
			not (wool.WoolTarget >= route + 4),
			string.format("%d < %d + 4", wool.WoolTarget, route),
			route == 35,
			"36 < 35 + 4"
		)
	end
	do
		local pinned = table.clone(env)
		pinned.Pins = table.clone(env.Pins)
		pinned.Pins.Horizontal = 31
		local equal = Rule.pins(pinned)
		control(
			"R10c1",
			equal < #K.PIN_ROWS,
			string.format("%d of %d equal", equal, #K.PIN_ROWS),
			equal == 12,
			"12 of 13 equal"
		)
	end

	-- The B rows: every rule must pass.
	local gapBw, gapTr = Rule.gapBedWars(bw), Rule.gapTraining(tr)
	local scan = Rule.skyScan(sw, 1, N_MAX)
	local centres: { number } = {}
	for _, pair in { { "BedWars", bw }, { "SkyWars", sw }, { "Training", tr } } :: { { any } } do
		for _, value in Rule.centres(pair[1], pair[2]) do
			table.insert(centres, value)
		end
	end
	local centreText: { string } = {}
	for _, value in centres do
		table.insert(centreText, f2(value))
	end
	local homes = Rule.homes("BedWars", bw)
	table.insert(homes, Rule.homes("Training", tr)[1])
	local diamond, chests = Rule.diamondPad(bw), Rule.centreChests(sw)
	local _, use, off = Rule.chestStand(sw)
	local hold, pad = Rule.holdStops(bw)
	local clauses = Rule.layoutClauses(bw)
	local trees = Rule.treeFaults(sw)
	local outBw, extentBw, boundBw = Rule.contain(MapRows.Layout("BedWars", bw, K.TEAMS_FULL, 0))
	local skyOk, envelope, skyBound = Rule.containSky(sw)
	local outTr, extentTr, boundTr = Rule.contain(MapRows.Layout("Training", tr, 1, 0))
	local merged = mergedPin()
	local budgetBw = 0
	for t = 1, K.TEAMS_FULL do
		budgetBw =
			math.max(budgetBw, Rule.budgetBedWars(bw, t, merged, K.BW_SET_BASE + K.BW_SET_TEAM * t))
	end
	local budgetSw = 0
	for n = 1, N_MAX do
		budgetSw = math.max(budgetSw, Rule.budgetSkyWars(sw, n))
	end
	local route = Rule.route(bw)
	local reach = Rule.chestReach(sw)
	local pins = Rule.pins(env)
	local rules = {
		{ "R1", gapBw > GAP and scan.gap > GAP and gapTr > GAP },
		{ "R2", lowest(centres) >= TIER_S },
		{ "R3", lowest(homes) >= TIER_H },
		{
			"R4",
			diamond >= TIER_S
				and chests >= TIER_S
				and off == 0
				and use <= CHEST_RANGE
				and hold >= TIER_S
				and pad > PICKUP,
		},
		{ "R5", clauses.pass and trees == 0 },
		{ "R6", outBw == 0 and skyOk and outTr == 0 },
		{ "R8", budgetBw <= CEILING and budgetSw <= CEILING },
		{
			"R9",
			env.WoolTarget >= route + 4
				and sw.BridgeMinBlocks >= scan.maxAir + 2
				and sw.BridgeMinBlocks <= env.GuaranteeBlocks
				and env.RefillEnabled == true
				and reach <= CHEST_REACH
				and reach <= env.IslandChestRadius * B,
		},
		{ "R10", pins == #K.PIN_ROWS },
	}
	local failing: { string } = {}
	for _, row in rules :: { { any } } do
		if not row[2] then
			table.insert(failing, row[1])
		end
	end
	local pass = #failing == 0
	local evidence = string.format(
		"B pass %s: R1 %.2f/%.2f/%.2f R2 %s R3 %.2f R4 %.2f/%.2f/%.2f/%.2f/%.2f R5 %s R6 %s R8 %d/%d R9 %d+4<=%d "
			.. "%d+2<=%d<=%d %.2f R10 %d/13 | controls %d of %d failed as expected [%s] | A fails %s",
		if pass then "yes" else "no (" .. table.concat(failing, " ") .. ")",
		gapBw,
		scan.gap,
		gapTr,
		table.concat(centreText, "/"),
		lowest(homes),
		diamond,
		chests,
		use,
		hold,
		pad,
		string.format("%s f %d/%d", clauses.vector, trees, DIRECTIONS_N),
		string.format(
			"%d<=%d/%d<=%d/%d<=%d out %d",
			extentBw,
			boundBw,
			envelope,
			skyBound,
			extentTr,
			boundTr,
			outBw + outTr
		),
		budgetBw,
		budgetSw,
		route,
		env.WoolTarget,
		scan.maxAir,
		sw.BridgeMinBlocks,
		env.GuaranteeBlocks,
		reach,
		pins,
		held,
		#lines,
		table.concat(broken, "; "),
		table.concat(aFailed, " ")
			.. string.format(" (%d of %d)", #aFailed, #aRules)
			.. (if #aPassed > 0 then "; passed, wrongly: " .. table.concat(aPassed, " ") else "")
	)
	table.clear(scanCache)
	return {
		pass = pass,
		controlFailed = #broken == 0 and #aPassed == 0,
		evidence = evidence,
		controls = lines,
	}
end

-- --- C173 Bounds (section 9.6.5) ---------------------------------------------------------------------

local function boxNear(a: any, b: any): boolean
	return (a.Min - b.Min).Magnitude <= 1e-3 and (a.Max - b.Max).Magnitude <= 1e-3
end

-- Zone rows equal, row by row: class, groups in order, box within 1e-3 studs.
local function zonesEqual(got: { any }, want: { any }): number
	local equal = 0
	for i, w in want do
		local g = got[i]
		if g and g.Class == w.Class and #g.Groups == #w.Groups and boxNear(g.Box, w.Box) then
			local same = true
			for j, name in w.Groups do
				if g.Groups[j] ~= name then
					same = false
				end
			end
			if same then
				equal += 1
			end
		end
	end
	return equal
end

mapMarks.Bounds = function(): MarkResult
	local decor = (Config.Meta :: any).ArenaDecor
	if not decor then
		return {
			pass = false,
			controlFailed = false,
			evidence = "Polish off: Meta.ArenaDecor is absent, so there is no keep-out to compare",
			controls = {},
		}
	end
	local fails: { string } = {}
	-- 1. R7: each variant's keep-out is its build bounds.
	local equal = 0
	for _, modeId in { "BedWars", "SkyWars", "Training" } do
		for _, variant in { "A", "B" } do
			local rows, keep = MapRows.Rows(modeId, variant), MapRows.DecorRows(modeId, variant)
			local cells = keep and keep.KeepOutCells
			if rows and cells and cells.Min == rows.BuildMin and cells.Max == rows.BuildMax then
				equal += 1
			else
				table.insert(fails, "keep-out " .. modeId .. " " .. variant)
			end
		end
	end
	-- 2. The A rows duplicate today's Config.
	local dup, dupAll = 0, 0
	local function same(label: string, ok: boolean)
		dupAll += 1
		if ok then
			dup += 1
		else
			table.insert(fails, label)
		end
	end
	for _, modeId in { "BedWars", "SkyWars", "Training" } do
		local a = rowsOf(modeId, "A")
		local cells = decor.Modes[modeId].KeepOutCells
		same("Meta keep-out " .. modeId, cells.Min == a.BuildMin and cells.Max == a.BuildMax)
	end
	local bwA, swA, trA = rowsOf("BedWars", "A"), rowsOf("SkyWars", "A"), rowsOf("Training", "A")
	same("BedWars.IslandDistance", bwA.IslandDistance == Config.Modes.BedWars.IslandDistance)
	same("SkyWars.RingFixed", swA.RingFixed == Config.Modes.SkyWars.IslandRing)
	same("SkyWars.BridgeMinBlocks", swA.BridgeMinBlocks == Config.Bots.SkyWars.BridgeMinBlocks)
	local arena = Config.Training.Arena
	same("Training.IslandRadius", trA.IslandRadius == arena.IslandRadius)
	same("Training.IslandDepth", trA.IslandDepth == arena.IslandDepth)
	same(
		"Training void X",
		trA.IslandRadius + trA.VoidGap + trA.VoidRadius + 1 == arena.VoidIsland.X
	)
	same("Training.VoidZ", trA.VoidZ == arena.VoidIsland.Z)
	same("Training.VoidRadius", trA.VoidRadius == arena.VoidIsland.Radius)
	same("Training.VoidDepth", trA.VoidDepth == arena.VoidIsland.Depth)
	for _, field in { "Z", "HalfWidth", "Height", "Block" } do
		same("Training.Backstop." .. field, trA.Backstop[field] == (arena.Backstop :: any)[field])
	end
	same("Training.BuildMin", trA.BuildMin == arena.BuildMin)
	same("Training.BuildMax", trA.BuildMax == arena.BuildMax)
	-- 3. Known answer: DeriveDecor of the A rows is MetaConfig's keep-out and zones.
	local function known(modeId: string): (number, boolean)
		local base = decor.Modes[modeId]
		local derived = MapRows.DeriveDecor(modeId, rowsOf(modeId, "A"), base)
		local keepOk = derived.KeepOutCells.Min == base.KeepOutCells.Min
			and derived.KeepOutCells.Max == base.KeepOutCells.Max
		local rowsOk = #derived.Zones == #base.Zones
		local n = zonesEqual(derived.Zones, base.Zones)
		if not keepOk then
			table.insert(fails, "known answer keep-out " .. modeId)
		end
		return n, keepOk and rowsOk and n == #base.Zones
	end
	local knownBw, bwOk = known("BedWars")
	local knownTr, trOk = known("Training")
	-- 4. Controls: each comparison must come out unequal.
	local metaBw = decor.Modes.BedWars
	local bwB = rowsOf("BedWars", "B")
	local r7 = not (
		metaBw.KeepOutCells.Min == bwB.BuildMin and metaBw.KeepOutCells.Max == bwB.BuildMax
	)
	local derivedB = MapRows.DeriveDecor("BedWars", bwB, metaBw).Zones
	local deriveDiffers = #derivedB ~= #metaBw.Zones
		or zonesEqual(derivedB, metaBw.Zones) < #metaBw.Zones
	local evidence = string.format(
		"bounds %d of 6 equal, A duplicates %d of %d, known answer BW %d/22 TR %d/2 | controls R7c1 %s, derive B %s",
		equal,
		dup,
		dupAll,
		knownBw,
		knownTr,
		if r7 then "unequal, held" else "EQUAL (broken)",
		string.format(
			"%d rows against %d, %s",
			#derivedB,
			#metaBw.Zones,
			if deriveDiffers then "held" else "EQUAL (broken)"
		)
	)
	if #fails > 0 then
		evidence ..= " | failed: " .. table.concat(fails, ", ")
	end
	return {
		pass = equal == 6 and dup == dupAll and bwOk and trOk,
		controlFailed = r7 and deriveDiffers,
		evidence = evidence,
		controls = {
			"R7c1 " .. (if r7 then "unequal (held)" else "equal (broken)"),
			"derive B " .. (if deriveDiffers then "differs (held)" else "equal (broken)"),
		},
	}
end

-- --- Matches (the Studio seams; section 9.6.2) -------------------------------------------------------

local function saveOverrides(): Saved
	return {
		fit = Config.MapFit.Enabled,
		merge = Config.MapFit.Merge.Enabled,
		build = Config.Scale.Build.Enabled,
	}
end

local function restoreOverrides(saved: Saved)
	Config.MapFit.Enabled = saved.fit
	Config.MapFit.Merge.Enabled = saved.merge
	Config.Scale.Build.Enabled = saved.build
	pcall(VoxelService._Break, "CellSight", false)
	pcall(BuildBudget._SetObserver, nil)
end

-- startArena: idle bots, a harness Start carrying the seams in Data, and a wait for Playing.
local function openArena(
	arenas: { Opened },
	modeId: string,
	count: number,
	data: { [string]: any }?
): Opened
	local mode = modeOf(modeId)
	local bots: { any } = BotService.Acquire(count, modeId)
	if #bots < count then
		for _, bot in bots do
			BotService.Release(bot)
		end
		error("bot cap reached", 0)
	end
	for _, bot in bots do
		BotService.SetCommand(bot, { Kind = "Idle" })
	end
	task.spawn(MatchService.Start, mode, bots, { Source = "harness", Data = data })
	local probe = bots[1]
	local started = waitFor(K.START_WAIT, function(): boolean
		local m = MatchService.GetMatch(probe)
		return m ~= nil and m.State == "Playing"
	end)
	local match = MatchService.GetMatch(probe)
	if not started or not match then
		if match then
			MatchService.Close(match)
		end
		for _, bot in bots do
			BotService.Release(bot)
		end
		error("match did not start", 0)
	end
	local entry: Opened = { match = match, bots = bots, closed = false }
	table.insert(arenas, entry)
	return entry
end

-- Bed Wars at t teams takes 2t - 1 bots (AssignTeams' ceil(n / 2); one alone is Studio's solo start).
local function openBedWars(arenas: { Opened }, teams: number, data: { [string]: any }?): Opened
	return openArena(arenas, "BedWars", 2 * teams - 1, data)
end

-- startTraining: the player's own Training, its variant through a bounded write of the master (TrainingService's
-- StartArena takes no Data), put back whatever happens.
local function openTraining(arenas: { Opened }, variant: string): Opened
	local player = Players:GetPlayers()[1]
	if not player then
		error(K.FAULT .. "no player in the session (a Training is the player's own arena)", 0)
	end
	local back = waitFor(K.LOBBY_WAIT, function(): boolean
		return MatchService.GetMatch(player) == nil and Participant.Humanoid(player) ~= nil
	end)
	if not back then
		error(K.FAULT .. "the player is not back in the hub", 0)
	end
	local fit = Config.MapFit
	local was = fit.Enabled
	fit.Enabled = variant == "B"
	local ok, result = pcall(TrainingService.StartArena, player, "training")
	fit.Enabled = was
	local match: any = if ok then result else nil
	if not match then
		error("training start failed: " .. tostring(result), 0)
	end
	local entry: Opened = { match = match, bots = {}, closed = false }
	table.insert(arenas, entry)
	if match.Data.MapFit ~= variant then
		error(
			string.format(
				"%sthe Training start pinned %s, not %s",
				K.FAULT,
				tostring(match.Data.MapFit),
				variant
			),
			0
		)
	end
	return entry
end

-- closeArena: MatchService.Close (a Training too, never LeaveMatch), the bots released, the slot cleared.
local function closeArena(entry: Opened)
	if entry.closed then
		return
	end
	entry.closed = true
	local match = entry.match
	if match.State ~= "Closed" then
		MatchService.Close(match)
	end
	for _, bot in entry.bots do
		BotService.Release(bot)
	end
	waitFor(K.CLEAR_WAIT, function(): boolean
		return not MatchService.IsClearing(match)
	end)
end

-- Every match a mark starts, it closes, and every Studio override it wrote goes back: also on an error.
local function withArenas(body: (arenas: { Opened }) -> MarkResult): MarkResult
	local arenas: { Opened } = {}
	local saved = saveOverrides()
	waitFor(K.CLEAR_WAIT, function(): boolean
		return MatchService.PendingClears() == 0
	end)
	local ok, result = pcall(body, arenas)
	for _, entry in arenas do
		pcall(closeArena, entry)
	end
	restoreOverrides(saved)
	if not ok then
		error(result, 0)
	end
	return result
end

-- sameSlot: a second build that must stand where the first stood (after the first's slot cleared).
local function sameSlot(entry: Opened, previous: Vector3)
	if entry.match.Arena.OriginCell ~= previous then
		error(K.FAULT .. "the second build is not in the first's slot", 0)
	end
end

-- realRecords: every non-placed record of the arena, keyed by its local cell.
local function realRecords(match: any): { [string]: Real }
	local origin: Vector3 = match.Arena.OriginCell
	local out: { [string]: Real } = {}
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		if not record.Placed then
			local cell = record.Cell - origin
			out[Grid.Key(cell)] = { Cell = cell, Type = record.Type, Team = record.Team }
		end
	end)
	return out
end

local function teamNameOf(match: any, index: number?): string?
	if index == 0 then
		return K.PRACTICE_TEAM
	end
	local team = if index then match.TeamOrder[index] else nil
	return if team then team.Name else nil
end

-- compareRecords: equal key sets, equal types, each Bed's team the TeamOrder name (Training: "Practice").
local function compareRecords(
	want: { [string]: MapRows.CellRecord },
	real: { [string]: Real },
	match: any
): (boolean, string)
	local nWant, nReal, missing, extra, typed, teamed = 0, 0, 0, 0, 0, 0
	local differ: { string } = {}
	for key, w in want do
		nWant += 1
		local r = real[key]
		if not r then
			missing += 1
			table.insert(differ, key .. " missing " .. w.Type)
		elseif r.Type ~= w.Type then
			typed += 1
			table.insert(differ, key .. " " .. r.Type .. " (want " .. w.Type .. ")")
		elseif w.Type == "Bed" and r.Team ~= teamNameOf(match, w.Team) then
			teamed += 1
			table.insert(differ, key .. " bed of " .. tostring(r.Team))
		end
	end
	for key, r in real do
		nReal += 1
		if not want[key] then
			extra += 1
			table.insert(differ, key .. " extra " .. r.Type)
		end
	end
	table.sort(differ)
	local shown: { string } = {}
	for i = 1, math.min(K.SHOWN, #differ) do
		table.insert(shown, differ[i])
	end
	local text = string.format(
		"records want %d real %d missing %d extra %d type %d team %d",
		nWant,
		nReal,
		missing,
		extra,
		typed,
		teamed
	)
	if #shown > 0 then
		text ..= " [" .. table.concat(shown, "; ") .. "]"
	end
	return missing == 0 and extra == 0 and typed == 0 and teamed == 0, text
end

-- --- C173 Built (section 9.6.6) ----------------------------------------------------------------------

type Spec = {
	mode: string,
	label: string, -- after the variant: " merged", " unmerged", " live pin", " interlock" or ""
	data: { [string]: any }?,
	training: string?, -- startTraining's variant
	bots: number?, -- the bots a harness start takes (Bed Wars 2t - 1, Sky Wars n)
	want: string, -- the variant the pin must give
	merge: boolean, -- the MapMerge it must give
	interlock: boolean?, -- Config.MapFit.Merge.Enabled false for this start only
	judgeAll: boolean, -- props, bounds and rules judged (else read)
	liveJudged: boolean, -- R8 measured and judged (else recorded)
}

-- (c) props: generator and shopkeeper cells in Layout's order, Bed Wars spawn cells, Sky Wars spawns.
local function propsOf(
	match: any,
	layout: MapRows.Layout,
	modeId: string,
	rows: any
): (boolean, string)
	local origin: Vector3 = match.Arena.OriginCell
	local fails: { string } = {}
	local gens: { any } = match.Data.Generators or {}
	if #gens ~= #layout.Pads then
		table.insert(fails, string.format("generators %d want %d", #gens, #layout.Pads))
	else
		for i, pad in layout.Pads do
			local c = Grid.ToCell(gens[i].Pos) - origin
			if c.X ~= pad.Cell.X or c.Z ~= pad.Cell.Z or gens[i].Resource ~= pad.Resource then
				table.insert(
					fails,
					string.format(
						"generator %d at %d,%d %s",
						i,
						c.X,
						c.Z,
						tostring(gens[i].Resource)
					)
				)
			end
		end
	end
	local kiosks: { Vector3 } = match.Data.Kiosks or {}
	if #kiosks ~= #layout.Kiosks then
		table.insert(fails, string.format("shopkeepers %d want %d", #kiosks, #layout.Kiosks))
	else
		for i, kiosk in layout.Kiosks do
			local c = Grid.ToCell(kiosks[i]) - origin
			if c.X ~= kiosk.Cell.X or c.Z ~= kiosk.Cell.Z then
				table.insert(fails, string.format("shopkeeper %d at %d,%d", i, c.X, c.Z))
			end
		end
	end
	for i, team in match.TeamOrder do
		local want = layout.Teams[i]
		if modeId == "BedWars" and want and team.Data.SpawnCell ~= want.Spawn then
			table.insert(fails, "spawn cell of " .. team.Name)
		elseif modeId == "SkyWars" and want then
			local p = want.Island.Centre
			local spawn = team.Data.Spawn
			local at = match:StandOn(p.X, rows.CageY, p.Z).Position
			if typeof(spawn) ~= "CFrame" or (spawn.Position - at).Magnitude > 0.01 then
				table.insert(fails, "spawn of " .. team.Name)
			end
		end
	end
	if #fails == 0 then
		return true, "ok"
	end
	return false, "FAIL " .. table.concat(fails, "; ")
end

-- (d) bounds: the arena's build bounds, local, are the variant's decor keep-out.
local function boundsOf(match: any, modeId: string, variant: string): (boolean?, string)
	local keep = MapRows.DecorRows(modeId, variant)
	if not keep then
		return nil, "Polish off"
	end
	local origin: Vector3 = match.Arena.OriginCell
	local lo, hi = match.Arena.BuildMin, match.Arena.BuildMax
	if not lo or not hi then
		return false, "FAIL no build bounds"
	end
	local cells = keep.KeepOutCells
	if lo - origin == cells.Min and hi - origin == cells.Max then
		return true, "ok"
	end
	return false,
		string.format(
			"FAIL %s..%s (keep-out %s..%s)",
			tostring(lo - origin),
			tostring(hi - origin),
			tostring(cells.Min),
			tostring(cells.Max)
		)
end

-- The stand points R2 and R3 name for the mode, each with the island the rule names for it.
local function standPoints(
	modeId: string,
	layout: MapRows.Layout
): { { island: MapRows.Island, at: Vector3 } }
	local out: { { island: MapRows.Island, at: Vector3 } } = {}
	local function add(island: MapRows.Island, at: Vector3)
		table.insert(out, { island = island, at = at })
	end
	if modeId == "BedWars" then
		for _, team in layout.Teams do
			add(team.Island, team.Island.Centre)
			local points: { Vector3 } = {
				team.Spawn,
				team.Beds[1],
				team.Beds[2],
				team.Iron :: Vector3,
				team.Gold :: Vector3,
				team.Kiosk :: Vector3,
			}
			for _, p in points do
				add(team.Island, p)
			end
		end
		local centre = islandNamed(layout, "Centre")
		add(centre, centre.Centre)
		for _, pad in layout.Pads do
			if pad.Resource == "Emerald" then
				add(centre, pad.Cell)
			end
		end
		for _, island in layout.Islands do
			if string.sub(island.Name, 1, 7) == "Diamond" then
				add(island, island.Centre)
			end
		end
	elseif modeId == "SkyWars" then
		for _, team in layout.Teams do
			add(team.Island, team.Island.Centre)
		end
		local centre = islandNamed(layout, "Centre")
		add(centre, centre.Centre)
	else
		local main = islandNamed(layout, "Main")
		add(main, main.Centre)
		add(main, layout.Teams[1].Spawn)
	end
	return out
end

-- (e) the real top: under every stand point, the real records' top (y 0, the island's square, its Top type, Training's
-- ledge cells left out) gives Kit's nearest-void distance.
local function realTopsOf(
	modeId: string,
	layout: MapRows.Layout,
	rows: any,
	real: { [string]: Real }
): (boolean, string)
	local ledge: { [number]: boolean } = {}
	if modeId == "Training" then
		for _, c in rows.LedgeCells do
			ledge[ck(c.X, c.Z)] = true
		end
	end
	local tops: { [string]: { real: Top, kit: Top } } = {}
	local fails: { string } = {}
	local points = standPoints(modeId, layout)
	for _, point in points do
		local island = point.island
		local pair = tops[island.Name]
		if not pair then
			local realTop = newTop()
			local c, r = island.Centre, island.Radius
			for x = c.X - r, c.X + r do
				for z = c.Z - r, c.Z + r do
					local record = real[Grid.Key(Vector3.new(x, 0, z))]
					if record and record.Type == island.Top and not ledge[ck(x, z)] then
						addTop(realTop, x, z)
					end
				end
			end
			pair = { real = realTop, kit = topOf(island) }
			tops[island.Name] = pair
		end
		local got = nearestVoid(pair.real, point.at.X, point.at.Z)
		local want = nearestVoid(pair.kit, point.at.X, point.at.Z)
		if math.abs(got - want) > 0.01 then
			table.insert(
				fails,
				string.format(
					"%s %d,%d real %s Kit %s",
					island.Name,
					point.at.X,
					point.at.Z,
					f2(got),
					f2(want)
				)
			)
		end
	end
	if #fails == 0 then
		return true, string.format("ok %d points", #points)
	end
	return false, "FAIL " .. table.concat(fails, "; ", 1, math.min(K.SHOWN, #fails))
end

-- (f) R8 measured: a Full Decor, and live at dress + the Full set's parts + headroom within the ceiling.
local function liveAt(match: any, modeId: string, variant: string): (boolean?, string)
	if not ArenaDecor then
		return nil, "Polish off"
	end
	local decorRows = (Config.Meta :: any).ArenaDecor
	local folder: Instance = match.Arena.Folder
	local decor = folder:FindFirstChild(decorRows.FolderName)
	if not decor or not decor:IsA("Model") then
		return false,
			"FAIL no Decor (DecorSkipped " .. tostring(
				folder:GetAttribute(decorRows.SkippedAttribute)
			) .. ")"
	end
	local tier = decor:GetAttribute(K.DECOR_TIER_ATTRIBUTE)
	local live = tonumber(decor:GetAttribute(decorRows.LiveAttribute)) or 0
	local _, info = ArenaDecor.Set(modeId, variant)
	local full = 0
	for _, group in if info then info.Groups else {} do
		if (group.MinTeams or 0) <= #match.TeamOrder then
			full += group.Parts
		end
	end
	local rows = MapRows.DecorRows(modeId, variant)
	local headroom = if rows then rows.GrowthHeadroom or 0 else 0
	local ok = tier == "Full" and live + full + headroom <= decorRows.PartCeiling
	return ok,
		string.format(
			"%s%d+%d+%d<=%d %s",
			if ok then "" else "FAIL ",
			live,
			full,
			headroom,
			decorRows.PartCeiling,
			tostring(tier)
		)
end

local function pinText(match: any): string
	local data = match.Data
	local text = tostring(data.MapFit) .. "/" .. tostring(data.MapMerge)
	if match.Mode.Id == "SkyWars" then
		text ..= "/" .. tostring(data.RingAngle)
	end
	return text
end

-- One Built start: started, read right after Playing, judged, closed. `extra` reads what the controls need first.
local function builtOne(
	arenas: { Opened },
	spec: Spec,
	extra: ((match: any, real: { [string]: Real }) -> ())?
): (boolean, string)
	local entry: Opened
	if spec.training then
		entry = openTraining(arenas, spec.training)
	else
		local merge = Config.MapFit.Merge
		local was = merge.Enabled
		if spec.interlock then
			merge.Enabled = false
		end
		local ok, result = pcall(openArena, arenas, spec.mode, spec.bots or 0, spec.data)
		merge.Enabled = was
		if not ok then
			error(result, 0)
		end
		entry = result
	end
	local match = entry.match
	local real = realRecords(match)
	assert(
		spec.mode ~= "SkyWars" or match.Data.Released ~= true,
		"the Sky Wars cages opened before the read"
	)
	local data = match.Data
	local ringAngle = data.RingAngle
	local pinOk = data.MapFit == spec.want
		and data.MapMerge == spec.merge
		and (spec.mode ~= "SkyWars" or ringAngle == BUILT_ANGLE)
	local rows = rowsOf(spec.mode, spec.want)
	local n = if spec.mode == "Training" then 1 else #match.TeamOrder
	local angle = if spec.mode == "SkyWars" and type(ringAngle) == "number" then ringAngle else 0
	local layout = MapRows.Layout(spec.mode, rows, n, angle)
	local recordsOk, recordsText = compareRecords(MapRows.Records(layout), real, match)
	local propsOk, propsText = propsOf(match, layout, spec.mode, rows)
	local boundsOk, boundsText = boundsOf(match, spec.mode, spec.want)
	local rulesOk, rulesText = realTopsOf(spec.mode, layout, rows, real)
	local liveOk, liveText = liveAt(match, spec.mode, spec.want)
	if extra then
		extra(match, real)
	end
	closeArena(entry)
	local function shown(ok: boolean?, text: string, judged: boolean): string
		return if judged or ok == nil then text else text .. " (read)"
	end
	local pass = pinOk
		and recordsOk
		and (not spec.judgeAll or (propsOk and boundsOk ~= false and rulesOk))
		and (not spec.liveJudged or liveOk ~= false)
	local line = string.format(
		"%s %s%s n %d: records %s, props %s, bounds %s, rules %s, live at dress %s",
		spec.mode,
		if pinOk then spec.want else spec.want .. " (PIN " .. pinText(match) .. ")",
		spec.label,
		n,
		if recordsOk then "ok " .. countOf(real) else recordsText,
		shown(propsOk, propsText, spec.judgeAll),
		shown(boundsOk, boundsText, spec.judgeAll),
		shown(rulesOk, rulesText, spec.judgeAll),
		shown(liveOk, liveText, spec.liveJudged)
	)
	return pass, line
end

mapMarks.Built = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local lines: { string } = {}
		local pass = true
		local function run(spec: Spec, extra: ((match: any, real: { [string]: Real }) -> ())?)
			local ok, line = builtOne(arenas, spec, extra)
			pass = pass and ok
			table.insert(lines, line)
		end
		local controls: { string } = {}
		local held = true
		local function control(label: string, ok: boolean)
			held = held and ok
			table.insert(controls, label .. (if ok then " (held)" else " (BROKEN)"))
		end
		local bwB = rowsOf("BedWars", "B")
		run({
			mode = "BedWars",
			label = " merged",
			data = K.MERGED,
			bots = 2 * K.TEAMS_FULL - 1,
			want = "B",
			merge = true,
			judgeAll = true,
			liveJudged = true,
		})
		run({
			mode = "BedWars",
			label = " unmerged",
			data = K.UNMERGED,
			bots = 2 * K.TEAMS_FULL - 1,
			want = "B",
			merge = false,
			judgeAll = false,
			liveJudged = false,
		}, function(match: any)
			local folder: Instance = match.Arena.Folder
			local decorRows = (Config.Meta :: any).ArenaDecor
			local skippedWhy = if decorRows
				then folder:GetAttribute(decorRows.SkippedAttribute)
				else nil
			local dressed = decorRows and folder:FindFirstChild(decorRows.FolderName)
			control(
				string.format(
					"B unmerged not dressed for budget: Decor %s, DecorSkipped %s",
					if dressed then "present" else "absent",
					tostring(skippedWhy)
				),
				ArenaDecor ~= nil and not dressed and skippedWhy == "budget"
			)
		end)
		run({
			mode = "BedWars",
			label = "",
			data = K.A_MAP,
			bots = 2 * K.TEAMS_FULL - 1,
			want = "A",
			merge = false,
			judgeAll = false,
			liveJudged = false,
		}, function(match: any, real: { [string]: Real })
			local differs = not compareRecords(
				MapRows.Records(MapRows.Layout("BedWars", bwB, K.TEAMS_FULL, 0)),
				real,
				match
			)
			control("A records differ from the B layout's", differs)
			local keep = MapRows.DecorRows("BedWars", "B")
			local origin: Vector3 = match.Arena.OriginCell
			local lo, hi = match.Arena.BuildMin, match.Arena.BuildMax
			local boundsDiffer = keep ~= nil
				and (
					lo == nil
					or hi == nil
					or lo - origin ~= keep.KeepOutCells.Min
					or hi - origin ~= keep.KeepOutCells.Max
				)
			control("A bounds differ from the B keep-out", boundsDiffer)
		end)
		for _, n in K.SKY_BUILT do
			for _, variant in { "A", "B" } do
				run({
					mode = "SkyWars",
					label = "",
					data = { MapFit = variant, RingAngle = BUILT_ANGLE },
					bots = n,
					want = variant,
					merge = false,
					judgeAll = true,
					liveJudged = n == N_MAX and variant == "B",
				})
			end
		end
		for _, variant in { "A", "B" } do
			run({
				mode = "Training",
				label = "",
				training = variant,
				want = variant,
				merge = false,
				judgeAll = true,
				liveJudged = false,
			})
		end
		local liveBw = if MapRows.On() and Config.MapFit.Merge.Enabled then "B" else "A"
		run({
			mode = "BedWars",
			label = " live pin",
			data = nil,
			bots = 2 * K.TEAMS_FULL - 1,
			want = liveBw,
			merge = liveBw == "B",
			judgeAll = true,
			liveJudged = false,
		})
		run({
			mode = "SkyWars",
			label = " live pin",
			data = { RingAngle = BUILT_ANGLE },
			bots = 2,
			want = if MapRows.On() then "B" else "A",
			merge = false,
			judgeAll = true,
			liveJudged = false,
		})
		run({
			mode = "BedWars",
			label = " interlock",
			data = { MapFit = "B" },
			bots = 2 * K.TEAMS_FULL - 1,
			want = "A",
			merge = false,
			interlock = true,
			judgeAll = false,
			liveJudged = false,
		})
		return {
			pass = pass,
			controlFailed = held and #controls == 3,
			evidence = table.concat(lines, "; ") .. " | controls: " .. table.concat(controls, "; "),
			controls = controls,
		}
	end)
end

-- --- C177: the block-part fingerprint (section 9.6.7) -----------------------------------------------

-- C177 Off's block-part fingerprint (scratchpad r4wb/contract.md section 9.6.7): one line per BasePart of an arena's
-- Blocks folder (its cell from the folder's lowest cell, Name, Size, rotation, look, attributes, children), the lines
-- sorted, joined by a newline and summed with djb2. Self-contained on purpose: the run sheet's B0 chunk (step 2) is a
-- verbatim copy of this function, which requires nothing.
local function blockPrint(blocks: Instance): { lines: number, digest: number }
	local parts: { BasePart } = {}
	local mx, my, mz = math.huge, math.huge, math.huge
	for _, child in blocks:GetChildren() do
		if child:IsA("BasePart") then
			table.insert(parts, child)
			local p = child.Position
			mx = math.min(mx, math.floor(p.X / 3))
			my = math.min(my, math.floor(p.Y / 3))
			mz = math.min(mz, math.floor(p.Z / 3))
		end
	end
	local function rel(x: number, y: number, z: number): string
		return string.format("%d,%d,%d", x - mx, y - my, z - mz)
	end
	local lines: { string } = {}
	for _, part in parts do
		local p, s, c = part.Position, part.Size, part.Color
		local right, up = part.CFrame.RightVector, part.CFrame.UpVector
		local attrs: { string } = {}
		for name, value in part:GetAttributes() do
			local text = tostring(value)
			if name == "Key" and type(value) == "string" then
				local x, y, z = string.match(value, "^(-?%d+),(-?%d+),(-?%d+)$")
				if x and y and z then
					text = rel(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number)
				end
			elseif (name == "BoxMin" or name == "BoxMax") and typeof(value) == "Vector3" then
				text = rel(value.X, value.Y, value.Z)
			end
			table.insert(attrs, name .. "=" .. text)
		end
		table.sort(attrs)
		local kids: { string } = {}
		for _, child in part:GetChildren() do
			if child:IsA("Texture") then
				table.insert(
					kids,
					string.format(
						"%s:%s:%s:%s:%.3f:%.3f",
						child.ClassName,
						child.Name,
						child.Face.Name,
						child.Texture,
						child.StudsPerTileU,
						child.StudsPerTileV
					)
				)
			else
				table.insert(kids, child.ClassName .. ":" .. child.Name .. "::::")
			end
		end
		table.sort(kids)
		table.insert(
			lines,
			table.concat({
				rel(math.floor(p.X / 3), math.floor(p.Y / 3), math.floor(p.Z / 3)),
				part.Name,
				string.format("%.3f,%.3f,%.3f", s.X, s.Y, s.Z),
				string.format(
					"%.3f,%.3f,%.3f,%.3f,%.3f,%.3f",
					right.X,
					right.Y,
					right.Z,
					up.X,
					up.Y,
					up.Z
				),
				part.Material.Name,
				part.MaterialVariant,
				string.format(
					"%d,%d,%d",
					math.floor(c.R * 255 + 0.5),
					math.floor(c.G * 255 + 0.5),
					math.floor(c.B * 255 + 0.5)
				),
				string.format("%.3f", part.Transparency),
				tostring(part.CastShadow),
				part.TopSurface.Name,
				part.BottomSurface.Name,
				table.concat(attrs, ";"),
				table.concat(kids, ";"),
			}, "|")
		)
	end
	table.sort(lines)
	local text = table.concat(lines, "\n")
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return { lines = #lines, digest = h }
end

-- --- C177 helpers ------------------------------------------------------------------------------------

local function pinIs(match: any, variant: string, merge: boolean): boolean
	return match.Data.MapFit == variant and match.Data.MapMerge == merge
end

-- Records' lines: localKey|Type|Placed|Team of every record, sorted.
local function recordLines(match: any): { string }
	local origin: Vector3 = match.Arena.OriginCell
	local lines: { string } = {}
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		table.insert(
			lines,
			string.format(
				"%s|%s|%s|%s",
				Grid.Key(record.Cell - origin),
				record.Type,
				tostring(record.Placed),
				record.Team or ""
			)
		)
	end)
	table.sort(lines)
	return lines
end

-- The first line two sorted lists differ at, or nil when they are equal.
local function firstDiff(a: { string }, b: { string }): string?
	for i = 1, math.max(#a, #b) do
		if a[i] ~= b[i] then
			return string.format("at %d: %s / %s", i, tostring(a[i]), tostring(b[i]))
		end
	end
	return nil
end

-- VoxelService._Boxes(arenaId), largest first (then by Min's key), filtered.
local function boxesWhere(arenaId: number, pred: (any) -> boolean): { any }
	local list: { any } = {}
	for _, box in VoxelService._Boxes(arenaId) do
		if pred(box) then
			table.insert(list, box)
		end
	end
	table.sort(list, function(a: any, b: any): boolean
		if #a.Keys ~= #b.Keys then
			return #a.Keys > #b.Keys
		end
		return Grid.Key(a.Min) < Grid.Key(b.Min)
	end)
	return list
end

local function lookOf(part: BasePart): string
	local c = part.Color
	return string.format(
		"%s|%s|%.4f,%.4f,%.4f|%.3f|%s|%s|%s",
		part.Material.Name,
		part.MaterialVariant,
		c.R,
		c.G,
		c.B,
		part.Transparency,
		tostring(part.CastShadow),
		part.TopSurface.Name,
		part.BottomSurface.Name
	)
end

local function texturesOf(part: BasePart): { string }
	local out: { string } = {}
	for _, child in part:GetChildren() do
		if child:IsA("Texture") then
			table.insert(
				out,
				string.format(
					"%s:%s:%s:%.3f:%.3f",
					child.Name,
					child.Face.Name,
					child.Texture,
					child.StudsPerTileU,
					child.StudsPerTileV
				)
			)
		end
	end
	table.sort(out)
	return out
end

local function partCount(folder: Instance): number
	local n = 0
	for _, child in folder:GetChildren() do
		if child:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

-- I-C1: records of the arena whose Part has no Parent.
local function orphans(arenaId: number): number
	local n = 0
	VoxelService.ForEachInArena(arenaId, function(record: any)
		if record.Part.Parent == nil then
			n += 1
		end
	end)
	return n
end

-- Team 1's island cells, in Layout's terms: c its centre, d its out direction, perp Build's across.
local function teamFrame(rows: any): (MapRows.Island, Vector3, Vector3, Vector3)
	local island = MapRows.Layout("BedWars", rows, 1, 0).Teams[1].Island
	local c = island.Centre
	local d = c / rows.IslandDistance
	return island, c, d, Vector3.new(-d.Z, 0, d.X)
end

local function onIsland(box: any, island: MapRows.Island, origin: Vector3): boolean
	local c, r = island.Centre, island.Radius
	local lo, hi = box.Min - origin, box.Max - origin
	return lo.X >= c.X - r and hi.X <= c.X + r and lo.Z >= c.Z - r and hi.Z <= c.Z + r
end

local function waitBody(match: any, bot: any)
	local alive = waitFor(K.START_WAIT, function(): boolean
		return Participant.Head(bot) ~= nil and match:IsAlive(bot)
	end)
	if not alive then
		error(K.FAULT .. "the bot has no body in its match", 0)
	end
end

local function standBot(match: any, bot: any, cell: Vector3)
	local character = Participant.Character(bot)
	local root = Participant.Root(bot)
	if not character or not root then
		error(K.FAULT .. "the bot has no character to move", 0)
	end
	character:PivotTo(match:StandOn(cell.X, 0, cell.Z))
	root.AssemblyLinearVelocity = Vector3.zero
	task.wait(K.SETTLE)
end

local function markResult(
	pass: boolean,
	controlFailed: boolean,
	evidence: string,
	controls: { string }
): MarkResult
	return { pass = pass, controlFailed = controlFailed, evidence = evidence, controls = controls }
end

-- --- C177 marks (section 9.6.7) ----------------------------------------------------------------------

mergeMarks.Off = function(args: { [string]: any }): MarkResult
	local baseline = args.baseline
	return withArenas(function(arenas: { Opened }): MarkResult
		local bw = openBedWars(arenas, K.TEAMS_FULL, K.A_MAP)
		local pinned = pinIs(bw.match, "A", false)
		local folder: Instance = bw.match.Arena.BlockFolder
		local real = blockPrint(folder)
		local part = folder:FindFirstChildWhichIsA("BasePart")
		local control = { lines = 0, digest = 0 }
		if part then
			local was = part.Transparency
			part.Transparency = 0.5
			control = blockPrint(folder)
			part.Transparency = was
		end
		closeArena(bw)
		local tr = openTraining(arenas, "A")
		local training = blockPrint(tr.match.Arena.BlockFolder)
		closeArena(tr)
		local wantBw, wantTr = baseline.BedWars, baseline.Training
		local bwOk = real.lines == wantBw.lines and real.digest == wantBw.digest
		local trOk = training.lines == wantTr.lines and training.digest == wantTr.digest
		local controlDiffers = part ~= nil
			and not (control.lines == wantBw.lines and control.digest == wantBw.digest)
		local line = string.format(
			"Bed Wars A %d/%d (B0 %d/%d)%s, Training A %d/%d (B0 %d/%d)%s | control (one Part at 0.5) %d/%d %s",
			real.lines,
			real.digest,
			wantBw.lines,
			wantBw.digest,
			if bwOk then " equal" else " DIFFER",
			training.lines,
			training.digest,
			wantTr.lines,
			wantTr.digest,
			if trOk then " equal" else " DIFFER",
			control.lines,
			control.digest,
			if controlDiffers then "differs" else "EQUAL (broken)"
		)
		if not pinned then
			line ..= " | the Bed Wars start pinned " .. pinText(bw.match)
		end
		return markResult(bwOk and trOk and pinned, controlDiffers, line, { line })
	end)
end

mergeMarks.Records = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local parts: { string } = {}
		local pass = true
		local mergedFull: { string } = {}
		for t = 1, K.TEAMS_FULL do
			local merged = openBedWars(arenas, t, K.MERGED)
			local pinM = pinIs(merged.match, "B", true)
			local a = recordLines(merged.match)
			closeArena(merged)
			local single = openBedWars(arenas, t, K.UNMERGED)
			local pinS = pinIs(single.match, "B", false)
			local b = recordLines(single.match)
			closeArena(single)
			local differ = firstDiff(a, b)
			pass = pass and differ == nil and pinM and pinS
			table.insert(
				parts,
				string.format(
					"t%d merged %d unmerged %d %s%s",
					t,
					#a,
					#b,
					if differ then "DIFFER " .. differ else "equal",
					if pinM and pinS then "" else " (PIN)"
				)
			)
			if t == K.TEAMS_FULL then
				mergedFull = a
			end
		end
		local aBuild = openBedWars(arenas, K.TEAMS_FULL, K.A_MAP)
		local c = recordLines(aBuild.match)
		closeArena(aBuild)
		local differs = firstDiff(mergedFull, c) ~= nil
		local control = string.format(
			"control: merged t4 %d lines against A t4 %d, %s",
			#mergedFull,
			#c,
			if differs then "differ" else "EQUAL (broken)"
		)
		return markResult(pass, differs, table.concat(parts, "; ") .. " | " .. control, { control })
	end)
end

-- Under "odd", boxes with an even X or Z extent.
local function parityFaults(boxes: { any }): number
	if Config.MapFit.Merge.TileParity ~= "odd" then
		return 0
	end
	local n = 0
	for _, box in boxes do
		if (box.Max.X - box.Min.X + 1) % 2 == 0 or (box.Max.Z - box.Min.Z + 1) % 2 == 0 then
			n += 1
		end
	end
	return n
end

local function coverOf(match: any, teams: number): (boolean, string, { any })
	local id: number = match.Arena.Id
	local fails: { string } = {}
	local function note(text: string)
		if #fails < K.SHOWN then
			table.insert(fails, text)
		end
	end
	local faults = 0
	local merged: { [string]: boolean } = {}
	local byPart: { [Instance]: { [string]: boolean } } = {}
	local mergedCount = 0
	VoxelService.ForEachInArena(id, function(record: any)
		local isMerged = record.Box ~= nil
		if isMerged ~= (record.Part:GetAttribute("BoxMin") ~= nil) then
			faults += 1
			note("predicate " .. record.Key)
		end
		if isMerged then
			mergedCount += 1
			merged[record.Key] = true
			local keys = byPart[record.Part] or {}
			byPart[record.Part] = keys
			keys[record.Key] = true
			local def = Blocks[record.Type]
			if
				record.Placed
				or record.Type == "Bed"
				or (def and def.FrontFace ~= nil)
				or not table.find(K.MERGE_TYPES, record.Type)
			then
				faults += 1
				note("merged " .. record.Type .. " " .. record.Key)
			end
		end
	end)
	local boxes: { any } = VoxelService._Boxes(id)
	local covered: { [string]: boolean } = {}
	for _, box in boxes do
		local lo, hi = box.Min, box.Max
		local part: BasePart = box.Part
		local size = (hi - lo + Vector3.one) * B
		local centre = (Grid.Center(lo) + Grid.Center(hi)) / 2
		if lo.Y ~= hi.Y then
			faults += 1
			note("two layers " .. Grid.Key(lo))
		end
		if
			(part.Size - size).Magnitude > 0.001
			or (part.Position - centre).Magnitude > 0.001
			or part.CFrame.RightVector:Dot(Vector3.xAxis) < 1 - 1e-4
			or part.CFrame.UpVector:Dot(Vector3.yAxis) < 1 - 1e-4
		then
			faults += 1
			note("geometry " .. Grid.Key(lo))
		end
		local keys: { [string]: boolean } = {}
		for _, key in box.Keys do
			keys[key] = true
		end
		local rect = 0
		for x = lo.X, hi.X do
			for z = lo.Z, hi.Z do
				local key = Grid.Key(Vector3.new(x, lo.Y, z))
				rect += 1
				if covered[key] then
					faults += 1
					note("two boxes " .. key)
				end
				covered[key] = true
				if not keys[key] then
					faults += 1
					note("cell not in Keys " .. key)
				end
			end
		end
		local owned = byPart[part] or {}
		if rect ~= #box.Keys or countOf(owned) ~= #box.Keys then
			faults += 1
			note(
				string.format(
					"keys %s: box %d, cells %d, records %d",
					Grid.Key(lo),
					#box.Keys,
					rect,
					countOf(owned)
				)
			)
		else
			for key in owned do
				if not keys[key] then
					faults += 1
					note("record not in Keys " .. key)
				end
			end
		end
	end
	for key in merged do
		if not covered[key] then
			faults += 1
			note("merged record in no box " .. key)
		end
	end
	local parity = parityFaults(boxes)
	faults += parity
	local plan = 0
	for _, island in MapRows.Layout("BedWars", rowsOf("BedWars", "B"), teams, 0).Islands do
		plan += boxesOf(island)
	end
	if plan ~= #boxes then
		faults += 1
	end
	local text = string.format(
		"t%d boxes %d (plan %d), merged records %d, parity faults %d, faults %d%s",
		teams,
		#boxes,
		plan,
		mergedCount,
		parity,
		faults,
		if #fails > 0 then " [" .. table.concat(fails, "; ") .. "]" else ""
	)
	return faults == 0 and #boxes > 0, text, boxes
end

mergeMarks.Cover = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local parts: { string } = {}
		local pass = true
		local sample: any = nil
		for t = 1, K.TEAMS_FULL do
			local entry = openBedWars(arenas, t, K.MERGED)
			local pinned = pinIs(entry.match, "B", true)
			local ok, text, boxes = coverOf(entry.match, t)
			sample = sample or boxes[1]
			closeArena(entry)
			pass = pass and ok and pinned
			table.insert(
				parts,
				text .. (if pinned then "" else " (PIN " .. pinText(entry.match) .. ")")
			)
		end
		local controlFails = 0
		if sample then
			local widened = {
				Part = sample.Part,
				Type = sample.Type,
				Min = sample.Min,
				Max = sample.Max + Vector3.new(1, 0, 0),
				Keys = sample.Keys,
			}
			controlFails = parityFaults({ widened })
		end
		local control = string.format(
			"control: a box widened by one cell, parity faults %d (%s)",
			controlFails,
			if controlFails > 0 then "failed as it must" else "BROKEN"
		)
		return markResult(
			pass,
			controlFails > 0,
			table.concat(parts, "; ") .. " | " .. control,
			{ control }
		)
	end)
end

mergeMarks.Look = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local entry = openBedWars(arenas, 1, K.MERGED)
		local match = entry.match
		if match:GetBlock(K.LOOK_CELL.X, K.LOOK_CELL.Y, K.LOOK_CELL.Z) then
			error(K.FAULT .. "the Look reference cell (0, 20, 0) is not empty", 0)
		end
		local refs: { [string]: { look: string, textures: { string } } } = {}
		for _, blockId in K.MERGE_TYPES do
			local record = match:SetBlock(K.LOOK_CELL.X, K.LOOK_CELL.Y, K.LOOK_CELL.Z, blockId)
			assert(record, "the reference " .. blockId .. " was not made")
			refs[blockId] = { look = lookOf(record.Part), textures = texturesOf(record.Part) }
			match:RemoveBlock(K.LOOK_CELL.X, K.LOOK_CELL.Y, K.LOOK_CELL.Z)
		end
		local grassFace = refs.Grass.textures
		local faults: { string } = {}
		local counted, grassBoxes = 0, 0
		local grassLook: string? = nil
		for _, box in VoxelService._Boxes(match.Arena.Id) do
			counted += 1
			local ref = refs[box.Type]
			local part: BasePart = box.Part
			local textures = texturesOf(part)
			local ok = ref ~= nil and lookOf(part) == ref.look
			if box.Type == "Grass" then
				grassBoxes += 1
				grassLook = grassLook or lookOf(part)
				ok = ok
					and #textures == 1
					and #grassFace == 1
					and textures[1] == grassFace[1]
					and string.sub(textures[1], 1, 12) == "TopFace:Top:"
			else
				ok = ok and #textures == 0
			end
			if not ok and #faults < K.SHOWN then
				table.insert(
					faults,
					string.format(
						"%s %s: %s [%s]",
						box.Type,
						Grid.Key(box.Min),
						lookOf(part),
						table.concat(textures, ",")
					)
				)
			end
		end
		closeArena(entry)
		local controlDiffers = grassLook ~= nil and grassLook ~= refs.Dirt.look
		local control = string.format(
			"control: the Dirt reference against a Grass box %s",
			if controlDiffers then "differs" else "EQUAL (broken)"
		)
		return markResult(
			counted > 0 and grassBoxes > 0 and #faults == 0 and #grassFace == 1,
			controlDiffers,
			string.format(
				"boxes %d (Grass %d), unlike their single %d, Grass reference TopFace %d [%s] | %s",
				counted,
				grassBoxes,
				#faults,
				#grassFace,
				table.concat(faults, "; "),
				control
			),
			{ control }
		)
	end)
end

-- A face ray (VoxelService's) whose hit lies within K.SEAM_STUDS of a cell plane on one of the face's two in-face axes.
local function seamOf(match: any, head: Vector3, centre: Vector3): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { match.Arena.BlockFolder }
	local function onPlane(v: number): boolean
		local f = (v / B) % 1
		return math.min(f, 1 - f) * B < K.SEAM_STUDS
	end
	for _, normal in K.FACE_NORMALS do
		local face = centre + normal * (B * K.FACE_OFFSET)
		local hit = workspace:Raycast(head, (face - head) * K.LINE_OF_SIGHT_REACH, params)
		if hit then
			local p = hit.Position
			local seam = if normal.X ~= 0
				then onPlane(p.Y) or onPlane(p.Z)
				elseif normal.Y ~= 0 then onPlane(p.X) or onPlane(p.Z)
				else onPlane(p.X) or onPlane(p.Y)
			if seam then
				return true
			end
		end
	end
	return false
end

type SightPair = { stand: number, cell: Vector3 }

-- One build's sight reading: per pair, visible and seam; per stand, FirstBlocker's blocker key (the bed the target).
local function sightRead(
	match: any,
	stands: { Vector3 },
	draws: { SightPair },
	bedCell: Vector3,
	merged: boolean
): ({ boolean }, { boolean }, { string })
	local origin: Vector3 = match.Arena.OriginCell
	local arena = match.Arena
	local heads: { Vector3 } = {}
	for i, s in stands do
		heads[i] = match:StandOn(s.X, 0, s.Z).Position + Vector3.new(0, K.HEAD_RISE, 0)
	end
	local visible: { boolean }, seams: { boolean } = {}, {}
	for i, pair in draws do
		local record = VoxelService.Get(origin + pair.cell)
		local head = heads[pair.stand]
		if not record then
			visible[i] = false
			seams[i] = true -- a missing record is Records' finding; Sight leaves the pair out
		else
			visible[i] = if merged
				then VoxelService.CanSeeRecord(arena, head, record)
				else VoxelService.CanSee(arena, head, record.Part)
			seams[i] = seamOf(match, head, Grid.Center(origin + pair.cell))
		end
	end
	local blockers: { string } = {}
	local bed = VoxelService.Get(origin + bedCell)
	for i, head in heads do
		if bed then
			local seen, blocker = VoxelService.FirstBlocker(arena, head, bed.Part)
			blockers[i] = if seen then "seen" elseif blocker then blocker.Key else "none"
		else
			blockers[i] = "no bed"
		end
	end
	return visible, seams, blockers
end

mergeMarks.Sight = function(): MarkResult
	local rows = rowsOf("BedWars", "B")
	local layout = MapRows.Layout("BedWars", rows, 1, 0)
	local team = layout.Teams[1]
	local _, c, d, perp = teamFrame(rows)
	local stands = { team.Spawn, c + perp * 8, c - perp * 8, c + d * 8 }
	-- The candidates are fixed before the singles build, from the sorted Records keys and one Random.new(177).
	local keys: { string } = {}
	for key in MapRows.Records(layout) do
		table.insert(keys, key)
	end
	table.sort(keys)
	local rng = Random.new(K.SIGHT_SEED)
	local draws: { SightPair } = {}
	for si, s in stands do
		local head = Grid.Center(s) + Vector3.new(0, K.STAND_HEIGHT + K.HEAD_RISE, 0)
		local pool: { Vector3 } = {}
		for _, key in keys do
			local cell = Grid.FromKey(key) :: Vector3
			if (Grid.Center(cell) - head).Magnitude <= Config.BlockReach + B then
				table.insert(pool, cell)
			end
		end
		for _ = 1, math.min(K.SIGHT_DRAWS, #pool) do
			local i = rng:NextInteger(1, #pool)
			table.insert(draws, { stand = si, cell = pool[i] })
			pool[i] = pool[#pool]
			pool[#pool] = nil
		end
	end
	local bedCell = team.Beds[1]
	return withArenas(function(arenas: { Opened }): MarkResult
		local single = openBedWars(arenas, 1, K.UNMERGED)
		local pinS = pinIs(single.match, "B", false)
		local origin: Vector3 = single.match.Arena.OriginCell
		local seeS, seamS, blockS = sightRead(single.match, stands, draws, bedCell, false)
		closeArena(single)
		local merged = openBedWars(arenas, 1, K.MERGED)
		sameSlot(merged, origin)
		local pinM = pinIs(merged.match, "B", true)
		local seeM, seamM, blockM = sightRead(merged.match, stands, draws, bedCell, true)
		-- the CellSight control: a cell the naive box test lets a head beside the island see through its box
		local match = merged.match
		local id: number = match.Arena.Id
		local here: Vector3 = match.Arena.OriginCell
		local island = team.Island
		local boxes = boxesWhere(id, function(candidate: any): boolean
			return candidate.Min.Y - here.Y == -1
				and candidate.Max.X - candidate.Min.X + 1 >= 2
				and VoxelService.Get(candidate.Min - Vector3.xAxis) == nil
				and onIsland(candidate, island, here)
		end)
		local box = boxes[1]
		if not box then
			error(K.FAULT .. "no layer -1 box of team 1 fits the CellSight control", 0)
		end
		local head = Grid.Center(box.Min) - Vector3.new(2 * B, 0, 0)
		local target = VoxelService.Get(box.Min + Vector3.xAxis)
		local broken, fixed = false, true
		if target then
			VoxelService._Break("CellSight", true)
			local okBroken, seenBroken = pcall(VoxelService.CanSeeRecord, match.Arena, head, target)
			VoxelService._Break("CellSight", false)
			broken = okBroken and seenBroken == true
			fixed = VoxelService.CanSeeRecord(match.Arena, head, target)
		end
		closeArena(merged)
		local seam, compared, differ = 0, 0, 0
		local shown: { string } = {}
		for i, pair in draws do
			if seamS[i] or seamM[i] then
				seam += 1
			else
				compared += 1
				if seeS[i] ~= seeM[i] then
					differ += 1
					if #shown < K.SHOWN then
						table.insert(
							shown,
							string.format(
								"stand %d %s single %s merged %s",
								pair.stand,
								Grid.Key(pair.cell),
								tostring(seeS[i]),
								tostring(seeM[i])
							)
						)
					end
				end
			end
		end
		local blockersSame = true
		for i in stands do
			if blockS[i] ~= blockM[i] then
				blockersSame = false
			end
		end
		local controlHeld = broken and not fixed
		local control = string.format(
			"control: CellSight broken reads %s, fixed reads %s (%s)",
			tostring(broken),
			tostring(fixed),
			if controlHeld then "failed as it must" else "BROKEN"
		)
		local evidence = string.format(
			"pairs %d, seam %d, compared %d, differ %d%s; blockers single [%s] merged [%s]%s | %s",
			#draws,
			seam,
			compared,
			differ,
			if #shown > 0 then " [" .. table.concat(shown, "; ") .. "]" else "",
			table.concat(blockS, ","),
			table.concat(blockM, ","),
			if pinS and pinM then "" else " (PIN)",
			control
		)
		return markResult(
			compared > 0 and differ == 0 and blockersSame and pinS and pinM,
			controlHeld,
			evidence,
			{ control }
		)
	end)
end

-- PlaceBreak's five requests from team 1's stands (S the spawn, T = c - 8d, R = c - 9d the inner rim's top cell).
local function placeBreak(match: any, bot: any, rows: any): { string }
	local origin: Vector3 = match.Arena.OriginCell
	local _, c, d, perp = teamFrame(rows)
	local spawn, stand, rim = c - d * 3, c - d * 8, c - d * 9
	local down = Vector3.new(0, -1, 0)
	local function request(action: string, cell: Vector3, normal: Vector3?): string
		local _, reason = VoxelService.Request(bot, action, Grid.Key(origin + cell), normal)
		task.wait(K.REQUEST_GAP)
		return reason
	end
	waitBody(match, bot)
	InventoryService.Give(bot, K.WOOL, K.WOOL_GIVEN)
	InventoryService.SelectItem(bot, K.WOOL)
	local out: { string } = {}
	standBot(match, bot, spawn)
	table.insert(out, request("Place", spawn + perp * 2, Vector3.yAxis))
	standBot(match, bot, stand)
	table.insert(out, request("Place", rim, -d))
	table.insert(out, request("Place", stand + down, Vector3.yAxis))
	table.insert(out, request("Place", rim + down, -d))
	request("BreakStart", stand + perp, nil)
	table.insert(out, request("Break", stand + perp, nil))
	return out
end

mergeMarks.PlaceBreak = function(): MarkResult
	local rows = rowsOf("BedWars", "B")
	return withArenas(function(arenas: { Opened }): MarkResult
		local single = openBedWars(arenas, 1, K.UNMERGED)
		local pinS = pinIs(single.match, "B", false)
		local origin: Vector3 = single.match.Arena.OriginCell
		local readS = placeBreak(single.match, single.bots[1], rows)
		closeArena(single)
		local merged = openBedWars(arenas, 1, K.MERGED)
		sameSlot(merged, origin)
		local pinM = pinIs(merged.match, "B", true)
		local readM = placeBreak(merged.match, merged.bots[1], rows)
		local here: Vector3 = merged.match.Arena.OriginCell
		local top = boxesWhere(merged.match.Arena.Id, function(candidate: any): boolean
			return candidate.Min.Y - here.Y == 0
		end)[1]
		local controlReason = "no top box"
		if top then
			local _, reason = VoxelService.Request(
				merged.bots[1],
				"Place",
				"box:" .. Grid.Key(top.Min),
				Vector3.yAxis
			)
			controlReason = reason
		end
		closeArena(merged)
		-- the regression read: the same five on an A build (recorded, not judged)
		local aBuild = openBedWars(arenas, 1, K.A_MAP)
		local readA = placeBreak(aBuild.match, aBuild.bots[1], rowsOf("BedWars", "A"))
		closeArena(aBuild)
		local pass = pinS and pinM
		for i, want in K.PLACE_EXPECT do
			if readS[i] ~= want or readM[i] ~= want then
				pass = false
			end
		end
		local controlHeld = controlReason == "noblock"
		local control = string.format(
			"control: a box key gives %s (%s)",
			controlReason,
			if controlHeld then "failed as it must" else "BROKEN"
		)
		return markResult(
			pass,
			controlHeld,
			string.format(
				"singles [%s] merged [%s] want [%s]%s; A build (read) [%s] | %s",
				table.concat(readS, ","),
				table.concat(readM, ","),
				table.concat(K.PLACE_EXPECT, ","),
				if pinS and pinM then "" else " (PIN)",
				table.concat(readA, ","),
				control
			),
			{ control }
		)
	end)
end

mergeMarks.Unmerge = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local entry = openBedWars(arenas, 1, K.MERGED)
		local match = entry.match
		local id: number = match.Arena.Id
		local folder: Instance = match.Arena.BlockFolder
		local here: Vector3 = match.Arena.OriginCell
		local faults: { string } = {}
		local function fault(text: string)
			table.insert(faults, text)
		end
		local function all(_: any): boolean
			return true
		end
		-- 1. Remove a cell of the largest layer -1 box: its other cells become singles, the same records.
		local first = boxesWhere(id, function(candidate: any): boolean
			return candidate.Min.Y - here.Y == -1
		end)[1]
		if not first then
			error(K.FAULT .. "no layer -1 box to unmerge", 0)
		end
		local n = #first.Keys
		local look = lookOf(first.Part)
		local before: { [string]: any } = {}
		for _, key in first.Keys do
			before[key] = VoxelService.Get(key)
		end
		local minKey = Grid.Key(first.Min)
		local parts0 = partCount(folder)
		VoxelService.Remove(minKey)
		local parts1 = partCount(folder)
		if parts1 ~= parts0 + n - 2 then
			fault(string.format("Remove: parts %d -> %d (want +%d)", parts0, parts1, n - 2))
		end
		if VoxelService.Get(minKey) ~= nil then
			fault("Remove: the removed cell still holds a record")
		end
		for key, record in before do
			if key ~= minKey then
				local now: any = VoxelService.Get(key)
				if now == nil or not rawequal(now, record) then
					fault("Remove: a new record at " .. key)
				elseif
					now.Box ~= nil
					or now.Part == first.Part
					or now.Part.Parent ~= folder
					or now.Part:GetAttribute("Key") ~= key
					or now.Part:GetAttribute("BoxMin") ~= nil
					or lookOf(now.Part) ~= look
				then
					fault("Remove: not a single like its box at " .. key)
				end
			end
		end
		-- 2. SetBlock a placed Wool over a cell of another box.
		local second = boxesWhere(id, all)[1]
		if not second then
			error(K.FAULT .. "no second box", 0)
		end
		local n2 = #second.Keys
		local parts2 = partCount(folder)
		VoxelService.SetBlock(match.Arena, second.Min, K.WOOL, { Placed = true })
		local parts3 = partCount(folder)
		if parts3 ~= parts2 + n2 - 1 then
			fault(string.format("SetBlock: parts %d -> %d (want +%d)", parts2, parts3, n2 - 1))
		end
		local wool: any = VoxelService.Get(second.Min)
		if not wool or wool.Type ~= K.WOOL or not wool.Placed then
			fault("SetBlock: no placed Wool")
		end
		-- 3. Isolate a cell of a third box.
		local third = boxesWhere(id, all)[1]
		if not third then
			error(K.FAULT .. "no third box", 0)
		end
		local n3 = #third.Keys
		local key3 = third.Keys[1]
		local record3: any = VoxelService.Get(key3)
		local parts4 = partCount(folder)
		VoxelService.Isolate(key3)
		local parts5 = partCount(folder)
		if parts5 ~= parts4 + n3 - 1 then
			fault(string.format("Isolate: parts %d -> %d (want +%d)", parts4, parts5, n3 - 1))
		end
		local isolated: any = VoxelService.Get(key3)
		if
			isolated == nil
			or not rawequal(isolated, record3)
			or isolated.Box ~= nil
			or isolated.Part:GetAttribute("Key") ~= key3
			or isolated.Part:GetAttribute("BoxMin") ~= nil
		then
			fault("Isolate: not the same record on a single Part")
		end
		local lost = orphans(id)
		if lost > 0 then
			fault(string.format("I-C1: %d records without a Part", lost))
		end
		-- the control: a box Part destroyed directly leaves records with no Part (I-C1 must read it)
		local fourth = boxesWhere(id, all)[1]
		local broken = 0
		if fourth then
			fourth.Part:Destroy()
			broken = orphans(id)
		end
		closeArena(entry)
		local control = string.format(
			"control: a box Part destroyed directly leaves %d records without a Part (%s)",
			broken,
			if broken > 0 then "failed as it must" else "BROKEN"
		)
		return markResult(
			#faults == 0,
			broken > 0,
			string.format(
				"Remove %d-cell box, SetBlock over a %d-cell box, Isolate a %d-cell box; faults %d%s | %s",
				n,
				n2,
				n3,
				#faults,
				if #faults > 0 then " [" .. table.concat(faults, "; ") .. "]" else "",
				control
			),
			{ control }
		)
	end)
end

-- Clear's counts before a close: block Parts, props, decor groups, other folder children, records.
local function clearCounts(match: any): { [string]: number }
	local folder: Instance = match.Arena.Folder
	local decorRows = (Config.Meta :: any).ArenaDecor
	local decor = if decorRows then folder:FindFirstChild(decorRows.FolderName) else nil
	local others = 0
	for _, child in folder:GetChildren() do
		if not (child:IsA("Folder") or child:IsA("Model")) then
			others += 1
		end
	end
	local records = 0
	VoxelService.ForEachInArena(match.Arena.Id, function(_: any)
		records += 1
	end)
	return {
		blockParts = partCount(match.Arena.BlockFolder),
		props = #match.Arena.PropFolder:GetChildren(),
		groups = if decor then #decor:GetChildren() else 0,
		others = others,
		records = records,
	}
end

local function emptyAfter(arenaId: number, folder: Instance): (boolean, string)
	local boxes = #VoxelService._Boxes(arenaId)
	local records = 0
	VoxelService.ForEachInArena(arenaId, function(_: any)
		records += 1
	end)
	local gone = folder.Parent == nil
	return boxes == 0 and records == 0 and gone,
		string.format(
			"boxes %d, records %d, folder %s",
			boxes,
			records,
			if gone then "gone" else "LEFT"
		)
end

mergeMarks.Clear = function(): MarkResult
	if not BuildBudget.On() then
		error(
			K.FAULT .. "Config.Scale.Build is off in this session, so the paced close cannot run",
			0
		)
	end
	return withArenas(function(arenas: { Opened }): MarkResult
		-- paced
		local paced = openBedWars(arenas, 1, K.MERGED)
		local match = paced.match
		local id: number = match.Arena.Id
		local folder: Instance = match.Arena.Folder
		local counts = clearCounts(match)
		local got: BuildBudget.Record? = nil
		BuildBudget._SetObserver(function(record: BuildBudget.Record)
			if record.kind == "Close" and record.tag == match then
				got = record
			end
		end)
		closeArena(paced)
		waitFor(K.CLEAR_WAIT, function(): boolean
			return got ~= nil
		end)
		BuildBudget._SetObserver(nil)
		local closeRecord = got
		local units = if closeRecord then closeRecord.units else -1
		local want = counts.blockParts + counts.props + counts.groups + counts.others
		local perRecord = counts.records + counts.props + counts.groups + counts.others
		local pacedEmpty, pacedText = emptyAfter(id, folder)
		-- unpaced: Config.Scale.Build off for this one start
		local build = Config.Scale.Build
		local was = build.Enabled
		build.Enabled = false
		local ok, opened = pcall(openBedWars, arenas, 1, K.MERGED)
		build.Enabled = was
		if not ok then
			error(opened, 0)
		end
		local flat: Opened = opened
		local flatId: number = flat.match.Arena.Id
		local flatFolder: Instance = flat.match.Arena.Folder
		closeArena(flat)
		local flatEmpty, flatText = emptyAfter(flatId, flatFolder)
		local pass = units == want and units < counts.records and pacedEmpty and flatEmpty
		local controlDiffers = perRecord ~= units
		local control = string.format(
			"control: a count a record a step, %d, against units %d (%s)",
			perRecord,
			units,
			if controlDiffers then "differs" else "EQUAL (broken)"
		)
		return markResult(
			pass,
			controlDiffers,
			string.format(
				"paced: units %d = Parts %d + props %d + groups %d + others %d (%d), records %d; after: %s | unpaced after: %s | %s",
				units,
				counts.blockParts,
				counts.props,
				counts.groups,
				counts.others,
				want,
				counts.records,
				pacedText,
				flatText,
				control
			),
			{ control }
		)
	end)
end

-- The Client mark's server half: engine rays at every exposed face cell of team 1's boxes, and the no-clamp control.
mergeMarks.Client = function(): MarkResult
	return withArenas(function(arenas: { Opened }): MarkResult
		local entry = openBedWars(arenas, 1, K.MERGED)
		local match = entry.match
		local here: Vector3 = match.Arena.OriginCell
		local island = teamFrame(rowsOf("BedWars", "B"))
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { match.Arena.BlockFolder }
		local rays, wrong, boxCount = 0, 0, 0
		local shown: { string } = {}
		for _, box in
			boxesWhere(match.Arena.Id, function(candidate: any): boolean
				return onIsland(candidate, island, here)
			end)
		do
			boxCount += 1
			for x = box.Min.X, box.Max.X do
				for z = box.Min.Z, box.Max.Z do
					local cell = Vector3.new(x, box.Min.Y, z)
					for _, normal in K.FACE_NORMALS do
						if VoxelService.Get(cell + normal) == nil then
							rays += 1
							local from = Grid.Center(cell) + normal * (B / 2 + 1)
							local hit = workspace:Raycast(from, -normal * 2, params)
							local named = if hit
								then VoxelCell.Of(hit.Instance, hit.Position, hit.Normal)
								else nil
							if not hit or hit.Instance ~= box.Part or named ~= cell then
								wrong += 1
								if #shown < K.SHOWN then
									table.insert(
										shown,
										string.format(
											"%s face %s named %s",
											Grid.Key(cell),
											tostring(normal),
											tostring(named)
										)
									)
								end
							end
						end
					end
				end
			end
		end
		-- the control: a hit 0.004 studs past a box's +X edge on its top face, without and with the clamp
		local big = boxesWhere(match.Arena.Id, function(candidate: any): boolean
			return candidate.Min.Y - here.Y == 0
		end)[1]
		local controlHeld = false
		local controlText = "no top box"
		if big then
			local pos = Vector3.new(
				(big.Max.X + 1) * B + K.CLIENT_PAST,
				(big.Max.Y + 1) * B,
				Grid.Center(big.Max).Z
			)
			local raw = Grid.ToCell(pos - Vector3.yAxis * VoxelCell.INSET)
			local clamped = VoxelCell.Of(big.Part, pos, Vector3.yAxis)
			local outside = raw.X < big.Min.X
				or raw.X > big.Max.X
				or raw.Y < big.Min.Y
				or raw.Y > big.Max.Y
				or raw.Z < big.Min.Z
				or raw.Z > big.Max.Z
			controlHeld = outside and clamped ~= nil and clamped.X == big.Max.X
			controlText = string.format(
				"no clamp names %s, the clamp names %s (Max.X %d)",
				Grid.Key(raw),
				tostring(clamped),
				big.Max.X
			)
		end
		closeArena(entry)
		local control = "control: "
			.. controlText
			.. (if controlHeld then " (failed as it must)" else " (BROKEN)")
		return markResult(
			rays > 0 and wrong == 0 and pinIs(match, "B", true),
			controlHeld,
			string.format(
				"team 1 boxes %d, face rays %d, wrong %d%s | %s",
				boxCount,
				rays,
				wrong,
				if #shown > 0 then " [" .. table.concat(shown, "; ") .. "]" else "",
				control
			),
			{ control }
		)
	end)
end

-- --- Marks, checks and commands (section 9.6.1) ------------------------------------------------------

local function marksOf(check: string): { string }
	return if check == MAP_CHECK then K.MAP_MARKS else K.MERGE_MARKS
end

local function commandOf(check: string): string
	return if check == MAP_CHECK then K.MAP_COMMAND else K.MERGE_COMMAND
end

local function markCounts(check: string, name: string): boolean
	local m = results[check][name]
	local done = m ~= nil and m.pass and m.controlFailed
	if check == MERGE_CHECK and name == "Client" then
		local half = clientHalf
		return done and half ~= nil and half.pass
	end
	return done
end

local function tally(check: string): number
	local n = 0
	for _, name in marksOf(check) do
		if markCounts(check, name) then
			n += 1
		end
	end
	script.Parent:SetAttribute(if check == MAP_CHECK then "MapMarks" else "MergeMarks", n)
	return n
end

local function notRun(check: string, name: string): string
	local text =
		string.format("not run: %s { mark = '%s', background = true }", commandOf(check), name)
	local refused = refusals[check][name]
	return if refused then text .. " (last refused: " .. refused .. ")" else text
end

local function stateOf(check: string, name: string): string
	if busyCheck == check and busyMark == name then
		return "running"
	end
	local m = results[check][name]
	if not m then
		return notRun(check, name)
	end
	if m.pass and m.controlFailed then
		return "PASS " .. m.evidence
	end
	return string.format(
		"FAIL (real %s, control %s) %s",
		if m.pass then "passed" else "failed",
		if m.controlFailed then "failed" else "did not fail",
		m.evidence
	)
end

-- The Client mark: both halves stored and passing, and the server half's control failed as stated.
local function clientState(): string
	local server = results[MERGE_CHECK].Client
	local half = clientHalf
	if busyCheck == MERGE_CHECK and busyMark == "Client" then
		return "running"
	end
	if server and half then
		local pass, controlFailed = server.pass and half.pass, server.controlFailed
		local evidence = "server: " .. server.evidence .. "; client: " .. half.evidence
		if pass and controlFailed then
			return "PASS " .. evidence
		end
		return string.format(
			"FAIL (real %s, control %s) %s",
			if pass then "passed" else "failed",
			if controlFailed then "failed" else "did not fail",
			evidence
		)
	end
	local clientText = if half
		then (if half.pass then "PASS " else "FAIL ") .. half.evidence
		else "not run: post C177Client, then t177Client (section 14 step 8)"
	return "server half " .. stateOf(MERGE_CHECK, "Client") .. "; client half " .. clientText
end

local function checkOf(check: string): Check
	local n = tally(check)
	local parts: { string } = {}
	for _, name in marksOf(check) do
		local state = if check == MERGE_CHECK and name == "Client"
			then clientState()
			else stateOf(check, name)
		table.insert(parts, name .. ": " .. state)
	end
	return {
		pass = n == #marksOf(check),
		evidence = string.format(
			"%s %d of %d | %s",
			if check == MAP_CHECK then "MapMarks" else "MergeMarks",
			n,
			#marksOf(check),
			table.concat(parts, " | ")
		),
	}
end

-- One mark in pcall: an error is a FAIL ("mark error: ..."), a harness fault a refusal that keeps the last result.
local function runMark(check: string, name: string, args: { [string]: any }): (MarkResult?, string?)
	local fn = if check == MAP_CHECK then mapMarks[name] else mergeMarks[name]
	local ok, outcome = pcall(fn, args)
	if not ok then
		local message = tostring(outcome)
		if string.sub(message, 1, #K.FAULT) == K.FAULT then
			refusals[check][name] = message
			tally(check)
			return nil, message
		end
		outcome = {
			pass = false,
			controlFailed = false,
			evidence = "mark error: " .. message,
			controls = {},
		}
	end
	results[check][name] = outcome
	refusals[check][name] = nil
	tally(check)
	return outcome, nil
end

-- The guards every match-starting command shares, then the mark (in the background with `background`).
local function markCommand(check: string, name: string, args: { [string]: any }): { [string]: any }
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if not K.PURE_MARKS[name] then
		if #MatchService.ListMatches() > 0 then
			return { ok = false, error = "a match is open: close every match first" }
		end
		if not BotService.TemplateReady then
			return { ok = false, error = "the bot template is not ready" }
		end
	end
	busy = commandOf(check) .. " " .. name
	busyCheck, busyMark = check, name
	local started = os.clock()
	local function go(): (MarkResult?, string?)
		local m, refused = runMark(check, name, args)
		busy, busyCheck, busyMark = nil, nil, nil
		tally(check)
		return m, refused
	end
	if args.background == true then
		task.spawn(go)
		return { ok = true, mark = name, running = true }
	end
	local m, refused = go()
	if not m then
		return { ok = false, mark = name, refused = refused }
	end
	return {
		ok = true,
		mark = name,
		pass = m.pass,
		controlFailed = m.controlFailed,
		evidence = m.evidence,
		controls = m.controls,
		seconds = math.round((os.clock() - started) * 100) / 100,
	}
end

handlers.t173Mark = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "t173Mark is Studio only")
	if not mapMarks[args.mark] then
		return { ok = false, error = "mark is one of Rows, Bounds, Built" }
	end
	return markCommand(MAP_CHECK, args.mark, args)
end

handlers.t177Mark = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "t177Mark is Studio only")
	if not mergeMarks[args.mark] then
		return {
			ok = false,
			error = "mark is one of Off, Records, Cover, Look, Sight, PlaceBreak, Unmerge, Clear, Client",
		}
	end
	if args.mark == "Off" then
		local base = args.baseline
		local function reading(row: any): boolean
			return type(row) == "table"
				and type(row.lines) == "number"
				and type(row.digest) == "number"
		end
		if type(base) ~= "table" or not reading(base.BedWars) or not reading(base.Training) then
			return {
				ok = false,
				error = "Off needs baseline = { BedWars = { lines, digest }, Training = { lines, digest } } "
					.. "(B0's readings, section 14 step 2)",
			}
		end
	end
	return markCommand(MERGE_CHECK, args.mark, args)
end

-- The Client mark's client half: the computer-player's hover on merged ground, read from the posted evidence.
handlers.t177Client = function(): { [string]: any }
	assert(Config.IsStudio, "t177Client is Studio only")
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	local posted = clientEvidence.C177Client
	if type(posted) ~= "table" then
		return { ok = false, error = "no C177Client evidence: post it first (section 14 step 8)" }
	end
	local bridge = posted.bridge
	local hover = if type(bridge) == "table" then bridge.hover else nil
	local record: any = if type(hover) == "string" then VoxelService.Get(hover) else nil
	local merged = record ~= nil and record.Box ~= nil
	local pass = type(bridge) == "table"
		and bridge.hoverBox == true
		and type(hover) == "string"
		and bridge.outline == hover
		and merged
	local evidence = string.format(
		"hoverBox %s, hover %s, outline %s, record %s",
		tostring(if type(bridge) == "table" then bridge.hoverBox else nil),
		tostring(hover),
		tostring(if type(bridge) == "table" then bridge.outline else nil),
		if record == nil then "none" elseif merged then "merged" else "single"
	)
	clientHalf = { pass = pass, evidence = evidence }
	tally(MERGE_CHECK)
	return { ok = true, mark = "Client", half = "client", pass = pass, evidence = evidence }
end

local function report(check: string): { [string]: any }
	local marks: { [string]: any } = {}
	for _, name in marksOf(check) do
		marks[name] = results[check][name] or { state = notRun(check, name) }
	end
	local out: { [string]: any } = {
		ok = true,
		busy = busy,
		marks = marks,
		passed = tally(check),
		refused = refusals[check],
	}
	if check == MERGE_CHECK then
		out.clientHalf = clientHalf
	end
	return out
end

handlers.t173Report = function(): { [string]: any }
	return report(MAP_CHECK)
end

handlers.t177Report = function(): { [string]: any }
	return report(MERGE_CHECK)
end

-- A debugging read: the Off fingerprint of a fresh A build at this script state, never judged.
handlers.tMapPrint = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "tMapPrint is Studio only")
	local modeId = args.mode
	if modeId ~= "BedWars" and modeId ~= "Training" then
		return { ok = false, error = "mode is BedWars or Training" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if #MatchService.ListMatches() > 0 then
		return { ok = false, error = "a match is open: close every match first" }
	end
	if not BotService.TemplateReady then
		return { ok = false, error = "the bot template is not ready" }
	end
	busy = "tMapPrint " .. modeId
	local reading: { [string]: any } = {}
	local ok, err = pcall(withArenas, function(arenas: { Opened }): MarkResult
		local entry = if modeId == "BedWars"
			then openBedWars(arenas, K.TEAMS_FULL, K.A_MAP)
			else openTraining(arenas, "A")
		local printed = blockPrint(entry.match.Arena.BlockFolder)
		reading = {
			arena = entry.match.Arena.Folder.Name,
			lines = printed.lines,
			digest = printed.digest,
		}
		closeArena(entry)
		return markResult(true, true, "", {})
	end)
	busy = nil
	if not ok then
		return { ok = false, error = tostring(err) }
	end
	return {
		ok = true,
		mode = modeId,
		arena = reading.arena,
		lines = reading.lines,
		digest = reading.digest,
	}
end

-- --- Entry -------------------------------------------------------------------------------------------

function MapHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"MapHarness runs in Studio only"
	)
	if initialized then
		return
	end
	initialized = true
	clientEvidence = deps.Evidence
	markBaseline = deps.Mark
	script.Parent:SetAttribute("MapMarks", 0)
	script.Parent:SetAttribute("MergeMarks", 0)
	local checks: { [string]: (any) -> Check } = {
		[MAP_CHECK] = function(): Check
			local ok, r = pcall(checkOf, MAP_CHECK)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
		[MERGE_CHECK] = function(): Check
			local ok, r = pcall(checkOf, MERGE_CHECK)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	BotHarness.Extend({
		checkIds = { MAP_CHECK, MERGE_CHECK },
		checks = checks,
		handlers = handlers,
	})
end

return MapHarness
