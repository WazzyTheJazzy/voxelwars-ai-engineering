assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 10 (TEMPORARY Workspace.C5_W6_Capture, destroyed by chunk 11): the three C1 actors at their PROPOSED marks for a StoryWide capture.
-- Hoopla: Rival_Groove idle at 1.0 s; Knox: held still (Knox_Talk 0.2 s) with the LoopVisor (drop 0.8, width 1.0, camera-space front offset 1.2); PIP (FanRig_B 0.85): Crowd_Groove at 1.0 s at PitCheer.
-- Captures taken after it (screen_capture, camera_position / look_at_position in world studs, FOV set on workspace.CurrentCamera first):
--   StoryWide  FOV 55: [-12, 13, 20] -> [-12, 2.0, -30]
--   HooplaClose FOV 40: [-14, 10, -15] -> [-17.6, 7.2, -29.5]   (Hoopla re-posed on a fresh clone at Hoopla_Gasp 3.6 s, arms wide: the same code with the clip id 126774037730998)
--   KnoxClose   FOV 40: [-10, 10, -15] -> [-6.4, 8.4, -29.5]
-- A WORLD-space visor offset (StudsOffsetWorldSpace += pivot.LookVector * 1.2) was tried on Knox and was worse (the band is hidden behind the face on the near side when the camera is off axis);
-- the camera-space StudsOffset = (0, 0, 1.2) stays visible from the frontal, the wide and the close camera.
local RS = game:GetService("ReplicatedStorage")
local CX = -12
local old = workspace:FindFirstChild("C5_W6_Capture")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "C5_W6_Capture"
folder.Parent = workspace
local IDS = { Hoopla_Talk = 121400055266415, Knox_Talk = 87832088869712, Rival_Groove = 128169389493795, Crowd_Groove = 118495303063109 }
local function pose(rig: Model, clip: string, time: number)
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then d.Transform = CFrame.identity end
	end
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. IDS[clip]
	local track = animator:LoadAnimation(animation)
	track.Looped = false
	track:Play(0)
	track:AdjustSpeed(0)
	local waited = 0
	while track.Length <= 0 and waited < 10 do waited += task.wait() end
	track.TimePosition = time
	animator:StepAnimations(0)
end
local function place(name: string, template: Model, scale: number, x: number, y: number, z: number, yaw: number, facing: number): Model
	local rig = template:Clone()
	rig.Name = name
	rig.Parent = folder
	if scale ~= 1 then rig:ScaleTo(rig:GetScale() * scale) end
	rig:PivotTo(CFrame.new(CX + x, y, z) * CFrame.Angles(0, math.rad(yaw + facing), 0))
	return rig
end
local hoopla = place("Story_hoopla", RS.Assets.Rigs.Hoopla, 1, -5.6, 4, -29.5, 0, 180)
pose(hoopla, "Rival_Groove", 1.0)
local knox = place("Story_knox", RS.Assets.Rigs.Knox, 1, 5.6, 4, -29.5, 0, 180)
pose(knox, "Knox_Talk", 0.2)
local pip = place("Story_pip", RS.Assets.Crowd.FanRig_B, 0.85, 0, 0, -15.3, 0, 180)
pose(pip, "Crowd_Groove", 1.0)
local body = knox.Body :: MeshPart
local box, size = knox:GetBoundingBox()
local topAbove = box.Position.Y + size.Y / 2 - body.Position.Y
local visor = Instance.new("BillboardGui")
visor.Name = "LoopVisor"
visor.Adornee = body
visor.Size = UDim2.fromScale(1.0, 0.25)
visor.StudsOffsetWorldSpace = Vector3.new(0, topAbove - 0.8, 0)
visor.StudsOffset = Vector3.new(0, 0, 1.2)
visor.LightInfluence = 0
visor.AlwaysOnTop = false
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
visor.Parent = knox
workspace.CurrentCamera.FieldOfView = 55
local lines = {}
for _, m in { hoopla, knox, pip } do
	local h = m:FindFirstChild("Head", true) :: Bone
	local f = m:FindFirstChild("headfront", true) :: Bone
	table.insert(lines, string.format("%s pivot %s head z %.2f headfront z %.2f (%s)", m.Name, tostring(m:GetPivot().Position), h.TransformedWorldCFrame.Position.Z, f.TransformedWorldCFrame.Position.Z, if f.TransformedWorldCFrame.Position.Z > h.TransformedWorldCFrame.Position.Z then "faces +Z, the camera" else "faces -Z, AWAY"))
end
return table.concat(lines, "\n")
