assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 4 (read-only): numeric verification of every character template.
-- Per template: part count, Body height and feet y, facing, bone count, MeshId and map ids, A2 flags, scripts.
-- Facing of a rig = direction from the Head bone to the headfront bone, in world space (the face side).
-- Facing of a rigid FanPose has no bone: the look vector of Body (identity = the import's own front, -Z) and the capture check.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local out = {}
local function add(s) out[#out + 1] = s end

local function a2Part(p)
	local ok = p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow
	if p:IsA("MeshPart") then
		ok = ok and p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Automatic
			and p.DoubleSided == false
	end
	return ok
end

local function bone(model, name)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Bone") and d.Name == name then return d end
	end
end

local function describe(model)
	local body = model:FindFirstChild("Body")
	local surface = body and body:FindFirstChildOfClass("SurfaceAppearance")
	local parts, scripts, bones, bad = 0, 0, 0, {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			parts += 1
			if not a2Part(d) then table.insert(bad, d.Name) end
		end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Bone") then bones += 1 end
	end
	local feetY = body.Position.Y - body.Size.Y / 2
	local look = body.CFrame.LookVector
	add(string.format("%s: parts=%d bones=%d scripts=%d a2Bad=[%s] primary=%s pivot=(%.3f,%.3f,%.3f) scale=%.6f", model:GetFullName(), parts, bones,
		scripts, table.concat(bad, ","), model.PrimaryPart and model.PrimaryPart.Name or "nil", model:GetPivot().X, model:GetPivot().Y, model:GetPivot().Z, model:GetScale()))
	add(string.format("   Body size=(%.4f,%.4f,%.4f) centre=(%.3f,%.3f,%.3f) height=%.4f feetY=%.4f bodyLook=(%.2f,%.2f,%.2f)", body.Size.X, body.Size.Y,
		body.Size.Z, body.Position.X, body.Position.Y, body.Position.Z, body.Size.Y, feetY, look.X, look.Y, look.Z))
	add(string.format("   MeshId=%s TextureID=%q fidelity=%s/%s doubleSided=%s", body.MeshId, body.TextureID, body.CollisionFidelity.Name,
		body.RenderFidelity.Name, tostring(body.DoubleSided)))
	add(string.format("   SA color=%s normal=%s rough=%q metal=%q alphaMode=%s", surface.ColorMap, surface.NormalMap, surface.RoughnessMap,
		surface.MetalnessMap, surface.AlphaMode.Name))
	local head, front = bone(model, "Head"), bone(model, "headfront")
	if head and front then
		local d = front.TransformedWorldCFrame.Position - head.TransformedWorldCFrame.Position
		add(string.format("   face dir (Head->headfront)=(%.3f,%.3f,%.3f) => facing %s", d.X, d.Y, d.Z, d.Z > 0 and "+Z" or "-Z"))
	end
	local root = model:FindFirstChild("Root")
	if root then
		add(string.format("   Root size=%s transp=%.1f anch=%s cc=%s cq=%s ct=%s shadow=%s look=(%.2f,%.2f,%.2f) pos=(%.3f,%.3f,%.3f)", tostring(root.Size),
			root.Transparency, tostring(root.Anchored), tostring(root.CanCollide), tostring(root.CanQuery), tostring(root.CanTouch),
			tostring(root.CastShadow), root.CFrame.LookVector.X, root.CFrame.LookVector.Y, root.CFrame.LookVector.Z, root.Position.X,
			root.Position.Y, root.Position.Z))
	end
	local controller = model:FindFirstChildOfClass("AnimationController")
	if controller then
		add(string.format("   AnimationController=true Animator=%s InitialPoses=%s AnimSaves=%s", tostring(controller:FindFirstChildOfClass("Animator") ~= nil),
			tostring(model:FindFirstChild("InitialPoses") ~= nil), tostring(model:FindFirstChild("AnimSaves") ~= nil)))
	end
end

local assets = ReplicatedStorage.Assets
for _, name in ipairs({ "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D", "FanPose_A", "FanPose_B", "FanPose_C", "FanPose_D" }) do
	local m = assets.Crowd:FindFirstChild(name)
	if m then describe(m) else add("MISSING " .. name) end
end
local volt = assets:FindFirstChild("Rigs") and assets.Rigs:FindFirstChild("Volt")
if volt then describe(volt) else add("MISSING Rigs.Volt") end

-- cross-checks: shared mesh ids, only-colour-differs
local function mesh(path) return path.Body.MeshId end
local c = assets.Crowd
add("FanRig B-D share FanRig_A MeshId: " .. tostring(mesh(c.FanRig_B) == mesh(c.FanRig_A) and mesh(c.FanRig_C) == mesh(c.FanRig_A) and mesh(c.FanRig_D) == mesh(c.FanRig_A)))
add("FanPose B-D share FanPose_A MeshId: " .. tostring(mesh(c.FanPose_B) == mesh(c.FanPose_A) and mesh(c.FanPose_C) == mesh(c.FanPose_A) and mesh(c.FanPose_D) == mesh(c.FanPose_A)))
local function sa(m) return m.Body:FindFirstChildOfClass("SurfaceAppearance") end
local sameOther = true
for _, l in ipairs({ "B", "C", "D" }) do
	local r, a = sa(c["FanRig_" .. l]), sa(c.FanRig_A)
	if r.NormalMap ~= a.NormalMap or r.RoughnessMap ~= a.RoughnessMap or r.MetalnessMap ~= a.MetalnessMap or r.AlphaMode ~= a.AlphaMode then sameOther = false end
	local p, pa = sa(c["FanPose_" .. l]), sa(c.FanPose_A)
	if p.NormalMap ~= pa.NormalMap or p.RoughnessMap ~= pa.RoughnessMap or p.MetalnessMap ~= pa.MetalnessMap or p.AlphaMode ~= pa.AlphaMode then sameOther = false end
end
add("outfits differ only in ColorMap: " .. tostring(sameOther))
return table.concat(out, "\n")
