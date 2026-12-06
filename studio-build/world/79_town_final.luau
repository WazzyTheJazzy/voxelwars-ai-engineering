-- 79_town_final.luau (VoxelWars slice 5, phase three). Read-only. Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in
-- front, after the 16 zone chunks 70_town_*. The whole of ServerStorage.MapTown against the TOWN positions: V2.verifyTown with every point
-- needing a floor and every waypoint pair counted; the six Building models against section 2 (parts, streaming mode, InteriorVolume box); no
-- open bot walk crossing a kerb, wall, pond, fountain rim, parapet, fence or balustrade; solids that overlap each other or the kept solids;
-- and the part count in play (MapTown + what HubDress keeps of the saved Workspace.Map + the 49 added waypoints). Changes nothing.
local V2 = V2 or _G.VW_V2
assert(V2, "79_town_final: load 50_v2_lib first")
V2.ROOT = "MapTown"
local out = {}
table.insert(out, V2.verifyTown(nil, { final = true }))
local root = game:GetService("ServerStorage").MapTown
-- 1. the six buildings
local want = {
	IndexLibrary = { Vector3.new(-82, 211.5, -55), Vector3.new(38, 20, 44) }, ClassesHall = { Vector3.new(-82, 211.5, 12), Vector3.new(38, 20, 58) },
	LockerBooth = { Vector3.new(-82, 211.5, 79), Vector3.new(38, 20, 44) }, ShopStall = { Vector3.new(82, 211.5, -55), Vector3.new(38, 20, 44) },
	UpgradesStall = { Vector3.new(82, 211.5, 12), Vector3.new(38, 20, 44) }, CrateStage = { Vector3.new(82, 211.5, 79), Vector3.new(38, 20, 44) },
}
local bl = {}
for zone, w in pairs(want) do
	local b = root[zone]:FindFirstChild("Building")
	local vol = b and b:FindFirstChild("InteriorVolume")
	local ok = b and b:IsA("Model") and b.ModelStreamingMode == Enum.ModelStreamingMode.Atomic and vol and (vol.Position - w[1]).Magnitude < 0.01 and (vol.Size - w[2]).Magnitude < 0.01
	local kids = {}
	for _, n in ipairs({ "Floor", "Walls", "Collision", "Ceiling", "Upper", "Interior" }) do
		kids[#kids + 1] = (b and b:FindFirstChild(n)) and "" or (" MISSING " .. n)
	end
	local parts = 0
	for _, d in ipairs(b and b:GetDescendants() or {}) do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	table.insert(bl, string.format("%s: %s parts %d%s", zone, ok and "ok" or "BAD", parts, table.concat(kids)))
end
table.sort(bl)
table.insert(out, "BUILDINGS\n" .. table.concat(bl, "\n"))
-- 2. open bot walks against barriers
local scene = V2.townScene(true)
local T = V2.TOWN
local bars = {}
for _, s in ipairs(scene) do
	if not s.tilt and (string.find(s.name, "Kerb") or string.find(s.name, "Parapet") or string.find(s.name, "FountainRim") or string.find(s.name, "Collision_") or string.find(s.name, "Fence_") or string.find(s.name, "Courtyard_Wall") or string.find(s.name, "Balustrade") or string.find(s.name, "Outcrop")) then
		table.insert(bars, s)
	end
end
local function crosses(a, b, s)
	local dx, dz = b.X - a.X, b.Y - a.Y
	local t0, t1 = 0, 1
	for _, pq in ipairs({ { -dx, a.X - s.lo.X }, { dx, s.hi.X - a.X }, { -dz, a.Y - s.lo.Z }, { dz, s.hi.Z - a.Y } }) do
		local p, q = pq[1], pq[2]
		if p == 0 then
			if q < 0 then
				return false
			end
		else
			local t = q / p
			if p < 0 then
				if t > t1 then
					return false
				end
				t0 = math.max(t0, t)
			else
				if t < t0 then
					return false
				end
				t1 = math.min(t1, t)
			end
		end
	end
	return true
end
local bad, open = {}, 0
for i = 1, #T.wp do
	for j = i + 1, #T.wp do
		if not V2.blocker(scene, T.wp[i], T.wp[j], 2, 201.5) then
			open += 1
			for _, s in ipairs(bars) do
				if crosses(T.wp[i], T.wp[j], s) then
					table.insert(bad, string.format("%02d-%02d through %s", i, j, s.name))
				end
			end
		end
	end
end
table.insert(out, string.format("OPEN WALKS %d, crossing a barrier: %d %s", open, #bad, table.concat(bad, "; ")))
-- 3. overlaps between solids (slabs and walls over slabs excluded)
local function slab(s)
	return s.hi.Y - s.lo.Y <= 1.11 and s.hi.X - s.lo.X >= 4 and s.hi.Z - s.lo.Z >= 4
end
local ov = {}
for i = 1, #scene do
	for j = i + 1, #scene do
		local a, b = scene[i], scene[j]
		if not a.tilt and not b.tilt and not slab(a) and not slab(b) then
			local px = math.min(a.hi.X, b.hi.X) - math.max(a.lo.X, b.lo.X)
			local py = math.min(a.hi.Y, b.hi.Y) - math.max(a.lo.Y, b.lo.Y)
			local pz = math.min(a.hi.Z, b.hi.Z) - math.max(a.lo.Z, b.lo.Z)
			if px > 0.05 and py > 0.05 and pz > 0.05 then
				table.insert(ov, a.name .. " x " .. b.name)
			end
		end
	end
end
table.insert(out, string.format("SOLID OVERLAPS %d: %s", #ov, table.concat(ov, "; ", 1, math.min(#ov, 25))))
-- 4. part count in play
local drops = {
	"SpawnPad.PadFloor", "Plaza.PlazaFloor", "Spine.SpineFloor", "Walkways.West", "Walkways.East", "Walkways.SouthWest", "Walkways.SouthEast",
	"LeaderboardRow.RowFloor", "ClassesHall.HallFloor", "IndexLibrary.LibraryFloor", "LockerBooth.LockerFloor", "ShopStall.ShopFloor",
	"UpgradesStall.UpgradesFloor", "CrateStage.CrateFloor", "TrainingYard.YardFloor", "ArenaPortal.PlinthL", "ArenaPortal.PlinthR",
}
local function count(inst)
	local n = inst:IsA("BasePart") and 1 or 0
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local keptTotal, mapTown = 0, 0
local dropped = {}
for _, d in ipairs(drops) do
	dropped[d] = true
end
for _, zone in ipairs(workspace.Map:GetChildren()) do
	local total, removed = count(zone), 0
	if zone.Name ~= "HubWaypoints" then
		for _, inst in ipairs(V2.plan(zone.Name).removals) do
			removed += count(inst)
		end
		for _, d in ipairs(drops) do
			local zn, child = string.match(d, "^(%w+)%.(%w+)$")
			local inst = zn == zone.Name and zone:FindFirstChild(child)
			if inst then
				removed += count(inst)
			end
		end
	end
	keptTotal += total - removed
end
for _, z in ipairs(root:GetChildren()) do
	mapTown += count(z)
end
table.insert(out, string.format("PARTS: MapTown %d + kept by HubDress %d (incl. 12 waypoints) + 49 added waypoints = %d in play", mapTown, keptTotal, mapTown + keptTotal + 49))
return table.concat(out, "\n\n")
