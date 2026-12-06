--!strict
--[[
	VoxelService
	============
	Owns every block in every arena. Blocks are anchored Parts on a global grid
	(see Shared.Grid); this module keeps the authoritative map and validates
	every place/break request, from a client remote or a server bot, through
	VoxelService.Request, which returns (ok, reason).

	Modes customize rules through hooks on their mode table:
	  mode.AllowBuilding          boolean
	  mode.CanPlace(match, player, cell, blockId) -> boolean?
	  mode.CanBreak(match, player, record) -> boolean?
	  mode.OnBlockBroken(match, player, record)
	  mode.BlockColor(match, player, blockId) -> Color3?   (team wool etc.)

	Release 3 Wave 3 (Config.Explosives; scratchpad r3w2/contract.md 3.4). Off, every line below is the build before it.
	  SetPlaceHook(fn?)  one hook, called after each accepted placement with (match, placer, record), in a pcall;
	                     nil clears it. ExplosionService.Init sets it (ExplosionService.Prime), and only while
	                     Config.Explosives.Enabled at boot; with no hook a placement is the build before it.
	  A record whose Data.Primed is true (only ExplosionService writes it: a primed TNT) refuses a Break, "primed".

	Release 4 Wave A, A4 (Config.Scale.Build; scratchpad r4wa4/contract.md). Only a BuildBudget job's thread is paced,
	and MatchService begins one only while the switch is on, so off every line below is the build before it.
	  SetBlock    one BuildBudget.Step after each block it places (a no-op off a job thread)
	  Fill        on a job thread drops its FILL_YIELD_EVERY counter: SetBlock's steps pace it instead
	  ClearArena  on a job thread (a paced close) takes the arena's blocks a step at a time

	Release 4 Wave C (Config.MapFit.Merge; scratchpad r4wb/contract.md section 5.1). A merged box is one Part, a
	one-layer rectangle of one block type, carrying Block, BoxMin and BoxMax (world cells) and never Key; every cell of
	it keeps its own record (record.Box = the box, record.Part = the box Part). Only FillMerged makes a box, and only
	Kit.IslandMerged calls it (a Bed Wars B map pinned merged), so with MapFit off every line below is the build before
	it: a single block's record has no Box and takes each path as before.
	  FillMerged(arena, a, b, pick, opts?)  Fill's cells as merged boxes (any opts: plain Fill); a Step per box
	  MergePlan(cells, parity)              the pure planner FillMerged uses (the Studio harness counts with it)
	  Remove(key)                           a merged cell's box unmerges first: its other cells become single blocks
	  Isolate(key)                          a merged record gets a Part of its own (its box unmerges); a single stays
	  CanSeeRecord(arena, head, record)     CanSee for a record; a merged one only through its own cell
	  CentreOf(record)                      its Part's position, or (merged) its cell's centre
	  _Boxes(arenaId), _Break(name, on)     Studio seams (MapHarness)
]]

