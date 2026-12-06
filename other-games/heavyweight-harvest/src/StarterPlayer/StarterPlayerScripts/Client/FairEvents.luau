--!strict
-- FairEvents: the fair evenings on the client (architecture-v2-drop4 A3, Clarity fix 3, Scripts
-- Detail; experience handoff 1.1 and 8.2). It reads SeasonService's FairEvent, FairEventEndsAt,
-- FairEventNext and FairEventNextAt (ReplicatedStorage) against the season clock and never decides
-- anything: an evening only shifts which look comes up at the weigh-in, on the server.
-- - The event chip (HudGui.EventChip; Hud places it under the top row): the evening's picture,
--   tint, name and "12:34 left", or in the last Season.EventPreviewSeconds before one, the next
--   evening with "Starts in 1:59"; written once a second on change. It shows from
--   Season.EventChipMinPumpkinsSold weigh-ins and steps aside while a full moment runs, while the
--   moment slot is used (MomentGui.PrizeBanner or ContestCard), while the satchel shows Treats
--   (nothing season-related beside a Robux price) and while any panel is open (handoff 1.1's
--   proposal: the satchel and the face picker cover it). It pops in and leaves; a tap (UiTap and a
--   bump: ButtonFeel skips it) opens the satchel on Season and scrolls to the evenings.
-- - An evening starting while the player is here: its sound (the row's soundKey) and the host's
--   line at the stage. Its sky, client-local, from boot too: the EventGrade ColorCorrectionEffect
--   tinted toward the row's tintHex by its tintStrength (eased in and out over
--   Motion.FloatSeconds), and per evening (SKY): motes near the camera (an Assets.Fx template at
--   MOTES_MAX_RATE a second, on a Workspace.Terrain attachment), the Harvest Moon
--   (Assets.Ui.MoonBillboard on a Terrain attachment MOON_FLAT_STUDS along the bearing from the
--   weigh-in camera mark to the countryside windmill, MOON_RISE_DEGREES up, faded in and out), or
--   Lantern Night's lantern boost (FairLife).
-- Test hooks: HudGui.EventChip EventKind (the FairEvents id shown, "" = none) and LeftSeconds;
-- Workspace.ClientFx SkyKind (the evening whose sky is up, "" = none).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Satchel = require(script.Parent.Satchel)
local SeasonPage = require(script.Parent.SeasonPage)
local Sfx = require(script.Parent.Sfx)

type FairEvent = Content.FairEvent
-- What an evening adds to the sky besides its tint: motes (an Assets.Fx key), the moon, the
-- lanterns.
type Sky = { motes: string?, moon: boolean?, lanterns: boolean? }

local Tuning = Balance.Season
local Motion = Balance.Motion
local Attr = Content.Attributes
local Section = ClientState.Section

-- A3's sky per FairEvents id; an evening not listed tints only.
local SKY: { [string]: Sky } = {
	goldenhour = { motes = "GoldSparkle" },
	firstfrost = { motes = "FrostFlecks" },
	harvestmoon = { moon = true },
	lanternnight = { lanterns = true },
}
local TREATS_TAB = "Treats"
local SEASON_TAB = "Season"
local EVENINGS_SECTION = "Evenings" -- the Season page's section a chip tap scrolls to
local CHIP_POP_FROM = 0.7 -- handoff 1.1: the chip pops in from this PopScale ...
local CHIP_LEAVE_TO = 0.85 -- ... and leaves to this
local CHIP_TAP_PEAK = 1.06
local GRADE_NAME = "EventGrade" -- the client-local ColorCorrectionEffect under Lighting
local NO_TINT = Color3.new(1, 1, 1)
local MOTES_MAX_RATE = 3 -- A3: at most 3 motes a second, all emitters together
local MOTES_AHEAD_STUDS = 10 -- the motes come from this far in front of the camera
local MOON_FLAT_STUDS = 700 -- handoff 8.2: the moon stands 700 studs out along the bearing ...
local MOON_RISE_DEGREES = 8.5 -- ... 8.5 degrees up, over the windmill in the weigh-in shot
local MOON_MARK_PATH = { "Hub", "WeighStage", "WeighCameraMark" }
local MOON_BEARING_PATH = { "Countryside", "Middle", "Windmill" }
local MOON_ATTACHMENT = "HarvestMoon"
local MOTES_ATTACHMENT = "EveningMotes"

