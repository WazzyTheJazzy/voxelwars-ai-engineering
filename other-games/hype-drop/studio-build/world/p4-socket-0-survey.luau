assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0 (survey, read-only; run as three separate execute_luau calls, merged here): what Workspace, ServerStorage and
-- ReplicatedStorage hold before the build, and every property of the 15 imported models the task listed (Model > Model Node0_Node > MeshPart > SurfaceAppearance):
-- sizes, MeshIds, the four maps, flags. The ids were compared with the task table by eye in the first run and programmatically in chunk 7.
local ServerStorage = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local out = {}

-- 1. Workspace children
out[#out + 1] = "== Workspace"
for _, c in ipairs(workspace:GetChildren()) do
	local line = c.ClassName .. " " .. c.Name
	if c:IsA("Model") then line ..= " [Model, children " .. #c:GetChildren() .. ", desc " .. #c:GetDescendants() .. "]" end
	out[#out + 1] = line
end

-- 2. ServerStorage and ReplicatedStorage trees
local function walk(inst, depth, maxDepth)
	if depth > maxDepth then return end
	for _, c in ipairs(inst:GetChildren()) do
		out[#out + 1] = string.rep("  ", depth) .. c.ClassName .. " " .. c.Name
		walk(c, depth + 1, maxDepth)
	end
end
out[#out + 1] = "== ServerStorage"
walk(ServerStorage, 1, 3)
out[#out + 1] = "== ReplicatedStorage"
walk(RS, 1, 2)

-- 3. the 15 imports
local names = { "arena.Barricade", "arena.SkyHead", "arena.WingTower", "garage.Shell", "garage.Props", "garage.StringBulbs", "club.Shell", "club.NeonArch", "festival.Shell",
	"festival.Flags", "festival.FestoonLights", "stadium.Shell", "stadium.LampHousing", "space.ChromeArch", "space.Planet" }
for _, n in ipairs(names) do
	local m = workspace:FindFirstChild(n)
	if not m then
		out[#out + 1] = n .. ": MISSING"
	else
		out[#out + 1] = "== " .. n .. " (" .. m.ClassName .. ")"
		local pivot = m:GetPivot()
		out[#out + 1] = string.format("   model pivot (%.3f,%.3f,%.3f) PrimaryPart=%s", pivot.X, pivot.Y, pivot.Z, tostring(m.PrimaryPart))
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("MeshPart") then
				out[#out + 1] = string.format("   MeshPart %s size (%.4f, %.4f, %.4f) pos (%.3f,%.3f,%.3f) MeshId=%s TextureID='%s' Material=%s Anch=%s CC=%s CQ=%s CT=%s CS=%s Fid=%s",
					d.Name, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z, d.MeshId, d.TextureID, tostring(d.Material), tostring(d.Anchored), tostring(d.CanCollide), tostring(d.CanQuery), tostring(d.CanTouch), tostring(d.CastShadow), tostring(d.CollisionFidelity))
			elseif d:IsA("SurfaceAppearance") then
				out[#out + 1] = string.format("   SurfaceAppearance Color=%s Normal=%s Rough=%s Metal=%s", d.ColorMap, d.NormalMap, d.RoughnessMap, d.MetalnessMap)
			else
				out[#out + 1] = "   " .. d.ClassName .. " " .. d.Name .. " <- " .. d.Parent.Name
			end
		end
	end
end
return table.concat(out, "\n")
