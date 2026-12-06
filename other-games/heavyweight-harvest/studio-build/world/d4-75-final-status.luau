assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-75-final-status.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit; READ ONLY; needs _G.D4Install)
-- The state this run leaves behind: the step 8 zone check of the agent file on FestivalField (the only zone this run touched) with the tags table's rows for the zone (PrizeBed: BedIndex, OwnerUserId;
-- CameraPoint: ZoneName, FieldOfView, LookAt), then the dressing status, part counts, tags under ServerStorage, spawns, Workspace's children, the base Lighting values (not touched by this run), and a scan
-- of the whole place for the temporary objects that the proofs and the captures create (probes, capture demos, CoreGui clones, D4Temp).
-- Not here: "sealed openings". A point test against a union's bounding box calls the FieldArch's doorway sealed, so the openings are proved by actual shape in d4-66 and d4-72 (GetPartsInPart).
local D = _G.D4Install
assert(D, "run d4-90-install first")
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")
local map = workspace.Map
local zone = map.FestivalField
local REQUIRED = { PrizeBed = { "BedIndex", "OwnerUserId" }, CameraPoint = { "ZoneName", "FieldOfView", "LookAt" } }
local out = {}

-- 1 the zone check
local r = { parts = 0, lights = 0, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, tagged = {}, cameraPoint = false }
local solids = {}
local function inside(point: Vector3, solid: BasePart): boolean
	local rel, h = solid.CFrame:PointToObjectSpace(point), solid.Size / 2
	return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
end
for _, inst in zone:GetDescendants() do
	if inst.Name == inst.ClassName then
		table.insert(r.defaultNames, inst:GetFullName())
	end
	if inst:IsA("BasePart") then
		r.parts += 1
		if not inst.Anchored then
			table.insert(r.unanchored, inst:GetFullName())
		end
		local s = { inst.Size.X, inst.Size.Y, inst.Size.Z }
		table.sort(s)
		if inst.CanCollide then
			if s[1] < 1 then
				table.insert(r.thinSolid, inst:GetFullName())
			end
			table.insert(solids, inst)
		elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(inst) == 0 and inst.Transparency < 1 then
			table.insert(r.phantomSlab, inst:GetFullName())
		end
		if CS:HasTag(inst, "CameraPoint") then
			r.cameraPoint = true
		end
	elseif inst:IsA("Light") then
		r.lights += 1
	end
end
for tag, attrs in REQUIRED do
	local n = 0
	for _, inst in CS:GetTagged(tag) do
		if inst:IsDescendantOf(zone) then
			n += 1
			for _, a in attrs do
				if inst:GetAttribute(a) == nil then
					table.insert(r.missingAttr, inst:GetFullName() .. " lacks " .. a)
				end
			end
		end
	end
	r.tagged[tag] = n
end
for _, inst in zone:GetDescendants() do
	if inst:IsA("BasePart") and not inst.CanCollide and #CS:GetTags(inst) > 0 then
		for _, solid in solids do
			if inside(inst.Position, solid) then
				table.insert(r.buried, inst:GetFullName() .. " inside " .. solid.Name)
			end
		end
	end
end
table.insert(out, "1 zone check, FestivalField: " .. HttpService:JSONEncode(r))

-- 2 status
local function n(root: Instance): number
	local c = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			c += 1
		end
	end
	return c
end
local pk = SS:FindFirstChild("SeasonParked")
local parkedPieces, parkedParts = 0, 0
if pk then
	for _, c in pk:GetChildren() do
		parkedPieces += 1
		parkedParts += n(c)
	end
end
local tagsInStorage = 0
for _, d in SS:GetDescendants() do
	if #CS:GetTags(d) > 0 then
		tagsInStorage += 1
	end
end
local okStatus, status = pcall(function()
	return D.run("status")
end)
table.insert(out, string.format("2 Layout %s; Map %d parts, Hub %d, FestivalField %d; SeasonParked %d pieces / %d parts; tags under ServerStorage %d; PrizeBed %d, SeasonalDecor %d, CameraPoint %d; status: %s", tostring(map:GetAttribute("Layout")), n(map), n(map.Hub), n(zone), parkedPieces, parkedParts, tagsInStorage, #CS:GetTagged("PrizeBed"), #CS:GetTagged("SeasonalDecor"), #CS:GetTagged("CameraPoint"), (if okStatus then tostring(status) else "status error: " .. tostring(status)):sub(1, 700)))

-- 3 spawns, Workspace, Lighting
local spawns = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then
		table.insert(spawns, string.format("%s (enabled %s, neutral %s, anchored %s, cc %s) at (%.1f, %.2f, %.1f)", d:GetFullName(), tostring(d.Enabled), tostring(d.Neutral), tostring(d.Anchored), tostring(d.CanCollide), d.Position.X, d.Position.Y, d.Position.Z))
	end
end
local wsKids = {}
for _, c in workspace:GetChildren() do
	table.insert(wsKids, c.Name .. ":" .. c.ClassName)
end
table.sort(wsKids)
local L = game:GetService("Lighting")
local function c255(c: Color3): string
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
table.insert(out, string.format("3 SpawnLocations: %s; Workspace children: %s; Lighting (not touched by this run): ClockTime %.1f, Brightness %.1f, Ambient %s, OutdoorAmbient %s", table.concat(spawns, " | "), table.concat(wsKids, ", "), L.ClockTime, L.Brightness, c255(L.Ambient), c255(L.OutdoorAmbient)))

-- 4 temporary objects anywhere in the place
local temps = {}
for _, d in game:GetDescendants() do
	local name = d.Name
	if string.find(name, "^D4Temp") or string.find(name, "^D4Capture") or string.find(name, "^D4StringProbe") or string.find(name, "^D4CollisionProbe") or string.find(name, "^ZZ_D4") then
		table.insert(temps, d:GetFullName())
	end
end
table.insert(out, string.format("4 temporary objects (D4Temp, D4Capture*, D4StringProbe, D4CollisionProbe, ZZ_D4*) anywhere in the place: %d %s", #temps, table.concat(temps, ", ")))
return table.concat(out, "\n")
