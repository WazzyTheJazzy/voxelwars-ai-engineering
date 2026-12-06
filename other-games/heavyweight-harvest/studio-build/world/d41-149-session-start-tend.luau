assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-149-session-start-tend.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau)
-- The start of the late-season play session ("One free giant, all autumn"): d41-129's lock, DevSeasonClock 1795262400 (Sat 21 Nov 2026 12:00:00 UTC) and a returning player's DevSeedJson that also carries a PLANTED PRIZE
-- on day 28 (the walkthrough's seed plus a season block: id 1 (Prize Pumpkin Season), startDay 20750 (Sat 24 Oct), 14,500 lbs, tendDays 28, lastTendDay and accruedDay 20777 (Fri 20 Nov), tendsToday 1,
-- lastTendAt on 20 Nov 14:00 UTC, the plain face), so that today's first tend is available and adds dayGain(29) = 760 lbs and crosses Gold (15,000). The seed fields are the ones SeasonService reads
-- (PlayerSchema's season block: id, startDay, lbs, accruedDay, tendDays, lastTendDay, tendsToday, lastTendAt, face, finaleAt, finaleLbs). d41-130 takes the three attributes off after the session.
-- Refuses, and changes nothing, when the lock is fresh or when a Dev attribute that is not mine is already on ServerStorage.
local CLOCK = 1795262400
local LAST_TEND_AT = 1795262400 - 86400 + 7200 -- Fri 20 Nov 14:00 UTC
local SEED = string.format('{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"season":{"id":1,"startDay":20750,"lbs":14500,"accruedDay":20777,"tendDays":28,"lastTendDay":20777,"tendsToday":1,"lastTendAt":%d,"face":0,"finaleAt":0,"finaleLbs":0}}', LAST_TEND_AT)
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
return "lock taken: " .. tostring(SS:GetAttribute("DevPlayLock")) .. " (found: " .. tostring(lock) .. "); DevSeasonClock " .. CLOCK .. " (" .. os.date("!%a %d %b %Y %H:%M:%S", CLOCK) .. " UTC); DevSeedJson set (" .. #SEED .. " characters, planted Prize 14,500 lbs, 28 tend-days); os.time " .. os.time()
