--!strict
-- Main: server boot and player lifecycle for Giant Pumpkin.
-- Boot order: the config loads and the store name is checked, the 15 remotes and the pumpkin
-- template exist, Workspace.Runtime (Pumpkins, ScaleShow, Showcase, Prize, Guess) is made, the
-- collision groups are set (#64), then PlayerData.init -> StageService.init ->
-- StandingsService.init -> SeasonService.init -> GardenService.init -> ShopService.init ->
-- MonetizationService.init -> ContestService.init, then the fair (Drop 5; Drop 5.1 adds the pull
-- and the kite after the regatta): FairCardService.init -> FairRoundService.init ->
-- RegattaService.init -> TractorPullService.init -> KiteService.init -> GuessService.init ->
-- DucklingService.init -> FairCardService.setPublisher(GardenService.publish), then PlayerAdded
-- and PlayerRemoving (and every player already present).
-- Join: leaderstats, a patch (GardenService.assignPatch), the collision group and the gate
-- placement on every spawn, then the profile in its own thread (joinData: load -> Heartbeat ->
-- markReady -> passes -> garden -> shop -> weigh-off -> season -> the fair's card, guess and
-- ducklings). A profile created this session (load outcome New) logs the onboarding funnel's Spawn
-- step after the garden join (Analytics).
-- Leave: RateLimiter first, then the fair (FairRoundService first, so a running round's DNF is
-- recorded while the profile can still be written, then TractorPullService and KiteService (a
-- lane or a spot still held frees), DucklingService, GuessService and FairCardService (the gate
-- rail goes blank while PatchIndex still names the patch)), ContestService (the entry leaves the
-- round), SeasonService (the Prize model
-- goes and the bed frees, before the patch does), ShopService, GardenService (the final settle
-- needs the pass rate; it clears the player's scale show through StageService),
-- MonetizationService, and PlayerData.release last.
-- The fair is fenced: each of its seven services loads, starts, joins and leaves in pcall, so a
-- fair module that fails to load or throws is left out with a warning, and the game still boots,
-- joins and leaves. Its live switch is FairCardService.isOpen (Balance.Fair.LiveEnabled): until
-- it is on, a live server's fair remotes refuse and nothing of the fair is granted. Drop 5.1's
-- switch is Balance.Fair.Drop51Open: while it is dark the pull's and the kite's services load and
-- find their rows disabled, so their init returns at once.
-- In Studio play sessions only, ServerStorage.DevHooks (a BindableFunction no client can reach)
-- drives the drills: Rejoin, Seed, SeedRaw, SeedLock, FailNext, PeekStore, SaveNow, Session,
-- UpdateProbe, Receipt, PassGrant, Stock, Showcase, Analytics, Contest, Season (State,
-- Clock <unix>, Finale, Harvest { player, crop, lbs, instantGrows }, and Roll <n>, which runs
-- GardenService's own look pick), Standings (State, Refresh, FailNext <n>) and Fair (State,
-- Result <gameId> <mark> [best], Featured [t], Rounds, Race, Guess [lbs], Ducks [csv], and from
-- Drop 5.1 Pull [Hold <k> | Free], Kite [Hold <k> | Free] and Race Ghost, the cheer's racers-only
-- race).

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local EXPECTED_STORE_NAME = "GiantPumpkinPlayer_v1" -- the launch store; never renamed (PROFILE_KEY lesson)
local REQUIRED_REMOTES = {
	"Garden_Plant",
	"Garden_Water",
	"Garden_Harvest",
	"Garden_Boost",
	"Shop_BuySeed",
	"Shop_BuySlot",
	"Gift_Claim",
	"Ui_Notify",
	"Season_Tend",
	"Season_Face",
	"Fair_Start", -- Drop 5: FairRoundService binds Fair_Start, Fair_Input and Fair_Leave
	"Fair_Input",
	"Fair_Leave",
	"Fair_Guess", -- Drop 5: GuessService
	"Fair_Cheer", -- Drop 5.1 (S4): RegattaService
}
local RUNTIME_FOLDER = "Runtime"
local RUNTIME_SUBFOLDERS = { "Pumpkins", "ScaleShow", "Showcase", "Prize", "Guess" }
local TEMPLATES_FOLDER = "Templates"
local TEMPLATE_NAME = "Pumpkin"
local DEV_HOOKS_NAME = "DevHooks"
local RAW_SEED_MODE = "raw" -- DevHooks Rejoin: store the seed verbatim (PlayerData SeedRaw)
-- DevHooks ops forwarded to PlayerData.dev as given (a UserId, or FailNext's count, first).
local STORE_OPS: { [string]: boolean } =
	{ Seed = true, SeedRaw = true, SeedLock = true, FailNext = true, PeekStore = true }
-- DevHooks ops that name a player first.
local PLAYER_OPS: { [string]: boolean } = {
	Rejoin = true,
	SaveNow = true,
	Session = true,
	UpdateProbe = true,
	Receipt = true,
	PassGrant = true,
}
local OUTCOME_NEW = "New"
local OUTCOME_FAILED = "Failed"
local OUTCOME_LEFT = "Left"
local DATA_STATE_LOADING = "Loading"
local DEV_ROLL = "Roll" -- DevHooks Season Roll: the look pick lives in GardenService
-- DevHooks Fair's sub-ops (Drop 5): State, Result and Featured are FairCardService's own ops,
-- Rounds is FairRoundService's State, and Race, Guess, Ducks and (Drop 5.1) Pull and Kite are the
-- game services' own ops.
local DEV_FAIR = table.freeze({
	State = "State",
	Result = "Result",
	Featured = "Featured",
	Rounds = "Rounds",
	Race = "Race",
	Guess = "Guess",
	Ducks = "Ducks",
	Pull = "Pull",
	Kite = "Kite",
})
local DEV_ROUNDS_OP = "State" -- FairRoundService.dev's op behind DevHooks Fair Rounds
local DEV_FAIR_MISSING = "unavailable: that fair service did not load"
local PEOPLE_PATH = { "Map", "Hub", "People" } -- #64: the fair's Hub rigs, under Workspace

-- 1. The config loads first; the store name is the launch contract.
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
assert(
	type(Balance) == "table" and type(Content) == "table" and type(Products) == "table",
	"Main: config failed to load"
)
assert(
	Balance.Data.StoreName == EXPECTED_STORE_NAME,
	"Main: Balance.Data.StoreName must stay " .. EXPECTED_STORE_NAME
)

-- 2. The remotes are made at edit time; every one must exist before a service binds.
local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
assert(remotesFolder, "Main: ReplicatedStorage.Remotes is missing")
for _, remoteName in REQUIRED_REMOTES do
	local remote = remotesFolder:FindFirstChild(remoteName)
	assert(
		remote and remote:IsA("RemoteEvent"),
		"Main: ReplicatedStorage.Remotes." .. remoteName .. " is missing"
	)
end

-- 3. The pumpkin template (world-builder) and the Runtime folders.
local templates = ServerStorage:FindFirstChild(TEMPLATES_FOLDER)
local template = if templates then templates:FindFirstChild(TEMPLATE_NAME) else nil
assert(template and template:IsA("Model"), "Main: ServerStorage.Templates.Pumpkin is missing")

local runtime = workspace:FindFirstChild(RUNTIME_FOLDER)
if runtime == nil then
	local folder = Instance.new("Folder")
	folder.Name = RUNTIME_FOLDER
	folder.Parent = workspace
	runtime = folder
end
local runtimeFolder = runtime :: Instance
for _, subfolderName in RUNTIME_SUBFOLDERS do
	if runtimeFolder:FindFirstChild(subfolderName) == nil then
		local subfolder = Instance.new("Folder")
		subfolder.Name = subfolderName
		subfolder.Parent = runtimeFolder
	end
end

-- 3b. #64 at runtime (rebase 185): the fair's Hub rigs never collide with a character (the engine
-- turns an R15 rig's torso collision back on at load, so Edit-time CanCollide rows never held).
-- Content.CollisionGroups' FolkRigs and Characters are registered, each only if missing, and set
-- not to collide with each other; every BasePart under Workspace.Map.Hub.People is in FolkRigs,
-- including any added later (SeasonService's costume hats), and every character's BaseParts are
-- in Characters, on each spawn and as parts are added. Default still collides with both groups,
-- so raycasts and taps behave as before. A failure warns, and collisions stay as they were.
local CollisionGroups = Content.CollisionGroups
local _groupsReady = false
local _characterParts: { [Player]: RBXScriptConnection } = {} -- each player's character watch

local function setGroup(instance: Instance, group: string)
	if instance:IsA("BasePart") and instance.CollisionGroup ~= group then
		instance.CollisionGroup = group
	end
end

local function setupCollisionGroups()
	for _, group in { CollisionGroups.FolkRigs, CollisionGroups.Characters } do
		if not PhysicsService:IsCollisionGroupRegistered(group) then
			PhysicsService:RegisterCollisionGroup(group)
		end
	end
	PhysicsService:CollisionGroupSetCollidable(
		CollisionGroups.FolkRigs,
		CollisionGroups.Characters,
		false
	)
	_groupsReady = true
	local node: Instance? = workspace
	for _, name in PEOPLE_PATH do
		node = if node then node:FindFirstChild(name) else nil
	end
	local people = node
	if people == nil then
		warn("Main: Workspace.Map.Hub.People is missing, so no rig is in the FolkRigs group")
		return
	end
	for _, descendant in people:GetDescendants() do
		setGroup(descendant, CollisionGroups.FolkRigs)
	end
	people.DescendantAdded:Connect(function(descendant: Instance)
		setGroup(descendant, CollisionGroups.FolkRigs)
	end)
end

-- A character's BaseParts in Characters, now and as parts are added (a hat, a tool's handle). A
-- respawn replaces the last character's watch, and the leave ends it.
local function groupCharacter(player: Player, character: Model)
	local previous = _characterParts[player]
	if previous then
		previous:Disconnect()
		_characterParts[player] = nil
	end
	if not _groupsReady then
		return
	end
	for _, descendant in character:GetDescendants() do
		setGroup(descendant, CollisionGroups.Characters)
	end
	_characterParts[player] = character.DescendantAdded:Connect(function(descendant: Instance)
		setGroup(descendant, CollisionGroups.Characters)
	end)
end

local function trackCharacter(player: Player, character: Model)
	local ok, err = pcall(groupCharacter, player, character)
	if not ok then
		warn("Main: the collision group failed for " .. player.Name .. ": " .. tostring(err))
	end
end

local groupsSet, groupsError = pcall(setupCollisionGroups)
if not groupsSet then
	warn(
		"Main: the collision groups failed (#64), so collisions stay as they were: "
			.. tostring(groupsError)
	)
end

-- 4. Services, initialised in dependency order. PlayerSchema requires nothing; PlayerData,
-- Analytics, StageService and StandingsService require no service; SeasonService requires
-- PlayerData, Analytics, RateLimiter and StandingsService only; GardenService requires PlayerData,
-- RateLimiter, Analytics, StageService and SeasonService only; ShopService, MonetizationService and
-- ContestService require GardenService and hand it their lookups in init (no require cycle).
-- GardenService.init's config check guards the mutation colours StageService paints, before any
-- remote binds.
local Analytics = require(script.Parent.Services.Analytics)
local RateLimiter = require(script.Parent.Services.RateLimiter)
local PlayerData = require(script.Parent.Services.PlayerData)
local StageService = require(script.Parent.Services.StageService)
local StandingsService = require(script.Parent.Services.StandingsService)
local SeasonService = require(script.Parent.Services.SeasonService)
local GardenService = require(script.Parent.Services.GardenService)
local ShopService = require(script.Parent.Services.ShopService)
local MonetizationService = require(script.Parent.Services.MonetizationService)
local ContestService = require(script.Parent.Services.ContestService)

PlayerData.init() -- picks the store mode, binds BindToClose and starts the autosave
StageService.init() -- the scale, its display, the Records Board and the hub signs
StandingsService.init() -- the race stores' mode (PlayerData's Studio modes) and the board reads
SeasonService.init() -- the season clock, the beds, the dressing and the Season remotes
GardenService.init() -- patches, the Garden remotes and the growth tick
ShopService.init() -- the first window's stock, the shop and gift remotes, the boundary check
MonetizationService.init() -- the ONLY ProcessReceipt, the pass signal and the prices
ContestService.init() -- the weigh-off rounds, the harvest hook and the boundary check

-- 5. The fair (Drop 5; rebase 185, reports 229a and 229b; Drop 5.1, report 239 section 4.3),
-- fenced from the game: each of its services loads in pcall and starts in pcall, after the game's
-- own, so a fair module that fails to load or an init that throws warns and is left out, and the
-- game boots without it. The order is 229a's with the pull and the kite after the regatta:
-- FairCardService publishes FairOpen before FairRoundService watches it, the Round games register
-- with FairRoundService, and a prize's or a pennant's coins reach the Coins attribute through
-- GardenService.publish, the one writer of Coins and Seeds_*. FairRoundService requires
-- FairCardService, and the five game services require both.
local function loadFair<T>(label: string, load: () -> T): T?
	local ok, result = pcall(load)
	if ok then
		return result
	end
	warn("Main: " .. label .. " failed to load, so the fair runs without it: " .. tostring(result))
	return nil
end

local function startFair(label: string, start: () -> ())
	local ok, err = pcall(start)
	if not ok then
		warn("Main: " .. label .. " failed, so the fair runs without it: " .. tostring(err))
	end
end

local FairCardService = loadFair("FairCardService", function()
	return require(script.Parent.Services.FairCardService)
end)
local FairRoundService = loadFair("FairRoundService", function()
	return require(script.Parent.Services.FairRoundService)
end)
local RegattaService = loadFair("RegattaService", function()
	return require(script.Parent.Services.RegattaService)
end)
local TractorPullService = loadFair("TractorPullService", function()
	return require(script.Parent.Services.TractorPullService)
end)
local KiteService = loadFair("KiteService", function()
	return require(script.Parent.Services.KiteService)
end)
local GuessService = loadFair("GuessService", function()
	return require(script.Parent.Services.GuessService)
end)
local DucklingService = loadFair("DucklingService", function()
	return require(script.Parent.Services.DucklingService)
end)

if FairCardService then
	startFair("FairCardService.init", FairCardService.init) -- the live switch, FairOpen, the signs
end
if FairRoundService then
	startFair("FairRoundService.init", FairRoundService.init) -- Fair_Start, Fair_Input, Fair_Leave
end
if RegattaService then
	startFair("RegattaService.init", RegattaService.init) -- registers with FairRoundService
end
if TractorPullService then
	startFair("TractorPullService.init", TractorPullService.init) -- Drop 5.1: the pull's lanes
end
if KiteService then
	startFair("KiteService.init", KiteService.init) -- Drop 5.1: the kite's flyer spots
end
if GuessService then
	startFair("GuessService.init", GuessService.init) -- Fair_Guess and the day's mystery pumpkin
end
if DucklingService then
	startFair("DucklingService.init", DucklingService.init) -- the day's spots and the nest
end
if FairCardService then
	local card = FairCardService
	startFair("FairCardService.setPublisher", function()
		card.setPublisher(GardenService.publish)
	end)
end

local _joined: { [Player]: boolean } = {}
local _joinToken: { [Player]: number } = {} -- bumped by every join; an older joinData stops
local _characterAdded: { [Player]: RBXScriptConnection } = {}

local function safeCall(label: string, callback: (Player) -> ...any, player: Player)
	local ok, err = pcall(callback, player)
	if not ok then
		warn("Main: " .. label .. " failed for " .. player.Name .. ": " .. tostring(err))
	end
end

-- The fair's join, after SeasonService.onJoin (229a): the card's attributes, a guess that came due
-- while away, then the day's ducklings. Each runs in safeCall, so a throw never stops the join.
local function joinFair(player: Player)
	if FairCardService then
		safeCall("FairCardService.onJoin", FairCardService.onJoin, player)
	end
	if GuessService then
		safeCall("GuessService.onJoin", GuessService.onJoin, player)
	end
	if DucklingService then
		safeCall("DucklingService.onJoin", DucklingService.onJoin, player)
	end
end

-- The fair's leave, first after RateLimiter (229a): FairRoundService ends a running round through
-- its game's abandon while the profile can still be written (the regatta's DNF), then the game
-- services' and the card's caches go. Each runs in safeCall, so a throw never stops the leave.
local function leaveFair(player: Player)
	if FairRoundService then
		safeCall("FairRoundService.clear", FairRoundService.clear, player)
	end
	if TractorPullService then
		safeCall("TractorPullService.clear", TractorPullService.clear, player)
	end
	if KiteService then
		safeCall("KiteService.clear", KiteService.clear, player)
	end
	if DucklingService then
		safeCall("DucklingService.clear", DucklingService.clear, player)
	end
	if GuessService then
		safeCall("GuessService.clear", GuessService.clear, player)
	end
	if FairCardService then
		safeCall("FairCardService.clear", FairCardService.clear, player)
	end
end

local function ensureLeaderstats(player: Player)
	if player:FindFirstChild(Content.Attributes.LeaderstatsFolder) then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = Content.Attributes.LeaderstatsFolder
	for _, statName in { Content.Attributes.LeaderCoins, Content.Attributes.LeaderHeaviest } do
		local stat = Instance.new("IntValue")
		stat.Name = statName
		stat.Value = 0
		stat.Parent = folder
	end
	folder.Parent = player
end

local function isCurrentJoin(player: Player, token: number): boolean
	return player.Parent == Players and _joinToken[player] == token
end

-- The profile, in its own thread: load (in pcall, the last guard; load resolves its own errors as
-- Failed), one Heartbeat, markReady, then the passes (they set the growth rate), the garden (the
-- offline credit, the models, every attribute), the shop (the free seed, the gift attributes) and,
-- last, the fair.
local function joinData(player: Player, token: number)
	local loadOk, loadResult = pcall(PlayerData.load, player)
	local outcome = if loadOk then loadResult else OUTCOME_FAILED
	if not loadOk then
		warn("Main: PlayerData.load failed for " .. player.Name .. ": " .. tostring(loadResult))
		safeCall("PlayerData.failSession", PlayerData.failSession, player)
	end
	if outcome == OUTCOME_LEFT or not isCurrentJoin(player, token) then
		return -- load has already cleared its lock
	end
	RunService.Heartbeat:Wait()
	if not isCurrentJoin(player, token) then
		return
	end
	safeCall("PlayerData.markReady", PlayerData.markReady, player)
	safeCall("MonetizationService.onJoin", MonetizationService.onJoin, player)
	if not isCurrentJoin(player, token) then
		return
	end
	safeCall("GardenService.onJoin", GardenService.onJoin, player)
	if outcome == OUTCOME_NEW then
		Analytics.onboarding(player, Analytics.Steps.Spawn) -- a profile created this session
	end
	safeCall("ShopService.onJoin", ShopService.onJoin, player)
	safeCall("ContestService.onJoin", ContestService.onJoin, player)
	safeCall("SeasonService.onJoin", SeasonService.onJoin, player)
	joinFair(player)
end

local function join(player: Player)
	local token = (_joinToken[player] or 0) + 1
	_joinToken[player] = token
	ensureLeaderstats(player)
	safeCall("GardenService.assignPatch", GardenService.assignPatch, player)
	task.spawn(joinData, player, token)
end

-- Every service's clear, then the release last: in its own thread (a slow save never holds up the
-- patch for the next player), or inline when awaited (DevHooks Rejoin).
local function leave(player: Player, awaitRelease: boolean)
	RateLimiter.clear(player)
	leaveFair(player)
	safeCall("ContestService.clear", ContestService.clear, player)
	safeCall("SeasonService.clear", SeasonService.clear, player)
	safeCall("ShopService.clear", ShopService.clear, player)
	safeCall("GardenService.clear", GardenService.clear, player)
	safeCall("MonetizationService.clear", MonetizationService.clear, player)
	if awaitRelease then
		safeCall("PlayerData.release", PlayerData.release, player)
	else
		task.spawn(safeCall, "PlayerData.release", PlayerData.release, player)
	end
