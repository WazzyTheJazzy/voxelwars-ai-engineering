assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 2: ReplicatedStorage.Assets.Story, props DeckTarp (3 parts) and StreetSpeaker (4 parts).
-- Run through execute_luau (Edit). Idempotent: a prop that already exists under Assets.Story is left alone.
-- Spec: reports/c4/roblox-architect-story.md, World Layout > Props. Every part: Anchored, CanCollide / CanQuery / CanTouch / CastShadow false,
-- SmoothPlastic (Neon only for the lights). Each model is built at the origin in the spec's local frame (+Z = the prop's front) and its
-- PrimaryPart.PivotOffset is set so that Model:GetPivot() is that origin (the feet centre / the deck base centre), not the primary part's centre.
local RS = game:GetService("ReplicatedStorage")
local assets = RS:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets missing")
local story = assets:FindFirstChild("Story") or Instance.new("Folder")
story.Name = "Story"
story.Parent = assets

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
	primary.PivotOffset = CFrame.new(-primary.Position) -- the pivot is the local origin
	model.Parent = story
end

local built = {}
if not story:FindFirstChild("DeckTarp") then
	local m = Instance.new("Model")
	m.Name = "DeckTarp"
	addPart(m, "TarpTop", Vector3.new(9, 0.4, 3.6), Vector3.new(0, 4.2, 0), "#4A4066")
	addPart(m, "TarpFront", Vector3.new(9, 1.6, 0.2), Vector3.new(0, 3.4, 2.2), "#4A4066")
	addPart(m, "DropGlow", Vector3.new(1.2, 0.2, 0.8), Vector3.new(2.5, 4.45, 0.6), "#FFD34D", Enum.Material.Neon, 0.4)
	finish(m, "TarpTop")
	table.insert(built, "DeckTarp")
end
if not story:FindFirstChild("StreetSpeaker") then
	local m = Instance.new("Model")
	m.Name = "StreetSpeaker"
	addPart(m, "Pole", Vector3.new(0.6, 10, 0.6), Vector3.new(0, 5, 0), "#3A2860")
	addPart(m, "Box", Vector3.new(2.4, 2, 1.6), Vector3.new(0, 10.6, 0.4), "#2A1C4A")
	addPart(m, "Grille", Vector3.new(1.8, 1.4, 0.2), Vector3.new(0, 10.6, 1.25), "#0B0716")
	addPart(m, "LoopRing", Vector3.new(2.6, 2.2, 0.1), Vector3.new(0, 10.6, 1.4), "#2EF2FF", Enum.Material.Neon, 1)
	finish(m, "Pole")
	table.insert(built, "StreetSpeaker")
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
