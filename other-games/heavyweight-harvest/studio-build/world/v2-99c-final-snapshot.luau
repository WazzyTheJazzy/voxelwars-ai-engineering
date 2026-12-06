-- v2-99c-final-snapshot.luau  (world-builder, giant-pumpkin v2 drop 1, parts A + B)  READ ONLY (one temporary probe Part, destroyed in the same chunk)
-- Final as-built snapshot taken just before the report: scratch objects, BaseParts per zone folder, tags under Map, scripts, anchoring, default names, thin solids, phantom slabs,
-- enabled spawns, the arrival / camera / host marks of the six patches, the Rosette top (template + preview), ScaleDisplay clearance, prompts, props, people, stall, cart, leaf sources,
-- FreeDecor, interactive-object overlaps (precise GetPartsInPart; a face-to-face contact within the query tolerance is reported too, see v2-99d) and Lighting.
-- Result of the run recorded in reports/v2/07-world-builder.md.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local L = game:GetService("Lighting")
local map = workspace:FindFirstChild("Map")
if not map then return "MISSING: Workspace.Map" end
local out = {}
local function add(s) out[#out + 1] = s end
local function f(v) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
local function c3(c) return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)) end
local function section(name, fn)
	local ok, err = pcall(fn)
	if not ok then add("SECTION ERROR " .. name .. ": " .. tostring(err)) end
end
local function inRig(inst)
	local m = inst:FindFirstAncestorOfClass("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") then return true end
		m = m:FindFirstAncestorOfClass("Model")
	end
	return false
end
local function countParts(root)
	local n = root:IsA("BasePart") and 1 or 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end
