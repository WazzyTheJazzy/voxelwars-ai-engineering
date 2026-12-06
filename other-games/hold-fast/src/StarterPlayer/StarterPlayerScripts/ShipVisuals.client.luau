--!strict
-- ShipVisuals: client-only visuals for ships, buoys, the lighthouse and the finish line.
-- - Sails show only SailFurled / SailHalf / SailFull for SailNotch 0 / 1 / 2; the anchor shows
--   AnchorDropped + AnchorRope while AnchorDown, AnchorRaised otherwise (VoxelParts setters).
-- - D6: the place stores no ParticleEmitter. Wake (under HullRoot.WakeAttachment, Rate follows Speed)
--   and Burst (under each finish Flag.BurstAttachment) are created here in code.
-- - Buoys bob, and each Lamp shows the local player's CourseGate progress through lampColor, set
--   the moment a buoy streams in and again on every CourseGate change.
-- - The lighthouse turns its BeamAttachment (the SpotLight BeamLight rides it; the lamp stays).
-- - M2 (cycle 9): Bubbles while a ship is Sinking and a fade over the settle's last seconds, the
--   practice ship's PracticeGui (name and plank pips) and its confetti when it sinks, the muzzle
--   puff, splash and hull chips from the cannonballs' attributes (no remote), and the SparringBuoy
--   lamp. Soft and cartoon: no fire, flash, smoke column or blast look anywhere.
-- - M3 (cycle 10): a CourseComplete restored at join never bursts the finish flags; a live finish
--   is unchanged. Signals are deferred, so the restore is told by its DataState edge (see
--   onCourseComplete), not by the DataState its handler reads.
-- Streaming-safe: tag signals, WaitForChild before first use, and a FindFirstChild lookup for the
-- finish flags at the moment they burst (they are Atomic and far from the harbor).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))
local VoxelParts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VoxelParts"))

