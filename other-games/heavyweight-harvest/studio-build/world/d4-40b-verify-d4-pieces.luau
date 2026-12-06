assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-40b-verify-d4-pieces.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit, READ ONLY)
-- d4-40 counts the whole of Workspace.Map, where Drop 2 and 3 leave their own SurfaceGui modifiers, NPC rigs and inert slabs. This file runs the agent file's step-8 lists over the
-- Drop 4 pieces only: every instance at or under a piece marked D4, wherever the dressing has put it (home under Map, or parked in ServerStorage.SeasonParked), plus
-- ServerStorage.Templates.LanternFaces. Works in any dressing state; the two sets together are every Drop 4 piece.
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace.Map
local set: { Instance } = {}
local function collect(root: Instance)
	for _, c in root:GetChildren() do
		if c:GetAttribute("D4") then
			table.insert(set, c)
			for _, d in c:GetDescendants() do
				table.insert(set, d)
			end
		else
			collect(c)
		end
	end
end
collect(map)
local homeCount = #set
local pk = SS:FindFirstChild("SeasonParked")
if pk then
	collect(pk)
end
local parkedCount = #set - homeCount
local lf = SS.Templates:FindFirstChild("LanternFaces")
local tplCount = 0
if lf then
	for _, f in lf:GetChildren() do
		table.insert(set, f)
		tplCount += 1
		for _, d in f:GetDescendants() do
			table.insert(set, d)
			tplCount += 1
		end
	end
end
local r = { unanchored = {}, handles = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, tagged = {}, badMaterial = {}, meshParts = {}, guis = {}, scripts = {}, swappedWithTag = {} }
local parts, solids, neon = 0, 0, 0
for _, inst in set do
	local full = inst:GetFullName()
	if inst.Name == inst.ClassName then
		table.insert(r.defaultNames, full)
	end
	if inst:IsA("LuaSourceContainer") then
		table.insert(r.scripts, full)
	end
	if inst:IsA("LayerCollector") or inst:IsA("GuiBase2d") or inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
		table.insert(r.guis, full)
	end
	local tags = CS:GetTags(inst)
	if #tags > 0 then
		table.insert(r.tagged, full .. " [" .. table.concat(tags, ",") .. "]")
		if inst:GetAttribute("ShowWhen") then
			table.insert(r.swappedWithTag, full)
		end
	end
	if inst:IsA("MeshPart") then
		table.insert(r.meshParts, full)
	end
	if inst:IsA("BasePart") then
		parts += 1
		if not inst.Anchored then
			if inst.Parent and inst.Parent:IsA("Accessory") then
				table.insert(r.handles, full)
			else
				table.insert(r.unanchored, full)
			end
		end
		if inst.Material == Enum.Material.Neon then
			neon += 1
		elseif inst.Material ~= Enum.Material.SmoothPlastic then
			table.insert(r.badMaterial, full .. " " .. inst.Material.Name)
		end
		local s = { inst.Size.X, inst.Size.Y, inst.Size.Z }
		table.sort(s)
		if inst.CanCollide then
			solids += 1
			if s[1] < 1 then
				table.insert(r.thinSolid, full .. " " .. tostring(inst.Size))
			end
		elseif s[1] <= 2 and s[2] >= 4 and #tags == 0 and inst.Transparency < 1 then
			table.insert(r.phantomSlab, full .. " " .. tostring(inst.Size))
		end
	end
end
local out = { string.format("Drop 4 pieces: %d instances (%d at home under Map, %d parked in SeasonParked, %d under Templates.LanternFaces), %d BaseParts, %d CanCollide, %d Neon", #set, homeCount, parkedCount, tplCount, parts, solids, neon) }
for _, k in { "unanchored", "handles", "defaultNames", "thinSolid", "phantomSlab", "badMaterial", "meshParts", "guis", "scripts", "swappedWithTag", "tagged" } do
	table.insert(out, string.format("%s: %d %s", k, #r[k], table.concat(r[k], " | "):sub(1, 900)))
end
return table.concat(out, "\n")
