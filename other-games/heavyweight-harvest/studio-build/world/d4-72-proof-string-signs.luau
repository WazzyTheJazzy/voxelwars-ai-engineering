assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-72-proof-string-signs.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112, items 1 and 2; Edit; READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- What the move of Decor.LanternString_Path (d4-70) and the raise of the six BedSigns (d4-71) must prove, by actual collision shape (workspace:GetPartsInPart with a probe that is never collidable
-- and is destroyed at the end; a probe that merely touches a face counts as a hit, so every probe sits 0.1 inside the volume it tests):
--  1 as built        the string's parts: position, extent, collision flags, lowest point, tags; the parked pennants; the nine GUIs the experience-designer built, listed with their sizes
--  2 collision       each of the nine posts is solid (a probe in its shaft finds the Posts union); every span between two posts is open from y 1.1 to 14 (nothing collidable, so the lanterns, line and
--                    pennants hang over free air)
--  3 the corridor    nothing collidable stands between the FieldPath's east edge and either race board: a probe over x 94.1..98.4, y 0.6..13, z -123..-89 (both boards' z extents, -121..-111 and
--                    -101..-91, with 2 studs of margin), in the pre-opening, open and Halloween dressings. (A first run used z -137.5..-63.5 and found Drop 3's hay bale pile Border.Bales at
--                    z -72.7..-63.3 by the entrance, which is not between the path and a board)
--  4 sight lines     the experience-designer's own test (ui/v2-d4-00p): from eyes on the FieldPath (90 and 93.5, y 5.5, level with each board, 6 studs either side) to each board's title, sub-title and
--                    both row ends, a raycast that hits anything but the face is a blocked line (16 per board, 32 in all: 6 were blocked before the move); plus six more eyes at the path's west edge
--                    (86.5, y 5.5 and y 9.5) where capture 08's camera now has to stand
--  5 keep clear      for every post, how close the nearest collidable neighbour is (the string itself and the FieldPath left out: the path edge is 0.25 stud from the plinths by design): a growing
--                    probe around the post (0.1, 0.3, 0.6, 1, 2, 3, 3.6, 4) names each neighbour at the smallest growth that reaches it
--  6 the signs       the six BedSigns' centres (y 2.0), and each SignGui still a child of its sign with its instances intact
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local ff = map.FestivalField
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local out = {}
local op = OverlapParams.new()
local probe = Instance.new("Part")
probe.Name = "D4StringProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.Transparency = 1
probe.Parent = workspace
local function solidsIn(cf: CFrame, size: Vector3): { string }
	probe.Size = size
	probe.CFrame = cf
	local names = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		if p ~= probe and p.CanCollide and p:IsDescendantOf(map) then
			table.insert(names, (p:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""):gsub("^Workspace%.Map%.", "")))
		end
	end
	table.sort(names)
	return names
end
local function box(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number): (CFrame, Vector3)
	return CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0)
