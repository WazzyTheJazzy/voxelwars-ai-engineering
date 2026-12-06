assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 14: destroy the temporary Workspace.P0_FxTest folder chunk 13 made (test clones of Fx templates on invisible anchors).
-- Run through execute_luau (Edit). Idempotent. Then lists what is left in Workspace.
local test = workspace:FindFirstChild("P0_FxTest")
local n = 0
if test then
	n = #test:GetDescendants()
	test:Destroy()
end
local names = {}
for _, c in ipairs(workspace:GetChildren()) do
	names[#names + 1] = c.Name .. "[" .. c.ClassName .. "]"
end
return string.format("P0_FxTest destroyed (%d descendants); Workspace children: %s", n, table.concat(names, ", "))
