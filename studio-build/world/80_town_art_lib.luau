-- 80_town_art_lib.luau (VoxelWars slice 5 phase three, hub v3: the town, step 5 the art pass). SOURCE TEXT, not a ModuleScript.
-- Load order: 50_v2_lib.luau first (it sets _G.VW_V2), then this file once; the zone chunks 81..8g start with
-- `local V2 = V2 or _G.VW_V2; local A = V2.art`. Nothing here is stored in the place.
-- What it does: replaces the greybox in ServerStorage.MapTown.<Zone> with kit pieces cloned from ServerStorage.WorldKit, from the
-- designers' placement files (art/world/*-placement.json, via tools/world/make_town_art.py). Idempotent: a chunk first destroys every
-- model it placed before (attribute KitArt = <key> on the clone's top Model, which HubDress allows and verifyTown ignores), then removes
-- or makes invisible the greybox parts its lists name (absent parts are skipped), then places its rows again.
-- Row string: "key,x,y,z,yaw,folder[,name[,flags]]". folder = "Art" (a folder of the zone), "Building/<Walls|Upper|Interior|Facade>"
-- or "Courtyard". flags joined by "+": s = that model's Glow casts shadows, b = delete its Collision_* boxes, k<n> = ScaleTo(n).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "80_town_art_lib: wrong place")
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(), "80_town_art_lib: run in Studio, Edit mode")
local V2 = V2 or _G.VW_V2
assert(V2 and V2.TRIS, "80_town_art_lib: load 50_v2_lib first")
V2.ROOT = "MapTown"

local ServerStorage = game:GetService("ServerStorage")
local A = {}
V2.art = A
A.n = 0

local function pace()
	A.n += 1
	if A.n % V2.BATCH == 0 then
		task.wait()
	end
end

-- Instances under `root` named by a "/"-path whose segments may hold * (any run of characters).
local function find(root, path)
	local current = { root }
	for seg in string.gmatch(path, "[^/]+") do
		local nxt = {}
		if string.find(seg, "*", 1, true) then
			local pat = "^" .. string.gsub(string.gsub(seg, "%p", "%%%0"), "%%%*", ".*") .. "$"
			for _, inst in ipairs(current) do
				for _, c in ipairs(inst:GetChildren()) do
					if string.match(c.Name, pat) then
						table.insert(nxt, c)
					end
				end
			end
		else
			for _, inst in ipairs(current) do
				local c = inst:FindFirstChild(seg)
				if c then
					table.insert(nxt, c)
				end
			end
		end
		current = nxt
	end
	return current
end
A.find = find

-- Destroys every model this library placed in `zone` earlier.
function A.clear(zone)
	local gone = {}
	for _, d in ipairs(zone:GetDescendants()) do
		if d:GetAttribute("KitArt") ~= nil then
			table.insert(gone, d)
		end
	end
	for _, d in ipairs(gone) do
		d:Destroy()
	end
	return #gone
end

-- Greybox parts the art replaces: destroyed.
function A.remove(zone, paths)
	local n = 0
	for _, p in ipairs(paths) do
		for _, inst in ipairs(find(zone, p)) do
			inst:Destroy()
			n += 1
		end
	end
	return n
end

-- Greybox solids the art draws over: they stay as the collision and the footsteps, invisible and shadowless.
function A.ghost(zone, paths)
	local n = 0
	for _, p in ipairs(paths) do
		for _, inst in ipairs(find(zone, p)) do
			if inst:IsA("BasePart") then
				inst.Transparency = 1
				inst.CastShadow = false
				n += 1
			end
		end
	end
	return n
end

-- A greybox part that stays as plain collision under a new name (nothing in src-mirror reads the old one).
function A.rename(zone, path, newName, props)
	for _, inst in ipairs(find(zone, path)) do
		inst.Name = newName
		for k, v in pairs(props or {}) do
			inst[k] = v
		end
	end
end

