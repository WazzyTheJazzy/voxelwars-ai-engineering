assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 11: put the three generate_material variants on the Arena (rev 3 C3: StageFloor, StageDecking, FrameMetal).
-- The variants were made with generate_material (async false) BEFORE this chunk, prompted as near-white neutral textures so that BasePart.Color (the architecture's #1E1236 / #2A1C4A / #4A4066)
-- keeps supplying the hue and value:
--   StageFloor    base Concrete   "polished near-white light grey stage floor, smooth glossy surface with very subtle scuffs and fine scratches, uniform even tone, seamless"
--   StageDecking  base WoodPlanks "near-white light grey painted wooden stage decking, tight even planks, glossy finish, subtle scuffs, seamless, uniform tone"
--   FrameMetal    base Metal      "brushed light grey metal, fine straight brushed grain, subtle wear, seamless, uniform tone"
-- Part.Color is NOT changed. Run through execute_luau (Edit). Idempotent.
local arena = workspace.Map.Arena

arena.Floor.Material = Enum.Material.Concrete
arena.Floor.MaterialVariant = "StageFloor"
arena.StageDeck.Material = Enum.Material.WoodPlanks
arena.StageDeck.MaterialVariant = "StageDecking"
for _, p in ipairs(arena.HeadlineFrame:GetChildren()) do
	p.Material = Enum.Material.Metal
	p.MaterialVariant = "FrameMetal"
end

local lines = {
	string.format("Floor %s / %s colour %s", tostring(arena.Floor.Material), arena.Floor.MaterialVariant, arena.Floor.Color:ToHex()),
	string.format("StageDeck %s / %s colour %s", tostring(arena.StageDeck.Material), arena.StageDeck.MaterialVariant, arena.StageDeck.Color:ToHex()),
}
for _, p in ipairs(arena.HeadlineFrame:GetChildren()) do
	lines[#lines + 1] = string.format("HeadlineFrame.%s %s / %s colour %s", p.Name, tostring(p.Material), p.MaterialVariant, p.Color:ToHex())
end
return table.concat(lines, "\n")
