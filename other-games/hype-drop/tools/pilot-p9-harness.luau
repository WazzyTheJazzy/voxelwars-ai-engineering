--!strict
-- HYPE DROP Meshy pilot, P9 measured play session (reports/06 section H, checks 3-8).
-- Studio-only test chunk: run with execute_luau in the CLIENT datamodel during a play session.
-- Nothing here is saved into the place; it builds under Workspace.PilotHarness and PlayerGui.PilotHarnessGui
-- and stops when the play session stops. Results land in Workspace.PilotHarness attributes (read them with
-- a second Client chunk) because one execute_luau call cannot wait the ~50 s the beat runs take.
--
-- Usage: set MODE below, run, then poll `workspace.PilotHarness:GetAttributes()`.
--   MODE = "setup"   builds 8 speaker sets, the fans (FANS = 24 or 6), hologram/icon/emissive probes, camera
--   MODE = "beat"    runs 32 beats each at 100, 120 and 150 BPM; writes phase error stats per BPM
--   MODE = "perf"    samples frame time 3 s, Stats memory tags, SceneAnalysis triangles and draw calls
--   MODE = "fans6"   reduces to 6 near rigs (Crowd.NearRigsLow) for the Low measurement

local MODE = "setup"
local FANS = 24

local GROOVE_ID = 118495303063109
local CHEER_ID = 139693873646257
local GROOVE_B = 12 -- AnimProbe: hip dips every ~0.51 s across 6.17 s
local CHEER_B = 2
local MIN_SPEED, MAX_SPEED = 0.6, 1.6 -- Anim.MinSpeed / MaxSpeed (A5)
local HALVE_FROM_BPM = 150 -- Motion.BeatHalveFromBpm
local RESYNC_BEATS, RESYNC_TOL = 4, 0.1 -- Anim.ResyncBeats / ResyncToleranceBeats
local PULSE = 1.08 -- cone Size pulse (Motion.BeatScaleMax placeholder)
local BOOTH_X0, BOOTH_DX, BOOTH_Z = -84, 24, -21 -- 8 anchors, speakers Anchor at y 4
local OWN = 4 -- booth whose view we measure (x = -12)

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local function harness(): Folder
	local f = workspace:FindFirstChild("PilotHarness") :: Folder?
	if f then return f end
	local nf = Instance.new("Folder")
	nf.Name = "PilotHarness"
	nf.Parent = workspace
	return nf
end

local function boothX(i: number): number
	return BOOTH_X0 + BOOTH_DX * (i - 1)
end

local function speeds(L: number, b0: number, bpm: number): (number, number)
	local b = b0
	if bpm >= HALVE_FROM_BPM then b *= 2 end
	local s = (L / b) * bpm / 60
	while s > MAX_SPEED do
		b *= 2
		s = (L / b) * bpm / 60
	end
	while s < MIN_SPEED and b % 2 == 0 do
		b /= 2
		s = (L / b) * bpm / 60
	end
	return s, b
end

