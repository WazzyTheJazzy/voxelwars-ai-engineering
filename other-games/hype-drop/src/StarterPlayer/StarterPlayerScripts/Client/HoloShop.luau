--!strict
-- HoloShop: the next gear's hologram and its tag (architecture.md A:560-570; revision 3 A1 #11;
-- revision 3.1 RB16, F3 and F4 in reports/09; luau-scripter run 4).
-- - Target: ClientState's goal (GoalChanged). A Gear goal (a piece not on stage yet) shows its
--   hologram once Cheers reach Ui.HologramShowFraction of the price: a client-local clone of
--   Assets.GearPreview.<id> on the booth's Anchor_<id>, in Booth<i>.ClientFx as Hologram_<id>. Every
--   SurfaceAppearance is stripped, every MeshPart's TextureID cleared, every part
--   Fx.HologramMaterial (ForceField) in Ultraviolet at Fx.HologramTransparency (a write that fails
--   falls back to Neon at Fx.HologramFallbackTransparency), every SurfaceGui Enabled false (F4), and
--   its lights, emitters, beams and sounds are removed. It fades in over Motion.Settle, floats
--   Fx.HoloFloatStuds on Motion.Float (not under Reduced Motion), shimmers once (Fx.HologramShimmer
--   and Sfx.HologramShimmer) and stays until that gear lands (its SpawnBeat's heard time +
--   Stage.GearDropSeconds), so the real piece drops into it. A Level goal (a piece already on stage)
--   puts the tag on the real piece, which shimmers once: no second model over a real one.
-- - Tag (RB16): DropGui.Hud.HoloTagButton is this module's alone (position, text, Visible,
--   Activated). On a goal change, a camera-mode change or a viewport resize it projects the
--   hologram's bounding-box centre with Camera:WorldToScreenPoint (the viewport point less the GUI
--   inset: the space GUI positions use) into the DropGui safe area, clamps its centre to Scale
--   Ui.TagBandMinX..TagBandMaxX and Ui.TagBandMinY..TagBandMaxY, moves it up until it is
--   Ui.TagRingGapPx clear of the BeatRing (never above TagBandMinY), takes the band's centre for a
--   point behind the camera, and hides whenever the camera is not on the booth CameraPoint.
--   Text: Copy.HoloTagReady (name, TAP TO ADD, price; gold text and stroke) when affordable, else
--   Copy.HoloTagProgress (name, Cheers / price). A tap calls ClientState.buyGear (the only
--   sender of Gear_Buy); a refusal plays Sfx.CantAfford and wiggles Ui.TagNudgeDegrees for two
--   Motion.Beat (no wiggle under Reduced Motion).
-- - The Taste: when your first drop ends, every GearPreview piece not on stage appears at your
--   anchors in the hologram look for Fx.TasteBeats beats (fading in over Motion.Settle and out over
--   Motion.Leave, floating unless Reduced Motion), then is destroyed.
-- Everything here is client-local and never collidable; nothing fires a remote but buyGear.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Goal = ClientState.Goal
type DropEvent = ClientState.DropEvent

type Holo = {
	gearId: string,
	booth: number,
	model: Model?, -- the clone; nil when the tag sits on the real piece (a Level goal)
	centre: Vector3, -- the bounding-box centre at rest: the tag's world point
	parts: { BasePart },
	rest: { CFrame }, -- each part's CFrame at rest (the float moves from here)
	floatPhase: number,
	fadeIn: number, -- os.clock its fade-in started
	fadeOut: number?, -- os.clock its fade-out started
	removeAt: number?, -- os.clock it is destroyed
	waitSince: number?, -- retiring: os.clock it began waiting for its gear to land
}

local Fx = Balance.Fx
local Ui = Balance.Ui
local Motion = Balance.Motion
local Stage = Balance.Stage
local Attr = Content.Attributes
local GoalKinds = ClientState.GoalKinds
local Modes = ClientState.CameraModes
local Phases = ClientState.Phases
local Refusals = ClientState.Refusals