-- Empty folders left behind by remove (verifyTown refuses them).
function A.prune(zone)
	local function walk(f)
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("Folder") then
				walk(c)
				if #c:GetChildren() == 0 then
					c:Destroy()
				end
			end
		end
	end
	walk(zone)
end

local function folderFor(zone, path)
	if path == "Art" then
		local f = zone:FindFirstChild("Art")
		if not f then
			f = Instance.new("Folder")
			f.Name = "Art"
			f.Parent = zone
		end
		return f
	end
	local f = find(zone, path)[1]
	assert(f, "80_town_art_lib: no folder " .. path .. " in " .. zone.Name)
	return f
end

local function finish(m, key, flags)
	local isBench = key == "Bench_Wood" or key == "Planter_Stone"
	if flags.b or isBench then
		for _, c in ipairs(m:GetChildren()) do
			if c:IsA("BasePart") and string.match(c.Name, "^Collision_") then
				c:Destroy()
			end
		end
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			local n = d.Name
			if string.match(n, "^River_Water") or string.match(n, "_Water$") then
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
				d.Transparency = 0.2
			elseif string.match(n, "^Waterfall") then
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			elseif key == "Island_Underside" or string.match(key, "^Cliff_") then
				d.CanCollide = false
				d.CastShadow = false
			end
		end
	end
	if flags.s then
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("PointLight") and d.Name == "Glow" then
				d.Shadows = true
			end
		end
	end
	if flags.k then
		m:ScaleTo(flags.k)
	end
end

-- Places the rows. Returns the number placed.
function A.rows(zone, rows)
	local kit = ServerStorage:FindFirstChild("WorldKit")
	assert(kit, "80_town_art_lib: ServerStorage.WorldKit is missing")
	local used = {}
	local placed = 0
	for _, row in ipairs(rows) do
		local f = {}
		for field in string.gmatch(row .. ",", "([^,]*),") do
			table.insert(f, field)
		end
		local key = f[1]
		local x, y, z, yaw = tonumber(f[2]), tonumber(f[3]), tonumber(f[4]), tonumber(f[5])
		local template = kit:FindFirstChild(key)
		assert(template and x and y and z and yaw, "80_town_art_lib: bad row " .. row)
		local flags = {}
		for flag in string.gmatch(f[8] or "", "[^+]+") do
			if flag == "s" then
				flags.s = true
			elseif flag == "b" then
				flags.b = true
			elseif string.sub(flag, 1, 1) == "k" then
				flags.k = tonumber(string.sub(flag, 2))
			end
		end
		local folder = folderFor(zone, f[6])
		local name = (f[7] and f[7] ~= "") and f[7] or key
		used[folder] = used[folder] or {}
		local count = (used[folder][name] or 0) + 1
		used[folder][name] = count
		local m = template:Clone()
		m.Name = count == 1 and name or (name .. "_" .. count)
		m:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0))
		m:SetAttribute("KitArt", key)
		finish(m, key, flags)
		m.Parent = folder
		placed += 1
		pace()
	end
	return placed
end

-- Plain invisible Parts for the rows of kind "fx" (spec.fx, from vault-placement.json "part"): effect anchors, the well's light and shaft.
-- A fx = { name, pos = {x,y,z}, folder, part = { size, flags, light?, attachments?, beam? } }. Idempotent by name: an earlier Part of that
-- name in the folder is destroyed first. No tag, no attribute (HubDress and verifyTown refuse them); lights are filed Enabled=false.
local function colorOf(hex)
	return Color3.fromRGB(tonumber(string.sub(hex, 2, 3), 16), tonumber(string.sub(hex, 4, 5), 16), tonumber(string.sub(hex, 6, 7), 16))
end

