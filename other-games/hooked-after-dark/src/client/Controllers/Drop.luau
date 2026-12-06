--[[
	Drop (client) — THE DROP minigame.

	  DESCEND  the camera rides the lure down the shaft; layer names flash past
	  BITE     "!" — a fish bit at the bottom
	  CLIMB    the lure races back up; switch between 3 lanes (A/D, ←/→, tap left/right, or the
	           ◀ ▶ buttons) to dodge jellyfish, spike rocks and Lurker tentacles. 3 hits = it got away.

	The server generated the hazard schedule and owns the timing; we only report success/fail.
	Drop.state is public so tests/bots can see what the player sees.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Assets = require(Shared.Assets)
local FishData = require(Shared.FishData)
local DropLogic = require(Shared.DropLogic)
local FishPose = require(Shared.FishPose)
local UI = require(script.Parent.UI)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Drop = {}
Drop.state = nil :: any -- { token, phase, lane, hearts, hazards, climb, climbStart, depth, ... }
Drop.auto = false -- set by the Fishing controller when auto-fishing
Drop.onFinished = nil :: ((boolean) -> ())?
Drop.move = function(_dir: number) end -- defined below

---------------------------------------------------------------------------
-- HUD: depth meter (right), hearts, phase text, lane buttons
---------------------------------------------------------------------------
local new, label, button, corner = UI.new, UI.label, UI.button, UI.corner
local frame = UI.scaled(new("Frame", {
	Name = "DropFrame",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.fromOffset(150, 330),
	BackgroundColor3 = Color3.fromRGB(10, 20, 40),
	BackgroundTransparency = 0.2,
	Visible = false,
	Parent = UI.hud,
}, { corner(14) }))
local depthText = label({ Name = "DepthText", Size = UDim2.new(1, -12, 0, 40), Position = UDim2.fromOffset(6, 4), Font = Enum.Font.FredokaOne, Text = "0m", Parent = frame })
local bar = new("Frame", { Name = "DepthBar", Position = UDim2.fromOffset(62, 50), Size = UDim2.fromOffset(26, 230), BackgroundColor3 = Color3.fromRGB(20, 40, 70), Parent = frame }, { corner(8) })
local marker = new("Frame", { Name = "DepthMarker", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 10), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = Color3.fromRGB(255, 220, 80), ZIndex = 3, Parent = bar }, { corner(5) })
local heartsText = label({ Name = "Hearts", Size = UDim2.new(1, -12, 0, 34), Position = UDim2.fromOffset(6, 288), Font = Enum.Font.FredokaOne, Text = "", TextColor3 = Color3.fromRGB(255, 90, 110), Parent = frame })
local phaseText = UI.scaled(label({ Name = "DropPhase", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.fromOffset(520, 50), Font = Enum.Font.FredokaOne, Text = "", Visible = false, Parent = UI.hud }))
new("UIStroke", { Thickness = 3, Parent = phaseText })
local layerBand: { Frame } = {}

local leftButton = UI.scaled(button({ Name = "DropLeft", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 110, 1, -90), Size = UDim2.fromOffset(110, 110), BackgroundColor3 = Color3.fromRGB(40, 120, 200), Text = "◀", Visible = false, Parent = UI.hud }, function()
	Drop.move(-1)
end))
local rightButton = UI.scaled(button({ Name = "DropRight", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -180, 1, -90), Size = UDim2.fromOffset(110, 110), BackgroundColor3 = Color3.fromRGB(40, 120, 200), Text = "▶", Visible = false, Parent = UI.hud }, function()
	Drop.move(1)
end))

local function buildBands(depth: number)
	for _, b in layerBand do
		b:Destroy()
	end
	layerBand = {}
	for i, zone in Config.Zones do
		local from = zone.from
		local to = if Config.Zones[i + 1] then Config.Zones[i + 1].from else depth
		if from < depth then
			local band = new("Frame", {
				Name = "Band" .. i,
				Position = UDim2.fromScale(0, from / depth),
				Size = UDim2.fromScale(1, (math.min(to, depth) - from) / depth),
				BackgroundColor3 = zone.color,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Parent = bar,
			})
			table.insert(layerBand, band)
		end
	end
