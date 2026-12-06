--!strict
-- PatchView: the player's own patch in the world (architecture-v2 A1, A7, B5, B9, C4). It binds the
-- patch by PatchIndex and tags (v1 bindPatch) and hands the slots to ClientState; draws a local
-- proxy per planted own slot (PumpkinLook look, scale, pivot) with the server's model hidden
-- locally, plus its swell, ripe sway, ring and halo; plays the plant, water, boost, grow-step, ripe
-- and welcome-back beats; writes the weight tags' per-viewer bits (the water drop, compact far tags,
-- and from the first weigh-off on the ripe tag's place medal: architecture-v2-drop2 A4); and sets the
-- spawn view once on arrival. PlotSigns (architecture-v2-drop2 B9) owns the plot invitations, the next
-- plot's sign glow and the unlock beat, and lends its glow ring to the ripe ring. ActionBubble owns the
-- prompts and world taps; PatchView writes no server-owned value.
-- The ripe call-back (architecture-v2-drop4 Clarity fix 4, S3; handoff 8.1): an own pumpkin that
-- turns ripe while the player is more than Season.RipeCallBeyondStuds from the ArrivalPoint gets a
-- client-local Assets.Ui.RipeBeacon (a non-interactive BillboardGui on a Workspace.Terrain
-- attachment at its top) until the player comes back within that distance or the slot is weighed or
-- empty; one per slot.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ContestRound = require(ReplicatedStorage.Shared.ContestRound)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local PlotSigns = require(script.Parent.PlotSigns)
local Sfx = require(script.Parent.Sfx)

type SlotRef = ClientState.SlotRef
type SlotState = ClientState.SlotState
type Proxy = {
	model: Model,
	body: BasePart?,
	cropId: string,
	base: CFrame,
	scale: number,
	fromScale: number,
	toScale: number,
	peak: number?,
	animStart: number,
	animSeconds: number,
	ripe: boolean,
	ring: Model?,
	halo: Attachment?,
	phase: number,
}
type Medal = { model: Instance, place: number } -- the ripe tag's medal as drawn on a slot's model
-- A ripe call-back over a slot: its attachment, its billboard and the billboard's endless bob.
type Beacon = { attachment: Attachment, gui: BillboardGui, bob: Tween }

local Attr = Content.Attributes
local Motion = Balance.Motion
local Visual = Balance.Visual

local PROXY_FORMAT = "Proxy_S%d"
local SERVER_FORMAT = "P%d_S%d" -- GardenService's runtime pumpkin names
local COMPACT_SCALE = 0.8 -- handoff: a far tag's CompactScale
local MIN_SCALE = 0.02 -- a planted proxy pops up from here
local SWELL_SECONDS = 0.3 -- A1: one swell with overshoot
local SEED_HOP_SECONDS = 0.25 -- A1: the seed hops to the plot
local FLOAT_SECONDS = 1.2 -- A1: "+N lbs" floats up from the tag
local AWAY_FLOAT_SECONDS = 1.5 -- A1: each welcome-back float
local CAN_SCALE = 0.35 -- the watering can's share of its authored size
local CAN_GAP_STUDS = 1 -- between the can and the pumpkin
local CAN_TILT_DEGREES = 40
local CAN_TILT_SECONDS = 0.4 -- A1: the can appears and tilts
local CAN_HOLD_SECONDS = 1.2
local PLOT_TOP_STUDS = 2 -- the bubble's anchor above an empty plot
local TAG_FOLDERS = { "Pumpkins", "Showcase" }
local PLACE_MEDAL = "PlaceMedal" -- WeightTag.Paper.Details.PlaceMedal (client-owned Visible and digit)
local PODIUM_PLACES = 3 -- the medal shows for a would-be 1st to 3rd
local MEDAL_POP_PEAK = 1.15 -- handoff 3: it pops 1 to 1.15 to 1 when it appears or changes
local BEACON_FORMAT = "RipeBeacon_S%d" -- Drop 4: the beacon's attachment under Workspace.Terrain
local BEACON_POP_FROM = 0.7 -- handoff 8.1: it grows from 70% of its Size (pop) ...
local BEACON_BOB_STUDS = 0.3 -- ... then bobs +-0.3 studs on the float token

