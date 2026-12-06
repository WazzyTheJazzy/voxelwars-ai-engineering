-- 03c-hub-decor.luau  (world-builder, cycle 1)
-- Workspace.Map.Hub.Decor (Folder), every item tagged SeasonalDecor, each one UnionOperation (boxes on the 0.5-stud grid, SmoothPlastic):
--   LanternPost_01..06 (Model: Post union + Lamp Neon Part + PointLight Range 12 Brightness 1) at (+-26,1,+-26) and (+-26,1,0)
--   HayBaleStack_01..04 at (+-22,1,+-22) | Scarecrow at (-20,1,0) facing +X | CornStalks_01..02 at (+-11,1,-20)
--   BuntingLine_West/East at x = -10 / +10, z -14..10, y 10..12 (rope + 10 pennants + two end posts)
-- Plus the Hub CameraPoint, and the stock spawn decal hidden.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local out = {}

local W, D, C, R, H, B = "#8a5a35", "#6e4527", "#f3e3c3", "#c8473a", "#e2c25a", "#c9a13b"
local HAYD, GREEN, EAR, HUSK, SOIL = "#b8933a", "#6f8f3a", "#d9b84a", "#8fae52", "#6b4a2e"

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
assert(hub and hub:FindFirstChild("WeighStage"), "run 03a/03b first")

local scratch = workspace:FindFirstChild("UnionScratch_Temp") or Instance.new("Folder")
scratch.Name = "UnionScratch_Temp"
scratch.Parent = workspace

local function add(list, ...)
	table.insert(list, { ... })
end

-- boxes are local {x0,y0,z0,x1,y1,z1,"#hex"}; origin is added; swap transposes x/z first (a 90-degree look for symmetric props)
local function makeBox(b, i, origin, swap)
	local x0, y0, z0, x1, y1, z1 = b[1], b[2], b[3], b[4], b[5], b[6]
	if swap then
		x0, z0, x1, z1 = z0, x0, z1, x1
	end
	x0, x1 = x0 + origin.X, x1 + origin.X
	y0, y1 = y0 + origin.Y, y1 + origin.Y
	z0, z1 = z0 + origin.Z, z1 + origin.Z
	local p = Instance.new("Part")
	p.Name = "B" .. i
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Color = hex(b[7])
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = scratch
	return p
end