end

---------------------------------------------------------------------------
-- world FX (local only)
---------------------------------------------------------------------------
local fx: Folder? = nil
local lure: BasePart? = nil
local tint: ColorCorrectionEffect? = nil
local renderConn: RBXScriptConnection? = nil

local HAZARD_ASSET = { jelly = "Hazard_Jellyfish", spike = "Hazard_SpikeRock", tentacle = "Lurker_Tentacle" }
local HAZARD_COLOR = { jelly = Color3.fromRGB(250, 120, 190), spike = Color3.fromRGB(200, 50, 50), tentacle = Color3.fromRGB(15, 75, 85) }

---------------------------------------------------------------------------
-- shared catch effects (also used by pool fishing)
---------------------------------------------------------------------------
function Drop.splash(position: Vector3, big: boolean?)
	local p = Instance.new("Part")
	p.Name = "Splash"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.one
	p.Position = Vector3.new(position.X, Config.WATER_LEVEL + 0.2, position.Z)
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.Speed = NumberRange.new(10, 20)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Lifetime = NumberRange.new(0.5, 0.9)
	e.Acceleration = Vector3.new(0, -40, 0)
	e.Size = NumberSequence.new(if big then 1.4 else 0.8, 0)
	e.Color = ColorSequence.new(Color3.fromRGB(220, 245, 255))
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = p
	p.Parent = workspace
	e:Emit(if big then 40 else 18)
	task.delay(1.5, function()
		p:Destroy()
	end)
end

-- A fish model flies in an arc from where it was to the player's head (the server then shows
-- the "held up" fish everyone can see). It faces along its flight path, back up, never flipping.
-- Destroys the model at the end.
function Drop.flyToPlayer(model: Model, duration: number?)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local from = model:GetPivot()
	local fallbackHeading = from.LookVector
	duration = duration or 0.6
	task.spawn(function()
		local t0 = os.clock()
		local last = from.Position
		while model.Parent and os.clock() - t0 < duration do
			local target = if head and head:IsA("BasePart") then head.Position + Vector3.new(0, 3, 0) else from.Position
			local p = (os.clock() - t0) / duration
			local pos = from.Position:Lerp(target, p) + Vector3.new(0, math.sin(p * math.pi) * 10, 0)
			local rot = FishPose.along(pos - last, fallbackHeading) * CFrame.Angles(0, math.sin(p * 40) * 0.35, 0)
			model:PivotTo(CFrame.new(pos) * rot)
			last = pos
			task.wait(1 / 60)
		end
		model:Destroy()
	end)
end

-- The fish breaks free and dives away nose-first into the dark (back up, tail wagging).
function Drop.swimAway(model: Model)
	local from = model:GetPivot()
	local heading = Vector3.new(from.LookVector.X, 0, from.LookVector.Z)
	heading = if heading.Magnitude > 1e-3 then heading.Unit else Vector3.new(1, 0, 0)
	task.spawn(function()
		local t0 = os.clock()
		while model.Parent and os.clock() - t0 < 1 do
			local p = os.clock() - t0
			local pos = from.Position + heading * (p * 8) + Vector3.new(0, -p * p * 30, 0)
			model:PivotTo(CFrame.new(pos) * FishPose.orient(heading, math.rad(-55), math.sin(p * 30) * 0.4))
			task.wait(1 / 60)
		end
		model:Destroy()
	end)
end

