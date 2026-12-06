assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 7 (READ ONLY): the counts the report quotes (parts and lights per Map folder, the spawn, base Lighting, tags with their attributes).
-- Run through execute_luau (Edit) after the plate inset and the cleanup. Writes nothing.
local CollectionService = game:GetService("CollectionService")
local out = {}
for _, zone in ipairs(workspace.Map:GetChildren()) do
	local parts, lights, unanchored = 0, 0, 0
	for _, d in ipairs(zone:GetDescendants()) do
		if d:IsA("BasePart") then
			parts += 1
			if not d.Anchored then
				unanchored += 1
			end
		elseif d:IsA("Light") then
			lights += 1
		end
	end
	out[#out + 1] = string.format("Map/%s: %d BaseParts, %d lights, %d unanchored", zone.Name, parts, lights, unanchored)
end
local spawns = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		spawns[#spawns + 1] = string.format("%s at %s Enabled=%s Neutral=%s", d:GetFullName(), tostring(d.Position), tostring(d.Enabled), tostring(d.Neutral))
	end
end
out[#out + 1] = "SpawnLocations: " .. table.concat(spawns, "; ")
local L = game:GetService("Lighting")
local function rgb(c)
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
out[#out + 1] = string.format("Lighting (untouched): ClockTime %.1f, Brightness %.2f, Ambient %s, OutdoorAmbient %s", L.ClockTime, L.Brightness, rgb(L.Ambient), rgb(L.OutdoorAmbient))
local summary = {}
for _, tag in ipairs({ "Booth", "CameraPoint", "CrowdFan", "CrowdField", "AgentMarker", "HeadlineScreen" }) do
	local tagged = CollectionService:GetTagged(tag)
	local idx = {}
	for _, inst in ipairs(tagged) do
		local v = inst:GetAttribute("BoothIndex")
		if v ~= nil then
			idx[#idx + 1] = v
		end
	end
	table.sort(idx)
	local lo, hi = idx[1], idx[#idx]
	summary[#summary + 1] = string.format("%s=%d%s", tag, #tagged, lo and string.format(" (BoothIndex %s..%s on %d)", tostring(lo), tostring(hi), #idx) or "")
end
out[#out + 1] = "tags: " .. table.concat(summary, "; ")
return table.concat(out, "\n")