local localPlayer = Players.LocalPlayer

local PatchView = {}

local _folder: Folder? = nil
local _preview: Model? = nil
local _props: Instance? = nil
local _boundPatch = 0
local _bindComplete = false
local _proxies: { [number]: Proxy } = {}
local _seen: { [number]: SlotState } = {}
local _plantSource: { [number]: GuiObject } = {}
local _arrived = false
local _greetPending = false
local _spawnDeadline = 0
local _spawnSet = true
local _compactSecond = -math.huge -- the server second of the last compact pass
local _medals: { [number]: Medal } = {}
local _beaconTemplate: BillboardGui? = nil -- ReplicatedStorage.Assets.Ui.RipeBeacon (Drop 4, S3)
local _beacons: { [number]: Beacon } = {}
local _ripeAway: { [number]: boolean } = {} -- slots that turned ripe while the player was away
local _placeColors: { [number]: Color3 } = {} -- Content.ContestRibbons by place
for _, ribbon in Content.ContestRibbons do
	_placeColors[ribbon.place] = Color3.fromHex(ribbon.colorHex)
end

-- Helpers ---------------------------------------------------------------------------------------

local function runtimeFolder(name: string): Instance?
	local runtime = workspace:FindFirstChild("Runtime")
	return if runtime then runtime:FindFirstChild(name) else nil
end
local function serverModel(slotIndex: number): Model?
	local folder = runtimeFolder("Pumpkins")
	local name = string.format(SERVER_FORMAT, _boundPatch, slotIndex)
	return ClientState.find(folder, name, "Model")
end
-- The server's model of a slot shows only while no proxy stands in for it.
local function syncServerModel(slotIndex: number)
	local model = serverModel(slotIndex)
	local value = if _proxies[slotIndex] then 1 else 0
	for _, descendant in if model then model:GetDescendants() else {} do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = value
		end
	end
end
local function soilTop(soil: BasePart): Vector3
	return soil.Position + Vector3.new(0, soil.Size.Y / 2, 0)
end
-- The weight tag's height above the Body centre: the server's rule (B5) at the proxy's scale.
local function tagHeight(proxy: Proxy): number
	return (Visual.TemplateDiameterStuds - Visual.BodyHeightStuds / 2) * proxy.toScale
		+ Visual.TagGapStuds
end
local function hearable(ref: SlotRef, studs: number): boolean
	return ref.soil ~= nil and ClientState.flatDistance(ref.soil.Position) <= studs
end
-- Drop 4 (S3): the player is away from the own patch, more than Season.RipeCallBeyondStuds from its
-- ArrivalPoint.
local function awayFromPatch(): boolean
	local arrival = ClientState.patch().arrival
	return arrival ~= nil
		and ClientState.flatDistance(arrival.Position) > Balance.Season.RipeCallBeyondStuds
end

-- Proxies ---------------------------------------------------------------------------------------

local function dropProxy(slotIndex: number, destroy: boolean): Model?
	local proxy = _proxies[slotIndex]
	if proxy == nil then
		return nil
	end
	_proxies[slotIndex] = nil
	if proxy.ring then
		proxy.ring:Destroy()
	end
	Fx.release(proxy.halo)
	if destroy then
		proxy.model:Destroy()
		syncServerModel(slotIndex)
		return nil
	end
	proxy.model:PivotTo(proxy.base)
	return proxy.model
end