local MaterialService = game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Blocks = require(Shared:WaitForChild("Blocks"))
local Items = require(Shared:WaitForChild("Items"))
local Grid = require(Shared:WaitForChild("Grid"))
local Net = require(Shared:WaitForChild("Net"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
local BuildBudget = require(script.Parent:WaitForChild("BuildBudget"))
local VoxelCell = require(Shared:WaitForChild("VoxelCell"))

type Participant = Participant.Participant

local B = Config.BLOCK
local BLOCK_SIZE = Vector3.new(B, B, B)
local FILL_YIELD_EVERY = 400 -- blocks placed between yields while filling
local OCCUPANCY_SCALE = 0.96 -- slightly smaller than a cell, so touching walls is fine
local BREAK_TIME_FRACTION = 0.6 -- server accepts a break after 60% of the time...
local BREAK_TIME_SLACK = 0.1 -- ...minus this, to absorb ping jitter
local FACE_OFFSET = 0.49 -- fraction of a block from its centre to a face point
local LINE_OF_SIGHT_REACH = 1.02 -- rays run slightly past the face so they hit it

export type Record = {
	Key: string,
	Cell: Vector3,
	Type: string,
	Part: BasePart,
	ArenaId: number,
	Placed: boolean, -- true when a player placed it
	Team: string?,
	Data: { [string]: any },
	Box: Box?, -- Release 4 Wave C: the merged box holding this cell; nil for a single block
}

-- Release 4 Wave C (scratchpad r4wb/contract.md section 5.1): a merged box and its records. Keys are exactly the
-- keys whose record has Box == this box (each such record's Part is the box Part, Placed false, Team nil, Data {}).
export type Box = {
	Part: BasePart,
	Type: string,
	ArenaId: number,
	Folder: Instance,
	Min: Vector3, -- world cells, inclusive; Min.Y == Max.Y (one layer)
	Max: Vector3,
	Keys: { string },
	Gone: boolean,
}
export type MergeCell = { Cell: Vector3, Type: string }
export type MergeBox = { Type: string, Min: Vector3, Max: Vector3 }

export type BlockOptions = {
	Placed: boolean?,
	Team: string?,
	Color: Color3?,
	Data: { [string]: any }?,
	Front: Enum.NormalId?, -- which side a FrontFace block turns to
}

-- Called after a placement is accepted, with the new block's record (SetPlaceHook).
export type PlaceHook = (match: any, placer: Participant, record: Record) -> ()

-- The parts of a MatchService arena this module reads.
type ArenaRef = {
	Id: number,
	BlockFolder: Instance,
	BuildMin: Vector3?,
	BuildMax: Vector3?,
}

type Hooks = {
	GetMatch: (Participant) -> any,
	GetSelected: (Participant) -> string?,
	Take: (Participant, string, number?) -> boolean,
}

local VoxelService = {}

local blocks: { [string]: Record } = {}
local arenaBlocks: { [number]: { [string]: true } } = {}
local breakStarts: { [any]: { Key: string, At: number } } = {}
local actionLog: { [any]: { number } } = {}
local placeHook: PlaceHook? = nil -- SetPlaceHook's; nil, the build before it

-- ─── Pixel textures ────────────────────────────────────────────────────────
-- Resolved once: a Blocks Variant renders only when MaterialService holds a
-- MaterialVariant of that name with a ColorMap; otherwise the block looks as
-- it always did (Material + Color), so code, world and art land in any order.

local TEXTURES = Config.Meta.Textures
local HITBOX_NAME = Config.Character.Rig.HitboxName
local WHITE = Color3.new(1, 1, 1)
local variantOk: { [string]: boolean } = {}
local faceTemplates: { [string]: Texture } = {}
local texturesResolved = false

local function resolveTextures()
	if texturesResolved then
		return
	end
	texturesResolved = true
	if not TEXTURES.Enabled then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local faces = assets and assets:FindFirstChild(TEXTURES.FacesFolder)
	for _, def in Blocks do
		local name = def.Variant
		if name and variantOk[name] == nil then
			local variant = MaterialService:FindFirstChild(name)
			local ok = variant ~= nil and variant:IsA("MaterialVariant")
			if ok then
				-- ColorMap is not readable from game scripts on every client build;
				-- an unreadable map counts as present (the variant exists).
				local readable, colorMap = pcall(function()
					return (variant :: MaterialVariant).ColorMap
				end)
				ok = not readable or colorMap ~= ""
			end
			variantOk[name] = ok
			if not ok and not TEXTURES.PendingArt[name] then
				warn("[Voxel] texture variant missing " .. name)
			end
		end
		local front = def.FrontFace
		if front and not faceTemplates[front] then
			local template = faces and faces:FindFirstChild(front)
			if template and template:IsA("Texture") and template.Texture ~= "" then
				faceTemplates[front] = template
			end
		end
		local face = def.TopFace
		if face and not faceTemplates[face] then
			local template = faces and faces:FindFirstChild(face)
			if template and template:IsA("Texture") and template.Texture ~= "" then
				faceTemplates[face] = template
			elseif not TEXTURES.PendingArt[face] then
				warn("[Voxel] texture variant missing " .. face)
			end
		end
	end
end

-- ─── World edits ───────────────────────────────────────────────────────────

function VoxelService.Get(cellOrKey: Vector3 | string): Record?
	local key = if typeof(cellOrKey) == "Vector3" then Grid.Key(cellOrKey) else cellOrKey
	return blocks[key]
end

local NO_OPTIONS: BlockOptions = {}

-- SetBlock's look (VoxelService.luau:200-229 before Wave C, unchanged): a single block's and a merged box's
-- (scratchpad r4wb/contract.md section 5.1, S3).
local function applyLook(part: BasePart, def: Blocks.BlockDef, o: BlockOptions)
	part.Material = def.Material
	local variant = def.Variant
	if variant and variantOk[variant] then
		part.MaterialVariant = variant
		part.Color = o.Color or def.Tint or WHITE
		local faceName = def.TopFace
		local template = if faceName and TEXTURES.GrassTopOverlay
			then faceTemplates[faceName]
			else nil
		if template then
			local face = template:Clone()
			face.Name = "TopFace"
			face.Face = Enum.NormalId.Top
			face.Parent = part
		end
		local frontName = def.FrontFace
		local frontTemplate = if frontName then faceTemplates[frontName] else nil
		if frontTemplate then
			local front = frontTemplate:Clone()
			front.Name = "FrontFace"
			front.Face = o.Front or Enum.NormalId.Front
			front.Parent = part
		end
	else
		part.Color = o.Color or def.Color
	end
	part.Transparency = def.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CastShadow = (def.Transparency or 0) < 0.5
end

-- SetBlock's Part (VoxelService.luau:195-232 before Wave C): Name, Anchored, Size, CFrame, look, Block, Key, Parent.
local function makePart(folder: Instance, cell: Vector3, blockId: string, o: BlockOptions): BasePart
	local def = Blocks[blockId]
	local part = Instance.new("Part")
	part.Name = blockId
	part.Anchored = true
	part.Size = BLOCK_SIZE
	part.CFrame = CFrame.new(Grid.Center(cell))
	applyLook(part, def, o)
	part:SetAttribute("Block", blockId)
	part:SetAttribute("Key", Grid.Key(cell))
	part.Parent = folder
	return part
end

-- Wave C: a merged box's Part, the cells lo..hi (world cells, one layer) as one Part with a single block's look. It
-- carries Block, BoxMin and BoxMax and never Key (scratchpad r4wb/contract.md section 5.1, I-C4); parented last.
local function makeBoxPart(folder: Instance, lo: Vector3, hi: Vector3, blockId: string): BasePart
	local part = Instance.new("Part")
	part.Name = blockId
	part.Anchored = true
	part.Size = (hi - lo + Vector3.one) * B
	part.CFrame = CFrame.new((Grid.Center(lo) + Grid.Center(hi)) / 2)
	applyLook(part, Blocks[blockId], NO_OPTIONS)
	part:SetAttribute("Block", blockId)
	part:SetAttribute("BoxMin", lo)
	part:SetAttribute("BoxMax", hi)
	part.Parent = folder
	return part
end

-- Wave C: the other cells of `box` become single blocks (SetBlock's Part each, the same record tables), then the box
-- goes. No yield and no Step between: no frame without the ground. Returns the singles made.
local function unmerge(box: Box, except: string?): number
	local made = 0
	for _, key in box.Keys do
		local record = blocks[key]
		if key ~= except and record and record.Box == box then
			record.Part = makePart(box.Folder, record.Cell, record.Type, NO_OPTIONS)
			record.Box = nil
			made += 1
		end
	end
	box.Part:Destroy()
	box.Gone = true
	return made
end

-- Wave C: one Part's destruction is one unit. A box goes once, with every record it holds (I-C1).
local function dropRecord(record: Record): boolean -- true when a Part was destroyed
	local box = record.Box
	if not box then
		record.Part:Destroy()
		return true
	end
	if box.Gone then
		return false
	end
	box.Gone = true
	for _, k in box.Keys do
		local r = blocks[k]
		if r and r.Box == box then
			blocks[k] = nil
		end
	end
	box.Part:Destroy()
	return true
end

function VoxelService.Remove(key: string): Record?
	local record = blocks[key]
	if not record then
		return nil
	end
	blocks[key] = nil
	local set = arenaBlocks[record.ArenaId]
	if set then
		set[key] = nil
	end
	local box = record.Box
	if box then
		unmerge(box, key) -- the other cells stay as single blocks; this cell's geometry goes with the box
	else
		record.Part:Destroy()
	end
	return record
end

-- Wave C: a merged record gets a Part of its own (its box unmerges); a single is returned as it is.
function VoxelService.Isolate(key: string): Record?
	local record = blocks[key]
	if record and record.Box then
		unmerge(record.Box, nil)
	end
	return record
end

function VoxelService.SetBlock(
	arena: ArenaRef,
	cell: Vector3,
	blockId: string,
	opts: BlockOptions?
): Record?
	local def = Blocks[blockId]
	if not def then
		warn("[Voxel] unknown block", blockId)
		return nil
	end
	local key = Grid.Key(cell)
	if blocks[key] then
		VoxelService.Remove(key)
	end
	local o: BlockOptions = opts or {}

	local part = makePart(arena.BlockFolder, cell, blockId, o) -- Wave C: :195-232's statements, in order

	local record: Record = {
		Key = key,
		Cell = cell,
		Type = blockId,
		Part = part,
		ArenaId = arena.Id,
		Placed = o.Placed == true,
		Team = o.Team,
		Data = o.Data or {},
	}
	blocks[key] = record
	local set = arenaBlocks[arena.Id]
	if not set then
		set = {}
		arenaBlocks[arena.Id] = set
	end
	set[key] = true
	BuildBudget.Step() -- A4: a paced build's unit (raises in a build whose match closed)
	return record
end

-- Fills an inclusive box of cells. Yields periodically so huge maps don't
-- freeze the server. `pick` may be a block id or a function(cell) -> id?.
-- A4: on a BuildBudget job's thread SetBlock's steps pace it, so the counter's task.wait is skipped.
function VoxelService.Fill(
	arena: ArenaRef,
	a: Vector3,
	b: Vector3,
	pick: string | (Vector3) -> string?,
	opts: BlockOptions?
)
	local minC = Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
	local maxC = Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
	local count = 0
	for x = minC.X, maxC.X do
		for y = minC.Y, maxC.Y do
			for z = minC.Z, maxC.Z do
				local cell = Vector3.new(x, y, z)
				local id = if type(pick) == "function" then pick(cell) else pick
				if id then
					VoxelService.SetBlock(arena, cell, id, opts)
					count += 1
					if count % FILL_YIELD_EVERY == 0 and not BuildBudget.Paced() then
						task.wait()
					end
				end
			end
		end
	end
end

type MergeRun = { X: number, L: number, Used: boolean }

--[[
	Release 4 Wave C (scratchpad r4wb/contract.md section 5.1): the merge planner, pure. Cells grouped by (Y, Type),
	ascending Y then Type; in a group each Z row's X values cut into maximal runs of consecutive X; each run stacked
	with the equal runs (same x0 and length) of the rows Z + 1, Z + 2, ... into one box. Under parity "odd" an even run
	becomes L - 1 then 1, and an even stack h - 1 rows then 1, so every extent is odd; any other parity splits nothing.
	The boxes cover the input exactly once. FillMerged plans with it; MapHarness counts boxes with it.
]]
function VoxelService.MergePlan(cells: { MergeCell }, parity: string): { MergeBox }
	local odd = parity == "odd"
	local groups: { [number]: { [string]: { [number]: { number } } } } = {}
	local ys: { number } = {}
	for _, c in cells do
		local y = c.Cell.Y
		local byType = groups[y]
		if not byType then
			byType = {}
			groups[y] = byType
			table.insert(ys, y)
		end
		local rows = byType[c.Type]
		if not rows then
			rows = {}
			byType[c.Type] = rows
		end
		local xs = rows[c.Cell.Z]
		if not xs then
			xs = {}
			rows[c.Cell.Z] = xs
		end
		table.insert(xs, c.Cell.X)
	end
	table.sort(ys)
	local out: { MergeBox } = {}
	for _, y in ys do
		local byType = groups[y]
		local types: { string } = {}
		for blockType in byType do
			table.insert(types, blockType)
		end
		table.sort(types)
		for _, blockType in types do
			local rows = byType[blockType]
			local zs: { number } = {}
			local runs: { [number]: { MergeRun } } = {}
			for z, xs in rows do
				table.insert(zs, z)
				table.sort(xs)
				local list: { MergeRun } = {}
				local i = 1
				while i <= #xs do
					local j = i
					while j < #xs and xs[j + 1] == xs[j] + 1 do
						j += 1
					end
					local x0, len = xs[i], j - i + 1
					if odd and len > 1 and len % 2 == 0 then
						table.insert(list, { X = x0, L = len - 1, Used = false })
						table.insert(list, { X = x0 + len - 1, L = 1, Used = false })
					else
						table.insert(list, { X = x0, L = len, Used = false })
					end
					i = j + 1
				end
				runs[z] = list
			end
			table.sort(zs)
			for _, z in zs do
				for _, run in runs[z] do
					if not run.Used then
						run.Used = true
						local h = 1
						while true do
							local below: MergeRun? = nil
							for _, other in runs[z + h] or {} do
								if not other.Used and other.X == run.X and other.L == run.L then
									below = other
									break
								end
							end
							if not below then
								break
							end
							below.Used = true
							h += 1
						end
						local x1 = run.X + run.L - 1
						if odd and h > 1 and h % 2 == 0 then
							table.insert(out, {
								Type = blockType,
								Min = Vector3.new(run.X, y, z),
								Max = Vector3.new(x1, y, z + h - 2),
							})
							table.insert(out, {
								Type = blockType,
								Min = Vector3.new(run.X, y, z + h - 1),
								Max = Vector3.new(x1, y, z + h - 1),
							})
						else
							table.insert(out, {
								Type = blockType,
								Min = Vector3.new(run.X, y, z),
								Max = Vector3.new(x1, y, z + h - 1),
							})
						end
					end
				end
			end
		end
	end
	return out
end

--[[
	Release 4 Wave C (scratchpad r4wb/contract.md section 5.1): Fill's cells as merged boxes. Cells in Fill's own loop
	order; a cell that holds a record is removed first (SetBlock's overwrite). Config.MapFit.Merge.Blocks types with no
	FrontFace and no transparency are planned into boxes (MergePlan, Merge.TileParity); any other id is a single block
	(SetBlock, its own Step). Per box: its Part, then a record for every cell, then one BuildBudget.Step, so a
	CANCELLED raise never leaves a box without its records; a record found in a box's cell then (it came in while a
	Step or a yield ran) is removed first, as above, and Remove never yields. Off a job thread it yields every
	FILL_YIELD_EVERY Parts made, as Fill. Any opts: plain Fill (merged cells carry no options).
]]
function VoxelService.FillMerged(
	arena: ArenaRef,
	a: Vector3,
	b: Vector3,
	pick: string | (Vector3) -> string?,
	opts: BlockOptions?
)
	if opts ~= nil then
		VoxelService.Fill(arena, a, b, pick, opts)
		return
	end
	local merge = Config.MapFit.Merge
	local mergeable = merge.Blocks
	local minC = Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
	local maxC = Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
	local made = 0 -- Parts made: singles and boxes
	local collected: { MergeCell } = {}
	for x = minC.X, maxC.X do
		for y = minC.Y, maxC.Y do
			for z = minC.Z, maxC.Z do
				local cell = Vector3.new(x, y, z)
				local id = if type(pick) == "function" then pick(cell) else pick
				if id then
					local key = Grid.Key(cell)
					if blocks[key] then
						VoxelService.Remove(key)
					end
					local def = Blocks[id]
					if
						mergeable[id]
						and def
						and def.FrontFace == nil
						and (def.Transparency or 0) == 0
					then
						table.insert(collected, { Cell = cell, Type = id })
					else
						VoxelService.SetBlock(arena, cell, id)
						made += 1
						if made % FILL_YIELD_EVERY == 0 and not BuildBudget.Paced() then
							task.wait()
						end
					end
				end
			end
		end
	end
	for _, planned in VoxelService.MergePlan(collected, merge.TileParity) do
		local part = makeBoxPart(arena.BlockFolder, planned.Min, planned.Max, planned.Type)
		local entry: Box = {
			Part = part,
			Type = planned.Type,
			ArenaId = arena.Id,
			Folder = arena.BlockFolder,
			Min = planned.Min,
			Max = planned.Max,
			Keys = {},
			Gone = false,
		}
		local set = arenaBlocks[arena.Id]
		if not set then
			set = {}
			arenaBlocks[arena.Id] = set
		end
		local y = planned.Min.Y
		for x = planned.Min.X, planned.Max.X do
			for z = planned.Min.Z, planned.Max.Z do
				local cell = Vector3.new(x, y, z)
				local key = Grid.Key(cell)
				if blocks[key] then
					VoxelService.Remove(key) -- a record that came into a collected cell while a single's Step or a box's Step yielded
				end
				local record: Record = {
					Key = key,
					Cell = cell,
					Type = planned.Type,
					Part = part,
					ArenaId = arena.Id,
					Placed = false,
					Team = nil,
					Data = {},
					Box = entry,
				}
				blocks[key] = record
				set[key] = true
				table.insert(entry.Keys, key)
			end
		end
		BuildBudget.Step() -- one unit a box, after its records (a CANCELLED raise leaves box and records whole)
		made += 1
		if made % FILL_YIELD_EVERY == 0 and not BuildBudget.Paced() then
			task.wait()
		end
	end
end

-- A4: ClearArena on a paced close's thread, a block per step. The keys are taken before the first wait, so the set is
-- never changed under its own traversal; a key that meanwhile holds another arena's block (two spacings in one Studio
-- session) is left to that arena. It runs again until the set is empty, so a block a stopped build placed late goes
-- too.
local function clearPaced(arenaId: number, set: { [string]: true })
	while next(set) ~= nil do
		local keys: { string } = {}
		for key in set do
			table.insert(keys, key)
		end
		for _, key in keys do
			set[key] = nil
			local record = blocks[key]
			if record and record.ArenaId == arenaId then
				blocks[key] = nil
				if dropRecord(record) then -- Wave C: a box's siblings go with it and read nil here
					BuildBudget.Step()
				end
			end
		end
	end
	if arenaBlocks[arenaId] == set then
		arenaBlocks[arenaId] = nil
	end
end

function VoxelService.ClearArena(arenaId: number)
	local set = arenaBlocks[arenaId]
	if not set then
		return
	end
	if BuildBudget.Paced() then
		clearPaced(arenaId, set)
		return
	end
	for key in set do
		local record = blocks[key]
		if record then
			blocks[key] = nil
			dropRecord(record)
		end
	end
	arenaBlocks[arenaId] = nil
end

function VoxelService.ForEachInArena(arenaId: number, fn: (Record) -> ())
	local set = arenaBlocks[arenaId]
	if not set then
		return
	end
	for key in set do
		local record = blocks[key]
		if record then
			fn(record)
		end
	end
end

-- ─── Validation helpers ────────────────────────────────────────────────────

local function rateLimited(player: Participant): boolean
	local now = os.clock()
	local log = actionLog[player]
	if not log then
		log = {}
		actionLog[player] = log
	end
	while log[1] and now - log[1] > 1 do
		table.remove(log, 1)
	end
	if #log >= Config.MaxBlockActionsPerSecond then
		return true
	end
	table.insert(log, now)
	return false
end

local function headPosition(player: Participant): Vector3?
	local head = Participant.Head(player)
	if head and Participant.Humanoid(player) then
		return head.Position
	end
	return nil
end

-- Players and bots alike: nobody places a block inside a character's body. The
-- rig's Hitbox (a query-only box wider than the body) never blocks a placement.
local function cellOccupiedByCharacter(cell: Vector3): boolean
	local characters: { Instance } = Participant.AllCharacters()
	if #characters == 0 then
		return false
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = characters
	local parts = workspace:GetPartBoundsInBox(
		CFrame.new(Grid.Center(cell)),
		BLOCK_SIZE * OCCUPANCY_SCALE,
		params
	)
	for _, part in parts do
		if part.Name ~= "HeldItem" and part.Name ~= HITBOX_NAME then
			return true
		end
	end
	return false
end

local function inBounds(arena: ArenaRef, cell: Vector3): boolean
	local lo, hi = arena.BuildMin, arena.BuildMax
	if not lo or not hi then
		return true
	end
	return cell.X >= lo.X
		and cell.X <= hi.X
		and cell.Y >= lo.Y
		and cell.Y <= hi.Y
		and cell.Z >= lo.Z
		and cell.Z <= hi.Z
end

local FACE_NORMALS = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.yAxis,
	-Vector3.yAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}

-- True when some face of `part` is visible from `head` through the arena's
-- blocks (players and props never block the view).
function VoxelService.CanSee(arena: ArenaRef, head: Vector3, part: BasePart): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena.BlockFolder }
	for _, normal in FACE_NORMALS do
		local face = part.Position + normal * (B * FACE_OFFSET)
		local result = workspace:Raycast(head, (face - head) * LINE_OF_SIGHT_REACH, params)
		if result and result.Instance == part then
			return true
		end
	end
	return false
end

local brokenCellSight = false -- Studio's control (_Break "CellSight"): the box test without its cell clause

-- Wave C (scratchpad r4wb/contract.md section 5.1, S6): `record`'s own cell is visible from `head`: a ray to one of
-- its faces meets its Part first, and (a box) inside its cell. A single block: VoxelService.CanSee, as before.
function VoxelService.CanSeeRecord(arena: ArenaRef, head: Vector3, record: Record): boolean
	if not record.Box then
		return VoxelService.CanSee(arena, head, record.Part)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena.BlockFolder }
	local centre = Grid.Center(record.Cell)
	for _, normal in FACE_NORMALS do
		local face = centre + normal * (B * FACE_OFFSET)
		local result = workspace:Raycast(head, (face - head) * LINE_OF_SIGHT_REACH, params)
		if
			result
			and result.Instance == record.Part
			and (
				brokenCellSight
				or VoxelCell.Of(result.Instance, result.Position, result.Normal) == record.Cell
			)
		then
			return true
		end
	end
	return false
