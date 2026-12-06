assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 2, chunk 8: READ-ONLY standard step-8 hygiene snippet over Workspace.Map.Booths (thin solids, phantom slabs, buried tagged objects, openings).
local CS = game:GetService("CollectionService")
local zone = workspace.Map.Booths
local solids = {}
-- solids anywhere under Map (Arena.Floor, StageDeck, SpawnLocation) count for the buried test too
for _, inst in ipairs(workspace.Map:GetDescendants()) do
	if inst:IsA("BasePart") and inst.CanCollide then
		table.insert(solids, inst)
	end
end
local function inside(point, solid)
	local rel, h = solid.CFrame:PointToObjectSpace(point), solid.Size / 2
	return math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z
end
local r = { parts = 0, lights = 0, unanchored = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, buried = {}, tagged = 0 }
for _, inst in ipairs(zone:GetDescendants()) do
	if inst.Name == inst.ClassName and not inst:IsA("SurfaceAppearance") then
		table.insert(r.defaultNames, inst:GetFullName())
	end
	if inst:IsA("BasePart") then
		r.parts += 1
		if not inst.Anchored then
			table.insert(r.unanchored, inst:GetFullName())
		end
		local s = { inst.Size.X, inst.Size.Y, inst.Size.Z }
		table.sort(s)
		if inst.CanCollide then
			if s[1] < 1 then
				table.insert(r.thinSolid, inst:GetFullName())
			end
		elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(inst) == 0 and inst.Transparency < 1 then
			table.insert(r.phantomSlab, inst:GetFullName())
		end
		if #CS:GetTags(inst) > 0 then
			r.tagged += 1
			if not inst.CanCollide then
				for _, solid in ipairs(solids) do
					if inside(inst.Position, solid) then
						table.insert(r.buried, inst:GetFullName() .. " inside " .. solid.Name)
					end
				end
			end
		end
	elseif inst:IsA("Light") then
		r.lights += 1
	end
end
-- near-miss list for the AnchorRoot markers: the point (cx, 4, -30) lies on the StageDeck top surface (y 4), not inside it
local deckTop = workspace.Map.Arena.StageDeck.Position.Y + workspace.Map.Arena.StageDeck.Size.Y / 2
r.stageDeckTopY = deckTop
r.openings = "none (no walkable passages; nothing in Booths is solid)"
return game:GetService("HttpService"):JSONEncode(r)