local function makeProxy(slotIndex: number, ref: SlotRef, state: SlotState): Proxy?
	local crop = Content.CropById[state.crop]
	local template = _preview
	local soil, anchor = ref.soil, ref.anchor
	if crop == nil or template == nil or soil == nil or anchor == nil or _folder == nil then
		return nil
	end
	local model = template:Clone()
	model.Name = string.format(PROXY_FORMAT, slotIndex)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = true -- taps on the pumpkin reach it
		end
	end
	local scale = PumpkinLook.scaleFor(state.lbs)
	local base = PumpkinLook.slotPivot(soil, anchor)
	PumpkinLook.apply(model, crop, nil)
	model:ScaleTo(scale)
	model:PivotTo(base)
	PumpkinLook.setRosette(model, state.lbs)
	model.Parent = _folder
	local body = model:FindFirstChild("Body")
	local proxy: Proxy = {
		model = model,
		body = if body and body:IsA("BasePart") then body else nil,
		cropId = crop.id,
		base = base,
		scale = scale,
		fromScale = scale,
		toScale = scale,
		peak = nil,
		animStart = 0,
		animSeconds = 0,
		ripe = false,
		ring = nil,
		halo = nil,
		phase = math.random() * Motion.FloatSeconds,
	}
	_proxies[slotIndex] = proxy
	syncServerModel(slotIndex)
	return proxy
end

-- A swell with overshoot for a step of Motion.SwellMinStepFraction or more, else a plain ease.
local function growTo(ref: SlotRef, proxy: Proxy, lbs: number, delay: number?)
	local target = PumpkinLook.scaleFor(lbs)
	local step = (target - proxy.scale) / math.max(proxy.scale, MIN_SCALE)
	proxy.fromScale = proxy.scale
	proxy.toScale = target
	proxy.animStart = os.clock() + (delay or 0)
	proxy.peak = nil
	proxy.animSeconds = Motion.SettleSeconds
	if step >= Motion.SwellMinStepFraction then
		proxy.peak = target * (1 + Motion.SwellOvershoot)
		proxy.animSeconds = SWELL_SECONDS
		if delay == nil and hearable(ref, Balance.Sfx.GrowStepHearStuds) then
			Sfx.play("GrowStep", { minGap = Balance.Sfx.GrowStepMinGapSeconds })
		end
	end
end

local function floatGain(proxy: Proxy, gained: number)
	if gained > 0 and proxy.body then
		local text = ClientState.copy("FloatLbs", { lbs = gained })
		Fx.float(proxy.body, text, FLOAT_SECONDS, tagHeight(proxy))
	end
end

local function setRipe(
	slotIndex: number,
	ref: SlotRef,
	proxy: Proxy,
	state: SlotState,
	live: boolean
)
	if proxy.ripe == state.ripe then
		return
	end
	proxy.ripe = state.ripe
	if proxy.ring then
		proxy.ring:Destroy()
		proxy.ring = nil
	end
	Fx.release(proxy.halo)
	proxy.halo = nil
	local soil = ref.soil
	if not state.ripe or soil == nil then
		proxy.model:PivotTo(proxy.base)
		return
	end
	proxy.ring = PlotSigns.placeRing(soil, PumpkinLook.diameterOf(state.lbs), false)
	proxy.halo = Fx.attach("RipeHalo", soil, CFrame.new(0, soil.Size.Y / 2, 0))
	if live then
		if awayFromPatch() then
			_ripeAway[slotIndex] = true -- the ripe call-back (S3) shows it from afar
		end
		if hearable(ref, Balance.Sfx.RipeHearStuds) then
			Sfx.play("Ripe")
		end
		local model = serverModel(slotIndex)
		local details = if model then model:FindFirstChild("Details", true) else nil
		Fx.bump(ClientState.find(details, "PopScale", "UIScale"), 1 + Motion.SwellOvershoot * 2)
	end
end

-- Beats -----------------------------------------------------------------------------------------

