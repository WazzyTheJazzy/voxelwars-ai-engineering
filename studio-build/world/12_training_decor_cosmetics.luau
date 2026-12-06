-- VoxelWars hub replay chunk C: TrainingYard, Decor, ServerStorage.Cosmetics (first-build geometry; 20_fix_round1.luau moves trees afterwards).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local CS = game:GetService("CollectionService")
local ns = { s = false }

local function fenceRun(zone, prefix, x1, z1, x2, z2, step, y)
	local len = math.max(math.abs(x2 - x1), math.abs(z2 - z1))
	local n = math.max(1, math.floor(len / step + 0.5))
	for i = 0, n do
		local t = i / n
		VW.box(zone, prefix .. "_Post" .. i, x1 + (x2 - x1) * t, 203.75, z1 + (z2 - z1) * t, 1.2, 4.5, 1.2, "dwood", y)
	end
	local alongX = math.abs(x2 - x1) > math.abs(z2 - z1)
	local cx, cz = (x1 + x2) / 2, (z1 + z2) / 2
	for r, ry in ipairs({ 202.8, 204.4 }) do
		VW.box(zone, prefix .. "_Rail" .. r, cx, ry, cz, alongX and len or 1, 1, alongX and 1 or len, "plank", y)
	end
end

do -- TrainingYard
	local z = VW.zone("TrainingYard")
	VW.box(z, "YardFloor", 60, 201.25, -54, 40, 0.5, 36, "dirt")
	fenceRun(z, "FenceN", 40.6, -71.4, 79.4, -71.4, 8, nil)
	fenceRun(z, "FenceE", 79.4, -71.4, 79.4, -36.6, 8, nil)
	fenceRun(z, "FenceS", 40.6, -36.6, 79.4, -36.6, 8, nil)
	fenceRun(z, "FenceW", 40.6, -71.4, 40.6, -49, 8, nil)
	VW.box(z, "GatePostN", 41, 207.5, -47, 1.5, 12, 1.5, "dwood")
	VW.box(z, "GatePostS", 41, 207.5, -37, 1.5, 12, 1.5, "dwood")
	VW.box(z, "GateBeam", 41, 213, -42, 1.5, 1.5, 12, "dwood", ns)
	VW.sign(VW.box(z, "YardSign", 40.2, 211, -42, 0.8, 2.5, 10, "#C9462C", ns), Enum.NormalId.Left, "TRAINING YARD", 70)
	for i, p in ipairs({ { 52, -62 }, { 68, -62 }, { 52, -48 }, { 68, -48 } }) do
		local m = Instance.new("Model"); m.Name = "Dummy_" .. i; m:SetAttribute("TrainingDummy", true); m.Parent = z
		CS:AddTag(m, "TrainingDummy")
		local x, zz = p[1], p[2]
		VW.box(z, "Base", x, 202, zz, 3, 1, 3, "dwood", { parent = m })
		VW.box(z, "Post", x, 204.5, zz, 1, 4, 1, "plank", { parent = m })
		VW.box(z, "Arms", x, 205.4, zz, 1, 1, 5, "cream", { parent = m, s = false })
		VW.box(z, "Head", x, 207.3, zz, 1.6, 1.6, 1.6, "cream", { parent = m, s = false })
		VW.box(z, "TargetRing", x - 0.7, 204.3, zz, 0.4, 2.4, 2.4, "#C9462C", { parent = m, s = false })
		VW.box(z, "TargetCenter", x - 0.95, 204.3, zz, 0.2, 1.2, 1.2, "cream", { parent = m, s = false })
		VW.box(z, "HitBox", x, 204.5, zz, 3, 6, 3, "#FFFFFF", { parent = m, s = false, t = 1 })
	end
	for i, p in ipairs({ { 76, -42 }, { 76, -66 }, { 44, -68 }, { 62, -41 } }) do VW.box(z, "HayBale_" .. i, p[1], 202.5, p[2], 3, 2, 2, "#E8B13A", ns) end
	VW.cam(z, "TrainingYard", 20, 214, -42, 60, 204, -54, 70)
end

