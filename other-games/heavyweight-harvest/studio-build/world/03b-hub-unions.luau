-- 03b-hub-unions.luau  (world-builder, cycle 1)
-- Hub decor-structure unions, each one UnionOperation built from axis-aligned boxes on the 1-stud grid (SmoothPlastic, palette hex):
--   SeedStall.StallBody (x -8..8, z -22..-15, y 1..12, awning + shelves + counter goods) | WeighStage.StageDeck (x -10..10, z 9..25, top y 3, steps -Z)
--   WeighStage.ScaleBase (x -4..4, z 25..33, y 0..7, display rests on it) | WeighStage.ScaleDial (on the base's -Z face above the platform)
--   RecordsBoard.BoardFrame (x 22..24, z -7..7, y 1..13) | Hub.PlazaBorder (overlay ring, y 1..1.2, no collision)
-- Collision: PreciseConvexDecomposition for non-convex solids (a Box union would fill hollows: probe 00), Box for plain blocks, none for trim.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local out = {}

local W, D, C, R, H, B = "#8a5a35", "#6e4527", "#f3e3c3", "#c8473a", "#e2c25a", "#c9a13b"
local BLUE, GOLD, BORDER = "#3d7bd9", "#f2c230", "#a8854e"

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
assert(hub and hub:FindFirstChild("SeedStall") and hub:FindFirstChild("WeighStage") and hub:FindFirstChild("RecordsBoard"), "run 03a first")

local scratch = workspace:FindFirstChild("UnionScratch_Temp") or Instance.new("Folder")
scratch.Name = "UnionScratch_Temp"
scratch.Parent = workspace

local function makeBox(b, i)
	local p = Instance.new("Part")
	p.Name = "B" .. i
	p.Size = Vector3.new(b[4] - b[1], b[5] - b[2], b[6] - b[3])
	p.CFrame = CFrame.new((b[1] + b[4]) / 2, (b[2] + b[5]) / 2, (b[3] + b[6]) / 2)
	p.Color = hex(b[7])
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = scratch
	return p
end

-- boxes: { {x0,y0,z0,x1,y1,z1,"#hex"}, ... } in world studs. o: collide, fidelity, tags
local function unionOf(parent, name, boxes, o)
	o = o or {}
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing, "exists"
	end
	local parts = {}
	for i, b in ipairs(boxes) do
		parts[i] = makeBox(b, i)
	end
	local first = table.remove(parts, 1)
	local ok, result = pcall(function()
		return first:UnionAsync(parts, o.fidelity or Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	end)
	local made, status
	if ok and result then
		made = result
		made.Name = name
		made.UsePartColor = false
		made.Anchored = true
		made.CanCollide = o.collide == true
		made.CanTouch = o.collide == true
		made.Material = Enum.Material.SmoothPlastic
		status = "union"
		first:Destroy()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
	else
		warn("union FAILED for " .. name .. ": " .. tostring(result))
		made = Instance.new("Model")
		made.Name = name
		table.insert(parts, 1, first)
		for _, p in ipairs(parts) do
			p.CanCollide = o.collide == true
			p.Parent = made
		end
		status = "FALLBACK model of " .. #parts .. " parts"
	end
	made.Parent = parent
	for _, tag in ipairs(o.tags or {}) do
		CS:AddTag(made, tag)
	end
	return made, status
end

local function report(inst, status)
	if inst:IsA("BasePart") then
		out[#out + 1] = string.format("%s: %s size=%s pos=%s collide=%s fid=%s", inst:GetFullName(), status, tostring(inst.Size), tostring(inst.Position), tostring(inst.CanCollide), inst:IsA("TriangleMeshPart") and inst.CollisionFidelity.Name or "n/a")
	else
		out[#out + 1] = inst:GetFullName() .. ": " .. status
	end
end

-- ===== SeedStall.StallBody =====
local stall = {}
local function add(list, ...)
	table.insert(list, { ... })
end
-- back wall planks (x -7..7, z -22..-21, y 1..11), alternating wood / dark wood, 2 wide
for i = 0, 6 do
	add(stall, -7 + 2 * i, 1, -22, -5 + 2 * i, 11, -21, (i % 2 == 0) and W or D)
end
-- four corner posts
add(stall, -8, 1, -22, -7, 11, -21, D)
add(stall, 7, 1, -22, 8, 11, -21, D)
add(stall, -8, 1, -16, -7, 11, -15, D)
add(stall, 7, 1, -16, 8, 11, -15, D)
-- low side walls (y 1..6) between the posts
add(stall, -8, 1, -21, -7, 6, -16, W)
add(stall, 7, 1, -21, 8, 6, -16, W)
-- two shelves on the back wall
add(stall, -7, 5, -21, 7, 6, -19, W)
add(stall, -7, 8, -21, 7, 9, -19, W)
-- seed sacks on shelf A (y 6..7) and jars on shelf B (y 9..10)
local shelfA = { { -6, -5, C }, { -4, -3, R }, { -2, -1, H }, { 0, 1, C }, { 2, 3, R }, { 4, 5, H }, { 6, 7, C } }
for _, s in ipairs(shelfA) do
	add(stall, s[1], 6, -21, s[2], 7, -20, s[3])
end
local shelfB = { { -5, -4, R }, { -3, -1, C }, { 0, 1, H }, { 2, 3, R }, { 4, 6, C } }
for _, s in ipairs(shelfB) do
	add(stall, s[1], 9, -21, s[2], 10, -20, s[3])
end
-- striped roof (y 11..12) and valance (y 10..11), red / cream, 2 wide
for i = 0, 7 do
	add(stall, -8 + 2 * i, 11, -22, -6 + 2 * i, 12, -15, (i % 2 == 0) and R or C)
end
local valance = { { -7, -6, R }, { -6, -4, C }, { -4, -2, R }, { -2, 0, C }, { 0, 2, R }, { 2, 4, C }, { 4, 6, R }, { 6, 7, C } }
for _, v in ipairs(valance) do
	add(stall, v[1], 10, -16, v[2], 11, -15, v[3])
end
-- seed crates with packets on the counter top (counter top y = 4)
add(stall, -6, 4, -16, -3, 5, -15, W)
add(stall, -6, 5, -16, -5, 6, -15, C)
add(stall, -5, 5, -16, -4, 6, -15, R)
add(stall, -4, 5, -16, -3, 6, -15, H)
add(stall, 3, 4, -16, 6, 5, -15, W)
add(stall, 3, 5, -16, 4, 6, -15, H)
add(stall, 4, 5, -16, 5, 6, -15, C)
add(stall, 5, 5, -16, 6, 6, -15, R)
local u, s = unionOf(hub.SeedStall, "StallBody", stall, { collide = true, fidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })
report(u, s .. " boxes=" .. #stall)

-- ===== WeighStage.StageDeck =====
local deck = {}
add(deck, -10, 1, 11, 10, 2, 25, D) -- plinth
add(deck, -10, 2, 11, 10, 3, 25, W) -- deck, top y = 3
local fascia = { { -10, -8, R }, { -8, -6, C }, { -6, -4, R }, { 4, 6, R }, { 6, 8, C }, { 8, 10, R } }
for _, f in ipairs(fascia) do
	add(deck, f[1], 1, 10.75, f[2], 3, 11, f[3]) -- red / cream skirt, 0.25 proud of the stage front
end
add(deck, -4, 1, 9, 4, 2, 11, C) -- steps on the -Z side (x -4..4, z 9..11), top y = 2
u, s = unionOf(hub.WeighStage, "StageDeck", deck, { collide = true, fidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })
report(u, s .. " boxes=" .. #deck)

-- ===== WeighStage.ScaleBase =====
local base = {}
add(base, -4, 0, 25, 4, 1, 33, D) -- foundation (reaches the grass behind the plaza edge z = 28)
add(base, -4, 1, 25, 4, 7, 33, W) -- body, top y = 7: the ScaleDisplay (y 7..12) rests on it
for _, y in ipairs({ { 2, 3 }, { 5, 6 } }) do -- brass bands on the sides and back (the -Z face is left clear for the dial)
	add(base, -4.25, y[1], 25, -4, y[2], 33.25, B)
	add(base, 4, y[1], 25, 4.25, y[2], 33.25, B)
	add(base, -4, y[1], 33, 4, y[2], 33.25, B)
end
add(base, -4, 4, 24.75, -3.5, 7, 25, C) -- cream pilasters either side of the dial
add(base, 3.5, 4, 24.75, 4, 7, 25, C)
u, s = unionOf(hub.WeighStage, "ScaleBase", base, { collide = true, fidelity = Enum.CollisionFidelity.Box })
report(u, s .. " boxes=" .. #base)

-- ===== WeighStage.ScaleDial =====
local dial = {}
add(dial, -3, 6.25, 24.5, 3, 6.75, 25, B) -- brass frame
add(dial, -3, 4.25, 24.5, 3, 4.75, 25, B)
add(dial, -3, 4.75, 24.5, -2.5, 6.25, 25, B)
add(dial, 2.5, 4.75, 24.5, 3, 6.25, 25, B)
add(dial, -2.5, 4.75, 24.75, 2.5, 6.25, 25, C) -- cream face, recessed 0.25
for _, cx in ipairs({ -2, -1, 0, 1, 2 }) do
	add(dial, cx - 0.125, 5.75, 24.5, cx + 0.125, 6.25, 24.75, D) -- tick marks
end
add(dial, -0.125, 5, 24.5, 0.125, 5.9, 24.75, R) -- needle
add(dial, -0.25, 4.75, 24.5, 0.25, 5.25, 24.75, D) -- hub
u, s = unionOf(hub.WeighStage, "ScaleDial", dial, { collide = false, fidelity = Enum.CollisionFidelity.Box })
report(u, s .. " boxes=" .. #dial)

-- ===== RecordsBoard.BoardFrame =====
local frame = {}
add(frame, 22, 1, -7, 24, 13, -6, W) -- posts
add(frame, 22, 1, 6, 24, 13, 7, W)
add(frame, 23, 2, -6, 24, 10, 6, D) -- back panel behind the BoardFace (x 22..23)
add(frame, 22, 1, -6, 24, 2, 6, W) -- bottom rail
add(frame, 22, 10, -6, 24, 13, 6, W) -- header
add(frame, 21.75, 11, -1.5, 22, 12, 1.5, BLUE) -- blue prize rosette pinned on the header
add(frame, 21.75, 10.5, -0.5, 22, 12.5, 0.5, BLUE)
add(frame, 21.5, 11, -0.5, 21.75, 12, 0.5, GOLD)
u, s = unionOf(hub.RecordsBoard, "BoardFrame", frame, { collide = true, fidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })
report(u, s .. " boxes=" .. #frame)

-- ===== Hub.PlazaBorder (overlay ring just above the plaza top, trim: no collision) =====
local ring = {}
add(ring, -25, 1, 27, 25, 1.2, 28, BORDER)
add(ring, -25, 1, -28, 25, 1.2, -27, BORDER)
add(ring, -25, 1, -27, -24, 1.2, 27, BORDER)
add(ring, 24, 1, -27, 25, 1.2, 27, BORDER)
u, s = unionOf(hub, "PlazaBorder", ring, { collide = false, fidelity = Enum.CollisionFidelity.Box })
report(u, s .. " boxes=" .. #ring)

local left = #scratch:GetChildren()
if left == 0 then
	scratch:Destroy()
end
out[#out + 1] = "scratch parts left: " .. left
local n = 0
for _, d in ipairs(hub:GetDescendants()) do
	if d:IsA("BasePart") then
		n += 1
	end
end
out[#out + 1] = "Hub BaseParts: " .. n
return table.concat(out, "\n")
