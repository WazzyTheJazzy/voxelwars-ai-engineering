-- v2-24-gate-rails.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b, C3)  -- idempotent (each Gate.RibbonRail is destroyed and rebuilt)
-- Workspace.Map.Patches.PatchN.Gate.RibbonRail (Model), 2 parts per gate, 12 in all, both inert (Anchored, CanCollide / CanQuery / CanTouch false):
--   RailBoard  Part 8 x 2 x 0.2 (the OwnerSign's width), Transparency 1, no SurfaceGui (the experience-designer adds RailFront and RailBack). Its FRONT face (-Z) looks at the FAIR PATH on every patch, so RailFront
--              is Face Front and RailBack is Face Back on all six: the board turns 90 degrees on the east patches (look -X) and -90 degrees on the west patches (look +X).
--   Rope       GateRope.json union (0.5 grid), rope #c9a46a with a twist: a top bar 8 wide and a strap down each end, the frame the board fills.
-- Where: the OwnerSign hangs in the gate opening with its bottom edge at y 7.0, only 6.0 studs over the aisle (top y 1.0), so nothing can hang UNDER it and keep the 6.5-stud clearance, and the gate posts' faces are 1.5
-- wide (an 8-stud board does not fit). The rail therefore stands on the arch lintel (top y 10.0), centred on the arch (x +-36.375): board y 10..12, rope y 10..12.5, so its lowest point is 9.0 over the aisle.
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
local MODEL_GateRope = [==[{"format":"t-interactive-voxel/1","name":"GateRope","voxelSize":0.5,"origin":[-4,-1,-0.25],"palette":{"J":"#c9a46a","j":"#b69158"},"parts":[{"name":"Rope","size":[16,5,1],"offset":[0,0,0],"boxes":[["J",0,0,0,1,1,1],["J",15,0,0,1,1,1],["j",0,1,0,1,1,1],["j",15,1,0,1,1,1],["J",0,2,0,1,1,1],["J",15,2,0,1,1,1],["j",0,3,0,1,1,1],["j",15,3,0,1,2,1],["J",0,4,0,1,1,1],["j",1,4,0,1,1,1],["J",2,4,0,1,1,1],["j",3,4,0,1,1,1],["J",4,4,0,1,1,1],["j",5,4,0,1,1,1],["J",6,4,0,1,1,1],["j",7,4,0,1,1,1],["J",8,4,0,1,1,1],["j",9,4,0,1,1,1],["J",10,4,0,1,1,1],["j",11,4,0,1,1,1],["J",12,4,0,1,1,1],["j",13,4,0,1,1,1],["J",14,4,0,1,1,1]]}]}]==]

local out = {}
local patches = workspace.Map.Patches
local AISLE_TOP = 1.0
local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local function inert(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end
local function f(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end

local ok, err = pcall(function()
	for i = 1, 6 do
		local patch = patches["Patch" .. i]
		local gate = patch.Gate
		local sign = gate.OwnerSign
		local arch = gate.GateArch
		local old = gate:FindFirstChild("RibbonRail")
		if old then
			old:Destroy()
		end
		local east = sign.Position.X > 0
		-- the board's front looks at the fair path: the path lies at -X of an east gate and +X of a west gate
		local boardCF = CFrame.new(arch.Position.X, 11.0, arch.Position.Z) * CFrame.Angles(0, math.rad(east and 90 or -90), 0)
		local model = Instance.new("Model")
		model.Name = "RibbonRail"

		local board = Instance.new("Part")
		board.Name = "RailBoard"
		board.Size = Vector3.new(sign.Size.X, 2, 0.2) -- the OwnerSign's width (8)
		board.CFrame = boardCF
		board.Transparency = 1
		board.CastShadow = false
		inert(board)
		board.Parent = model

		local built = VoxelBuilder.build(VoxelBuilder.decode(MODEL_GateRope), { parent = scratch, pivot = boardCF, mode = "union" })
		local rope = built:FindFirstChild("Rope")
		assert(rope and rope:IsA("UnionOperation"), "Rope did not fuse to one union")
		inert(rope)
		rope.Parent = model
		built:Destroy()

		model.WorldPivot = boardCF
		model.Parent = gate
		local lowest = math.min(board.Position.Y - board.Size.Y / 2, rope.Position.Y - rope.Size.Y / 2)
		out[#out + 1] = string.format("Patch%d: RailBoard pos %s size %s look %s (toward the fair path) | Rope pos %s size %s | lowest point y %.2f = %.2f over the aisle", i, f(board.Position), f(board.Size), f(board.CFrame.LookVector), f(rope.Position), f(rope.Size), lowest, lowest - AISLE_TOP)
	end
end)
if not ok then
	scratch:ClearAllChildren()
	error(err)
end
scratch:Destroy()
local n = 0
for i = 1, 6 do
	for _, d in ipairs(patches["Patch" .. i].Gate.RibbonRail:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
	end
end
out[#out + 1] = "RibbonRail parts: " .. n
return table.concat(out, "\n")
