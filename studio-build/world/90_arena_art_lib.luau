-- 90_arena_art_lib.luau (VoxelWars polish round, Slice 6: match-map decor, Track A step 2). SOURCE TEXT, not a ModuleScript.
-- Load order: 50_v2_lib.luau (optional here: it only supplies V2.trisOf; without it the triangle counts come from each chunk's own `tris` map),
-- then this file once, then the set chunks 91..97 (each `return R.build(modeId, spec)`). Nothing here is stored in the place: _G.VW_ARENA is the
-- only state and is cleared at the end of a session.
-- What it does: builds ServerStorage.ArenaDecor.<ModeId>, one detached Model with WorldPivot identity and one Folder per group, from the generated
-- spec (tools/world/make_town_art.py --arenas, from art/world/arena-<mode>-placement.json). Each row is placed as the filed key at `pivot` when
-- ServerStorage.WorldKit holds it, else as its WorldKit stand-in (StandInFor = the real key, StandInKind "Kit"), else as a box stand-in (one
-- SmoothPlastic Part of the target size, StandInKind "Box"), else it is counted as missing. Workspace is never touched.
-- Row string: group,class,key,scale,x,y,z,yaw,turn,standIn,standInScale,sx,sy,sz,pane,realParts,realTris   (turn: "-" none, "a" the four
-- quarter turns, "t" one per team; x,y,z and sx,sy,sz are the pivots in the turn-0 frame; standIn: "-", "K:<kit key>" or "B:w:h:d:cx:cy:cz:#hex"),
-- then the pane colour, the real piece's parts and triangles, and (REVISION 2) the id of the block isle it sits on ("-" none).
-- REVISION 2 (architecture-arenas.md sections 1a, 3a, 6): spec.isles are block isles, built by R.blockIsle as greedy-merged boxes of whole cells, one Part per
-- box, drawn exactly as VoxelService.SetBlock draws that block (MaterialVariant VW_<id>, Tint, GrassTop TopFace). The generator proved the merge, Seat and Reach.
-- Release 4 Wave B (scratchpad r4wb/contract.md section 11.4): a spec may name its store (spec.store; the B chunks 91b and 97b say "ArenaDecorB").
-- R.specs, R.missing and R.stripped key a set by specKey: the bare mode id in the default store (as before), "<store>/<mode>" in another.
-- R.stats(modeId, store?) and R.verify(modeId, store?) read the default store when no store is given.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "90_arena_art_lib: wrong place")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and not RunService:IsRunning(), "90_arena_art_lib: run in Studio, Edit mode")
for _, s in ipairs({ workspace, game:GetService("ServerStorage"), game:GetService("ReplicatedStorage") }) do
	assert(s:GetAttribute("DevPlayLock") == nil, "90_arena_art_lib: DevPlayLock set on " .. s.Name)
end

local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local V2 = V2 or _G.VW_V2
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MaterialService = game:GetService("MaterialService")

local STORE = "ArenaDecor"
local function specKey(store, modeId)
	return if store == nil or store == STORE then modeId else store .. "/" .. modeId
end
local EPS = 0.01 -- Meta.ArenaDecor.OverlapEpsilon
local SLACK = 0.05 -- ZoneSlack
local PARTS_CAP, TRIS_CAP = 160, 60000
local BATCH = (V2 and V2.BATCH) or 40
local REFUSE = { "LuaSourceContainer", "Light", "ParticleEmitter", "Beam", "Trail", "Fire", "Smoke", "Sparkles", "Sound", "ProximityPrompt",
	"ClickDetector", "Seat", "VehicleSeat", "SpawnLocation", "BackpackItem", "Humanoid", "SurfaceGui", "BillboardGui", "Constraint", "JointInstance" }
local CLASSES = { Backdrop = true, Underside = true, Inlay = true, CellSkin = true, WallSkin = true, BlockSkin = true }
local NO_SHADOW = { Backdrop = true, Underside = true, Inlay = true }
local FURNITURE_TOP = { Skin_Table_2x1 = 3.0, Skin_Bookcase_5x2 = 6.0 }

-- A reload keeps the specs of the sets already built this session (so R.verify and a rebuild from R.specs[mode] work without resending the chunks).
local OLD = _G.VW_ARENA
local R = {}
_G.VW_ARENA = R
R.specs = OLD and OLD.specs or {}
R.missing = OLD and OLD.missing or {}
R.stripped = OLD and OLD.stripped or {}

local function hexColor(s)
	return Color3.fromRGB(tonumber(string.sub(s, 2, 3), 16), tonumber(string.sub(s, 4, 5), 16), tonumber(string.sub(s, 6, 7), 16))
end

local function turnXZ(x, z, t)
	t = t % 360
	if t == 0 then
		return x, z
	elseif t == 90 then
		return z, -x
	elseif t == 180 then
		return -x, -z
	end
	return -z, x
end

