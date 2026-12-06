assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-06c-plates-names.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; run after 06b)
-- Second measurement (v2-d3-99): at 1.95 Plate3's name (it sits lowest) read 13.8 px at a 20 degree pitch from the ViewMark. All three names now scale
-- 2.0 (92 px, the same on every plate); the width cap 138 keeps the scaled box at 276 px ("Mabel" 101 px unscaled, whole).
local podium = workspace.Map.Hub.Podium
for n = 1, 3 do
	local name = podium["Plate" .. n].PlateGui.NameLabel
	name.Drop3Scale.Scale = 2
	name.Drop3Fit.MaxSize = Vector2.new(138, 56)
end
task.wait()
local out = {}
for n = 1, 3 do
	local name = podium["Plate" .. n].PlateGui.NameLabel
	table.insert(out, string.format("Plate%d name box %.1f,%.1f %.1fx%.1f", n, name.AbsolutePosition.X, name.AbsolutePosition.Y, name.AbsoluteSize.X, name.AbsoluteSize.Y))
end
return "v2-d3-06c: " .. table.concat(out, "; ")
