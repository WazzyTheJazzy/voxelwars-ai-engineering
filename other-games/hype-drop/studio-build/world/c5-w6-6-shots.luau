assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 6 (READ ONLY; temporary clones and scenes, destroyed before returning): tune HooplaClose, KnoxClose and StoryWide for the real rigs.
-- Method (as c4 chunk 7): CameraRig builds CFrame.lookAt(eye, look) with a vertical FOV, so screen y is the same at 16:9 and 844x390 and x differs; heroes are projected, look.y is
-- bisected so the mean hero y is .36 and rounded to 0.1, then every hero sample is re-projected. The hero is the FACE (the eye line measured in chunk 5: 4.755 above the feet on Hoopla,
-- 5.92 on Knox, in Talk at 0.2 s), carried by the Head bone through every frame of the clips the shot shows (real Animator, published ids, 30 Hz). The mark is booth-relative:
-- world = (cx + x, y, z), the rig's pivot Angles(0, rad(yaw + 180)) as StoryCast does with facing 180. Two configurations are tuned: AS BUILT (DeckLeft/DeckRight z -27) and PROPOSED
-- (z -29.5, the swept-arm fix of chunk 3). Scenes: garage1 / club2 / showcase as in chunk 2; eye clearance = distance from the eye to the nearest visible part (Transparency < 0.95).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local map = workspace.Map

local CX = -12
local FACING = 180
local STAGE = Vector3.new(0, 300, 0)
local FRAME_DT = 1 / 30
local EYE_Y = { Hoopla = 4.755, Knox = 5.92 } -- above the feet, Talk at 0.2 s (chunk 5, ruler)
local IDS = {
	Hoopla_Talk = 121400055266415, Hoopla_Gasp = 126774037730998, Hoopla_Hype = 134121348724829,
	Knox_Block = 105144906381429, Knox_Talk = 87832088869712, Knox_Yes = 97484469602842, Rival_Groove = 128169389493795,
}
local CONFIGS = {
	{ name = "AS BUILT", z = -27 },
	{ name = "PROPOSED", z = -29.5 },
}
-- clip windows (clip seconds) the shots show; scene steps from the addendum
local WINDOWS = {
	HooplaClose = { { "Hoopla", "Hoopla_Gasp", 1.0, 4.83 }, { "Hoopla", "Hoopla_Hype", 0.1, 3.17 }, { "Hoopla", "Rival_Groove", 0, 0.5 } },
	KnoxClose = { { "Knox", "Knox_Talk", 0.2, 0.2 }, { "Knox", "Rival_Groove", 0, 0.8 }, { "Knox", "Knox_Block", 0.3, 5.0 }, { "Knox", "Knox_Yes", 0.5, 8.0 } },
}
local SHOTS = {
	HooplaClose = { eye = { -2, 10, -15 }, lookX = -5.6, lookY = 8.1, fov = 40, mark = "DeckLeft", rig = "Hoopla" },
	KnoxClose = { eye = { 2, 10, -15 }, lookX = 5.6, lookY = 8.9, fov = 40, mark = "DeckRight", rig = "Knox" },
}
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local SCENES = { { "garage1", "garage", 1 }, { "club2", "club", 2 }, { "showcase", "space", 5 } }
local ASPECTS = { 16 / 9, 844 / 390 }

local scratch = workspace:FindFirstChild("C5_W6_Scratch")
if scratch then scratch:Destroy() end
scratch = Instance.new("Folder")
scratch.Name = "C5_W6_Scratch"
scratch.Parent = workspace
local sceneAll: { Instance } = {}
local scenes: { [string]: Instance } = {}

local function buildScene(skin: string, venue: number)
	local wm = Instance.new("WorldModel")
	wm.Name = "C5W6Scene"
	wm.Parent = SS
	table.insert(sceneAll, wm)
	map.Arena:Clone().Parent = wm
	map.Wings:Clone().Parent = wm
	for _, i in { 3, 4, 5 } do
		local b = map.Booths["Booth" .. i]:Clone()
		b.Parent = wm
		local old = b:FindFirstChild("Backdrop")
		if old then old:Destroy() end
		local back = SS.Templates.Venues[skin]:Clone()
		back.Name = "Backdrop"
		back:PivotTo(CFrame.new(b.AnchorRoot.Position.X, 4, -42))
		back.Parent = b
		for _, tmpl in SS.Templates.Gear:GetChildren() do
			if VENUE_MIN[tmpl.Name] <= venue then
				local anchor = b.AnchorRoot:FindFirstChild("Anchor_" .. tmpl.Name)
				if anchor then
					local g = tmpl:Clone()
					g:PivotTo((anchor :: Attachment).WorldCFrame)
					g.Parent = b.Gear
				end
			end
		end
	end
	for _, d in wm:GetDescendants() do
		if d:IsA("BasePart") then d.CanQuery = true end
	end
	return wm
