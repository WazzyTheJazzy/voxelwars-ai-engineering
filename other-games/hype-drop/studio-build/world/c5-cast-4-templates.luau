assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 4: WRITE. Builds ReplicatedStorage.Assets.Rigs.Hoopla and ReplicatedStorage.Assets.Rigs.Knox
-- exactly like Rigs.Volt (world/p3-socket-3-volt.luau): a CLONE of the import (Workspace.Hoopla_Import / Knox_Import stay until the
-- templates verify), Mesh_0 renamed Body (A2: anchored, no collide/query/touch/shadow, CollisionFidelity Box, RenderFidelity Automatic,
-- DoubleSided false, all four maps kept), scaled so HOOPLA is 6 studs (1.7 m, like VOLT) and KNOX 6 x 190/170 = 6.706 studs (1.9 m, the
-- same model scale 0.035294), a Root Part (1x1x1, Transparency 1, anchored, no collide/query/touch/shadow) at the feet centre as
-- PrimaryPart with PivotOffset identity, the model turned 180 degrees about Y so it faces +Z (both imports face -Z: headfront is at -Z of
-- Head), and an Animator under the AnimationController (the import has none). Built in Workspace (CollisionFidelity silently stays
-- Default outside Workspace), then moved into Assets.Rigs.
-- The clone's AnimSaves ObjectValue still points at the import's RBX_ANIMSAVES entry, which goes away with the import, so it is cleared
-- here (Value nil); the Clip Editor's own entry is wired to it in a later step (report 10 finding 38).
-- Re-running replaces only Assets.Rigs.Hoopla / Knox and stray Workspace.Hoopla / Knox. Run through execute_luau, datamodel_type "Edit".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JOBS = {
	{ name = "Hoopla", import = "Hoopla_Import", height = 6.0 },
	{ name = "Knox", import = "Knox_Import", height = 6.0 * 190 / 170 },
}
local rigs = ReplicatedStorage.Assets:FindFirstChild("Rigs")
assert(rigs and rigs:FindFirstChild("Volt"), "Assets.Rigs.Volt missing")

local out = {}
for _, job in JOBS do
	local imported = workspace:FindFirstChild(job.import)
	assert(imported and imported:FindFirstChild("Mesh_0"), "Workspace." .. job.import .. " missing")
	local old = rigs:FindFirstChild(job.name)
	if old then
		old:Destroy()
	end
	local stray = workspace:FindFirstChild(job.name)
	if stray then
		stray:Destroy()
	end

	local rig = imported:Clone()
	rig.Name = job.name
	local body = rig:FindFirstChild("Mesh_0") :: MeshPart
	body.Name = "Body"
	rig.Parent = workspace

	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.CastShadow = false
	body.CollisionFidelity = Enum.CollisionFidelity.Box
	body.RenderFidelity = Enum.RenderFidelity.Automatic
	body.DoubleSided = false

	-- facing before the turn: the import must face -Z
	local head, front
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") and d.Name == "Head" then
			head = d
		elseif d:IsA("Bone") and d.Name == "headfront" then
			front = d
		end
	end
	assert(head and front, job.name .. ": Head/headfront bones missing")
	assert((front.WorldPosition - head.WorldPosition).Z < 0, job.name .. ": import does not face -Z")

	if math.abs(rig:GetScale() - 1) < 1e-6 then
		rig.PrimaryPart = body
		rig:ScaleTo(job.height / body.Size.Y)
	end

	local cf, size = rig:GetBoundingBox()
	local feet = Vector3.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
	local root = rig:FindFirstChild("Root")
	if not root then
		root = Instance.new("Part")
		root.Name = "Root"
		root.Size = Vector3.new(1, 1, 1)
		root.Transparency = 1
		root.Anchored = true
		root.CanCollide = false
		root.CanQuery = false
		root.CanTouch = false
		root.CastShadow = false
		root.CFrame = CFrame.new(feet)
		root.Parent = rig
	end
	rig.PrimaryPart = root
	root.PivotOffset = CFrame.new()
	rig:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))

	local controller = rig:FindFirstChildOfClass("AnimationController")
	assert(controller, job.name .. " has no AnimationController")
	if not controller:FindFirstChildOfClass("Animator") then
		local animator = Instance.new("Animator")
		animator.Name = "Animator"
		animator.Parent = controller
	end

	local pointer = rig:FindFirstChild("AnimSaves")
	if pointer and pointer:IsA("ObjectValue") then
		pointer.Value = nil
	end

	rig.Parent = rigs

	local face = front.WorldPosition - head.WorldPosition
	local cf2, size2 = rig:GetBoundingBox()
	table.insert(out, string.format("%s: scale %.6f, Body %s, Body min y %.3f, model bbox %s, pivot %s, Root LookVector (%.2f, %.2f, %.2f), headfront-Head z %.3f, Animator %s",
		job.name, rig:GetScale(), tostring(body.Size), body.Position.Y - body.Size.Y / 2, tostring(size2), tostring(rig:GetPivot().Position),
		root.CFrame.LookVector.X, root.CFrame.LookVector.Y, root.CFrame.LookVector.Z, face.Z, tostring(controller:FindFirstChildOfClass("Animator") ~= nil)))
end
return table.concat(out, "\n")
