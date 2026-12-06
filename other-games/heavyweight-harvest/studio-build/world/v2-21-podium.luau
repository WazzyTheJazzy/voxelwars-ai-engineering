-- v2-21-podium.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b, C1)  -- idempotent (Hub.Podium is destroyed and rebuilt; the one decor move is absolute)
-- Workspace.Map.Hub.Podium (Model, WorldPivot = the front centre of Step1 at floor level, world (19, 1, 18)), 16 parts, all Anchored:
--   Step1 / Step2 / Step3   multi-colour unions from PodiumSteps.json (1-stud grid), 6 x 4 / 3 / 2 x 5, tops at y 5 / 4 / 3, CanCollide true like the deck (CanQuery and CanTouch copied from StageDeck)
--   Plate1..3               5 x 1.5 x 0.2 cream plates on the steps' front faces (z 17.8..18, y 1.25..2.75), no SurfaceGui (the experience-designer adds PlateGui)
--   Beam                    multi-colour dark-wood union from PodiumBeam.json: posts behind the outer steps, crossbeam y 12..14 (underside 7 over Step1's top), bell gallows on top, z 23..24
--   TitleBoard              10 x 2 x 0.5 cream board on the beam's front (z 22.5..23, y 12..14), no SurfaceGui (TitleGui comes later)
--   Lantern1..5             1 x 1.5 x 1 single-colour parts (unlit paper #5b4a3a, SmoothPlastic) under the beam at x 26, 22.5, 19, 15.5, 12 (Lantern1 at the plaza-left end, lit first), y 10.5..12, z 23..24, NO PointLight
--   Bell                    brass union from PodiumBell.json, 1.5 x 2 x 1.5, hung from the gallows crossbar at the beam's centre, PivotOffset = its top centre (y 17)
--   PodiumMark / ViewMark   invisible marks: PodiumMark (12, 1.1, 15.5) 2 x 0.2 x 2 at the stage-side end, facing -Z; ViewMark (19, 1.1, 10) 3 x 0.2 x 3, 8 studs in front of the pivot
-- Everything but the three steps is inert (CanCollide, CanQuery, CanTouch false). One v1 decor move: Hub.Decor.HayBaleStack_01 (22, 22) -> (19, 26.4), the podium stands where it was.
-- Why x 10..28 (flush with the deck's east side) and not 13..31: see the report (the plaza is 15 studs wide between the deck and the path edge; an 18-stud row needs the deck's side or the fair path).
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
local MODEL_PodiumSteps = [==[{"format":"t-interactive-voxel/1","name":"PodiumSteps","voxelSize":1,"origin":[-9,0,0],"palette":{"W":"#8a5a35","D":"#6e4527","C":"#f3e3c3","w":"#9d6b46","c":"#dfcfb0","O":"#ef7d22","o":"#da6a00","T":"#2aa89c","t":"#00958a","K":"#e3699b","k":"#ce5689"},"parts":[{"name":"Step3","size":[6,2,5],"offset":[0,0,0],"boxes":[["k",0,0,0,1,1,1],["K",1,0,0,4,1,5],["k",5,0,0,1,1,1],["K",0,0,1,1,1,3],["K",5,0,1,1,1,3],["k",0,0,4,1,1,1],["k",5,0,4,1,1,1],["c",0,1,0,6,1,1],["c",0,1,1,1,1,4],["C",1,1,1,4,1,3],["c",5,1,1,1,1,4],["c",1,1,4,4,1,1]]},{"name":"Step1","size":[6,4,5],"offset":[6,0,0],"boxes":[["D",0,0,0,1,2,1],["W",1,0,0,4,1,5],["D",5,0,0,1,2,1],["W",0,0,1,1,1,3],["W",5,0,1,1,1,3],["D",0,0,4,1,2,1],["D",5,0,4,1,2,1],["w",1,1,0,4,1,5],["w",0,1,1,1,1,3],["w",5,1,1,1,1,3],["o",0,2,0,1,1,1],["O",1,2,0,4,1,5],["o",5,2,0,1,1,1],["O",0,2,1,1,1,3],["O",5,2,1,1,1,3],["o",0,2,4,1,1,1],["o",5,2,4,1,1,1],["c",0,3,0,6,1,1],["c",0,3,1,1,1,4],["C",1,3,1,4,1,3],["c",5,3,1,1,1,4],["c",1,3,4,4,1,1]]},{"name":"Step2","size":[6,3,5],"offset":[12,0,0],"boxes":[["D",0,0,0,1,1,1],["W",1,0,0,4,1,5],["D",5,0,0,1,1,1],["W",0,0,1,1,1,3],["W",5,0,1,1,1,3],["D",0,0,4,1,1,1],["D",5,0,4,1,1,1],["t",0,1,0,1,1,1],["T",1,1,0,4,1,5],["t",5,1,0,1,1,1],["T",0,1,1,1,1,3],["T",5,1,1,1,1,3],["t",0,1,4,1,1,1],["t",5,1,4,1,1,1],["c",0,2,0,6,1,1],["c",0,2,1,1,1,4],["C",1,2,1,4,1,3],["c",5,2,1,1,1,4],["c",1,2,4,4,1,1]]}]}]==]
local MODEL_PodiumBeam = [==[{"format":"t-interactive-voxel/1","name":"PodiumBeam","voxelSize":1,"origin":[-9,0,5],"palette":{"W":"#8a5a35","D":"#6e4527"},"parts":[{"name":"Beam","size":[18,17,1],"offset":[0,0,0],"boxes":[["D",0,0,0,1,12,1],["D",17,0,0,1,12,1],["D",1,10,0,1,2,1],["D",16,10,0,1,2,1],["D",2,11,0,14,1,1],["W",0,12,0,18,1,1],["D",6,13,0,1,3,1],["D",11,13,0,1,3,1],["W",6,16,0,6,1,1]]}]}]==]
local MODEL_PodiumBell = [==[{"format":"t-interactive-voxel/1","name":"PodiumBell","voxelSize":0.5,"origin":[-0.75,14,4.75],"palette":{"D":"#6e4527","B":"#c9a13b","b":"#b68e23","L":"#ddb450"},"parts":[{"name":"Bell","size":[3,4,3],"offset":[0,0,0],"boxes":[["b",0,0,0,3,1,1],["b",0,0,1,1,1,2],["D",1,0,1,1,1,1],["b",2,0,1,1,1,2],["b",1,0,2,1,1,1],["B",0,1,0,3,1,3],["B",1,2,0,1,1,3],["B",0,2,1,1,1,1],["B",2,2,1,1,1,1],["L",1,3,1,1,1,1]]}]}]==]

local out = {}
local map = workspace.Map
local hub = map.Hub
local deck = hub.WeighStage.StageDeck

local FLOOR = 1.0 -- the plaza floor's top
local XC, ZF = 19, 18 -- the podium's pivot: front centre of Step1 at floor level
local PIVOT = CFrame.new(XC, FLOOR, ZF)

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end
local function inert(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end
local function part(name, size, cframe, colorHex)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Material = Enum.Material.SmoothPlastic
	p.Color = hex(colorHex)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	inert(p)
	return p
end
local function mark(name, size, cframe)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Transparency = 1
	p.CastShadow = false
	inert(p)
	return p
end

local old = hub:FindFirstChild("Podium")
if old then
	old:Destroy()
end
local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local podium = Instance.new("Model")
podium.Name = "Podium"

local function buildInto(json, expect)
	local m = VoxelBuilder.decode(json)
	local built = VoxelBuilder.build(m, { parent = scratch, pivot = PIVOT, mode = "union" })
	local found = {}
	for _, c in ipairs(built:GetChildren()) do
		assert(c:IsA("UnionOperation"), m.name .. "." .. c.Name .. " did not fuse to one union (" .. c.ClassName .. ")")
		found[c.Name] = c
	end
	for _, n in ipairs(expect) do
		assert(found[n], m.name .. " lacks part " .. n)
	end
	return built, found
end

local ok, err = pcall(function()
	local stepsBuilt, steps = buildInto(MODEL_PodiumSteps, { "Step1", "Step2", "Step3" })
	local beamBuilt, beams = buildInto(MODEL_PodiumBeam, { "Beam" })
	local bellBuilt, bells = buildInto(MODEL_PodiumBell, { "Bell" })

	for _, name in ipairs({ "Step1", "Step2", "Step3" }) do
		local u = steps[name]
		u.Anchored = true
		u.CanCollide = true -- solid like the deck
		u.CanQuery = deck.CanQuery
		u.CanTouch = deck.CanTouch
		u.Parent = podium
	end
	local beam = beams.Beam
	inert(beam)
	beam.Parent = podium
	local bell = bells.Bell
	inert(bell)
	bell.Parent = podium
	bell.PivotOffset = CFrame.new(0, bell.Size.Y / 2, 0) -- the pivot is the top centre, where the client hangs and swings it
	stepsBuilt:Destroy()
	beamBuilt:Destroy()
	bellBuilt:Destroy()

	-- plates on the steps' front faces, uniform height (y 1.25..2.75), flush with the faces (z 17.8..18)
	for _, spec in ipairs({ { "Plate1", XC }, { "Plate2", XC + 6 }, { "Plate3", XC - 6 } }) do
		part(spec[1], Vector3.new(5, 1.5, 0.2), CFrame.new(spec[2], FLOOR + 1.0, ZF - 0.1), "#f3e3c3").Parent = podium
	end
	-- the title board on the beam's front
	part("TitleBoard", Vector3.new(10, 2, 0.5), CFrame.new(XC, FLOOR + 12, ZF + 4.75), "#f3e3c3").Parent = podium
	-- five lanterns under the beam, Lantern1 at the plaza-left end (+X), lit first; unlit paper colour, no light object
	local offsets = { 7, 3.5, 0, -3.5, -7 }
	for i, off in ipairs(offsets) do
		part("Lantern" .. i, Vector3.new(1, 1.5, 1), CFrame.new(XC + off, FLOOR + 10.25, ZF + 5.5), "#5b4a3a").Parent = podium
	end
	-- marks: the host's mark at the stage-side end, the trail target in front
	mark("PodiumMark", Vector3.new(2, 0.2, 2), CFrame.new(12, FLOOR + 0.1, 15.5)).Parent = podium
	mark("ViewMark", Vector3.new(3, 0.2, 3), CFrame.new(XC, FLOOR + 0.1, ZF - 8)).Parent = podium

	podium.WorldPivot = PIVOT
	podium.Parent = hub
end)
if not ok then
	scratch:ClearAllChildren()
	podium:Destroy()
	error(err)
end
scratch:Destroy()

-- the one v1 decor move: the NE hay stack stood where the podium is
local hay = hub.Decor.HayBaleStack_01
local from = hay.Position
hay.Position = Vector3.new(19, from.Y, 26.4)
out[#out + 1] = string.format("MOVED Hub.Decor.HayBaleStack_01 (%.2f, %.2f, %.2f) -> (%.2f, %.2f, %.2f), %.2f studs", from.X, from.Y, from.Z, hay.Position.X, hay.Position.Y, hay.Position.Z, (hay.Position - from).Magnitude)

local function f(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
local n = 0
for _, p in ipairs(podium:GetChildren()) do
	if p:IsA("BasePart") then
		n += 1
		out[#out + 1] = string.format("%s [%s] pos %s size %s col=%s q=%s t=%s anch=%s", p.Name, p.ClassName, f(p.Position), f(p.Size), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.Anchored))
	end
end
out[#out + 1] = "Podium parts: " .. n .. ", children " .. #podium:GetChildren() .. ", pivot " .. f(podium:GetPivot().Position)
out[#out + 1] = "Bell pivot " .. f(podium.Bell:GetPivot().Position) .. " size " .. f(podium.Bell.Size)
return table.concat(out, "\n")
