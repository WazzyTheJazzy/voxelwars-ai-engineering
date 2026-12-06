assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-173-final-verify-edge.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; READ ONLY apart from the in-memory snapshot D4Inv.take("final"); needs _G.D41Install and _G.D4Inv)
-- The end state in one read: the install's status (83 marks, torsos, hats, people, faces), a whole-Map inventory count of the applied world (4,190 baseline entries + the 67 attachments under Map floor parts = 4,257 expected),
-- the dressing in force (ServerStorage.SeasonParked children: 14 in "preopen"), Lighting against the baseline's values, Dev attributes anywhere, WB* leftovers in Workspace, AgentHelpers, the SpawnLocations, the play lock and
-- Studio's own state.
local D: any = (_G :: any).D41Install
local I: any = (_G :: any).D4Inv
assert(D and I, "load d41-90 and d4-63 first")
local SS = game:GetService("ServerStorage")
local out = {}
table.insert(out, D.status())
table.insert(out, "inventory of the applied world: " .. I.take("final"))
local parked = SS:FindFirstChild("SeasonParked")
table.insert(out, "ServerStorage.SeasonParked children: " .. tostring(parked and #parked:GetChildren() or "none") .. " (14 in the preopen dressing)")
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.3f Brightness %.3f (baseline 16.5 / 2.2); children %d", L.ClockTime, L.Brightness, #L:GetChildren()))
local devs = {}
for _, svc in { "Workspace", "ReplicatedStorage", "ServerStorage", "Lighting", "StarterGui", "StarterPlayer", "ServerScriptService" } do
	for k, v in game:GetService(svc):GetAttributes() do
		if string.sub(k, 1, 3) == "Dev" then
			table.insert(devs, svc .. "." .. k .. "=" .. string.sub(tostring(v), 1, 30))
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
table.insert(out, "os.time " .. os.time() .. "; DevPlayLock: " .. tostring(SS:GetAttribute("DevPlayLock")))
table.insert(out, "Studio running: " .. tostring(game:GetService("RunService"):IsRunning()))
return table.concat(out, "\n")
