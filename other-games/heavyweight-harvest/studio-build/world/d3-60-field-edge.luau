assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-60-field-edge.luau (world-builder, giant-pumpkin v2 drop 3, world micro-pass D, 2026-10-14; Edit via execute_luau, applied (Layout Drop3) state; self-contained)
-- Game Master decision 53, W4: the east stubble field reads as a harvested field (the rows are in world/d3-12-terrain.luau) and has a low edge where the player walks out of the fair.
-- What B4 already stands there (checked in Studio before this chunk): the field's west side is Near.Hedges.Hedge_EastStubble_W_N / _S (3 tall, non-colliding, x 95.5..98.5) with a
-- 6-stud gate gap at z -3..3, 31 studs east of the StageYard (the sand ends at x 66; LeafyGrass runs between); the north, south and east sides are Near.FieldFences split-rail runs
-- (3 tall, collidable). Nothing stood at the fair's own edge, and nothing marked the gap. Three new Drop 3 pieces, each ONE UnionOperation, all in Near.FieldFences, all D3 = true:
--   Field_FairEdgeFence_North / _South   a split-rail run (3 tall, posts every 7 studs, two rails) along the StageYard's east side at x 67.5..68, z -35..-6 and 6..35, so the fair ends at a fence
--                                        with a 12-stud opening on the axis that runs on to the field gate; it stops at the walks (z +-35) and stands 4 studs behind the growers' trolleys
--                                        (their east edge is x 63.5); collidable like the field's other fences (B4: fences and gates collide), CollisionFidelity Box
--   Field_GatePosts_EastStubble          two gateposts (2.5 tall, a cream cap each: 3.0 in all) in the hedge's gap at (97, +-2.5), so the walk-out is marked (collidable, Box, 4 studs between them)
-- Re-running this file REPLACES the pieces of these names (they are this pass's own).
local MAP = workspace:WaitForChild("Map")
assert(MAP:GetAttribute("Layout") == "Drop3", "apply the swap first")
local folder = MAP.Countryside.Near.FieldFences
local V = Vector3.new
local t0 = os.clock()

local function hexToColor(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) or 0, tonumber(h:sub(4, 5), 16) or 0, tonumber(h:sub(6, 7), 16) or 0)
end
local POST, RAIL_LO, RAIL_HI, CAP = "#6e4527", "#936a41", "#a67c52", "#f3e3c3" -- SplitRailFence.json's palette and FarmGate.json's cream cap

type Box = { any }
local function box(bx: { Box }, hex: string, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
	table.insert(bx, { hex, math.min(x0, x1), math.min(y0, y1), math.min(z0, z1), math.max(x0, x1), math.max(y0, y1), math.max(z0, z1) })
end

-- a fused union from corner boxes in world coordinates (boxes live in workspace.D3Temp while UnionAsync runs)
local function fuse(name: string, bx: { Box }, collide: boolean): BasePart
	local old = folder:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local tmp = workspace:FindFirstChild("D3Temp") or Instance.new("Folder")
	tmp.Name = "D3Temp"
	tmp.Parent = workspace
	local ps = {}
	for i, b in bx do
		local p = Instance.new("Part")
		p.Name = name .. "_Box" .. i
		p.Size = V(b[5] - b[2], b[6] - b[3], b[7] - b[4])
		p.CFrame = CFrame.new(V((b[2] + b[5]) / 2, (b[3] + b[6]) / 2, (b[4] + b[7]) / 2))
		p.Color = hexToColor(b[1])
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = tmp
		ps[i] = p
	end
	local first = table.remove(ps, 1) :: Part
	local ok, union = pcall(function()
		return first:UnionAsync(ps, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	assert(ok and union, "UnionAsync failed for " .. name .. ": " .. tostring(union))
	union.UsePartColor = false
	first:Destroy()
	for _, p in ps do
		p:Destroy()
	end
	union.Name = name
	union.Anchored = true
	union.CanCollide = collide
	union.CanQuery = true
	union.CanTouch = false
	union.CastShadow = true
	union:SetAttribute("D3", true)
	union.Parent = folder
	return union
end

-- a split-rail run along z at x = fixed from a0 to a1: posts 1 x 3 x 0.5 every `step`, a rail at 1.0..1.5 and one at 2.0..2.5 between them (SplitRailFence.json's proportions), standing on the Terrain (y 0)
local function fenceRun(bx: { Box }, fixed: number, a0: number, a1: number, step: number)
	local n = math.floor((a1 - a0) / step + 0.001)
	for i = 0, n do
		local u = a0 + i * step
		box(bx, POST, fixed - 0.25, 0, u - 0.5, fixed + 0.25, 3, u + 0.5)
		if i < n then
			box(bx, RAIL_LO, fixed - 0.25, 1.0, u + 0.5, fixed + 0.25, 1.5, u + step - 0.5)
			box(bx, RAIL_HI, fixed - 0.25, 2.0, u + 0.5, fixed + 0.25, 2.5, u + step - 0.5)
		end
	end
end

local out = {}
local function build(name: string, bx: { Box }, collide: boolean)
	local t1 = os.clock()
	local u = fuse(name, bx, collide)
	table.insert(out, string.format("%s %d boxes %.2fs size %.2f x %.2f x %.2f at (%.2f, %.2f, %.2f) cc=%s", name, #bx, os.clock() - t1, u.Size.X, u.Size.Y, u.Size.Z, u.Position.X, u.Position.Y, u.Position.Z, tostring(u.CanCollide)))
end

local north, south = {}, {}
fenceRun(north, 67.75, -34.5, -6.5, 7) -- posts at z -34.5, -27.5, -20.5, -13.5, -6.5: the run's ends are z -35 and -6
fenceRun(south, 67.75, 6.5, 34.5, 7)
build("Field_FairEdgeFence_North", north, true)
build("Field_FairEdgeFence_South", south, true)

local gate = {}
for _, z in { -2.5, 2.5 } do
	box(gate, POST, 96.5, 0, z - 0.5, 97.5, 2.5, z + 0.5)
	box(gate, CAP, 96.25, 2.5, z - 0.75, 97.75, 3, z + 0.75)
end
build("Field_GatePosts_EastStubble", gate, true)

local tmp = workspace:FindFirstChild("D3Temp")
if tmp and #tmp:GetChildren() == 0 then
	tmp:Destroy()
end
return string.format("3 pieces; total %.2fs\n%s", os.clock() - t0, table.concat(out, "\n"))