local function short(list)
	local r = {}
	for _, n in ipairs(list) do r[#r + 1] = (n:gsub("^Workspace%.Map%.", "")) end
	return #r == 0 and "none" or table.concat(r, "; ")
end
local desc = map:GetDescendants()

section("scratch", function()
	local ws = {}
	for _, c in ipairs(workspace:GetChildren()) do ws[#ws + 1] = c.Name .. "(" .. c.ClassName .. ")" end
	add("WORKSPACE CHILDREN: " .. table.concat(ws, ", "))
	local ss = {}
	for _, c in ipairs(SS:GetChildren()) do ss[#ss + 1] = c.Name .. "(" .. c.ClassName .. ")" end
	add("SERVERSTORAGE CHILDREN: " .. table.concat(ss, ", "))
	local ra = {}
	local assets = RS:FindFirstChild("Assets")
	if assets then
		for _, c in ipairs(assets:GetChildren()) do ra[#ra + 1] = c.Name .. "(" .. c.ClassName .. ")" end
	end
	add("REPLICATEDSTORAGE.ASSETS CHILDREN: " .. table.concat(ra, ", "))
end)

section("counts", function()
	local total = 0
	for _, d in ipairs(desc) do
		if d:IsA("BasePart") then total += 1 end
	end
	local perZone = {}
	for _, z in ipairs(map:GetChildren()) do
		local cp = 0
		for _, d in ipairs(z:GetDescendants()) do
			if CS:HasTag(d, "CameraPoint") then cp += 1 end
		end
		perZone[#perZone + 1] = z.Name .. "(" .. z.ClassName .. ")=" .. countParts(z) .. " parts, cameraPoints " .. cp
	end
	add("MAP BASEPARTS " .. total .. " | " .. table.concat(perZone, " | "))
	local tagCount = {}
	for _, d in ipairs(desc) do
		for _, t in ipairs(CS:GetTags(d)) do tagCount[t] = (tagCount[t] or 0) + 1 end
	end
	local tl = {}
	for t, n in pairs(tagCount) do tl[#tl + 1] = t .. "=" .. n end
	table.sort(tl)
	add("TAGS UNDER MAP: " .. table.concat(tl, " "))
end)

section("hygiene", function()
	local scripts, unanch, unanchRig, defaults, defaultsRig, thin, phantom, collide = 0, {}, 0, {}, 0, {}, {}, 0
	for _, d in ipairs(desc) do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		local rig = inRig(d)
		if d.Name == d.ClassName then
			if rig then defaultsRig += 1 else defaults[#defaults + 1] = d:GetFullName() end
		end
		if d:IsA("BasePart") then
			if not d.Anchored then
				if rig then unanchRig += 1 else unanch[#unanch + 1] = d:GetFullName() end
			end
			local s = { d.Size.X, d.Size.Y, d.Size.Z }
			table.sort(s)
			if d.CanCollide then
				collide += 1
				if s[1] < 1 and not rig then thin[#thin + 1] = d:GetFullName() end
			elseif s[1] <= 2 and s[2] >= 4 and #CS:GetTags(d) == 0 and d.Transparency < 1 then
				phantom[#phantom + 1] = d:GetFullName()
			end
		end
	end
	add(string.format("HYGIENE scripts under Map: %d | unanchored outside rigs: %s | unanchored rig limbs/handles: %d | default-named outside rigs: %s | default-named inside rigs: %d | CanCollide parts: %d | thin solids (<1 stud, outside rigs): %s", scripts, short(unanch), unanchRig, short(defaults), defaultsRig, collide, short(thin)))
	add("PHANTOM SLABS (untagged, non-colliding, visible, thinnest <= 2 and next >= 4): " .. short(phantom))
end)

section("spawns", function()
	local sp = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("SpawnLocation") then
			sp[#sp + 1] = d:GetFullName() .. " enabled=" .. tostring(d.Enabled) .. " neutral=" .. tostring(d.Neutral) .. " pos=" .. f(d.Position) .. " collide=" .. tostring(d.CanCollide) .. " anchored=" .. tostring(d.Anchored)
		end
	end
	add("SPAWNS: " .. table.concat(sp, " | "))
end)

section("marks", function()
	for i = 1, 6 do
		local g = map.Patches["Patch" .. i].Gate
		local a, c, h = g:FindFirstChild("ArrivalPoint"), g:FindFirstChild("SpawnCameraMark"), g:FindFirstChild("HostMark")
		add(string.format("Patch%d arrival %s yawY %.1f class=%s | camMark %s | hostMark %s", i, a and f(a.Position) or "MISSING", a and a.Orientation.Y or 0, a and a.ClassName or "?", c and f(c.Position) or "MISSING", h and f(h.Position) or "MISSING"))
	end
end)

section("rosette", function()
	for _, spec in ipairs({ { "TEMPLATE", SS.Templates.Pumpkin }, { "PREVIEW", RS.Assets.PumpkinPreview } }) do
		local label, model = spec[1], spec[2]
		local r = model:FindFirstChild("Rosette", true)
		if not r then
			add(label .. " Rosette MISSING")
		else
			local piv = model:GetPivot()
			local topPoint = Vector3.new(r.Position.X, r.Position.Y + r.Size.Y / 2, r.Position.Z)
			local rel = piv:PointToObjectSpace(topPoint)
			add(string.format("%s %s: %s pos=%s size=%s worldTopY=%.3f topInPivotFrameY=%.3f transp=%.2f usePartColor=%s color=%s collide=%s query=%s touch=%s modelParts=%d modelPivot=%s", label, model:GetFullName(), r.ClassName, f(r.Position), f(r.Size), topPoint.Y, rel.Y, r.Transparency, tostring(r.UsePartColor), r.Color:ToHex(), tostring(r.CanCollide), tostring(r.CanQuery), tostring(r.CanTouch), countParts(model), f(piv.Position)))
		end
	end
end)

section("stage", function()
	local st = map.Hub.WeighStage
	local d, pl, wm = st.ScaleDisplay, st.ScalePlatform, st.WeighCameraMark
	local tower = st:FindFirstChild("ScaleTower", true)
	local platTop = pl.Position.Y + pl.Size.Y / 2
	add(string.format("STAGE ScaleDisplay pos=%s size=%s bottom=%.2f platformTop=%.2f clearance=%.2f collide=%s | ScaleTower %s parts=%d | WeighCameraMark pos=%s look=%s collide=%s query=%s touch=%s transp=%.1f", f(d.Position), f(d.Size), d.Position.Y - d.Size.Y / 2, platTop, d.Position.Y - d.Size.Y / 2 - platTop, tostring(d.CanCollide), tower and tower.ClassName or "MISSING", tower and countParts(tower) or 0, f(wm.Position), f(wm.CFrame.LookVector), tostring(wm.CanCollide), tostring(wm.CanQuery), tostring(wm.CanTouch), wm.Transparency))
	local kids = {}
	for _, c in ipairs(d:GetChildren()) do kids[#kids + 1] = c.Name .. "(" .. c.ClassName .. ")" end
	add("ScaleDisplay children: " .. table.concat(kids, ", "))
end)

section("prompts", function()
	local styles, n = {}, 0
	for _, d in ipairs(desc) do
		if d:IsA("ProximityPrompt") then
			n += 1
			styles[d.Style.Name] = (styles[d.Style.Name] or 0) + 1
		end
	end
	local l = {}
	for s, c in pairs(styles) do l[#l + 1] = s .. "=" .. c end
	table.sort(l)
	local shop = map.Hub.SeedStall.Counter:FindFirstChild("ShopPrompt")
	add("PROMPTS under Map: " .. n .. " (" .. table.concat(l, " ") .. ") | ShopPrompt style " .. (shop and shop.Style.Name or "MISSING") .. " key " .. (shop and shop.KeyboardKeyCode.Name or "?"))
end)

section("props", function()
	local props = RS.Assets.Props
	local l = {}
	for _, c in ipairs(props:GetChildren()) do
		l[#l + 1] = c.Name .. "(" .. c.ClassName .. ", " .. countParts(c) .. " parts)"
	end
	add("ASSETS.PROPS: " .. table.concat(l, ", "))
end)

section("people", function()
	for _, r in ipairs(map.Hub.People:GetChildren()) do
		local root = r:FindFirstChild("HumanoidRootPart")
		local acc = 0
		for _, d in ipairs(r:GetDescendants()) do
			if d:IsA("Accessory") then acc += 1 end
		end
		add(string.format("NPC %s root=%s anchoredRoot=%s parts=%d accessories=%d role=%s home=%s tags=%s", r.Name, root and f(root.Position) or "?", tostring(root and root.Anchored), countParts(r), acc, tostring(r:GetAttribute("Role")), tostring(r:GetAttribute("Home")), table.concat(CS:GetTags(r), ",")))
	end
end)

section("stall", function()
	local stall = map.Hub.SeedStall
	local crates = {}
	for _, c in ipairs(stall.Crates:GetChildren()) do crates[#crates + 1] = c.Name .. f(c.Position) .. "/" .. f(c.Size) end
	local cm = stall.CustomerMark
	add("STALL crates: " .. table.concat(crates, " ") .. " | CustomerMark " .. f(cm.Position) .. " size " .. f(cm.Size) .. " collide=" .. tostring(cm.CanCollide))
end)

section("cart", function()
	local fp = map.FairPaths
	local cart = fp.SeedCart
	add(string.format("SEEDCART parts=%d pivot=%s primaryPart=%s", countParts(cart), f(cart:GetPivot().Position), tostring(cart.PrimaryPart)))
	local l = {}
	for _, c in ipairs(fp.CartRoute:GetChildren()) do l[#l + 1] = c.Name .. f(c.Position) .. " idx=" .. tostring(c:GetAttribute("RouteIndex")) end
	table.sort(l)
	add("CARTROUTE: " .. table.concat(l, " "))
end)

section("leaf", function()
	for _, d in ipairs(desc) do
		if d.Name:find("^LeafSource") then
			add(string.format("LEAFSOURCE %s pos=%s size=%s collide=%s query=%s transp=%.2f", d:GetFullName(), f(d.Position), f(d.Size), tostring(d.CanCollide), tostring(d.CanQuery), d.Transparency))
		end
	end
end)

section("freedecor", function()
	local l = {}
	for _, d in ipairs(CS:GetTagged("FreePatchDecor")) do
		l[#l + 1] = (d:GetFullName():gsub("^Workspace%.Map%.", "")) .. "(" .. d.ClassName .. ", " .. countParts(d) .. " parts)"
	end
	add("FREEDECOR (" .. #l .. "): " .. table.concat(l, "; "))
end)

section("overlaps", function()
	local probe = Instance.new("Part")
	probe.Name = "V2FinalProbe_Temp"
	probe.Anchored = true
	probe.CanCollide = false
	probe.CanQuery = false
	probe.Transparency = 1
	probe.Parent = workspace
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probe }
	local function solidsAt(cf, size)
		probe.Size = size
		probe.CFrame = cf
		local names = {}
		for _, h in ipairs(workspace:GetPartsInPart(probe, op)) do
			if h.CanCollide and not inRig(h) then names[#names + 1] = (h:GetFullName():gsub("^Workspace%.Map%.", "")) end
		end
		return #names == 0 and "none" or table.concat(names, ";")
	end
	local ok, err = pcall(function()
		for i = 1, 6 do
			local g = map.Patches["Patch" .. i].Gate
			local a = g.ArrivalPoint
			add(string.format("OVERLAP Patch%d: character volume at arrival: %s | HostMark: %s", i, solidsAt(CFrame.new(a.Position.X, 1.1 + 2.2, a.Position.Z), Vector3.new(2, 4.4, 2)), solidsAt(g.HostMark.CFrame, g.HostMark.Size)))
		end
		local cm = map.Hub.SeedStall.CustomerMark
		add("OVERLAP CustomerMark: " .. solidsAt(cm.CFrame, cm.Size))
		local wm = map.Hub.WeighStage.WeighCameraMark
		add("OVERLAP WeighCameraMark: " .. solidsAt(wm.CFrame, wm.Size))
		for _, c in ipairs(map.Hub.SeedStall.Crates:GetChildren()) do
			add("OVERLAP " .. c.Name .. ": " .. solidsAt(c.CFrame, c.Size))
		end
	end)
	probe:Destroy()
	if not ok then error(err) end
end)

add(string.format("LIGHTING ClockTime %.2f Brightness %.2f Ambient %s OutdoorAmbient %s", L.ClockTime, L.Brightness, c3(L.Ambient), c3(L.OutdoorAmbient)))
add("SCRATCH CHECK workspace probe leftover: " .. tostring(workspace:FindFirstChild("V2FinalProbe_Temp") ~= nil))
return table.concat(out, "\n")
