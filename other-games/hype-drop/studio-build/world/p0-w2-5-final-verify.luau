assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 5: READ-ONLY map-wide verification after the Booths build (no writes).
-- Tag counts, walkthrough step 18 (Booth4), BasePart total against the budget, leftovers, and that run 1's zones and the templates are as they were.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local out = {}
local function add(s)
	out[#out + 1] = s
end
local function describe(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
local function near(a, b)
	return (a - b).Magnitude <= 0.01
end

-- tag counts (tags table A:1043-1047 + rev 3 A1 #29)
local WANT = { Booth = 8, CrowdFan = 144, AgentMarker = 8, CameraPoint = 9, CrowdField = 32, HeadlineScreen = 1 }
local order = { "Booth", "CrowdFan", "AgentMarker", "CameraPoint", "CrowdField", "HeadlineScreen" }
local tagLines, tagOk = {}, true
for _, tag in ipairs(order) do
	local n = #CollectionService:GetTagged(tag)
	tagLines[#tagLines + 1] = string.format("%s=%d(want %d)", tag, n, WANT[tag])
	if n ~= WANT[tag] then
		tagOk = false
	end
end
add("TAGS " .. (tagOk and "OK" or "MISMATCH") .. ": " .. table.concat(tagLines, " "))
-- where the 9 CameraPoints live, and the tagged Parts' classes
local cp = {}
for _, inst in ipairs(CollectionService:GetTagged("CameraPoint")) do
	cp[#cp + 1] = inst.Parent.Name .. "." .. inst.Name .. "(BoothIndex " .. tostring(inst:GetAttribute("BoothIndex")) .. ")"
end
table.sort(cp)
add("CameraPoints: " .. table.concat(cp, ", "))
local classBad = {}
for tag, cls in pairs({ Booth = "Model", CrowdFan = "Part", AgentMarker = "Part", CameraPoint = "Part", CrowdField = "Part" }) do
	for _, inst in ipairs(CollectionService:GetTagged(tag)) do
		if inst.ClassName ~= cls then
			classBad[#classBad + 1] = inst:GetFullName() .. " is " .. inst.ClassName .. " (tag " .. tag .. ")"
		end
	end
end
add("Tagged class check: " .. (#classBad == 0 and "OK" or table.concat(classBad, "; ")))

-- walkthrough step 18, Phase 0 only, Booth4 (cx -12)
local b4 = workspace.Map.Booths.Booth4
local root = b4.AnchorRoot
local s18 = {
	{ "Anchor_speakers", Vector3.new(-12, 4, -21.25) },
	{ "Anchor_mirrorball", Vector3.new(-12, 25, -45) },
	{ "Anchor_fireworks", Vector3.new(-12, 15.5, -38.2) },
	{ "Anchor_jumbotrons", Vector3.new(-12, 12, -38.2) },
}
local s18ok = true
for _, row in ipairs(s18) do
	local a = root:FindFirstChild(row[1])
	local good = a ~= nil and near(a.WorldPosition, row[2])
	s18ok = s18ok and good
	add(string.format("STEP18 %s %s want %s -> %s", row[1], a and describe(a.WorldPosition) or "MISSING", describe(row[2]), good and "ok" or "FAIL"))
end
local pivot = b4.DJDeck:GetPivot().Position
local dl = b4.DJDeck.DeckLights.Position
local pOk, dOk = near(pivot, Vector3.new(-12, 4, -24.5)), near(dl, Vector3.new(-12, 7.4, -22.75))
s18ok = s18ok and pOk and dOk
add(string.format("STEP18 DJDeck pivot %s want (-12, 4, -24.5) -> %s | DeckLights %s want (-12, 7.4, -22.75) -> %s", describe(pivot), pOk and "ok" or "FAIL", describe(dl), dOk and "ok" or "FAIL"))
add("STEP18 overall: " .. (s18ok and "PASS" or "FAIL"))

-- BaseParts under Workspace.Map, per zone, against the budget
local counts, total = {}, 0
for _, zone in ipairs(workspace.Map:GetChildren()) do
	local n = 0
	for _, d in ipairs(zone:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	counts[#counts + 1] = zone.Name .. " " .. n
	total += n
end
add(string.format("PARTS under Workspace.Map: %d / 900 (%s)", total, table.concat(counts, ", ")))
local mapDirect = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and not d:IsDescendantOf(workspace.Map) and not d:IsA("Terrain") then
		mapDirect += 1
	end
end
add("BaseParts in Workspace outside Map (Terrain excluded): " .. mapDirect)

-- map-wide hygiene
local unanchored, defaultNames, solids, scripts, texts, lightsOn, lightsTotal = {}, {}, {}, 0, 0, 0, 0
local seenSA = 0
for _, d in ipairs(workspace.Map:GetDescendants()) do
	if d:IsA("BasePart") then
		if not d.Anchored then
			unanchored[#unanchored + 1] = d:GetFullName()
		end
		if d.CanCollide then
			solids[#solids + 1] = d:GetFullName()
		end
	end
	if d.Name == d.ClassName then
		if d:IsA("SurfaceAppearance") then
			seenSA += 1
		else
			defaultNames[#defaultNames + 1] = d:GetFullName() .. " (" .. d.ClassName .. ")"
		end
	end
	if d:IsA("LuaSourceContainer") then
		scripts += 1
	end
	if d:IsA("TextBox") then
		texts += 1
	end
	if d:IsA("Light") then
		lightsTotal += 1
		if d.Enabled then
			lightsOn += 1
		end
	end
end
add(string.format("Unanchored: %d | default-named (SurfaceAppearance excluded, %d kept the importer's name): %d %s | CanCollide=true parts: %d [%s] | scripts under Map: %d | TextBox under Map: %d | Lights under Map: %d (%d enabled)",
	#unanchored, seenSA, #defaultNames, table.concat(defaultNames, ";"), #solids, table.concat(solids, ", "), scripts, texts, lightsTotal, lightsOn))

-- run 1's zones as they were: Arena 64, Wings 4; spawn
local function count(inst)
	local n = 0
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
add(string.format("Arena %d parts (run 1: 64), Wings %d (run 1: 4)", count(workspace.Map.Arena), count(workspace.Map.Wings)))
local spawns, enabled = {}, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		spawns[#spawns + 1] = d:GetFullName() .. (d.Enabled and " (enabled)" or " (disabled)")
		if d.Enabled then
			enabled += 1
		end
	end
end
add("SpawnLocations: " .. table.concat(spawns, ", "))

-- leftovers and placement of temp objects
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do
	kids[#kids + 1] = c.ClassName .. " " .. c.Name
end
add("Workspace children: " .. table.concat(kids, ", "))
add("Workspace.P0_CamCheck present: " .. tostring(workspace:FindFirstChild("P0_CamCheck") ~= nil))
local boothKids = {}
for _, c in ipairs(workspace.Map.Booths:GetChildren()) do
	boothKids[#boothKids + 1] = c.Name
end
add("Map.Booths children: " .. table.concat(boothKids, ","))

-- templates untouched
local tpl = ServerStorage.Templates
local deckT = tpl.Booth.DJDeck
local garageT = tpl.Venues.garage
local tOk = #deckT:GetChildren() == 3 and deckT:FindFirstChild("DeckLights") == nil and #garageT:GetChildren() == 3 and near(deckT.JogL.Position, Vector3.new(-2.28, 3.75, 0)) and near(deckT:GetPivot().Position, Vector3.new(0, 0, 0)) and near(garageT:GetPivot().Position, Vector3.new(0, 0, 0))
add(string.format("Templates untouched (DJDeck 3 children and pivot at the origin, garage 3 children and pivot at the origin, Venues %d, Gear %d, Arena %d): %s", #tpl.Venues:GetChildren(), #tpl.Gear:GetChildren(), #tpl.Arena:GetChildren(), tOk and "yes" or "NO"))
return table.concat(out, "\n")