local CLIENT_FX = "ClientFx"
local ANCHOR_ROOT = "AnchorRoot"
local ANCHOR_PREFIX = "Anchor_"
local GEAR_FOLDER = "Gear"
local HOLOGRAM_PREFIX = "Hologram_"
local TASTE_PREFIX = "Taste_"
local TAG_NAME = "HoloTagButton"
local STROKE_NAME = "Stroke"
local RING_NAME = "BeatRing"
local SHIMMER_NAME = "HologramShimmer"
local BURST_ATTRIBUTE = "BurstCount" -- the Fx templates' default burst size
local HOLO_COLOUR = "Ultraviolet" -- Content.Palette
local READY_COLOUR = "PerfectGold"
local COPY_READY = "HoloTagReady"
local COPY_PROGRESS = "HoloTagProgress"
local SFX_SHIMMER = "HologramShimmer"
local SFX_CANT_AFFORD = "CantAfford"
local NO_BEAT = -1 -- a gear model's SpawnBeat when it is already on stage
local PLACE_FRAMES = 3 -- frames the tag is re-placed after a trigger (the Hud may move the ring too)
local FULL_TURN = 2 * math.pi
local GOLDEN = 0.6180339887 -- spreads the Taste pieces' float phases (a math fact)
local NUDGE_BEATS = 2 -- the wiggle lasts two Motion.Beat
local HIDDEN = 1 -- LocalTransparencyModifier

local HoloShop = {}

local _tag: TextButton? = nil
local _stroke: UIStroke? = nil
local _hud: GuiObject? = nil
local _ring: GuiObject? = nil
local _previews: Instance? = nil
local _shimmerTemplate: Attachment? = nil
local _holo: Holo? = nil
local _holoLevel = false -- the current target is a Level goal (the tag on the real piece)
local _retiring: { Holo } = {}
local _taste: { Holo } = {}
local _tasteDone = false
local _placeFrames = 0
local _nudgeAt = -math.huge
local _moveParts: { BasePart } = {}
local _moveCFrames: { CFrame } = {}

-- Instances -----------------------------------------------------------------------------------------

local function clientFx(booth: number): Instance?
	local model = ClientState.booth(booth)
	if model == nil then
		return nil
	end
	local existing = model:FindFirstChild(CLIENT_FX)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = CLIENT_FX
	folder.Parent = model
	return folder
end

local function anchorOf(booth: number, gearId: string): Attachment?
	local model = ClientState.booth(booth)
	local root = if model then model:FindFirstChild(ANCHOR_ROOT) else nil
	local anchor = if root then root:FindFirstChild(ANCHOR_PREFIX .. gearId) else nil
	return if anchor and anchor:IsA("Attachment") then anchor else nil
end

local function gearModel(booth: number, gearId: string): Model?
	local model = ClientState.booth(booth)
	local folder = if model then model:FindFirstChild(GEAR_FOLDER) else nil
	local found = if folder then folder:FindFirstChild(gearId) else nil
	return if found and found:IsA("Model") then found else nil
end

