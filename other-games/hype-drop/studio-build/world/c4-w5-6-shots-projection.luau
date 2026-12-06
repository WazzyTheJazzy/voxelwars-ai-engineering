assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 6 (READ ONLY): project the 10 story Shots (CameraRig: CFrame.lookAt(eye, look), vertical FOV) at 16:9 and 844x390.
-- Screen y is identical at both aspects (the FOV is vertical); x differs. Scene = Booth3/4/5 + Arena + Wings in a WorldModel under ServerStorage (destroyed before return),
-- with the gear of the chosen set and the four Story props at their marks, and rig-sized stand-in boxes for the actors.
-- SCENES: "showcase" = space backdrop + all 11 gear; "garage1" = garage backdrop + venue-1 gear (the Prologue); "club2" = club backdrop + venue-2 gear (Chapter 1).
-- Edit MARKS / SHOTS below to try a candidate row; the final rows reported came from this file.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CX = -12
local map = workspace.Map
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local MARKS = {
	PitFront = { 0, 0, -15.5, 180 }, DeckLeft = { -5.6, 4, -27, 0 }, DeckRight = { 5.6, 4, -27, 0 }, TarpDeck = { 0, 4, -24.5, 0 },
	StreetSpeaker = { -10.5, 4, -37.5, 0 }, GarageTV = { 8.5, 9.5, -38.8, 0 }, TowerBack = { 10, 4, -38.5, 0 },
}
local SHOTS = {
	{ id = "StoryWide", frame = "booth", eye = { 0, 13, 20 }, look = { 0, 7, -30 }, fov = 55 },
	{ id = "PitHero", frame = "booth", eye = { 3, 8.5, -21 }, look = { 0, 2.5, -13 }, fov = 50 },
	{ id = "DeckClose", frame = "booth", eye = { 0, 10, -14 }, look = { 0, 6.5, -24.5 }, fov = 45 },
	{ id = "SpeakerClose", frame = "booth", eye = { -3, 11, -21 }, look = { -10.5, 10, -37.5 }, fov = 45 },
	{ id = "GarageTV", frame = "booth", eye = { 5, 10, -27 }, look = { 8.5, 9.5, -38.8 }, fov = 40 },
	{ id = "KnoxClose", frame = "booth", eye = { 2, 10, -15 }, look = { 5.6, 9.5, -27 }, fov = 40 },
	{ id = "TowerClose", frame = "booth", eye = { 2, 12, -18 }, look = { 10, 10, -38.5 }, fov = 45 },
	{ id = "StreetWide", frame = "world", eye = { 0, 26, 80 }, look = { 0, 14, -40 }, fov = 50 },
	{ id = "WallCentre", frame = "world", eye = { 0, 20, 2 }, look = { 0, 22, -47.5 }, fov = 46 },
	{ id = "PitSweep", frame = "world", eye = { -22, 8, 6 }, look = { -12, 2, -12 }, fov = 55 },
}
-- subject points in booth-relative x (world for the world frame). role: hero = must land in screen y 0.25..0.45; keep = must be in frame and above y 0.70.
local function P(x, y, z) return Vector3.new(CX + x, y, z) end
local function headOf(markName, scale)
	local m = MARKS[markName]
	return P(m[1], m[2] + 4.0 * scale, m[3])
end
local function propPoint(markName, localPos)
	local m = MARKS[markName]
	return P(m[1] + localPos.X, m[2] + localPos.Y, m[3] + localPos.Z)
