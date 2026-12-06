assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-32-arch-route.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, swapped state, needs d3-20-lib)
-- B2 FairPaths.FairArch (FairArch.json through VoxelBuilder union mode: base centre (-200, 0, 15), yaw +90 so its front, model -Z, faces the road to
-- the west); B6 FairPaths.CartRoute (8 inert 1-stud marks with RouteIndex 1-8, 301 studs); B2 Hub.SeedStall.StallMat; Records BoardGui.SubLabel (empty).
-- #27: the saved sample text on DisplayGui (NameLabel, KindLabel, WeightLabel) and BoardGui Row1-2 is blanked (boot and clone overwrite all of it).
-- Deviation from B2, reported: the Posts union holds two posts 16 studs apart, so VoxelBuilder's CollisionFidelity Box (their bounding box) would
-- close the 16 x 12 opening the cart drives through; Posts is PreciseConvexDecomposition (two boxes), CanCollide true. Every other arch part is CanCollide false.
local B, VB = _G.D3B, _G.VoxelBuilder
assert(B and VB and workspace.Map:GetAttribute("Layout") == "Drop3", "load d3-20-lib and apply the swap first")
local V = Vector3.new
local paths, hub = workspace.Map.FairPaths, workspace.Map.Hub
assert(not paths:FindFirstChild("FairArch"), "already built")
local FAIRARCH = [==[{"format":"t-interactive-voxel/1","name":"FairArch","voxelSize":1,"origin":[-11,0,-1.5],"palette":{"W":"#8a5a35","D":"#6e4527","C":"#f3e3c3","R":"#c8473a","G":"#5c9a3c","N":"#ffd27a","Z":"#7f98a8","J":"#e2b53a","F":"#f0841c"},"materials":{"N":"Neon"},"parts":[{"name":"Posts","offset":[0,0,0],"boxes":[["D",1,0,0,2,1,2],["D",19,0,0,2,1,2],["W",1,1,0,2,14,2],["W",19,1,0,2,14,2],["C",1,15,0,2,1,2],["C",19,15,0,2,1,2]]},{"name":"Beam","offset":[0,0,0],"boxes":[["D",0,12,0,22,2,2]]},{"name":"SignFrame","offset":[0,0,0],"boxes":[["R",3,14,1,16,5,1]]},{"name":"SignBoard","offset":[0,0,0],"boxes":[["C",4,15,0,14,3,1]]},{"name":"Bunting","offset":[0,0,0],"boxes":[["R",4,10,0,1,2,1],["C",6,10,0,1,2,1],["J",8,10,0,1,2,1],["Z",10,10,0,1,2,1],["C",12,10,0,1,2,1],["R",14,10,0,1,2,1],["C",16,10,0,1,2,1],["R",5,11,0,1,1,1],["C",7,11,0,1,1,1],["J",9,11,0,1,1,1],["Z",11,11,0,1,1,1],["C",13,11,0,1,1,1],["R",15,11,0,1,1,1],["C",17,11,0,1,1,1]]},{"name":"Lanterns","offset":[0,0,0],"boxes":[["N",1,16,0,2,1,2],["N",19,16,0,2,1,2]]},{"name":"Pumpkins","offset":[0,0,0],"boxes":[["F",0,0,0,2,2,1],["F",20,0,0,2,2,1],["G",0,2,0,1,1,1],["G",20,2,0,1,1,1]]}]}]==]
local t0 = os.clock()
local arch = VB.build(VB.decode(FAIRARCH), { parent = paths, pivot = CFrame.new(-200, 0, 15) * CFrame.Angles(0, math.rad(90), 0), mode = "union" })
for _, c in arch:GetChildren() do
	local part = c :: any
	if c.Name == "Posts" then
		part.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
		part.CanCollide = true
	else
		part.CanCollide = false
	end
	part.CanTouch = false
	-- Pumpkins, Lanterns and Bunting are unions of separate bodies: a Box union answers a spatial query with one bounding box, a wall across the
	-- opening; they are pure decor, so CanQuery false (found by the cart sweep of d3-45, 2026-10-14)
	if c.Name == "Pumpkins" or c.Name == "Lanterns" or c.Name == "Bunting" then
		part.CanQuery = false
	end
