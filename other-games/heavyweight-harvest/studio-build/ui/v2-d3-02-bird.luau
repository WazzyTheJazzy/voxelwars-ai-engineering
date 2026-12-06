assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-02-bird.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit; refuses to run twice)
-- ReplicatedStorage.Assets.Props.Bird: the flock's one-part bird. A 0.5-grid voxel union, 1.5 x 0.5 x 1.5 studs, a soaring
-- silhouette seen from below (head, body and tail in one dark column; a wing either side), front -Z, centred on its pivot.
-- CountrysideLife clones it 7 times (Country.BirdCount) into Workspace.ClientFx.Country and flaps each clone with a whole-body
-- bob and roll, so it needs no wing parts. One part per bird keeps the client-local budget (B8: 90 + 7 birds <= 100).
-- Inert: Anchored, CanCollide, CanQuery and CanTouch false, no shadow. No voxel model in shared-assets fits (Hold Fast's Seagull
-- is a 2 x 2.5 x 3 perched gull), so this is authored here on the kit's rules: 0.5 grid, SmoothPlastic, two palette keys
-- (a dark warm brown body #4a3b30, wings one step lighter #6b5644), no rotation inside the model.
-- UnionAsync needs its parts in the DataModel: they are built in Workspace.XD3_BirdBuild (not under Map) and that folder goes.
local props = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("Props")
assert(props:FindFirstChild("Bird") == nil, "Assets.Props.Bird exists")

local BODY, WING = Color3.fromHex("#4a3b30"), Color3.fromHex("#6b5644")
local build = Instance.new("Folder")
build.Name = "XD3_BirdBuild"
build.Parent = workspace
local function box(name: string, color: Color3, min: Vector3, max: Vector3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	p.Size = max - min
	p.CFrame = CFrame.new(0, -400, 0) * CFrame.new((min + max) / 2)
	p.Parent = build
	return p
end
-- voxel boxes in model-local studs (0.5 grid): x right, y up, z back (front is -Z)
local column = box("Column", BODY, Vector3.new(-0.25, -0.25, -0.75), Vector3.new(0.25, 0.25, 0.75)) -- head, body, tail
local left = box("WingLeft", WING, Vector3.new(-0.75, -0.25, -0.25), Vector3.new(-0.25, 0.25, 0.25))
local right = box("WingRight", WING, Vector3.new(0.25, -0.25, -0.25), Vector3.new(0.75, 0.25, 0.25))
local ok, union = pcall(function()
	return column:UnionAsync({ left, right }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)
end)
if not ok or union == nil then
	build:Destroy()
	error("UnionAsync failed: " .. tostring(union))
end
union.Name = "Bird"
union.UsePartColor = false
union.Anchored = true
union.CanCollide = false
union.CanQuery = false
union.CanTouch = false
union.CastShadow = false
union.Material = Enum.Material.SmoothPlastic
union.CFrame = CFrame.new(0, 0, 0) -- stored at the origin; CountrysideLife places every copy itself
union:SetAttribute("Use", "the flock: CountrysideLife clones it (Country.BirdCount) and flaps each copy by a bob and roll; front -Z")
union.Parent = props
build:Destroy()
return string.format("v2-d3-02-bird: %s %s size %s, centre %s, look %s, build folder gone %s", union:GetFullName(), union.ClassName,
	tostring(union.Size), tostring(union.Position), tostring(union.CFrame.LookVector), tostring(workspace:FindFirstChild("XD3_BirdBuild") == nil))