end

-- PlayerAdded fires before CharacterAdded; a character that already exists is placed at once.
local function onPlayerAdded(player: Player)
	if _joined[player] or player.Parent ~= Players then
		return -- already joined, or left before this ran (nothing would drop its connection)
	end
	_joined[player] = true
	_characterAdded[player] = player.CharacterAdded:Connect(function(character: Model)
		trackCharacter(player, character)
		GardenService.placeAtGate(player, character)
	end)
	join(player)
	local character = player.Character
	if character then
		trackCharacter(player, character)
		GardenService.placeAtGate(player, character)
	end
end

local function onPlayerRemoving(player: Player)
	_joined[player] = nil
	_joinToken[player] = nil
	local characterAdded = _characterAdded[player]
	if characterAdded then
		characterAdded:Disconnect()
		_characterAdded[player] = nil
	end
	local characterParts = _characterParts[player]
	if characterParts then
		characterParts:Disconnect()
		_characterParts[player] = nil
	end
	leave(player, false)
end

-- Studio only: ServerStorage.DevHooks for the Game Master's and the playtester's drills. It never
-- exists in Edit or on a live server, and no client can reach a BindableFunction. Rejoin holds
-- _devBusy for its whole run, so two dev calls never interleave on one player.
local _devBusy: { [Player]: boolean } = {}

