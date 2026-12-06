-- v2-23-growers-trolleys.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b, C2)  -- idempotent (Hub.GrowerTrolleys is destroyed and rebuilt; the NPC moves are absolute)
-- The three growers: Fairgoer1 / 2 / 3 get the attribute GrowerIndex 1 / 2 / 3 (Fern, Theo, Mabel; Role stays "Fairgoer") and move at most 6 studs (facing kept) to the spots v2-22-lanes-search.luau found:
-- the smallest moves that leave each grower and trolley at least 4.5 studs from every walk line (Drop 1's set, plus the spawn and Patch1's arrival to ViewMark, with the podium built).
--   Fairgoer1 (-12.5, 6.0) -> (-14.5, 9.0)   Fairgoer2 (12.5, -4.5) -> (13.0, -6.5)   Fairgoer3 (17.5, -5.0) -> (18.5, -10.0)
-- Workspace.Map.Hub.GrowerTrolleys (Folder) / Trolley1..3 (Model, tag GrowerPumpkin, attribute GrowerIndex), each:
--   Cart         TrolleyCart.json union (0.5 grid), 4 x 1.5 x 3, hay on wood, floor to y 2.5, centre within 3 studs of its grower (Trolley1 long axis along X, Trolley2 and 3 along Z)
--   ShowPumpkin  the Pumpkin.json voxel model flattened into ONE multi-colour union in the grower's crop palette (Sugar Pie / Cinderella / Jarrahdale from Content.Crops; the carved face keeps the body colour), built at
--                its native 7 studs and resized uniformly to the podium display rule: min(5, max(1.5, lbs^(1/3) x 0.6)) = 2.96 / 4.23 / 5.0 studs for 120 / 350 / 900 lbs; seated on the hay at y 2.5, facing -Z
-- All parts Anchored, CanCollide / CanQuery / CanTouch false. Parts: 6.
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
local MODEL_TrolleyCart = [==[{"format":"t-interactive-voxel/1","name":"TrolleyCart","voxelSize":0.5,"origin":[-2,0,-1.5],"palette":{"W":"#8a5a35","D":"#6e4527","H":"#e2c25a","h":"#b8933a"},"parts":[{"name":"Cart","size":[8,3,6],"offset":[0,0,0],"boxes":[["D",1,0,0,2,2,1],["D",5,0,0,2,2,1],["D",1,0,5,2,2,1],["D",5,0,5,2,2,1],["D",0,1,0,1,1,6],["D",3,1,0,2,1,1],["D",7,1,0,1,1,6],["W",1,1,1,6,1,4],["D",3,1,5,2,1,1],["W",0,2,0,8,1,1],["W",0,2,1,1,1,5],["H",1,2,1,6,1,1],["W",7,2,1,1,1,5],["h",1,2,2,6,1,1],["H",1,2,3,6,1,1],["h",1,2,4,6,1,1],["W",1,2,5,6,1,1]]}]}]==]
local MODEL_Pumpkin = [==[{"format":"t-interactive-voxel/1","name":"Pumpkin","voxelSize":0.5,"origin":[-3.5,0,-3.5],"palette":{"B":"#f0841c","S":"#7a6232","L":"#5c9a3c","F":"#ffd35c","b":"#db7100"},"materials":{"F":"Neon"},"variants":{"Patch":{"B":"#f0841c","b":"#db7100"},"SugarPie":{"B":"#e0661a","b":"#cb5300"},"Lumina":{"B":"#efe6d2","b":"#dbd2bf"},"Jarrahdale":{"B":"#7f98a8","b":"#6d8695"},"Cinderella":{"B":"#d8452b","b":"#c32f14"},"Peanut":{"B":"#f2b58f","b":"#dea27d"},"Atlantic":{"B":"#f3b562","b":"#dfa24e"},"Frosted":{"B":"#bfe6f5","b":"#acd2e1"},"Golden":{"B":"#f2c230","b":"#deaf00"},"Moonlit":{"B":"#b9a3e3","b":"#a690cf"}},"parts":[{"name":"Body","size":[14,14,14],"offset":[0,0,0],"boxes":[["B",5,0,5,4,9,4],["B",6,1,2,2,8,3],["B",3,1,3,2,8,2],["B",9,1,3,2,8,2],["B",2,1,6,3,8,2],["B",9,1,6,3,8,2],["B",3,1,9,2,8,2],["B",6,1,9,2,8,3],["B",9,1,9,2,8,2],["B",6,2,1,2,6,1],["B",3,2,2,1,4,1],["B",10,2,2,1,4,1],["B",2,2,3,1,6,1],["B",5,2,3,1,6,2],["B",8,2,3,1,6,2],["B",11,2,3,1,6,1],["B",3,2,5,2,6,1],["B",9,2,5,2,6,1],["B",1,2,6,1,6,2],["B",12,2,6,1,6,2],["B",3,2,8,2,6,1],["B",9,2,8,2,6,1],["B",5,2,9,1,6,2],["B",8,2,9,1,6,2],["B",2,2,10,1,6,1],["B",11,2,10,1,6,1],["B",3,2,11,1,6,1],["B",10,2,11,1,6,1],["B",6,2,12,2,6,1],["B",2,3,2,1,4,1],["B",4,3,2,2,4,1],["B",8,3,2,2,4,1],["B",11,3,2,1,4,1],["B",2,3,4,1,4,2],["B",11,3,4,1,4,2],["B",1,3,5,1,4,1],["B",12,3,5,1,4,1],["B",0,3,6,1,4,2],["B",13,3,6,1,4,2],["B",1,3,8,2,4,1],["B",11,3,8,2,4,1],["B",2,3,9,1,4,1],["B",11,3,9,1,4,1],["B",2,3,11,1,4,1],["B",4,3,11,2,4,1],["B",8,3,11,2,4,1],["B",11,3,11,1,4,1],["B",5,3,12,1,4,1],["B",8,3,12,1,4,1],["B",6,3,13,2,4,1],["B",6,4,0,2,3,1],["B",5,4,1,1,2,1],["B",8,4,1,1,2,1],["B",1,4,3,1,2,1],["B",12,4,3,1,2,1],["B",1,4,10,1,2,1],["B",12,4,10,1,2,1],["B",3,4,12,1,2,1],["B",10,4,12,1,2,1],["B",3,5,1,1,1,1],["B",10,5,1,1,1,1],["B",3,7,2,1,1,1],["B",10,7,2,1,1,1],["B",5,9,5,4,1,1],["B",5,9,6,1,1,3],["B",8,9,6,1,1,3],["B",6,9,8,2,1,1]]},{"name":"Ribs","size":[14,14,14],"offset":[0,0,0],"boxes":[["b",6,0,4,2,1,1],["b",4,0,6,1,1,2],["b",9,0,6,1,1,2],["b",6,0,9,2,1,1],["b",5,1,3,1,1,2],["b",8,1,3,1,1,2],["b",3,1,5,2,1,1],["b",9,1,5,2,1,1],["b",3,1,8,2,1,1],["b",9,1,8,2,1,1],["b",5,1,9,1,1,2],["b",8,1,9,1,1,2],["b",4,2,2,2,1,1],["b",8,2,2,2,1,1],["b",2,2,4,1,1,2],["b",11,2,4,1,1,2],["b",2,2,8,1,1,2],["b",11,2,8,1,1,2],["b",4,2,11,2,1,1],["b",8,2,11,2,1,1],["b",1,3,4,1,4,1],["b",12,3,4,1,4,1],["b",1,3,9,1,4,1],["b",12,3,9,1,4,1],["b",4,3,12,1,4,1],["b",9,3,12,1,4,1],["b",4,4,1,1,2,1],["b",9,4,1,1,2,1],["b",5,7,2,1,1,1],["b",8,7,2,1,1,1],["b",2,7,4,1,1,2],["b",11,7,4,1,1,2],["b",2,7,8,1,1,2],["b",11,7,8,1,1,2],["b",4,7,11,2,1,1],["b",8,7,11,2,1,1],["b",5,8,3,1,1,2],["b",8,8,3,1,1,2],["b",3,8,5,2,1,1],["b",9,8,5,2,1,1],["b",3,8,8,2,1,1],["b",9,8,8,2,1,1],["b",5,8,9,1,1,2],["b",8,8,9,1,1,2],["b",6,9,4,2,1,1],["b",4,9,6,1,1,2],["b",9,9,6,1,1,2],["b",6,9,9,2,1,1]]},{"name":"Face","size":[14,14,14],"offset":[0,0,0],"boxes":[["F",6,3,0,2,1,1],["F",4,3,1,2,1,1],["F",8,3,1,2,1,1],["F",3,4,1,1,1,1],["F",10,4,1,1,1,1],["F",4,6,1,2,1,1],["F",8,6,1,2,1,1],["F",3,6,2,1,1,1],["F",10,6,2,1,1,1],["F",4,7,2,1,1,1],["F",9,7,2,1,1,1]]},{"name":"Stem","size":[14,14,14],"offset":[0,0,0],"boxes":[["S",6,9,6,2,3,2],["S",7,12,6,2,1,2]]},{"name":"Leaf","size":[14,14,14],"offset":[0,0,0],"boxes":[["L",3,10,4,2,1,2],["L",5,10,5,1,1,2],["L",4,10,6,1,1,1]]}]}]==]

