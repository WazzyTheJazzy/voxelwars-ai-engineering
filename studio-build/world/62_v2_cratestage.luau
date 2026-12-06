-- 62_v2_cratestage.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or
-- with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.CrateStage from scratch. The zone keeps, as saved: PromptAnchor (HubStation, (44, 203, 52)), the two chest
-- displays CrateDisplay_Wood (54, 209, 60) and CrateDisplay_Gem (62, 210, 60) (tag CrateDisplay on the Model; the body of each spans y 205.0
-- to 210.6, x +-3.5 about 54 / 62, z 56.7..63.7), the Beam (58, 219, 60; Rewards flashes its Transparency on a big roll, CrateService sets
-- LastBigRoll on the CrateStage folder at run time), CameraPoint_CrateStage and CrateFloor (32 x 32, x 40..72, z 40..72). The old stage
-- slab, the two pedestals, the sign and its posts and the four lanterns go at run time. The chest-opening cutscene is not here: the Vault
-- (ReplicatedStorage.Assets.Vault) is cloned to (0, 5000, 0), so nothing in this zone is in its shots.
-- New: a timber gate at the walkway side (arch at x 42 on the prompt row, CHESTS over it, readable from the East strip), a crate plinth
-- under each chest (two by two crates, the top 0.55 under the chest's floating body), a velvet curtain wall behind with a small yellow tree
-- over it, rope barriers in front, two lantern posts, gold carpets from the gate, planting and ground mist. No tag, attribute, script or
-- kept name; no MapV2 child is named like a kept part (PromptAnchor, CrateDisplay_*, Beam, CameraPoint_CrateStage, CrateFloor).
local V2 = V2 or _G.VW_V2
assert(V2, "62_v2_cratestage: load 50_v2_lib first")

local ctx = V2.begin("CrateStage")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(6201)

local stage = workspace.Map.CrateStage
local anchorPos = stage.PromptAnchor.Position -- (44, 203, 52)
assert((stage.CrateDisplay_Wood:GetPivot().Position - Vector3.new(54, 209, 60)).Magnitude < 0.6, "62_v2_cratestage: the wood chest moved")

-- The gate: Arch_Timber yaw 270 (front to -X, opening 7.6 wide along z) on the prompt row, CHESTS 0.6 behind its plane like CLASSES on its
-- arch, 12.3 up (above the arch's 11.7).
put(ctx, "Gate", "Arch_Timber", "ChestsGate", at(42, FT, 52, 270))
put(ctx, "Words", "Word_CHESTS", "ChestsWord", at(42.6, FT + 12.3, 52, 270))
put(ctx, "Ground", "Carpet_Gold", "GateCarpet_West", at(47.2, FT, 52, 90))
put(ctx, "Ground", "Carpet_Gold", "GateCarpet_East", at(57.2, FT, 52, 90))

-- A plinth under each chest: two by two crates, 6 x 6, the top at 204.45 (the chest's body starts at 205.0).
for _, c in ipairs({ { "Wood", 54 }, { "Gem", 62 } }) do
	local cx = c[2]
	local k = 0
	for _, dx in ipairs({ -1.5, 1.5 }) do
		for _, dz in ipairs({ -1.5, 1.5 }) do
			k += 1
			put(ctx, "Plinths", "Block_Crate", string.format("Plinth%s_%d", c[1], k), at(cx + dx, FT, 60.2 + dz, 0))
		end
	end
end

-- The velvet wall behind the chests (z 68, front to -Z) with a yellow tree over it; the stone pillars frame the curtains.
put(ctx, "Backdrop", "Curtain_Drape", "CurtainWest", at(53, FT, 68, 180))
put(ctx, "Backdrop", "Curtain_Drape", "CurtainEast", at(64.6, FT, 68, 180))
put(ctx, "Backdrop", "Pillar_Stone", "CurtainPillar_West", at(47, FT, 68, 0))
put(ctx, "Backdrop", "Pillar_Stone", "CurtainPillar_Middle", at(58.8, FT, 68, 0))
put(ctx, "Backdrop", "Pillar_Stone", "CurtainPillar_East", at(70.6, FT, 68, 0))
put(ctx, "Trees", "Tree_Small_Yellow", "StageTree", at(58.8, FT, 71, 0))

-- Rope barriers in front of the plinths (z 55, four runs of 4.8) and a run down each end; lantern posts at the front corners.
for i = 0, 3 do
	put(ctx, "Ropes", "Stanchion_Rope", "FrontRope_" .. (i + 1), at(50.8 + i * 4.8, FT, 55, 0), { thicken = 1 })
end
put(ctx, "Lights", "Lantern_Post_A", "StageLamp_West", at(47.2, FT, 56.5, 0))
put(ctx, "Lights", "Lantern_Post_A", "StageLamp_East", at(68.8, FT, 56.5, 0))

-- Scatter (non-solid): not on the carpets' row (z 49..55), the plinths, the curtain wall, the tree, the prompt (4 studs), a solid.
local circles = { { anchorPos.X, anchorPos.Z, 4.5 }, { 58.8, 71, 3 }, { 47.2, 56.5, 2 }, { 68.8, 56.5, 2 } }
local rects = { { 40, 72, 48.8, 55.8 }, { 50.5, 65.5, 56.5, 64 }, { 45, 73, 66.5, 72 }, { 40.5, 44.5, 45, 59 } }
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassStage", 7, { 41, 72, 41, 72 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersStage", 2, { 41, 72, 41, 72 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesStage", 3, { 41, 72, 41, 72 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinSmall", 2, { 41, 72, 41, 72 }, FT, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(58, 202.2, 58, 0), Vector3.new(28, 1.5, 24))

V2.publish(ctx)
local walks = {
	{ "walkway to the prompt", Vector2.new(38, 52), Vector2.new(44, 52) },
	{ "lane east of the gate", Vector2.new(46, 50), Vector2.new(60, 48) },
}
if not table.find(V2.WALK_DRESSED, "CrateStage") then
	table.insert(V2.WALK_DRESSED, "CrateStage")
end
return string.format("CrateStage built: %d models (%d scatter)\n%s", ctx.models, n, V2.summary("CrateStage", walks))
