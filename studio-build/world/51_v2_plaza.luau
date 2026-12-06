-- 51_v2_plaza.luau (VoxelWars slice 5, Gate B sample; phase two adds the six mode statues). Send to execute_luau (Edit) with
-- 50_v2_lib.luau concatenated in front of it, or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.Plaza from scratch (destroys and rebuilds that zone only): PLAY above the portal, the processional
-- carpet (three pieces, portal steps to the spawn tile), the portal braziers and lamps, banners on the portal pillars, four big trees at
-- the plaza corners, harvest props, ground fog, fireflies, and (phase two) the six mode statues in a ModeStatues folder: three pairs
-- flanking the carpet between the portal and the spawn, plinth fronts (the PromptPoint side) turned to the lane, Models named exactly
-- ModeStatue_<ModeId>, ModelStreamingMode Atomic. The Gate B entrance braziers are gone (the gallery stands there; SpawnPad has the fire).
-- Reads Workspace.Map (the lintel, the pillars, the waypoints), writes nothing there. Every solid is a kit Collision box (invisible).
-- Solids are nudged (V2.nudge) up to a few studs from where they are wanted, to where they block the fewest of the bots' straight
-- waypoint walks; a harvest prop that would still block one loses its box and stays decoration. No tag, attribute, script or kept name
-- anywhere in the zone (HubDress would refuse it), every part anchored, no empty folder, no Tool.
-- >>> 50_v2_lib.luau goes here when sent <<<
local V2 = V2 or _G.VW_V2
assert(V2, "51_v2_plaza: load 50_v2_lib first")

local ctx = V2.begin("Plaza")
local FT, G = V2.FLOOR_TOP, V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5101)
local wc = V2.walkContext()

local portal = workspace.Map.ArenaPortal
local lintel = portal.Lintel_Course3
local pillarL, pillarR = portal.PillarL_Course1, portal.PillarR_Course1
local lintelTop = lintel.Position.Y + lintel.Size.Y / 2 -- 221.5

-- The portal's own crown (keystone, two crystals and their frame, up to y 225.45) rises from the lintel top and reaches back to z 17.25, so
-- PLAY stands in front of it: base on the lintel top, resting on the lintel and its front trim (z 18..20), front +Z at yaw 0.
local crownFront = 0
for _, p in ipairs(portal:GetDescendants()) do
	if p:IsA("BasePart") and p.Position.Y - p.Size.Y / 2 >= lintelTop - 0.5 then
		crownFront = math.max(crownFront, p.Position.Z + p.Size.Z / 2)
	end
end
put(ctx, "Words", "Word_PLAY", "PlayWord", at(0, lintelTop, crownFront + 0.25 + 1, 0))
-- Banners hang on the pillars' front trim (rune plates under half a stud deep ignored): rod against the trim, cloth 0.7 stud off it,
-- swaying about the Hinge.
local function pillarFront(pillar)
	local z = pillar.Position.Z + pillar.Size.Z / 2
	for _, p in ipairs(portal:GetDescendants()) do
		if p:IsA("BasePart") and p.Size.Z >= 0.5 and math.abs(p.Position.X - pillar.Position.X) < 1.6 and p.Position.Y > 203.5 and p.Position.Y < 214.5 then
			z = math.max(z, p.Position.Z + p.Size.Z / 2)
		end
	end
	return z
end
put(ctx, "Banners", "Banner_Red", "PortalBanner_West", at(pillarL.Position.X, 204, pillarFront(pillarL) + 0.2, 0))
put(ctx, "Banners", "Banner_Red", "PortalBanner_East", at(pillarR.Position.X, 204, pillarFront(pillarR) + 0.2, 0))
-- The processional: three carpets from the portal steps (z 22.5) to the spawn tile (z 53).
put(ctx, "Ground", "Carpet_Gold", "ProcessionCarpet_1", at(0, FT, 27.5, 0))
put(ctx, "Ground", "Carpet_Gold", "ProcessionCarpet_2", at(0, FT, 37.5, 0))
put(ctx, "Ground", "Carpet_Gold", "ProcessionCarpet_3", at(0, FT, 47.5, 0))

local placed, notes, circles, dropped = {}, {}, {}, {}
local lane = { -4.5, 4.5, 22, 52 } -- the spawn-to-portal walk: no solid within a stud of it
local rects = { { -13, 13, 11, 23 }, lane, { -5.5, 5.5, -9, -5 } } -- no scatter on the portal, the carpet or the spine's mouth
local function blocked(x, z)
	return x < -22.8 or x > 22.8 or z < -6.6 or z > 38.6 or (x > lane[1] - 1 and x < lane[2] + 1 and z > lane[3] - 1 and z < lane[4] + 1)
