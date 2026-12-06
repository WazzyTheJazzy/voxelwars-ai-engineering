-- 07-verify.luau  (world-builder, cycle 1)  -- read-mostly: only a temporary probe Part (destroyed in the same chunk)
-- Per zone: part count, lights, unanchored, default names, thin solids, phantom slabs, missing attributes, interactive objects inside solids, CameraPoint.
-- Openings and interactive objects are tested against COLLISION geometry (OverlapParams.RespectCanCollide with a probe Part), because a bounding-box
-- test is meaningless for PreciseConvexDecomposition unions. Routes: spawn -> each patch gate -> ArrivalPoint, floor ray + character-sized probe,
-- plus a PathfindingService attempt.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local PFS = game:GetService("PathfindingService")
local map = workspace:FindFirstChild("Map")
assert(map, "Map missing")

local CAM = { "ZoneName", "FieldOfView", "LookAt" }
local ZONES = {
	Ground = { budget = 1, required = { CameraPoint = CAM } },
	FairPaths = { budget = 2, required = { CameraPoint = CAM } },
	Hub = { budget = 97, required = { CameraPoint = CAM, SeasonalDecor = {} } },
	Patches = { budget = 240, required = { CameraPoint = CAM, SeasonalDecor = {}, Patch = { "PatchIndex", "OwnerUserId" }, PatchSlot = { "PatchIndex", "SlotIndex" } } },
	Perimeter = { budget = 60, required = { CameraPoint = CAM, SeasonalDecor = {} } },
}
local EXEMPT_NAMES = { ["Workspace.Map.Hub.SpawnLocation"] = "name mandated by the architecture" }

local probe = Instance.new("Part")
probe.Name = "VerifyProbe_Temp"
probe.Anchored = true
probe.CanCollide = true
probe.Transparency = 1
probe.Parent = workspace
local function solidsAt(cf, size)
	probe.Size = size
	probe.CFrame = cf
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probe }
	op.RespectCanCollide = true
	local names = {}
	for _, p in ipairs(workspace:GetPartsInPart(probe, op)) do
		if p.Name ~= "Grass" then
			local full = p:GetFullName():gsub("^Workspace%.Map%.", "")
			table.insert(names, full)
		end
	end
	return names
end
local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Exclude
floorParams.FilterDescendantsInstances = { probe }
floorParams.RespectCanCollide = true

