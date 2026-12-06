assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-70-play-evening-state-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; CLIENT datamodel of the Golden Hour play session (DevSeasonClock 1792772400); READ ONLY)
-- What the client has at Golden Hour: the ReplicatedStorage attributes (the season and event clock: FairEvent 1 until 16:27:30), Lighting and its effects, and the sun's direction (d41-70's last line
-- was run inline in the next call: sun direction (-0.91, 0.37, 0.20), elevation 22 degrees, so the sun is low in the west-south-west).
-- (The first run of this read failed on Atmosphere.Enabled, which does not exist; the pcall around every property is the corrected text.)
local out = {}
local RS = game:GetService("ReplicatedStorage")
local keys = {}
for k, v in RS:GetAttributes() do
	if not (string.find(k, "^Stock_") or string.find(k, "^Prize") or string.find(k, "^Week") or string.find(k, "^Podium")) then
		table.insert(keys, k .. "=" .. tostring(v))
	end
end
table.sort(keys)
table.insert(out, "RS: " .. table.concat(keys, " "))
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.2f Brightness %.2f Ambient %s Outdoor %s", L.ClockTime, L.Brightness, tostring(L.Ambient), tostring(L.OutdoorAmbient)))
for _, c in L:GetChildren() do
	local props = {}
	for _, p in { "Enabled", "TintColor", "Brightness", "Contrast", "Saturation", "Intensity", "Spread", "Density", "Offset", "Haze", "Glare", "Color" } do
		local ok, v = pcall(function() return (c :: any)[p] end)
		if ok then table.insert(props, p .. "=" .. tostring(v)) end
	end
	table.insert(out, c.Name .. " (" .. c.ClassName .. ") " .. table.concat(props, " "))
end
local attrs = {}
for k, v in workspace:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
table.insert(out, "Workspace attrs: " .. table.concat(attrs, " "))
local sd = L:GetSunDirection()
table.insert(out, string.format("sun direction (%.2f, %.2f, %.2f) elevation %.1f deg", sd.X, sd.Y, sd.Z, math.deg(math.asin(sd.Y))))
return table.concat(out, "\n"):sub(1, 3500)
