assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5 cast import, chunk 19: WRITE (destroys only what this run's imports created). After the templates are built and back in
-- Assets.Rigs (chunks 4, 18) and the six clips moved out and proven (chunks 7-17), this destroys:
--   * Workspace.Hoopla_Import and Workspace.Knox_Import (the uploaded rig imports, 170 and 190 units tall) and their RBX_ANIMSAVES entries
--     "Hoopla_Import" / "Knox_Import" (each holds only the importer's 1-keyframe rest clip Armature|clip0|baselayer);
--   * the six Workspace "Scene" clip imports (upload off) and their six RBX_ANIMSAVES ObjectValues "Scene" pointing at them (empty since chunk 7);
--   * Workspace.RBX_MICROBONE_NODES, the Clip Editor's bone-helper folder, if the editor (closed from the ribbon) left it.
-- Guards: every model is a direct Workspace child with 23 Bones and one MeshPart; the two rig entries hold exactly that one rest clip; the six
-- clip entries are empty; exactly 2 + 6 pairs must match or nothing is destroyed. The templates' entries (Hoopla, Knox), FanRig_A's "Scene",
-- the two empty pilot "Scene" entries (Value nil), Volt and DJ_R15Rig are never candidates.
local saves = game.ServerStorage.RBX_ANIMSAVES
local function shape(model: Instance): (number, number, number)
	local bones, meshParts = 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			bones += 1
		elseif d:IsA("MeshPart") then
			meshParts += 1
		end
	end
	local _, size = (model :: Model):GetBoundingBox()
	return bones, meshParts, size.Y
end
local pairsToDestroy, problems = {}, {}
for _, entry in saves:GetChildren() do
	if not entry:IsA("ObjectValue") or entry.Value == nil then
		continue
	end
	local model = entry.Value
	if model.Parent ~= workspace or not model:IsA("Model") then
		continue
	end
	local bones, meshParts, height = shape(model)
	local children = entry:GetChildren()
	if (entry.Name == "Hoopla_Import" and model.Name == "Hoopla_Import") or (entry.Name == "Knox_Import" and model.Name == "Knox_Import") then
		if bones == 23 and meshParts == 1 and #children == 1 and children[1].Name == "Armature|clip0|baselayer" then
			table.insert(pairsToDestroy, { entry = entry, model = model, height = height })
		else
			table.insert(problems, entry.Name .. " does not match")
		end
	elseif entry.Name == "Scene" and model.Name == "Scene" then
		if bones == 23 and meshParts == 1 and #children == 0 and (math.abs(height - 170) < 0.5 or math.abs(height - 190) < 0.5) then
			table.insert(pairsToDestroy, { entry = entry, model = model, height = height })
		else
			table.insert(problems, string.format("Scene entry: bones %d, meshParts %d, children %d, height %.1f", bones, meshParts, #children, height))
		end
	end
end
assert(#pairsToDestroy == 8 and #problems == 0, string.format("expected 8 import pairs, found %d; problems: %s", #pairsToDestroy, table.concat(problems, "; ")))
local out = {}
for _, pair in pairsToDestroy do
	table.insert(out, string.format("destroyed entry %s and Workspace.%s (%.0f units tall)", pair.entry.Name, pair.model.Name, pair.height))
	pair.entry:Destroy()
	pair.model:Destroy()
end
local helpers = workspace:FindFirstChild("RBX_MICROBONE_NODES")
if helpers then
	helpers:Destroy()
	table.insert(out, "destroyed Workspace.RBX_MICROBONE_NODES (Clip Editor bone helpers)")
end
local remaining = {}
for i, entry in saves:GetChildren() do
	table.insert(remaining, string.format("%d. %s -> %s (%d)", i, entry.Name, entry:IsA("ObjectValue") and entry.Value and entry.Value:GetFullName() or "nil", #entry:GetChildren()))
end
table.insert(out, "RBX_ANIMSAVES now: " .. table.concat(remaining, " | "))
local names = {}
for _, child in workspace:GetChildren() do
	table.insert(names, child.Name)
end
table.insert(out, "Workspace now: " .. table.concat(names, ", "))
return table.concat(out, "\n")
