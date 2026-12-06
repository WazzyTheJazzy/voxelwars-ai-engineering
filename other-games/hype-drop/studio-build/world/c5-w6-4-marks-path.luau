assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 4 (TEMPORARY clones and scenes only): WingLeft / PitCheer footprints, the stage deck under the marks, and the 0.8 s path WingLeft -> DeckLeft.
-- Same method as chunk 2 (exact skinned vertices of the real posed meshes, signed distance to every visible part of the scene + the DJ torso box). Only RUNS changes between runs.
--   kind "sweep": a clip played at a mark, as chunk 2. kind "path": the actor's walk between two marks: pivot = from:Lerp(to, u) (StoryCast lerps the pivot CFrame, yaw included),
--   the pose time runs poses[k].t0 .. t0 + seconds, u = 0..1 in 9 steps; the idle stance (Rival_Groove from 0) and the Gasp (from 1.0 s) are both checked, which brackets the blend.
-- PitCheer obstacles also include the invisible front-row Fan cards (the places the near fan rigs stand).
-- RUN LOG (1 run): the RUNS below as they stand (stage deck under the 4 marks in 8 booths; WingLeft sweeps at booths 4 and 1; the 0.8 s path WingLeft -> DeckLeft as built; PIP at PitCheer / PitFront).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local AssetService = game:GetService("AssetService")
local map = workspace.Map

local RUNS = {
	{ kind = "sweep", rig = "Hoopla", folder = "Rigs", scale = 1, booth = 4, marks = { "WingLeft" }, clips = { "Rival_Groove", "Hoopla_Gasp" } },
	{ kind = "sweep", rig = "Hoopla", folder = "Rigs", scale = 1, booth = 1, marks = { "WingLeft" }, clips = { "Rival_Groove", "Hoopla_Gasp" } },
	{ kind = "path", rig = "Hoopla", folder = "Rigs", scale = 1, booth = 4, from = "WingLeft", to = "DeckLeft", seconds = 0.8, poses = { { "Rival_Groove", 0 }, { "Hoopla_Gasp", 1.0 } } },
	{ kind = "sweep", rig = "FanRig_B", folder = "Crowd", scale = 0.85, booth = 4, marks = { "PitCheer", "PitFront" }, clips = { "Crowd_Groove", "Crowd_Dance" } },
}
local FACING = { Hoopla = 180, Knox = 180, FanRig_B = 180 }
local STAGE = Vector3.new(0, 300, 0)
local FRAME_DT = 1 / 30
local REPORT_WITHIN = 3
local IDS = {
	Hoopla_Talk = 121400055266415, Hoopla_Gasp = 126774037730998, Hoopla_Hype = 134121348724829,
	Knox_Block = 105144906381429, Knox_Talk = 87832088869712, Knox_Yes = 97484469602842,
	Rival_Groove = 128169389493795, Rival_Spin = 81315086784648, Rival_Challenge = 124452580362960,
	Crowd_HandWave = 93891951623458, Crowd_FistPump = 117994724084245, Crowd_Dance = 113694513312937, Crowd_Groove = 118495303063109,
}
local MARKS = {
	DeckLeft = { -5.6, 4, -27, 0 }, DeckRight = { 5.6, 4, -27, 0 }, WingLeft = { -10.5, 4, -28, 90 }, PitCheer = { 0, 0, -15.3, 0 }, PitFront = { 0, 0, -15.3, 180 },
	DeckLeftN = { -8.0, 4, -27, 0 }, DeckRightN = { 8.0, 4, -27, 0 },
}
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local SCENES = { { "garage1", "garage", 1 }, { "club2", "club", 2 }, { "showcase", "space", 5 } }
local function boothCx(i: number) return -84 + 24 * (i - 1) end

local scratch = workspace:FindFirstChild("C5_W6_Scratch")
if scratch then scratch:Destroy() end
scratch = Instance.new("Folder")
scratch.Name = "C5_W6_Scratch"
scratch.Parent = workspace
local sceneAll: { Instance } = {}
local sceneCache: { [string]: Instance } = {}

local function buildScene(idx: number, skin: string, venue: number)
	local wm = Instance.new("WorldModel")
	wm.Name = "C5W6Scene"
	wm.Parent = SS
	table.insert(sceneAll, wm)
	map.Arena:Clone().Parent = wm
	map.Wings:Clone().Parent = wm
	for i = math.max(1, idx - 1), math.min(8, idx + 1) do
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
	return wm
