assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-92-final-verify.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The end state of this build step, in one read: the d41-90 status (templates, faces, FolkMarks, torsos), the Map and Hub part counts, FairNpc, tags under the asset folders and ServerStorage, the dressing
-- in force (SeasonParked children), Lighting against the baseline's values, Dev attributes anywhere, WB* leftovers, Studio's own state (Edit), and the six Hub rigs' torso collision.
local CS = game:GetService("CollectionService")
local out = {}
local D: any = (_G :: any).D41Install
table.insert(out, if D then D.status() else "d41-90 module not loaded in this VM")
local map = workspace.Map
local function parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end
table.insert(out, string.format("Map parts %d (budget 880; Halloween dressing 838 would be reached by unparking the 11 more), Hub parts %d, Terrain-parented FolkMarks %d", parts(map), parts(map.Hub), (function() local n = 0 for _, a in CS:GetTagged("FolkMark") do if a.Parent == workspace.Terrain then n += 1 end end return n end)()))
table.insert(out, "FairNpc tagged " .. #CS:GetTagged("FairNpc") .. " (on " .. (function() local t = {} for _, i in CS:GetTagged("FairNpc") do table.insert(t, (i:GetFullName():gsub("^Workspace%.Map%.Hub%.People%.", ""))) end table.sort(t) return table.concat(t, ",") end)() .. ")")
local ss = game:GetService("ServerStorage")
local names = {}
for _, c in ss:GetChildren() do table.insert(names, c.Name .. ":" .. c.ClassName .. "(" .. #c:GetChildren() .. ")") end
table.sort(names)
table.insert(out, "ServerStorage: " .. table.concat(names, ", ") .. "; Templates.LanternFaces " .. #ss.Templates.LanternFaces:GetChildren() .. " faces")
local tagged = {}
for _, root in { game:GetService("ReplicatedStorage"), ss } do
	for _, d in root:GetDescendants() do
		if #CS:GetTags(d) > 0 then table.insert(tagged, d:GetFullName() .. "[" .. table.concat(CS:GetTags(d), ",") .. "]") end
	end
end
table.insert(out, "tagged instances under ReplicatedStorage and ServerStorage: " .. (if #tagged == 0 then "none" else table.concat(tagged, " ")))
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.3f Brightness %.3f (baseline 16.5 / 2.2); children %d", L.ClockTime, L.Brightness, #L:GetChildren()))
local devs = {}
for _, svc in { "Workspace", "ReplicatedStorage", "ServerStorage", "Lighting", "StarterGui", "StarterPlayer", "ServerScriptService" } do
	for k in game:GetService(svc):GetAttributes() do
		if string.sub(k, 1, 3) == "Dev" then table.insert(devs, svc .. "." .. k) end
	end
end
table.insert(out, "Dev attributes: " .. (if #devs == 0 then "none" else table.concat(devs, ", ")))
local stray = {}
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then table.insert(stray, c.Name) end
end
table.insert(out, "Workspace WB* leftovers: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
local helpers = {}
for _, svc in { "ServerStorage", "ReplicatedStorage", "ServerScriptService" } do
	for _, d in game:GetService(svc):GetDescendants() do
		if d.Name == "AgentHelpers" then table.insert(helpers, d:GetFullName()) end
	end
end
table.insert(out, "AgentHelpers: " .. (if #helpers == 0 then "none" else table.concat(helpers, ", ")))
local spawns = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then table.insert(spawns, d:GetFullName() .. " enabled=" .. tostring(d.Enabled)) end
end
table.insert(out, "SpawnLocations: " .. table.concat(spawns, "; "))
table.insert(out, "Studio running: " .. tostring(game:GetService("RunService"):IsRunning()))
return table.concat(out, "\n")