function A.fx(zone, list)
	local made = 0
	for _, fx in ipairs(list) do
		local folder = folderFor(zone, fx.folder)
		local old = folder:FindFirstChild(fx.name)
		while old do
			old:Destroy()
			old = folder:FindFirstChild(fx.name)
		end
		local d = fx.part
		local p = Instance.new("Part")
		p.Name = fx.name
		p.Anchored = d.anchored
		p.Size = Vector3.new(d.size[1], d.size[2], d.size[3])
		p.CFrame = CFrame.new(fx.pos[1], fx.pos[2], fx.pos[3])
		p.Transparency = d.transparency
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = d.canCollide, d.canQuery, d.canTouch, d.castShadow
		local atts = {}
		for name, off in pairs(d.attachments or {}) do
			local a = Instance.new("Attachment")
			a.Name = name
			a.Position = Vector3.new(off[1], off[2], off[3])
			a.Parent = p
			atts[name] = a
		end
		if d.light then
			local l = Instance.new(d.light.className)
			l.Name = d.light.name
			l.Range, l.Brightness, l.Color, l.Shadows, l.Enabled = d.light.range, d.light.brightness, colorOf(d.light.color), d.light.shadows, d.light.enabled
			l.Parent = p
		end
		if d.beam then
			local b = d.beam
			local beam = Instance.new("Beam")
			beam.Name = b.name
			beam.Attachment0, beam.Attachment1 = atts[b.attachment0], atts[b.attachment1]
			beam.FaceCamera, beam.Segments = b.faceCamera, b.segments
			beam.Width0, beam.Width1 = b.width0, b.width1
			beam.Texture = b.texture
			beam.TextureMode = Enum.TextureMode[b.textureMode]
			beam.Color = ColorSequence.new(colorOf(b.color))
			beam.LightEmission, beam.LightInfluence, beam.Brightness = b.lightEmission, b.lightInfluence, b.brightness
			local keys = {}
			for _, kv in ipairs(b.transparency) do
				table.insert(keys, NumberSequenceKeypoint.new(kv[1], kv[2]))
			end
			beam.Transparency = NumberSequence.new(keys)
			beam.Enabled = b.enabled
			beam.Parent = p
		end
		p.Parent = folder
		made += 1
	end
	return made
end

-- One call per zone chunk: clear, replace, place, prune. spec = { remove = {...}, ghost = {...}, rename = {{path, name, props}}, rows = {...} }.
function A.zoneRun(zoneName, spec)
	local zone = ServerStorage.MapTown[zoneName]
	local cleared = A.clear(zone)
	local removed = A.remove(zone, spec.remove or {})
	local ghosted = A.ghost(zone, spec.ghost or {})
	for _, r in ipairs(spec.rename or {}) do
		A.rename(zone, r[1], r[2], r[3])
	end
	local placed = A.rows(zone, spec.rows or {})
	local fxMade = A.fx(zone, spec.fx or {})
	A.prune(zone)
	local text = string.format("%s: cleared %d, removed %d, ghosted %d, placed %d", zoneName, cleared, removed, ghosted, placed)
	return fxMade > 0 and (text .. string.format(", fx %d", fxMade)) or text
end

-- Numbers for a zone (or every zone): BaseParts, MeshParts, kit triangles, Glow lights (on / total), Collision boxes, Art models.
function A.stats(zoneName)
	local root = ServerStorage.MapTown
	local list = zoneName and { root[zoneName] } or root:GetChildren()
	local r = { parts = 0, mesh = 0, tris = 0, glow = 0, glowShadow = 0, boxes = 0, art = 0, solidInvisible = 0 }
	for _, z in ipairs(list) do
		for _, d in ipairs(z:GetDescendants()) do
			if d:IsA("BasePart") then
				r.parts += 1
				if d:IsA("MeshPart") then
					r.mesh += 1
					r.tris += V2.trisOf(d)
				end
				if string.match(d.Name, "^Collision_") then
					r.boxes += 1
				end
			elseif d:IsA("PointLight") and d.Name == "Glow" then
				r.glow += 1
				if d.Shadows then
					r.glowShadow += 1
				end
			end
			if d:GetAttribute("KitArt") ~= nil then
				r.art += 1
			end
		end
	end
	return r
end

return "80_town_art_lib loaded"
