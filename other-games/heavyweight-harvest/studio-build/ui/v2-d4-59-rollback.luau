assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117): ROLLBACK for chunks 53 and 54 (written, NOT RUN). Puts the six bed signs back to file 17's compact layout and the
-- arch sign's corner back to its default name. Values are the ones chunk 52a recorded before the writes (the shipped state). One execute_luau call, Edit.
--   Panel and PanelShadow Size Y 0.8667 -> 0.7833 (Position unchanged)
--   OwnerLabel  TextSize 76 -> 72, Position Y 0.0708 -> 0.075, Size 0.9167 x 0.64 -> 0.9 x 0.6
--   DaysLabel   TextSize 44 -> 46, Position Y 0.7125 -> 0.625, Size 0.9167 x 0.1917 -> 0.9 x 0.1917
--   Entrance.ArchSign.SignGui.Panel.Corner -> UICorner
-- (To keep the 76 px layout but show every one of the 38 characters of "Sophisticated_Gardener's Prize Pumpkin", set only OwnerLabel.TextSize to 56 on the six signs: it holds all of
--  them in two lines (chunk 50m) at 0.74 of the letter height.)
local ff = workspace.Map.FestivalField
for k = 1, 6 do
	local g = ff.PrizeBeds["Bed" .. k].BedSign.SignGui
	assert(g.OwnerLabel.TextSize == 76 and g.DaysLabel.TextSize == 44, "Bed" .. k .. " sign is not in the finisher's layout")
end
for k = 1, 6 do
	local g = ff.PrizeBeds["Bed" .. k].BedSign.SignGui
	g.Panel.Size = UDim2.new(0.9333, 0, 0.7833, 0)
	g.PanelShadow.Size = UDim2.new(0.9333, 0, 0.7833, 0)
	g.OwnerLabel.TextSize = 72
	g.OwnerLabel.Position = UDim2.new(0.5, 0, 0.075, 0)
	g.OwnerLabel.Size = UDim2.new(0.9, 0, 0.6, 0)
	g.DaysLabel.TextSize = 46
	g.DaysLabel.Position = UDim2.new(0.5, 0, 0.625, 0)
	g.DaysLabel.Size = UDim2.new(0.9, 0, 46 / 240, 0)
end
local corner = ff.Entrance.ArchSign.SignGui.Panel:FindFirstChild("Corner")
assert(corner and corner:IsA("UICorner"), "the arch sign's corner is not named Corner")
corner.Name = "UICorner"
return "rolled back: six bed signs to 72 / 46 and file 17's boxes; arch corner named UICorner"