end
-- A solid piece: nudged by at most `shift`, filed, its footprint marked for the scatter. `optional` pieces (harvest props) that would
-- still block a bot walk lose their kit Collision box and stay decoration.
local function solid(groupName, kit, name, x, z, e, shift, yaw, optional, y, avoid)
	local nx, nz, hits = V2.nudge(wc, x, z, e, shift, avoid or blocked, placed)
	local m = put(ctx, groupName, kit, name, at(nx, y or FT, nz, yaw or 0))
	if optional and hits > 0 then
		for _, c in ipairs(m:GetChildren()) do
			if c:IsA("BasePart") and string.match(c.Name, "^Collision_%d+$") then
				c:Destroy()
			end
		end
		table.insert(dropped, name)
	end
	table.insert(notes, string.format("%s (%.1f, %.1f) moved %.1f, blocks %d%s", name, nx, nz, math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2), hits, optional and hits > 0 and ", box dropped" or ""))
	table.insert(circles, { nx, nz, e + 1.0 })
	return m, nx, nz
end

-- The six mode statues, first, so every other solid keeps clear of them. Three pairs flank the carpet (the spawn-to-portal walk) between
-- the spawn (z 56) and the portal (prompt anchor (0, 20)): BedWars and SkyWars nearest the spawn, then Duels and TNTRun, Spleef and
-- MurderMystery nearest the portal. West statues turn their fronts to +X (yaw 90), east ones to -X (yaw 270), so the plinth front and its
-- PromptPoint (2.8 in front of the centre, 2.5 up) face the lane. Each is nudged up to 2 studs to where it blocks the fewest bot walks;
-- its box is the kit's (5.2 x 3.9 x 5.2) and stays. A statue's PromptPoint stays more than 12 studs from the portal's PromptAnchor
-- (the contract wants more than 10: statue prompts and station prompts share E under OnePerButton).
local PORTAL_ANCHOR = Vector2.new(0, 20)
local function statueSpot(x, z) -- true where a statue must not stand
	local side = x < 0 and -1 or 1
	if math.abs(x) < 8.4 or math.abs(x) > 14 or z < 28 or z > 50.5 then
		return true
	end
	return (Vector2.new(x - side * 2.8, z) - PORTAL_ANCHOR).Magnitude < 12
end
local statueLayout = {
	{ "BedWars", -1, 9, 49 }, { "SkyWars", 1, 9, 49 },
	{ "Duels", -1, 10, 41 }, { "TNTRun", 1, 10, 41 },
	{ "Spleef", -1, 11.5, 33 }, { "MurderMystery", 1, 11.5, 33 },
}
for _, s in ipairs(statueLayout) do
	local nx, nz, hits = V2.nudge(wc, s[2] * s[3], s[4], 2.6, 2, statueSpot, placed)
	put(ctx, "ModeStatues", "ModeStatue_" .. s[1], "ModeStatue_" .. s[1], at(nx, FT, nz, s[2] < 0 and 90 or 270), { atomic = true })
	table.insert(circles, { nx, nz, 4.6 })
	table.insert(notes, string.format("ModeStatue_%s (%.1f, %.1f) blocks %d", s[1], nx, nz, hits))
end

-- Braziers flank the portal steps; lamps stand outside the gallery and behind the portal.
solid("Lights", "Brazier_A", "PortalBrazier_West", -11.5, 17.5, 1.6, 3, 0)
solid("Lights", "Brazier_A", "PortalBrazier_East", 11.5, 17.5, 1.6, 3, 0)
solid("Lights", "Lantern_Post_A", "AvenueLamp_West", -16, 38, 0.6, 2, 0)
solid("Lights", "Lantern_Post_A", "AvenueLamp_East", 16, 38, 0.6, 2, 0)
solid("Lights", "Lantern_Post_A", "BackLamp_West", -9.5, 5, 0.6, 5, 0)
solid("Lights", "Lantern_Post_A", "BackLamp_East", 9.5, 5, 0.6, 5, 0)

