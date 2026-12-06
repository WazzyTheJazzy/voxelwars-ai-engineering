-- v2-06-people.luau  (world-builder, giant-pumpkin v2 drop 1, part B)  -- idempotent (each NPC is destroyed and rebuilt by name)
-- Workspace.Map.Hub.People: Host, Keeper, Fairgoer1..4 -- R15 rigs from Players:CreateHumanoidModelFromDescription (body colours only, no catalog assets) with the engine's default face
-- (rbxasset://textures/face.png), voxel accessories built with VoxelBuilder union mode (one union Handle each, welded by Humanoid:AddAccessory), tag FairNpc, attributes Role and Home.
-- Per architecture A7/C3: HumanoidRootPart anchored (limbs stay unanchored so a client Animator can move them); Humanoid EvaluateStateMachine false, HealthDisplayType AlwaysOff,
-- BreakJointsOnDeath false; an Animator; the rig's own Animate LocalScript is stripped (FairLife plays the idle animations on the client).
-- Homes (floor y in studs, facing; see v2-06b for the walk-lane clearance numbers): Host deck beside the platform's plaza-side corner away from the board (-8, 3, 13.4) facing the plaza (-Z); Keeper behind the counter
-- (0, 1, -17.5) facing +Z; Fairgoer1 in front of the stage west of the steps (-12.5, 1, 6.0); Fairgoer2 east of the spawn, south of the east lane (12.5, 1, -4.5) (nothing in front of the stage east of the steps is clear of the
-- spawn lanes); Fairgoer3 in front of the Records Board (17.5, 1, -5.0) facing +X; Fairgoer4 near the scarecrow (-16.5, 1, -5.5). Every NPC part is CanCollide false (static ambient people never body-block a lane; CanQuery stays true).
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

local MODEL_BoaterHat = [==[{"format":"t-interactive-voxel/1","name":"BoaterHat","voxelSize":0.5,"origin":[-1.5,0,-1.5],"palette":{"R":"#c8473a","H":"#e2c25a"},"parts":[{"name":"BoaterHat","size":[6,2,6],"offset":[0,0,0],"boxes":[["H",1,0,0,4,1,6],["H",0,0,1,1,1,4],["H",5,0,1,1,1,4],["R",1,1,1,4,1,1],["R",1,1,2,1,1,3],["H",2,1,2,2,1,2],["R",4,1,2,1,1,3],["R",2,1,4,2,1,1]]}]}]==]
local MODEL_BowTie = [==[{"format":"t-interactive-voxel/1","name":"BowTie","voxelSize":0.5,"origin":[-1.25,-0.75,-0.5],"palette":{"C":"#f3e3c3","B":"#c9a13b"},"parts":[{"name":"BowTie","size":[5,3,1],"offset":[0,0,0],"boxes":[["C",0,0,0,1,3,1],["C",4,0,0,1,3,1],["C",1,1,0,1,1,1],["B",2,1,0,1,1,1],["C",3,1,0,1,1,1]]}]}]==]
local MODEL_StrawHat = [==[{"format":"t-interactive-voxel/1","name":"StrawHat","voxelSize":0.5,"origin":[-1.75,0,-1.75],"palette":{"W":"#8a5a35","H":"#e2c25a"},"parts":[{"name":"StrawHat","size":[7,3,7],"offset":[0,0,0],"boxes":[["H",2,0,0,3,1,7],["H",1,0,1,1,1,5],["H",5,0,1,1,1,5],["H",0,0,2,1,1,3],["H",6,0,2,1,1,3],["W",2,1,2,3,1,3],["H",2,2,2,3,1,3]]}]}]==]
local MODEL_Apron = [==[{"format":"t-interactive-voxel/1","name":"Apron","voxelSize":0.5,"origin":[-1,-2.5,-0.5],"palette":{"G":"#5c9a3c","g":"#6ead4f","l":"#4a8728"},"parts":[{"name":"Apron","size":[4,5,1],"offset":[0,0,0],"boxes":[["l",0,0,0,4,1,1],["G",0,1,0,1,2,1],["g",1,1,0,2,1,1],["G",3,1,0,1,2,1],["G",1,2,0,2,3,1]]}]}]==]
local MODEL_KnitHat = [==[{"format":"t-interactive-voxel/1","name":"KnitHat","voxelSize":0.5,"origin":[-1,0,-1],"palette":{"C":"#f3e3c3","U":"#c8653a"},"parts":[{"name":"KnitHat","size":[4,4,4],"offset":[0,0,0],"boxes":[["C",0,0,0,4,1,4],["U",0,1,0,4,1,4],["U",1,2,0,2,1,4],["U",0,2,1,1,1,2],["U",3,2,1,1,1,2],["C",1,3,1,2,1,2]]}]}]==]
local MODEL_FlatCap = [==[{"format":"t-interactive-voxel/1","name":"FlatCap","voxelSize":0.5,"origin":[-1.25,0,-1.5],"palette":{"D":"#6e4527","V":"#6f8f3a"},"parts":[{"name":"FlatCap","size":[5,2,6],"offset":[0,0,0],"boxes":[["D",1,0,0,3,1,1],["V",1,0,1,3,2,5],["V",0,0,2,1,2,3],["V",4,0,2,1,2,3],["V",0,1,1,1,1,1],["V",4,1,1,1,1,1],["V",0,1,5,1,1,1],["V",4,1,5,1,1,1]]}]}]==]
local MODEL_Beret = [==[{"format":"t-interactive-voxel/1","name":"Beret","voxelSize":0.5,"origin":[-1.25,0,-1.25],"palette":{"D":"#6e4527","s":"#9e1c15"},"parts":[{"name":"Beret","size":[5,4,5],"offset":[0,0,0],"boxes":[["D",1,0,1,3,1,3],["s",1,1,0,3,1,5],["s",0,1,1,1,1,3],["s",4,1,1,1,1,3],["s",1,2,1,3,1,3],["D",2,3,2,1,1,1]]}]}]==]
local MODEL_Scarf = [==[{"format":"t-interactive-voxel/1","name":"Scarf","voxelSize":0.5,"origin":[-1.5,-2,-1],"palette":{"C":"#f3e3c3","R":"#c8473a"},"parts":[{"name":"Scarf","size":[6,6,4],"offset":[0,0,0],"boxes":[["R",1,0,0,2,1,1],["C",1,1,0,2,1,1],["R",1,2,0,2,3,1],["R",0,4,0,1,1,4],["R",3,4,0,3,1,1],["R",5,4,1,1,1,3],["R",1,4,3,4,1,1],["C",0,5,0,6,1,1],["C",0,5,1,1,1,3],["C",5,5,1,1,1,3],["C",1,5,3,4,1,1]]}]}]==]

local out = {}
local Players = game:GetService("Players")
local hub = workspace.Map.Hub
local people = hub:FindFirstChild("People") or Instance.new("Folder")
people.Name = "People"
people.Parent = hub

local scratch = workspace:FindFirstChild("V2Build_Temp") or Instance.new("Folder")
scratch.Name = "V2Build_Temp"
scratch.Parent = workspace

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local BUILD_PIVOT = CFrame.new(0, 300, 0)
-- Accessory specs: json, the named part, the body part and attachment it welds to, the pivot's pose in that body part's space (the pivot is the model origin: hat = centre of the underside,
-- sunk into the head by `sink`; apron = top centre of the back plane; bow = centre of the back plane; scarf = centre of the ring underside), and the AccessoryType.
local ACC = {
	BoaterHat = { json = MODEL_BoaterHat, part = "BoaterHat", body = "Head", attach = "HatAttachment", pose = CFrame.new(0, 0.59 - 0.3, 0), type = Enum.AccessoryType.Hat },
	BowTie = { json = MODEL_BowTie, part = "BowTie", body = "UpperTorso", attach = "BodyFrontAttachment", pose = CFrame.new(0, 0.72, -0.52), type = Enum.AccessoryType.Neck },
	StrawHat = { json = MODEL_StrawHat, part = "StrawHat", body = "Head", attach = "HatAttachment", pose = CFrame.new(0, 0.59 - 0.3, 0), type = Enum.AccessoryType.Hat },
	Apron = { json = MODEL_Apron, part = "Apron", body = "UpperTorso", attach = "BodyFrontAttachment", pose = CFrame.new(0, 0.55, -0.52), type = Enum.AccessoryType.Front },
	KnitHat = { json = MODEL_KnitHat, part = "KnitHat", body = "Head", attach = "HatAttachment", pose = CFrame.new(0, 0.59 - 0.35, 0), type = Enum.AccessoryType.Hat },
	FlatCap = { json = MODEL_FlatCap, part = "FlatCap", body = "Head", attach = "HatAttachment", pose = CFrame.new(0, 0.59 - 0.3, 0), type = Enum.AccessoryType.Hat },
	Beret = { json = MODEL_Beret, part = "Beret", body = "Head", attach = "HatAttachment", pose = CFrame.new(0, 0.59 - 0.3, 0), type = Enum.AccessoryType.Hat },
	Scarf = { json = MODEL_Scarf, part = "Scarf", body = "UpperTorso", attach = "NeckAttachment", pose = CFrame.new(0, 0.25, 0), type = Enum.AccessoryType.Neck },
}

local function addAccessory(rig, hum, name)
	local spec = ACC[name]
	local built = VoxelBuilder.build(VoxelBuilder.decode(spec.json), { parent = scratch, pivot = BUILD_PIVOT, mode = "union" })
	local handle = built:FindFirstChild(spec.part)
	assert(handle and handle:IsA("BasePart"), name .. " did not build")
	local relH = BUILD_PIVOT:ToObjectSpace(handle.CFrame)
	local bodyAtt = rig[spec.body][spec.attach]
	local A = relH:Inverse() * (spec.pose:Inverse() * bodyAtt.CFrame)
	handle.Name = "Handle"
	handle.Anchored = false
	handle.CanCollide = false
	handle.CanTouch = false
	handle.Massless = true
	handle.CastShadow = true
	local att = Instance.new("Attachment")
	att.Name = spec.attach
	att.CFrame = A
	att.Parent = handle
	local acc = Instance.new("Accessory")
	acc.Name = name
	acc.AccessoryType = spec.type
	handle.Parent = acc
	hum:AddAccessory(acc)
	built:Destroy()
	return acc
end

local NPCS = {
	{ name = "Host", role = "Host", home = "Stage", pos = Vector3.new(-8, 3, 13.4), yaw = 0, display = "Hattie Marrow",
		skin = "#f2c6a0", torso = "#c8473a", arms = "#f3e3c3", legs = "#6e4527", acc = { "BoaterHat", "BowTie" } },
	{ name = "Keeper", role = "Keeper", home = "Stall", pos = Vector3.new(0, 1, -17.5), yaw = math.pi, display = "Pip Furrow",
		skin = "#c98f64", torso = "#f3e3c3", arms = "#f3e3c3", legs = "#6e4527", acc = { "StrawHat", "Apron" } },
	{ name = "Fairgoer1", role = "Fairgoer", home = "StageFront", pos = Vector3.new(-12.5, 1, 6.0), yaw = math.pi,
		skin = "#8d5b3a", torso = "#c8653a", arms = "#c8653a", legs = "#4f3a28", acc = { "KnitHat" } },
	{ name = "Fairgoer2", role = "Fairgoer", home = "StageFront", pos = Vector3.new(12.5, 1, -4.5), yaw = math.pi,
		skin = "#f0c9a8", torso = "#6f8f3a", arms = "#6f8f3a", legs = "#6e4527", acc = { "FlatCap" } },
	{ name = "Fairgoer3", role = "Fairgoer", home = "Board", pos = Vector3.new(17.5, 1, -5.0), yaw = -math.pi / 2,
		skin = "#b57a50", torso = "#d9b84a", arms = "#d9b84a", legs = "#4f3a28", acc = { "Beret" } },
	{ name = "Fairgoer4", role = "Fairgoer", home = "Square", pos = Vector3.new(-16.5, 1, -5.5), yaw = 2.57,
		skin = "#e2b08a", torso = "#7f98a8", arms = "#7f98a8", legs = "#6e4527", acc = { "Scarf" } },
}

local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end

for _, spec in ipairs(NPCS) do
	local ok, err = pcall(function()
		local old = people:FindFirstChild(spec.name)
		if old then
			old:Destroy()
		end
		local desc = Instance.new("HumanoidDescription")
		desc.HeadColor = hex(spec.skin)
		desc.TorsoColor = hex(spec.torso)
		desc.LeftArmColor = hex(spec.arms)
		desc.RightArmColor = hex(spec.arms)
		desc.LeftLegColor = hex(spec.legs)
		desc.RightLegColor = hex(spec.legs)
		local rig = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
		rig.Name = spec.name
		rig.Parent = scratch
		desc:Destroy()
		local stripped = 0
		for _, d in ipairs(rig:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
				stripped += 1
			end
		end
		local hum = rig:FindFirstChildOfClass("Humanoid")
		local hrp = rig.HumanoidRootPart
		-- the engine's default friendly face
		local head = rig.Head
		if not head:FindFirstChild("face") then
			local face = Instance.new("Decal")
			face.Name = "face"
			face.Texture = "rbxasset://textures/face.png"
			face.Face = Enum.NormalId.Front
			face.Parent = head
		end
		pcall(function()
			hum.EvaluateStateMachine = false
		end)
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.BreakJointsOnDeath = false
		if spec.display then
			hum.DisplayName = spec.display
			hum.NameDisplayDistance = 40
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		else
			hum.DisplayName = ""
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		if not hum:FindFirstChildOfClass("Animator") then
			Instance.new("Animator").Parent = hum
		end
		rig.PrimaryPart = hrp
		for _, accName in ipairs(spec.acc) do
			addAccessory(rig, hum, accName)
		end
		hrp.Anchored = true
		local rootY = spec.pos.Y + hum.HipHeight + hrp.Size.Y / 2
		rig:PivotTo(CFrame.new(spec.pos.X, rootY, spec.pos.Z) * CFrame.Angles(0, spec.yaw, 0))
		for _, d in ipairs(rig:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
			end
		end
		rig:SetAttribute("Role", spec.role)
		rig:SetAttribute("Home", spec.home)
		game:GetService("CollectionService"):AddTag(rig, "FairNpc")
		rig.Parent = people
		out[#out + 1] = string.format("%s: Role=%s Home=%s root=%s yaw=%.2f scripts stripped=%d accessories=%s", spec.name, spec.role, spec.home, f(hrp.Position), spec.yaw, stripped, table.concat(spec.acc, "+"))
	end)
	if not ok then
		out[#out + 1] = spec.name .. " FAILED: " .. tostring(err)
	end
end

if #scratch:GetChildren() == 0 then
	scratch:Destroy()
else
	out[#out + 1] = "scratch still holds: " .. #scratch:GetChildren() .. " children"
end

-- verification of what was built
for _, rig in ipairs(people:GetChildren()) do
	local n, unanch, welds = 0, 0, 0
	local accNote = {}
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			if not d.Anchored then
				unanch += 1
			end
		end
		if d.Name == "AccessoryWeld" then
			welds += 1
		end
		if d:IsA("Accessory") then
			local h = d:FindFirstChild("Handle")
			local head = rig.Head
			table.insert(accNote, d.Name .. "@" .. (h and f(rig.PrimaryPart.CFrame:PointToObjectSpace(h.Position)) or "?"))
		end
	end
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local color = rig.UpperTorso.Color:ToHex()
	out[#out + 1] = string.format("  %s: BaseParts=%d unanchored=%d (rest is the animated body) HRP anchored=%s AccessoryWeld=%d evaluateStateMachine=%s healthDisplay=%s torso=%s head=%s tag=%s animator=%s face=%s | acc %s", rig.Name, n, unanch, tostring(rig.HumanoidRootPart.Anchored), welds, tostring(hum.EvaluateStateMachine), hum.HealthDisplayType.Name, color, rig.Head.Color:ToHex(), tostring(game:GetService("CollectionService"):HasTag(rig, "FairNpc")), tostring(hum:FindFirstChildOfClass("Animator") ~= nil), tostring(rig.Head:FindFirstChild("face") ~= nil), table.concat(accNote, " "))
end
return table.concat(out, "\n")