local function plantBeat(slotIndex: number, ref: SlotRef, proxy: Proxy, lbs: number)
	Sfx.play("Plant")
	local soil = ref.soil
	local source = _plantSource[slotIndex] or ClientState.guis().HudGui:FindFirstChild("BagButton")
	_plantSource[slotIndex] = nil
	local to = if soil then Fx.worldPoint(soilTop(soil)) else nil
	if source and source:IsA("GuiObject") and to then
		Fx.fly(Fx.guiPoint(source), to, ClientState.cropImage(proxy.cropId), 1, SEED_HOP_SECONDS)
	end
	proxy.scale = MIN_SCALE
	proxy.model:ScaleTo(MIN_SCALE)
	growTo(ref, proxy, lbs, SEED_HOP_SECONDS)
	task.delay(SEED_HOP_SECONDS, function()
		if soil then
			Fx.burst("DirtPuff", soilTop(soil), nil)
		end
	end)
end

local function showCan(proxy: Proxy)
	local brass = ClientState.passOwned("BrassCan") == true
	local name = if brass then "WateringCan_Brass" else "WateringCan_Tin"
	local template = ClientState.find(_props, name, "Model")
	if template == nil or _folder == nil then
		return
	end
	local can = template:Clone()
	can:ScaleTo(CAN_SCALE)
	local diameter = proxy.toScale * Visual.TemplateDiameterStuds
	local _, size = can:GetBoundingBox()
	local side = diameter / 2 + size.X / 2 + CAN_GAP_STUDS
	local start = proxy.base * CFrame.new(side, diameter / 2 + size.Y / 2, 0)
	can:PivotTo(start)
	can.Parent = _folder
	local value = Instance.new("CFrameValue")
	value.Value = start
	value.Changed:Connect(function(cframe: CFrame)
		can:PivotTo(cframe)
	end)
	local tilted = start * CFrame.Angles(0, 0, math.rad(CAN_TILT_DEGREES))
	TweenService:Create(value, Fx.info("settle", CAN_TILT_SECONDS), { Value = tilted }):Play()
	task.delay(CAN_HOLD_SECONDS, function()
		value:Destroy()
		can:Destroy()
	end)
end

local function updateSlot(slotIndex: number, state: SlotState)
	local seen = _seen[slotIndex]
	_seen[slotIndex] = state
	local ref = ClientState.slotRef(slotIndex)
	if ref == nil then
		return
	end
	local planted = state.unlocked and state.crop ~= ""
	local proxy = _proxies[slotIndex]
	if proxy and (not planted or proxy.cropId ~= state.crop) then
		dropProxy(slotIndex, true)
		proxy = nil
	end
	if planted and proxy == nil then
		proxy = makeProxy(slotIndex, ref, state)
		if proxy and seen and seen.crop == "" then
			plantBeat(slotIndex, ref, proxy, state.lbs)
		end
	elseif proxy and seen then
		local gained = state.lbs - seen.lbs
		if gained ~= 0 then
			growTo(ref, proxy, state.lbs, nil)
		end
		if state.waterReadyAt > seen.waterReadyAt then
			Sfx.play("Water")
			if ref.soil then
				Fx.burst("WaterSplash", soilTop(ref.soil), nil)
			end
			showCan(proxy)
			floatGain(proxy, gained)
		elseif state.instantGrows > seen.instantGrows then
			Sfx.play("Boost")
			floatGain(proxy, gained)
		end
	end
	if proxy then
		setRipe(slotIndex, ref, proxy, state, seen ~= nil)
		PumpkinLook.setRosette(proxy.model, state.lbs)
	end
end

-- The compact pass: far tags show the weight only, for every pumpkin.
local function compactTags()
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, folderName in TAG_FOLDERS do
		local folder = runtimeFolder(folderName)
		for _, model in if folder then folder:GetChildren() else {} do
			local paper = model:FindFirstChild("Paper", true)
			if paper and model:IsA("Model") then
				local distance = (model:GetPivot().Position - eye).Magnitude
				local far = distance > Balance.Tags.CompactBeyondStuds
				local details = ClientState.find(paper, "Details", "GuiObject")
				if details and details.Visible == far then
					details.Visible = not far
				end
				local compact = ClientState.find(paper, "CompactScale", "UIScale")
				local scale = if far then COMPACT_SCALE else 1
				if compact and compact.Scale ~= scale then
					compact.Scale = scale
				end
			end
		end
	end