end
local SUBJECTS = {
	StoryWide = {
		{ "hero PIP@DeckLeft head", headOf("DeckLeft", 0.85), "hero", "actorDeckLeft" },
		{ "hero KNOX@DeckRight head", headOf("DeckRight", 1.35), "hero", "actorDeckRight" },
		{ "keep PIP@PitFront head", headOf("PitFront", 0.85), "keep", "actorPitFront" },
		{ "keep PIP@PitFront feet", P(MARKS.PitFront[1], 0, MARKS.PitFront[3]), "keep" },
		{ "keep DeckLeft feet", P(MARKS.DeckLeft[1], 4, MARKS.DeckLeft[3]), "keep" },
		{ "keep DeckRight feet", P(MARKS.DeckRight[1], 4, MARKS.DeckRight[3]), "keep" },
		{ "keep front pit row left", P(-8, 0, -14), "keep" },
		{ "keep front pit row right", P(8, 0, -14), "keep" },
		{ "keep backdrop top-left", P(-11, 18, -42), "keep" },
		{ "keep backdrop top-right", P(11, 18, -42), "keep" },
		{ "keep deck centre", P(0, 6, -24.5), "keep" },
	},
	PitHero = {
		{ "hero PIP@PitFront head", headOf("PitFront", 0.85), "hero", "actorPitFront" },
		{ "keep PIP@PitFront feet", P(MARKS.PitFront[1], 0, MARKS.PitFront[3]), "keep" },
	},
	DeckClose = {
		{ "hero tarp top centre", propPoint("TarpDeck", Vector3.new(0, 4.2, 0)), "hero" },
		{ "keep deck body centre", P(0, 6, -24.5), "keep" },
		{ "keep tarp left end", propPoint("TarpDeck", Vector3.new(-4.5, 4.2, 0)), "keep" },
		{ "keep tarp right end", propPoint("TarpDeck", Vector3.new(4.5, 4.2, 0)), "keep" },
		{ "keep tarp flap bottom centre", propPoint("TarpDeck", Vector3.new(0, 2.6, 2.2)), "keep" },
	},
	SpeakerClose = {
		{ "hero speaker box centre", propPoint("StreetSpeaker", Vector3.new(0, 10.6, 0.4)), "hero" },
		{ "keep speaker pole mid", propPoint("StreetSpeaker", Vector3.new(0, 5, 0)), "keep" },
		{ "keep speaker box top", propPoint("StreetSpeaker", Vector3.new(0, 11.6, 0.4)), "keep" },
	},
	GarageTV = {
		{ "hero TV screen centre", propPoint("GarageTV", Vector3.new(0, 0, 0.3)), "hero" },
		{ "keep TV left edge", propPoint("GarageTV", Vector3.new(-2, 0, 0.3)), "keep" },
		{ "keep TV right edge", propPoint("GarageTV", Vector3.new(2, 0, 0.3)), "keep" },
	},
	KnoxClose = {
		{ "hero KNOX head", headOf("DeckRight", 1.35), "hero", "actorDeckRight" },
		{ "keep KNOX feet", P(MARKS.DeckRight[1], 4, MARKS.DeckRight[3]), "keep" },
		{ "keep KNOX shoulder L", P(MARKS.DeckRight[1] - 1.7, 4 + 3.3 * 1.35, MARKS.DeckRight[3]), "keep" },
		{ "keep KNOX shoulder R", P(MARKS.DeckRight[1] + 1.7, 4 + 3.3 * 1.35, MARKS.DeckRight[3]), "keep" },
	},
	TowerClose = {
		{ "hero tower mast centre", propPoint("TowerBack", Vector3.new(0, 6, 0)), "hero" },
		{ "keep tower top", propPoint("TowerBack", Vector3.new(0, 12.4, 0)), "keep" },
		{ "keep tower base", propPoint("TowerBack", Vector3.new(0, 0.5, 0)), "keep" },
	},
	StreetWide = {
		{ "keep Booth1 pit left", Vector3.new(-84 - 11, 0, -14), "keep" },
		{ "keep Booth8 pit right", Vector3.new(84 + 11, 0, -14), "keep" },
		{ "keep Booth4 backdrop top", P(0, 18, -42), "keep" },
		{ "keep LED wall left end", Vector3.new(-96, 22, -47), "keep" },
		{ "keep LED wall right end", Vector3.new(96, 22, -47), "keep" },
		{ "keep LED wall top centre", Vector3.new(0, 34, -47), "keep" },
		{ "keep Booth4 pit rear", P(0, 0, 22), "keep" },
	},
	WallCentre = {
		{ "hero RivalPanel upper third centre", Vector3.new(0, 29.5, -47), "hero" },
		{ "keep RivalPanel top", Vector3.new(0, 33.04, -47), "keep" },
		{ "keep RivalPanel bottom", Vector3.new(0, 18.64, -47), "keep" },
		{ "keep RivalPanel left", Vector3.new(-7.2, 25.8, -47), "keep" },
		{ "keep RivalPanel right", Vector3.new(7.2, 25.8, -47), "keep" },
	},
	PitSweep = {
		{ "hero Booth4 pit front-row centre", P(0, 3.4, -14), "hero" },
		{ "keep pit back row centre", P(0, 3.4, -6), "keep" },
		{ "keep pit left end", P(-10, 3, -10), "keep" },
		{ "keep pit right end", P(10, 3, -10), "keep" },
		{ "keep stage deck front edge", P(0, 4, -18), "keep" },
	},
}
local ASPECTS = { { "16:9", 16 / 9 }, { "844x390", 844 / 390 } }

local function f(v) return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z) end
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
	-- props at their marks (worst case: all present)
	local function prop(name, markName)
		local m = MARKS[markName]
		local c = RS.Assets.Story[name]:Clone()
		c.Name = "Prop_" .. name
		c:PivotTo(CFrame.new(CX + m[1], m[2], m[3]))
		c.Parent = wm
	end
	prop("DeckTarp", "TarpDeck")
	prop("StreetSpeaker", "StreetSpeaker")
	prop("GarageTV", "GarageTV")
	prop("LoopTower", "TowerBack")
	-- actor stand-ins (rest-pose Body box)
	local function actor(name, markName, scale)
		local m = MARKS[markName]
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Transparency = 0.5
		p.Size = Vector3.new(2.533, 4.5, 0.97) * scale
		p.CFrame = CFrame.new(CX + m[1], m[2] + 2.25 * scale, m[3])
		p.Parent = wm
	end
	actor("actorPitFront", "PitFront", 0.85)
	actor("actorDeckLeft", "DeckLeft", 0.85)
	actor("actorDeckRight", "DeckRight", 1.35)
	for _, d in ipairs(wm:GetDescendants()) do
		if d:IsA("BasePart") then d.CanQuery = true end
	end
	return wm
