assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, final dump (read-only, run after the clean-up): every BasePart, light, emitter and texture of ServerStorage.Templates.Venues and
-- ServerStorage.Templates.Arena with its final size and position (template frame: origin = booth back centre / part centre), class, material, colour, MeshId tail and the
-- A2 flags, plus Workspace's children, the part counts and the Map check (Workspace.Map must not exist yet). Run through execute_luau (Edit).
local ServerStorage = game:GetService("ServerStorage")
local out = {}
local function flags(p)
	local f = { p.Anchored and "A" or "a", p.CanCollide and "C" or "c", p.CanQuery and "Q" or "q", p.CanTouch and "T" or "t", p.CastShadow and "S" or "s" }
	if p:IsA("MeshPart") then
		f[#f + 1] = (p.CollisionFidelity == Enum.CollisionFidelity.Box) and "Box" or tostring(p.CollisionFidelity)
		f[#f + 1] = (p.RenderFidelity == Enum.RenderFidelity.Automatic) and "Auto" or tostring(p.RenderFidelity)
		f[#f + 1] = p.DoubleSided and "DS" or "ds"
	end
	return table.concat(f, "")
end
local function emissive(sa)
	local ok, v = pcall(function() return sa.EmissiveMaskContent.Uri end)
	if ok and v and v ~= "" then return "E" end
	local ok2, v2 = pcall(function() return sa.EmissiveMask end)
	return (ok2 and v2 and v2 ~= "") and "E" or "-"
end
local function describe(p, indent)
	local mesh = p:IsA("MeshPart") and (" mesh " .. p.MeshId:gsub("rbxassetid://", "")) or ""
	local sa = p:FindFirstChildOfClass("SurfaceAppearance")
	local maps = sa and (" maps " .. (sa.ColorMap ~= "" and "C" or "-") .. (sa.NormalMap ~= "" and "N" or "-") .. (sa.RoughnessMap ~= "" and "R" or "-") .. (sa.MetalnessMap ~= "" and "M" or "-") .. emissive(sa)) or ""
	local rx, ry, rz = p.CFrame:ToOrientation()
	out[#out + 1] = string.format("%s%s [%s] size (%.3f, %.3f, %.3f) pos (%.3f, %.3f, %.3f) rotY %.0f %s #%s tr %.2f flags %s%s%s",
		indent, p.Name, p.ClassName, p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, math.deg(ry), tostring(p.Material):gsub("Enum.Material.", ""), p.Color:ToHex(), p.Transparency, flags(p), mesh, maps)
	for _, c in ipairs(p:GetChildren()) do
		if c:IsA("Light") then
			out[#out + 1] = string.format("%s  %s [%s] Range %.0f Brightness %.2f Color #%s Shadows %s Enabled %s%s", indent, c.Name, c.ClassName, c.Range, c.Brightness, c.Color:ToHex(), tostring(c.Shadows), tostring(c.Enabled), c:IsA("SpotLight") and (" Angle " .. c.Angle .. " Face " .. tostring(c.Face)) or "")
		elseif c:IsA("ParticleEmitter") then
			out[#out + 1] = string.format("%s  %s [ParticleEmitter] Rate %.0f Lifetime %.0f Speed %.0f LightEmission %.0f Color #%s Texture %s Shape %s", indent, c.Name, c.Rate, c.Lifetime.Min, c.Speed.Min, c.LightEmission, c.Color.Keypoints[1].Value:ToHex(), c.Texture, tostring(c.Shape):gsub("Enum.ParticleEmitterShape.", ""))
		elseif c:IsA("Attachment") then
			out[#out + 1] = string.format("%s  %s [Attachment] local pos (%.3f, %.3f, %.3f)", indent, c.Name, c.Position.X, c.Position.Y, c.Position.Z)
		end
	end
	if p.ClassName == "Part" and p.Shape ~= Enum.PartType.Block then out[#out + 1] = indent .. "  shape " .. tostring(p.Shape) end
	if p.MaterialVariant ~= "" then out[#out + 1] = indent .. "  MaterialVariant " .. p.MaterialVariant end
end
local total = 0
for _, vid in ipairs({ "garage", "club", "festival", "stadium", "space" }) do
	local m = ServerStorage.Templates.Venues[vid]
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
	total += n
	out[#out + 1] = string.format("== Venues.%s (%d BaseParts) attribute VenueId=%s PrimaryPart=%s pivot %s", vid, n, tostring(m:GetAttribute("VenueId")), m.PrimaryPart and m.PrimaryPart.Name or "nil", tostring(m:GetPivot().Position))
	for _, c in ipairs(m:GetChildren()) do if c:IsA("BasePart") then describe(c, "  ") end end
end
for _, name in ipairs({ "Barricade", "SkyHead", "WingTower" }) do
	local m = ServerStorage.Templates.Arena[name]
	out[#out + 1] = string.format("== Arena.%s PrimaryPart=%s pivot %s", name, m.PrimaryPart and m.PrimaryPart.Name or "nil", tostring(m:GetPivot().Position))
	for _, c in ipairs(m:GetChildren()) do if c:IsA("BasePart") then describe(c, "  ") end end
end
for _, c in ipairs(ServerStorage.Templates.Arena:GetChildren()) do
	if c:IsA("Texture") then out[#out + 1] = string.format("== Arena.%s [Texture] %s StudsPerTileU %s V %s Face %s", c.Name, c.Texture, c.StudsPerTileU, c.StudsPerTileV, tostring(c.Face)) end
end
local ws = {}
for _, c in ipairs(workspace:GetChildren()) do ws[#ws + 1] = c.Name end
table.sort(ws)
out[#out + 1] = "Workspace children: " .. table.concat(ws, ", ") .. " | Workspace.Map exists: " .. tostring(workspace:FindFirstChild("Map") ~= nil)
out[#out + 1] = "venue BaseParts total " .. total .. "; Templates children: " .. #ServerStorage.Templates:GetChildren() .. " (" .. (function() local t = {} for _, c in ipairs(ServerStorage.Templates:GetChildren()) do t[#t + 1] = c.Name end table.sort(t) return table.concat(t, ", ") end)() .. ")"
return table.concat(out, "\n")
