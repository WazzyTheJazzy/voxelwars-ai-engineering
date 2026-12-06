assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-158-play-rosie-tend-small.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel; the Lantern Night session's last part)
-- A grower's tend while her giant is still small: the late-season grower tend (Rosie, 13:00 on Sat 21 Nov, a 16.7-stud giant) showed no splash at all, because GrowerBeds bursts WaterSplash at the soil's top centre, under
-- the giant's body, and the drops (3-8 studs high) and mist (2 studs wide) stay inside anything wider than about 7 studs. Here the same tend at Mon 26 Oct 13:00 UTC (Halloween week, her giant 5.9 studs wide, the
-- lantern face on), seen from the walk near her bed (Bed 4 at (116, -165); she stands at T4W (102, -165) from round time 57 s on): the camera is set here, then the live season clock is jumped to 12:59:35 (d41-133's
-- hook, CLOCK 1793019575) and the burst capture runs in the background across 13:00:00 (25 s after the jump).
local WB = _G.WB155
local out = {}
table.insert(out, WB.round(300))
table.insert(out, WB.look(Vector3.new(110, 2.8, -147.5), Vector3.new(114, 4.6, -164), 42))
return table.concat(out, "\n") .. "\n" .. WB.people()
