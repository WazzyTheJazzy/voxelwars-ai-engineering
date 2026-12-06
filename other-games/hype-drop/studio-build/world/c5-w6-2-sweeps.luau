assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 2 (TEMPORARY clones and scenes only): swept clearances of the real posed meshes.
-- Run through execute_luau (Edit). Only the JOBS table changes between runs of this file.
-- RUN LOG (3 runs): (1) Hoopla_Hype only, DeckLeft/DeckRight (timing test, unsigned distance); (2) the file as it stands now: Hoopla Hype/Gasp/Talk/Rival_Groove at DeckLeft/DeckRight;
-- (3) JOBS = { rig = "Knox", clips = Knox_Block, Knox_Yes, Knox_Talk, Rival_Groove, marks = DeckLeft, DeckRight, DeckLeftA (x -7.0), DeckRightA (x 7.0), DeckLeftB (z -28.3), DeckRightB (z -28.3) }
-- with the scene lines merged when the three scenes agree ("all 3 scenes:") and the MARKS candidates above. The grid and final chunks (3, 7) superseded the candidates.
-- Method: each clip plays on a clone of Rigs.<name> in Workspace.C5_W6_Scratch (the real Animator, published ids, TimePosition by hand, StepAnimations(0), 30 Hz).
-- Every frame the Body mesh is skinned exactly (EditableMesh vertices + bone weights, linear blend skinning, validated in chunk 1) and every vertex's SIGNED distance to
-- every obstacle box near the mark is taken (positive = clear by that many studs, negative = inside the box by that depth). Obstacles = every visible part of the scene
-- (Transparency < 1) except the Floor and the StageDeck the rig stands on, plus the DJ torso box (Lower + Upper torso of the R15 DJ at DeckSpot: x +-0.996, y 6.5..8.599,
-- z -28.502..-27.498 around the booth). Part boxes are the parts' bounding boxes (MeshParts too), which is conservative.
-- Scenes (ServerStorage WorldModels, destroyed before returning): garage1 = garage backdrop + venue-1 gear, club2 = club + venue-2 gear, showcase = space + all gear,
-- Booths idx-1, idx, idx+1 with their gear at the real anchors, Arena (Barricade, Trusses, TopBeam), Wings.
-- The rig is placed like StoryCast: pivot = CFrame.new(cx + x, y, z) * Angles(0, rad(yaw + FACING), 0). FACING 180: the template's pivot is rotated 180 degrees, so the
-- rig faces the mark's yaw direction only with facing 180 (chunk 1: facing 0 turns it to face -Z, away from the camera).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local AssetService = game:GetService("AssetService")
local map = workspace.Map

