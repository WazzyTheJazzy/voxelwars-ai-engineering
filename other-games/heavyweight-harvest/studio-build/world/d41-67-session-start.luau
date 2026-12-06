assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-67-session-start.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- d41-54 (take the play lock) and d41-62 (set the dev clock) as ONE call, for the capture sessions after the first: the lock is taken only when it is free (unset, or 600 s old or more: Game Master
-- decision 5), the dev clock only when no Dev attribute that is not mine is on ServerStorage. d41-63 undoes both after the session. Returns what it did, or why it did nothing (wait 2 minutes, look again).
--   CLOCK 1792773600 = Fri 23 Oct 2026 16:40:00 UTC: opening day, the field open, the everyday dressing, no evening
--   CLOCK 1792772400 = Fri 23 Oct 2026 16:20:00 UTC: Golden Hour (the evening runs to 16:27:30)
local CLOCK = 1792773600 -- (report 141: the weigh-in and Grow sessions ran with this line, the Evening session with 1792772400; report 145: the D 14 capture and the verification session with this line)
local SS = game:GetService("ServerStorage")
local lock = SS:GetAttribute("DevPlayLock")
if type(lock) == "string" then
	local t = tonumber(string.match(lock, "(%d+)%s*$"))
	if t and os.time() - t < 600 then
		return "LOCKED by " .. lock .. " (age " .. (os.time() - t) .. " s): nothing changed; wait 2 minutes and look again"
	end
end
local other = {}
for k, v in SS:GetAttributes() do
	if string.sub(k, 1, 3) == "Dev" and k ~= "DevPlayLock" then
		table.insert(other, k .. "=" .. tostring(v))
	end
end
if #other > 0 then
	return "Dev attributes already on ServerStorage (not mine): " .. table.concat(other, ", ") .. "; nothing changed"
end
SS:SetAttribute("DevPlayLock", "world-builder " .. os.time())
SS:SetAttribute("DevSeasonClock", CLOCK)
return "lock taken: " .. tostring(SS:GetAttribute("DevPlayLock")) .. " (found: " .. tostring(lock) .. "); DevSeasonClock " .. CLOCK .. " (" .. os.date("!%a %d %b %Y %H:%M:%S", CLOCK) .. " UTC)"
