-- VoxelWars hub fix round 1 (look pass #9, #10, #15). Run after 00-12. Self-contained; idempotent (attributes guard the shifts).
-- #9 trees moved off the outer boards; #15 building walls to 15 tall and 3-multiple lengths on the 3-grid, east walls moved to x -42.5 / -42.5 / 43 / 43;
-- #10 CRATES sign on a gantry facing the walkway, crate displays 1.75x on 8x1.5x8 pedestals. #10 keepers and the #11 item-shop keeper are NOT built here:
-- LobbyService spawns the stall NPCs at HubNpcSpot at runtime, and the item-shop keeper belongs to scripts.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local map = workspace.Map
local function S(zone, name, cx, cy, cz, sx, sy, sz)
	local p = map[zone]:FindFirstChild(name, true)
	assert(p, zone .. "." .. name)
	if sx then p.Size = Vector3.new(sx, sy, sz) end
	p.CFrame = CFrame.new(cx, cy, cz)
end
local function shift(zone, prefix, dx, dy, dz)
	for _, p in ipairs(map[zone]:GetDescendants()) do
		if p:IsA("BasePart") and p.Name:sub(1, #prefix) == prefix then p.CFrame = p.CFrame + Vector3.new(dx, dy, dz) end
	end
end
local function moveTree(n, dx, dz) shift("Decor", "AutumnTree_" .. n .. "_", dx, 0, dz) end
if not map.Decor:GetAttribute("TreesMoved") then
	moveTree(7, -12, 41)
	moveTree(8, -52, 23)
	moveTree(4, 2, 4)
	map.Decor:SetAttribute("TreesMoved", true)
end
S("LockerBooth", "WestWall", -71.5, 208.5, 57, 1, 15, 30)
S("LockerBooth", "NorthWall", -57, 208.5, 42.5, 30, 15, 1)
S("LockerBooth", "SouthWall", -57, 208.5, 71.5, 30, 15, 1)
S("LockerBooth", "EastWall_North", -42.5, 208.5, 43.5, 1, 15, 3)
S("LockerBooth", "EastWall_South", -42.5, 208.5, 66, 1, 15, 12)
S("LockerBooth", "EastHeader", -42.5, 213, 52.5, 1, 6, 15)
S("LockerBooth", "Roof_1", -56, 216.5, 57, 36, 1, 36)
S("LockerBooth", "Roof_2", -56, 217.5, 57, 27, 1, 27)
if not map.LockerBooth:GetAttribute("RackMoved") then shift("LockerBooth", "Rack", 0, 0, 2.5); map.LockerBooth:SetAttribute("RackMoved", true) end
S("LockerBooth", "LockerSign", -41.5, 212.5, 52.5)
S("LockerBooth", "LanternChain", -56, 214, 56)
S("IndexLibrary", "NorthWall", -60, 208.5, -71.5, 36, 15, 1)
S("IndexLibrary", "WestWall", -77.5, 208.5, -57, 1, 15, 30)
S("IndexLibrary", "SouthWall", -60, 208.5, -42.5, 36, 15, 1)
S("IndexLibrary", "EastWall_South", -42.5, 208.5, -45, 1, 15, 6)
S("IndexLibrary", "EastHeader", -42.5, 213, -60, 1, 6, 24)
S("IndexLibrary", "Roof_1", -60, 216.5, -57, 39, 1, 33)
S("IndexLibrary", "Roof_2", -60, 217.5, -57, 33, 1, 27)
S("IndexLibrary", "Roof_3", -60, 218.5, -57, 27, 1, 21)
if not map.IndexLibrary:GetAttribute("ShelvesMoved") then shift("IndexLibrary", "ShelfW", 1.5, 0, 0); map.IndexLibrary:SetAttribute("ShelvesMoved", true) end
S("IndexLibrary", "LibrarySign", -41.5, 213, -60)
S("IndexLibrary", "ChandelierChain", -60, 214, -56)
S("ShopStall", "BackWall", 77, 208.5, -15, 2, 15, 24)
S("ShopStall", "NorthWall", 60, 208.5, -26, 36, 15, 2)
S("ShopStall", "SouthWall", 60, 208.5, -4, 36, 15, 2)
S("ShopStall", "FrontPost_N", 43, 208.5, -25.5, 2, 15, 3)
S("ShopStall", "FrontPost_S", 43, 208.5, -4.5, 2, 15, 3)
S("ShopStall", "FrontHeader", 43, 213, -15, 2, 6, 18)
S("ShopStall", "Roof_1", 60, 216.5, -15, 39, 1, 27)
S("ShopStall", "Roof_2", 60, 217.5, -15, 33, 1, 21)
S("ShopStall", "Counter", 46, 203.5, -15, 3, 4, 18)
S("ShopStall", "CounterTrim", 46, 205.7, -15, 3.4, 0.4, 18.4)
for i = 1, 6 do S("ShopStall", "CounterGoods_" .. i, 46, 206.4, -22 + (i - 1) * 2.8) end
S("ShopStall", "ShelfLow", 75, 204.5, -15, 1.5, 0.5, 18)
S("ShopStall", "ShelfHigh", 75, 207.5, -15, 1.5, 0.5, 18)
for i = 1, 8 do
	S("ShopStall", "ShelfGoodsLow_" .. i, 75, 205.5, -22 + (i - 1) * 2.1)
	S("ShopStall", "ShelfGoodsHigh_" .. i, 75, 208.5, -22 + (i - 1) * 2.1)
end
S("ShopStall", "ShopSign", 41.5, 212.5, -15)
S("ShopStall", "LanternChain", 52, 214, -14)
S("UpgradesStall", "BackWall", 77, 208.5, 24, 2, 15, 30)
S("UpgradesStall", "NorthWall", 60, 208.5, 10, 36, 15, 2)
S("UpgradesStall", "SouthWall", 60, 208.5, 38, 36, 15, 2)
S("UpgradesStall", "FrontPost_N", 43, 208.5, 10.5, 2, 15, 3)
S("UpgradesStall", "FrontPost_S", 43, 208.5, 37.5, 2, 15, 3)
S("UpgradesStall", "FrontHeader", 43, 213, 24, 2, 6, 24)
S("UpgradesStall", "Roof_1", 60, 216.5, 24, 39, 1, 33)
S("UpgradesStall", "Roof_2", 60, 217.5, 24, 33, 1, 27)
for i = 1, 12 do S("UpgradesStall", "Awning_" .. i, 39.5, 209.5, 11 + 2 * i) end
S("UpgradesStall", "UpgradesSign", 41.5, 212.5, 24)
S("UpgradesStall", "IngotA", 40.9, 215.2, 24)
S("UpgradesStall", "IngotB", 40.9, 216.2, 24)
S("ClassesHall", "WestWall", -79, 210, 8, 2, 18, 48)
for _, b in ipairs(map.LeaderboardRow:GetChildren()) do
	if b:IsA("Model") then b.Backing.Size = Vector3.new(21, 18, 1) end
end
local c = map.CrateStage
S("CrateStage", "SignPostW", 42, 207.5, 44)
S("CrateStage", "SignPostE", 42, 207.5, 60)
S("CrateStage", "CrateSign", 42, 213, 52, 1, 3, 16)
local gui = c.CrateSign:FindFirstChild("SignGui"); if gui then gui.Face = Enum.NormalId.Left end
for id, x in pairs({ Wood = 54, Gem = 62 }) do
	local m = c["CrateDisplay_" .. id]
	if not m:GetAttribute("Scaled") then
		m:ScaleTo(1.75)
		local cf, sz = m:GetBoundingBox()
		m:PivotTo(m:GetPivot() + Vector3.new(x - cf.X, (205 + sz.Y / 2) - cf.Y, 60 - cf.Z))
		m:SetAttribute("Scaled", true)
	end
	if not c:FindFirstChild("Pedestal" .. id) then
		local p = Instance.new("Part"); p.Name = "Pedestal" .. id; p.Anchored = true; p.Size = Vector3.new(8, 1.5, 8)
		p.CFrame = CFrame.new(x, 204.25, 60); p.Material = Enum.Material.WoodPlanks; p.Color = Color3.fromHex("#6E4527")
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = c
	end
end
return "fix round 1 done"
