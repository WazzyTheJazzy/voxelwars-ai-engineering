assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 7 (READ ONLY): tune and evaluate the 10 story Shots with the corrected StoryMarks (PitFront z -15.3, GarageTV z -40.15, TowerBack z -39.0).
-- Method as chunk 6 (CameraRig: CFrame.lookAt(eye, look), vertical FOV; screen y identical at 16:9 and 844x390, x differs). Differences:
--   * tune = true shots get look.Y solved (bisection) so the mean hero y lands on 0.36, then rounded to 0.1 and evaluated;
--   * a subject never counts its own prop / actor as an occluder, and each shot only sees the props and actors that are on stage in the scenes that use it;
--   * role "info" prints only (not important: feet, nearest pit row).
-- Scenes: showcase = space backdrop + all 11 gear; garage1 = garage + venue-1 gear (Prologue); club2 = club + venue-2 gear (Chapter 1).
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local CX = -12
local map = workspace.Map
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local MARKS = {
	PitFront = { 0, 0, -15.3, 180 }, DeckLeft = { -5.6, 4, -27, 0 }, DeckRight = { 5.6, 4, -27, 0 }, TarpDeck = { 0, 4, -24.5, 0 },
	StreetSpeaker = { -10.5, 4, -37.5, 0 }, GarageTV = { 8.5, 9.5, -40.15, 0 }, TowerBack = { 10, 4, -39, 0 },
}
local function P(x, y, z) return Vector3.new(CX + x, y, z) end
local function headOf(markName, scale) local m = MARKS[markName]; return P(m[1], m[2] + 4.0 * scale, m[3]) end
local function propPoint(markName, l) local m = MARKS[markName]; return P(m[1] + l.X, m[2] + l.Y, m[3] + l.Z) end
local function feet(markName) local m = MARKS[markName]; return P(m[1], m[2], m[3]) end
local SHOTS = {
	{ id = "StoryWide", frame = "booth", eye = { 0, 13, 20 }, look = { 0, 7, -30 }, fov = 55, tune = true, present = { "Prop_DeckTarp", "Prop_StreetSpeaker", "Prop_LoopTower", "actorPitFront", "actorDeckLeft", "actorDeckRight" } },
	{ id = "PitHero", frame = "booth", eye = { 3, 8.5, -21 }, look = { 0, 2.5, -13 }, fov = 50, tune = true, present = { "Prop_DeckTarp", "Prop_StreetSpeaker", "actorPitFront" } },
	{ id = "DeckClose", frame = "booth", eye = { 0, 10, -14 }, look = { 0, 6.5, -24.5 }, fov = 45, tune = false, present = { "Prop_DeckTarp", "Prop_StreetSpeaker", "actorPitFront" } },
	{ id = "SpeakerClose", frame = "booth", eye = { -3, 11, -21 }, look = { -10.5, 10, -37.5 }, fov = 45, tune = true, present = { "Prop_DeckTarp", "Prop_StreetSpeaker", "actorPitFront" } },
	{ id = "GarageTV", frame = "booth", eye = { 5, 10, -27 }, look = { 8.5, 9.5, -40.15 }, fov = 40, tune = true, present = { "Prop_GarageTV", "Prop_StreetSpeaker", "actorPitFront", "actorDeckLeft" } },
	{ id = "KnoxClose", frame = "booth", eye = { 2, 10, -15 }, look = { 5.6, 9.5, -27 }, fov = 40, tune = true, present = { "Prop_LoopTower", "actorDeckRight", "actorDeckLeft" } },
	{ id = "TowerClose", frame = "booth", eye = { 2, 12, -18 }, look = { 10, 10, -39 }, fov = 45, tune = true, present = { "Prop_LoopTower", "actorDeckRight", "actorDeckLeft" } },
	{ id = "StreetWide", frame = "world", eye = { 0, 26, 92 }, look = { 0, 14, -40 }, fov = 56, tune = false, present = {} },
	{ id = "WallCentre", frame = "world", eye = { 0, 20, 2 }, look = { 0, 22, -47.5 }, fov = 46, tune = false, present = {} },
	{ id = "PitSweep", frame = "world", eye = { -22, 8, 6 }, look = { -12, 2, -12 }, fov = 55, tune = false, present = {} },
}
local SUBJECTS = {
	StoryWide = {
		{ "hero PIP@DeckLeft head", headOf("DeckLeft", 0.85), "hero", "actorDeckLeft" },
		{ "hero KNOX@DeckRight head", headOf("DeckRight", 1.35), "hero", "actorDeckRight" },
		{ "keep PIP@PitFront head", headOf("PitFront", 0.85), "keep", "actorPitFront" },
		{ "info PIP@PitFront feet", feet("PitFront"), "info", "actorPitFront" },
		{ "keep DeckLeft feet", feet("DeckLeft"), "keep", "actorDeckLeft" },
		{ "keep DeckRight feet", feet("DeckRight"), "keep", "actorDeckRight" },
		{ "keep front pit row left", P(-8, 0, -14), "keep" },
		{ "keep front pit row right", P(8, 0, -14), "keep" },
		{ "keep backdrop top-left", P(-10, 18, -40.3), "keep" },
		{ "keep backdrop top-right", P(10, 18, -40.3), "keep" },
		{ "keep deck centre", P(0, 6, -24.5), "keep" },
	},
	PitHero = {
		{ "hero PIP@PitFront head", headOf("PitFront", 0.85), "hero", "actorPitFront" },
		{ "keep PIP@PitFront chest", P(MARKS.PitFront[1], 2.6, MARKS.PitFront[3]), "keep", "actorPitFront" },
		{ "info PIP@PitFront feet", feet("PitFront"), "info", "actorPitFront" },
	},
	DeckClose = {
		{ "hero tarp top centre", propPoint("TarpDeck", Vector3.new(0, 4.2, 0)), "hero", "Prop_DeckTarp" },
		{ "keep deck body centre", P(0, 6, -24.5), "keep", "Prop_DeckTarp" },
		{ "keep tarp left end", propPoint("TarpDeck", Vector3.new(-4.5, 4.2, 0)), "keep", "Prop_DeckTarp" },
		{ "keep tarp right end", propPoint("TarpDeck", Vector3.new(4.5, 4.2, 0)), "keep", "Prop_DeckTarp" },
		{ "keep tarp flap bottom centre", propPoint("TarpDeck", Vector3.new(0, 2.6, 2.2)), "keep", "Prop_DeckTarp" },
	},
	SpeakerClose = {
		{ "hero speaker box centre", propPoint("StreetSpeaker", Vector3.new(0, 10.6, 0.4)), "hero", "Prop_StreetSpeaker" },
		{ "keep speaker box top", propPoint("StreetSpeaker", Vector3.new(0, 11.6, 0.4)), "keep", "Prop_StreetSpeaker" },
		{ "info speaker pole mid", propPoint("StreetSpeaker", Vector3.new(0, 5, 0)), "info", "Prop_StreetSpeaker" },
	},
	GarageTV = {
		{ "hero TV screen centre", propPoint("GarageTV", Vector3.new(0, 0, 0.3)), "hero", "Prop_GarageTV" },
		{ "keep TV left edge", propPoint("GarageTV", Vector3.new(-2, 0, 0.3)), "keep", "Prop_GarageTV" },
		{ "keep TV right edge", propPoint("GarageTV", Vector3.new(2, 0, 0.3)), "keep", "Prop_GarageTV" },
		{ "keep TV top edge", propPoint("GarageTV", Vector3.new(0, 1.3, 0.3)), "keep", "Prop_GarageTV" },
		{ "keep TV bottom edge", propPoint("GarageTV", Vector3.new(0, -1.3, 0.3)), "keep", "Prop_GarageTV" },
	},
	KnoxClose = {
		{ "hero KNOX head", headOf("DeckRight", 1.35), "hero", "actorDeckRight" },
		{ "keep KNOX shoulder L", P(MARKS.DeckRight[1] - 1.7, 4 + 3.3 * 1.35, MARKS.DeckRight[3]), "keep", "actorDeckRight" },
		{ "keep KNOX shoulder R", P(MARKS.DeckRight[1] + 1.7, 4 + 3.3 * 1.35, MARKS.DeckRight[3]), "keep", "actorDeckRight" },
		{ "info KNOX feet", feet("DeckRight"), "info", "actorDeckRight" },
	},
	TowerClose = {
		{ "hero tower Top", propPoint("TowerBack", Vector3.new(0, 11.7, 0)), "hero", "Prop_LoopTower" },
		{ "keep tower Ring2", propPoint("TowerBack", Vector3.new(0, 8.5, 0)), "keep", "Prop_LoopTower" },
		{ "info tower mast mid", propPoint("TowerBack", Vector3.new(0, 6, 0)), "info", "Prop_LoopTower" },
		{ "info tower base", propPoint("TowerBack", Vector3.new(0, 0.5, 0)), "info", "Prop_LoopTower" },
	},
	StreetWide = {
		{ "keep Booth1 pit left outer", Vector3.new(-84 - 11.3, 0, -14), "keep" },
		{ "keep Booth8 pit right outer", Vector3.new(84 + 11.3, 0, -14), "keep" },
		{ "keep LED wall left end", Vector3.new(-95, 22, -47), "keep" },
		{ "keep LED wall right end", Vector3.new(95, 22, -47), "keep" },
		{ "keep LED wall top centre", Vector3.new(0, 34, -47), "keep" },
		{ "keep Booth4 backdrop top", P(0, 18, -40.3), "keep" },
		{ "info Booth4 pit rear", P(0, 0, 22), "info" },
	},
	WallCentre = {
		{ "hero RivalPanel upper third (VOLT head)", Vector3.new(0, 28.4, -47), "hero" },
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
local ASPECTS = { 16 / 9, 844 / 390 }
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
	return Vector3.new(math.max(math.abs(rel.X) - h.X, 0), math.max(math.abs(rel.Y) - h.Y, 0), math.max(math.abs(rel.Z) - h.Z, 0)).Magnitude
end
local function topLevel(inst)
	-- the stage-dressing owner of a scratch part: a Prop_ model or an actor box, else nil
	local cur = inst
	while cur and cur.Parent do
		if cur.Name:find("^Prop_") or cur.Name:find("^actor") then return cur.Name end
		cur = cur.Parent
	end
	return nil
end
local function eyeOf(shot) return if shot.frame == "booth" then P(shot.eye[1], shot.eye[2], shot.eye[3]) else Vector3.new(shot.eye[1], shot.eye[2], shot.eye[3]) end
local function lookOf(shot) return if shot.frame == "booth" then P(shot.look[1], shot.look[2], shot.look[3]) else Vector3.new(shot.look[1], shot.look[2], shot.look[3]) end
local function heroMean(shot)
	local eye, look = eyeOf(shot), lookOf(shot)
	local cf = CFrame.lookAt(eye, look)
	local sum, n = 0, 0
	for _, sub in ipairs(SUBJECTS[shot.id]) do
		if sub[3] == "hero" then
			local _, y = project(cf, shot.fov, ASPECTS[1], sub[2])
			if y then sum += y; n += 1 end
		end
	end
	return n > 0 and sum / n or 0.36
end

local report = {}
local SCENES = { { "showcase", "space", 5 }, { "garage1", "garage", 1 }, { "club2", "club", 2 } }
local ok, err = pcall(function()
	-- 1. tune look.Y
	for _, shot in ipairs(SHOTS) do
		if shot.tune then
			local lo, hi = -40, 60
			for _ = 1, 40 do
				local mid = (lo + hi) / 2
				shot.look[2] = mid
				-- raising look.Y raises the subject's screen position number (it moves down the screen)
				if heroMean(shot) < 0.36 then lo = mid else hi = mid end
			end
			shot.look[2] = math.floor((lo + hi) / 2 * 10 + 0.5) / 10
		end
	end
	local scenes = {}
	for _, s in ipairs(SCENES) do scenes[s[1]] = buildScene(s[2], s[3]) end
	for _, shot in ipairs(SHOTS) do
		local eye, look = eyeOf(shot), lookOf(shot)
		local cf = CFrame.lookAt(eye, look)
		local present = {}
		for _, n in ipairs(shot.present) do present[n] = true end
		table.insert(report, string.format("## %s [%s] eye {%s} look {%s} fov %d%s", shot.id, shot.frame, table.concat(shot.eye, ", "), table.concat(shot.look, ", "), shot.fov, shot.tune and "  (look.Y tuned)" or ""))
		for _, sub in ipairs(SUBJECTS[shot.id]) do
			local x1, y1, d1 = project(cf, shot.fov, ASPECTS[1], sub[2])
			local x2 = project(cf, shot.fov, ASPECTS[2], sub[2])
			local flag = ""
			if not x1 then
				flag = " BEHIND-CAMERA"
			elseif sub[3] ~= "info" then
				if sub[3] == "hero" and (y1 < 0.25 or y1 > 0.45) then flag ..= " HERO-Y-OUT" end
				if y1 < 0.03 or y1 > 0.70 then flag ..= " Y-OUT(.03-.70)" end
				if x1 < 0.03 or x1 > 0.97 then flag ..= " X16:9-OUT" end
				if x2 and (x2 < 0.03 or x2 > 0.97) then flag ..= " X844-OUT" end
			end
			local occl = {}
			for sceneName, wm in pairs(scenes) do
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				local ex = {}
				for _, d in ipairs(wm:GetChildren()) do
					if (d.Name:find("^Prop_") or d.Name:find("^actor")) and (not present[d.Name] or d.Name == sub[4]) then table.insert(ex, d) end
				end
				rp.FilterDescendantsInstances = ex
				local dir = sub[2] - eye
				local hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
				local guard = 0
				while hit and hit.Instance.Transparency >= 0.95 and guard < 8 do
					table.insert(ex, hit.Instance)
					rp.FilterDescendantsInstances = ex
					hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
					guard += 1
				end
				if hit then table.insert(occl, sceneName .. ":" .. hit.Instance:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "")) end
			end
			table.insert(report, string.format("   %-38s x16:9 %s x844 %s y %s depth %s%s%s", sub[1], x1 and string.format("%.2f", x1) or "-", x2 and string.format("%.2f", x2) or "-", y1 and string.format("%.2f", y1) or "-", d1 and string.format("%.1f", d1) or "-", flag, #occl > 0 and ("  OCCLUDED by " .. table.concat(occl, "; ")) or ""))
		end
		local near = {}
		for sceneName, wm in pairs(scenes) do
			local best, bestName, bestReal, bestRealName = math.huge, "", math.huge, ""
			for _, p in ipairs(wm:GetDescendants()) do
				if p:IsA("BasePart") and p.Transparency < 0.95 then
					local owner = topLevel(p)
					if owner == nil or present[owner] then
						local d = distToPart(p, eye)
						if d < best then best, bestName = d, p:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "") end
						if owner == nil and d < bestReal then bestReal, bestRealName = d, p:GetFullName():gsub("^ServerStorage%.W5Scratch%.", "") end
					end
				end
			end
			table.insert(near, string.format("%s %.2f (%s)", sceneName, best, bestName))
		end
		table.insert(report, "   eye clearance (props in this shot's scenes count): " .. table.concat(near, " | "))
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
