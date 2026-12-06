assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 01: report 243 ISSUES #4 (live today).
-- The Fair Card tiles' two-line names clip at 667x375 (the label was 27.4 px tall and two lines at 14 px need 28). All five tiles:
-- NameLabel Position {0.5,0},{0.285,0} -> {0.5,0},{0.28,0} and Size {0.92,0},{0.145,0} -> {0.92,0},{0.155,0}
-- (29.3 px at 667x375; the label ends at 0.435 and StatusLabel still starts at 0.44).
-- Tile_ducks.StatusLabel Size Y 0.075 -> 0.08 (14.5 px at 640x360, the one-line "1 of 5 found" was 13.6 px; it still ends at 0.52, where Areas starts).
-- Visual properties only; idempotent (sets values, creates nothing).
local games = game:GetService("StarterGui").CardGui.Panel.Games
local done = {}
for _, id in { "guess", "ducks", "regatta", "pull", "kite" } do
	local tile = games:FindFirstChild("Tile_" .. id)
	assert(tile, "missing Tile_" .. id)
	local name = tile:FindFirstChild("NameLabel") :: TextLabel
	assert(name and name:IsA("TextLabel"), "missing NameLabel in Tile_" .. id)
	name.Position = UDim2.new(0.5, 0, 0.28, 0)
	name.Size = UDim2.new(0.92, 0, 0.155, 0)
	table.insert(done, string.format("Tile_%s.NameLabel pos %s size %s", id, tostring(name.Position), tostring(name.Size)))
end
local ducksStatus = games.Tile_ducks.StatusLabel :: TextLabel
ducksStatus.Size = UDim2.new(0.92, 0, 0.08, 0)
table.insert(done, "Tile_ducks.StatusLabel size " .. tostring(ducksStatus.Size))
return table.concat(done, "\n")
