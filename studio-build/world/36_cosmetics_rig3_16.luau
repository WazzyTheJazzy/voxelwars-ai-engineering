-- W1: ServerStorage.Cosmetics re-authored on the 3/16-stud grid (1 px = 0.1875 stud) for the 6-stud blocky character.
-- Head = 8 px (1.5 studs) cube, centre 5.25, top 6.0. Torso 8x12x4 px (1.5 x 2.25 x 0.75), centre 3.375.
-- Hats: AttachPart "Head", AttachOffset = handle-relative CFrame so the hat base sits 0.05 stud above the head top (+ a lift for floating halos).
-- Capes: Handle 10x16x1 px = 1.875 x 3.0 x 0.1875, AttachPart "Torso", AttachOffset CFrame(0, -0.375, 0.47) (top of cape at torso top, behind the back; the CapeJoint Motor6D uses the Config C0/C1 rows).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local SS = game:GetService("ServerStorage")
local PX = 0.1875
local root = SS:FindFirstChild("Cosmetics") or Instance.new("Folder"); root.Name = "Cosmetics"; root.Parent = SS
local function sub(n) local f = root:FindFirstChild(n) or Instance.new("Folder"); f.Name = n; f.Parent = root; return f end
local headF, capeF = sub("Head"), sub("Cape")
local temp = Instance.new("Folder"); temp.Name = "VW_Temp"; temp.Parent = workspace
local BASE = 300
-- px-space voxel: centre (x, y above hat base, z), size (w, h, d), hex
local function V(x, y, z, w, h, d, hex, neon)
	local p = Instance.new("Part"); p.Name = "Voxel"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Size = Vector3.new(w * PX, h * PX, d * PX)
	p.CFrame = CFrame.new(x * PX, BASE + y * PX, z * PX)
	p.Color = Color3.fromHex(hex); p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = temp
	return p
end
local report = {}
local function finishHat(id, parts, liftPx, neon)
	local old = headF:FindFirstChild(id); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = id
	local ok, u = pcall(function() return parts[1]:UnionAsync({ table.unpack(parts, 2) }) end)
	local handle
	if ok and u then
		u.Name = "Handle"; u.UsePartColor = false; u.Anchored = true; u.CanCollide = false; u.CanQuery = false; u.CastShadow = false
		if neon then u.Material = Enum.Material.Neon end
		handle = u; u.Parent = m
	else
		parts[1].Name = "Handle"; parts[1].Parent = m; handle = parts[1]
		for i = 2, #parts do parts[i].Name = "Accent" .. (i - 1); parts[i].Parent = m end
	end
	for _, p in ipairs(parts) do if p.Parent == temp then p:Destroy() end end
	m.PrimaryPart = handle
	local c = handle.Position
	m:SetAttribute("Slot", "Head"); m:SetAttribute("AttachPart", "Head")
	-- handle centre relative to the Head centre: head half 0.75 + 0.05 gap + lift + (handle centre above hat base)
	m:SetAttribute("AttachOffset", CFrame.new(c.X, 0.75 + 0.05 + liftPx * PX + (c.Y - BASE), c.Z))
	m.Parent = headF
	report[#report + 1] = string.format("%s union=%s size=(%.4g,%.4g,%.4g) centreY=%.4f", id, tostring(ok and u ~= nil), handle.Size.X, handle.Size.Y, handle.Size.Z, c.Y - BASE)
end

finishHat("Head_PumpkinHat", { V(0, 2.5, 0, 10, 5, 10, "#E07A2E"), V(0, 5.5, 0, 8, 1, 8, "#C9621F"), V(0, 7, 0, 2, 2, 2, "#4A6B2A"), V(0, 2.5, -5.5, 4, 2, 1, "#8A3E12") }, 0)
finishHat("Head_Beanie", { V(0, 1, 0, 10, 2, 10, "#EFE3C8"), V(0, 3, 0, 9, 2, 9, "#C9462C"), V(0, 4.5, 0, 7, 1, 7, "#C9462C"), V(0, 6.5, 0, 3, 3, 3, "#E8B13A") }, 0)
finishHat("Head_KnightHelm", { V(0, 3, 0, 10, 6, 10, "#D8D8D8"), V(0, 6.5, 0, 8, 1, 8, "#B8B8C0"), V(0, 2, -5.5, 6, 2, 1, "#B8B8C0"), V(0, 3.5, -5.5, 6, 1, 1, "#3A3A42"), V(0, 8.5, 0, 2, 3, 8, "#C9462C") }, 0)
finishHat("Head_Crown", { V(0, 1, 0, 10, 2, 10, "#FFC83D"), V(-4, 3.5, -4, 2, 3, 2, "#FFC83D"), V(4, 3.5, -4, 2, 3, 2, "#FFC83D"), V(-4, 3.5, 4, 2, 3, 2, "#FFC83D"), V(4, 3.5, 4, 2, 3, 2, "#FFC83D"), V(0, 3, -4, 2, 2, 2, "#B26CFF") }, 0)
finishHat("Head_FlameHalo", { V(0, 0.5, -4, 12, 1, 2, "#FF7A2E", true), V(0, 0.5, 4, 12, 1, 2, "#FF7A2E", true), V(-5, 0.5, 0, 2, 1, 6, "#FF7A2E", true), V(5, 0.5, 0, 2, 1, 6, "#FF7A2E", true),
	V(-5, 3, -4, 2, 4, 2, "#FFC83D", true), V(5, 3, -4, 2, 4, 2, "#FFC83D", true), V(-5, 3, 4, 2, 4, 2, "#FFC83D", true), V(5, 3, 4, 2, 4, 2, "#FFC83D", true), V(0, 2.5, -4, 2, 3, 2, "#FFC83D", true) }, 3, true)

local capes = { { "Cape_Red", "#C9462C", "#8A2E1C", false }, { "Cape_Autumn", "#E07A2E", "#E8B13A", false }, { "Cape_Knight", "#5E5E66", "#D8D8D8", false },
	{ "Cape_Emerald", "#3CCB6A", "#1E7A44", false }, { "Cape_Phoenix", "#FF5A2E", "#FFC83D", true }, { "Cape_Starfall", "#2A2A55", "#B26CFF", true } }
for _, c in ipairs(capes) do
	local old = capeF:FindFirstChild(c[1]); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = c[1]
	local h = V(0, 0, 0, 10, 16, 1, c[2]); h.Name = "Handle"; h.CFrame = CFrame.new(0, BASE, 0); h.Parent = m
	local t = V(0, 0, 0, 10, 2, 2, c[3], c[4]); t.Name = "Trim"; t.CFrame = CFrame.new(0, BASE - 7 * PX, 0); t.Parent = m
	m.PrimaryPart = h
	m:SetAttribute("Slot", "Cape"); m:SetAttribute("AttachPart", "Torso")
	m:SetAttribute("AttachOffset", CFrame.new(0, -0.375, 0.47))
	m.Parent = capeF
end
temp:Destroy()
return table.concat(report, "\n") .. "\nheads=" .. #headF:GetChildren() .. " capes=" .. #capeF:GetChildren()
