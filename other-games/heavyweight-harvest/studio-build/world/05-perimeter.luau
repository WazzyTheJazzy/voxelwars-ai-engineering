-- 05-perimeter.luau  (world-builder, cycle 1)  -- idempotent (skips if AutumnTree_01 exists)
-- Workspace.Map.Perimeter: ring centre-lines at |x| = 100 and |z| = 70 (bands |x| 96..104, |z| 66..74).
--   24 AutumnTree Models (Trunk union + Canopy union, 7x12x7, canopies orange #d9822b / red #c8473a / gold #e2b53a with a lighter sunlit top, 2 shapes)
--   6 PumpkinPile unions (4x2x4) | all tagged SeasonalDecor (30) | Perimeter CameraPoint. Decor: CanCollide false. Standing on the grass (y 0).
-- Prototypes are built once at (0, 60, 420) (off the map) in Workspace.PerimeterProto_Temp, cloned into place, then destroyed.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local out = {}

local W, D = "#8a5a35", "#6e4527"
local STEM = "#7a6232"
local CANOPY = { orange = { "#d9822b", "#e59a4d" }, red = { "#c8473a", "#d96256" }, gold = { "#e2b53a", "#ecc85c" } }
local CANOPY_ORDER = { "orange", "red", "gold" }

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local perimeter = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Perimeter")
assert(perimeter, "run 02 first")
if perimeter:FindFirstChild("AutumnTree_01") then
	return "Perimeter already built (AutumnTree_01 exists)"
end

local proto = workspace:FindFirstChild("PerimeterProto_Temp") or Instance.new("Folder")
proto.Name = "PerimeterProto_Temp"
proto.Parent = workspace
local ORIGIN = Vector3.new(0, 60, 420)

local function add(list, ...)
	table.insert(list, { ... })
end

local fallbacks = {}
local function unionAt(parent, name, boxes, origin)
	local parts = {}
	for i, b in ipairs(boxes) do
		local p = Instance.new("Part")
		p.Name = "B" .. i
		p.Size = Vector3.new(b[4] - b[1], b[5] - b[2], b[6] - b[3])
		p.CFrame = CFrame.new((b[1] + b[4]) / 2 + origin.X, (b[2] + b[5]) / 2 + origin.Y, (b[3] + b[6]) / 2 + origin.Z)
		p.Color = hex(b[7])
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = proto
		parts[i] = p
	end
	local first = table.remove(parts, 1)
	local ok, result = pcall(function()
		return first:UnionAsync(parts, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	if not (ok and result) then
		table.insert(fallbacks, name .. ": " .. tostring(result))
		error("union failed for prototype " .. name .. ": " .. tostring(result))
	end
	result.Name = name
	result.UsePartColor = false
	result.Anchored = true
	result.CanCollide = false
	result.CanTouch = false
	result.Material = Enum.Material.SmoothPlastic
	first:Destroy()
	for _, p in ipairs(parts) do
		p:Destroy()
	end
	result.Parent = proto
	return result
end

-- ===== prototypes =====
local trunkBoxes = {}
add(trunkBoxes, -1.5, 0, -1.5, 1.5, 1, 1.5, D) -- root flare
add(trunkBoxes, -1, 1, -1, 1, 5.5, 1, W) -- trunk
add(trunkBoxes, -2, 3.5, -0.5, -1, 4.5, 0.5, W) -- branch stubs
add(trunkBoxes, 1, 4, -0.5, 2, 5, 0.5, W)
local protoTrunk = unionAt(proto, "ProtoTrunk", trunkBoxes, ORIGIN)

local function canopyBoxes(shape, base, light)
	local b = {}
	if shape == "A" then
		add(b, -2.5, 5, -2.5, 2.5, 6, 2.5, base)
		add(b, -3.5, 6, -2.5, 3.5, 8, 2.5, base)
		add(b, -2.5, 6, -3.5, 2.5, 8, 3.5, base)
		add(b, -3.5, 8, -2.5, 3.5, 10, 2.5, base)
		add(b, -2.5, 8, -3.5, 2.5, 10, 3.5, base)
		add(b, -2.5, 10, -2.5, 2.5, 11, 2.5, light)
		add(b, -1.5, 11, -1.5, 1.5, 12, 1.5, light)
	else
		add(b, -1.5, 5, -1.5, 1.5, 6, 1.5, base)
		add(b, -3.5, 6, -1.5, 3.5, 7, 1.5, base)
		add(b, -1.5, 6, -3.5, 1.5, 7, 3.5, base)
		add(b, -2.5, 6, -2.5, 2.5, 7, 2.5, base)
		add(b, -3.5, 7, -2.5, 3.5, 9, 2.5, base)
		add(b, -2.5, 7, -3.5, 2.5, 9, 3.5, base)
		add(b, -3.5, 9, -1.5, 3.5, 10, 1.5, base)
		add(b, -1.5, 9, -3.5, 1.5, 10, 3.5, base)
		add(b, -2.5, 9, -2.5, 2.5, 10, 2.5, base)
		add(b, -2.5, 10, -2.5, 2.5, 11, 2.5, light)
		add(b, -1.5, 11, -1.5, 1.5, 12, 1.5, light)
	end
	return b
end

local protoCanopy = {}
for _, shape in ipairs({ "A", "B" }) do
	for _, name in ipairs(CANOPY_ORDER) do
		local pair = CANOPY[name]
		protoCanopy[shape .. "_" .. name] = unionAt(proto, "ProtoCanopy_" .. shape .. "_" .. name, canopyBoxes(shape, pair[1], pair[2]), ORIGIN)
	end
end

local pile = {}
local P1, P2, P3 = "#f0841c", "#e0661a", "#efe6d2"
add(pile, -2, 0, -2, 0, 0.75, 0, P1) -- bottom layer: four pumpkins
add(pile, 0, 0, -2, 2, 0.75, 0, P2)
add(pile, -2, 0, 0, 0, 0.75, 2, P2)
add(pile, 0, 0, 0, 2, 0.75, 2, P1)
add(pile, -1, 0.75, -1, 1, 1.5, 1, P3) -- top pumpkin
add(pile, -0.25, 1.5, -0.25, 0.25, 2, 0.25, STEM)
add(pile, -1.75, 0.75, -1.75, -1.25, 1.25, -1.25, STEM)
add(pile, 1.25, 0.75, -1.75, 1.75, 1.25, -1.25, STEM)
add(pile, -1.75, 0.75, 1.25, -1.25, 1.25, 1.75, STEM)
add(pile, 1.25, 0.75, 1.25, 1.75, 1.25, 1.75, STEM)
local protoPile = unionAt(proto, "ProtoPile", pile, ORIGIN)

-- ===== placement =====
local spots = {}
for _, x in ipairs({ -100, -67, -33, 0, 33, 67, 100 }) do
	table.insert(spots, { x, -70 })
end
for _, z in ipairs({ -47, -23, 0, 23, 47 }) do
	table.insert(spots, { 100, z })
end
for _, x in ipairs({ 100, 67, 33, 0, -33, -67, -100 }) do
	table.insert(spots, { x, 70 })
end
for _, z in ipairs({ 47, 23, 0, -23, -47 }) do
	table.insert(spots, { -100, z })
end
assert(#spots == 24, "tree spots")

for i, spot in ipairs(spots) do
	local x, z = spot[1], spot[2]
	local delta = Vector3.new(x, 0, z) - ORIGIN
	local shape = (i % 2 == 0) and "B" or "A"
	local colour = CANOPY_ORDER[(((i - 1) * 2) % 3) + 1]
	local model = Instance.new("Model")
	model.Name = string.format("AutumnTree_%02d", i)
	local trunk = protoTrunk:Clone()
	trunk.Name = "Trunk"
	trunk.CFrame = protoTrunk.CFrame + delta
	trunk.Parent = model
	local src = protoCanopy[shape .. "_" .. colour]
	local canopy = src:Clone()
	canopy.Name = "Canopy"
	canopy.CFrame = src.CFrame + delta
	canopy.Parent = model
	model.WorldPivot = CFrame.new(x, 0, z)
	model.Parent = perimeter
	CS:AddTag(model, "SeasonalDecor")
end

local pileSpots = { { -50, -70 }, { 50, -70 }, { -50, 70 }, { 50, 70 }, { -100, -35 }, { 100, 35 } }
for i, spot in ipairs(pileSpots) do
	local p = protoPile:Clone()
	p.Name = string.format("PumpkinPile_%02d", i)
	p.CFrame = protoPile.CFrame + (Vector3.new(spot[1], 0, spot[2]) - ORIGIN)
	p.Parent = perimeter
	CS:AddTag(p, "SeasonalDecor")
end

-- ===== Perimeter CameraPoint =====
if not perimeter:FindFirstChild("CameraPoint") then
	local lookAt = Vector3.new(98, 6, -58)
	local cp = Instance.new("Part")
	cp.Name = "CameraPoint"
	cp.Size = Vector3.new(1, 1, 1)
	cp.CFrame = CFrame.lookAt(Vector3.new(38, 26, 26), lookAt)
	cp.Anchored = true
	cp.CanCollide = false
	cp.CanQuery = false
	cp.CanTouch = false
	cp.CastShadow = false
	cp.Transparency = 1
	cp.Parent = perimeter
	CS:AddTag(cp, "CameraPoint")
	cp:SetAttribute("ZoneName", "Perimeter")
	cp:SetAttribute("FieldOfView", 70)
	cp:SetAttribute("LookAt", lookAt)
end

proto:Destroy()

-- ===== report =====
local n, tagged = 0, 0
for _, d in ipairs(perimeter:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
	end
end
for _, i in ipairs(CS:GetTagged("SeasonalDecor")) do
	if i:IsDescendantOf(perimeter) then
		tagged += 1
	end
end
out[#out + 1] = "union fallbacks: " .. (#fallbacks == 0 and "none" or table.concat(fallbacks, "; "))
out[#out + 1] = "Perimeter BaseParts: " .. n .. " SeasonalDecor tagged: " .. tagged
local t = perimeter.AutumnTree_01
out[#out + 1] = string.format("AutumnTree_01 trunk size=%s pos=%s canopy size=%s pos=%s", tostring(t.Trunk.Size), tostring(t.Trunk.Position), tostring(t.Canopy.Size), tostring(t.Canopy.Position))
local pl = perimeter.PumpkinPile_01
out[#out + 1] = string.format("PumpkinPile_01 size=%s pos=%s", tostring(pl.Size), tostring(pl.Position))
out[#out + 1] = "proto left: " .. tostring(workspace:FindFirstChild("PerimeterProto_Temp") ~= nil)
return table.concat(out, "\n")
