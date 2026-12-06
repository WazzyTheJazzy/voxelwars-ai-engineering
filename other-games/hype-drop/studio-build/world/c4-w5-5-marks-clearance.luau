assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 5 (READ ONLY): the 7 StoryMarks against Booth4's geometry in three skins (garage, club, space = the Showcase skin),
-- every gear template placed at Booth4's anchors (the Showcase worst case), plus neighbours Booth3 and Booth5 and the Arena statics.
-- Run through execute_luau (Edit). The scene is a WorldModel under ServerStorage that is destroyed before the chunk returns; nothing is left behind.
-- Occupant boxes: rigs = the Body mesh box (2.533 x 4.5 x 0.97 x scale) stood on the mark; props = the Assets.Story model's bounding box at the mark.
-- Gap = the smallest inflation margin (studs, every axis) at which the occupant's box touches a visible part (Transparency < 1) other than the Floor / StageDeck it stands on.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CX = -12
local map = workspace.Map
local function buildScene(skin)
	local wm = Instance.new("WorldModel")
	wm.Name = "W5Scratch"
	wm.Parent = SS
	map.Arena:Clone().Parent = wm
	map.Wings:Clone().Parent = wm
	for _, i in ipairs({ 3, 4, 5 }) do
		local b = map.Booths["Booth" .. i]:Clone()
		b.Parent = wm
		local old = b:FindFirstChild("Backdrop")
		if old then old:Destroy() end
		local back = SS.Templates.Venues[skin]:Clone()
		back.Name = "Backdrop"
		back:PivotTo(CFrame.new(b.AnchorRoot.Position.X, 4, -42))
		back.Parent = b
		for _, tmpl in ipairs(SS.Templates.Gear:GetChildren()) do
			local anchor = b.AnchorRoot:FindFirstChild("Anchor_" .. tmpl.Name)
			local g = tmpl:Clone()
			g:PivotTo(anchor.WorldCFrame)
			g.Parent = b.Gear
		end
	end
	for _, d in ipairs(wm:GetDescendants()) do
		if d:IsA("BasePart") then d.CanQuery = true end
	end
	return wm
end
local function f(v) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
local RIG = Vector3.new(2.533, 4.5, 0.97)
local function rigBox(mx, my, mz, scale)
	return CFrame.new(CX + mx, my + 2.25 * scale, mz), RIG * scale
end
local function propBox(name, mx, my, mz)
	local cf, size = RS.Assets.Story[name]:GetBoundingBox()
	return CFrame.new(CX + mx, my, mz) * CFrame.new(cf.Position), size
end
local occupants = {
	{ "PitFront / PIP (FanRig_B x0.85)", rigBox(0, 0, -15.5, 0.85) },
	{ "DeckLeft / PIP (x0.85)", rigBox(-5.6, 4, -27, 0.85) },
	{ "DeckRight / KNOX (FanRig_D x1.35)", rigBox(5.6, 4, -27, 1.35) },
	{ "TarpDeck / DeckTarp", propBox("DeckTarp", 0, 4, -24.5) },
	{ "StreetSpeaker", propBox("StreetSpeaker", -10.5, 4, -37.5) },
	{ "GarageTV", propBox("GarageTV", 8.5, 9.5, -38.8) },
	{ "TowerBack / LoopTower", propBox("LoopTower", 10, 4, -38.5) },
}
local MARGINS = { 0, 0.25, 0.5, 0.75, 1, 1.5, 2, 3 }
local report = {}
local ok, err = pcall(function()
	for _, skin in ipairs({ "garage", "club", "space" }) do
		local wm = buildScene(skin)
		table.insert(report, "=== skin " .. skin .. " ===")
		for _, occ in ipairs(occupants) do
			local cf, size = occ[2], occ[3]
			-- lift the floor contact: the box starts 0.05 above the mark
			local lifted = CFrame.new(cf.Position + Vector3.new(0, 0.025, 0))
			local lsize = size - Vector3.new(0, 0.05, 0)
			local first = {}
			for _, m in ipairs(MARGINS) do
				for _, p in ipairs(wm:GetPartBoundsInBox(lifted, lsize + Vector3.new(2 * m, 2 * m, 2 * m))) do
					if p.Transparency < 1 and p.Name ~= "Floor" and p.Name ~= "StageDeck" then
						local key = p:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "")
						if first[key] == nil then first[key] = m end
					end
				end
			end
			local rows = {}
			for k, m in pairs(first) do table.insert(rows, { k, m }) end
			table.sort(rows, function(a, b) return a[2] < b[2] end)
			local text = {}
			for i = 1, math.min(#rows, 6) do table.insert(text, rows[i][1] .. "@" .. rows[i][2]) end
			table.insert(report, string.format("%s box %s size %s | within 3: %s", occ[1], f(cf.Position), f(size), #rows == 0 and "NOTHING (gap > 3)" or table.concat(text, "; ")))
		end
		-- true backdrop surface depth: rays toward -Z from z -35 at the x, y of each mark that touches the wall
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		local inc = {}
		for _, b in ipairs(wm:GetChildren()) do
			if b.Name == "Booth4" then table.insert(inc, b.Backdrop) end
		end
		rp.FilterDescendantsInstances = inc
		local probes = { { "StreetSpeaker x -10.5 y 10.6", -10.5, 10.6 }, { "StreetSpeaker pole y 6", -10.5, 6 }, { "GarageTV x 8.5 y 9.5", 8.5, 9.5 }, { "Tower x 10 y 6", 10, 6 }, { "Tower x 10 y 12", 10, 12 }, { "centre x 0 y 8", 0, 8 } }
		local line = {}
		for _, pr in ipairs(probes) do
			local hit = wm:Raycast(Vector3.new(CX + pr[2], pr[3], -30), Vector3.new(0, 0, -20), rp)
			table.insert(line, pr[1] .. ": " .. (hit and string.format("z=%.2f (%s)", hit.Position.Z, hit.Instance.Name) or "no hit"))
		end
		table.insert(report, "backdrop surface: " .. table.concat(line, " | "))
		wm:Destroy()
	end
end)
local left = SS:FindFirstChild("W5Scratch")
if left then left:Destroy() end
if not ok then table.insert(report, "ERROR: " .. tostring(err)) end
return table.concat(report, "\n")