-- The hooked fish wriggles on the line: mouth on the hook (`toward`), body hanging nose-up below
-- it, back always up (see shared/FishPose — the old lookAt-straight-up pose rendered it belly-up).
-- Kept for callers that have no model handy: assumes the mouth is 2 studs in front of the pivot.
function Drop.thrashCFrame(position: Vector3, toward: Vector3, t: number, intensity: number): CFrame
	local heading = Vector3.new(toward.X - position.X, 0, toward.Z - position.Z)
	local rot = FishPose.orient(if heading.Magnitude > 1e-3 then heading else Vector3.new(1, 0, 0), FishPose.HANG_PITCH * intensity, math.sin(t * 15) * 0.5 * intensity, math.sin(t * 11) * 0.3 * intensity)
	return CFrame.new(position) * rot
end

-- A line between two attachments (the drop's main line and the leader to the fish's mouth).
local function line(a0: Attachment, a1: Attachment, parent: Instance, width: number): Beam
	local b = Instance.new("Beam")
	b.Name = "Line"
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.Width0 = width
	b.Width1 = width
	b.FaceCamera = true
	b.Segments = 1
	b.LightEmission = 0.4
	b.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	b.Parent = parent
	return b
end

Drop.LEADER = 1.5 -- studs of line between the lure and the hook

local function lanePos(lane: number, y: number): Vector3
	local hole = Config.SINKHOLE_CENTER
	return Vector3.new(hole.X + DropLogic.laneOffset(lane), y, hole.Z)
end

local function spawnHazards(hazards)
	if not fx then
		return
	end
	for i, h in hazards do
		if h.kind == "wall" then
			-- one jellyfish / spike rock per blocked lane
			for k, lane in h.lanes do
				local hole = Config.SINKHOLE_CENTER
				local pos = Vector3.new(hole.X + DropLogic.laneOffset(lane), Config.WATER_LEVEL - h.depth, hole.Z)
				local kind = if k % 2 == 0 then "spike" else "jelly"
				local model = Assets.spawn(HAZARD_ASSET[kind], CFrame.new(pos), { size = 6 })
				if not model then
					model = Instance.new("Model")
					local p = Instance.new("Part")
					p.Anchored = true
					p.CanCollide = false
					p.CanQuery = false
					p.Shape = Enum.PartType.Ball
					p.Size = Vector3.one * 5
					p.Color = HAZARD_COLOR[kind]
					p.Material = Enum.Material.Neon
					p.CFrame = CFrame.new(pos)
					p.Parent = model
					model.PrimaryPart = p
				end
				model.Name = "Hazard" .. i .. "_" .. k
				model.Parent = fx
			end
			continue
		end
		local lanes = h.lanes
		local x = 0
		for _, l in lanes do
			x += DropLogic.laneOffset(l)
		end
		x /= #lanes
		local hole = Config.SINKHOLE_CENTER
		local pos = Vector3.new(hole.X + x, Config.WATER_LEVEL - h.depth, hole.Z)
		local size = if h.kind == "tentacle" then Config.DROP_LANE_SPACING * 2.2 else 6
		local cf = if h.kind == "tentacle" then CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)) else CFrame.new(pos)
		local model = Assets.spawn(HAZARD_ASSET[h.kind], cf, { size = size, axis = if h.kind == "tentacle" then "Y" else "max" })
		if not model then
			model = Instance.new("Model")
			local p = Instance.new("Part")
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.Shape = if h.kind == "tentacle" then Enum.PartType.Block else Enum.PartType.Ball
			p.Size = if h.kind == "tentacle" then Vector3.new(size, 3, 3) else Vector3.one * 5
			p.Color = HAZARD_COLOR[h.kind]
			p.Material = Enum.Material.Neon
			p.CFrame = CFrame.new(pos)
			p.Parent = model
			model.PrimaryPart = p
		end
		model.Name = "Hazard" .. i
		model.Parent = fx
	end
end

local function cleanupWorld()
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if fx then
		fx:Destroy()
		fx = nil
	end
	lure = nil
	if tint then
		tint:Destroy()
		tint = nil
	end
	camera.CameraType = Enum.CameraType.Custom
	frame.Visible = false
	phaseText.Visible = false
	leftButton.Visible = false
	rightButton.Visible = false
	-- show the server lure again
	local serverLure = workspace:FindFirstChild(player.Name .. "_Bobber")
	if serverLure and serverLure:IsA("BasePart") then
		serverLure.LocalTransparencyModifier = 0
	end
