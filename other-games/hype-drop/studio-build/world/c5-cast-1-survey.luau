assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import (HOOPLA, KNOX), chunk 1: READ-ONLY survey before anything is imported.
-- Reports: the script census (count, total bytes, an FNV-1a digest over every Source in path order) so the end of the run can show
-- that no script changed; Assets.Rigs and Rigs.Volt's structure (the model for the new templates); every RBX_ANIMSAVES entry with its
-- Value and KeyframeSequence count; Workspace's children. Run through execute_luau, datamodel_type "Edit".
local function fnv(digest: number, text: string): number
	for i = 1, #text do
		digest = bit32.bxor(digest, string.byte(text, i))
		digest = (digest * 16777619) % 4294967296
	end
	return digest
end

local scripts = {}
for _, inst in game:GetDescendants() do
	local ok, isScript = pcall(function()
		return inst:IsA("LuaSourceContainer")
	end)
	if ok and isScript then
		table.insert(scripts, inst)
	end
end
table.sort(scripts, function(a, b)
	return a:GetFullName() < b:GetFullName()
end)
local total, digest, skipped = 0, 2166136261, 0
for _, s in scripts do
	local ok, source = pcall(function()
		return (s :: any).Source
	end)
	if ok and type(source) == "string" then
		total += #source
		digest = fnv(digest, s:GetFullName() .. "\0" .. source .. "\0")
	else
		skipped += 1
	end
end
local out = { string.format("SCRIPTS: %d, total %d bytes, digest %08x (unreadable %d)", #scripts, total, digest, skipped) }

local RS = game:GetService("ReplicatedStorage")
local rigs = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Rigs")
if rigs then
	local names = {}
	for _, c in rigs:GetChildren() do
		table.insert(names, c.Name .. "(" .. c.ClassName .. ")")
	end
	table.insert(out, "Assets.Rigs: " .. table.concat(names, ", "))
	local volt = rigs:FindFirstChild("Volt")
	if volt then
		local kids = {}
		for _, c in volt:GetChildren() do
			local extra = ""
			if c:IsA("BasePart") then
				extra = string.format(" size %s anchored %s", tostring(c.Size), tostring(c.Anchored))
			end
			local sub = {}
			for _, g in c:GetChildren() do
				table.insert(sub, g.Name .. ":" .. g.ClassName)
			end
			table.insert(kids, string.format("  %s (%s)%s children [%s]", c.Name, c.ClassName, extra, table.concat(sub, ", ")))
		end
		local bones = 0
		for _, d in volt:GetDescendants() do
			if d:IsA("Bone") then
				bones += 1
			end
		end
		local cf, size = volt:GetBoundingBox()
		table.insert(out, string.format("Rigs.Volt: scale %.6f, bones %d, descendants %d, bbox %s, min y %.3f, pivot %s, PrimaryPart %s, look %s", volt:GetScale(), bones, #volt:GetDescendants(), tostring(size), cf.Position.Y - size.Y / 2, tostring(volt:GetPivot().Position), volt.PrimaryPart and volt.PrimaryPart.Name or "nil", volt.PrimaryPart and tostring(volt.PrimaryPart.CFrame.LookVector) or "-"))
		table.insert(out, table.concat(kids, "\n"))
		local attrs = {}
		for k, v in volt:GetAttributes() do
			table.insert(attrs, k .. "=" .. tostring(v))
		end
		table.insert(out, "Volt attributes: " .. table.concat(attrs, ", "))
		local body = volt:FindFirstChild("Body")
		if body and body:IsA("MeshPart") then
			local sa = body:FindFirstChildOfClass("SurfaceAppearance")
			table.insert(out, string.format("Volt.Body MeshId %s TextureID %s CollisionFidelity %s RenderFidelity %s CastShadow %s CanCollide %s CanQuery %s CanTouch %s DoubleSided %s Massless %s; SA %s", body.MeshId, body.TextureID, body.CollisionFidelity.Name, body.RenderFidelity.Name, tostring(body.CastShadow), tostring(body.CanCollide), tostring(body.CanQuery), tostring(body.CanTouch), tostring(body.DoubleSided), tostring(body.Massless), sa and string.format("C %s N %s R %s M %s Alpha %s", sa.ColorMap, sa.NormalMap, sa.RoughnessMap, sa.MetalnessMap, sa.AlphaMode.Name) or "none"))
			local root = volt:FindFirstChild("Root")
			if root and root:IsA("BasePart") then
				table.insert(out, string.format("Volt.Root %s size %s Transparency %.1f Anchored %s CanCollide %s CanQuery %s CanTouch %s CastShadow %s CFrame %s", root.ClassName, tostring(root.Size), root.Transparency, tostring(root.Anchored), tostring(root.CanCollide), tostring(root.CanQuery), tostring(root.CanTouch), tostring(root.CastShadow), tostring(root.CFrame)))
			end
			local boneNames = {}
			local function walk(node: Instance, depth: number)
				for _, c in node:GetChildren() do
					if c:IsA("Bone") then
						table.insert(boneNames, string.rep(".", depth) .. c.Name)
						walk(c, depth + 1)
					end
				end
			end
			walk(body, 0)
			table.insert(out, "Volt bones: " .. table.concat(boneNames, " "))
		end
	end
end

local saves = game:GetService("ServerStorage"):FindFirstChild("RBX_ANIMSAVES")
if saves then
	table.insert(out, "RBX_ANIMSAVES (" .. saves.ClassName .. "):")
	for i, entry in saves:GetChildren() do
		local value = if entry:IsA("ObjectValue") then (if entry.Value then entry.Value:GetFullName() else "nil") else "-"
		local seqs = {}
		for _, c in entry:GetChildren() do
			if c:IsA("KeyframeSequence") then
				table.insert(seqs, c.Name)
			end
		end
		table.insert(out, string.format("  %d. %s (%s) -> %s: %d sequences [%s]", i, entry.Name, entry.ClassName, value, #seqs, table.concat(seqs, ", ")))
	end
else
	table.insert(out, "RBX_ANIMSAVES: missing")
end

local ws = {}
for _, c in workspace:GetChildren() do
	table.insert(ws, c.Name .. "(" .. c.ClassName .. ")")
end
table.insert(out, "Workspace: " .. table.concat(ws, ", "))
local cam = workspace.CurrentCamera
table.insert(out, string.format("Camera: %s %s FOV %.0f", cam.CameraType.Name, tostring(cam.CFrame.Position), cam.FieldOfView))
return table.concat(out, "\n")
