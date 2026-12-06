assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-24-engine-collision-probes.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- What the ENGINE says is solid at named points (not what the CanCollide flags say): workspace:GetPartBoundsInBox over Workspace.Map with RespectCanCollide = true,
-- a character-sized box (2 wide, 6 tall, 2 deep, centred 3 above the ground unless a point says otherwise). A hit lists the part names; no hit = a player walks through.
-- Used for the closed places, the decor policy (decision 11) and the middle ring. No probe part is created: the box is only a query volume.
local map = workspace.Map
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { map }
op.RespectCanCollide = true
local SIZE = Vector3.new(2, 6, 2)
local PROBES: { { any } } = {
	-- Glasshouse Garden
	{ "GH Hedge_West mid", Vector3.new(81, 3, 102) },
	{ "GH Hedge_InnerEast mid", Vector3.new(174, 3, 102) },
	{ "GH FenceRun_East mid", Vector3.new(177.5, 3, 104) },
	{ "GH FenceRun_Back mid", Vector3.new(128, 3, 149.5) },
	{ "GH FenceRun_FrontRight mid", Vector3.new(137, 3, 58.5) },
	{ "GH gate gap between the posts", Vector3.new(90, 3, 58.5) },
	{ "GH west edge, outside the hedge", Vector3.new(76, 3, 100) },
	{ "GH interior centre", Vector3.new(128, 3, 104) },
	-- Plot 7
	{ "P7 fence stub FrontLeft mid", Vector3.new(-100.5, 3, -48.5) },
	{ "P7 gate gap between the posts", Vector3.new(-88, 3, -48.5) },
	{ "P7 beside the stub, west end", Vector3.new(-109, 3, -48.5) },
	{ "P7 interior centre", Vector3.new(-88, 3, -73) },
	{ "P7 bale", Vector3.new(-100, 3, -53.5) },
	-- Market Lane
	{ "ML FenceRun_NorthPlot mid", Vector3.new(-157, 3, 2) },
	{ "ML FenceRun_SouthPlot mid", Vector3.new(-157, 3, 28) },
	{ "ML lane centre", Vector3.new(-157, 3, 15) },
	{ "ML north plot centre", Vector3.new(-157, 3, -15) },
	{ "ML Bales_NorthPlot", Vector3.new(-170, 3, -6) },
	-- East stubble
	{ "ES gate gap between the posts", Vector3.new(97, 3, 0) },
	{ "ES Hedge W_N mid", Vector3.new(97, 3, -27) },
	{ "ES FieldFence_N mid", Vector3.new(170, 3, -50) },
	{ "ES FairEdgeFence_North mid", Vector3.new(67.75, 3, -20.5) },
	-- the decor policy
	{ "Hub HayBaleStack_01", Vector3.new(0, 3, -26) },
	{ "Hub Scarecrow", Vector3.new(-58, 3, -11) },
	{ "Hub CornStalks_01", Vector3.new(-49, 3, -10) },
	{ "Hub Green_Picnic_North", Vector3.new(-3, 3, -12) },
	{ "Hub Green_PumpkinCluster_West", Vector3.new(-15, 3, 1.5) },
	{ "Patch1 HayBaleStack", Vector3.new(-44, 3, -94.25) },
	{ "Patch1 CornStalks_02", Vector3.new(-60, 3, -95.25) },
	{ "Prize Border.Bales", Vector3.new(102, 3, -68) },
	{ "FestivalField PumpkinPile_1", Vector3.new(104, 3, -110) },
	{ "Near Bales_01", Vector3.new(130, 3, -20) },
	{ "Near PumpkinPile_01", Vector3.new(80, 3, -54) },
	-- farmstead and animals
	{ "Barn walls", Vector3.new(-80, 7, -180) },
	{ "Farmhouse walls", Vector3.new(-36, 6, -166.5) },
	{ "Silo body", Vector3.new(-60, 10.5, -191.5) },
	{ "Silo ladder face", Vector3.new(-59.5, 11.5, -197.5) },
	{ "Paddock fence west mid", Vector3.new(-170, 3, -170) },
	{ "Cow_01 body", Vector3.new(-159.5, 3, -189.8) },
	{ "Tractor body", Vector3.new(12, 3, -116) },
	{ "Duck_1", Vector3.new(9, 3, -157) },
	-- trees and hedges
	{ "AutumnTree_22 trunk", Vector3.new(-84, 3, 2) },
	{ "AutumnTree_24 trunk (on the SouthWalk)", Vector3.new(-90, 3, 36) },
	{ "AutumnTree_01 trunk (north belt)", Vector3.new(-60, 3, -104) },
	{ "PoplarRow_01 line", Vector3.new(-91, 3, 4) },
	{ "Hedge_SouthCorn_E mid", Vector3.new(63, 3, 160) },
	{ "HedgeStrip_23 mid (patches)", Vector3.new(22, 3, -73) },
	-- the middle ring (d3-plan.json sector 0 samples) and a furniture scarecrow
	{ "Middle: tree (-290.3, -166.2)", Vector3.new(-290.3, 3, -166.2) },
	{ "Middle: hedge mid (-396, -246)", Vector3.new(-396, 3, -246) },
	{ "Middle: bale (-330.8, -214.9)", Vector3.new(-330.8, 3, -214.9) },
	{ "Middle: furniture scarecrow (120, -225.2)", Vector3.new(120, 3, -225.2) },
	-- the climbable and the unreachable
	{ "Windmill tower", Vector3.new(360.9, 35, 155.4) },
	{ "Boundary_East at the hill (600, 29, 0)", Vector3.new(600, 30, 0) },
}
local out = {}
for _, p in ipairs(PROBES) do
	local label, centre = p[1] :: string, p[2] :: Vector3
	local hits = workspace:GetPartBoundsInBox(CFrame.new(centre), SIZE, op)
	if #hits == 0 then
		table.insert(out, string.format("%-44s open", label))
	else
		local names = {}
		for i, h in ipairs(hits) do
			if i > 3 then break end
			table.insert(names, string.sub(h:GetFullName(), 15))
		end
		table.insert(out, string.format("%-44s SOLID: %s%s", label, table.concat(names, ", "), #hits > 3 and (" (+" .. (#hits - 3) .. " more)") or ""))
	end
end
return table.concat(out, "\n")
