assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 follow-up, chunk 14b (read-only, run in its own call after chunk 14): verifies BannerPanel in ServerStorage.Templates.Venues.stadium.
-- Checks: BaseParts = 6; bounding box (AABB and Model:GetBoundingBox) inside x +-11.5, y -0.5..18.5, z -2.5..2.5; the A2 set on all 6 parts; Material, Color, size, Decal id,
-- Decal face numerically +Z (also after PivotTo of a clone); the panel against the real banner geometry (EditableMesh ray scan across the panel: no banner surface may lie inside
-- the panel's thickness, the banner plane must be behind its back face, whatever stands in front of it must be in front of its front face); the typed preload status of the image;
-- and that the other 10 instances of the template are unchanged (signature taken before chunk 14: a0da4dabc903888c over class, name, CFrame, size, material, colour, flags, ids, light settings).
local AssetService = game:GetService("AssetService")
local ContentProvider = game:GetService("ContentProvider")
local tpl = game:GetService("ServerStorage").Templates.Venues.stadium
local fails, out = {}, {}
local function fail(m) fails[#fails + 1] = m end

-- 1. part count and names
local parts = {}
for _, d in ipairs(tpl:GetDescendants()) do
	if d:IsA("BasePart") then parts[#parts + 1] = d end
end
local names = {}
for _, p in ipairs(parts) do names[#names + 1] = p.Name end
table.sort(names)
out[#out + 1] = string.format("BaseParts %d: %s", #parts, table.concat(names, ", "))
if #parts ~= 6 then fail("BaseParts " .. #parts .. " want 6") end

-- 2. bounding box
local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
for _, p in ipairs(parts) do
	local h = p.Size / 2
	for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		local c = p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
		mn = Vector3.new(math.min(mn.X, c.X), math.min(mn.Y, c.Y), math.min(mn.Z, c.Z))
		mx = Vector3.new(math.max(mx.X, c.X), math.max(mx.Y, c.Y), math.max(mx.Z, c.Z))
	end end end
end
local bbCF, bbSize = tpl:GetBoundingBox()
local bmn, bmx = bbCF.Position - bbSize / 2, bbCF.Position + bbSize / 2
out[#out + 1] = string.format("AABB x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f ; GetBoundingBox x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f", mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z, bmn.X, bmx.X, bmn.Y, bmx.Y, bmn.Z, bmx.Z)
if mn.X < -11.5 or mx.X > 11.5 or mn.Y < -0.5 or mx.Y > 18.5 or mn.Z < -2.5 or mx.Z > 2.5 then fail("AABB outside the A3 item 6 limits") end
if bmn.X < -11.5 or bmx.X > 11.5 or bmn.Y < -0.5 or bmx.Y > 18.5 or bmn.Z < -2.5 or bmx.Z > 2.5 then fail("GetBoundingBox outside the A3 item 6 limits") end

-- 3. A2 on all six parts
for _, p in ipairs(parts) do
	if not p.Anchored or p.CanCollide or p.CanQuery or p.CanTouch or p.CastShadow then fail(p.Name .. " lacks the A2 set") end
end

-- 4. the panel itself
local panel = tpl:FindFirstChild("BannerPanel")
if not (panel and panel.ClassName == "Part") then fail("BannerPanel missing or not a Part") else
	local decal = panel:FindFirstChild("Banner")
	if panel.Material ~= Enum.Material.SmoothPlastic then fail("BannerPanel Material " .. tostring(panel.Material)) end
	if panel.Color ~= Color3.fromRGB(28, 18, 54) then fail("BannerPanel Color " .. tostring(panel.Color)) end
	if panel.Transparency ~= 0 then fail("BannerPanel Transparency " .. panel.Transparency) end
	if not (decal and decal:IsA("Decal")) then fail("Decal Banner missing") else
		if decal.Texture ~= "rbxassetid://121345486595023" then fail("Decal Texture " .. decal.Texture) end
		if decal.Face ~= Enum.NormalId.Back then fail("Decal Face " .. tostring(decal.Face)) end
		local dir = panel.CFrame:VectorToWorldSpace(Vector3.FromNormalId(decal.Face))
		out[#out + 1] = string.format("Decal Banner: %s, Face %s -> template direction %s (dot +Z = %.4f)", decal.Texture, tostring(decal.Face), tostring(dir), dir:Dot(Vector3.zAxis))
		if dir:Dot(Vector3.zAxis) < 0.9999 then fail("Decal face does not point +Z") end
		-- after placing a clone with PivotTo (the pivot is the identity, so the face must still point +Z)
		local clone = tpl:Clone()
		clone.Parent = workspace
		clone:PivotTo(CFrame.new(5, 6, 7))
		local cp = clone.BannerPanel
		local cdir = cp.CFrame:VectorToWorldSpace(Vector3.FromNormalId(cp.Banner.Face))
		clone:Destroy()
		out[#out + 1] = string.format("after PivotTo(CFrame.new(5, 6, 7)) the decal face direction is %s", tostring(cdir))
		if cdir:Dot(Vector3.zAxis) < 0.9999 then fail("Decal face does not point +Z after PivotTo") end
	end
	out[#out + 1] = string.format("BannerPanel: size (%.3f, %.3f, %.3f) at (%.3f, %.3f, %.3f); x %.3f..%.3f, y %.3f..%.3f, z %.3f..%.3f (back face z %.3f, front face z %.3f)",
		panel.Size.X, panel.Size.Y, panel.Size.Z, panel.Position.X, panel.Position.Y, panel.Position.Z,
		panel.Position.X - panel.Size.X / 2, panel.Position.X + panel.Size.X / 2, panel.Position.Y - panel.Size.Y / 2, panel.Position.Y + panel.Size.Y / 2,
		panel.Position.Z - panel.Size.Z / 2, panel.Position.Z + panel.Size.Z / 2, panel.Position.Z - panel.Size.Z / 2, panel.Position.Z + panel.Size.Z / 2)

	-- 5. the panel against the real banner geometry: scan the Shell mesh across the panel's area
	local shell = tpl.Shell
	local em = AssetService:CreateEditableMeshAsync(Content.fromUri(shell.MeshId))
	local sc = shell.Size / shell.MeshSize
	local hy, hz = shell.Size.Y / 2, shell.Size.Z / 2
	local backZ, frontZ = panel.Position.Z - panel.Size.Z / 2, panel.Position.Z + panel.Size.Z / 2
	local behind, inside, ahead, miss = 0, 0, 0, 0
	local bz_min, bz_max = math.huge, -math.huge
	local af_min = math.huge
	local insideAt = {}
	local x0, x1 = panel.Position.X - panel.Size.X / 2, panel.Position.X + panel.Size.X / 2
	local y0, y1 = panel.Position.Y - panel.Size.Y / 2, panel.Position.Y + panel.Size.Y / 2
	local nx, ny = 120, 80
	for xi = 0, nx do
		for yi = 0, ny do
			local xt, yt = x0 + (x1 - x0) * xi / nx, y0 + (y1 - y0) * yi / ny
			-- template point (xt, yt) -> part-local (x = -(xt - shell.X), y = yt - shell.Y) for the 180 deg turn about Y
			local lx, ly = -(xt - shell.Position.X), yt - shell.Position.Y
			local face, pos = em:RaycastLocal(Vector3.new(lx / sc.X, ly / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (shell.Size.Z + 2) / sc.Z))
			if not face then
				miss += 1
			else
				local zt = shell.Position.Z - pos.Z * sc.Z -- template z of the first surface seen from +Z
				if zt <= backZ - 1e-6 then
					behind += 1
					bz_min, bz_max = math.min(bz_min, zt), math.max(bz_max, zt)
				elseif zt >= frontZ + 1e-6 then
					ahead += 1
					af_min = math.min(af_min, zt - frontZ)
				else
					inside += 1
					if #insideAt < 5 then insideAt[#insideAt + 1] = string.format("(%.2f, %.2f) z %.3f", xt, yt, zt) end
				end
			end
		end
	end
	em:Destroy()
	local total = (nx + 1) * (ny + 1)
	out[#out + 1] = string.format("scan of the Shell across the panel (%d rays): banner surface behind the panel's back face %d (z %.3f..%.3f), things in front of the front face %d (nearest %.3f in front), inside the panel slab %d, miss %d",
		total, behind, bz_min, bz_max, ahead, af_min, inside, miss)
	if inside > 0 then fail("Shell geometry inside the panel slab at " .. table.concat(insideAt, "; ")) end
	if behind == 0 then fail("no banner surface behind the panel") end

	-- coverage of the opening measured by chunk 14a: x -8.38..8.38, y 1.42..12.36
	if x0 > -8.38 or x1 < 8.38 or y0 > 1.42 or y1 < 12.36 then fail("panel does not cover the measured opening") end
	out[#out + 1] = string.format("opening (14a) x -8.38..8.38, y 1.42..12.36 covered with %.3f / %.3f margin left/right and %.3f / %.3f bottom/top; panel aspect %.3f vs image 1.488 (%.1f %% stretch)", -8.38 - x0, x1 - 8.38, 1.42 - y0, y1 - 12.36, panel.Size.X / panel.Size.Y, ((panel.Size.X / panel.Size.Y) / (1024 / 688) - 1) * 100)
end

-- 6. the typed preload status of the image
local label = Instance.new("ImageLabel")
label.Image = "rbxassetid://121345486595023"
local status = "no callback"
local ok, err = pcall(function()
	ContentProvider:PreloadAsync({ label }, function(contentId, st) status = tostring(st) .. " for " .. contentId end)
end)
label:Destroy()
out[#out + 1] = "typed PreloadAsync (ImageLabel): " .. (ok and status or ("error " .. tostring(err)))

-- 7. everything else in the template is unchanged
local function f(n) return string.format("%.6f", n) end
local function sig(inst)
	local s = inst.ClassName .. ":" .. inst.Name
	if inst:IsA("BasePart") then
		local c = { inst.CFrame:GetComponents() }
		for i = 1, 12 do s ..= "," .. f(c[i]) end
		s ..= string.format(",S%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s", f(inst.Size.X) .. "x" .. f(inst.Size.Y) .. "x" .. f(inst.Size.Z), tostring(inst.Material), inst.Color:ToHex(), tostring(inst.Anchored), tostring(inst.CanCollide), tostring(inst.CanQuery), tostring(inst.CanTouch), tostring(inst.CastShadow), f(inst.Transparency), tostring(inst.MaterialVariant), f(inst.PivotOffset.Position.Magnitude))
		if inst:IsA("MeshPart") then s ..= "," .. inst.MeshId .. "," .. inst.TextureID .. "," .. tostring(inst.CollisionFidelity) .. "," .. tostring(inst.RenderFidelity) .. "," .. tostring(inst.DoubleSided) end
	elseif inst:IsA("Light") then
		s ..= string.format(",R%s,B%s,%s,%s,%s", f(inst.Range), f(inst.Brightness), inst.Color:ToHex(), tostring(inst.Enabled), tostring(inst.Shadows))
		if inst:IsA("SpotLight") then s ..= "," .. f(inst.Angle) .. "," .. tostring(inst.Face) end
	elseif inst:IsA("SurfaceAppearance") then
		s ..= "," .. inst.ColorMap .. "," .. inst.NormalMap .. "," .. inst.RoughnessMap .. "," .. inst.MetalnessMap
	end
	return s
end
local lines = {}
for _, d in ipairs(tpl:GetDescendants()) do
	if d.Name ~= "BannerPanel" and not (d.Parent and d.Parent.Name == "BannerPanel") then lines[#lines + 1] = sig(d) end
end
table.sort(lines)
local joined = table.concat(lines, "|")
local h1, h2 = 5381, 52711
for i = 1, #joined do
	local b = string.byte(joined, i)
	h1 = (h1 * 33 + b) % 4294967296
	h2 = (h2 * 31 + b * i) % 4294967296
end
local sigStr = string.format("%08x%08x", h1, h2)
out[#out + 1] = string.format("other %d instances: signature %s (before chunk 14: a0da4dabc903888c); PrimaryPart %s; pivot %s; VenueId %s", #lines, sigStr, tostring(tpl.PrimaryPart), tostring(tpl:GetPivot().Position), tostring(tpl:GetAttribute("VenueId")))
if sigStr ~= "a0da4dabc903888c" then fail("the template's other instances changed") end
if #lines ~= 10 then fail("other instance count " .. #lines) end

local ws = {}
for _, c in ipairs(workspace:GetChildren()) do ws[#ws + 1] = c.Name end
table.sort(ws)
out[#out + 1] = "Workspace children: " .. table.concat(ws, ", ")
return table.concat(out, "\n") .. "\nFAILS: " .. (#fails == 0 and "none" or ("\n  " .. table.concat(fails, "\n  ")))
