-- HYPE DROP Phase 2 socketing, chunk 5: ReplicatedStorage.Assets.Accessories.DJHeadphones (Accessory, Handle MeshPart, HatAttachment).
-- Run through execute_luau (Edit). Needs the Meshy import in Workspace: "accessories.DJHeadphones" (MeshId 80029806379599).
-- Idempotent while the import exists. Measured with EditableMesh scans (mesh units; bbox 0.9048 x 0.9526 x 0.4702, centred):
--   * the band's inner top at x 0, z 0 is 0.3945 above the bbox centre (0.8708 above the bottom); the ear cups span y 0.02..0.43 above the bottom
--     (centre 0.225), inner rim at |x| 0.209, outer face at |x| 0.45 (cup 0.24 thick). The mesh is tall and narrow for a head:
--     cup-to-cup gap 0.42 versus the band-to-cup height 0.65, whereas a default R15 head (measured on a
--     CreateHumanoidModelFromDescription dummy: Head 1.159 x 1.182 x 1.161, HatAttachment (0, 0.5896, 0)) is about 1.16 wide and 0.6 crown-to-ear.
--     A uniform scale cannot fit: 1.3 wide buries the cups (inner gap 0.58 inside a 1.16 head) and any bigger scale lifts the band off the crown.
--     So the Handle is scaled per axis (2.1, 1.15, 1.15): Size 1.900 x 1.096 x 0.541, cups protrude ~0.35 beyond the head sides,
--     band inner top rests on the crown, cups at ear height. No turn: the native -Z front is the wearer's front (the mesh is front/back symmetric).
--   * HatAttachment is Handle-local (0, +0.394, 0): the band's inner top centre is 0.4537 above the Handle centre, and the attachment sits 0.06
--     below it so the band floats 0.06 above the crown. A first build with the attachment exactly at the inner top (touching the crown)
--     put 50 of 392 band vertices inside the Head's bounding box (deepest 0.085: the arch shoulders cut into the flat-topped head);
--     with the 0.06 lift the Handle centre is 0.196 above the head centre and the cups stay at ear height.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local imp = workspace:FindFirstChild("accessories.DJHeadphones")
assert(imp, "missing import accessories.DJHeadphones")
local src
for _, d in ipairs(imp:GetDescendants()) do
	if d:IsA("MeshPart") then src = d break end
end
assert(src, "no MeshPart inside accessories.DJHeadphones")

local accessories = folder(folder(ReplicatedStorage, "Assets"), "Accessories")
local old = accessories:FindFirstChild("DJHeadphones")
if old then old:Destroy() end

local SX, SY, SZ = 2.1, 1.15, 1.15
local BAND_INNER_MY = 0.3945 -- mesh units above the bbox centre
local LIFT = 0.06 -- studs the band floats above the crown
local size = Vector3.new(src.Size.X * SX, src.Size.Y * SY, src.Size.Z * SZ)

local acc = Instance.new("Accessory")
acc.Name = "DJHeadphones"
local okType = pcall(function() acc.AccessoryType = Enum.AccessoryType.Hat end)

local handle = src:Clone()
handle.Name = "Handle"
handle.Size = size
handle.CFrame = CFrame.new(0, 0, 0)
handle.Anchored = false
handle.CanCollide = false
handle.CanQuery = false
handle.CanTouch = false
handle.CastShadow = false
handle.Massless = true
handle.CollisionFidelity = Enum.CollisionFidelity.Box
handle.RenderFidelity = Enum.RenderFidelity.Automatic
handle.DoubleSided = false

local hat = Instance.new("Attachment")
hat.Name = "HatAttachment"
hat.CFrame = CFrame.new(0, BAND_INNER_MY * SY - LIFT, 0)
hat.Parent = handle

handle.Parent = acc
acc.Parent = accessories

-- GOTCHA: MeshPart.CollisionFidelity is silently ignored outside Workspace: set it with the accessory in Workspace, then move back.
acc.Parent = workspace
handle.CollisionFidelity = Enum.CollisionFidelity.Box
task.wait(0.3)
acc.Parent = accessories

return string.format("%s type=%s(set ok=%s) handle size=(%.3f,%.3f,%.3f) anchored=%s massless=%s cc=%s cf=%s hatAttachment=%s",
	acc:GetFullName(), tostring(acc.AccessoryType), tostring(okType), handle.Size.X, handle.Size.Y, handle.Size.Z, tostring(handle.Anchored),
	tostring(handle.Massless), tostring(handle.CanCollide), tostring(handle.CollisionFidelity), tostring(hat.Position))
