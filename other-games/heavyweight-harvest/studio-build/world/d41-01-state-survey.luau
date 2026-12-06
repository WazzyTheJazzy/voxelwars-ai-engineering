assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-01-state-survey.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- What ReplicatedStorage, ServerStorage, ReplicatedFirst and the Map hold before the 4.1 world build starts: tree to depth 2, the Dev attributes, the FolkMark and FairNpc tag counts, the Map and Hub part counts.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local out = {}
local function kids(inst, depth, prefix)
	for _, c in inst:GetChildren() do
		table.insert(out, prefix .. c.Name .. " (" .. c.ClassName .. ")")
		if depth > 1 then kids(c, depth - 1, prefix .. "  ") end
	end
end
table.insert(out, "== ReplicatedStorage (depth 2)")
kids(RS, 2, "  ")
table.insert(out, "== ServerStorage (depth 2)")
kids(SS, 2, "  ")
table.insert(out, "== SS attributes")
for k, v in SS:GetAttributes() do table.insert(out, "  " .. k .. " = " .. tostring(v)) end
table.insert(out, "== RS attributes")
for k, v in RS:GetAttributes() do table.insert(out, "  " .. k .. " = " .. tostring(v)) end
table.insert(out, "== ReplicatedFirst")
kids(game:GetService("ReplicatedFirst"), 2, "  ")
table.insert(out, "== FolkMark tagged: " .. #CS:GetTagged("FolkMark"))
local parts, hub, ff, fp = 0, 0, 0, 0
for _, d in workspace.Map:GetDescendants() do
	if d:IsA("BasePart") then
		parts += 1
		if d:IsDescendantOf(workspace.Map.Hub) then hub += 1 end
	end
end
table.insert(out, "Map parts " .. parts .. " Hub " .. hub)
table.insert(out, "FairNpc tagged: " .. #CS:GetTagged("FairNpc"))
table.insert(out, "Workspace children:")
for _, c in workspace:GetChildren() do table.insert(out, "  " .. c.Name .. " (" .. c.ClassName .. ")") end
return table.concat(out, "\n")
