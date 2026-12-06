assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-43-proof-reach-names-tags-costumes.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; needs _G.D4Install; switches the dressing and puts it back to pre-opening)
-- Test 4 deltas that need no pathfinding:
--  a reach   Season.ReachStuds = 16 from Bed<k>.TendAnchor: a standing player's root (feet + 3: R15 hip 2 + half the root) on the BedWalk and the FieldPath. Per bed: the nearest walk point,
--            the farthest walk point along the bed's frontage (x within bx +- 12 on the BedWalk's whole width) and how far along the BedWalk's centre line the anchor is within 12 (the prompt's
--            MaxActivationDistance) and within 16.
--  b names   the reserved names under Workspace.Map (ScalePlatform, ScaleDisplay, BoardFace, SeedStall, CustomerMark, ViewMark, PodiumMark, WeighCameraMark, CartRoute, CartStop) each still
--            once, none on a D4 piece.
--  c tags    the tag census, the new SeasonalDecor number and PrizeBed 6; no tag under ServerStorage.
--  d costumes  in the Halloween dressing, after the engine's deferred accessory work (1.5 s): each NPC wears its CostumeHat, the Handle's HatAttachment on the Head's, the weld in place, the
--            everyday hat (the Fairgoer4's scarf) parked, Hub still 199, ScarecrowCostume in the Scarecrow's place; then back to pre-opening with every everyday piece home and welded.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace.Map
local ff = map.FestivalField
local hub = map.Hub
local out = {}

-- ------------------------------------------------------------ a reach
local CENTRES = { { 116, -129 }, { 146, -129 }, { 176, -129 }, { 116, -165 }, { 146, -165 }, { 176, -165 } }
local ROOT = 3 -- the root's height above the floor
local walk, path = ff.BedWalk, ff.FieldPath
local function dist(a: Vector3, b: Vector3): number
	return (a - b).Magnitude
end
for k, c in CENTRES do
	local anchor = ff.PrizeBeds["Bed" .. k].TendAnchor
	local a = anchor.Position
	local nearest, farthest, nearestAt = math.huge, 0, ""
	local within12, within16 = 0, 0
	for x = walk.Position.X - walk.Size.X / 2, walk.Position.X + walk.Size.X / 2, 0.5 do
		for z = walk.Position.Z - walk.Size.Z / 2, walk.Position.Z + walk.Size.Z / 2, 1 do
			local p = Vector3.new(x, 1 + ROOT, z)
			local d = dist(p, a)
			if d < nearest then
				nearest, nearestAt = d, string.format("(%.1f, %.1f)", x, z)
			end
			if math.abs(x - c[1]) <= 12 then
				farthest = math.max(farthest, d)
			end
		end
		local dc = dist(Vector3.new(x, 1 + ROOT, walk.Position.Z), a) -- the centre line
		if dc <= 12 then
			within12 += 0.5
		end
		if dc <= 16 then
			within16 += 0.5
		end
	end
	local fp = math.huge
	for z = path.Position.Z - path.Size.Z / 2, path.Position.Z + path.Size.Z / 2, 1 do
		for x = path.Position.X - path.Size.X / 2, path.Position.X + path.Size.X / 2, 1 do
			fp = math.min(fp, dist(Vector3.new(x, 1 + ROOT, z), a))
		end
	end
	table.insert(out, string.format("a Bed%d anchor (%.0f, %.1f, %.0f): nearest BedWalk standing point %.2f at %s; farthest point of the walk across the bed's whole frontage (x %d..%d) %.2f (limit 16: %s); along the walk's centre line %.1f studs are within 12 and %.1f within 16; FieldPath nearest %.1f", k, a.X, a.Y, a.Z, nearest, nearestAt, c[1] - 12, c[1] + 12, farthest, if farthest <= 16 then "PASS" else "FAIL", within12, within16, fp))
end

-- ------------------------------------------------------------ b names
local RESERVED = { "ScalePlatform", "ScaleDisplay", "BoardFace", "SeedStall", "CustomerMark", "ViewMark", "PodiumMark", "WeighCameraMark", "CartRoute", "CartStop" }
local counts, onD4 = {}, {}
for _, d in map:GetDescendants() do
	if table.find(RESERVED, d.Name) then
		counts[d.Name] = (counts[d.Name] or 0) + 1
		if d:GetAttribute("D4") then
			table.insert(onD4, d:GetFullName())
		end
	end
end
local bad = {}
for _, n in RESERVED do
	if counts[n] ~= 1 then
		table.insert(bad, n .. "=" .. tostring(counts[n]))
	end
end
table.insert(out, string.format("b reserved names: each of the 10 appears %s under Map (baseline: once each); on a D4 piece: %d %s -> %s", if #bad == 0 then "exactly once" else "NOT once: " .. table.concat(bad, ", "), #onD4, table.concat(onD4, ", "), if #bad == 0 and #onD4 == 0 then "PASS" else "FAIL"))

-- ------------------------------------------------------------ c tags
local tags = {}
for _, d in map:GetDescendants() do
	for _, t in CS:GetTags(d) do
		tags[t] = (tags[t] or 0) + 1
	end
end
local keys = {}
for k, v in tags do
	table.insert(keys, k .. "=" .. v)
end
table.sort(keys)
local inStore = 0
for _, d in SS:GetDescendants() do
	if #CS:GetTags(d) > 0 then
		inStore += 1
	end
end
table.insert(out, "c tags under Map (pre-opening): " .. table.concat(keys, " ") .. "; tagged instances under ServerStorage: " .. inStore .. "; GetTagged PrizeBed: " .. #CS:GetTagged("PrizeBed") .. ", SeasonalDecor: " .. #CS:GetTagged("SeasonalDecor"))

-- ------------------------------------------------------------ d costumes
local NPCS = { { "Host", "BoaterHat" }, { "Keeper", "StrawHat" }, { "Fairgoer1", "KnitHat" }, { "Fairgoer2", "FlatCap" }, { "Fairgoer3", "Beret" }, { "Fairgoer4", "Scarf" } }
local function parts(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function worn(npc: Model, accName: string): string
	local acc = npc:FindFirstChild(accName)
	if not acc then
		return accName .. " MISSING"
	end
	local h = acc:FindFirstChild("Handle") :: BasePart
	local handleAtt = h:FindFirstChildWhichIsA("Attachment")
	local rc = h:FindFirstChildWhichIsA("RigidConstraint")
	local target = rc and rc.Attachment1
	local drift = if handleAtt and target then (handleAtt.WorldPosition - target.WorldPosition).Magnitude else -1
	return string.format("%s: %s, weld %s (Attachment1 %s), the Handle's %s sits on it within %.4f studs, handle %s", accName, acc.ClassName, if rc then "present, Enabled " .. tostring(rc.Enabled) else "ABSENT", if target then (target.Parent :: Instance).Name .. "." .. target.Name else "none", if handleAtt then handleAtt.Name else "none", drift, if h.Anchored then "ANCHORED" else "free")
end
table.insert(out, "d " .. D.dress("halloween"):split("\n")[1])
task.wait(1.5)
for _, n in NPCS do
	local npc = hub.People[n[1]]
	local parkedEveryday = false
	for _, c in SS.SeasonParked:GetChildren() do
		if c.Name == n[2] and c:GetAttribute("ParkedFrom") == "Map/Hub/People/" .. n[1] then
			parkedEveryday = true
		end
	end
	table.insert(out, string.format("   %s in Halloween: %s; everyday %s parked: %s; NPC parts %d", n[1], worn(npc, "CostumeHat"), n[2], tostring(parkedEveryday), parts(npc)))
end
local sc, scc = hub.Decor:FindFirstChild("Scarecrow"), hub.Decor:FindFirstChild("ScarecrowCostume")
table.insert(out, string.format("   Hub.Decor: Scarecrow %s, ScarecrowCostume %s at (%.2f, %.2f, %.2f) (the Scarecrow stood at (-58, -11)); Hub parts %d (must be 199); Map parts %d", if sc then "STILL THERE" else "parked", if scc then "shown" else "MISSING", if scc then scc.Position.X else 0, if scc then scc.Position.Y else 0, if scc then scc.Position.Z else 0, parts(hub), parts(map)))
table.insert(out, "d " .. D.dress("preopen"):split("\n")[1])
task.wait(1.5)
for _, n in NPCS do
	local npc = hub.People[n[1]]
	table.insert(out, string.format("   %s back at pre-opening: %s; CostumeHat on the NPC: %s", n[1], worn(npc, n[2]), tostring(npc:FindFirstChild("CostumeHat") ~= nil)))
end
table.insert(out, string.format("   pre-opening again: Hub parts %d, Map parts %d, Scarecrow %s", parts(hub), parts(map), tostring(hub.Decor:FindFirstChild("Scarecrow") ~= nil)))
return table.concat(out, "\n")
