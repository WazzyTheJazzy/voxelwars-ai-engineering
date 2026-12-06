assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-48-proof-overlap-gate-line.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; READ ONLY apart from the dressing it switches; needs _G.D4Install)
-- The overlap scan that found (2026-10-15) that the Drop 3 FarmGate.Posts, a Box union 12 x 5.5 x 0.5 for two posts at x 84..85 and 95..96, filled the whole gate line even with the gate open
-- (every ray across the opening hit it at z -58.25). Now a standing check, in the open + Halloween dressing so every piece is at home:
--  1 every collidable piece of this cycle (D4-marked, or an old Edge piece it moved) against every other collidable BasePart, by actual shape (GetPartsInPart): who interpenetrates whom,
--    with the by-design pairs named (the soil under its own fence, the two walks, the lantern posts on the walk edge...) so anything else stands out
--  2 every Box-fidelity collidable UnionOperation under Map whose name says it frames an opening (Post, GatePosts, Arch): a Box fills its whole bounding box, so two posts fused into
--    one Box union are a wall; each is listed (the ones this cycle touches must be Precise)
--  3 the gate line: five rays across the 10-stud opening at x 86..94 (z -56 to -61) against every collidable part of the field, with the gate open (GateOpen) and with it closed (Gate)
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local ff = map.FestivalField
local out = { D.dress("halloween"):split("\n")[1] }
local function mine(d: Instance): boolean
	local cur: Instance? = d
	while cur and cur ~= map do
		if cur:GetAttribute("D4") or cur:GetAttribute("D4From") then
			return true
		end
		cur = cur.Parent
	end
	return false
end
local function short(p: Instance): string
	return (p:GetFullName():gsub("^Workspace%.Map%.", ""))
end
-- 1 overlaps
local op = OverlapParams.new()
local pairsSeen, listed, checked = {}, {}, 0
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and d.CanCollide and mine(d) then
		checked += 1
		for _, o in workspace:GetPartsInPart(d, op) do
			if o ~= d and o.CanCollide and o:IsDescendantOf(map) then
				local a, b = short(d), short(o)
				local key = if a < b then a .. " | " .. b else b .. " | " .. a
				if not pairsSeen[key] then
					pairsSeen[key] = true
					table.insert(listed, key)
				end
			end
		end
	end
end
table.sort(listed)
table.insert(out, string.format("1 overlaps: %d collidable pieces of this cycle checked by shape; %d interpenetrating pairs: %s", checked, #listed, table.concat(listed, " ;; ")))
-- 2 Box unions that frame an opening (named Posts, GatePosts or Arch: two posts, or posts and a lintel, fused into one union). Every plain fence run is a Box slab on purpose and is not listed.
local frames = {}
for _, d in map:GetDescendants() do
	if d:IsA("UnionOperation") and d.CanCollide and d.CollisionFidelity == Enum.CollisionFidelity.Box and (string.find(d.Name, "Post") or string.find(d.Name, "Arch")) then
		table.insert(frames, string.format("%s (%.1f x %.1f x %.1f)%s", short(d), d.Size.X, d.Size.Y, d.Size.Z, if mine(d) then " [this cycle]" else ""))
	end
end
table.sort(frames)
table.insert(out, string.format("2 Box unions named like an opening's frame (Post / Arch): %d: %s", #frames, table.concat(frames, " ;; ")))
-- 3 the gate line
local function across(label: string)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {}
	local hits = {}
	for _, x in { 86, 88, 90, 92, 94 } do
		local r = workspace:Raycast(Vector3.new(x, 2, -56), Vector3.new(0, 0, -5), rp)
		if r and r.Instance:IsDescendantOf(ff) then
			table.insert(hits, string.format("x %d hits %s at z %.2f", x, r.Instance.Name, r.Position.Z))
		end
	end
	table.insert(out, string.format("3 gate line, %s: %d of 5 rays across the opening hit a field piece%s", label, #hits, if #hits > 0 then " (" .. table.concat(hits, "; ") .. ")" else ""))
end
D.dress("open")
across("open (GateOpen standing inside)")
D.dress("preopen")
across("pre-opening (the closed Gate)")
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