local function setup()
	local root = harness()
	root:ClearAllChildren()
	-- Move the local character out of the shot.
	local char = Players.LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then hrp.CFrame = CFrame.new(0, 4, 120) hrp.Anchored = true end

	local speakers = RS:WaitForChild("Assets"):WaitForChild("GearPreview"):WaitForChild("speakers") :: Model
	for i = 1, 8 do
		local c = speakers:Clone()
		c.Name = "Speakers" .. i
		c:PivotTo(CFrame.new(boothX(i), 4, BOOTH_Z))
		c.Parent = root
	end

	local fan = RS.Assets.Crowd:WaitForChild("FanRig_A") :: Model
	local fans = Instance.new("Folder")
	fans.Name = "Fans"
	fans.Parent = root
	local n = 0
	for row = 0, 3 do
		for col = 0, 5 do
			n += 1
			if n > FANS then break end
			local c = fan:Clone()
			c.Name = "Fan" .. n
			c:PivotTo(CFrame.new(boothX(OWN) - 7.5 + col * 3, 0, -4 - row * 2.6) * CFrame.Angles(0, 0, 0))
			c.Parent = fans
		end
	end

	-- Check 4a: hologram (ForceField clone of the Stack mesh, SurfaceAppearance stripped).
	local holo = (speakers:FindFirstChild("StackL") :: MeshPart):Clone()
	for _, d in holo:GetChildren() do d:Destroy() end
	holo.Name = "HologramProbe"
	holo.Material = Enum.Material.ForceField
	holo.Color = Color3.fromRGB(46, 242, 255)
	holo.CFrame = CFrame.new(boothX(OWN) + 13, 4 + holo.Size.Y / 2, BOOTH_Z + 6)
	holo.Parent = root

	-- Check 5: emissive probe (Stack clone; its own color map used as the emissive mask).
	local em = (speakers:FindFirstChild("StackR") :: MeshPart):Clone()
	em.Name = "EmissiveProbe"
	em.CFrame = CFrame.new(boothX(OWN) - 13, 4 + em.Size.Y / 2, BOOTH_Z + 6)
	local sa = em:FindFirstChildOfClass("SurfaceAppearance")
	local emissiveNote = "no SurfaceAppearance"
	if sa then
		local ok, err = pcall(function()
			(sa :: any).EmissiveMaskContent = (sa :: any).ColorMapContent
			(sa :: any).EmissiveStrength = 1.5 -- Fx.EmissivePulseMax
			(sa :: any).EmissiveTint = Color3.fromRGB(255, 61, 168)
		end)
		emissiveNote = ok and "emissive set (mask = color map, strength 1.5)" or ("emissive not settable: " .. tostring(err))
	end
	em.Parent = root
	root:SetAttribute("EmissiveNote", emissiveNote)
	local bloom = game:GetService("Lighting"):FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Threshold = 1.6 end

	-- Check 4b: panel icon (ViewportFrame with the textured Stack).
	local gui = Instance.new("ScreenGui")
	gui.Name = "PilotHarnessGui"
	gui.ResetOnSpawn = false
	local vf = Instance.new("ViewportFrame")
	vf.Name = "IconProbe"
	vf.Size = UDim2.fromOffset(120, 120)
	vf.Position = UDim2.new(1, -136, 0, 16)
	vf.BackgroundColor3 = Color3.fromRGB(28, 21, 41)
	vf.Ambient = Color3.fromRGB(160, 150, 190)
	vf.LightColor = Color3.fromRGB(242, 238, 255)
	vf.Parent = gui
	local icon = (speakers:FindFirstChild("StackL") :: MeshPart):Clone()
	icon.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(-25), 0)
	icon.Parent = vf
	local cam = Instance.new("Camera")
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 1, icon.Size.Y * 1.3), Vector3.new(0, 0, 0))
	cam.Parent = vf
	vf.CurrentCamera = cam
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	-- Booth-view camera.
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(Vector3.new(boothX(OWN), 9, 18), Vector3.new(boothX(OWN), 5, BOOTH_Z))
	root:SetAttribute("Setup", string.format("speakers 8, fans %d, camera booth %d", FANS, OWN))
end

