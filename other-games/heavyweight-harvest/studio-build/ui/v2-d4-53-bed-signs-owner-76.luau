assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), chunk 53 (Edit): decision 16 #4 / 17 #4. The six BedSigns now stand 0.5 stud higher (centre y 2),
-- so the BedWalk hides at most the bottom 20 of the sign's 240 canvas rows from any player (raycast, chunk 50k: rows 0-220 are seen from every pose) instead of the
-- bottom 32-50 that file 17 worked around. The owner line goes back to 76 px; the days line carries the medal now ("Tended 34 days · Champion" is 452 px at 46 and is
-- cut in the 432 px label; it is 428 px at 44) so it gets 44 px. Same layout on all six signs (they were identical):
--   Panel and PanelShadow height 0.7833 -> 0.8667 (canvas rows 12-200 -> 12-220, the shadow 16-224); positions unchanged (the wood band below is 20 rows, as in file 11)
--   OwnerLabel  TextSize 72 -> 76; Position Y 0.075 -> 0.0708 (row 17); Size 0.9 x 0.6 -> 0.9167 x 0.64 (440 x 153.6 px: two lines of 76 need 152, the 144 px box held one)
--   DaysLabel   TextSize 46 -> 44; Position Y 0.625 -> 0.7125 (row 171); Size 0.9 x 0.1917 -> 0.9167 x 0.1917 (440 x 46 px)
-- Only SurfaceGui GuiObject layout and TextSize change: no Text, no Visible, no name, no parent, no script. One execute_luau call, Edit. Refuses to run twice.
local ff = workspace.Map.FestivalField
local PANEL_H = 208 / 240
local out = {}
for k = 1, 6 do
	local g = ff.PrizeBeds["Bed" .. k].BedSign.SignGui
	assert(g.OwnerLabel.TextSize == 72 and g.DaysLabel.TextSize == 46 and math.abs(g.Panel.Size.Y.Scale - 188 / 240) < 0.001, "Bed" .. k .. " sign is not in the shipped (file 17) layout")
end
for k = 1, 6 do
	local g = ff.PrizeBeds["Bed" .. k].BedSign.SignGui
	g.Panel.Size = UDim2.new(g.Panel.Size.X.Scale, 0, PANEL_H, 0)
	g.PanelShadow.Size = UDim2.new(g.PanelShadow.Size.X.Scale, 0, PANEL_H, 0)
	g.OwnerLabel.TextSize = 76
	g.OwnerLabel.Position = UDim2.new(0.5, 0, 17 / 240, 0)
	g.OwnerLabel.Size = UDim2.new(440 / 480, 0, 153.6 / 240, 0)
	g.DaysLabel.TextSize = 44
	g.DaysLabel.Position = UDim2.new(0.5, 0, 171 / 240, 0)
	g.DaysLabel.Size = UDim2.new(440 / 480, 0, 46 / 240, 0)
end
-- read back all six against the plan
local bad = {}
for k = 1, 6 do
	local g = ff.PrizeBeds["Bed" .. k].BedSign.SignGui
	local ok = g.OwnerLabel.TextSize == 76 and g.DaysLabel.TextSize == 44
		and math.abs(g.Panel.Size.Y.Scale * 240 - 208) < 0.01 and math.abs(g.PanelShadow.Size.Y.Scale * 240 - 208) < 0.01
		and math.abs(g.OwnerLabel.Position.Y.Scale * 240 - 17) < 0.01 and math.abs(g.OwnerLabel.Size.Y.Scale * 240 - 153.6) < 0.01 and math.abs(g.OwnerLabel.Size.X.Scale * 480 - 440) < 0.01
		and math.abs(g.DaysLabel.Position.Y.Scale * 240 - 171) < 0.01 and math.abs(g.DaysLabel.Size.Y.Scale * 240 - 46) < 0.01 and math.abs(g.DaysLabel.Size.X.Scale * 480 - 440) < 0.01
		and g.OwnerLabel.Text == "" and g.DaysLabel.Text == ""
	if not ok then table.insert(bad, "Bed" .. k) end
end
local g = ff.PrizeBeds.Bed1.BedSign.SignGui
table.insert(out, string.format("6 bed signs re-laid: Owner %d at %s size %s; Days %d at %s size %s; Panel %s; Shadow %s; read-back mismatches: %s",
	g.OwnerLabel.TextSize, tostring(g.OwnerLabel.Position), tostring(g.OwnerLabel.Size), g.DaysLabel.TextSize, tostring(g.DaysLabel.Position), tostring(g.DaysLabel.Size), tostring(g.Panel.Size), tostring(g.PanelShadow.Size), if #bad == 0 then "none" else table.concat(bad, ", ")))
return table.concat(out, "\n")