do -- Decor
	local d = VW.zone("Decor")
	local trees = { { -77, -38 }, { -67, -38 }, { -76, 36 }, { -36, -44 }, { 76, 4 }, { 76, -32 }, { -20, -44 }, { 20, -44 }, { -76, 68 }, { 76, 68 } }
	for i, t in ipairs(trees) do VW.tree(d, "AutumnTree_" .. i, t[1], t[2], 1) end
	for i, p in ipairs({ { -76, 44 }, { -77, 52 }, { -74, 64 }, { -30, 64 }, { -8, 66 }, { 8, 66 }, { 30, 64 }, { 76, 50 }, { 77, 60 }, { -32, -42 }, { -10, -42 }, { 12, -44 }, { 72, -31 }, { 72, 6 } }) do
		VW.box(d, "Pumpkin_" .. i, p[1], 202, p[2], 2, 2, 2, "#E07A2E", ns)
		VW.box(d, "PumpkinStem_" .. i, p[1], 203.2, p[2], 0.5, 0.5, 0.5, "#4A6B2A", ns)
	end
	for i, p in ipairs({ { -30, 24 }, { -30, -12 }, { -30, -30 }, { 44, -32 }, { 60, -32 }, { 60, 4 }, { -10, -38 }, { 10, -30 } }) do
		VW.box(d, "LeafPile_" .. i .. "a", p[1], 201.25, p[2], 3.4, 0.5, 3.4, "leafO", ns)
		VW.box(d, "LeafPile_" .. i .. "b", p[1], 201.75, p[2], 2.4, 0.5, 2.4, "leafR", ns)
		VW.box(d, "LeafPile_" .. i .. "c", p[1], 202.2, p[2], 1.4, 0.4, 1.4, "leafY", ns)
	end
	for i, p in ipairs({ { -37, 24 }, { -37, -10 }, { -22, 60 }, { 22, 60 }, { -36, 64 }, { 36, 64 }, { -14, -40 }, { 14, -38 } }) do
		VW.box(d, "Bush_" .. i .. "a", p[1], 202, p[2], 3, 2, 3, "leafO", ns)
		VW.box(d, "Bush_" .. i .. "b", p[1], 203.2, p[2], 1.8, 1, 1.8, "leafY", ns)
	end
	fenceRun(d, "EdgeFenceWG", -78.5, -40, -78.5, -17, 8, ns)
	fenceRun(d, "EdgeFenceWS", -78.5, 34, -78.5, 70, 9, ns)
	fenceRun(d, "EdgeFenceS", -38, 70.5, 38, 70.5, 9.5, ns)
	fenceRun(d, "EdgeFenceES", 78.5, 40, 78.5, 70, 10, ns)
	VW.cam(d, "Decor", 0, 250, 100, 0, 205, 10, 75)
end

