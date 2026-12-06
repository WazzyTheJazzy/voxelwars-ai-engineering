--!strict
-- Hud: the HUD and nothing else (architecture-v2 C1, board A1 top; architecture-v2-drop2 A2, A9, B10):
-- the purse, the goal chip, the round marker and the seed bag. The purse stays hidden until the first
-- coins (PumpkinsSold >= 1 or Coins > 0), pops and counts gains (the Coins sound, a "+N" float),
-- counts spends down silently, and holds its value while a named holder (Weigh, Quick, Contest) flies
-- coins to it: it counts once no holder is left, and each holder clears itself after
-- Contest.PurseHoldMaxSeconds. The chip draws GoalPicker's goal (bar or pips, the Ribbon goal's
-- best-so-far ghost and flag, the done glow) and steps aside during a full weigh-in. The round marker
-- (a status, never a goal) appears with the first weigh-off result, as the result card leaves into it
-- (revealMarker), and at every join with ContestEntered >= 1: the bell, the place medal or the entry
-- ribbon, five pips that follow the podium's lanterns by the server-time rule (ContestRound), a glow
-- at the call and a pulse at the weigh-off; a tap draws the trail to the podium. It steps aside with
-- the chip and hides while the satchel shows Treats. For a contest newcomer (the kept
-- ContestEntered below Contest.MarkerCaptionEntries) its caption, a paper tag under the pill, names
-- it for Contest.MarkerCaptionSeconds (Game Master decision 31): "Next weigh-off" as a result card
-- leaves into it and at a join that shows it, "Weigh-off soon!" at the call, and the place tag's
-- words when its place changes; one that comes while the marker is hidden waits for it. The purse,
-- the chip and the marker are centred as one row from their unscaled sizes, so a pop never shoves
-- it. The bag shows the seed count, wiggles on a gain, glows at an empty plot or on the free seed,
-- and opens the satchel on Seeds. Hooks on HudGui.RoundMarker: LanternsLit, MarkerPlace; on its
-- Caption: CaptionKind.
-- Drop 4 (architecture-v2-drop4 Clarity fix 1, handoff 1.1-1.2): the caption now names the round
-- for everyone whenever the marker shows and no panel is open: "Weigh-off in m:ss" to ContestEndsAt
-- on server time (CaptionKind Countdown), "Weigh-off now!" through the ceremony (Now), written once
-- a second. A held caption replaces it for Contest.MarkerCaptionSeconds, then it comes back with a
-- bump: the call's "Weigh-off soon!" (Call) for everyone, and Next, Place and Entered for a contest
-- newcomer as before. Hidden with the marker (aside, Treats) and while a panel is open. The layout
-- also places HudGui.EventChip (Client.FairEvents shows it) under the row on the left.
-- Drop 4.1.1 (buglist #89, experience handoff 179): the top row yields to the fair's lines. Four
-- units, each on its own (the purse, the chip, the round marker with its caption, the event chip),
-- fade to Balance.RowYield.Opacity with the leave token while a line's footprint overlaps them
-- (MarginPx past its edges) and come back with settle once clear for HoldSeconds; nothing moves and
-- taps are unchanged. The footprints come from the sources FairClient registers (addYieldSource:
-- FairLife's engine bubbles, FolkTalk's card and the talk target's badge), first Bubble, then Card,
-- then Badge. An open panel keeps the row full, and so do the purse's gain beat (its holders, a
-- gain's count and its "+N") and the chip's done beat (Goals.DoneShowSeconds). A hidden unit is
-- full; one that turns Visible over a line takes faint at once. The "+N" float is never faded, and
-- renderChip's pips keep their rest through setRest. One driver per unit writes only while it moves.
-- Hooks: RowYield and RowYieldSpeaker on each unit, RowYieldUnits and RowYieldRects on HudGui.
-- Drop 5 (architecture-v2-drop5 A12; rebase 185 Hud; report 231a): the Fair Card is the chip's
-- goal like any other, so it yields as the chip unit does: the chip draws a bar for "FairCard"
-- too, and reason "punch" (a punch's count) draws as an update and is a beat that wins for
-- Motion.CountMinSeconds, as "done" is. A punch while the chip steps aside (a round) draws
-- nothing visible: a hidden unit is not tested. FairPlay is stepAside's second caller, inside
-- its own moment, so the one boolean has one owner at a time.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ContestRound = require(ReplicatedStorage.Shared.ContestRound)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local GoalPicker = require(script.Parent.GoalPicker)
local Podium = require(script.Parent.Podium)
local Satchel = require(script.Parent.Satchel)
local Sfx = require(script.Parent.Sfx)
local Trail = require(script.Parent.Trail)

type Goal = GoalPicker.Goal
-- Drop 4.1.1 (handoff 179 4.2): one faded property of a unit's piece, drawn at
-- 1 - (1 - rest) x the unit's level.
type Piece = { instance: Instance, property: string, rest: number }
-- A unit of the top row that yields on its own (handoff 179 2, 4.1).
type Unit = {
	name: string, -- its Name in HudGui, the RowYieldUnits word
	element: GuiObject,
	join: GuiObject?, -- the marker's caption: its rect joins the marker's while it shows
	pieces: { Piece },
	level: NumberValue, -- the driver: YIELD_FULL, down to RowYield.Opacity (faint)
	tween: Tween?,
	faint: boolean, -- faint or fading there (RowYieldUnits lists it)
	clearSince: number?, -- while faint, clear of every footprint since this os.clock()
	appearUntil: number, -- it turned Visible: a line over it until then makes it faint at once
	shown: boolean, -- Visible at its last step
}
-- A line's footprint this frame (ClientState.FootprintSink's arguments).
type Footprint = { kind: string, speaker: string, x0: number, y0: number, x1: number, y1: number }

local Motion = Balance.Motion
local Tuning = Balance.Contest
local Attr = Content.Attributes
local Section = ClientState.Section
local Yield = Balance.RowYield

local DESIGN_ROW_PX = 50 -- handoff: the top row's design height, for the gap's scale
local ROW_GAP_PX = 10 -- handoff: the gap between the purse, the chip and the marker at design scale
local MIN_POP = 0.01 -- pops start here, never 0, so an unscaled size can still be read (handoff 1)
local RELAYOUT_PX = 1 -- an unscaled size that moved more than this is a real resize, not a pop
local BIG_GAIN_DIGITS = 5 -- a gain of 10^5 coins counts for the longest Motion.CountMaxSeconds
local GAIN_DROP_SCALE = 0.4 -- handoff: "+N" drifts 0.4 of the purse's height down ...
local GAIN_FADE_SECONDS = 0.9 -- ... and fades over 0.9 s
local PURSE_PEAK = 1.1 -- handoff: the purse pops 1 to 1.1 to 1 on a gain
local DONE_PEAK = 1.12 -- handoff: the chip's done pop
local BADGE_PEAK = 1.2
local WIGGLE_DEGREES = 10 -- handoff: the bag wiggles 0, -10, 8, 0
local PIP_FOUND, PIP_MISSING = Color3.fromHex("#5c9a3c"), Color3.fromHex("#4a2e1a") -- handoff
local PIP_MISSING_TRANSPARENCY = 0.78
local GLOW_FROM, GLOW_TO = 0.45, 0.7 -- handoff: the bag glow's float
local CHIP_SETTLE_DROP = 0.02 -- a new goal settles in from slightly above
local GHOST_MARGIN = 0.01 -- B10: the ghost shows only when it is above the bar by more than this
local LANTERNS = #Tuning.LanternAtShare -- the marker's pips: one per podium lantern
local PODIUM_PLACES = 3 -- MarkerPlace 1-3: the place medal
local ENTRY_PLACE = 4 -- MarkerPlace 4: an entry outside the top three (the entry ribbon)
local MARKER_PEAK = 1.12 -- handoff 1: the marker's bump (a new place, a tap, a later result)
local PULSE_PEAK = 1.15 -- handoff 1: the pips' one pulse at the weigh-off
local TREATS_TAB = "Treats" -- the marker hides while the satchel shows it (A2)
local TRAIL_PODIUM = "Podium" -- the trail reason of a marker tap
local CENTRE = Vector2.new(0.5, 0.5) -- the marker pops about its centre, so the card can aim at it
local CAPTION_NEXT = "Next" -- CaptionKind: MarkerCaptionNext (a card left into the marker, a join)
local CAPTION_CALL = "Call" -- MarkerCaptionCall, while all five lanterns are lit
local CAPTION_PLACE = "Place" -- PlaceSoFar for a place in the top three ...
local CAPTION_ENTERED = "Entered" -- ... or PlaceEntered outside it (the entry ribbon)
local CAPTION_COUNTDOWN = "Countdown" -- Drop 4: MarkerCountdown, the round's own words ...
local CAPTION_NOW = "Now" -- ... and MarkerNow through the ceremony
local CAPTION_DROP_PX = 6 -- handoff 66: the caption settles in from 6 px above its home ...
local CAPTION_POP_FROM = 0.85 -- ... and from PopScale 0.85, and leaves to it
local CAPTION_PEAK = 1.06 -- handoff 66: a newer caption bumps the one showing
local CAPTION_PLACE_WAIT_SECONDS = 1 -- a place caption waits for a full weigh-in's step-aside
local EVENT_CHIP_X_SCALE = 0.019 -- Drop 4 handoff 1.1: the event chip's left edge ...
local EVENT_CHIP_GAP_PX = 6 -- ... and its gap under the row, at design scale
-- Drop 4.1.1 (handoff 179): the top row's yield.
local YIELD_UNITS = { "Purse", "GoalChip", "RoundMarker", "EventChip" } -- 2: in row order
local YIELD_KINDS = { "Bubble", "Card", "Badge" } -- 4.1: the first that overlaps names the yield
local YIELD_FULL = 1 -- the driver's level at full opacity (RowYield.Opacity is faint)
local YIELD_LEVEL = "RowYieldLevel" -- the driver NumberValue's Name (it stays unparented)
local YIELD_UNITS_SEPARATOR = "," -- RowYieldUnits: "Purse,GoalChip"
local YIELD_RECT_FORMAT = "%s %s %d,%d,%d,%d" -- RowYieldRects: kind, speaker, GUI px x0,y0,x1,y1
local YIELD_RECTS_SEPARATOR = "; "
local FADE_BACKGROUND = "BackgroundTransparency" -- 4.2: what fades: every GuiObject's background,
local FADE_TEXT = "TextTransparency" -- a label's text (a button's when it shows words of its own),
local FADE_IMAGE = "ImageTransparency" -- an image,
local FADE_STROKE = "Transparency" -- and every UIStroke

local Hud = {}

local _purse: Frame = nil :: any
local _coinsLabel: TextLabel = nil :: any
local _gainLabel: TextLabel? = nil
local _gainHome = UDim2.new()
local _pursePop: UIScale? = nil
local _chip: GuiButton = nil :: any
local _chipPress: UIScale? = nil
local _bag: GuiButton = nil :: any
local _badge: GuiObject? = nil
local _badgePop: UIScale? = nil
local _bagIcon: GuiObject? = nil
local _bagGlow: GuiObject? = nil
local _glowTween: Tween? = nil
local _marker: GuiButton? = nil
local _markerPop: UIScale? = nil
local _markerGlow: GuiObject? = nil
local _pulse: UIScale? = nil
local _flames: { [number]: GuiObject } = {}
local _bell: GuiObject? = nil
local _medal: GuiObject? = nil
local _medalDisc: GuiObject? = nil
local _medalLabel: TextLabel? = nil
local _entryIcon: GuiObject? = nil
local _rowY = UDim.new()
local _count = Instance.new("NumberValue")
local _countTween: Tween? = nil
local _fillTween: Tween? = nil
local _ghostTween: Tween? = nil
local _flagTween: Tween? = nil
local _moves: { [GuiObject]: Tween } = {}
local _laidOut: { [GuiObject]: boolean } = {} -- shown in its row place, so a move there settles
local _sizes: { Vector2 } = {} -- the unscaled sizes the row was last laid out with
local _holders: { [string]: number } = {} -- the purse's named holders, each with its own token
local _holdToken = 0
local _shownCoins = 0
local _coinsKnown = false
local _aside = false
local _asideHidden = false -- the step-aside's leave is over: the chip and the marker are hidden
local _markerOn = false -- the first result came (or a join with ContestEntered >= 1)
local _staged = false -- shown at MIN_POP for the first result card to aim at
local _ribbonsSeen = false
local _pips = -1 -- the pips drawn lit (-1 before the first draw)
local _place = -1 -- the MarkerPlace drawn (-1 before the first draw)
local _seeds = 0
local _seedsKnown = false
local _doneToken = 0
local _countToken = 0
local _gainToken = 0
local _markerGlowToken = 0
local _caption: GuiObject? = nil -- HudGui.RoundMarker.Caption, a newcomer's caption (decision 31)
local _captionPop: UIScale? = nil
local _captionLabel: TextLabel? = nil
local _captionHome = UDim2.new()
local _captionToken = 0
local _captionPending: string? = nil -- the newest caption kind waiting for the hidden marker
local _captionHolding = false -- a held caption (Call, Next, Place, Entered) shows its words
local _eventChip: GuiObject? = nil -- HudGui.EventChip (Drop 4), placed under the row
local _hudGui: ScreenGui? = nil -- Drop 4.1.1: HudGui, for RowYieldUnits and RowYieldRects
local _units: { Unit } = {} -- the yielding units, in YIELD_UNITS order
local _chipUnit: Unit? = nil -- the chip's, for renderChip's pips (setRest)
local _yieldSources: { (ClientState.FootprintSink) -> () } = {}
local _footprints: { Footprint } = {} -- reused each frame; the first _footprintCount are this frame's
local _footprintCount = 0
local _purseBeatUntil = 0 -- handoff 179 4.4: a gain's count and its "+N" keep the purse full ...
local _chipBeatUntil = 0 -- ... and a goal's "done" keeps the chip full, until these os.clock() times
local _placeColors: { [number]: Color3 } = {} -- Content.ContestRibbons by place
for _, ribbon in Content.ContestRibbons do
	_placeColors[ribbon.place] = Color3.fromHex(ribbon.colorHex)
end

-- The top row's yield (Drop 4.1.1, buglist #89, handoff 179) -------------------------------------

-- A piece at a level (4.2): its rest at full, else 1 - (1 - rest) x level.
local function drawPiece(piece: Piece, level: number)
	local target: any = piece.instance
	local rest = piece.rest
	target[piece.property] = if level >= YIELD_FULL then rest else 1 - (1 - rest) * level
end

-- The driver moved: every piece of the unit at its level (only while a fade runs, 4.3).
local function drawUnit(unit: Unit, level: number)
	for _, piece in unit.pieces do
		drawPiece(piece, level)
	end
end

-- A unit's pieces as authored (4.2): each BackgroundTransparency, TextTransparency (a label's, or a
-- button's that shows words of its own), ImageTransparency and UIStroke Transparency below 1 in the
-- unit and its descendants, except under skip (the purse's "+N" float owns its own fade, 4.4).
local function capture(root: GuiObject, skip: Instance?): { Piece }
	local pieces: { Piece } = {}
	local function add(instance: Instance, property: string, rest: number)
		if rest < YIELD_FULL then
			table.insert(pieces, { instance = instance, property = property, rest = rest })
		end
	end
	local nodes = root:GetDescendants()
	table.insert(nodes, 1, root)
	for _, node in nodes do
		if skip and (node == skip or node:IsDescendantOf(skip)) then
			continue
		elseif node:IsA("UIStroke") then
			add(node, FADE_STROKE, node.Transparency)
		elseif node:IsA("GuiObject") then
			add(node, FADE_BACKGROUND, node.BackgroundTransparency)
			local words = node:IsA("TextLabel") or (node:IsA("TextButton") and node.Text ~= "")
			local painted: any = node
			if words then
				add(node, FADE_TEXT, painted.TextTransparency)
			elseif node:IsA("ImageLabel") or node:IsA("ImageButton") then
				add(node, FADE_IMAGE, painted.ImageTransparency)
			end
		end
	end
	return pieces
end

-- A script's new rest for a unit's piece (renderChip's pips, 4.2): kept as the piece's rest and drawn
-- at the unit's level now, so a pip drawn during a yield is faint; without a unit, set as it is.
local function setRest(unit: Unit?, instance: GuiObject, property: string, rest: number)
	if unit == nil then
		local target: any = instance
		target[property] = rest
		return
	end
	local found: Piece? = nil
	for _, piece in unit.pieces do
		if piece.instance == instance and piece.property == property then
			found = piece
			break
		end
	end
	local piece: Piece = found or { instance = instance, property = property, rest = rest }
	if found == nil then
		table.insert(unit.pieces, piece)
	end
	piece.rest = rest
	drawPiece(piece, unit.level.Value)
end

-- Reduced motion (4.3), read defensively as LoadingScreen reads it.
local function reducedMotion(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on == true
end

-- The driver moves to a level: the leave token to faint, settle back to full, or at once (snap, or
-- with reduced motion; the hold still runs). A newer move reverses a running one from where it
-- stands, so a fade never jumps (4.1, 4.3).
local function moveLevel(unit: Unit, target: number, token: string, snap: boolean)
	local running = unit.tween
	if running then
		running:Cancel()
		unit.tween = nil
	end
	if snap or reducedMotion() then
		unit.level.Value = target
	elseif unit.level.Value ~= target then
		unit.tween = Fx.tween(unit.level, token, { Value = target })
	end
end

-- RowYieldUnits (8): the faint units in row order, written on change.
local function writeYieldUnits()
	local gui = _hudGui
	if gui == nil then
		return
	end
	local names: { string } = {}
	for _, unit in _units do
		if unit.faint then
			table.insert(names, unit.name)
		end
	end
	ClientState.setHook(gui, Attr.RowYieldUnits, table.concat(names, YIELD_UNITS_SEPARATOR))
end

-- Faint (4.1): the first overlapping footprint names it (RowYield, RowYieldSpeaker), and the leave
-- fade starts unless it is faint or fading there. A unit that turned Visible over a line (within its
-- appear time) takes the faint level at once, so it never shows full and then fades.
local function goFaint(unit: Unit, footprint: Footprint, now: number)
	unit.clearSince = nil
	ClientState.setHook(unit.element, Attr.RowYield, footprint.kind)
	ClientState.setHook(unit.element, Attr.RowYieldSpeaker, footprint.speaker)
	if unit.faint then
		return
	end
	unit.faint = true
	moveLevel(unit, Yield.Opacity, "leave", now < unit.appearUntil)
	writeYieldUnits()
end

-- Full: the return starts (settle, or at once for a hidden unit) and the hooks clear.
local function goFull(unit: Unit, snap: boolean)
	unit.clearSince = nil
	if not unit.faint then
		return
	end
	unit.faint = false
	ClientState.setHook(unit.element, Attr.RowYield, "")
	ClientState.setHook(unit.element, Attr.RowYieldSpeaker, "")
	moveLevel(unit, YIELD_FULL, "settle", snap)
	writeYieldUnits()
end

-- The beats that win (4.4): the purse while a holder holds it or a gain counts and floats, the chip
-- for Goals.DoneShowSeconds from a "done".
local function beating(unit: Unit, now: number): boolean
	if unit.element == _purse then
		return next(_holders) ~= nil or now < _purseBeatUntil
	elseif unit.element == _chip then
		return now < _chipBeatUntil
	end
	return false
end

-- Whether a rect meets a footprint grown by RowYield.MarginPx on every side (touching is not).
local function meets(x0: number, y0: number, x1: number, y1: number, footprint: Footprint): boolean
	local margin = Yield.MarginPx
	return x0 < footprint.x1 + margin
		and x1 > footprint.x0 - margin
		and y0 < footprint.y1 + margin
		and y1 > footprint.y0 - margin
end

-- This frame's first footprint (by YIELD_KINDS) that meets the unit's rect (the marker's joined
-- with its caption's while the caption shows), or nil.
local function firstOverlap(unit: Unit): Footprint?
	local min, max = ClientState.guiRect(unit.element)
	local x0, y0, x1, y1 = min.X, min.Y, max.X, max.Y
	local join = unit.join
	if join and join.Visible then
		local joinMin, joinMax = ClientState.guiRect(join)
		x0, y0 = math.min(x0, joinMin.X), math.min(y0, joinMin.Y)
		x1, y1 = math.max(x1, joinMax.X), math.max(y1, joinMax.Y)
	end
	if x1 <= x0 or y1 <= y0 then
		return nil
	end
	for _, kind in YIELD_KINDS do
		for index = 1, _footprintCount do
			local footprint = _footprints[index]
			if footprint.kind == kind and meets(x0, y0, x1, y1, footprint) then
				return footprint
			end
		end
	end
	return nil
end

-- One unit's rule each frame (4.1, 5): hidden, it is full and not tested; an open panel or its beat
-- keeps it full (settling back if faint); else a footprint over it makes it faint, and HoldSeconds
-- clear of every footprint in a row bring it back.
local function stepUnit(unit: Unit, now: number, panel: boolean)
	if not unit.element.Visible then
		if unit.shown then
			unit.shown = false
			goFull(unit, true)
		end
		return
	end
	if not unit.shown then
		unit.shown = true
		unit.appearUntil = now + Motion.SettleSeconds
	end
	if panel or beating(unit, now) then
		goFull(unit, false)
		return
	end
	local footprint = if _footprintCount > 0 then firstOverlap(unit) else nil
	if footprint then
		goFaint(unit, footprint, now)
	elseif unit.faint then
		local since = unit.clearSince or now
		unit.clearSince = since
		if now - since >= Yield.HoldSeconds then
			goFull(unit, false)
		end
	end
end

-- The sink every yield source writes to (ClientState.FootprintSink): this frame's footprints, in
-- records reused from frame to frame.
local function addFootprint(
	kind: string,
	speaker: string,
	x0: number,
	y0: number,
	x1: number,
	y1: number
)
	_footprintCount += 1
	local footprint = _footprints[_footprintCount]
	if footprint == nil then
		table.insert(
			_footprints,
			{ kind = kind, speaker = speaker, x0 = x0, y0 = y0, x1 = x1, y1 = y1 }
		)
		return
	end
	footprint.kind, footprint.speaker = kind, speaker
	footprint.x0, footprint.y0, footprint.x1, footprint.y1 = x0, y0, x1, y1
end

-- RowYieldRects (8): every footprint of the last frame, once a second; "" for none.
local function writeYieldRects()
	local gui = _hudGui
	if gui == nil then
		return
	end
	local rects: { string } = {}
	for index = 1, _footprintCount do
		local footprint = _footprints[index]
		local x0, y0 = math.round(footprint.x0), math.round(footprint.y0)
		local x1, y1 = math.round(footprint.x1), math.round(footprint.y1)
		table.insert(
			rects,
			string.format(YIELD_RECT_FORMAT, footprint.kind, footprint.speaker, x0, y0, x1, y1)
		)
	end
	ClientState.setHook(gui, Attr.RowYieldRects, table.concat(rects, YIELD_RECTS_SEPARATOR))
end

-- A unit of the row (2): its pieces as authored, its driver at full (the driver writes the pieces
-- only while it moves), its hooks blank.
local function newUnit(name: string, element: GuiObject, join: GuiObject?, skip: Instance?): Unit
	local level = Instance.new("NumberValue")
	level.Name = YIELD_LEVEL
	level.Value = YIELD_FULL
	local unit: Unit = {
		name = name,
		element = element,
		join = join,
		pieces = capture(element, skip),
		level = level,
		tween = nil,
		faint = false,
		clearSince = nil,
		appearUntil = 0,
		shown = element.Visible,
	}
	level.Changed:Connect(function(value: number)
		drawUnit(unit, value)
	end)
	ClientState.setHook(element, Attr.RowYield, "")
	ClientState.setHook(element, Attr.RowYieldSpeaker, "")
	return unit
end

-- The four units (2), once the row's pieces are found: the marker's caption joins the marker, and
-- the purse's "+N" float is not a piece.
local function initYield(gui: ScreenGui)
	_hudGui = gui
	ClientState.setHook(gui, Attr.RowYieldUnits, "")
	ClientState.setHook(gui, Attr.RowYieldRects, "")
	for _, name in YIELD_UNITS do
		local element: GuiObject? = ClientState.find(gui, name, "GuiObject")
		if element then
			local join = if element == _marker then _caption else nil
			local skip = if element == _purse then _gainLabel else nil
			local unit = newUnit(name, element, join, skip)
			table.insert(_units, unit)
			if element == _chip then
				_chipUnit = unit
			end
		end
	end
end

-- The row -----------------------------------------------------------------------------------------

-- An element's size without its pop (a UIScale mid-pop must not shove the row).
local function unscaled(element: GuiObject, scale: UIScale?): Vector2
	local factor = if scale then math.max(scale.Scale, MIN_POP) else 1
	return element.AbsoluteSize / factor
end

-- The marker has a place in the row once the first result came (or while it is staged for the first
-- card), except while the satchel shows Treats. During a full weigh-in it keeps that place aside.
local function markerInRow(): boolean
	return (_markerOn or _staged) and Satchel.currentTab() ~= TREATS_TAB
end

local showCaption: (kind: string) -> () -- the marker's caption (the round marker, below)

-- Shows or hides the marker by that rule; true when it changed. A caption that waited while the
-- marker was hidden shows once it is back, after its pop.
local function syncMarker(): boolean
	local marker = _marker
	if marker == nil then
		return false
	end
	local wanted = markerInRow() and not _asideHidden
	if marker.Visible == wanted then
		return false
	end
	marker.Visible = wanted
	if not wanted and not _asideHidden then
		_laidOut[marker] = nil -- hidden for Treats: it comes back in place, not sliding
	end
	local pending = _captionPending
	if wanted and pending then
		_captionPending = nil
		task.delay(Motion.PopSeconds, showCaption, pending)
	end
	return true
end

-- An element moves to its row place: a settle when it already stood in the row, at once when it is
-- just appearing; a newer move replaces a running one.
local function moveTo(element: GuiObject, goal: UDim2, animate: boolean)
	local running = _moves[element]
	if running then
		running:Cancel()
		_moves[element] = nil
	end
	if animate and _laidOut[element] then
		_moves[element] = Fx.tween(element, "settle", { Position = goal })
	else
		element.Position = goal
	end
	_laidOut[element] = true
end

-- The top-row centring rule (handoff 1): the purse, the chip and the marker that show are centred as
-- one row, a gap of ROW_GAP_PX at design scale between them (the chip alone when nothing else shows);
-- the marker stands by its centre. Drop 4 (handoff 1.1): the event chip's top-left corner goes
-- under the row on the left, EVENT_CHIP_GAP_PX at design scale below the row's tallest piece.
local function layoutTop(animate: boolean)
	local purseSize = unscaled(_purse, _pursePop)
	local chipSize = unscaled(_chip, _chipPress)
	local marker = _marker
	local markerSize = if marker then unscaled(marker, _markerPop) else Vector2.zero
	_sizes = { purseSize, chipSize, markerSize }
	local withPurse = _purse.Visible
	local withMarker = marker ~= nil and markerInRow()
	local gap = ROW_GAP_PX * purseSize.Y / DESIGN_ROW_PX
	local eventChip = _eventChip
	if eventChip then
		local rowHeight = math.max(purseSize.Y, chipSize.Y, if withMarker then markerSize.Y else 0)
		local below = _rowY.Offset + rowHeight + EVENT_CHIP_GAP_PX * purseSize.Y / DESIGN_ROW_PX
		eventChip.AnchorPoint = Vector2.zero
		eventChip.Position = UDim2.new(EVENT_CHIP_X_SCALE, 0, _rowY.Scale, below)
	end
	local total = chipSize.X
	if withPurse then
		total += purseSize.X + gap
	end
	if withMarker then
		total += gap + markerSize.X
	end
	local left = -total / 2
	if withPurse then
		_purse.AnchorPoint = Vector2.zero
		moveTo(_purse, UDim2.new(UDim.new(0.5, left), _rowY), animate)
		left += purseSize.X + gap
	end
	if _aside then
		return
	end
	_chip.AnchorPoint = Vector2.zero
	moveTo(_chip, UDim2.new(UDim.new(0.5, left), _rowY), animate)
	if marker and withMarker then
		marker.AnchorPoint = CENTRE
		local x = UDim.new(0.5, left + chipSize.X + gap + markerSize.X / 2)
		local y = UDim.new(_rowY.Scale, _rowY.Offset + markerSize.Y / 2)
		moveTo(marker, UDim2.new(x, y), animate)
	end
end

-- A real resize (the screen, a font) re-lays the row; a pop's size change does not.
local function relayout()
	local marker = _marker
	local now = {
		unscaled(_purse, _pursePop),
		unscaled(_chip, _chipPress),
		if marker then unscaled(marker, _markerPop) else Vector2.zero,
	}
	for index, size in now do
		local last = _sizes[index]
		if last == nil or (size - last).Magnitude > RELAYOUT_PX then
			layoutTop(false)
			return
		end
	end
end

-- The purse --------------------------------------------------------------------------------------

local function eligible(): boolean
	return ClientState.sold() >= 1 or ClientState.coins() > 0
end

local function reveal()
	_purse.Visible = true
	Fx.popIn(_pursePop, MIN_POP)
	layoutTop(true)
end

local function setCoinsText(value: number)
	_coinsLabel.Text = ClientState.formatWhole(math.floor(value + 0.5))
end

-- "+N" drifts down and fades; a timer hides it, so it clears even where tweens stall.
local function floatGain(gain: number)
	local label = _gainLabel
	if label == nil then
		return
	end
	_gainToken += 1
	local token = _gainToken
	label.Text = ClientState.copy("PurseGain", { coins = gain })
	label.Visible = true
	label.TextTransparency = 0
	label.Position = _gainHome
	local drop = _gainHome + UDim2.fromScale(0, GAIN_DROP_SCALE)
	Fx.tween(label, "settle", { Position = drop, TextTransparency = 1 }, GAIN_FADE_SECONDS)
	task.delay(GAIN_FADE_SECONDS, function()
		if _gainToken == token then
			label.Visible = false
		end
	end)
end

-- The purse always lands on the exact total: set at once, or counted by a tween and then set when
-- the count's time is up.
local function countTo(target: number, animate: boolean)
	local from = _shownCoins
	_shownCoins = target
	_countToken += 1
	local token = _countToken
	if _countTween then
		_countTween:Cancel()
	end
	if not animate or from == target then
		_count.Value = target
		setCoinsText(target)
		return
	end
	local gain = target - from
	local share = math.clamp(math.log10(math.abs(gain)) / BIG_GAIN_DIGITS, 0, 1)
	local seconds = Motion.CountMinSeconds
		+ (Motion.CountMaxSeconds - Motion.CountMinSeconds) * share
	_count.Value = from
	setCoinsText(from)
	_countTween = Fx.tween(_count, "count", { Value = target }, seconds)
	task.delay(seconds, function()
		if _countToken == token then
			setCoinsText(target)
		end
	end)
	if gain > 0 then
		-- Drop 4.1.1 (handoff 179 4.4): the count and the "+N" float keep the purse full
		_purseBeatUntil = os.clock() + math.max(seconds, GAIN_FADE_SECONDS)
		Fx.bump(_pursePop, PURSE_PEAK)
		Sfx.play("Coins")
		floatGain(gain)
	end
end

local function renderPurse()
	if next(_holders) ~= nil then
		return -- a moment or the result card is flying coins here; the last release counts them
	end
	if not _purse.Visible and eligible() then
		reveal()
	end
	countTo(ClientState.coins(), _coinsKnown)
	_coinsKnown = ClientState.isReady()
end

-- A named holder (Weigh, Quick, Contest) holds the purse while its coins fly in; the purse counts to
-- Coins, with the Coins beat, once no holder is left. A holder clears itself after
-- Contest.PurseHoldMaxSeconds, so a hold whose coins never land (a dropped card) cannot stick.
function Hud.holdPurse(holder: string)
	_holdToken += 1
	local token = _holdToken
	_holders[holder] = token
	task.delay(Tuning.PurseHoldMaxSeconds, function()
		if _holders[holder] == token then
			Hud.releasePurse(holder)
		end
	end)
end
function Hud.releasePurse(holder: string)
	_holders[holder] = nil
	renderPurse()
end
-- Whether a holder still holds the purse (the card flies its coins only then).
function Hud.isHolding(holder: string): boolean
	return _holders[holder] ~= nil
end
-- The purse appears while still held (the first weigh-in's coins fly to it at 2.4 s).
function Hud.revealPurse()
	if not _purse.Visible and eligible() then
		reveal()
	end
end
function Hud.purseIcon(): GuiObject
	return ClientState.find(_purse, "CoinIcon", "GuiObject") or _purse
end

-- The chip ---------------------------------------------------------------------------------------

-- The Ribbon goal's best so far (A9): a pale fill to its standing and a small ink flag at that point,
-- drawn under the bar only while it is above the bar; a replant leaves it in place.
local function renderGhost(progress: GuiObject?, fill: GuiObject?, goal: Goal, reason: string)
	local ghostFrame = ClientState.find(progress, "Ghost", "GuiObject")
	local flag = ClientState.find(progress, "Flag", "GuiObject")
	local ghost = if goal.kind == "Ribbon" and goal.progress ~= nil then goal.ghost else nil
	local shown = ghost ~= nil and ghost > (goal.progress or 0) + GHOST_MARGIN
	for _, tween in { _ghostTween, _flagTween } :: { Tween? } do
		if tween then
			tween:Cancel() -- a count still running must not overwrite the new point
		end
	end
	_ghostTween, _flagTween = nil, nil
	if ghostFrame then
		ghostFrame.Visible = shown
	end
	if flag then
		flag.Visible = shown
	end
	if ghost == nil or not shown then
		return
	end
	local size = UDim2.fromScale(ghost, 1)
	local point = UDim2.fromScale(ghost, 0.5)
	if ghostFrame then
		ghostFrame.BackgroundColor3 = if fill
			then fill.BackgroundColor3
			else ghostFrame.BackgroundColor3
		if reason == "new" then
			ghostFrame.Size = size
		else
			_ghostTween = Fx.tween(ghostFrame, "count", { Size = size })
		end
	end
	if flag then
		if reason == "new" then
			flag.Position = point
		else
			_flagTween = Fx.tween(flag, "count", { Position = point })
		end
	end
end

local function renderChip(goal: Goal, reason: string)
	local icon = ClientState.find(_chip, "Icon", "ImageLabel")
	if icon then
		icon.Image = goal.image
	end
	local label = ClientState.find(_chip, "GoalLabel", "TextLabel")
	if label then
		label.Text = goal.text
	end
	local progress = ClientState.find(_chip, "Progress", "GuiObject")
	local fill = ClientState.find(progress, "Fill", "GuiObject")
	local bar = goal.progress ~= nil
		and (
			goal.kind == "FirstRibbon"
			or goal.kind == "Ribbon"
			or goal.kind == "Plot"
			or goal.kind == "FairCard"
		)
	if progress then
		progress.Visible = bar
	end
	if fill and bar then
		fill.BackgroundColor3 = goal.barColor or fill.BackgroundColor3
		local size = UDim2.fromScale(goal.progress or 0, 1)
		if _fillTween then
			_fillTween:Cancel() -- a count still running must not overwrite the new size
			_fillTween = nil
		end
		if reason == "new" then
			fill.Size = size
		else
			_fillTween = Fx.tween(fill, "count", { Size = size })
		end
	end
	renderGhost(progress, fill, goal, reason)
	local pips = ClientState.find(_chip, "Pips", "GuiObject")
	if pips then
		pips.Visible = goal.pips ~= nil
		for index, found in goal.pips or {} do
			local pip = ClientState.find(pips, "Pip" .. index, "GuiObject")
			if pip then
				pip.BackgroundColor3 = if found then PIP_FOUND else PIP_MISSING
				local rest = if found then 0 else PIP_MISSING_TRANSPARENCY
				setRest(_chipUnit, pip, FADE_BACKGROUND, rest) -- faint while the chip yields
			end
		end
	end
	local glow = ClientState.find(_chip, "DoneGlow", "GuiObject")
	if reason == "punch" then
		-- Drop 5 (rebase 185): a punch's count wins the row like a done line, for its count
		_chipBeatUntil = math.max(_chipBeatUntil, os.clock() + Motion.CountMinSeconds)
	elseif reason == "done" then
		_doneToken += 1
		local token = _doneToken
		_chipBeatUntil = os.clock() + Balance.Goals.DoneShowSeconds -- handoff 179 4.4: full
		if glow then
			glow.Visible = true
		end
		Fx.bump(_chipPress, DONE_PEAK)
		if goal.kind ~= "FairCard" then
			Sfx.play("GoalDone") -- Drop 5 (231a #3): a full card chimes once, in FairCard's moment
		end
		task.delay(Balance.Goals.DoneShowSeconds, function()
			if glow and _doneToken == token then
				glow.Visible = false
			end
		end)
	elseif reason == "new" and not _aside and _chip.Visible then
		if glow then
			glow.Visible = false
		end
		local home = _chip.Position
		_chip.Position = home - UDim2.fromScale(0, CHIP_SETTLE_DROP)
		Fx.tween(_chip, "settle", { Position = home })
	end
end

-- During a full weigh-in the chip and the marker step aside (up by their height, then hidden) and
-- keep their places in the row.
function Hud.stepAside()
	if _aside then
		return
	end
	_aside = true
	local marker = _marker
	for _, element in { _chip, if marker and marker.Visible then marker else nil } :: { GuiObject? } do
		if element then
			local running = _moves[element]
			if running then
				running:Cancel()
			end
			local up = element.Position - UDim2.fromOffset(0, element.AbsoluteSize.Y)
			_moves[element] = Fx.tween(element, "leave", { Position = up })
		end
	end
	task.delay(Motion.LeaveSeconds, function()
		if _aside then
			_asideHidden = true
			_chip.Visible = false
			syncMarker()
		end
	end)
end

-- At the return they slide back with the next goal (settle).
function Hud.stepBack()
	if not _aside then
		return
	end
	_aside = false
	_asideHidden = false
	_chip.Visible = true
	syncMarker()
	layoutTop(true)
end

-- The round marker -------------------------------------------------------------------------------

-- MarkerPlace: 0 the bell (no entry this round), 1-3 the place medal, 4 the entry ribbon.
local function placeOf(contest: ClientState.Contest): number
	if contest.entryLbs <= 0 then
		return 0
	elseif contest.place >= 1 and contest.place <= PODIUM_PLACES then
		return contest.place
	end
	return ENTRY_PLACE
end

-- A contest newcomer: the kept counts are published and ContestEntered is below
-- Contest.MarkerCaptionEntries. Only a newcomer sees the marker's caption.
local function newcomer(): boolean
	local ribbons = ClientState.ribbons()
	return ribbons ~= nil and ribbons.entered < Tuning.MarkerCaptionEntries
end

-- The caption's end: hidden and blank, at its home and full scale.
local function hideCaption()
	local caption = _caption
	if caption == nil then
		return
	end
	caption.Visible = false
	caption.Position = _captionHome
	if _captionPop then
		_captionPop.Scale = 1
	end
	if _captionLabel then
		_captionLabel.Text = ""
	end
	ClientState.setHook(caption, Attr.CaptionKind, "")
end

local function panelOpen(): boolean
	return ClientState.openPanelName() ~= nil
end

-- The round's own caption now (Drop 4): Now through the ceremony, else Countdown to the round's end
-- on server time; "" while no round is known.
local function roundCaption(): (string, string)
	local contest = ClientState.contest()
	local now = ClientState.serverNow()
	if contest.ceremonyUntil > now then
		return CAPTION_NOW, ClientState.copy("MarkerNow")
	elseif contest.endsAt > now then
		local time = ClientState.formatClock(contest.endsAt - now)
		return CAPTION_COUNTDOWN, ClientState.copy("MarkerCountdown", { time = time })
	end
	return "", ""
end

-- The caption shows words of a kind: it settles in under the pill (from CAPTION_DROP_PX above and
-- PopScale CAPTION_POP_FROM), or, showing already, takes them, with a bump when the kind changed.
local function presentCaption(text: string, kind: string)
	local caption, label = _caption, _captionLabel
	if caption == nil or label == nil then
		return
	end
	local changed = caption:GetAttribute(Attr.CaptionKind) ~= kind
	if label.Text ~= text then
		label.Text = text
	end
	ClientState.setHook(caption, Attr.CaptionKind, kind)
	local pop = _captionPop
	if caption.Visible then
		if changed then
			Fx.bump(pop, CAPTION_PEAK)
		end
		return
	end
	caption.Position = _captionHome - UDim2.fromOffset(0, CAPTION_DROP_PX)
	caption.Visible = true
	Fx.tween(caption, "settle", { Position = _captionHome })
	if pop then
		pop.Scale = CAPTION_POP_FROM
		Fx.tween(pop, "settle", { Scale = 1 })
	end
end

-- The round's caption (Clarity fix 1), once a second and on a change: for everyone while the marker
-- shows and no panel is open (handoff 1.2's proposal: the open satchel covers it), unless a held
-- caption shows its own words.
local function renderCaption()
	local caption, marker = _caption, _marker
	if caption == nil or marker == nil or _captionHolding then
		return
	end
	local kind, text = roundCaption()
	if not _markerOn or not marker.Visible or panelOpen() or kind == "" then
		if caption.Visible then
			hideCaption()
		end
		return
	end
	presentCaption(text, kind)
end

-- A held caption (handoff 66 item 4) once the marker is on: Call (MarkerCaptionCall, while all
-- five lanterns are lit) for everyone; Next (MarkerCaptionNext) and Place (the marker's place in
-- the place tag's words: PlaceSoFar for 1-3, hook "Place"; PlaceEntered for the entry ribbon, hook
-- "Entered"; nothing at 0) for a contest newcomer. While the marker is hidden (aside or Treats) or
-- a panel is open the newest kind waits for it. It replaces the round's words for
-- Contest.MarkerCaptionSeconds, then they come back with a bump; a newer held caption changes the
-- words and restarts the hold.
function showCaption(kind: string)
	local caption, label, marker = _caption, _captionLabel, _marker
	if caption == nil or label == nil or marker == nil or not _markerOn then
		return
	end
	if kind ~= CAPTION_CALL and not newcomer() then
		return
	end
	if not marker.Visible or panelOpen() then
		_captionPending = kind
		return
	end
	local text, hook = "", kind
	if kind == CAPTION_NEXT then
		text = ClientState.copy("MarkerCaptionNext")
	elseif kind == CAPTION_CALL and _pips == LANTERNS then
		text = ClientState.copy("MarkerCaptionCall")
	elseif kind == CAPTION_PLACE and _place >= 1 and _place <= PODIUM_PLACES then
		text = ClientState.copy("PlaceSoFar", { place = ClientState.copy("Place" .. _place) })
	elseif kind == CAPTION_PLACE and _place == ENTRY_PLACE then
		text, hook = ClientState.copy("PlaceEntered"), CAPTION_ENTERED
	end
	if text == "" then
		return
	end
	_captionToken += 1
	local token = _captionToken
	_captionHolding = true
	presentCaption(text, hook)
	task.delay(Motion.SettleSeconds + Tuning.MarkerCaptionSeconds, function()
		if _captionToken ~= token then
			return
		end
		_captionHolding = false
		renderCaption()
	end)
end

-- A panel opened or closed: a held caption under a panel ends at once (the round's words come back
-- when it closes), and a held caption that waited for the panel shows once it closes.
local function onPanel()
	local marker = _marker
	if panelOpen() and _captionHolding then
		_captionToken += 1
		_captionHolding = false
		hideCaption()
	end
	local pending = _captionPending
	if pending and not panelOpen() and marker and marker.Visible then
		_captionPending = nil
		task.delay(Motion.PopSeconds, showCaption, pending)
	end
	renderCaption()
end

local function renderPlace()
	local marker = _marker
	if marker == nil then
		return
	end
	local place = placeOf(ClientState.contest())
	if place == _place then
		return
	end
	local first = _place < 0
	_place = place
	local medaled = place >= 1 and place <= PODIUM_PLACES
	if _bell then
		_bell.Visible = place == 0
	end
	if _entryIcon then
		_entryIcon.Visible = place == ENTRY_PLACE
	end
	if _medal then
		_medal.Visible = medaled
	end
	if medaled then
		local color = _placeColors[place]
		if _medalDisc and color then
			_medalDisc.BackgroundColor3 = color
		end
		if _medalLabel then
			_medalLabel.Text = tostring(place)
		end
	end
	ClientState.setHook(marker, Attr.MarkerPlace, place)
	if not first and _markerOn and marker.Visible then
		Fx.bump(_markerPop, MARKER_PEAK)
	end
	if not first and place >= 1 then
		-- A newcomer's caption names the new place. It waits a moment, so a full weigh-in for the
		-- same harvest steps aside first; the caption then waits for its step back.
		task.delay(CAPTION_PLACE_WAIT_SECONDS, showCaption, CAPTION_PLACE)
	end
end

-- The call (lantern 5): one glow and a pop; no sound (the bell is heard from the world).
local function glowAtCall()
	local glow = _markerGlow
	_markerGlowToken += 1
	local token = _markerGlowToken
	if glow then
		glow.Visible = true
	end
	local marker = _marker
	if _markerOn and marker and marker.Visible then
		Fx.bump(_markerPop, MARKER_PEAK)
	end
	task.delay(Tuning.MarkerGlowSeconds, function()
		if glow and _markerGlowToken == token then
			glow.Visible = false
		end
	end)
end

-- The pips follow the podium's lanterns by the same server-time rule (ContestRound.lanternsLit), on
-- change only: all five through a ceremony, dark at its end, pip 1 again 7 s into the round.
local function renderPips()
	local marker = _marker
	if marker == nil then
		return
	end
	local contest = ClientState.contest()
	local lit = 0
	if contest.endsAt > 0 then
		local now = ClientState.serverNow()
		lit = ContestRound.lanternsLit(now, contest.startsAt, contest.endsAt, contest.ceremonyUntil)
	end
	if lit == _pips then
		return
	end
	local previous = _pips
	_pips = lit
	for index = 1, LANTERNS do
		local flame = _flames[index]
		if flame then
			flame.Visible = index <= lit
		end
	end
	ClientState.setHook(marker, Attr.LanternsLit, lit)
	if previous == LANTERNS - 1 and lit == LANTERNS then
		glowAtCall()
		showCaption(CAPTION_CALL)
	end
end

-- A tap: UiTap, a pop and the trail to the podium's ViewMark.
local function tapMarker()
	Sfx.play("UiTap")
	Fx.bump(_markerPop, MARKER_PEAK)
	local mark = Podium.viewMark()
	if mark then
		Trail.show(mark, TRAIL_PODIUM)
	end
end

-- The kept counts come once per join: a player who has entered a weigh-off sees the marker from now on.
local function onRibbons()
	if _ribbonsSeen then
		return
	end
	local ribbons = ClientState.ribbons()
	if ribbons == nil then
		return
	end
	_ribbonsSeen = true
	if ribbons.entered >= 1 and not _markerOn then
		_markerOn = true
		if syncMarker() then
			Fx.popIn(_markerPop, MIN_POP)
			layoutTop(true)
		end
		Hud.captionNext() -- a newcomer's join: the caption names the marker as it appears
	end
end

-- The marker the result card leaves into (ContestCard). Before the first result it is still hidden: it
-- is staged (shown at MIN_POP and laid out in the row) so the card can aim at its centre.
function Hud.markerIcon(): GuiObject?
	local marker = _marker
	if marker == nil then
		return nil
	end
	if not _markerOn and not _staged then
		_staged = true
		if _markerPop then
			_markerPop.Scale = MIN_POP
		end
		if syncMarker() then
			layoutTop(true)
		end
	end
	return marker
end

-- The card arrived (or was dropped): the first result reveals the marker (it pops in; from now on it
-- shows at every join); a later result pops it.
function Hud.revealMarker()
	local marker = _marker
	if marker == nil then
		return
	end
	if _markerOn then
		if marker.Visible then
			Fx.bump(_markerPop, MARKER_PEAK)
		end
		return
	end
	Hud.markerIcon()
	_markerOn = true
	_staged = false
	if marker.Visible then
		Fx.popIn(_markerPop, MIN_POP)
	elseif _markerPop then
		_markerPop.Scale = 1 -- the satchel shows Treats: it appears at full size when that closes
	end
end

-- A result card left into the marker, or was dropped (ContestCard): a newcomer's caption reads
-- "Next weigh-off", after the marker's own pop.
function Hud.captionNext()
	task.delay(Motion.PopSeconds, showCaption, CAPTION_NEXT)
end

-- ContestCeremony (Notify): the pips pulse once at the weigh-off (A2).
function Hud.weighOffPulse()
	Fx.bump(_pulse, PULSE_PEAK)
end

-- The bag ----------------------------------------------------------------------------------------

-- A seed gained (FreeSeed, a buy, gift seeds) or a rosette in the satchel: the bag wiggles and its
-- badge pops.
function Hud.bagPop()
	if _bagIcon then
		Fx.wiggle(_bagIcon, WIGGLE_DEGREES)
	end
	Fx.bump(_badgePop, BADGE_PEAK)
end

function Hud.bagButton(): GuiObject
	return _bag
end

-- Standing at an empty own plot holding seeds, or on TutorialStep 0 with the free seed.
local function renderBagGlow()
	local glow = _bagGlow
	if glow == nil then
		return
	end
	local atEmpty = false
	for slotIndex, ref in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		local anchor = ref.anchor
		if state and anchor and state.unlocked and state.crop == "" then
			atEmpty = atEmpty
				or ClientState.flatDistance(anchor.Position) <= Balance.Ui.PromptDistanceStuds
		end
	end
	local step = ClientState.step() == Content.TutorialSteps.Start
	local on = ClientState.canAct() and ClientState.totalSeeds() > 0 and (atEmpty or step)
	if on == glow.Visible then
		return
	end
	glow.Visible = on
	if _glowTween then
		_glowTween:Cancel()
		_glowTween = nil
	end
	if on then
		glow.BackgroundTransparency = GLOW_FROM
		local goal = { BackgroundTransparency = GLOW_TO }
		_glowTween = Fx.tween(glow, "float", goal, Motion.PlotInvitePulseSeconds)
	end
end

local function renderBag()
	local total = ClientState.totalSeeds()
	if _badge then
		_badge.Visible = total > 0
		local label = ClientState.find(_badge, "CountLabel", "TextLabel")
		if label then
			label.Text = ClientState.formatWhole(total)
		end
	end
	if _seedsKnown and total > _seeds then
		Hud.bagPop()
	elseif _seedsKnown and total ~= _seeds then
		Fx.bump(_badgePop, BADGE_PEAK)
	end
	_seeds = total
	_seedsKnown = ClientState.isReady()
	renderBagGlow()
end

-- Once per server second: the bag glow follows the player; the pips and the caption follow the
-- round; Drop 4.1.1: RowYieldRects names the footprints.
function Hud.onSecond()
	renderBagGlow()
	renderPips()
	renderCaption()
	writeYieldRects()
end

-- Drop 4.1.1 (handoff 179 10): a module whose lines the row yields to adds its footprints here
-- (FairClient adds FairLife's and FolkTalk's, so Hud requires neither); a source that errors is
-- dropped for the session.
function Hud.addYieldSource(source: (ClientState.FootprintSink) -> ())
	table.insert(_yieldSources, source)
end

-- Drop 4.1.1 (handoff 179 4): every frame, the last render step (after the people and the bubble
-- have moved): this frame's footprints, then each unit's rule. Settled, it writes nothing.
function Hud.onRender()
	_footprintCount = 0
	for index = #_yieldSources, 1, -1 do
		local ok, problem = pcall(_yieldSources[index], addFootprint)
		if not ok then
			table.remove(_yieldSources, index)
			warn("Hud: a yield source failed and is dropped for the session: " .. tostring(problem))
		end
	end
	local now = os.clock()
	local panel = ClientState.openPanelName() ~= nil
	for _, unit in _units do
		stepUnit(unit, now, panel)
	end
end

local function initMarker(gui: ScreenGui)
	local marker: GuiButton? = ClientState.find(gui, "RoundMarker", "GuiButton")
	_marker = marker
	if marker == nil then
		return
	end
	_markerPop = ClientState.find(marker, "PopScale", "UIScale")
	_markerGlow = ClientState.find(marker, "Glow", "GuiObject")
	_bell = ClientState.find(marker, "Bell", "GuiObject")
	_medal = ClientState.find(marker, "Medal", "GuiObject")
	_medalDisc = ClientState.find(_medal, "Disc", "GuiObject")
	_medalLabel = ClientState.find(_medal, "PlaceLabel", "TextLabel")
	_entryIcon = ClientState.find(marker, "EntryIcon", "GuiObject")
	local lanterns = ClientState.find(marker, "Lanterns", "GuiObject")
	_pulse = ClientState.find(lanterns, "PulseScale", "UIScale")
	for index = 1, LANTERNS do
		local lantern = ClientState.find(lanterns, "Lantern" .. index, "GuiObject")
		local flame = ClientState.find(lantern, "Flame", "GuiObject")
		if flame then
			_flames[index] = flame
			flame.Visible = false
		end
	end
	local bell = _bell
	if bell and bell:IsA("ImageLabel") then
		bell.Image = ClientState.itemImage("Bell")
	end
	local entry = _entryIcon
	if entry and entry:IsA("ImageLabel") then
		entry.Image = ClientState.itemImage("Contest_Entry")
	end
	marker.Visible = false
	for _, piece in { _markerGlow, _medal, _entryIcon } :: { GuiObject? } do
		if piece then
			piece.Visible = false
		end
	end
	local caption = ClientState.find(marker, "Caption", "GuiObject")
	_caption = caption
	if caption then
		_captionPop = ClientState.find(caption, "PopScale", "UIScale")
		local face = ClientState.find(caption, "Face", "GuiObject")
		_captionLabel = ClientState.find(face, "CaptionLabel", "TextLabel")
		_captionHome = caption.Position
		hideCaption()
	end
	ClientState.setHook(marker, Attr.LanternsLit, 0)
	ClientState.setHook(marker, Attr.MarkerPlace, 0)
	marker.Activated:Connect(tapMarker)
	marker:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
end

function Hud.init(gui: ScreenGui)
	_purse = ClientState.need(gui, "Purse", "Frame")
	_coinsLabel = ClientState.need(_purse, "CoinsLabel", "TextLabel")
	_gainLabel = ClientState.find(_purse, "GainLabel", "TextLabel")
	_pursePop = ClientState.find(_purse, "PopScale", "UIScale")
	_chip = ClientState.need(gui, "GoalChip", "GuiButton")
	_chipPress = ClientState.find(_chip, "PressScale", "UIScale")
	_bag = ClientState.need(gui, "BagButton", "GuiButton")
	_badge = ClientState.find(_bag, "CountBadge", "GuiObject")
	_badgePop = ClientState.find(_badge, "PopScale", "UIScale")
	_bagIcon = ClientState.find(_bag, "BagIcon", "ImageLabel")
	_bagGlow = ClientState.find(_bag, "Glow", "GuiObject")
	_rowY = _chip.Position.Y
	if _gainLabel then
		_gainHome = _gainLabel.Position
		_gainLabel.Visible = false
	end
	local coinIcon = ClientState.find(_purse, "CoinIcon", "ImageLabel")
	if coinIcon then
		coinIcon.Image = ClientState.itemImage("Coin")
	end
	if _bagIcon and _bagIcon:IsA("ImageLabel") then
		_bagIcon.Image = ClientState.itemImage("SeedBag")
	end
	_purse.Visible = false
	if _bagGlow then
		_bagGlow.Visible = false
	end
	_count.Changed:Connect(setCoinsText)
	setCoinsText(0) -- the template's sample number never shows
	local goalLabel = ClientState.find(_chip, "GoalLabel", "TextLabel")
	if goalLabel then
		goalLabel.Text = "" -- blank until GoalPicker's first goal (once the data is in)
	end
	for _, name in { "Progress", "Pips", "DoneGlow" } do
		local piece = ClientState.find(_chip, name, "GuiObject")
		if piece then
			piece.Visible = false
		end
	end
	local progress = ClientState.find(_chip, "Progress", "GuiObject")
	for _, name in { "Ghost", "Flag" } do
		local piece = ClientState.find(progress, name, "GuiObject")
		if piece then
			piece.Visible = false
		end
	end
	initMarker(gui)
	_eventChip = ClientState.find(gui, "EventChip", "GuiObject")
	initYield(gui)
	_chip.Activated:Connect(GoalPicker.tap)
	_bag.Activated:Connect(function()
		Satchel.open("Seeds", 0)
	end)
	GoalPicker.onChanged(renderChip)
	for _, element in { _purse, _chip } :: { GuiObject } do
		element:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	end
	ClientState.on(Section.Coins, renderPurse)
	ClientState.on(Section.Sold, renderPurse)
	ClientState.on(Section.Data, renderPurse)
	ClientState.on(Section.Seeds, renderBag)
	for _, section in { Section.Tutorial, Section.Data, Section.Patch } do
		ClientState.on(section, renderBagGlow)
	end
	ClientState.on(Section.Contest, function()
		renderPlace()
		renderPips()
		renderCaption()
	end)
	ClientState.on(Section.Ribbons, onRibbons)
	ClientState.on(Section.Panel, function()
		if syncMarker() then
			layoutTop(true)
		end
		onPanel()
	end)
	layoutTop(false)
	renderPlace()
	renderPips()
end

return Hud
