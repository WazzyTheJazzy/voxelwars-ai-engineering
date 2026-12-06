-- v2-99b-verify-precise.luau  (world-builder, giant-pumpkin v2 drop 1)  -- precise (GetPartsInPart) overlap checks the bounding-box checks of v2-99 could not settle.
-- Temporarily moves the seed cart along its route and puts it back (PivotTo; the cart is mine and non-colliding); creates and destroys probe parts under Workspace.V2Probe_Temp.
--   a. every NPC's every part against every other non-rig part (counter, shelves, platform, stage, bunting, hay...), ground slabs excepted
--   b. the four counter crates, shrunk 0.06 on every side, against the stall (a touching face is not an overlap)
--   c. the cart's ten parts at every 2 studs of the route against all other geometry except the ground slabs, the route marks and the leaf sources
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local map = workspace.Map
local function short(inst)
	return (inst:GetFullName():gsub("Workspace.Map.", ""))
end
local function inRig(inst)
	local p = inst.Parent
	while p and p ~= map do
		if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then
			return true
		end
		p = p.Parent
	end
	return false
end
local GROUND = { Grass = true, PlazaFloor = true, WestPath = true, EastPath = true, Aisle = true, PlazaBorder = true }

-- a. NPCs
for _, rig in ipairs(map.Hub.People:GetChildren()) do
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { rig }
	local hits = {}
	for _, p in ipairs(rig:GetDescendants()) do
		if p:IsA("BasePart") then
			for _, other in ipairs(workspace:GetPartsInPart(p, op)) do
				if not GROUND[other.Name] and not inRig(other) then
					hits[short(other)] = true
				end
			end
		end
	end
	local l = {}
	for k in pairs(hits) do
		l[#l + 1] = k
	end
	table.sort(l)
	out[#out + 1] = "NPC " .. rig.Name .. " overlaps (precise): " .. (#l == 0 and "none" or table.concat(l, ", "))
end

-- b. crates against the stall
local probes = workspace:FindFirstChild("V2Probe_Temp") or Instance.new("Folder")
probes.Name = "V2Probe_Temp"
probes.Parent = workspace
for i = 1, 4 do
	local c = map.Hub.SeedStall.Crates["Crate" .. i]
	local probe = Instance.new("Part")
	probe.Anchored = true
	probe.CanCollide = false
	probe.Transparency = 1
	probe.Size = c.Size - Vector3.new(0.12, 0.12, 0.12)
	probe.CFrame = c.CFrame
	probe.Parent = probes
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probes, c }
	local hits = {}
	for _, other in ipairs(workspace:GetPartsInPart(probe, op)) do
		hits[#hits + 1] = short(other)
	end
	out[#out + 1] = "Crate" .. i .. " shrunk probe overlaps: " .. (#hits == 0 and "none (touching faces only)" or table.concat(hits, ", "))
	probe:Destroy()
end
probes:Destroy()

-- c. cart sweep
local cart = map.FairPaths.SeedCart
local route = {}
for _, p in ipairs(map.FairPaths.CartRoute:GetChildren()) do
	route[p:GetAttribute("RouteIndex")] = p.Position
end
local home = cart:GetPivot()
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { cart, map.FairPaths.CartRoute, map.FairPaths.LeafSourceWest, map.FairPaths.LeafSourceEast, map.Hub.LeafSource }
local sweep = {}
local poses = 0
for i = 2, #route do
	local a, b = route[i - 1], route[i]
	local dir = (b - a).Unit
	local len = (b - a).Magnitude
	local d = 0
	while d <= len do
		poses += 1
		local pos = a + dir * d
		cart:PivotTo(CFrame.lookAt(pos, pos + dir))
		for _, p in ipairs(cart:GetDescendants()) do
			if p:IsA("BasePart") then
				for _, other in ipairs(workspace:GetPartsInPart(p, op)) do
					if not GROUND[other.Name] then
						sweep[p.Name .. " x " .. short(other)] = true
					end
				end
			end
		end
		d += 2
	end
end
cart:PivotTo(home)
local sl = {}
for k in pairs(sweep) do
	sl[#sl + 1] = k
end
table.sort(sl)
out[#out + 1] = "cart parts swept at " .. poses .. " poses along the route (precise; ground slabs excepted): " .. (#sl == 0 and "no overlaps" or table.concat(sl, "; "))
out[#out + 1] = "cart restored to its start: pivot " .. tostring(cart:GetPivot().Position) .. " (route start " .. tostring(route[1]) .. ")"
return table.concat(out, "\n")
