assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d52-01-lantern-faces.luau (world-builder, giant-pumpkin v2 Drop 5.2 "the player's feel", release R-A, F1's world piece world/d52-01, report 260 section 4.1 and drill D42, report 261 "WORLD-BUILDER CONTRACT", GM decision 94;
-- Edit via execute_luau; apply, undo and status are one chunk each)
-- F1, the lantern faces sit on the pumpkin. d4-31's six faces are flat slabs (0.5 x 0.5 x 1.5 columns at z -3.5..-2.0) on a flat 8 x 5 grid in front of a body whose front is a voxel curve, so the outer and top cells stand up to
-- 1 stud proud and show past the outline, and the swap destroyed the plain Face, so every plain-face cell a design does not light became a pit. These unions rebuild d4-31's six designs ON the surface: one 0.54 stud cube per lit cell,
-- at the front voxel of its column (DEPTH below), so the lit cell wins over the voxel it covers by 0.02 stud on every side and never z-fights. The code half (report 261) reads the attribute FaceFit: a union with "Surface" keeps the
-- frame it was authored in (the Pumpkin template's, pivot at identity) and the plain face stays under it as FaceFill; a union without it takes the old swap, so the undo below is safe at any time.
--
-- WHAT IT BUILDS: twelve UnionOperations, ServerStorage.Templates.LanternFaces.Face_<id> (read by SeasonService) and ReplicatedStorage.Assets.LanternFaces.Face_<id> (read by GrowerBeds), id = smile, wink, stars, kitty, wow, sleepy
-- (Content.LanternFaces[i].templateName). The Assets six are Clone()s of the Templates six. Each: one all-Neon union (#ffd35c, UsePartColor true), Anchored, CanCollide / CanQuery / CanTouch false, CastShadow true, attribute
-- FaceFit = "Surface" (string), CFrame = its bounding-box centre in the template frame. Every design reaches all four edges of the grid and both depths 0 and 2, so all six boxes are 4.04 x 2.54 x 1.54 at (0, 2.75, -2.75).
-- Cell counts: smile 12, wink 12, stars 14, kitty 12, wow 12, sleepy 8 (static asserts below).
-- THE FRAME: Templates.Pumpkin and Assets.PumpkinPreview pivot at CFrame.identity (the base centre), scale 1, with their plain Face at (0, 2.75, -2.75), size 4 x 2.5 x 1.5 (apply asserts all of it). A lit cell (row r 1..5, column i 1..8
-- of the design string; column 1 is the viewer's left, which is world +X because the pumpkin looks -Z) becomes the surface voxel x = 11 - i, y = 8 - r, z = DEPTH[y][x], its centre (-3.5 + 0.5x + 0.25, 0.5y + 0.25, -3.5 + 0.5z + 0.25).
-- DEPTH is the template's own front surface, the smallest voxel z of any Body, Ribs or Face box at each (x, y), re-derived from shared-assets/voxel/models/giant-pumpkin/Pumpkin.json (boxes and layers agree) and equal to the table in
-- report 260 section 4.1 (voxels from the front, 0 = z -3.5 studs; x runs 3..10 left to right in the table, y 7 is the top row).
--
-- HOW TO RUN: set MODE, paste the whole file as ONE chunk (datamodel_type Edit).
--   "status"  reads and reports only: both sides' state (BASE = the six d4-31 unions, APPLIED = the six surface unions, else OTHER with the reasons), the undo store, every union's size, CFrame and flags against the spec,
--             Templates against Assets, scratch left behind, the Workspace.Map part count. It asserts the ids and Edit with no play session, and REPORTS the DevPlayLock instead of refusing on it (it writes nothing).
--   "apply"   asserts, in this order: the ids (line 1), Edit with no play session, no DevPlayLock (another agent's lock: wait for it, never clear it), the Pumpkin template frames, Content.LanternFaces' names, then each side's state
--             (BASE, or APPLIED with its undo store holding the six d4-31 unions: a half-finished earlier run is completed, anything else refuses before one instance moves). It builds the six unions in workspace.D52Temp (scratch,
--             destroyed in this chunk), clones the Assets six, checks all twelve against the spec, then in ONE non-yielding stretch parks each old union in ServerStorage.Undo52.LanternFaces (Templates) or
--             ServerStorage.Undo52.AssetsLanternFaces (Assets) and parents its replacement in the same step, so a face is never missing. It reads the result back and rolls everything back if one check fails.
--   "undo"    expects each side APPLIED with the six d4-31 unions in its undo store (a side already BASE is left alone), puts the old unions back the same way, destroys the surface unions it replaced (apply rebuilds them), and
--             removes the emptied undo folders and, if nothing else is in it, ServerStorage.Undo52. Run it before W1b's own undo (that one refuses while a FaceFit union exists).
-- It changes nothing else and saves nothing. Every refusal message is built only on a failure.
local MODE: string = "status" -- "apply", "undo" or "status"
if MODE ~= "apply" and MODE ~= "undo" and MODE ~= "status" then
	error('MODE is "apply", "undo" or "status"', 0)
end

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not (RunService:IsEdit() and not RunService:IsRunning()) then
	error("not in Edit, or a play session is running: wait, and never stop another agent's session", 0)
end

-- a write must find no lock; status reports it instead
local function assertFreeToWrite()
	if not (RunService:IsEdit() and not RunService:IsRunning()) then
		error("a play session started: wait, and never stop another agent's session", 0)
	end
	local lock = ServerStorage:GetAttribute("DevPlayLock")
	if lock ~= nil then
		error("DevPlayLock is set by another agent (" .. tostring(lock) .. "): wait, and never set or clear a lock that is not yours", 0)
	end
end
if MODE ~= "status" then
	assertFreeToWrite()
end

-- ===== the spec =====
local IDS = { "smile", "wink", "stars", "kitty", "wow", "sleepy" } -- Content.LanternFaces order; the union of an id is named "Face_" .. id (its templateName)
local EXPECTED_CELLS: { [string]: number } = { smile = 12, wink = 12, stars = 14, kitty = 12, wow = 12, sleepy = 8 }
-- d4-31's six designs: 8 columns x 5 rows, "X" a lit cell, column 1 the viewer's left, row 1 the top
local DESIGNS: { [string]: { string } } = {
	smile = { ".X....X.", ".X....X.", "........", "X......X", ".XXXXXX." },
	wink = { ".XX...X.", "......X.", "........", "X......X", ".XXXXXX." },
	stars = { ".X....X.", "XXX..XXX", ".X....X.", "..X..X..", "...XX..." },
	kitty = { "X......X", "XX....XX", "........", ".X.XX.X.", "..X..X.." },
	wow = { "XX....XX", "XX....XX", "........", "...XX...", "...XX..." },
	sleepy = { "X.X..X.X", ".X....X.", "........", "........", "...XX..." },
}
-- DEPTH[y][x - 2]: voxels from the front (0 = z -3.5) of the template's front surface; y 7 is the top row (3.5-4.0), x 3..10 runs left to right
local DEPTH: { [number]: { number } } = {
	[7] = { 2, 2, 2, 1, 1, 2, 2, 2 },
	[6] = { 2, 1, 1, 0, 0, 1, 1, 2 },
	[5] = { 1, 1, 1, 0, 0, 1, 1, 1 },
	[4] = { 1, 1, 1, 0, 0, 1, 1, 1 },
	[3] = { 2, 1, 1, 0, 0, 1, 1, 2 },
}
local VOXEL = 0.5
local ORIGIN = Vector3.new(-3.5, 0, -3.5) -- the template's voxel origin (Pumpkin.json "origin"); the pivot is the base centre
local CELL_SIZE = 0.54 -- one voxel and a 0.02 margin on every side
local FACE_COLUMN_FIRST, FACE_COLUMN_LAST, FACE_ROW_TOP = 3, 10, 7 -- the plain face's voxels: x 3..10, y 3..7
local FACE_FIT, FACE_FIT_SURFACE = "FaceFit", "Surface" -- Content.Attributes.FaceFit
local LANTERN_HEX = "ffd35c"
local PLAIN_FACE_SIZE = Vector3.new(4, 2.5, 1.5) -- the template's own Face, and so d4-31's unions
local PLAIN_FACE_CENTRE = Vector3.new(0, 2.75, -2.75)
local TOLERANCE = 0.005 -- studs, for sizes and positions a union reports
local SCRATCH = "D52Temp"

type Cell = { row: number, column: number, x: number, y: number, z: number, centre: Vector3 }

local function cellsFor(id: string): { Cell }
	local cells: { Cell } = {}
	for row, line in DESIGNS[id] do
		for column = 1, #line do
			if string.sub(line, column, column) == "X" then
				local x = FACE_COLUMN_LAST + 1 - column
				local y = FACE_ROW_TOP + 1 - row
				local z = DEPTH[y][x - FACE_COLUMN_FIRST + 1]
				table.insert(cells, {
					row = row,
					column = column,
					x = x,
					y = y,
					z = z,
					centre = ORIGIN + Vector3.new((x + 0.5) * VOXEL, (y + 0.5) * VOXEL, (z + 0.5) * VOXEL),
				})
			end
		end
	end
	return cells
end

-- the designs are typed in by hand: refuse a typo before anything is built
for _, id in IDS do
	local rows = DESIGNS[id]
	if rows == nil or #rows ~= 5 then
		error("design " .. id .. " is missing or is not 5 rows", 0)
	end
	for _, line in rows do
		if #line ~= 8 or string.find(line, "[^.X]") ~= nil then
			error("design " .. id .. " has a row that is not 8 characters of . and X: " .. line, 0)
		end
	end
	local count = #cellsFor(id)
	if count ~= EXPECTED_CELLS[id] then
		error(string.format("design %s lights %d cells, the architecture says %d", id, count, EXPECTED_CELLS[id]), 0)
	end
end

local function fmt(v: Vector3): string
	return string.format("(%.4f, %.4f, %.4f)", v.X, v.Y, v.Z)
end

local function nearV(a: Vector3, b: Vector3, tolerance: number): boolean
	return (a - b).Magnitude <= tolerance
end

local function axisAligned(cf: CFrame): boolean
	return nearV(cf.RightVector, Vector3.xAxis, 0.0001) and nearV(cf.UpVector, Vector3.yAxis, 0.0001)
end

-- the bounding box a design's union has: its cells' extents, centre and size, in the template frame
local function expectedBox(id: string): (Vector3, Vector3)
	local half = CELL_SIZE / 2
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, cell in cellsFor(id) do
		local c = cell.centre
		lo = Vector3.new(math.min(lo.X, c.X - half), math.min(lo.Y, c.Y - half), math.min(lo.Z, c.Z - half))
		hi = Vector3.new(math.max(hi.X, c.X + half), math.max(hi.Y, c.Y + half), math.max(hi.Z, c.Z + half))
	end
	return (lo + hi) / 2, hi - lo
end

-- ===== what a union is =====
-- how a surface union departs from the spec (an empty list: it is one); every string is built here, on a departure
local function surfaceDeviations(inst: Instance, id: string): { string }
	local why: { string } = {}
	if not inst:IsA("UnionOperation") then
		table.insert(why, "is a " .. inst.ClassName .. ", not a UnionOperation")
		return why
	end
	local union = inst :: UnionOperation
	local fit = union:GetAttribute(FACE_FIT)
	if fit ~= FACE_FIT_SURFACE then
		table.insert(why, "FaceFit is " .. tostring(fit) .. ', not "Surface"')
	end
	local centre, size = expectedBox(id)
	if not nearV(union.Size, size, TOLERANCE) then
		table.insert(why, "Size " .. fmt(union.Size) .. " is not " .. fmt(size))
	end
	if not nearV(union.Position, centre, TOLERANCE) then
		table.insert(why, "Position " .. fmt(union.Position) .. " is not " .. fmt(centre))
	end
	if not axisAligned(union.CFrame) then
		table.insert(why, "CFrame is rotated: " .. tostring(union.CFrame))
	end
	if union.Anchored ~= true then
		table.insert(why, "Anchored is " .. tostring(union.Anchored) .. ", not true")
	end
	if union.CanCollide ~= false then
		table.insert(why, "CanCollide is " .. tostring(union.CanCollide) .. ", not false")
	end
	if union.CanQuery ~= false then
		table.insert(why, "CanQuery is " .. tostring(union.CanQuery) .. ", not false")
	end
	if union.CanTouch ~= false then
		table.insert(why, "CanTouch is " .. tostring(union.CanTouch) .. ", not false")
	end
	if union.CastShadow ~= true then
		table.insert(why, "CastShadow is " .. tostring(union.CastShadow) .. ", not true")
	end
	if union.UsePartColor ~= true then
		table.insert(why, "UsePartColor is " .. tostring(union.UsePartColor) .. ", not true")
	end
	if union.Material ~= Enum.Material.Neon then
		table.insert(why, "Material is " .. union.Material.Name .. ", not Neon")
	end
	if union.Color:ToHex() ~= LANTERN_HEX then
		table.insert(why, "Color is #" .. union.Color:ToHex() .. ", not #" .. LANTERN_HEX)
	end
	if union.Transparency ~= 0 then
		table.insert(why, "Transparency is " .. tostring(union.Transparency) .. ", not 0")
	end
	return why
end

-- how a union departs from d4-31's (an empty list: it is one): a UnionOperation with no FaceFit, the plain Face's size, centred on the plain Face
local function oldDeviations(inst: Instance): { string }
	local why: { string } = {}
	if not inst:IsA("UnionOperation") then
		table.insert(why, "is a " .. inst.ClassName .. ", not a UnionOperation")
		return why
	end
	local union = inst :: UnionOperation
	if union:GetAttribute(FACE_FIT) ~= nil then
		table.insert(why, "carries FaceFit " .. tostring(union:GetAttribute(FACE_FIT)) .. ", so it is not a d4-31 union")
	end
	if not nearV(union.Size, PLAIN_FACE_SIZE, TOLERANCE) then
		table.insert(why, "Size " .. fmt(union.Size) .. " is not the plain Face's " .. fmt(PLAIN_FACE_SIZE))
	end
	if not nearV(union.Position, PLAIN_FACE_CENTRE, TOLERANCE) then
		table.insert(why, "Position " .. fmt(union.Position) .. " is not the plain Face's " .. fmt(PLAIN_FACE_CENTRE))
	end
	return why
end

-- a folder against what it should hold: six unions, one per name, of kind "old" or "surface", and nothing else
local function problemsFor(folder: Instance?, expect: string): { string }
	local problems: { string } = {}
	if folder == nil then
		table.insert(problems, "the folder is missing")
		return problems
	end
	local known: { [string]: boolean } = {}
	for _, id in IDS do
		local name = "Face_" .. id
		known[name] = true
		local child = folder:FindFirstChild(name)
		if child == nil then
			table.insert(problems, name .. " is missing")
		else
			local list = if expect == "surface" then surfaceDeviations(child, id) else oldDeviations(child)
			for _, why in list do
				table.insert(problems, name .. " " .. why)
			end
		end
	end
	for _, child in folder:GetChildren() do
		if not known[child.Name] then
			table.insert(problems, "unexpected child " .. child.Name .. " (" .. child.ClassName .. ")")
		end
	end
	local count = #folder:GetChildren()
	if count ~= #IDS then
		table.insert(problems, string.format("holds %d children, not %d", count, #IDS))
	end
	return problems
end

local function stateOf(folder: Instance?): string
	if folder ~= nil and #problemsFor(folder, "old") == 0 then
		return "BASE"
	end
	if folder ~= nil and #problemsFor(folder, "surface") == 0 then
		return "APPLIED"
	end
	return "OTHER"
end

-- "old", "surface" or "other" per name, for the report of a side that is neither BASE nor APPLIED
local function kindsLine(folder: Instance?): string
	if folder == nil then
		return "the folder is missing"
	end
	local parts: { string } = {}
	for _, id in IDS do
		local child = folder:FindFirstChild("Face_" .. id)
		local kind = "missing"
		if child ~= nil then
			if not child:IsA("UnionOperation") then
				kind = "other"
			elseif child:GetAttribute(FACE_FIT) == nil then
				kind = "old"
			elseif child:GetAttribute(FACE_FIT) == FACE_FIT_SURFACE then
				kind = "surface"
			else
				kind = "other"
			end
		end
		table.insert(parts, id .. "=" .. kind)
	end
	return table.concat(parts, " ")
end

-- how two unions (a Templates one and its Assets copy) differ in what the spec fixes
local function pairDifferences(a: Instance, b: Instance): { string }
	local why: { string } = {}
	if not (a:IsA("UnionOperation") and b:IsA("UnionOperation")) then
		table.insert(why, "not both unions")
		return why
	end
	local x, y = a :: UnionOperation, b :: UnionOperation
	if x.CFrame ~= y.CFrame then
		table.insert(why, "CFrame " .. tostring(x.CFrame) .. " vs " .. tostring(y.CFrame))
	end
	if x.Size ~= y.Size then
		table.insert(why, "Size " .. fmt(x.Size) .. " vs " .. fmt(y.Size))
	end
	if x:GetAttribute(FACE_FIT) ~= y:GetAttribute(FACE_FIT) then
		table.insert(why, "FaceFit " .. tostring(x:GetAttribute(FACE_FIT)) .. " vs " .. tostring(y:GetAttribute(FACE_FIT)))
	end
	if x.Material ~= y.Material or x.Color ~= y.Color or x.UsePartColor ~= y.UsePartColor or x.Transparency ~= y.Transparency then
		table.insert(why, "look differs")
	end
	if x.Anchored ~= y.Anchored or x.CanCollide ~= y.CanCollide or x.CanQuery ~= y.CanQuery or x.CanTouch ~= y.CanTouch or x.CastShadow ~= y.CastShadow then
		table.insert(why, "flags differ")
	end
	if x.CollisionFidelity ~= y.CollisionFidelity or x.RenderFidelity ~= y.RenderFidelity then
		table.insert(why, "fidelity differs")
	end
	return why
end

-- ===== the places =====
type Side = { label: string, liveParent: Instance?, undoName: string }
local SIDES: { Side } = {
	{ label = "Templates", liveParent = ServerStorage:FindFirstChild("Templates"), undoName = "LanternFaces" },
	{ label = "Assets", liveParent = ReplicatedStorage:FindFirstChild("Assets"), undoName = "AssetsLanternFaces" },
}

local function liveFolderOf(side: Side): Instance?
	return if side.liveParent then side.liveParent:FindFirstChild("LanternFaces") else nil
end

local function undoRoot(): Instance?
	return ServerStorage:FindFirstChild("Undo52")
end

local function undoFolderOf(side: Side): Instance?
	local root = undoRoot()
	return if root then root:FindFirstChild(side.undoName) else nil
end

local function mapParts(): number
	local map = workspace:FindFirstChild("Map")
	local n = 0
	if map then
		for _, d in map:GetDescendants() do
			if d:IsA("BasePart") then
				n += 1
			end
		end
	end
	return n
end

-- the frame the cells were authored in: both Pumpkin templates pivot at the origin at scale 1 with the plain Face where d4-31 measured it
local function checkFrames()
	local templates = ServerStorage:FindFirstChild("Templates")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local found: { { path: string, model: Instance? } } = {
		{ path = "ServerStorage.Templates.Pumpkin", model = if templates then templates:FindFirstChild("Pumpkin") else nil },
		{ path = "ReplicatedStorage.Assets.PumpkinPreview", model = if assets then assets:FindFirstChild("PumpkinPreview") else nil },
	}
	for _, entry in found do
		local model = entry.model
		if model == nil or not model:IsA("Model") then
			error(entry.path .. " is missing or is not a Model", 0)
		end
		local m = model :: Model
		if m:GetPivot() ~= CFrame.identity then
			error(string.format("%s pivots at %s, not at the origin with no rotation, which is the frame the faces are authored in", entry.path, tostring(m:GetPivot())), 0)
		end
		if m:GetScale() ~= 1 then
			error(string.format("%s is at scale %s, not 1", entry.path, tostring(m:GetScale())), 0)
		end
		local face = m:FindFirstChild("Face")
		if face == nil or not face:IsA("BasePart") then
			error(entry.path .. " has no plain Face part", 0)
		end
		local plain = face :: BasePart
		if not (nearV(plain.Position, PLAIN_FACE_CENTRE, 0.001) and nearV(plain.Size, PLAIN_FACE_SIZE, 0.001) and axisAligned(plain.CFrame)) then
			error(string.format("%s.Face is at %s, size %s: not %s, %s", entry.path, fmt(plain.Position), fmt(plain.Size), fmt(PLAIN_FACE_CENTRE), fmt(PLAIN_FACE_SIZE)), 0)
		end
	end
end

-- the names the code looks the unions up by are Content.LanternFaces' templateName rows (read from the Source: an Edit-mode require can be stale)
local function checkContentNames()
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local config = if shared then shared:FindFirstChild("Config") else nil
	local content = if config then config:FindFirstChild("Content") else nil
	if content == nil or not content:IsA("ModuleScript") then
		error("ReplicatedStorage.Shared.Config.Content is missing", 0)
	end
	local source = (content :: ModuleScript).Source
	for _, id in IDS do
		if string.find(source, 'templateName = "Face_' .. id .. '"', 1, true) == nil then
			error('Content.LanternFaces has no row with templateName = "Face_' .. id .. '"', 0)
		end
	end
end

-- ===== building =====
-- one union for a design, unparented (Parent nil); its cells are scratch parts under `temp` (workspace), which the caller destroys
local function buildUnion(id: string, temp: Instance): UnionOperation
	local parts: { BasePart } = {}
	for index, cell in cellsFor(id) do
		local part = Instance.new("Part")
		part.Name = string.format("%s_Cell%02d", id, index)
		part.Size = Vector3.new(CELL_SIZE, CELL_SIZE, CELL_SIZE)
		part.CFrame = CFrame.new(cell.centre)
		part.Anchored = true
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromHex(LANTERN_HEX)
		part.Parent = temp
		table.insert(parts, part)
	end
	local first = table.remove(parts, 1) :: BasePart
	local ok, result = pcall(function()
		return first:UnionAsync(parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	if not ok or typeof(result) ~= "Instance" then
		error(string.format("UnionAsync failed for %s: %s", id, tostring(result)), 0)
	end
	local union = result :: UnionOperation
	union.Name = "Face_" .. id
	union.UsePartColor = true -- set before the colour, as Pumpkin.json notes
	union.Material = Enum.Material.Neon
	union.Color = Color3.fromHex(LANTERN_HEX)
	union.Transparency = 0
	union.Anchored = true
	union.CanCollide = false
	union.CanQuery = false
	union.CanTouch = false
	union.CastShadow = true
	union:SetAttribute(FACE_FIT, FACE_FIT_SURFACE)
	return union
end

local function describeUnion(inst: Instance, id: string): string
	if not inst:IsA("UnionOperation") then
		return "Face_" .. id .. " is a " .. inst.ClassName
	end
	local u = inst :: UnionOperation
	return string.format(
		"Face_%s: %d cells, size %s, CFrame %s, FaceFit %s, %s %s UsePartColor %s, CanCollide/CanQuery/CanTouch %s/%s/%s, CastShadow %s",
		id,
		EXPECTED_CELLS[id],
		fmt(u.Size),
		fmt(u.Position),
		tostring(u:GetAttribute(FACE_FIT)),
		u.Material.Name,
		"#" .. u.Color:ToHex(),
		tostring(u.UsePartColor),
		tostring(u.CanCollide),
		tostring(u.CanQuery),
		tostring(u.CanTouch),
		tostring(u.CastShadow)
	)
end

-- a journal of moves: every reparent is recorded so a failed swap puts everything back
type Move = { inst: Instance, from: Instance? }
local function newJournal()
	local journal: { Move } = {}
	local created: { Instance } = {}
	local function move(inst: Instance, to: Instance?)
		table.insert(journal, { inst = inst, from = inst.Parent })
		inst.Parent = to
	end
	local function rollback()
		for i = #journal, 1, -1 do
			journal[i].inst.Parent = journal[i].from
		end
		for i = #created, 1, -1 do
			created[i]:Destroy()
		end
	end
	return move, rollback, created
end

-- ===== status =====
local function status(): string
	local out: { string } = {}
	local lock = ServerStorage:GetAttribute("DevPlayLock")
	table.insert(out, "d52-01 status. DevPlayLock: " .. tostring(lock) .. " (status reads only)")
	for _, side in SIDES do
		local live = liveFolderOf(side)
		local state = stateOf(live)
		local line = string.format("%s (%s.LanternFaces): %s", side.label, if side.label == "Templates" then "ServerStorage.Templates" else "ReplicatedStorage.Assets", state)
		if state == "OTHER" then
			line ..= " [" .. kindsLine(live) .. "]; against the surface spec: " .. table.concat(problemsFor(live, "surface"), "; ")
		end
		table.insert(out, line)
		local undoFolder = undoFolderOf(side)
		if undoFolder == nil then
			table.insert(out, "  undo store ServerStorage.Undo52." .. side.undoName .. ": absent")
		else
			local why = problemsFor(undoFolder, "old")
			table.insert(out, "  undo store ServerStorage.Undo52." .. side.undoName .. ": " .. (if #why == 0 then "the six d4-31 unions" else "NOT the six d4-31 unions: " .. table.concat(why, "; ")))
		end
		if live ~= nil and state ~= "BASE" then
			for _, id in IDS do
				local child = live:FindFirstChild("Face_" .. id)
				if child ~= nil then
					local why = surfaceDeviations(child, id)
					table.insert(out, "  " .. describeUnion(child, id) .. (if #why == 0 then " | spec: met" else " | spec: " .. table.concat(why, "; ")))
				end
			end
		end
	end
	local templatesFolder, assetsFolder = liveFolderOf(SIDES[1]), liveFolderOf(SIDES[2])
	if templatesFolder ~= nil and assetsFolder ~= nil then
		local differences: { string } = {}
		for _, id in IDS do
			local a, b = templatesFolder:FindFirstChild("Face_" .. id), assetsFolder:FindFirstChild("Face_" .. id)
			if a ~= nil and b ~= nil then
				for _, why in pairDifferences(a, b) do
					table.insert(differences, "Face_" .. id .. " " .. why)
				end
			else
				table.insert(differences, "Face_" .. id .. " is missing on one side")
			end
		end
		table.insert(out, "Templates against Assets (CFrame, Size, attribute, look, flags, fidelity): " .. (if #differences == 0 then "equal" else "DIFFERENT: " .. table.concat(differences, "; ")))
	end
	local root = undoRoot()
	if root ~= nil then
		local others: { string } = {}
		for _, child in root:GetChildren() do
			if child.Name ~= "LanternFaces" and child.Name ~= "AssetsLanternFaces" then
				table.insert(others, child.Name)
			end
		end
		table.insert(out, "ServerStorage.Undo52 holds also: " .. (if #others == 0 then "nothing else" else table.concat(others, ", ")))
	end
	table.insert(out, "scratch workspace." .. SCRATCH .. ": " .. (if workspace:FindFirstChild(SCRATCH) ~= nil then "PRESENT (left by a crashed run: destroy it)" else "absent"))
	table.insert(out, "Workspace.Map BaseParts: " .. tostring(mapParts()))
	return table.concat(out, "\n")
end

-- ===== apply =====
local function apply(): string
	checkFrames()
	checkContentNames()
	local templatesSide, assetsSide = SIDES[1], SIDES[2]
	local planned: { Side } = {}
	for _, side in SIDES do
		local live = liveFolderOf(side)
		if live == nil then
			error(side.label .. "'s LanternFaces folder is missing", 0)
		end
		local state = stateOf(live)
		local undoFolder = undoFolderOf(side)
		if state == "BASE" then
			if undoFolder ~= nil then
				error(side.label .. " is BASE but ServerStorage.Undo52." .. side.undoName .. " already exists: a store from an earlier apply is still there; look at it with MODE status first", 0)
			end
			table.insert(planned, side)
		elseif state == "APPLIED" then
			local why = problemsFor(undoFolder, "old")
			if #why > 0 then
				error(side.label .. " is APPLIED but its undo store is not the six d4-31 unions: " .. table.concat(why, "; "), 0)
			end
		else
			error(side.label .. " is neither BASE nor APPLIED [" .. kindsLine(live) .. "]: " .. table.concat(problemsFor(live, "old"), "; "), 0)
		end
	end
	if #planned == 0 then
		error("both sides are already APPLIED, each undo store holds the six d4-31 unions: nothing to apply", 0)
	end
	local root = undoRoot()
	if root ~= nil and not root:IsA("Folder") then
		error("ServerStorage.Undo52 is a " .. root.ClassName .. ", not a Folder", 0)
	end
	if workspace:FindFirstChild(SCRATCH) ~= nil then
		error("workspace." .. SCRATCH .. " exists: scratch from a crashed run; destroy it and run again", 0)
	end
	local mapBefore = mapParts()

	-- the surface unions each planned side will hold: Templates builds its own; Assets copies the Templates six (new, or already there)
	local fresh: { [string]: { [string]: Instance } } = { Templates = {}, Assets = {} }
	local templatesPlanned = table.find(planned, templatesSide) ~= nil
	local assetsPlanned = table.find(planned, assetsSide) ~= nil
	local built: { UnionOperation } = {}
	if templatesPlanned then
		local temp = Instance.new("Folder")
		temp.Name = SCRATCH
		temp.Parent = workspace
		local ok, failure = pcall(function()
			for _, id in IDS do
				local union = buildUnion(id, temp)
				table.insert(built, union)
				fresh.Templates["Face_" .. id] = union
			end
		end)
		temp:Destroy()
		if not ok then
			for _, union in built do
				union:Destroy()
			end
			error("building the unions failed: " .. tostring(failure), 0)
		end
	end
	if assetsPlanned then
		local templatesFolder = liveFolderOf(templatesSide) :: Instance
		for _, id in IDS do
			local source = if templatesPlanned then fresh.Templates["Face_" .. id] else templatesFolder:FindFirstChild("Face_" .. id)
			fresh.Assets["Face_" .. id] = (source :: Instance):Clone()
		end
	end
	local function discardNew()
		for _, group in fresh do
			for _, union in group do
				union:Destroy()
			end
		end
	end
	-- check the new unions before one instance moves
	local early: { string } = {}
	for _, side in planned do
		for _, id in IDS do
			for _, why in surfaceDeviations(fresh[side.label]["Face_" .. id], id) do
				table.insert(early, side.label .. " Face_" .. id .. " " .. why)
			end
		end
	end
	if templatesPlanned and assetsPlanned then
		for _, id in IDS do
			for _, why in pairDifferences(fresh.Templates["Face_" .. id], fresh.Assets["Face_" .. id]) do
				table.insert(early, "Face_" .. id .. " Templates against Assets: " .. why)
			end
		end
	end
	if #early > 0 then
		discardNew()
		error("the new unions do not meet the spec, nothing was changed: " .. table.concat(early, "; "), 0)
	end

	-- the yields are over: look again, then swap with no yield between a park and its replacement
	local back, backWhy = pcall(assertFreeToWrite)
	if not back then
		discardNew()
		error("nothing was changed; " .. tostring(backWhy), 0)
	end
	for _, side in planned do
		if stateOf(liveFolderOf(side)) ~= "BASE" or undoFolderOf(side) ~= nil then
			discardNew()
			error(side.label .. " changed while the unions were building: nothing was changed", 0)
		end
	end
	local move, rollback, created = newJournal()
	local swapped, swapFailure = pcall(function()
		local store = undoRoot()
		if store == nil then
			local folder = Instance.new("Folder")
			folder.Name = "Undo52"
			folder.Parent = ServerStorage
			table.insert(created, folder)
			store = folder
		end
		for _, side in planned do
			local parkIn = Instance.new("Folder")
			parkIn.Name = side.undoName
			parkIn.Parent = store
			table.insert(created, parkIn)
			local live = liveFolderOf(side) :: Instance
			for _, id in IDS do
				local name = "Face_" .. id
				local old = live:FindFirstChild(name) :: Instance
				move(old, parkIn)
				move(fresh[side.label][name], live)
			end
		end
	end)
	local problems: { string } = {}
	if swapped then
		for _, side in planned do
			for _, why in problemsFor(liveFolderOf(side), "surface") do
				table.insert(problems, side.label .. ": " .. why)
			end
			for _, why in problemsFor(undoFolderOf(side), "old") do
				table.insert(problems, side.label .. " undo store: " .. why)
			end
		end
		local a, b = liveFolderOf(templatesSide), liveFolderOf(assetsSide)
		if a ~= nil and b ~= nil and stateOf(a) == "APPLIED" and stateOf(b) == "APPLIED" then
			for _, id in IDS do
				for _, why in pairDifferences(a:FindFirstChild("Face_" .. id) :: Instance, b:FindFirstChild("Face_" .. id) :: Instance) do
					table.insert(problems, "Face_" .. id .. " Templates against Assets: " .. why)
				end
			end
		end
		if mapParts() ~= mapBefore then
			table.insert(problems, string.format("Workspace.Map BaseParts went from %d to %d", mapBefore, mapParts()))
		end
	else
		table.insert(problems, "the swap raised: " .. tostring(swapFailure))
	end
	if #problems > 0 then
		rollback()
		discardNew()
		error("apply was rolled back, the places are as they were: " .. table.concat(problems, "; "), 0)
	end

	local out: { string } = {}
	local labels: { string } = {}
	for _, side in planned do
		table.insert(labels, side.label)
	end
	table.insert(out, string.format("d52-01 apply: %s now hold the surface unions; the d4-31 unions are parked in ServerStorage.Undo52", table.concat(labels, " and ")))
	for _, side in planned do
		local live = liveFolderOf(side) :: Instance
		table.insert(out, side.label .. " (undo store ServerStorage.Undo52." .. side.undoName .. "):")
		for _, id in IDS do
			table.insert(out, "  " .. describeUnion(live:FindFirstChild("Face_" .. id) :: Instance, id))
		end
	end
	table.insert(out, string.format("Workspace.Map BaseParts: %d -> %d", mapBefore, mapParts()))
	return table.concat(out, "\n")
end

-- ===== undo =====
local function undo(): string
	local planned: { Side } = {}
	local left: { string } = {}
	for _, side in SIDES do
		local live = liveFolderOf(side)
		if live == nil then
			error(side.label .. "'s LanternFaces folder is missing", 0)
		end
		local state = stateOf(live)
		local undoFolder = undoFolderOf(side)
		if state == "APPLIED" then
			local why = problemsFor(undoFolder, "old")
			if #why > 0 then
				error(side.label .. " is APPLIED but its undo store is not the six d4-31 unions, so there is nothing to put back: " .. table.concat(why, "; "), 0)
			end
			table.insert(planned, side)
		elseif state == "BASE" then
			if undoFolder ~= nil then
				table.insert(left, side.label .. " is already BASE but ServerStorage.Undo52." .. side.undoName .. " still exists; left alone")
			end
		else
			error(side.label .. " is neither BASE nor APPLIED [" .. kindsLine(live) .. "]: " .. table.concat(problemsFor(live, "surface"), "; "), 0)
		end
	end
	if #planned == 0 then
		error("both sides are already BASE: nothing to undo", 0)
	end
	local mapBefore = mapParts()
	local move, rollback = newJournal()
	local replaced: { Instance } = {}
	local swapped, swapFailure = pcall(function()
		for _, side in planned do
			local live = liveFolderOf(side) :: Instance
			local parked = undoFolderOf(side) :: Instance
			for _, id in IDS do
				local name = "Face_" .. id
				local surface = live:FindFirstChild(name) :: Instance
				local old = parked:FindFirstChild(name) :: Instance
				move(surface, nil)
				table.insert(replaced, surface)
				move(old, live)
			end
		end
	end)
	local problems: { string } = {}
	if swapped then
		for _, side in planned do
			for _, why in problemsFor(liveFolderOf(side), "old") do
				table.insert(problems, side.label .. ": " .. why)
			end
			local parked = undoFolderOf(side)
			if parked ~= nil and #parked:GetChildren() > 0 then
				table.insert(problems, side.label .. " undo store still holds " .. tostring(#parked:GetChildren()) .. " children")
			end
		end
		if mapParts() ~= mapBefore then
			table.insert(problems, string.format("Workspace.Map BaseParts went from %d to %d", mapBefore, mapParts()))
		end
	else
		table.insert(problems, "the swap raised: " .. tostring(swapFailure))
	end
	if #problems > 0 then
		rollback()
		error("undo was rolled back, the places are as they were: " .. table.concat(problems, "; "), 0)
	end
	-- the old unions are back and read back: the surface ones go, then the emptied folders
	for _, surface in replaced do
		surface:Destroy()
	end
	local removed: { string } = {}
	for _, side in planned do
		local parked = undoFolderOf(side)
		if parked ~= nil and #parked:GetChildren() == 0 then
			parked:Destroy()
			table.insert(removed, "ServerStorage.Undo52." .. side.undoName)
		end
	end
	local root = undoRoot()
	if root ~= nil and #root:GetChildren() == 0 then
		root:Destroy()
		table.insert(removed, "ServerStorage.Undo52")
	end
	local out: { string } = {}
	table.insert(out, string.format("d52-01 undo: %d surface unions destroyed, %d d4-31 unions back; removed %s", #replaced, #replaced, if #removed == 0 then "nothing" else table.concat(removed, ", ")))
	for _, side in planned do
		table.insert(out, string.format("%s: %s", side.label, stateOf(liveFolderOf(side))))
	end
	for _, note in left do
		table.insert(out, note)
	end
	table.insert(out, string.format("Workspace.Map BaseParts: %d -> %d", mapBefore, mapParts()))
	return table.concat(out, "\n")
end

if MODE == "status" then
	return status()
elseif MODE == "apply" then
	return apply()
end
return undo()
