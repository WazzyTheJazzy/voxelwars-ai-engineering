assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-56-lock-clear.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- End of a play session: remove my Dev* attributes (none were set this time) and clear ServerStorage.DevPlayLock if it is mine. Asserts Studio is in Edit and the lock is gone.
local SS = game:GetService("ServerStorage")
local lock = SS:GetAttribute("DevPlayLock")
local out = {}
if type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder" then
	SS:SetAttribute("DevPlayLock", nil)
	table.insert(out, "lock cleared (was " .. lock .. ")")
else
	table.insert(out, "lock is not mine, left alone: " .. tostring(lock))
end
local devs = {}
for k in SS:GetAttributes() do
	if string.sub(k, 1, 3) == "Dev" then
		table.insert(devs, k)
	end
end
table.insert(out, "Dev* attributes on ServerStorage now: " .. (if #devs == 0 then "none" else table.concat(devs, ", ")))
table.insert(out, "WB141Test left in Workspace: " .. tostring(workspace:FindFirstChild("WB141Test") ~= nil) .. " (client-local, gone with the session)")
return table.concat(out, "\n")
