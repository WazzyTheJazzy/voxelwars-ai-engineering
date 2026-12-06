-- VoxelWars hub world-builder library. Run first (execute_luau, Edit); installs _G.VW for the zone chunks.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local CS = game:GetService("CollectionService")
local M = Enum.Material
local VW = {}
_G.VW = VW
local BLK = {
	Grass = { M.Grass, "VW_Grass" }, Dirt = { M.Ground, "VW_Dirt" }, Stone = { M.Slate, "VW_Stone" },
	Cobble = { M.Cobblestone, "VW_Cobble" }, Wood = { M.WoodPlanks, "VW_Wood" }, Planks = { M.WoodPlanks, "VW_Planks" },
	Quartz = { M.Marble, "VW_Quartz" }, Log = { M.Wood, "VW_Log" }, Leaves = { M.Grass, "VW_Leaves" },
}
VW.PAL = { -- key = { palette hex, block id, tint when the variant exists }
	grass = { "#7FA34A", "Grass", "#B8D27A" }, dirt = { "#8A5A3B", "Dirt", "#FFFFFF" }, stone = { "#7D7D86", "Stone", "#FFFFFF" },
	dstone = { "#5E5E66", "Cobble", "#A0A0A8" }, cobble = { "#A39E93", "Cobble", "#FFFFFF" }, trim = { "#847F75", "Cobble", "#C8C8C8" },
	plank = { "#A8743F", "Wood", "#FFFFFF" }, dwood = { "#6E4527", "Planks", "#FFFFFF" }, cream = { "#EFE3C8", "Quartz", "#FFFFFF" },
	log = { "#6B4A2E", "Log", "#FFFFFF" }, leafO = { "#E07A2E", "Leaves", "#E07A2E" }, leafR = { "#C9462C", "Leaves", "#C9462C" },
	leafY = { "#E8B13A", "Leaves", "#E8B13A" },
}
function VW.style(key)
	local p = VW.PAL[key]
	if p then
		local b = BLK[p[2]]
		local tinted = game.MaterialService:FindFirstChild(b[2]) ~= nil
		return Color3.fromHex(tinted and p[3] or p[1]), b[1], b[2], p[2]
	end
	return Color3.fromHex(key), M.SmoothPlastic, nil, nil
end
function VW.retint() -- run again once MaterialService.VW_* exist: swaps palette colour for tint
	local n = 0
	for _, p in ipairs(workspace.Map:GetDescendants()) do
		local k = p:GetAttribute("PaletteKey")
		if k and p:IsA("BasePart") then
			p.Color = VW.style(k)
			n += 1
		end
	end
	return n
end
function VW.zone(name)
	local map = workspace:FindFirstChild("Map")
	if not map then map = Instance.new("Folder"); map.Name = "Map"; map.Parent = workspace end
	local z = map:FindFirstChild(name)
	if not z then z = Instance.new("Folder"); z.Name = name; z.Parent = map end
	return z
end
-- o: s=false (no collide), q=false (no query), t=transparency, color=hex (no variant), mat=Enum.Material, tags, attrs, parent, wedge
function VW.box(z, name, cx, cy, cz, sx, sy, sz, key, o)
	o = o or {}
	local parent = o.parent or z
	local e = parent:FindFirstChild(name)
	if e then return e end
	local p = Instance.new(o.wedge and "WedgePart" or "Part")
	p.Name = name
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = CFrame.new(cx, cy, cz)
	p.Anchored = true
	p.CanCollide = o.s ~= false
	if o.q == false then p.CanQuery = false end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local col, mat, var, blk = VW.style(key)
	if o.color then col = Color3.fromHex(o.color); var = nil end
	p.Color = col
	p.Material = o.mat or mat
	if var and not o.mat then
		p.MaterialVariant = var
		p:SetAttribute("BlockType", blk)
		p:SetAttribute("PaletteKey", key)
	end
	p.Transparency = o.t or 0
	for _, t in ipairs(o.tags or {}) do CS:AddTag(p, t) end
	for k, v in pairs(o.attrs or {}) do p:SetAttribute(k, v) end
	p.Parent = parent
	return p
end
function VW.light(p, hex, range, bright, shadows)
	if p:FindFirstChildOfClass("PointLight") then return end
	local l = Instance.new("PointLight")
	l.Color = Color3.fromHex(hex); l.Range = range; l.Brightness = bright; l.Shadows = shadows == true
	l.Parent = p
end
function VW.lamp(z, name, x, zz, y0)
	y0 = y0 or 201.5
	VW.box(z, name .. "_Post", x, y0 + 2, zz, 1, 4, 1, "#6E4527", { s = false })
	local head = VW.box(z, name .. "_Lantern", x, y0 + 4.75, zz, 1.5, 1.5, 1.5, "#FFC56B", { s = false, mat = M.Neon })
	VW.box(z, name .. "_Cap", x, y0 + 5.75, zz, 2, 0.5, 2, "#9E3B2C", { s = false })
	VW.light(head, "#FFC56B", 14, 1)
	return head