-- Four big trees at the plaza corners (trunk boxes only: the canopies are overhead), alternating the two big colours, each with
-- a harvest of one big pumpkin, two small and two leaf piles.
local trees = {
	{ "Tree_Large_Orange", "TreeOrange_NorthWest", -21.5, -3.5 },
	{ "Tree_Large_Red", "TreeRed_NorthEast", 21.5, -3.5 },
	{ "Tree_Large_Red", "TreeRed_SouthWest", -21.5, 36.5 },
	{ "Tree_Large_Orange", "TreeOrange_SouthEast", 21.5, 36.5 },
}
-- The south trees keep to the corners, x +-22.2..22.8: their canopies (10 studs out from the trunk) must stay off the statue labels at
-- x +-9..11.5 (a label sits at its statue's top, y 212 to 214, inside a canopy that reaches over it).
local function treeSpot(x, z)
	return blocked(x, z) or (z > 26 and math.abs(x) < 22.2)
end
for _, t in ipairs(trees) do
	local _, tx, tz = solid("Trees", t[1], t[2], t[3], t[4], 1.4, 5, rng:NextInteger(0, 3) * 90, nil, nil, treeSpot)
	local sx, sz = tx < 0 and 1 or -1, tz < 16 and 1 or -1 -- toward the plaza's middle
	solid("Props", "Pumpkin_Large", t[2] .. "_Pumpkin", tx + sx * 4.4, tz + sz * 1.6, 1.3, 3, rng:NextInteger(0, 3) * 90, true)
	for i, off in ipairs({ { 6.2, 3.2 }, { 3.0, 4.2 } }) do
		local px, pz = tx + sx * off[1], tz + sz * off[2]
		put(ctx, "Props", "Pumpkin_Small", t[2] .. "_PumpkinSmall_" .. i, at(px, FT, pz, rng:NextNumber(0, 360)))
		table.insert(circles, { px, pz, 1.4 })
	end
	for i, off in ipairs({ { sx * 1.2, sz * 5.4 }, { -sx * 4.5, sz * 1.0 } }) do
		put(ctx, "Props", "Leaves_Pile", t[2] .. "_Leaves_" .. i, at(tx + off[1], FT, tz + off[2], rng:NextNumber(0, 360)))
		table.insert(circles, { tx + off[1], tz + off[2], 1.8 })
	end
end

-- Hay at the north trees, rocks on the west and east edges (the west walkway opens at z 3..13: kept clear). Every boxed piece turns in
-- quarter turns, so its box stays square to the world and the walk test sees what the character will.
solid("Props", "Hay_Bale", "Hay_NorthWest", -16.5, -5.8, 2.0, 4, 0, true)
solid("Props", "Hay_Bale", "Hay_NorthEast", 16.5, -5.8, 2.0, 4, 0, true)
solid("Props", "Rock_Medium", "RockMedium_West", -22.6, 22.5, 1.7, 4, 90, true)
solid("Props", "Rock_Medium", "RockMedium_East", 22.6, 23.5, 1.7, 4, 180, true)
solid("Props", "Rock_Boulder", "RockBoulder_West", -26.8, 29.5, 2.7, 3, 90, true, G, function(x, z)
	return x > -25.5 or x < -30 or z < 22 or z > 36
end)

-- Scatter: grass on the floor's edges and round the trunks, flowers, leaf piles, small rocks and pumpkins: none on the carpet, the
-- portal or a solid. Non-solid (the kit gives these no box).
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassNorthEdge", 7, { -23, 23, -7.5, -6.3 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassWestEdgeNorth", 3, { -23.6, -22.4, -6, 2.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassWestEdgeSouth", 5, { -23.6, -22.4, 14.5, 37 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassSouthWest", 2, { -23, -17.5, 38.8, 39.6 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassSouthEast", 2, { 17.5, 23, 38.8, 39.6 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassNorthWestTree", 3, { -23.4, -15, -7, 3 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassNorthEastTree", 3, { 15, 23.4, -7, 3 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersNorthWest", 3, { -23, -12, -7, 2 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersNorthEast", 3, { 12, 23, -7, 2 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersSouthWest", 2, { -23, -14, 30, 39 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersSouthEast", 2, { 14, 23, 30, 39 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Leaves_Pile", "LeavesStrewn", 4, { -22, 22, -6, 38 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Rock_Small", "RockSmall", 5, { -23, 23, -7, 39 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Pumpkin_Small", "PumpkinSmallStrewn", 2, { -22, 22, -6, 3 }, FT, avoid, rng)

-- Effect anchors (invisible parts HubWorldFx fills): ground fog over the two northern halves and the carpet, fireflies by the
-- north-west tree.
V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(-14, 202.2, 6, 0), Vector3.new(22, 1.5, 22))
V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(14, 202.2, 6, 0), Vector3.new(22, 1.5, 22))
V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(0, 202.2, 32, 0), Vector3.new(20, 1.5, 16))
V2.anchor(ctx, "Fx", "FxAnchor_Fireflies", at(-19.5, 206, -1, 0), Vector3.new(14, 6, 14))

V2.publish(ctx)
local walks = {
	{ "spawn to the portal steps down the carpet", Vector2.new(0, 56), Vector2.new(0, 22) },
}
local res = V2.verify("Plaza", walks)
return string.format(
	"Plaza built: %d models (%d scatter), PLAY base y %.2f z %.2f, boxes dropped: %s\n%s\n%s\n%s",
	ctx.models, n, lintelTop, crownFront + 1.25, #dropped > 0 and table.concat(dropped, ", ") or "none", table.concat(notes, "\n"), res, V2.verifyStatues("Plaza")
)
