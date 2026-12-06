-- v2-29-verify-structure.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY
-- Whole-map structure check after the Drop 2 build: part counts per zone against the Part Budget, the flags of every new part (inert except the steps), no lights, no GUIs, no scripts under Map, default-named
-- instances, unanchored parts (the six NPC rigs hang their limbs from an anchored root by design), tag counts and attributes, GrowerIndex, SpawnLocations, and precise overlaps of the new parts with solids.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local map = workspace.Map
local out = {}
local function add(s) out[#out + 1] = s end

-- ===== counts =====
local BUDGET = { Ground = 2, FairPaths = 22, Hub = 170, Patches = 235, Perimeter = 55 }
local total = 0
for _, z in ipairs({ "Ground", "FairPaths", "Hub", "Patches", "Perimeter" }) do
	local n = 0
	for _, d in ipairs(map[z]:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
	total += n
	add(string.format("zone %-9s %3d parts (budget row %d)%s", z, n, BUDGET[z], n == BUDGET[z] and "" or "  <-- differs"))
end
local whole = 0
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") and not d:IsA("Terrain") then whole += 1 end end
add(string.format("BaseParts under Map %d; in the whole Workspace %d (Terrain not counted)", total, whole))

-- ===== new parts: flags =====
local function flags(p) return string.format("A%s C%s Q%s T%s", p.Anchored and 1 or 0, p.CanCollide and 1 or 0, p.CanQuery and 1 or 0, p.CanTouch and 1 or 0) end
local bad = {}
local newParts = 0
local function checkInert(p)
	newParts += 1
	if not (p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch) then bad[#bad + 1] = p:GetFullName() .. " " .. flags(p) end
end
local podium = map.Hub.Podium
for _, p in ipairs(podium:GetChildren()) do
	if p:IsA("BasePart") then
		if p.Name:match("^Step%d$") then
			newParts += 1
			if not (p.Anchored and p.CanCollide) then bad[#bad + 1] = p:GetFullName() .. " " .. flags(p) .. " (a step must be solid)" end
		else
			checkInert(p)
		end
	end
end
for _, d in ipairs(map.Hub.GrowerTrolleys:GetDescendants()) do if d:IsA("BasePart") then checkInert(d) end end
for i = 1, 6 do
	for _, d in ipairs(map.Patches["Patch" .. i].Gate.RibbonRail:GetDescendants()) do if d:IsA("BasePart") then checkInert(d) end end
end
add(string.format("new parts checked: %d (Podium 16, GrowerTrolleys 6, RibbonRail 12); flag violations: %d", newParts, #bad))
for _, b in ipairs(bad) do add("  VIOLATION " .. b) end

-- ===== no lights, no gui, no scripts, no default names, anchoring =====
local lights, guis, scripts, defaults, unanch = {}, {}, {}, {}, {}
local function inRig(d) local m = d:FindFirstAncestorOfClass("Model") return m and m:FindFirstChildOfClass("Humanoid") ~= nil end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("LuaSourceContainer") then scripts[#scripts + 1] = d:GetFullName() end
end
for _, root in ipairs({ map.Hub.Podium, map.Hub.GrowerTrolleys }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("Light") then lights[#lights + 1] = d:GetFullName() end
		if d:IsA("LayerCollector") or d:IsA("GuiBase2d") then guis[#guis + 1] = d:GetFullName() end
	end
	if root:IsA("Model") and root.Name == root.ClassName then defaults[#defaults + 1] = root:GetFullName() end
end
for i = 1, 6 do
	for _, d in ipairs(map.Patches["Patch" .. i].Gate.RibbonRail:GetDescendants()) do
		if d:IsA("Light") then lights[#lights + 1] = d:GetFullName() end
		if d:IsA("LayerCollector") or d:IsA("GuiBase2d") then guis[#guis + 1] = d:GetFullName() end
	end
end
for _, root in ipairs({ map.Hub.Podium, map.Hub.GrowerTrolleys }) do
	for _, d in ipairs(root:GetDescendants()) do if d.Name == d.ClassName then defaults[#defaults + 1] = d:GetFullName() end end
end
for i = 1, 6 do
	for _, d in ipairs(map.Patches["Patch" .. i].Gate.RibbonRail:GetDescendants()) do if d.Name == d.ClassName then defaults[#defaults + 1] = d:GetFullName() end end
	local rr = map.Patches["Patch" .. i].Gate.RibbonRail
	if rr.Name == rr.ClassName then defaults[#defaults + 1] = rr:GetFullName() end
end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") and not d.Anchored and not inRig(d) then unanch[#unanch + 1] = d:GetFullName() end
end
add(string.format("lights in the new pieces (PointLight and friends): %d | gui objects in the new pieces: %d | scripts under Map: %d | default-named new instances: %d | unanchored parts outside the six NPC rigs: %d", #lights, #guis, #scripts, #defaults, #unanch))
for _, l in ipairs(lights) do add("  light " .. l) end
for _, l in ipairs(guis) do add("  gui " .. l) end
for _, l in ipairs(scripts) do add("  script " .. l) end
for _, l in ipairs(defaults) do add("  default name " .. l) end
for _, l in ipairs(unanch) do add("  unanchored " .. l) end
local rigLimbs, rigAnch = 0, 0
for _, rig in ipairs(map.Hub.People:GetChildren()) do
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then
			rigLimbs += 1
			if d.Anchored then rigAnch += 1 end
		end
	end
end
add(string.format("NPC rig parts %d (anchored %d: the six roots), unchanged from Drop 1 (104)", rigLimbs, rigAnch))

-- ===== tags and attributes =====
local REQUIRED = {
	FairNpc = { "Role", "Home" }, GrowerPumpkin = { "GrowerIndex" }, Patch = { "PatchIndex", "OwnerUserId" }, PatchSlot = { "PatchIndex", "SlotIndex" },
	CameraPoint = { "ZoneName", "FieldOfView", "LookAt" }, FreePatchDecor = { "PatchIndex" },
}
local EXPECT = { FairNpc = 6, GrowerPumpkin = 3, Patch = 6, PatchSlot = 30, SeasonalDecor = 75, CameraPoint = 5, FreePatchDecor = 6 }
for tag, n in pairs(EXPECT) do
	local tagged = CS:GetTagged(tag)
	local missing = {}
	for _, inst in ipairs(tagged) do
		for _, a in ipairs(REQUIRED[tag] or {}) do
			if inst:GetAttribute(a) == nil then missing[#missing + 1] = inst:GetFullName() .. " lacks " .. a end
		end
	end
	add(string.format("tag %-14s %3d (table: %d)%s%s", tag, #tagged, n, #tagged == n and "" or "  <-- differs", #missing > 0 and (" MISSING: " .. table.concat(missing, "; ")) or ""))
end
local gi = {}
for _, rig in ipairs(map.Hub.People:GetChildren()) do
	local g = rig:GetAttribute("GrowerIndex")
	if g ~= nil then gi[#gi + 1] = string.format("%s=%s (%s, Role %s)", rig.Name, tostring(g), typeof(g), tostring(rig:GetAttribute("Role"))) end
end
add("FairNpc GrowerIndex: " .. table.concat(gi, ", "))
local gp = {}
for _, m in ipairs(CS:GetTagged("GrowerPumpkin")) do gp[#gp + 1] = string.format("%s=%s (%s)", m.Name, tostring(m:GetAttribute("GrowerIndex")), typeof(m:GetAttribute("GrowerIndex"))) end
table.sort(gp)
add("GrowerPumpkin GrowerIndex: " .. table.concat(gp, ", "))

-- ===== spawn =====
local spawns, enabled = 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		spawns += 1
		if d.Enabled then enabled += 1 end
	end
end
add(string.format("SpawnLocations %d (enabled %d) at %s", spawns, enabled, tostring(map.Hub.SpawnLocation.Position)))

-- ===== precise overlaps of the new parts with collidable solids (ground slabs and the floor excepted) =====
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { map.Ground }
local function solidsTouching(inst)
	local names = {}
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			for _, other in ipairs(workspace:GetPartsInPart(d, op)) do
				if other.CanCollide and other.Name ~= "PlazaFloor" and not other:IsDescendantOf(inst) and not (other:IsDescendantOf(map.Hub.Podium) and inst == map.Hub.Podium) then
					names[other:GetFullName():gsub("^Workspace%.Map%.", "")] = true
				end
			end
		end
	end
	local l = {}
	for k in pairs(names) do l[#l + 1] = k end
	table.sort(l)
	return l
end
for _, t in ipairs(map.Hub.GrowerTrolleys:GetChildren()) do
	local l = solidsTouching(t)
	add(string.format("%s touches solids: %s", t.Name, #l == 0 and "none" or table.concat(l, ", ")))
end
for _, mk in ipairs({ podium.PodiumMark, podium.ViewMark }) do
	local l = {}
	for _, other in ipairs(workspace:GetPartsInPart(mk, op)) do
		if other.CanCollide and other.Name ~= "PlazaFloor" and other.Name ~= "SpawnLocation" then l[#l + 1] = other:GetFullName() end
	end
	add(string.format("%s overlaps solids (floor excepted): %s", mk.Name, #l == 0 and "none" or table.concat(l, ", ")))
end
-- the podium's steps against the deck, the board and the other solids (they should touch only the floor, and Step3 touches the deck's side face at x 10)
for _, n in ipairs({ "Step1", "Step2", "Step3" }) do
	local l = {}
	for _, other in ipairs(workspace:GetPartsInPart(podium[n], op)) do
		if other.CanCollide and other.Name ~= "PlazaFloor" and other ~= podium[n] then l[#l + 1] = other:GetFullName():gsub("^Workspace%.Map%.", "") end
	end
	add(string.format("%s overlaps solids (floor excepted): %s", n, #l == 0 and "none" or table.concat(l, ", ")))
end
return table.concat(out, "\n")
