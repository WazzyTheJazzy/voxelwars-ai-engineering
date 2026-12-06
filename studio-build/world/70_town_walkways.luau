-- 70_town_walkways.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.Walkways only: the river ring (four solid sand beds, four non-solid water slabs), the 14 stone kerbs along
-- both banks (solid, top 202.1, gaps at the bridges), Bridge_S (flat deck 201.9 and two parapets), the south promenade, the two back-lane
-- paths and the four alleys. The north bridges are Spine's. No tag, attribute, script or kept name; every part anchored.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_walkways: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("Walkways")
local box = V2.box
local PAVE, STONE = "#A59F93", "#7D7D86"
for _, b in ipairs({ { "N", -131, 131, -100, -88 }, { "S", -131, 131, 118, 130 }, { "W", -131, -119, -88, 118 }, { "E", 119, 131, -88, 118 } }) do
	box(ctx, "RiverBeds", "RiverBed_" .. b[1], b[2], b[3], 201, 201.1, b[4], b[5], "#6B6F5A", { solid = true, mat = Enum.Material.Sand })
	box(ctx, "Water", "River_" .. b[1], b[2], b[3], 201.1, 201.8, b[4], b[5], "#3E8FC9", { tr = 0.4, ghost = true })
end
local function kerb(name, x0, x1, z0, z1)
	box(ctx, "Kerbs", name, x0, x1, 201, 202.1, z0, z1, STONE, { solid = true })
end
kerb("KerbInner_N1", -119, -55, -88, -87)
kerb("KerbInner_N2", -41, 41, -88, -87)
kerb("KerbInner_N3", 55, 119, -88, -87)
kerb("KerbInner_S1", -119, -7, 117, 118)
kerb("KerbInner_S2", 7, 119, 117, 118)
kerb("KerbInner_W", -119, -118, -87, 117)
kerb("KerbInner_E", 118, 119, -87, 117)
kerb("KerbOuter_N1", -132, -55, -101, -100)
kerb("KerbOuter_N2", -41, 41, -101, -100)
kerb("KerbOuter_N3", 55, 132, -101, -100)
kerb("KerbOuter_S1", -132, -7, 130, 131)
kerb("KerbOuter_S2", 7, 132, 130, 131)
kerb("KerbOuter_W", -132, -131, -100, 130)
kerb("KerbOuter_E", 131, 132, -100, 130)
box(ctx, "BridgeSouth", "Bridge_S_Deck", -6, 6, 201.4, 201.9, 114, 134, "#B0A99B", { solid = true })
box(ctx, "BridgeSouth", "Bridge_S_Parapet_W", -7, -6, 201.5, 204.5, 114, 134, STONE, { solid = true })
box(ctx, "BridgeSouth", "Bridge_S_Parapet_E", 6, 7, 201.5, 204.5, 114, 134, STONE, { solid = true })
box(ctx, "Paving", "Promenade_South", -118, 118, 201, 201.5, 104, 117, PAVE, { solid = true })
box(ctx, "Paving", "BackLane_West", -114, -106, 201, 201.5, -80, 104, PAVE, { solid = true })
box(ctx, "Paving", "BackLane_East", 106, 114, 201, 201.5, -80, 104, PAVE, { solid = true })
box(ctx, "Paving", "Alley_West_North", -106, -60, 201, 201.5, -30, -20, PAVE, { solid = true })
box(ctx, "Paving", "Alley_West_South", -106, -60, 201, 201.5, 44, 54, PAVE, { solid = true })
box(ctx, "Paving", "Alley_East_North", 60, 106, 201, 201.5, -30, -13, PAVE, { solid = true })
box(ctx, "Paving", "Alley_East_South", 60, 106, 201, 201.5, 37, 54, PAVE, { solid = true })
V2.publish(ctx)
return V2.verifyTown("Walkways")
