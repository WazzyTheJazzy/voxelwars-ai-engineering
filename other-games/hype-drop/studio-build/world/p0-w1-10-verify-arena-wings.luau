assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 10 (read-only): verifies Workspace.Map.Arena and Workspace.Map.Wings against the spec numbers
-- (every size and position within 0.01 stud, counts, tags, attributes, orientation) and runs the generic zone checks of the world-builder step 8
-- (unanchored, default names, thin solids, phantom slabs, buried tagged objects, camera point). Run through execute_luau (Edit). Changes nothing.
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local map = workspace:FindFirstChild("Map")
local arena = map and map:FindFirstChild("Arena")
local wings = map and map:FindFirstChild("Wings")
if not (arena and wings) then
	return "MISSING: Workspace.Map.Arena or .Wings"
end

local fails = {}
local checked = 0
local TOL = 0.01
local function near(a, b)
	return math.abs(a - b) <= TOL
end
local function v3(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
-- expect a BasePart at path (relative to the zone) with this size and centre
local function expect(zone, path, size, pos)
	checked += 1
	local inst = zone
	for _, name in ipairs(string.split(path, ".")) do
		inst = inst and inst:FindFirstChild(name)
	end
	if not (inst and inst:IsA("BasePart")) then
		fails[#fails + 1] = path .. ": missing"
		return
	end
	if size and not (near(inst.Size.X, size.X) and near(inst.Size.Y, size.Y) and near(inst.Size.Z, size.Z)) then
		fails[#fails + 1] = path .. ": size " .. v3(inst.Size) .. " expected " .. v3(size)
	end
	if pos and not (near(inst.Position.X, pos.X) and near(inst.Position.Y, pos.Y) and near(inst.Position.Z, pos.Z)) then
		fails[#fails + 1] = path .. ": pos " .. v3(inst.Position) .. " expected " .. v3(pos)
	end
	if not inst.Anchored then
		fails[#fails + 1] = path .. ": not anchored"
	end
	return inst
end

-- Arena singles
expect(arena, "Floor", Vector3.new(256, 2, 200), Vector3.new(0, -1, -20))
expect(arena, "StageDeck", Vector3.new(200, 4, 30), Vector3.new(0, 2, -33))
expect(arena, "SpawnLocation", Vector3.new(6, 1, 6), Vector3.new(0, 0.5, 0))
expect(arena, "HeadlineScreen", Vector3.new(192, 24, 1), Vector3.new(0, 22, -47.5))
expect(arena, "SkyRigBody", Vector3.new(192, 1, 2), Vector3.new(0, 38.5, -45))
expect(arena, "HeadlineFrame.Top", Vector3.new(194, 1, 1.2), Vector3.new(0, 34.5, -47.5))
expect(arena, "HeadlineFrame.Bottom", Vector3.new(194, 1, 1.2), Vector3.new(0, 9.5, -47.5))
expect(arena, "HeadlineFrame.Left", Vector3.new(1, 26, 1.2), Vector3.new(-96.5, 22, -47.5))
expect(arena, "HeadlineFrame.Right", Vector3.new(1, 26, 1.2), Vector3.new(96.5, 22, -47.5))
expect(arena, "WideShot", Vector3.new(1, 1, 1), Vector3.new(0, 30, 100))
-- Arena groups
for k = 1, 25 do
	local seg = expect(arena, "Barricade.Segment" .. k, Vector3.new(8, 3, 1), Vector3.new(-96 + 8 * (k - 1), 1.5, -16.5))
	if seg and seg.CFrame.LookVector.Z < 0.999 then
		fails[#fails + 1] = "Barricade.Segment" .. k .. ": front does not face +Z"
	end
end
for j = 0, 8 do
	expect(arena, "Trusses.Truss" .. j, Vector3.new(2, 32, 2), Vector3.new(-96 + 24 * j, 20, -45))
end
for i, x in ipairs({ -73.5, -24.5, 24.5, 73.5 }) do
	expect(arena, "TopBeam.TopBeam" .. i, Vector3.new(49, 2, 2), Vector3.new(x, 37, -45))
end
for n = 1, 16 do
	local x = -90 + 12 * (n - 1)
	local head = expect(arena, "SkyRig.Head" .. n, Vector3.new(1.5, 2, 1.5), Vector3.new(x, 35.75, -43.75))
	if head then
		local sky = head:FindFirstChild("Sky")
		local beam = head:FindFirstChild("SkyBeam" .. n)
		local target = arena.Floor:FindFirstChild("SkyTarget" .. n)
		if not (sky and sky:IsA("Attachment")) then
			fails[#fails + 1] = head.Name .. ": no Sky attachment"
		end
		if not (beam and beam:IsA("Beam") and beam.Enabled == false and beam.Attachment0 == sky and beam.Attachment1 == target) then
			fails[#fails + 1] = head.Name .. ": SkyBeam" .. n .. " missing, enabled or not wired to Sky / SkyTarget" .. n
		end
		if not (target and near(target.WorldPosition.X, x) and near(target.WorldPosition.Y, 0) and near(target.WorldPosition.Z, 20)) then
			fails[#fails + 1] = "SkyTarget" .. n .. ": missing or not at (" .. x .. ", 0, 20)"
		end
		if head.CFrame.LookVector.Z < 0.999 then
			fails[#fails + 1] = head.Name .. ": lens does not face +Z"
		end
	end
end
-- Wings
local towerSize = Vector3.new(6.637, 24, 6.736)
for _, spec in ipairs({ { "WingL", -108 }, { "WingR", 108 } }) do
	local tower = expect(wings, spec[1] .. ".Tower", towerSize, Vector3.new(spec[2], 12, -30))
	local lights = expect(wings, spec[1] .. ".WingLights", nil, nil)
	if tower and tower.CFrame.LookVector.Z < 0.999 then
		fails[#fails + 1] = spec[1] .. ": tower front does not face +Z"
	end
	if lights and not (lights.Material == Enum.Material.Neon and lights.ClassName == "Part" and lights:FindFirstChildOfClass("PointLight") and lights:FindFirstChildOfClass("PointLight").Range == 20) then
		fails[#fails + 1] = spec[1] .. ".WingLights: not a Neon Part with a Range 20 PointLight"
	end
end

-- spawn rules
local spawn = arena.SpawnLocation
local dot = spawn.CFrame.LookVector:Dot((arena.HeadlineScreen.Position - spawn.Position).Unit)
if not (spawn.Neutral and spawn.Duration == 0 and spawn.Enabled and spawn.CanCollide and dot > 0 and spawn.Orientation == Vector3.zero) then
	fails[#fails + 1] = "SpawnLocation: Neutral/Duration/Enabled/CanCollide/Orientation/dot rule failed (dot " .. dot .. ")"
end
-- the only solid parts: Floor, StageDeck, SpawnLocation
local solids = {}
for _, inst in ipairs(map:GetDescendants()) do
	if inst:IsA("BasePart") and inst.CanCollide then
		solids[#solids + 1] = inst:GetFullName()
	end
end
-- HeadlineScreen face and gui
local gui = arena.HeadlineScreen:FindFirstChild("HeadlineGui")
if not (gui and gui:IsA("SurfaceGui") and gui.Face == Enum.NormalId.Back and gui.LightInfluence == 0 and near(gui.Brightness, 1.2)) then
	fails[#fails + 1] = "HeadlineGui: missing or not Face Back / LightInfluence 0 / Brightness 1.2"
else
	for _, path in ipairs({ "CrowdBar", "CrowdBar.Fill", "CrowdLabel", "TrackLabel", "SongBar", "SongBar.Fill", "RivalPanel", "RivalPanel.RivalView", "RivalPanel.SquareAspect", "VisualiserBars", "BurstLayer", "BurstLayer.BurstStroke" }) do
		local inst = gui
		for _, name in ipairs(string.split(path, ".")) do
			inst = inst and inst:FindFirstChild(name)
		end
		if not inst then
			fails[#fails + 1] = "HeadlineGui." .. path .. ": missing"
		end
	end
	local barCount = 0
	for _, b in ipairs(gui.VisualiserBars:GetChildren()) do
		if b:IsA("Frame") then
			barCount += 1
		end
	end
	if barCount ~= 24 then
		fails[#fails + 1] = "HeadlineGui.VisualiserBars has " .. barCount .. " Frames, expected 24"
	end
end

-- generic zone checks (world-builder step 8)
local REQUIRED = { CameraPoint = { "BoothIndex" } }
local function zoneCheck(zone)
	local r = { parts = 0, lights = 0, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, cameraPoint = false, meshBad = {} }
	local zsolids = {}
	local defaultByClass = {}
	local function inside(point, solid)
		local rel, h = solid.CFrame:PointToObjectSpace(point), solid.Size / 2
		return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
	end
	for _, inst in ipairs(zone:GetDescendants()) do
		if inst.Name == inst.ClassName then
			defaultByClass[inst.ClassName] = (defaultByClass[inst.ClassName] or 0) + 1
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
				table.insert(zsolids, inst)
			elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(inst) == 0 and inst.Transparency < 1 then
				table.insert(r.phantomSlab, inst:GetFullName())
			end
			for tag, attrs in pairs(REQUIRED) do
				for _, a in ipairs(attrs) do
					if CS:HasTag(inst, tag) and inst:GetAttribute(a) == nil then
						table.insert(r.missingAttr, inst:GetFullName() .. " lacks " .. a)
					end
				end
			end
			if CS:HasTag(inst, "CameraPoint") then
				r.cameraPoint = true
			end
			if inst:IsA("MeshPart") then
				if not (inst.CollisionFidelity == Enum.CollisionFidelity.Box and inst.RenderFidelity == Enum.RenderFidelity.Automatic and inst.DoubleSided == false
					and inst.CanCollide == false and inst.CanQuery == false and inst.CanTouch == false and inst.CastShadow == false and inst.Anchored) then
					table.insert(r.meshBad, inst:GetFullName())
				end
			end
		elseif inst:IsA("Light") then
			r.lights += 1
		end
	end
	for _, inst in ipairs(zone:GetDescendants()) do
		if inst:IsA("BasePart") and not inst.CanCollide and #CS:GetTags(inst) > 0 then
			for _, solid in ipairs(zsolids) do
				if inside(inst.Position, solid) then
					table.insert(r.buried, inst:GetFullName() .. " inside " .. solid.Name)
				end
			end
		end
	end
	r.defaultNamedByClass = defaultByClass
	return r
end

local result = {
	checked = checked,
	specFails = fails,
	solidParts = solids,
	arena = zoneCheck(arena),
	wings = zoneCheck(wings),
	tags = { HeadlineScreen = #CS:GetTagged("HeadlineScreen"), CameraPoint = #CS:GetTagged("CameraPoint") },
	mapBaseParts = 0,
	spawnLocations = {},
}
for _, inst in ipairs(workspace:GetDescendants()) do
	if inst:IsA("BasePart") and inst:IsDescendantOf(map) then
		result.mapBaseParts += 1
	end
	if inst:IsA("SpawnLocation") then
		table.insert(result.spawnLocations, inst:GetFullName() .. " Enabled=" .. tostring(inst.Enabled))
	end
end
return HttpService:JSONEncode(result)
