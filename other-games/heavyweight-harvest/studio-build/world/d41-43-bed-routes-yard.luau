assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-43-bed-routes-yard.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D41.req from d41-42 (the last dressing it planned in))
-- Where the own-bed Trail routes (each patch's start set to its own Prize bed, the Prize trail) run through the stage yard and the north flank: for every own-bed route whose polyline comes within
-- 6 studs of a crowd spot (C5..C10) or a grower's home, the route's label, the nearest point and its distance, and the route simplified to its corners (Douglas-Peucker 1.0 stud).
local D41: any = (_G :: any).D41
assert(D41 and D41.req, "run d41-42 first")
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
local TARGETS = { "C5", "C6", "C7", "C8", "C9", "C10", "H_FERN", "H_THEO", "H_MABEL", "H_BOARD" }
local count = 0
for _, r in D41.req.bed do
	if string.sub(r.label, 1, 4) ~= "walk" then
		local hits = {}
		for _, id in TARGETS do
			local m = D41.marks[id]
			local best = math.huge
			for i = 1, #r.pts - 1 do
				best = math.min(best, D41.pointSegDist(m.x, m.z, r.pts[i].X, r.pts[i].Z, r.pts[i + 1].X, r.pts[i + 1].Z))
			end
			if best < 6 then
				table.insert(hits, string.format("%s %.1f", id, best))
			end
		end
		if #hits > 0 then
			count += 1
			local t = {}
			for _, p in simplify(r.pts, 1.0) do
				table.insert(t, string.format("(%.0f, %.0f)", p.X, p.Z))
			end
			table.insert(out, string.format("%s: near [%s]: %s", r.label, table.concat(hits, ", "), table.concat(t, " ")))
		end
	end
end
table.insert(out, string.format("%d own-bed routes of %d come within 6 studs of a crowd spot or a home", count, #D41.req.bed - 36))
return table.concat(out, "\n")
