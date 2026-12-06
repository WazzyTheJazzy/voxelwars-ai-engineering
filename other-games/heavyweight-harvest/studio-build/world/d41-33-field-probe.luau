assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-33-field-probe.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30) and _G.D4Install (d4-90-install, MODE status))
-- Where the Trail's own agent walks in the open Prize Pumpkin Field: the planner's path from the field path's end (R3, R4) and the BedWalk's west end to each tend spot, simplified to a few
-- corners (Douglas-Peucker, 0.75 stud), so that connector marks can be placed where a straight line is known to be walkable. READ ONLY apart from the dressing it switches to "open" and back
-- to "preopen" (pcall'd, asserted at the end). Output rounded to 0.5.
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4, "load d41-30 and d4-90-install first")
local out = {}
local function simplify(pts: { Vector3 }, tol: number): { Vector3 }
	if #pts < 3 then
		return pts
	end
	local a, b = pts[1], pts[#pts]
	local worst, at = 0, 0
	for i = 2, #pts - 1 do
		local d = D41.pointSegDist(pts[i].X, pts[i].Z, a.X, a.Z, b.X, b.Z)
		if d > worst then
			worst, at = d, i
		end
	end
	if worst <= tol then
		return { a, b }
	end
	local left = simplify(table.move(pts, 1, at, 1, {}), tol)
	local right = simplify(table.move(pts, at, #pts, 1, {}), tol)
	local res = table.clone(left)
	for i = 2, #right do
		table.insert(res, right[i])
	end
	return res
end
local function r05(v: number): number
	return math.floor(v * 2 + 0.5) / 2
end
local function fmt(pts: { Vector3 }): string
	local t = {}
	for _, p in pts do
		table.insert(t, string.format("(%.1f, %.1f)", r05(p.X), r05(p.Z)))
	end
	return table.concat(t, " -> ")
end
local PAIRS = {
	{ "R3->T4W", 89, -122, 102, -165 },
	{ "R4->T4W", 89, -140, 102, -165 },
	{ "XB1->T4W", 91, -147, 102, -165 },
	{ "XB1->T5W", 91, -147, 132, -165 },
	{ "R3->T2R", 89, -122, 146, -115 },
	{ "R3->T3R", 89, -122, 176, -115 },
	{ "R4->T6R", 89, -140, 176, -179 },
	{ "T2R->T3R", 146, -115, 176, -115 },
}
local ok, err = pcall(function()
	table.insert(out, D4.dress("open"):split("\n")[1])
	task.wait()
	for _, p in PAIRS do
		local fa = assert(D41.floorAt(p[2], p[3]), "no floor " .. p[1])
		local fb = assert(D41.floorAt(p[4], p[5]), "no floor " .. p[1])
		local status, pts, len = D41.plan(fa + Vector3.new(0, 0.1, 0), fb + Vector3.new(0, 0.1, 0))
		local straight = Vector3.new(fb.X - fa.X, 0, fb.Z - fa.Z).Magnitude
		table.insert(out, string.format("%s floors y %.2f/%.2f: %s, %d wps, planar %.1f vs straight %.1f (%.3f): %s", p[1], fa.Y, fb.Y, status, #pts, len, straight, if straight > 0 then len / straight else 0, fmt(simplify(pts, 0.75))))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D4.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
