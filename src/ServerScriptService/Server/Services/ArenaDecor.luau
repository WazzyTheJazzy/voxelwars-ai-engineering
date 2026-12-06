--!strict
--[[
	ArenaDecor (Polish only)
	========================
	Dresses every match map from ServerStorage.ArenaDecor.<ModeId> (architecture-arenas.md section 3): one clone of a
	validated set, pivoted to the arena's frame (the top centre of local cell (0, 0, 0)) and parented as a Model named
	Decor directly under the arena folder, between Build/Setup and Spawning. Decor is never solid, queryable or
	touchable, never sits under Blocks or Props, and changes no block rule, bot path or raycast. This module is the one
	writer of everything under each Decor. Main requires it only with Theme.Polish.Enabled.
	  Init()                    validates every set once (fails closed per set, one warning each), seeds the Workspace
	                            part counter and keeps it with DescendantAdded/Removing, listens for BedDestroyed
	  Dress(match)              "Full", "Core" or "none:<mode|set|state|bounds|count|budget>"; never yields
	  Admit(...)                the pure admission rule: Full, Full with reclaim, Core, Core with reclaim, none
	  Frame(match)              the set's frame in the world
	  ValidateSet(set, modeId)  (ok, issues): the static class rules, part flags, refused classes, tags and caps,
	                            and item 7 on each block isle: attributes, parts, grid, look, faces, overlap
	  Report()                  sets, dressed arenas, skips, sheds, the counter, overrides and costs
	The live shed: once the counter passes PartCeiling, one deferred step removes decor groups (Training first, then
	the newest arena; Extra groups in row order, then Core groups in reverse) until the excess is gone or no decor
	is left. A shed group never comes back in that match. The one reaction: a broken Bed Wars bed hides that team's
	banner cloths and darkens its lantern. Studio only: _SetCeiling, _SetMaxDressed, _SetMaxTraining, _SetReact and
	_SetShed; a nil argument restores the row. The geometry helpers are shared with VoxelTest.ArenaHarness (C124).
	Release 4 Wave A, A4 (scratchpad r4wa4/contract.md): a match MatchService started paced (Config.Scale.Build) is
	dressed on its BuildBudget job's thread. There Dress first waits for the next frame, first in line (Settle), so every
	part made before it has passed DescendantAdded, then admits against the running counter instead of a fresh count of
	the whole Workspace, and its clone and parenting (a set holds at most PartsPerArena parts) is one budget step. Any
	other caller, and every match off the switch, is dressed as before, with the fresh count and without a yield.
	Release 4 Wave B (scratchpad r4wb/contract.md section 7): a match is dressed for the map it pinned at Build
	(MapRows.VariantOf). A B map whose rows say DecorSet "B" (Bed Wars, Training) is dressed from the B store,
	ServerStorage.<Config.MapFit.DecorStore>, checked against MapRows.DecorRows(mode, "B") (keep-out and zones derived
	from the B rows); every other match from ServerStorage.ArenaDecor against its Meta.ArenaDecor row, as before. Init
	looks at the B store after the A store and the counter, in its own pcall, and only with the master on or in Studio:
	a live server with Config.MapFit off never reads it. ValidateSet(set, modeId, variant?) and Set(modeId, variant?)
	take the variant ("A" when nil); Report() gains setsB and storeB.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Blocks = require(Shared:WaitForChild("Blocks"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
local BuildBudget = require(script.Parent:WaitForChild("BuildBudget"))
local MapRows = require(script.Parent.Parent:WaitForChild("MapRows"))

export type Box = { Min: Vector3, Max: Vector3 }
export type GroupInfo =
	{ Name: string, Tier: string, MinTeams: number?, Parts: number, Tris: number }
export type SetInfo = { Groups: { GroupInfo }, Parts: number, CoreParts: number, Tris: number }
type SetEntry = {
	Ok: boolean,
	Issues: { string },
	Template: Model?,
	Info: SetInfo,
	Version: string?,
	StandIns: number,
	BoxStandIns: number,
	UndersideInBuild: { count: number, maxHalf: number },
	Isles: { count: number, parts: number },
}
type Dressed = {
	Decor: Model,
	Match: any,
	Mode: string,
	Training: boolean,
	Tier: string,
	Groups: { string },
	Left: { string },
	Shed: { string },
	Seq: number,
	Parts: number,
	LiveAtDress: number,
	Reclaim: number,
}

local ROWS: any =
	assert((Config.Meta :: any).ArenaDecor, "ArenaDecor needs Config.Meta.ArenaDecor (Polish)")
local B: number = Config.BLOCK
local HALF = B / 2
local EPS: number = ROWS.OverlapEpsilon
local SLACK: number = ROWS.ZoneSlack
local CLASS_ATTRIBUTE: string = ROWS.ClassAttribute
local KIT_ATTRIBUTE: string = ROWS.KitAttribute
local STANDIN_ATTRIBUTE: string = ROWS.StandInAttribute
local TRIS_ATTRIBUTE: string = ROWS.TrisAttribute
local VERSION_ATTRIBUTE: string = ROWS.VersionAttribute
local MODE_ATTRIBUTE = "DecorMode"
local TIER_ATTRIBUTE = "DecorTier"
local PARTS_ATTRIBUTE = "DecorParts"
local GROUPS_ATTRIBUTE = "DecorGroups"
local SHADOWLESS: { [string]: boolean } = { Backdrop = true, Underside = true, Inlay = true }
local MS = 1000 -- Report().costs is in milliseconds
local PIVOT_SLACK = 1e-3 -- studs: a set's WorldPivot counts as the identity
local AXIS_DOT = 0.9999 -- a pivot whose up axis is this close to +Y turns about Y only
local YAW_SLACK = 0.5 -- degrees off a multiple of CellSkin.YawStep
local ISLE: any = assert(ROWS.BlockIsle, "ArenaDecor needs Meta.ArenaDecor.BlockIsle (REVISION 2)")
local TEXTURES: any = (Config.Meta :: any).Textures
local WHITE = Color3.new(1, 1, 1)
local ISLE_AXIS_DOT = 0.9999 -- an isle part's RightVector.X and UpVector.Y: axis-aligned in the set frame
local FACE_CLASSES = { "Texture", "Decal" }

local ArenaDecor = {}

local sets: { [string]: SetEntry } = {}
local setsB: { [string]: SetEntry } = {} -- Release 4 Wave B: the B store's sets (MapRows.StoreModes())
local dressed: { [number]: Dressed } = {}
local skipped: { [string]: number } = {}
local warnedBounds: { [string]: boolean } = {}
local liveParts = 0
local ceiling: number = ROWS.PartCeiling
local maxDressed: number = ROWS.MaxDressedArenas
local maxTraining: number = ROWS.MaxDressedTraining
local reactOn: boolean = ROWS.BedOut.Enabled
local shedOn: boolean = ROWS.Shed.Enabled
local shedQueued = false
local shedTotal = 0
local storeFound = false
local storeBFound = false
local initialized = false
local seq = 0
local costLast, costMax = 0, 0

-- ─── Geometry (local studs in a set's frame) ──────────────────────────────

local function boxOf(cframe: CFrame, size: Vector3, frame: CFrame?): Box
	local h = size / 2
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for i = 0, 7 do
		local sx = if i % 2 == 0 then -1 else 1
		local sy = if (i // 2) % 2 == 0 then -1 else 1
		local sz = if i // 4 == 0 then -1 else 1
		local p = cframe:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
		if frame then
			p = frame:PointToObjectSpace(p)
		end
		lo, hi = lo:Min(p), hi:Max(p)
	end
	return { Min = lo, Max = hi }
end

-- The AABB of a model's GetBoundingBox corners, in `frame` (the world when nil).
function ArenaDecor.ModelBox(model: Model, frame: CFrame?): Box
	local cframe, size = model:GetBoundingBox()
	return boxOf(cframe, size, frame)
end

function ArenaDecor.PartBox(part: BasePart, frame: CFrame?): Box
	return boxOf(part.CFrame, part.Size, frame)
end

-- Strict: boxes that only meet within OverlapEpsilon do not overlap.
function ArenaDecor.Overlaps(a: Box, b: Box): boolean
	return a.Min.X < b.Max.X - EPS
		and a.Max.X > b.Min.X + EPS
		and a.Min.Y < b.Max.Y - EPS
		and a.Max.Y > b.Min.Y + EPS
		and a.Min.Z < b.Max.Z - EPS
		and a.Max.Z > b.Min.Z + EPS
end

local function overlapsFlat(a: Box, b: Box): boolean
	return a.Min.X < b.Max.X - EPS
		and a.Max.X > b.Min.X + EPS
		and a.Min.Z < b.Max.Z - EPS
		and a.Max.Z > b.Min.Z + EPS
end

function ArenaDecor.Inside(a: Box, b: Box, slack: number): boolean
	return a.Min.X >= b.Min.X - slack
		and a.Max.X <= b.Max.X + slack
		and a.Min.Y >= b.Min.Y - slack
		and a.Max.Y <= b.Max.Y + slack
		and a.Min.Z >= b.Min.Z - slack
		and a.Max.Z <= b.Max.Z + slack
end

-- Local cell (x, y, z) in local studs.
function ArenaDecor.CellBox(x: number, y: number, z: number): Box
	return {
		Min = Vector3.new(x * B - HALF, y * B - B, z * B - HALF),
		Max = Vector3.new(x * B + HALF, y * B, z * B + HALF),
	}
end

-- A mode's keep-out box in local studs, grown by `margin`.
function ArenaDecor.KeepOut(rows: any, margin: number): Box
	local cells = rows.KeepOutCells
	local grow = Vector3.one * margin
	return {
		Min = ArenaDecor.CellBox(cells.Min.X, cells.Min.Y, cells.Min.Z).Min - grow,
		Max = ArenaDecor.CellBox(cells.Max.X, cells.Max.Y, cells.Max.Z).Max + grow,
	}
end

-- The local cells a box strictly overlaps.
function ArenaDecor.CellRange(b: Box): (Vector3, Vector3)
	local lo = Vector3.new(
		math.floor((b.Min.X + HALF + EPS) / B),
		math.floor((b.Min.Y + EPS) / B) + 1,
		math.floor((b.Min.Z + HALF + EPS) / B)
	)
	local hi = Vector3.new(
		math.floor((b.Max.X + HALF - EPS) / B),
		math.floor((b.Max.Y - EPS) / B) + 1,
		math.floor((b.Max.Z + HALF - EPS) / B)
	)
	return lo, hi
end

local function countParts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
ArenaDecor.CountParts = countParts

-- The design key a placed model is: StandInFor on a stand-in (whose KitArt names the piece standing in), else
-- KitArt, else its name.
local function keyOf(model: Instance): string
	local standIn = model:GetAttribute(STANDIN_ATTRIBUTE)
	if type(standIn) == "string" then
		return standIn
	end
	local key = model:GetAttribute(KIT_ATTRIBUTE)
	return if type(key) == "string" then key else model.Name
end
ArenaDecor.KeyOf = keyOf

-- The cells an Inlay covers (y 0 in the result): footprint overlap greater than InlayCover on each axis, the
-- octagon per Footprints for the keys that have one.
function ArenaDecor.CoveredCells(model: Model, b: Box): { Vector3 }
	local footprint = ROWS.Footprints[keyOf(model)]
	local cover: number = ROWS.InlayCover
	local cx, cz = (b.Min.X + b.Max.X) / 2, (b.Min.Z + b.Max.Z) / 2
	local reach = b
	if footprint then
		local h: number = footprint.Half
		reach = {
			Min = Vector3.new(cx - h, b.Min.Y, cz - h),
			Max = Vector3.new(cx + h, b.Max.Y, cz + h),
		}
	end
	local lo, hi = ArenaDecor.CellRange(reach)
	local out: { Vector3 } = {}
	for x = lo.X, hi.X do
		for z = lo.Z, hi.Z do
			local x0, x1 = x * B - HALF + cover, x * B + HALF - cover
			local z0, z1 = z * B - HALF + cover, z * B + HALF - cover
			local hit: boolean
			if footprint then
				-- the shrunk cell's nearest point to the octagon's centre, on each axis
				local nx = math.max(x0 - cx, 0, cx - x1)
				local nz = math.max(z0 - cz, 0, cz - z1)
				local h: number = footprint.Half
				hit = nx < h and nz < h and nx + nz < 2 * h - footprint.Chamfer
			else
				hit = b.Min.X < x1 and b.Max.X > x0 and b.Min.Z < z1 and b.Max.Z > z0
			end
			if hit then
				table.insert(out, Vector3.new(x, 0, z))
			end
		end
	end
	return out
end

-- The listed wall face a WallSkin box sits on, or nil.
function ArenaDecor.WallFace(b: Box, rows: any): any?
	local wall = ROWS.WallSkin
	for _, f in rows.Faces or {} do
		local alongX = f.Axis == "X"
		local normalLo = if alongX then b.Min.X else b.Min.Z
		local normalHi = if alongX then b.Max.X else b.Max.Z
		local latLo = if alongX then b.Min.Z else b.Min.X
		local latHi = if alongX then b.Max.Z else b.Max.X
		local roomSide, depth
		if f.Into > 0 then
			roomSide, depth = normalLo >= f.At - EPS, normalHi - f.At
		else
			roomSide, depth = normalHi <= f.At + EPS, f.At - normalLo
		end
		local limit: number = if b.Min.Y < wall.HighFrom then wall.LowDepth else wall.HighDepth
		local ok = roomSide
			and depth <= limit + EPS
			and latLo >= f.Span[1] - EPS
			and latHi <= f.Span[2] + EPS
			and b.Max.Y <= f.Top + EPS
		if ok then
			for _, gap in f.Gaps do
				if latLo < gap[2] - EPS and latHi > gap[1] + EPS then
					ok = false
					break
				end
			end
		end
		if ok then
			return f
		end
	end
	return nil
end

local function yawOnStep(pivot: CFrame, step: number): boolean
	if pivot.UpVector.Y < AXIS_DOT then
		return false
	end
	local look = pivot.LookVector
	local yaw = math.deg(math.atan2(look.X, look.Z)) % step
	return yaw < YAW_SLACK or yaw > step - YAW_SLACK
end

-- ─── Validation (once, at boot; fails closed per set) ─────────────────────

-- The model's class rule, statically (the real map's half is C124's Clear). One string per failing model.
local function classIssue(model: Model, class: string, group: string, rows: any, b: Box): string?
	local why: { string } = {}
	local function inZone(): boolean
		for _, z in rows.Zones or {} do
			if
				z.Class == class
				and table.find(z.Groups, group)
				and ArenaDecor.Inside(b, z.Box, SLACK)
			then
				return true
			end
		end
		return false
	end
	local size = b.Max - b.Min
	local half = math.max(size.X, size.Z) / 2
	local mx, mz = (b.Min.X + b.Max.X) / 2, (b.Min.Z + b.Max.Z) / 2
	if class == "Backdrop" then
		if ArenaDecor.Overlaps(b, ArenaDecor.KeepOut(rows, rows.Margin or ROWS.Margin)) then
			table.insert(why, "inside the keep-out box and margin")
		end
		local far = 0
		for _, x in { b.Min.X, b.Max.X } do
			for _, z in { b.Min.Z, b.Max.Z } do
				far = math.max(far, math.sqrt(x * x + z * z))
			end
		end
		if far > ROWS.BackdropMaxRadius + EPS then
			table.insert(why, string.format("reaches %.1f studs out", far))
		end
		if b.Min.Y < ROWS.BackdropY.Min - EPS or b.Max.Y > ROWS.BackdropY.Max + EPS then
			table.insert(why, "outside BackdropY")
		end
	elseif class == "Underside" then
		if not inZone() then
			table.insert(why, "outside its Underside zones")
		end
		if rows.UndersideHang then
			local hang = ROWS.UndersideHang
			if half > hang.MaxHalf + EPS then
				table.insert(why, string.format("half-width %.2f", half))
			end
			local cx, cz = math.floor((mx + HALF) / B), math.floor((mz + HALF) / B)
			local inset: number = hang.CellInset
			if
				b.Min.X < cx * B - HALF + inset - EPS
				or b.Max.X > cx * B + HALF - inset + EPS
				or b.Min.Z < cz * B - HALF + inset - EPS
				or b.Max.Z > cz * B + HALF - inset + EPS
			then
				table.insert(why, "not inside one hang cell")
			end
		end
	elseif class == "Inlay" then
		if size.Y > ROWS.InlayMaxHeight + EPS then
			table.insert(why, string.format("height %.2f", size.Y))
		end
		if not inZone() then
			table.insert(why, "outside its Inlay zones")
		end
	elseif class == "CellSkin" then
		local skin = ROWS.CellSkin
		if not yawOnStep(model:GetPivot(), skin.YawStep) then
			table.insert(why, "yaw off YawStep")
		end
		if half > skin.MaxHalf + EPS or size.Y > skin.MaxHeight + EPS then
			table.insert(why, string.format("half %.2f, height %.2f", half, size.Y))
		end
		if
			math.abs(mx - B * math.round(mx / B)) > skin.CentreSlack
			or math.abs(mz - B * math.round(mz / B)) > skin.CentreSlack
		then
			table.insert(why, "off a cell centre")
		end
		if math.abs(b.Min.Y) > skin.BottomSlack then
			table.insert(why, string.format("bottom at %.2f", b.Min.Y))
		end
		if not inZone() then
			table.insert(why, "outside its CellSkin zones")
		end
	elseif class == "WallSkin" then
		if not ArenaDecor.WallFace(b, rows) then
			table.insert(why, "on no listed wall face")
		end
	elseif class == "BlockSkin" then
		if not inZone() then
			table.insert(why, "outside its BlockSkin zones")
		end
	end
	return if #why > 0 then table.concat(why, ", ") else nil
end

local function isBoxStandIn(model: Model): boolean
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.ClassName ~= "Part" then
			return false
		end
	end
	return true
end

local function partIssue(part: BasePart, class: string): string?
	local bad: { string } = {}
	if not part.Anchored then
		table.insert(bad, "not Anchored")
	end
	if part.CanCollide then
		table.insert(bad, "CanCollide")
	end
	if part.CanQuery then
		table.insert(bad, "CanQuery")
	end
	if part.CanTouch then
		table.insert(bad, "CanTouch")
	end
	if SHADOWLESS[class] and part.CastShadow then
		table.insert(bad, "CastShadow")
	end
	return if #bad > 0 then table.concat(bad, ", ") else nil
end

-- Item 7 helpers: a Size axis is a whole (odd under TileParity "odd") number of cells, and a corner coordinate
-- (already offset onto the cell lines) is a whole number of cells, each within GridSlack.
local function cellsOk(studs: number): boolean
	local n = math.round(studs / B)
	return n >= 1
		and math.abs(studs - n * B) <= ISLE.GridSlack
		and (ISLE.TileParity ~= "odd" or n % 2 == 1)
end

local function onLine(cells: number): boolean
	return math.abs(cells - math.round(cells)) <= ISLE.GridSlack
end

local function colourNear(a: Color3, b: Color3): boolean
	local s: number = ISLE.ColorSlack
	return math.abs(a.R - b.R) <= s and math.abs(a.G - b.G) <= s and math.abs(a.B - b.B) <= s
end

local function faces(part: BasePart): { Instance }
	local out: { Instance } = {}
	for _, child in part:GetChildren() do
		for _, class in FACE_CLASSES do
			if child:IsA(class) then
				table.insert(out, child)
				break
			end
		end
	end
	return out
end

-- c: on the grid, axis-aligned in the set frame.
local function gridIssue(part: BasePart): string?
	local cf, size = part.CFrame, part.Size
	if cf.RightVector.X < ISLE_AXIS_DOT or cf.UpVector.Y < ISLE_AXIS_DOT then
		return "not axis-aligned"
	end
	if not (cellsOk(size.X) and cellsOk(size.Y) and cellsOk(size.Z)) then
		return string.format(
			"size %.3f, %.3f, %.3f is not %s whole cells",
			size.X,
			size.Y,
			size.Z,
			ISLE.TileParity
		)
	end
	local min = cf.Position - size / 2
	if not (onLine((min.X + HALF) / B) and onLine(min.Y / B) and onLine((min.Z + HALF) / B)) then
		return string.format("corner %.3f, %.3f, %.3f is off the cell lines", min.X, min.Y, min.Z)
	end
	return nil
end

-- d: drawn as VoxelService.SetBlock draws the block (or the Textured fallback), and no map-block attribute.
local function lookIssue(part: BasePart, def: any): string?
	if part:GetAttribute("Block") ~= nil or part:GetAttribute("Key") ~= nil then
		return "carries Block or Key"
	end
	local variant = ISLE.Look == "Variant" and def.Variant ~= nil
	local material = if ISLE.Look == "Variant" then def.Material else Enum.Material.SmoothPlastic
	local look = if variant then def.Variant else ""
	local colour: Color3 = if variant then def.Tint or WHITE else def.Color
	if part.Material ~= material or part.MaterialVariant ~= look then
		return "material " .. part.Material.Name .. "/" .. part.MaterialVariant
	end
	if not colourNear(part.Color, colour) then
		return "colour " .. part.Color:ToHex()
	end
	if math.abs(part.Transparency - (def.Transparency or 0)) > ISLE.ColorSlack then
		return "transparency " .. part.Transparency
	end
	return nil
end

-- e: the top face where SetBlock puts one, and no other face (the Textured look: six Face<NormalId>).
local function faceIssue(part: BasePart, def: any, role: string): string?
	local found = faces(part)
	local tile: number = TEXTURES.StudsPerTile
	if ISLE.Look ~= "Variant" then
		local seen: { [string]: boolean } = {}
		local distinct = 0
		for _, face in found do
			local tex = face :: Texture
			if
				not face:IsA("Texture")
				or face.Name ~= "Face" .. tex.Face.Name
				or tex.StudsPerTileU ~= tile
				or tex.StudsPerTileV ~= tile
			then
				return face.Name .. " is not a Face<NormalId> Texture at StudsPerTile " .. tile
			end
			if not seen[tex.Face.Name] then
				seen[tex.Face.Name] = true
				distinct += 1
			end
		end
		return if #found == 6 and distinct == 6 then nil else #found .. " faces, wants 6"
	end
	local faceName = def.TopFace
	local wantsTop = role == ISLE.TopRole and faceName ~= nil and TEXTURES.GrassTopOverlay == true
	if not wantsTop then
		return if #found == 0 then nil else #found .. " faces where none belongs"
	end
	local folder = ReplicatedStorage:FindFirstChild("Assets")
	folder = folder and folder:FindFirstChild(TEXTURES.FacesFolder)
	local template = folder and folder:FindFirstChild(faceName)
	local face = found[1]
	if #found ~= 1 or not face:IsA("Texture") or face.Name ~= "TopFace" then
		return #found .. " faces, wants one Texture named TopFace"
	end
	local tex = face :: Texture
	if
		not template
		or not template:IsA("Texture")
		or tex.Face ~= Enum.NormalId.Top
		or tex.Texture ~= template.Texture
		or tex.StudsPerTileU ~= tile
		or tex.StudsPerTileV ~= tile
	then
		return "TopFace is not " .. tostring(faceName) .. " on Top at StudsPerTile " .. tile
	end
	return nil
end

-- Item 7 (section 3a) on one block isle: a, then per part b and the first of c, d and e it fails, then f.
local function isleIssue(model: Model, class: string, add: (string) -> (), entry: SetEntry)
	local path = model:GetFullName()
	entry.Isles.count += 1
	if not ISLE.Classes[class] then
		add(path .. ": isle class " .. class)
	end
	for _, name in { ISLE.IdAttribute, ISLE.ShapeAttribute, ISLE.ThemeAttribute } do
		if type(model:GetAttribute(name)) ~= "string" then
			add(path .. ": no " .. name)
		end
	end
	local boxes: { { Box: Box, Path: string } } = {}
	for _, d in model:GetDescendants() do
		if not d:IsA("BasePart") then
			continue
		end
		entry.Isles.parts += 1
		local part = d :: BasePart
		local blockId = part:GetAttribute(ISLE.BlockAttribute)
		local role = part:GetAttribute(ISLE.RoleAttribute)
		local def = if type(blockId) == "string" then (Blocks :: any)[blockId] else nil
		local why: string? = nil
		if
			part.Parent ~= model
			or part.ClassName ~= "Part"
			or (part :: Part).Shape ~= Enum.PartType.Block
		then
			why = "not a Block Part directly under its isle"
		elseif type(blockId) ~= "string" or not ISLE.Blocks[blockId] or not def then
			why = "IsleBlock " .. tostring(blockId)
		elseif type(role) ~= "string" or not ISLE.Roles[role] then
			why = "IsleRole " .. tostring(role)
		elseif string.match(part.Name, "^" .. ISLE.PartPrefix .. blockId .. "_%d+$") == nil then
			why = "not named " .. ISLE.PartPrefix .. blockId .. "_<n>"
		else
			why = gridIssue(part) or lookIssue(part, def) or faceIssue(part, def, role)
		end
		if why then
			add(part:GetFullName() .. ": " .. why)
		end
		table.insert(boxes, { Box = ArenaDecor.PartBox(part), Path = part.Name })
	end
	for i = 1, #boxes do
		for j = i + 1, #boxes do
			if ArenaDecor.Overlaps(boxes[i].Box, boxes[j].Box) then
				add(string.format("%s: %s overlaps %s", path, boxes[i].Path, boxes[j].Path))
			end
		end
	end
end

local function inspectModels(
	folder: Instance,
	group: string,
	rows: any,
	add: (string) -> (),
	entry: SetEntry,
	inlays: { { Box: Box, Path: string } }
): number
	local tris = 0
	local keepOut = ArenaDecor.KeepOut(rows, 0)
	for _, child in folder:GetChildren() do
		local path = child:GetFullName()
		local class = child:GetAttribute(CLASS_ATTRIBUTE)
		if
			not child:IsA("Model")
			or child:GetAttribute(KIT_ATTRIBUTE) == nil
			or type(class) ~= "string"
			or not table.find(ROWS.Classes, class)
		then
			add(path .. ": not a placed Model with KitArt and a DecorClass")
			continue
		end
		local model = child :: Model
		local t = model:GetAttribute(TRIS_ATTRIBUTE)
		if type(t) == "number" then
			tris += t
		else
			add(path .. ": no DecorTris")
		end
		if countParts(model) == 0 then
			add(path .. ": holds no part")
			continue
		end
		if model:GetAttribute(STANDIN_ATTRIBUTE) ~= nil then
			entry.StandIns += 1
			if isBoxStandIn(model) then
				entry.BoxStandIns += 1
			end
		end
		if entry.Version == nil then
			local v = model:GetAttribute(VERSION_ATTRIBUTE)
			entry.Version = if type(v) == "string" then v else nil
		end
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				local bad = partIssue(d, class)
				if bad then
					add(d:GetFullName() .. ": " .. bad)
				end
			end
		end
		if model:GetAttribute(KIT_ATTRIBUTE) == ISLE.KitArt then
			isleIssue(model, class, add, entry)
		end
		local b = ArenaDecor.ModelBox(model)
		local why = classIssue(model, class, group, rows, b)
		if why then
			add(string.format("%s (%s): %s", path, class, why))
		end
		if class == "Inlay" then
			table.insert(inlays, { Box = b, Path = path })
		elseif
			class == "Underside"
			and rows.BoundsFromBuild
			and ArenaDecor.Overlaps(b, keepOut)
		then
			local size = b.Max - b.Min
			local inBuild = entry.UndersideInBuild
			inBuild.count += 1
			inBuild.maxHalf = math.max(inBuild.maxHalf, math.max(size.X, size.Z) / 2)
		end
	end
	return tris
end

-- Release 4 Wave B: the caller passes the mode row the set is checked against (A: Meta.ArenaDecor.Modes[modeId]; B:
-- MapRows.DecorRows(modeId, "B")).
local function inspectSet(
	set: Instance,
	modeId: string,
	rows: any
): (boolean, { string }, SetEntry?)
	local issues: { string } = {}
	local function add(text: string)
		table.insert(issues, text)
	end
	if not rows or not set:IsA("Model") then
		add(set:GetFullName() .. ": not a Model, or no Modes row for " .. modeId)
		return false, issues, nil
	end
	local template = set :: Model
	local pivot = template.WorldPivot
	if
		pivot.Position.Magnitude > PIVOT_SLACK
		or pivot.UpVector.Y < AXIS_DOT
		or pivot.LookVector.Z > -AXIS_DOT
	then
		add(template:GetFullName() .. ": WorldPivot is not the identity")
	end
	local named: { [string]: boolean } = {}
	for _, g in rows.Groups do
		named[g.Name] = true
	end
	for _, child in template:GetChildren() do
		if not child:IsA("Folder") or not named[child.Name] then
			add(child:GetFullName() .. ": not a Folder named as a Groups row")
		end
	end
	if #CollectionService:GetTags(template) > 0 then
		add(template:GetFullName() .. ": carries a tag")
	end
	for _, d in template:GetDescendants() do
		if #CollectionService:GetTags(d) > 0 then
			add(d:GetFullName() .. ": carries a tag")
		end
		for _, class in ROWS.RefuseClasses do
			if d:IsA(class) then
				add(d:GetFullName() .. ": refused class " .. class)
				break
			end
		end
	end
	local entry: SetEntry = {
		Ok = false,
		Issues = issues,
		Template = template,
		Info = { Groups = {}, Parts = 0, CoreParts = 0, Tris = 0 },
		Version = nil,
		StandIns = 0,
		BoxStandIns = 0,
		UndersideInBuild = { count = 0, maxHalf = 0 },
		Isles = { count = 0, parts = 0 },
	}
	local v = template:GetAttribute(VERSION_ATTRIBUTE)
	entry.Version = if type(v) == "string" then v else nil
	local inlays: { { Box: Box, Path: string } } = {}
	local info = entry.Info
	for _, g in rows.Groups do
		local folder = template:FindFirstChild(g.Name)
		local parts, tris = 0, 0
		if folder then
			tris = inspectModels(folder, g.Name, rows, add, entry, inlays)
			parts = countParts(folder)
		else
			add(template:GetFullName() .. ": missing group " .. g.Name)
		end
		table.insert(info.Groups, {
			Name = g.Name,
			Tier = g.Tier,
			MinTeams = g.MinTeams,
			Parts = parts,
			Tris = tris,
		})
		info.Parts += parts
		info.Tris += tris
		if g.Tier == "Core" then
			info.CoreParts += parts
		end
	end
	for i = 1, #inlays do
		for j = i + 1, #inlays do
			if overlapsFlat(inlays[i].Box, inlays[j].Box) then
				add(inlays[i].Path .. " overlaps " .. inlays[j].Path)
			end
		end
	end
	if countParts(template) ~= info.Parts then
		add(template:GetFullName() .. ": parts outside its group folders")
	end
	if info.Parts > ROWS.PartsPerArena then
		add(string.format("%s: %d parts", template:GetFullName(), info.Parts))
	end
	if info.Tris > ROWS.TrisPerArena then
		add(string.format("%s: %d triangles", template:GetFullName(), info.Tris))
	end
	entry.Ok = #issues == 0
	return entry.Ok, issues, entry
end

-- Release 4 Wave B: against the variant's row (MapRows.DecorRows); with no variant, the A row, as before.
function ArenaDecor.ValidateSet(
	set: Instance,
	modeId: string,
	variant: string?
): (boolean, { string })
	local ok, issues = inspectSet(set, modeId, MapRows.DecorRows(modeId, variant or "A"))
	return ok, issues
end

-- ─── Admission ────────────────────────────────────────────────────────────

--[[
	Pure. info.Groups rows carry Name, Tier, MinTeams? and Parts. Returns the tier ("Full", "Core" or "none"), the
	group names in row order and the parts a reclaim must free first (0 when none is needed).
]]
function ArenaDecor.Admit(
	live: number,
	info: any,
	teams: number,
	ceilingParts: number,
	headroom: number,
	coreFallback: boolean,
	reclaimable: number
): (string, { string }, number)
	local full: { string }, core: { string } = {}, {}
	local fullParts, coreParts = 0, 0
	for _, g in info.Groups do
		if g.MinTeams == nil or g.MinTeams <= teams then
			table.insert(full, g.Name)
			fullParts += g.Parts
			if g.Tier == "Core" then
				table.insert(core, g.Name)
				coreParts += g.Parts
			end
		end
	end
	local fullOver = live + fullParts + headroom - ceilingParts
	if fullOver <= 0 then
		return "Full", full, 0
	end
	if reclaimable > 0 and fullOver <= reclaimable then
		return "Full", full, fullOver
	end
	if coreFallback and #core > 0 then
		local coreOver = live + coreParts + headroom - ceilingParts
		if coreOver <= 0 then
			return "Core", core, 0
		end
		if reclaimable > 0 and coreOver <= reclaimable then
			return "Core", core, coreOver
		end
	end
	return "none", {}, 0
end

local function partsOf(info: SetInfo, chosen: { string }): number
	local n = 0
	for _, g in info.Groups do
		if table.find(chosen, g.Name) then
			n += g.Parts
		end
	end
	return n
end

-- Extra groups in row order, then Core groups in reverse row order.
local function shedOrder(info: SetInfo, chosen: { string }): { string }
	local order: { string } = {}
	for _, g in info.Groups do
		if g.Tier ~= "Core" and table.find(chosen, g.Name) then
			table.insert(order, g.Name)
		end
	end
	for i = #info.Groups, 1, -1 do
		local g = info.Groups[i]
		if g.Tier == "Core" and table.find(chosen, g.Name) then
			table.insert(order, g.Name)
		end
	end
	return order
end

local function prune()
	for id, entry in dressed do
		if entry.Match.State == "Closed" or not entry.Decor:IsDescendantOf(workspace) then
			dressed[id] = nil
		end
	end
end

local function countDressed(training: boolean): number
	local n = 0
	for _, entry in dressed do
		if entry.Training == training then
			n += 1
		end
	end
	return n
end

local function trainingDecorParts(): number
	local n = 0
	for _, entry in dressed do
		if entry.Training then
			n += entry.Parts
		end
	end
	return n
end

-- A reclaim: whole Training sets, newest first, until `need` parts are freed.
local function shedTraining(need: number)
	local list: { Dressed } = {}
	for _, entry in dressed do
		if entry.Training then
			table.insert(list, entry)
		end
	end
	table.sort(list, function(a: Dressed, b: Dressed): boolean
		return a.Seq > b.Seq
	end)
	local freed = 0
	for _, entry in list do
		if freed >= need then
			break
		end
		freed += entry.Parts
		shedTotal += #entry.Left
		dressed[entry.Match.Id] = nil
		entry.Decor:Destroy()
	end
end

-- ─── Shed ─────────────────────────────────────────────────────────────────

-- True when `entry` sheds before `current`: Training first (Shed.TrainingFirst), then the newest.
local function shedsBefore(entry: Dressed, current: Dressed): boolean
	if ROWS.Shed.TrainingFirst and entry.Training ~= current.Training then
		return entry.Training
	end
	return entry.Seq > current.Seq
end

local function pickVictim(): Dressed?
	local best: Dressed? = nil
	for _, entry in dressed do
		if #entry.Left > 0 and entry.Decor.Parent ~= nil then
			local current = best
			if not current or shedsBefore(entry, current) then
				best = entry
			end
		end
	end
	return best
end

-- The excess is taken from the counter once and lowered by each shed group's own part count, so the step is
-- right whether the counter's Removing events arrive at once or deferred.
local function shed()
	shedQueued = false
	if not shedOn then
		return
	end
	prune()
	local excess = liveParts - ceiling
	while excess > 0 do
		local entry = pickVictim()
		if not entry then
			return
		end
		local name = table.remove(entry.Left, 1) :: string
		local group = entry.Decor:FindFirstChild(name)
		local removed = if group then countParts(group) else 0
		if group then
			group:Destroy()
		end
		excess -= removed
		entry.Parts -= removed
		table.insert(entry.Shed, name)
		entry.Decor:SetAttribute(ROWS.ShedAttribute, table.concat(entry.Shed, ","))
		shedTotal += 1
	end
end

local function queueShed()
	if shedQueued or not shedOn or liveParts <= ceiling or next(dressed) == nil then
		return
	end
	shedQueued = true
	task.defer(shed)
end

-- ─── Dress ────────────────────────────────────────────────────────────────

function ArenaDecor.Frame(match: any): CFrame
	return CFrame.new(Grid.Center(match.Arena.OriginCell) + Vector3.new(0, B / 2, 0))
end

local function skip(match: any, reason: string): string
	skipped[reason] = (skipped[reason] or 0) + 1
	local folder = match.Arena and match.Arena.Folder
	if folder then
		folder:SetAttribute(ROWS.SkippedAttribute, reason)
	end
	return "none:" .. reason
end

local function boundsMatch(match: any, cells: Box): boolean
	local lo: Vector3?, hi: Vector3? = match.Arena.BuildMin, match.Arena.BuildMax
	if not lo or not hi then
		return false
	end
	local origin: Vector3 = match.Arena.OriginCell
	return lo - origin == cells.Min and hi - origin == cells.Max
end

local function recordCost(seconds: number)
	costLast = seconds
	costMax = math.max(costMax, seconds)
end

-- The one writer of everything under each Decor. Never yields, but for a paced start (A4, on its BuildBudget job's
-- thread) it first waits for the next frame.
function ArenaDecor.Dress(match: any): string
	-- A4: a paced start goes first in the next frame, so the running counter has seen every part made before it.
	local paced = BuildBudget.Paced()
	if paced then
		BuildBudget.Settle()
	end
	local t0 = os.clock()
	local modeId: string = match.Mode.Id
	-- Release 4 Wave B (scratchpad r4wb/contract.md section 7): the map the match pinned picks the rows and the store.
	local v = MapRows.VariantOf(match)
	local rows = MapRows.DecorRows(modeId, v)
	local set = if MapRows.Store(modeId, v) == Config.MapFit.DecorStore
		then setsB[modeId]
		else sets[modeId]
	if not rows then
		return skip(match, "mode")
	end
	local template = set and set.Template
	if not set or not set.Ok or not template then
		return skip(match, "set")
	end
	local folder: Instance = match.Arena.Folder
	if match.State ~= "Loading" or not folder:IsDescendantOf(workspace) then
		return skip(match, "state")
	end
	if rows.BoundsFromBuild and not boundsMatch(match, rows.KeepOutCells) then
		if not warnedBounds[modeId] then
			warnedBounds[modeId] = true
			warn(
				"[ArenaDecor] build bounds differ from KeepOutCells, so it is not dressed:",
				modeId
			)
		end
		return skip(match, "bounds")
	end
	prune()
	local training = modeId == "Training"
	if countDressed(training) >= (if training then maxTraining else maxDressed) then
		return skip(match, "count")
	end
	-- A fresh count, not the counter: signals are deferred in this place, so the counter has not yet seen the
	-- map Build just made (measured: Bed Wars admitted at base0). The counter only drives the shed. A4: a paced start
	-- reads the counter after Settle instead (the fresh count walks the whole Workspace: 4-10 ms at a full server).
	local live = if paced then liveParts else countParts(workspace)
	local reclaim = if training then 0 else trainingDecorParts()
	local tier, chosen, need = ArenaDecor.Admit(
		live,
		set.Info,
		#match.TeamOrder,
		ceiling,
		rows.GrowthHeadroom or 0,
		ROWS.CoreFallback,
		reclaim
	)
	if tier == "none" then
		return skip(match, "budget")
	end
	if need > 0 then
		shedTraining(need)
	end
	local decor = Instance.new("Model")
	decor.Name = ROWS.FolderName
	decor.WorldPivot = CFrame.identity
	for _, name in chosen do
		local group = template:FindFirstChild(name)
		if group then
			group:Clone().Parent = decor
		end
	end
	decor:PivotTo(ArenaDecor.Frame(match)) -- before parenting: one replication
	local parts = partsOf(set.Info, chosen)
	decor:SetAttribute(MODE_ATTRIBUTE, modeId)
	decor:SetAttribute(TIER_ATTRIBUTE, tier)
	decor:SetAttribute(PARTS_ATTRIBUTE, parts)
	decor:SetAttribute(GROUPS_ATTRIBUTE, table.concat(chosen, ","))
	decor:SetAttribute(VERSION_ATTRIBUTE, set.Version)
	decor:SetAttribute(ROWS.LiveAttribute, live)
	decor:SetAttribute(ROWS.ReclaimAttribute, reclaim)
	decor.Parent = folder
	seq += 1
	local id: number = match.Id
	dressed[id] = {
		Decor = decor,
		Match = match,
		Mode = modeId,
		Training = training,
		Tier = tier,
		Groups = chosen,
		Left = shedOrder(set.Info, chosen),
		Shed = {},
		Seq = seq,
		Parts = parts,
		LiveAtDress = live,
		Reclaim = reclaim,
	}
	decor.Destroying:Connect(function()
		local entry = dressed[id]
		if entry and entry.Decor == decor then
			dressed[id] = nil
		end
	end)
	recordCost(os.clock() - t0)
	BuildBudget.Step() -- A4: the clone and its parenting are one step of a paced start (a no-op otherwise)
	return tier
end

-- ─── BedOut (the one reaction) ────────────────────────────────────────────

local function matchesAny(name: string, patterns: { string }): boolean
	for _, pattern in patterns do
		if string.match(name, pattern) then
			return true
		end
	end
	return false
end

local function onBedDestroyed(payload: { [string]: any })
	local rows = ROWS.BedOut
	local match = payload.match
	if not reactOn or type(match) ~= "table" or not match.Mode or match.Mode.Id ~= rows.Mode then
		return
	end
	local entry = dressed[match.Id]
	local team = match.Teams[payload.team]
	if not entry or not entry.Decor.Parent or not team then
		return
	end
	for _, suffix in { "", "Extra" } do
		local group = entry.Decor:FindFirstChild("Team" .. team.Index .. suffix) -- may have been shed
		if group then
			for _, d in group:GetDescendants() do
				if d:IsA("BasePart") then
					if matchesAny(d.Name, rows.HideNames) then
						d.Transparency = 1
					elseif matchesAny(d.Name, rows.DimNames) then
						d.Material = rows.DimMaterial
						d.Color = rows.DimColor
					end
				end
			end
		end
	end
	entry.Decor:SetAttribute(string.format(rows.Attribute, team.Name), true)
end

-- ─── Boot ─────────────────────────────────────────────────────────────────

-- Release 4 Wave B: the entry of a B set that is missing or could not be checked (the A store's fallback shape).
local function emptySet(issues: { string }): SetEntry
	return {
		Ok = false,
		Issues = issues,
		Template = nil,
		Info = { Groups = {}, Parts = 0, CoreParts = 0, Tris = 0 },
		Version = nil,
		StandIns = 0,
		BoxStandIns = 0,
		UndersideInBuild = { count = 0, maxHalf = 0 },
		Isles = { count = 0, parts = 0 },
	}
end

function ArenaDecor.Init()
	if initialized then
		return
	end
	initialized = true
	local store = ServerStorage:FindFirstChild(ROWS.StoreName)
	storeFound = store ~= nil
	if store then
		for modeId in ROWS.Modes do
			local set = store:FindFirstChild(modeId)
			local ok, issues = false, { "no set" }
			local entry: SetEntry? = nil
			if set then
				ok, issues, entry = inspectSet(set, modeId, ROWS.Modes[modeId])
			end
			sets[modeId] = entry
				or {
					Ok = false,
					Issues = issues,
					Template = nil,
					Info = { Groups = {}, Parts = 0, CoreParts = 0, Tris = 0 },
					Version = nil,
					StandIns = 0,
					BoxStandIns = 0,
					UndersideInBuild = { count = 0, maxHalf = 0 },
					Isles = { count = 0, parts = 0 },
				}
			if not ok then
				warn(
					string.format(
						"[ArenaDecor] %s refused (%d issues): %s",
						modeId,
						#issues,
						issues[1]
					)
				)
			end
		end
	else
		warn("[ArenaDecor] ServerStorage.ArenaDecor is missing; no match is dressed")
	end
	liveParts = countParts(workspace)
	workspace.DescendantAdded:Connect(function(d: Instance)
		if d:IsA("BasePart") then
			liveParts += 1
			if liveParts > ceiling then
				queueShed()
			end
		end
	end)
	workspace.DescendantRemoving:Connect(function(d: Instance)
		if d:IsA("BasePart") then
			liveParts -= 1
		end
	end)
	MatchEvents.Connect("BedDestroyed", onBedDestroyed)
	-- Release 4 Wave B (scratchpad r4wb/contract.md section 7): the B store, after the A store, the counter and the
	-- connections, in its own pcall (Main wraps require plus Init in one pcall: a B error must not leave every mode
	-- undressed). Only with the master on, or in Studio (C124 reads Report().setsB); warnings only with the master on.
	local lookB = false
	local okB, errB = pcall(function()
		lookB = MapRows.On() or Config.IsStudio
		if not lookB then
			return
		end
		local storeB = ServerStorage:FindFirstChild(Config.MapFit.DecorStore)
		storeBFound = storeB ~= nil
		for _, modeId in MapRows.StoreModes() do
			local set = if storeB then storeB:FindFirstChild(modeId) else nil
			local ok, issues = false, { "no set" }
			local entry: SetEntry? = nil
			if set then
				ok, issues, entry = inspectSet(set, modeId, MapRows.DecorRows(modeId, "B"))
			end
			setsB[modeId] = entry or emptySet(issues)
			if not ok and storeB and MapRows.On() then
				warn(
					string.format(
						"[ArenaDecor] B %s refused (%d issues): %s",
						modeId,
						#issues,
						issues[1]
					)
				)
			end
		end
		if not storeB and MapRows.On() then
			warn(
				string.format(
					"[ArenaDecor] ServerStorage.%s is missing; no Wave B map is dressed",
					Config.MapFit.DecorStore
				)
			)
		end
	end)
	if not okB then
		storeBFound = false
		pcall(function()
			for _, modeId in MapRows.StoreModes() do
				setsB[modeId] = emptySet({ "B store check failed" })
			end
		end)
		if lookB or Config.IsStudio then
			warn("[ArenaDecor] B store check failed:", errB)
		end
	end
end

-- ─── Reading ──────────────────────────────────────────────────────────────

function ArenaDecor.LiveParts(): number
	return liveParts
end

function ArenaDecor.FreshCount(): number
	return countParts(workspace)
end

-- A set's validated template and info, for C124 (read only). Release 4 Wave B: the variant's store ("A" when nil).
function ArenaDecor.Set(modeId: string, variant: string?): (Model?, SetInfo?, boolean)
	local entry = if MapRows.Store(modeId, variant or "A") == Config.MapFit.DecorStore
		then setsB[modeId]
		else sets[modeId]
	if not entry then
		return nil, nil, false
	end
	return entry.Template, entry.Info, entry.Ok
end

-- Report()'s rows of a store's sets (Release 4 Wave B: the A sets and the B sets alike).
local function reportSets(from: { [string]: SetEntry }): { [string]: any }
	local outSets: { [string]: any } = {}
	for modeId, entry in from do
		local groups: { [string]: number } = {}
		for _, g in entry.Info.Groups do
			groups[g.Name] = g.Parts
		end
		outSets[modeId] = {
			ok = entry.Ok,
			issues = entry.Issues,
			parts = entry.Info.Parts,
			coreParts = entry.Info.CoreParts,
			groups = groups,
			tris = entry.Info.Tris,
			version = entry.Version,
			standIns = entry.StandIns,
			boxStandIns = entry.BoxStandIns,
			undersideInBuild = entry.UndersideInBuild,
			isles = { count = entry.Isles.count, parts = entry.Isles.parts },
		}
	end
	return outSets
end

function ArenaDecor.Report(): { [string]: any }
	prune()
	local outSets = reportSets(sets)
	local outSetsB = reportSets(setsB)
	local outDressed: { [string]: any } = {}
	for id, entry in dressed do
		outDressed[tostring(id)] = {
			mode = entry.Mode,
			tier = entry.Tier,
			parts = entry.Parts,
			groups = entry.Groups,
			shed = entry.Shed,
			liveAtDress = entry.LiveAtDress,
			reclaim = entry.Reclaim,
		}
	end
	local overrides = {
		ceiling = ceiling ~= ROWS.PartCeiling,
		maxDressed = maxDressed ~= ROWS.MaxDressedArenas,
		maxTraining = maxTraining ~= ROWS.MaxDressedTraining,
		react = reactOn ~= ROWS.BedOut.Enabled,
		shed = shedOn ~= ROWS.Shed.Enabled,
	}
	return {
		enabled = true,
		store = storeFound,
		storeB = storeBFound,
		sets = outSets,
		setsB = outSetsB,
		dressed = outDressed,
		skipped = table.clone(skipped),
		shedTotal = shedTotal,
		liveParts = liveParts,
		ceiling = ceiling,
		maxDressed = maxDressed,
		maxTraining = maxTraining,
		react = reactOn,
		shed = shedOn,
		override = overrides.ceiling
			or overrides.maxDressed
			or overrides.maxTraining
			or overrides.react
			or overrides.shed,
		overrides = overrides,
		costs = { lastMs = costLast * MS, maxMs = costMax * MS },
	}
end

-- ─── Studio-only overrides (C124); nil restores the row ───────────────────

function ArenaDecor._SetCeiling(n: number?)
	assert(Config.IsStudio, "ArenaDecor overrides are Studio only")
	ceiling = if n then n else ROWS.PartCeiling
	queueShed()
end

function ArenaDecor._SetMaxDressed(n: number?)
	assert(Config.IsStudio, "ArenaDecor overrides are Studio only")
	maxDressed = if n then n else ROWS.MaxDressedArenas
end

function ArenaDecor._SetMaxTraining(n: number?)
	assert(Config.IsStudio, "ArenaDecor overrides are Studio only")
	maxTraining = if n then n else ROWS.MaxDressedTraining
end

function ArenaDecor._SetReact(on: boolean?)
	assert(Config.IsStudio, "ArenaDecor overrides are Studio only")
	reactOn = if on == nil then ROWS.BedOut.Enabled else on
end

function ArenaDecor._SetShed(on: boolean?)
	assert(Config.IsStudio, "ArenaDecor overrides are Studio only")
	shedOn = if on == nil then ROWS.Shed.Enabled else on
	queueShed()
end

return ArenaDecor