local FairEvents = {}

local _chip: GuiButton? = nil
local _chipPop: UIScale? = nil
local _chipIcon: ImageLabel? = nil
local _chipAccent: GuiObject? = nil
local _chipName: TextLabel? = nil
local _chipTime: TextLabel? = nil
local _chipToken = 0
local _chipShown = false
local _clientFx: Instance? = nil
local _banner: GuiObject? = nil -- MomentGui.PrizeBanner and ContestCard: the moment slot
local _card: GuiObject? = nil
local _lastEvent: number? = nil -- FairEvent last seen (nil before the first read: no start beat)
local _grade: ColorCorrectionEffect? = nil
local _gradeTween: Tween? = nil
local _skyKind = "" -- the evening whose sky is up
local _motes: Attachment? = nil
local _moon: Attachment? = nil
local _moonGui: BillboardGui? = nil
local _moonHalo = 1 -- the halo's authored BackgroundTransparency

-- The chip ------------------------------------------------------------------------------------

-- What the chip names now: the evening running (until its end) or, in the last
-- Season.EventPreviewSeconds before one, the next; nil when neither. Season clock.
local function chipEvent(): (FairEvent?, boolean, number)
	local season = ClientState.season()
	local now = ClientState.seasonNow()
	if season.event > 0 and season.eventEndsAt > now then
		return Content.FairEvents[season.event], true, season.eventEndsAt - now
	end
	local untilNext = season.nextEventAt - now
	if season.event == 0 and season.nextEvent > 0 and untilNext > 0 then
		if untilNext <= Tuning.EventPreviewSeconds then
			return Content.FairEvents[season.nextEvent], false, untilNext
		end
	end
	return nil, false, 0
end

-- The chip steps aside: a full moment, the moment slot in use, Treats, any open panel.
local function chipAside(): boolean
	local banner, card = _banner, _card
	return ClientState.momentRunning()
		or (banner ~= nil and banner.Visible)
		or (card ~= nil and card.Visible)
		or Satchel.currentTab() == TREATS_TAB
		or ClientState.openPanelName() ~= nil
end

local function setChipShown(on: boolean)
	local chip = _chip
	if chip == nil or on == _chipShown then
		return
	end
	_chipShown = on
	_chipToken += 1
	local token = _chipToken
	local pop = _chipPop
	if on then
		chip.Visible = true
		Fx.popIn(pop, CHIP_POP_FROM)
		return
	end
	if pop == nil then
		chip.Visible = false
		return
	end
	Fx.tween(pop, "leave", { Scale = CHIP_LEAVE_TO })
	task.delay(Motion.LeaveSeconds, function()
		if _chipToken == token then
			chip.Visible = false
			pop.Scale = 1
		end
	end)
end

-- Written once a second and on a change, only where something changed.
local function renderChip()
	local chip = _chip
	if chip == nil then
		return
	end
	local event, running, left = chipEvent()
	local seconds = math.max(0, math.ceil(left))
	ClientState.setHook(chip, Attr.EventKind, if event then event.id else "")
	ClientState.setHook(chip, Attr.LeftSeconds, if event then seconds else 0)
	if event then
		ClientState.setPicture(_chipIcon, ClientState.itemKey(event.portrait))
		local accent = _chipAccent
		local tint = Color3.fromHex(event.tintHex)
		if accent and accent.BackgroundColor3 ~= tint then
			accent.BackgroundColor3 = tint
		end
		local name, time = _chipName, _chipTime
		if name and name.Text ~= event.displayName then
			name.Text = event.displayName
		end
		local words = ClientState.copy(
			if running then "EventLeft" else "EventSoon",
			{ time = ClientState.formatClock(seconds) }
		)
		if time and time.Text ~= words then
			time.Text = words
		end
	end
	local sold = ClientState.sold() >= Tuning.EventChipMinPumpkinsSold
	setChipShown(event ~= nil and sold and not chipAside())
