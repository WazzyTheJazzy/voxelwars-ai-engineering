assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-40-verify-structure.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- The agent file's step-8 zone check over the whole of Workspace.Map in one pass: parts per top-level folder against B8's caps, unanchored parts,
-- default-named instances, solid parts thinner than 1 stud, untagged thin slabs left non-collidable, tagged objects inside solid geometry,
-- the tag census (every tag in use, and no tag under ServerStorage), CameraPoint attributes, SpawnLocations, D3 pieces, scripts under Map.
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local map = workspace.Map
local CAPS = { Hub = 200, Patches = 270, FairPaths = 35, Ground = 1, Countryside = 330, Perimeter = 0, MarketLane = 8, MorePatches = 16, FestivalField = 12, GlasshouseGarden = 12 } -- Hub 185 -> 200: Game Master decision 55 (world micro-pass D, W1)
local REQUIRED = { CameraPoint = { "ZoneName", "FieldOfView", "LookAt" }, Patch = { "PatchIndex" }, PatchSlot = { "PatchIndex", "SlotIndex" }, FreePatchDecor = { "PatchIndex" }, GrowerPumpkin = { "GrowerIndex" } }
local r = { zones = {}, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, scripts = {}, spawns = {}, tags = {}, tagsInStorage = {}, d3 = {} }
local solids = {}
local function inside(point: Vector3, solid: BasePart): boolean
	local rel, h = solid.CFrame:PointToObjectSpace(point), solid.Size / 2
	return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
end
for _, zone in map:GetChildren() do
	local n = 0
	for _, inst in zone:GetDescendants() do
		if inst:IsA("BasePart") then
			n += 1
		end
	end
	if zone:IsA("BasePart") then
		n += 1
	end
	r.zones[zone.Name] = { parts = n, cap = CAPS[zone.Name] }
end
local people = map.Hub.People -- the six NPC rigs (Drop 2): their limbs are welded and unanchored by design and their Humanoid children carry class names
for _, inst in map:GetDescendants() do
	local isRig = inst:IsDescendantOf(people)
	-- the Drop 2 SpawnLocation keeps the class name the architecture and the scripts know it by; rig internals are skipped
	if inst.Name == inst.ClassName and not inst:IsA("Attachment") and not inst:IsA("Folder") and not isRig and not inst:IsA("SpawnLocation") and not inst:IsA("Texture") and not inst:IsA("Decal") then
		table.insert(r.defaultNames, inst:GetFullName())
	end
	if inst:IsA("LuaSourceContainer") then
		table.insert(r.scripts, inst:GetFullName())
	end
	if inst:IsA("SpawnLocation") then
		table.insert(r.spawns, inst:GetFullName() .. (if inst.Enabled then " (enabled)" else " (disabled)"))
	end
	if inst:GetAttribute("D3") then
		table.insert(r.d3, (inst:GetFullName():gsub("^Workspace%.Map%.", "")))
	end
	for _, tag in CS:GetTags(inst) do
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
		elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(inst) == 0 and inst.Transparency < 1 then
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
for _, inst in game:GetService("ServerStorage"):GetDescendants() do
	if #CS:GetTags(inst) > 0 then
		table.insert(r.tagsInStorage, inst:GetFullName())
	end
end
local out = { "Layout " .. tostring(map:GetAttribute("Layout")) }
local total = 0
for name, z in r.zones do
	total += z.parts
	table.insert(out, string.format("zone %-16s parts %4d cap %s%s", name, z.parts, tostring(z.cap), if z.cap and z.parts > z.cap then "  OVER" else ""))
end
table.insert(out, "TOTAL " .. total)
local keys = {}
for k, v in r.tags do
	table.insert(keys, k .. "=" .. v)
end
table.sort(keys)
table.insert(out, "tags: " .. table.concat(keys, " "))
for _, k in { "unanchored", "defaultNames", "thinSolid", "phantomSlab", "missingAttr", "buried", "scripts", "tagsInStorage" } do
	table.insert(out, string.format("%s: %d %s", k, #r[k], table.concat(r[k], " | "):sub(1, 400)))
end
table.insert(out, "spawns: " .. table.concat(r.spawns, ", "))
table.insert(out, "D3 top pieces (" .. #r.d3 .. "): " .. table.concat(r.d3, ", "):sub(1, 900))
return table.concat(out, "\n")
