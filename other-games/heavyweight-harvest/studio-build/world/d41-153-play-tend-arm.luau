-- d41-153-play-tend-arm.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; CLIENT datamodel): arm the player's own tend 11 s after this call (WB.ownTend from d41-150) and say when, for the timed burst capture.
-- Result: "own tend armed: machine now 1792200326.934; it fires at about 1792200338.534"; the tend log read "moved beside the TendAnchor 116, 2.5, -142 and fired Season_Tend at server time 1792200338.58".
local WB = _G.WB155
local du = DateTime.now().UnixTimestampMillis / 1000
WB.tendLog = nil
task.delay(11, function()
	WB.tendLog = WB.ownTend()
end)
return string.format("own tend armed: machine now %.3f; it fires at about %.3f (11 s + 0.6 s for the move); server now %.3f", du, du + 11.6, workspace:GetServerTimeNow())
