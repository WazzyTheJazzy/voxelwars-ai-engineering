assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 2: ReplicatedStorage.Assets.Crowd.FanPose_A..D (the rigid "fist pump, one arm up"
-- mid-tier fan, report 06 C5, D1, D3). FanPose_A is built from Workspace.FanPose_Import (cloned, the import stays until the
-- templates verify); FanPose_B..D are clones of FanPose_A with only the colour map changed, so all four keep ONE MeshId.
-- Model: one MeshPart "Body" = PrimaryPart, 4.5 studs tall, feet on y 0 (Body centre at y 2.25), identity orientation
-- (the import faces -Z like FanRig_A; its back, the raised right fist side of the concept, faces +Z). Class crowdMid:
-- colour + normal map only. A2 properties. The model is built in Workspace because CollisionFidelity silently stays Default
-- outside Workspace (pilot finding 15), then moved to the template folder.
-- Run through execute_luau, datamodel_type "Edit". Re-running replaces only FanPose_A..D.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TARGET_HEIGHT = 4.5

local COLOR_MAPS = {
	B = "rbxassetid://79672774248025", -- uploaded, may still be in moderation; the Game Master re-checks it
	C = "rbxassetid://118862509293732",
	D = "rbxassetid://102135937015325",
}

local function applyA2(part)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CollisionFidelity = Enum.CollisionFidelity.Box
	part.RenderFidelity = Enum.RenderFidelity.Automatic
	part.DoubleSided = false
end

local imported = workspace:FindFirstChild("FanPose_Import")
assert(imported, "Workspace.FanPose_Import missing")
local source = imported:FindFirstChild("Node0", true)
assert(source and source:IsA("MeshPart"), "FanPose_Import has no Node0 MeshPart")

local crowd = ReplicatedStorage.Assets.Crowd
local letters = { "A", "B", "C", "D" }
for _, letter in ipairs(letters) do
	local name = "FanPose_" .. letter
	local old = crowd:FindFirstChild(name)
	if old then old:Destroy() end
	local stray = workspace:FindFirstChild(name)
	if stray then stray:Destroy() end
end

-- FanPose_A
local modelA = Instance.new("Model")
modelA.Name = "FanPose_A"
local body = source:Clone()
body.Name = "Body"
local extras = {}
for _, child in ipairs(body:GetChildren()) do
	if not child:IsA("SurfaceAppearance") then table.insert(extras, child.ClassName .. ":" .. child.Name) end
end
body.Size = source.Size * (TARGET_HEIGHT / source.Size.Y)
body.CFrame = CFrame.new(0, TARGET_HEIGHT / 2, 0)
applyA2(body)
body.Parent = modelA
modelA.PrimaryPart = body
local surfaceA = body:FindFirstChildOfClass("SurfaceAppearance")
assert(surfaceA, "FanPose Body has no SurfaceAppearance")
surfaceA.RoughnessMap = ""
surfaceA.MetalnessMap = ""
modelA.Parent = workspace

-- FanPose_B..D
local made = { modelA }
for _, letter in ipairs({ "B", "C", "D" }) do
	local clone = modelA:Clone()
	clone.Name = "FanPose_" .. letter
	local surface = clone.Body:FindFirstChildOfClass("SurfaceAppearance")
	surface.ColorMap = COLOR_MAPS[letter]
	clone.Parent = workspace
	applyA2(clone.Body)
	table.insert(made, clone)
end

for _, model in ipairs(made) do model.Parent = crowd end

return string.format("FanPose_A..D built under %s; Body size %s; stray children on the mesh: [%s]",
	crowd:GetFullName(), tostring(modelA.Body.Size), table.concat(extras, ", "))
