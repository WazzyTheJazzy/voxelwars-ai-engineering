assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 6 (READ ONLY): final read-back of every PlateGui against the brief, and proof that nothing else moved.
-- Run through execute_luau (Edit). Brief: NameLabel within x 0.10..0.90; the three bottom labels within x 0.13..0.87 (>= 1 stud clear of each plate edge: 0.13 x 8 = 1.04 studs); TextSize unchanged
-- (80 / 48 / 48 / 48); the Phase 0 values were NameLabel 0.03/0.94, VenueLabel 0.04/0.30, FansLabel 0.36/0.32, TrophyLabel 0.70/0.26 (x / width), y and height identical to now.
local booths = workspace.Map.Booths
local EPS = 1e-4
local problems, lines = {}, {}
local want = {
	NameLabel = { lo = 0.10, hi = 0.90, size = 80, y = 0.04, h = 0.52 },
	VenueLabel = { lo = 0.13, hi = 0.87, size = 48, y = 0.6, h = 0.34 },
	FansLabel = { lo = 0.13, hi = 0.87, size = 48, y = 0.6, h = 0.34 },
	TrophyLabel = { lo = 0.13, hi = 0.87, size = 48, y = 0.6, h = 0.34 },
}
local minClearStuds = math.huge
for i = 1, 8 do
	local booth = booths:FindFirstChild("Booth" .. i)
	local plate = booth and booth:FindFirstChild("NamePlate")
	local gui = plate and plate:FindFirstChild("PlateGui")
	if not gui then
		problems[#problems + 1] = "Booth" .. i .. " PlateGui missing"
	else
		local width = plate.Size.X
		local boxes = {}
		for _, name in ipairs({ "NameLabel", "VenueLabel", "FansLabel", "TrophyLabel" }) do
			local l = gui:FindFirstChild(name)
			local w = want[name]
			if not (l and l:IsA("TextLabel")) then
				problems[#problems + 1] = "Booth" .. i .. "." .. name .. " missing"
			else
				local x0, x1 = l.Position.X.Scale, l.Position.X.Scale + l.Size.X.Scale
				if x0 < w.lo - EPS or x1 > w.hi + EPS then
					problems[#problems + 1] = string.format("Booth%d.%s x %.4f..%.4f outside %.2f..%.2f", i, name, x0, x1, w.lo, w.hi)
				end
				if l.TextSize ~= w.size then
					problems[#problems + 1] = string.format("Booth%d.%s TextSize %d (want %d)", i, name, l.TextSize, w.size)
				end
				if math.abs(l.Position.Y.Scale - w.y) > EPS or math.abs(l.Size.Y.Scale - w.h) > EPS or l.Position.X.Offset ~= 0 or l.Size.X.Offset ~= 0 or l.Position.Y.Offset ~= 0 or l.Size.Y.Offset ~= 0 then
					problems[#problems + 1] = "Booth" .. i .. "." .. name .. " y / height / offsets moved"
				end
				if l.TextTruncate ~= Enum.TextTruncate.AtEnd or l.TextScaled or l.TextWrapped then
					problems[#problems + 1] = "Booth" .. i .. "." .. name .. " text flags changed"
				end
				if name ~= "NameLabel" then
					minClearStuds = math.min(minClearStuds, x0 * width, (1 - x1) * width)
					boxes[#boxes + 1] = { name, x0, x1 }
				end
			end
		end
		table.sort(boxes, function(a, b)
			return a[2] < b[2]
		end)
		for k = 2, #boxes do
			if boxes[k][2] < boxes[k - 1][3] - EPS then
				problems[#problems + 1] = string.format("Booth%d bottom labels overlap: %s and %s", i, boxes[k - 1][1], boxes[k][1])
			end
		end
		lines[#lines + 1] = string.format("Booth%d ok=%s  Name %.3f..%.3f  Venue %.3f..%.3f  Fans %.3f..%.3f  Trophy %.3f..%.3f", i, tostring(#problems == 0),
			gui.NameLabel.Position.X.Scale, gui.NameLabel.Position.X.Scale + gui.NameLabel.Size.X.Scale,
			gui.VenueLabel.Position.X.Scale, gui.VenueLabel.Position.X.Scale + gui.VenueLabel.Size.X.Scale,
			gui.FansLabel.Position.X.Scale, gui.FansLabel.Position.X.Scale + gui.FansLabel.Size.X.Scale,
			gui.TrophyLabel.Position.X.Scale, gui.TrophyLabel.Position.X.Scale + gui.TrophyLabel.Size.X.Scale)
	end
end
lines[#lines + 1] = string.format("closest bottom-label edge to a plate edge: %.3f studs (brief: >= 1)", minClearStuds)
-- everything else untouched
local wide = workspace.Map.Arena.WideShot
local CollectionService = game:GetService("CollectionService")
lines[#lines + 1] = string.format("WideShot (NOT changed this run): pos %s look %s tag CameraPoint=%s BoothIndex=%s", tostring(wide.Position), tostring(wide.CFrame.LookVector), tostring(CollectionService:HasTag(wide, "CameraPoint")), tostring(wide:GetAttribute("BoothIndex")))
local parts, unanchored = 0, 0
for _, d in ipairs(workspace.Map:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
		if not d.Anchored then
			unanchored += 1
		end
	end
end
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do
	kids[#kids + 1] = c.Name
end
local L = game:GetService("Lighting")
lines[#lines + 1] = string.format("BaseParts under Map %d (340 at the start), unanchored %d; Workspace: %s; Lighting ClockTime %.1f Brightness %.2f (not touched)", parts, unanchored, table.concat(kids, ", "), L.ClockTime, L.Brightness)
local mapKids = {}
for _, c in ipairs(workspace.Map:GetChildren()) do
	mapKids[#mapKids + 1] = c.Name
end
lines[#lines + 1] = "Map children: " .. table.concat(mapKids, ", ")
lines[#lines + 1] = #problems == 0 and "ALL CHECKS PASS" or ("PROBLEMS: " .. table.concat(problems, "; "))
return table.concat(lines, "\n")