local out = {}
local CS = game:GetService("CollectionService")
local map = workspace.Map
local hub = map.Hub
local people = hub.People
local FLOOR = 1.0

-- the display rule (Balance.Contest: PodiumDisplayShare 0.6, PodiumMaxDiameterStuds 5, PodiumMinDiameterStuds 1.5; PumpkinLook.diameterOf = lbs^(1/3) clamped 1..12)
local function displayDiameter(lbs)
	return math.min(5, math.max(1.5, math.clamp(lbs ^ (1 / 3), 1, 12) * 0.6))
end
local GROWERS = {
	{ index = 1, name = "Fern", lbs = 120, variant = "SugarPie", rig = "Fairgoer1", root = Vector2.new(-14.5, 9.0), cart = Vector2.new(-15.65, 6.35), yaw = 0 },
	{ index = 2, name = "Theo", lbs = 350, variant = "Cinderella", rig = "Fairgoer2", root = Vector2.new(13.0, -6.5), cart = Vector2.new(15.85, -6.65), yaw = 90 },
	{ index = 3, name = "Mabel", lbs = 900, variant = "Jarrahdale", rig = "Fairgoer3", root = Vector2.new(18.5, -10.0), cart = Vector2.new(21.35, -10.4), yaw = 90 },
}

-- ===== the growers: attribute and move =====
for _, g in ipairs(GROWERS) do
	local rig = people[g.rig]
	assert(rig:GetAttribute("Role") == "Fairgoer", g.rig .. " is not a Fairgoer")
	local hrp = rig.HumanoidRootPart
	local from = hrp.Position
	local target = Vector3.new(g.root.X, from.Y, g.root.Y)
	rig:PivotTo(rig:GetPivot() + (target - from))
	rig:SetAttribute("GrowerIndex", g.index)
	out[#out + 1] = string.format("MOVED Hub.People.%s (%.2f, %.2f, %.2f) -> (%.2f, %.2f, %.2f), %.2f studs; GrowerIndex %d (%s), Role %s, Home %s, look (%.2f, %.2f, %.2f)", g.rig, from.X, from.Y, from.Z, hrp.Position.X, hrp.Position.Y, hrp.Position.Z, (hrp.Position - from).Magnitude, g.index, g.name, tostring(rig:GetAttribute("Role")), tostring(rig:GetAttribute("Home")), hrp.CFrame.LookVector.X, hrp.CFrame.LookVector.Y, hrp.CFrame.LookVector.Z)
end

-- ===== the trolleys =====
local old = hub:FindFirstChild("GrowerTrolleys")
if old then
	old:Destroy()
end
local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace
local folder = Instance.new("Folder")
folder.Name = "GrowerTrolleys"

local function inert(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end
local function buildUnion(modelTable, pivot, partName)
	local built = VoxelBuilder.build(modelTable, { parent = scratch, pivot = pivot, mode = "union" })
	local u = built:FindFirstChild(partName)
	assert(u and u:IsA("UnionOperation"), partName .. " did not fuse to one union")
	u.Parent = scratch
	built:Destroy()
	return u
end

local ok, err = pcall(function()
	for _, g in ipairs(GROWERS) do
		local model = Instance.new("Model")
		model.Name = "Trolley" .. g.index
		local cartPivot = CFrame.new(g.cart.X, FLOOR, g.cart.Y) * CFrame.Angles(0, math.rad(g.yaw), 0)

		-- the cart
		local cart = buildUnion(VoxelBuilder.decode(MODEL_TrolleyCart), cartPivot, "Cart")
		inert(cart)
		cart.Name = "Cart"

		-- the show pumpkin: one multi-colour union at the native 7 studs, then resized uniformly
		local m = VoxelBuilder.decode(MODEL_Pumpkin)
		local merged = {}
		for _, p in ipairs(m.parts) do
			for _, b in ipairs(p.boxes) do
				table.insert(merged, b)
			end
		end
		m.parts = { { name = "ShowPumpkin", size = { 14, 14, 14 }, offset = { 0, 0, 0 }, boxes = merged } }
		local variant = m.variants[g.variant]
		assert(variant, "no variant " .. g.variant)
		m.palette.B = variant.B
		m.palette.b = variant.b
		m.palette.F = variant.B -- the carved face keeps the body colour
		m.materials = nil
		m.variants = nil
		local baseY = FLOOR + 1.5 -- the hay's top
		local pumpkin = buildUnion(m, CFrame.new(g.cart.X, baseY, g.cart.Y), "ShowPumpkin")
		local native = pumpkin.Size
		local D = displayDiameter(g.lbs)
		local k = D / 7
		pumpkin.Size = native * k
		pumpkin.Position = Vector3.new(g.cart.X, baseY + native.Y * k / 2, g.cart.Y)
		inert(pumpkin)
		pumpkin.Name = "ShowPumpkin"

		cart.Parent = model
		pumpkin.Parent = model
		model:SetAttribute("GrowerIndex", g.index)
		CS:AddTag(model, "GrowerPumpkin")
		model.WorldPivot = cartPivot
		model.Parent = folder
		out[#out + 1] = string.format("Trolley%d (%s %d lbs): cart pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) | ShowPumpkin pos (%.2f, %.2f, %.2f) size (%.3f, %.3f, %.3f) diameter %.3f base y %.3f top y %.3f", g.index, g.name, g.lbs, cart.Position.X, cart.Position.Y, cart.Position.Z, cart.Size.X, cart.Size.Y, cart.Size.Z, pumpkin.Position.X, pumpkin.Position.Y, pumpkin.Position.Z, pumpkin.Size.X, pumpkin.Size.Y, pumpkin.Size.Z, D, pumpkin.Position.Y - pumpkin.Size.Y / 2, pumpkin.Position.Y + pumpkin.Size.Y / 2)
	end
	folder.Parent = hub
end)
if not ok then
	scratch:ClearAllChildren()
	folder:Destroy()
	error(err)
end
scratch:Destroy()

local n = 0
for _, d in ipairs(folder:GetDescendants()) do
	if d:IsA("BasePart") then n += 1 end
end
out[#out + 1] = "GrowerTrolleys parts: " .. n .. ", models " .. #folder:GetChildren() .. ", tagged GrowerPumpkin: " .. #CS:GetTagged("GrowerPumpkin")
return table.concat(out, "\n")
