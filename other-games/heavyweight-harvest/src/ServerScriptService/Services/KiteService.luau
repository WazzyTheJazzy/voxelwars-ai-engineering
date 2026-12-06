--!strict
-- KiteService: Kite Hill on the server (architecture-v2-drop5 A3, A6; Drop 5.1, report 239 sections
-- 4.2, 4.4 and 4.6; report 240). It owns the six flyer spots, the look check against the profile's
-- Index, each flight's height on the fair's published wind and its one result. It registers with
-- FairRoundService (kinds { "Slider" }), which runs Fair_Start, Fair_Input and Fair_Leave in the
-- Data Flow's order and calls canStart, begin, input and abandon; nothing else reaches them. A
-- result goes through FairCardService.recordResult, then FairRoundService.endRound.
--
-- Drop 5.1's switch: while the kite's Content.FairGames row is not enabled (Balance.Fair.Drop51Open
-- false, a dark server), init returns at once: no registration, no Heartbeat, no attribute and no
-- warning. Open, init resolves Workspace.Map.Countryside.Middle.KiteHill.KiteStand by exact path:
-- its StartPromptAnchor (tag GameStart, GameId "kite") and FlyerSpot1..FlyerSpot<Kite.Flyers>; a
-- missing piece keeps the kite shut with one warning, and init never throws.
--
-- A flight (A6). Fair_Start's option is the look, a whole Content.KiteLooks index (0 is refused);
-- the profile's Index must unlock it (FairRules.kiteLookOwned: the plain look is everyone's). A
-- start takes the free FlyerSpot nearest the player on the ground (canStart refuses when all
-- Kite.Flyers are taken); the flight's GO is Kite.CountdownSeconds later and it flies
-- Kite.RoundSeconds. The slider is a state: each Fair_Input Slider (a notch, 0..Kite.Notches) that
-- moves it is kept at its server stamp (FairRoundService's workspace:GetServerTimeNow()), and the
-- same notch again changes nothing. The flight runs FairRules.kiteAdvance on its grid of
-- Kite.StepSeconds from GO with the slider from Kite.StartNotch, on the wind of server time
-- (FairRules.windAt, the same for everyone), each step taking the notch in the band when it lay
-- inside it at its start or in the Kite.LagWindowSeconds before, so a phone's lag costs nothing and
-- the tick (Fair.TickSeconds, never two at once) never moves a mark. At the end its mark is
-- FairRules.kiteMark (whole feet): recordResult(player, "kite", { tier = mark, best = mark }), then
-- endRound, then the spot frees and the Kite* attributes go. abandon (Fair_Leave, a respawn, a
-- leave, the fair closing) frees the spot and records nothing; a player gone from Players frees it
-- with no result. The finale pause refuses starts only: a flight already up finishes. The client
-- stands its own flyer on its spot (no backup release: nobody leaves the stand).
--
-- Attributes (this module is their one writer, each written on change; times are
-- workspace:GetServerTimeNow()): on each player flying KiteSpot (the FlyerSpot, 1-6), KiteLook (a
-- KiteLooks index), KiteStartsAt (the flight's GO) and KiteFt (the height, whole feet, every
-- Fair.PublishSeconds). Every path refuses unless FairCardService.isOpen(). Analytics KiteLook (the
-- look index) at each start. Studio only: dev("Kite") answers the spots and the wind as JSON,
-- dev("Kite", "Hold", k) holds spot k for no player and dev("Kite", "Free") frees every hold.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Analytics = require(script.Parent.Analytics)
local FairCardService = require(script.Parent.FairCardService)
local FairRoundService = require(script.Parent.FairRoundService)
local PlayerData = require(script.Parent.PlayerData)

type KiteEvent = FairRules.KiteEvent
type KiteRun = FairRules.KiteRun

-- A player's flight on a spot.
type Flight = {
	player: Player,
	spot: number, -- 1..Kite.Flyers
	look: number, -- a Content.KiteLooks index
	startsAt: number, -- the flight's GO, server time
	notch: number, -- the slider as last received
	events: { KiteEvent }, -- the slider's changes on the flight's clock, in order
	run: KiteRun,
}

local Attr = Content.Attributes
local Fair = Balance.Fair
local Kite = Balance.Kite

local GAME_ID = "kite"
local SLIDER_KIND = "Slider"
local EVENT_KITE_LOOK = "KiteLook" -- an Analytics.Custom name: the look flown (Drop 5.1)
local KITE_STAND_PATH = { "Map", "Countryside", "Middle", "KiteHill", "KiteStand" }
local START_MARK_NAME = "StartPromptAnchor" -- the stand's GameStart mark (GameId "kite")
local FLYER_SPOT_NAME = "FlyerSpot%d" -- the world-builder's spots on the KiteStand
local ROOT_NAME = "HumanoidRootPart"
local DEV = table.freeze({ Kite = "Kite", Hold = "Hold", Free = "Free" })
-- canStart's reasons: FairRoundService refuses silently, so these serve its logs and the drills.
local REASON = table.freeze({
	Unavailable = "unavailable",
	Closed = "closed",
	Paused = "paused",
	Option = "option",
	Running = "running",
	Full = "full",
	Profile = "profile",
	Look = "look",
})

local KiteService = {}

local _initialized = false
local _enabled = false -- the kite's FairGames row is enabled (Drop 5.1 open)
local _ready = false
local _spots: { [number]: Instance } = {} -- FlyerSpot<k> by spot
local _flights: { [number]: Flight } = {} -- by spot
local _holds: { [number]: boolean } = {} -- Studio only: spots held by dev Hold
local _byPlayer: { [Player]: Flight } = {}
local _steps = 0 -- the grid steps of a whole flight (FairRules.kiteSteps), set at init
local _tickAccumulator = 0
local _stepping = false
local _lastPublishAt = -math.huge
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("KiteService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

-- An Attachment's or a part's world position; nil for anything else.
local function markPosition(mark: Instance): Vector3?
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	elseif mark:IsA("BasePart") then
		return mark.Position
	end
	return nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- The other services, inside pcall: a failure there warns once and never stops the flights.
local function endRound(player: Player)
	local ok, err = pcall(FairRoundService.endRound, player, GAME_ID)
	if not ok then
		warnOnce("endRound", "FairRoundService.endRound failed: " .. tostring(err))
	end
end

local function record(player: Player, mark: number)
	local ok, err = pcall(FairCardService.recordResult, player, GAME_ID, {
		tier = mark,
		best = mark,
	})
	if not ok then
		warnOnce("recordResult", "FairCardService.recordResult failed: " .. tostring(err))
	end
end

local function spotFree(spot: number): boolean
	return _spots[spot] ~= nil and _flights[spot] == nil and not _holds[spot]
end

local function anySpotFree(): boolean
	for spot = 1, Kite.Flyers do
		if spotFree(spot) then
			return true
		end
	end
	return false
end

-- The free FlyerSpot nearest the player on the ground (x and z only), or nil.
local function spotFor(player: Player, mark: Instance): number?
	local root = rootOf(player)
	local from = if root then root.Position else markPosition(mark)
	local nearest: number? = nil
	local nearestDistance = math.huge
	for spot = 1, Kite.Flyers do
		local spotMark = _spots[spot]
		local at = if spotMark then markPosition(spotMark) else nil
		if at and from and spotFree(spot) then
			local distance = Vector3.new(at.X - from.X, 0, at.Z - from.Z).Magnitude
			if distance < nearestDistance then
				nearest = spot
				nearestDistance = distance
			end
		end
	end
	return nearest
end

-- Flights -----------------------------------------------------------------------------------------

local function publishFlight(flight: Flight)
	local player = flight.player
	if player.Parent ~= Players then
		return
	end
	setAttr(player, Attr.KiteSpot, flight.spot)
	setAttr(player, Attr.KiteLook, flight.look)
	setAttr(player, Attr.KiteStartsAt, flight.startsAt)
	setAttr(player, Attr.KiteFt, FairRules.kiteMark(flight.run.ft))
end

-- The flight leaves its spot and its player's attributes go.
local function closeFlight(flight: Flight)
	if _flights[flight.spot] == flight then
		_flights[flight.spot] = nil
	end
	local player = flight.player
	if _byPlayer[player] == flight then
		_byPlayer[player] = nil
	end
	if player.Parent ~= Players then
		return
	end
	for _, name in { Attr.KiteSpot, Attr.KiteLook, Attr.KiteStartsAt, Attr.KiteFt } do
		setAttr(player, name, nil)
	end
end

-- The flight to server time now on its grid; at its end the mark, the round's end, then the spot
-- frees.
local function advance(flight: Flight, now: number)
	local run = flight.run
	if not FairRules.kiteOver(run) then
		local due = math.min(_steps, math.floor((now - flight.startsAt) / Kite.StepSeconds))
		if due > run.step then
			run = FairRules.kiteAdvance(run, flight.events, due, flight.startsAt)
			flight.run = run
		end
	end
	if not FairRules.kiteOver(run) then
		return
	end
	local player = flight.player
	if player.Parent == Players then
		record(player, FairRules.kiteMark(run.ft))
		endRound(player)
	end
	closeFlight(flight)
end

-- The fair closed under the flights: each is called off with no result (FairRoundService's
-- abandonAll has usually ended them already).
local function callOff()
	local flights: { Flight } = {}
	for _, flight in _byPlayer do
		table.insert(flights, flight)
	end
	for _, flight in flights do
		local player = flight.player
		closeFlight(flight)
		if player.Parent == Players then
			endRound(player)
		end
	end
end

local function step(now: number)
	if not FairCardService.isOpen() then
		if next(_byPlayer) ~= nil then
			callOff()
		end
		return
	end
	local flights: { Flight } = {}
	for _, flight in _byPlayer do
		table.insert(flights, flight)
	end
	for _, flight in flights do
		if flight.player.Parent ~= Players then
			closeFlight(flight) -- a leaver with no abandon: no result
		else
			advance(flight, now)
		end
	end
	if now - _lastPublishAt >= Fair.PublishSeconds then
		_lastPublishAt = now
		for _, flight in _byPlayer do
			publishFlight(flight)
		end
	end
end

local function onTick(dt: number)
	_tickAccumulator += dt
	if _tickAccumulator < Fair.TickSeconds then
		return
	end
	_tickAccumulator %= Fair.TickSeconds -- a long frame never queues ticks
	if _stepping then
		return -- a step that yielded in another service is still running: never two at once
	end
	_stepping = true
	local ok, err = pcall(step, serverNow())
	_stepping = false
	if not ok then
		warnOnce("step", "the flights' step failed: " .. tostring(err))
	end
end

-- FairRoundService's handlers -----------------------------------------------------------------

local function canStart(player: Player, option: number): (boolean, string?)
	if not _ready then
		return false, REASON.Unavailable
	elseif not FairCardService.isOpen() then
		return false, REASON.Closed
	elseif FairCardService.isPaused() then
		return false, REASON.Paused
	elseif option % 1 ~= 0 or Content.KiteLooks[option] == nil then
		return false, REASON.Option
	elseif _byPlayer[player] ~= nil then
		return false, REASON.Running
	elseif not anySpotFree() then
		return false, REASON.Full
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return false, REASON.Profile
	elseif not FairRules.kiteLookOwned(option, profile.index) then
		return false, REASON.Look
	end
	return true, nil
end

local function begin(player: Player, option: number, mark: Attachment | BasePart)
	local allowed = canStart(player, option)
	local spot = if allowed then spotFor(player, mark) else nil
	if spot == nil then
		task.defer(endRound, player) -- a started round never stands without a spot
		return
	end
	local flight: Flight = {
		player = player,
		spot = spot,
		look = option,
		startsAt = serverNow() + Kite.CountdownSeconds,
		notch = Kite.StartNotch,
		events = {},
		run = FairRules.kiteRunStart(),
	}
	_flights[spot] = flight
	_byPlayer[player] = flight
	publishFlight(flight)
	Analytics.custom(player, EVENT_KITE_LOOK, option)
end

-- A Slider intent (a notch, 0..Kite.Notches; FairRoundService checked its range) stamped t on
-- server time: kept when it moves the slider, on the flight's clock (one before GO sets the notch
-- the flight starts with).
local function input(player: Player, kind: string, value: number, t: number)
	if kind ~= SLIDER_KIND or not FairCardService.isOpen() then
		return
	end
	local flight = _byPlayer[player]
	if flight == nil or not (t == t and math.abs(t) ~= math.huge) then
		return
	end
	if value == flight.notch then
		return -- the same notch again changes nothing
	end
	flight.notch = value
	local last = flight.events[#flight.events]
	local at = t - flight.startsAt
	if last and at < last.at then
		at = last.at -- the events stay in order
	end
	table.insert(flight.events, { at = at, notch = value })
end

-- Fair_Leave, a respawn, a leave or the fair closing (FairRoundService clears the round after):
-- the spot frees, the attributes go and nothing is recorded.
local function abandon(player: Player)
	local flight = _byPlayer[player]
	if flight == nil then
		return
	end
	closeFlight(flight)
end

-- Leave (Main, after FairRoundService.clear): a flight still up frees its spot.
function KiteService.clear(player: Player)
	local flight = _byPlayer[player]
	if flight then
		closeFlight(flight)
	end
end

-- Studio ------------------------------------------------------------------------------------------

local function devState(): string
	local now = serverNow()
	local spots = {}
	for spot = 1, Kite.Flyers do
		local flight = _flights[spot]
		table.insert(spots, {
			spot = spot,
			marked = _spots[spot] ~= nil,
			held = _holds[spot] == true,
			player = if flight then flight.player.Name else "",
			look = if flight then flight.look else 0,
			goIn = if flight then flight.startsAt - now else 0,
			notch = if flight then flight.notch else 0,
			changes = if flight then #flight.events else 0,
			step = if flight then flight.run.step else 0,
			ft = if flight then flight.run.ft else 0,
		})
	end
	local centre, gust, warning = FairRules.windAt(now)
	return HttpService:JSONEncode({
		enabled = _enabled,
		ready = _ready,
		open = FairCardService.isOpen(),
		now = now,
		steps = _steps,
		wind = { centre = centre, gust = gust, warn = warning },
		spots = spots,
	})
end

-- Studio only; only Main's DevHooks reaches it. Kite: the spots and the wind as JSON; Kite Hold
-- <k>: spot k is held for no player (refused while a flight is on it); Kite Free: every hold goes.
function KiteService.dev(op: string, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("KiteService.dev is Studio only")
	end
	if op ~= DEV.Kite then
		return "unknown op"
	end
	if first == nil then
		return devState()
	elseif not _ready then
		return "unavailable"
	elseif first == DEV.Hold then
		local spot = if typeof(second) == "number" then second :: number else 0
		if _spots[spot] == nil then
			return "bad arguments"
		elseif _flights[spot] ~= nil then
			return "busy"
		end
		_holds[spot] = true
		return "kite hold " .. spot
	elseif first == DEV.Free then
		table.clear(_holds)
		return "kite free"
	end
	return "unknown op"
end

-- Init --------------------------------------------------------------------------------------------

-- The keys this module reads beyond FairRules.configProblems' (FairCardService asserts those).
local function configProblems(): { string }
	local problems: { string } = {}
	if not (Fair.TickSeconds > 0 and Fair.PublishSeconds > 0) then
		table.insert(problems, "Fair.TickSeconds and PublishSeconds must be above 0")
	end
	return problems
end

-- While the kite's row is not enabled (a dark server), nothing at all. Otherwise the config, the
-- stand's start mark and flyer spots, the registration with FairRoundService, then the tick. A
-- missing piece or a bad key keeps the kite shut (one warning); init never throws.
function KiteService.init()
	if _initialized then
		return
	end
	_initialized = true
	_enabled = FairRules.isEnabled(FairRules.gameIndex(GAME_ID))
	if not _enabled then
		return
	end
	local problems = configProblems()
	local node: Instance? = workspace
	for _, name in KITE_STAND_PATH do
		node = if node then node:FindFirstChild(name) else nil
	end
	if node == nil then
		table.insert(problems, "Workspace.Map.Countryside.Middle.KiteHill.KiteStand is missing")
	else
		local stand: Instance = node
		local start = stand:FindFirstChild(START_MARK_NAME)
		if
			start == nil
			or markPosition(start) == nil
			or not start:HasTag(Content.Tags.GameStart)
			or start:GetAttribute(Attr.GameId) ~= GAME_ID
		then
			table.insert(problems, "KiteStand has no StartPromptAnchor (GameStart, GameId kite)")
		end
		local missing: { string } = {}
		for spot = 1, Kite.Flyers do
			local mark = stand:FindFirstChild(string.format(FLYER_SPOT_NAME, spot))
			if mark and markPosition(mark) ~= nil then
				_spots[spot] = mark
			else
				table.insert(missing, tostring(spot))
			end
		end
		if #missing > 0 then
			table.insert(problems, "KiteStand has no FlyerSpot " .. table.concat(missing, ", "))
		end
	end
	if #problems > 0 then
		table.clear(_spots)
		warnOnce("init", "the kite stays shut: " .. table.concat(problems, "; "))
		return
	end
	_steps = FairRules.kiteSteps()
	local registered, err = pcall(FairRoundService.register, GAME_ID, {
		kinds = { SLIDER_KIND },
		canStart = canStart,
		begin = begin,
		input = input,
		abandon = abandon,
	})
	if not registered then
		warnOnce("init", "the kite stays shut: FairRoundService.register failed: " .. tostring(err))
		return
	end
	_ready = true
	RunService.Heartbeat:Connect(onTick)
end

return table.freeze(KiteService)