end

---------------------------------------------------------------------------
-- flow
---------------------------------------------------------------------------
local function setPhase(text: string, color: Color3)
	phaseText.Text = text
	phaseText.TextColor3 = color
	phaseText.Visible = true
end

local function finish(success: boolean)
	local st = Drop.state
	if not st or st.done then
		return
	end
	st.done = true
	Remotes.DropResult:FireServer(st.token, success, Drop.auto)
	local fish = st.fishModel
	st.fishModel = nil
	if fish then
		fish.Parent = workspace -- outlive the drop FX folder for its last moment
		if success then
			Drop.splash(fish:GetPivot().Position, true)
			Drop.flyToPlayer(fish)
		else
			Drop.swimAway(fish)
		end
	end
	if not success then
		setPhase("💔 It broke free…", Color3.fromRGB(255, 120, 120))
	else
		setPhase("🎣 LANDED IT!", Color3.fromRGB(120, 255, 140))
	end
	task.delay(0.6, function()
		if Drop.state == st then
			Drop.state = nil
			cleanupWorld()
		end
	end)
	if Drop.onFinished then
		Drop.onFinished(success)
	end
end

function Drop.move(dir: number)
	local st = Drop.state
	if not st or st.phase ~= "climb" or st.done then
		return
	end
	st.lane = math.clamp(st.lane + dir, 1, Config.DROP_LANES)
end

function Drop.cancel()
	Drop.state = nil
	cleanupWorld()
end

function Drop.isActive(): boolean
	return Drop.state ~= nil
end