local function parseRow(line)
	local f = {}
	for s in string.gmatch(line .. ",", "([^,]*),") do
		table.insert(f, s)
	end
	return { group = f[1], class = f[2], key = f[3], scale = tonumber(f[4]), x = tonumber(f[5]), y = tonumber(f[6]), z = tonumber(f[7]),
		yaw = tonumber(f[8]), turn = f[9], si = f[10], sk = tonumber(f[11]), sx = tonumber(f[12]), sy = tonumber(f[13]), sz = tonumber(f[14]),
		pane = f[15], rparts = tonumber(f[16]), rtris = tonumber(f[17]), on = f[18] or "-" }
end

-- The AABB of the corners of a model's bounding box (the set is built in its own frame, so this is the set frame).
local function boxOf(m)
	local cf, size = m:GetBoundingBox()
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local p = cf:PointToWorldSpace(Vector3.new(size.X * sx, size.Y * sy, size.Z * sz) / 2)
				mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
				mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
			end
		end
	end
	return mn, mx
end

local function trisOfPart(spec, part)
	if V2 and V2.trisOf then
		local n = V2.trisOf(part)
		if n and n > 0 then
			return n
		end
	end
	return (spec.tris and spec.tris[part.Name]) or 0
end

-- Strips what a decor model may not carry: Collision_* boxes, lights, emitters, sounds, constraints, joints, scripts, tags.
local function strip(m, key)
	local gone = {}
	for _, d in ipairs(m:GetDescendants()) do
		local kill = d:IsA("BasePart") and string.match(d.Name, "^Collision_") ~= nil
		if not kill then
			for _, c in ipairs(REFUSE) do
				if d:IsA(c) then
					kill = true
					break
				end
			end
		end
		if kill then
			table.insert(gone, d)
		end
	end
	for _, d in ipairs(gone) do
		R.stripped[key] = (R.stripped[key] or 0) + 1
		d:Destroy()
	end
	for _, d in ipairs(m:GetDescendants()) do
		for _, tag in ipairs(CollectionService:GetTags(d)) do
			CollectionService:RemoveTag(d, tag)
		end
	end
	for _, tag in ipairs(CollectionService:GetTags(m)) do
		CollectionService:RemoveTag(m, tag)
	end
end

-- REVISION 2: the block-isle look rules (Meta.ArenaDecor.BlockIsle when the place carries it; the same values otherwise).
local ISLE_DEFAULT = {
	KitArt = "BlockIsle", Look = "Variant", TileParity = "odd", GridSlack = 0.001, ColorSlack = 1 / 255,
	Blocks = { Grass = true, Dirt = true, Stone = true, Snow = true, Sand = true, Gravel = true },
	Roles = { top = true, under = true, core = true }, TopRole = "top", PartPrefix = "Isle_",
	BlockAttribute = "IsleBlock", RoleAttribute = "IsleRole", IdAttribute = "IsleId", ShapeAttribute = "IsleShape", ThemeAttribute = "IsleTheme",
	Classes = { Backdrop = true, Underside = true },
}
local TEXTURES_DEFAULT = { Enabled = true, GrassTopOverlay = true, StudsPerTile = 3, FacesFolder = "BlockFaces" }
local WHITE = Color3.new(1, 1, 1)

local function isleEnv()
	local cfg, tex = ISLE_DEFAULT, TEXTURES_DEFAULT
	local okC, Config = pcall(function()
		return require(ReplicatedStorage.Shared.Config)
	end)
	if okC and type(Config) == "table" and Config.Meta then
		local ad = Config.Meta.ArenaDecor
		if ad and ad.BlockIsle then
			cfg = ad.BlockIsle
		end
		if Config.Meta.Textures then
			tex = Config.Meta.Textures
		end
	end
	local okB, Blocks = pcall(function()
		return require(ReplicatedStorage.Shared.Blocks)
	end)
	assert(okB and type(Blocks) == "table", "90_arena_art_lib: ReplicatedStorage.Shared.Blocks did not load")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local faces = assets and assets:FindFirstChild(tex.FacesFolder or "BlockFaces")
	return { cfg = cfg, tex = tex, Blocks = Blocks, faces = faces }
end

local function parseBox(line)
	local f = string.split(line, ",")
	return f[1], f[2], { tonumber(f[3]), tonumber(f[4]), tonumber(f[5]), tonumber(f[6]), tonumber(f[7]), tonumber(f[8]) }
end

-- One Part for a box of whole cells, drawn as VoxelService.SetBlock draws block `blockId` (VoxelService.luau:178-212). Cell (x,y,z) fills
-- x 3x-1.5..3x+1.5, y 3y-3..3y, z 3z-1.5..3z+1.5 of the set frame. `origin` (CFrame) places that frame (identity for a set).
local function makeIslePart(env, blockId, role, c, name, origin)
	local cfg, tex, Blocks, faces = env.cfg, env.tex, env.Blocks, env.faces
	local def = Blocks[blockId]
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.new(3 * (c[4] - c[1] + 1), 3 * (c[5] - c[2] + 1), 3 * (c[6] - c[3] + 1))
	part.CFrame = origin * CFrame.new(1.5 * (c[1] + c[4]), (3 * c[2] - 3 + 3 * c[5]) / 2, 1.5 * (c[3] + c[6]))
	part.Material = def.Material
	part.MaterialVariant = def.Variant
	part.Color = def.Tint or WHITE
	part.Transparency = def.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part:SetAttribute(cfg.BlockAttribute, blockId)
	part:SetAttribute(cfg.RoleAttribute, role)
	local topFace = 0
	if role == cfg.TopRole and def.TopFace and tex.GrassTopOverlay then
		local face = env.faces[def.TopFace]:Clone()
		face.Name = "TopFace"
		face.Face = Enum.NormalId.Top
		face.Parent = part
		topFace = 1
	end
	return part, topFace
