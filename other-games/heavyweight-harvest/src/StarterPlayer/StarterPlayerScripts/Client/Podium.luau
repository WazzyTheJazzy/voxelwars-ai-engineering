--!strict
-- Podium: the weigh-off podium beside the stage, for every client (architecture-v2-drop2 A1, A5, A7,
-- A8, B9, C1; Game Master decisions 10 and 14). Three display pumpkins (PodiumPumpkin1..3 in
-- Workspace.ClientFx.Podium, clones of Assets.PumpkinPreview, inert) stand on Step1..3, dressed by
-- PumpkinLook at the Contest display size, over their plates (medal, name, lbs; a grower's straw face
-- and sun hat; PlateEmpty on an empty place). The five lanterns follow ContestRound.lanternsLit (Neon
-- in the lantern colour when lit, their own paper when dark, LanternLight near the podium); the
-- fifth is the call: the bell swings, WeighOffBell sounds and the host walks over with HostCall. The
-- ceremony runs from the ContestCeremony row: the fanfare, 3rd, 2nd and 1st hop with confetti and the
-- light under 1st, HostWinners, the clear and the new round hopping on.
-- Between ceremonies the standings follow the replicated Podium attributes (ClientState.contest()),
-- never while they are frozen: an entry that stays keeps its step, one that moves slides, a
-- player's new entry hops from the scale at its show's LandAt + PodiumHopAfterLandSeconds (the show
-- is hidden here from then; this player's own entry waits for WeighIn's hand-over, hopFrom, or for
-- the moment lock to end, then pops on), a grower swaps with its trolley pumpkin by a fade
-- (decision 10), and an entry that leaves hops off. Names come from the Player by UserId
-- (PlateNameAway once that player has gone) or Content.FairGrowers. The server owns every standing;
-- this module only draws them.
-- Hooks: Map.Hub.Podium ShownRound and CeremonyPhase; ClientFx.Podium.PodiumPumpkin1..3 Lbs,
-- UserId, Grower. hopFrom answers whether the podium took the pumpkin. Every draw of a player's
-- entry takes the show on the scale that carries its weight (join: an arrival, the hop, the
-- re-fill; drawNow: the ceremony row, a joiner's first view), and WeighIn drops its copy the moment
-- the podium owns this player's show (ownsShow), so a pumpkin weighed in a round's last seconds or
-- during a ceremony is never on the scale and on the podium at once (client part 1, ISSUE #1; Game
-- Master decision 18).
-- Drop 3 (#44): a grower's plate also shows PlateGui.GrowerMark (Copy.PlateGrowerMark) under the
-- name; a player's plate hides it.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ContestRound = require(ReplicatedStorage.Shared.ContestRound)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type PodiumPlace = ClientState.PodiumPlace

-- A podium place as the card's mini podium shows it (kept from the ceremony's row).
export type SnapshotPlace = {
	place: number,
	lbs: number,
	cropIndex: number,
	mutationIndex: number,
	userId: number,
	grower: number,
	name: string,
}
export type Snapshot = { endsAt: number, places: { SnapshotPlace } }

-- What a display pumpkin is doing.
type Move = {
	kind: string, -- "arc", "slide", "pop", "hop", "off" or "shrink"
	startAt: number,
	seconds: number,
	fromCFrame: CFrame,
	toCFrame: CFrame,
	fromScale: number,
	toScale: number,
	height: number, -- the arc's or the hop's height in studs
	peak: number, -- a hop's scale at its top (1 = none)
	landing: boolean, -- PodiumHop and a bump when an arc lands
	done: (() -> ())?,
}
type Display = {
	model: Model,
	parts: { BasePart },
	cframe: CFrame,
	scale: number,
	fade: number, -- every part's LocalTransparencyModifier (1 = hidden)
	move: Move?,
	spare: boolean, -- a pumpkin hopping off while its place takes another
}
type Plate = {
	face: GuiObject?,
	medalPop: UIScale?,
	sunHat: GuiObject?,
	name: TextLabel?,
	lbs: TextLabel?,
	empty: TextLabel?,
	growerMark: TextLabel?, -- a grower's plate only (Copy.PlateGrowerMark; Drop 3, #44)
	nameSize: UDim2, -- a player's NameLabel as built
	growerNameSize: UDim2, -- a grower's: it ends left of the sun hat (decision 14 #6)
}
type Lantern = { part: BasePart, color: Color3, material: Enum.Material }
type Trolley = { pumpkin: BasePart, from: number, to: number, startAt: number }
type Ceremony = { token: number, startAt: number }
-- How a joining entry reaches its step.
type Arrival = { kind: string, cframe: CFrame?, scale: number, show: Instance? }
type HandOver = { userId: number, cframe: CFrame, at: number }

local Tuning = Balance.Contest
local Motion = Balance.Motion
local Visual = Balance.Visual
local Attr = Content.Attributes

local PLACES = 3 -- Step1..3, Plate1..3, PodiumPumpkin1..3
local LANTERNS = #Tuning.LanternAtShare -- Lantern1..5 under the beam, one per share of the round
local DISPLAY_FORMAT = "PodiumPumpkin%d"
local SPARE_NAME = "PodiumPumpkinLeaving"
local SHOW_FORMAT = "Show_%d" -- StageService's scale-show models
local KEY_PLAYER_FORMAT = "u%d:%d" -- a player's entry: UserId and lbs (a heavier weigh is a new one)
local KEY_GROWER_FORMAT = "g%d"
local PHASE_NONE, PHASE_CALL, PHASE_CEREMONY, PHASE_CLEAR = "", "Call", "Ceremony", "Clear"
local CLEAR_ORDER = { 3, 2, 1 } -- the clear takes 3rd first
local ARC_SHAPE = 4 -- 4a(1 - a) peaks at 1 when a = 0.5 (the scale flight's shape)
local BACK_OVERSHOOT = 1.70158 -- the Back easing's overshoot (the pop token's style)
local MIN_SCALE = 0.02 -- a display pops up from this scale and shrinks to it
local LAND_BUMP = 1.1 -- a pumpkin that lands from a hop bumps 1 to 1.1 to 1
local CEREMONY_HOP_STUDS = 1 -- the ceremony's hop in place (1st: x FirstHopScale)
local OFF_FORWARD_STUDS = 5 -- a pumpkin hops off toward the plaza, past its step's face ...
local OFF_ARC_STUDS = 3 -- ... in an arc, down to the steps' foot, fading
local CONFETTI_LIFT_STUDS = 1 -- the confetti bursts this far above a pumpkin
local MEDAL_POP_PEAK = 1.15 -- handoff 7: a plate's medal pops 1 to 1.15 to 1 (1st: x FirstHopScale)
local NAME_HAT_GAP = 0.01 -- a grower's name ends this share of the plate left of the sun hat
local PLAYER_FACE = Color3.fromHex("#fbf3df") -- handoff 7: a player's plate
local GROWER_FACE = Color3.fromHex("#f6e7b8") -- handoff 7: a grower's plate, straw
local LANTERN_CORE = Color3.fromHex("#fff0b8") -- handoff 10: a lit lantern's core, the pulse's peak
local LIT_COLOR = Color3.fromHex(Tuning.PulseLightHex) -- a lit lantern and the light under 1st (B12)
local PULSE_LIGHT_NAME = "PulseLight"
local PULSE_LIGHT_SIZE = Vector3.new(0.2, 0.2, 0.2) -- an invisible holder for the light
local PULSE_LIGHT_FRONT_STUDS = 1 -- the light stands this far in front of Step1's face
local HAND_OVER_KEEP_SECONDS = 2 -- a hand-over waits this long for its entry's standings
local DEGREES = math.pi / 180

local localPlayer = Players.LocalPlayer

local Podium = {}

local _folder: Folder? = nil
local _podium: Instance? = nil
local _template: Model? = nil
local _steps: { [number]: BasePart } = {}
local _seats: { [number]: CFrame } = {}
local _plates: { [number]: Plate } = {}
local _lanterns: { [number]: Lantern } = {}
local _bell: BasePart? = nil
local _bellBase = CFrame.identity
local _bellSwingAt: number? = nil
local _viewMark: BasePart? = nil
local _pulseLight: PointLight? = nil
local _pulseAt: number? = nil
local _lanternPulseAt: number? = nil
local _footY = 0 -- the steps' foot (a pumpkin hopping off lands here)
local _displays: { [number]: Display } = {}
local _leaving: { Display } = {} -- spares in use
local _spares: { Display } = {} -- spares parked (unparented)
local _trolleys: { [number]: Trolley } = {}
local _shown: { [number]: PodiumPlace? } = {} -- what each place draws (nil = empty)
local _owned: { [Instance]: boolean } = {} -- scale shows this podium took a pumpkin from
local _ceremony: Ceremony? = nil
local _ceremonyToken = 0
local _snapshot: Snapshot? = nil
local _lit = -1 -- the lanterns drawn lit (-1 before the first draw)
local _drawn = false -- the first standings are drawn (without motion)
local _lastStartsAt = 0
local _diffDueAt: number? = nil -- os.clock() when pending standings may be drawn
local _handOver: HandOver? = nil
local _phase = PHASE_NONE

-- Small helpers ---------------------------------------------------------------------------------

local function keyOf(entry: PodiumPlace?): string?
	if entry == nil or entry.lbs <= 0 then
		return nil
	elseif entry.userId > 0 then
		return string.format(KEY_PLAYER_FORMAT, entry.userId, entry.lbs)
	elseif entry.grower > 0 then
		return string.format(KEY_GROWER_FORMAT, entry.grower)
	end
	return nil
end

local function setPhase(phase: string)
	_phase = phase
	if _podium then
		ClientState.setHook(_podium, Attr.CeremonyPhase, phase)
	end
end

local function setShownRound(endsAt: number)
	if _podium then
		ClientState.setHook(_podium, Attr.ShownRound, endsAt)
	end
end

local function seat(index: number): CFrame
	return _seats[index] or CFrame.identity
end

-- The display size rule (B9): a share of the real diameter, within the step's limits.
local function displayScale(lbs: number): number
	local share = PumpkinLook.diameterOf(lbs) * Tuning.PodiumDisplayShare
	local diameter =
		math.min(Tuning.PodiumMaxDiameterStuds, math.max(Tuning.PodiumMinDiameterStuds, share))
	return diameter / Visual.TemplateDiameterStuds
end

-- A player's DisplayName from the Player (PlateNameAway once that player has left); a grower's name.
local function nameOf(entry: PodiumPlace): string
	if entry.userId > 0 then
		local player = Players:GetPlayerByUserId(entry.userId)
		return if player then player.DisplayName else ClientState.copy("PlateNameAway")
	end
	local grower = Content.FairGrowers[entry.grower]
	return if grower then grower.name else ""
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
end

local function backOut(alpha: number): number
	local t = alpha - 1
	return 1 + (BACK_OVERSHOOT + 1) * t ^ 3 + BACK_OVERSHOOT * t ^ 2
end

-- Display pumpkins ------------------------------------------------------------------------------

local function newDisplay(name: string, parent: Instance?, isSpare: boolean): Display?
	local template = _template
	if template == nil then
		return nil
	end
	local model = template:Clone()
	model.Name = name
	local parts: { BasePart } = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.LocalTransparencyModifier = 1
			table.insert(parts, descendant)
		end
	end
	model.Parent = parent
	return {
		model = model,
		parts = parts,
		cframe = model:GetPivot(),
		scale = 1,
		fade = 1,
		move = nil,
		spare = isSpare,
	}
end

local function setFade(display: Display, fade: number)
	if display.fade ~= fade then
		display.fade = fade
		for _, part in display.parts do
			part.LocalTransparencyModifier = fade
		end
	end
end

local function put(display: Display, cframe: CFrame, scale: number)
	display.cframe = cframe
	display.scale = scale
	display.model:ScaleTo(math.max(scale, MIN_SCALE))
	display.model:PivotTo(cframe)
end

local function dress(display: Display, entry: PodiumPlace)
	local crop = ClientState.rowAt(Content.Crops, entry.cropIndex)
	if crop then
		local mutation = ClientState.rowAt(Content.Mutations, entry.mutationIndex)
		PumpkinLook.apply(display.model, crop, mutation)
	end
	PumpkinLook.setRosette(display.model, entry.lbs)
end

local function setHooks(display: Display, entry: PodiumPlace?)
	ClientState.setHook(display.model, Attr.Lbs, if entry then entry.lbs else 0)
	ClientState.setHook(display.model, Attr.UserId, if entry then entry.userId else 0)
	ClientState.setHook(display.model, Attr.Grower, if entry then entry.grower else 0)
end

local function motion(
	kind: string,
	seconds: number,
	from: CFrame,
	to: CFrame,
	fromScale: number,
	toScale: number
): Move
	return {
		kind = kind,
		startAt = os.clock(),
		seconds = seconds,
		fromCFrame = from,
		toCFrame = to,
		fromScale = fromScale,
		toScale = toScale,
		height = 0,
		peak = 1,
		landing = false,
		done = nil,
	}
end

-- A display done moving: hidden; a spare goes back to the parked pool.
local function park(display: Display)
	setFade(display, 1)
	display.move = nil
	if display.spare then
		local index = table.find(_leaving, display)
		if index then
			table.remove(_leaving, index)
		end
		display.model.Parent = nil
		table.insert(_spares, display)
	end
end

local function takeSpare(): Display?
	local display = table.remove(_spares) or newDisplay(SPARE_NAME, nil, true)
	if display then
		display.model.Parent = _folder
		table.insert(_leaving, display)
	end
	return display
end

-- Shows on the scale ----------------------------------------------------------------------------

-- A player's show on the scale that carries this entry (its weight), or nil.
local function showOf(entry: PodiumPlace): Model?
	local runtime = workspace:FindFirstChild("Runtime")
	local folder = if runtime then runtime:FindFirstChild("ScaleShow") else nil
	local name = string.format(SHOW_FORMAT, entry.userId)
	local show = if folder then folder:FindFirstChild(name) else nil
	if show and show:IsA("Model") and show:GetAttribute(Attr.Lbs) == entry.lbs then
		return show
	end
	return nil
end

-- The podium took this show's pumpkin: it stays hidden here for the rest of its time on the scale.
local function own(show: Instance)
	_owned[show] = true
	for _, descendant in show:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = 1
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Light") then
			local emitter: any = descendant
			emitter.Enabled = false
		end
	end
end

-- Plates and trolleys ---------------------------------------------------------------------------

local function writePlate(index: number, entry: PodiumPlace?)
	local plate = _plates[index]
	if plate == nil then
		return
	end
	local grower = entry ~= nil and entry.userId == 0
	local face = plate.face
	if face then
		local color = if grower then GROWER_FACE else PLAYER_FACE
		if face.BackgroundColor3 ~= color then
			face.BackgroundColor3 = color
		end
	end
	setVisible(plate.sunHat, grower)
	setVisible(plate.name, entry ~= nil)
	setVisible(plate.lbs, entry ~= nil)
	setVisible(plate.empty, entry == nil)
	setVisible(plate.growerMark, grower)
	if grower then
		setText(plate.growerMark, ClientState.copy("PlateGrowerMark"))
	end
	local name = plate.name
	if name then
		local size = if grower then plate.growerNameSize else plate.nameSize
		if name.Size ~= size then
			name.Size = size
		end
	end
	if entry then
		setText(plate.name, nameOf(entry))
		setText(plate.lbs, ClientState.copy("PlateLbs", { lbs = entry.lbs }))
	else
		setText(plate.empty, ClientState.copy("PlateEmpty"))
	end
end

-- A grower's trolley pumpkin is hidden (1) while that grower's pumpkin stands on the podium.
local function fadeTrolley(grower: number, to: number, animate: boolean)
	local trolley = _trolleys[grower]
	if trolley == nil then
		return
	end
	if animate then
		trolley.from, trolley.to = trolley.pumpkin.LocalTransparencyModifier, to
		trolley.startAt = os.clock()
	else
		trolley.pumpkin.LocalTransparencyModifier = to
		trolley.from, trolley.to, trolley.startAt = to, to, 0
	end
end

-- Arriving and leaving --------------------------------------------------------------------------

-- How a joining entry reaches its step: this player's own entry arcs from WeighIn's hand-over, else
-- pops on; another player's arcs from its show on the scale (fromScale: also this player's at the
-- ceremony's re-fill), else pops; a grower pops on as its trolley pumpkin fades.
local function arrivalOf(entry: PodiumPlace, fromScale: boolean): Arrival
	local show = if entry.userId > 0 then showOf(entry) else nil
	if entry.userId > 0 and entry.userId == localPlayer.UserId then
		local handOver = _handOver
		if handOver and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS then
			_handOver = nil
			local scale = PumpkinLook.scaleFor(entry.lbs)
			return { kind = "arc", cframe = handOver.cframe, scale = scale, show = show }
		elseif not fromScale then
			return { kind = "pop", cframe = nil, scale = MIN_SCALE, show = show }
		end
	end
	if show then
		local scale = PumpkinLook.scaleFor(entry.lbs)
		return { kind = "arc", cframe = show:GetPivot(), scale = scale, show = show }
	end
	return { kind = "pop", cframe = nil, scale = MIN_SCALE, show = nil }
end

local function join(index: number, entry: PodiumPlace, arrival: Arrival)
	local display = _displays[index]
	if display == nil then
		return
	end
	local target = seat(index)
	local scale = displayScale(entry.lbs)
	dress(display, entry)
	setFade(display, 0)
	if arrival.show then
		own(arrival.show)
	end
	local from = arrival.cframe
	if arrival.kind == "arc" and from then
		put(display, from, arrival.scale)
		local move = motion("arc", Tuning.HopSeconds, from, target, arrival.scale, scale)
		move.height = Tuning.HopArcStuds
		move.landing = true
		display.move = move
	else
		put(display, target, MIN_SCALE)
		display.move = motion("pop", Motion.PopSeconds, target, target, MIN_SCALE, scale)
		Sfx.playAt("PodiumHop", target.Position)
	end
	if entry.userId == 0 then
		fadeTrolley(entry.grower, 1, true)
	end
end

-- A drawn pumpkin leaves: a player's hops off toward the plaza and fades; a grower's shrinks away
-- while its trolley pumpkin fades back in.
local function leave(display: Display, entry: PodiumPlace, seconds: number)
	local from = display.cframe
	local move: Move
	if entry.userId == 0 then
		fadeTrolley(entry.grower, 0, true)
		move = motion("shrink", seconds, from, from, display.scale, MIN_SCALE)
	else
		local landing = from + from.LookVector * OFF_FORWARD_STUDS
		local to = landing - Vector3.new(0, landing.Position.Y - _footY, 0)
		move = motion("off", seconds, from, to, display.scale, display.scale)
		move.height = OFF_ARC_STUDS
	end
	move.done = function()
		park(display)
	end
	display.move = move
end

-- The entry standing on a place leaves on a spare display (the place's own display is free at once):
-- a player's hops off in HopSeconds, a grower's swaps back to its trolley in GrowerSwapSeconds.
local function sendOff(index: number)
	local old = _shown[index]
	local display = _displays[index]
	if old == nil or display == nil then
		return
	end
	local leaving = takeSpare()
	if leaving then
		dress(leaving, old)
		put(leaving, display.cframe, display.scale)
		setFade(leaving, 0)
		leave(leaving, old, if old.userId == 0 then Tuning.GrowerSwapSeconds else Tuning.HopSeconds)
	elseif old.userId == 0 then
		fadeTrolley(old.grower, 0, true)
	end
	setFade(display, 1)
	display.move = nil
end

-- Drawing the standings -------------------------------------------------------------------------

-- The standings at once, without motion: the first data (a joiner's view, a frozen podium too) and a
-- ceremony row that came before the last arrival was drawn. A player's pumpkin drawn here stands on its
-- step from now: its show on the scale hides (owned), and WeighIn hands its copy over (one pumpkin).
local function drawNow(podium: { PodiumPlace }, roundEndsAt: number)
	local onPodium: { [number]: boolean } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local shown = if keyOf(entry) then entry else nil
		local display = _displays[index]
		_shown[index] = shown
		if display then
			display.move = nil
			if shown then
				dress(display, shown)
				put(display, seat(index), displayScale(shown.lbs))
				setFade(display, 0)
				if shown.userId == 0 then
					onPodium[shown.grower] = true
				else
					local show = showOf(shown)
					if show then
						own(show)
					end
				end
			else
				setFade(display, 1)
			end
			setHooks(display, shown)
		end
		writePlate(index, shown)
	end
	for grower in _trolleys do
		fadeTrolley(grower, if onPodium[grower] then 1 else 0, false)
	end
	setShownRound(roundEndsAt)
end

-- The standings changed outside a ceremony: an entry that stays keeps its step, one that moves
-- slides, a new one arrives, a gone one leaves (on a spare, since its place takes another).
local function applyDiff(podium: { PodiumPlace }, roundEndsAt: number)
	_diffDueAt = nil
	local oldAt: { [string]: number } = {}
	local newAt: { [string]: number } = {}
	for index = 1, PLACES do
		local oldKey = keyOf(_shown[index])
		if oldKey then
			oldAt[oldKey] = index
		end
		local newKey = keyOf(podium[index])
		if newKey then
			newAt[newKey] = index
		end
	end
	local before: { [number]: { cframe: CFrame, scale: number } } = {}
	for index, display in _displays do
		before[index] = { cframe = display.cframe, scale = display.scale }
	end
	for index = 1, PLACES do
		local oldKey = keyOf(_shown[index])
		if oldKey and newAt[oldKey] == nil then
			sendOff(index)
		end
	end
	for index = 1, PLACES do
		local entry = podium[index]
		local key = keyOf(entry)
		local display = _displays[index]
		local from = if key then oldAt[key] else nil
		if display and key and from ~= index then
			if from then
				local was = before[from]
				dress(display, entry)
				setFade(display, 0)
				put(display, was.cframe, was.scale)
				local to = displayScale(entry.lbs)
				display.move =
					motion("slide", Motion.SettleSeconds, was.cframe, seat(index), was.scale, to)
			else
				join(index, entry, arrivalOf(entry, false))
			end
		elseif display and key == nil then
			setFade(display, 1)
			display.move = nil
		end
		_shown[index] = if key then entry else nil
		if display then
			setHooks(display, _shown[index])
		end
		writePlate(index, _shown[index])
	end
	setShownRound(roundEndsAt)
end

-- The new entries of these standings that are not drawn yet.
local function newEntries(podium: { PodiumPlace }): { PodiumPlace }
	local drawn: { [string]: boolean } = {}
	for index = 1, PLACES do
		local key = keyOf(_shown[index])
		if key then
			drawn[key] = true
		end
	end
	local fresh: { PodiumPlace } = {}
	for index = 1, PLACES do
		local entry = podium[index]
		local key = keyOf(entry)
		if key and not drawn[key] then
			table.insert(fresh, entry)
		end
	end
	return fresh
end

-- When pending standings may be drawn: at the latest arrival of another player's new entry (its
-- show's LandAt + PodiumHopAfterLandSeconds), so the pumpkins it beats move as it lands.
local function dueAt(podium: { PodiumPlace }): number
	local wait = 0
	local cap = Visual.FlightSeconds + Tuning.PodiumHopAfterLandSeconds
	for _, entry in newEntries(podium) do
		local show = if entry.userId > 0 then showOf(entry) else nil
		local landAt = if show then ClientState.finite(show:GetAttribute(Attr.LandAt)) else nil
		if landAt then
			local delay = landAt + Tuning.PodiumHopAfterLandSeconds - ClientState.serverNow()
			wait = math.max(wait, math.clamp(delay, 0, cap))
		end
	end
	return os.clock() + wait
end

-- This player's own new entry waits while their weigh-in moment runs and through the moment lock
-- after it (a queued full weigh-in starts inside it), unless WeighIn handed its pumpkin over
-- (hopFrom): the moment owns that shot, and a first weigh-in stays quiet.
local function ownJoinWaits(podium: { PodiumPlace }): boolean
	if not ClientState.busy() then
		return false
	end
	local handOver = _handOver
	local handed = handOver ~= nil and os.clock() - handOver.at <= HAND_OVER_KEEP_SECONDS
	for _, entry in newEntries(podium) do
		if entry.userId == localPlayer.UserId then
			return not handed
		end
	end
	return false
end

local function tryDiff()
	local due = _diffDueAt
	if due == nil or os.clock() < due or _ceremony then
		return
	end
	local contest = ClientState.contest()
	if contest.frozen or ownJoinWaits(contest.podium) then
		return
	end
	applyDiff(contest.podium, contest.podiumRoundEndsAt)
end

-- Lanterns and the call -------------------------------------------------------------------------

-- The lanterns the podium shows: all five through a ceremony's first CeremonySeconds (and while a
-- joiner sees a frozen podium), none from the clear until lantern 1's time, else the round's.
local function lanternTarget(): number
	local contest = ClientState.contest()
	local ceremony = _ceremony
	if ceremony then
		local t = os.clock() - ceremony.startAt
		if t < Tuning.CeremonySeconds then
			return LANTERNS
		elseif t < Tuning.LanternOneDelaySeconds or contest.frozen then
			return 0
		end
	elseif contest.frozen then
		return LANTERNS
	end
	if contest.endsAt <= 0 then
		return 0
	end
	local now = ClientState.serverNow()
	return ContestRound.lanternsLit(now, contest.startsAt, contest.endsAt, contest.ceremonyUntil)
end

-- The call (A1): the bell swings and rings, and the host walks over to say HostCall.
local function startCall()
	setPhase(PHASE_CALL)
	_bellSwingAt = os.clock()
	local bell = _bell
	if bell then
		Sfx.playAt("WeighOffBell", bell, { rollOff = Balance.Sfx.BellRollOffMaxStuds })
	end
	FairLife.toPodium("HostCall")
end

-- Writes the lanterns that changed. A lantern lighting settles to the lantern colour, and LanternLight
-- plucks once when the player stands within Sfx.LanternHearStuds; four to five is the call. quiet:
-- the first draw (no sound and no call).
local function updateLanterns(quiet: boolean)
	local target = lanternTarget()
	local previous = _lit
	if target == previous then
		return
	end
	_lit = target
	local plucked = false
	for index = 1, LANTERNS do
		local lantern = _lanterns[index]
		if lantern then
			local on = index <= target
			local wasOn = previous >= 0 and index <= previous
			if on and not wasOn then
				lantern.part.Material = Enum.Material.Neon
				if quiet then
					lantern.part.Color = LIT_COLOR
				else
					Fx.tween(lantern.part, "settle", { Color = LIT_COLOR })
					local hear = Balance.Sfx.LanternHearStuds
					if not plucked and ClientState.flatDistance(lantern.part.Position) <= hear then
						plucked = true
						Sfx.playAt("LanternLight", lantern.part, { rollOff = hear })
					end
				end
			elseif not on and (wasOn or previous < 0) then
				lantern.part.Material = lantern.material
				lantern.part.Color = lantern.color
			end
		end
	end
	if not quiet and previous == LANTERNS - 1 and target == LANTERNS and _ceremony == nil then
		startCall()
	end
end

-- The ceremony ----------------------------------------------------------------------------------

local function alive(token: number): boolean
	local ceremony = _ceremony
	return ceremony ~= nil and ceremony.token == token
end

-- Runs beat at seconds after the ceremony row's arrival, while that ceremony still runs.
local function atBeat(token: number, seconds: number, beat: () -> ())
	local ceremony = _ceremony
	if ceremony == nil then
		return
	end
	task.delay(math.max(0, ceremony.startAt + seconds - os.clock()), function()
		if alive(token) then
			beat()
		end
	end)
end

-- One place's beat: its pumpkin hops in place, its medal pops, confetti; 1st a little bigger, with
-- the claps, the fairgoers' cheer and the light under its step.
local function hopBeat(index: number)
	local display = _displays[index]
	local entry = _shown[index]
	local plate = _plates[index]
	local first = index == 1
	local bigger = if first then Tuning.FirstHopScale else 1
	if display and entry then
		local base, scale = seat(index), displayScale(entry.lbs)
		local move = motion("hop", Tuning.HopSeconds, base, base, scale, scale)
		move.height = CEREMONY_HOP_STUDS * bigger
		move.peak = bigger
		display.move = move
		local lift = scale * Visual.BodyHeightStuds + CONFETTI_LIFT_STUDS
		Fx.burst("Confetti", base.Position + Vector3.new(0, lift, 0), Tuning.ConfettiByPlace[index])
		Sfx.playAt("PodiumHop", base.Position)
	end
	if plate then
		Fx.bump(plate.medalPop, MEDAL_POP_PEAK * bigger)
	end
	if first then
		local claps = Balance.Sfx.ClapsMinGapSeconds
		Sfx.playAt("Claps", _bell or seat(index).Position, { minGap = claps })
		FairLife.cheer()
		_pulseAt = os.clock()
	end
end

local function namesBeat(snapshot: Snapshot)
	if not FairLife.atPodium() then
		return -- greeting at this player's gate: she skips the winners line
	end
	local values: ClientState.Values = {}
	for _, row in snapshot.places do
		values["name" .. row.place] = row.name
	end
	FairLife.sayPriority("Host", "HostWinners", values)
end

-- CeremonySeconds: the podium clears, 3rd first, ClearGapSeconds apart (leave); the plates reset,
-- the lanterns go dark and the host goes home.
local function clearBeat(token: number)
	setPhase(PHASE_CLEAR)
	updateLanterns(false)
	FairLife.homeFromPodium()
	for order, index in CLEAR_ORDER do
		task.delay((order - 1) * Tuning.ClearGapSeconds, function()
			if not alive(token) then
				return
			end
			local display = _displays[index]
			local entry = _shown[index]
			if display and entry then
				leave(display, entry, Motion.LeaveSeconds)
			end
			_shown[index] = nil
			if display then
				setHooks(display, nil)
			end
			writePlate(index, nil)
		end)
	end
end

local function endCeremony(token: number)
	if not alive(token) then
		return
	end
	_ceremony = nil
	setPhase(PHASE_NONE)
	updateLanterns(false)
	_diffDueAt = os.clock() -- anything that changed during the re-fill is drawn now
	tryDiff()
end

-- The open round's standings hop on in place order, RehopGapSeconds apart, once the podium shows it
-- (the server switches the podium at CeremonySeconds).
local function rehop(token: number)
	if ClientState.contest().frozen then
		task.delay(0, function()
			if alive(token) then
				rehop(token)
			end
		end)
		return
	end
	for index = 1, PLACES do
		task.delay((index - 1) * Tuning.RehopGapSeconds, function()
			if not alive(token) then
				return
			end
			local contest = ClientState.contest()
			local entry = contest.podium[index]
			local key = keyOf(entry)
			if key then
				join(index, entry, arrivalOf(entry, true))
			end
			_shown[index] = if key then entry else nil
			local display = _displays[index]
			if display then
				setHooks(display, _shown[index])
			end
			writePlate(index, _shown[index])
			if index == PLACES then
				setShownRound(contest.podiumRoundEndsAt)
				task.delay(Tuning.HopSeconds, endCeremony, token)
			end
		end)
	end
end

-- Public ----------------------------------------------------------------------------------------

-- ContestCeremony (a = the closed round's end, b = player entrants): the weigh-off's timeline from
-- this row's arrival. The frozen podium came with the row; its names are kept for HostWinners and the
-- card's mini podium.
function Podium.ceremony(endsAt: number, _entrants: number)
	local contest = ClientState.readContest()
	if endsAt <= 0 or contest.podiumRoundEndsAt ~= endsAt then
		return -- not the podium this row closed (a stale row)
	end
	_ceremonyToken += 1
	local token = _ceremonyToken
	_ceremony = { token = token, startAt = os.clock() }
	_diffDueAt = nil
	_drawn = true
	_lastStartsAt = contest.startsAt
	local places: { SnapshotPlace } = {}
	local drawnRight = true
	for index = 1, PLACES do
		local entry = contest.podium[index]
		drawnRight = drawnRight and keyOf(_shown[index]) == keyOf(entry)
		if keyOf(entry) then
			table.insert(places, {
				place = index,
				lbs = entry.lbs,
				cropIndex = entry.cropIndex,
				mutationIndex = entry.mutationIndex,
				userId = entry.userId,
				grower = entry.grower,
				name = nameOf(entry),
			})
		end
	end
	local snapshot: Snapshot = { endsAt = endsAt, places = places }
	_snapshot = snapshot
	if not drawnRight then
		drawNow(contest.podium, endsAt)
	end
	setShownRound(endsAt)
	setPhase(PHASE_CEREMONY)
	updateLanterns(false)
	_lanternPulseAt = os.clock()
	local bell = _bell
	if bell then
		Sfx.playAt("WeighOffFanfare", bell, { rollOff = Balance.Sfx.BellRollOffMaxStuds })
	end
	for index = 1, PLACES do
		atBeat(token, Tuning.HopAtSeconds[index], function()
			hopBeat(index)
		end)
	end
	atBeat(token, Tuning.NamesAtSeconds, function()
		namesBeat(snapshot)
	end)
	atBeat(token, Tuning.CeremonySeconds, function()
		clearBeat(token)
	end)
	atBeat(token, Tuning.CeremonySeconds + Tuning.RehopAtSeconds, function()
		rehop(token)
	end)
	atBeat(token, Tuning.LanternOneDelaySeconds, function()
		updateLanterns(false)
	end)
end

-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: the entry of exactly this weigh
-- (userId and lbs) hops onto its step from cframe. False, and nothing is taken, while a ceremony
-- runs (the re-fill takes it then) or when the shown podium no longer holds this weigh's entry
-- (pushed off, or replaced by a heavier harvest since): WeighIn keeps its copy. An entry drawn
-- before its show was on the scale (that draw could not take the show) arcs again from cframe, so
-- the copy never just vanishes. An entry drawn while its show was on the scale took the show at
-- that draw, and WeighIn handed its copy over then (ownsShow), so no hop comes for it.
function Podium.hopFrom(userId: number, lbs: number, cframe: CFrame): boolean
	if Podium.inCeremony() then
		return false
	end
	local key = string.format(KEY_PLAYER_FORMAT, userId, lbs)
	local listed = false
	for _, entry in ClientState.contest().podium do
		listed = listed or keyOf(entry) == key
	end
	if not listed then
		return false
	end
	for index = 1, PLACES do
		local drawn = _shown[index]
		if drawn and keyOf(drawn) == key then
			local scale = PumpkinLook.scaleFor(drawn.lbs)
			join(
				index,
				drawn,
				{ kind = "arc", cframe = cframe, scale = scale, show = showOf(drawn) }
			)
			return true
		end
	end
	_handOver = { userId = userId, cframe = cframe, at = os.clock() }
	_diffDueAt = os.clock()
	tryDiff()
	return true
end

-- A ceremony runs (its timeline, until the re-fill ends) or the podium is frozen on a closed round:
-- a weigh-in's hop waits for the re-fill.
function Podium.inCeremony(): boolean
	return _ceremony ~= nil or ClientState.contest().frozen
end

-- True for a scale show this podium took a pumpkin from (WeighIn keeps such shows hidden).
function Podium.ownsShow(show: Instance): boolean
	return _owned[show] == true
end

-- The last ceremony's places with their names, kept at its row (the card's mini podium), or nil.
function Podium.snapshot(): Snapshot?
	return _snapshot
end

-- Where a trail to the podium ends (the round marker's tap).
function Podium.viewMark(): BasePart?
	return _viewMark
end

-- The loops -------------------------------------------------------------------------------------

local function stepDisplay(display: Display, now: number)
	local move = display.move
	if move == nil then
		return
	end
	local alpha = math.clamp((now - move.startAt) / move.seconds, 0, 1)
	local kind = move.kind
	local cframe, scale = move.toCFrame, move.toScale
	if kind == "arc" or kind == "off" then
		local lift = ARC_SHAPE * alpha * (1 - alpha) * move.height
		cframe = move.fromCFrame:Lerp(move.toCFrame, alpha) + Vector3.new(0, lift, 0)
		scale = move.fromScale + (move.toScale - move.fromScale) * alpha
		if kind == "off" then
			setFade(display, alpha)
		end
	elseif kind == "slide" then
		local eased = 1 - (1 - alpha) ^ 2
		cframe = move.fromCFrame:Lerp(move.toCFrame, eased)
		scale = move.fromScale + (move.toScale - move.fromScale) * eased
	elseif kind == "pop" then
		scale = move.fromScale + (move.toScale - move.fromScale) * backOut(alpha)
	elseif kind == "hop" then
		local lift = math.sin(alpha * math.pi)
		cframe = move.toCFrame + Vector3.new(0, move.height * lift, 0)
		scale = move.toScale * (1 + (move.peak - 1) * lift)
	elseif kind == "shrink" then
		scale = move.fromScale + (move.toScale - move.fromScale) * alpha ^ 2
	end
	put(display, cframe, scale)
	if alpha < 1 then
		return
	end
	display.move = nil
	if move.landing then
		Sfx.playAt("PodiumHop", move.toCFrame.Position)
		local bump = motion("hop", Motion.PopSeconds, move.toCFrame, move.toCFrame, scale, scale)
		bump.peak = LAND_BUMP
		display.move = bump
		put(display, move.toCFrame, scale)
	end
	local done = move.done
	if done then
		done()
	end
end

-- Every frame: the display pumpkins' moves, the trolleys' fades, the bell, the pulses, and pending
-- standings coming due. Idle when nothing moves.
function Podium.onRender()
	local now = os.clock()
	for _, display in _displays do
		stepDisplay(display, now)
	end
	for index = #_leaving, 1, -1 do -- backwards: a spare that lands is parked out of the list
		stepDisplay(_leaving[index], now)
	end
	for _, trolley in _trolleys do
		if trolley.startAt > 0 then
			local alpha = math.clamp((now - trolley.startAt) / Tuning.GrowerSwapSeconds, 0, 1)
			local fade = trolley.from + (trolley.to - trolley.from) * alpha
			trolley.pumpkin.LocalTransparencyModifier = fade
			if alpha >= 1 then
				trolley.startAt = 0
			end
		end
	end
	local swingAt, bell = _bellSwingAt, _bell
	if swingAt and bell then
		local alpha = math.clamp((now - swingAt) / Tuning.BellSwingSeconds, 0, 1)
		local wave = math.sin(alpha * Tuning.BellSwings * 2 * math.pi)
		bell:PivotTo(_bellBase * CFrame.Angles(0, 0, Tuning.BellSwingDegrees * DEGREES * wave))
		if alpha >= 1 then
			_bellSwingAt = nil
			bell:PivotTo(_bellBase)
		end
	end
	local pulseAt, light = _pulseAt, _pulseLight
	if pulseAt and light then
		local alpha = math.clamp((now - pulseAt) / Tuning.PulseSeconds, 0, 1)
		light.Brightness = Tuning.PulseLightBrightness * math.sin(alpha * math.pi)
		if alpha >= 1 then
			_pulseAt = nil
			light.Brightness = 0
		end
	end
	local lanternAt = _lanternPulseAt
	if lanternAt then
		local alpha = math.clamp((now - lanternAt) / Tuning.PulseSeconds, 0, 1)
		local color = LIT_COLOR:Lerp(LANTERN_CORE, math.sin(alpha * math.pi))
		for index = 1, math.max(_lit, 0) do
			local lantern = _lanterns[index]
			if lantern then
				lantern.part.Color = color
			end
		end
		if alpha >= 1 then
			_lanternPulseAt = nil
		end
	end
	tryDiff()
end

-- Once per server second: the lanterns, and the shows that left the scale.
function Podium.onSecond()
	updateLanterns(false)
	for show in _owned do
		if show.Parent == nil then
			_owned[show] = nil
		end
	end
	local handOver = _handOver
	if handOver and os.clock() - handOver.at > HAND_OVER_KEEP_SECONDS then
		_handOver = nil
	end
	tryDiff()
end

-- Section Contest (one batch per server step): the first data is drawn at once; later standings are
-- drawn when their arrivals come due, never while the podium is frozen or a ceremony runs; a new
-- round with no ceremony is a quiet boundary (the lanterns go dark, the host goes home).
local function onContest()
	local contest = ClientState.contest()
	if contest.endsAt <= 0 then
		return
	end
	local newRound = contest.startsAt ~= _lastStartsAt
	local hadRound = _lastStartsAt ~= 0
	_lastStartsAt = contest.startsAt
	if not _drawn then
		_drawn = true
		drawNow(contest.podium, contest.podiumRoundEndsAt)
		if contest.frozen then
			setPhase(PHASE_CEREMONY) -- joined during a ceremony: its final standings, no hops
		end
		updateLanterns(true)
		if _lit == LANTERNS then
			FairLife.toPodium() -- the call or the weigh-off is on: the host stands at the podium
		end
		return
	end
	if _ceremony then
		_diffDueAt = os.clock() -- drawn after the ceremony's re-fill
		return
	elseif contest.frozen then
		return
	end
	-- A quiet boundary (a new round with no ceremony), or the frozen podium a joiner saw switching to
	-- the open round: the host goes home (the lanterns follow the round).
	if (newRound and hadRound) or _phase == PHASE_CEREMONY then
		setPhase(PHASE_NONE)
		FairLife.homeFromPodium()
	end
	updateLanterns(false)
	_diffDueAt = dueAt(contest.podium)
	tryDiff()
end

-- Init ------------------------------------------------------------------------------------------

local function resolvePlate(index: number, gui: SurfaceGui?)
	local medal = ClientState.find(gui, "Medal", "GuiObject")
	local placeLabel = ClientState.find(medal, "PlaceLabel", "TextLabel")
	if placeLabel then
		placeLabel.Text = tostring(index)
	end
	local name: TextLabel? = ClientState.find(gui, "NameLabel", "TextLabel")
	local sunHat: GuiObject? = ClientState.find(gui, "SunHat", "GuiObject")
	local nameSize = if name then name.Size else UDim2.new()
	local growerNameSize = nameSize
	if name and sunHat then
		name.TextTruncate = Enum.TextTruncate.AtEnd
		local hatLeft = sunHat.Position.X.Scale - sunHat.AnchorPoint.X * sunHat.Size.X.Scale
		local width = hatLeft - name.Position.X.Scale - NAME_HAT_GAP
		growerNameSize = UDim2.new(width, nameSize.X.Offset, nameSize.Y.Scale, nameSize.Y.Offset)
	end
	_plates[index] = {
		face = ClientState.find(gui, "Face", "GuiObject"),
		medalPop = ClientState.find(medal, "PopScale", "UIScale"),
		sunHat = sunHat,
		name = name,
		lbs = ClientState.find(gui, "LbsLabel", "TextLabel"),
		empty = ClientState.find(gui, "EmptyLabel", "TextLabel"),
		growerMark = ClientState.find(gui, "GrowerMark", "TextLabel"),
		nameSize = nameSize,
		growerNameSize = growerNameSize,
	}
end

local function makePulseLight(folder: Folder)
	local step = _steps[1]
	if step == nil then
		return
	end
	local holder = Instance.new("Part")
	holder.Name = PULSE_LIGHT_NAME
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = PULSE_LIGHT_SIZE
	local front = seat(1).LookVector
	holder.CFrame = CFrame.new(step.Position + front * (step.Size.Z / 2 + PULSE_LIGHT_FRONT_STUDS))
	local light = Instance.new("PointLight")
	light.Brightness = 0
	light.Range = Tuning.PulseLightRange
	light.Color = LIT_COLOR
	light.Shadows = false
	light.Parent = holder
	holder.Parent = folder
	_pulseLight = light
end

-- folder: Workspace.ClientFx.Podium. podium: Map.Hub.Podium unless given (a test may pass a copy).
function Podium.init(folder: Folder, podium: Instance?)
	_folder = folder
	local model = podium or ClientState.mapChild({ "Hub", "Podium" })
	_podium = model
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	_template = ClientState.find(assets, "PumpkinPreview", "Model")
	_footY = math.huge
	for index = 1, PLACES do
		local step = ClientState.find(model, "Step" .. index, "BasePart")
		local plate = ClientState.find(model, "Plate" .. index, "BasePart")
		if step then
			_steps[index] = step
			_footY = math.min(_footY, step.Position.Y - step.Size.Y / 2)
			local top = step.Position + Vector3.new(0, step.Size.Y / 2, 0)
			local toward = if plate
				then (plate.Position - step.Position) * Vector3.new(1, 0, 1)
				else step.CFrame.LookVector * Vector3.new(1, 0, 1)
			_seats[index] = if toward.Magnitude > 0
				then CFrame.lookAt(top, top + toward.Unit)
				else CFrame.new(top)
		end
		resolvePlate(index, ClientState.find(plate, "PlateGui", "SurfaceGui"))
		local display = newDisplay(string.format(DISPLAY_FORMAT, index), folder, false)
		if display then
			_displays[index] = display
			setHooks(display, nil)
		end
	end
	if _footY == math.huge then
		_footY = 0
	end
	for index = 1, LANTERNS do
		local part = ClientState.find(model, "Lantern" .. index, "BasePart")
		if part then
			_lanterns[index] = { part = part, color = part.Color, material = part.Material }
		end
	end
	local bell = ClientState.find(model, "Bell", "BasePart")
	_bell = bell
	if bell then
		_bellBase = bell:GetPivot()
	end
	_viewMark = ClientState.find(model, "ViewMark", "BasePart")
	for _, tagged in CollectionService:GetTagged(Content.Tags.GrowerPumpkin) do
		local grower =
			ClientState.whole(tagged:GetAttribute(Attr.GrowerIndex), 1, #Content.FairGrowers)
		local pumpkin = ClientState.find(tagged, "ShowPumpkin", "BasePart")
		if grower and pumpkin then
			_trolleys[grower] = { pumpkin = pumpkin, from = 0, to = 0, startAt = 0 }
		end
	end
	makePulseLight(folder)
	setPhase(PHASE_NONE)
	setShownRound(0)
	ClientState.on(ClientState.Section.Contest, onContest)
end

return Podium
