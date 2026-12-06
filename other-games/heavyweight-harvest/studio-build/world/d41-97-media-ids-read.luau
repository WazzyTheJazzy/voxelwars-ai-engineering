assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-97-media-ids-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The media ids a template carries (MeshParts' MeshId and TextureID, Decal textures, WrapTarget and others), against the same on one of the six Hub rigs, so the report can say which ids are new (content-lint C3).
local function collect(root: Instance): { [string]: number }
	local ids: { [string]: number } = {}
	local list = root:GetDescendants()
	table.insert(list, 1, root)
	for _, d in list do
		for _, p in { "MeshId", "TextureID", "Texture", "CageMeshId", "ReferenceMeshId", "SoundId", "AnimationId" } do
			local ok, v = pcall(function() return (d :: any)[p] end)
			if ok and type(v) == "string" and v ~= "" then
				ids[p .. "=" .. v] = (ids[p .. "="  .. v] or 0) + 1
			end
		end
	end
	return ids
end
local out = {}
local people = game:GetService("ReplicatedStorage").Assets.People
local hub = workspace.Map.Hub.People.Fairgoer1
local hubIds = collect(hub)
local allNew: { [string]: boolean } = {}
for _, name in { "Rosie", "Bert", "FolkParent", "FolkChild", "RosieCostumeHat", "BertCostumeHat", "FolkParentCostumeHat", "FolkChildCostumeHat" } do
	local ids = collect(people[name])
	local n, new = 0, {}
	for k in ids do
		n += 1
		if not hubIds[k] then
			new[k] = true
			allNew[k] = true
		end
	end
	local nl = {}
	for k in new do table.insert(nl, k) end
	table.sort(nl)
	table.insert(out, string.format("%s: %d distinct media references, %d not on Hub.People.Fairgoer1%s", name, n, #nl, if #nl > 0 then " (" .. table.concat(nl, "; "):sub(1, 400) .. ")" else ""))
end
local nl = {}
for k in allNew do table.insert(nl, k) end
table.sort(nl)
table.insert(out, "ids on templates and hats that Fairgoer1 does not carry: " .. (if #nl == 0 then "none" else table.concat(nl, "; "):sub(1, 900)))
local hl = {}
for k, v in hubIds do table.insert(hl, k .. " x" .. v) end
table.sort(hl)
table.insert(out, "Fairgoer1's own: " .. table.concat(hl, "; "):sub(1, 900))
return table.concat(out, "\n")