end

local function aabbOf(cf: CFrame, half: Vector3): (Vector3, Vector3)
	local ex = math.abs(cf.RightVector.X) * half.X + math.abs(cf.UpVector.X) * half.Y + math.abs(cf.LookVector.X) * half.Z
	local ey = math.abs(cf.RightVector.Y) * half.X + math.abs(cf.UpVector.Y) * half.Y + math.abs(cf.LookVector.Y) * half.Z
	local ez = math.abs(cf.RightVector.Z) * half.X + math.abs(cf.UpVector.Z) * half.Y + math.abs(cf.LookVector.Z) * half.Z
	local e = Vector3.new(ex, ey, ez)
	return cf.Position - e, cf.Position + e
end

local function obstaclesNear(wm: Instance, pos: Vector3, cx: number, radius: number)
	local list = {}
	for _, p in wm:GetDescendants() do
		local isCard = p:IsA("BasePart") and p.Parent ~= nil and p.Parent.Name == "CrowdPit" and p.Name:match("^Fan%d+$") ~= nil
		if p:IsA("BasePart") and (p.Transparency < 1 or isCard) and p.Name ~= "Floor" and p.Name ~= "StageDeck" then
			local lo, hi = aabbOf(p.CFrame, p.Size / 2)
			if hi.X > pos.X - radius and lo.X < pos.X + radius and hi.Z > pos.Z - radius and lo.Z < pos.Z + radius and hi.Y > pos.Y - 1 and lo.Y < pos.Y + 16 then
				local nm = p:GetFullName():gsub("^ServerStorage%.C5W6Scene%.", "")
				table.insert(list, { name = if isCard then nm .. "(card)" else nm, cf = p.CFrame, half = p.Size / 2 })
			end
		end
	end
	table.insert(list, { name = "DJ_TorsoBox", cf = CFrame.new(cx, 7.5495, -28), half = Vector3.new(1.992, 2.099, 1.004) / 2 })
	return list
end