local report = {}
local totalParts, totalLights = 0, 0
for zname, cfg in pairs(ZONES) do
	local zone = map:FindFirstChild(zname)
	if not zone then
		report[#report + 1] = zname .. ": MISSING"
		continue
	end
	local r = { parts = 0, lights = 0, unanchored = {}, defaultNames = {}, exemptNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, cameraPoint = false }
	for _, inst in ipairs(zone:GetDescendants()) do
		if inst.Name == inst.ClassName then
			if EXEMPT_NAMES[inst:GetFullName()] then
				table.insert(r.exemptNames, inst:GetFullName() .. " (" .. EXEMPT_NAMES[inst:GetFullName()] .. ")")
			else
				table.insert(r.defaultNames, inst:GetFullName())
			end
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
	for tag, attrs in pairs(cfg.required) do
		for _, inst in ipairs(CS:GetTagged(tag)) do
			if inst:IsDescendantOf(zone) then
				for _, a in ipairs(attrs) do
					if inst:GetAttribute(a) == nil then
						table.insert(r.missingAttr, inst:GetFullName() .. " lacks " .. a)
					end
				end
			end
		end
	end
	-- interactive objects must not sit inside collidable geometry
	for _, inst in ipairs(zone:GetDescendants()) do
		if inst:IsA("BasePart") and (inst.Name == "PromptAnchor" or inst.Name == "ArrivalPoint" or inst.Name == "CameraPoint") then
			local hits = solidsAt(inst.CFrame, inst.Size - Vector3.new(0.1, 0.1, 0.1))
			if #hits > 0 then
				table.insert(r.buried, inst:GetFullName() .. " overlaps " .. table.concat(hits, ","))
			end
		end
	end
	totalParts += r.parts
	totalLights += r.lights
	local function n(t)
		return #t
	end
	report[#report + 1] = string.format("%s: parts=%d/%d lights=%d cameraPoint=%s unanchored=%d defaultNames=%d thinSolid=%d phantomSlab=%d missingAttr=%d buried=%d",
		zname, r.parts, cfg.budget, r.lights, tostring(r.cameraPoint), n(r.unanchored), n(r.defaultNames), n(r.thinSolid), n(r.phantomSlab), n(r.missingAttr), n(r.buried))
	for _, key in ipairs({ "unanchored", "defaultNames", "exemptNames", "thinSolid", "phantomSlab", "missingAttr", "buried" }) do
		for _, line in ipairs(r[key]) do
			report[#report + 1] = "   " .. key .. ": " .. line
		end
	end
end
table.sort(report)

-- ===== openings and routes =====
local route = {}
local CZ = { -40, 0, 40, -40, 0, 40 }
for idx = 1, 6 do
	local s = (idx <= 3) and -1 or 1
	local cz = CZ[idx]
	-- gate opening (8 wide, clear under the sign): probe 2 x 5 x 6 at the gate
	local hits = solidsAt(CFrame.new(s * 36.5, 4, cz), Vector3.new(2, 5, 6))
	route[#route + 1] = string.format("Patch%d gate opening probe: %s", idx, (#hits == 0) and "clear" or ("BLOCKED by " .. table.concat(hits, ",")))
	-- walking route spawn -> gate -> ArrivalPoint
	local pts = {}
	if s == -1 then
		pts = { { 0, 0 }, { -27, 0 }, { -30.5, 0 }, { -30.5, cz }, { -44, cz } }
	else
		pts = { { 0, 0 }, { 15, 0 }, { 15, -9 }, { 27, -9 }, { 30.5, -9 }, { 30.5, cz }, { 44, cz } }
	end
	local fails = 0
	local first
	for i = 1, #pts - 1 do
		local a, b = Vector2.new(pts[i][1], pts[i][2]), Vector2.new(pts[i + 1][1], pts[i + 1][2])
		local len = (b - a).Magnitude
		local steps = math.max(1, math.ceil(len / 1.5))
		for k = 0, steps do
			local p = a:Lerp(b, k / steps)
			local hit = workspace:Raycast(Vector3.new(p.X, 8.5, p.Y), Vector3.new(0, -12, 0), floorParams) -- from under the gate lintel (y 9..10)
			local ok = hit and hit.Position.Y >= 0.99 and hit.Position.Y <= 2.01 and hit.Instance.Name ~= "Grass"
			local body = hit and solidsAt(CFrame.new(p.X, hit.Position.Y + 0.2 + 2.4, p.Y), Vector3.new(2, 4.8, 2)) or { "no floor" }
			if not ok or #body > 0 then
				fails += 1
				first = first or string.format("(%.1f,%.1f) floor=%s body=%s", p.X, p.Y, hit and hit.Instance:GetFullName() .. "@" .. string.format("%.2f", hit.Position.Y) or "none", table.concat(body, ","))
			end
		end
	end
	route[#route + 1] = string.format("Patch%d route spawn->gate->aisle: %s", idx, fails == 0 and "walkable" or ("FAILS " .. fails .. " first " .. tostring(first)))
end
probe:Destroy()

-- PathfindingService attempt (agent 2 x 5, jump 7.2)
for idx = 1, 6 do
	local s = (idx <= 3) and -1 or 1
	local cz = CZ[idx]
	local ok, res = pcall(function()
		local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
		path:ComputeAsync(Vector3.new(0, 4.5, 4), Vector3.new(s * 46, 2.5, cz))
		return { path.Status.Name, #path:GetWaypoints() }
	end)
	route[#route + 1] = string.format("Patch%d PathfindingService spawn->aisle: %s", idx, ok and (res[1] .. " waypoints=" .. tostring(res[2])) or ("error: " .. tostring(res)))
end

-- ===== globals =====
local glob = {}
local allParts, mapParts = 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") then
		allParts += 1
		if d:IsDescendantOf(map) then
			mapParts += 1
		end
	end
end
glob[#glob + 1] = string.format("BaseParts: Workspace=%d Workspace.Map=%d (zones sum=%d)", allParts, mapParts, totalParts)
local spawns = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		table.insert(spawns, d:GetFullName() .. " enabled=" .. tostring(d.Enabled) .. " neutral=" .. tostring(d.Neutral))
	end
end
glob[#glob + 1] = "SpawnLocations: " .. #spawns .. " -> " .. table.concat(spawns, "; ")
local sp = map.Hub.SpawnLocation
local plat = map.Hub.WeighStage.ScalePlatform
glob[#glob + 1] = string.format("spawn dot(look, toScalePlatform) = %.3f; spawn top y=%.2f", sp.CFrame.LookVector:Dot((plat.Position - sp.Position).Unit), sp.Position.Y + sp.Size.Y / 2)
for _, tag in ipairs({ "Patch", "PatchSlot", "SeasonalDecor", "CameraPoint" }) do
	glob[#glob + 1] = tag .. " = " .. #CS:GetTagged(tag)
end
local byZone = {}
for _, i in ipairs(CS:GetTagged("SeasonalDecor")) do
	for zname in pairs(ZONES) do
		if i:IsDescendantOf(map[zname]) then
			byZone[zname] = (byZone[zname] or 0) + 1
		end
	end
end
glob[#glob + 1] = string.format("SeasonalDecor by zone: Hub=%s Patches=%s Perimeter=%s", tostring(byZone.Hub), tostring(byZone.Patches), tostring(byZone.Perimeter))
local L = game:GetService("Lighting")
glob[#glob + 1] = string.format("Lighting ClockTime=%.1f Brightness=%.1f StreamingEnabled=%s", L.ClockTime, L.Brightness, tostring(workspace.StreamingEnabled))
glob[#glob + 1] = "scratch folders left: " .. tostring(workspace:FindFirstChild("UnionScratch_Temp") ~= nil) .. "/" .. tostring(workspace:FindFirstChild("TemplateBuild_Temp") ~= nil) .. "/" .. tostring(workspace:FindFirstChild("PerimeterProto_Temp") ~= nil) .. "/" .. tostring(workspace:FindFirstChild("Probe_Temp") ~= nil) .. "/" .. tostring(workspace:FindFirstChild("VerifyProbe_Temp") ~= nil)
return table.concat(report, "\n") .. "\n--- openings and routes ---\n" .. table.concat(route, "\n") .. "\n--- globals ---\n" .. table.concat(glob, "\n")
