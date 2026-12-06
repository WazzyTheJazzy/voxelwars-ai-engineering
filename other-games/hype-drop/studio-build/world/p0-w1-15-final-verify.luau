assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 15 (read-only): final read-back of everything this run built. Run through execute_luau (Edit). Changes nothing.
local CS = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local out = {}
local function log(s)
	out[#out + 1] = s
end
local function rgb(c)
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
local function hex(c)
	return "#" .. c:ToHex():upper()
end

-- Lighting
log(string.format("LIGHTING ClockTime %.2f Brightness %.2f Exposure %.2f Ambient %s (%s) OutdoorAmbient %s (%s) DiffuseScale %.2f SpecularScale %.2f GlobalShadows %s Fog %s %.0f..%.0f",
	Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation, rgb(Lighting.Ambient), hex(Lighting.Ambient), rgb(Lighting.OutdoorAmbient), hex(Lighting.OutdoorAmbient),
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, tostring(Lighting.GlobalShadows), hex(Lighting.FogColor), Lighting.FogStart, Lighting.FogEnd))
local kids = {}
for _, c in ipairs(Lighting:GetChildren()) do
	kids[#kids + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("LIGHTING children (" .. #kids .. "): " .. table.concat(kids, ", "))
local sky, atm, bloom, grade = Lighting.NightSky, Lighting.Atmosphere, Lighting.StageBloom, Lighting.VenueGrade
log(string.format("  NightSky StarCount %d CelestialBodiesShown %s | Atmosphere Density %.2f Offset %.2f Color %s Decay %s Glare %.2f Haze %.2f | StageBloom Intensity %.2f Size %.0f Threshold %.2f Enabled %s | VenueGrade Brightness %.2f Contrast %.2f Saturation %.2f Tint %s Enabled %s",
	sky.StarCount, tostring(sky.CelestialBodiesShown), atm.Density, atm.Offset, hex(atm.Color), hex(atm.Decay), atm.Glare, atm.Haze, bloom.Intensity, bloom.Size, bloom.Threshold, tostring(bloom.Enabled),
	grade.Brightness, grade.Contrast, grade.Saturation, hex(grade.TintColor), tostring(grade.Enabled)))
log("StreamingEnabled = " .. tostring(workspace.StreamingEnabled))

-- SoundService
for _, c in ipairs(game:GetService("SoundService"):GetChildren()) do
	local line = "SOUND " .. c.Name .. " [" .. c.ClassName .. "]"
	if c:IsA("Sound") then
		line ..= string.format(" SoundId=%q Looped=%s Volume=%.2f", c.SoundId, tostring(c.Looped), c.Volume)
		for _, d in ipairs(c:GetChildren()) do
			line ..= string.format(" | %s [%s] Enabled=%s", d.Name, d.ClassName, tostring(d.Enabled))
		end
	end
	log(line)
end

-- Assets.Fx
local assets = ReplicatedStorage.Assets
local akids = {}
for _, c in ipairs(assets:GetChildren()) do
	akids[#akids + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("ASSETS children: " .. table.concat(akids, ", "))
local fx = assets.Fx
local want = { "TapSpark", "FizzleSpark", "AuraWisp", "Confetti", "PyroBurst", "PyroGlow", "FogPuff", "LaserBeams", "LightCones", "HologramShimmer", "GearLand", "HeadlineBurst" }
local missing, emitters, badEmitters = {}, 0, {}
for _, n in ipairs(want) do
	if not fx:FindFirstChild(n) then
		missing[#missing + 1] = n
	end
end
for _, d in ipairs(fx:GetDescendants()) do
	if d:IsA("ParticleEmitter") then
		emitters += 1
		local burst = d:GetAttribute("BurstCount")
		if not (d.Texture:sub(1, 11) == "rbxasset://" and d.Enabled == false and (d.Rate == 0 or d.Enabled == false) and (burst == nil or burst <= 40)) then
			badEmitters[#badEmitters + 1] = d:GetFullName()
		end
	end
end
log(string.format("FX children %d (expected 12), missing %d [%s], emitters %d, bad emitters %d [%s]", #fx:GetChildren(), #missing, table.concat(missing, ","), emitters, #badEmitters, table.concat(badEmitters, ",")))

-- Map
local map = workspace.Map
local mkids = {}
for _, c in ipairs(map:GetChildren()) do
	mkids[#mkids + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("MAP children: " .. table.concat(mkids, ", "))
local parts, lights, scripts, unanchored = 0, 0, 0, 0
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
		if not d.Anchored then
			unanchored += 1
		end
	elseif d:IsA("Light") then
		lights += 1
	elseif d:IsA("LuaSourceContainer") then
		scripts += 1
	end
end
log(string.format("MAP BaseParts %d, unanchored %d, lights %d, scripts %d", parts, unanchored, lights, scripts))
local akinds = {}
for _, c in ipairs(map.Arena:GetChildren()) do
	akinds[#akinds + 1] = c.Name .. "[" .. c.ClassName .. "]" .. (c:IsA("Folder") and ("x" .. #c:GetChildren()) or "")
end
log("ARENA children: " .. table.concat(akinds, ", "))
log("TAGS HeadlineScreen=" .. #CS:GetTagged("HeadlineScreen") .. " CameraPoint=" .. #CS:GetTagged("CameraPoint"))
for _, i in ipairs(CS:GetTagged("CameraPoint")) do
	log("  CameraPoint " .. i:GetFullName() .. " BoothIndex=" .. tostring(i:GetAttribute("BoothIndex")) .. " class " .. i.ClassName .. " Transparency " .. i.Transparency)
end

-- spawns
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		log(string.format("SPAWN %s pos %s size %s Enabled %s Neutral %s Duration %s Orientation %s", d:GetFullName(), tostring(d.Position), tostring(d.Size), tostring(d.Enabled), tostring(d.Neutral), tostring(d.Duration), tostring(d.Orientation)))
	end
end

-- the rest of the place
local wk = {}
for _, c in ipairs(workspace:GetChildren()) do
	wk[#wk + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("WORKSPACE children: " .. table.concat(wk, ", "))
local ss = {}
for _, c in ipairs(ServerStorage:GetChildren()) do
	ss[#ss + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
log("SERVERSTORAGE children: " .. table.concat(ss, ", "))
log("AuthoringRigs children: " .. table.concat((function()
	local t = {}
	for _, c in ipairs(ServerStorage.AuthoringRigs:GetChildren()) do
		t[#t + 1] = c.Name .. "[" .. c.ClassName .. "]"
	end
	return t
end)(), ", "))

-- the templates this run cloned from are untouched
local tpl = ServerStorage.Templates.Arena
local tl = {}
for _, c in ipairs(tpl:GetChildren()) do
	if c:IsA("Model") then
		local p = c.PrimaryPart
		local pv = c:GetPivot()
		tl[#tl + 1] = string.format("%s(model, parts %d, pivot %s, part %s, MeshId %s)", c.Name, #c:GetDescendants(), tostring(pv.Position), tostring(p and p.Name), p and p:IsA("MeshPart") and p.MeshId:match("%d+") or "-")
	else
		tl[#tl + 1] = c.Name .. "(" .. c.ClassName .. ")"
	end
end
log("TEMPLATES.Arena: " .. table.concat(tl, ", "))
return table.concat(out, "\n")
