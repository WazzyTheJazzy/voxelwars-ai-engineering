assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-66-proof-collision-v2.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109, items 1 to 3; Edit; READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- What d4-45 (rays at single pieces) does not say about the three changes, by actual collision shape (workspace:GetPartsInPart; a probe part that is never collidable and is destroyed at the end):
--  1 border   the five Border pieces' CanCollide and CollisionFidelity read directly; each one is a thin strip or a small block, so Box fills nothing it should not
--  2 arch     FieldArchCrossbar collides with nothing and nothing collidable stands in the doorway above the posts: probes over the doorway at the crossbar's height (y 10..13) and over the whole
--             doorway column (x 85.6..94.4, y 1.1..13, z -60.25..-58.75: 0.1 inside the posts' inner faces, because a probe that merely touches a face counts as a hit) in the OPEN dressing find
--             no collidable part; the posts are still solid (probes at x 85 and 95)
--  3 garland  Lights and Beams collide with nothing and nothing collidable hangs over the walk: a probe over the BedWalk's centre strip (x 100..190, y 2..14, z -148..-146) finds no collidable
--             part; a probe at the first gantry's posts (x 100, z -142.5 and -151.5) still finds the Posts; the lowest point of Lights and Beams is read (the limit for a non-colliding piece over a
--             route is 7 studs)
--  4 gate     the gate opening (x 85.6..94.4, y 1.1..5, z -61..-57): open dressing 0 collidable parts, pre-opening the closed Gate fills it
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local ff = map.FestivalField
local out = {}
local op = OverlapParams.new()
local probe = Instance.new("Part")
probe.Name = "D4CollisionProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.Transparency = 1
probe.Parent = workspace
local function solidsIn(label: string, cf: CFrame, size: Vector3): { string }
	probe.Size = size
	probe.CFrame = cf
	local names = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		if p ~= probe and p.CanCollide and p:IsDescendantOf(map) then
			table.insert(names, (p:GetFullName():gsub("^Workspace%.Map%.", "")))
		end
	end
	table.sort(names)
	return names
end
local function box(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number): (CFrame, Vector3)
	return CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0)