end
local function verdict(names: { string }, expectNone: boolean): string
	return if (#names == 0) == expectNone then "PASS" else "FAIL"
end

local ok, err = pcall(function()
	-- 1 as built
	local m = ff.Decor.LanternString_Path
	local lo, hi, rows = math.huge, -math.huge, {}
	local lowest = math.huge
	for _, c in m:GetChildren() do
		local u = c :: BasePart
		lo, hi = math.min(lo, u.Position.X - u.Size.X / 2), math.max(hi, u.Position.X + u.Size.X / 2)
		if not u.CanCollide then
			lowest = math.min(lowest, u.Position.Y - u.Size.Y / 2)
		end
		table.insert(rows, string.format("%s %s%s cc=%s cq=%s x %.3f..%.3f y %.2f..%.2f z %.2f..%.2f", u.Name, u.Material.Name, if u:IsA("UnionOperation") then " " .. u.CollisionFidelity.Name else "", tostring(u.CanCollide), tostring(u.CanQuery), u.Position.X - u.Size.X / 2, u.Position.X + u.Size.X / 2, u.Position.Y - u.Size.Y / 2, u.Position.Y + u.Size.Y / 2, u.Position.Z - u.Size.Z / 2, u.Position.Z + u.Size.Z / 2))
	end
	table.sort(rows)
	local pen = SS.SeasonParked:FindFirstChild("HalloweenPennants") :: BasePart?
	if pen then
		lo, hi = math.min(lo, pen.Position.X - pen.Size.X / 2), math.max(hi, pen.Position.X + pen.Size.X / 2)
		lowest = math.min(lowest, pen.Position.Y - pen.Size.Y / 2)
		table.insert(rows, string.format("HalloweenPennants (parked) cc=%s x %.3f..%.3f y %.2f..%.2f z %.2f..%.2f ShowWhen %s ParkedFrom %s", tostring(pen.CanCollide), pen.Position.X - pen.Size.X / 2, pen.Position.X + pen.Size.X / 2, pen.Position.Y - pen.Size.Y / 2, pen.Position.Y + pen.Size.Y / 2, pen.Position.Z - pen.Size.Z / 2, pen.Position.Z + pen.Size.Z / 2, tostring(pen:GetAttribute("ShowWhen")), tostring(pen:GetAttribute("ParkedFrom"))))
	end
	table.insert(out, string.format("1 LanternString_Path (Model, tags %s, pivot %s): everything, the parked pennants included, lies in x %.3f..%.3f (the FieldPath is x 86..94: %s); lowest point of a non-colliding piece y %.2f (7 or more: %s)\n   %s", table.concat(CS:GetTags(m), ","), tostring(m:GetPivot().Position), lo, hi, if hi <= 86 then "PASS, all west of it" else "FAIL", lowest, if lowest >= 7 then "PASS" else "FAIL", table.concat(rows, "\n   ")))

	-- 2 collision: nine posts solid, eight spans open
	local solidCount, spanBad = 0, {}
	for k = 0, 8 do
		local cz = -64.5 - 9 * k
		local cf, sz = box(84.6, 1.1, cz - 0.4, 85.4, 9, cz + 0.4)
		local names = solidsIn(cf, sz)
		if #names == 1 and names[1] == "Decor.LanternString_Path.Posts" then
			solidCount += 1
		end
	end
	for k = 0, 7 do
		local zk = -64.5 - 9 * k
		local cf, sz = box(84.6, 1.1, zk - 8.1, 85.4, 14, zk - 0.9) -- between this post and the next, 0.15 clear of each plinth edge
		local names = solidsIn(cf, sz)
		if #names > 0 then
			table.insert(spanBad, string.format("span %d: %s", k + 1, table.concat(names, ", ")))
		end
	end
	table.insert(out, string.format("2 collision: %d of 9 posts solid (a probe in the shaft finds exactly the Posts union) -> %s; the 8 spans open from y 1.1 to 14 (nothing collidable where the lanterns, line and pennants hang): %d blocked -> %s %s", solidCount, if solidCount == 9 then "PASS" else "FAIL", #spanBad, if #spanBad == 0 then "PASS" else "FAIL", table.concat(spanBad, "; ")))

	-- 3 the corridor between the path and the boards, in each dressing
	local cf, sz = box(94.1, 0.6, -123, 98.4, 13, -89)
	for _, state in { "preopen", "open", "halloween" } do
		D.dress(state)
		local names = solidsIn(cf, sz)
		table.insert(out, string.format("3 corridor between the FieldPath's east edge and the boards (x 94.1..98.4, y 0.6..13, z -123..-89), %s dressing: %d collidable parts%s -> %s", state, #names, if #names > 0 then " [" .. table.concat(names, ", ") .. "]" else "", verdict(names, true)))
	end

	-- 4 sight lines, the experience-designer's test and the path-edge eyes
	local function lines(board: string, eyesAt: { Vector3 }): (number, number, { string })
		local face = ff[board].RaceFace :: BasePart
		local total, blocked, who = 0, 0, {}
		for _, e in eyesAt do
			local eye = Vector3.new(e.X, e.Y, face.Position.Z + e.Z)
			for _, off in { Vector3.new(-0.3, 3.0, 0), Vector3.new(-0.3, -0.9, 4.2), Vector3.new(-0.3, -0.9, -4.2), Vector3.new(-0.3, 1.6, 0) } do
				local target = face.Position + off
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { face }
				local r = workspace:Raycast(eye, target - eye, params)
				total += 1
				if r then
					blocked += 1
					table.insert(who, string.format("%s from (%.1f, %.1f, %.1f)", (r.Instance:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")), eye.X, eye.Y, eye.Z))
				end
			end
		end
		return total, blocked, who
	end
	local designer = { Vector3.new(90, 5.5, 0), Vector3.new(93.5, 5.5, 0), Vector3.new(90, 5.5, -6), Vector3.new(90, 5.5, 6) }
	local edge = { Vector3.new(86.5, 5.5, 0), Vector3.new(86.5, 9.5, 0), Vector3.new(86.5, 5.5, -6), Vector3.new(86.5, 5.5, 6), Vector3.new(86.5, 9.5, -6), Vector3.new(86.5, 9.5, 6) }
	for _, state in { "preopen", "open", "halloween" } do
		D.dress(state)
		local t1, b1, w1 = 0, 0, {}
		local t2, b2, w2 = 0, 0, {}
		for _, board in { "WeekRaceBoard", "PrizeRaceBoard" } do
			local t, b, w = lines(board, designer)
			t1 += t
			b1 += b
			for _, x in w do
				table.insert(w1, board .. ": " .. x)
			end
			t, b, w = lines(board, edge)
			t2 += t
			b2 += b
			for _, x in w do
				table.insert(w2, board .. ": " .. x)
			end
		end
		table.insert(out, string.format("4 sight lines, %s dressing: the designer's test %d of %d blocked%s; the path-edge eyes %d of %d blocked%s -> %s", state, b1, t1, if b1 > 0 then " (" .. table.concat(w1, " | ") .. ")" else "", b2, t2, if b2 > 0 then " (" .. table.concat(w2, " | ") .. ")" else "", if b1 == 0 and b2 == 0 then "PASS" else "FAIL"))
	end

	-- 5 keep clear, in the open dressing (the GateOpen leaf is standing) and in the pre-opening one
	local STEPS = { 0.1, 0.3, 0.6, 1, 2, 3, 3.6, 4 }
	for _, state in { "open", "preopen" } do
		D.dress(state)
		local first: { [string]: number } = {}
		for k = 0, 8 do
			local cz = -64.5 - 9 * k
			for _, g in STEPS do
				local pcf, psz = box(84.25 - g, 0 - g, cz - 0.75 - g, 85.75 + g, 10 + g, cz + 0.75 + g)
				for _, name in solidsIn(pcf, psz) do
					if name ~= "Decor.LanternString_Path.Posts" and name ~= "FieldPath" then
						local key = name
						if first[key] == nil or g < first[key] then
							first[key] = g
						end
					end
				end
			end
		end
		local keys = {}
		for name, g in first do
			table.insert(keys, string.format("%s first reached at +%.1f stud%s", name, g, if g == 0.1 then " (touching)" else ""))
		end
		table.sort(keys)
		table.insert(out, string.format("5 keep clear, %s dressing: collidable neighbours of the nine posts within 4 studs (each is named at the smallest growth that reaches it, so its clearance is a little under that growth): %s", state, if #keys == 0 then "none" else table.concat(keys, "; ")))
	end
	local west: any = ff.Border.CornRing_West
	table.insert(out, string.format("   by arithmetic: CornRing_West's east face x %.2f to the plinths' west edge x 84.25 = %.2f studs; the FieldArch's west post (z -60..-59) to the first post's plinth (z -63.75) = 3.75 studs; the open GateOpen leaf (x 83.5..84.0) to the plinths = 0.25; the FieldPath's west edge (x 86) to the plinths = 0.25", west.Position.X + west.Size.Z / 2, 84.25 - (west.Position.X + west.Size.Z / 2)))

	-- 6 the signs and the experience-designer's GUIs (listed, not touched)
	local signs = {}
	local allOk = true
	for k = 1, 6 do
		local s = ff.PrizeBeds["Bed" .. k].BedSign :: BasePart
		local g = s:FindFirstChild("SignGui")
		local good = math.abs(s.Position.Y - 2) < 0.001 and g ~= nil and g.Parent == s and #g:GetDescendants() == 21
		allOk = allOk and good
		table.insert(signs, string.format("Bed%d (%.0f, %.2f, %.0f) y %.2f..%.2f SignGui %s", k, s.Position.X, s.Position.Y, s.Position.Z, s.Position.Y - s.Size.Y / 2, s.Position.Y + s.Size.Y / 2, if g then #g:GetDescendants() .. " instances" else "MISSING"))
	end
	table.insert(out, string.format("6 BedSigns at centre y 2.00 with their SignGui (21 instances) still on them -> %s: %s", if allOk then "PASS" else "FAIL", table.concat(signs, " | ")))
	local guis = {}
	for _, d in ff:GetDescendants() do
		if d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			table.insert(guis, string.format("%s.%s %s (%d instances inside)", ((d.Parent :: Instance):GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")), d.Name, d.ClassName, #d:GetDescendants()))
		end
	end
	table.sort(guis)
	table.insert(out, string.format("   the experience-designer's GUIs under FestivalField (listed, not touched): %d: %s", #guis, table.concat(guis, " | ")))
end)
probe:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; probe removed: " .. tostring(workspace:FindFirstChild("D4StringProbe") == nil))
return table.concat(out, "\n")
