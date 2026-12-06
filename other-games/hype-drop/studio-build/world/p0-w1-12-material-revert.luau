assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 12: take chunk 11's MaterialVariants OFF the Arena again.
-- Why: captured before and after (booth-like camera (-12, 13, 10) -> (-12, 13, -40), Fov 45). With the place's current lighting technology (Lighting.Technology could not be set to
-- Future from execute_luau: plugin security, gate #12) the three generated PBR variants made the Floor and StageDeck visibly darker (judged by eye) and the HeadlineFrame almost black
-- (the Metal variant renders as an unlit metal without the Future specular). The architecture's colours and the readability floor win, so Floor, StageDeck and HeadlineFrame go back to
-- SmoothPlastic with no variant and the architecture's colours. The variants stay in MaterialService.AssistantMaterials (unused, cost nothing): re-apply with chunk 11 after Future is on.
-- Run through execute_luau (Edit). Idempotent.
local arena = workspace.Map.Arena

arena.Floor.MaterialVariant = ""
arena.Floor.Material = Enum.Material.SmoothPlastic
arena.StageDeck.MaterialVariant = ""
arena.StageDeck.Material = Enum.Material.SmoothPlastic
for _, p in ipairs(arena.HeadlineFrame:GetChildren()) do
	p.MaterialVariant = ""
	p.Material = Enum.Material.SmoothPlastic
end

local lines = {
	string.format("Floor %s variant %q colour %s", tostring(arena.Floor.Material), arena.Floor.MaterialVariant, arena.Floor.Color:ToHex()),
	string.format("StageDeck %s variant %q colour %s", tostring(arena.StageDeck.Material), arena.StageDeck.MaterialVariant, arena.StageDeck.Color:ToHex()),
}
for _, p in ipairs(arena.HeadlineFrame:GetChildren()) do
	lines[#lines + 1] = string.format("HeadlineFrame.%s %s variant %q colour %s", p.Name, tostring(p.Material), p.MaterialVariant, p.Color:ToHex())
end
return table.concat(lines, "\n")