end

-- The place an own ripe pumpkin would take if weighed now (A4), 0 for none: from the first weigh-off
-- on, heavier than this round's entry, 1st to 3rd by ContestRound.rankFor on the shown podium (the
-- own entry not counted), never while a ceremony runs. A per-viewer estimate: the server decides the
-- real place at the weigh-in.
local function medalPlace(state: SlotState, contest: ClientState.Contest, entered: number): number
	if entered < 1 or contest.frozen or not state.ripe or state.lbs <= contest.entryLbs then
		return 0
	end
	local shown: { ContestRound.PodiumEntry } = {}
	for _, place in contest.podium do
		table.insert(shown, { lbs = place.lbs, userId = place.userId })
	end
	local rank = ContestRound.rankFor(state.lbs, shown, localPlayer.UserId)
	return if rank <= PODIUM_PLACES then rank else 0
end

-- The ripe tags' medals on the own pumpkins, written on change only; it pops when it appears or its
-- place changes. Far compact tags hide it with their Details row.
local function renderMedals()
	local contest = ClientState.contest()
	local ribbons = ClientState.ribbons()
	local entered = if ribbons then ribbons.entered else 0
	for slotIndex in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		local model = serverModel(slotIndex)
		local medal = if model then model:FindFirstChild(PLACE_MEDAL, true) else nil
		if model and medal and medal:IsA("GuiObject") then
			local place = if state and state.crop ~= ""
				then medalPlace(state, contest, entered)
				else 0
			local drawn = _medals[slotIndex]
			if drawn == nil or drawn.model ~= model or drawn.place ~= place then
				_medals[slotIndex] = { model = model, place = place }
				medal.Visible = place > 0
				if place > 0 then
					local disc = ClientState.find(medal, "Disc", "GuiObject")
					local color = _placeColors[place]
					if disc and color then
						disc.BackgroundColor3 = color
					end
					local label = ClientState.find(medal, "PlaceLabel", "TextLabel")
					if label then
						label.Text = tostring(place)
					end
					Fx.bump(ClientState.find(medal, "PopScale", "UIScale"), MEDAL_POP_PEAK)
				end
			end
		end
	end
end

-- The ripe call-back (Drop 4, S3) ------------------------------------------------------------

local function removeBeacon(slotIndex: number)
	local beacon = _beacons[slotIndex]
	_beacons[slotIndex] = nil
	if beacon then
		beacon.bob:Cancel() -- the float token repeats forever: it ends with its beacon
		beacon.attachment:Destroy()
	end
end

-- A beacon over the slot's pumpkin top: the crop's portrait and "Ripe", growing from
-- BEACON_POP_FROM of its size (pop), then bobbing BEACON_BOB_STUDS on the float token. No sound:
-- the ripening already played Ripe.
local function addBeacon(slotIndex: number, state: SlotState, top: Vector3)
	local template = _beaconTemplate
	if template == nil then
		return
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = string.format(BEACON_FORMAT, slotIndex)
	attachment.Position = top -- Terrain sits at the origin unrotated: this is the world point
	attachment.Parent = workspace.Terrain
	local gui = template:Clone()
	gui.Adornee = attachment
	ClientState.setPicture(
		ClientState.find(gui, "Portrait", "ImageLabel"),
		ClientState.cropKey(state.crop, nil)
	)
	local label =
		ClientState.find(ClientState.find(gui, "Tag", "GuiObject"), "RipeLabel", "TextLabel")
	if label then
		label.Text = Content.Text.TagRipe
	end
	local size = gui.Size
	gui.Size = UDim2.new(
		size.X.Scale * BEACON_POP_FROM,
		size.X.Offset * BEACON_POP_FROM,
		size.Y.Scale * BEACON_POP_FROM,
		size.Y.Offset * BEACON_POP_FROM
	)
	gui.StudsOffsetWorldSpace = Vector3.new(0, -BEACON_BOB_STUDS, 0)
	gui.Parent = attachment
	Fx.tween(gui, "pop", { Size = size })
	local bob =
		Fx.tween(gui, "float", { StudsOffsetWorldSpace = Vector3.new(0, BEACON_BOB_STUDS, 0) })
	_beacons[slotIndex] = { attachment = attachment, gui = gui, bob = bob }