end

function R.build(modeId, spec)
	local store = spec.store or STORE
	local setKey = specKey(store, modeId) -- not `key`: the row loop below has its own local `key`
	local kit = ServerStorage:FindFirstChild("WorldKit")
	assert(kit, "90_arena_art_lib: ServerStorage.WorldKit is missing")
	local set = Instance.new("Model")
	set.Name = modeId
	set.WorldPivot = CFrame.identity
	local folders = {}
	for _, g in ipairs(spec.groups) do
		local f = Instance.new("Folder")
		f.Name = g[1]
		f.Parent = set
		folders[g[1]] = f
	end
	local used = {}
	local missing = {}
	local n = 0
	R.stripped[setKey] = 0
	local isleIds = {}
	for _, isle in ipairs(spec.isles or {}) do
		assert(not isleIds[isle.id], "90_arena_art_lib: duplicate isle id " .. isle.id)
		isleIds[isle.id] = true
	end
	for _, line in ipairs(spec.rows) do
		local row = parseRow(line)
		local turns, banners = { 0 }, nil
		if row.turn == "a" then
			turns = { 0, 90, 180, 270 }
		elseif row.turn == "t" then
			turns, banners = spec.team.turns, spec.team.banners
		end
		for i, t in ipairs(turns) do
			local key, group = row.key, row.group
			if row.turn == "t" then
				if key == "{B}" then
					key = banners[i]
				end
				group = string.gsub(group, "^Team", "Team" .. i, 1)
			end
			local folder = folders[group]
			assert(folder, "90_arena_art_lib: undeclared group " .. group)
			local m, kind
			local template = kit:FindFirstChild(key)
			local pivotX, pivotY, pivotZ, scale = row.x, row.y, row.z, row.scale
			local fx, fz = turnXZ(row.x, row.z, t)
			local cf = CFrame.new(fx, row.y, fz) * CFrame.Angles(0, math.rad(row.yaw + t), 0)
			if template then
				m = template:Clone()
				kind = "Real"
			elseif string.sub(row.si, 1, 2) == "K:" and kit:FindFirstChild(string.sub(row.si, 3)) then
				m = kit[string.sub(row.si, 3)]:Clone()
				scale = row.sk
				local sx, sz = turnXZ(row.sx, row.sz, t)
				cf = CFrame.new(sx, row.sy, sz) * CFrame.Angles(0, math.rad(row.yaw + t), 0)
				kind = "Kit"
			elseif string.sub(row.si, 1, 2) == "B:" then
				local v = string.split(string.sub(row.si, 3), ":")
				local sx, sz = turnXZ(row.sx, row.sz, t)
				cf = CFrame.new(sx, row.sy, sz) * CFrame.Angles(0, math.rad(row.yaw + t), 0)
				m = Instance.new("Model")
				local p = Instance.new("Part")
				p.Name = key .. "_Box"
				p.Size = Vector3.new(tonumber(v[1]), tonumber(v[2]), tonumber(v[3]))
				p.Material = Enum.Material.SmoothPlastic
				p.Color = hexColor(v[7])
				p.CFrame = cf * CFrame.new(tonumber(v[4]), tonumber(v[5]), tonumber(v[6]))
				p.Parent = m
				m.WorldPivot = cf
				kind = "Box"
				scale = 1
			else
				table.insert(missing, key)
			end
			if m then
				m.Name = key
				strip(m, setKey)
				if kind ~= "Box" then
					if scale and scale ~= 1 then
						m:ScaleTo(scale)
					end
					m:PivotTo(cf)
				end
				local tris = 0
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") then
						d.Anchored = true
						d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
						if NO_SHADOW[row.class] then
							d.CastShadow = false
						end
						if d:IsA("MeshPart") then
							tris += trisOfPart(spec, d)
						elseif kind == "Box" then
							tris += 12
						end
						if row.pane ~= "-" and string.match(d.Name, "_Pane$") then
							d.Color = hexColor(row.pane)
						end
					end
				end
				m:SetAttribute("KitArt", kind == "Real" and key or (kind == "Kit" and string.sub(row.si, 3) or key))
				m:SetAttribute("DecorClass", row.class)
				m:SetAttribute("DecorTris", tris)
				m:SetAttribute("DecorVersion", spec.version)
				if row.on ~= "-" then
					local sid
					if row.turn == "t" then
						sid = "Team" .. i .. "." .. row.on
					elseif isleIds[row.on .. "@" .. t] then
						sid = row.on .. "@" .. t
					else
						sid = row.on
					end
					assert(isleIds[sid], "90_arena_art_lib: " .. key .. " sits on a missing isle " .. sid)
					m:SetAttribute("SeatOn", sid)
				end
				if kind ~= "Real" then
					m:SetAttribute("StandInFor", key)
					m:SetAttribute("StandInKind", kind)
				end
				used[folder] = used[folder] or {}
				local c = (used[folder][key] or 0) + 1
				used[folder][key] = c
				if c > 1 then
					m.Name = key .. "_" .. c
				end
				m.Parent = folder
			end
			n += 1
			if n % BATCH == 0 then
				task.wait()
			end
		end
	end
	for _, isle in ipairs(spec.isles or {}) do
		local folder = folders[isle.group]
		assert(folder, "90_arena_art_lib: undeclared group " .. tostring(isle.group) .. " for isle " .. isle.id)
		local im = R.blockIsle(isle, spec.version)
		used[folder] = used[folder] or {}
		local c = (used[folder][im.Name] or 0) + 1
		used[folder][im.Name] = c
		if c > 1 then
			im.Name = im.Name .. "_" .. c
		end
		im.Parent = folder
	end
	set:SetAttribute("DecorMode", modeId)
	set:SetAttribute("DecorVersion", spec.version)
	set:SetAttribute("DecorTargetParts", spec.targetParts)
	set:SetAttribute("DecorTargetTris", spec.targetTris)
	set:SetAttribute("DecorMissing", #missing)
	local storeFolder = ServerStorage:FindFirstChild(store)
	if not storeFolder then
		storeFolder = Instance.new("Folder")
		storeFolder.Name = store
		storeFolder.Parent = ServerStorage
	end
	local old = storeFolder:FindFirstChild(modeId)
	while old do
		old:Destroy()
		old = storeFolder:FindFirstChild(modeId)
	end
	set.Parent = storeFolder
	R.specs[setKey] = spec
	R.missing[setKey] = missing
	local s = R.stats(modeId, spec.store)
	return string.format("%s: parts %d, tris %d, isles %d (%d parts), standIns %d, boxStandIns %d, missing %d (target %d parts, %d tris), version %s",
		modeId, s.parts, s.tris, s.isles, s.isleParts, s.standIns, s.boxStandIns, s.missing, spec.targetParts, spec.targetTris, spec.version)
end

-- REVISION 2: a block isle. `isle` is one spec.isles entry (frame cells, generator-merged). Returns the Model (unparented) and its part count.
-- Asserts, each stopping the set build with the isle id and box: whole cells, min <= max, odd extents, no overlap, an allowed block, the
-- MaterialVariant, and for a top box of a TopFace block the template tiled every 3 studs.
function R.blockIsle(isle, version)
	local env = isleEnv()
	local cfg, tex, Blocks, faces = env.cfg, env.tex, env.Blocks, env.faces
	local tag = "90_arena_art_lib: isle " .. tostring(isle.id)
	local model = Instance.new("Model")
	model.Name = "BlockIsle_" .. isle.shape
	local boxes, tris = {}, 0
	for n, line in ipairs(isle.boxes) do
		local blockId, role, c = parseBox(line)
		local where = tag .. " box " .. line
		for k = 1, 6 do
			assert(c[k] and c[k] == math.floor(c[k]), where .. ": not whole cells")
		end
		assert(c[1] <= c[4] and c[2] <= c[5] and c[3] <= c[6], where .. ": min > max")
		if cfg.TileParity == "odd" then
			for k = 1, 3 do
				assert((c[k + 3] - c[k] + 1) % 2 == 1, where .. ": even extent under TileParity odd")
			end
		end
		assert(cfg.Blocks[blockId] and Blocks[blockId], where .. ": block is not in BlockIsle.Blocks")
		assert(cfg.Roles[role], where .. ": unknown role")
		local def = Blocks[blockId]
		local variant = MaterialService:FindFirstChild(def.Variant or "")
		assert(variant and variant:IsA("MaterialVariant"), where .. ": MaterialService variant missing")
		if role == cfg.TopRole and def.TopFace and tex.GrassTopOverlay then
			local t = faces and faces:FindFirstChild(def.TopFace)
			assert(t and t:IsA("Texture") and t.StudsPerTileU == tex.StudsPerTile and t.StudsPerTileV == tex.StudsPerTile,
				where .. ": TopFace template missing or not tiled every " .. tostring(tex.StudsPerTile) .. " studs")
		end
		for _, o in ipairs(boxes) do
			local hit = true
			for k = 1, 3 do
				if math.max(c[k], o[k]) > math.min(c[k + 3], o[k + 3]) then
					hit = false
				end
			end
			assert(not hit, where .. ": overlaps another box of the isle")
		end
		table.insert(boxes, c)
		local part, topFace = makeIslePart(env, blockId, role, c, string.format("%s%s_%d", cfg.PartPrefix, blockId, n), CFrame.identity)
		tris += 12 + 2 * topFace
		part.Parent = model
	end
	model.WorldPivot = CFrame.new(isle.origin.x, isle.origin.y, isle.origin.z) * CFrame.Angles(0, math.rad(isle.yaw), 0)
	model:SetAttribute("KitArt", cfg.KitArt)
	model:SetAttribute("DecorClass", isle.class)
	model:SetAttribute(cfg.IdAttribute, isle.id)
	model:SetAttribute(cfg.ShapeAttribute, isle.shape)
	model:SetAttribute(cfg.ThemeAttribute, isle.theme)
	model:SetAttribute("DecorTris", tris)
	model:SetAttribute("DecorVersion", version)
	return model, #boxes
end

-- Numbers for a set: BaseParts, kit triangles as placed, stand-ins, box stand-ins, missing pieces, and per group parts.
function R.stats(modeId, storeName)
	local key = specKey(storeName, modeId)
	local store = ServerStorage:FindFirstChild(storeName or STORE)
	local set = store and store:FindFirstChild(modeId)
	if not set then
		return { parts = 0, tris = 0, standIns = 0, boxStandIns = 0, missing = 0, groups = {}, isles = 0, isleParts = 0 }
	end
	local r = { parts = 0, tris = 0, standIns = 0, boxStandIns = 0, missing = #(R.missing[key] or {}), groups = {}, isles = 0, isleParts = 0,
		targetParts = set:GetAttribute("DecorTargetParts"), targetTris = set:GetAttribute("DecorTargetTris"), stripped = R.stripped[key] or 0 }
	for _, f in ipairs(set:GetChildren()) do
		local gp = 0
		for _, m in ipairs(f:GetChildren()) do
			local p = 0
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") then
					p += 1
				end
			end
			gp += p
			if m:GetAttribute("KitArt") == ISLE_DEFAULT.KitArt then
				r.isles += 1
				r.isleParts += p
			end
			r.tris += m:GetAttribute("DecorTris") or 0
			local k = m:GetAttribute("StandInKind")
			if k == "Kit" then
				r.standIns += 1
			elseif k == "Box" then
				r.boxStandIns += 1
			end
		end
		r.groups[f.Name] = gp
		r.parts += gp
	end
	return r
end

-- The static rules of architecture-arenas.md (section 1 classes, section 3 ValidateSet), from the placed geometry. Returns the ISSUES list.
function R.verify(modeId, storeName)
	local key = specKey(storeName, modeId)
	local issues = {}
	local function bad(s)
		table.insert(issues, s)
	end
	local store = ServerStorage:FindFirstChild(storeName or STORE)
	local set = store and store:FindFirstChild(modeId)
	local spec = R.specs[key]
	if not set or not spec then
		return { "no set or spec for " .. modeId }
	end
	local rules = spec.rules
	if set.WorldPivot ~= CFrame.identity then
		bad("WorldPivot is not identity")
	end
	-- REVISION 2, ValidateSet item 7 (architecture-arenas.md section 3a): a block isle is exactly what SetBlock would draw. One issue per part at most.
	local env = isleEnv()
	local icfg, itex, iBlocks, ifaces = env.cfg, env.tex, env.Blocks, env.faces
	local function isleCheck(m, cls, where)
		local gs, cs = icfg.GridSlack, icfg.ColorSlack
		if not icfg.Classes[cls] then
			bad(where .. ": isle class " .. tostring(cls) .. " is not allowed")
		end
		for _, a in ipairs({ icfg.IdAttribute, icfg.ShapeAttribute, icfg.ThemeAttribute }) do
			if type(m:GetAttribute(a)) ~= "string" then
				bad(where .. ": attribute " .. a .. " is not a string")
			end
		end
		local parts = {}
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(parts, d)
				local blockId = d:GetAttribute(icfg.BlockAttribute)
				local role = d:GetAttribute(icfg.RoleAttribute)
				local def = type(blockId) == "string" and iBlocks[blockId] or nil
				local issue
				if d.Parent ~= m or d.ClassName ~= "Part" or d.Shape ~= Enum.PartType.Block then
					issue = "is not a direct Block Part"
				elseif not def or not icfg.Blocks[blockId] or not icfg.Roles[role] or d.Name:match("^" .. icfg.PartPrefix .. "(%a+)_%d+$") ~= blockId then
					issue = "has a wrong name, block or role"
				end
				if not issue then
					local mn = d.Position - d.Size / 2
					local function whole(v, odd)
						local r = math.round(v)
						return math.abs(v - r) * 3 <= gs and (not odd or r % 2 == 1)
					end
					if d.CFrame.RightVector.X < 0.9999 or d.CFrame.UpVector.Y < 0.9999 then
						issue = "is not axis-aligned"
					elseif not (whole(d.Size.X / 3, icfg.TileParity == "odd") and whole(d.Size.Y / 3, icfg.TileParity == "odd") and whole(d.Size.Z / 3, icfg.TileParity == "odd")) then
						issue = "has an extent that is not an odd number of cells"
					elseif not (whole((mn.X + 1.5) / 3) and whole(mn.Y / 3) and whole((mn.Z + 1.5) / 3)) then
						issue = "has its min corner off the cell lines"
					end
				end
				if not issue then
					local col = def.Tint or Color3.new(1, 1, 1)
					if d.Material ~= def.Material or d.MaterialVariant ~= def.Variant or math.abs(d.Color.R - col.R) > cs or math.abs(d.Color.G - col.G) > cs
						or math.abs(d.Color.B - col.B) > cs or d.Transparency ~= (def.Transparency or 0) or d:GetAttribute("Block") ~= nil or d:GetAttribute("Key") ~= nil then
						issue = "does not look like SetBlock draws " .. tostring(blockId)
					end
				end
				if not issue then
					local faces = {}
					for _, c in ipairs(d:GetChildren()) do
						if c:IsA("Texture") or c:IsA("Decal") then
							table.insert(faces, c)
						end
					end
					if role == icfg.TopRole and def.TopFace and itex.GrassTopOverlay then
						local tpl = ifaces and ifaces:FindFirstChild(def.TopFace)
						local f = faces[1]
						if #faces ~= 1 or not tpl or not tpl:IsA("Texture") or not f:IsA("Texture") or f.Name ~= "TopFace" or f.Face ~= Enum.NormalId.Top or f.Texture ~= tpl.Texture
							or f.StudsPerTileU ~= itex.StudsPerTile or f.StudsPerTileV ~= itex.StudsPerTile then
							issue = "has a wrong or missing TopFace"
						end
					elseif #faces > 0 then
						issue = "carries a Texture or Decal it should not"
					end
				end
				if issue then
					bad(d:GetFullName() .. ": isle part " .. issue)
				end
			end
		end
		for i = 1, #parts do
			for j = i + 1, #parts do
				local a, c = parts[i], parts[j]
				local ha, hc = a.Size / 2, c.Size / 2
				if math.min(a.Position.X + ha.X, c.Position.X + hc.X) - math.max(a.Position.X - ha.X, c.Position.X - hc.X) > EPS
					and math.min(a.Position.Y + ha.Y, c.Position.Y + hc.Y) - math.max(a.Position.Y - ha.Y, c.Position.Y - hc.Y) > EPS
					and math.min(a.Position.Z + ha.Z, c.Position.Z + hc.Z) - math.max(a.Position.Z - ha.Z, c.Position.Z - hc.Z) > EPS then
					bad(where .. ": isle parts " .. a.Name .. " and " .. c.Name .. " overlap")
				end
			end
		end
	end
	local isleById, seats = {}, {}
	local declared = {}
	for _, g in ipairs(spec.groups) do
		declared[g[1]] = true
	end
	local ko = rules.keepOut
	local kb = { ko.min[1] - rules.margin, ko.min[2] - rules.margin, ko.min[3] - rules.margin, ko.max[1] + rules.margin, ko.max[2] + rules.margin, ko.max[3] + rules.margin }
	local function overlaps(a, b)
		for i = 1, 3 do
			if math.min(a[i + 3], b[i + 3]) - math.max(a[i], b[i]) <= EPS then
				return false
			end
		end
		return true
	end
	local function inside(a, z)
		for i = 1, 3 do
			if a[i] < z[i] - SLACK or a[i + 3] > z[i + 3] + SLACK then
				return false
			end
		end
		return true
	end
	local function zonesFor(cls, group)
		local out = {}
		for _, z in ipairs(rules.zones) do
			if z.class == cls then
				for _, g in ipairs(z.groups) do
					if g == group then
						table.insert(out, z.box)
						break
					end
				end
			end
		end
		return out
	end
	local function inAny(b, list)
		for _, z in ipairs(list) do
			if inside(b, z) then
				return true
			end
		end
		return false
	end
	local totalParts, totalTris = 0, 0
	local inlays = {}
	for _, child in ipairs(set:GetChildren()) do
		if not child:IsA("Folder") or not declared[child.Name] then
			bad("child " .. child:GetFullName() .. " is not a declared group Folder")
		end
	end
	for _, folder in ipairs(set:GetChildren()) do
		for _, m in ipairs(folder:GetChildren()) do
			local cls = m:GetAttribute("DecorClass")
			local where = folder.Name .. "/" .. m.Name
			if not m:IsA("Model") or m:GetAttribute("KitArt") == nil or not CLASSES[cls] then
				bad(where .. ": not a Model with KitArt and a known DecorClass")
			else
				local mn, mx = boxOf(m)
				local b = { mn.X, mn.Y, mn.Z, mx.X, mx.Y, mx.Z }
				local group = folder.Name
				if m:GetAttribute("KitArt") == icfg.KitArt then
					isleCheck(m, cls, where)
					isleById[m:GetAttribute(icfg.IdAttribute)] = m
				end
				if m:GetAttribute("SeatOn") then
					table.insert(seats, { m, where })
				end
				if cls == "Backdrop" then
					if overlaps(b, kb) then
						bad(where .. ": Backdrop inside the keep-out box + margin")
					end
					local rx, rz = math.max(math.abs(b[1]), math.abs(b[4])), math.max(math.abs(b[3]), math.abs(b[6]))
					if rx * rx + rz * rz > 420 * 420 or b[2] < -200 or b[5] > 200 then
						bad(where .. ": Backdrop beyond 420 studs or outside y -200..200")
					end
				elseif cls == "Underside" then
					if not inAny(b, zonesFor(cls, group)) then
						bad(where .. ": Underside outside its zones")
					end
					local uh = rules.undersideHang
					if uh then
						local half = math.max(b[4] - b[1], b[6] - b[3]) / 2
						local c0, c1 = math.floor((b[1] + 1.5) / 3), math.floor((b[4] - 1e-9 + 1.5) / 3)
						local k0, k1 = math.floor((b[3] + 1.5) / 3), math.floor((b[6] - 1e-9 + 1.5) / 3)
						local i = uh.cellInset
						if half > uh.maxHalf + 1e-6 or c0 ~= c1 or k0 ~= k1 or b[1] < 3 * c0 - 1.5 + i - 1e-6 or b[4] > 3 * c0 + 1.5 - i + 1e-6
							or b[3] < 3 * k0 - 1.5 + i - 1e-6 or b[6] > 3 * k0 + 1.5 - i + 1e-6 then
							bad(where .. ": Underside breaks UndersideHang (half " .. string.format("%.3f", half) .. ")")
						end
					end
				elseif cls == "Inlay" then
					if b[5] - b[2] > 0.15 + 1e-6 then
						bad(where .. ": Inlay taller than 0.15")
					end
					if not inAny(b, zonesFor(cls, group)) then
						bad(where .. ": Inlay outside its zones")
					end
					table.insert(inlays, { where, b })
				elseif cls == "CellSkin" then
					local _, yaw = m:GetPivot():ToEulerAnglesYXZ()
					local half = math.max(b[4] - b[1], b[6] - b[3]) / 2
					local cx, cz = (b[1] + b[4]) / 2, (b[3] + b[6]) / 2
					local yd = math.deg(yaw) % 90
					if (yd > 1e-3 and yd < 90 - 1e-3) or half > 1.25 + 1e-6 or b[5] - b[2] > 2.6 + 1e-6 or math.abs(b[2]) > 0.1 + 1e-6
						or math.abs(cx - 3 * math.round(cx / 3)) > 0.25 + 1e-6 or math.abs(cz - 3 * math.round(cz / 3)) > 0.25 + 1e-6 then
						bad(where .. ": CellSkin breaks its rule")
					end
					if not inAny(b, zonesFor(cls, group)) then
						bad(where .. ": CellSkin outside its zones")
					end
				elseif cls == "WallSkin" then
					local ok = false
					for _, f in ipairs(rules.faces or {}) do
						local ai = f.axis == "Z" and 3 or 1
						local oi = f.axis == "Z" and 1 or 3
						local ws = rules.wallSkin
						local limit = (b[2] < ws.highFrom) and ws.lowDepth or ws.highDepth -- the boot rule: ArenaDecor.WallFace, b.Min.Y < HighFrom
						local depthOk
						if f.into > 0 then
							depthOk = b[ai] >= f.at - EPS and b[ai + 3] <= f.at + limit + 1e-6
						else
							depthOk = b[ai + 3] <= f.at + EPS and b[ai] >= f.at - limit - 1e-6
						end
						if depthOk and b[5] <= f.top + 1e-6 and b[oi] >= f.span[1] - 1e-6 and b[oi + 3] <= f.span[2] + 1e-6 then
							local gapHit = false
							for _, g in ipairs(f.gaps) do
								if math.min(b[oi + 3], g[2]) - math.max(b[oi], g[1]) > EPS then
									gapHit = true
								end
							end
							if not gapHit then
								ok = true
								break
							end
						end
					end
					if not ok then
						bad(where .. ": WallSkin not on a listed face")
					end
				elseif cls == "BlockSkin" then
					local zl = zonesFor(cls, group)
					if not inAny(b, zl) then
						bad(where .. ": BlockSkin outside its zones")
					end
					local top = FURNITURE_TOP[m:GetAttribute("KitArt")]
					if top then
						local enclosed = false
						for _, z in ipairs(zl) do
							if b[1] <= z[1] + 0.15 + 1e-6 and b[3] <= z[3] + 0.15 + 1e-6 and b[4] >= z[4] - 0.15 - 1e-6 and b[6] >= z[6] - 0.15 - 1e-6
								and b[2] <= 1e-3 and b[5] >= top - 1e-6 and inside(b, z) then
								enclosed = true
							end
						end
						if not enclosed then
							bad(where .. ": Skin does not enclose its furniture within +0.15")
						end
					end
				end
				for _, d in ipairs(m:GetDescendants()) do
					for _, c in ipairs(REFUSE) do
						if d:IsA(c) then
							bad(d:GetFullName() .. ": refused class " .. c)
						end
					end
					if #CollectionService:GetTags(d) > 0 then
						bad(d:GetFullName() .. ": carries a tag")
					end
					if d:IsA("BasePart") then
						totalParts += 1
						if not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch then
							bad(d:GetFullName() .. ": not anchored or collides/queries/touches")
						end
					end
				end
				totalTris += m:GetAttribute("DecorTris") or 0
			end
		end
	end
	-- Seat: a seated model pivot is on the isle surface (+-0.01) and over one of its top boxes. Reach: a Backdrop isle below the reachable top clears
	-- Reach(drop) horizontally (MaxSpeed * (v/g + sqrt(2 (JumpHeight + drop) / g))). The generator proved both; these read the built set.
	for _, sm in ipairs(seats) do
		local m, where = sm[1], sm[2]
		local isle = isleById[m:GetAttribute("SeatOn")]
		if not isle then
			bad(where .. ": sits on missing isle " .. tostring(m:GetAttribute("SeatOn")))
		else
			local pv = m:GetPivot().Position
			local surface, over = -math.huge, false
			for _, d in ipairs(isle:GetChildren()) do
				if d:IsA("BasePart") and d:GetAttribute(icfg.RoleAttribute) == icfg.TopRole then
					surface = math.max(surface, d.Position.Y + d.Size.Y / 2)
					if math.abs(pv.X - d.Position.X) < d.Size.X / 2 and math.abs(pv.Z - d.Position.Z) < d.Size.Z / 2 then
						over = true
					end
				end
			end
			if math.abs(pv.Y - surface) > 0.01 then
				bad(where .. string.format(": pivot y %.3f is not the surface %.3f of %s", pv.Y, surface, isle.Name))
			end
			if not over then
				bad(where .. ": pivot is not over a top box of " .. isle.Name)
			end
		end
	end
	if rules.reach then
		local g, jh, ms = workspace.Gravity, 4.3, 24
		local v = math.sqrt(2 * g * jh)
		for id, isle in pairs(isleById) do
			if isle:GetAttribute("DecorClass") == "Backdrop" then
				local mn, mx = boxOf(isle)
				local surface = -math.huge
				for _, d in ipairs(isle:GetChildren()) do
					if d:IsA("BasePart") and d:GetAttribute(icfg.RoleAttribute) == icfg.TopRole then
						surface = math.max(surface, d.Position.Y + d.Size.Y / 2)
					end
				end
				if surface < rules.reach.top then
					local need = ms * (v / g + math.sqrt(2 * (jh + rules.reach.top - surface) / g))
					local b = rules.reach.box
					local dx = math.max(b[1] - mx.X, mn.X - b[3], 0)
					local dz = math.max(b[2] - mx.Z, mn.Z - b[4], 0)
					local gap = math.sqrt(dx * dx + dz * dz)
					if gap < need then
						bad(id .. string.format(": gap %.1f is inside Reach %.1f", gap, need))
					end
				end
			end
		end
	end
	for i = 1, #inlays do
		for j = i + 1, #inlays do
			if overlaps(inlays[i][2], inlays[j][2]) then
				bad("Inlays overlap: " .. inlays[i][1] .. " / " .. inlays[j][1])
			end
		end
	end
	if totalParts > PARTS_CAP then
		bad(string.format("parts %d > %d", totalParts, PARTS_CAP))
	end
	if totalTris > TRIS_CAP then
		bad(string.format("tris %d > %d", totalTris, TRIS_CAP))
	end
	if #(R.missing[key] or {}) > 0 then
		bad("missing pieces: " .. table.concat(R.missing[key], ","))
	end
	return issues
end

-- REVISION 2, step B0 (the pipeline only Workspace write; it lives for one capture). Folder Workspace.IsleTileProof on the world cell grid
-- (frame (1.5, 231, 202.5): cell boundaries fall on multiples of 3 in every axis, as in a real arena frame). Left: a 3x1x3-cell Grass box with TopFace and a
-- 1x1x5-cell Dirt box. Right: the same cells as single 3-stud Parts with the same look. Returns the template and variant facts the proof needs.
function R.tileProof()
	assert(not workspace:FindFirstChild("IsleTileProof"), "90_arena_art_lib: IsleTileProof already exists")
	local env = isleEnv()
	local origin = CFrame.new(1.5, 231, 202.5)
	local folder = Instance.new("Folder")
	folder.Name = "IsleTileProof"
	local n = 0
	local function add(blockId, role, c, name)
		n += 1
		local part = makeIslePart(env, blockId, role, c, name, origin)
		part.Parent = folder
	end
	add("Grass", "top", { 0, 0, 0, 2, 0, 2 }, "Merged_Grass_3x1x3")
	for x = 4, 6 do
		for z = 0, 2 do
			add("Grass", "top", { x, 0, z, x, 0, z }, "Single_Grass")
		end
	end
	add("Dirt", "under", { 0, 0, 5, 0, 0, 9 }, "Merged_Dirt_1x1x5")
	for z = 5, 9 do
		add("Dirt", "under", { 2, 0, z, 2, 0, z }, "Single_Dirt")
	end
	folder.Parent = workspace
	local info = { parts = n, gravity = workspace.Gravity }
	local gt = env.faces and env.faces:FindFirstChild("GrassTop")
	info.grassTop = gt and string.format("%s U%s V%s", gt.Texture, tostring(gt.StudsPerTileU), tostring(gt.StudsPerTileV)) or "missing"
	for _, id in ipairs({ "Grass", "Dirt" }) do
		local v = MaterialService:FindFirstChild(env.Blocks[id].Variant)
		info[id] = v and string.format("%s StudsPerTile %s pattern %s", v.Name, tostring(v.StudsPerTile), tostring(v.MaterialPattern)) or "missing"
	end
	return info
end

function R.tileProofClear()
	local f = workspace:FindFirstChild("IsleTileProof")
	while f do
		f:Destroy()
		f = workspace:FindFirstChild("IsleTileProof")
	end
	return workspace:FindFirstChild("IsleTileProof") == nil
end

return "90_arena_art_lib loaded"
