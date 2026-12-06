-- v2-02-stage.luau  (world-builder, giant-pumpkin v2 drop 1, part A)
-- Workspace.Map.Hub.WeighStage:
--   ScaleDisplay raised and widened to 14 x 6 at (0, 20, 25.5): bottom edge y 17 = ScalePlatform top (4) + 13, so a 12-stud showcase pumpkin (top about y 15..16) never covers it.
--     Its DisplayGui SurfaceGui and the NameLabel / WeightLabel are untouched (Face Front, -Z, toward the plaza). Now CanCollide false (decor above head height).
--   ScaleTower (Model of two unions, T-Interactive/shared-assets/voxel/src/giant-pumpkin/ScaleTower.mjs): TowerLegs (two posts and a brace from the scale house top y 7 to y 16) and
--     TowerFrame (the frame around the display, y 16..24, red and cream top bar). No collision.
--   WeighCameraMark: an inert part in front of the stage that looks at the platform; a capture from it frames a 12-stud pumpkin and the display together (verified by v2-99).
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

local MODEL_ScaleTower = [==[{"format":"t-interactive-voxel/1","name":"ScaleTower","voxelSize":1,"origin":[-8,0,0],"palette":{"W":"#8a5a35","D":"#6e4527","C":"#f3e3c3","R":"#c8473a"},"parts":[{"name":"TowerLegs","size":[8,9,1],"offset":[4,0,0],"boxes":[["D",0,0,0,1,9,1],["D",7,0,0,1,9,1],["W",1,4,0,6,1,1]]},{"name":"TowerFrame","size":[16,8,1],"offset":[0,9,0],"boxes":[["W",0,0,0,16,1,1],["W",0,1,0,1,6,1],["W",15,1,0,1,6,1],["R",0,7,0,2,1,1],["C",2,7,0,2,1,1],["R",4,7,0,2,1,1],["C",6,7,0,2,1,1],["R",8,7,0,2,1,1],["C",10,7,0,2,1,1],["R",12,7,0,2,1,1],["C",14,7,0,2,1,1]]}]}]==]

local out = {}
local stage = workspace.Map.Hub.WeighStage
local platform = stage.ScalePlatform
local display = stage.ScaleDisplay

-- 1. raise the display
display.Size = Vector3.new(14, 6, 1)
display.CFrame = CFrame.new(0, 20, 25.5)
display.CanCollide = false

-- 2. the tower (built in Workspace scratch, then moved under WeighStage)
local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace
local existing = stage:FindFirstChild("ScaleTower")
if existing then
	existing:Destroy() -- my own, rebuilt
end
local tower = VoxelBuilder.build(VoxelBuilder.decode(MODEL_ScaleTower), { parent = scratch, pivot = CFrame.new(0, 7, 25), mode = "union" })
tower.Name = "ScaleTower"
for _, p in ipairs(tower:GetDescendants()) do
	if p:IsA("BasePart") then
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CastShadow = true
	end
end
assert(tower:FindFirstChild("TowerLegs") and tower:FindFirstChild("TowerFrame"), "tower parts missing")
tower.Parent = stage
if #scratch:GetChildren() == 0 then
	scratch:Destroy()
end

-- 3. WeighCameraMark
local mark = stage:FindFirstChild("WeighCameraMark")
if not mark then
	mark = Instance.new("Part")
	mark.Name = "WeighCameraMark"
	mark.Parent = stage
end
mark.Size = Vector3.new(1, 1, 1)
mark.CFrame = CFrame.lookAt(Vector3.new(0, 14, -8), Vector3.new(0, 13, 22))
mark.Anchored = true
mark.CanCollide = false
mark.CanQuery = false
mark.CanTouch = false
mark.CastShadow = false
mark.Transparency = 1

-- report
local function f(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
local dBottom = display.Position.Y - display.Size.Y / 2
local pTop = platform.Position.Y + platform.Size.Y / 2
out[#out + 1] = "ScaleDisplay pos=" .. f(display.Position) .. " size=" .. f(display.Size) .. " bottom=" .. dBottom .. " platformTop=" .. pTop .. " clearance=" .. (dBottom - pTop) .. " (need >= 13) gui=" .. tostring(display:FindFirstChild("DisplayGui") ~= nil) .. " labels=" .. tostring(display.DisplayGui:FindFirstChild("NameLabel") ~= nil) .. "," .. tostring(display.DisplayGui:FindFirstChild("WeightLabel") ~= nil)
for _, p in ipairs(tower:GetChildren()) do
	if p:IsA("BasePart") then
		out[#out + 1] = "  " .. p.Name .. " " .. p.ClassName .. " pos=" .. f(p.Position) .. " size=" .. f(p.Size) .. " y " .. (p.Position.Y - p.Size.Y / 2) .. ".." .. (p.Position.Y + p.Size.Y / 2) .. " collide=" .. tostring(p.CanCollide)
	end
end
out[#out + 1] = "WeighCameraMark pos=" .. f(mark.Position) .. " look=" .. f(mark.CFrame.LookVector) .. " dot(look, toPlatform)=" .. string.format("%.3f", mark.CFrame.LookVector:Dot((platform.Position - mark.Position).Unit))
return table.concat(out, "\n")
