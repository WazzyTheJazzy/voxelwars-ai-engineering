assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-44-proof-zone5.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit, READ ONLY; needs _G.D4Install only for the dressing it checks)
-- Test 4 b zone 5 (d3-49): inside a district's Bounds only its own Edge, Bounds and Connection; scenery keeps out. Checked here for the THREE STILL-RESERVED districts
-- (MorePatches.Plot7, MorePatches.Plot8, MarketLane, GlasshouseGarden: Plot7 and Plot8 share the MorePatches folder) against every BasePart under Map in the worst-case dressing
-- (open + Halloween), oriented boxes against the Bounds' axis-aligned box. The Middle and Far rings are left out as in d3-49's direct pass: they are Countryside pieces this cycle does not
-- touch (the round trip proves it: the inventory equals the baseline), and d3-49's ring-plan pass found 0 plan items inside a Bounds.
-- And the other side of the rule: every piece this cycle puts inside FestivalField lies inside its own Bounds (x 78..208, z -186..-58, y 0..60).
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local ff = map.FestivalField
local out = { D.dress("halloween"):split("\n")[1] }
local function aabb(p: BasePart): (Vector3, Vector3)
	local cf, h = p.CFrame, p.Size / 2
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
				lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
				hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
			end
		end
	end
	return lo, hi
end
local function isRing(d: Instance): boolean
	return d:IsDescendantOf(map.Countryside.Middle) or d:IsDescendantOf(map.Countryside.Far)
end
local districts = { { "MorePatches.Plot7", map.MorePatches.Plot7 }, { "MorePatches.Plot8", map.MorePatches.Plot8 }, { "MarketLane", map.MarketLane }, { "GlasshouseGarden", map.GlasshouseGarden } }
local offenders, pairsTested = {}, 0
local newParts = 0
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and not d:IsDescendantOf(map.Ground) and not isRing(d) then
		local lo, hi = aabb(d)
		if d:GetAttribute("D4") then
			newParts += 1
		end
		for _, b in districts do
			local folder = b[2]
			if not d:IsDescendantOf(folder) then
				local bl, bh = aabb(folder.Bounds)
				pairsTested += 1
				if lo.X < bh.X and hi.X > bl.X and lo.Z < bh.Z and hi.Z > bl.Z and lo.Y < bh.Y and hi.Y > bl.Y then
					table.insert(offenders, (d:GetFullName():gsub("^Workspace%.Map%.", "")) .. " in " .. b[1])
				end
			end
		end
	end
end
table.insert(out, string.format("ZONE 5 (three still-reserved districts, %d Bounds): %d part/Bounds pairs tested over every non-ring part under Map (%d of them D4-marked parts); offenders inside a Bounds: %d %s -> %s", #districts, pairsTested, newParts, #offenders, table.concat(offenders, " | "), if #offenders == 0 then "PASS" else "FAIL"))
local bl, bh = aabb(ff.Bounds)
local function isMine(d: Instance): boolean -- a piece of this cycle: D4-marked (or under a D4-marked piece), or an old Edge piece it moved (D4From)
	local cur: Instance? = d
	while cur and cur ~= ff do
		if cur:GetAttribute("D4") or cur:GetAttribute("D4From") then
			return true
		end
		cur = cur.Parent
	end
	return false
end
local outside, older = {}, {}
local nMine, nOlder = 0, 0
for _, d in ff:GetDescendants() do
	if d:IsA("BasePart") and d ~= ff.Bounds and d.Name ~= "CameraPoint" then -- the CameraPoint is a camera position (60, 40, -20), not field geometry
		local mine = isMine(d)
		if mine then
			nMine += 1
		else
			nOlder += 1
		end
		local lo, hi = aabb(d)
		if lo.X < bl.X - 0.01 or hi.X > bh.X + 0.01 or lo.Z < bl.Z - 0.01 or hi.Z > bh.Z + 0.01 or lo.Y < bl.Y - 0.01 or hi.Y > bh.Y + 0.01 then
			table.insert(if mine then outside else older, string.format("%s (x %.1f..%.1f, z %.1f..%.1f)", d.Name, lo.X, hi.X, lo.Z, hi.Z))
		end
	end
end
table.insert(out, string.format("FestivalField: %d parts of this cycle (D4-marked or moved) checked against its own Bounds (x %.0f..%.0f, z %.0f..%.0f, y %.0f..%.0f); outside it: %d %s -> %s", nMine, bl.X, bh.X, bl.Z, bh.Z, bl.Y, bh.Y, #outside, table.concat(outside, " | "), if #outside == 0 then "PASS" else "FAIL"))
table.insert(out, string.format("   older FestivalField parts (Drop 3's own, not this cycle's) %d; outside the Bounds: %d %s (informational: the Connection marker straddles the field's north edge at the gate line by Drop 3's design)", nOlder, #older, table.concat(older, " | ")))
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
