-- 01a-template-pumpkin.luau  (world-builder, cycle 1; generated from VoxelBuilder.luau + models/giant-pumpkin/Pumpkin.json, "layers" stripped because the builder reads only "boxes")
-- Builds the Pumpkin voxel model (5 single-colour unions: Body, Ribs, Face, Stem, Leaf) at the identity pivot (model origin = base centre)
-- inside Workspace.TemplateBuild_Temp, moves the Model to ServerStorage.Templates.Pumpkin, destroys the temp folder, and clones the
-- 5 unions to ReplicatedStorage.Assets.PumpkinPreview (client Index art). Rosette + WeightTag are added to the template only, in 01b.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local FORCE_REBUILD = false

-- ===== VoxelBuilder (verbatim from T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau, module wrapper removed) =====
-- VoxelBuilder: builds a T-Interactive voxel model (format "t-interactive-voxel/1") as Roblox Parts.
--
-- The model JSON already carries each part's merged boxes (voxlib.mjs computes them), so this
-- module only places them: one Part per box, grouped in a Model per named part, all under one
-- Model named after the asset. With mode = "union", each named part with more than one box is fused
-- into a single UnionOperation (colours kept, UsePartColor false, CollisionFidelity Box) so a 38-box
-- crate costs one part. Union mode builds inside options.parent, which must be in Workspace
-- (UnionAsync fails on unparented parts, and Workspace is the only parent verified). Both modes
-- verified in Studio on 2026-09-24. A named part kept as several Parts (parts mode, or a failed
-- union) is a Model whose PrimaryPart is its first box (verified 2026-09-24).
--
-- Usage (Edit mode, e.g. through execute_luau):
--   local VoxelBuilder = require(ServerStorage.VoxelKit.VoxelBuilder)
--   local model = VoxelBuilder.decode(jsonString)
--   local built = VoxelBuilder.build(model, { parent = workspace.Map.HarborCove, pivot = CFrame.new(9, 4, 238) })

local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

type Box = { any } -- { key, x, y, z, sx, sy, sz }
type PartSpec = {
	name: string,
	size: { number },
	offset: { number },
	props: { [string]: any }?,
	boxes: { Box },
}
type VoxelModel = {
	format: string,
	name: string,
	voxelSize: number,
	origin: { number },
	palette: { [string]: string },
	materials: { [string]: string }?,
	variants: { [string]: { [string]: string } }?,
	parts: { PartSpec },
}
type Options = {
	parent: Instance?,
	pivot: CFrame?,
	mode: string?, -- "parts" (default) | "union"
	variant: string?,
	anchored: boolean?,
	skipHidden: boolean?, -- leave out parts whose props set Transparency 1 (default false)
}

local FORMAT = "t-interactive-voxel/1"
local DEFAULT_MATERIAL = Enum.Material.SmoothPlastic

-- Instance properties a part's `props` may set; anything else in props is ignored (tags and
-- attributes have their own keys).
local ALLOWED_PROPS = {
	Transparency = true,
	CanCollide = true,
	CanQuery = true,
	CanTouch = true,
	CastShadow = true,
	Massless = true,
	Reflectance = true,
}

local VoxelBuilder = {}

function VoxelBuilder.decode(json: string): VoxelModel
	local model = HttpService:JSONDecode(json) :: VoxelModel
	assert(model.format == FORMAT, "VoxelBuilder: expected format " .. FORMAT .. ", got " .. tostring(model.format))
	return model
end

local function hexToColor(hex: string): Color3
	return Color3.fromRGB(tonumber(hex:sub(2, 3), 16) or 0, tonumber(hex:sub(4, 5), 16) or 0, tonumber(hex:sub(6, 7), 16) or 0)
end

local function applyProps(inst: BasePart, props: { [string]: any }?)
	if not props then
		return
	end
	for name, value in props do
		if ALLOWED_PROPS[name] then
			(inst :: any)[name] = value
		end
	end
end

local function tagAndAttribute(inst: Instance, props: { [string]: any }?)
	if not props then
		return
	end
	local tags = props.tags
	if type(tags) == "table" then
		for _, tag in tags do
			CollectionService:AddTag(inst, tag)
		end
	end
	local attributes = props.attributes
	if type(attributes) == "table" then
		for name, value in attributes do
			inst:SetAttribute(name, value)
		end
	end
end