local SHIP_TAG = "Ship"
local BUOY_TAG = "Buoy"
local RIGHT_BUOY_NAME = "BuoyRight"
local SAIL_PARTS = { "SailFurled", "SailHalf", "SailFull" } -- index = SailNotch + 1
local ANCHOR_DOWN_PARTS = { "AnchorDropped", "AnchorRope" } -- shown while AnchorDown
local ANCHOR_UP_PARTS = { "AnchorRaised" } -- shown while the anchor is up
local SHOWN_TRANSPARENCY = 0
local HIDDEN_TRANSPARENCY = 1
local WAKE_NAME = "Wake"
local BURST_NAME = "Burst"
local WAKE_COLOR = Color3.fromHex("F5F5F5")
local LAMP_NEXT_COLOR = Color3.fromHex("FFB43B")
local LAMP_PASSED_COLOR = Color3.fromHex("38D16A")
local LAMP_OTHER_COLOR = Color3.fromHex("F5F5F5")
local BURST_COLOR = Color3.fromHex("E0A526")
local BURST_SPREAD_DEG = 180 -- fans out in every direction
local FULL_TURN_RAD = 2 * math.pi
local HALF_TURN_RAD = math.pi
local BEAM_PATH = { "Map", "HarborCove", "Lighthouse", "LighthouseLamp", "BeamAttachment" }
local FINISH_GATE_PATH = { "Map", "BuoyCourse", "FinishGate" }
local FINISH_FLAG_NAMES = { "FlagLeft", "FlagRight" }
local FLAG_BURST_PATH = { "Flag", "BurstAttachment" }
-- [M2] The fight's art constants and names.
local BUBBLES_NAME = "Bubbles"
local CONFETTI_NAME = "Confetti"
local PRACTICE_GUI_NAME = "PracticeGui"
local PRACTICE_LABEL_TEXT = "Practice Ship"
local BUBBLES_COLOR = Color3.fromHex("F5F5F5")
local CONFETTI_COLOR = Color3.fromHex("E0A526")
local PUFF_COLOR = Color3.fromHex("C8CCD0")
local SPLASH_COLOR = Color3.fromHex("F5F5F5")
local CHIPS_COLOR = Color3.fromHex("A8743F")
local PRACTICE_TEXT_COLOR = Color3.fromHex("F5F5F5")
local PRACTICE_BACK_COLOR = Color3.fromHex("3A3F45")
local PRACTICE_BACK_TRANSPARENCY = 0.35
local PIP_LIT_COLOR = Color3.fromHex("A8743F")
local PIP_LOST_COLOR = Color3.fromHex("5A3A22")
-- PracticeGui (UI Brief): pixel-sized, so it reads at the 70-stud duel; the label over the pips.
local PRACTICE_GUI_SIZE = UDim2.fromOffset(160, 44)
local PRACTICE_GUI_OFFSET = Vector3.new(0, 6, 0)
local PRACTICE_GUI_MAX_DISTANCE = 400
local PRACTICE_LABEL_HEIGHT = 0.55
local PRACTICE_PIPS_HEIGHT = 0.45
local PRACTICE_MIN_TEXT = 14
local PIP_FILL = 0.8 -- a pip's share of its slot (the rest is the gap)
-- [cycle 13, #30] the game's pip corner (HelmPanel and CannonPanel pips)
local PIP_CORNER = UDim.new(0, 4)
local SPARRING_ATTRIBUTE = "Sparring"
local SPARRING_LAMP_STEPS = { 1, 2 } -- FightSteps whose cue is the practice buoy
local IMPACT_WATER = "Water"
local IMPACT_HULL = "Hull"
local FX_NAMES = { Puff = "FxPuff", Splash = "FxSplash", Chips = "FxChips" }

type ShipBinding = { connections: { RBXScriptConnection } }
type BuoyState = { base: CFrame, phase: number, lamp: BasePart }
-- [M2] A ship settling after Sinking turned true: its parts fade over the last Ui.SinkFadeSeconds.
type SinkFade = { since: number, parts: { BasePart }, shown: number }

local localPlayer = Players.LocalPlayer

local _ships: { [Model]: ShipBinding } = {}
local _buoysPending: { [Model]: boolean } = {}
local _buoys: { [Model]: BuoyState } = {}
local _beam: Attachment? = nil
local _beamBase = CFrame.identity
local _beamAngle = 0
local _sinkFades: { [Model]: SinkFade } = {} -- [M2]
local _fx: { [string]: ParticleEmitter } = {} -- [M2] the pooled effect emitters, by effect name
local _dataStateEvents = 0 -- [M3] DataState changes seen (the restore test in onCourseComplete)

local function numberAttribute(instance: Instance, name: string): number
	local value = instance:GetAttribute(name)
	if typeof(value) == "number" and value == value then
		return value
	end
	return 0
end

-- FindFirstChild down a list of names; nil as soon as one is missing (not streamed in).
local function findPath(root: Instance, names: { string }): Instance?
	local current: Instance? = root
	for _, name in names do
		if current == nil then
			return nil
		end
		current = current:FindFirstChild(name)
	end
	return current
end

local function waitChildren(parent: Instance, names: { string }): { Instance }
	local children: { Instance } = {}
	for index, name in names do
		children[index] = parent:WaitForChild(name)
	end
	return children
end

local function setAll(parts: { Instance }, transparency: number)
	for _, part in parts do
		VoxelParts.setTransparency(part, transparency)
	end
end

-- Ships ------------------------------------------------------------------------------------------

local function wakeEmitter(attachment: Instance): ParticleEmitter
	local existing = attachment:FindFirstChild(WAKE_NAME)
	if existing and existing:IsA("ParticleEmitter") then
		return existing
	end
	local wake = Instance.new("ParticleEmitter")
	wake.Name = WAKE_NAME
	wake.Color = ColorSequence.new(WAKE_COLOR)
	wake.Lifetime = NumberRange.new(Balance.Ui.WakeLifetimeSeconds)
	wake.Rate = 0
	wake.Parent = attachment
	return wake
end

-- [M2] Bubbles under HullRoot.BubblesAttachment: Enabled follows the ship's Sinking.
local function bubblesEmitter(attachment: Instance): ParticleEmitter
	local existing = attachment:FindFirstChild(BUBBLES_NAME)
	if existing and existing:IsA("ParticleEmitter") then
		return existing
	end
	local bubbles = Instance.new("ParticleEmitter")
	bubbles.Name = BUBBLES_NAME
	bubbles.Color = ColorSequence.new(BUBBLES_COLOR)
	bubbles.Rate = Balance.Ui.SinkBubbleRate
	bubbles.Enabled = false
	bubbles.Parent = attachment
	return bubbles
end

-- [M2] The practice ship's name and plank pips over its MastFlag: one pip per
-- ceil(MaxHealth / Cannon.Damage), ceil(HullHealth / Cannon.Damage) of them lit. Client-built, so
-- it goes with the ship.
local function buildPracticeGui(mastFlag: BasePart): (Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = PRACTICE_GUI_NAME
	gui.Size = PRACTICE_GUI_SIZE
	gui.StudsOffset = PRACTICE_GUI_OFFSET
	gui.MaxDistance = PRACTICE_GUI_MAX_DISTANCE
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Adornee = mastFlag
	local label = Instance.new("TextLabel")
	label.Name = "PracticeLabel"
	label.Size = UDim2.fromScale(1, PRACTICE_LABEL_HEIGHT)
	label.BackgroundColor3 = PRACTICE_BACK_COLOR
	label.BackgroundTransparency = PRACTICE_BACK_TRANSPARENCY
	label.TextColor3 = PRACTICE_TEXT_COLOR
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = PRACTICE_LABEL_TEXT
	local sizeLimit = Instance.new("UITextSizeConstraint")
	sizeLimit.Name = "TextSizeLimit"
	sizeLimit.MinTextSize = PRACTICE_MIN_TEXT
	sizeLimit.Parent = label
	label.Parent = gui
	local pips = Instance.new("Frame")
	pips.Name = "PlankPips"
	pips.Position = UDim2.fromScale(0, PRACTICE_LABEL_HEIGHT)
	pips.Size = UDim2.fromScale(1, PRACTICE_PIPS_HEIGHT)
	pips.BackgroundTransparency = 1
	local layout = Instance.new("UIListLayout")
	layout.Name = "PipLayout"
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = pips
	pips.Parent = gui
	gui.Parent = mastFlag
	return pips, label
end

local function refreshPips(ship: Model, pips: Frame)
	local damage = math.max(Balance.Cannon.Damage, 1)
	local count = math.max(math.ceil(numberAttribute(ship, "MaxHealth") / damage), 0)
	local lit = math.clamp(math.ceil(numberAttribute(ship, "HullHealth") / damage), 0, count)
	for index = 1, math.max(count, #pips:GetChildren()) do
		local name = "Pip" .. index
		local pip = pips:FindFirstChild(name)
		if index > count then
			if pip then
				pip:Destroy()
			end
		else
			if pip == nil then
				local newPip = Instance.new("Frame")
				newPip.Name = name
				newPip.LayoutOrder = index
				newPip.BorderSizePixel = 0
				local corner = Instance.new("UICorner")
				corner.Name = "PipCorner"
				corner.CornerRadius = PIP_CORNER
				corner.Parent = newPip
				newPip.Parent = pips
				pip = newPip
			end
			if pip and pip:IsA("Frame") then
				pip.Size = UDim2.fromScale(PIP_FILL / count, PIP_FILL)
				pip.BackgroundColor3 = if index <= lit then PIP_LIT_COLOR else PIP_LOST_COLOR
			end
		end
	end
end

-- [M2] The practice ship's confetti, once, when its Sinking turns true.
local function burstConfetti(mastFlag: BasePart)
	local confetti = mastFlag:FindFirstChild(CONFETTI_NAME)
	if confetti == nil or not confetti:IsA("ParticleEmitter") then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = CONFETTI_NAME
		emitter.Enabled = false
		emitter.Color = ColorSequence.new(CONFETTI_COLOR)
		emitter.Lifetime = NumberRange.new(Balance.Ui.EffectSeconds)
		emitter.Speed = NumberRange.new(Balance.Ui.EffectSpeed)
		emitter.SpreadAngle = Vector2.new(BURST_SPREAD_DEG, BURST_SPREAD_DEG)
		emitter.Parent = mastFlag
		confetti = emitter
	end
	if confetti and confetti:IsA("ParticleEmitter") then
		confetti:Emit(Balance.Ui.ConfettiCount)
	end
end

-- [M2] Sinking turned true: record the parts to fade (LocalTransparencyModifier, client-only).
local function beginSinkFade(ship: Model)
	local parts: { BasePart } = {}
	for _, descendant in ship:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end
	_sinkFades[ship] = { since = os.clock(), parts = parts, shown = 0 }
end

local function watchShip(ship: Model, binding: ShipBinding)
	local sails = waitChildren(ship, SAIL_PARTS)
	local anchorDown = waitChildren(ship, ANCHOR_DOWN_PARTS)
	local anchorUp = waitChildren(ship, ANCHOR_UP_PARTS)
	local hullRoot = ship:WaitForChild("HullRoot")
	local wakeAttachment = hullRoot:WaitForChild("WakeAttachment")
	local bubblesAttachment = hullRoot:WaitForChild("BubblesAttachment")
	local mastFlag = ship:WaitForChild("MastFlag")
	if _ships[ship] ~= binding then
		return -- streamed out or untagged while waiting
	end
	local wake = wakeEmitter(wakeAttachment)
	local bubbles = bubblesEmitter(bubblesAttachment)
	local isPractice = ship:GetAttribute("OwnerUserId") == 0
	local pips: Frame? = nil
	if isPractice and mastFlag:IsA("BasePart") then
		pips = buildPracticeGui(mastFlag)
	end

	local function refreshSails()
		local notch = math.clamp(math.floor(numberAttribute(ship, "SailNotch")), 0, #sails - 1)
		for index, sail in sails do
			VoxelParts.setTransparency(
				sail,
				if index == notch + 1 then SHOWN_TRANSPARENCY else HIDDEN_TRANSPARENCY
			)
		end
	end

	local function refreshAnchor()
		local down = ship:GetAttribute("AnchorDown") ~= false -- the template's spawn state is down
		setAll(anchorDown, if down then SHOWN_TRANSPARENCY else HIDDEN_TRANSPARENCY)
		setAll(anchorUp, if down then HIDDEN_TRANSPARENCY else SHOWN_TRANSPARENCY)
	end

	local function refreshWake()
		wake.Rate = math.max(numberAttribute(ship, "Speed"), 0) * Balance.Ui.WakePerStud
	end

	-- [M2] Bubbles and the fade follow Sinking; the practice ship's confetti bursts once.
	local function refreshSinking()
		local sinking = ship:GetAttribute("Sinking") == true
		bubbles.Enabled = sinking
		if sinking and _sinkFades[ship] == nil then
			beginSinkFade(ship)
			if isPractice and mastFlag:IsA("BasePart") then
				burstConfetti(mastFlag)
			end
		end
	end

	local function refreshPractice()
		if pips then
			refreshPips(ship, pips)
		end
	end

	local connections = binding.connections
	table.insert(connections, ship:GetAttributeChangedSignal("SailNotch"):Connect(refreshSails))
	table.insert(connections, ship:GetAttributeChangedSignal("AnchorDown"):Connect(refreshAnchor))
	table.insert(connections, ship:GetAttributeChangedSignal("Speed"):Connect(refreshWake))
	table.insert(connections, ship:GetAttributeChangedSignal("Sinking"):Connect(refreshSinking))
	table.insert(connections, ship:GetAttributeChangedSignal("HullHealth"):Connect(refreshPractice))
	table.insert(connections, ship:GetAttributeChangedSignal("MaxHealth"):Connect(refreshPractice))
	refreshSails()
	refreshAnchor()
	refreshWake()
	refreshPractice()
	if ship:GetAttribute("Sinking") == true then
		-- Streamed in mid-settle: bubbles and the fade, but no late confetti.
		bubbles.Enabled = true
		beginSinkFade(ship)
	end
end

local function bindShip(instance: Instance)
	if instance:IsA("Model") and _ships[instance] == nil then
		local binding: ShipBinding = { connections = {} }
		_ships[instance] = binding
		task.spawn(watchShip, instance, binding)
	end
end

local function unbindShip(instance: Instance)
	if instance:IsA("Model") then
		local binding = _ships[instance]
		if binding then
			for _, connection in binding.connections do
				connection:Disconnect()
			end
			_ships[instance] = nil
		end
		_sinkFades[instance] = nil
	end
end

-- Buoys ------------------------------------------------------------------------------------------

-- The one lamp colour rule: the next gate amber, passed gates green, every other gate white. [M2]
-- The SparringBuoy is amber while your FightStep is 1 or 2 (sail there, anchor there), else white.
local function lampColor(buoy: Model): Color3
	if buoy:GetAttribute(SPARRING_ATTRIBUTE) == true then
		local fightStep = numberAttribute(localPlayer, "FightStep")
		return if table.find(SPARRING_LAMP_STEPS, fightStep)
			then LAMP_NEXT_COLOR
			else LAMP_OTHER_COLOR
	end
	local gateIndex = buoy:GetAttribute("GateIndex")
	if typeof(gateIndex) ~= "number" then
		return LAMP_OTHER_COLOR
	end
	local passed = numberAttribute(localPlayer, "CourseGate")
	if gateIndex <= passed then
		return LAMP_PASSED_COLOR
	elseif gateIndex == passed + 1 then
		return LAMP_NEXT_COLOR
	end
	return LAMP_OTHER_COLOR
end

-- Spread the bob phases over the course so the buoys never move in step.
local function bobPhase(buoy: Model): number
	local gateCount = math.max(#Content.CourseGates, 1)
	local side = if buoy.Name == RIGHT_BUOY_NAME then HALF_TURN_RAD else 0
	return FULL_TURN_RAD * numberAttribute(buoy, "GateIndex") / gateCount + side
end

local function watchBuoy(buoy: Model)
	buoy:WaitForChild("Float")
	local lamp = buoy:WaitForChild("Lamp")
	if not _buoysPending[buoy] then
		return -- streamed out while waiting
	end
	_buoysPending[buoy] = nil
	if lamp:IsA("BasePart") then
		VoxelParts.setColor(lamp, lampColor(buoy))
		-- Buoys are anchored, so the pivot is the resting pose to bob around.
		_buoys[buoy] = { base = buoy:GetPivot(), phase = bobPhase(buoy), lamp = lamp }
	else
		warn("ShipVisuals: " .. lamp:GetFullName() .. " is not a BasePart")
	end
end

local function bindBuoy(instance: Instance)
	if instance:IsA("Model") and _buoys[instance] == nil and _buoysPending[instance] == nil then
		_buoysPending[instance] = true
		task.spawn(watchBuoy, instance)
	end
end

local function unbindBuoy(instance: Instance)
	if instance:IsA("Model") then
		_buoys[instance] = nil
		_buoysPending[instance] = nil
	end
end

local function recolorBuoys()
	for buoy, state in _buoys do
		VoxelParts.setColor(state.lamp, lampColor(buoy))
	end
end

-- Lighthouse and finish --------------------------------------------------------------------------

local function watchLighthouse()
	local beam: Instance = workspace
	for _, name in BEAM_PATH do
		beam = beam:WaitForChild(name)
	end
	if beam:IsA("Attachment") then
		_beamBase = beam.CFrame
		_beam = beam
	else
		warn("ShipVisuals: " .. beam:GetFullName() .. " is not an Attachment")
	end
end

local function burstEmitter(attachment: Attachment): ParticleEmitter
	local existing = attachment:FindFirstChild(BURST_NAME)
	if existing and existing:IsA("ParticleEmitter") then
		return existing
	end
	local burst = Instance.new("ParticleEmitter")
	burst.Name = BURST_NAME
	burst.Enabled = false
	burst.Color = ColorSequence.new(BURST_COLOR)
	burst.Lifetime = NumberRange.new(Balance.Ui.FinishBurstSeconds)
	burst.Speed = NumberRange.new(Balance.Ui.FinishBurstSpeed)
	burst.SpreadAngle = Vector2.new(BURST_SPREAD_DEG, BURST_SPREAD_DEG)
	burst.Parent = attachment
	return burst
end

local function playFinishBurst()
	local finishGate = findPath(workspace, FINISH_GATE_PATH)
	if finishGate == nil then
		return
	end
	for _, flagName in FINISH_FLAG_NAMES do
		local flag = finishGate:FindFirstChild(flagName)
		local attachment = if flag then findPath(flag, FLAG_BURST_PATH) else nil
		if attachment and attachment:IsA("Attachment") then
			burstEmitter(attachment):Emit(Balance.Ui.FinishBurstCount)
		end -- a flag that has not streamed in is skipped quietly
	end
end

-- [M3] A CourseComplete restored at join never bursts the flags. It lands before the DataState
-- edge, but signals are deferred: when both arrive in one batch, this handler already reads "Ready".
-- So the check runs deferred, after the batch: a DataState change handled since, or data that is
-- not loaded yet ("Ready" or "Unsaved"), means a restore. A live finish comes with neither.
local function onCourseComplete()
	if localPlayer:GetAttribute("CourseComplete") ~= true then
		return
	end
	local stamp = _dataStateEvents
	task.defer(function()
		local dataState = localPlayer:GetAttribute("DataState")
		if _dataStateEvents == stamp and (dataState == "Ready" or dataState == "Unsaved") then
			playFinishBurst()
		end
	end)
end

-- Effects [M2] -----------------------------------------------------------------------------------

-- One pooled Attachment per effect under the local Terrain, each holding its emitter (Enabled
-- false; it only ever Emits). Built on first use.
local function effectEmitter(effect: string): ParticleEmitter?
	local existing = _fx[effect]
	if existing and existing.Parent ~= nil then
		return existing
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	local attachmentName = FX_NAMES[effect]
	if terrain == nil or attachmentName == nil then
		return nil
	end
	local attachment = terrain:FindFirstChild(attachmentName)
	if attachment == nil or not attachment:IsA("Attachment") then
		local newAttachment = Instance.new("Attachment")
		newAttachment.Name = attachmentName
		newAttachment.Parent = terrain
		attachment = newAttachment
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = effect
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(
		if effect == "Puff"
			then PUFF_COLOR
			elseif effect == "Splash" then SPLASH_COLOR
			else CHIPS_COLOR
	)
	emitter.Lifetime = NumberRange.new(Balance.Ui.EffectSeconds)
	emitter.Speed = NumberRange.new(Balance.Ui.EffectSpeed)
	emitter.Parent = attachment
	_fx[effect] = emitter
	return emitter
end

local function playEffect(effect: string, position: Vector3)
	local emitter = effectEmitter(effect)
	local attachment = if emitter then emitter.Parent else nil
	if emitter == nil or attachment == nil or not attachment:IsA("Attachment") then
		return
	end
	attachment.WorldPosition = position
	local ui = Balance.Ui
	local count = if effect == "Puff"
		then ui.PuffCount
		elseif effect == "Splash" then ui.SplashCount
		else ui.ChipCount
	emitter:Emit(count)
end

-- A ball puffs at its first position; its Impact attribute (set by the server with the ball moved
-- to the impact point) emits a splash on water, chips on a hull, a puff anywhere else.
local function watchBall(ball: Instance)
	if not ball:IsA("BasePart") then
		return
	end
	playEffect("Puff", ball.Position)
	local connection: RBXScriptConnection? = nil
	connection = ball:GetAttributeChangedSignal("Impact"):Connect(function()
		local impact = ball:GetAttribute("Impact")
		if impact == IMPACT_WATER then
			playEffect("Splash", ball.Position)
		elseif impact == IMPACT_HULL then
			playEffect("Chips", ball.Position)
		else
			playEffect("Puff", ball.Position)
		end
		if connection then
			connection:Disconnect()
		end
	end)
end

local function watchProjectiles()
	local projectiles = workspace:WaitForChild("Projectiles")
	projectiles.ChildAdded:Connect(watchBall)
end

-- The settle fade: every part's LocalTransparencyModifier eases 0 -> 1 over the last
-- Ui.SinkFadeSeconds of Sink.Seconds after Sinking turned true, written only on change.
local function stepSinkFades(now: number)
	local seconds, fadeSeconds = Balance.Sink.Seconds, Balance.Ui.SinkFadeSeconds
	for ship, fade in _sinkFades do
		if ship.Parent == nil then
			_sinkFades[ship] = nil
		else
			local alpha = if fadeSeconds > 0
				then math.clamp((now - fade.since - (seconds - fadeSeconds)) / fadeSeconds, 0, 1)
				else 1
			if alpha ~= fade.shown then
				fade.shown = alpha
				for _, part in fade.parts do
					part.LocalTransparencyModifier = alpha
				end
			end
		end
	end
end

local function onRenderStepped(dt: number)
	local ui = Balance.Ui
	local now = os.clock()
	for buoy, state in _buoys do
		local wave = math.sin(FULL_TURN_RAD * now / ui.BuoyBobPeriodSeconds + state.phase)
		buoy:PivotTo(state.base * CFrame.new(0, ui.BuoyBobStuds * wave, 0))
	end
	local beam = _beam
	if beam then
		_beamAngle = (_beamAngle + math.rad(ui.LighthouseSpinDegPerSec) * dt) % FULL_TURN_RAD
		beam.CFrame = _beamBase * CFrame.Angles(0, _beamAngle, 0)
	end
	stepSinkFades(now)
end

-- Wiring -----------------------------------------------------------------------------------------

CollectionService:GetInstanceAddedSignal(SHIP_TAG):Connect(bindShip)
CollectionService:GetInstanceRemovedSignal(SHIP_TAG):Connect(unbindShip)
CollectionService:GetInstanceAddedSignal(BUOY_TAG):Connect(bindBuoy)
CollectionService:GetInstanceRemovedSignal(BUOY_TAG):Connect(unbindBuoy)
localPlayer:GetAttributeChangedSignal("CourseGate"):Connect(recolorBuoys)
localPlayer:GetAttributeChangedSignal("FightStep"):Connect(recolorBuoys) -- [M2] the SparringBuoy
localPlayer:GetAttributeChangedSignal("CourseComplete"):Connect(onCourseComplete)
localPlayer:GetAttributeChangedSignal("DataState"):Connect(function()
	_dataStateEvents += 1 -- [M3] the restore test in onCourseComplete
end)
RunService.RenderStepped:Connect(onRenderStepped)
task.spawn(watchProjectiles) -- [M2] Workspace.Projectiles is made by the server at boot

for _, ship in CollectionService:GetTagged(SHIP_TAG) do
	bindShip(ship)
end
for _, buoy in CollectionService:GetTagged(BUOY_TAG) do
	bindBuoy(buoy)
end
task.spawn(watchLighthouse)
