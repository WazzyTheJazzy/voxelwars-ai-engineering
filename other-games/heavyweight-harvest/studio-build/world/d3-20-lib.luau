assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-20-lib.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit via execute_luau)
-- Build helpers for the Drop 3 world chunks. Running this file leaves, for the rest of the Studio session:
--   _G.VoxelBuilder  = T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau, unchanged except its comments (union mode: one
--                      UnionOperation per multi-box named part, UsePartColor false, CollisionFidelity Box, RenderFidelity Precise)
--   _G.D3B           = the helpers below
-- Every new Drop 3 piece is born with the attribute D3 = true (D3B.finish): d3-90-swap stages and installs it by that mark.
-- Micro-pass C adds D3B.supersede(inst, why): a Drop 3 piece that a later pass replaces is parked in ServerStorage.Drop3Stage.Superseded, never destroyed.
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local FORMAT = "t-interactive-voxel/1"
local DEFAULT_MATERIAL = Enum.Material.SmoothPlastic
local ALLOWED_PROPS = { Transparency = true, CanCollide = true, CanQuery = true, CanTouch = true, CastShadow = true, Massless = true, Reflectance = true }
local VoxelBuilder = {}
function VoxelBuilder.decode(json: string): any
	local model = HttpService:JSONDecode(json)
	assert(model.format == FORMAT, "VoxelBuilder: expected format " .. FORMAT .. ", got " .. tostring(model.format))
	return model
end
local function hexToColor(hex: string): Color3
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16) or 0, tonumber(hex:sub(4, 5), 16) or 0, tonumber(hex:sub(6, 7), 16) or 0)
end
local function applyProps(inst: any, props: any)
	if not props then
		return
	end
	for name, value in props do
		if ALLOWED_PROPS[name] then
			inst[name] = value
		end
	end
end
local function tagAndAttribute(inst: Instance, props: any)
	if not props then
		return
	end
	if type(props.tags) == "table" then
		for _, tag in props.tags do
			CollectionService:AddTag(inst, tag)
		end
	end
	if type(props.attributes) == "table" then
		for name, value in props.attributes do
			inst:SetAttribute(name, value)
		end
	end
