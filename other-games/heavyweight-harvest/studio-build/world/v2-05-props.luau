-- v2-05-props.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent
-- ReplicatedStorage.Assets.Props (the client clones these; every part inert: anchored, no collide, query or touch):
--   WateringCan_Tin and WateringCan_Brass: voxel/models/giant-pumpkin/WateringCan.json variants Tin and Brass, union mode (one multi-colour union each), pivot at the base centre
--   GlowRing: GlowRing.mjs, a Neon #ffd27a square ring, 8 x 0.5 x 8 studs, one union, pivot at the base centre
--   TrailDot: TrailDot.mjs, one 0.5-stud Neon cube Part
-- Built in Workspace.V2Build_Temp (UnionAsync needs a Workspace parent) and moved out; the scratch folder is removed when empty.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- ===== VoxelBuilder (verbatim from T-Interactive/shared-assets/voxel/lib/VoxelBuilder.luau, module wrapper removed) =====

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

function VoxelBuilder.count(model: VoxelModel): (number, number)
	local boxes, parts = 0, 0
	for _, spec in model.parts do
		boxes += #spec.boxes
		parts += 1
	end
	return boxes, parts
end
-- ===== end VoxelBuilder =====

local MODEL_WateringCan = [==[{"format":"t-interactive-voxel/1","name":"WateringCan","voxelSize":0.5,"origin":[-4.75,0,-3],"palette":{"T":"#c9a13b","t":"#ddb450","u":"#b68e23"},"variants":{"Tin":{"T":"#9fb3c2","t":"#b2c6d5","u":"#8da0af"},"Brass":{"T":"#d4a93c","t":"#e8bc52","u":"#c19622"}},"parts":[{"name":"WateringCan","size":[19,15,12],"offset":[0,0,0],"boxes":[["u",10,0,2,5,1,8],["u",9,0,3,1,1,6],["u",15,0,3,1,1,6],["u",8,0,4,1,1,4],["u",16,0,4,1,1,4],["T",10,1,2,5,6,8],["T",9,1,3,1,6,6],["T",15,1,3,1,6,6],["T",8,1,5,1,6,2],["T",16,1,5,1,6,2],["T",7,2,5,1,2,2],["T",6,4,5,1,1,2],["t",7,4,5,1,1,2],["T",5,5,5,1,1,2],["t",6,5,5,1,1,2],["T",4,6,5,1,2,2],["t",5,6,5,1,1,2],["u",10,7,2,5,1,8],["u",9,7,3,1,1,6],["u",15,7,3,1,1,6],["u",8,7,4,1,1,4],["u",16,7,4,1,1,4],["T",3,7,5,1,2,2],["t",12,8,3,1,1,6],["t",10,8,4,2,1,4],["t",13,8,4,2,1,4],["T",2,8,5,1,3,2],["t",4,8,5,1,1,2],["u",16,8,5,1,5,2],["t",0,9,4,1,3,4],["u",1,9,4,3,3,1],["u",1,9,5,1,3,3],["u",3,9,5,1,3,3],["u",11,9,5,3,1,2],["u",2,9,7,1,3,1],["u",2,11,5,1,1,2],["u",10,12,5,6,1,2]]}]}]==]
local MODEL_GlowRing = [==[{"format":"t-interactive-voxel/1","name":"GlowRing","voxelSize":0.5,"origin":[-4,0,-4],"palette":{"N":"#ffd27a"},"materials":{"N":"Neon"},"parts":[{"name":"GlowRing","size":[16,1,16],"offset":[0,0,0],"boxes":[["N",0,0,0,16,1,2],["N",0,0,2,2,1,14],["N",14,0,2,2,1,14],["N",2,0,14,12,1,2]]}]}]==]
local MODEL_TrailDot = [==[{"format":"t-interactive-voxel/1","name":"TrailDot","voxelSize":0.5,"origin":[-0.25,0,-0.25],"palette":{"N":"#ffd27a"},"materials":{"N":"Neon"},"parts":[{"name":"TrailDot","size":[1,1,1],"offset":[0,0,0],"boxes":[["N",0,0,0,1,1,1]]}]}]==]

local out = {}
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets missing")
local props = assets:FindFirstChild("Props") or Instance.new("Folder")
props.Name = "Props"
props.Parent = assets

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local function replace(name)
	local old = props:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local function inert(root, castShadow)
	local list = root:IsA("BasePart") and { root } or root:GetDescendants()
	for _, p in ipairs(list) do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = castShadow
		end
	end
end

-- watering cans
for _, v in ipairs({ { "WateringCan_Tin", "Tin" }, { "WateringCan_Brass", "Brass" } }) do
	replace(v[1])
	local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_WateringCan), { parent = scratch, pivot = CFrame.identity, mode = "union", variant = v[2] })
	built.Name = v[1]
	local union = built:FindFirstChild("WateringCan")
	assert(union and union:IsA("UnionOperation"), v[1] .. " did not build as one union")
	built.PrimaryPart = union
	inert(built, true)
	built.Parent = props
end

-- glow ring
replace("GlowRing")
do
	local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_GlowRing), { parent = scratch, pivot = CFrame.identity, mode = "union" })
	built.Name = "GlowRing"
	local ring = built:FindFirstChild("GlowRing")
	assert(ring and ring:IsA("UnionOperation"), "GlowRing did not build as one union")
	ring.UsePartColor = true
	ring.Color = Color3.fromRGB(255, 210, 122)
	ring.Material = Enum.Material.Neon
	built.PrimaryPart = ring
	inert(built, false)
	built.Parent = props
end

-- trail dot
replace("TrailDot")
do
	local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_TrailDot), { parent = scratch, pivot = CFrame.identity, mode = "union" })
	local dot = built:FindFirstChild("TrailDot")
	assert(dot and dot:IsA("Part"), "TrailDot did not build as one Part")
	dot.Color = Color3.fromRGB(255, 210, 122)
	dot.Material = Enum.Material.Neon
	inert(dot, false)
	dot.Parent = props
	built:Destroy()
end

if #scratch:GetChildren() == 0 then
	scratch:Destroy()
end

local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
for _, c in ipairs(props:GetChildren()) do
	local n, collide, query, touch = 0, 0, 0, 0
	local bounds = ""
	local list = c:IsA("BasePart") and { c } or c:GetDescendants()
	for _, p in ipairs(list) do
		if p:IsA("BasePart") then
			n += 1
			collide += p.CanCollide and 1 or 0
			query += p.CanQuery and 1 or 0
			touch += p.CanTouch and 1 or 0
		end
	end
	if c:IsA("Model") then
		local cf, size = c:GetBoundingBox()
		bounds = " bounds=" .. f(size) .. " centre=" .. f(cf.Position)
	else
		bounds = " size=" .. f(c.Size)
	end
	out[#out + 1] = string.format("Props.%s %s parts=%d collide=%d query=%d touch=%d%s", c.Name, c.ClassName, n, collide, query, touch, bounds)
end
out[#out + 1] = "scratch left: " .. tostring(workspace:FindFirstChild("V2Build_Temp") ~= nil)
return table.concat(out, "\n")
