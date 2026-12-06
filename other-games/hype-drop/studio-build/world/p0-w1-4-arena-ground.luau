assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 4: Workspace.Map.Arena ground (A:954-956, A:1034-1038; rev 3 C3).
--   Floor        Part 256x2x200 at (0, -1, -20), top Y 0, #1E1236 (the only solid floor)
--   StageDeck    Part 200x4x30 at (0, 2, -33), x -100..100, z -48..-18, top Y 4, #2A1C4A
--   Barricade    Folder with Segment1..Segment25: MeshParts cloned from ServerStorage.Templates.Arena.Barricade.Segment, centre (-96 + 8(k-1), 1.5, -16.5), front +Z
--   SpawnLocation  6x1x6 at (0, 0.5, 0), #3A2860, Neutral true, Duration 0, Orientation (0,0,0) so LookVector is -Z (facing the stage)
-- Run through execute_luau (Edit). Idempotent. CanCollide is true only on Floor, StageDeck and the spawn pad; the barricade segments keep the template's A2 set.
local ServerStorage = game:GetService("ServerStorage")

local function folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function part(parent, name, className)
	local p = parent:FindFirstChild(name)
	if p and p.ClassName ~= className then
		p:Destroy()
		p = nil
	end
	if not p then
		p = Instance.new(className)
		p.Name = name
		p.Parent = parent
	end
	return p
end

local map = folder(workspace, "Map")
local arena = folder(map, "Arena")

-- Floor
local floor = part(arena, "Floor", "Part")
floor.Size = Vector3.new(256, 2, 200)
floor.CFrame = CFrame.new(0, -1, -20)
floor.Anchored = true
floor.CanCollide = true
floor.Material = Enum.Material.SmoothPlastic
floor.Color = Color3.fromHex("1E1236")

-- StageDeck
local deck = part(arena, "StageDeck", "Part")
deck.Size = Vector3.new(200, 4, 30)
deck.CFrame = CFrame.new(0, 2, -33)
deck.Anchored = true
deck.CanCollide = true
deck.Material = Enum.Material.SmoothPlastic
deck.Color = Color3.fromHex("2A1C4A")

-- SpawnLocation
local spawn = part(arena, "SpawnLocation", "SpawnLocation")
spawn.Size = Vector3.new(6, 1, 6)
spawn.CFrame = CFrame.new(0, 0.5, 0)
spawn.Anchored = true
spawn.CanCollide = true
spawn.Material = Enum.Material.SmoothPlastic
spawn.Color = Color3.fromHex("3A2860")
spawn.Neutral = true
spawn.Duration = 0
spawn.AllowTeamChangeOnTouch = false
spawn.Enabled = true

-- Barricade: 25 segments (8 x 3 x 1), front (the magenta rail) toward +Z
local template = ServerStorage.Templates.Arena.Barricade
local barricade = folder(arena, "Barricade")
for _, old in ipairs(barricade:GetChildren()) do
	old:Destroy()
end
for k = 1, 25 do
	local m = template:Clone()
	m:PivotTo(CFrame.new(-96 + 8 * (k - 1), 1.5, -16.5)) -- the template pivot is the identity: the MeshPart keeps its 180 degree turn, front +Z
	local segment = m.PrimaryPart
	segment.Name = "Segment" .. k
	segment.PivotOffset = CFrame.new()
	segment.Parent = barricade
	m:Destroy()
end

local dot = spawn.CFrame.LookVector:Dot((Vector3.new(0, 22, -47.5) - spawn.Position).Unit)
return string.format("Map.Arena children %d; Floor top %.2f; StageDeck top %.2f; Barricade segments %d (first x %.1f, last x %.1f, y %.2f, z %.2f, LookVector %s); spawn pos %s LookVector %s dot(HeadlineScreen) %.3f",
	#arena:GetChildren(), floor.Position.Y + floor.Size.Y / 2, deck.Position.Y + deck.Size.Y / 2, #barricade:GetChildren(),
	barricade.Segment1.Position.X, barricade.Segment25.Position.X, barricade.Segment1.Position.Y, barricade.Segment1.Position.Z,
	tostring(barricade.Segment1.CFrame.LookVector), tostring(spawn.Position), tostring(spawn.CFrame.LookVector), dot)
