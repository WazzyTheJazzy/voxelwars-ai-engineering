-- v2-10-freedecor.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent (each FreeDecor is destroyed and rebuilt)
-- Workspace.Map.Patches.PatchN.FreeDecor (Model, tag FreePatchDecor, attribute PatchIndex = N), shown while a patch is unowned (GardenService moves it to ServerStorage.FreePatchDecor when claimed):
--   ShowPumpkin1..3: the Pumpkin.json voxel model flattened into ONE multi-colour union at its native 7 studs (Patch #f0841c, Sugar Pie #e0661a, Atlantic #f3b562; the carved face keeps the body colour,
--     as the crops do), seated on the soil of Slot1, Slot2 and Slot3 at their centres (soil top y 1)
--   Scarecrow: a clone of Hub.Decor.Scarecrow standing on Slot4's soil centre, facing the gate (east patches turned 180 degrees)
--   HayBale: a clone of Hub.Decor.HayBaleStack_01 inside the fence by the gate on Slot1's gate-side strip, turned 90 degrees (u 2.6, v -13.75), clear of the aisle and the gate
-- 5 parts per patch, all anchored with no collide, query or touch. The clones lose the SeasonalDecor tag (the decor inventory stays 75).
-- Patch frame: u = distance into the patch from the gate line, world x = s * (36 + u), s = -1 west / +1 east; v = z - cz.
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

local MODEL_Pumpkin = [==[{"format":"t-interactive-voxel/1","name":"Pumpkin","voxelSize":0.5,"origin":[-3.5,0,-3.5],"palette":{"B":"#f0841c","S":"#7a6232","L":"#5c9a3c","F":"#ffd35c","b":"#db7100"},"materials":{"F":"Neon"},"variants":{"Patch":{"B":"#f0841c","b":"#db7100"},"SugarPie":{"B":"#e0661a","b":"#cb5300"},"Lumina":{"B":"#efe6d2","b":"#dbd2bf"},"Jarrahdale":{"B":"#7f98a8","b":"#6d8695"},"Cinderella":{"B":"#d8452b","b":"#c32f14"},"Peanut":{"B":"#f2b58f","b":"#dea27d"},"Atlantic":{"B":"#f3b562","b":"#dfa24e"},"Frosted":{"B":"#bfe6f5","b":"#acd2e1"},"Golden":{"B":"#f2c230","b":"#deaf00"},"Moonlit":{"B":"#b9a3e3","b":"#a690cf"}},"parts":[{"name":"Body","size":[14,14,14],"offset":[0,0,0],"boxes":[["B",5,0,5,4,9,4],["B",6,1,2,2,8,3],["B",3,1,3,2,8,2],["B",9,1,3,2,8,2],["B",2,1,6,3,8,2],["B",9,1,6,3,8,2],["B",3,1,9,2,8,2],["B",6,1,9,2,8,3],["B",9,1,9,2,8,2],["B",6,2,1,2,6,1],["B",3,2,2,1,4,1],["B",10,2,2,1,4,1],["B",2,2,3,1,6,1],["B",5,2,3,1,6,2],["B",8,2,3,1,6,2],["B",11,2,3,1,6,1],["B",3,2,5,2,6,1],["B",9,2,5,2,6,1],["B",1,2,6,1,6,2],["B",12,2,6,1,6,2],["B",3,2,8,2,6,1],["B",9,2,8,2,6,1],["B",5,2,9,1,6,2],["B",8,2,9,1,6,2],["B",2,2,10,1,6,1],["B",11,2,10,1,6,1],["B",3,2,11,1,6,1],["B",10,2,11,1,6,1],["B",6,2,12,2,6,1],["B",2,3,2,1,4,1],["B",4,3,2,2,4,1],["B",8,3,2,2,4,1],["B",11,3,2,1,4,1],["B",2,3,4,1,4,2],["B",11,3,4,1,4,2],["B",1,3,5,1,4,1],["B",12,3,5,1,4,1],["B",0,3,6,1,4,2],["B",13,3,6,1,4,2],["B",1,3,8,2,4,1],["B",11,3,8,2,4,1],["B",2,3,9,1,4,1],["B",11,3,9,1,4,1],["B",2,3,11,1,4,1],["B",4,3,11,2,4,1],["B",8,3,11,2,4,1],["B",11,3,11,1,4,1],["B",5,3,12,1,4,1],["B",8,3,12,1,4,1],["B",6,3,13,2,4,1],["B",6,4,0,2,3,1],["B",5,4,1,1,2,1],["B",8,4,1,1,2,1],["B",1,4,3,1,2,1],["B",12,4,3,1,2,1],["B",1,4,10,1,2,1],["B",12,4,10,1,2,1],["B",3,4,12,1,2,1],["B",10,4,12,1,2,1],["B",3,5,1,1,1,1],["B",10,5,1,1,1,1],["B",3,7,2,1,1,1],["B",10,7,2,1,1,1],["B",5,9,5,4,1,1],["B",5,9,6,1,1,3],["B",8,9,6,1,1,3],["B",6,9,8,2,1,1]]},{"name":"Ribs","size":[14,14,14],"offset":[0,0,0],"boxes":[["b",6,0,4,2,1,1],["b",4,0,6,1,1,2],["b",9,0,6,1,1,2],["b",6,0,9,2,1,1],["b",5,1,3,1,1,2],["b",8,1,3,1,1,2],["b",3,1,5,2,1,1],["b",9,1,5,2,1,1],["b",3,1,8,2,1,1],["b",9,1,8,2,1,1],["b",5,1,9,1,1,2],["b",8,1,9,1,1,2],["b",4,2,2,2,1,1],["b",8,2,2,2,1,1],["b",2,2,4,1,1,2],["b",11,2,4,1,1,2],["b",2,2,8,1,1,2],["b",11,2,8,1,1,2],["b",4,2,11,2,1,1],["b",8,2,11,2,1,1],["b",1,3,4,1,4,1],["b",12,3,4,1,4,1],["b",1,3,9,1,4,1],["b",12,3,9,1,4,1],["b",4,3,12,1,4,1],["b",9,3,12,1,4,1],["b",4,4,1,1,2,1],["b",9,4,1,1,2,1],["b",5,7,2,1,1,1],["b",8,7,2,1,1,1],["b",2,7,4,1,1,2],["b",11,7,4,1,1,2],["b",2,7,8,1,1,2],["b",11,7,8,1,1,2],["b",4,7,11,2,1,1],["b",8,7,11,2,1,1],["b",5,8,3,1,1,2],["b",8,8,3,1,1,2],["b",3,8,5,2,1,1],["b",9,8,5,2,1,1],["b",3,8,8,2,1,1],["b",9,8,8,2,1,1],["b",5,8,9,1,1,2],["b",8,8,9,1,1,2],["b",6,9,4,2,1,1],["b",4,9,6,1,1,2],["b",9,9,6,1,1,2],["b",6,9,9,2,1,1]]},{"name":"Face","size":[14,14,14],"offset":[0,0,0],"boxes":[["F",6,3,0,2,1,1],["F",4,3,1,2,1,1],["F",8,3,1,2,1,1],["F",3,4,1,1,1,1],["F",10,4,1,1,1,1],["F",4,6,1,2,1,1],["F",8,6,1,2,1,1],["F",3,6,2,1,1,1],["F",10,6,2,1,1,1],["F",4,7,2,1,1,1],["F",9,7,2,1,1,1]]},{"name":"Stem","size":[14,14,14],"offset":[0,0,0],"boxes":[["S",6,9,6,2,3,2],["S",7,12,6,2,1,2]]},{"name":"Leaf","size":[14,14,14],"offset":[0,0,0],"boxes":[["L",3,10,4,2,1,2],["L",5,10,5,1,1,2],["L",4,10,6,1,1,1]]}]}]==]

