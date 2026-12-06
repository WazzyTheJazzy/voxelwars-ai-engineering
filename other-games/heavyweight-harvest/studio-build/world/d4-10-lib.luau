assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-10-lib.luau (world-builder, giant-pumpkin v2 drop 4 "Prize Pumpkin Season", build step 2; Edit via execute_luau)
-- Build helpers for the Drop 4 world chunks. Running this file leaves _G.D4B for the rest of the Studio session.
-- Every new Drop 4 instance is born with D4 = true (D4B.finish). While STAGED (ServerStorage.Drop4Stage.New, a mirror of the Map paths) a piece
-- carries no real tag: its tags live in the string attribute SwapTags and d4-90-install turns them into tags at install. A swapped piece carries
-- ShowWhen ("FieldOpen" | "FieldNotOpen" | "Halloween" | "NotHalloween") and never a tag.
-- Boxes are { hex, x0, y0, z0, x1, y1, z1 } corner pairs in the coordinate frame given to D4B.fuse; one fuse = one UnionOperation (UsePartColor false,
-- one material per union, so a lamp is its own all-Neon union: README "Two union limits").
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")
local D4B = {}
D4B.map = MAP

function D4B.hex(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) or 0, tonumber(h:sub(4, 5), 16) or 0, tonumber(h:sub(6, 7), 16) or 0)
end

function D4B.folderIn(parent: Instance, name: string): Folder
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f :: Folder
end

-- ServerStorage.Drop4Stage.New: the staged pieces sit under the same relative path as their destination under Workspace.Map
function D4B.stageRoot(): Folder
	return D4B.folderIn(D4B.folderIn(SS, "Drop4Stage"), "New")
end

-- plain proxy folders mirroring a Map path inside the stage (never marked: only the pieces are)
function D4B.proxy(path: string): Instance
	local cur: Instance = D4B.stageRoot()
	for seg in string.gmatch(path, "[^/]+") do
		cur = D4B.folderIn(cur, seg)
	end
	return cur
end

-- the finish every new instance gets: D4 = true (unless o.d4 == false), SwapTags (staged tags), ShowWhen, attributes
function D4B.finish(inst: Instance, o: any)
	o = o or {}
	if o.d4 ~= false then
		inst:SetAttribute("D4", true)
	end
	if o.tags and #o.tags > 0 then
		inst:SetAttribute("SwapTags", table.concat(o.tags, ","))
	end
	if o.showWhen then
		inst:SetAttribute("ShowWhen", o.showWhen)
	end
	for k, v in o.attrs or {} do
		inst:SetAttribute(k, v)
	end
end

-- a new real Folder that is itself an installable unit (D4 = true)
function D4B.unitFolder(parent: Instance, name: string, o: any?): Folder
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy() -- this pass's own piece: re-running a chunk replaces it
	end
	local f = Instance.new("Folder")
	f.Name = name
	D4B.finish(f, o)
	f.Parent = parent
	return f
end

-- a Model with an explicit pivot (so adding or removing children never moves it)
function D4B.model(parent: Instance, name: string, pivot: CFrame, o: any?): Model
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = pivot
	D4B.finish(m, o)
	m.Parent = parent
	return m
end

-- a plain Part. o: material, transparency, cc (CanCollide, default false), cq (CanQuery, default true), ct (CanTouch, default false), shadow, tags, showWhen, attrs
function D4B.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: any, o: any?): Part
	o = o or {}
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = if typeof(color) == "string" then D4B.hex(color) else color
	p.Material = o.material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Transparency = o.transparency or 0
	p.CanCollide = o.cc == true
	p.CanQuery = o.cq ~= false
	p.CanTouch = o.ct == true
	p.CastShadow = o.shadow ~= false
	D4B.finish(p, o)
	p.Parent = parent
	return p
end

-- add one box (corners in any order) to a list
function D4B.box(list: { any }, hex: string, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
	table.insert(list, { hex, math.min(x0, x1), math.min(y0, y1), math.min(z0, z1), math.max(x0, x1), math.max(y0, y1), math.max(z0, z1) })
end

-- boxes fused into one UnionOperation under `parent` (the boxes live in workspace.D4Temp while UnionAsync runs and are destroyed).
-- o: collision (Enum.CollisionFidelity, default Box), material (default SmoothPlastic; Neon for a lamp), cc, cq, ct, shadow, tags, showWhen, attrs.
-- One box gives a plain Part. The result keeps frame's orientation and sits at the boxes' bounding-box centre.
function D4B.fuse(parent: Instance, name: string, frame: CFrame, boxes: { any }, o: any?): BasePart
	o = o or {}
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local tmp = workspace:FindFirstChild("D4Temp") or Instance.new("Folder")
	tmp.Name = "D4Temp"
	tmp.Parent = workspace
	local ps = {}
	for i, b in boxes do
		local size = Vector3.new(b[5] - b[2], b[6] - b[3], b[7] - b[4])
		local p = Instance.new("Part")
		p.Name = name .. "_Box" .. i
		p.Size = size
		p.CFrame = frame * CFrame.new(Vector3.new(b[2], b[3], b[4]) + size / 2)
		p.Color = D4B.hex(b[1])
		p.Material = o.material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = tmp
		ps[i] = p
	end
	local result: any
	if #ps == 1 then
		result = ps[1]
	else
		local first = table.remove(ps, 1) :: Part
		local ok, union = pcall(function()
			return first:UnionAsync(ps, o.collision or Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
		end)
		assert(ok and union, "UnionAsync failed for " .. name .. ": " .. tostring(union))
		union.UsePartColor = false
		result = union
		first:Destroy()
		for _, p in ps do
			p:Destroy()
		end
	end
	result.Name = name
	result.Anchored = true
	result.CanCollide = o.cc == true
	result.CanQuery = o.cq ~= false
	result.CanTouch = o.ct == true
	result.CastShadow = o.shadow ~= false
	D4B.finish(result, o)
	result.Parent = parent
	if #tmp:GetChildren() == 0 then
		tmp:Destroy()
	end
	return result
end

-- BaseParts under an instance (the instance itself counts when it is one)
function D4B.parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

-- one line describing a part: name, centre, size, collision flags
function D4B.describe(p: BasePart): string
	local extra = if p:IsA("UnionOperation") then " " .. p.CollisionFidelity.Name else ""
	return string.format("%s at (%.2f, %.2f, %.2f) size %.2f x %.2f x %.2f cc=%s%s", p.Name, p.Position.X, p.Position.Y, p.Position.Z, p.Size.X, p.Size.Y, p.Size.Z, tostring(p.CanCollide), extra)
end

-- the palette (architecture-v2-drop4 "Colours" plus the Drop 2/3 hexes the field shares with the fair)
D4B.C = {
	SAND = "#c9a46a", SOIL = "#5b3a24", STRAW = "#d9b95f", WOOD = "#8a5a35", DARK = "#6e4527", LANTERN = "#ffc46b", FACE = "#ffd35c",
	ORANGE = "#ef7d22", PURPLE = "#6b4c9a", CREAM = "#f3e3c3", RED = "#c8473a", HAY = "#e2c25a", HAYD = "#b8933a", GREEN = "#4a8728",
	LEAF = "#5c9a3c", STEM = "#7a6232", PUMPKIN = "#f0841c", RIBS = "#db7100", GOLD = "#f2c230",
}

_G.D4B = D4B
return "lib loaded: _G.D4B (hex, folderIn, stageRoot, proxy, finish, unitFolder, model, part, box, fuse, parts, describe, C)"
