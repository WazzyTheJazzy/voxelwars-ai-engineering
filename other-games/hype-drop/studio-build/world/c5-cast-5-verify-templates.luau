assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 5: READ-ONLY. Compares Assets.Rigs.Hoopla and Assets.Rigs.Knox with Assets.Rigs.Volt: the child
-- list (name and class), descendant count, bone names in hierarchy order, Body and Root properties, scale, height, feet line, facing,
-- the SurfaceAppearance maps, posed bones (every Bone.Transform must be identity), scripts inside (must be 0) and AnimSaves pointer.
local rigs = game.ReplicatedStorage.Assets.Rigs
local function describe(rig: Model)
	local d = {}
	local kids = {}
	for _, c in rig:GetChildren() do
		table.insert(kids, c.Name .. ":" .. c.ClassName)
	end
	table.sort(kids)
	d.children = table.concat(kids, ",")
	d.descendants = #rig:GetDescendants()
	local bones, order, posed, scripts = 0, {}, 0, 0
	local function walk(node: Instance)
		for _, c in node:GetChildren() do
			if c:IsA("Bone") then
				bones += 1
				table.insert(order, c.Name)
				if c.Transform ~= CFrame.identity then
					posed += 1
				end
				walk(c)
			end
		end
	end
	walk(rig.Body)
	for _, x in rig:GetDescendants() do
		if x:IsA("LuaSourceContainer") then
			scripts += 1
		end
	end
	d.bones, d.order, d.posed, d.scripts = bones, table.concat(order, " "), posed, scripts
	local body = rig.Body :: MeshPart
	local root = rig.Root :: Part
	d.body = string.format("Anchored %s CanCollide %s CanQuery %s CanTouch %s CastShadow %s Collision %s Render %s DoubleSided %s Massless %s Transparency %.1f",
		tostring(body.Anchored), tostring(body.CanCollide), tostring(body.CanQuery), tostring(body.CanTouch), tostring(body.CastShadow),
		body.CollisionFidelity.Name, body.RenderFidelity.Name, tostring(body.DoubleSided), tostring(body.Massless), body.Transparency)
	d.root = string.format("%s size %s Transparency %.1f Anchored %s CanCollide %s CanQuery %s CanTouch %s CastShadow %s",
		root.ClassName, tostring(root.Size), root.Transparency, tostring(root.Anchored), tostring(root.CanCollide), tostring(root.CanQuery),
		tostring(root.CanTouch), tostring(root.CastShadow))
	local sa = body:FindFirstChildOfClass("SurfaceAppearance")
	d.maps = sa and string.format("MeshId %s | C %s N %s R %s M %s | Alpha %s", body.MeshId, sa.ColorMap, sa.NormalMap, sa.RoughnessMap, sa.MetalnessMap, sa.AlphaMode.Name) or "no SurfaceAppearance"
	local head, front
	for _, x in rig:GetDescendants() do
		if x:IsA("Bone") and x.Name == "Head" then head = x elseif x:IsA("Bone") and x.Name == "headfront" then front = x end
	end
	local face = (front.WorldPosition - head.WorldPosition).Unit
	d.geo = string.format("scale %.6f, Body height %.3f, feet y %.3f, Root at %s, pivot %s, PrimaryPart %s, Root.LookVector (%.2f, %.2f, %.2f), face dir (%.2f, %.2f, %.2f), AnimSaves -> %s",
		rig:GetScale(), body.Size.Y, body.Position.Y - body.Size.Y / 2, tostring(root.Position), tostring(rig:GetPivot().Position),
		rig.PrimaryPart and rig.PrimaryPart.Name or "nil", root.CFrame.LookVector.X, root.CFrame.LookVector.Y, root.CFrame.LookVector.Z,
		face.X, face.Y, face.Z, rig:FindFirstChild("AnimSaves") and (rig.AnimSaves.Value and rig.AnimSaves.Value:GetFullName() or "nil") or "(no AnimSaves)")
	d.animator = rig:FindFirstChildOfClass("AnimationController") and rig.AnimationController:FindFirstChildOfClass("Animator") ~= nil
	return d
end
local volt = describe(rigs.Volt)
local out = { "Volt: children " .. volt.children .. "; descendants " .. volt.descendants .. "; bones " .. volt.bones .. "; " .. volt.geo }
for _, name in { "Hoopla", "Knox" } do
	local d = describe(rigs[name])
	table.insert(out, string.format("%s: children same as Volt %s (%s); descendants %d (Volt %d); bones %d, order same as Volt %s; posed bones %d; scripts %d; Animator %s",
		name, tostring(d.children == volt.children), d.children, d.descendants, volt.descendants, d.bones, tostring(d.order == volt.order), d.posed, d.scripts, tostring(d.animator)))
	table.insert(out, "   Body " .. d.body .. (if d.body == volt.body then " (= Volt)" else " (DIFFERS from Volt: " .. volt.body .. ")"))
	table.insert(out, "   Root " .. d.root .. (if d.root == volt.root then " (= Volt)" else " (DIFFERS from Volt: " .. volt.root .. ")"))
	table.insert(out, "   " .. d.maps)
	table.insert(out, "   " .. d.geo)
end
return table.concat(out, "\n")
