assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-40-verify-structure.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit, READ ONLY; adapted from d3-40)
-- The agent file's step-8 zone check over the whole of Workspace.Map in one pass, in the applied Layout "Drop4" (any dressing state): parts per top-level folder against the caps
-- (Hub 200, FestivalField 75, the others as B8), unanchored parts, default-named instances, solid parts thinner than 1 stud, untagged thin slabs left non-collidable, tagged objects
-- inside solid geometry, the tag census (and no tag under ServerStorage), required attributes, CameraPoints, SpawnLocations, scripts under Map, plus the Drop 4 pieces:
-- the six PrizeBed models with Soil / TendAnchor + TendPrompt / BedSign / BedFence, both race boards, Entrance, Border, the swapped pieces (ShowWhen, never a tag).
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace.Map
local CAPS = { Hub = 200, Patches = 270, FairPaths = 35, Ground = 1, Countryside = 330, MarketLane = 8, MorePatches = 16, FestivalField = 75, GlasshouseGarden = 12 }
local REQUIRED = { CameraPoint = { "ZoneName", "FieldOfView", "LookAt" }, Patch = { "PatchIndex" }, PatchSlot = { "PatchIndex", "SlotIndex" }, FreePatchDecor = { "PatchIndex" }, GrowerPumpkin = { "GrowerIndex" }, PrizeBed = { "BedIndex", "OwnerUserId" } }
local r = { zones = {}, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, scripts = {}, spawns = {}, tags = {}, tagsInStorage = {}, swappedWithTag = {} }
local solids = {}
local function inside(point: Vector3, solid: BasePart): boolean
	local rel, h = solid.CFrame:PointToObjectSpace(point), solid.Size / 2
	return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
end
local function count(zone: Instance): number
	local n = if zone:IsA("BasePart") then 1 else 0
	for _, inst in zone:GetDescendants() do
		if inst:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local total = 0
for _, zone in map:GetChildren() do
	local n = count(zone)
	total += n
	r.zones[zone.Name] = { parts = n, cap = CAPS[zone.Name] }
end
local people = map.Hub.People -- the six NPC rigs: limbs are welded and unanchored by design; Humanoid children carry class names; a hat's weld and OriginalSize are the engine's
for _, inst in map:GetDescendants() do
	local isRig = inst:IsDescendantOf(people)
	if inst.Name == inst.ClassName and not inst:IsA("Attachment") and not inst:IsA("Folder") and not isRig and not inst:IsA("SpawnLocation") and not inst:IsA("Texture") and not inst:IsA("Decal") then
		table.insert(r.defaultNames, inst:GetFullName())
	end
	if inst:IsA("LuaSourceContainer") then
		table.insert(r.scripts, inst:GetFullName())
	end
	if inst:IsA("SpawnLocation") then
		table.insert(r.spawns, inst:GetFullName() .. (if inst.Enabled then " (enabled)" else " (disabled)"))
	end
	local tags = CS:GetTags(inst)
	if #tags > 0 and inst:GetAttribute("ShowWhen") then
		table.insert(r.swappedWithTag, inst:GetFullName())
	end
	for _, tag in tags do
		r.tags[tag] = (r.tags[tag] or 0) + 1
		for _, a in REQUIRED[tag] or {} do
			if inst:GetAttribute(a) == nil then
				table.insert(r.missingAttr, inst:GetFullName() .. " lacks " .. a)
			end
		end
	end
	if inst:IsA("BasePart") then
		if not inst.Anchored and not isRig then
			table.insert(r.unanchored, inst:GetFullName())
		end
		local s = { inst.Size.X, inst.Size.Y, inst.Size.Z }
		table.sort(s)
		if inst.CanCollide then
			if s[1] < 1 and not inst:IsA("SpawnLocation") then
				table.insert(r.thinSolid, inst:GetFullName() .. " " .. tostring(inst.Size))
			end
			table.insert(solids, inst)
		elseif s[1] <= 2 and s[2] >= 4 and #tags == 0 and inst.Transparency < 1 then
			table.insert(r.phantomSlab, inst:GetFullName() .. " " .. tostring(inst.Size))
		end
	end
