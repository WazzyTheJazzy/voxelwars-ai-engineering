assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-99d-roundtrip-d4-90.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau; needs _G.D4Install): the guard (FestivalField.TrailFence_PrizeBoardPost) is a D4 unit, so d4-90's own
-- undo/apply must carry it. A fingerprint of everything under Map, ServerStorage.SeasonParked and ServerStorage.Templates (path, class, and for a part its position, rotation, size, CanCollide, CanQuery, Anchored, Transparency,
-- Material and CollisionFidelity; every attribute; every tag) is taken, D4Install "undo" runs (the Drop 3 world: the guard is staged in Drop4Stage.New, the two unions stay: they carry no D4), D4Install "apply" runs (the
-- Drop 4 world again, pre-opening), the fingerprint is taken again and must be EQUAL. If anything fails in between, apply is run anyway so the place is never left in the Drop 3 layout.
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local MAP = workspace.Map
assert(MAP:GetAttribute("Layout") == "Drop4", "the round trip starts from Layout Drop4")
local function fingerprint(): { string }
	local lines: { string } = {}
	local function add(root: Instance, prefix: string)
		local rootName = root:GetFullName()
		for _, d in root:GetDescendants() do
			local parts = { prefix .. string.sub(d:GetFullName(), #rootName + 1), d.ClassName }
			if d:IsA("BasePart") then
				local p, s = d.Position, d.Size
				local rx, ry, rz = d.CFrame:ToOrientation()
				table.insert(parts, string.format("%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%s%s%s|%.2f|%s", p.X, p.Y, p.Z, s.X, s.Y, s.Z, rx, ry, rz, if d.CanCollide then "C" else "c", if d.CanQuery then "Q" else "q", if d.Anchored then "A" else "a", d.Transparency, d.Material.Name))
				if d:IsA("TriangleMeshPart") then
					table.insert(parts, d.CollisionFidelity.Name)
				end
			end
			local attrs = {}
			for k, v in d:GetAttributes() do
				table.insert(attrs, k .. "=" .. tostring(v))
			end
			table.sort(attrs)
			table.insert(parts, table.concat(attrs, ";"))
			local tags = CS:GetTags(d)
			table.sort(tags)
			table.insert(parts, table.concat(tags, ","))
			table.insert(lines, table.concat(parts, "|"))
		end
	end
	add(MAP, "Map")
	local parked = SS:FindFirstChild("SeasonParked")
	if parked then
		add(parked, "SS/SeasonParked")
	end
	local tpl = SS:FindFirstChild("Templates")
	if tpl then
		add(tpl, "SS/Templates")
	end
	table.sort(lines)
	return lines
end
local out = {}
local a = fingerprint()
table.insert(out, `fingerprint A: {#a} instances`)
local ok, err = pcall(function()
	local u = D.run("undo")
	table.insert(out, "undo: " .. u:split("\n")[1] .. " | " .. u:split("\n")[3] or "")
	local staged = SS:FindFirstChild("Drop4Stage") and SS.Drop4Stage:FindFirstChild("New")
	local guardStaged = staged and staged:FindFirstChild("FestivalField") and staged.FestivalField:FindFirstChild("TrailFence_PrizeBoardPost")
	table.insert(out, "after undo: Layout " .. tostring(MAP:GetAttribute("Layout")) .. "; guard staged in Drop4Stage.New/FestivalField: " .. tostring(guardStaged ~= nil) .. "; guard under Map: " .. tostring(MAP.FestivalField:FindFirstChild("TrailFence_PrizeBoardPost") ~= nil) .. "; unions still under FairPaths: " .. tostring(MAP.FairPaths:FindFirstChild("TrailFence_North") ~= nil and MAP.FairPaths:FindFirstChild("TrailFence_South") ~= nil))
	assert(guardStaged, "the guard was not staged by undo")
	assert(MAP.FestivalField:FindFirstChild("TrailFence_PrizeBoardPost") == nil, "the guard is still under Map after undo")
end)
if not ok then
	table.insert(out, "FAILED between: " .. tostring(err))
end
local ok2, err2 = pcall(function()
	local ap = D.run("apply")
	table.insert(out, "apply: " .. ap:split("\n")[1])
end)
if not ok2 then
	table.insert(out, "APPLY FAILED: " .. tostring(err2))
end
local b = fingerprint()
table.insert(out, `fingerprint B: {#b} instances; Layout {tostring(MAP:GetAttribute("Layout"))}`)
local equal = #a == #b
local diffs = {}
if equal then
	for i = 1, #a do
		if a[i] ~= b[i] then
			equal = false
			if #diffs < 6 then
				table.insert(diffs, "A: " .. a[i]:sub(1, 260) .. "\n   B: " .. b[i]:sub(1, 260))
			end
		end
	end
else
	local setB = {}
	for _, l in b do
		setB[l] = (setB[l] or 0) + 1
	end
	for _, l in a do
		if setB[l] then
			setB[l] -= 1
			if setB[l] == 0 then
				setB[l] = nil
			end
		elseif #diffs < 6 then
			table.insert(diffs, "only in A: " .. l:sub(1, 260))
		end
	end
	for l in setB do
		if #diffs < 12 then
			table.insert(diffs, "only in B: " .. l:sub(1, 260))
		end
	end
end
table.insert(out, "fingerprints EQUAL: " .. tostring(equal))
for _, d in diffs do
	table.insert(out, "   " .. d)
end
local guard = MAP.FestivalField:FindFirstChild("TrailFence_PrizeBoardPost")
table.insert(out, string.format("guard after apply: %s, D4 %s, at (%.2f, %.2f, %.2f), CanCollide %s CanQuery %s; Map BaseParts %d", if guard then "under FestivalField" else "MISSING", tostring(guard and guard:GetAttribute("D4")), if guard then (guard :: BasePart).Position.X else 0, if guard then (guard :: BasePart).Position.Y else 0, if guard then (guard :: BasePart).Position.Z else 0, tostring(guard and (guard :: BasePart).CanCollide), tostring(guard and (guard :: BasePart).CanQuery), (function()
	local n = 0
	for _, d in MAP:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end)()))
return table.concat(out, "\n")