end

-- Wave C (S7/S8): where a record's cell is: its own Part's position, or (merged) its cell's centre.
function VoxelService.CentreOf(record: Record): Vector3
	return if record.Box then Grid.Center(record.Cell) else record.Part.Position
end

--[[
	The same rays as CanSee, nearest face first. Returns true when a face is
	visible; otherwise false and the block that first blocks the nearest face.
]]
function VoxelService.FirstBlocker(
	arena: ArenaRef,
	head: Vector3,
	part: BasePart
): (boolean, Record?)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena.BlockFolder }
	local faces: { Vector3 } = {}
	for _, normal in FACE_NORMALS do
		table.insert(faces, part.Position + normal * (B * FACE_OFFSET))
	end
	table.sort(faces, function(a: Vector3, b: Vector3): boolean
		return (a - head).Magnitude < (b - head).Magnitude
	end)
	local blocker: Record? = nil
	for _, face in faces do
		local result = workspace:Raycast(head, (face - head) * LINE_OF_SIGHT_REACH, params)
		if result and result.Instance == part then
			return true, nil
		end
		if result and not blocker then
			local key = result.Instance:GetAttribute("Key")
			if type(key) ~= "string" then
				key = VoxelCell.KeyOf(result.Instance, result.Position, result.Normal) -- Wave C: a merged box's cell
			end
			blocker = if type(key) == "string" then blocks[key] else nil
		end
	end
	return false, blocker
