assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-39-plan-paths.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30) and _G.D4Install; READ ONLY apart from the dressing, put back)
-- The planner's own waypoints for a list of { name, ax, az, bx, bz } legs (every waypoint with its y), to see where and why a leg that is straight one way detours the other (a step from the
-- 0.02 Terrain up onto a 1.0 slab, a lantern post). Used with different PAIRS while the field connectors were placed.
local STATE = "open"
local PAIRS = {
	{ "XV2a>R2", 100, -85, 89, -92 },
	{ "R2>XV2a", 89, -92, 100, -85 },
	{ "XV2a>R7", 100, -85, 91.5, -92 },
	{ "(96,-85)>(92,-90)", 96, -85, 92, -90 },
}
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4, "load d41-30 and d4-90-install first")
local out = {}
local ok, err = pcall(function()
	table.insert(out, D4.dress(STATE):split("\n")[1])
	task.wait()
	for _, p in PAIRS do
		local fa = assert(D41.floorAt(p[2], p[3]), "no floor " .. p[1])
		local fb = assert(D41.floorAt(p[4], p[5]), "no floor " .. p[1])
		local status, pts, len = D41.plan(fa + Vector3.new(0, 0.1, 0), fb + Vector3.new(0, 0.1, 0))
		local straight = Vector3.new(fb.X - fa.X, 0, fb.Z - fa.Z).Magnitude
		local t = {}
		for _, w in pts do
			table.insert(t, string.format("(%.1f, %.2f, %.1f)", w.X, w.Y, w.Z))
		end
		table.insert(out, string.format("%s: %s planar %.1f vs straight %.1f (%.3f), floors y %.2f -> %.2f: %s", p[1], status, len, straight, if straight > 0 then len / straight else 0, fa.Y, fb.Y, table.concat(t, " ")))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D4.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