end

-- Once per server second: a beacon over each own pumpkin that turned ripe while the player was
-- away, following its top as it grows, until the player is back within Season.RipeCallBeyondStuds
-- of the ArrivalPoint or the slot is weighed or empty.
local function renderBeacons()
	local away = awayFromPatch()
	for slotIndex = 1, Balance.Garden.SlotCount do
		local state = ClientState.slot(slotIndex)
		local ripe = state ~= nil and state.crop ~= "" and state.ripe
		if not away or not ripe then
			_ripeAway[slotIndex] = nil
		end
		local top = if _ripeAway[slotIndex] then PatchView.focusPoint(slotIndex) else nil
		local beacon = _beacons[slotIndex]
		if top == nil or state == nil then
			removeBeacon(slotIndex)
		elseif beacon then
			beacon.attachment.Position = top
		else
			addBeacon(slotIndex, state, top)
		end
	end
end

local function clearBeacons()
	for slotIndex in _beacons do
		removeBeacon(slotIndex)
	end
	table.clear(_ripeAway)
end

-- Once per server second: the compact pass at most once per Tags.CheckSeconds (counted in whole
-- server seconds, so 1 runs it every second), and the water drop on the own pumpkins.
local function renderTags()
	local second = math.floor(ClientState.serverNow())
	if second - _compactSecond >= Balance.Tags.CheckSeconds then
		_compactSecond = second
		compactTags()
	end
	local now = ClientState.serverNow()
	for slotIndex in ClientState.slotRefs() do
		local model = serverModel(slotIndex)
		local drop = if model then model:FindFirstChild("WaterDrop", true) else nil
		local state = ClientState.slot(slotIndex)
		if drop and drop:IsA("GuiObject") and state then
			local thirsty = ClientState.canAct() and state.crop ~= "" and now >= state.waterReadyAt
			if drop.Visible ~= thirsty then
				drop.Visible = thirsty
			end
		end
	end
	renderMedals()
end

-- Binding ---------------------------------------------------------------------------------------

local function refOf(model: Model, index: number): SlotRef
	local anchor = ClientState.find(model, "PromptAnchor", "BasePart")
	local sign = ClientState.find(model, "PriceSign", "BasePart")
	local ref: SlotRef = {
		index = index,
		model = model,
		soil = ClientState.find(model, "Soil", "BasePart"),
		anchor = anchor,
		action = ClientState.find(anchor, "ActionPrompt", "ProximityPrompt"),
		water = ClientState.find(anchor, "WaterPrompt", "ProximityPrompt"),
		boost = ClientState.find(anchor, "BoostPrompt", "ProximityPrompt"),
		sign = sign,
		signGui = ClientState.find(sign, "SignGui", "SurfaceGui"),
		glow = nil,
	}
	for _, prompt in { ref.action, ref.water, ref.boost } :: { ProximityPrompt? } do
		if prompt then
			prompt.MaxActivationDistance = Balance.Ui.PromptDistanceStuds
			prompt.Enabled = false -- ActionBubble enables the focused slot's prompts
		end
	end
	return ref
end