local function beatRuns()
	local root = harness()
	local fans = root:FindFirstChild("Fans") :: Folder
	local tracks: { AnimationTrack } = {}
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. GROOVE_ID
	local L = 0
	for _, f in fans:GetChildren() do
		local animator = f:FindFirstChildWhichIsA("Animator", true) :: Animator?
		if animator then
			local t = animator:LoadAnimation(anim)
			t.Looped = true
			table.insert(tracks, t)
		end
	end
	-- wait for length
	local t0 = os.clock()
	while #tracks > 0 and tracks[1].Length == 0 and os.clock() - t0 < 10 do task.wait(0.1) end
	L = #tracks > 0 and tracks[1].Length or 0
	root:SetAttribute("GrooveLength", L)
	root:SetAttribute("Rigs", #tracks)
	local cones = {}
	for _, sp in root:GetChildren() do
		for _, name in { "ConeL", "ConeR" } do
			local c = sp:FindFirstChild(name)
			if c then table.insert(cones, c) end
		end
	end
	for _, bpm in { 100, 120, 150 } do
		local s, b = speeds(L, GROOVE_B, bpm)
		local beatLen = 60 / bpm
		local clipBeat = L / b
		local start = os.clock()
		for _, t in tracks do
			t:Play(0.15)
			t:AdjustSpeed(s)
			t.TimePosition = 0
		end
		local errs = {}
		for beat = 1, 32 do
			local due = start + beat * beatLen
			while os.clock() < due do RunService.RenderStepped:Wait() end
			local beatNow = (os.clock() - start) / beatLen
			local target = ((beatNow % b) / b) * L
			for _, t in tracks do
				local d = math.abs(t.TimePosition - target)
				d = math.min(d, L - d)
				table.insert(errs, d / clipBeat)
				if beat % RESYNC_BEATS == 0 and d / clipBeat > RESYNC_TOL then t.TimePosition = target end
			end
			-- every-other-beat pulses at >= 150 BPM (photosensitivity rule)
			if bpm < HALVE_FROM_BPM or beat % 2 == 0 then
				for _, c in cones do
					local base = c:GetAttribute("BaseSize") or c.Size
					c.Size = base * PULSE
					task.delay(beatLen * 0.35, function() c.Size = base end)
					local fx = c:FindFirstChild("Fx_Ripple")
					local em = fx and fx:FindFirstChildWhichIsA("ParticleEmitter")
					if em then em:Emit(1) end
				end
			end
		end
		table.sort(errs)
		local median = errs[math.max(1, math.floor(#errs / 2))]
		local p95 = errs[math.max(1, math.floor(#errs * 0.95))]
		root:SetAttribute("Beat" .. bpm, string.format("speed %.3f, b %d, samples %d, median %.3f beat, p95 %.3f beat", s, b, #errs, median, p95))
	end
	for _, t in tracks do t:Stop(0.2) end
	root:SetAttribute("BeatDone", true)
end

local function perf(label: string)
	local root = harness()
	local dts = {}
	local stop = os.clock() + 3
	while os.clock() < stop do table.insert(dts, RunService.RenderStepped:Wait()) end
	local sum = 0
	for _, dt in dts do sum += dt end
	local avg = sum / #dts
	table.sort(dts)
	local p95 = dts[math.floor(#dts * 0.95)]
	local tex = Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)
	local meshMb = Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsMeshParts)
	local tris = "n/a"
	local ok, res = pcall(function() return (game:GetService("SceneAnalysisService") :: any):GetTriangleCompositionAsync() end)
	if ok and res then
		local parts = {}
		local function walk(node, depth)
			if depth > 2 then return end
			table.insert(parts, string.rep(">", depth) .. tostring(node.Name) .. "=" .. tostring(node.Size or node.Triangles or "") .. (node.DrawCalls and ("/dc" .. tostring(node.DrawCalls)) or ""))
			for _, ch in (node.Children or {}) do walk(ch, depth + 1) end
		end
		walk(res, 0)
		tris = table.concat(parts, " ")
	else
		tris = "SceneAnalysis failed: " .. tostring(res)
	end
	root:SetAttribute("Perf_" .. label, string.format("frame avg %.2f ms, p95 %.2f ms, GraphicsTexture %.1f MB, GraphicsMeshParts %.1f MB | %s", avg * 1000, p95 * 1000, tex, meshMb, tris))
end

if MODE == "setup" then
	setup()
	return harness():GetAttribute("Setup")
elseif MODE == "beat" then
	harness():SetAttribute("BeatDone", false)
	task.spawn(beatRuns)
	return "beat runs started (~50 s); poll workspace.PilotHarness attributes"
elseif MODE == "perf" then
	task.spawn(perf, "fans" .. #(harness():FindFirstChild("Fans") :: Folder):GetChildren())
	return "perf sampling started (~4 s)"
elseif MODE == "fans6" then
	local fans = harness():FindFirstChild("Fans") :: Folder
	for i, f in fans:GetChildren() do
		if i > 6 then f:Destroy() end
	end
	return "fans now " .. #fans:GetChildren()
end
return "unknown MODE"
