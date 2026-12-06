assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 10: WRITE (destroys only what the import created). Once the six clips were moved into the
-- templates' own entries (chunk 4) and proven (chunks 6 and 8), this destroys the six import entries (RBX_ANIMSAVES ObjectValues named "Scene" whose Value is a
-- Workspace model named "Scene" and which no longer hold any KeyframeSequence) and the six Workspace "Scene" import models they point at. Guards: every entry
-- must be an ObjectValue, point at a Model named "Scene" that is a direct child of Workspace with exactly 23 Bones and one MeshPart, and be empty; exactly six
-- pairs must match or nothing is destroyed. Entries 1-5 (FanRig_A "Scene", the two empty pilot "Scene" entries with Value nil, "Volt", "DJ_R15Rig") are never touched.
local saves = game:GetService("ServerStorage"):FindFirstChild("RBX_ANIMSAVES")
assert(saves, "RBX_ANIMSAVES missing")

local pairsToDestroy = {}
local skipped = {}
for index, entry in saves:GetChildren() do
	if entry:IsA("ObjectValue") and entry.Name == "Scene" and entry.Value ~= nil then
		local model = entry.Value
		if model:IsA("Model") and model.Name == "Scene" and model.Parent == workspace then
			local bones, meshParts = 0, 0
			for _, descendant in model:GetDescendants() do
				if descendant:IsA("Bone") then
					bones += 1
				elseif descendant:IsA("MeshPart") then
					meshParts += 1
				end
			end
			local children = #entry:GetChildren()
			if bones == 23 and meshParts == 1 and children == 0 then
				table.insert(pairsToDestroy, { index = index, entry = entry, model = model })
			else
				table.insert(skipped, string.format("entry %d: bones %d, meshParts %d, children %d", index, bones, meshParts, children))
			end
		end
	end
end
assert(#pairsToDestroy == 6 and #skipped == 0, string.format("expected 6 matching import pairs and none skipped, found %d matching, skipped: %s", #pairsToDestroy, table.concat(skipped, "; ")))

local out = {}
for _, pair in pairsToDestroy do
	local cf, size = pair.model:GetBoundingBox()
	table.insert(out, string.format("destroyed entry %d (ObjectValue 'Scene') and its model Workspace.Scene at (%.1f, %.1f, %.1f), height %.1f studs", pair.index, cf.Position.X, cf.Position.Y, cf.Position.Z, size.Y))
	pair.entry:Destroy()
	pair.model:Destroy()
end
local remaining = {}
for index, entry in saves:GetChildren() do
	local value = if entry:IsA("ObjectValue") then (if entry.Value then entry.Value:GetFullName() else "nil") else "-"
	table.insert(remaining, string.format("%d. %s -> %s", index, entry.Name, value))
end
table.insert(out, "RBX_ANIMSAVES now: " .. table.concat(remaining, " | "))
local names = {}
for _, child in workspace:GetChildren() do
	table.insert(names, child.Name .. "(" .. child.ClassName .. ")")
end
table.insert(out, "Workspace children now: " .. table.concat(names, ", "))
return table.concat(out, "\n")
