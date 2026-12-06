assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-159-final-verify-ads.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau; READ ONLY)
-- The end state of the ad-capture run in one read, the same checks as d41-92 without its d41-90 module call: the Map and Hub part counts, FairNpc and FolkMark tags, Lighting against the baseline's values, Dev
-- attributes anywhere, WB* leftovers in Workspace, AgentHelpers, the SpawnLocations and Studio's own state. The run added no part, tag or script, so the counts are those of report 148's end state (Map 827, Hub 199,
-- FairNpc 6, FolkMark 79 with 14 on Terrain, Lighting 16.5 / 2.2, one enabled SpawnLocation).
local CS = game:GetService("CollectionService")
local out = {}
local map = workspace.Map
local function parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local onTerrain = 0
for _, a in CS:GetTagged("FolkMark") do
	if a.Parent == workspace.Terrain then
		onTerrain += 1
	end
end
table.insert(out, string.format("os.time %d; Map parts %d, Hub parts %d; FairNpc tagged %d; FolkMark tagged %d (%d on Terrain)", os.time(), parts(map), parts(map.Hub), #CS:GetTagged("FairNpc"), #CS:GetTagged("FolkMark"), onTerrain))
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.3f Brightness %.3f (baseline 16.5 / 2.2); children %d", L.ClockTime, L.Brightness, #L:GetChildren()))
local devs = {}
for _, svc in { "Workspace", "ReplicatedStorage", "ServerStorage", "Lighting", "StarterGui", "StarterPlayer", "ServerScriptService" } do
	for k in game:GetService(svc):GetAttributes() do
		if string.sub(k, 1, 3) == "Dev" then
			table.insert(devs, svc .. "." .. k)
		end
	end
end
table.insert(out, "Dev attributes: " .. (if #devs == 0 then "none" else table.concat(devs, ", ")))
local stray = {}
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then
		table.insert(stray, c.Name)
	end
end
table.insert(out, "Workspace WB* leftovers: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
local helpers = {}
for _, svc in { "ServerStorage", "ReplicatedStorage", "ServerScriptService" } do
	for _, d in game:GetService(svc):GetDescendants() do
		if d.Name == "AgentHelpers" then
			table.insert(helpers, d:GetFullName())
		end
	end
end
table.insert(out, "AgentHelpers: " .. (if #helpers == 0 then "none" else table.concat(helpers, ", ")))
local spawns = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then
		table.insert(spawns, d:GetFullName() .. " enabled=" .. tostring(d.Enabled))
	end
end
table.insert(out, "SpawnLocations: " .. table.concat(spawns, "; "))
table.insert(out, "DevPlayLock: " .. tostring(game:GetService("ServerStorage"):GetAttribute("DevPlayLock")))
table.insert(out, "Studio running: " .. tostring(game:GetService("RunService"):IsRunning()))
return table.concat(out, "\n")
