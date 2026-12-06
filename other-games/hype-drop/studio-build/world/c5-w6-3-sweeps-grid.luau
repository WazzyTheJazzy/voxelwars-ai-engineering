assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 3 (TEMPORARY clones and scenes only): chunk 2's swept-clearance method over a GRID of candidate marks, summary only.
-- For each candidate mark (x offset from the booth centre, z; y 4; yaw 0; facing 180) the worst clearance over every clip of the job and every obstacle (DJ torso box, DeckBody,
-- Jogs, DeckLights, speaker stacks, gear, backdrop: everything of chunk 2) is reported, with the obstacle, the clip and the time. Positive = clear by that many studs.
-- Only the JOBS (rig, side, xs, zs, clips) change between runs of this file. Scene: club2 (venue-2 gear, a superset of the garage's) unless SCENES says more.
-- RUN LOG (3 runs, same code with xs / zs per job): (1) Hoopla side -1, xs 5.6..8.8, zs -27..-30; (2) Knox side +1, same grid; (3) the fine grid now in JOBS (Hoopla xs 5.6/6.0, zs -28.5..-29.5;
-- Knox xs 5.6..6.8, zs -29..-30). Result: the limiting clip is Rival_Groove (the idle / dance loop); DeckLeft z -29.0 clears Hoopla by 1.20, DeckRight z -29.5 clears Knox by 1.21.
-- (Runs 1 and 2 read GRID_X / GRID_Z globals instead of job.xs / job.zs.)
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local AssetService = game:GetService("AssetService")
local map = workspace.Map

local JOBS = {
	{ rig = "Hoopla", side = -1, xs = { 5.6, 6.0 }, zs = { -28.5, -29, -29.5 }, clips = { "Hoopla_Hype", "Hoopla_Gasp", "Hoopla_Talk", "Rival_Groove" }, booth = 4 },
	{ rig = "Knox", side = 1, xs = { 5.6, 6.0, 6.4, 6.8 }, zs = { -29, -29.5, -30 }, clips = { "Knox_Block", "Knox_Yes", "Knox_Talk", "Rival_Groove" }, booth = 4 },
}
local FACING = 180
local STAGE = Vector3.new(0, 300, 0)
local FRAME_DT = 1 / 30
local REPORT_WITHIN = 3
local NEAR = 9
local IDS = {
	Hoopla_Talk = 121400055266415, Hoopla_Gasp = 126774037730998, Hoopla_Hype = 134121348724829,
	Knox_Block = 105144906381429, Knox_Talk = 87832088869712, Knox_Yes = 97484469602842,
	Rival_Groove = 128169389493795, Rival_Spin = 81315086784648, Rival_Challenge = 124452580362960,
	Crowd_HandWave = 93891951623458, Crowd_FistPump = 117994724084245, Crowd_Dance = 113694513312937, Crowd_Groove = 118495303063109,
}
local VENUE_MIN = { lightbars = 1, haze = 1, speakers = 1, confetti = 1, lasers = 2, ledpanels = 2, mirrorball = 2, sparks = 3, fireworks = 3, jumbotrons = 4, hologram = 5 }
local SCENES = { { "club2", "club", 2 } }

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
			if hi.X > pos.X - NEAR and lo.X < pos.X + NEAR and hi.Z > pos.Z - NEAR and lo.Z < pos.Z + NEAR and hi.Y > pos.Y - 1 and lo.Y < pos.Y + 16 then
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
	meshCache[rigName] = data
	return data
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
		for _, gx in job.xs do
			for _, gz in job.zs do
				local markPos = Vector3.new(cx + job.side * gx, 4, gz)
				local M = CFrame.new(markPos) * CFrame.Angles(0, math.rad(FACING), 0)
				local T = M * pivotStage:Inverse()
				local Tinv = T:Inverse()
				local obs = {}
				for _, sc in SCENES do
					local cacheKey = job.booth .. sc[1]
					local wm = sceneCache[cacheKey]
					if wm == nil then
						wm = buildScene(job.booth, sc[2], sc[3])
						sceneCache[cacheKey] = wm
					end
					for _, o in obstaclesNear(wm, markPos, cx) do
						local ocf = Tinv * o.cf
						local lo, hi = aabbOf(ocf, o.half)
						table.insert(obs, { name = o.name, inv = ocf:Inverse(), half = o.half, lo = lo, hi = hi, best = math.huge, at = 0 })
					end
				end
				table.insert(targets, { name = string.format("x%+.1f z%.1f", job.side * gx, gz), markPos = markPos, obs = obs, worst = math.huge, worstWhat = "" })
			end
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
				for _, o in tg.obs do o.best, o.at = math.huge, 0 end
			end
			local mats = {}
			local posed = table.create(data.n)
			local t = 0
			while true do
				track.TimePosition = math.min(t, length - 0.001)
				animator:StepAnimations(0)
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
					for _, o in tg.obs do
						local gx = math.max(o.lo.X - fmax.X, fmin.X - o.hi.X, 0)
						local gy = math.max(o.lo.Y - fmax.Y, fmin.Y - o.hi.Y, 0)
						local gz = math.max(o.lo.Z - fmax.Z, fmin.Z - o.hi.Z, 0)
						local lb = math.sqrt(gx * gx + gy * gy + gz * gz)
						if lb < REPORT_WITHIN and (lb < o.best or lb == 0) then
							local best, h = o.best, o.half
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
								if sd < best then best = sd end
							end
							if best < o.best then o.best, o.at = best, tt end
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
				for _, o in tg.obs do
					if o.best < tg.worst then tg.worst, tg.worstWhat = o.best, string.format("%s in %s @%.2fs", o.name, clipKey, o.at) end
				end
			end
		end
		table.insert(out, string.format("== %s side %d: worst clearance (studs) over %s", rigName, job.side, table.concat(job.clips, ", ")))
		for _, tg in targets do
			table.insert(out, string.format("   %-14s %s%.2f  (%s)", tg.name, if tg.worst >= 1 then "OK  " else "FAIL ", if tg.worst == math.huge then 9.99 else tg.worst, tg.worstWhat))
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