local out = {}
local CS = game:GetService("CollectionService")
local map = workspace.Map
local patches = map.Patches
local decor = map.Hub.Decor

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local PATCHES = {
	{ idx = 1, s = -1, cz = -40 },
	{ idx = 2, s = -1, cz = 0 },
	{ idx = 3, s = -1, cz = 40 },
	{ idx = 4, s = 1, cz = -40 },
	{ idx = 5, s = 1, cz = 0 },
	{ idx = 6, s = 1, cz = 40 },
}
local function W(P, u, v, y)
	return Vector3.new(P.s * (36 + u), y, P.cz + v)
end

-- the three show pumpkins: one union each, built once at Patch1 and cloned
local pumpkinBase = VoxelBuilder.decode(MODEL_Pumpkin)
local SHOW = {
	{ name = "ShowPumpkin1", variant = "Patch", u = 8, v = -11 },
	{ name = "ShowPumpkin2", variant = "SugarPie", u = 8, v = 11 },
	{ name = "ShowPumpkin3", variant = "Atlantic", u = 24, v = -11 },
}
local P1 = PATCHES[1]
local pumpkinTemplates = {}
for _, sp in ipairs(SHOW) do
	local m = VoxelBuilder.decode(MODEL_Pumpkin)
	local merged = {}
	for _, p in ipairs(m.parts) do
		for _, b in ipairs(p.boxes) do
			table.insert(merged, b)
		end
	end
	m.parts = { { name = sp.name, size = { 14, 14, 14 }, offset = { 0, 0, 0 }, boxes = merged } }
	local variant = m.variants[sp.variant]
	m.palette.B = variant.B
	m.palette.b = variant.b
	m.palette.F = variant.B -- the carved face keeps the body colour
	m.materials = nil
	m.variants = nil
	local built = VoxelBuilder.build(m, { parent = scratch, pivot = CFrame.new(W(P1, sp.u, sp.v, 1)), mode = "union" })
	local union = built:FindFirstChild(sp.name)
	assert(union and union:IsA("UnionOperation"), sp.name .. " did not build as one union")
	union.Parent = scratch
	built:Destroy()
	pumpkinTemplates[sp.name] = { part = union, base = W(P1, sp.u, sp.v, 1) }