do -- ServerStorage.Cosmetics (needs workspace for UnionAsync; temp folder is destroyed)
	local SS = game:GetService("ServerStorage")
	local root = SS:FindFirstChild("Cosmetics") or Instance.new("Folder"); root.Name = "Cosmetics"; root.Parent = SS
	local function sub(n) local f = root:FindFirstChild(n) or Instance.new("Folder"); f.Name = n; f.Parent = root; return f end
	local headF, capeF = sub("Head"), sub("Cape")
	local temp = Instance.new("Folder"); temp.Name = "VW_Temp"; temp.Parent = workspace
	local function P(x, y, z, sx, sy, sz, hex, neon)
		local p = Instance.new("Part"); p.Name = "Voxel"; p.Anchored = true; p.CanCollide = false; p.Size = Vector3.new(sx, sy, sz)
		p.CFrame = CFrame.new(x, 300 + y, z); p.Color = Color3.fromHex(hex); p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = temp
		return p
	end
	local function finishHead(id, parts, attachY, neon)
		local old = headF:FindFirstChild(id); if old then old:Destroy() end
		local m = Instance.new("Model"); m.Name = id
		local ok, u = pcall(function() return parts[1]:UnionAsync({ table.unpack(parts, 2) }) end)
		local handle
		if ok and u then
			u.Name = "Handle"; u.UsePartColor = false; u.Anchored = true; u.CanCollide = false
			if neon then u.Material = Enum.Material.Neon end
			handle = u; u.Parent = m
		else
			parts[1].Name = "Handle"; parts[1].Parent = m; handle = parts[1]
			if parts[2] then parts[2].Name = "Accent"; parts[2].Parent = m end
		end
		for _, p in ipairs(parts) do if p.Parent == temp then p:Destroy() end end
		m.PrimaryPart = handle
		m:SetAttribute("Slot", "Head"); m:SetAttribute("AttachPart", "Head")
		m:SetAttribute("AttachOffset", CFrame.new(0, attachY + handle.Size.Y / 2, 0))
		m.Parent = headF
	end
	finishHead("Head_PumpkinHat", { P(0, 0.5, 0, 2, 1, 2, "#E07A2E"), P(0, 1.25, 0, 1.5, 0.5, 1.5, "#C9621F"), P(0, 1.75, 0, 0.5, 0.5, 0.5, "#4A6B2A"), P(0, 0.25, -1.01, 1, 0.5, 0.1, "#8A3E12") }, 0.4)
	finishHead("Head_Beanie", { P(0, 0.25, 0, 2, 0.5, 2, "#EFE3C8"), P(0, 0.75, 0, 1.8, 0.5, 1.8, "#C9462C"), P(0, 1.25, 0, 1.2, 0.5, 1.2, "#C9462C"), P(0, 1.75, 0, 0.5, 0.5, 0.5, "#E8B13A") }, 0.4)
	finishHead("Head_KnightHelm", { P(0, 0.75, 0, 2.2, 1.5, 2.2, "#D8D8D8"), P(0, 1.75, 0, 1.6, 0.5, 1.6, "#B8B8C0"), P(0, 0.5, -1.1, 1.5, 0.4, 0.3, "#3A3A42"), P(0, 2.25, 0, 0.5, 1, 1.5, "#C9462C") }, 0.3)
	finishHead("Head_Crown", { P(0, 0.25, 0, 2, 0.5, 2, "#FFC83D"), P(0.75, 0.9, 0.75, 0.5, 0.8, 0.5, "#FFC83D"), P(-0.75, 0.9, 0.75, 0.5, 0.8, 0.5, "#FFC83D"), P(0.75, 0.9, -0.75, 0.5, 0.8, 0.5, "#FFC83D"), P(-0.75, 0.9, -0.75, 0.5, 0.8, 0.5, "#FFC83D"), P(0, 0.9, -0.75, 0.5, 0.6, 0.5, "#B26CFF") }, 0.45)
	finishHead("Head_FlameHalo", { P(0, 0.15, -1, 2.5, 0.3, 0.5, "#FF7A2E", true), P(0, 0.15, 1, 2.5, 0.3, 0.5, "#FF7A2E", true), P(-1, 0.15, 0, 0.5, 0.3, 1.5, "#FF7A2E", true), P(1, 0.15, 0, 0.5, 0.3, 1.5, "#FF7A2E", true),
		P(-1, 0.7, -1, 0.5, 0.8, 0.5, "#FFC83D", true), P(1, 0.7, -1, 0.5, 0.8, 0.5, "#FFC83D", true), P(-1, 0.7, 1, 0.5, 0.8, 0.5, "#FFC83D", true), P(1, 0.7, 1, 0.5, 0.8, 0.5, "#FFC83D", true) }, 0.9, true)
	local capes = { { "Cape_Red", "#C9462C", "#8A2E1C", false }, { "Cape_Autumn", "#E07A2E", "#E8B13A", false }, { "Cape_Knight", "#5E5E66", "#D8D8D8", false },
		{ "Cape_Emerald", "#3CCB6A", "#1E7A44", false }, { "Cape_Phoenix", "#FF5A2E", "#FFC83D", true }, { "Cape_Starfall", "#2A2A55", "#B26CFF", true } }
	for _, c in ipairs(capes) do
		local old = capeF:FindFirstChild(c[1]); if old then old:Destroy() end
		local m = Instance.new("Model"); m.Name = c[1]
		local h = P(0, 0, 0, 2, 3, 0.5, c[2]); h.Name = "Handle"; h.Parent = m
		local t = P(0, 1.75, -0.15, 2.2, 0.5, 0.8, c[3], c[4]); t.Name = "Trim"; t.Parent = m
		m.PrimaryPart = h
		m:SetAttribute("Slot", "Cape"); m:SetAttribute("AttachPart", "UpperTorso")
		m:SetAttribute("AttachOffset", CFrame.new(0, -0.7, 0.8))
		m.Parent = capeF
	end
	temp:Destroy()
end
return "chunk C done"
