assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-06b-plates-revise.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; run after 06)
-- Revision after the first measurement (v2-d3-99): at 1.9 the centre plate's name read 13.8 px at a 20 degree pitch, and Plate3's 84.2 px name read
-- under 14. Every name now scales 1.95 (89.7 px; the width cap 141.5 keeps the scaled box at 276 px, so "Mabel" still fits whole), and Plate3
-- (152 px) is re-stacked to hold it: name centre 53.8, "Fair grower" 22 px at 104, lbs 30 px (Drop3Scale 30/38) at 128.9 with the hat beside it.
-- Plate3's three Drop 2 lines still pass through their Drop 2 centres at 120 px (36.6, 86.4, 34.8), so the Drop 2 plates draw as before.
local podium = workspace.Map.Hub.Podium
local NAME_SCALE = 1.95
local out = {}
for n = 1, 3 do
	local g = podium["Plate" .. n].PlateGui
	g.NameLabel.Drop3Scale.Scale = NAME_SCALE
	g.NameLabel.Drop3Fit.MaxSize = Vector2.new(276 / NAME_SCALE, 56)
end
local g3 = podium.Plate3.PlateGui
local function line(e: GuiObject, scale: number, offset: number, centre2: number)
	assert(math.abs(scale * 120 + offset - centre2) < 0.01, e.Name .. " line misses its Drop 2 centre")
	e.Position = UDim2.new(e.Position.X.Scale, e.Position.X.Offset, scale, offset)
end
line(g3.NameLabel, 0.53833333, -28, 36.6)
line(g3.LbsLabel, 1.32833333, -73, 86.4)
line(g3.SunHat, 2.94, -318, 34.8)
g3.LbsLabel.Drop3Scale.Scale = 30 / 38
g3.GrowerMark.Position = UDim2.new(0.285, 0, 0, 104)
g3.GrowerMark.Size = UDim2.new(0.69, 0, 0, 24)
g3.GrowerMark.TextSize = 22
task.wait()
for n = 1, 3 do
	local g = podium["Plate" .. n].PlateGui
	local function r(e: GuiObject): string
		return string.format("%.1f-%.1f", e.AbsolutePosition.Y, e.AbsolutePosition.Y + e.AbsoluteSize.Y)
	end
	table.insert(out, string.format("Plate%d: name box y %s (%.1f px) | mark y %s | lbs box y %s | hat y %s", n, r(g.NameLabel), g.NameLabel.TextSize * NAME_SCALE,
		r(g.GrowerMark), r(g.LbsLabel), r(g.SunHat)))
end
return "v2-d3-06b:\n" .. table.concat(out, "\n")
