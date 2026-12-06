assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0a (inspection only, nothing shipped): a temporary stage Workspace.P4_Stage far from the content,
-- with a clone of each of the 15 imported MeshParts at its planned size and IDENTITY orientation (as imported), standing on y 0,
-- so the real front of each mesh can be seen from +Z and from -Z. Run through execute_luau (Edit). Destroyed by the clean-up chunk.
local STAGE_ORIGIN = Vector3.new(400, 80, 400)
local old = workspace:FindFirstChild("P4_Stage")
if old then old:Destroy() end
local stage = Instance.new("Folder")
stage.Name = "P4_Stage"

local function meshOf(importName)
	local imp = workspace:FindFirstChild(importName)
	assert(imp, "missing import " .. importName)
	for _, d in ipairs(imp:GetDescendants()) do
		if d:IsA("MeshPart") then return d end
	end
	error("no MeshPart in " .. importName)
end

-- name, target width (x) or explicit size, x slot
local items = {
	{ "garage.Shell", 22 }, { "club.Shell", 22 }, { "festival.Shell", 22 }, { "stadium.Shell", 22 }, { "space.ChromeArch", 22 },
	{ "garage.Props", 4 }, { "garage.StringBulbs", nil }, { "club.NeonArch", nil }, { "festival.Flags", 20 }, { "festival.FestoonLights", nil },
	{ "stadium.LampHousing", 3 }, { "space.Planet", 5 }, { "arena.Barricade", 8 }, { "arena.SkyHead", 1.5 }, { "arena.WingTower", 6.64 },
}
local out = {}
local x = 0
for i, it in ipairs(items) do
	local name, width = it[1], it[2]
	local src = meshOf(name)
	local p = src:Clone()
	p.Name = name
	if width then p.Size = src.Size * (width / src.Size.X) end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = true -- left on so the stage can be ray-checked; the real templates set it false
	p.CanTouch = false
	p.CastShadow = false
	local half = p.Size.X / 2
	x += half + 3
	local row = (i <= 5) and 0 or 1
	local z = (row == 0) and 0 or 60
	if i == 6 then x = half + 3 end
	p.CFrame = CFrame.new(STAGE_ORIGIN + Vector3.new(x, p.Size.Y / 2, z))
	p.Parent = stage
	table.insert(out, string.format("%s at x=%.2f z=%.0f size (%.3f, %.3f, %.3f)", name, p.Position.X - STAGE_ORIGIN.X, z, p.Size.X, p.Size.Y, p.Size.Z))
	x += half
end
stage.Parent = workspace
return table.concat(out, "\n")