end

local function project(cf: CFrame, fov: number, aspect: number, p: Vector3): (number?, number?, number?)
	local rel = cf:PointToObjectSpace(p)
	local depth = -rel.Z
	if depth <= 0.05 then return nil, nil, nil end
	local t = math.tan(math.rad(fov) / 2)
	return 0.5 + 0.5 * rel.X / (depth * t * aspect), 0.5 - 0.5 * rel.Y / (depth * t), depth
end

local function distToPart(p: BasePart, point: Vector3): number
	local rel = p.CFrame:PointToObjectSpace(point)
	local h = p.Size / 2
	return Vector3.new(math.max(math.abs(rel.X) - h.X, 0), math.max(math.abs(rel.Y) - h.Y, 0), math.max(math.abs(rel.Z) - h.Z, 0)).Magnitude
end

-- tracks[rig][clip] = list of { t, eye, lh, rh, lf, rf } in the PIVOT-LOCAL frame (pivot at the stage, Angles(0, rad(FACING)))
local pivotStage = CFrame.new(STAGE) * CFrame.Angles(0, math.rad(FACING), 0)
local tracks: { [string]: { [string]: { any } } } = {}
local function sampleRig(rigName: string, clips: { string })
	local rig = RS.Assets.Rigs[rigName]:Clone()
	rig.Name = "Shots_" .. rigName
	rig.Parent = scratch
	rig:PivotTo(pivotStage)
	local bones = {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			d.Transform = CFrame.identity
			bones[d.Name] = d
		end
	end
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	local function load(clipKey: string)
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. IDS[clipKey]
		local track = animator:LoadAnimation(anim)
		track.Looped = false
		track:Play(0)
		track:AdjustSpeed(0)
		local waited = 0
		while track.Length <= 0 and waited < 10 do waited += task.wait() end
		assert(track.Length > 0, clipKey .. " never loaded")
		return track
	end
	local function at(name: string): Vector3 return bones[name].TransformedWorldCFrame.Position end
	-- calibration on the held pose
	local talk = load(rigName .. "_Talk")
	talk.TimePosition = 0.2
	animator:StepAnimations(0)
	local headCF0 = bones.Head.TransformedWorldCFrame
	local eyeWorld0 = Vector3.new(headCF0.Position.X, STAGE.Y + EYE_Y[rigName], at("headfront").Z)
	local eyeLocal = headCF0:PointToObjectSpace(eyeWorld0)
	talk:Stop(0)
	talk:Destroy()
	tracks[rigName] = {}
	local inv = pivotStage:Inverse()
	for _, clipKey in clips do
		local track = load(clipKey)
		local length = track.Length
		local list = {}
		local t = 0
		while true do
			track.TimePosition = math.min(t, length - 0.001)
			animator:StepAnimations(0)
			table.insert(list, {
				t = t,
				eye = inv * (bones.Head.TransformedWorldCFrame * eyeLocal),
				lh = inv * at("LeftHand"), rh = inv * at("RightHand"), lf = inv * at("LeftFoot"), rf = inv * at("RightFoot"),
			})
			if t >= length then break end
			t = math.min(t + FRAME_DT, length)
		end
		tracks[rigName][clipKey] = list
		track:Stop(0)
		animator:StepAnimations(0)
		track:Destroy()
	end
	rig:Destroy()
end

local function markCF(z: number, x: number): CFrame
	return CFrame.new(CX + x, 4, z) * CFrame.Angles(0, math.rad(0 + FACING), 0)
end

local function windowPoints(shot: string)
	local pts = {}
	for _, w in WINDOWS[shot] do
		for _, s in tracks[w[1]][w[2]] do
			if s.t >= w[3] - 1e-6 and s.t <= w[4] + 1e-6 then table.insert(pts, s) end
		end
	end
	return pts
end

local out: { string } = {}
local ok, err = pcall(function()
	sampleRig("Hoopla", { "Hoopla_Gasp", "Hoopla_Hype", "Hoopla_Talk", "Rival_Groove" })
	sampleRig("Knox", { "Knox_Block", "Knox_Yes", "Knox_Talk", "Rival_Groove" })
	for _, sc in SCENES do scenes[sc[1]] = buildScene(sc[2], sc[3]) end
	local function f(v: Vector3) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end

	-- eye-line tracks, as height above the feet and forward of the pivot (info)
	for rigName, clips in tracks do
		for clipKey, list in clips do
			local lo, hi, fz = math.huge, -math.huge, 0
			local handHi = -math.huge
			for _, s in list do
				lo, hi = math.min(lo, s.eye.Y - STAGE.Y), math.max(hi, s.eye.Y - STAGE.Y)
				handHi = math.max(handHi, s.lh.Y - STAGE.Y, s.rh.Y - STAGE.Y)
			end
			table.insert(out, string.format("EYE LINE %s %s: height above the feet %.2f..%.2f (rest-pose eye %.2f), hands up to %.2f", rigName, clipKey, lo, hi, EYE_Y[rigName], handHi))
		end
	end

	for _, cfg in CONFIGS do
		table.insert(out, "")
		table.insert(out, "##### CONFIG " .. cfg.name .. ": DeckLeft (-5.6, 4, " .. cfg.z .. "), DeckRight (5.6, 4, " .. cfg.z .. ")")
		for shotName, shot in SHOTS do
			local sx = if shot.mark == "DeckLeft" then -5.6 else 5.6
			local M = markCF(cfg.z, sx)
			local T = M * pivotStage:Inverse() -- not used: tracks are already pivot-local, world = M * local
			local pts = windowPoints(shotName)
			local eye = Vector3.new(CX + shot.eye[1], shot.eye[2], shot.eye[3])
			local function lookAt(y: number) return Vector3.new(CX + sx, y, cfg.z) end
			local function meanY(y: number): number
				local cf = CFrame.lookAt(eye, lookAt(y))
				local sum, n = 0, 0
				for _, s in pts do
					local _, py = project(cf, shot.fov, ASPECTS[1], M * s.eye)
					if py then sum += py; n += 1 end
				end
				return sum / n
			end
			local lo, hi = -40, 60
			for _ = 1, 40 do
				local mid = (lo + hi) / 2
				if meanY(mid) < 0.36 then lo = mid else hi = mid end
			end
			local lookY = math.floor((lo + hi) / 2 * 10 + 0.5) / 10
			local cf = CFrame.lookAt(eye, lookAt(lookY))
			local ymin, ymax, ysum, xs1, xs2 = math.huge, -math.huge, 0, 0, 0
			local handMin = math.huge
			for _, s in pts do
				local x1, y1 = project(cf, shot.fov, ASPECTS[1], M * s.eye)
				local x2 = project(cf, shot.fov, ASPECTS[2], M * s.eye)
				ymin, ymax, ysum = math.min(ymin, y1 :: number), math.max(ymax, y1 :: number), ysum + (y1 :: number)
				xs1 += x1 :: number
				xs2 += x2 :: number
				for _, p in { s.lh, s.rh } do
					local _, hy = project(cf, shot.fov, ASPECTS[1], M * p)
					if hy then handMin = math.min(handMin, hy) end
				end
			end
			local n = #pts
			table.insert(out, string.format("== %s [booth] eye {%d, %d, %d} look {%.1f, %.1f, %.1f} fov %d | face y mean %.2f range %.2f..%.2f over %d samples; x16:9 %.2f, x844 %.2f; highest hand reaches screen y %.2f", shotName, shot.eye[1], shot.eye[2], shot.eye[3], sx, lookY, cfg.z, shot.fov, ysum / n, ymin, ymax, n, xs1 / n, xs2 / n, handMin))
			local rows = {}
			for _, sc in SCENES do
				local wm = scenes[sc[1]]
				local best, bestName = math.huge, ""
				for _, p in wm:GetDescendants() do
					if p:IsA("BasePart") and p.Transparency < 0.95 then
						local d = distToPart(p, eye)
						if d < best then best, bestName = d, p:GetFullName():gsub("^ServerStorage%.C5W6Scene%.", "") end
					end
				end
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = {}
				local midface = M * pts[math.ceil(n / 2)].eye
				local dir = midface - eye
				local hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
				local guard = 0
				local ex = {}
				while hit and hit.Instance.Transparency >= 0.95 and guard < 8 do
					table.insert(ex, hit.Instance)
					rp.FilterDescendantsInstances = ex
					hit = wm:Raycast(eye, dir.Unit * (dir.Magnitude - 0.05), rp)
					guard += 1
				end
				table.insert(rows, string.format("%s: eye clearance %.2f (%s), sight line to the face %s", sc[1], best, bestName, if hit then "BLOCKED by " .. hit.Instance:GetFullName():gsub("^ServerStorage%.C5W6Scene%.", "") else "clear"))
			end
			for _, r in rows do table.insert(out, "     " .. r) end
		end

		-- StoryWide: the two deck actors' faces (all clips), PIP stand-ins by the c4 head height, front row, feet, backdrop
		local wideEye = Vector3.new(CX + 0, 13, 20)
		local fov = 55
		local Mh, Mk = markCF(cfg.z, -5.6), markCF(cfg.z, 5.6)
		local heroPts = {}
		for _, s in tracks.Hoopla.Rival_Groove do table.insert(heroPts, { "Hoopla idle", Mh * s.eye }) end
		for _, s in tracks.Hoopla.Hoopla_Hype do table.insert(heroPts, { "Hoopla Hype", Mh * s.eye }) end
		for _, s in tracks.Hoopla.Hoopla_Gasp do table.insert(heroPts, { "Hoopla Gasp", Mh * s.eye }) end
		for _, s in tracks.Knox.Rival_Groove do table.insert(heroPts, { "Knox dance", Mk * s.eye }) end
		for _, s in tracks.Knox.Knox_Block do table.insert(heroPts, { "Knox Block", Mk * s.eye }) end
		for _, s in tracks.Knox.Knox_Yes do table.insert(heroPts, { "Knox Yes", Mk * s.eye }) end
		table.insert(heroPts, { "Knox still", Mk * tracks.Knox.Knox_Talk[7].eye })
		local function wideMean(y: number): number
			local cf = CFrame.lookAt(wideEye, Vector3.new(CX, y, -30))
			local sum, n = 0, 0
			for _, h in heroPts do
				local _, py = project(cf, fov, ASPECTS[1], h[2])
				if py then sum += py; n += 1 end
			end
			return sum / n
		end
		local lo, hi = -40, 60
		for _ = 1, 40 do
			local mid = (lo + hi) / 2
			if wideMean(mid) < 0.36 then lo = mid else hi = mid end
		end
		local lookY = math.floor((lo + hi) / 2 * 10 + 0.5) / 10
		local cf = CFrame.lookAt(wideEye, Vector3.new(CX, lookY, -30))
		local groups: { [string]: { number } } = {}
		for _, h in heroPts do
			local x1, y1 = project(cf, fov, ASPECTS[1], h[2])
			local x2 = project(cf, fov, ASPECTS[2], h[2])
			local g = groups[h[1]] or { math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge }
			groups[h[1]] = g
			g[1], g[2] = math.min(g[1], y1 :: number), math.max(g[2], y1 :: number)
			g[3], g[4] = math.min(g[3], x1 :: number), math.max(g[4], x1 :: number)
			g[5], g[6] = math.min(g[5], x2 :: number), math.max(g[6], x2 :: number)
		end
		table.insert(out, string.format("== StoryWide [booth] eye {0, 13, 20} look {0, %.1f, -30} fov 55 (hero = both deck actors' faces)", lookY))
		for name, g in groups do
			table.insert(out, string.format("     %-12s face y %.2f..%.2f, x16:9 %.2f..%.2f, x844 %.2f..%.2f", name, g[1], g[2], g[3], g[4], g[5], g[6]))
		end
		local keep = {
			{ "PIP face at DeckRight (P3, c4 head height 4 + 3.4)", Vector3.new(CX + 5.6, 4 + 3.4, cfg.z) },
			{ "PIP face at PitCheer (C1, 3.4)", Vector3.new(CX + 0, 3.4, -15.3) },
			{ "Hoopla feet DeckLeft", Vector3.new(CX - 5.6, 4, cfg.z) },
			{ "Knox feet DeckRight", Vector3.new(CX + 5.6, 4, cfg.z) },
			{ "PIP feet PitCheer", Vector3.new(CX, 0, -15.3) },
			{ "front pit row left (-8, 0, -14)", Vector3.new(CX - 8, 0, -14) },
			{ "front pit row right (8, 0, -14)", Vector3.new(CX + 8, 0, -14) },
			{ "backdrop top-left", Vector3.new(CX - 10, 18, -40.3) },
			{ "backdrop top-right", Vector3.new(CX + 10, 18, -40.3) },
			{ "deck centre", Vector3.new(CX, 6, -24.5) },
		}
		for _, k in keep do
			local x1, y1 = project(cf, fov, ASPECTS[1], k[2])
			local x2 = project(cf, fov, ASPECTS[2], k[2])
			table.insert(out, string.format("     keep %-52s x16:9 %.2f x844 %.2f y %.2f%s", k[1], x1 :: number, x2 :: number, y1 :: number, if (y1 :: number) > 0.70 and k[1]:find("PIP face") then "  BELOW .70" else ""))
		end
		local clr = {}
		for _, sc in SCENES do
			local best = math.huge
			for _, p in scenes[sc[1]]:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.95 then best = math.min(best, distToPart(p, wideEye)) end
			end
			table.insert(clr, string.format("%s %.2f", sc[1], best))
		end
		table.insert(out, "     eye clearance: " .. table.concat(clr, " | "))
	end
end)
for _, wm in sceneAll do wm:Destroy() end
scratch:Destroy()
local left = SS:FindFirstChild("C5W6Scene")
while left do left:Destroy(); left = SS:FindFirstChild("C5W6Scene") end
if not ok then table.insert(out, "ERROR: " .. tostring(err)) end
return table.concat(out, "\n")