local function findPlayer(name: unknown): Player?
	if type(name) ~= "string" then
		return nil
	end
	local found = Players:FindFirstChild(name)
	if found and found:IsA("Player") then
		return found
	end
	return nil
end

local function runDevOp(player: Player, body: () -> string): string
	_devBusy[player] = true
	local ok, result = pcall(body)
	_devBusy[player] = nil
	if not ok then
		return "error: " .. tostring(result)
	end
	return result
end

-- A simulated rejoin: leave (awaiting the release), seed the stored profile (Seed merges; mode "raw"
-- stores it verbatim with SeedRaw), then join again and place the current character.
local function devRejoin(player: Player, seedJson: unknown, mode: unknown): string
	leave(player, true)
	if player.Parent ~= Players then
		return "left"
	end
	local seedResult: string? = nil
	if seedJson ~= nil then
		local seedOp = if mode == RAW_SEED_MODE then "SeedRaw" else "Seed"
		local seeded, result = pcall(PlayerData.dev, seedOp, player.UserId, seedJson)
		seedResult = if seeded then result else "error: " .. tostring(result)
	end
	join(player)
	local character = player.Character
	if character then
		GardenService.placeAtGate(player, character)
	end
	if seedResult ~= nil and seedResult ~= "seeded" and seedResult ~= "seeded raw" then
		return "started (seed " .. seedResult .. ")"
	end
	return "started"
