-- v2-01-rosette-pin.luau  (world-builder, giant-pumpkin v2 drop 1, part A)
-- Rebuilds ServerStorage.Templates.Pumpkin.Rosette as the flat rosette pin (T-Interactive/shared-assets/voxel/src/giant-pumpkin/RosettePin.mjs):
-- one single-colour union, 3 x 3.5 x 0.5 studs, back plane on the pumpkin's front surface (z -3.5), y 1.0 .. 4.5, Transparency 1, UsePartColor true,
-- gold #f2c230 (the server recolours by tier). The same piece is added to ReplicatedStorage.Assets.PumpkinPreview as Rosette. The template stays 6 parts.
-- Builds in Workspace.V2Build_Temp (UnionAsync needs a Workspace parent) and removes the scratch folder when empty.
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

local MODEL_RosettePin = [==[{"format":"t-interactive-voxel/1","name":"RosettePin","voxelSize":0.5,"origin":[-1.5,0,-0.5],"palette":{"Y":"#f2c230"},"variants":{"White":{"Y":"#e6dfd2"},"Green":{"Y":"#4fa84a"},"Red":{"Y":"#d0453a"},"Blue":{"Y":"#3d7bd9"},"Purple":{"Y":"#8a5cc8"},"Gold":{"Y":"#f2c230"}},"parts":[{"name":"Rosette","size":[6,7,1],"offset":[0,0,0],"boxes":[["Y",0,0,0,1,2,1],["Y",5,0,0,1,2,1],["Y",1,1,0,1,6,1],["Y",4,1,0,1,6,1],["Y",2,2,0,2,2,1],["Y",0,3,0,1,3,1],["Y",5,3,0,1,3,1],["Y",2,5,0,2,2,1]]}]}]==]

local out = {}
local template = game.ServerStorage.Templates.Pumpkin
local preview = game.ReplicatedStorage.Assets.PumpkinPreview
assert(template and preview, "template or preview missing")

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_RosettePin), { parent = scratch, pivot = CFrame.new(0, 1.0, -3.5), mode = "union" })
local pin = built:FindFirstChild("Rosette")
assert(pin and pin:IsA("UnionOperation"), "the rosette did not build as one union")

pin.Name = "Rosette"
pin.UsePartColor = true
pin.Color = Color3.fromRGB(242, 194, 48)
pin.Material = Enum.Material.SmoothPlastic
pin.Transparency = 1
pin.Anchored = true
pin.CanCollide = false
pin.CanTouch = false
pin.CanQuery = false
pin.CastShadow = true

local old = template:FindFirstChild("Rosette")
if old then
	old:Destroy()
end
pin.Parent = template
local oldPreview = preview:FindFirstChild("Rosette")
if oldPreview then
	oldPreview:Destroy()
end
local clone = pin:Clone()
clone.Parent = preview
built:Destroy()
if #scratch:GetChildren() == 0 then
	scratch:Destroy()
end

local function parts(model)
	local n = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function f(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
out[#out + 1] = "Rosette (template): " .. pin.ClassName .. " pos=" .. f(pin.Position) .. " size=" .. f(pin.Size) .. " bottom=" .. string.format("%.3f", pin.Position.Y - pin.Size.Y / 2) .. " TOP=" .. string.format("%.3f", pin.Position.Y + pin.Size.Y / 2)
out[#out + 1] = string.format("  x %.2f..%.2f  z %.2f..%.2f  transparency=%s usePartColor=%s color=%s collide=%s query=%s touch=%s", pin.Position.X - pin.Size.X / 2, pin.Position.X + pin.Size.X / 2, pin.Position.Z - pin.Size.Z / 2, pin.Position.Z + pin.Size.Z / 2, tostring(pin.Transparency), tostring(pin.UsePartColor), pin.Color:ToHex(), tostring(pin.CanCollide), tostring(pin.CanQuery), tostring(pin.CanTouch))
out[#out + 1] = "Template Pumpkin BaseParts: " .. parts(template) .. " | PumpkinPreview BaseParts: " .. parts(preview) .. " | preview Rosette: " .. tostring(preview:FindFirstChild("Rosette") ~= nil)
out[#out + 1] = "scratch left: " .. tostring(workspace:FindFirstChild("V2Build_Temp") ~= nil)
return table.concat(out, "\n")
