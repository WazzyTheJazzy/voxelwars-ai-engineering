assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 1: base Lighting at exactly A:872-883, Workspace.StreamingEnabled = false, Lighting.Technology attempt (rev 3 A1 #21).
-- Run through execute_luau (Edit). Idempotent. Lighting ends with exactly four children: NightSky (Sky), Atmosphere, StageBloom (BloomEffect), VenueGrade (ColorCorrectionEffect).
-- The place still had Roblox's default Sky, SunRays, Atmosphere, Bloom, DepthOfField: Sky -> NightSky (repurposed, default skybox textures kept), Atmosphere kept and set,
-- Bloom -> StageBloom (repurposed), VenueGrade created, SunRays and DepthOfField destroyed (their values are returned first, for ROLLBACK).
local Lighting = game:GetService("Lighting")
local out = {}
local function log(s)
	out[#out + 1] = s
end
local function rgb(c)
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

-- before values (everything this chunk changes), for ROLLBACK
log(string.format("BEFORE ClockTime %.2f Brightness %.2f Exposure %.2f Ambient %s OutdoorAmbient %s DiffuseScale %.2f SpecularScale %.2f GlobalShadows %s Fog %s %.0f..%.0f",
	Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation, rgb(Lighting.Ambient), rgb(Lighting.OutdoorAmbient),
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, tostring(Lighting.GlobalShadows), rgb(Lighting.FogColor), Lighting.FogStart, Lighting.FogEnd))
for _, c in ipairs(Lighting:GetChildren()) do
	local line = "BEFORE child " .. c.Name .. " [" .. c.ClassName .. "]"
	if c:IsA("SunRaysEffect") then
		line ..= string.format(" Intensity %.3f Spread %.3f Enabled %s", c.Intensity, c.Spread, tostring(c.Enabled))
	elseif c:IsA("DepthOfFieldEffect") then
		line ..= string.format(" FarIntensity %.3f FocusDistance %.1f InFocusRadius %.1f NearIntensity %.3f Enabled %s", c.FarIntensity, c.FocusDistance, c.InFocusRadius, c.NearIntensity, tostring(c.Enabled))
	elseif c:IsA("Sky") then
		line ..= string.format(" StarCount %d CelestialBodiesShown %s", c.StarCount, tostring(c.CelestialBodiesShown))
	end
	log(line)
end

-- global properties (A:872-878)
Lighting.ClockTime = 23
Lighting.Brightness = 1.2
Lighting.ExposureCompensation = 0.3
Lighting.Ambient = Color3.fromHex("5A4A80")
Lighting.OutdoorAmbient = Color3.fromHex("6E5C9C")
Lighting.EnvironmentDiffuseScale = 0.2
Lighting.EnvironmentSpecularScale = 0.5
Lighting.GlobalShadows = true
Lighting.FogColor = Color3.fromHex("1E1236")
Lighting.FogStart = 300
Lighting.FogEnd = 900

-- NightSky (A:879): the existing Sky, renamed; default skybox textures untouched
local sky = Lighting:FindFirstChild("NightSky") or Lighting:FindFirstChildOfClass("Sky")
if not sky then
	sky = Instance.new("Sky")
	sky.Parent = Lighting
end
sky.Name = "NightSky"
sky.StarCount = 3000
sky.CelestialBodiesShown = false

-- Atmosphere (A:880)
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
end
atmosphere.Name = "Atmosphere"
atmosphere.Density = 0.25
atmosphere.Offset = 0
atmosphere.Color = Color3.fromHex("1E1236")
atmosphere.Decay = Color3.fromHex("3A2860")
atmosphere.Glare = 0
atmosphere.Haze = 1

-- StageBloom (A:881): the existing Bloom, renamed
local bloom = Lighting:FindFirstChild("StageBloom") or Lighting:FindFirstChildOfClass("BloomEffect")
if not bloom then
	bloom = Instance.new("BloomEffect")
	bloom.Parent = Lighting
end
bloom.Name = "StageBloom"
bloom.Enabled = true
bloom.Intensity = 0.6
bloom.Size = 24
bloom.Threshold = 1.6

-- VenueGrade (A:882)
local grade = Lighting:FindFirstChild("VenueGrade")
if not grade then
	grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "VenueGrade"
	grade.Parent = Lighting
end
grade.Enabled = true
grade.Brightness = 0.05
grade.Contrast = 0.12
grade.Saturation = 0.2
grade.TintColor = Color3.fromHex("FFF4E6")

-- remove everything else (SunRays, DepthOfField)
local keep = { NightSky = true, Atmosphere = true, StageBloom = true, VenueGrade = true }
for _, c in ipairs(Lighting:GetChildren()) do
	if not keep[c.Name] then
		log("REMOVED " .. c.Name .. " [" .. c.ClassName .. "]")
		c:Destroy()
	end
end

-- Workspace.StreamingEnabled = false (A:868)
local okStream, errStream = pcall(function()
	workspace.StreamingEnabled = false
end)
log("StreamingEnabled set ok=" .. tostring(okStream) .. (okStream and "" or (" err=" .. tostring(errStream))) .. " now=" .. tostring(workspace.StreamingEnabled))

-- Lighting.Technology = Future (rev 3 A1 #21): plugin security may refuse
local okTech, errTech = pcall(function()
	Lighting.Technology = Enum.Technology.Future
end)
log("Technology = Future set ok=" .. tostring(okTech) .. (okTech and "" or (" err=" .. tostring(errTech))))
local okRead, techNow = pcall(function()
	return Lighting.Technology
end)
log("Technology read ok=" .. tostring(okRead) .. " value=" .. tostring(techNow))

-- read-back
log(string.format("AFTER ClockTime %.2f Brightness %.2f Exposure %.2f Ambient %s OutdoorAmbient %s DiffuseScale %.2f SpecularScale %.2f GlobalShadows %s Fog %s %.0f..%.0f",
	Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation, rgb(Lighting.Ambient), rgb(Lighting.OutdoorAmbient),
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, tostring(Lighting.GlobalShadows), rgb(Lighting.FogColor), Lighting.FogStart, Lighting.FogEnd))
local names = {}
for _, c in ipairs(Lighting:GetChildren()) do
	names[#names + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("AFTER Lighting children (" .. #names .. "): " .. table.concat(names, ", "))
log(string.format("AFTER NightSky StarCount %d CelestialBodiesShown %s | Atmosphere Density %.2f Offset %.2f Color %s Decay %s Glare %.2f Haze %.2f | StageBloom Intensity %.2f Size %.0f Threshold %.2f | VenueGrade Brightness %.2f Contrast %.2f Saturation %.2f Tint %s",
	sky.StarCount, tostring(sky.CelestialBodiesShown), atmosphere.Density, atmosphere.Offset, rgb(atmosphere.Color), rgb(atmosphere.Decay), atmosphere.Glare, atmosphere.Haze,
	bloom.Intensity, bloom.Size, bloom.Threshold, grade.Brightness, grade.Contrast, grade.Saturation, rgb(grade.TintColor)))
return table.concat(out, "\n")
