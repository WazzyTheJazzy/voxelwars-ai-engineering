assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, verify chunk (read-only): ServerStorage.Templates.Venues.<id> and ServerStorage.Templates.Arena against the task table and
-- the architecture (report 06 A2/A3/C2/C3, report 09 RB12/RB13). Run through execute_luau (Edit) in its OWN call, after the templates were moved home
-- (MeshPart.CollisionFidelity can read Default for a frame right after a re-parent). Returns one line per template plus every failure.
local ServerStorage = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local function id(n) return "rbxassetid://" .. n end

-- MeshId, ColorMap, NormalMap, RoughnessMap, MetalnessMap ("" = must be cleared); nil maps = an untextured Neon mesh
local MESH = {
	garage = {
		Shell = { 120526636686901, 96968963657668, 90107769130081, 93226465332608, "" },
		Props = { 75913019868707, 111292501238443, 106251090482592, 93763576339199, 102462605401641 },
		StringBulbs = { 126770565305528 },
	},
	club = {
		Shell = { 77611656363840, 105768943344206, 127445651019793, 120155161153725, "" },
		NeonArch = { 132573994382821 },
	},
	festival = {
		Shell = { 133795973882616, 130837174901331, 90640863856819, 124160060014576, 94841333341866 },
		Flags = { 108701021281525, 87368646654657, 92673000820385, 105543455749862, "" },
		FestoonLights = { 118753059742304 },
	},
	stadium = {
		Shell = { 103629464654716, 90385463600417, 128435204121765, 117286478453678, 133786021426220 },
		LampHousingL = { 92223726123819, 92985129954491, 111348830058284, 85585400681273, 85228472705497 },
		LampHousingR = { 92223726123819, 92985129954491, 111348830058284, 85585400681273, 85228472705497 },
	},
	space = {
		ChromeArch = { 87449725093459, 86908046249951, 75176435471113, 98072371153393, 80202772167170 },
		Planet = { 91760968924484, 114564525535487, 103501430071964, 89959543453243, 107439059574729 },
	},
}
local PARTS = { garage = 3, club = 4, festival = 3, stadium = 6, space = 3 } -- stadium: 5 + BannerPanel (chunk 14, the Game Master's follow-up)
local SOCKETS = { garage = { "StringBulbs", "BulbLight" }, club = { "NeonArch", "BackGlow" }, festival = { "FestoonLights" }, stadium = { "SpotLampL", "SpotLampR" }, space = { "Stars", "Fx_Stars" } }
local PULSE = { garage = { "StringBulbs" }, club = { "NeonArch", "BackGlow" }, festival = { "FestoonLights" }, stadium = { "SpotLampL", "SpotLampR" }, space = {} }
local PLAIN_NEON_PARTS = { BackGlow = true, SpotLampL = true, SpotLampR = true }
-- triangles (glbcheck) per venue: mesh parts as supplied; Parts add 12 (box) each, cylinders about 200 (counted 200)
local TRIS = { garage = 3559 + 1467 + 384, club = 4779 + 560, festival = 4393 + 972 + 540, stadium = 4892 + 2 * 484, space = 4001 + 1458 }

local fails, lines = {}, {}
local function fail(msg) fails[#fails + 1] = msg end

local function checkA2(inst, where)
	if not inst.Anchored then fail(where .. " not Anchored") end
	if inst.CanCollide or inst.CanQuery or inst.CanTouch then fail(where .. " CanCollide/CanQuery/CanTouch not all false") end
	if inst.CastShadow then fail(where .. " CastShadow true") end
	if inst:IsA("MeshPart") then
		if inst.CollisionFidelity ~= Enum.CollisionFidelity.Box then fail(where .. " CollisionFidelity " .. tostring(inst.CollisionFidelity)) end
		if inst.RenderFidelity ~= Enum.RenderFidelity.Automatic then fail(where .. " RenderFidelity " .. tostring(inst.RenderFidelity)) end
		if inst.DoubleSided then fail(where .. " DoubleSided true") end
	end
end

local function checkMaps(part, spec, where)
	if part.MeshId ~= id(spec[1]) then fail(where .. " MeshId " .. part.MeshId) end
	local sa = part:FindFirstChildOfClass("SurfaceAppearance")
	if #spec == 1 then
		if sa then fail(where .. " has a SurfaceAppearance (Neon mesh)") end
		if part.TextureID ~= "" then fail(where .. " TextureID not empty") end
		if part.Material ~= Enum.Material.Neon then fail(where .. " not Neon") end
		return
	end
	if not sa then fail(where .. " no SurfaceAppearance") return end
	local got = { sa.ColorMap, sa.NormalMap, sa.RoughnessMap, sa.MetalnessMap }
	for i = 1, 4 do
		local want = spec[i + 1]
		local wantStr = (want == "") and "" or id(want)
		if got[i] ~= wantStr then fail(where .. " map " .. i .. " is '" .. got[i] .. "' want '" .. wantStr .. "'") end
	end
	if part.TextureID ~= "" then fail(where .. " TextureID not empty") end
end

local function aabb(parts)
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in ipairs(parts) do
		local h = p.Size / 2
		for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
			local c = p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
			mn = Vector3.new(math.min(mn.X, c.X), math.min(mn.Y, c.Y), math.min(mn.Z, c.Z))
			mx = Vector3.new(math.max(mx.X, c.X), math.max(mx.Y, c.Y), math.max(mx.Z, c.Z))
		end end end
	end
	return mn, mx
end

local venues = ServerStorage.Templates.Venues
for _, vid in ipairs({ "garage", "club", "festival", "stadium", "space" }) do
	local m = venues:FindFirstChild(vid)
	if not m then fail(vid .. " missing") continue end
	local where0 = "Venues." .. vid
	if not m:IsA("Model") then fail(where0 .. " not a Model") end
	if m:GetAttribute("VenueId") ~= vid then fail(where0 .. " VenueId " .. tostring(m:GetAttribute("VenueId"))) end
	if not m.PrimaryPart then fail(where0 .. " no PrimaryPart") end
	local pv = m:GetPivot()
	local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = pv:GetComponents()
	if pv.Position.Magnitude > 1e-4 or math.abs(r00 - 1) > 1e-4 or math.abs(r11 - 1) > 1e-4 or math.abs(r22 - 1) > 1e-4 then fail(where0 .. " pivot is not the identity: " .. tostring(pv)) end
	local wp = m.WorldPivot
	if wp.Position.Magnitude > 1e-4 then fail(where0 .. " WorldPivot not at the origin") end
	local baseParts, meshParts, neon = {}, 0, 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			baseParts[#baseParts + 1] = d
			checkA2(d, where0 .. "." .. d.Name)
			if d:IsA("MeshPart") then meshParts += 1 end
			if d.Material == Enum.Material.Neon then neon += 1 end
		elseif d:IsA("LuaSourceContainer") or d:IsA("TextBox") then
			fail(where0 .. " holds a script or TextBox: " .. d.Name)
		end
		if d.Name == d.ClassName and d.ClassName ~= "SurfaceAppearance" then fail(where0 .. " default-named instance " .. d:GetFullName()) end
		if #CS:GetTags(d) > 0 then fail(where0 .. " tagged instance " .. d.Name) end
	end
	if #baseParts ~= PARTS[vid] then fail(where0 .. " BasePart count " .. #baseParts .. " want " .. PARTS[vid]) end
	if #baseParts > 6 then fail(where0 .. " more than 6 BaseParts") end
	for name, spec in pairs(MESH[vid]) do
		local p = m:FindFirstChild(name)
		if not (p and p:IsA("MeshPart")) then fail(where0 .. "." .. name .. " missing or not a MeshPart") else checkMaps(p, spec, where0 .. "." .. name) end
	end
	for _, n in ipairs(SOCKETS[vid]) do
		if not m:FindFirstChild(n, true) then fail(where0 .. " socket " .. n .. " missing") end
	end
	for _, n in ipairs(PULSE[vid]) do
		local p = m:FindFirstChild(n)
		if not p then fail(where0 .. " pulse part " .. n .. " missing") continue end
		if p.Material ~= Enum.Material.Neon then fail(where0 .. "." .. n .. " pulse part not Neon") end
		if p:FindFirstChildOfClass("SurfaceAppearance") then fail(where0 .. "." .. n .. " pulse part has a SurfaceAppearance") end
		if p:IsA("MeshPart") and p.TextureID ~= "" then fail(where0 .. "." .. n .. " TextureID not empty") end
		if PLAIN_NEON_PARTS[n] and p.ClassName ~= "Part" then fail(where0 .. "." .. n .. " must be ClassName Part, is " .. p.ClassName) end
	end
	local mn, mx = aabb(baseParts)
	if mn.X < -11.5 or mx.X > 11.5 or mn.Y < -0.5 or mx.Y > 18.5 or mn.Z < -2.5 or mx.Z > 2.5 then fail(where0 .. " bounding box outside x +-11.5, y -0.5..18.5, z -2.5..2.5") end
	local bbCF, bbSize = m:GetBoundingBox()
	lines[#lines + 1] = string.format("%s: %d BaseParts (%d MeshParts, %d Neon), AABB x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f, GetBoundingBox centre (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f), tris %d (+Parts), VenueId=%s",
		vid, #baseParts, meshParts, neon, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z, bbCF.X, bbCF.Y, bbCF.Z, bbSize.X, bbSize.Y, bbSize.Z, TRIS[vid], tostring(m:GetAttribute("VenueId")))
end

-- lights
local g = venues.garage.StringBulbs:FindFirstChild("BulbLight")
if not (g and g:IsA("PointLight") and g.Range == 18 and g.Brightness == 2 and g.Color == Color3.fromHex("FFD34D")) then fail("garage BulbLight is not PointLight Range 18 Brightness 2 #FFD34D") end
for _, s in ipairs({ "L", "R" }) do
	local lens = venues.stadium:FindFirstChild("SpotLamp" .. s)
	local sp = lens and lens:FindFirstChildOfClass("SpotLight")
	if not sp then fail("stadium SpotLamp" .. s .. " has no SpotLight") continue end
	local dir = lens.CFrame:VectorToWorldSpace(Vector3.FromNormalId(sp.Face))
	if dir:Dot(Vector3.zAxis) < 0.999 then fail("stadium SpotLight" .. s .. " does not shine toward +Z: " .. tostring(dir)) end
	if lens.Position.Y - lens.Size.Y / 2 < 15.6 then fail("stadium SpotLamp" .. s .. " lens bottom below local y 15.6 (RB12)") end
end
local pl = venues.space.Planet
if pl.Position.Y - pl.Size.Y / 2 < 15.6 then fail("space Planet bottom below local y 15.6 (RB12)") end
local fe = venues.festival.FestoonLights
if fe.Position.Y - fe.Size.Y / 2 < 15.6 then fail("festival FestoonLights bottom below local y 15.6 (RB12)") end
local st = venues.space.Stars
local em = st:FindFirstChild("Fx_Stars")
if not (em and em:IsA("ParticleEmitter") and st.Transparency == 1) then fail("space Stars is not a Transparency 1 Part holding ParticleEmitter Fx_Stars") else
	if em.Texture ~= "rbxasset://textures/particles/sparkles_main.dds" or em.Color.Keypoints[1].Value ~= Color3.fromHex("2EF2FF") or em.Speed.Min ~= 0 or em.Speed.Max ~= 0 or em.Lifetime.Min ~= 10 or em.Lifetime.Max ~= 10 or em.Rate ~= 2 or em.LightEmission ~= 1 then fail("space Fx_Stars properties differ from C2") end
end
local tiles = venues.club.FloorTiles
if tiles.MaterialVariant ~= "ClubDanceTiles" or tiles.Size ~= Vector3.new(22, 0.2, 4) then fail("club FloorTiles size or MaterialVariant wrong") end
local ba = venues.club.BackGlow
if ba.Size ~= Vector3.new(20, 0.5, 0.5) or ba.Color ~= Color3.fromHex("8A5CFF") then fail("club BackGlow size or colour wrong") end
if venues.club.NeonArch.Color ~= Color3.fromHex("FF3DA8") then fail("club NeonArch colour") end
if venues.garage.StringBulbs.Color ~= Color3.fromHex("FFD34D") then fail("garage StringBulbs colour") end
if venues.festival.FestoonLights.Color ~= Color3.fromHex("FFD34D") then fail("festival FestoonLights colour") end
for _, s in ipairs({ "L", "R" }) do
	if venues.stadium["SpotLamp" .. s].Color ~= Color3.fromHex("F2EEFF") then fail("stadium SpotLamp" .. s .. " colour") end
end
if venues.stadium.LampHousingL.MeshId ~= venues.stadium.LampHousingR.MeshId then fail("stadium housings differ in MeshId") end
local bp = venues.stadium:FindFirstChild("BannerPanel")
local bd = bp and bp:FindFirstChild("Banner")
if not (bp and bp.ClassName == "Part" and bp.Material == Enum.Material.SmoothPlastic and bp.Color == Color3.fromRGB(28, 18, 54) and bd and bd:IsA("Decal") and bd.Texture == id(121345486595023) and bd.Face == Enum.NormalId.Back) then
	fail("stadium BannerPanel or its Banner decal (rbxassetid://121345486595023, Face Back) is wrong")
elseif bp.CFrame:VectorToWorldSpace(Vector3.FromNormalId(bd.Face)):Dot(Vector3.zAxis) < 0.9999 then
	fail("stadium Banner decal does not face +Z")
end

-- arena
local arena = ServerStorage.Templates:FindFirstChild("Arena")
if not arena then fail("Templates.Arena missing") else
	local A = {
		Barricade = { "Segment", Vector3.new(8, 3, 1), { 129043945139014, 109225383327177, 96039258199407, 115213571821717, 93461527703832 } },
		SkyHead = { "Head", Vector3.new(1.5, 2, 1.5), { 133543386615991, 90048286179009, 87462409307507, 72333742892331, 132679705441057 } },
		WingTower = { "Tower", nil, { 81748787389214, 78314245943495, 84148490248899, 139289212033985, 75168928365324 } },
	}
	for name, spec in pairs(A) do
		local m = arena:FindFirstChild(name)
		if not (m and m:IsA("Model")) then fail("Arena." .. name .. " missing") continue end
		local p = m:FindFirstChild(spec[1])
		if not (p and p:IsA("MeshPart")) then fail("Arena." .. name .. "." .. spec[1] .. " missing") continue end
		checkMaps(p, spec[3], "Arena." .. name .. "." .. spec[1])
		if spec[2] and (p.Size - spec[2]).Magnitude > 1e-3 then fail("Arena." .. name .. " size " .. tostring(p.Size)) end
		if m.PrimaryPart ~= p then fail("Arena." .. name .. " PrimaryPart") end
		local pv = m:GetPivot()
		local _, _, _, a00, _, _, _, a11, _, _, _, a22 = pv:GetComponents()
		if pv.Position.Magnitude > 1e-4 or math.abs(a00 - 1) > 1e-4 or math.abs(a11 - 1) > 1e-4 or math.abs(a22 - 1) > 1e-4 then fail("Arena." .. name .. " pivot is not the identity (position and rotation): " .. tostring(pv)) end
		local count = 0
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then count += 1; checkA2(d, "Arena." .. name .. "." .. d.Name) end
			if d:IsA("LuaSourceContainer") then fail("Arena." .. name .. " holds a script") end
		end
		lines[#lines + 1] = string.format("Arena.%s: %d BaseParts, %s size %.3f x %.3f x %.3f, pivot ok", name, count, p.Name, p.Size.X, p.Size.Y, p.Size.Z)
	end
	local sky = arena.SkyHead.Head:FindFirstChild("Sky")
	if not (sky and sky:IsA("Attachment")) then fail("SkyHead Attachment Sky missing") else
		local wp = arena.SkyHead.Head.CFrame:PointToWorldSpace(sky.Position)
		lines[#lines + 1] = string.format("SkyHead Sky attachment at template offset (%.3f, %.3f, %.3f) (lens centre, front +Z)", wp.X, wp.Y, wp.Z)
	end
	local wl = arena.WingTower:FindFirstChild("WingLights")
	if not (wl and wl.ClassName == "Part" and wl.Material == Enum.Material.Neon and wl:FindFirstChildOfClass("PointLight")) then fail("WingTower WingLights is not a Neon Part with a PointLight") else
		local pl2 = wl:FindFirstChildOfClass("PointLight")
		checkA2(wl, "Arena.WingTower.WingLights")
		lines[#lines + 1] = string.format("WingLights Part %.2f x %.2f x %.2f at (%.2f, %.2f, %.2f), %s Range %d Brightness %.1f %s", wl.Size.X, wl.Size.Y, wl.Size.Z, wl.Position.X, wl.Position.Y, wl.Position.Z, pl2.Name, pl2.Range, pl2.Brightness, tostring(pl2.Color))
	end
	local T = { Lattice = { 92324961338027, 2, 2 }, CrowdStrip1 = { 77098755812735, 8, 5 }, CrowdStrip2 = { 137370241017497, 8, 5 } }
	for name, t in pairs(T) do
		local x = arena:FindFirstChild(name)
		if not (x and x:IsA("Texture")) then fail("Arena." .. name .. " is not a Texture") continue end
		if x.Texture ~= id(t[1]) or x.StudsPerTileU ~= t[2] or x.StudsPerTileV ~= t[3] then fail("Arena." .. name .. " texture or tile size wrong") end
		lines[#lines + 1] = string.format("Arena.%s Texture %s StudsPerTile %dx%d", name, x.Texture, x.StudsPerTileU, x.StudsPerTileV)
	end
end
-- anywhere a Script slipped in
for _, d in ipairs(ServerStorage.Templates:GetDescendants()) do
	if (d:IsA("LuaSourceContainer")) and (d:IsDescendantOf(venues) or d:IsDescendantOf(arena)) then fail("script in templates: " .. d:GetFullName()) end
end

-- the front must stay on +Z when a clone is placed with PivotTo(CFrame.new(x, y, z)) (the pivot is the identity): every MeshPart's LookVector (its native front) is world +Z
local function frontCheck(model, where)
	local c = model:Clone()
	c.Parent = workspace
	c:PivotTo(CFrame.new(5, 6, 7))
	local n = 0
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("MeshPart") then
			n += 1
			if d.CFrame.LookVector:Dot(Vector3.zAxis) < 0.999 then fail(where .. "." .. d.Name .. " front is not +Z after PivotTo") end
		end
	end
	c:Destroy()
	return n
end
local checked = 0
for _, v in ipairs(venues:GetChildren()) do checked += frontCheck(v, "Venues." .. v.Name) end
if arena then
	for _, a in ipairs({ "Barricade", "SkyHead", "WingTower" }) do
		if arena:FindFirstChild(a) then checked += frontCheck(arena[a], "Arena." .. a) end
	end
end
lines[#lines + 1] = "front +Z after PivotTo(CFrame.new(5, 6, 7)): " .. checked .. " MeshParts checked"
return table.concat(lines, "\n") .. "\nFAILS: " .. (#fails == 0 and "none" or ("\n  " .. table.concat(fails, "\n  ")))
