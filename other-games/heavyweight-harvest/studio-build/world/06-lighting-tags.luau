-- 06-lighting-tags.luau  (world-builder, cycle 1)
-- Base Lighting exactly as the architecture gives it (task extends the four-property rule to the listed properties; no post-processing,
-- no Atmosphere, no ColorCorrection: the Game Master adds those), Workspace.StreamingEnabled = false, and the Patches CameraPoint.
-- Before this chunk (read in the survey): ClockTime 14.5, Brightness 3, Ambient (70,70,70), OutdoorAmbient (70,70,70), ColorShift_Top (0,0,0),
-- GeographicLatitude 0, EnvironmentDiffuseScale 1, EnvironmentSpecularScale 1, GlobalShadows true, FogColor (192,192,192), FogStart 0, FogEnd 100000,
-- StreamingEnabled true.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local out = {}

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end
local function c3(c)
	return string.format("(%d,%d,%d)", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

Lighting.ClockTime = 16.5
Lighting.Brightness = 2.2
Lighting.GeographicLatitude = 35
Lighting.Ambient = hex("#7a6a58")
Lighting.OutdoorAmbient = hex("#b49c80")
Lighting.ColorShift_Top = hex("#ffcf99")
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.2
Lighting.GlobalShadows = true
Lighting.FogColor = hex("#f2d0a0")
Lighting.FogStart = 300
Lighting.FogEnd = 900

workspace.StreamingEnabled = false

local patches = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Patches")
assert(patches, "run 02 first")
if not patches:FindFirstChild("CameraPoint") then
	local lookAt = Vector3.new(0, 0, -4)
	local cp = Instance.new("Part")
	cp.Name = "CameraPoint"
	cp.Size = Vector3.new(1, 1, 1)
	cp.CFrame = CFrame.lookAt(Vector3.new(0, 100, 72), lookAt)
	cp.Anchored = true
	cp.CanCollide = false
	cp.CanQuery = false
	cp.CanTouch = false
	cp.CastShadow = false
	cp.Transparency = 1
	cp.Parent = patches
	CS:AddTag(cp, "CameraPoint")
	cp:SetAttribute("ZoneName", "Patches")
	cp:SetAttribute("FieldOfView", 70)
	cp:SetAttribute("LookAt", lookAt)
end

out[#out + 1] = string.format("Lighting: ClockTime %.2f Brightness %.2f Lat %.1f Ambient %s OutdoorAmbient %s ColorShift_Top %s Diffuse %.2f Specular %.2f GlobalShadows %s Fog %s %d-%d",
	Lighting.ClockTime, Lighting.Brightness, Lighting.GeographicLatitude, c3(Lighting.Ambient), c3(Lighting.OutdoorAmbient), c3(Lighting.ColorShift_Top),
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, tostring(Lighting.GlobalShadows), c3(Lighting.FogColor), Lighting.FogStart, Lighting.FogEnd)
out[#out + 1] = "StreamingEnabled: " .. tostring(workspace.StreamingEnabled)
for _, c in ipairs(Lighting:GetChildren()) do
	out[#out + 1] = "Lighting child (not mine, untouched): " .. c.ClassName .. " " .. c.Name
end
return table.concat(out, "\n")