end
for _, inst in map:GetDescendants() do
	if inst:IsA("BasePart") and not inst.CanCollide and #CS:GetTags(inst) > 0 and not CS:HasTag(inst, "SeasonalDecor") then
		for _, solid in solids do
			if inside(inst.Position, solid) then
				table.insert(r.buried, inst:GetFullName() .. " inside " .. solid:GetFullName())
			end
		end
	end
end
for _, inst in SS:GetDescendants() do
	if #CS:GetTags(inst) > 0 then
		table.insert(r.tagsInStorage, inst:GetFullName())
	end
end
local out = { "Layout " .. tostring(map:GetAttribute("Layout")) .. "; FestivalField Status " .. tostring(map.FestivalField:GetAttribute("Status")) }
for name, z in r.zones do
	table.insert(out, string.format("zone %-16s parts %4d cap %s%s", name, z.parts, tostring(z.cap), if z.cap and z.parts > z.cap then "  OVER" else ""))
end
table.insert(out, "TOTAL " .. total)
local keys = {}
for k, v in r.tags do
	table.insert(keys, k .. "=" .. v)
end
table.sort(keys)
table.insert(out, "tags: " .. table.concat(keys, " "))
for _, k in { "unanchored", "defaultNames", "thinSolid", "phantomSlab", "missingAttr", "buried", "scripts", "tagsInStorage", "swappedWithTag" } do
	table.insert(out, string.format("%s: %d %s", k, #r[k], table.concat(r[k], " | "):sub(1, 500)))
end
table.insert(out, "spawns: " .. table.concat(r.spawns, ", "))

-- the Drop 4 pieces
local ff = map.FestivalField
local names = {}
for _, c in ff:GetChildren() do
	table.insert(names, c.Name)
end
table.sort(names)
table.insert(out, "FestivalField children: " .. table.concat(names, ", "))
local bedProblems = {}
for k = 1, 6 do
	local bed = ff.PrizeBeds:FindFirstChild("Bed" .. k)
	if not bed then
		table.insert(bedProblems, "Bed" .. k .. " missing")
	else
		for _, n in { "Soil", "TendAnchor", "BedSign", "BedFence" } do
			if not bed:FindFirstChild(n) then
				table.insert(bedProblems, "Bed" .. k .. "." .. n .. " missing")
			end
		end
		local anchor = bed:FindFirstChild("TendAnchor")
		local pr = anchor and anchor:FindFirstChild("TendPrompt")
		if not (pr and pr:IsA("ProximityPrompt") and pr.Style == Enum.ProximityPromptStyle.Custom and pr.KeyboardKeyCode == Enum.KeyCode.E and pr.MaxActivationDistance == 12 and pr.Enabled == false) then
			table.insert(bedProblems, "Bed" .. k .. " TendPrompt wrong")
		end
		if bed:GetAttribute("BedIndex") ~= k or bed:GetAttribute("OwnerUserId") ~= 0 or not CS:HasTag(bed, "PrizeBed") then
			table.insert(bedProblems, "Bed" .. k .. " BedIndex/OwnerUserId/tag wrong")
		end
	end
end
table.insert(out, "beds: " .. (if #bedProblems == 0 then "6 beds, each Soil + TendAnchor/TendPrompt + BedSign + BedFence, BedIndex 1-6, OwnerUserId 0, tag PrizeBed" else table.concat(bedProblems, "; ")))
for _, n in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local b = ff:FindFirstChild(n)
	table.insert(out, n .. ": " .. (if b and b:FindFirstChild("RaceFace") and b:FindFirstChild("Posts") then "RaceFace + Posts" else "INCOMPLETE"))
end
local ent, bor = ff:FindFirstChild("Entrance"), ff:FindFirstChild("Border")
local function kids(f: Instance?): string
	local t = {}
	for _, c in (f :: Instance):GetChildren() do
		table.insert(t, c.Name)
	end
	table.sort(t)
	return table.concat(t, ", ")
end
table.insert(out, "Entrance: " .. kids(ent) .. " | Border: " .. kids(bor) .. " | Decor: " .. kids(ff:FindFirstChild("Decor")) .. " | Halloween: " .. kids(ff:FindFirstChild("Halloween")))
return table.concat(out, "\n")