end

-- A Studio-only dev call into a service; an error comes back as a string, never a throw.
local function callDev(label: string, body: () -> string): string
	local ok, result = pcall(body)
	if not ok then
		return "error: " .. label .. ": " .. tostring(result)
	end
	return result
end

local function forwardDev(op: string, first: unknown, second: unknown): string
	return callDev(op, function(): string
		return PlayerData.dev(op, first, second)
	end)
end

-- DevHooks Fair <sub-op> [arguments] (Drop 5): each sub-op runs its fair service's own dev op, and
-- a service left out at boot answers DEV_FAIR_MISSING.
local function devFair(subOp: string, first: unknown, second: unknown, third: unknown): string
	if subOp == DEV_FAIR.State or subOp == DEV_FAIR.Result or subOp == DEV_FAIR.Featured then
		if FairCardService == nil then
			return DEV_FAIR_MISSING
		end
		return FairCardService.dev(subOp, first, second, third)
	elseif subOp == DEV_FAIR.Rounds then
		if FairRoundService == nil then
			return DEV_FAIR_MISSING
		end
		return FairRoundService.dev(DEV_ROUNDS_OP)
	elseif subOp == DEV_FAIR.Race then
		if RegattaService == nil then
			return DEV_FAIR_MISSING
		end
		return RegattaService.dev(DEV_FAIR.Race, first) -- Drop 5.1 (S4): Ghost, a racers-only race
	elseif subOp == DEV_FAIR.Guess then
		if GuessService == nil then
			return DEV_FAIR_MISSING
		end
		return GuessService.dev(DEV_FAIR.Guess, first)
	elseif subOp == DEV_FAIR.Ducks then
		if DucklingService == nil then
			return DEV_FAIR_MISSING
		end
		return DucklingService.dev(DEV_FAIR.Ducks, first)
	elseif subOp == DEV_FAIR.Pull then
		if TractorPullService == nil then
			return DEV_FAIR_MISSING
		end
		return TractorPullService.dev(DEV_FAIR.Pull, first, second)
	elseif subOp == DEV_FAIR.Kite then
		if KiteService == nil then
			return DEV_FAIR_MISSING
		end
		return KiteService.dev(DEV_FAIR.Kite, first, second)
	end
	return "unknown op"