end

local protoScarecrow = decor.Scarecrow
local protoHay = decor.HayBaleStack_01

local function inert(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = true
	CS:RemoveTag(p, "SeasonalDecor")
end

for _, P in ipairs(PATCHES) do
	local patch = patches["Patch" .. P.idx]
	local old = patch:FindFirstChild("FreeDecor")
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "FreeDecor"

	for _, sp in ipairs(SHOW) do
		local t = pumpkinTemplates[sp.name]
		local c = t.part:Clone()
		c.Position = t.part.Position + (W(P, sp.u, sp.v, 1) - t.base)
		inert(c)
		c.Parent = model
	end

	local sc = protoScarecrow:Clone()
	local scPos = W(P, 24, 11, protoScarecrow.Position.Y) -- stands on Slot4's soil centre; the hub scarecrow's centre is 3 above its base (base y 1)
	sc.CFrame = CFrame.new(scPos) * CFrame.Angles(0, P.s == 1 and math.pi or 0, 0) -- the prototype faces +X; east patches face -X toward their gate
	sc.Name = "Scarecrow"
	inert(sc)
	sc.Parent = model

	local hay = protoHay:Clone()
	hay.CFrame = CFrame.new(W(P, 2.6, -13.75, protoHay.Position.Y)) * CFrame.Angles(0, math.pi / 2, 0)
	hay.Name = "HayBale"
	inert(hay)
	hay.Parent = model

	model:SetAttribute("PatchIndex", P.idx)
	CS:AddTag(model, "FreePatchDecor")
	model.Parent = patch
end

for _, t in pairs(pumpkinTemplates) do
	t.part:Destroy()
end
if #scratch:GetChildren() == 0 then
	scratch:Destroy()
else
	out[#out + 1] = "scratch still holds " .. #scratch:GetChildren()
end

-- report + overlap proofs (precise): nothing of the decor inside the aisle, the gate arch, the fence or a prompt anchor, and the five parts never overlap each other
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
for _, P in ipairs(PATCHES) do
	local patch = patches["Patch" .. P.idx]
	local model = patch.FreeDecor
	local n, solid, query = 0, 0, 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			solid += (d.CanCollide or d.CanTouch) and 1 or 0
			query += d.CanQuery and 1 or 0
		end
	end
	local hits = {}
	for _, d in ipairs(model:GetChildren()) do
		op.FilterDescendantsInstances = { model, patch.Slot1.Soil, patch.Slot2.Soil, patch.Slot3.Soil, patch.Slot4.Soil, patch.Slot5.Soil, map.Ground }
		for _, other in ipairs(workspace:GetPartsInPart(d, op)) do
			hits[d.Name .. " x " .. other:GetFullName():gsub("Workspace.Map.", "")] = true
		end
	end
	for i, a in ipairs(model:GetChildren()) do
		for j = i + 1, #model:GetChildren() do
			local b = model:GetChildren()[j]
			op.FilterDescendantsInstances = { workspace.Map.Ground }
			for _, other in ipairs(workspace:GetPartsInPart(a, op)) do
				if other == b then
					hits[a.Name .. " x " .. b.Name] = true
				end
			end
		end
	end
	local hl = {}
	for k in pairs(hits) do
		table.insert(hl, k)
	end
	out[#out + 1] = string.format("Patch%d FreeDecor: parts=%d (solid/touch %d, query %d) tag=%s PatchIndex=%s overlaps: %s", P.idx, n, solid, query, tostring(CS:HasTag(model, "FreePatchDecor")), tostring(model:GetAttribute("PatchIndex")), #hl == 0 and "none" or table.concat(hl, "; "))
	if P.idx == 1 or P.idx == 4 then
		for _, d in ipairs(model:GetChildren()) do
			out[#out + 1] = string.format("    %s %s pos=%s size=%s", d.Name, d.ClassName, f(d.Position), f(d.Size))
		end
	end
end
local seasonal = 0
for _, i in ipairs(CS:GetTagged("SeasonalDecor")) do
	seasonal += 1
end
out[#out + 1] = "SeasonalDecor tagged: " .. seasonal .. " (must stay 75); FreePatchDecor tagged: " .. #CS:GetTagged("FreePatchDecor")
return table.concat(out, "\n")