local function onDropStart(info)
	cleanupWorld()
	local now = os.clock()
	local st = {
		token = info.token,
		depth = info.depth,
		descend = info.descend,
		bite = info.bite,
		climb = info.climb,
		hazards = info.hazards,
		hearts = info.hearts,
		light = info.light or 0,
		tutorial = info.tutorial,
		fishId = info.fishId,
		mutation = info.mutation,
		fishModel = nil :: Model?,
		fishHeading = nil :: Vector3?,
		fishMouth = nil :: Vector3?,
		biteStart = 0,
		lane = 2,
		phase = "descend",
		start = now,
		climbStart = now + info.descend + info.bite,
		resolved = {},
		done = false,
	}
	Drop.state = st
	local folder = Instance.new("Folder")
	folder.Name = "DropFX"
	folder.Parent = workspace
	fx = folder
	local l = Instance.new("Part")
	l.Name = "LocalLure"
	l.Shape = Enum.PartType.Ball
	l.Size = Vector3.one * 1.4
	l.Color = Color3.fromRGB(255, 70, 60)
	l.Material = Enum.Material.Neon
	l.Anchored = true
	l.CanCollide = false
	l.CanQuery = false
	l.Parent = folder
	lure = l
	local lureAttachment = Instance.new("Attachment")
	lureAttachment.Name = "LineEnd"
	lureAttachment.Parent = l
	-- the main line runs from the surface (where your rod is) down to the lure
	local surface = Instance.new("Part")
	surface.Name = "LineTop"
	surface.Anchored = true
	surface.CanCollide = false
	surface.CanQuery = false
	surface.Transparency = 1
	surface.Size = Vector3.one * 0.2
	surface.Position = lanePos(st.lane, Config.WATER_LEVEL + 2)
	surface.Parent = folder
	local topAttachment = Instance.new("Attachment")
	topAttachment.Parent = surface
	line(topAttachment, lureAttachment, folder, 0.08)
	local serverLure = workspace:FindFirstChild(player.Name .. "_Bobber")
	if serverLure and serverLure:IsA("BasePart") then
		serverLure.LocalTransparencyModifier = 1
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "DropTint"
	cc.Parent = Lighting
	tint = cc
	buildBands(math.max(info.depth, 1))
	heartsText.Text = string.rep("❤", st.hearts)
	frame.Visible = true
	camera.CameraType = Enum.CameraType.Scriptable
	setPhase(string.format("⬇ DROPPING TO %dm…", math.floor(info.depth)), Color3.fromRGB(150, 220, 255))
	UI.playSound("Cast")

	renderConn = RunService.RenderStepped:Connect(function()
		local s = Drop.state
		if s ~= st then
			return
		end
		local t = os.clock()
		local y
		if t < st.start + st.descend then
			local p = (t - st.start) / st.descend
			y = -st.depth * p * p
			st.phase = "descend"
		elseif t < st.climbStart then
			y = -st.depth
			if st.phase ~= "bite" then
				st.phase = "bite"
				st.biteStart = t
				-- the actual fish swims in and takes the hook
				local fish = FishData.byId[st.fishId or ""]
				if fish and fx then
					local m = Assets.fish(fish.id, 4, CFrame.new(lanePos(st.lane, Config.WATER_LEVEL + y) + Vector3.new(14, -4, 8)), st.mutation)
					m.Name = "HookedFish"
					m:SetAttribute("FishId", fish.id)
					m.Parent = fx
					st.fishModel = m
					-- it swims in from the side and stays facing that way on the hook
					st.fishHeading = Vector3.new(-14, 0, -8).Unit
					st.fishMouth = FishPose.mouthOffset(m)
					-- the leader: lure → the fish's mouth
					local mouth = m.PrimaryPart and m.PrimaryPart:FindFirstChild("Mouth")
					if mouth and mouth:IsA("Attachment") then
						line(lureAttachment, mouth, fx, 0.05)
					end
					local rarity = Config.Rarities[fish.tier]
					local mut = Formulas.mutation(st.mutation)
					setPhase(string.format("❗ %s%s %s BIT!", if mut then (mut.id:upper() .. " ") else "", rarity.name:upper(), fish.name), if mut then mut.color else rarity.color)
					if rarity.rainbow or (mut and mut.rainbow) then
						UI.rainbow(phaseText)
					end
				else
					setPhase("❗ BITE! Get ready to dodge…", Color3.fromRGB(255, 230, 90))
				end
				UI.playSound("Bite")
			end
		else
			local p = math.clamp((t - st.climbStart) / st.climb, 0, 1)
			y = -st.depth * (1 - p)
			if st.phase ~= "climb" then
				st.phase = "climb"
				spawnHazards(st.hazards)
				leftButton.Visible = true
				rightButton.Visible = true
				UI.unrainbow(phaseText)
				setPhase(if #st.hazards > 0 then "⬆ REEL UP! Dodge with ◀ ▶" else "⬆ REEL UP!", Color3.fromRGB(120, 255, 160))
			end
			-- hazards emerge from the dark only when they're within this layer's visibility
			local elapsed = t - st.climbStart
			local lureY = Config.WATER_LEVEL + y
			if fx then
				for i, h in st.hazards do
					local hy = Config.WATER_LEVEL - h.depth
					local visible = not st.resolved[i] and hy - lureY <= DropLogic.visibility(h.depth, st.light) and hy - lureY > -12
					for _, m in fx:GetChildren() do
						if m:IsA("Model") and (m.Name == "Hazard" .. i or string.sub(m.Name, 1, #("Hazard" .. i .. "_")) == "Hazard" .. i .. "_") then
							for _, part in m:GetDescendants() do
								if part:IsA("BasePart") then
									part.LocalTransparencyModifier = if visible then 0 else 1
								end
							end
						end
					end
				end
			end
			-- resolve hazards we just passed
			for i, h in st.hazards do
				if not st.resolved[i] and h.t <= elapsed then
					st.resolved[i] = true
					if not st.done and DropLogic.blocks(h, st.lane) then
						st.hearts -= 1
						if st.fishModel then
							local flash = Instance.new("Highlight")
							flash.Name = "HitFlash"
							flash.FillColor = Color3.fromRGB(255, 60, 60)
							flash.FillTransparency = 0.3
							flash.Parent = st.fishModel
							task.delay(0.25, function()
								flash:Destroy()
							end)
						end
						heartsText.Text = string.rep("❤", math.max(0, st.hearts)) .. string.rep("🖤", Config.DROP_HEARTS - math.max(0, st.hearts))
						UI.vignette.BackgroundTransparency = 0.5
						TweenService:Create(UI.vignette, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
						if st.hearts <= 0 then
							finish(false)
						end
					end
				end
			end
			if elapsed >= st.climb and not st.done then
				finish(true)
			end
		end
		-- lure, camera, depth meter, layer tint
		local pos = lanePos(st.lane, Config.WATER_LEVEL + y)
		if lure then
			lure.Position = lure.Position:Lerp(pos, 0.35)
		end
		local depthNow = -y
		local zone = Config.Zones[Formulas.zoneIndex(depthNow)]
		depthText.Text = string.format("%dm\n%s", math.floor(depthNow), zone.name)
		depthText.TextColor3 = zone.color
		marker.Position = UDim2.fromScale(0.5, math.clamp(depthNow / math.max(st.depth, 1), 0, 1))
		if tint then
			local k = math.clamp(depthNow / 600, 0, 1)
			tint.TintColor = Color3.new(1, 1, 1):Lerp(zone.tint, 0.4 + 0.5 * k)
			tint.Brightness = -0.25 * k
		end
		local lp = lure and lure.Position or pos
		-- the hooked fish: swims in during the bite, then thrashes on the line below the lure
		if st.fishModel and st.fishModel.Parent then
			-- the hook hangs on a short leader under the lure; the fish's MOUTH is on the hook
			local hookPos = lp + Vector3.new(0, -Drop.LEADER, 0)
			local heading = st.fishHeading or Vector3.new(1, 0, 0)
			local mouth = st.fishMouth or Vector3.new(0, 0, -2)
			if st.phase == "bite" then
				-- swims in mouth-first (nearly level), bites, and starts hanging from the hook
				local p = math.clamp((t - st.biteStart) / 0.9, 0, 1)
				local e = p * p * (3 - 2 * p)
				local start = hookPos - heading * 14 + Vector3.new(0, -4, 0)
				local mouthAt = start:Lerp(hookPos, e)
				local pitch = math.rad(8) + (FishPose.HANG_PITCH - math.rad(8)) * e
				st.fishModel:PivotTo(FishPose.hooked(mouthAt, heading, mouth, t, if p >= 1 then 1 else 0.3, pitch))
			else
				st.fishModel:PivotTo(FishPose.hooked(hookPos, heading, mouth, t, 1))
			end
		end
		if st.phase == "climb" then
			-- below the lure looking up: hazards come at you
			camera.CFrame = CFrame.lookAt(lp + Vector3.new(0, -26, 22), lp + Vector3.new(0, 14, 0))
		else
			camera.CFrame = CFrame.lookAt(lp + Vector3.new(0, 20, 20), lp)
		end
		-- auto-fishing dodges by itself (the server still rolls the auto catch chance)
		if Drop.auto and st.phase == "climb" then
			local elapsed = t - st.climbStart
			for i, h in st.hazards do
				if not st.resolved[i] and h.t - elapsed < 0.4 and DropLogic.blocks(h, st.lane) then
					for lane = 1, Config.DROP_LANES do
						if not DropLogic.blocks(h, lane) then
							st.lane = lane
							break
						end
					end
				end
			end
		end
	end)
end

Remotes.DropStart.OnClientEvent:Connect(onDropStart)

-- keyboard / screen-half input during the climb
UserInputService.InputBegan:Connect(function(input, processed)
	local st = Drop.state
	if not st or st.phase ~= "climb" then
		return
	end
	if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then
		Drop.move(-1)
	elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then
		Drop.move(1)
	elseif (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) and not processed then
		local x = input.Position.X
		Drop.move(if x < camera.ViewportSize.X / 2 then -1 else 1)
	end
end)

return Drop
