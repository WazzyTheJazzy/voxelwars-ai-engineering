--!strict
-- FairRoundService: the rounds of the fair's Round games (architecture-v2-drop5 A3, Scripts Detail
-- "FairRoundService" and Data Flow; rebase 185 Data Flow; the Game Master's scope of 2026-10-24:
-- the Pumpkin Regatta is this release's one Round game, and the Tractor Pull and Kite Hill join in
-- Drop 5.1). It owns the Fair_Start, Fair_Input and Fair_Leave handlers, one round per player, the
-- player attributes FairRound (the game's id, "" for none) and FairRoundId (counts up per round),
-- the reach check against the game's GameStart marks, and the dispatch to the game that
-- registered. It grants nothing: a game's result goes through FairCardService.recordResult, and
-- the game ends its round with endRound. There is no Fair_Cheer (S4 comes with Drop 5.1).
--
-- Handlers keep v1's order and fail silently: RateLimiter first, then typeof, whole and range,
-- then Fair_Start's player checks (PatchIndex > 0, canWrite), then FairCardService.isOpen() as the
-- first state check (Fair_Start and Fair_Input; leaving is always allowed), then the rest of the
-- state.
-- - Fair_Start (gameIndex, option): gameIndex a whole Content.FairGames index of an enabled Round
--   game that registered; option a whole 0..OPTION_MAX (its meaning is the game's: the kite's look
--   in Drop 5.1, else 0); open; not paused (FairCardService.isPaused); not in a round; a live
--   character whose HumanoidRootPart is within the row's reachStuds of one of the game's GameStart
--   marks (tag GameStart, GameId; the nearest goes to begin, and a game with lanes reads the mark's
--   Lane); then the game's canStart. FairRound and FairRoundId are set before begin, so a game may
--   end the round inside it; a begin that throws ends the round through abandon. Analytics
--   FairRoundStarted (the game index).
-- - Fair_Input (kind, value): kind a whole Content.FairInputs index ("Stroke" is 1), value a whole
--   0..that row's maxValue; open; in a round whose game takes that kind. The server stamps
--   workspace:GetServerTimeNow() and hands the game (player, the kind's id, value, t); the game's
--   simulation decides everything.
-- - Fair_Leave (no payload): in a round, open or not (rebase 185 Data Flow: leaving is always
--   allowed). The game's abandon ends it with no result (the regatta's DNF), then the round is
--   cleared whatever the game did.
-- When ReplicatedStorage FairOpen turns false (Studio's DevSimulateLive; a live server never flips
-- during its life), every running round ends the same way, so no round outlives the switch and a
-- closed fair has no round to leave.
--
-- A game registers once at its init: register(gameId, { kinds, canStart, begin, input, abandon }).
-- Its handlers never yield. canStart(player, option) returns (allowed, reason?); begin(player,
-- option, mark) starts the player's round; input(player, kind, value, t) takes an intent;
-- abandon(player) ends it with no result. endRound(player, gameId) clears a round of that game only.
-- The backup release onto a lane's exit (Balance.Fair.ExitPivotBeyondStuds) is the game's: only it
-- knows the lane's exit mark.
--
-- It requires RateLimiter, PlayerData, FairCardService, FairRules and Analytics, and no game
-- service. Main runs init after FairCardService.init (it binds the three remotes, which Main
-- checks first) and clear on leave, before the game services' and FairCardService's. Studio only:
-- dev(op) answers DevHooks Fair Rounds (State).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Analytics = require(script.Parent.Analytics)
local FairCardService = require(script.Parent.FairCardService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)

-- A GameStart mark: an Attachment or a part in the world, with the attribute GameId.
export type Mark = Attachment | BasePart

-- What a Round game hands in at its init.
export type Handlers = {
	kinds: { string }, -- the Content.FairInputs ids its rounds take
	canStart: (player: Player, option: number) -> (boolean, string?),
	begin: (player: Player, option: number, mark: Mark) -> (),
	input: (player: Player, kind: string, value: number, t: number) -> (),
	abandon: (player: Player) -> (),
}

-- A registered game.
type Game = { gameId: string, index: number, handlers: Handlers, takes: { [string]: boolean } }

-- A player's running round.
type Round = { gameId: string, roundId: number, startedAt: number }

local Attr = Content.Attributes
local Kinds = FairRules.Kinds

local IS_STUDIO = RunService:IsStudio()
local REMOTE_START = "Fair_Start"
local REMOTE_INPUT = "Fair_Input"
local REMOTE_LEAVE = "Fair_Leave"
local NO_ROUND = "" -- FairRound when the player is in no round
-- A sanity bound: an option is a small whole index into one of the game's Content rows (0 =
-- none), and the game's canStart judges what it means.
local OPTION_MAX = 31
-- The GameStart mark's lane number (the Tractor Pull's lanes, Drop 5.1): the same word as the
-- MillPond's lane prefix.
local LANE_ATTRIBUTE = Attr.LanePrefix
local EVENT_ROUND_STARTED = "FairRoundStarted" -- an Analytics.Custom name (Main's step adds it)
local NAME = table.freeze({ Remotes = "Remotes", HumanoidRootPart = "HumanoidRootPart" })
local DEV_STATE = "State"
local REFUSED = "refused" -- a canStart refusal without a reason (Studio's dev State)

local FairRoundService = {}

local _initialized = false
local _games: { [string]: Game } = {}
local _rounds: { [Player]: Round } = {}
local _refusals: { [Player]: string } = {} -- Studio only: the last canStart refusal
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("FairRoundService: " .. message)
end

-- A whole number in low..high (finite: an infinity fails the whole test), or nil.
local function wholeInRange(value: unknown, low: number, high: number): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end

local function hasPatch(player: Player): boolean
	return wholeInRange(player:GetAttribute(Attr.PatchIndex), 1, math.huge) ~= nil
end

-- The player's live character's HumanoidRootPart, or nil.
local function rootOf(player: Player): BasePart?
	local character = player.Character
	if character == nil then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild(NAME.HumanoidRootPart)
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root
end

local function asMark(instance: Instance): Mark?
	if instance:IsA("Attachment") then
		return instance
	elseif instance:IsA("BasePart") then
		return instance
	end
	return nil
end

local function positionOf(mark: Mark): Vector3
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	end
	return (mark :: BasePart).Position
end

-- The game's GameStart marks in the world (a parked piece's are not).
local function marksOf(gameId: string): { Mark }
	local marks: { Mark } = {}
	for _, instance in CollectionService:GetTagged(Content.Tags.GameStart) do
		local mark = asMark(instance)
		if
			mark
			and instance:GetAttribute(Attr.GameId) == gameId
			and instance:IsDescendantOf(workspace)
		then
			table.insert(marks, mark)
		end
	end
	return marks
end

-- The nearest of the game's GameStart marks within reach studs of position, or nil.
local function nearestMark(gameId: string, position: Vector3, reach: number): Mark?
	local nearest: Mark? = nil
	local nearestDistance = math.huge
	for _, mark in marksOf(gameId) do
		local distance = (positionOf(mark) - position).Magnitude
		if distance <= reach and distance < nearestDistance then
			nearest = mark
			nearestDistance = distance
		end
	end
	return nearest
end

local function setAttr(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- The next round's id: one more than the player's FairRoundId (0 when unset).
local function nextRoundId(player: Player): number
	return (wholeInRange(player:GetAttribute(Attr.FairRoundId), 0, math.huge) or 0) + 1
end

-- The round lifecycle -------------------------------------------------------------------------------

-- Clears the player's round when it is gameId's (another game's round is never touched).
local function finish(player: Player, gameId: string)
	local round = _rounds[player]
	if round == nil or round.gameId ~= gameId then
		return
	end
	_rounds[player] = nil
	setAttr(player, Attr.FairRound, NO_ROUND)
end

-- The game's abandon (no result), then the round is cleared whatever the game did.
local function abandon(player: Player)
	local round = _rounds[player]
	if round == nil then
		return
	end
	local entry = _games[round.gameId]
	if entry then
		local ok, err = pcall(entry.handlers.abandon, player)
		if not ok then
			warnOnce(
				"abandon " .. round.gameId,
				round.gameId .. ": abandon failed: " .. tostring(err)
			)
		end
	end
	finish(player, round.gameId)
end

-- Every running round ends through its game's abandon (the fair closed).
local function abandonAll()
	local players: { Player } = {}
	for player in _rounds do
		table.insert(players, player)
	end
	for _, player in players do
		abandon(player)
	end
end

local function noteRefusal(player: Player, reason: unknown)
	if IS_STUDIO then
		_refusals[player] = if type(reason) == "string" then reason else REFUSED
	end
end

-- The handlers ------------------------------------------------------------------------------------

-- Fair_Start (gameIndex, option).
local function onStart(player: Player, gameIndex: unknown, option: unknown)
	if not RateLimiter.allow(player, REMOTE_START) then
		return
	end
	local index = wholeInRange(gameIndex, 1, #Content.FairGames)
	local chosen = wholeInRange(option, 0, OPTION_MAX)
	if index == nil or chosen == nil then
		return
	end
	local fairGame = Content.FairGames[index]
	local entry = _games[fairGame.id]
	if entry == nil or not fairGame.enabled or fairGame.kind ~= Kinds.Round then
		return
	end
	if not hasPatch(player) or not PlayerData.canWrite(player) then
		return
	end
	if not FairCardService.isOpen() then
		return
	end
	if FairCardService.isPaused() or _rounds[player] ~= nil then
		return
	end
	local root = rootOf(player)
	local mark = if root then nearestMark(fairGame.id, root.Position, fairGame.reachStuds) else nil
	if mark == nil then
		return
	end
	local judged, allowed, reason = pcall(entry.handlers.canStart, player, chosen)
	if not judged then
		warnOnce(
			"canStart " .. fairGame.id,
			fairGame.id .. ": canStart failed: " .. tostring(allowed)
		)
		return
	end
	if allowed ~= true then
		noteRefusal(player, reason)
		return
	end
	local roundId = nextRoundId(player)
	_rounds[player] = { gameId = fairGame.id, roundId = roundId, startedAt = os.clock() }
	_refusals[player] = nil
	setAttr(player, Attr.FairRoundId, roundId)
	setAttr(player, Attr.FairRound, fairGame.id)
	local begun, err = pcall(entry.handlers.begin, player, chosen, mark)
	if not begun then
		warnOnce("begin " .. fairGame.id, fairGame.id .. ": begin failed: " .. tostring(err))
		abandon(player)
		return
	end
	Analytics.custom(player, EVENT_ROUND_STARTED, index)
end

-- Fair_Input (kind, value): an input intent (this release: a stroke, value 0), never an amount.
local function onInput(player: Player, kind: unknown, value: unknown)
	if not RateLimiter.allow(player, REMOTE_INPUT) then
		return
	end
	local kindIndex = wholeInRange(kind, 1, #Content.FairInputs)
	if kindIndex == nil then
		return
	end
	local input = Content.FairInputs[kindIndex]
	local inputValue = wholeInRange(value, 0, input.maxValue)
	if inputValue == nil then
		return
	end
	if not FairCardService.isOpen() then
		return
	end
	local round = _rounds[player]
	local entry = if round then _games[round.gameId] else nil
	if entry == nil or not entry.takes[input.id] then
		return
	end
	local ok, err =
		pcall(entry.handlers.input, player, input.id, inputValue, workspace:GetServerTimeNow())
	if not ok then
		warnOnce("input " .. entry.gameId, entry.gameId .. ": input failed: " .. tostring(err))
	end
end

-- Fair_Leave (no payload: leave my round). Leaving is always allowed, open or not (rebase 185
-- Data Flow): it grants nothing, and while the fair is closed recordResult refuses the DNF.
local function onLeave(player: Player)
	if not RateLimiter.allow(player, REMOTE_LEAVE) then
		return
	end
	if _rounds[player] == nil then
		return
	end
	abandon(player)
end

local function onFairOpenChanged()
	if ReplicatedStorage:GetAttribute(Attr.FairOpen) ~= true then
		abandonAll()
	end
end

-- The API -----------------------------------------------------------------------------------------

-- A Round game hands in its handlers once, at its init. Kinds are Content.FairInputs ids.
function FairRoundService.register(gameId: string, handlers: Handlers)
	local index = FairRules.gameIndex(gameId)
	assert(
		index ~= 0,
		"FairRoundService.register: " .. tostring(gameId) .. " is not a FairGames id"
	)
	assert(
		Content.FairGames[index].kind == Kinds.Round,
		"FairRoundService.register: " .. gameId .. " is not a Round game"
	)
	assert(_games[gameId] == nil, "FairRoundService.register: " .. gameId .. " registered twice")
	assert(
		type(handlers) == "table"
			and type(handlers.kinds) == "table"
			and type(handlers.canStart) == "function"
			and type(handlers.begin) == "function"
			and type(handlers.input) == "function"
			and type(handlers.abandon) == "function",
		"FairRoundService.register: "
			.. gameId
			.. " needs kinds, canStart, begin, input and abandon"
	)
	local takes: { [string]: boolean } = {}
	for _, kind in handlers.kinds do
		assert(
			Content.FairInputIndex[kind] ~= nil,
			"FairRoundService.register: " .. gameId .. " takes an unknown input " .. tostring(kind)
		)
		takes[kind] = true
	end
	_games[gameId] = { gameId = gameId, index = index, handlers = handlers, takes = takes }
end

-- A game ends the player's round after its result (or its DNF); a round of another game stays.
function FairRoundService.endRound(player: Player, gameId: string)
	finish(player, gameId)
end

-- The game the player's round is in, or nil.
function FairRoundService.inRound(player: Player): string?
	local round = _rounds[player]
	return if round then round.gameId else nil
end

-- Leave (Main, first after RateLimiter): a running round ends through its game's abandon.
function FairRoundService.clear(player: Player)
	abandon(player)
	_refusals[player] = nil
end

-- Studio ----------------------------------------------------------------------------------------

local function devState(): string
	local games = {}
	for gameId, entry in _games do
		local marks = {}
		for _, mark in marksOf(gameId) do
			local lane = mark:GetAttribute(LANE_ATTRIBUTE)
			table.insert(marks, {
				path = mark:GetFullName(),
				lane = if typeof(lane) == "number" then lane else 0,
				position = tostring(positionOf(mark)),
			})
		end
		games[gameId] = { index = entry.index, kinds = entry.handlers.kinds, marks = marks }
	end
	local rounds = {}
	for player, round in _rounds do
		rounds[player.Name] = {
			gameId = round.gameId,
			roundId = round.roundId,
			seconds = os.clock() - round.startedAt,
		}
	end
	local refusals = {}
	for player, reason in _refusals do
		refusals[player.Name] = reason
	end
	return HttpService:JSONEncode({
		open = FairCardService.isOpen(),
		paused = FairCardService.isPaused(),
		games = games,
		rounds = rounds,
		refusals = refusals,
	})
end

-- Studio only; only Main's DevHooks reaches it.
function FairRoundService.dev(op: string): string
	if not RunService:IsStudio() then
		error("FairRoundService.dev is Studio only")
	end
	if op == DEV_STATE then
		return devState()
	end
	return "unknown op"
end

-- Init ----------------------------------------------------------------------------------------------

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild(NAME.Remotes)
	local remote = if folder then folder:FindFirstChild(name) else nil
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("FairRoundService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

-- Binds Fair_Start, Fair_Input and Fair_Leave (resolved here, not at module scope: Main creates and
-- checks them before any service binds), and ends every round when the fair closes. Main runs it
-- after FairCardService.init and before the game services' init (they register).
function FairRoundService.init()
	if _initialized then
		return
	end
	_initialized = true
	assert(#Content.FairInputs >= 1, "FairRoundService: Content.FairInputs is empty")
	local Remotes = {
		Fair_Start = remoteEvent(REMOTE_START),
		Fair_Input = remoteEvent(REMOTE_INPUT),
		Fair_Leave = remoteEvent(REMOTE_LEAVE),
	}
	Remotes.Fair_Start.OnServerEvent:Connect(onStart)
	Remotes.Fair_Input.OnServerEvent:Connect(onInput)
	Remotes.Fair_Leave.OnServerEvent:Connect(onLeave)
	ReplicatedStorage:GetAttributeChangedSignal(Attr.FairOpen):Connect(onFairOpenChanged)
end

return table.freeze(FairRoundService)
