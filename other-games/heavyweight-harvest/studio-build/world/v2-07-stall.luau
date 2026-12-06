-- v2-07-stall.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent
-- Workspace.Map.Hub.SeedStall:
--   Crates (Folder) / Crate1..4: four FairCrate unions (FairCrate.mjs, 1.5 x 1.5 x 2 studs, every outer face flat) in the free middle of the counter top (x -2.25 -0.75 0.75 2.25, z -15, base y 4), facing the plaza (+Z).
--     The experience-designer adds each CrateGui SurfaceGui. The v1 StallBody keeps its static counter goods at x -6..-3 and 3..6 (z -16..-15); the crates stay clear of them. No collide or touch; CanQuery stays true (taps open the stall).
--   CustomerMark: an inert flat part where a customer stands in front of the counter (0, 1.1, -11), facing the counter.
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

local MODEL_FairCrate = [==[{"format":"t-interactive-voxel/1","name":"FairCrate","voxelSize":0.5,"origin":[-0.75,0,-1],"palette":{"W":"#8a5a35","D":"#6e4527","w":"#9d6b46"},"parts":[{"name":"Crate","size":[3,3,4],"offset":[0,0,0],"boxes":[["D",0,0,0,3,1,1],["D",0,0,1,1,1,3],["W",1,0,1,1,2,2],["D",2,0,1,1,1,3],["D",1,0,3,1,1,1],["D",0,1,0,1,2,1],["W",1,1,0,1,1,1],["D",2,1,0,1,2,1],["W",0,1,1,1,1,2],["W",2,1,1,1,1,2],["D",0,1,3,1,2,1],["W",1,1,3,1,1,1],["D",2,1,3,1,2,1],["D",1,2,0,1,1,1],["D",0,2,1,1,1,2],["w",1,2,1,1,1,2],["D",2,2,1,1,1,2],["D",1,2,3,1,1,1]]}]}]==]

local out = {}
local stall = workspace.Map.Hub.SeedStall
local counter = stall.Counter

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local crates = stall:FindFirstChild("Crates") or Instance.new("Folder")
crates.Name = "Crates"
crates.Parent = stall

local counterTop = counter.Position.Y + counter.Size.Y / 2 -- 4
local XS = { -2.25, -0.75, 0.75, 2.25 }
for i, x in ipairs(XS) do
	local name = "Crate" .. i
	local old = crates:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_FairCrate), { parent = scratch, pivot = CFrame.new(x, counterTop, counter.Position.Z), mode = "union" })
	local crate = built:FindFirstChild("Crate")
	assert(crate and crate:IsA("UnionOperation"), name .. " did not build as one union")
	crate.Name = name
	crate.Anchored = true
	crate.CanCollide = false
	crate.CanTouch = false
	crate.CastShadow = true
	crate.Parent = crates
	built:Destroy()
end

-- CustomerMark
local mark = stall:FindFirstChild("CustomerMark")
if not mark then
	mark = Instance.new("Part")
	mark.Name = "CustomerMark"
	mark.Parent = stall
end
mark.Size = Vector3.new(3, 0.2, 3)
local mp = Vector3.new(0, 1.1, -11)
mark.CFrame = CFrame.lookAt(mp, mp + Vector3.new(0, 0, -1))
mark.Anchored = true
mark.CanCollide = false
mark.CanQuery = false
mark.CanTouch = false
mark.CastShadow = false
mark.Transparency = 1

if #scratch:GetChildren() == 0 then
	scratch:Destroy()
end

local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
for _, c in ipairs(crates:GetChildren()) do
	out[#out + 1] = c.Name .. " " .. c.ClassName .. " pos=" .. f(c.Position) .. " size=" .. f(c.Size) .. " x " .. (c.Position.X - c.Size.X / 2) .. ".." .. (c.Position.X + c.Size.X / 2) .. " y " .. (c.Position.Y - c.Size.Y / 2) .. ".." .. (c.Position.Y + c.Size.Y / 2) .. " z " .. (c.Position.Z - c.Size.Z / 2) .. ".." .. (c.Position.Z + c.Size.Z / 2) .. " collide=" .. tostring(c.CanCollide) .. " query=" .. tostring(c.CanQuery)
end
out[#out + 1] = "CustomerMark pos=" .. f(mark.Position) .. " size=" .. f(mark.Size) .. " look=" .. f(mark.CFrame.LookVector)
return table.concat(out, "\n")