function VoxelBuilder.build(model: VoxelModel, options: Options?): Model
	local opts: Options = options or {}
	assert(model.format == FORMAT, "VoxelBuilder: not a " .. FORMAT .. " model")
	local vs = model.voxelSize
	local origin = Vector3.new(model.origin[1], model.origin[2], model.origin[3])
	local pivot = opts.pivot or CFrame.identity
	local anchored = if opts.anchored == nil then true else opts.anchored
	local mode = opts.mode or "parts"

	local palette: { [string]: Color3 } = {}
	for key, hex in model.palette do
		palette[key] = hexToColor(hex)
	end
	if opts.variant and model.variants and model.variants[opts.variant] then
		for key, hex in model.variants[opts.variant] do
			palette[key] = hexToColor(hex)
		end
	end
	local materials: { [string]: Enum.Material } = {}
	for key, name in model.materials or {} do
		materials[key] = (Enum.Material :: any)[name]
	end

	local root = Instance.new("Model")
	root.Name = model.name
	root:SetAttribute("VoxelFormat", FORMAT)
	if opts.variant then
		root:SetAttribute("VoxelVariant", opts.variant)
	end
	-- UnionAsync fails on unparented parts ("CSG API requires at least one object to be linked to a
	-- DataModel"), and Workspace is the only parent verified, so union mode builds in place.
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
		local boxes: { BasePart } = {}
		for i, b in spec.boxes do
			local key = b[1] :: string
			local size = Vector3.new(b[5], b[6], b[7]) * vs
			local minCorner = partOrigin + Vector3.new(b[2], b[3], b[4]) * vs
			local box = Instance.new("Part")
			box.Name = string.format("%s_Voxel%03d", spec.name, i)
			box.Size = size
			box.CFrame = pivot * CFrame.new(minCorner + size / 2)
			box.Color = palette[key] or Color3.new(1, 0, 1)
			box.Material = materials[key] or DEFAULT_MATERIAL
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
			-- A PrimaryPart makes GetPivot() follow the group once it is welded to something that moves.
			group.PrimaryPart = boxes[1]
			group.Parent = root
		end
	end

	-- The model's pivot is its placement origin, so a later PivotTo moves it the way `pivot` did.
	root.WorldPivot = pivot
	if opts.parent then
		root.Parent = opts.parent
	end
	return root
end

-- Part and voxel counts without building anything.
function VoxelBuilder.count(model: VoxelModel): (number, number)
	local boxes, parts = 0, 0
	for _, spec in model.parts do
		boxes += #spec.boxes
		parts += 1
	end
	return boxes, parts
end


-- ===== model (Pumpkin.json without "layers") =====
local MODEL_JSON = [==[{"format":"t-interactive-voxel/1","name":"Pumpkin","game":"giant-pumpkin","voxelSize":0.5,"origin":[-3.5,0,-3.5],"palette":{"B":"#f0841c","S":"#7a6232","L":"#5c9a3c","F":"#ffd35c","b":"#db7100"},"materials":{"F":"Neon"},"variants":{"Patch":{"B":"#f0841c","b":"#db7100"},"SugarPie":{"B":"#e0661a","b":"#cb5300"},"Lumina":{"B":"#efe6d2","b":"#dbd2bf"},"Jarrahdale":{"B":"#7f98a8","b":"#6d8695"},"Cinderella":{"B":"#d8452b","b":"#c32f14"},"Peanut":{"B":"#f2b58f","b":"#dea27d"},"Atlantic":{"B":"#f3b562","b":"#dfa24e"},"Frosted":{"B":"#bfe6f5","b":"#acd2e1"},"Golden":{"B":"#f2c230","b":"#deaf00"},"Moonlit":{"B":"#b9a3e3","b":"#a690cf"}},"notes":"The template for every crop and mutation. Origin is the centre of the base, so PivotTo onto the slot top places it. Native body diameter 7 studs, so the server scales by D / 7 with Model:ScaleTo. Build with VoxelBuilder union mode: each named part is one colour key and becomes one Part or one single-colour union (set UsePartColor true before recolouring a union). Face replaces body voxels: keep it the body colour and SmoothPlastic, Neon #ffd35c only for Jack-o'-Lantern.","parts":[{"name":"Body","size":[14,14,14],"offset":[0,0,0],"boxes":[["B",5,0,5,4,9,4],["B",6,1,2,2,8,3],["B",3,1,3,2,8,2],["B",9,1,3,2,8,2],["B",2,1,6,3,8,2],["B",9,1,6,3,8,2],["B",3,1,9,2,8,2],["B",6,1,9,2,8,3],["B",9,1,9,2,8,2],["B",6,2,1,2,6,1],["B",3,2,2,1,4,1],["B",10,2,2,1,4,1],["B",2,2,3,1,6,1],["B",5,2,3,1,6,2],["B",8,2,3,1,6,2],["B",11,2,3,1,6,1],["B",3,2,5,2,6,1],["B",9,2,5,2,6,1],["B",1,2,6,1,6,2],["B",12,2,6,1,6,2],["B",3,2,8,2,6,1],["B",9,2,8,2,6,1],["B",5,2,9,1,6,2],["B",8,2,9,1,6,2],["B",2,2,10,1,6,1],["B",11,2,10,1,6,1],["B",3,2,11,1,6,1],["B",10,2,11,1,6,1],["B",6,2,12,2,6,1],["B",2,3,2,1,4,1],["B",4,3,2,2,4,1],["B",8,3,2,2,4,1],["B",11,3,2,1,4,1],["B",2,3,4,1,4,2],["B",11,3,4,1,4,2],["B",1,3,5,1,4,1],["B",12,3,5,1,4,1],["B",0,3,6,1,4,2],["B",13,3,6,1,4,2],["B",1,3,8,2,4,1],["B",11,3,8,2,4,1],["B",2,3,9,1,4,1],["B",11,3,9,1,4,1],["B",2,3,11,1,4,1],["B",4,3,11,2,4,1],["B",8,3,11,2,4,1],["B",11,3,11,1,4,1],["B",5,3,12,1,4,1],["B",8,3,12,1,4,1],["B",6,3,13,2,4,1],["B",6,4,0,2,3,1],["B",5,4,1,1,2,1],["B",8,4,1,1,2,1],["B",1,4,3,1,2,1],["B",12,4,3,1,2,1],["B",1,4,10,1,2,1],["B",12,4,10,1,2,1],["B",3,4,12,1,2,1],["B",10,4,12,1,2,1],["B",3,5,1,1,1,1],["B",10,5,1,1,1,1],["B",3,7,2,1,1,1],["B",10,7,2,1,1,1],["B",5,9,5,4,1,1],["B",5,9,6,1,1,3],["B",8,9,6,1,1,3],["B",6,9,8,2,1,1]]},{"name":"Ribs","size":[14,14,14],"offset":[0,0,0],"boxes":[["b",6,0,4,2,1,1],["b",4,0,6,1,1,2],["b",9,0,6,1,1,2],["b",6,0,9,2,1,1],["b",5,1,3,1,1,2],["b",8,1,3,1,1,2],["b",3,1,5,2,1,1],["b",9,1,5,2,1,1],["b",3,1,8,2,1,1],["b",9,1,8,2,1,1],["b",5,1,9,1,1,2],["b",8,1,9,1,1,2],["b",4,2,2,2,1,1],["b",8,2,2,2,1,1],["b",2,2,4,1,1,2],["b",11,2,4,1,1,2],["b",2,2,8,1,1,2],["b",11,2,8,1,1,2],["b",4,2,11,2,1,1],["b",8,2,11,2,1,1],["b",1,3,4,1,4,1],["b",12,3,4,1,4,1],["b",1,3,9,1,4,1],["b",12,3,9,1,4,1],["b",4,3,12,1,4,1],["b",9,3,12,1,4,1],["b",4,4,1,1,2,1],["b",9,4,1,1,2,1],["b",5,7,2,1,1,1],["b",8,7,2,1,1,1],["b",2,7,4,1,1,2],["b",11,7,4,1,1,2],["b",2,7,8,1,1,2],["b",11,7,8,1,1,2],["b",4,7,11,2,1,1],["b",8,7,11,2,1,1],["b",5,8,3,1,1,2],["b",8,8,3,1,1,2],["b",3,8,5,2,1,1],["b",9,8,5,2,1,1],["b",3,8,8,2,1,1],["b",9,8,8,2,1,1],["b",5,8,9,1,1,2],["b",8,8,9,1,1,2],["b",6,9,4,2,1,1],["b",4,9,6,1,1,2],["b",9,9,6,1,1,2],["b",6,9,9,2,1,1]]},{"name":"Face","size":[14,14,14],"offset":[0,0,0],"boxes":[["F",6,3,0,2,1,1],["F",4,3,1,2,1,1],["F",8,3,1,2,1,1],["F",3,4,1,1,1,1],["F",10,4,1,1,1,1],["F",4,6,1,2,1,1],["F",8,6,1,2,1,1],["F",3,6,2,1,1,1],["F",10,6,2,1,1,1],["F",4,7,2,1,1,1],["F",9,7,2,1,1,1]]},{"name":"Stem","size":[14,14,14],"offset":[0,0,0],"boxes":[["S",6,9,6,2,3,2],["S",7,12,6,2,1,2]]},{"name":"Leaf","size":[14,14,14],"offset":[0,0,0],"boxes":[["L",3,10,4,2,1,2],["L",5,10,5,1,1,2],["L",4,10,6,1,1,1]]}]}]==]

-- ===== build =====
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local out = {}

local probe = workspace:FindFirstChild("Probe_Temp") -- scratch from 00-probe.luau (mine, this cycle)
if probe then
	probe:Destroy()
end

local EXPECT = { Body = { 67, 10522 }, Ribs = { 48, 5801 }, Face = { 11, 838 }, Stem = { 2, 324 }, Leaf = { 3, 375 } } -- box count, weighted checksum of the source JSON
local COLORS = { Body = "#f0841c", Ribs = "#db7100", Face = "#f0841c", Stem = "#7a6232", Leaf = "#5c9a3c" }

local model = VoxelBuilder.decode(MODEL_JSON)
for _, spec in ipairs(model.parts) do
	local sum = 0
	for _, b in ipairs(spec.boxes) do
		sum += b[2] * 1 + b[3] * 3 + b[4] * 7 + b[5] * 11 + b[6] * 13 + b[7] * 17
	end
	local e = EXPECT[spec.name]
	assert(e and e[1] == #spec.boxes and e[2] == sum, "pumpkin model integrity mismatch in " .. spec.name)
end
out[#out + 1] = "model integrity OK (5 parts)"

local templates = ServerStorage:FindFirstChild("Templates") or Instance.new("Folder")
templates.Name = "Templates"
templates.Parent = ServerStorage
local assets = ReplicatedStorage:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = ReplicatedStorage

local existing = templates:FindFirstChild("Pumpkin")
if existing and not FORCE_REBUILD then
	return "ServerStorage.Templates.Pumpkin already exists (set FORCE_REBUILD = true to rebuild)"
end
if existing then
	existing:Destroy()
end
local oldPreview = assets:FindFirstChild("PumpkinPreview")
if oldPreview then
	oldPreview:Destroy()
end
local oldTemp = workspace:FindFirstChild("TemplateBuild_Temp")
if oldTemp then
	oldTemp:Destroy()
end

local temp = Instance.new("Folder")
temp.Name = "TemplateBuild_Temp"
temp.Parent = workspace

local built = VoxelBuilder.build(model, { parent = temp, pivot = CFrame.identity, mode = "union" })

local function hex(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) :: number, tonumber(h:sub(4, 5), 16) :: number, tonumber(h:sub(6, 7), 16) :: number)
end

local fellBack = {}
for name, h in pairs(COLORS) do
	local node = built:FindFirstChild(name)
	if not node then
		error("missing part " .. name)
	end
	local parts = {}
	if node:IsA("BasePart") then
		parts[1] = node
	else
		table.insert(fellBack, name .. " (" .. #node:GetChildren() .. " parts)")
		for _, d in ipairs(node:GetDescendants()) do
			if d:IsA("BasePart") then
				parts[#parts + 1] = d
			end
		end
	end
	for _, p in ipairs(parts) do
		if p:IsA("PartOperation") then
			p.UsePartColor = true
		end
		p.Color = hex(h)
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = true
	end
end

built.Parent = templates
temp:Destroy()
local preview = built:Clone()
preview.Name = "PumpkinPreview"
preview.Parent = assets

out[#out + 1] = "union fallbacks: " .. (#fellBack == 0 and "none" or table.concat(fellBack, ", "))
for _, root in ipairs({ built, preview }) do
	out[#out + 1] = root:GetFullName() .. " pivot=" .. tostring(root:GetPivot().Position)
	for _, c in ipairs(root:GetChildren()) do
		if c:IsA("BasePart") then
			out[#out + 1] = string.format(
				"  %s %s size=%s pos=%s UsePartColor=%s color=%s mat=%s anchored=%s collide=%s touch=%s query=%s shadow=%s",
				c.Name, c.ClassName, tostring(c.Size), tostring(c.Position),
				tostring(c:IsA("PartOperation") and c.UsePartColor or "n/a"), tostring(c.Color), c.Material.Name,
				tostring(c.Anchored), tostring(c.CanCollide), tostring(c.CanTouch), tostring(c.CanQuery), tostring(c.CastShadow))
		else
			out[#out + 1] = "  " .. c.Name .. " " .. c.ClassName
		end
	end
end
return table.concat(out, "\n")
