-- 06x-lighting-diagnostic.luau  (world-builder, cycle 1)  -- TEMPORARY: screen_capture returned a white viewport after 06-lighting-tags.
-- Step 1 (this file, MODE = "original"): put the pre-cycle Lighting values back to see whether the capture recovers.
-- Step 2: re-run 06-lighting-tags.luau (idempotent) to re-apply the architecture's values.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local MODE = "original"
local Lighting = game:GetService("Lighting")
if MODE == "original" then
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 3
	Lighting.GeographicLatitude = 0
	Lighting.Ambient = Color3.fromRGB(70, 70, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
	Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	Lighting.FogColor = Color3.fromRGB(192, 192, 192)
	Lighting.FogStart = 0
	Lighting.FogEnd = 100000
end
return string.format("ClockTime %.1f Brightness %.1f Diffuse %.2f Specular %.2f Fog %d-%d", Lighting.ClockTime, Lighting.Brightness, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.FogStart, Lighting.FogEnd)