end
local function line(label: string, names: { string }, expectNone: boolean)
	table.insert(out, string.format("%s: %d collidable %s%s -> %s", label, #names, if #names == 1 then "part" else "parts", if #names > 0 then " [" .. table.concat(names, ", ") .. "]" else "", if (#names == 0) == expectNone then "PASS" else "FAIL"))
end

local ok, err = pcall(function()
	-- 1 border
	local border = {}
	local allOk = true
	for _, c in ff.Border:GetChildren() do
		local p = c :: any
		table.insert(border, string.format("%s cc=%s %s %.1f x %.1f x %.1f", p.Name, tostring(p.CanCollide), if p:IsA("UnionOperation") then p.CollisionFidelity.Name else p.ClassName, p.Size.X, p.Size.Y, p.Size.Z))
		allOk = allOk and p.CanCollide == true
	end
	table.sort(border)
	table.insert(out, string.format("1 Border (%d pieces; every one CanCollide true -> %s): %s", #ff.Border:GetChildren(), if allOk and #ff.Border:GetChildren() == 5 then "PASS" else "FAIL", table.concat(border, " | ")))

	-- 2 the arch, open dressing
	D.dress("open")
	local cb: any = ff.Entrance.FieldArchCrossbar
	table.insert(out, string.format("2 FieldArchCrossbar: %s CanCollide %s CanQuery %s CanTouch %s, tags %d, ShowWhen %s, y %.2f..%.2f -> %s", cb.ClassName, tostring(cb.CanCollide), tostring(cb.CanQuery), tostring(cb.CanTouch), #game:GetService("CollectionService"):GetTags(cb), tostring(cb:GetAttribute("ShowWhen")), cb.Position.Y - cb.Size.Y / 2, cb.Position.Y + cb.Size.Y / 2, if not cb.CanCollide then "PASS" else "FAIL"))
	local arch: any = ff.Entrance.FieldArch
	table.insert(out, string.format("   FieldArch: %s %s CanCollide %s size %.1f x %.1f x %.1f at (%.1f, %.1f, %.1f); the same parent (%s) and name as before", arch.ClassName, arch.CollisionFidelity.Name, tostring(arch.CanCollide), arch.Size.X, arch.Size.Y, arch.Size.Z, arch.Position.X, arch.Position.Y, arch.Position.Z, arch.Parent.Name))
	local cf, sz = box(85.6, 10, -60.25, 94.4, 13, -58.75)
	line("   doorway at the crossbar's height (x 85.6..94.4, y 10..13)", solidsIn("top", cf, sz), true)
	cf, sz = box(85.6, 1.1, -60.25, 94.4, 13, -58.75)
	line("   whole doorway column (x 85.6..94.4, y 1.1..13)", solidsIn("column", cf, sz), true)
	cf, sz = box(84.6, 1.1, -59.9, 85.4, 10.9, -59.1)
	line("   west post (x 84.6..85.4, y 1.1..10.9)", solidsIn("west post", cf, sz), false)
	cf, sz = box(94.6, 1.1, -59.9, 95.4, 10.9, -59.1)
	line("   east post (x 94.6..95.4, y 1.1..10.9)", solidsIn("east post", cf, sz), false)
	cf, sz = box(84, 11.1, -60.2, 96, 12.4, -58.8)
	line("   the crossbar's own volume (x 84..96, y 11.1..12.4)", solidsIn("crossbar", cf, sz), true)

	-- 3 the garland over the walk
	local gw = ff.Decor.LanternGarland_Walk
	for _, n in { "Lights", "Beams" } do
		local u: any = gw[n]
		table.insert(out, string.format("3 LanternGarland_Walk.%s: %s %s CanCollide %s CanQuery %s CastShadow %s; y %.3f..%.3f (a non-colliding piece over a route must stay at 7 or more: %s); tags %d", n, u.ClassName, u.Material.Name, tostring(u.CanCollide), tostring(u.CanQuery), tostring(u.CastShadow), u.Position.Y - u.Size.Y / 2, u.Position.Y + u.Size.Y / 2, if u.Position.Y - u.Size.Y / 2 >= 7 and not u.CanCollide then "PASS" else "FAIL", #game:GetService("CollectionService"):GetTags(u)))
	end
	cf, sz = box(100, 2, -148, 190, 14, -146)
	line("   the walk's centre strip (x 100..190, y 2..14, z -148..-146)", solidsIn("strip", cf, sz), true)
	cf, sz = box(99.4, 2, -143.2, 100.6, 9, -141.8)
	line("   first gantry, post at z -142.5 (x 99.4..100.6)", solidsIn("post", cf, sz), false)
	cf, sz = box(99.4, 2, -153.2, 100.6, 9, -151.8)
	line("   first gantry, post at z -151.5", solidsIn("post", cf, sz), false)
	cf, sz = box(99.4, 7.8, -147.6, 100.6, 9.4, -146.4)
	line("   under the first beam, on the centre line (x 99.4..100.6, y 7.8..9.4)", solidsIn("beam centre", cf, sz), true)

	-- 4 the gate opening in the open and the pre-opening dressing
	cf, sz = box(85.6, 1.1, -61, 94.4, 5, -57)
	line("4 gate opening (x 85.6..94.4, y 1.1..5, z -61..-57), open dressing", solidsIn("gate open", cf, sz), true)
	D.dress("preopen")
	line("  gate opening, pre-opening dressing (the closed Gate leaf must fill it)", solidsIn("gate closed", cf, sz), false)
end)
probe:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; probe removed: " .. tostring(workspace:FindFirstChild("D4CollisionProbe") == nil))
return table.concat(out, "\n")