end
B.finish(arch, { tags = { "SeasonalDecor" } })

-- B6: the cart's route on the country road. Terrain-level waypoints y 0, the West Yard's two y 1 (its floor top).
local route = B.folder(paths, "CartRoute", true)
assert(#route:GetChildren() == 0, "CartRoute already has children")
local WP = { { "Waypoint01", -344, 0, 38 }, { "Waypoint02", -320, 0, 40 }, { "Waypoint03", -280, 0, 34 }, { "Waypoint04", -240, 0, 22 }, { "Waypoint05", -200, 0, 15 }, { "Waypoint06", -70, 0, 15 }, { "Waypoint07", -62, 1, 15 }, { "CartStop", -46, 1, 15 } }
local len, prev = 0, nil
for i, w in WP do
	local pos = V(w[2], w[3], w[4])
	B.mark(route, w[1], V(1, 1, 1), CFrame.new(pos), { d3 = false, attrs = { RouteIndex = i } })
	if prev then
		len += (pos - prev).Magnitude
	end
	prev = pos
end

-- B2: the stall's counter-zone mat (#30): woven straw on a 0.5 grid, 9 x 0.2 x 12 at (-32.5, 1.1, 0), inert; the bubble's 10-stud zone sits on it
local A, Bc, rim = "#d9b95f", "#c9a45a", "#a98a45"
local mat = { { rim, -4.5, 0, -6, 9, 0.2, 0.5 }, { rim, -4.5, 0, 5.5, 9, 0.2, 0.5 }, { rim, -4.5, 0, -5.5, 0.5, 0.2, 11 }, { rim, 4, 0, -5.5, 0.5, 0.2, 11 } }
for i = 0, 7 do
	table.insert(mat, { if i % 2 == 0 then A else Bc, -4 + i, 0, -5.5, 1, 0.2, 11 })
end
B.fuse(hub.SeedStall, "StallMat", CFrame.new(-32.5, 1.0, 0), mat, { collision = Enum.CollisionFidelity.Box, cc = false, cq = false, ct = false })

-- Records BoardGui.SubLabel: the empty sub-line holder under the title band (the experience-designer lays it out; StageService writes Text.BoardSubtitle)
local gui = hub.RecordsBoard.BoardFace.BoardGui
assert(not gui:FindFirstChild("SubLabel"), "SubLabel exists")
local sub = Instance.new("TextLabel")
sub.Name = "SubLabel"
sub.BackgroundTransparency = 1
sub.AnchorPoint = Vector2.new(0, 0)
sub.Position = UDim2.fromScale(0.180555552, 0.236)
sub.Size = UDim2.fromScale(0.638888896, 0.045)
sub.ZIndex = 8
sub.Text = ""
sub.TextColor3 = Color3.fromRGB(255, 243, 220)
sub.Font = Enum.Font.GothamBold
sub.TextSize = 26
sub.TextScaled = false
sub.TextXAlignment = Enum.TextXAlignment.Center
sub:SetAttribute("D3", true)
sub.Parent = gui

-- #27: blank the saved sample text
local blanked = {}
for _, lbl in { hub.WeighStage.ScaleDisplay.DisplayGui.NameLabel, hub.WeighStage.ScaleDisplay.DisplayGui.KindLabel, hub.WeighStage.ScaleDisplay.DisplayGui.WeightLabel, gui.Row1, gui.Row2 } do
	table.insert(blanked, lbl.Name .. "=" .. lbl.Text)
	lbl.Text = ""
end
return string.format("arch %d parts, route %d marks length %.2f, StallMat %s, SubLabel ok; blanked: %s (%.2fs)", B.parts(arch), #route:GetChildren(), len, tostring(hub.SeedStall:FindFirstChild("StallMat") ~= nil), table.concat(blanked, " | "), os.clock() - t0)