end

-- ─── Requests ──────────────────────────────────────────────────────────────

local function handlePlace(
	h: Hooks,
	player: Participant,
	match: any,
	clickedKey: string,
	normal: Vector3
): (boolean, string)
	local mode = match.Mode
	if not mode.AllowBuilding then
		return false, "nobuild"
	end
	local itemId = h.GetSelected(player)
	local item = if itemId then Items[itemId] else nil
	if not itemId or not item or item.Kind ~= "Block" or not item.Block then
		return false, "noitem"
	end
	local blockId: string = item.Block
	local clicked = blocks[clickedKey]
	if not clicked or clicked.ArenaId ~= match.Arena.Id then
		return false, "noblock"
	end
	local target = clicked.Cell + Grid.SnapNormal(normal)
	if blocks[Grid.Key(target)] then
		return false, "exists"
	end
	local head = headPosition(player)
	if not head or (head - Grid.Center(target)).Magnitude > Config.BlockReach + B then
		return false, "reach"
	end
	if not VoxelService.CanSeeRecord(match.Arena, head, clicked) then
		return false, "los"
	end
	if not inBounds(match.Arena, target) then
		return false, "bounds"
	end
	if mode.CanPlace and mode.CanPlace(match, player, target, blockId) == false then
		return false, "rule"
	end
	if cellOccupiedByCharacter(target) then
		return false, "occupied"
	end
	if not h.Take(player, itemId, 1) then
		return false, "noitem"
	end
	local color = if mode.BlockColor then mode.BlockColor(match, player, blockId) else nil
	local record = VoxelService.SetBlock(match.Arena, target, blockId, {
		Placed = true,
		Team = match:GetTeamName(player),
		Color = color,
	})
	MatchEvents.Fire("BlockChanged", {
		match = match,
		actor = player,
		kind = "Place",
		blockId = blockId,
		position = Grid.Center(target),
	})
	-- Release 3 Wave 3: the place hook (ExplosionService.Prime primes a TNT). A failing hook costs one warning and
	-- leaves the placement as it is.
	local hook = placeHook
	if hook and record then
		local ok, err = pcall(hook, match, player, record)
		if not ok then
			warn("[Voxel] place hook failed:", err)
		end
	end
	return true, "ok"
