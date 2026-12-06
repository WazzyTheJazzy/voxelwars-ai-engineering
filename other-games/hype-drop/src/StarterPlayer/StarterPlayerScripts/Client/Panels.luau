--!strict
-- Panels: the six panels (architecture.md A:578-582 and the UI Brief A:1112-1134; revision 3 A1
-- #12; luau-scripter run 5): GearPanel, VenuePanel, StylePanel, StorePanel, SettingsPanel and
-- CalibratePanel. It is the only ClientState.setPanel caller; everyone else asks through
-- ClientState.requestPanel (the GoalChip, GEAR, the left column, Settings, the G key), which opens
-- that panel, or closes it when it is the open one. One panel at a time: it opens with PanelOpen and
-- Motion.Settle from Ui.PopFromScale and closes with PanelClose and Motion.Leave (no scale under
-- Reduced Motion). Every buy, booking, glow and setting goes through ClientState's intents, which
-- send only what the server would accept; nothing here fires a remote.
-- - GearPanel: List.Row_<id> per Content.Gear row (a RowTemplate clone): its GearPreview icon,
--   name, effect words, "LV n / cap" with its bar, the next level's price and ADD
--   (ClientState.buyGear; CantAfford when refused). A row sold from a later venue shows
--   "At the <venue>", a row at the venue's level cap "ON STAGE".
-- - VenuePanel: the current and next venue, Fans against the next venue's need, one icon per
--   unlocked gear (a check when on stage), what the next venue brings, KeepNote, and BOOK (active
--   only while the server would accept Venue_Book; the panel closes when VenueBooked confirms it).
-- - StylePanel: List.Row_<id> per Content.Glows row: swatch, name, and a lock line ("🏆 1",
--   "Day 3", the venue, "VIP") or SELECT (ClientState.selectGlow); the worn glow shows a check.
-- - StorePanel: List.Row_<Key> only for Products rows with a real id (none until the pricing gate
--   closes, so EmptyLabel shows): name, blurb, the Price_<Key> price and BUY, which only prompts
--   (MarketplaceService); the server grants in ProcessReceipt. An owned pass shows "Owned ✓".
-- - SettingsPanel: every row through ClientState.requestSetting; HOLD holds CameraRig's lineup while
--   pressed (the panel steps aside meanwhile); CALIBRATE opens CalibratePanel; INVITE shows only
--   when SocialService:CanSendGameInviteAsync allows it.
-- - CalibratePanel (A:578-582): while it is open MusicSync goes quiet and plays Calibration.Clicks
--   clicks at Calibration.Bpm, and BeatInput hands every tap here. A tap counts for its nearest
--   click (within half a period, once per click), the first Calibration.DiscardFirst are dropped,
--   and the mean offset becomes the nearest audioOffset index (RhythmMath.offsetIndexFor). APPLY
--   requests it and returns to Settings; a tap after a run starts another. Closing it, however it
--   closes, clears the sink and ends the quiet.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local BeatInput = require(script.Parent.BeatInput)
local CameraRig = require(script.Parent.CameraRig)
local ClientState = require(script.Parent.ClientState)
local MusicSync = require(script.Parent.MusicSync)
local Sfx = require(script.Parent.Sfx)

type GearRow = Content.Gear
type Glow = Content.Glow
type Setting = Content.Setting

type GearEntry = {
	index: number,
	row: GearRow,
	icon: ViewportFrame,
	iconReady: boolean,
	levelLabel: TextLabel,
	levelBar: GuiObject,
	levelFill: GuiObject,
	status: TextLabel,
	cost: TextLabel,
	buy: TextButton,
}
type CheckEntry = {
	row: GearRow,
	cell: GuiObject,
	icon: ViewportFrame,
	iconReady: boolean,
	check: GuiObject,
}
type VenueRefs = {
	current: TextLabel,
	nextLabel: TextLabel,
	fansFill: GuiObject,
	fansLabel: TextLabel,
	checks: { CheckEntry },
	unlockList: GuiObject,
	unlocks: { [string]: TextLabel },
	book: TextButton,
}
type GlowEntry = { glow: Glow, lock: TextLabel, select: TextButton }
type StoreEntry = { key: string, isPass: boolean, id: number, price: TextLabel, buy: TextButton }
type Choice = { key: string, value: number, button: TextButton }
type Toggle = { key: string, button: TextButton }
type Stepper = { key: string, down: TextButton, up: TextButton, label: TextLabel }
type CalibrateRefs = { result: TextLabel, apply: TextButton }

local Ui = Balance.Ui
local Motion = Balance.Motion
local Calibration = Balance.Calibration
local Section = ClientState.Section
local Keys = ClientState.SettingKeys

local GEAR_PANEL = "GearPanel"
local VENUE_PANEL = "VenuePanel"
local STYLE_PANEL = "StylePanel"
local STORE_PANEL = "StorePanel"
local SETTINGS_PANEL = "SettingsPanel"
local CALIBRATE_PANEL = "CalibratePanel"
local PANEL_NAMES =
	{ GEAR_PANEL, VENUE_PANEL, STYLE_PANEL, STORE_PANEL, SETTINGS_PANEL, CALIBRATE_PANEL }
local ROW_TEMPLATE = "RowTemplate"
local ROW_PREFIX = "Row_"
local POP_SCALE = "PopScale"
local STROKE_NAME = "Stroke"
local PREVIEW_NAME = "Preview"
local ICON_CAMERA = "IconCamera"
local SETTING_KEY = "SettingKey" -- SettingsPanel rows: their Content.Settings key
local VALUE_ATTRIBUTE = "Value" -- SettingsPanel option buttons: the value they pick
local MESSAGE_VENUE_BOOKED = "VenueBooked"
local UNLOCK_BOSS = "boss" -- Content.Glows unlockKind values
local UNLOCK_STREAK = "streak"
local UNLOCK_VENUE = "venue"
local UNLOCK_PASS = "pass"
local NEAREST_CLICK = 0.5 -- a calibration tap counts for a click within half a period of it
-- SettingsPanel.List rows (run 3's tree) and their controls.
local CHOICE_ROWS: { [string]: string } = {
	ReducedMotionRow = "ReducedMotionButtons",
	EffectsRow = "EffectsButtons",
}
local TOGGLE_ROWS: { [string]: string } = {
	CameraKickRow = "CameraKickToggle",
	BeatHelperRow = "BeatHelperToggle",
	BeatClickRow = "BeatClickToggle",
}
local STEPPER_ROWS: { [string]: string } = {
	MusicRow = "Music",
	SfxRow = "Sfx",
	OffsetRow = "Offset",
}
-- VenuePanel.UnlockList lines, top to bottom: the Cheers multiplier, the level cap, the new gear,
-- the crowd.
local UNLOCK_LINES = { "mult", "cap", "gear", "crowd" }
-- The sections whose attributes change what the open panel shows; it refreshes on the next frame.
local WATCHED = {
	Section.Data,
	Section.Booth,
	Section.Economy,
	Section.Venue,
	Section.Gear,
	Section.Style,
	Section.Pass,
	Section.Price,
	Section.Settings,
	Section.Motion,
}

local GOLD = ClientState.color("PerfectGold")
local TEXT = ClientState.color(Ui.TextColor)
local STROKE = ClientState.color(Ui.GlassStroke)

local Panels = {}

local _player: Player? = nil
local _panels: { [string]: Frame } = {}
local _panelTokens: { [Frame]: number } = {}
local _scrolls: { [Frame]: Vector2 } = {} -- each panel List's scroll position when it last closed
local _restoring: { [Frame]: boolean } = {} -- a List follows its kept position while it pops in
local _dirty = false -- a watched section changed: the open panel refreshes on the next frame
local _gearRows: { GearEntry } = {}
local _venue: VenueRefs? = nil
local _glowRows: { GlowEntry } = {}
local _storeRows: { StoreEntry } = {}
local _choices: { Choice } = {}
local _toggles: { Toggle } = {}
local _steppers: { Stepper } = {}
local _inviteRow: GuiObject? = nil
local _calibrate: CalibrateRefs? = nil
local _lineupHeld = false
local _runActive = false -- a calibration run's clicks are playing or awaited
local _runStart = 0 -- the server time of the run's first click
local _clicks: { number } = {} -- the server times the run's clicks played
local _tapped: { [number]: boolean } = {} -- clicks that already have their tap
local _tapsCounted = 0
local _offsets: { number } = {} -- seconds from click to tap, after the discarded first taps
local _result: number? = nil -- the audioOffset index the last run found

-- Helpers -------------------------------------------------------------------------------------------

local function markDirty()
	_dirty = true
end

-- The product of the UIScale factors from object up to its ScreenGui. A panel tweens its PopScale
-- from Ui.PopFromScale to 1 on open (and back on close): Absolute* sizes carry that factor, while
-- CanvasSize and CanvasPosition are in the List's own unscaled units.
local function scaleFactor(object: Instance): number
	local factor = 1
	local current: Instance? = object
	while current and not current:IsA("LayerCollector") do
		local uiScale = current:FindFirstChildOfClass("UIScale")
		if uiScale then
			factor *= uiScale.Scale
		end
		current = current.Parent
	end
	return factor
end

-- A panel's List scrolls over all of its rows: its canvas follows the UIListLayout's
-- AbsoluteContentSize (plus the List's own UIPadding, if it ever gets one). AutomaticCanvasSize
-- undercounts rows sized by a UIAspectRatioConstraint (Gear came out 648 of 1840 px), so it is
-- turned off and the canvas is set here whenever the content height changes (rows cloned, a row
-- shown or hidden, a new screen size). The measured height is divided by the UIScale factor above
-- the List, so the canvas keeps its full height while PopScale tweens and a list scrolled to its
-- end is not clamped on close or reopen. An offset is whole pixels, so the height rounds up: a
-- fraction cut off would leave the last row's bottom edge out of reach.
local function fitCanvas(list: ScrollingFrame)
	local layout: UIListLayout = ClientState.need(list, "Layout", "UIListLayout")
	list.AutomaticCanvasSize = Enum.AutomaticSize.None
	local function fit()
		local factor = scaleFactor(list)
		if factor <= 0 then
			return -- a panel scaled to nothing: keep the last canvas until it scales back
		end
		local padding = list:FindFirstChildOfClass("UIPadding")
		local inset = if padding
			then padding.PaddingTop.Offset + padding.PaddingBottom.Offset
			else 0
		list.CanvasSize =
			UDim2.fromOffset(0, math.ceil(layout.AbsoluteContentSize.Y / factor + inset))
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	fit()
end

local function strokeOf(object: Instance): UIStroke?
	local stroke = object:FindFirstChild(STROKE_NAME)
	return if stroke and stroke:IsA("UIStroke") then stroke else nil
end

-- A button the server would refuse now: dimmed text and stroke (it still answers with CantAfford).
local function dim(button: TextButton, dimmed: boolean)
	local transparency = if dimmed then Ui.DisabledTransparency else 0
	button.TextTransparency = transparency
	local stroke = strokeOf(button)
	if stroke then
		stroke.Transparency = transparency
	end
end

-- An inactive button (Active false: no Activated) is dimmed too.
local function setEnabled(button: TextButton, enabled: boolean)
	if button.Active ~= enabled then
		button.Active = enabled
	end
	dim(button, not enabled)
end

-- The picked option or an "on" toggle: gold text and stroke.
local function setPicked(button: TextButton, picked: boolean)
	button.TextColor3 = if picked then GOLD else TEXT
	local stroke = strokeOf(button)
	if stroke then
		stroke.Color = if picked then GOLD else STROKE
	end
end

-- An audioOffset index in milliseconds with its sign ("+30", "0", "-20").
local function signedMs(index: number): string
	local ms = (index - Calibration.OffsetCenterIndex) * Calibration.OffsetStepMs
	if ms > 0 then
		return "+" .. RhythmMath.formatNumber(ms)
	end
	return RhythmMath.formatNumber(ms)
end

local function clearPreview(viewport: ViewportFrame)
	for _, child in viewport:GetChildren() do
		if child.Name == PREVIEW_NAME or child.Name == ICON_CAMERA then
			child:Destroy()
		end
	end
	viewport.CurrentCamera = nil
end

-- Fills a ViewportFrame with a clone of Assets.GearPreview.<gearId>, seen from its front (+Z, rev 3
-- A2) Ui.IconPitchDegrees above; false when that preview is missing (tried again next refresh).
local function showPreview(viewport: ViewportFrame, gearId: string): boolean
	clearPreview(viewport)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local previews = if assets then assets:FindFirstChild("GearPreview") else nil
	local template = if previews then previews:FindFirstChild(gearId) else nil
	if template == nil or not template:IsA("Model") then
		return false
	end
	local model = template:Clone()
	model.Name = PREVIEW_NAME
	local box, size = model:GetBoundingBox()
	local distance = size.Magnitude / 2 / math.sin(math.rad(Ui.IconFov) / 2) / Ui.IconFill
	local pitch = math.rad(Ui.IconPitchDegrees)
	local eye = box.Position + Vector3.new(0, math.sin(pitch), math.cos(pitch)) * distance
	local camera = Instance.new("Camera")
	camera.Name = ICON_CAMERA
	camera.FieldOfView = Ui.IconFov
	camera.CFrame = CFrame.lookAt(eye, box.Position)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	model.Parent = viewport
	return true
end

-- Refresh -------------------------------------------------------------------------------------------

local function refreshGear()
	local venue = ClientState.venue()
	local cap = ClientState.levelCap()
	local cheers = ClientState.cheers()
	for _, entry in _gearRows do
		local row = entry.row
		local level = ClientState.gearLevel(row.id)
		local locked = venue < row.venueMin
		local maxed = not locked and level >= cap
		local cost = RhythmMath.gearCost(row, level)
		if not entry.iconReady then
			entry.iconReady = showPreview(entry.icon, row.id)
		end
		entry.levelLabel.Visible = not locked
		entry.levelLabel.Text = ClientState.copy("GearLevel", { level = level, cap = cap })
		entry.levelBar.Visible = not locked and not maxed
		local filled = if cap > 0 then math.clamp(level / cap, 0, 1) else 0
		entry.levelFill.Size = UDim2.fromScale(filled, 1)
		entry.status.Visible = locked or maxed
		if locked then
			local seller = ClientState.rowAt(Content.Venues, row.venueMin)
			local where = if seller then seller.displayName else ""
			entry.status.Text = ClientState.copy("GearLocked", { venue = where })
		else
			entry.status.Text = ClientState.copy("GearOnStage")
		end
		entry.cost.Visible = not maxed
		entry.cost.Text = ClientState.copy("CounterCheers", { n = cost })
		entry.cost.TextColor3 = if not locked and cheers >= cost then GOLD else TEXT
		-- A row you cannot buy now (sold at a later venue, or at the venue's level cap) has no ADD:
		-- hidden and inactive, so no tap or tool finds a live button there.
		local buyable = not locked and not maxed
		entry.buy.Visible = buyable
		if entry.buy.Active ~= buyable then
			entry.buy.Active = buyable
		end
		dim(entry.buy, cheers < cost)
	end
end

local function refreshVenue()
	local refs = _venue
	if refs == nil then
		return
	end
	local venue = ClientState.venue()
	local fans = ClientState.fans()
	local here = Content.Venues[venue]
	local nextVenue = Content.Venues[venue + 1]
	refs.current.Text = ClientState.copy("VenueNow", { venue = here.displayName })
	refs.unlockList.Visible = nextVenue ~= nil
	refs.book.Visible = nextVenue ~= nil
	if nextVenue then
		local required = nextVenue.fansRequired
		refs.nextLabel.Text = ClientState.copy("GoalNext", { name = nextVenue.displayName })
		local filled = if required > 0 then math.clamp(fans / required, 0, 1) else 1
		refs.fansFill.Size = UDim2.fromScale(filled, 1)
		refs.fansLabel.Text = ClientState.copy("GoalFans", { have = fans, need = required })
		refs.unlocks.mult.Text = ClientState.copy("VenueMult", { mult = nextVenue.mult })
		refs.unlocks.cap.Text = ClientState.copy("VenueCap", { cap = nextVenue.levelCap })
		refs.unlocks.gear.Text = nextVenue.newGearText
		refs.unlocks.crowd.Text = ClientState.copy("VenueCrowd", { label = nextVenue.crowdLabel })
		setEnabled(refs.book, (ClientState.canBookVenue()))
	else
		refs.nextLabel.Text = ClientState.copy("VenueTop")
		refs.fansFill.Size = UDim2.fromScale(1, 1)
		refs.fansLabel.Text = ClientState.copy("CounterFans", { n = fans })
	end
	for _, entry in refs.checks do
		local unlocked = entry.row.venueMin <= venue
		entry.cell.Visible = unlocked
		if unlocked then
			if not entry.iconReady then
				entry.iconReady = showPreview(entry.icon, entry.row.id)
			end
			local owned = ClientState.gearLevel(entry.row.id) >= 1
			entry.check.Visible = owned
			entry.icon.ImageTransparency = if owned then 0 else Ui.DisabledTransparency
		end
	end
end

-- A locked glow's line: boss clears, a Gig Days day, the venue that unlocks it, or VIP.
local function lockText(glow: Glow): string
	local kind = glow.unlockKind
	local value = glow.unlockValue
	if kind == UNLOCK_BOSS then
		return ClientState.copy("LockBoss", { count = value })
	elseif kind == UNLOCK_STREAK then
		return ClientState.copy("LockStreak", { day = value })
	elseif kind == UNLOCK_VENUE then
		local venue = ClientState.rowAt(Content.Venues, value)
		return if venue then venue.displayName else ""
	elseif kind == UNLOCK_PASS then
		return ClientState.copy("LockVip")
	end
	return ""
end

local function refreshStyle()
	local worn = ClientState.glowSelected()
	for _, entry in _glowRows do
		local glow = entry.glow
		local selected = glow.id == worn
		local passKey = tostring(glow.unlockValue)
		local owned = selected
			or ClientState.glowOwned(glow.id)
			or (glow.unlockKind == UNLOCK_PASS and ClientState.passOwned(passKey) == true)
		entry.lock.Visible = not owned
		entry.lock.Text = if owned then "" else lockText(glow)
		entry.select.Visible = owned
		entry.select.Text = ClientState.copy(if selected then "CheckMark" else "ButtonSelect")
		setEnabled(entry.select, owned and not selected)
	end
end

local function refreshStore()
	for _, entry in _storeRows do
		local price = ClientState.price(entry.key)
		entry.price.Text = if price then ClientState.copy("StorePrice", { price = price }) else ""
		local owned = entry.isPass and ClientState.passOwned(entry.key) == true
		entry.buy.Text = ClientState.copy(if owned then "StoreOwned" else "ButtonBuy")
		setEnabled(entry.buy, not owned)
	end
end

-- A stepper's value in player words: the audio timing in ms, a volume as its step (Off at 0).
local function stepperText(setting: Setting, value: number): string
	if setting.key == Keys.AudioOffset then
		return ClientState.copy("OffsetMs", { ms = signedMs(value) })
	end
	if value <= setting.min then
		return ClientState.copy("OptOff")
	end
	return RhythmMath.formatNumber(value)
end

local function refreshSettings()
	for _, choice in _choices do
		setPicked(choice.button, ClientState.setting(choice.key) == choice.value)
	end
	for _, toggle in _toggles do
		local on = ClientState.toggle(toggle.key)
		toggle.button.Text = ClientState.copy(if on then "OptOn" else "OptOff")
		setPicked(toggle.button, on)
	end
	for _, stepper in _steppers do
		local setting = Content.SettingByKey[stepper.key]
		local value = ClientState.setting(stepper.key)
		stepper.label.Text = stepperText(setting, value)
		setEnabled(stepper.down, value > setting.min)
		setEnabled(stepper.up, value < setting.max)
	end
end

local function refreshPanel(name: string)
	if name == GEAR_PANEL then
		refreshGear()
	elseif name == VENUE_PANEL then
		refreshVenue()
	elseif name == STYLE_PANEL then
		refreshStyle()
	elseif name == STORE_PANEL then
		refreshStore()
	elseif name == SETTINGS_PANEL then
		refreshSettings()
	end
end

-- Calibration (A:578-582) ---------------------------------------------------------------------------

local function calibrationPeriod(): number
	return RhythmMath.period(Calibration.Bpm)
end

-- A new run: the first click one period from now, the result cleared.
local function startRun()
	_runActive = true
	_runStart = workspace:GetServerTimeNow() + calibrationPeriod()
	table.clear(_clicks)
	table.clear(_tapped)
	table.clear(_offsets)
	_tapsCounted = 0
	_result = nil
	local refs = _calibrate
	if refs then
		refs.result.Text = ""
		setEnabled(refs.apply, false)
	end
end

-- The run's last click has had its period: the mean offset becomes an audioOffset index.
local function finishRun()
	_runActive = false
	local refs = _calibrate
	if refs == nil then
		return
	end
	if #_offsets == 0 then
		refs.result.Text = ClientState.copy("CalibrateAgain")
		return
	end
	local total = 0
	for _, offset in _offsets do
		total += offset
	end
	local index = RhythmMath.offsetIndexFor(total / #_offsets)
	_result = index
	refs.result.Text = ClientState.copy("OffsetMs", { ms = signedMs(index) })
	setEnabled(refs.apply, true)
end

-- Every frame of a run: the next click when its time comes (its real play time is kept).
local function stepCalibration()
	local now = workspace:GetServerTimeNow()
	local period = calibrationPeriod()
	local played = #_clicks
	if played < Calibration.Clicks then
		if now >= _runStart + played * period then
			MusicSync.playClick()
			table.insert(_clicks, now)
		end
	elseif now >= _clicks[played] + period then
		finishRun()
	end
end

-- BeatInput's sink: t is the tap's server time.
local function onCalibrationTap(t: number)
	if not _runActive then
		startRun()
		return
	end
	local period = calibrationPeriod()
	local nearest, best = 0, math.huge
	for index, clickTime in _clicks do
		local offset = t - clickTime
		if math.abs(offset) < math.abs(best) then
			nearest, best = index, offset
		end
	end
	local played = #_clicks
	if played < Calibration.Clicks then
		local upcoming = t - (_runStart + played * period)
		if math.abs(upcoming) < math.abs(best) then
			nearest, best = played + 1, upcoming
		end
	end
	if math.abs(best) > period * NEAREST_CLICK or _tapped[nearest] then
		return
	end
	_tapped[nearest] = true
	_tapsCounted += 1
	if _tapsCounted > Calibration.DiscardFirst then
		table.insert(_offsets, best)
	end
end

local function startCalibration()
	MusicSync.setCalibrating(true)
	BeatInput.setCalibrationSink(onCalibrationTap)
	startRun()
end

local function stopCalibration()
	_runActive = false
	BeatInput.setCalibrationSink(nil)
	MusicSync.setCalibrating(false)
end

-- The lineup (SettingsPanel HOLD) ------------------------------------------------------------------

-- While HOLD is pressed the camera holds the wide shot and the panel steps aside to show it.
local function holdLineup()
	if _lineupHeld then
		return
	end
	_lineupHeld = true
	CameraRig.setLineup(true)
	local panel = _panels[SETTINGS_PANEL]
	if panel then
		panel.Visible = false
	end
end

local function releaseLineup()
	if not _lineupHeld then
		return
	end
	_lineupHeld = false
	CameraRig.setLineup(false)
	local panel = _panels[SETTINGS_PANEL]
	if panel and ClientState.panel() == SETTINGS_PANEL then
		panel.Visible = true
	end
end

local function onInputEnded(input: InputObject)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
		releaseLineup()
	end
end

-- Opening and closing -------------------------------------------------------------------------------

local function popScale(frame: Frame): UIScale?
	local scale = frame:FindFirstChild(POP_SCALE)
	return if scale and scale:IsA("UIScale") then scale else nil
end

-- A panel's List (Gear, Style, Store, Settings), or nil.
local function listOf(frame: Frame): ScrollingFrame?
	local list = frame:FindFirstChild("List")
	return if list and list:IsA("ScrollingFrame") then list else nil
end

-- Puts a panel's List back where it was when the panel closed. While PopScale is below 1 the
-- engine clamps CanvasPosition to the scaled (shorter) range, so the pop-in calls this on every
-- Scale step (the List follows the growing range) and once more at its end.
local function restoreScroll(frame: Frame)
	local list = listOf(frame)
	local kept = _scrolls[frame]
	if list and kept then
		list.CanvasPosition = kept
	end
end

-- Hides a panel (the Motion.Leave shrink when animated) and ends what it ran.
local function hidePanel(name: string, animated: boolean)
	local frame = _panels[name]
	if frame == nil then
		return
	end
	if name == CALIBRATE_PANEL then
		stopCalibration()
	elseif name == SETTINGS_PANEL then
		releaseLineup()
	end
	local list = listOf(frame)
	-- Mid pop-in the engine still clamps the List to the scaled range and the kept position is the
	-- truth (the pop-in is restoring it); otherwise read it before the shrink clamps it.
	if list and frame.Visible and not _restoring[frame] then
		_scrolls[frame] = list.CanvasPosition
	end
	_restoring[frame] = nil
	local token = (_panelTokens[frame] or 0) + 1
	_panelTokens[frame] = token
	local scale = popScale(frame)
	if not animated or scale == nil or ClientState.reducedMotion() or not frame.Visible then
		frame.Visible = false
		if scale then
			scale.Scale = 1
		end
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		if _panelTokens[frame] == token then
			frame.Visible = false
			scale.Scale = 1
		end
	end)
	tween:Play()
end

local function closePanel()
	local name = ClientState.panel()
	if name == nil then
		return
	end
	hidePanel(name, true)
	ClientState.setPanel(nil)
	Sfx.play("PanelClose")
end

-- Opens a panel (the open one closes at once), refreshed before it shows.
local function openPanel(name: string)
	local frame = _panels[name]
	local current = ClientState.panel()
	if frame == nil or current == name then
		return
	end
	if current then
		hidePanel(current, false)
	end
	_panelTokens[frame] = (_panelTokens[frame] or 0) + 1
	refreshPanel(name)
	frame.Visible = true
	local scale = popScale(frame)
	if scale then
		if ClientState.reducedMotion() then
			scale.Scale = 1
		else
			scale.Scale = Ui.PopFromScale
			_restoring[frame] = true
			local token = _panelTokens[frame]
			local tween =
				TweenService:Create(scale, ClientState.tweenInfo(Motion.Settle), { Scale = 1 })
			tween.Completed:Once(function()
				if _panelTokens[frame] == token then
					_restoring[frame] = nil
					restoreScroll(frame)
				end
			end)
			tween:Play()
		end
	end
	restoreScroll(frame) -- at once when nothing scales; while it pops in the engine clamps it
	ClientState.setPanel(name)
	Sfx.play("PanelOpen")
	if name == CALIBRATE_PANEL then
		startCalibration()
	end
end

-- requestPanel(name): open it, or close it when it is the open one.
local function onPanelRequest(name: string)
	if _panels[name] == nil then
		return
	end
	if ClientState.panel() == name then
		closePanel()
	else
		openPanel(name)
	end
end

local function onMessage(id: string)
	if id == MESSAGE_VENUE_BOOKED and ClientState.panel() == VENUE_PANEL then
		closePanel() -- the booking landed: Moving Day plays in the open
	end
end

-- Actions -------------------------------------------------------------------------------------------

local function onBuyGear(gearIndex: number)
	local sent = ClientState.buyGear(gearIndex)
	if not sent then
		Sfx.play("CantAfford")
	end
end

local function onBookVenue()
	local sent = ClientState.bookVenue()
	if not sent then
		Sfx.play("CantAfford")
	end
end

-- The Store only prompts; MonetizationService grants inside ProcessReceipt (passes on its own
-- PromptGamePassPurchaseFinished). Nothing here listens for a purchase finishing.
local function promptPurchase(entry: StoreEntry)
	local player = _player
	if player == nil then
		return
	end
	if entry.isPass and ClientState.passOwned(entry.key) == true then
		return
	end
	local ok, err = pcall(function()
		if entry.isPass then
			MarketplaceService:PromptGamePassPurchase(player, entry.id)
		else
			MarketplaceService:PromptProductPurchase(player, entry.id)
		end
	end)
	if not ok then
		warn("Panels: the purchase prompt failed: " .. tostring(err))
	end
end

local function promptInvite()
	local player = _player
	if player == nil then
		return
	end
	local ok, err = pcall(function()
		SocialService:PromptGameInvite(player)
	end)
	if not ok then
		warn("Panels: the invite prompt failed: " .. tostring(err))
	end
end

-- INVITE shows only where Roblox lets this player invite (A:1133).
local function checkInvite()
	local player = _player
	local row = _inviteRow
	if player == nil or row == nil then
		return
	end
	local ok, allowed = pcall(function(): boolean
		return SocialService:CanSendGameInviteAsync(player)
	end)
	row.Visible = ok and allowed == true
end

local function stepSetting(key: string, delta: number)
	local setting = Content.SettingByKey[key]
	local value = math.clamp(ClientState.setting(key) + delta, setting.min, setting.max)
	ClientState.requestSetting(key, value)
end

local function applyCalibration()
	local index = _result
	if index == nil then
		return
	end
	ClientState.requestSetting(Keys.AudioOffset, index)
	openPanel(SETTINGS_PANEL)
end

-- Building (init) -----------------------------------------------------------------------------------

local function buildGear(panel: Frame)
	local need = ClientState.need
	local list = need(panel, "List", "ScrollingFrame")
	local template = need(list, ROW_TEMPLATE, "Frame")
	for index, row in Content.Gear do
		local frame = template:Clone()
		frame.Name = ROW_PREFIX .. row.id
		frame.LayoutOrder = index
		frame.Visible = true
		local nameLabel: TextLabel = need(frame, "NameLabel", "TextLabel")
		nameLabel.Text = row.displayName
		local effectLabel: TextLabel = need(frame, "EffectLabel", "TextLabel")
		effectLabel.Text = row.words
		local levelBar = need(frame, "LevelBar", "GuiObject")
		local entry: GearEntry = {
			index = index,
			row = row,
			icon = need(frame, "Icon", "ViewportFrame"),
			iconReady = false,
			levelLabel = need(frame, "LevelLabel", "TextLabel"),
			levelBar = levelBar,
			levelFill = need(levelBar, "Fill", "GuiObject"),
			status = need(frame, "StatusLabel", "TextLabel"),
			cost = need(frame, "CostLabel", "TextLabel"),
			buy = need(frame, "BuyButton", "TextButton"),
		}
		entry.buy.Activated:Connect(function()
			onBuyGear(entry.index)
		end)
		frame.Parent = list
		table.insert(_gearRows, entry)
	end
end

local function buildVenue(panel: Frame)
	local need = ClientState.need
	local fansBar = need(panel, "FansBar", "GuiObject")
	local checklist = need(panel, "GearChecklist", "GuiObject")
	local cellTemplate = need(checklist, ROW_TEMPLATE, "GuiObject")
	local unlockList = need(panel, "UnlockList", "GuiObject")
	local lineTemplate = need(unlockList, ROW_TEMPLATE, "TextLabel")
	local checks: { CheckEntry } = {}
	for index, row in Content.Gear do
		local cell = cellTemplate:Clone()
		cell.Name = ROW_PREFIX .. row.id
		cell.LayoutOrder = index
		cell.Visible = false
		table.insert(checks, {
			row = row,
			cell = cell,
			icon = need(cell, "Icon", "ViewportFrame"),
			iconReady = false,
			check = need(cell, "CheckLabel", "GuiObject"),
		})
		cell.Parent = checklist
	end
	local unlocks: { [string]: TextLabel } = {}
	for order, id in UNLOCK_LINES do
		local line = lineTemplate:Clone()
		line.Name = ROW_PREFIX .. id
		line.LayoutOrder = order
		line.Visible = true
		line.Parent = unlockList
		unlocks[id] = line
	end
	local book: TextButton = need(panel, "BookButton", "TextButton")
	book.Activated:Connect(onBookVenue)
	_venue = {
		current = need(panel, "CurrentLabel", "TextLabel"),
		nextLabel = need(panel, "NextLabel", "TextLabel"),
		fansFill = need(fansBar, "Fill", "GuiObject"),
		fansLabel = need(fansBar, "FansLabel", "TextLabel"),
		checks = checks,
		unlockList = unlockList,
		unlocks = unlocks,
		book = book,
	}
end

local function buildStyle(panel: Frame)
	local need = ClientState.need
	local list = need(panel, "List", "ScrollingFrame")
	local template = need(list, ROW_TEMPLATE, "Frame")
	for index, glow in Content.Glows do
		local frame = template:Clone()
		frame.Name = ROW_PREFIX .. glow.id
		frame.LayoutOrder = index
		frame.Visible = true
		local swatch: GuiObject = need(frame, "Swatch", "GuiObject")
		swatch.BackgroundColor3 = ClientState.color(glow.hex)
		local nameLabel: TextLabel = need(frame, "NameLabel", "TextLabel")
		nameLabel.Text = glow.displayName
		local entry: GlowEntry = {
			glow = glow,
			lock = need(frame, "LockLabel", "TextLabel"),
			select = need(frame, "SelectButton", "TextButton"),
		}
		entry.select.Activated:Connect(function()
			ClientState.selectGlow(index)
		end)
		frame.Parent = list
		table.insert(_glowRows, entry)
	end
end

local function addStoreRow(
	list: Instance,
	template: Instance,
	order: number,
	key: string,
	isPass: boolean,
	id: number,
	displayName: string,
	blurb: string
)
	local need = ClientState.need
	local frame = template:Clone() :: GuiObject
	frame.Name = ROW_PREFIX .. key
	frame.LayoutOrder = order
	frame.Visible = true
	local nameLabel: TextLabel = need(frame, "NameLabel", "TextLabel")
	nameLabel.Text = displayName
	local blurbLabel: TextLabel = need(frame, "BlurbLabel", "TextLabel")
	blurbLabel.Text = blurb
	local entry: StoreEntry = {
		key = key,
		isPass = isPass,
		id = id,
		price = need(frame, "PriceLabel", "TextLabel"),
		buy = need(frame, "BuyButton", "TextButton"),
	}
	entry.buy.Activated:Connect(function()
		promptPurchase(entry)
	end)
	frame.Parent = list
	table.insert(_storeRows, entry)
end

-- Rows only for Products with a real id (Products.PassByKey / ProductByKey skip the rest).
local function buildStore(panel: Frame)
	local need = ClientState.need
	local list = need(panel, "List", "ScrollingFrame")
	local template = need(list, ROW_TEMPLATE, "Frame")
	local empty: TextLabel = need(panel, "EmptyLabel", "TextLabel")
	local order = 0
	for _, pass in Products.Passes do
		local id = pass.gamePassId
		if id and Products.PassByKey[pass.key] then
			order += 1
			addStoreRow(list, template, order, pass.key, true, id, pass.displayName, pass.blurb)
		end
	end
	for _, product in Products.DevProducts do
		local id = product.productId
		if id and Products.ProductByKey[product.key] then
			order += 1
			addStoreRow(
				list,
				template,
				order,
				product.key,
				false,
				id,
				product.displayName,
				product.blurb
			)
		end
	end
	empty.Visible = order == 0
end

local function settingKeyOf(row: Instance): string
	local key = row:GetAttribute(SETTING_KEY)
	if typeof(key) ~= "string" or Content.SettingByKey[key] == nil then
		error("Panels: " .. row:GetFullName() .. " has no Content.Settings SettingKey")
	end
	return key
end

local function bindSettings(panel: Frame)
	local need = ClientState.need
	local list = need(panel, "List", "ScrollingFrame")
	for rowName, groupName in CHOICE_ROWS do
		local row = need(list, rowName, "GuiObject")
		local key = settingKeyOf(row)
		local group = need(row, groupName, "GuiObject")
		for _, child in group:GetChildren() do
			local value = ClientState.finite(child:GetAttribute(VALUE_ATTRIBUTE))
			if value ~= nil and child:IsA("TextButton") then
				table.insert(_choices, { key = key, value = value, button = child })
				child.Activated:Connect(function()
					ClientState.requestSetting(key, value)
				end)
			end
		end
	end
	for rowName, toggleName in TOGGLE_ROWS do
		local row = need(list, rowName, "GuiObject")
		local key = settingKeyOf(row)
		local button: TextButton = need(row, toggleName, "TextButton")
		table.insert(_toggles, { key = key, button = button })
		button.Activated:Connect(function()
			local setting = Content.SettingByKey[key]
			local value = if ClientState.toggle(key) then setting.min else setting.max
			ClientState.requestSetting(key, value)
		end)
	end
	for rowName, prefix in STEPPER_ROWS do
		local row = need(list, rowName, "GuiObject")
		local key = settingKeyOf(row)
		local stepper: Stepper = {
			key = key,
			down = need(row, prefix .. "Down", "TextButton"),
			up = need(row, prefix .. "Up", "TextButton"),
			label = need(row, prefix .. "Label", "TextLabel"),
		}
		stepper.down.Activated:Connect(function()
			stepSetting(key, -1)
		end)
		stepper.up.Activated:Connect(function()
			stepSetting(key, 1)
		end)
		table.insert(_steppers, stepper)
	end
	local calibrateRow = need(list, "CalibrateRow", "GuiObject")
	local calibrateButton: TextButton = need(calibrateRow, "CalibrateButton", "TextButton")
	calibrateButton.Activated:Connect(function()
		ClientState.requestPanel(CALIBRATE_PANEL)
	end)
	local lineupRow = need(list, "LineupRow", "GuiObject")
	local lineupButton: TextButton = need(lineupRow, "LineupButton", "TextButton")
	lineupButton.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			holdLineup()
		end
	end)
	local inviteRow = need(list, "InviteRow", "GuiObject")
	inviteRow.Visible = false
	_inviteRow = inviteRow
	local inviteButton: TextButton = need(inviteRow, "InviteButton", "TextButton")
	inviteButton.Activated:Connect(promptInvite)
end

local function bindCalibrate(panel: Frame)
	local need = ClientState.need
	need(panel, "CalibratePad", "TextButton") -- BeatInput feeds its taps to the sink
	local apply: TextButton = need(panel, "ApplyButton", "TextButton")
	apply.Activated:Connect(applyCalibration)
	_calibrate = { result = need(panel, "ResultLabel", "TextLabel"), apply = apply }
end

-- Lifecycle -----------------------------------------------------------------------------------------

function Panels.init(context: ClientState.Context)
	local dropGui = context.dropGui
	if dropGui == nil then
		error("Panels: PlayerGui.DropGui is missing")
	end
	_player = context.player
	for _, name in PANEL_NAMES do
		local frame: Frame = ClientState.need(dropGui, name, "Frame")
		frame.Visible = false
		_panels[name] = frame
		local close: TextButton = ClientState.need(frame, "CloseButton", "TextButton")
		close.Activated:Connect(function()
			if ClientState.panel() == name then
				closePanel()
			end
		end)
		local scale = popScale(frame)
		if scale and listOf(frame) then
			scale:GetPropertyChangedSignal("Scale"):Connect(function()
				if _restoring[frame] then
					restoreScroll(frame)
				end
			end)
		end
	end
	buildGear(_panels[GEAR_PANEL])
	buildVenue(_panels[VENUE_PANEL])
	buildStyle(_panels[STYLE_PANEL])
	buildStore(_panels[STORE_PANEL])
	bindSettings(_panels[SETTINGS_PANEL])
	bindCalibrate(_panels[CALIBRATE_PANEL])
	for _, name in { GEAR_PANEL, STYLE_PANEL, STORE_PANEL, SETTINGS_PANEL } do
		fitCanvas(ClientState.need(_panels[name], "List", "ScrollingFrame"))
	end
	for _, section in WATCHED do
		ClientState.on(section, markDirty)
	end
	ClientState.PanelRequest:Connect(onPanelRequest)
	ClientState.Message:Connect(onMessage)
end

-- After every init: HOLD's release can land anywhere, and INVITE asks Roblox once.
function Panels.start()
	UserInputService.InputEnded:Connect(onInputEnded)
	task.spawn(checkInvite)
end

-- Every frame: the open panel follows what changed; a calibration run plays its clicks.
function Panels.onRender(_dt: number)
	if _dirty then
		_dirty = false
		local name = ClientState.panel()
		if name then
			refreshPanel(name)
		end
	end
	if _runActive then
		stepCalibration()
	end
end

return Panels