end
local function project(cf, fov, aspect, p)
	local rel = cf:PointToObjectSpace(p)
	local depth = -rel.Z
	if depth <= 0.05 then return nil end
	local t = math.tan(math.rad(fov) / 2)
	return 0.5 + 0.5 * rel.X / (depth * t * aspect), 0.5 - 0.5 * rel.Y / (depth * t), depth
end
local function distToPart(p, point)
	local rel = p.CFrame:PointToObjectSpace(point)
	local h = p.Size / 2
	local d = Vector3.new(math.max(math.abs(rel.X) - h.X, 0), math.max(math.abs(rel.Y) - h.Y, 0), math.max(math.abs(rel.Z) - h.Z, 0))
	return d.Magnitude
end

local report = {}
local SCENES = { { "showcase", "space", 5 }, { "garage1", "garage", 1 }, { "club2", "club", 2 } }
local ok, err = pcall(function()
	-- Shots in the Showcase scene first (projection is scene-independent; occlusion and eye clearance are not)
	local scenes = {}
	for _, s in ipairs(SCENES) do scenes[s[1]] = buildScene(s[2], s[3]) end
	for _, shot in ipairs(SHOTS) do
		local eye = if shot.frame == "booth" then P(shot.eye[1], shot.eye[2], shot.eye[3]) else Vector3.new(shot.eye[1], shot.eye[2], shot.eye[3])
		local look = if shot.frame == "booth" then P(shot.look[1], shot.look[2], shot.look[3]) else Vector3.new(shot.look[1], shot.look[2], shot.look[3])
		local cf = CFrame.lookAt(eye, look)
		table.insert(report, string.format("## %s [%s] eye %s look %s fov %d", shot.id, shot.frame, f(eye), f(look), shot.fov))
		for _, sub in ipairs(SUBJECTS[shot.id]) do
			local x1, y1, d1 = project(cf, shot.fov, ASPECTS[1][2], sub[2])
			local x2 = project(cf, shot.fov, ASPECTS[2][2], sub[2])
			local flag = ""
			if not x1 then
				flag = "BEHIND CAMERA"
			else
				if sub[3] == "hero" and (y1 < 0.25 or y1 > 0.45) then flag = flag .. " HERO-Y-OUT" end
				if y1 < 0.02 or y1 > 0.70 then flag = flag .. " Y>0.70-or-top-edge" end
				if x1 < 0.03 or x1 > 0.97 then flag = flag .. " X16:9-OUT" end
				if x2 and (x2 < 0.03 or x2 > 0.97) then flag = flag .. " X844-OUT" end
			end
			-- occlusion per scene
			local occl = {}
			for sceneName, wm in pairs(scenes) do
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				local ex = {}
				if sub[4] then local own = wm:FindFirstChild(sub[4]); if own then table.insert(ex, own) end end
				rp.FilterDescendantsInstances = ex
				local dir = sub[2] - eye
				local hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
				-- skip invisible parts by re-casting past them
				local guard = 0
				while hit and hit.Instance.Transparency >= 0.95 and guard < 8 do
					table.insert(ex, hit.Instance)
					rp.FilterDescendantsInstances = ex
					hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
					guard += 1
				end
				if hit then table.insert(occl, sceneName .. ":" .. hit.Instance:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "")) end
			end
			table.insert(report, string.format("   %-34s x16:9 %s x844 %s y %s depth %s%s%s", sub[1], x1 and string.format("%.2f", x1) or "-", x2 and string.format("%.2f", x2) or "-", y1 and string.format("%.2f", y1) or "-", d1 and string.format("%.1f", d1) or "-", flag, #occl > 0 and ("  OCCLUDED by " .. table.concat(occl, "; ")) or ""))
		end
		-- nearest visible part to the eye per scene
		local near = {}
		for sceneName, wm in pairs(scenes) do
			local best, bestName = math.huge, ""
			for _, p in ipairs(wm:GetDescendants()) do
				if p:IsA("BasePart") and p.Transparency < 0.95 and not p.Name:find("^actor") then
					local d = distToPart(p, eye)
					if d < best then best, bestName = d, p:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "") end
				end
			end
			table.insert(near, string.format("%s %.2f (%s)", sceneName, best, bestName))
		end
		table.insert(report, "   eye clearance: " .. table.concat(near, " | "))
	end
	for _, wm in pairs(scenes) do wm:Destroy() end
end)
local left = SS:FindFirstChild("W5Scratch")
while left do
	left:Destroy()
	left = SS:FindFirstChild("W5Scratch")
end
if not ok then table.insert(report, "ERROR: " .. tostring(err)) end
return table.concat(report, "\n")