local JOBS = {
	{ rig = "Hoopla", clips = { "Hoopla_Hype", "Hoopla_Gasp", "Hoopla_Talk", "Rival_Groove" }, marks = { "DeckLeft", "DeckRight" }, booth = 4 },
}
local FACING = 180
local STAGE = Vector3.new(0, 300, 0)
local FRAME_DT = 1 / 30
local REPORT_WITHIN = 3
local MESH = { Hoopla = 91216174008814, Knox = 127409644980086 }
local IDS = {
	Hoopla_Talk = 121400055266415, Hoopla_Gasp = 126774037730998, Hoopla_Hype = 134121348724829,
	Knox_Block = 105144906381429, Knox_Talk = 87832088869712, Knox_Yes = 97484469602842,
	Rival_Groove = 128169389493795, Rival_Spin = 81315086784648, Rival_Challenge = 124452580362960,
	Crowd_HandWave = 93891951623458, Crowd_FistPump = 117994724084245, Crowd_Dance = 113694513312937, Crowd_Groove = 118495303063109,
}
local MARKS = {
	DeckLeft = { -5.6, 4, -27, 0 }, DeckRight = { 5.6, 4, -27, 0 }, WingLeft = { -10.5, 4, -28, 90 }, PitCheer = { 0, 0, -15.3, 0 },
	-- candidate fixes (run 6): A = further out in x, B = further back in z
	DeckLeftA = { -7.0, 4, -27, 0 }, DeckRightA = { 7.0, 4, -27, 0 }, DeckLeftB = { -5.6, 4, -28.3, 0 }, DeckRightB = { 5.6, 4, -28.3, 0 },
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

local function obstaclesNear(wm: Instance, pos: Vector3, cx: number)
	local list = {}
	for _, p in wm:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 and p.Name ~= "Floor" and p.Name ~= "StageDeck" then
			local lo, hi = aabbOf(p.CFrame, p.Size / 2)
			if hi.X > pos.X - 14 and lo.X < pos.X + 14 and hi.Z > pos.Z - 14 and lo.Z < pos.Z + 14 and hi.Y > pos.Y - 1 and lo.Y < pos.Y + 16 then
				local nm = p:GetFullName():gsub("^ServerStorage%.C5W6Scene%.", "")
				table.insert(list, { name = nm, cf = p.CFrame, half = p.Size / 2 })
			end
		end
	end
	table.insert(list, { name = "DJ_TorsoBox", cf = CFrame.new(cx, 7.5495, -28), half = Vector3.new(1.992, 2.099, 1.004) / 2 })
	return list
end

local meshCache: { [string]: any } = {}
local function skinFor(rigName: string, body: MeshPart)
	local cached = meshCache[rigName]
	if cached then return cached end
	local em = AssetService:CreateEditableMeshAsync(Content.fromAssetId(MESH[rigName]))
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
	meshCache[rigName] = data
	return data
end

local function dominantBone(data, vi: number): string
	local best, name = -1, "?"
	for s, w in data.w[vi] do
		if w > best then best, name = w, data.names[vi][s] end
	end
	return name
end

local out: { string } = {}
local t0 = os.clock()
local ok, err = pcall(function()
	for _, job in JOBS do
		local rigName = job.rig
		local cx = boothCx(job.booth)
		local template = RS.Assets.Rigs[rigName]
		local pivotStage = CFrame.new(STAGE) * CFrame.Angles(0, math.rad(FACING), 0)
		local rig = template:Clone()
		rig.Name = "Sweep_" .. rigName
		rig.Parent = scratch
		rig:PivotTo(pivotStage)
		local body = rig.Body :: MeshPart
		local data = skinFor(rigName, body)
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

		local targets = {}
		for _, markName in job.marks do
			local m = MARKS[markName]
			local markPos = Vector3.new(cx + m[1], m[2], m[3])
			local M = CFrame.new(markPos) * CFrame.Angles(0, math.rad(m[4] + FACING), 0)
			local T = M * pivotStage:Inverse()
			local Tinv = T:Inverse()
			local perScene = {}
			for _, sc in SCENES do
				local cacheKey = job.booth .. sc[1]
				local wm = sceneCache[cacheKey]
				if wm == nil then
					wm = buildScene(job.booth, sc[2], sc[3])
					sceneCache[cacheKey] = wm
				end
				local obs = {}
				for _, o in obstaclesNear(wm, markPos, cx) do
					local ocf = Tinv * o.cf
					local lo, hi = aabbOf(ocf, o.half)
					table.insert(obs, { name = o.name, inv = ocf:Inverse(), half = o.half, lo = lo, hi = hi, best = math.huge, at = 0, vi = 0, vp = Vector3.zero })
				end
				perScene[sc[1]] = obs
			end
			table.insert(targets, { name = markName, markPos = markPos, T = T, perScene = perScene, markY = m[2] })
		end

		for _, clipKey in job.clips do
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. IDS[clipKey]
			local track = animator:LoadAnimation(anim)
			track.Looped = false
			track:Play(0)
			track:AdjustSpeed(0)
			local waited = 0
			while track.Length <= 0 and waited < 10 do waited += task.wait() end
			local length = track.Length
			assert(length > 0, clipKey .. " never loaded")
			for _, tg in targets do
				for _, obs in tg.perScene do
					for _, o in obs do o.best, o.at, o.vi = math.huge, 0, 0 end
				end
				tg.sMin = Vector3.new(math.huge, math.huge, math.huge)
				tg.sMax = Vector3.new(-math.huge, -math.huge, -math.huge)
				tg.minY, tg.minYat = math.huge, 0
			end
			local mats = {}
			local posed = table.create(data.n)
			local t, frames = 0, 0
			while true do
				track.TimePosition = math.min(t, length - 0.001)
				animator:StepAnimations(0)
				frames += 1
				for name, b in bones do mats[name] = b.TransformedWorldCFrame * restInv[name] end
				local fmin = Vector3.new(math.huge, math.huge, math.huge)
				local fmax = Vector3.new(-math.huge, -math.huge, -math.huge)
				for i = 1, data.n do
					local nm, ws = data.names[i], data.w[i]
					local rest = restW[i]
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
				local tt = math.min(t, length)
				for _, tg in targets do
					tg.sMin = Vector3.new(math.min(tg.sMin.X, fmin.X), math.min(tg.sMin.Y, fmin.Y), math.min(tg.sMin.Z, fmin.Z))
					tg.sMax = Vector3.new(math.max(tg.sMax.X, fmax.X), math.max(tg.sMax.Y, fmax.Y), math.max(tg.sMax.Z, fmax.Z))
					local worldMinY = fmin.Y - STAGE.Y + tg.markPos.Y
					if worldMinY < tg.minY then tg.minY, tg.minYat = worldMinY, tt end
					for _, obs in tg.perScene do
						for _, o in obs do
							local gx = math.max(o.lo.X - fmax.X, fmin.X - o.hi.X, 0)
							local gy = math.max(o.lo.Y - fmax.Y, fmin.Y - o.hi.Y, 0)
							local gz = math.max(o.lo.Z - fmax.Z, fmin.Z - o.hi.Z, 0)
							local lb = math.sqrt(gx * gx + gy * gy + gz * gz)
							if lb < REPORT_WITHIN and (lb < o.best or lb == 0) then
								local best, bi, h = o.best, 0, o.half
								for i = 1, data.n do
									local r = o.inv * posed[i]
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
								if bi > 0 then
									o.best, o.at, o.vi = best, tt, bi
									o.vp = tg.T * posed[bi] - tg.markPos
								end
							end
						end
					end
				end
				if t >= length then break end
				t = math.min(t + FRAME_DT, length)
			end
			track:Stop(0)
			animator:StepAnimations(0)
			track:Destroy()
			anim:Destroy()
			for _, tg in targets do
				local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
				for _, cxs in { tg.sMin.X, tg.sMax.X } do
					for _, cys in { tg.sMin.Y, tg.sMax.Y } do
						for _, czs in { tg.sMin.Z, tg.sMax.Z } do
							local w = tg.T * Vector3.new(cxs, cys, czs) - tg.markPos
							lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
							hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
						end
					end
				end
				table.insert(out, string.format("%s @ %s (%d frames, Length %.2f): swept box rel mark x %.2f..%.2f, y %.2f..%.2f, z %.2f..%.2f | lowest vertex y %.3f (mark y %.1f) at %.2f s", clipKey, tg.name, frames, length, lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z, tg.minY, tg.markY, tg.minYat))
				local lineBy: { [string]: string } = {}
				for scName, obs in tg.perScene do
					local rows = {}
					for _, o in obs do
						if o.best < REPORT_WITHIN then table.insert(rows, o) end
					end
					table.sort(rows, function(a, b) return a.best < b.best end)
					local parts = {}
					local dj
					for _, o in obs do if o.name == "DJ_TorsoBox" then dj = o end end
					for i = 1, math.min(#rows, 3) do
						local o = rows[i]
						table.insert(parts, string.format("%s %.2f@%.2fs [%s at rel (%.2f, %.2f, %.2f)]", o.name, o.best, o.at, dominantBone(data, o.vi), o.vp.X, o.vp.Y, o.vp.Z))
					end
					lineBy[scName] = string.format("DJ_TorsoBox %s | nearest: %s", if dj and dj.best < REPORT_WITHIN then string.format("%.2f@%.2fs", dj.best, dj.at) else ">=3", if #parts > 0 then table.concat(parts, "; ") else "nothing within 3")
				end
				if lineBy.garage1 == lineBy.club2 and lineBy.club2 == lineBy.showcase then
					table.insert(out, "    all 3 scenes: " .. lineBy.garage1)
				else
					for _, sc in SCENES do table.insert(out, string.format("    %-8s %s", sc[1], lineBy[sc[1]])) end
				end
			end
		end
		rig:Destroy()
	end
end)
for _, wm in sceneAll do wm:Destroy() end
scratch:Destroy()
local left = SS:FindFirstChild("C5W6Scene")
while left do left:Destroy(); left = SS:FindFirstChild("C5W6Scene") end
table.insert(out, string.format("(%.1f s)", os.clock() - t0))
if not ok then table.insert(out, "ERROR: " .. tostring(err)) end
return table.concat(out, "\n")
