assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP revision 3.1, follow-up #F1 (report 09, FD5), world-builder, detail build. Run through execute_luau (Edit).
-- Lengthens the mirror ball Chain from 6.5 to 9.5 studs in BOTH copies and changes nothing else:
--   ServerStorage.Templates.Gear.mirrorball.Chain and ReplicatedStorage.Assets.GearPreview.mirrorball.Chain.
--   Chain (Part, Shape Cylinder, Metal, #4A4066): Size (6.5, 0.4, 0.4) -> (9.5, 0.4, 0.4);
--     CFrame (0, 4.75, 0) * Angles(0, 0, pi/2) -> (0, 6.25, 0) * Angles(0, 0, pi/2). The long axis stays world Y, so the span goes
--     y +1.5..+8.0 -> +1.5..+11.0 (AABB 0.4 x 9.5 x 0.4, centre (0, 6.25, 0)).
--   CableTop (Attachment under Chain, same parent): local CFrame recomputed so its WORLD position is the chain's top end,
--     (0, 8, 0) -> (0, 11, 0), keeping its world orientation (identity). Local position (3.25, 0, 0) -> (4.75, 0, 0).
-- Method: (1) validate both copies and write nothing unless each is in the known old state (or already at the target: idempotent);
--   (2) write; (3) read back with a property snapshot (every part, attachment, emitter, light and surface appearance: class, name,
--   transform, material, flags, ids, attributes, tags) and require that ONLY Chain.Size, Chain.CFrame and CableTop.CFrame changed
--   per copy, that every target value reads back, and that template == preview; (4) otherwise put the old values back and raise.
-- Needs no imports. The other gear templates are never read or written (another agent is rebuilding the ledpanels and jumbotrons GUIs).

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")

local EPS = 1e-4
local OLD_SIZE = Vector3.new(6.5, 0.4, 0.4)
local OLD_POS = Vector3.new(0, 4.75, 0)
local OLD_TOP = Vector3.new(0, 8, 0)
local TARGET_SIZE = Vector3.new(9.5, 0.4, 0.4)
local TARGET_CF = CFrame.new(0, 6.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
local TARGET_TOP = Vector3.new(0, 11, 0)

-- ------------------------------------------------------------------ helpers
local function n4(x)
	local v = math.round(x * 10000) / 10000
	if v == 0 then v = 0 end
	return string.format("%.4f", v)
end
local function v3(v) return string.format("(%s, %s, %s)", n4(v.X), n4(v.Y), n4(v.Z)) end
local function cfFlat(c)
	local t = { c:GetComponents() }
	for i = 1, #t do t[i] = n4(t[i]) end
	return "cf[" .. table.concat(t, ",") .. "]"
end
local function cfHuman(c)
	local rx, ry, rz = c:ToOrientation()
	return string.format("pos %s rotdeg (%s, %s, %s)", v3(c.Position), n4(math.deg(rx)), n4(math.deg(ry)), n4(math.deg(rz)))
end
local function near(a, b) return (a - b).Magnitude < EPS end
local function sameRot(a, b)
	local ca, cb = { a:GetComponents() }, { b:GetComponents() }
	for i = 4, 12 do
		if math.abs(ca[i] - cb[i]) > 1e-5 then return false end
	end
	return true
end

local PROPS = {
	Model = { "PrimaryPart", "WorldPivot" },
	BasePart = { "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow", "Massless", "Locked", "Material", "MaterialVariant", "Color", "Transparency", "Reflectance", "Size", "CFrame", "PivotOffset", "CollisionGroup" },
	Part = { "Shape" },
	MeshPart = { "MeshId", "TextureID", "CollisionFidelity", "RenderFidelity", "DoubleSided" },
	Attachment = { "CFrame", "Visible" },
	ParticleEmitter = { "Enabled", "Rate", "Lifetime", "Speed", "SpreadAngle", "Acceleration", "Drag", "Rotation", "RotSpeed", "Size", "Transparency", "Color", "LightEmission", "LightInfluence", "Texture", "Orientation", "EmissionDirection", "Shape", "ShapeStyle", "ShapeInOut", "ShapePartial", "Squash", "TimeScale", "VelocityInheritance", "LockedToPart", "ZOffset", "Brightness", "FlipbookLayout", "FlipbookMode", "FlipbookFramerate", "FlipbookStartRandom", "WindAffectsDrag" },
	Light = { "Enabled", "Brightness", "Color", "Shadows" },
	PointLight = { "Range" },
	SurfaceAppearance = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "AlphaMode" },
}
local CLASS_ORDER = { "Model", "BasePart", "Part", "MeshPart", "Attachment", "ParticleEmitter", "Light", "PointLight", "SurfaceAppearance" }

-- flat map "relative/path::Property" -> formatted value, for the model and every descendant
local function snapshot(root)
	local flat, seen = {}, {}
	local function rel(inst)
		if inst == root then return "<root>" end
		local parts, cur = {}, inst
		while cur and cur ~= root do
			table.insert(parts, 1, cur.Name)
			cur = cur.Parent
		end
		return table.concat(parts, "/")
	end
	local function fmt(x)
		local t = typeof(x)
		if t == "number" then return n4(x)
		elseif t == "boolean" or t == "nil" then return tostring(x)
		elseif t == "string" then return string.format("%q", x)
		elseif t == "Vector3" then return v3(x)
		elseif t == "Vector2" then return string.format("(%s, %s)", n4(x.X), n4(x.Y))
		elseif t == "Color3" then return "#" .. x:ToHex()
		elseif t == "EnumItem" then return tostring(x)
		elseif t == "CFrame" then return cfFlat(x)
		elseif t == "NumberRange" then return string.format("[%s..%s]", n4(x.Min), n4(x.Max))
		elseif t == "NumberSequence" then
			local s = {}
			for _, k in ipairs(x.Keypoints) do s[#s + 1] = string.format("%s:%s~%s", n4(k.Time), n4(k.Value), n4(k.Envelope)) end
			return "NS[" .. table.concat(s, ";") .. "]"
		elseif t == "ColorSequence" then
			local s = {}
			for _, k in ipairs(x.Keypoints) do s[#s + 1] = string.format("%s:#%s", n4(k.Time), k.Value:ToHex()) end
			return "CS[" .. table.concat(s, ";") .. "]"
		elseif t == "Instance" then
			if x == root or x:IsDescendantOf(root) then return "@" .. rel(x) end
			return "@" .. x:GetFullName()
		end
		return tostring(x)
	end
	local function visit(inst)
		local path = rel(inst)
		seen[path] = (seen[path] or 0) + 1
		if seen[path] > 1 then path = path .. "#" .. seen[path] end
		flat[path .. "::Class"] = inst.ClassName
		for _, cls in ipairs(CLASS_ORDER) do
			if inst:IsA(cls) then
				for _, k in ipairs(PROPS[cls]) do
					local ok, val = pcall(function() return inst[k] end)
					if ok then flat[path .. "::" .. k] = fmt(val) end
				end
			end
		end
		if inst:IsA("Model") then flat[path .. "::GetPivot"] = fmt(inst:GetPivot()) end
		local attrs = inst:GetAttributes()
		local keys = {}
		for k in pairs(attrs) do keys[#keys + 1] = k end
		table.sort(keys)
		for _, k in ipairs(keys) do flat[path .. "::attr." .. k] = fmt(attrs[k]) end
		local tags = CS:GetTags(inst)
		table.sort(tags)
		flat[path .. "::tags"] = table.concat(tags, ",")
	end
	visit(root)
	for _, d in ipairs(root:GetDescendants()) do visit(d) end
	return flat
end

local function diffKeys(a, b)
	local keys, seenK = {}, {}
	for k, v in pairs(a) do
		if b[k] ~= v then keys[#keys + 1] = k; seenK[k] = true end
	end
	for k, v in pairs(b) do
		if a[k] ~= v and not seenK[k] then keys[#keys + 1] = k end
	end
	table.sort(keys)
	return keys
end

local function countKeys(t)
	local n = 0
	for _ in pairs(t) do n += 1 end
	return n
end

-- world-axis extents of a part's oriented box: size, centre, min y, max y
local function aabbOf(part)
	local c, h = part.CFrame, part.Size / 2
	local mnx, mny, mnz, mxx, mxy, mxz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local p = c:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
				mnx, mny, mnz = math.min(mnx, p.X), math.min(mny, p.Y), math.min(mnz, p.Z)
				mxx, mxy, mxz = math.max(mxx, p.X), math.max(mxy, p.Y), math.max(mxz, p.Z)
			end
		end
	end
	return Vector3.new(mxx - mnx, mxy - mny, mxz - mnz), Vector3.new((mxx + mnx) / 2, (mny + mxy) / 2, (mnz + mxz) / 2), mny, mxy
end

local function classify(chain, ct)
	if not (chain.ClassName == "Part" and chain.Shape == Enum.PartType.Cylinder and sameRot(chain.CFrame, TARGET_CF)) then return "unexpected" end
	if near(chain.Size, OLD_SIZE) and near(chain.Position, OLD_POS) and near(ct.WorldPosition, OLD_TOP) then return "old" end
	if near(chain.Size, TARGET_SIZE) and near(chain.Position, TARGET_CF.Position) and near(ct.WorldPosition, TARGET_TOP) then return "target" end
	return "unexpected"
end

local function describe(c)
	local aSz, aCtr, y0, y1 = aabbOf(c.chain)
	local bcf, bsz = c.model:GetBoundingBox()
	return string.format(
		"Chain Size %s | CFrame %s | AABB size %s centre %s y %s..%s | CableTop local %s, WorldPosition %s, WorldCFrame %s | model bbox size %s centre %s",
		v3(c.chain.Size), cfHuman(c.chain.CFrame), v3(aSz), v3(aCtr), n4(y0), n4(y1),
		cfHuman(c.ct.CFrame), v3(c.ct.WorldPosition), cfHuman(c.ct.WorldCFrame), v3(bsz), v3(bcf.Position))
end

local function targetProblems(c)
	local p = {}
	local chain, ct, model = c.chain, c.ct, c.model
	if chain.ClassName ~= "Part" or chain.Shape ~= Enum.PartType.Cylinder then p[#p + 1] = "Chain is not a Cylinder Part" end
	if not near(chain.Size, TARGET_SIZE) then p[#p + 1] = "Chain.Size " .. v3(chain.Size) end
	if not near(chain.Position, TARGET_CF.Position) then p[#p + 1] = "Chain.Position " .. v3(chain.Position) end
	if not sameRot(chain.CFrame, TARGET_CF) then p[#p + 1] = "Chain rotation " .. cfHuman(chain.CFrame) end
	local aSz, aCtr, y0, y1 = aabbOf(chain)
	if not near(aSz, Vector3.new(0.4, 9.5, 0.4)) then p[#p + 1] = "AABB size " .. v3(aSz) end
	if not near(aCtr, Vector3.new(0, 6.25, 0)) then p[#p + 1] = "AABB centre " .. v3(aCtr) end
	if math.abs(y0 - 1.5) > EPS or math.abs(y1 - 11) > EPS then p[#p + 1] = "AABB y range " .. n4(y0) .. ".." .. n4(y1) end
	if ct.Parent ~= chain then p[#p + 1] = "CableTop is no longer a child of Chain" end
	if not near(ct.WorldPosition, TARGET_TOP) then p[#p + 1] = "CableTop.WorldPosition " .. v3(ct.WorldPosition) end
	if not near(ct.CFrame.Position, Vector3.new(4.75, 0, 0)) then p[#p + 1] = "CableTop local position " .. v3(ct.CFrame.Position) end
	if not sameRot(ct.WorldCFrame, c.old.ctRot) then p[#p + 1] = "CableTop world orientation changed" end
	local pv = model:GetPivot()
	if not (near(pv.Position, Vector3.zero) and sameRot(pv, CFrame.new())) then p[#p + 1] = "model pivot moved " .. cfHuman(pv) end
	return p
end

-- ------------------------------------------------------------------ phase 1: validate, write nothing
local tplGear = ServerStorage:FindFirstChild("Templates") and ServerStorage.Templates:FindFirstChild("Gear")
local prvGear = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("GearPreview")
assert(tplGear and prvGear, "ServerStorage.Templates.Gear or ReplicatedStorage.Assets.GearPreview missing")

local copies = {}
for _, spec in ipairs({ { "template", tplGear }, { "preview", prvGear } }) do
	local model = spec[2]:FindFirstChild("mirrorball")
	assert(model and model:IsA("Model"), spec[1] .. ": mirrorball model missing")
	local chain = model:FindFirstChild("Chain")
	assert(chain and chain:IsA("Part") and chain.Parent == model, spec[1] .. ": Chain missing, not a Part, or not a direct child of the model")
	local ct = chain:FindFirstChild("CableTop")
	assert(ct and ct:IsA("Attachment"), spec[1] .. ": CableTop Attachment missing under Chain")
	local state = classify(chain, ct)
	assert(state ~= "unexpected", spec[1] .. ": Chain is in neither the old nor the target state; nothing was written")
	local pv = model:GetPivot()
	assert(near(pv.Position, Vector3.zero) and sameRot(pv, CFrame.new()), spec[1] .. ": model pivot is not the identity; nothing was written")
	assert(model.PrimaryPart and model.PrimaryPart.Name == "Ball", spec[1] .. ": PrimaryPart is not Ball; nothing was written")
	local c = {
		label = spec[1], model = model, chain = chain, ct = ct, state = state,
		flatBefore = snapshot(model),
		old = { size = chain.Size, cf = chain.CFrame, ctcf = ct.CFrame, ctRot = ct.WorldCFrame.Rotation },
	}
	c.beforeText = describe(c)
	copies[#copies + 1] = c
end

-- ------------------------------------------------------------------ phase 2: write
local function revert(c)
	c.chain.Size = c.old.size
	c.chain.CFrame = c.old.cf
	c.ct.CFrame = c.old.ctcf
end

local wrote = {}
local okWrite, errWrite = pcall(function()
	for _, c in ipairs(copies) do
		if c.state == "old" then
			wrote[#wrote + 1] = c
			c.chain.Size = TARGET_SIZE
			c.chain.CFrame = TARGET_CF
			c.ct.CFrame = c.chain.CFrame:ToObjectSpace(CFrame.new(TARGET_TOP) * c.old.ctRot)
		end
	end
end)
if not okWrite then
	for _, c in ipairs(wrote) do revert(c) end
	error("F1 write failed, old values restored: " .. tostring(errWrite))
end

-- ------------------------------------------------------------------ phase 3: read back, require exactly the intended change
local ALLOWED = { ["Chain::Size"] = true, ["Chain::CFrame"] = true, ["Chain/CableTop::CFrame"] = true }
local problems = {}
for _, c in ipairs(copies) do
	c.flatAfter = snapshot(c.model)
	c.changed = diffKeys(c.flatBefore, c.flatAfter)
	local expectN = c.state == "old" and 3 or 0
	if #c.changed ~= expectN then problems[#problems + 1] = c.label .. ": " .. #c.changed .. " properties changed, expected " .. expectN end
	for _, k in ipairs(c.changed) do
		if not ALLOWED[k] then problems[#problems + 1] = c.label .. ": unexpected change " .. k end
	end
	for _, msg in ipairs(targetProblems(c)) do problems[#problems + 1] = c.label .. ": " .. msg end
end
local tp = diffKeys(copies[1].flatAfter, copies[2].flatAfter)
for _, k in ipairs(tp) do
	problems[#problems + 1] = "template vs preview differ at " .. k .. ": " .. tostring(copies[1].flatAfter[k]) .. " vs " .. tostring(copies[2].flatAfter[k])
end
if #problems > 0 then
	for _, c in ipairs(wrote) do revert(c) end
	error("F1 verification failed, old values restored:\n" .. table.concat(problems, "\n"))
end

-- ------------------------------------------------------------------ report
local out = { "F1 mirror ball chain: " .. (#wrote == 0 and "nothing to do (both copies already at the target)" or (#wrote .. " copies patched")) }
for _, c in ipairs(copies) do
	out[#out + 1] = string.format("[%s] %s  state before: %s", c.label, c.model:GetFullName(), c.state)
	out[#out + 1] = "  BEFORE: " .. c.beforeText
	out[#out + 1] = "  AFTER : " .. describe(c)
	out[#out + 1] = string.format("  changed properties (%d of %d recorded):", #c.changed, countKeys(c.flatAfter))
	for _, k in ipairs(c.changed) do
		out[#out + 1] = string.format("    %s: %s -> %s", k, tostring(c.flatBefore[k]), tostring(c.flatAfter[k]))
	end
end
out[#out + 1] = string.format("template vs preview after the patch: %d differing properties (%d vs %d recorded)", #tp, countKeys(copies[1].flatAfter), countKeys(copies[2].flatAfter))
out[#out + 1] = "RESULT: OK"
return table.concat(out, "\n")
