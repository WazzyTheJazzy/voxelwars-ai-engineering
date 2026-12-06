-- 53_v2_classes.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2 (the line below finds either).
-- Rebuilds ServerStorage.MapV2.ClassesHall from scratch (destroys and rebuilds that zone only). The hall keeps, as saved: Bays (the 8
-- class bays: pedestals, plates, backdrops, prompt anchors), EntrancePromptAnchor (-44, 203, 8), CameraPoint_ClassesHall, HallFloor.
-- The old walls and roof slabs (CanCollide) and the flat CLASSES sign go at run time; nothing in them is read by a script (the island's
-- own edge walls still keep players on the island). New: an east frontage facing the plaza (timber bays, stone pillars, an arch at the
-- door with CLASSES over it), a stone colonnade behind the bays with a banner on every backdrop, timber fences for the north and south
-- sides, weapon racks, lanterns, braziers inside the doorway, a gold runner, barrels, and planting in front. No tag, attribute, script or
-- kept name; every solid is a kit Collision box (the fences' thickened to 1 stud).
local V2 = V2 or _G.VW_V2
assert(V2, "53_v2_classes: load 50_v2_lib first")

local ctx = V2.begin("ClassesHall")
local FT, G = V2.FLOOR_TOP, V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5301)

-- East frontage at x -41, fronts to +X (yaw 90). The door is the arch at z 8 (opening z 4.2..11.8, the Walkways.West strip's width);
-- stone pillars stand either side of it and a timber bay beyond each; corner posts close the ends. CLASSES rests on the pillar tops.
put(ctx, "Frontage", "Arch_Timber", "HallArch", at(-41, FT, 8, 90))
put(ctx, "Frontage", "Pillar_Stone", "FrontPillar_North", at(-41, FT, 0.2, 0))
put(ctx, "Frontage", "Pillar_Stone", "FrontPillar_South", at(-41, FT, 15.8, 0))
put(ctx, "Frontage", "Building_Timber_A", "FrontBay_North", at(-41, FT, -7.5, 90))
put(ctx, "Frontage", "Building_Timber_A", "FrontBay_South", at(-41, FT, 23.3, 90))
put(ctx, "Frontage", "Building_Timber_Corner", "FrontCorner_North", at(-41, FT, -14.9, 0))
put(ctx, "Frontage", "Building_Timber_Corner", "FrontCorner_South", at(-41, FT, 30.7, 0))
put(ctx, "Words", "Word_CLASSES", "ClassesWord", at(-40.4, FT + 12.3, 8, 90))

-- The colonnade behind the class bays (x -77.5; the kept backdrops are 1 thick at x -78..-77, 4.4 wide every 6 from z -12) and a banner
-- on each backdrop's face, colours in turn.
for i, z in ipairs({ -15.2, -3, 9, 21, 31.2 }) do
	put(ctx, "Colonnade", "Pillar_Stone", string.format("BackPillar_%d", i), at(-77.5, FT, z, 0))
end
local colours = { "Red", "Blue", "Gold", "Green", "Red", "Blue", "Gold", "Green" }
for i = 1, 8 do
	put(ctx, "Banners", "Banner_" .. colours[i], string.format("ClassBanner_%d", i), at(-76.8, FT - 0.2, -12 + (i - 1) * 6, 90))
end

-- North and south sides: timber fences, racks of practice weapons just inside them. The hall floor is z -16..32 and the Brawler and Tank
-- prompt anchors stand at z -12 and 30, so the north fence sits on the floor's edge (3.5 studs from the Brawler anchor) and the south one
-- on the grass just past it (z 34, base y 201.0, 3.5 studs from the Tank anchor).
for i = 1, 4 do
	local x = -73.2 + (i - 1) * 8.8
	put(ctx, "Fences", "Fence_Timber", "NorthFence_" .. i, at(x, FT, -16, 0), { thicken = 1 })
	put(ctx, "Fences", "Fence_Timber", "SouthFence_" .. i, at(x, G, 34, 180), { thicken = 1 })
end
put(ctx, "Props", "Weapon_Rack", "WeaponRack_North1", at(-50, FT, -14.2, 0))
put(ctx, "Props", "Weapon_Rack", "WeaponRack_North2", at(-62, FT, -14.2, 0))
put(ctx, "Props", "Weapon_Rack", "WeaponRack_South1", at(-56, FT, 30.2, 180))
put(ctx, "Props", "Barrel", "Barrel_North", at(-45.2, FT, -13.2, 0))
put(ctx, "Props", "Barrel", "Barrel_South", at(-45.2, FT, 29.4, 0))

-- Light: two lantern posts in the hall, a brazier either side of the door runner inside (clear of the walks to the bays), a gold runner.
put(ctx, "Lights", "Lantern_Post_A", "HallLamp_North", at(-56, FT, -9, 0))
put(ctx, "Lights", "Lantern_Post_A", "HallLamp_South", at(-56, FT, 25, 0))
put(ctx, "Lights", "Brazier_A", "DoorBrazier_North", at(-47, FT, -3, 0))
put(ctx, "Lights", "Brazier_A", "DoorBrazier_South", at(-47, FT, 19, 0))
put(ctx, "Ground", "Carpet_Gold", "HallRunner_1", at(-47, FT, 8, 90))
put(ctx, "Ground", "Carpet_Gold", "HallRunner_2", at(-57, FT, 8, 90))

-- Outside the frontage, on the island's grass (y 201.0): a planter at each bay, pumpkins, flowers, grass, a leaf pile or two; the
-- walkway to the door (z 3.5..12.5) stays clear.
put(ctx, "Planting", "Planter_Box", "FrontPlanter_North", at(-36.2, G, -7.5, 90))
put(ctx, "Planting", "Planter_Box", "FrontPlanter_South", at(-36.2, G, 23.3, 90))
put(ctx, "Planting", "Pumpkin_Large", "FrontPumpkin_North", at(-37.4, G, -2.2, 0))
put(ctx, "Planting", "Pumpkin_Large", "FrontPumpkin_South", at(-37.4, G, 17.8, 0))
-- (the old Decor tree AutumnTree_7 stands at (-32, -3) until Decor is dressed: nothing is scattered on its trunk)
local avoid = V2.avoider({ { -36.2, -7.5, 3.2 }, { -36.2, 23.3, 3.2 }, { -37.4, -2.2, 2.4 }, { -37.4, 17.8, 2.4 }, { -32, -3, 3.2 } }, { { -43, -29, 2.5, 13.5 } })
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassFrontNorth", 6, { -39.5, -30, -14, 0 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassFrontSouth", 6, { -39.5, -30, 16, 30 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersFrontNorth", 3, { -39, -31, -14, 0 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersFrontSouth", 3, { -39, -31, 16, 30 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesFront", 3, { -39, -31, -14, 30 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinSmallFront", 2, { -39, -31, -14, 30 }, G, avoid, rng)

V2.publish(ctx)
local walks = { { "walkway to door", Vector2.new(-32, 8), Vector2.new(-44, 8) } }
for i = 1, 8 do
	table.insert(walks, { "entrance to bay " .. i, Vector2.new(-46, 8), Vector2.new(-70, -12 + (i - 1) * 6) })
end
return string.format("ClassesHall built: %d models (%d scatter)\n%s", ctx.models, n, V2.verify("ClassesHall", walks))
