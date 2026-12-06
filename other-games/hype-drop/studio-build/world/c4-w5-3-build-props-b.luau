assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 3: ReplicatedStorage.Assets.Story, props GarageTV (2 parts + TvGui) and LoopTower (5 parts).
-- Run through execute_luau (Edit). Idempotent. Same conventions as chunk 2 (local frame at the origin, +Z = front, PivotOffset on the primary).
-- GarageTV.Screen.TvGui: the architect wrote "Face Front", but NormalId.Front is the part's -Z face, which looks away from the booth camera
-- (props face +Z). The visible face is NormalId.Back, so TvGui.Face = Back; the part itself stays unrotated (no rotation inside a model).
local RS = game:GetService("ReplicatedStorage")
local story = RS.Assets:FindFirstChild("Story")
assert(story, "Assets.Story missing: run chunk 2 first")

local function hex(h)
	return Color3.fromHex(h)
end
local function addPart(model, name, size, pos, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = hex(color)
	p.Transparency = transparency or 0
	p.Parent = model
	return p
end
local function finish(model, primaryName)
	local primary = model:FindFirstChild(primaryName)
	model.PrimaryPart = primary
	primary.PivotOffset = CFrame.new(-primary.Position)
	model.Parent = story
end

local built = {}
if not story:FindFirstChild("GarageTV") then
	local m = Instance.new("Model")
	m.Name = "GarageTV"
	addPart(m, "Body", Vector3.new(4, 2.6, 0.5), Vector3.new(0, 0, 0), "#2A1C4A")
	local screen = addPart(m, "Screen", Vector3.new(3.6, 2.2, 0.1), Vector3.new(0, 0, 0.3), "#0B0716")
	local gui = Instance.new("SurfaceGui")
	gui.Name = "TvGui"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0
	gui.Brightness = 1.2
	gui.AlwaysOnTop = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = screen
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.BackgroundColor3 = hex("#0B0716")
	face.BorderSizePixel = 0
	face.Parent = gui
	finish(m, "Body")
	table.insert(built, "GarageTV")
end
if not story:FindFirstChild("LoopTower") then
	local m = Instance.new("Model")
	m.Name = "LoopTower"
	addPart(m, "Base", Vector3.new(2, 1, 2), Vector3.new(0, 0.5, 0), "#2A1C4A")
	addPart(m, "Mast", Vector3.new(1, 10, 1), Vector3.new(0, 6, 0), "#4A4066")
	addPart(m, "Ring1", Vector3.new(2.4, 0.4, 2.4), Vector3.new(0, 5, 0), "#2EF2FF", Enum.Material.Neon)
	addPart(m, "Ring2", Vector3.new(2.4, 0.4, 2.4), Vector3.new(0, 8.5, 0), "#2EF2FF", Enum.Material.Neon)
	addPart(m, "Top", Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 11.7, 0), "#2EF2FF", Enum.Material.Neon)
	finish(m, "Base")
	table.insert(built, "LoopTower")
end
local lines = {}
for _, m in ipairs(story:GetChildren()) do
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	table.insert(lines, m.Name .. " parts=" .. n .. " pivot=" .. tostring(m:GetPivot().Position) .. " primary=" .. tostring(m.PrimaryPart and m.PrimaryPart.Name))
end
return "built: " .. table.concat(built, ",") .. "\n" .. table.concat(lines, "\n")