-- The hologram look on a clone (rev 3 A1 #11, RB16): ForceField in Ultraviolet, or Neon when a
-- write is refused; screens off; nothing that lights, emits, sounds or decals.
local function holoLook(model: Model)
	local material: Enum.Material? = nil
	pcall(function()
		material = (Enum.Material :: any)[Fx.HologramMaterial]
	end)
	local colour = ClientState.color(HOLO_COLOUR)
	for _, descendant in model:GetDescendants() do
		if
			descendant:IsA("SurfaceAppearance")
			or descendant:IsA("Light")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Beam")
			or descendant:IsA("Sound")
			or descendant:IsA("Decal")
			or descendant:IsA("Trail")
		then
			descendant:Destroy()
		elseif descendant:IsA("SurfaceGui") then
			descendant.Enabled = false
		elseif descendant:IsA("BasePart") then
			local part = descendant
			local ok = material ~= nil
			if ok and part:IsA("MeshPart") then
				local meshPart = part :: MeshPart
				ok = pcall(function()
					meshPart.TextureID = ""
				end)
			end
			if ok then
				ok = pcall(function()
					part.Material = material :: Enum.Material
				end)
			end
			if ok then
				part.Transparency = Fx.HologramTransparency
			else
				part.Material = Enum.Material.Neon
				part.Transparency = Fx.HologramFallbackTransparency
			end
			part.Color = colour
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.LocalTransparencyModifier = HIDDEN -- it fades in
		end
	end
end

-- A burst of the HologramShimmer template at a world point (inside parent), with its sound.
local function shimmerAt(parent: BasePart, point: Vector3, keep: boolean)
	local template = _shimmerTemplate
	if template == nil then
		return
	end
	local attachment = template:Clone()
	attachment.Parent = parent
	attachment.WorldPosition = point
	local longest = 0
	for _, emitter in attachment:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			local base = ClientState.finite(emitter:GetAttribute(BURST_ATTRIBUTE)) or 0
			local count =
				math.min(Fx.MaxBurstParticles, math.ceil(base * ClientState.qualityScale()))
			emitter:Emit(count)
			longest = math.max(longest, emitter.Lifetime.Max)
		end
	end
	Sfx.play(SFX_SHIMMER)
	if not keep then
		task.delay(longest, function()
			attachment:Destroy()
		end)
	end
end

-- A hologram clone of a GearPreview piece on the booth's anchor, named prefix .. gearId.
local function newHologram(gearId: string, booth: number, prefix: string): Holo?
	local previews = _previews
	local template = if previews then previews:FindFirstChild(gearId) else nil
	local anchor = anchorOf(booth, gearId)
	local folder = clientFx(booth)
	if template == nil or not template:IsA("Model") or anchor == nil or folder == nil then
		return nil
	end
	local model = template:Clone()
	model.Name = prefix .. gearId
	holoLook(model)
	model:PivotTo(anchor.WorldCFrame)
	model.Parent = folder
	local boxCFrame = model:GetBoundingBox()
	local parts: { BasePart } = {}
	local rest: { CFrame } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
			table.insert(rest, descendant.CFrame)
		end
	end
	return {
		gearId = gearId,
		booth = booth,
		model = model,
		centre = boxCFrame.Position,
		parts = parts,
		rest = rest,
		floatPhase = 0,
		fadeIn = os.clock(),
		fadeOut = nil,
		removeAt = nil,
		waitSince = nil,
	}
end

-- A Level goal's target: the real piece on stage (no clone).
local function pieceTarget(gearId: string, booth: number): Holo?
	local model = gearModel(booth, gearId)
	if model == nil then
		return nil
	end
	local boxCFrame = model:GetBoundingBox()
	return {
		gearId = gearId,
		booth = booth,
		model = nil,
		centre = boxCFrame.Position,
		parts = {},
		rest = {},
		floatPhase = 0,
		fadeIn = os.clock(),
		fadeOut = nil,
		removeAt = nil,
		waitSince = nil,
	}
end

local function destroyHolo(holo: Holo)
	local model = holo.model
	if model then
		model:Destroy()
	end
	holo.model = nil
	table.clear(holo.parts)
	table.clear(holo.rest)
end

-- The tag ----------------------------------------------------------------------------------------------

local function placeTag()
	local tag = _tag
	local hud = _hud
	local holo = _holo
	local camera = workspace.CurrentCamera
	if tag == nil or hud == nil or holo == nil or camera == nil then
		return
	end
	local origin = hud.AbsolutePosition
	local size = hud.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local point = camera:WorldToScreenPoint(holo.centre)
	local x, y
	if point.Z <= 0 then
		x = (Ui.TagBandMinX + Ui.TagBandMaxX) / 2
		y = (Ui.TagBandMinY + Ui.TagBandMaxY) / 2
	else
		x = (point.X - origin.X) / size.X
		y = (point.Y - origin.Y) / size.Y
	end
	x = math.clamp(x, Ui.TagBandMinX, Ui.TagBandMaxX)
	y = math.clamp(y, Ui.TagBandMinY, Ui.TagBandMaxY)
	local ring = _ring
	if ring and ring.Visible then
		local tagSize = tag.AbsoluteSize
		local gap = Ui.TagRingGapPx
		local ringLeft = ring.AbsolutePosition.X
		local ringTop = ring.AbsolutePosition.Y
		local ringRight = ringLeft + ring.AbsoluteSize.X
		local ringBottom = ringTop + ring.AbsoluteSize.Y
		local centreX = origin.X + x * size.X
		local centreY = origin.Y + y * size.Y
		local overlapX = centreX + tagSize.X / 2 + gap > ringLeft
			and centreX - tagSize.X / 2 - gap < ringRight
		local overlapY = centreY + tagSize.Y / 2 + gap > ringTop
			and centreY - tagSize.Y / 2 - gap < ringBottom
		if overlapX and overlapY then
			local clearCentreY = ringTop - gap - tagSize.Y / 2
			y = math.max((clearCentreY - origin.Y) / size.Y, Ui.TagBandMinY)
		end
	end
	local position = UDim2.fromScale(x, y)
	if tag.Position ~= position then
		tag.Position = position
	end
end

local function updateTag(goal: Goal)
	local tag = _tag
	if tag == nil then
		return
	end
	local visible = _holo ~= nil and ClientState.cameraMode() == Modes.Booth
	local row = Content.Gear[goal.gearIndex]
	if visible and row then
		local text = if goal.affordable
			then ClientState.copy(COPY_READY, { name = row.displayName, cost = goal.need })
			else ClientState.copy(
				COPY_PROGRESS,
				{ name = row.displayName, have = goal.have, cost = goal.need }
			)
		if tag.Text ~= text then
			tag.Text = text
		end
		local textColour = ClientState.color(if goal.affordable then READY_COLOUR else Ui.TextColor)
		if tag.TextColor3 ~= textColour then
			tag.TextColor3 = textColour
		end
		local stroke = _stroke
		local strokeColour =
			ClientState.color(if goal.affordable then READY_COLOUR else Ui.GlassStroke)
		if stroke and stroke.Color ~= strokeColour then
			stroke.Color = strokeColour
		end
	end
	local shown = visible and row ~= nil
	if tag.Visible ~= shown then
		tag.Visible = shown
		if shown then
			_placeFrames = PLACE_FRAMES
		end
	end
end

-- Targets -------------------------------------------------------------------------------------------

-- A hologram leaving the target: one whose gear was just bought waits for it to land; any other
-- fades out.
local function retire(holo: Holo)
	if holo.model == nil then
		return
	end
	if ClientState.gearLevel(holo.gearId) >= 1 then
		holo.waitSince = os.clock()
	else
		holo.fadeOut = os.clock()
		holo.removeAt = os.clock() + Motion.Leave.seconds
	end
	table.insert(_retiring, holo)
end

local function refresh()
	local goal = ClientState.currentGoal()
	local booth = ClientState.boothIndex()
	local gearGoal = goal.kind == GoalKinds.Gear
	local levelGoal = goal.kind == GoalKinds.Level
	local show = (gearGoal or levelGoal)
		and booth > 0
		and goal.gearIndex > 0
		and goal.need > 0
		and goal.have >= Ui.HologramShowFraction * goal.need
	local current = _holo
	if
		current
		and (
			not show
			or current.gearId ~= goal.gearId
			or current.booth ~= booth
			or _holoLevel ~= levelGoal
		)
	then
		_holo = nil
		retire(current)
	end
	if show and _holo == nil then
		local created = if gearGoal
			then newHologram(goal.gearId, booth, HOLOGRAM_PREFIX)
			else pieceTarget(goal.gearId, booth)
		_holo = created
		_holoLevel = levelGoal
		if created then
			local model = created.model or gearModel(booth, goal.gearId)
			local part = if model
				then model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
				else nil
			if part then
				shimmerAt(part, created.centre, created.model ~= nil)
			end
			_placeFrames = PLACE_FRAMES
		end
	end
	updateTag(goal)
end

-- The Taste (A:569, RB16) -----------------------------------------------------------------------------

local function startTaste()
	local booth = ClientState.boothIndex()
	local period = ClientState.period()
	if booth <= 0 or period <= 0 then
		return
	end
	local now = os.clock()
	local holdUntil = now + Fx.TasteBeats * period
	for index, row in Content.Gear do
		local current = _holo
		if ClientState.gearLevel(row.id) < 1 and not (current and current.gearId == row.id) then
			local holo = newHologram(row.id, booth, TASTE_PREFIX)
			if holo then
				holo.floatPhase = (index * GOLDEN) % 1
				holo.fadeOut = holdUntil
				holo.removeAt = holdUntil + Motion.Leave.seconds
				table.insert(_taste, holo)
			end
		end
	end
end

local function onDrop(event: DropEvent)
	if event.phase ~= Phases.End or event.headline or not event.own or _tasteDone then
		return
	end
	_tasteDone = true -- the Taste plays once per session, and only after the first drop ever
	if ClientState.drops() <= 1 then
		startTaste()
	end
end

-- Frames --------------------------------------------------------------------------------------------

-- Fade (LocalTransparencyModifier) and float (BulkMoveTo) of one hologram.
local function stepHolo(holo: Holo, now: number, parts: { BasePart }, cframes: { CFrame })
	local fade = 1 - ClientState.ease(Motion.Settle, (now - holo.fadeIn) / Motion.Settle.seconds)
	local fadeOut = holo.fadeOut
	if fadeOut and now >= fadeOut then
		fade = ClientState.ease(Motion.Leave, (now - fadeOut) / Motion.Leave.seconds)
	end
	local lift = 0
	if not ClientState.reducedMotion() then
		local cycle = now / (2 * Motion.Float.seconds) + holo.floatPhase
		lift = Fx.HoloFloatStuds * math.sin(FULL_TURN * cycle)
	end
	for index, part in holo.parts do
		if part.LocalTransparencyModifier ~= fade then
			part.LocalTransparencyModifier = fade
		end
		table.insert(parts, part)
		table.insert(cframes, holo.rest[index] + Vector3.new(0, lift, 0))
	end
end

-- A retiring hologram whose gear was bought: destroyed once that gear lands (SpawnBeat's heard time
-- + Stage.GearDropSeconds; at once when it was placed straight on stage), or after the longest wait
-- a landing can take (the next bar line plus the drop).
local function stepRetiring(holo: Holo, now: number)
	local since = holo.waitSince
	if holo.removeAt ~= nil or since == nil then
		return
	end
	local model = gearModel(holo.booth, holo.gearId)
	local period = ClientState.period()
	if model then
		local spawnBeat = ClientState.finite(model:GetAttribute(Attr.SpawnBeat)) or NO_BEAT
		local wait = 0
		if spawnBeat > NO_BEAT and ClientState.hasClock() then
			local landAt = ClientState.heardTime(spawnBeat) + Stage.GearDropSeconds
			wait = math.max(0, landAt - ClientState.serverNow())
		end
		holo.removeAt = now + wait
	elseif now - since > (Balance.Meter.BarBeats + 1) * period + Stage.GearDropSeconds then
		holo.removeAt = now
	end
end

function HoloShop.init(context: ClientState.Context)
	local hud = context.hud
	local tag = ClientState.find(hud, TAG_NAME, "TextButton")
	_hud = hud
	_tag = tag
	_stroke = ClientState.find(tag, STROKE_NAME, "UIStroke")
	_ring = ClientState.find(hud, RING_NAME, "GuiObject")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	_previews = if assets then assets:FindFirstChild("GearPreview") else nil
	local fx = if assets then assets:FindFirstChild("Fx") else nil
	local shimmer = if fx then fx:FindFirstChild(SHIMMER_NAME) else nil
	_shimmerTemplate = if shimmer and shimmer:IsA("Attachment") then shimmer else nil
	if tag then
		tag.Visible = false
		tag.Activated:Connect(function()
			local goal = ClientState.currentGoal()
			if
				(goal.kind ~= GoalKinds.Gear and goal.kind ~= GoalKinds.Level)
				or goal.gearIndex <= 0
			then
				return
			end
			local ok, reason = ClientState.buyGear(goal.gearIndex)
			if ok or reason == Refusals.Cooldown then
				return
			end
			Sfx.play(SFX_CANT_AFFORD)
			if not ClientState.reducedMotion() then
				_nudgeAt = os.clock()
			end
		end)
	end
	ClientState.GoalChanged:Connect(function()
		refresh()
	end)
	ClientState.OwnBooth:Connect(function()
		refresh()
	end)
	ClientState.CameraMode:Connect(function()
		updateTag(ClientState.currentGoal())
		_placeFrames = PLACE_FRAMES
	end)
	ClientState.Viewport:Connect(function()
		_placeFrames = PLACE_FRAMES
	end)
	ClientState.Drop:Connect(onDrop)
end

function HoloShop.onRender(_dt: number)
	local now = os.clock()
	local parts = _moveParts
	local cframes = _moveCFrames
	table.clear(parts)
	table.clear(cframes)
	local current = _holo
	if current and current.model then
		stepHolo(current, now, parts, cframes)
	end
	for index = #_retiring, 1, -1 do
		local holo = _retiring[index]
		stepRetiring(holo, now)
		local removeAt = holo.removeAt
		if removeAt and now >= removeAt then
			destroyHolo(holo)
			table.remove(_retiring, index)
		elseif holo.model then
			stepHolo(holo, now, parts, cframes)
		end
	end
	for index = #_taste, 1, -1 do
		local holo = _taste[index]
		local removeAt = holo.removeAt
		if removeAt and now >= removeAt then
			destroyHolo(holo)
			table.remove(_taste, index)
		else
			stepHolo(holo, now, parts, cframes)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local tag = _tag
	if tag == nil then
		return
	end
	if _placeFrames > 0 then
		_placeFrames -= 1
		if tag.Visible then
			placeTag()
		end
	end
	local nudge = (now - _nudgeAt) / (NUDGE_BEATS * Motion.Beat.seconds)
	local rotation = 0
	if nudge >= 0 and nudge < 1 then
		rotation = Ui.TagNudgeDegrees * math.sin(FULL_TURN * nudge) * (1 - nudge)
	end
	if tag.Rotation ~= rotation then
		tag.Rotation = rotation
	end
end

return HoloShop
