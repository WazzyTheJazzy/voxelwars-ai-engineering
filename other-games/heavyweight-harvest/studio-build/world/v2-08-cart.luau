-- v2-08-cart.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent (the cart and the route are destroyed and rebuilt)
-- Workspace.Map.FairPaths:
--   SeedCart (Model, WorldPivot = the cart's ground centre, front -Z, parked at the route start Waypoint01 heading along the road toward the stall):
--     CartBody (1-stud union: plank bed 4 x 8, four posts, two shafts), Canopy (red and cream striped union 5 x 8), WheelLeft / WheelRight (0.5-stud octagon wheels with a spoke cross, centred on the axle),
--     CartCrate1..3 (FairCrate unions on the bed, 1.5 x 1.5 x 2, side faces flat for a CrateGui), Pony (Model: PonyBody, PonyMane, PonyLegs; "Turnip", 0.5-stud voxels, nose -Z)
--     10 parts, all anchored with no collide, query or touch.
--   CartRoute (Folder): Waypoint01..06 and CartStop, inert 1-stud parts at the cart pivot positions (road top y 1), each with attribute RouteIndex 1..7 (sort by it; CartStop is the last):
--     down WestPath's centre (x -30.5) from its far south end to z -5, a quarter turn (radius 7, four chords) onto the plaza, then 1.5 studs straight east to the stop beside the stall's west side.
--   The pony nose is 11 studs ahead of the cart pivot: at CartStop (-22, 1, -12) it ends at x -11, clear of the counter front, the CustomerMark (0, 1.1, -11) and the bunting end post.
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

local MODEL_SeedCart = [==[{"format":"t-interactive-voxel/1","name":"SeedCart","voxelSize":1,"origin":[-2,1,-8],"palette":{"W":"#8a5a35","D":"#6e4527","C":"#f3e3c3","R":"#c8473a"},"parts":[{"name":"CartBody","size":[4,3,12],"offset":[0,0,0],"boxes":[["D",0,0,0,1,1,12],["D",3,0,0,1,1,12],["D",1,0,4,2,1,1],["W",1,0,5,2,1,6],["D",1,0,11,2,1,1],["D",0,1,4,1,2,1],["W",1,1,4,2,1,1],["D",3,1,4,1,2,1],["D",0,1,11,1,2,1],["D",3,1,11,1,2,1]]},{"name":"Canopy","size":[5,1,8],"offset":[-0.5,3,4],"boxes":[["R",0,0,0,5,1,1],["C",0,0,1,5,1,1],["R",0,0,2,5,1,1],["C",0,0,3,5,1,1],["R",0,0,4,5,1,1],["C",0,0,5,5,1,1],["R",0,0,6,5,1,1],["C",0,0,7,5,1,1]]}]}]==]
local MODEL_CartWheel = [==[{"format":"t-interactive-voxel/1","name":"CartWheel","voxelSize":0.5,"origin":[-0.25,-1.5,-1.5],"palette":{"W":"#8a5a35","D":"#6e4527"},"parts":[{"name":"Wheel","size":[1,6,6],"offset":[0,0,0],"boxes":[["W",0,0,1,1,2,1],["D",0,0,2,1,6,2],["W",0,0,4,1,2,1],["W",0,1,0,1,1,1],["W",0,1,5,1,1,1],["D",0,2,0,1,2,2],["D",0,2,4,1,2,2],["W",0,4,0,1,1,2],["W",0,4,4,1,1,2],["W",0,5,1,1,1,1],["W",0,5,4,1,1,1]]}]}]==]
local MODEL_CartPony = [==[{"format":"t-interactive-voxel/1","name":"CartPony","voxelSize":0.5,"origin":[-1,0,-2.5],"palette":{"D":"#6e4527","C":"#f3e3c3","P":"#a8693f"},"parts":[{"name":"PonyBody","size":[4,7,10],"offset":[0,0,0],"boxes":[["P",0,3,2,4,2,7],["C",1,4,0,2,1,1],["P",1,4,1,2,1,1],["P",1,5,0,2,1,1],["D",1,5,1,2,1,1],["P",1,5,2,2,1,7],["P",0,5,3,1,1,5],["P",3,5,3,1,1,5],["P",1,6,1,2,1,3]]},{"name":"PonyMane","size":[4,7,10],"offset":[0,0,0],"boxes":[["C",1,3,9,2,3,1],["C",1,6,2,2,1,3]]},{"name":"PonyLegs","size":[4,7,10],"offset":[0,0,0],"boxes":[["D",0,0,2,1,3,2],["D",3,0,2,1,3,2],["D",0,0,7,1,3,2],["D",3,0,7,1,3,2]]}]}]==]
local MODEL_FairCrate = [==[{"format":"t-interactive-voxel/1","name":"FairCrate","voxelSize":0.5,"origin":[-0.75,0,-1],"palette":{"W":"#8a5a35","D":"#6e4527","w":"#9d6b46"},"parts":[{"name":"Crate","size":[3,3,4],"offset":[0,0,0],"boxes":[["D",0,0,0,3,1,1],["D",0,0,1,1,1,3],["W",1,0,1,1,2,2],["D",2,0,1,1,1,3],["D",1,0,3,1,1,1],["D",0,1,0,1,2,1],["W",1,1,0,1,1,1],["D",2,1,0,1,2,1],["W",0,1,1,1,1,2],["W",2,1,1,1,1,2],["D",0,1,3,1,2,1],["W",1,1,3,1,1,1],["D",2,1,3,1,2,1],["D",1,2,0,1,1,1],["D",0,2,1,1,1,2],["w",1,2,1,1,1,2],["D",2,2,1,1,1,2],["D",1,2,3,1,1,1]]}]}]==]

local out = {}
local fairPaths = workspace.Map.FairPaths

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

-- route (cart pivot positions = the cart's ground centre; the pony nose is 11 studs ahead of the pivot, so the turn is kept clear of the v1 hay and corn): straight down WestPath's centre from its far end,
-- a quarter turn of radius 7 in four 22.5-degree chords, then 1.5 studs straight east to the stop. The stop (-22, 1, -12) puts the pony nose at x -11, 3 studs west of the stall wall line and clear of the
-- bunting end post (x -10.25), the counter front (x -7..7, z -14) and the CustomerMark (0, -11); the cart (z -14.5..-9.5) clears the hay (z -19.75) and Fairgoer4 (4.3 studs). Swept at 88 poses with both headings at every vertex: no overlaps.
local ROUTE = {
	{ "Waypoint01", Vector3.new(-30.5, 1, 57.5) },
	{ "Waypoint02", Vector3.new(-30.5, 1, -5) },
	{ "Waypoint03", Vector3.new(-29.97, 1, -7.68) },
	{ "Waypoint04", Vector3.new(-28.45, 1, -9.95) },
	{ "Waypoint05", Vector3.new(-26.18, 1, -11.47) },
	{ "Waypoint06", Vector3.new(-23.5, 1, -12) },
	{ "CartStop", Vector3.new(-22, 1, -12) },
}

local oldRoute = fairPaths:FindFirstChild("CartRoute")
if oldRoute then
	oldRoute:Destroy()
end
local route = Instance.new("Folder")
route.Name = "CartRoute"
for i, w in ipairs(ROUTE) do
	local p = Instance.new("Part")
	p.Name = w[1]
	p.Size = Vector3.new(1, 1, 1)
	p.Position = w[2]
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p:SetAttribute("RouteIndex", i)
	p.Parent = route
end
route.Parent = fairPaths

-- the cart, parked at Waypoint01 facing Waypoint02 (north, -Z)
local oldCart = fairPaths:FindFirstChild("SeedCart")
if oldCart then
	oldCart:Destroy()
end
local P = ROUTE[1][2]
local cart = Instance.new("Model")
cart.Name = "SeedCart"

local function part(built, name)
	local p = built:FindFirstChild(name)
	assert(p and p:IsA("BasePart"), name .. " did not build")
	return p
end

-- CartBody + Canopy (1-stud grid)
local bodyModel = VoxelBuilder.build(VoxelBuilder.decode(MODEL_SeedCart), { parent = scratch, pivot = CFrame.new(P), mode = "union" })
local cartBody = part(bodyModel, "CartBody")
local canopy = part(bodyModel, "Canopy")
cartBody.Parent = cart
canopy.Parent = cart
bodyModel:Destroy()

-- wheels
local wheelModel = VoxelBuilder.build(VoxelBuilder.decode(MODEL_CartWheel), { parent = scratch, pivot = CFrame.new(P + Vector3.new(-2.25, 1.5, 0)), mode = "union" })
local wheelLeft = part(wheelModel, "Wheel")
wheelLeft.Name = "WheelLeft"
wheelLeft.Parent = cart
wheelModel:Destroy()
local wheelRight = wheelLeft:Clone()
wheelRight.Name = "WheelRight"
wheelRight.Position = P + Vector3.new(2.25, 1.5, 0)
wheelRight.Parent = cart

-- crates on the bed (bed top = P.y + 2)
local crateModel = VoxelBuilder.build(VoxelBuilder.decode(MODEL_FairCrate), { parent = scratch, pivot = CFrame.new(P + Vector3.new(0, 2, -2)), mode = "union" })
local crate1 = part(crateModel, "Crate")
crate1.Name = "CartCrate1"
crate1.Parent = cart
crateModel:Destroy()
for i = 2, 3 do
	local c = crate1:Clone()
	c.Name = "CartCrate" .. i
	c.Position = crate1.Position + Vector3.new(0, 0, 2 * (i - 1))
	c.Parent = cart
end

-- pony (nose forward, pivot under its middle, 8.5 studs ahead of the cart centre)
local ponyBuilt = VoxelBuilder.build(VoxelBuilder.decode(MODEL_CartPony), { parent = scratch, pivot = CFrame.new(P + Vector3.new(0, 0, -8.5)), mode = "union" })
local pony = Instance.new("Model")
pony.Name = "Pony"
for _, n in ipairs({ "PonyBody", "PonyMane", "PonyLegs" }) do
	part(ponyBuilt, n).Parent = pony
end
ponyBuilt:Destroy()
pony.PrimaryPart = pony.PonyBody
pony.Parent = cart

for _, d in ipairs(cart:GetDescendants()) do
	if d:IsA("BasePart") then
		d.Anchored = true
		d.CanCollide = false
		d.CanQuery = false
		d.CanTouch = false
		d.CastShadow = true
	end
end
-- no PrimaryPart on purpose: with one set, GetPivot() follows the CartBody centre; without it WorldPivot is the pivot, the cart's ground centre (the waypoint positions)
cart.WorldPivot = CFrame.new(P)
cart.Parent = fairPaths

if #scratch:GetChildren() == 0 then
	scratch:Destroy()
else
	out[#out + 1] = "scratch still holds " .. #scratch:GetChildren()
end

local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
local n = 0
for _, d in ipairs(cart:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
		out[#out + 1] = string.format("  %s%s %s pos=%s size=%s  x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f", d.Parent == cart and "" or (d.Parent.Name .. "."), d.Name, d.ClassName, f(d.Position), f(d.Size), d.Position.X - d.Size.X / 2, d.Position.X + d.Size.X / 2, d.Position.Y - d.Size.Y / 2, d.Position.Y + d.Size.Y / 2, d.Position.Z - d.Size.Z / 2, d.Position.Z + d.Size.Z / 2)
	end
end
out[#out + 1] = "SeedCart BaseParts: " .. n .. " pivot=" .. f(cart:GetPivot().Position)
local cf, size = cart:GetBoundingBox()
out[#out + 1] = "SeedCart bounds size=" .. f(size) .. " centre=" .. f(cf.Position)
local len = 0
for i = 2, #ROUTE do
	len += (ROUTE[i][2] - ROUTE[i - 1][2]).Magnitude
end
out[#out + 1] = string.format("CartRoute: %d points, length %.1f studs (%.2f studs/s over the 60 s approach)", #ROUTE, len, len / 60)
return table.concat(out, "\n")
