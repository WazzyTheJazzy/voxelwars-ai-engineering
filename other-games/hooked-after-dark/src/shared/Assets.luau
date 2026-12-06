--[[
	Assets — loads the Blender asset pack by name, with primitive fallbacks.

	How the pack gets here: import assets/HookedAssets.glb with Studio's 3D Importer, rename the
	imported Model to "Assets" and move it into ReplicatedStorage. Every asset is a MeshPart (or a
	Model) named exactly as in design/asset_spec.md. Missing assets → a primitive stand-in, so the
	game always runs (and the headless tests run without meshes).

	Conventions (from the spec): asset front = -Z, up = +Y, origin at the bounding-box center.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config)
local FishData = require(script.Parent.FishData)

local Assets = {}

local function folder(): Instance?
	return ReplicatedStorage:FindFirstChild("Assets")
end

function Assets.find(name: string): Instance?
	local f = folder()
	return f and f:FindFirstChild(name, true)
end

function Assets.has(name: string): boolean
	return Assets.find(name) ~= nil
end

local function prepare(part: BasePart, anchored: boolean, collide: boolean)
	part.Anchored = anchored
	part.CanCollide = collide
	part.CanQuery = collide
	part.CanTouch = collide
	part.CastShadow = true
end

--[[ Clone an asset as a Model with PrimaryPart, scaled so its largest dimension (or the axis you
	pass) matches `targetSize`, positioned at `cframe`. Returns nil if the asset isn't in the pack.
	opts: { axis = "X"|"Y"|"Z"|"max", size = number, anchored = bool, collide = bool }
]]
function Assets.spawn(name: string, cframe: CFrame, options: { [string]: any }?): Model?
	local source = Assets.find(name)
	if not source then
		return nil
	end
	local opts: { [string]: any } = options or {}
	-- global orientation fix for the imported pack (see Config.ASSET_YAW_DEGREES)
	local yaw = CFrame.Angles(0, math.rad(Config.ASSET_YAW_DEGREES), 0)
	local requested = cframe
	cframe = cframe * yaw
	local anchored = opts.anchored ~= false
	local collide = opts.collide == true
	local model = Instance.new("Model")
	model.Name = name
	if source:IsA("BasePart") then
		local part = source:Clone() :: BasePart
		part.Name = "Mesh"
		prepare(part, anchored, collide)
		local base = part.Size
		local scale = 1
		if opts.size then
			local axis = opts.axis or "max"
			local ref = if axis == "X" then base.X elseif axis == "Y" then base.Y elseif axis == "Z" then base.Z else math.max(base.X, base.Y, base.Z)
			scale = opts.size / math.max(ref, 1e-3)
		end
		part.Size = base * scale
		part.CFrame = cframe
		-- keep the yaw fix through later PivotTo calls: the pivot is the CFrame you asked for, and
		-- the mesh sits at pivot * yaw (Roblox: GetPivot = CFrame * PivotOffset)
		part.PivotOffset = yaw:Inverse()
		part.Parent = model
		model.PrimaryPart = part
	elseif source:IsA("Model") then
		local copy = source:Clone() :: Model
		for _, d in copy:GetDescendants() do
			if d:IsA("BasePart") then
				prepare(d, anchored, collide)
			end
		end
		if opts.size then
			local _, size = copy:GetBoundingBox()
			local axis = opts.axis or "max"
			local ref = if axis == "X" then size.X elseif axis == "Y" then size.Y elseif axis == "Z" then size.Z else math.max(size.X, size.Y, size.Z)
			copy:ScaleTo(opts.size / math.max(ref, 1e-3))
		end
		-- one clear root part (the biggest), with the pivot at the CFrame you asked for (yaw kept)
		if not copy.PrimaryPart then
			local best: BasePart? = nil
			for _, d in copy:GetDescendants() do
				if d:IsA("BasePart") and (not best or d.Size.Magnitude > best.Size.Magnitude) then
					best = d
				end
			end
			copy.PrimaryPart = best
		end
		copy:PivotTo(cframe)
		local root = copy.PrimaryPart
		if root then
			root.PivotOffset = root.CFrame:Inverse() * requested
		end
		copy.Name = name
		return copy
	else
		return nil
	end
	return model
end

---------------------------------------------------------------------------
-- Fish models
---------------------------------------------------------------------------
local function fallbackFish(fishId: string, length: number): Model
	local fish = FishData.byId[fishId]
	local model = Instance.new("Model")
	model.Name = FishData.assetName(fishId)
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(length * 0.42, length * 0.5, length * 0.8)
	body.Color = fish and fish.color or Color3.new(1, 1, 1)
	body.Material = Enum.Material.SmoothPlastic
	prepare(body, true, false)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = body
	body.Parent = model
	model.PrimaryPart = body

	local function attach(part: BasePart, offset: CFrame)
		prepare(part, true, false)
		part.CFrame = body.CFrame * offset
		part.Parent = model
	end
	-- tail (behind = +Z)
	local tail = Instance.new("WedgePart")
	tail.Name = "Tail"
	tail.Size = Vector3.new(length * 0.06, length * 0.42, length * 0.28)
	tail.Color = fish and fish.accent or Color3.new(1, 1, 1)
	attach(tail, CFrame.new(0, 0, length * 0.48))
	-- dorsal fin
	local fin = Instance.new("WedgePart")
	fin.Name = "Fin"
	fin.Size = Vector3.new(length * 0.05, length * 0.2, length * 0.3)
	fin.Color = fish and fish.accent or Color3.new(1, 1, 1)
	attach(fin, CFrame.new(0, length * 0.3, length * 0.05))
	-- big cartoon eyes (front = -Z)
	for _, side in { -1, 1 } do
		local eye = Instance.new("Part")
		eye.Name = "Eye"
		eye.Shape = Enum.PartType.Ball
		eye.Size = Vector3.one * length * 0.16
		eye.Color = Color3.new(1, 1, 1)
		attach(eye, CFrame.new(side * length * 0.17, length * 0.08, -length * 0.26))
		local pupil = Instance.new("Part")
		pupil.Name = "Pupil"
		pupil.Shape = Enum.PartType.Ball
		pupil.Size = Vector3.one * length * 0.08
		pupil.Color = Color3.new(0, 0, 0)
		attach(pupil, CFrame.new(side * length * 0.21, length * 0.08, -length * 0.3))
	end
	return model
end

--[[ A display model for a fish, `length` studs long, head toward -Z of `cframe`.
	Mutations add their look: Gold/Diamond/Glowing tint + light, Rainbow gets a Highlight tagged
	"Rainbow" that the client animates through the rainbow. ]]
function Assets.fish(fishId: string, length: number, cframe: CFrame, mutation: string?): Model
	local model = Assets.spawn(FishData.assetName(fishId), cframe, { size = length, axis = "Z" })
	local mouthZ = length * 0.47 -- the mesh's nose sits at the front of its bounding box
	if not model then
		model = fallbackFish(fishId, length)
		mouthZ = length * 0.4 -- front of the stand-in's body
	end
	-- one clear root: the PrimaryPart (mesh / body), pivot at its centre, mouth = -Z, dorsal = +Y.
	-- The "Mouth" attachment is where the hook and line connect (see shared/FishPose).
	local primary = model.PrimaryPart
	if primary then
		local mouth = Instance.new("Attachment")
		mouth.Name = "Mouth"
		mouth.CFrame = primary.PivotOffset * CFrame.new(0, 0, -mouthZ)
		mouth.Parent = primary
	end
	model:PivotTo(cframe)
	model.Name = FishData.assetName(fishId)
	model:SetAttribute("FishId", fishId)
	if mutation then
		model:SetAttribute("Mutation", mutation)
		local m = nil
		for _, mm in Config.Mutations do
			if mm.id == mutation then
				m = mm
			end
		end
		local hl = Instance.new("Highlight")
		hl.Name = "MutationGlow"
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.FillTransparency = 0.55
		hl.OutlineTransparency = 0
		hl.FillColor = if m then m.color else Color3.new(1, 1, 1)
		hl.OutlineColor = if m then m.color else Color3.new(1, 1, 1)
		hl.Parent = model
		if m and m.rainbow then
			hl:AddTag("Rainbow")
		end
		local sparkle = Instance.new("ParticleEmitter")
		sparkle.Name = "Sparkle"
		sparkle.Rate = if mutation == "Rainbow" then 12 else 5
		sparkle.Lifetime = NumberRange.new(0.6, 1.2)
		sparkle.Speed = NumberRange.new(0.5, 1.5)
		sparkle.Size = NumberSequence.new(0.35, 0)
		sparkle.LightEmission = 1
		sparkle.Color = if mutation == "Rainbow"
			then ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 60)),
				ColorSequenceKeypoint.new(0.66, Color3.fromRGB(60, 200, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 80, 255)),
			})
			else ColorSequence.new(if m then m.color else Color3.new(1, 1, 1))
		if primary then
			sparkle.Parent = primary
			if mutation == "Glowing" or mutation == "Rainbow" then
				local light = Instance.new("PointLight")
				light.Range = 10
				light.Brightness = 2
				light.Color = if m then m.color else Color3.new(1, 1, 1)
				light.Parent = primary
				if mutation == "Rainbow" then
					light:AddTag("Rainbow")
				end
			end
		end
	end
	return model
end

-- Asset name for a rod tier.
function Assets.rodName(rodIndex: number): string
	local rod = Config.Rods[rodIndex] or Config.Rods[1]
	return rod.asset
end

return Assets
