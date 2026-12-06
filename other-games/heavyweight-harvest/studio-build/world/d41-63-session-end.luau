assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-63-session-end.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- End of a capture session: remove the DevSeasonClock that d41-62 set (only when its value is one of mine), clear ServerStorage.DevPlayLock if it is mine, list what is left. Edit only: a Studio still in
-- play refuses the call, which is the point (stop play first, never leave a session running).
local MINE = { [1792773600] = "16:40 open", [1792772400] = "16:20 Golden Hour" }
local SS = game:GetService("ServerStorage")
local out = {}
local clock = SS:GetAttribute("DevSeasonClock")
if type(clock) == "number" and MINE[clock] then
	SS:SetAttribute("DevSeasonClock", nil)
	table.insert(out, "DevSeasonClock " .. clock .. " (" .. MINE[clock] .. ") removed")
elseif clock ~= nil then
	table.insert(out, "DevSeasonClock " .. tostring(clock) .. " is not mine, left alone")
else
	table.insert(out, "no DevSeasonClock on ServerStorage")
end
local lock = SS:GetAttribute("DevPlayLock")
if type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder" then
	SS:SetAttribute("DevPlayLock", nil)
	table.insert(out, "play lock cleared (was " .. lock .. ")")
else
	table.insert(out, "play lock is not mine, left alone: " .. tostring(lock))
end
local left = {}
for k, v in SS:GetAttributes() do
	table.insert(left, k .. "=" .. tostring(v))
end
table.insert(out, "ServerStorage attributes now: " .. (if #left == 0 then "none" else table.concat(left, ", ")))
for _, svc in { "Workspace", "ReplicatedStorage", "Lighting", "StarterGui", "StarterPlayer", "ServerScriptService" } do
	local s = game:GetService(svc)
	local devs = {}
	for k in s:GetAttributes() do
		if string.sub(k, 1, 3) == "Dev" then
			table.insert(devs, k)
		end
	end
	if #devs > 0 then
		table.insert(out, svc .. " carries Dev attributes: " .. table.concat(devs, ", "))
	end
end
local stray = {}
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then
		table.insert(stray, c.Name)
	end
end
table.insert(out, "Workspace WB* leftovers: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
return table.concat(out, "\n")
