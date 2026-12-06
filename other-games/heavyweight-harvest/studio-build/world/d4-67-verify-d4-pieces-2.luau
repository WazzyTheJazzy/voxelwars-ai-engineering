assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-67-verify-d4-pieces-2.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109; Edit, READ ONLY)
-- d4-40b over the Drop 4 pieces, now that the experience-designer is building GUIs in the same Studio: every instance at or under a piece marked D4 (at home under Map or parked in
-- ServerStorage.SeasonParked) plus Templates.LanternFaces, with the step-8 lists. The designer's SurfaceGuis (and every instance below one) are NOT defects: they are counted and LISTED apart
-- (top-most GUI, the part it sits on, how many instances it holds) and left out of the default-name, tag and script lists; nothing here touches or removes them.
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
local function inGui(inst: Instance): boolean
	local cur: Instance? = inst
	while cur do
		if cur:IsA("SurfaceGui") or cur:IsA("BillboardGui") or cur:IsA("ScreenGui") then
			return true
		end
		cur = cur.Parent
	end
	return false
end
local r = { unanchored = {}, handles = {}, defaultNames = {}, thinSolid = {}, phantomSlab = {}, tagged = {}, badMaterial = {}, meshParts = {}, scripts = {}, swappedWithTag = {} }
local guiTop, guiInstances = {}, 0
local parts, solids, neon = 0, 0, 0
for _, inst in set do
	local full = inst:GetFullName()
	if inGui(inst) then
		guiInstances += 1
		if inst:IsA("SurfaceGui") or inst:IsA("BillboardGui") then
			table.insert(guiTop, string.format("%s: %s on %s (%d instances inside)", inst.Name, inst.ClassName, (full:gsub("^Workspace%.Map%.", "")), #inst:GetDescendants()))
		end
		continue
	end
	if inst.Name == inst.ClassName then
		table.insert(r.defaultNames, full)
	end
	if inst:IsA("LuaSourceContainer") then
		table.insert(r.scripts, full)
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
				table.insert(r.thinSolid, full .. " " .. string.format("(%.1f, %.1f, %.1f)", inst.Size.X, inst.Size.Y, inst.Size.Z))
			end
		elseif s[1] <= 2 and s[2] >= 4 and #tags == 0 and inst.Transparency < 1 then
			table.insert(r.phantomSlab, full .. " " .. string.format("(%.1f, %.1f, %.1f)", inst.Size.X, inst.Size.Y, inst.Size.Z))
		end
	end
end
table.sort(guiTop)
local out = { string.format("Drop 4 pieces: %d instances (%d at home under Map, %d parked in SeasonParked, %d under Templates.LanternFaces), %d BaseParts, %d CanCollide, %d Neon; the experience-designer's GUIs inside them (left alone): %d SurfaceGui/BillboardGui, %d instances in all", #set, homeCount, parkedCount, tplCount, parts, solids, neon, #guiTop, guiInstances) }
for _, k in { "unanchored", "handles", "defaultNames", "thinSolid", "phantomSlab", "badMaterial", "meshParts", "scripts", "swappedWithTag", "tagged" } do
	table.insert(out, string.format("%s: %d %s", k, #r[k], table.concat(r[k], " | "):sub(1, 1400)))
end
table.insert(out, "GUIs listed (not mine): " .. (if #guiTop == 0 then "none yet" else "\n  " .. table.concat(guiTop, "\n  ")))
return table.concat(out, "\n")
