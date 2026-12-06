assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-112-session-start-cards.luau (world-builder, giant-pumpkin v2 drop 4.1 card-frames run, report 148; Edit via execute_luau)
-- The start of a card-frame play session as ONE call: the play lock (Game Master decision 5: free = unset or 600 s old or more), the dev season clock and the returning player's seed (the walkthrough's
-- DevSeedJson: tutorialStep 6, 2000 coins, a record of 6 harvests). The three go on ServerStorage and nothing else is touched. d41-115 takes all three off after the session. Refuses, and changes nothing,
-- when the lock is fresh or when a Dev attribute that is not mine is already on ServerStorage (wait 2 minutes and look again).
--   CLOCK 1795262400 = Sat 21 Nov 2026 12:00:00 UTC: the Finale card (everyday dressing, the giants at their biggest)
--   CLOCK 1794312000 = Tue 10 Nov 2026 12:00:00 UTC: the Field card (everyday dressing, the giants earlier in the season)
--   CLOCK 1795867200 = Sat 28 Nov 2026 12:00:00 UTC: the finale's own day, six hours before finaleAt (the giants at 15.0 to 19.5 studs wide; added for the fifth session)
-- (These notes were added after the first sessions, which ran the text without them. The Field session ran the code with the next line's number replaced by 1794312000, the fifth session with 1795867200,
-- and nothing else changed.)
local CLOCK = 1795262400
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
SS:SetAttribute("DevPlayLock", "world-builder " .. os.time())
SS:SetAttribute("DevSeasonClock", CLOCK)
SS:SetAttribute("DevSeedJson", SEED)
return "lock taken: " .. tostring(SS:GetAttribute("DevPlayLock")) .. " (found: " .. tostring(lock) .. "); DevSeasonClock " .. CLOCK .. " (" .. os.date("!%a %d %b %Y %H:%M:%S", CLOCK) .. " UTC); DevSeedJson set (" .. #SEED .. " characters)"
