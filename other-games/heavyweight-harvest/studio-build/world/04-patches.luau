-- 04-patches.luau  (world-builder, cycle 1)  -- idempotent; ONLY = nil builds all six, ONLY = { [1] = true } builds one.
-- Workspace.Map.Patches.Patch1..Patch6 (Model, tag Patch, attrs PatchIndex, OwnerUserId = 0). West patches (1-3) use the architecture's
-- coordinates; east patches (4-6) mirror every x (x -> -x). Centres (cx, cz): (-62,-40) (-62,0) (-62,40) (62,-40) (62,0) (62,40).
-- Per patch: Aisle 52x1x8 | FenceRun (one union, posts 4.25 high from the grass, 2 rails, 3 high above the beds) | Gate (GateArch union top y 10,
-- OwnerSign 8x2x1 + SignGui.OwnerLabel, ArrivalPoint 2x1x2 at (+-40, 4, cz) looking at Slot1) | Slot1..Slot5 (Model, tag PatchSlot, attrs PatchIndex,
-- SlotIndex): Soil union 14x1x14 (two colours), PromptAnchor 2x2x1 + ActionPrompt/WaterPrompt/BoostPrompt (all Enabled false), slots 2-5 PriceSign 8x3x1
-- + SignGui(PriceLabel, Glow) + PriceSignStakes | Decor (hay, 2 corn, 2 lantern posts: clones of the Hub prototypes, tagged SeasonalDecor).
-- Slot soil centres (west frame): Slot1 (-44, cz-11) Slot2 (-44, cz+11) Slot3 (-60, cz-11) Slot4 (-60, cz+11) Slot5 (-76, cz-11).
-- Decor on grass (corn) stands on y 0; decor on a slab (hay on the aisle end, lanterns on the beds) on y 1.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local out = {}
local ONLY = nil

local W, D, C, R, H = "#8a5a35", "#6e4527", "#f3e3c3", "#c8473a", "#e2c25a"
local SOIL, FURROW, AISLE, GOLD = "#6b4a2e", "#5a3d25", "#c9a46a", "#f2c230"

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local map = workspace:FindFirstChild("Map")
local patchesFolder = map and map:FindFirstChild("Patches")
local hub = map and map:FindFirstChild("Hub")
assert(patchesFolder and hub and hub:FindFirstChild("Decor") and hub.Decor:FindFirstChild("LanternPost_06"), "run 03a-03c first")
local protoHay = hub.Decor.HayBaleStack_01 -- origin (22, 1, 22)
local protoCorn = hub.Decor.CornStalks_01 -- origin (-11, 1, -20)
local protoLantern = hub.Decor.LanternPost_01 -- pivot (26, 1, 26)

local scratch = workspace:FindFirstChild("UnionScratch_Temp") or Instance.new("Folder")
scratch.Name = "UnionScratch_Temp"
scratch.Parent = workspace

local function add(list, ...)
	table.insert(list, { ... })
end

local function mirror(list, s)
	if s == -1 then
		return list
	end
	local m = {}
	for i, b in ipairs(list) do
		m[i] = { -b[4], b[2], b[3], -b[1], b[5], b[6], b[7] }
	end
	return m
end

