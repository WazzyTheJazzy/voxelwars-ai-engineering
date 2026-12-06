assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 20: a follow-up to file 19. The stall card is now
-- always its bar-showing size, 104 x 177 at 667x375 (was 107.5 x 183 while the stall's bar hid), so UntilLabel's box (0.94 of
-- the card, 97.8 px) no longer held "Until Fri 12:00 PM" at 14 px (98 px; v2-d4-98 pass 4, 1 problem). UntilLabel widens to
-- 0.98 of the card (101.9 px at 667x375, 107.1 px at 844x390), still centred (AnchorPoint 0.5, 0). Together with the handoff's
-- format change (minutes only when not zero: "Until Fri 4 PM", "Until Sat 12 AM" 86 px, "Until Fri 9:30 PM" 91 px; the old
-- "Until Sat 12:00 AM" for UTC+8 players was 103 px), every sale-end string fits at 14 px on both phones (v2-d4-00w).
-- One execute_luau call, Edit. Refuses to run twice.
local label = game:GetService("StarterGui").StallGui.Stall.Cards.RowTemplate.UntilLabel
assert(math.abs(label.Size.X.Scale - 0.94) < 0.001, "UntilLabel already widened")
label.Size = UDim2.new(0.98, 0, label.Size.Y.Scale, label.Size.Y.Offset)
return "UntilLabel Size " .. tostring(label.Size) .. ", AnchorPoint " .. tostring(label.AnchorPoint) .. ", Position " .. tostring(label.Position)