end

-- A tap: UiTap and a bump, the satchel on Season, then (once its pop has settled, since scrolling
-- is in drawn pixels) the page at the evenings.
local function tapChip()
	Sfx.play("UiTap")
	Fx.bump(_chipPop, CHIP_TAP_PEAK)
	Satchel.open(SEASON_TAB, 0)
	task.delay(Motion.PopSeconds + Motion.SettleSeconds, function()
		if Satchel.currentTab() == SEASON_TAB then
			SeasonPage.scrollTo(EVENINGS_SECTION)
		end
	end)
end

-- The sky ---------------------------------------------------------------------------------------

local function grade(): ColorCorrectionEffect
	local existing = _grade
	if existing then
		return existing
	end
	local effect = Instance.new("ColorCorrectionEffect")
	effect.Name = GRADE_NAME
	effect.TintColor = NO_TINT
	effect.Parent = Lighting
	_grade = effect
	return effect
end

local function tintTo(color: Color3)
	local running = _gradeTween
	if running then
		running:Cancel()
	end
	local info = Fx.info("easeCam", Motion.FloatSeconds) -- Sine InOut once
	local tween = TweenService:Create(grade(), info, { TintColor = color })
	tween:Play()
	_gradeTween = tween
end

-- The moon's place: MOON_FLAT_STUDS from the weigh-in camera mark along its flat bearing to the
-- windmill, MOON_RISE_DEGREES up (handoff 8.2); nil while either piece is missing.
local function moonPoint(): Vector3?
	local mark = ClientState.mapPart(MOON_MARK_PATH)
	local found = ClientState.mapChild(MOON_BEARING_PATH)
	local windmill = if found and found:IsA("Model") then found else nil
	if mark == nil or windmill == nil then
		return nil
	end
	local boxCFrame = windmill:GetBoundingBox()
	local flat = (boxCFrame.Position - mark.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude <= 0 then
		return nil
	end
	local rise = MOON_FLAT_STUDS * math.tan(math.rad(MOON_RISE_DEGREES))
	return mark.Position + flat.Unit * MOON_FLAT_STUDS + Vector3.new(0, rise, 0)
end

local function fadeMoon(gui: BillboardGui, shown: boolean)
	local info = Fx.info("easeCam", Motion.FloatSeconds)
	local moon = ClientState.find(gui, "Moon", "ImageLabel")
	local halo = ClientState.find(gui, "Halo", "GuiObject")
	if moon then
		TweenService:Create(moon, info, { ImageTransparency = if shown then 0 else 1 }):Play()
	end
	if halo then
		local goal = if shown then _moonHalo else 1
		TweenService:Create(halo, info, { BackgroundTransparency = goal }):Play()
	end
end

local function showMoon()
	if _moon ~= nil then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = ClientState.find(assets, "Ui", "Folder")
	local template = ClientState.find(ui, "MoonBillboard", "BillboardGui")
	local point = moonPoint()
	if template == nil or point == nil then
		return -- S4 is a SHOULD: the tint carries the evening without it
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = MOON_ATTACHMENT
	attachment.Position = point -- Terrain sits at the origin unrotated: this is the world point
	attachment.Parent = workspace.Terrain
	local gui: BillboardGui = template:Clone()
	gui.Adornee = attachment
	local moon = ClientState.find(gui, "Moon", "ImageLabel")
	ClientState.setPicture(moon, ClientState.itemKey("Moon"))
	local halo = ClientState.find(gui, "Halo", "GuiObject")
	if halo then
		_moonHalo = halo.BackgroundTransparency
		halo.BackgroundTransparency = 1
	end
	if moon then
		moon.ImageTransparency = 1
	end
	gui.Parent = attachment
	_moon, _moonGui = attachment, gui
	fadeMoon(gui, true)
end

local function hideMoon()
	local attachment, gui = _moon, _moonGui
	_moon, _moonGui = nil, nil
	if attachment == nil or gui == nil then
		return
	end
	fadeMoon(gui, false)
	task.delay(Motion.FloatSeconds, attachment.Destroy, attachment)
end

-- The evening's sky (or none): the tint, then the motes, the moon or the lanterns.
local function setSky(event: FairEvent?)
	local kind = if event then event.id else ""
	if kind == _skyKind then
		return
	end
	_skyKind = kind
	local fx = _clientFx
	if fx then
		ClientState.setHook(fx, Attr.SkyKind, kind)
	end
	tintTo(
		if event then NO_TINT:Lerp(Color3.fromHex(event.tintHex), event.tintStrength) else NO_TINT
	)
	local sky = if event then SKY[event.id] else nil
	Fx.release(_motes)
	_motes = nil
	local motes = if sky then sky.motes else nil
	if motes then
		local attachment = Fx.attach(motes, workspace.Terrain, nil, MOTES_MAX_RATE)
		if attachment then
			attachment.Name = MOTES_ATTACHMENT
			_motes = attachment
		end
	end
	if sky and sky.moon then
		showMoon()
	else
		hideMoon()
	end
	FairLife.lanternBoost(sky ~= nil and sky.lanterns == true)
end

-- Section Season: an evening starting here (not at boot) plays its sound (once the chip would show:
-- the first minute stays Drop 3's) and the host's line; the sky follows the running evening.
local function onSeason()
	local season = ClientState.season()
	local event = Content.FairEvents[season.event]
	local previous = _lastEvent
	_lastEvent = season.event
	if previous == 0 and event then
		if ClientState.sold() >= Tuning.EventChipMinPumpkinsSold then
			Sfx.play(event.soundKey)
		end
		FairLife.stageLine(event.lineKey)
	end
	setSky(event)
	renderChip()
end

-- Loops and init --------------------------------------------------------------------------------

-- Every frame: the motes stay MOTES_AHEAD_STUDS in front of the camera.
function FairEvents.onRender()
	local motes = _motes
	if motes then
		local camera = workspace.CurrentCamera
		motes.WorldPosition = camera.CFrame.Position + camera.CFrame.LookVector * MOTES_AHEAD_STUDS
	end
end

-- Once per server second: the chip's countdown and its place.
function FairEvents.onSecond()
	renderChip()
end

function FairEvents.init(hud: ScreenGui, clientFx: Instance)
	_clientFx = clientFx
	ClientState.setHook(clientFx, Attr.SkyKind, "")
	local chip: GuiButton? = ClientState.find(hud, "EventChip", "GuiButton")
	_chip = chip
	if chip then
		chip.Visible = false
		_chipPop = ClientState.find(chip, "PopScale", "UIScale")
		_chipIcon = ClientState.find(chip, "Icon", "ImageLabel")
		_chipAccent = ClientState.find(chip, "Accent", "GuiObject")
		_chipName = ClientState.find(chip, "NameLabel", "TextLabel")
		_chipTime = ClientState.find(chip, "TimeLabel", "TextLabel")
		ClientState.setHook(chip, Attr.EventKind, "")
		ClientState.setHook(chip, Attr.LeftSeconds, 0)
		chip.Activated:Connect(tapChip)
	end
	local moment = ClientState.guis().MomentGui
	_banner = ClientState.find(moment, "PrizeBanner", "GuiObject")
	_card = ClientState.find(moment, "ContestCard", "GuiObject")
	ClientState.on(Section.Season, onSeason)
	for _, section in { Section.Sold, Section.Moment, Section.Panel } do
		ClientState.on(section, renderChip)
	end
	onSeason()
end

return FairEvents
