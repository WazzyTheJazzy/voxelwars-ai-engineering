-- d41-133-play-server-season-clock.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; execute_luau with datamodel_type "Server" in a play session started under ServerStorage.DevPlayLock)
-- The live season clock (DevHooks Season Clock <unix>, Main's Studio-only hook): CLOCK is the season time the server clock reads from now on (it keeps counting in real time). Runs, each with the one CLOCK line's
-- value replaced and nothing else changed: the first Hub session 1792324800 (Sun 18 Oct 2026 12:00:00 UTC, before the season opens, so no Hub grower walks a rota trip: the answer "clock 1792324800 offset 126851");
-- the Lantern Night phase of the fourth session 1793477310 (Sat 31 Oct 2026 20:08:30 UTC) and then 1792973310 (Mon 26 Oct 2026 00:08:30 UTC); the late-season session 1795265975 (Sat 21 Nov 2026 12:59:35 UTC,
-- 25 s before the 13:00 tends of Rosie and Mabel) and then 1795348800 (Sun 22 Nov 2026 12:00:00 UTC, the next UTC day, so that the player's first tend of that day is available again). Each also printed the
-- machine's clock after the answer ("; machine now <unix>"), added from the fourth session on. The seventh session (the second Lantern Night run, d41-156 and d41-158) ran it with 1793477310, then 1792973310, then
-- 1793019575 (Mon 26 Oct 2026 12:59:35 UTC, 25 s before the 13:00 tend of d41-158). All eight jumps of this ad-capture run, in order: 1792324800, 1793477310, 1792973310, 1795265975, 1795348800, 1793477310, 1792973310,
-- 1793019575. The text below is the first run's.
local CLOCK = 1792324800
local hooks = game:GetService("ServerStorage"):WaitForChild("DevHooks", 5)
if hooks == nil then
	return "no ServerStorage.DevHooks"
end
return tostring(hooks:Invoke("Season", "Clock", CLOCK))