-- Binds the slots of the patch PatchIndex names: re-run every second until all five are found and
-- whenever PatchIndex changes (a waiting player gets a freed patch).
local function bind()
	local wanted = ClientState.patchIndex()
	if wanted == _boundPatch and _bindComplete then
		return
	end
	for slotIndex in _proxies do
		dropProxy(slotIndex, true)
	end
	PlotSigns.unbind()
	table.clear(_seen)
	table.clear(_medals)
	clearBeacons()
	_boundPatch = wanted
	_bindComplete = false
	if wanted == 0 then
		ClientState.unbindSlots()
		return
	end
	local refs: { [number]: SlotRef } = {}
	local count = 0
	for _, tagged in CollectionService:GetTagged(Content.Tags.PatchSlot) do
		local slotIndex =
			ClientState.whole(tagged:GetAttribute(Attr.SlotIndex), 1, Balance.Garden.SlotCount)
		if tagged:IsA("Model") and tagged:GetAttribute(Attr.PatchIndex) == wanted and slotIndex then
			refs[slotIndex] = refOf(tagged, slotIndex)
			count += 1
		end
	end
	local patchModel: Model? = nil
	for _, tagged in CollectionService:GetTagged(Content.Tags.Patch) do
		if tagged:IsA("Model") and tagged:GetAttribute(Attr.PatchIndex) == wanted then
			patchModel = tagged
		end
	end
	local gate = if patchModel then patchModel:FindFirstChild("Gate") else nil
	_bindComplete = count == Balance.Garden.SlotCount and patchModel ~= nil
	ClientState.bindSlots(refs, {
		index = wanted,
		model = patchModel,
		arrival = ClientState.find(gate, "ArrivalPoint", "BasePart"),
		spawnCamera = ClientState.find(gate, "SpawnCameraMark", "BasePart"),
		hostMark = ClientState.find(gate, "HostMark", "BasePart"),
	})
end

-- Arrival at the own gate: the spawn view once per spawn (C4); the greet waits for the data.
local function checkArrival()
	local patch = ClientState.patch()
	local arrival = patch.arrival
	if arrival == nil then
		return
	end
	if ClientState.flatDistance(arrival.Position) > Balance.Camera.ArrivalMatchStuds then
		return
	end
	if not _spawnSet and os.clock() <= _spawnDeadline then
		_spawnSet = true
		local mark = patch.spawnCamera
		local camera = workspace.CurrentCamera
		if mark and camera.CameraType == Enum.CameraType.Custom then
			camera.CFrame = mark.CFrame
		end
	end
	if not _arrived then
		_arrived = true
		_greetPending = true
	end
end

-- Public ----------------------------------------------------------------------------------------

-- The GUI a plant tap came from, so the seed hops from it (the bubble's or the satchel's button).
function PatchView.notePlantSource(slotIndex: number, source: GuiObject)
	_plantSource[slotIndex] = source
end

-- The weigh-in takes the slot's proxy (it flies to the scale); PatchView forgets it.
function PatchView.claimProxy(slotIndex: number): Model?
	return dropProxy(slotIndex, false)
end

-- The point the bubble stands beside: the pumpkin's top, or just above an empty plot.
function PatchView.focusPoint(slotIndex: number): Vector3?
	local proxy = _proxies[slotIndex]
	if proxy then
		return proxy.base.Position + Vector3.new(0, Visual.BodyHeightStuds * proxy.toScale, 0)
	end
	local ref = ClientState.slotRef(slotIndex)
	local soil = if ref then ref.soil else nil
	return if soil then soilTop(soil) + Vector3.new(0, PLOT_TOP_STUDS, 0) else nil
end

-- Bound with all five slots and the character arrived at the gate (welcome back waits for it).
function PatchView.ready(): boolean
	return _bindComplete and _arrived
end

