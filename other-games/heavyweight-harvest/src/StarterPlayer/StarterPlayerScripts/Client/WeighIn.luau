--!strict
-- WeighIn: the title moment (architecture-v2 A2, B3, B4). WeighQueue (architecture-v2-drop2 B9)
-- buffers a harvest's facts, decides full or quick and queues them; it starts a full one here
-- (startFull) and plays the quick one itself. WeighIn plays the owner's full weigh-in: the proxy
-- flies to the scale on the server flight's arc and timing, the camera eases to the WeighCameraMark
-- (Scriptable for the moment, Custom on every exit), the ScaleCount overlay counts at a fixed speed,
-- then the ribbon pin, banners, plaque, confetti, the coin flight into the held purse and the
-- return; a tap skips; the server's show models are hidden locally meanwhile. When a full moment
-- ends it calls the callback WeighQueue registered (setAfterFull), which plays the queue. A first
-- weigh-in that crosses no rung announces its White ribbon on the RibbonBanner (Copy RibbonFirst
-- and RibbonFirstDetail; A5, fix round 6). Every client plays the dust, claps and watching
-- fairgoers at each show's LandAt. The weigh-off (architecture-v2-drop2 A3, B10): the host's line
-- starts at HostLineAtSeconds (#22); when the harvest set or raised the entry (a ContestEntry rank)
-- and it is not the first weigh-in, the place tag drops from the display at PlaceTagAtSeconds
-- (ContestCard), and a top-three pumpkin hops onto its podium step at PodiumHopAtSeconds (Podium
-- takes the copy's pose; the copy goes and the camera returns at ReturnAtPlacedSeconds), unless a
-- ceremony runs: then the podium takes it at the ceremony row (a weigh in the round's last seconds,
-- Game Master decision 18) or at the re-fill, and the copy goes the moment the podium owns its
-- show, so the player's pumpkin is never in two places. A skip pops the tag and hands the copy over
-- at once. The server owns every number.
-- Hooks on MomentGui.WeighIn: MomentKind, MomentCount, LastRibbons (quick weigh-ins count through
-- noteQuick), LastPlaceTag (0, 1-3, 4 the entry ribbon) and LastHop (0 or 1-3) of the last full one.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local RibbonLadder = require(ReplicatedStorage.Shared.RibbonLadder)
local ClientState = require(script.Parent.ClientState)
local ContestCard = require(script.Parent.ContestCard)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Podium = require(script.Parent.Podium)
local Satchel = require(script.Parent.Satchel)
local Sfx = require(script.Parent.Sfx)
local Stall = require(script.Parent.Stall)

type Crop = Content.Crop
type Mutation = Content.Mutation
type Rung = { ordinal: number, lbs: number, bonus: number }
-- One harvest group as WeighQueue builds it once Harvest closes it; copy is the model that flies.
export type Weigh = {
	slot: number,
	crop: Crop,
	mutation: Mutation?,
	lbs: number,
	rungs: { Rung },
	best: boolean,
	record: boolean,
	indexNew: boolean,
	first: boolean,
	rowCoins: number,
	full: boolean,
	copy: Model?,
	rank: number, -- the weigh-off rank this harvest set or raised (ContestEntry), 0 = none
}
type Run = {
	weigh: Weigh,
	start: number,
	copy: Model?,
	base: CFrame,
	landing: CFrame,
	arc: number, -- its lift: PumpkinLook.flightArcStuds of the flat span, as the server's flight
	camFrom: CFrame,
	camTo: CFrame,
	saved: CFrame,
	ticks: number,
	ticksPlayed: number,
	overlay: SurfaceGui?,
	weightLabel: TextLabel?,
	pin: BillboardGui?,
	tag: BillboardGui?, -- the weigh-off place tag under the display (ContestCard.placeTag)
	disabled: { [Instance]: boolean },
	coinsFlown: boolean,
	hopped: boolean, -- the pumpkin went to the podium (the hop, a skip, or the ceremony's re-fill)
	returnSeconds: number, -- the camera's return: ReturnAtSeconds; ReturnAtPlacedSeconds after a hop
	returnAt: number?,
	skipped: boolean,
	finished: boolean,
	closed: boolean, -- done ran: the camera, the lock and the skip layer are back
}

local Attr = Content.Attributes
local W = Balance.WeighIn
local Visual = Balance.Visual
local Motion = Balance.Motion

local MOMENT = "WeighIn"
local ARC_SHAPE = 4 -- 4a(1 - a) peaks at 1 when a = 0.5 (GardenService's flight)
local BOUNCE_SECONDS, BOUNCE_STUDS = 0.25, 0.6 -- A2: it lands with a bounce (0.25 s)
local BANNER_FROM_X = -0.5 -- handoff (Drop 2 #7): banners slide in from X -0.5, never a sliver
local PLAQUE_FROM_Y = -0.2 -- handoff: the plaque drops in from Y -0.2
local BANNER_POP_FROM = 0.8
local CONFETTI_LIFT_STUDS = 2
local PIN_UP, PIN_OUT = 0.1, 0.5 -- handoff: RibbonPin StudsOffset (0, 0.1 D, 0.5 D)
local SHOW_FORMAT = "Show_%d"
local WATCHDOG_SLACK_SECONDS = 2 -- a full moment still open this long past its return + ease is closed
local PODIUM_PLACES = 3 -- ranks 1-3 hop onto the podium
local PURSE_HOLDER = "Weigh" -- Hud's named holder for the moment's coins

local localPlayer = Players.LocalPlayer
local OWN_SHOW_NAME = string.format(SHOW_FORMAT, localPlayer.UserId) -- this player's scale show

local WeighIn = {}

local _frame: Frame = nil :: any
local _skip: GuiButton? = nil
local _hint: GuiObject? = nil
local _banners: { [string]: GuiObject } = {}
local _homes: { [GuiObject]: UDim2 } = {}
local _scaleCount: SurfaceGui? = nil
local _ribbonPin: BillboardGui? = nil
local _preview: Model? = nil
local _platform: BasePart? = nil
local _display: BasePart? = nil
local _cameraMark: BasePart? = nil
local _shows: Instance? = nil
local _run: Run? = nil
local _count = 0
local _afterFull: () -> () = function() end -- WeighQueue's queue step (setAfterFull)

-- Small helpers ---------------------------------------------------------------------------------

local function platformTop(): Vector3
	local platform = _platform
	return if platform
		then platform.Position + Vector3.new(0, platform.Size.Y / 2, 0)
		else Vector3.zero
end

-- The server's landing pose: the platform's top centre, facing away from the display.
local function landingCFrame(): CFrame
	local top = platformTop()
	local display = _display
	local away = if display then (top - display.Position) * Vector3.new(1, 0, 1) else Vector3.zero
	return if away.Magnitude > 0.01 then CFrame.lookAt(top, top + away) else CFrame.new(top)
end

local function ease(alpha: number): number
	return (1 - math.cos(math.clamp(alpha, 0, 1) * math.pi)) / 2 -- Sine InOut (ease-cam)
end

local function setHidden(model: Instance, hidden: boolean, disabled: { [Instance]: boolean }?)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = if hidden then 1 else 0
		elseif disabled and (descendant:IsA("ParticleEmitter") or descendant:IsA("Light")) then
			local emitter = descendant :: any
			if hidden and emitter.Enabled then
				disabled[descendant] = true
				emitter.Enabled = false
			elseif not hidden and disabled[descendant] then
				disabled[descendant] = nil
				emitter.Enabled = true
			end
		end
	end
end

-- This player's scale show (Workspace.Runtime.ScaleShow.Show_<UserId>), or nil. onRender asks every
-- frame of a moment, so the name is built once.
local function ownShow(): Instance?
	local shows = _shows
	return if shows then shows:FindFirstChild(OWN_SHOW_NAME) else nil
end

-- A show the client hid comes back, unless the podium took its pumpkin (it stays hidden then).
local function unhide(show: Instance, disabled: { [Instance]: boolean }?)
	if not Podium.ownsShow(show) then
		setHidden(show, false, disabled)
	end
end

local function kindName(weigh: Weigh): string
	local mutation = weigh.mutation
	return if mutation
		then mutation.displayName .. " " .. weigh.crop.displayName
		else weigh.crop.displayName
end

local function setBanner(name: string, visible: boolean)
	local banner = _banners[name]
	if banner == nil then
		return
	end
	local home = _homes[banner]
	if visible then
		banner.Visible = true
		local from = if name == "Plaque"
			then UDim2.new(home.X, UDim.new(PLAQUE_FROM_Y, 0))
			else UDim2.new(UDim.new(BANNER_FROM_X, 0), home.Y)
		banner.Position = from
		Fx.tween(banner, "settle", { Position = home })
		Fx.popIn(ClientState.find(banner, "PopScale", "UIScale"), BANNER_POP_FROM)
	elseif banner.Visible then
		Fx.tween(banner, "leave", { Position = UDim2.new(UDim.new(BANNER_FROM_X, 0), home.Y) })
		task.delay(Motion.LeaveSeconds, function()
			banner.Visible = false
			banner.Position = home
		end)
	end
end

local function setLabel(parent: Instance?, name: string, text: string)
	local label = ClientState.find(parent, name, "TextLabel")
	if label then
		label.Text = text
	end
end

-- The copy that flies: the claimed proxy, else a fresh preview at the slot (or the scale).
local function copyFor(weigh: Weigh): Model?
	local copy = weigh.copy
	local template = _preview
	if copy == nil and template then
		copy = template:Clone()
		weigh.copy = copy -- the weigh owns it now: a setup that throws below still removes it
		local ref = ClientState.slotRef(weigh.slot)
		local soil, anchor = if ref then ref.soil else nil, if ref then ref.anchor else nil
		copy:ScaleTo(PumpkinLook.scaleFor(weigh.lbs))
		copy:PivotTo(
			if soil and anchor then PumpkinLook.slotPivot(soil, anchor) else landingCFrame()
		)
		copy.Parent = workspace:FindFirstChild("ClientFx")
	end
	if copy == nil then
		return nil
	end
	PumpkinLook.apply(copy, weigh.crop, weigh.mutation)
	PumpkinLook.setRosette(copy, weigh.lbs)
	local body = copy:FindFirstChild("Body")
	local mutation = weigh.mutation
	if mutation and body and body:IsA("BasePart") then
		local lightHex = mutation.lightHex
		if lightHex then
			local light = Instance.new("PointLight")
			light.Name = "MutationLight"
			light.Color = Color3.fromHex(lightHex)
			light.Range = Visual.MutationLightRange
			light.Brightness = Visual.MutationLightBrightness
			light.Parent = body
		end
		Fx.attach(mutation.fxKey, body, nil, Visual.ShowFxMaxRate)
	end
	return copy
end

-- The full moment -------------------------------------------------------------------------------

local function restoreCamera(run: Run)
	local camera = workspace.CurrentCamera
	camera.CFrame = run.saved
	camera.CameraType = Enum.CameraType.Custom
end

-- One step of a moment's exit, isolated: a failing step is reported and the others still run.
local function guarded(label: string, step: () -> ())
	local ok, err = pcall(step)
	if not ok then
		warn("WeighIn: " .. label .. " failed: " .. tostring(err))
	end
end

-- The moment's pieces leave. Cosmetic: each step is isolated, so one failure cannot block the rest.
local function cleanup(run: Run)
	guarded("show unhide", function()
		local shows = _shows
		for _, show in if shows then shows:GetChildren() else {} do
			unhide(show, run.disabled) -- a show whose pumpkin stands on the podium stays hidden
		end
	end)
	for _, item in { run.overlay, run.pin, run.copy, run.tag } :: { Instance? } do
		if item then
			item:Destroy()
		end
	end
	guarded("banners", function()
		for name in _banners do
			setBanner(name, false)
		end
	end)
	for _, element in { _skip, _hint } :: { GuiObject? } do
		if element then
			element.Visible = false
		end
	end
	guarded("purse", function()
		if not run.coinsFlown then
			Hud.releasePurse(PURSE_HOLDER)
		end
	end)
	guarded("chip", Hud.stepBack)
	ClientState.setHook(_frame, Attr.MomentKind, "")
end

-- The end that must always happen (B4: Custom on every exit path, including errors, skips and
-- respawn): the camera back to Custom, the full-screen skip layer gone, the run cleared and the
-- moment lock released, then the queue. Idempotent, and independent of cleanup succeeding.
local function done(run: Run)
	if run.closed then
		return
	end
	run.closed = true
	guarded("camera", function()
		restoreCamera(run)
	end)
	if _run == run then
		_run = nil
	end
	guarded("skip layer", function()
		if _skip then
			_skip.Visible = false
		end
		_frame.Visible = false
	end)
	ClientState.endMoment(MOMENT)
	guarded("queue", _afterFull)
end

-- Ends a full moment: cleanup once, then done at once (immediate) or after the camera's ease back.
-- Every call reaches done, so a respawn during the ease, the watchdog or the timeline's error path
-- still returns the camera even when an earlier call already started the end.
local function finish(run: Run, immediate: boolean)
	if not run.finished then
		run.finished = true
		run.returnAt = os.clock()
		guarded("cleanup", function()
			cleanup(run)
		end)
	end
	if immediate then
		done(run)
	else
		task.delay(Motion.EaseCamSeconds, done, run)
	end
end

local function waitUntil(run: Run, seconds: number): boolean
	while os.clock() - run.start < seconds do
		task.wait()
		if run.finished or run.skipped or _run ~= run then
			return false
		end
	end
	return not (run.finished or run.skipped) and _run == run
end

local function flyCoins(run: Run)
	if run.coinsFlown then
		return
	end
	run.coinsFlown = true
	Hud.revealPurse()
	local display = _display
	local from = if display then Fx.worldPoint(display.Position) else nil
	Fx.fly(from or Vector2.zero, Hud.purseIcon(), nil, W.CoinFlyCount, W.CoinFlySeconds, function()
		Hud.releasePurse(PURSE_HOLDER)
	end)
end

local function showRibbon(rung: Rung, more: number)
	local banner = _banners.RibbonBanner
	local ladder = RibbonLadder.rungAt(rung.ordinal)
	local icon = ClientState.find(banner, "RibbonIcon", "ImageLabel")
	if icon and ladder then
		icon.Image = ClientState.ribbonImage(ladder.ribbonId)
	end
	setLabel(banner, "TitleLabel", ClientState.copy("RibbonNew"))
	setLabel(
		banner,
		"DetailLabel",
		if more > 0
			then ClientState.copy("RibbonMore", { n = more })
			else ClientState.copy("RibbonDetail", { lbs = rung.lbs, coins = rung.bonus })
	)
	Fx.popIn(ClientState.find(banner, "PopScale", "UIScale"), BANNER_POP_FROM)
	Sfx.play("Ribbon")
end

-- The first weigh-in's White ribbon (A5, fix round 6). White is every weigh-in below the first rung
-- and not a rung, so no RibbonEarned names it: a first weigh-in that crosses no rung shows it here,
-- on the same banner, with the White rosette, RibbonFirst and RibbonFirstDetail.
local function showFirstRibbon()
	local banner = _banners.RibbonBanner
	local icon = ClientState.find(banner, "RibbonIcon", "ImageLabel")
	if icon then
		icon.Image = ClientState.ribbonImage(Content.Ribbons[1].id) -- the ladder's White row
	end
	setLabel(banner, "TitleLabel", ClientState.copy("RibbonFirst"))
	setLabel(banner, "DetailLabel", ClientState.copy("RibbonFirstDetail"))
	Fx.popIn(ClientState.find(banner, "PopScale", "UIScale"), BANNER_POP_FROM)
	Sfx.play("Ribbon")
end

-- One banner per new rung, RibbonGapSeconds apart, as many as fit before the return (A2: at most
-- MaxRibbonPops). When more rungs came than fit, the last pop that fits shows the top ribbon with
-- the "+N more ribbons" line. A first weigh-in that crosses no rung shows its White ribbon instead.
local function ribbonBanners(run: Run)
	local rungs = run.weigh.rungs
	if _banners.RibbonBanner == nil then
		return
	elseif #rungs == 0 then
		if run.weigh.first then
			setBanner("RibbonBanner", true)
			showFirstRibbon()
		end
		return
	end
	local window = W.ReturnAtSeconds - W.RibbonAtSeconds
	local most = math.max(W.MaxRibbonPops, 1) -- a cap below 1 would make math.clamp throw
	local fit = math.clamp(math.floor(window / W.RibbonGapSeconds), 1, most)
	setBanner("RibbonBanner", true)
	for index, rung in rungs do
		if
			index > 1 and not waitUntil(run, W.RibbonAtSeconds + (index - 1) * W.RibbonGapSeconds)
		then
			return
		end
		if index == fit and #rungs > fit then
			showRibbon(rungs[#rungs], #rungs - fit)
			return
		end
		showRibbon(rung, 0)
	end
end

local function cardBanner(weigh: Weigh)
	local crop = weigh.crop
	local mutation = weigh.mutation
	local look, title, detail = "plain", "", ""
	if mutation then
		look = mutation.id
		title = ClientState.copy(
			"CardMutation",
			{ look = mutation.displayName, crop = crop.displayName }
		)
		local key = if weigh.indexNew then "CardMutationNewDetail" else "CardMutationDetail"
		detail = ClientState.copy(key, { mult = mutation.multiplier })
	elseif weigh.rowCoins > 0 then
		title = ClientState.copy("CardRow", { crop = crop.displayName })
		detail = ClientState.copy("CardRowDetail", { coins = weigh.rowCoins })
	elseif weigh.indexNew and not weigh.first then
		title = ClientState.copy("CardNew", { crop = crop.displayName })
		detail = ClientState.copy("CardNewDetail")
	else
		return
	end
	local banner = _banners.CardBanner
	local portrait = ClientState.find(banner, "CardPortrait", "ImageLabel")
	if portrait then
		portrait.Image = ClientState.cropImage(crop.id, look)
	end
	setLabel(banner, "TitleLabel", title)
	setLabel(banner, "DetailLabel", detail)
	setBanner("CardBanner", true)
end

-- HostLineAtSeconds (1.4 s, #22): the host's line, so it has settled by the ribbon. The first
-- weigh-in's line tells the player they are in the weigh-off contest (Game Master decision 31) and
-- speaks at once (FairLife.hostTextNow), so no line gap can drop the contest's first word.
local function hostLine(run: Run)
	local weigh = run.weigh
	if weigh.first then
		local row = Content.Messages[Content.MessageIndex.FirstWeighIn]
		local text = ClientState.fill(row.text, { b = weigh.lbs })
		if text then
			FairLife.hostTextNow("FirstWeighIn", text)
		end
	elseif #weigh.rungs > 0 then
		local top = RibbonLadder.rungAt(weigh.rungs[#weigh.rungs].ordinal)
		local ribbon = if top then Content.RibbonById[top.ribbonId] else nil
		FairLife.say("Host", "HostRibbon", { ribbon = if ribbon then ribbon.displayName else "" })
	elseif weigh.best then
		FairLife.say("Host", "HostBest")
	end
end

-- 2.0 s: the tier ribbon pinned on, confetti, the banners and the plaque.
local function ribbonBeat(run: Run)
	local weigh = run.weigh
	local diameter = PumpkinLook.diameterOf(weigh.lbs)
	local copy = run.copy
	local body = if copy then copy:FindFirstChild("Body") else nil
	local template = _ribbonPin
	if template and body and body:IsA("BasePart") then
		local pin = template:Clone()
		pin.Adornee = body
		pin.StudsOffset = Vector3.new(0, PIN_UP * diameter, PIN_OUT * diameter)
		local image = ClientState.find(pin, "Image", "ImageLabel")
		if image then
			image.Image = ClientState.ribbonImage(RibbonLadder.tierFor(weigh.lbs).ribbonId)
			Fx.popIn(ClientState.find(image, "PopScale", "UIScale"), 0)
		end
		pin.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		run.pin = pin
	end
	Fx.burst(
		"Confetti",
		run.landing.Position + Vector3.new(0, diameter + CONFETTI_LIFT_STUDS, 0),
		W.ConfettiMax
	)
	task.spawn(ribbonBanners, run)
	if weigh.record or weigh.best then
		setLabel(
			_banners.Plaque,
			"PlaqueLabel",
			ClientState.copy(if weigh.record then "PlaqueRecord" else "PlaqueBest")
		)
		setBanner("Plaque", true)
		Sfx.play("Record")
		Sfx.playAt("Claps", platformTop(), { minGap = Balance.Sfx.ClapsMinGapSeconds })
		FairLife.cheer(if weigh.record then "Record" else "Best")
	end
	cardBanner(weigh)
end

-- The weigh-off rank this weigh-in shows (A3): the rank its ContestEntry set or raised, never on the
-- first weigh-in (it enters quietly); 0 shows nothing.
local function contestRank(weigh: Weigh): number
	return if weigh.first then 0 else weigh.rank
end

-- PlaceTagAtSeconds (2.0 s): the place tag drops from the display's bottom edge (ContestCard): the
-- medal with "{place} so far", or the entry ribbon outside the top three. instant (a skip) shows it at
-- rest, or ends a drop that is running.
local function placeTag(run: Run, instant: boolean)
	local rank = contestRank(run.weigh)
	local existing = run.tag
	if existing then
		if instant then
			ContestCard.settleTag(existing)
		end
		return
	elseif rank < 1 then
		return
	end
	local tag = ContestCard.placeTag(rank, instant)
	run.tag = tag
	if tag then
		ClientState.setHook(_frame, Attr.LastPlaceTag, ContestCard.tagKind(rank))
	end
end

-- The pumpkin went to the podium: the copy (and its pinned ribbon) go, the camera returns at
-- ReturnAtPlacedSeconds, LastHop names the place.
local function handOver(run: Run, rank: number)
	run.hopped = true
	run.returnSeconds = math.max(run.returnSeconds, W.ReturnAtPlacedSeconds)
	for _, item in { run.pin, run.copy } :: { Instance? } do
		if item then
			item:Destroy()
		end
	end
	run.pin, run.copy = nil, nil
	if rank >= 1 and rank <= PODIUM_PLACES then
		ClientState.setHook(_frame, Attr.LastHop, rank)
	end
end

-- PodiumHopAtSeconds (2.4 s): a top-three pumpkin hops from the scale onto its podium step (Podium
-- arcs it from the copy's pose; PodiumHop plays on landing). While a ceremony runs it waits for the
-- podium's re-fill instead (A3), and nothing goes when the podium does not take it (this weigh's own
-- entry only: a heavier harvest since replaced it).
local function hop(run: Run)
	local rank = contestRank(run.weigh)
	local copy = run.copy
	if run.hopped or copy == nil or rank < 1 or rank > PODIUM_PLACES or Podium.inCeremony() then
		return
	end
	if Podium.hopFrom(localPlayer.UserId, run.weigh.lbs, copy:GetPivot()) then
		handOver(run, rank)
	end
end

local function timeline(run: Run)
	if not waitUntil(run, W.LandAtSeconds) then
		return
	end
	Sfx.play("WeighThud")
	Fx.burst("ScaleDust", platformTop(), nil)
	Sfx.playAt("Claps", platformTop(), { minGap = Balance.Sfx.ClapsMinGapSeconds })
	FairLife.watch(platformTop())
	local sold = ClientState.sold()
	if _hint then
		_hint.Visible = sold >= W.SkipHintFromHarvest and sold <= W.SkipHintToHarvest
	end
	if not waitUntil(run, W.CountStartSeconds) then
		return
	end
	local template = _scaleCount
	if template and _display then
		local overlay = template:Clone()
		overlay.Adornee = _display
		setLabel(overlay, "NameLabel", localPlayer.DisplayName)
		setLabel(overlay, "KindLabel", kindName(run.weigh))
		run.weightLabel = ClientState.find(overlay, "WeightLabel", "TextLabel")
		setLabel(overlay, "WeightLabel", string.format(Content.Text.WeightLbs, "0"))
		overlay.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		run.overlay = overlay
	end
	if not waitUntil(run, W.HostLineAtSeconds) then
		return
	end
	hostLine(run)
	if not waitUntil(run, W.RibbonAtSeconds) then
		return
	end
	ribbonBeat(run)
	if not waitUntil(run, W.PlaceTagAtSeconds) then
		return
	end
	placeTag(run, false)
	if not waitUntil(run, W.PodiumHopAtSeconds) then
		return
	end
	hop(run)
	if not waitUntil(run, W.CoinsAtSeconds) then
		return
	end
	flyCoins(run)
	-- The return comes at the run's own time; a hop (or the re-fill) can move it later meanwhile.
	while waitUntil(run, run.returnSeconds) do
		if os.clock() - run.start >= run.returnSeconds then
			finish(run, false)
			return
		end
	end
end

-- The setup of a full moment, run under startFull's guard.
local function beginFull(weigh: Weigh)
	local camera = workspace.CurrentCamera
	local mark = _cameraMark
	local landing = landingCFrame()
	local copy = copyFor(weigh)
	local diameter = PumpkinLook.diameterOf(weigh.lbs)
	local pull = W.CameraBaseStuds + diameter * W.CameraPerDiameterStuds
	local centre = landing.Position
		+ Vector3.new(0, Visual.BodyHeightStuds / 2 * PumpkinLook.scaleFor(weigh.lbs), 0)
	local display = _display
	local focus = if display then (centre + display.Position) / 2 else centre
	local eye = if mark
		then mark.Position - mark.CFrame.LookVector * pull
		else camera.CFrame.Position
	local base = if copy then copy:GetPivot() else landing
	local offset = landing.Position - base.Position
	local run: Run = {
		weigh = weigh,
		start = os.clock(),
		copy = copy,
		base = base,
		landing = landing,
		arc = PumpkinLook.flightArcStuds(Vector3.new(offset.X, 0, offset.Z).Magnitude),
		camFrom = camera.CFrame,
		camTo = CFrame.lookAt(eye, focus),
		saved = camera.CFrame,
		ticks = math.min(W.MaxTicks, math.max(1, weigh.lbs)),
		ticksPlayed = 0,
		overlay = nil,
		weightLabel = nil,
		pin = nil,
		tag = nil,
		disabled = {},
		coinsFlown = false,
		hopped = false,
		returnSeconds = W.ReturnAtSeconds,
		returnAt = nil,
		skipped = false,
		finished = false,
		closed = false,
	}
	_run = run
	ClientState.beginMoment(MOMENT)
	Stall.close()
	Satchel.close()
	Hud.holdPurse(PURSE_HOLDER)
	Hud.stepAside()
	_count += 1
	ClientState.setHook(_frame, Attr.MomentKind, "Full")
	ClientState.setHook(_frame, Attr.MomentCount, _count)
	ClientState.setHook(_frame, Attr.LastRibbons, #weigh.rungs)
	ClientState.setHook(_frame, Attr.LastPlaceTag, 0)
	ClientState.setHook(_frame, Attr.LastHop, 0)
	_frame.Visible = true
	if _skip then
		_skip.Visible = true
	end
	local shows = _shows
	for _, show in if shows then shows:GetChildren() else {} do
		setHidden(show, true, run.disabled)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	Sfx.play("Harvest")
	if weigh.mutation then
		Sfx.play(weigh.mutation.soundKey)
	end
	local ref = ClientState.slotRef(weigh.slot)
	if ref and ref.soil then
		local soilTop = ref.soil.Position + Vector3.new(0, ref.soil.Size.Y / 2, 0)
		Fx.burst("DirtPuff", soilTop, nil)
		Fx.burst("LeafBurst", soilTop, nil)
	end
	task.spawn(function()
		local ok, err = pcall(timeline, run)
		if not ok then
			warn("WeighIn: the weigh-in stopped early: " .. tostring(err))
			finish(run, true)
		end
	end)
end

-- One full moment at a time: a start while one runs (a queued start racing a fresh harvest) returns
-- false, and WeighQueue puts it back at the front of its queue. A setup that throws ends at once, so
-- nothing it changed (the camera, the lock, the skip layer, the purse, the chip, the copy) stays
-- behind, and the queue moves on.
function WeighIn.startFull(weigh: Weigh): boolean
	if _run ~= nil then
		return false
	end
	local ok, err = pcall(beginFull, weigh)
	if not ok then
		warn("WeighIn: the weigh-in could not start: " .. tostring(err))
		local started = _run
		if started then
			finish(started, true) -- its moment began and ended at once; done() moved the queue on
			return true -- consumed: WeighQueue must not queue this weigh again
		end
		-- It threw before the moment began: the copy (the claimed proxy or a fresh one) never
		-- flew, and the owner's show, hidden while its proxy stood in the plot, shows as it does
		-- for everyone. done() never runs for it, so the weigh-ins queued behind it start here.
		local copy = weigh.copy
		if copy then
			copy:Destroy()
		end
		local own = ownShow()
		if own then
			unhide(own, nil)
		end
		guarded("queue", _afterFull)
	end
	return true
end

-- Public ----------------------------------------------------------------------------------------

-- WeighQueue registers the queue step that runs after every full moment (and after a start that
-- failed before its moment began).
function WeighIn.setAfterFull(callback: () -> ())
	_afterFull = callback
end

function WeighIn.running(): boolean
	return _run ~= nil
end

-- The server's landing pose on the scale (a quick copy flies toward it).
function WeighIn.landingCFrame(): CFrame
	return landingCFrame()
end

-- A quick weigh-in (WeighQueue) counts in the same hooks as a full one: MomentCount and
-- LastRibbons, and MomentKind "Quick" for WeighIn.QuickSeconds unless a full moment holds it.
function WeighIn.noteQuick(rungs: number)
	_count += 1
	ClientState.setHook(_frame, Attr.MomentCount, _count)
	ClientState.setHook(_frame, Attr.LastRibbons, rungs)
	if _run == nil then
		ClientState.setHook(_frame, Attr.MomentKind, "Quick")
		task.delay(W.QuickSeconds, function()
			if _run == nil then
				ClientState.setHook(_frame, Attr.MomentKind, "")
			end
		end)
	end
end

-- A quick weigh-in hides the owner's show locally while its copy flies, for seconds (it stays
-- hidden once the podium took its pumpkin).
function WeighIn.hideOwnShow(seconds: number)
	local own = ownShow()
	if own then
		setHidden(own, true, nil)
		task.delay(seconds, unhide, own, nil)
	end
end

-- Every frame: the flight, the landing bounce, the camera, the count and its ticks.
function WeighIn.onRender()
	local now = os.clock()
	local run = _run
	if run == nil then
		return
	end
	local t = now - run.start
	if t > run.returnSeconds + Motion.EaseCamSeconds + WATCHDOG_SLACK_SECONDS then
		warn("WeighIn: a weigh-in outlived its return; it was closed")
		finish(run, true)
		return
	end
	-- The podium took this pumpkin from the scale while the moment still runs (the ceremony row,
	-- the re-fill, or a pop-on before this moment began): the copy goes the moment the podium owns
	-- the show, so the pumpkin is in one place at a time.
	local own = if run.copy and not run.hopped and not run.finished then ownShow() else nil
	if own and Podium.ownsShow(own) and own:GetAttribute(Attr.Lbs) == run.weigh.lbs then
		handOver(run, contestRank(run.weigh))
	end
	local copy = run.copy
	if copy and not run.finished then
		local alpha = math.clamp(t / Visual.FlightSeconds, 0, 1)
		local lift = ARC_SHAPE * alpha * (1 - alpha) * run.arc
		local since = t - W.LandAtSeconds
		if since > 0 and since < BOUNCE_SECONDS then
			lift += math.sin(since / BOUNCE_SECONDS * math.pi) * BOUNCE_STUDS
		end
		copy:PivotTo(run.base:Lerp(run.landing, alpha) + Vector3.new(0, lift, 0))
	end
	local camera = workspace.CurrentCamera
	local returnAt = run.returnAt
	if returnAt then
		camera.CFrame = run.camTo:Lerp(run.saved, ease((now - returnAt) / Motion.EaseCamSeconds))
	else
		camera.CFrame = run.camFrom:Lerp(run.camTo, ease(t / Motion.EaseCamSeconds))
	end
	local label = run.weightLabel
	if label and not run.finished then
		local share = math.clamp((t - W.CountStartSeconds) / W.CountSeconds, 0, 1)
		local shown = math.floor(run.weigh.lbs * share)
		label.Text = string.format(Content.Text.WeightLbs, ClientState.formatWhole(shown))
		while run.ticksPlayed < run.ticks and share >= run.ticksPlayed / run.ticks do
			run.ticksPlayed += 1
			local ramp = W.TickSpeedFrom
				+ (W.TickSpeedTo - W.TickSpeedFrom) * (run.ticksPlayed / run.ticks)
			Sfx.play("WeighTick", { speed = ramp / Balance.Audio.WeighTick.speed, noJitter = true })
		end
	end
end

-- Init ------------------------------------------------------------------------------------------

-- Every client: dust, claps and watching fairgoers when a show lands (the owner's own full
-- moment plays its own landing); during the owner's full moment every show is hidden locally.
local function watchShows(folder: Instance)
	_shows = folder
	folder.ChildAdded:Connect(function(show: Instance)
		local run = _run
		if run then
			setHidden(show, true, run.disabled)
		end
		local landAt = ClientState.finite(show:GetAttribute(Attr.LandAt))
		if landAt == nil then
			return
		end
		local owner = show:GetAttribute(Attr.OwnerUserId)
		task.delay(math.max(0, landAt - ClientState.serverNow()), function()
			if show.Parent == nil or (owner == localPlayer.UserId and _run ~= nil) then
				return
			end
			Fx.burst("ScaleDust", platformTop(), nil)
			Sfx.playAt("Claps", platformTop(), { minGap = Balance.Sfx.ClapsMinGapSeconds })
			FairLife.watch(platformTop())
		end)
	end)
end

function WeighIn.init(gui: ScreenGui)
	_frame = ClientState.need(gui, "WeighIn", "Frame")
	_frame.Visible = false
	_skip = ClientState.find(_frame, "SkipButton", "GuiButton")
	_hint = ClientState.find(_frame, "SkipHint", "GuiObject")
	for _, name in { "RibbonBanner", "CardBanner", "Plaque" } do
		local banner = ClientState.find(_frame, name, "GuiObject")
		if banner then
			_banners[name] = banner
			_homes[banner] = banner.Position
			banner.Visible = false
		end
	end
	if _hint then
		_hint.Visible = false
		if _hint:IsA("TextLabel") then
			_hint.Text = ClientState.copy("WeighSkip")
		end
	end
	if _skip then
		_skip.Visible = false
		-- A tap pops the remaining ribbons at once (one Ribbon sound; a first weigh-in's White
		-- ribbon too, unless it shows already), pops the place tag and hands a top-three pumpkin to
		-- the podium (A3), flies the coins, returns.
		_skip.Activated:Connect(function()
			local run = _run
			if run == nil or run.finished or run.skipped then
				return
			end
			run.skipped = true
			local rungs = run.weigh.rungs
			if #rungs > 0 then
				local banner = _banners.RibbonBanner
				if banner and not banner.Visible then
					setBanner("RibbonBanner", true)
				end
				showRibbon(rungs[#rungs], #rungs - 1)
			elseif run.weigh.first then
				local banner = _banners.RibbonBanner
				if banner and not banner.Visible then
					setBanner("RibbonBanner", true)
					showFirstRibbon()
				end
			end
			placeTag(run, true)
			hop(run)
			flyCoins(run)
			task.delay(W.CoinFlySeconds, finish, run, false)
		end)
	end
	ClientState.setHook(_frame, Attr.MomentKind, "")
	ClientState.setHook(_frame, Attr.MomentCount, 0)
	ClientState.setHook(_frame, Attr.LastRibbons, 0)
	ClientState.setHook(_frame, Attr.LastPlaceTag, 0)
	ClientState.setHook(_frame, Attr.LastHop, 0)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = ClientState.find(assets, "Ui", "Folder")
	_preview = ClientState.find(assets, "PumpkinPreview", "Model")
	_scaleCount = ClientState.find(ui, "ScaleCount", "SurfaceGui")
	_ribbonPin = ClientState.find(ui, "RibbonPin", "BillboardGui")
	_platform = ClientState.mapPart({ "Hub", "WeighStage", "ScalePlatform" })
	_display = ClientState.mapPart({ "Hub", "WeighStage", "ScaleDisplay" })
	_cameraMark = ClientState.mapPart({ "Hub", "WeighStage", "WeighCameraMark" })
	localPlayer.CharacterAdded:Connect(function()
		local run = _run
		if run then
			finish(run, true) -- a respawn ends the moment at once; the camera goes back to Custom
		elseif workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable then
			-- only WeighIn scripts this camera, so Scriptable with no moment running is a leftover
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		end
	end)
	task.spawn(function()
		watchShows(workspace:WaitForChild("Runtime"):WaitForChild("ScaleShow"))
	end)
end

return WeighIn
