-- HYPE DROP pilot P8 chunk 2: socket Assets.Crowd.FanRig_A from the imported Workspace.FanRig_A.
-- Run through execute_luau (Edit) AFTER the Workspace.FanRig_A import exists. Steps are idempotent per step.
-- Findings baked in:
--   * imported mesh is 73.17 x 130 x 28.01 studs in an A-pose with 23 Bones; like the speaker meshes it faces -Z as imported
--   * Model:ScaleTo(4.5 / 130) = 0.034615 gives Body 2.533 x 4.500 x 0.970
--   * the face points -Z (toward the stage) at identity orientation: Body and Root both identity in the template
--   * SurfaceAppearance.MetalnessMap is writable and is cleared (crowdNear class has no metalness)
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TARGET_HEIGHT = 4.5

local fan = workspace:FindFirstChild("FanRig_A")
assert(fan, "Workspace.FanRig_A missing")
local body = fan:FindFirstChild("Body") or fan:FindFirstChild("Mesh_0")
body.Name = "Body"
body.Anchored = true
body.CanCollide = false
body.CanQuery = false
body.CanTouch = false
body.CastShadow = false
body.CollisionFidelity = Enum.CollisionFidelity.Box
body.RenderFidelity = Enum.RenderFidelity.Automatic
body.DoubleSided = false

local sa = body:FindFirstChildOfClass("SurfaceAppearance")
local metalCleared = pcall(function() sa.MetalnessMap = "" end)

-- scale (only when not yet scaled)
if math.abs(fan:GetScale() - 1) < 1e-6 then
	fan.PrimaryPart = body
	fan:ScaleTo(TARGET_HEIGHT / body.Size.Y)
end

-- Root at the feet centre
local cf, size = fan:GetBoundingBox()
local feet = Vector3.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
local root = fan:FindFirstChild("Root")
if not root then
	root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.CFrame = CFrame.new(feet)
	root.Parent = fan
end
fan.PrimaryPart = root
root.PivotOffset = CFrame.new()

-- move to the origin with identity orientation: the imported mesh already faces -Z (verified with a capture; a first
-- attempt that turned it 180 degrees showed the face toward +Z), so no rotation is applied.
fan:PivotTo(CFrame.new(0, 0, 0))
root.CFrame = CFrame.new(0, 0, 0)

local assets = ReplicatedStorage:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = ReplicatedStorage
local crowd = assets:FindFirstChild("Crowd") or Instance.new("Folder")
crowd.Name = "Crowd"
crowd.Parent = assets
local oldFan = crowd:FindFirstChild("FanRig_A")
if oldFan then oldFan:Destroy() end
fan.Parent = crowd

local cf2, size2 = fan:GetBoundingBox()
return string.format("metalCleared=%s scale=%.5f bbox=%s min y=%.3f pivot=%s", tostring(metalCleared), fan:GetScale(),
	tostring(size2), cf2.Position.Y - size2.Y / 2, tostring(fan:GetPivot().Position))
