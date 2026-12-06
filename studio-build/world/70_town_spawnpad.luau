-- 70_town_spawnpad.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.SpawnPad only: the terrace (core and top, solid, top 207.5, 6 over the plaza), the grand stairs (12 non-solid
-- steps and an invisible solid ramp whose top runs from (z 50, y 201.5) to (z 62, y 207.5)), the west and east side stairs the same way, seven
-- 3-tall balustrades (0.6 thick, solid, on the terrace edge, open at the three stairs) and the spawn tile. SpawnLocation is a kept part (moved
-- to (0, 207.6, 76) by Layout), not built here.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_spawnpad: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("SpawnPad")
local box, boxc = V2.box, V2.boxc
box(ctx, "Terrace", "Terrace_Core", -30, 30, 201, 206.5, 62, 104, "#8F8A80", { solid = true })
box(ctx, "Terrace", "Terrace_Top", -30, 30, 206.5, 207.5, 62, 104, "#C9C2B5", { solid = true })
box(ctx, "Terrace", "SpawnTile", -5, 5, 207.5, 207.6, 71, 81, "#E0B030")
local function tread(k)
	return k % 2 == 0 and "#D6CFC2" or "#C9C2B5"
end
for k = 1, 12 do
	local top = 201.5 + 0.5 * k
	box(ctx, "GrandStairs", "GrandStairs_Step_" .. k, -20, 20, 201, top, 49 + k, 50 + k, tread(k))
	box(ctx, "WestStairs", "WestStairs_Step_" .. k, -43 + k, -42 + k, 201, top, 73, 85, tread(k))
	box(ctx, "EastStairs", "EastStairs_Step_" .. k, 42 - k, 43 - k, 201, top, 73, 85, tread(k))
end
local ghost = { solid = true, ghost = true, tr = 1 }
local function ramp(g, name, width, from, to)
	local o = { solid = true, ghost = true, tr = 1, cf = CFrame.lookAt(from, to) }
	boxc(ctx, g, name, 0, 0, 0, width, 1, 13.42, "#FFFFFF", o)
end
ramp("GrandStairs", "GrandStairs_Ramp", 40, Vector3.new(0, 204.05, 56.22), Vector3.new(0, 210.05, 68.22))
ramp("WestStairs", "WestStairs_Ramp", 12, Vector3.new(-35.78, 204.05, 79), Vector3.new(-23.78, 210.05, 79))
ramp("EastStairs", "EastStairs_Ramp", 12, Vector3.new(35.78, 204.05, 79), Vector3.new(23.78, 210.05, 79))
local function rail(name, x0, x1, z0, z1)
	box(ctx, "Balustrades", name, x0, x1, 207.5, 210.5, z0, z1, "#8F8A80", { solid = true })
end
rail("Balustrade_North_West", -30, -20, 62, 62.6)
rail("Balustrade_North_East", 20, 30, 62, 62.6)
rail("Balustrade_West_North", -30, -29.4, 62, 73)
rail("Balustrade_West_South", -30, -29.4, 85, 104)
rail("Balustrade_East_North", 29.4, 30, 62, 73)
rail("Balustrade_East_South", 29.4, 30, 85, 104)
rail("Balustrade_South", -30, 30, 103.4, 104)
V2.publish(ctx)
return V2.verifyTown("SpawnPad")
