assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-129-session-start-ads.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau)
-- The start of an ad-capture play session as ONE call: the play lock (Game Master decision 5: free = unset or 600 s old or more), the dev season clock (CLOCK, or none when it is nil) and the returning player's seed
-- (SEED: the walkthrough's DevSeedJson; or, for the weigh-off session, CEREMONY = true: the same plus a young ripe patch slot and goldenDone so that the harvest is a plain, light pumpkin that cannot beat a fair
-- grower and so keeps every player name off the podium and out of the host's lines). The attributes go on ServerStorage and nothing else is touched. d41-130 takes them off after the session. Refuses, and changes
-- nothing, when the lock is fresh or when a Dev attribute that is not mine is already on ServerStorage (wait 2 minutes and look again).
-- Clocks used by the sessions (UTC): 1794312000 = Tue 10 Nov 2026 12:00:00 (the Hub and the earlier field); 1795262400 = Sat 21 Nov 2026 12:00:00 (the late field, 1 h before Rosie's and Mabel's 13:00 tend);
-- 1792973310 = Mon 26 Oct 2026 00:08:30 (a Lantern Night, 60 s into its evening). The text below is the first session's; the other sessions ran it with the next lines' values replaced as the session log in report 155
-- (section 3) says: sessions 2, 3, 4 and 7 with CLOCK = nil (the real clock, before the season opens; the Lantern Night clocks were set live afterwards, d41-133) and the Hub seed; session 5 (the weigh-off) with CLOCK = nil
-- and CEREMONY = true, preceded by a wait line (`while os.time() < 1792200026 and os.clock() - waitStart < 60 do task.wait(0.2) end`, before the lock is read) so that the lock was taken 124 s before the boundary
-- 1792200150 and stood no longer than needed. The late-season session 6 used d41-149 instead.
local CLOCK = 1794312000
local CEREMONY = false
local SEED = '{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}'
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
if CEREMONY then
	local now = os.time()
	SEED = string.format('{"tutorialStep":6,"coins":2000,"goldenDone":true,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"slots":{"s1":{"crop":"patch","plantedAt":%d,"growthSec":60,"accruedAt":%d}}}', now - 600, now)
end
SS:SetAttribute("DevPlayLock", "world-builder " .. os.time())
if CLOCK then
	SS:SetAttribute("DevSeasonClock", CLOCK)
end
SS:SetAttribute("DevSeedJson", SEED)
return "lock taken: " .. tostring(SS:GetAttribute("DevPlayLock")) .. " (found: " .. tostring(lock) .. "); DevSeasonClock " .. tostring(CLOCK) .. (if CLOCK then " (" .. os.date("!%a %d %b %Y %H:%M:%S", CLOCK) .. " UTC)" else "") .. "; DevSeedJson set (" .. #SEED .. " characters, ceremony " .. tostring(CEREMONY) .. "); os.time " .. os.time()
