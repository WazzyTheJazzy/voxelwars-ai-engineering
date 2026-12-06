-- d41-170-edge-t-trial.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; READ ONLY; needs _G.D41 (d41-30))
-- Why d41-169's first run failed two legs per dressing on BODY (X_V4 > X_B1t and X_V2b > X_V2at, "BODY FestivalField.BedWalk / FieldPath"): the proof's BODY test is an axis-aligned 2 x 5 x 2 Blockcast lifted 0.6 above the HIGHER
-- end of the leg, so a leg that ends on the Terrain 0.47 / 0.49 stud from a 1-stud slab face has its body block (half width 1.0) overlap the slab's top 0.4 stud at its end; the legs that cross the edge are lifted to the slab
-- (1.6) and pass. This chunk finds how far beyond the face the t mark has to stand for the legs that end on it to pass: for each candidate offset it builds the reverse leg (a point 5 studs back on the same line > t) and the
-- forward leg (t > the same point) with D41.leg's own BODY test (D41.bodyHit) and prints which offsets are clear. The leg lines are those of the install's marks: A is X_B1 > X_V4 (the edge at z -151, direction (0.26764, -0.96352)),
-- B is X_V2a > X_V2b (the edge at x 94, direction (1, 0)). Writes nothing.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
local D41: any = (_G :: any).D41
assert(D41 and D41.bodyHit and D41.floorAt, "load d41-30 first")
local out = {}
local function floorPoint(x: number, z: number): Vector3
	local f = D41.floorAt(x, z)
	assert(f, `no floor under ({x}, {z})`)
	return f
end
local LINES = {
	{ name = "A (BedWalk south face z -151)", face = Vector3.new(94.8333, 0, -151), dir = Vector3.new(0.26764, 0, -0.96352), faceNormal = Vector3.new(0, 0, 1) },
	{ name = "B (FieldPath east face x 94)", face = Vector3.new(94, 0, -85), dir = Vector3.new(1, 0, 0), faceNormal = Vector3.new(-1, 0, 0) },
}
for _, ln in LINES do
	table.insert(out, "line " .. ln.name)
	for _, beyond in { 0.5, 0.8, 0.95, 1.0, 1.02, 1.03, 1.05, 1.1, 1.5 } do
		-- distance beyond the face measured across it: along the leg that is beyond / |dir . normal|
		local across = math.abs(ln.dir:Dot(ln.faceNormal))
		local s = beyond / across
		local tpos = ln.face + ln.dir * s
		local back = ln.face + ln.dir * (s + 5)
		local t3 = floorPoint(tpos.X, tpos.Z)
		local b3 = floorPoint(back.X, back.Z)
		local hitRev = D41.bodyHit(b3, t3)
		local hitFwd = D41.bodyHit(t3, b3)
		table.insert(out, string.format("  t %.2f beyond the face (%.3f, %.3f), %.3f from the face along the leg: reverse leg (to t) BODY %s; forward leg (from t) BODY %s", beyond, tpos.X, tpos.Z, s, if hitRev then "HIT " .. hitRev.Instance.Name else "clear", if hitFwd then "HIT " .. hitFwd.Instance.Name else "clear"))
	end
end
return table.concat(out, "\n")
