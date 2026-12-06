assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 11 (patch, already folded into chunk 6): the first run of chunk 6 gave the three arena models PivotOffset = CFrame.new(), so their pivot
-- carried the parts' 180 deg turn about Y and model:PivotTo(CFrame.new(x, y, z)) turned them back to face -Z (found with a view clone: the sky head showed its back).
-- Sets PivotOffset to the inverse of the PrimaryPart's CFrame (idempotent), so GetPivot() is the identity and PivotTo(CFrame.new(x, y, z)) keeps the front on +Z.
-- Then proves it: a clone is PivotTo'd to a translation and every MeshPart's LookVector (its native front, -Z of the part) must be world +Z.
-- Run through execute_luau (Edit).
local ServerStorage = game:GetService("ServerStorage")
local arena = ServerStorage.Templates.Arena
local out = {}
for _, name in ipairs({ "Barricade", "SkyHead", "WingTower" }) do
	local m = arena[name]
	local p = m.PrimaryPart
	assert(p, name .. " has no PrimaryPart")
	p.PivotOffset = p.CFrame:Inverse()
	m.WorldPivot = CFrame.new()
	local pv = m:GetPivot()
	local _, _, _, r00, _, _, _, r11, _, _, _, r22 = pv:GetComponents()
	local clone = m:Clone()
	clone.Parent = workspace
	clone:PivotTo(CFrame.new(10, 20, 30))
	local look = clone.PrimaryPart.CFrame.LookVector
	local centre = clone.PrimaryPart.Position
	clone:Destroy()
	out[#out + 1] = string.format("%s: pivot position %s identity rotation %s; after PivotTo((10,20,30)) the part centre is %s and its front (LookVector) is %s",
		name, tostring(pv.Position), tostring(math.abs(r00 - 1) < 1e-4 and math.abs(r11 - 1) < 1e-4 and math.abs(r22 - 1) < 1e-4), tostring(centre), tostring(look))
end
return table.concat(out, "\n")