end

local function handleBreak(
	h: Hooks,
	player: Participant,
	match: any,
	key: string
): (boolean, string)
	local record = blocks[key]
	if not record or record.ArenaId ~= match.Arena.Id then
		return false, "noblock"
	end
	if record.Data.Primed == true then
		return false, "primed" -- Release 3 Wave 3: a primed TNT goes off on its fuse; nobody breaks it first
	end
	local def = Blocks[record.Type]
	if not def or def.Unbreakable then
		return false, "unbreakable"
	end
	local head = headPosition(player)
	if not head or (head - VoxelService.CentreOf(record)).Magnitude > Config.BlockReach + B then
		return false, "reach"
	end
	if not VoxelService.CanSeeRecord(match.Arena, head, record) then
		return false, "los"
	end
	local mode = match.Mode
	if mode.CanBreak and mode.CanBreak(match, player, record) == false then
		return false, "rule"
	end
	if not mode.CanBreak and not record.Placed then
		return false, "rule" -- default rule: only player-placed blocks can be broken
	end

	local needed = Items.BreakTime(record.Type, h.GetSelected(player))
	if needed == math.huge then
		return false, "unbreakable"
	end
	if needed > 0 then
		local start = breakStarts[player]
		if
			not start
			or start.Key ~= key
			or os.clock() - start.At < needed * BREAK_TIME_FRACTION - BREAK_TIME_SLACK
		then
			return false, "time"
		end
	end
	breakStarts[player] = nil

	if mode.OnBlockBroken then
		mode.OnBlockBroken(match, player, record)
	end
	local position = VoxelService.CentreOf(record)
	VoxelService.Remove(key)
	MatchEvents.Fire("BlockChanged", {
		match = match,
		actor = player,
		kind = "Break",
		blockId = record.Type,
		position = position,
	})
	return true, "ok"