end
function VoxelBuilder.build(model: any, options: any): Model
	local opts = options or {}
	local vs = model.voxelSize
	local origin = Vector3.new(model.origin[1], model.origin[2], model.origin[3])
	local pivot = opts.pivot or CFrame.identity
	local anchored = if opts.anchored == nil then true else opts.anchored
	local mode = opts.mode or "parts"
	local palette = {}
	for key, hex in model.palette do
		palette[key] = hexToColor(hex)
	end
	if opts.variant and model.variants and model.variants[opts.variant] then
		for key, hex in model.variants[opts.variant] do
			palette[key] = hexToColor(hex)
		end
	end
	local materials = {}
	for key, name in model.materials or {} do
		materials[key] = (Enum.Material :: any)[name]
	end
	local root = Instance.new("Model")
	root.Name = model.name
	root:SetAttribute("VoxelFormat", FORMAT)
	if opts.variant then
		root:SetAttribute("VoxelVariant", opts.variant)
	end
	if mode == "union" then
		assert(opts.parent and opts.parent:IsDescendantOf(workspace), "VoxelBuilder: union mode needs options.parent inside Workspace")
		root.Parent = opts.parent
	end
	for _, spec in model.parts do
		local props = spec.props
		if opts.skipHidden and props and props.Transparency == 1 then
			continue
		end
		local partOrigin = origin + Vector3.new(spec.offset[1], spec.offset[2], spec.offset[3]) * vs
		local boxes = {}
		for i, b in spec.boxes do
			local size = Vector3.new(b[5], b[6], b[7]) * vs
			local minCorner = partOrigin + Vector3.new(b[2], b[3], b[4]) * vs
			local box = Instance.new("Part")
			box.Name = string.format("%s_Voxel%03d", spec.name, i)
			box.Size = size
			box.CFrame = pivot * CFrame.new(minCorner + size / 2)
			box.Color = palette[b[1]] or Color3.new(1, 0, 1)
			box.Material = materials[b[1]] or DEFAULT_MATERIAL
			box.TopSurface = Enum.SurfaceType.Smooth
			box.BottomSurface = Enum.SurfaceType.Smooth
			box.Anchored = anchored
			applyProps(box, props)
			table.insert(boxes, box)
		end
		if mode == "union" and #boxes > 1 then
			for _, box in boxes do
				box.Parent = root
			end
			local first = boxes[1]
			local rest = table.move(boxes, 2, #boxes, 1, {})
			local ok, union = pcall(function()
				return first:UnionAsync(rest, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
			end)
			if ok and union then
				union.Name = spec.name
				union.UsePartColor = false
				union.Anchored = anchored
				applyProps(union, props)
				tagAndAttribute(union, props)
				union.Parent = root
				for _, box in boxes do
					box:Destroy()
				end
				continue
			end
			warn(`VoxelBuilder: union of {model.name}.{spec.name} failed ({union}); keeping {#boxes} parts`)
		end
		if #boxes == 1 then
			local only = boxes[1]
			only.Name = spec.name
			tagAndAttribute(only, props)
			only.Parent = root
		else
			local group = Instance.new("Model")
			group.Name = spec.name
			tagAndAttribute(group, props)
			for _, box in boxes do
				box.Parent = group
			end
			group.PrimaryPart = boxes[1]
			group.Parent = root
		end
	end
	root.WorldPivot = pivot
	if opts.parent then
		root.Parent = opts.parent
	end
	return root
end
_G.VoxelBuilder = VoxelBuilder

-- ---------------------------------------------------------------- D3B
local D3B = {}
local MAP = workspace:WaitForChild("Map")
D3B.map = MAP
function D3B.hex(h: string): Color3
	return hexToColor(h)
end
-- patch frame n: CFrame at the gate centre on the ground, looking OUT through the gate; local +Z is into the patch (z_b), local +X is right when looking out
local GATES = { { -44, -48, 0, 1 }, { 0, -48, 0, 1 }, { 44, -48, 0, 1 }, { -44, 48, 0, -1 }, { 0, 48, 0, -1 }, { 44, 48, 0, -1 } }
function D3B.patchFrame(n: number): CFrame
	local g = GATES[n]
	local p = Vector3.new(g[1], 0, g[2])
	return CFrame.lookAt(p, p + Vector3.new(0, 0, g[4]))
end
function D3B.folder(parent: Instance, name: string, d3: boolean?): Folder
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		if d3 then
			f:SetAttribute("D3", true)
		end
		f.Parent = parent
	end
	return f :: Folder
end
-- the finish every new piece gets: D3 = true (unless o.d3 == false), tags, attributes
function D3B.finish(inst: Instance, o: any)
	o = o or {}
	if o.d3 ~= false then
		inst:SetAttribute("D3", true)
	end
	for _, tag in o.tags or {} do
		CollectionService:AddTag(inst, tag)
	end
	for k, v in o.attrs or {} do
		inst:SetAttribute(k, v)
	end
end
-- a plain Part. o: material, transparency, cc (CanCollide, default false), cq (CanQuery, default true), ct (CanTouch, default false), shadow, tags, attrs, d3
function D3B.part(parent: Instance?, name: string, size: Vector3, cf: CFrame, color: any, o: any): Part
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = if typeof(color) == "string" then hexToColor(color) else color
	p.Material = o.material or DEFAULT_MATERIAL
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Transparency = o.transparency or 0
	p.CanCollide = o.cc == true
	p.CanQuery = o.cq ~= false
	p.CanTouch = o.ct == true
	p.CastShadow = o.shadow ~= false
	D3B.finish(p, o)
	p.Parent = parent
	return p
end
-- an inert mark (CameraPoint-like, route waypoints): invisible, no collide, no query, no touch, no shadow
function D3B.mark(parent: Instance, name: string, size: Vector3, cf: CFrame, o: any): Part
	o = o or {}
	o.transparency, o.cc, o.cq, o.ct, o.shadow = 1, false, false, false, false
	return D3B.part(parent, name, size, cf, "#a3a2a5", o)
end
-- boxes {{color, x, y, z, sx, sy, sz}, ...} (min corner and size in studs, in `frame`'s space) fused into one UnionOperation (UsePartColor false).
-- o: collision (default Box), material, cc, cq, ct, shadow, tags, attrs, d3. One box -> a plain Part. The boxes are built under
-- workspace.D3Temp (UnionAsync needs them in the DataModel) and destroyed; the result is parented under `parent`. D3Temp is empty afterwards.
function D3B.fuse(parent: Instance, name: string, frame: CFrame, boxes: { any }, o: any): BasePart
	o = o or {}
	local tmp = workspace:FindFirstChild("D3Temp") or Instance.new("Folder")
	tmp.Name = "D3Temp"
	tmp.Parent = workspace
	local ps = {}
	for i, b in boxes do
		local size = Vector3.new(b[5], b[6], b[7])
		local p = Instance.new("Part")
		p.Name = name .. "_Box" .. i
		p.Size = size
		p.CFrame = frame * CFrame.new(Vector3.new(b[2], b[3], b[4]) + size / 2)
		p.Color = if typeof(b[1]) == "string" then hexToColor(b[1]) else b[1]
		p.Material = o.material or DEFAULT_MATERIAL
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
	D3B.finish(result, o)
	result.Parent = parent
	return result
end
-- count BaseParts under an instance
function D3B.parts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
-- Micro-pass C (2026-10-14): park a Drop 3 piece this session replaces. It goes to ServerStorage.Drop3Stage.Superseded and is never destroyed. Its tags become the string
-- attribute SupersededTags (no tag may sit under ServerStorage), its D3 mark is removed (the swap installs only what sits under Drop3Stage.New) and SupersededFrom records
-- where it stood under Workspace.Map. The swap's apply, undo and status never read the folder; finalize deletes the whole Drop3Stage. A name already in the folder gets _v2, _v3.
function D3B.supersede(inst: Instance, why: string): Instance
	local stage = assert(game:GetService("ServerStorage"):FindFirstChild("Drop3Stage"), "no ServerStorage.Drop3Stage")
	local sup = stage:FindFirstChild("Superseded")
	if not sup then
		sup = Instance.new("Folder")
		sup.Name = "Superseded"
		sup.Parent = stage
	end
	local path, cur = inst.Name, inst.Parent
	while cur and cur ~= MAP do
		path = cur.Name .. "/" .. path
		cur = cur.Parent
	end
	assert(cur == MAP, "supersede: " .. inst:GetFullName() .. " is not under Workspace.Map")
	local all = inst:GetDescendants()
	table.insert(all, 1, inst)
	for _, d in all do
		local tags = CollectionService:GetTags(d)
		if #tags > 0 then
			d:SetAttribute("SupersededTags", table.concat(tags, ","))
			for _, tag in tags do
				CollectionService:RemoveTag(d, tag)
			end
		end
	end
	inst:SetAttribute("D3", nil)
	inst:SetAttribute("SupersededFrom", "Map/" .. path)
	inst:SetAttribute("SupersededBy", why)
	local base, k = inst.Name, 1
	while sup:FindFirstChild(inst.Name) do
		k += 1
		inst.Name = base .. "_v" .. k
	end
	inst.Parent = sup
	return inst
end
_G.D3B = D3B
return "lib loaded: _G.VoxelBuilder, _G.D3B"
