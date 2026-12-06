assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 04: report 243 ISSUES #9, the punch card's holes at four.
-- The four holes were 28.8 px at 844x390 (40 with three). FairCard.applyHoleLayout (the init rule of handoff 243b 3.1) gives every
-- GuiObject under CardGui its Size<Card.Holes> attribute, so the card itself carries the pair: Size3 is today's value (a dark server
-- never moves) and Size4 makes the whole card larger while keeping its proportions, so the title, the line and the holes scale with it.
-- Measured on clones at the four-hole layout (everything fits, every title and line): 844x390 card 285x84 -> 330x97, hole 28.8 -> 33.3 px;
-- 667x375 267x78 -> 293x86, hole 26.9 -> 29.6; 640x360 256x75 -> 282x83, 25.8 -> 28.4; 1920x1080 stays at its 360x106 maximum (36.3).
-- The width stays at or under 0.44 of the safe width, so FromPosition (X -0.45) still hides the card fully before its slide-in.
-- Attributes only (the Punch frame's own Size is untouched); idempotent.
local punch = game:GetService("StarterGui").CardGui.Punch
punch:SetAttribute("Size3", UDim2.new(0.4, 0, 0.27, 0))
punch:SetAttribute("Size4", UDim2.new(0.44, 0, 0.33, 0))
return string.format("Punch Size %s | Size3 %s | Size4 %s", tostring(punch.Size), tostring(punch:GetAttribute("Size3")), tostring(punch:GetAttribute("Size4")))