local meshCache: { [string]: any } = {}
local function skinFor(key: string, body: MeshPart)
	local cached = meshCache[key]
	if cached then return cached end
	local em = AssetService:CreateEditableMeshAsync(Content.fromUri(body.MeshId))
	local verts = em:GetVertices()
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, v in verts do
		local q = em:GetPosition(v)
		mn = Vector3.new(math.min(mn.X, q.X), math.min(mn.Y, q.Y), math.min(mn.Z, q.Z))
		mx = Vector3.new(math.max(mx.X, q.X), math.max(mx.Y, q.Y), math.max(mx.Z, q.Z))
	end
	local centre, k = (mn + mx) / 2, body.Size.X / body.MeshSize.X
	local nameById = {}
	for _, id in em:GetBones() do nameById[id] = em:GetBoneName(id) end
	local data = { n = #verts, loc = {}, names = {}, w = {} }
	for i, v in verts do
		data.loc[i] = (em:GetPosition(v) - centre) * k
		local ids, ws = em:GetVertexBones(v), em:GetVertexBoneWeights(v)
		local nm, ww = {}, {}
		for s = 1, #ws do
			if ws[s] > 0 then table.insert(nm, nameById[ids[s]]); table.insert(ww, ws[s]) end
		end
		data.names[i], data.w[i] = nm, ww
	end
	meshCache[key] = data
	return data
end

local function dominantBone(data, vi: number): string
	local best, name = -1, "?"
	for s, w in data.w[vi] do
		if w > best then best, name = w, data.names[vi][s] end
	end
	return name
end

-- A rig clone on the stage with its skin data. The cast row's facing 180 puts the pivot at Angles(0, rad(yaw + 180)).
local function prepareRig(job)
	local template = RS.Assets[job.folder][job.rig]
	local rig = template:Clone()
	rig.Name = "Run_" .. job.rig
	rig.Parent = scratch
	if job.scale ~= 1 then rig:ScaleTo(rig:GetScale() * job.scale) end
	local pivotStage = CFrame.new(STAGE) * CFrame.Angles(0, math.rad(FACING[job.rig]), 0)
	rig:PivotTo(pivotStage)
	local body = rig:FindFirstChild("Body") :: MeshPart
	local data = skinFor(job.rig .. job.scale, body)
	local bones, restInv = {}, {}
	for _, d in rig:GetDescendants() do
		if d:IsA("Bone") then
			d.Transform = CFrame.identity
			bones[d.Name] = d
			restInv[d.Name] = d.TransformedWorldCFrame:Inverse()
		end
	end
	local restW = table.create(data.n)
	for i = 1, data.n do restW[i] = body.CFrame * data.loc[i] end
	local animator = rig:FindFirstChildWhichIsA("Animator", true) :: Animator
	return { rig = rig, data = data, bones = bones, restInv = restInv, restW = restW, animator = animator, pivotStage = pivotStage, mats = {}, posed = table.create(data.n) }
end

local function poseAt(R, track: AnimationTrack, time: number)
	track.TimePosition = math.max(0, math.min(time, track.Length - 0.001))
	R.animator:StepAnimations(0)
	local data, mats, posed = R.data, R.mats, R.posed
	for name, b in R.bones do mats[name] = b.TransformedWorldCFrame * R.restInv[name] end
	local fmin = Vector3.new(math.huge, math.huge, math.huge)
	local fmax = Vector3.new(-math.huge, -math.huge, -math.huge)
	for i = 1, data.n do
		local nm, ws = data.names[i], data.w[i]
		local rest = R.restW[i]
		local p
		if #nm == 1 then
			p = mats[nm[1]] * rest
		else
			p = Vector3.zero
			for s = 1, #nm do p += (mats[nm[s]] * rest) * ws[s] end
		end
		posed[i] = p
		fmin = Vector3.new(math.min(fmin.X, p.X), math.min(fmin.Y, p.Y), math.min(fmin.Z, p.Z))
		fmax = Vector3.new(math.max(fmax.X, p.X), math.max(fmax.Y, p.Y), math.max(fmax.Z, p.Z))
	end
	return fmin, fmax
end

local function loadTrack(R, clipKey: string): AnimationTrack
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. IDS[clipKey]
	local track = R.animator:LoadAnimation(anim)
	track.Looped = false
	track:Play(0)
	track:AdjustSpeed(0)
	local waited = 0
	while track.Length <= 0 and waited < 10 do waited += task.wait() end
	assert(track.Length > 0, clipKey .. " never loaded")
	return track
end

-- signed distance of the posed vertices (stage frame) to an obstacle given its inverse CFrame in the stage frame
local function nearest(R, inv: CFrame, h: Vector3): (number, number)
	local best, bi = math.huge, 0
	local posed = R.posed
	for i = 1, R.data.n do
		local r = inv * posed[i]
		local ax, ay, az = math.abs(r.X) - h.X, math.abs(r.Y) - h.Y, math.abs(r.Z) - h.Z
		local sd
		if ax <= 0 and ay <= 0 and az <= 0 then
			sd = math.max(ax, ay, az)
		else
			local bx, by, bz = math.max(ax, 0), math.max(ay, 0), math.max(az, 0)
			sd = math.sqrt(bx * bx + by * by + bz * bz)
		end
		if sd < best then best, bi = sd, i end
	end
	return best, bi
end

local function sceneObstacles(job, centre: Vector3, radius: number)
	local cx = boothCx(job.booth)
	local perScene = {}
	for _, sc in SCENES do
		local cacheKey = job.booth .. sc[1]
		local wm = sceneCache[cacheKey]
		if wm == nil then
			wm = buildScene(job.booth, sc[2], sc[3])
			sceneCache[cacheKey] = wm
		end
		local obs = {}
		for _, o in obstaclesNear(wm, centre, cx, radius) do
			table.insert(obs, { name = o.name, cf = o.cf, half = o.half, winv = o.cf:Inverse(), best = math.huge, at = 0, vi = 0, vp = Vector3.zero })
		end
		perScene[sc[1]] = obs
	end
	return perScene
end

local function summarise(out, label: string, data, perScene)
	local lineBy: { [string]: string } = {}
	for scName, obs in perScene do
		local rows = {}
		for _, o in obs do
			if o.best < REPORT_WITHIN then table.insert(rows, o) end
		end
		table.sort(rows, function(a, b) return a.best < b.best end)
		local parts = {}
		for i = 1, math.min(#rows, 4) do
			local o = rows[i]
			table.insert(parts, string.format("%s %.2f@%.2fs [%s rel (%.2f, %.2f, %.2f)]", o.name, o.best, o.at, dominantBone(data, o.vi), o.vp.X, o.vp.Y, o.vp.Z))
		end
		lineBy[scName] = if #parts > 0 then table.concat(parts, "; ") else "nothing within 3"
	end
	if lineBy.garage1 == lineBy.club2 and lineBy.club2 == lineBy.showcase then
		table.insert(out, "    all 3 scenes: " .. lineBy.garage1)
	else
		for _, sc in SCENES do table.insert(out, string.format("    %-8s %s", sc[1], lineBy[sc[1]])) end
	end
end

local out: { string } = {}
local t0 = os.clock()
local ok, err = pcall(function()
	-- the stage deck under the marks
	local deck = map.Arena.StageDeck
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { deck }
	local deckLines = {}
	for i = 1, 8 do
		local cx = boothCx(i)
		local cells = {}
		for _, name in { "WingLeft", "DeckLeft", "DeckRight", "PitCheer" } do
			local m = MARKS[name]
			local worst = 9
			for _, d in { { 0, 0 }, { 1.9, 1.9 }, { -1.9, 1.9 }, { 1.9, -1.9 }, { -1.9, -1.9 } } do
				local hit = workspace:Raycast(Vector3.new(cx + m[1] + d[1], m[2] + 5, m[3] + d[2]), Vector3.new(0, -12, 0), rp)
				worst = if hit then math.min(worst, hit.Position.Y) else -1
			end
			table.insert(cells, string.format("%s %s", name, if name == "PitCheer" then "(not on the deck, y 0)" else string.format("deck top y %.2f", worst)))
		end
		table.insert(deckLines, string.format("   Booth%d (cx %d): %s", i, cx, table.concat(cells, "; ")))
	end
	table.insert(out, "STAGE DECK (Arena.StageDeck, x -100..100, z -48..-18, top y 4) under each mark and four footprint corners (+-1.9):")
	for _, l in deckLines do table.insert(out, l) end

	for _, job in RUNS do
		local R = prepareRig(job)
		local cx = boothCx(job.booth)
		if job.kind == "sweep" then
			local targets = {}
			for _, markName in job.marks do
				local m = MARKS[markName]
				local markPos = Vector3.new(cx + m[1], m[2], m[3])
				local M = CFrame.new(markPos) * CFrame.Angles(0, math.rad(m[4] + FACING[job.rig]), 0)
				local T = M * R.pivotStage:Inverse()
				table.insert(targets, { name = markName, markPos = markPos, T = T, perScene = sceneObstacles(job, markPos, 14), markY = m[2] })
			end
			for _, clipKey in job.clips do
				local track = loadTrack(R, clipKey)
				local length = track.Length
				for _, tg in targets do
					for _, obs in tg.perScene do for _, o in obs do o.best, o.at, o.vi = math.huge, 0, 0 end end
					tg.sMin = Vector3.new(math.huge, math.huge, math.huge)
					tg.sMax = Vector3.new(-math.huge, -math.huge, -math.huge)
					tg.minY = math.huge
				end
				local t, frames = 0, 0
				while true do
					local fmin, fmax = poseAt(R, track, t)
					frames += 1
					for _, tg in targets do
						tg.sMin = Vector3.new(math.min(tg.sMin.X, fmin.X), math.min(tg.sMin.Y, fmin.Y), math.min(tg.sMin.Z, fmin.Z))
						tg.sMax = Vector3.new(math.max(tg.sMax.X, fmax.X), math.max(tg.sMax.Y, fmax.Y), math.max(tg.sMax.Z, fmax.Z))
						tg.minY = math.min(tg.minY, fmin.Y - STAGE.Y + tg.markPos.Y)
						local Tinv = tg.T:Inverse()
						for _, obs in tg.perScene do
							for _, o in obs do
								local ocf = Tinv * o.cf
								local lo, hi = aabbOf(ocf, o.half)
								local gx = math.max(lo.X - fmax.X, fmin.X - hi.X, 0)
								local gy = math.max(lo.Y - fmax.Y, fmin.Y - hi.Y, 0)
								local gz = math.max(lo.Z - fmax.Z, fmin.Z - hi.Z, 0)
								local lb = math.sqrt(gx * gx + gy * gy + gz * gz)
								if lb < REPORT_WITHIN and (lb < o.best or lb == 0) then
									local best, bi = nearest(R, ocf:Inverse(), o.half)
									if best < o.best then
										o.best, o.at, o.vi = best, math.min(t, length), bi
										o.vp = tg.T * R.posed[bi] - tg.markPos
									end
								end
							end
						end
					end
					if t >= length then break end
					t = math.min(t + FRAME_DT, length)
				end
				track:Stop(0)
				R.animator:StepAnimations(0)
				track:Destroy()
				for _, tg in targets do
					local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
					for _, a in { tg.sMin.X, tg.sMax.X } do
						for _, b in { tg.sMin.Y, tg.sMax.Y } do
							for _, c in { tg.sMin.Z, tg.sMax.Z } do
								local w = tg.T * Vector3.new(a, b, c) - tg.markPos
								lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
								hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
							end
						end
					end
					table.insert(out, string.format("SWEEP %s @ %s booth %d (%d frames, Length %.2f): swept box rel mark x %.2f..%.2f, y %.2f..%.2f, z %.2f..%.2f | lowest vertex y %.3f (mark y %.1f)", clipKey, tg.name, job.booth, frames, length, lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z, tg.minY, tg.markY))
					summarise(out, clipKey, R.data, tg.perScene)
				end
			end
		else
			local a, b = MARKS[job.from], MARKS[job.to]
			local posA, posB = Vector3.new(cx + a[1], a[2], a[3]), Vector3.new(cx + b[1], b[2], b[3])
			local MA = CFrame.new(posA) * CFrame.Angles(0, math.rad(a[4] + FACING[job.rig]), 0)
			local MB = CFrame.new(posB) * CFrame.Angles(0, math.rad(b[4] + FACING[job.rig]), 0)
			local perScene = sceneObstacles(job, (posA + posB) / 2, 16)
			local STEPS = 8
			for _, pose in job.poses do
				local clipKey, from = pose[1], pose[2]
				local track = loadTrack(R, clipKey)
				for _, obs in perScene do for _, o in obs do o.best, o.at, o.vi = math.huge, 0, 0 end end
				local lowest = math.huge
				for s = 0, STEPS do
					local u = s / STEPS
					local fmin, fmax = poseAt(R, track, from + job.seconds * u)
					local pivotCF = MA:Lerp(MB, u)
					local T = pivotCF * R.pivotStage:Inverse()
					local Tinv = T:Inverse()
					lowest = math.min(lowest, fmin.Y - STAGE.Y + pivotCF.Position.Y)
					for _, obs in perScene do
						for _, o in obs do
							local ocf = Tinv * o.cf
							local lo, hi = aabbOf(ocf, o.half)
							local gx = math.max(lo.X - fmax.X, fmin.X - hi.X, 0)
							local gy = math.max(lo.Y - fmax.Y, fmin.Y - hi.Y, 0)
							local gz = math.max(lo.Z - fmax.Z, fmin.Z - hi.Z, 0)
							local lb = math.sqrt(gx * gx + gy * gy + gz * gz)
							if lb < REPORT_WITHIN and (lb < o.best or lb == 0) then
								local best, bi = nearest(R, ocf:Inverse(), o.half)
								if best < o.best then
									o.best, o.at, o.vi = best, u, bi
									o.vp = T * R.posed[bi] - pivotCF.Position
								end
							end
						end
					end
				end
				track:Stop(0)
				R.animator:StepAnimations(0)
				track:Destroy()
				table.insert(out, string.format("PATH %s -> %s booth %d, %.1f s (%d steps), pose %s from %.1f s: lowest vertex y %.3f; u = path fraction", job.from, job.to, job.booth, job.seconds, STEPS + 1, clipKey, from, lowest))
				summarise(out, clipKey, R.data, perScene)
			end
		end
		R.rig:Destroy()
	end
end)
for _, wm in sceneAll do wm:Destroy() end
scratch:Destroy()
local left = SS:FindFirstChild("C5W6Scene")
while left do left:Destroy(); left = SS:FindFirstChild("C5W6Scene") end
table.insert(out, string.format("(%.1f s)", os.clock() - t0))
if not ok then table.insert(out, "ERROR: " .. tostring(err)) end
return table.concat(out, "\n")