end

local function onDevInvoke(
	op: unknown,
	first: unknown,
	second: unknown,
	third: unknown,
	fourth: unknown
): string
	if type(op) ~= "string" then
		return "unknown op"
	end
	if STORE_OPS[op] then
		return forwardDev(op, first, second) -- (userId, json | age) or (n)
	elseif op == "Stock" then
		return callDev(op, function(): string
			return ShopService.dev(op, first)
		end)
	elseif op == "Showcase" then
		return callDev(op, function(): string
			return GardenService.dev(op, first)
		end)
	elseif op == "Analytics" then
		return callDev(op, function(): string
			return Analytics.dev("Log", first) -- the newest first lines of the Studio log
		end)
	elseif op == "Contest" then
		return callDev(op, function(): string
			return ContestService.dev("State") -- the round, the standings and the ceremony, as JSON
		end)
	elseif op == "Season" then
		-- (sub-op, argument): Roll runs GardenService's look pick; the rest are SeasonService's.
		if type(first) ~= "string" then
			return "unknown op"
		end
		local subOp: string = first
		return callDev(op, function(): string
			if subOp == DEV_ROLL then
				return GardenService.dev(DEV_ROLL, second)
			end
			return SeasonService.dev(subOp, second)
		end)
	elseif op == "Standings" then
		if type(first) ~= "string" then
			return "unknown op"
		end
		local subOp: string = first
		return callDev(op, function(): string
			return StandingsService.dev(subOp, second)
		end)
	elseif op == "Fair" then
		-- (sub-op, then its arguments): Result's three (gameId, mark, best) need a fourth argument.
		if type(first) ~= "string" then
			return "unknown op"
		end
		local subOp: string = first
		return callDev(op, function(): string
			return devFair(subOp, second, third, fourth)
		end)
	elseif not PLAYER_OPS[op] then
		return "unknown op"
	end
	local found = findPlayer(first)
	if found == nil then
		return "no player"
	end
	local target: Player = found
	if op == "Rejoin" then
		if
			_devBusy[target]
			or target:GetAttribute(Content.Attributes.DataState) == DATA_STATE_LOADING
		then
			return "busy"
		end
		return runDevOp(target, function(): string
			return devRejoin(target, second, third)
		end)
	elseif op == "SaveNow" or op == "Session" then
		return forwardDev(op, target, nil)
	elseif op == "UpdateProbe" then
		return forwardDev(op, target, second)
	elseif op == "Receipt" or op == "PassGrant" then
		return callDev(op, function(): string
			return MonetizationService.dev(op, target, second, third)
		end)
	end
	return "unknown op"
end

if RunService:IsStudio() then
	local stale = ServerStorage:FindFirstChild(DEV_HOOKS_NAME)
	if stale then
		stale:Destroy()
	end
	local devHooks = Instance.new("BindableFunction")
	devHooks.Name = DEV_HOOKS_NAME
	devHooks.OnInvoke = onDevInvoke
	devHooks.Parent = ServerStorage
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
