assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 05: the Fair Card at four holes (architecture 239
-- section 6.3). Needs v2-d51-00-kit. Idempotent.
--   Hole4 (Visible false; FairCard shows Hole<n> for n <= Card.Holes) under CardGui.Panel.Holes, CardGui.Punch.Holes and
--     SatchelGui.Satchel.Pages.RibbonsPage.FairCard.Holes: a clone of each frame's Hole3, LayoutOrder 4, its Empty showing.
--   Size3, Position3, Size4, Position4 (UDim2 attributes) on every Hole1..Hole4 of the three frames. The 3s are today's values
--     exactly; the 4s fit four in a row with each frame's own UIListLayout padding (0.035 of the frame: 0.224 wide; the compact
--     card's 0.04: 0.2075 wide). The frames lay their holes out with a UIListLayout, so Position3 and Position4 are both the
--     shipped Position (0, 0): only Size changes. The rule the code applies at init: for every descendant of CardGui and of
--     RibbonsPage.FairCard, Size <- attribute "Size" .. Card.Holes and Position <- "Position" .. Card.Holes where present (at
--     Holes 3, a dark server, nothing moves).
--   CardGui.Panel.Games.Tile_pull and Tile_kite (Visible false): copies of Tile_guess (Picture, Tick, Featured + Label, NameLabel,
--     StatusLabel, Pennants.P1..P3, ShowMe + Label) with the game's picture, name and pennant colour (#d0453a, #6fb7e6),
--     LayoutOrder 4 and 5 (Content order); every sample pennant unearned (0.7), no tick, not featured.
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local SG = game:GetService("StarterGui")
local frames = {
	{ holes = SG.CardGui.Panel.Holes, size4 = UDim2.fromScale(0.224, 0) },
	{ holes = SG.CardGui.Punch.Holes, size4 = UDim2.fromScale(0.224, 0) },
	{ holes = SG.SatchelGui.Satchel.Pages.RibbonsPage.FairCard.Holes, size4 = UDim2.fromScale(0.2075, 0) },
}
local built = {}
for _, f in frames do
	local holes = f.holes
	local h3 = holes:FindFirstChild("Hole3") :: Frame
	assert(h3, holes:GetFullName() .. ".Hole3 is missing")
	if holes:FindFirstChild("Hole4") == nil then
		local h4 = h3:Clone()
		h4.Name = "Hole4"
		h4.LayoutOrder = 4
		h4.Visible = false
		h4.Picture.Visible = false
		h4.Empty.Visible = true
		h4.Picture.Image = "rbxassetid://" .. K.IDS.Game_pull
		h4.Picture:SetAttribute("PortraitKey", "Items.Game_pull")
		h4.Parent = holes
		table.insert(built, holes:GetFullName() .. ".Hole4")
	end
	for i = 1, 4 do
		local hole = holes:FindFirstChild("Hole" .. i) :: Frame
		if hole:GetAttribute("Size3") == nil then
			local size3 = if i < 4 then hole.Size else h3.Size -- Hole4 has no 3-hole place: it keeps Hole3's size there (hidden)
			hole:SetAttribute("Size3", size3)
			hole:SetAttribute("Position3", hole.Position)
			hole:SetAttribute("Size4", f.size4)
			hole:SetAttribute("Position4", hole.Position)
		end
	end
end
local games = SG.CardGui.Panel.Games
local TILES = {
	{ id = "pull", order = 4, name = "Tractor Pull", picture = "Game_pull", color = K.C.pull },
	{ id = "kite", order = 5, name = "Kite Hill", picture = "Game_kite", color = K.C.kite },
}
for _, t in TILES do
	if games:FindFirstChild("Tile_" .. t.id) == nil then
		local tile = games.Tile_guess:Clone()
		tile.Name = "Tile_" .. t.id
		tile.LayoutOrder = t.order
		tile.Visible = false
		tile.Picture.Image = "rbxassetid://" .. K.IDS[t.picture]
		tile.Picture:SetAttribute("PortraitKey", "Items." .. t.picture)
		tile.Tick.Visible = false
		tile.Featured.Visible = false
		tile.NameLabel.Text = t.name
		tile.StatusLabel.Text = "Today: a punch"
		for i = 1, 3 do
			local p = tile.Pennants:FindFirstChild("P" .. i) :: ImageLabel
			p.ImageColor3 = t.color
			p.ImageTransparency = 0.7
		end
		tile.Parent = games
		table.insert(built, "Tile_" .. t.id)
	end
end
local out = {}
for _, f in frames do
	local h4 = f.holes.Hole4
	table.insert(out, string.format("%s: Hole4 V%s, Hole1 Size3 %s Size4 %s", f.holes:GetFullName(), tostring(h4.Visible), tostring(f.holes.Hole1:GetAttribute("Size3")), tostring(f.holes.Hole1:GetAttribute("Size4"))))
end
return "built now: " .. (if #built > 0 then table.concat(built, ", ") else "nothing") .. "\n" .. table.concat(out, "\n")
	.. string.format("\nTile_pull V%s, Tile_kite V%s", tostring(games.Tile_pull.Visible), tostring(games.Tile_kite.Visible))
