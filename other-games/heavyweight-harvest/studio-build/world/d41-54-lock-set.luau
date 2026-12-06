assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-54-lock-set.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- The play lock (Game Master decision 5): free (unset, or older than 600 s) -> set ServerStorage.DevPlayLock = "world-builder <os.time()>". Returns the state it found.
local SS = game:GetService("ServerStorage")
local lock = SS:GetAttribute("DevPlayLock")
if type(lock) == "string" then
	local t = tonumber(string.match(lock, "(%d+)%s*$"))
	if t and os.time() - t < 600 then
		return "LOCKED by " .. lock .. " (age " .. (os.time() - t) .. " s): wait 2 minutes and look again"
	end
end
SS:SetAttribute("DevPlayLock", "world-builder " .. os.time())
return "lock taken: " .. tostring(SS:GetAttribute("DevPlayLock")) .. " (found: " .. tostring(lock) .. ")"
