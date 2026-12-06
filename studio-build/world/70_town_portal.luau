-- 70_town_portal.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.ArenaPortal only: the dais (a solid body top 203.0 and two solid steps, tops
-- 202.5 and 202.0) at x -20..20, z -80..-58; the gate (two solid pillars 4 x 26 x 4 at x +-10, z -74, inner faces x +-8; a lintel and a crown,
-- not solid); the kit Word_PLAY on the lintel's +Z face facing the spawn; two brazier blocks. PortalFace and PromptAnchor are kept parts moved
-- by Layout ((0, 216, -74) and (0, 204.5, -66)), not built here.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_portal: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("ArenaPortal")
local box = V2.box
box(ctx, "Dais", "Dais_Body", -20, 20, 201, 203, -80, -62, "#8F8A80", { solid = true })
box(ctx, "Dais", "Dais_StepB", -20, 20, 201, 202.5, -62, -60, "#A59F93", { solid = true })
box(ctx, "Dais", "Dais_StepA", -20, 20, 201, 202, -60, -58, "#B8B2A6", { solid = true })
box(ctx, "Gate", "Gate_Pillar_West", -12, -8, 203, 229, -76, -72, "#6E6E78", { solid = true })
box(ctx, "Gate", "Gate_Pillar_East", 8, 12, 203, 229, -76, -72, "#6E6E78", { solid = true })
box(ctx, "Gate", "Gate_Lintel", -12, 12, 229, 233, -76, -72, "#8F8A80")
box(ctx, "Gate", "Gate_Crown", -6, 6, 233, 236, -75.5, -72.5, "#D8B040")
V2.put(ctx, "Gate", "Word_PLAY", "PlayWord", V2.at(0, 231 - 3.2, -71.8, 0))
box(ctx, "Braziers", "Brazier_West", -16, -14, 203, 204.5, -67, -65, "#5A5A62")
box(ctx, "Braziers", "Brazier_East", 14, 16, 203, 204.5, -67, -65, "#5A5A62")
V2.publish(ctx)
return V2.verifyTown("ArenaPortal")
