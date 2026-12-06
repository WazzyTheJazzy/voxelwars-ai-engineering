-- d41-164-play-tend-rosie-look.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel of the late-season session (S6, lock 1792200266, clock 1795262400); needs _G.WB155 from d41-127; no place assert: it writes nothing)
-- The call that framed Rosie's giant for the "5a/5b" frames: the log of the own tend that had been armed before it (WB.tendLog, d41-153), the camera on the walk's north side looking at her giant, the round time
-- (300 s: Rosie at her bed), the player's own Prize model's weight and size, and the people's states. The live season clock was moved to Sat 21 Nov 12:59:35 UTC (d41-133, CLOCK 1795265975) by the Server call 3 s
-- AFTER this one, so that the growers' 13:00 tend ran under this camera; the burst capture "t2" followed 7 s after that.
-- Saved after the run in the closing pass of this report; the call is as sent.
local WB = _G.WB155
local out = { tostring(WB.tendLog) }
table.insert(out, WB.look(Vector3.new(128, 3.6, -146), Vector3.new(112, 7.5, -165), 56))
table.insert(out, WB.round(300))
local RS = game:GetService("ReplicatedStorage")
local own = workspace.Runtime.Prize:GetChildren()[1]
local lbs = own and own:GetAttribute("Lbs")
table.insert(out, "own Prize: " .. tostring(own and own.Name) .. " Lbs attr " .. tostring(lbs) .. " bbox " .. (if own then tostring(select(2, own:GetBoundingBox())) else "?"))
table.insert(out, WB.people())
return table.concat(out, "\n")