-- A welcome-back float on a slot's pumpkin (Notify staggers them): "+N lbs while you were away".
function PatchView.floatAway(slotIndex: number, lbs: number): boolean
	local proxy = _proxies[slotIndex]
	if proxy == nil or proxy.body == nil then
		return false
	end
	ClientState.setHook(proxy.model, Attr.AwayGainLbs, lbs)
	local text = ClientState.copy("FloatAway", { lbs = lbs })
	Fx.float(proxy.body, text, AWAY_FLOAT_SECONDS, tagHeight(proxy))
	return true
end

-- Every frame: proxy swells and the ripe sway, then the spawn view and arrival.
function PatchView.onRender()
	local now = os.clock()
	for _, proxy in _proxies do
		if proxy.animSeconds > 0 and now >= proxy.animStart then
			local alpha = math.clamp((now - proxy.animStart) / proxy.animSeconds, 0, 1)
			local peak = proxy.peak
			local scale
			if peak == nil then
				scale = proxy.fromScale + (proxy.toScale - proxy.fromScale) * (1 - (1 - alpha) ^ 2)
			elseif alpha < 0.5 then
				scale = proxy.fromScale + (peak - proxy.fromScale) * (1 - (1 - alpha * 2) ^ 2)
			else
				scale = peak + (proxy.toScale - peak) * (1 - (2 - alpha * 2) ^ 2)
			end
			proxy.scale = scale
			proxy.model:ScaleTo(math.max(scale, MIN_SCALE))
			if alpha >= 1 then
				proxy.animSeconds = 0
			end
		end
		if proxy.ripe then
			local wave = math.sin((now + proxy.phase) * math.pi / Motion.FloatSeconds)
			proxy.model:PivotTo(
				proxy.base * CFrame.Angles(0, 0, math.rad(Motion.SwayDegrees) * wave)
			)
		end
	end
	checkArrival()
end

-- Once per server second: a late bind, the tags, the ripe call-backs, and the first greet once the
-- data is in and no moment holds the lock (Drop 4.1 A4: HostWelcome then plays after the loading
-- screen instead of being dropped under it).
function PatchView.onSecond()
	bind()
	renderTags()
	renderBeacons()
	if _greetPending and ClientState.canAct() and not ClientState.busy() then
		_greetPending = false
		local fresh = ClientState.step() == Content.TutorialSteps.Start and ClientState.sold() == 0
		if fresh then
			FairLife.greetAt(ClientState.patch().hostMark, "HostWelcome")
		end
	end
end

function PatchView.init(folder: Folder)
	_folder = folder
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	_preview = ClientState.find(assets, "PumpkinPreview", "Model")
	_props = ClientState.find(assets, "Props", "Folder")
	_beaconTemplate =
		ClientState.find(ClientState.find(assets, "Ui", "Folder"), "RipeBeacon", "BillboardGui")
	ClientState.onSlots(function(changed: { [number]: boolean })
		for slotIndex in changed do
			local state = ClientState.slot(slotIndex)
			if state then
				updateSlot(slotIndex, state)
			end
		end
		PlotSigns.render()
		renderMedals()
	end)
	for _, section in { ClientState.Section.Contest, ClientState.Section.Ribbons } do
		ClientState.on(section, renderMedals)
	end
	localPlayer:GetAttributeChangedSignal(Attr.PatchIndex):Connect(bind)
	localPlayer.CharacterAdded:Connect(function()
		_spawnDeadline = os.clock() + Balance.Camera.SpawnSetWithinSeconds
		_spawnSet = false
	end)
	if localPlayer.Character then
		_spawnDeadline = os.clock() + Balance.Camera.SpawnSetWithinSeconds
		_spawnSet = false
	end
	task.spawn(function()
		local pumpkins = workspace:WaitForChild("Runtime"):WaitForChild("Pumpkins")
		pumpkins.ChildAdded:Connect(function()
			for slotIndex in _proxies do
				syncServerModel(slotIndex)
			end
		end)
	end)
	bind()
end

return PatchView