local fallbacks = {}
local function unionAt(parent, name, boxes, origin, o)
	o = o or {}
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local parts = {}
	for i, b in ipairs(boxes) do
		parts[i] = makeBox(b, i, origin, o.swap)
	end
	local first = table.remove(parts, 1)
	local ok, result = pcall(function()
		return first:UnionAsync(parts, o.fidelity or Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	local made
	if ok and result then
		made = result
		made.Name = name
		made.UsePartColor = false
		made.Anchored = true
		made.CanCollide = o.collide == true
		made.CanTouch = o.collide == true
		made.Material = Enum.Material.SmoothPlastic
		first:Destroy()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	else
		warn("union FAILED for " .. name .. ": " .. tostring(result))
		table.insert(fallbacks, name .. " (" .. (#parts + 1) .. " parts)")
		made = Instance.new("Model")
		made.Name = name
		table.insert(parts, 1, first)
		for _, p in ipairs(parts) do
			p.CanCollide = false
			p.Parent = made
		end
	end
	made.Parent = parent
	return made
end

-- ===== spawn decal: hide the stock texture (kept, not deleted) =====
local sp = hub:FindFirstChild("SpawnLocation")
local mark = sp and sp:FindFirstChildOfClass("Decal")
if mark then
	mark.Transparency = 1
end

local decor = hub:FindFirstChild("Decor") or Instance.new("Folder")
decor.Name = "Decor"
decor.Parent = hub

-- ===== LanternPost (1x6x1) =====
local lantern = {}
add(lantern, -0.5, 0, -0.5, 0.5, 0.5, 0.5, D) -- base
add(lantern, -0.25, 0.5, -0.25, 0.25, 4, 0.25, D) -- shaft
add(lantern, -0.5, 4, -0.5, 0.5, 4.5, 0.5, D) -- lower plate
add(lantern, 0.25, 4.5, 0.25, 0.5, 5.5, 0.5, D) -- cage bars
add(lantern, -0.5, 4.5, 0.25, -0.25, 5.5, 0.5, D)
add(lantern, 0.25, 4.5, -0.5, 0.5, 5.5, -0.25, D)
add(lantern, -0.5, 4.5, -0.5, -0.25, 5.5, -0.25, D)
add(lantern, -0.5, 5.5, -0.5, 0.5, 6, 0.5, D) -- cap

local function lanternPost(name, parent, x, y, z)
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local m = Instance.new("Model")
	m.Name = name
	local post = unionAt(m, "Post", lantern, Vector3.new(x, y, z), { collide = false })
	local lamp = Instance.new("Part")
	lamp.Name = "Lamp"
	lamp.Size = Vector3.new(0.5, 1, 0.5)
	lamp.CFrame = CFrame.new(x, y + 5, z)
	lamp.Anchored = true
	lamp.CanCollide = false
	lamp.CanTouch = false
	lamp.CastShadow = false
	lamp.Material = Enum.Material.Neon
	lamp.Color = hex("#ffc46b")
	lamp.TopSurface = Enum.SurfaceType.Smooth
	lamp.BottomSurface = Enum.SurfaceType.Smooth
	lamp.Parent = m
	local light = Instance.new("PointLight")
	light.Name = "LampLight"
	light.Range = 12
	light.Brightness = 1
	light.Color = hex("#ffc46b")
	light.Shadows = false
	light.Parent = lamp
	m.WorldPivot = CFrame.new(x, y, z)
	m.Parent = parent
	CS:AddTag(m, "SeasonalDecor")
	return m
end

local lanternSpots = { { 26, 26 }, { -26, 26 }, { 26, -26 }, { -26, -26 }, { 26, 0 }, { -26, 0 } }
for i, p in ipairs(lanternSpots) do
	lanternPost(string.format("LanternPost_%02d", i), decor, p[1], 1, p[2])
end

-- ===== HayBaleStack (4x3x3) =====
local hay = {}
add(hay, -2, 0, -1.5, 0, 1.5, 1.5, H)
add(hay, 0, 0, -1.5, 2, 1.5, 1.5, H)
add(hay, -1, 1.5, -1.5, 1, 3, 1.5, H)
for _, z in ipairs({ { -1, -0.5 }, { 0.5, 1 } }) do -- twine straps, 0.25 proud
	add(hay, -1, 3, z[1], 1, 3.25, z[2], HAYD)
	add(hay, -1.25, 1.5, z[1], -1, 3, z[2], HAYD)
	add(hay, 1, 1.5, z[1], 1.25, 3, z[2], HAYD)
	add(hay, -2.25, 0, z[1], -2, 1.5, z[2], HAYD)
	add(hay, 2, 0, z[1], 2.25, 1.5, z[2], HAYD)
	add(hay, -2, 1.5, z[1], -1, 1.75, z[2], HAYD)
	add(hay, 1, 1.5, z[1], 2, 1.75, z[2], HAYD)
end
local haySpots = { { 22, 22 }, { -22, 22 }, { 22, -22 }, { -22, -22 } }
for i, p in ipairs(haySpots) do
	local u = unionAt(decor, string.format("HayBaleStack_%02d", i), hay, Vector3.new(p[1], 1, p[2]), { collide = false, swap = (i % 2 == 0) })
	CS:AddTag(u, "SeasonalDecor")
end

-- ===== Scarecrow (3x6x2, faces +X) =====
local sc = {}
add(sc, -0.75, 0, -0.75, 0.75, 0.5, 0.75, D) -- foot
add(sc, -0.25, 0.5, -0.25, 0.25, 3.5, 0.25, W) -- pole
add(sc, -0.75, 1.75, -0.75, 0.75, 2, 0.75, H) -- straw skirt
add(sc, -0.5, 2, -0.75, 0.5, 4, 0.75, R) -- shirt
add(sc, 0.5, 2.75, -0.25, 0.75, 3.25, 0.25, C) -- shirt patch
add(sc, -0.25, 3.25, -1.25, 0.25, 3.75, 1.25, W) -- crossbar
add(sc, -0.5, 3, -1.25, 0.5, 4, -0.75, R) -- sleeves
add(sc, -0.5, 3, 0.75, 0.5, 4, 1.25, R)
add(sc, -0.25, 3, 1.25, 0.25, 4, 1.5, H) -- straw hands
add(sc, -0.25, 3, -1.5, 0.25, 4, -1.25, H)
add(sc, -0.5, 4, -0.5, 0.5, 5, 0.5, C) -- head
add(sc, 0.5, 4.625, -0.375, 0.75, 4.875, -0.125, D) -- eyes
add(sc, 0.5, 4.625, 0.125, 0.75, 4.875, 0.375, D)
add(sc, 0.5, 4.125, -0.25, 0.75, 4.25, 0.25, D) -- friendly smile: bar + two raised tips
add(sc, 0.5, 4.25, -0.5, 0.75, 4.5, -0.25, D)
add(sc, 0.5, 4.25, 0.25, 0.75, 4.5, 0.5, D)
add(sc, -1, 5, -1, 1, 5.25, 1, D) -- hat brim
add(sc, -0.5, 5.25, -0.5, 0.5, 6, 0.5, D) -- crown
add(sc, -0.625, 5.25, -0.625, 0.625, 5.5, 0.625, R) -- hat band
local scarecrow = unionAt(decor, "Scarecrow", sc, Vector3.new(-20, 1, 0), { collide = false })
CS:AddTag(scarecrow, "SeasonalDecor")

-- ===== CornStalks (3x6x3) =====
local corn = {}
add(corn, -1.5, 0, -1.5, 1.5, 0.5, 1.5, SOIL) -- soil mound joins the stalks
local stalks = { { -0.75, -0.75, 5 }, { 0.75, -0.75, 5.5 }, { 0, 0, 5.5 }, { -0.75, 0.75, 5.5 }, { 0.75, 0.75, 5 } }
for _, s in ipairs(stalks) do
	local cx, cz, h = s[1], s[2], s[3]
	add(corn, cx - 0.25, 0.5, cz - 0.25, cx + 0.25, h, cz + 0.25, GREEN) -- stalk
	add(corn, cx - 0.25, h, cz - 0.25, cx + 0.25, h + 0.5, cz + 0.25, H) -- tassel
	local dx = (cx > 0) and 1 or ((cx < 0) and -1 or 0)
	local dz = (cz >= 0) and 1 or -1
	for _, ly in ipairs({ 1.5, 4 }) do -- leaf blades along x
		if dx > 0 then
			add(corn, cx + 0.25, ly, cz - 0.25, cx + 0.75, ly + 0.25, cz + 0.25, GREEN)
		elseif dx < 0 then
			add(corn, cx - 0.75, ly, cz - 0.25, cx - 0.25, ly + 0.25, cz + 0.25, GREEN)
		end
	end
	if dz > 0 then -- leaf along z, husk + ear on the z side
		add(corn, cx - 0.25, 2.75, cz + 0.25, cx + 0.25, 3, cz + 0.75, GREEN)
		add(corn, cx - 0.25, 3, cz + 0.25, cx + 0.25, 3.75, cz + 0.75, HUSK)
		add(corn, cx - 0.25, 3.75, cz + 0.25, cx + 0.25, 4.5, cz + 0.75, EAR)
	else
		add(corn, cx - 0.25, 2.75, cz - 0.75, cx + 0.25, 3, cz - 0.25, GREEN)
		add(corn, cx - 0.25, 3, cz - 0.75, cx + 0.25, 3.75, cz - 0.25, HUSK)
		add(corn, cx - 0.25, 3.75, cz - 0.75, cx + 0.25, 4.5, cz - 0.25, EAR)
	end
end
for i, x in ipairs({ -11, 11 }) do
	local u = unionAt(decor, string.format("CornStalks_%02d", i), corn, Vector3.new(x, 1, -20), { collide = false })
	CS:AddTag(u, "SeasonalDecor")
end

-- ===== BuntingLine (24 long, 2 high of pennants, 0.5 thick) + end posts =====
local colors = { R, C, H }
for _, side in ipairs({ { "BuntingLine_West", -10 }, { "BuntingLine_East", 10 } }) do
	local x0 = side[2]
	local bl = {}
	add(bl, x0 - 0.25, 11.5, -14, x0 + 0.25, 12, 10, D) -- rope
	add(bl, x0 - 0.25, 1, -14, x0 + 0.25, 12, -13.5, D) -- end posts
	add(bl, x0 - 0.25, 1, 9.5, x0 + 0.25, 12, 10, D)
	for k = 0, 9 do
		local zc = -11 + 2 * k
		local col = colors[(k % 3) + 1]
		add(bl, x0 - 0.25, 11, zc - 0.75, x0 + 0.25, 11.5, zc + 0.75, col) -- stepped pennant, three rows
		add(bl, x0 - 0.25, 10.5, zc - 0.5, x0 + 0.25, 11, zc + 0.5, col)
		add(bl, x0 - 0.25, 10, zc - 0.25, x0 + 0.25, 10.5, zc + 0.25, col)
	end
	local u = unionAt(decor, side[1], bl, Vector3.new(0, 0, 0), { collide = false })
	CS:AddTag(u, "SeasonalDecor")
end

-- ===== Hub CameraPoint =====
if not hub:FindFirstChild("CameraPoint") then
	local lookAt = Vector3.new(0, 4, 4)
	local cp = Instance.new("Part")
	cp.Name = "CameraPoint"
	cp.Size = Vector3.new(1, 1, 1)
	cp.CFrame = CFrame.lookAt(Vector3.new(-36, 28, -40), lookAt)
	cp.Anchored = true
	cp.CanCollide = false
	cp.CanQuery = false
	cp.CanTouch = false
	cp.CastShadow = false
	cp.Transparency = 1
	cp.Parent = hub
	CS:AddTag(cp, "CameraPoint")
	cp:SetAttribute("ZoneName", "Hub")
	cp:SetAttribute("FieldOfView", 70)
	cp:SetAttribute("LookAt", lookAt)
end

-- ===== report =====
local left = #scratch:GetChildren()
if left == 0 then
	scratch:Destroy()
end
out[#out + 1] = "union fallbacks: " .. (#fallbacks == 0 and "none" or table.concat(fallbacks, ", "))
out[#out + 1] = "scratch parts left: " .. left
local n = 0
for _, d in ipairs(hub:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
	end
end
out[#out + 1] = "Hub BaseParts: " .. n
out[#out + 1] = "SeasonalDecor tagged in Hub: " .. (function()
	local c = 0
	for _, i in ipairs(CS:GetTagged("SeasonalDecor")) do
		if i:IsDescendantOf(hub) then
			c += 1
		end
	end
	return c
end)()
for _, c in ipairs(decor:GetChildren()) do
	if c:IsA("BasePart") then
		out[#out + 1] = string.format("  %s %s size=%s pos=%s", c.Name, c.ClassName, tostring(c.Size), tostring(c.Position))
	end
end
return table.concat(out, "\n")
