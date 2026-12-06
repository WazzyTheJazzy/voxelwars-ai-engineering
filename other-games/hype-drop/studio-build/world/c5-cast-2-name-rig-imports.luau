assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 2: WRITE (names only). The Import Queue (upload on, Creator Me, Rig Type Custom, rest clip
-- unticked) left two Workspace models named "Scene": HOOPLA (rigs.Hoopla.glb, 170 units tall) and KNOX (rigs.Knox.glb, 190 units tall).
-- They are told apart by height and renamed Hoopla_Import / Knox_Import, so the clip imports (also named "Scene") cannot be mistaken
-- for them. Their two RBX_ANIMSAVES entries (ObjectValues "Scene" holding the importer's 1-keyframe rest clip) are renamed the same way.
-- Guards: exactly two Workspace models named "Scene" with 23 Bones and one MeshPart, one 170 and one 190 units tall.
local found = {}
for _, c in workspace:GetChildren() do
	if c:IsA("Model") and c.Name == "Scene" then
		local bones, meshParts = 0, 0
		for _, d in c:GetDescendants() do
			if d:IsA("Bone") then
				bones += 1
			elseif d:IsA("MeshPart") then
				meshParts += 1
			end
		end
		local _, size = c:GetBoundingBox()
		table.insert(found, { model = c, bones = bones, meshParts = meshParts, height = size.Y })
	end
end
assert(#found == 2, "expected 2 Workspace models named Scene, found " .. #found)
local out = {}
for _, f in found do
	assert(f.bones == 23 and f.meshParts == 1, "unexpected import structure")
	local name = if math.abs(f.height - 170) < 0.5 then "Hoopla_Import" elseif math.abs(f.height - 190) < 0.5 then "Knox_Import" else nil
	assert(name, "unexpected height " .. f.height)
	assert(workspace:FindFirstChild(name) == nil, name .. " already exists")
	f.model.Name = name
	local renamedEntry = false
	for _, entry in game.ServerStorage.RBX_ANIMSAVES:GetChildren() do
		if entry:IsA("ObjectValue") and entry.Value == f.model then
			entry.Name = name
			renamedEntry = true
		end
	end
	local mesh = f.model:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	table.insert(out, string.format("%s: height %.1f, MeshId %s, RBX_ANIMSAVES entry renamed %s", name, f.height, mesh.MeshId, tostring(renamedEntry)))
end
return table.concat(out, "\n")
