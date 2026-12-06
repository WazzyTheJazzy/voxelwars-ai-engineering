assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-62-session-clock-set.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau)
-- Capture session set-up, after d41-54 took the play lock: ServerStorage.DevSeasonClock = CLOCK (Unix seconds) for the session. Refuses when the lock is not mine, or when a Dev attribute that is not mine is
-- already on ServerStorage (another builder's session set-up). d41-63 removes it again.
--   CLOCK 1792773600 = Fri 23 Oct 2026 16:40:00 UTC: opening day, the field open, the everyday dressing, no evening (report 140's session 1)
--   CLOCK 1792772400 = Fri 23 Oct 2026 16:20:00 UTC: Golden Hour (the evening runs to 16:27:30)
local CLOCK = 1792773600
local SS = game:GetService("ServerStorage")
local lock = SS:GetAttribute("DevPlayLock")
assert(type(lock) == "string" and string.sub(lock, 1, 13) == "world-builder", "the play lock is not mine: " .. tostring(lock))
local other = {}
for k, v in SS:GetAttributes() do
	if string.sub(k, 1, 3) == "Dev" and k ~= "DevPlayLock" then
		table.insert(other, k .. "=" .. tostring(v))
	end
end
assert(#other == 0, "Dev attributes already on ServerStorage (not mine): " .. table.concat(other, ", "))
SS:SetAttribute("DevSeasonClock", CLOCK)
return "DevSeasonClock set to " .. CLOCK .. " (" .. os.date("!%a %d %b %Y %H:%M:%S", CLOCK) .. " UTC); lock " .. lock
