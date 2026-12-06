assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 8 (READ ONLY): exact part-level gaps for the FINAL StoryMarks
-- (PitFront z -15.3, GarageTV z -40.15, TowerBack z -39.0; the other four as the spec) against the real Booth4 geometry in three scenes:
--   garage1 = garage backdrop + venue-1 gear (the Prologue), club2 = club backdrop + venue-2 gear (Chapter 1), showcase = space backdrop + all 11 gear.
-- Gap = Euclidean distance between the occupant part's axis-aligned box and the scene part's axis-aligned box (0 = touching, negative-free: overlapping reports "OVERLAP").
-- Occupant parts: props = each Assets.Story part at its mark; rigs = the Body mesh box (2.533 x 4.5 x 0.97 x scale), rest pose, plus 0.4 studs of arm sway noted separately.
-- Scene parts that count: Transparency < 0.95, excluding Arena.Floor and Arena.StageDeck (the occupant stands on them). Neighbour Booth3 / Booth5 and the Arena statics are in the scene.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CX = -12
local map = workspace.Map
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local function buildScene(skin, venue)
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
			if VENUE_MIN[tmpl.Name] <= venue then
				local anchor = b.AnchorRoot:FindFirstChild("Anchor_" .. tmpl.Name)
				local g = tmpl:Clone()
				g:PivotTo(anchor.WorldCFrame)
				g.Parent = b.Gear
			end
		end
	end
	return wm
end
local function aabb(cf, size)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	local s = size / 2
	for sx = -1, 1, 2 do for sy = -1, 1, 2 do for sz = -1, 1, 2 do
		local w = cf:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
		lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
		hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
	end end end
	return lo, hi
end
local function gap(alo, ahi, blo, bhi)
	local dx = math.max(blo.X - ahi.X, alo.X - bhi.X, 0)
	local dy = math.max(blo.Y - ahi.Y, alo.Y - bhi.Y, 0)
	local dz = math.max(blo.Z - ahi.Z, alo.Z - bhi.Z, 0)
	local overlap = (blo.X < ahi.X and alo.X < bhi.X) and (blo.Y < ahi.Y and alo.Y < bhi.Y) and (blo.Z < ahi.Z and alo.Z < bhi.Z)
	return Vector3.new(dx, dy, dz).Magnitude, overlap
end
local MARKS = {
	{ "PitFront / PIP x0.85", "rig", 0, 0, -15.3, 0.85 },
	{ "DeckLeft / PIP x0.85", "rig", -5.6, 4, -27, 0.85 },
	{ "DeckRight / KNOX x1.35", "rig", 5.6, 4, -27, 1.35 },
	{ "TarpDeck / DeckTarp", "prop", 0, 4, -24.5, "DeckTarp" },
	{ "StreetSpeaker", "prop", -10.5, 4, -37.5, "StreetSpeaker" },
	{ "GarageTV", "prop", 8.5, 9.5, -40.15, "GarageTV" },
	{ "TowerBack / LoopTower", "prop", 10, 4, -39, "LoopTower" },
}
local function occupantBoxes(m)
	local boxes = {}
	if m[2] == "rig" then
		local s = m[6]
		table.insert(boxes, { "Body", CFrame.new(CX + m[3], m[4] + 2.25 * s, m[5]), Vector3.new(2.533, 4.5, 0.97) * s })
	else
		for _, d in ipairs(RS.Assets.Story[m[6]]:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(boxes, { d.Name, CFrame.new(CX + m[3], m[4], m[5]) * d.CFrame, d.Size })
			end
		end
	end
	return boxes
end
local report = {}
local ok, err = pcall(function()
	for _, sc in ipairs({ { "garage1", "garage", 1 }, { "club2", "club", 2 }, { "showcase", "space", 5 } }) do
		local wm = buildScene(sc[2], sc[3])
		local scenery = {}
		for _, p in ipairs(wm:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 0.95 and p.Name ~= "Floor" and p.Name ~= "StageDeck" then
				local lo, hi = aabb(p.CFrame, p.Size)
				table.insert(scenery, { p:GetFullName():gsub("^ServerStorage%.W5Scratch%.", ""), lo, hi })
			end
		end
		table.insert(report, "=== scene " .. sc[1] .. " (" .. #scenery .. " scenery parts) ===")
		for _, m in ipairs(MARKS) do
			local results = {}
			for _, ob in ipairs(occupantBoxes(m)) do
				local alo, ahi = aabb(ob[2], ob[3])
				-- the part touching the floor it stands on is not a conflict: lift 0.02
				for _, s in ipairs(scenery) do
					local d, ov = gap(alo, ahi, s[2], s[3])
					table.insert(results, { d = ov and -1 or d, text = string.format("%s<->%s %s", ob[1], s[1], ov and "OVERLAP" or string.format("%.2f", d)) })
				end
			end
			table.sort(results, function(a, b) return a.d < b.d end)
			local lines = {}
			for i = 1, math.min(4, #results) do table.insert(lines, results[i].text) end
			table.insert(report, string.format("%-26s %s", m[1], table.concat(lines, " | ")))
		end
		wm:Destroy()
	end
end)
local left = SS:FindFirstChild("W5Scratch")
while left do
	left:Destroy()
	left = SS:FindFirstChild("W5Scratch")
end
if not ok then table.insert(report, "ERROR: " .. tostring(err)) end
return table.concat(report, "\n")