end

local hooks: Hooks? = nil

--[[
	One place/break request, from the Block_Action remote or a server bot.
	action: "Place" | "BreakStart" | "Break". Returns (ok, reason); reasons are
	fixed strings for server callers and are never sent to a client.
]]
function VoxelService.Request(
	player: Participant,
	action: string,
	key: string,
	normal: Vector3?
): (boolean, string)
	local h = hooks
	if not h then
		return false, "state"
	end
	local record = blocks[key]
	local blockType = if record then record.Type else nil
	local ok, reason = false, "state"
	if rateLimited(player) then
		reason = "rate"
	else
		local match = h.GetMatch(player)
		if not match or match.State ~= "Playing" or not match:IsAlive(player) then
			reason = "state"
		elseif action == "BreakStart" then
			breakStarts[player] = { Key = key, At = os.clock() }
			ok, reason = true, "ok"
		elseif action == "Break" then
			ok, reason = handleBreak(h, player, match, key)
		elseif action == "Place" and normal then
			ok, reason = handlePlace(h, player, match, key, normal)
		end
	end
	MatchEvents.Fire("Action", {
		actor = player,
		action = action,
		key = key,
		block = blockType,
		result = reason,
	})
	return ok, reason
end

-- Release 3 Wave 3: the one place hook (ExplosionService.Init's). nil clears it.
function VoxelService.SetPlaceHook(fn: PlaceHook?)
	placeHook = fn
end

-- A box as _Boxes lists it: a copy (its Keys copied), never the live entry.
type BoxCopy = { Part: BasePart, Type: string, Min: Vector3, Max: Vector3, Keys: { string } }

-- Release 4 Wave C, Studio only (scratchpad r4wb/contract.md section 5.1): the boxes not Gone whose records are in the
-- arena, each once (Keys copied), in no particular order. MapHarness C177 reads them.
function VoxelService._Boxes(arenaId: number): { BoxCopy }
	assert(Config.IsStudio, "VoxelService._Boxes is Studio only")
	local out: { BoxCopy } = {}
	local seen: { [Box]: true } = {}
	local set = arenaBlocks[arenaId]
	if set then
		for key in set do
			local record = blocks[key]
			local box = if record then record.Box else nil
			if box and not box.Gone and not seen[box] then
				seen[box] = true
				table.insert(out, {
					Part = box.Part,
					Type = box.Type,
					Min = box.Min,
					Max = box.Max,
					Keys = table.clone(box.Keys),
				})
			end
		end
	end
	return out
end

-- Release 4 Wave C, Studio only: a control that breaks one rule on purpose. "CellSight": CanSeeRecord's box test
-- without its cell clause. Any other name errors. MapHarness restores it to false in a finally step.
function VoxelService._Break(name: string, on: boolean)
	assert(Config.IsStudio, "VoxelService._Break is Studio only")
	if name == "CellSight" then
		brokenCellSight = on
	else
		error("VoxelService._Break: unknown name " .. tostring(name))
	end
end

function VoxelService.Init(h: Hooks)
	hooks = h
	resolveTextures()
	Net.Get("Block_Action").OnServerEvent
		:Connect(function(player: Player, action: unknown, key: unknown, normal: unknown)
			if
				type(action) ~= "string"
				or type(key) ~= "string"
				or #key > Config.Remote.BlockKeyMaxLength
			then
				return
			end
			if action == "Place" then
				if typeof(normal) ~= "Vector3" or normal.Magnitude ~= normal.Magnitude then
					return
				end
				VoxelService.Request(player, action, key, normal)
			elseif action == "BreakStart" or action == "Break" then
				VoxelService.Request(player, action, key, nil)
			end
		end)

	Participant.OnRemoving(function(player)
		breakStarts[player] = nil
		actionLog[player] = nil
	end)
end

return VoxelService