end
function VW.sign(p, face, text, size)
	if p:FindFirstChild("SignGui") then return end
	local g = Instance.new("SurfaceGui")
	g.Name = "SignGui"; g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40
	local l = Instance.new("TextLabel")
	l.Name = "SignText"; l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1
	l.Text = text; l.Font = Enum.Font.GothamBlack; l.TextSize = size or 64; l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeColor3 = Color3.fromRGB(30, 20, 20); l.TextStrokeTransparency = 0.4
	l.Parent = g; g.Parent = p
end
function VW.anchor(z, name, x, y, zz, station, action, extra)
	local p = VW.box(z, name, x, y, zz, 2, 2, 2, "#FFFFFF", { s = false, t = 1, q = false, tags = { "HubStation" }, attrs = extra })
	p:SetAttribute("Station", station)
	if not p:FindFirstChild("StationPrompt") then
		local pp = Instance.new("ProximityPrompt")
		pp.Name = "StationPrompt"; pp.ActionText = action; pp.ObjectText = ""; pp.KeyboardKeyCode = Enum.KeyCode.E
		pp.HoldDuration = 0; pp.MaxActivationDistance = 10; pp.RequiresLineOfSight = false
		pp.Parent = p
	end
	return p
end
function VW.cam(z, zoneName, x, y, zz, lx, ly, lz, fov)
	return VW.box(z, "CameraPoint_" .. zoneName, x, y, zz, 1, 1, 1, "#FFFFFF",
		{ s = false, t = 1, q = false, tags = { "CameraPoint" }, attrs = { ZoneName = zoneName, FieldOfView = fov or 70, LookAt = Vector3.new(lx, ly, lz) } })
end
function VW.tree(z, name, x, zz, s)
	s = s or 1
	local ks = { "leafO", "leafR", "leafY" }
	VW.box(z, name .. "_Trunk", x, 201 + 3 * s, zz, 2, 6 * s, 2, "log")
	VW.box(z, name .. "_CanopyLow", x, 201 + 6 * s + 1, zz, 8 * s, 2, 8 * s, ks[(math.floor(x + zz) % 3) + 1], { s = false })
	VW.box(z, name .. "_CanopyMid", x, 201 + 6 * s + 3, zz, 6 * s, 2, 6 * s, "leafO", { s = false })
	VW.box(z, name .. "_CanopyTop", x, 201 + 6 * s + 5, zz, 4 * s, 2, 4 * s, "leafY", { s = false })
	VW.box(z, name .. "_CanopyCap", x, 201 + 6 * s + 6.5, zz, 2 * s, 1, 2 * s, "leafR", { s = false })
end
function VW.verify(zoneName, required, openings)
	local zone = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild(zoneName)
	if not zone then return "MISSING " .. zoneName end
	local r = { parts = 0, lights = 0, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, missingAttr = {}, buried = {}, sealed = {}, cameraPoint = false }
	local solids = {}
	local function inside(pt, s)
		local rel, h = s.CFrame:PointToObjectSpace(pt), s.Size / 2
		return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
	end
	for _, i in ipairs(zone:GetDescendants()) do
		if i.Name == i.ClassName then table.insert(r.defaultNames, i:GetFullName()) end
		if i:IsA("BasePart") then
			r.parts += 1
			if not i.Anchored then table.insert(r.unanchored, i:GetFullName()) end
			local s = { i.Size.X, i.Size.Y, i.Size.Z }; table.sort(s)
			if i.CanCollide then
				if s[1] < 1 then table.insert(r.thinSolid, i:GetFullName()) end
				table.insert(solids, i)
			elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(i) == 0 and i.Transparency < 1 then
				table.insert(r.phantomSlab, i:GetFullName())
			end
			for tag, attrs in pairs(required) do
				for _, a in ipairs(attrs) do
					if CS:HasTag(i, tag) and i:GetAttribute(a) == nil then table.insert(r.missingAttr, i:GetFullName() .. " lacks " .. a) end
				end
			end
			if CS:HasTag(i, "CameraPoint") then r.cameraPoint = true end
		elseif i:IsA("Light") then r.lights += 1 end
	end
	for _, i in ipairs(zone:GetDescendants()) do
		if i:IsA("BasePart") and not i.CanCollide and #CS:GetTags(i) > 0 then
			for _, s in ipairs(solids) do if inside(i.Position, s) then table.insert(r.buried, i:GetFullName() .. " in " .. s.Name) end end
		end
	end
	for name, c in pairs(openings or {}) do
		for _, s in ipairs(solids) do if inside(c, s) then table.insert(r.sealed, name .. " by " .. s.Name) end end
	end
	return game:GetService("HttpService"):JSONEncode(r)
end
return "VW installed " .. tostring(Color3.fromHex("#7FA34A"))
