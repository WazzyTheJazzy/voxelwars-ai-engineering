assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 5 (TEMPORARY: Workspace.C5_W6_View at (-1200, 80, -1200), destroyed by chunk 7): a lit stage for LOOKING at the heads.
-- Three rigs facing +Z (the camera side), each frozen on its held still pose (the real Animator, published ids, TimePosition 0.2, StepAnimations(0)):
--   x -12  FanRig_D stand-in (the KNOX of cycle 4, scale 1.35, rest pose; its visor with today's constants 0.75 / 1.1) as the control
--   x   0  Rigs.Hoopla on Hoopla_Talk at 0.2 s
--   x  12  Rigs.Knox   on Knox_Talk   at 0.2 s
-- Each rig gets a RULER on both sides of its head: thin bars in the plane of the face, 0.25 stud apart, alternating colours from the mesh top downward (the 4th, 8th... bar is
-- white: 1 stud). The caller reads which band the eyes fall in. MODE "visor" adds the real LoopVisor (ClientState.buildVisor's constants, plus the DROP / WIDTH / FRONT given).
-- Returns the camera_position / look_at_position for screen_capture (the camera looks along -Z from +Z; screen-right is +X).
-- RUN LOG: MODE "ruler" (captures at FOV 20, camera 9 studs in front of each head: Hoopla [-1200, 85.1, -1191] -> [-1200, 85.1, -1199.4], Knox [-1188, 85.5, -1191] -> [-1188, 85.5, -1199.4]);
-- then MODE "visor" in three inline variants of this file's buildVisor: (a) drop 1.24 / 0.78, widths 1.1 / 1.0, no front offset (the shipped code path: HIDDEN inside the head); (b) camera-space
-- StudsOffset z +0.8 (Hoopla still notched by the nose, Knox notched), -0.8 (wrong sign, not captured); (c) z 1.0 on Hoopla and 1.2 on Knox: clean. The control rig (FanRig_D 1.35 with 0.75 / 1.1) was
-- captured with today's code: two cyan blobs at the cheeks, below the eyes. The stage is destroyed by chunk 11.
local RS = game:GetService("ReplicatedStorage")
local MODE = "ruler" -- "ruler" or "visor"
local CANDIDATES = { -- visor drop / width / front offset (camera-space StudsOffset z) per rig
	Control = { drop = 0.75, width = 1.1, front = 0 },
	Hoopla = { drop = 0.95, width = 1.0, front = 0 },
	Knox = { drop = 0.5, width = 1.0, front = 0 },
}
local STAGE = Vector3.new(-1200, 80, -1200)
local ANIM = { Hoopla_Talk = 121400055266415, Knox_Talk = 87832088869712 }

local old = workspace:FindFirstChild("C5_W6_View")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "C5_W6_View"
folder.Parent = workspace
local function slab(name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = material or Enum.Material.Neon
	part.Color = color
	part.CFrame = cframe
	part.Parent = folder
	return part
end
slab("Backdrop", Vector3.new(90, 40, 0.5), CFrame.new(STAGE + Vector3.new(0, 8, -9)), Color3.fromRGB(110, 118, 150))
slab("Floor", Vector3.new(90, 0.2, 40), CFrame.new(STAGE + Vector3.new(0, -0.1, 4)), Color3.fromRGB(110, 118, 150))
for i, offset in { Vector3.new(-14, 7, 10), Vector3.new(0, 7, 10), Vector3.new(14, 7, 10) } do
	local part = Instance.new("Part")
	part.Name = "ViewLight" .. i
	part.Size = Vector3.new(0.5, 0.5, 0.5)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = CFrame.new(STAGE + offset)
	part.Parent = folder
	local light = Instance.new("PointLight")
	light.Brightness = 6
	light.Range = 60
	light.Parent = part
end

local function pose(rig: Model, clip: string?, time: number)
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then d.Transform = CFrame.identity end
	end
	if clip then
		local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://" .. ANIM[clip]
		local track = animator:LoadAnimation(animation)
		track.Looped = false
		track:Play(0)
		track:AdjustSpeed(0)
		local waited = 0
		while track.Length <= 0 and waited < 10 do waited += task.wait() end
		track.TimePosition = time
		animator:StepAnimations(0)
	end
end

local function ruler(rigName: string, centre: Vector3, top: number, faceZ: number)
	for _, side in { -1, 1 } do
		for band = 0, 15 do
			local white = (band + 1) % 4 == 0
			local colour = if white then Color3.fromRGB(255, 255, 255) elseif band % 2 == 0 then Color3.fromRGB(255, 60, 60) else Color3.fromRGB(40, 90, 255)
			slab(string.format("Ruler_%s_%d_%02d", rigName, side, band), Vector3.new(0.5, 0.25, 0.1), CFrame.new(centre.X + side * 1.5, top - 0.125 - band * 0.25, faceZ), colour)
		end
	end
end

local function buildVisor(adornee: BasePart, topAbove: number, scale: number, drop: number, width: number, front: number): BillboardGui
	local visor = Instance.new("BillboardGui")
	visor.Name = "LoopVisor"
	visor.Adornee = adornee
	visor.Size = UDim2.fromScale(width * scale, 0.25 * scale)
	visor.StudsOffsetWorldSpace = Vector3.new(0, topAbove - drop * scale, 0)
	if front ~= 0 then visor.StudsOffset = Vector3.new(0, 0, front) end
	visor.LightInfluence = 0
	visor.AlwaysOnTop = false
	visor.ResetOnSpawn = false
	local band = Instance.new("Frame")
	band.Name = "Band"
	band.Size = UDim2.fromScale(1, 1)
	band.BackgroundColor3 = Color3.fromRGB(46, 242, 255)
	band.BackgroundTransparency = 0.15
	band.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = band
	band.Parent = visor
	return visor
end

local lines = {}
local rigs = {
	{ key = "Control", folder = "Crowd", name = "FanRig_D", scale = 1.35, x = -12, clip = nil },
	{ key = "Hoopla", folder = "Rigs", name = "Hoopla", scale = 1, x = 0, clip = "Hoopla_Talk" },
	{ key = "Knox", folder = "Rigs", name = "Knox", scale = 1, x = 12, clip = "Knox_Talk" },
}
for _, row in rigs do
	local template = RS.Assets[row.folder][row.name]
	local rig = template:Clone()
	rig.Name = "View_" .. row.key
	rig.Parent = folder
	if row.scale ~= 1 then rig:ScaleTo(rig:GetScale() * row.scale) end
	-- like StoryCast with facing 180, yaw 0: the pivot rotated to face +Z
	rig:PivotTo(CFrame.new(STAGE + Vector3.new(row.x, 0, 0)) * CFrame.Angles(0, math.rad(180), 0))
	pose(rig, row.clip, 0.2)
	local body = rig:FindFirstChild("Body") :: MeshPart
	local box, size = rig:GetBoundingBox()
	local top = box.Position.Y + size.Y / 2
	local head = (rig:FindFirstChild("Head", true) :: Bone).TransformedWorldCFrame.Position
	local front = (rig:FindFirstChild("headfront", true) :: Bone).TransformedWorldCFrame.Position
	lines[#lines + 1] = string.format("%s: top y %.3f (stage-relative %.3f), Body.Position %s, Head bone %s, headfront bone %s (stage-relative)", row.key, top, top - STAGE.Y, tostring(body.Position - STAGE), tostring(head - STAGE), tostring(front - STAGE))
	if MODE == "ruler" then
		ruler(row.key, STAGE + Vector3.new(row.x, 0, 0), top, STAGE.Z + front.Z - STAGE.Z)
	else
		local c = CANDIDATES[row.key]
		local visor = buildVisor(body, top - body.Position.Y, if row.key == "Control" then row.scale else 1, c.drop, c.width, c.front)
		visor.Parent = rig
	end
end
return table.concat(lines, "\n")