local fallbacks = {}
local function unionOf(parent, name, boxes, o)
	o = o or {}
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local parts = {}
	for i, b in ipairs(boxes) do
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
		parts[i] = p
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
		warn("union FAILED for " .. parent:GetFullName() .. "." .. name .. ": " .. tostring(result))
		table.insert(fallbacks, parent:GetFullName() .. "." .. name .. " (" .. (#parts + 1) .. " parts)")
		made = Instance.new("Model")
		made.Name = name
		table.insert(parts, 1, first)
		for _, p in ipairs(parts) do
			p.CanCollide = o.collide == true
			p.Parent = made
		end
	end
	made.Parent = parent
	return made
end

local function container(parent, className, name)
	local c = parent:FindFirstChild(name)
	if c then
		return c
	end
	c = Instance.new(className)
	c.Name = name
	c.Parent = parent
	return c
end

local function part(parent, name, size, cf, color, o)
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("BasePart") then
		return existing
	end
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = o.collide == true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = hex(color)
	p.Transparency = o.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.inert then
		p.CanQuery = false
		p.CanTouch = false
	end
	p.Parent = parent
	return p
end

local function surfaceGui(p, name, face, ppu)
	local g = p:FindFirstChild(name)
	if g then
		return g, false
	end
	g = Instance.new("SurfaceGui")
	g.Name = name
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = ppu
	g.LightInfluence = 0
	g.Brightness = 1
	g.AlwaysOnTop = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = p
	return g, true
end

local function label(parent, name, text, pos, size, textSize, color)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Position = pos
	l.Size = size
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Font = Enum.Font.GothamBold
	l.TextSize = textSize
	l.TextScaled = false
	l.TextWrapped = false
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.TextColor3 = hex(color)
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Text = text
	l.Parent = parent
	return l
end

local function prompt(parent, name, key, pad, actionText, offset)
	if parent:FindFirstChild(name) then
		return
	end
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = actionText
	p.ObjectText = ""
	p.KeyboardKeyCode = key
	p.GamepadKeyCode = pad
	p.HoldDuration = 0
	p.MaxActivationDistance = 12
	p.RequiresLineOfSight = false
	p.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	p.UIOffset = offset
	p.Enabled = false
	p.Parent = parent
end

local PATCHES = {
	{ idx = 1, s = -1, cz = -40 },
	{ idx = 2, s = -1, cz = 0 },
	{ idx = 3, s = -1, cz = 40 },
	{ idx = 4, s = 1, cz = -40 },
	{ idx = 5, s = 1, cz = 0 },
	{ idx = 6, s = 1, cz = 40 },
}
local SLOTS = { { -44, -11 }, { -44, 11 }, { -60, -11 }, { -60, 11 }, { -76, -11 } } -- west-frame soil centre x, dz from cz

local function buildPatch(P)
	local idx, s, cz = P.idx, P.s, P.cz
	local function X(x) -- positive magnitude (west-frame |x|) to this patch's world x
		return s * x
	end
	local function WX(x) -- west-frame x (already negative) to this patch's world x
		if s == -1 then
			return x
		end
		return -x
	end
	local patch = patchesFolder:FindFirstChild("Patch" .. idx)
	if not patch then
		patch = Instance.new("Model")
		patch.Name = "Patch" .. idx
		patch.WorldPivot = CFrame.new(62 * s, 0.5, cz)
		patch.Parent = patchesFolder
	end
	patch:SetAttribute("PatchIndex", idx)
	patch:SetAttribute("OwnerUserId", 0)
	CS:AddTag(patch, "Patch")

	-- Aisle 52x1x8, x -85..-33 (west frame), 3 studs into the FairPath
	part(patch, "Aisle", Vector3.new(52, 1, 8), CFrame.new(X(59), 0.5, cz), AISLE, { collide = true })

	-- FenceRun: one union, west-frame boxes
	local fence = {}
	for _, x0 in ipairs({ -86, -79, -72, -65, -58, -51, -44, -37 }) do
		add(fence, x0, 0, cz - 19, x0 + 1, 4.25, cz - 18, W)
		add(fence, x0, 0, cz + 18, x0 + 1, 4.25, cz + 19, W)
	end
	for _, dz in ipairs({ -12, -6, 0, 6, 12 }) do
		add(fence, -86, 0, cz + dz, -85, 4.25, cz + dz + 1, W)
	end
	for _, dz in ipairs({ -13, -9, 8, 12 }) do
		add(fence, -37, 0, cz + dz, -36, 4.25, cz + dz + 1, W)
	end
	for _, y in ipairs({ { 1, 2 }, { 3, 4 } }) do
		add(fence, -85, y[1], cz - 18.75, -37, y[2], cz - 18.25, D)
		add(fence, -85, y[1], cz + 18.25, -37, y[2], cz + 18.75, D)
		add(fence, -85.75, y[1], cz - 18, -85.25, y[2], cz + 18, D)
		add(fence, -36.75, y[1], cz - 18, -36.25, y[2], cz - 5, D)
		add(fence, -36.75, y[1], cz + 5, -36.25, y[2], cz + 18, D)
	end
	unionOf(patch, "FenceRun", mirror(fence, s), { collide = true, fidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })

	-- Gate
	local gate = container(patch, "Model", "Gate")
	local arch = {}
	add(arch, -37, 0, cz - 5, -36, 10, cz - 4, W)
	add(arch, -37, 0, cz + 4, -36, 10, cz + 5, W)
	add(arch, -37, 9, cz - 4, -36, 10, cz + 4, D)
	add(arch, -36, 9, cz - 5, -35.75, 10, cz + 5, R)
	unionOf(gate, "GateArch", mirror(arch, s), { collide = true, fidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })

	local ownerSign = part(gate, "OwnerSign", Vector3.new(8, 2, 1), CFrame.new(X(36), 8, cz), C, { collide = false })
	local ownerGui, fresh = surfaceGui(ownerSign, "SignGui", (s == -1) and Enum.NormalId.Right or Enum.NormalId.Left, 100) -- canvas 800x200, faces the hub
	if fresh then
		label(ownerGui, "OwnerLabel", "Welcome \u{1F331}", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 52, D)
	end

	local arrivalAt = Vector3.new(X(40), 4, cz)
	local arrivalFace = Vector3.new(X(44), 4, cz - 11) -- Slot1's soil centre at y = 4
	part(gate, "ArrivalPoint", Vector3.new(2, 1, 2), CFrame.lookAt(arrivalAt, arrivalFace), D, { collide = false, transparency = 1, inert = true })

	-- Slots
	for k, sl in ipairs(SLOTS) do
		local sx, sdz = sl[1], sl[2]
		local sz = cz + sdz
		local north = sdz < 0
		local slot = patch:FindFirstChild("Slot" .. k)
		if not slot then
			slot = Instance.new("Model")
			slot.Name = "Slot" .. k
			slot.WorldPivot = CFrame.new(WX(sx), 1, sz) -- the bed's top centre
			slot.Parent = patch
		end
		slot:SetAttribute("PatchIndex", idx)
		slot:SetAttribute("SlotIndex", k)
		CS:AddTag(slot, "PatchSlot")

		local soil = {}
		for _, z in ipairs({ { 0, 2, SOIL }, { 2, 3, FURROW }, { 3, 5, SOIL }, { 5, 6, FURROW }, { 6, 8, SOIL }, { 8, 9, FURROW }, { 9, 11, SOIL }, { 11, 12, FURROW }, { 12, 14, SOIL } }) do
			add(soil, sx - 7, 0, sz - 7 + z[1], sx + 7, 1, sz - 7 + z[2], z[3])
		end
		unionOf(slot, "Soil", mirror(soil, s), { collide = true, fidelity = Enum.CollisionFidelity.Box })

		local anchorZ = north and (cz - 5) or (cz + 5)
		local anchor = part(slot, "PromptAnchor", Vector3.new(2, 2, 1), CFrame.new(WX(sx), 2.5, anchorZ), W, { collide = false, transparency = 1, inert = true })
		prompt(anchor, "ActionPrompt", Enum.KeyCode.E, Enum.KeyCode.ButtonX, "Plant", Vector2.new(0, 0))
		prompt(anchor, "WaterPrompt", Enum.KeyCode.R, Enum.KeyCode.ButtonY, "Water", Vector2.new(0, 72))
		prompt(anchor, "BoostPrompt", Enum.KeyCode.F, Enum.KeyCode.ButtonR1, "Instant Grow", Vector2.new(0, 144))

		if k >= 2 then
			local signZ = north and (cz - 7) or (cz + 7)
			local sign = part(slot, "PriceSign", Vector3.new(8, 3, 1), CFrame.new(WX(sx), 3.5, signZ), C, { collide = false })
			local g, isNew = surfaceGui(sign, "SignGui", north and Enum.NormalId.Back or Enum.NormalId.Front, 64) -- canvas 512x192, faces the aisle
			if isNew then
				label(g, "PriceLabel", "Unlock \u{1F7E1}", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 44, D)
				local glow = Instance.new("Frame")
				glow.Name = "Glow"
				glow.Position = UDim2.new(0, 0, 0, 0)
				glow.Size = UDim2.new(1, 0, 1, 0)
				glow.BackgroundTransparency = 1
				glow.BorderSizePixel = 0
				glow.Visible = false
				local stroke = Instance.new("UIStroke")
				stroke.Name = "GlowStroke"
				stroke.Thickness = 8
				stroke.Color = hex(GOLD)
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Parent = glow
				glow.Parent = g
			end
			local stakes = {}
			add(stakes, sx - 3.5, 1, signZ - 0.25, sx - 3, 2, signZ + 0.25, D)
			add(stakes, sx + 3, 1, signZ - 0.25, sx + 3.5, 2, signZ + 0.25, D)
			unionOf(slot, "PriceSignStakes", mirror(stakes, s), { collide = false, fidelity = Enum.CollisionFidelity.Box })
		end
	end

	-- Decor: clones of the Hub prototypes
	local decor = container(patch, "Folder", "Decor")
	if not decor:FindFirstChild("HayBaleStack") then
		local hay = protoHay:Clone()
		hay.Name = "HayBaleStack"
		hay.CFrame = protoHay.CFrame + Vector3.new(X(83) - 22, 0, cz - 22)
		hay.Parent = decor
		CS:AddTag(hay, "SeasonalDecor")
	end
	for i, dz in ipairs({ -16, 16 }) do
		local name = "CornStalks_" .. string.format("%02d", i)
		if not decor:FindFirstChild(name) then
			local corn = protoCorn:Clone()
			corn.Name = name
			corn.CFrame = protoCorn.CFrame + Vector3.new(X(84) + 11, -1, cz + dz + 20) -- base on the grass (y 0)
			corn.Parent = decor
			CS:AddTag(corn, "SeasonalDecor")
		end
	end
	for i, dz in ipairs({ -6, 6 }) do
		local name = "LanternPost_" .. string.format("%02d", i)
		if not decor:FindFirstChild(name) then
			local lp = protoLantern:Clone()
			lp.Name = name
			lp:PivotTo(CFrame.new(X(38), 1, cz + dz))
			lp.Parent = decor
			CS:AddTag(lp, "SeasonalDecor")
		end
	end
end

for _, P in ipairs(PATCHES) do
	if ONLY == nil or ONLY[P.idx] then
		buildPatch(P)
		task.wait()
	end
end

-- ===== report =====
local left = #scratch:GetChildren()
if left == 0 then
	scratch:Destroy()
end
out[#out + 1] = "union fallbacks: " .. (#fallbacks == 0 and "none" or table.concat(fallbacks, "; "))
out[#out + 1] = "scratch parts left: " .. left
for _, p in ipairs(patchesFolder:GetChildren()) do
	if p:IsA("Model") then
		local n, slots = 0, 0
		for _, d in ipairs(p:GetDescendants()) do
			if d:IsA("BasePart") then
				n += 1
			end
		end
		for _, c in ipairs(p:GetChildren()) do
			if CS:HasTag(c, "PatchSlot") then
				slots += 1
			end
		end
		out[#out + 1] = string.format("%s: parts=%d slots=%d patchTag=%s attrs=(%s,%s)", p.Name, n, slots, tostring(CS:HasTag(p, "Patch")), tostring(p:GetAttribute("PatchIndex")), tostring(p:GetAttribute("OwnerUserId")))
	end
end
return table.concat(out, "\n")
