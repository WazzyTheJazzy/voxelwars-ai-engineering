assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-51-animals-tractor.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, swapped state; needs d3-20-lib, d3-21-lib2, d3-22-models)
-- B4 Near: Cow x4 in the paddock, Duck x3 on DuckLoop, Reeds x2 on the pond's bank, Tractor + HayTrailer as ONE Model on TractorRoute, Scarecrow x2 facing the fair,
-- the three route holders (TractorRoute, DuckLoop, BirdLoop: one inert holder Part each with Attachments W01.. carrying RouteIndex, and Loop), and the two belt LeafSources.
-- C2: every mover Model carries the tag CountryMover with MoverKind (and Route where it follows one). Moving sub-parts keep the names CountrysideLife is told:
-- Cow.Head (PivotOffset at the neck), Scarecrow.Hat (PivotOffset at the hat's base). Movers never collide.
local B = _G.D3B
local V = Vector3.new
local map = workspace.Map
assert(B and B.place and map:GetAttribute("Layout") == "Drop3", "load d3-20-lib, d3-22-models, d3-21-lib2 and apply the swap first")
local near = map.Countryside.Near
local animals = B.folder(near, "Animals", true)
local routes = B.folder(near, "Routes", true)
assert(#animals:GetChildren() == 0 and #routes:GetChildren() == 0, "already built")
local t0 = os.clock()
local NOCOLL = { CanCollide = false, CanTouch = false }

-- routes first (the ducks and the tractor start on them)
local trPoints = { V(12, 0, -116), V(64, 0, -116) }
B.route(routes, "TractorRoute", V(6, 0.5, -116), trPoints, false)
local duckPoints = {}
for k = 0, 5 do
	local a = math.rad(k * 60)
	table.insert(duckPoints, V(-3 + 12 * math.cos(a), -0.25, -157 + 6 * math.sin(a)))
end
B.route(routes, "DuckLoop", V(-3, 0.5, -157), duckPoints, true)
B.route(routes, "BirdLoop", V(-60, 50, -180), { V(-180, 50, -140), V(-90, 58, -220), V(20, 54, -240), V(60, 48, -200), V(20, 46, -160), V(-90, 50, -150) }, true)

-- cows
local COWS = { { -160, -190, 70 }, { -148, -172, 200 }, { -130, -186, 330 }, { -138, -150, 130 } }
for i, c in COWS do
	local cow = B.place("Cow", { parent = animals, name = string.format("Cow_%02d", i), pos = V(c[1], 0, c[2]), yaw = c[3], all = NOCOLL, tags = { "CountryMover" }, attrs = { MoverKind = "Cow" } })
	B.pivotAt(cow.Head :: BasePart, cow:GetPivot():PointToWorldSpace(V(0, 2.5, -1.25)))
end
-- ducks on DuckLoop points 1, 3 and 5 (indices 0, 2, 4), bill along the loop's direction of travel
for i, k in { 0, 2, 4 } do
	local p, q = duckPoints[k + 1], duckPoints[(k + 1) % 6 + 1]
	local look = V(q.X - p.X, 0, q.Z - p.Z).Unit
	local yaw = math.deg(math.atan2(-look.X, -look.Z)) -- the bill is -Z: yaw about Y so that -Z points along `look`
	B.place("Duck", { parent = animals, name = string.format("Duck_%d", i), pos = p, yaw = yaw, all = NOCOLL, tags = { "CountryMover" }, attrs = { MoverKind = "Duck", Route = "DuckLoop" } })
end
-- reeds on the bank
for i, p in { V(-20, 0, -150), V(14, 0, -158) } do
	B.place("Reeds", { parent = animals, name = string.format("Reeds_%d", i), pos = p, yaw = if i == 1 then 0 else 90, all = NOCOLL })
end
-- tractor and trailer: one Model, heading +X along TractorRoute (the bill of a model is -Z: yaw -90 turns -Z to +X); the trailer 6.5 studs behind
local start = trPoints[1]
local tractor = Instance.new("Model")
tractor.Name = "Tractor"
local yaw = -90
local back = CFrame.Angles(0, math.rad(yaw), 0):VectorToWorldSpace(V(0, 0, 6.5))
local a = B.place("Tractor", { parent = near, name = "TractorBuild", pos = start, yaw = yaw, all = NOCOLL })
local b = B.place("HayTrailer", { parent = near, name = "TrailerBuild", pos = start + back, yaw = yaw, all = NOCOLL })
for _, part in a:GetChildren() do
	part.Parent = tractor
end
for _, part in b:GetChildren() do
	part.Parent = tractor
end
a:Destroy()
b:Destroy()
tractor.WorldPivot = CFrame.new(start) * CFrame.Angles(0, math.rad(yaw), 0)
B.finish(tractor, { tags = { "CountryMover" }, attrs = { MoverKind = "Tractor", Route = "TractorRoute" } })
tractor.Parent = animals
-- scarecrows facing the fair
for i, s in { { V(-150, 0, 130) }, { V(40, 0, 160) } } do
	local dir = V(-s[1].X, 0, -s[1].Z).Unit
	local yawS = math.deg(math.atan2(-dir.X, -dir.Z))
	local sc = B.place("Scarecrow", { parent = animals, name = string.format("Scarecrow_%02d", i), pos = s[1], yaw = yawS, all = NOCOLL, tags = { "CountryMover", "SeasonalDecor" }, attrs = { MoverKind = "Scarecrow" } })
	B.pivotAt(sc.Hat :: BasePart, sc:GetPivot():PointToWorldSpace(V(0, 7, 0)))
end
-- belt LeafSources: inert Parts for DriftLeaves
B.mark(near, "LeafSourceNorthBelt", V(140, 0.5, 14), CFrame.new(0, 26, -106), {})
B.mark(near, "LeafSourceSouthBelt", V(140, 0.5, 14), CFrame.new(0, 26, 106), {})
return string.format("animals folder %d parts, routes %d, %.2fs", B.parts(animals), B.parts(routes), os.clock() - t0)
