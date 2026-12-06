assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 3: ReplicatedStorage.Assets.Rigs.Volt (DJ VOLT, report 06 C5, D5), built like the
-- pilot's FanRig_A (p8-socket-2-fanrig.luau): Root (Part, Transparency 1, Anchored, at the feet, PrimaryPart) + Body (the
-- skinned MeshPart with its 23 Bones) + AnimationController + Animator. Built from a CLONE of Workspace.Volt_Import (the import
-- stays until the templates verify). ~6 studs tall, feet on y 0, facing +Z (VOLT looks at the viewer from the LED wall's
-- ViewportFrame). The mesh imports facing -Z at identity (headfront bone is at -Z of Head), so the whole model is turned
-- 180 degrees about Y: Root.LookVector = +Z. All four maps are kept (the character class allows metalness).
-- Built in Workspace (CollisionFidelity silently stays Default outside Workspace), then moved into Assets.Rigs.
-- Run through execute_luau, datamodel_type "Edit". Re-running replaces only Assets.Rigs.Volt and Workspace.Volt.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TARGET_HEIGHT = 6.0

local imported = workspace:FindFirstChild("Volt_Import")
assert(imported and imported:FindFirstChild("Mesh_0"), "Workspace.Volt_Import missing")

local assets = ReplicatedStorage.Assets
local rigs = assets:FindFirstChild("Rigs") or Instance.new("Folder")
rigs.Name = "Rigs"
rigs.Parent = assets
local old = rigs:FindFirstChild("Volt")
if old then old:Destroy() end
local stray = workspace:FindFirstChild("Volt")
if stray then stray:Destroy() end

local volt = imported:Clone()
volt.Name = "Volt"
local body = volt:FindFirstChild("Mesh_0")
body.Name = "Body"
volt.Parent = workspace

body.Anchored = true
body.CanCollide = false
body.CanQuery = false
body.CanTouch = false
body.CastShadow = false
body.CollisionFidelity = Enum.CollisionFidelity.Box
body.RenderFidelity = Enum.RenderFidelity.Automatic
body.DoubleSided = false

-- scale (only when not yet scaled)
if math.abs(volt:GetScale() - 1) < 1e-6 then
	volt.PrimaryPart = body
	volt:ScaleTo(TARGET_HEIGHT / body.Size.Y)
end

-- Root at the feet centre
local cf, size = volt:GetBoundingBox()
local feet = Vector3.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
local root = volt:FindFirstChild("Root")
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
	root.Parent = volt
end
volt.PrimaryPart = root
root.PivotOffset = CFrame.new()

-- origin, turned to face +Z
volt:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))

-- the import's AnimationController has no Animator (the clip rigs had one)
local controller = volt:FindFirstChildOfClass("AnimationController")
assert(controller, "Volt has no AnimationController")
if not controller:FindFirstChildOfClass("Animator") then
	local animator = Instance.new("Animator")
	animator.Name = "Animator"
	animator.Parent = controller
end

volt.Parent = rigs

local cf2, size2 = volt:GetBoundingBox()
return string.format("scale=%.6f bbox=%s min y=%.3f pivot=%s rootLook=(%.2f,%.2f,%.2f)", volt:GetScale(), tostring(size2),
	cf2.Position.Y - size2.Y / 2, tostring(volt:GetPivot().Position), root.CFrame.LookVector.X, root.CFrame.LookVector.Y,
	root.CFrame.LookVector.Z)
