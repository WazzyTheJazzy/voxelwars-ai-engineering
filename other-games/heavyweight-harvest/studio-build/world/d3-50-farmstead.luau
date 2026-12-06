assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-50-farmstead.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, swapped state; needs d3-20-lib, d3-21-lib2, d3-22-models)
-- B4 Near, the Farmstead hero set: Barn (-80, 0, -180) yaw 180, Silo (-60, 0, -192), Farmhouse (-36, 0, -166) yaw 180 (Neon windows; Chimney carries the Attachment
-- ChimneyTop for CountrysideLife's ChimneySmoke), and the yard and paddock fences: yard x -112..-18, z -212..-142 with a 12-wide gap at x -65 on the south side
-- (the farm track), paddock x -170..-112, z -205..-135. Buildings and fences are collidable (Box), everything else of theirs is not. MODE "buildings" or "fences".
local MODE = "buildings"
local B = _G.D3B
local V = Vector3.new
local map = workspace.Map
assert(B and B.place and map:GetAttribute("Layout") == "Drop3", "load d3-20-lib, d3-22-models, d3-21-lib2 and apply the swap first")
local near = map.Countryside.Near
local farm = B.folder(near, "Farmstead", true)
local t0 = os.clock()
local BOX = Enum.CollisionFidelity.Box
if MODE == "buildings" then
	assert(not farm:FindFirstChild("Barn"), "already built")
	local base = { CanCollide = false, CanTouch = false }
	local SOLID = { CanCollide = true }
	B.place("Barn", { parent = farm, pos = V(-80, 0, -180), yaw = 180, all = base, props = { Walls = SOLID, Roof = SOLID } })
	B.place("Silo", { parent = farm, pos = V(-60, 0, -192), yaw = 0, all = base, props = { Body = SOLID, Dome = SOLID } })
	local house = B.place("Farmhouse", { parent = farm, pos = V(-36, 0, -166), yaw = 180, all = base, props = { Walls = SOLID, Roof = SOLID, Chimney = SOLID } })
	local chim = house:FindFirstChild("Chimney") :: BasePart
	local att = Instance.new("Attachment")
	att.Name = "ChimneyTop"
	att.CFrame = CFrame.new(0, chim.Size.Y / 2, 0)
	att.Parent = chim
	return string.format("buildings: %d parts, %.2fs; chimney top at %s", B.parts(farm), os.clock() - t0, tostring(chim.CFrame:PointToWorldSpace(att.Position)))
end
local function fence(name: string, axis: string, fixed: number, lo: number, hi: number)
	local n = math.max(1, math.floor((hi - lo) / 8 + 0.5))
	local mid = (lo + hi) / 2
	local frame = if axis == "x" then CFrame.new(mid, 0, fixed) else CFrame.new(fixed, 0, mid) * CFrame.Angles(0, math.rad(90), 0)
	return B.run(farm, name, "SplitRailFence", "Fence", n, 8, frame, { collision = BOX, cc = true, cq = true, ct = false })
end
assert(not farm:FindFirstChild("Fence_YardNorth"), "fences already built")
fence("Fence_YardNorth", "x", -212, -112, -18)
fence("Fence_YardEast", "z", -18, -212, -170) -- the east side stops at the pond: no fence in the water
fence("Fence_YardWest", "z", -112, -212, -135) -- shared with the paddock's east side
fence("Fence_YardSouthWest", "x", -142, -112, -71)
fence("Fence_YardSouthEast", "x", -142, -59, -18) -- the 12-wide gap between them is the farm track at x -65
fence("Fence_PaddockNorth", "x", -205, -170, -112)
fence("Fence_PaddockSouth", "x", -135, -170, -112)
fence("Fence_PaddockWest", "z", -170, -205, -135)
return string.format("fences: Farmstead now %d parts, %.2fs", B.parts(farm), os.clock() - t0)
