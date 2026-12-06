assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, view chunk 4 (inspection only): lays the four MaterialVariants that generate_material "glossy black-violet dance tiles" produced
-- (ClubDanceTiles, ClubDanceTiles1..3, all CeramicTiles) on four 8 x 0.2 x 5.4 test plates in Workspace.P4_View so the one the club uses can be chosen by eye.
-- Result: ClubDanceTiles (the name the tool returned) is the darkest black-violet mosaic and is the one used; 1 and 3 are brighter violet; 2 stayed a flat grey plate
-- because its NormalMap failed to load (HttpError: NetFail). The plates are deleted by the next v2 run or the clean-up chunk.
local view = workspace:FindFirstChild("P4_View") or Instance.new("Folder")
view.Name = "P4_View"
view.Parent = workspace
for _, c in ipairs(view:GetChildren()) do
	if c.Name:sub(1, 8) == "TileTest" then c:Destroy() end
end
local names = { "ClubDanceTiles", "ClubDanceTiles1", "ClubDanceTiles2", "ClubDanceTiles3" }
for i, n in ipairs(names) do
	local p = Instance.new("Part")
	p.Name = "TileTest_" .. n
	p.Size = Vector3.new(8, 0.2, 5.4)
	p.CFrame = CFrame.new(360 + (i - 1) * 8.6, 84.1, 330)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.CeramicTiles
	p.MaterialVariant = n
	p.Color = Color3.new(1, 1, 1)
	p.Parent = view
end
return "4 tile test plates at z 330"
