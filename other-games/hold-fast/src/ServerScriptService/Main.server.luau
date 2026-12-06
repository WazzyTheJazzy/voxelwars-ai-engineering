--!strict
-- Main: server boot and player lifecycle for Hold Fast.
-- Order: config loads, collision groups, Workspace.Ships and Workspace.Projectiles, ServerMode, the
-- remotes exist, then every service's init() in dependency order, then PlayerAdded /
-- PlayerRemoving. [M3] PlayerData.init binds the BindToClose save. A join spawns the ship at once
-- with the template look, then loads the profile in its own thread (joinData) and starts the
-- tutorial from it; a leave releases the profile last, after the despawn. In Studio play sessions
-- only, ServerStorage.DevHooks (a BindableFunction no client can reach) drives the data drills.
-- [M4] Workspace.Loot holds spawned, carried and floating chests; CargoService.clear runs first in
-- a leave, and BankService.grantGift runs after markReady (the daily gift chest).
-- [cycle 12] ChartService.onJoin after grantGift; ChartService.clear right after CargoService.clear.
-- [cycle 14, M5a] ServerMode comes from MatchmakingRules.modeFor at step 4 and is fixed for the
-- server's life; DevHooks Mode reads it, and Respawn takes an optional berth index.
-- [cycle 15, M5b] VoyagesLive from MatchmakingRules.voyagesLive at step 4b; the join routes after the
-- load and before finishJoin (the old joinData tail, unchanged but for a skipGift guard); DevHooks
-- Voyage, VoyageFake, NextJoinFacts, FriendHint, Registry and Handoff.
-- [cycle 17, M5c1] StealService: init after ChartService (it binds only on an open-sea server),
-- StealService.clear after CargoService.clear in a leave, and DevHooks SpawnRival, RaidMe,
-- RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal and StealRay.
-- [cycle 18, M5c2] Remotes Crew_Splash and Steal_State; DevHooks SinkOwn, GraceStart and GraceEnd (StealService.dev).
-- [cycle 19, M5d1] CrewService: init right after PlayerData (it binds only on an open-sea server), clear first in a
-- leave, and DevHooks Crew, CrewProbe, CrewAddSynth, CrewKickSynth, CrewJoinRival, CrewLeave, CrewLockEnd,
-- CrewBank and CrewBankLast. No remote is added (REQUIRED_REMOTES keeps 13 names).

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local SHIPS_COLLISION_GROUP = "Ships"
local GANGPLANKS_COLLISION_GROUP = "Gangplanks"
-- Every character part on the server (BoardingService.bindCharacter). Each client moves only its
-- own character to LocalCharacter (DeckFollow), which keeps every default and collides with ships.
local CHARACTERS_COLLISION_GROUP = "Characters"
local LOCAL_CHARACTER_COLLISION_GROUP = "LocalCharacter"
-- [M2] Cannonball rays (ProjectileService), settling hulls (HullService) and AI ships (spawnAi).
local CANNONBALLS_COLLISION_GROUP = "Cannonballs"
local SINKING_SHIPS_COLLISION_GROUP = "SinkingShips"
local AI_SHIPS_COLLISION_GROUP = "AiShips"
local COLLISION_GROUPS = {
	SHIPS_COLLISION_GROUP,
	GANGPLANKS_COLLISION_GROUP,
	CHARACTERS_COLLISION_GROUP,
	LOCAL_CHARACTER_COLLISION_GROUP,
	CANNONBALLS_COLLISION_GROUP,
	SINKING_SHIPS_COLLISION_GROUP,
	AI_SHIPS_COLLISION_GROUP,
}
local NON_COLLIDING_GROUP_PAIRS = {
	{ SHIPS_COLLISION_GROUP, GANGPLANKS_COLLISION_GROUP },
	{ SHIPS_COLLISION_GROUP, SHIPS_COLLISION_GROUP },
	-- On the server no character touches a ship (bug #14): a copy that trails a moving deck
	-- would otherwise shove the hull.
	{ CHARACTERS_COLLISION_GROUP, SHIPS_COLLISION_GROUP },
	-- [M2] A cannonball ray never stops on an avatar, a sinking hull or a gangplank; it keeps
	-- hitting Default (the map), Ships and AiShips.
	{ CANNONBALLS_COLLISION_GROUP, CHARACTERS_COLLISION_GROUP },
	{ CANNONBALLS_COLLISION_GROUP, LOCAL_CHARACTER_COLLISION_GROUP },
	{ CANNONBALLS_COLLISION_GROUP, SINKING_SHIPS_COLLISION_GROUP },
	{ CANNONBALLS_COLLISION_GROUP, GANGPLANKS_COLLISION_GROUP },
	-- [M2] A sinking hull pushes no character, ship or ball.
	{ SINKING_SHIPS_COLLISION_GROUP, CHARACTERS_COLLISION_GROUP },
	{ SINKING_SHIPS_COLLISION_GROUP, LOCAL_CHARACTER_COLLISION_GROUP },
	{ SINKING_SHIPS_COLLISION_GROUP, SHIPS_COLLISION_GROUP },
	{ SINKING_SHIPS_COLLISION_GROUP, SINKING_SHIPS_COLLISION_GROUP },
	{ SINKING_SHIPS_COLLISION_GROUP, GANGPLANKS_COLLISION_GROUP },
	-- [M2] A patrolling practice ship never shoves a player ship or anyone standing on one; it
	-- keeps colliding with Default and Cannonballs.
	{ AI_SHIPS_COLLISION_GROUP, SHIPS_COLLISION_GROUP },
	{ AI_SHIPS_COLLISION_GROUP, AI_SHIPS_COLLISION_GROUP },
	{ AI_SHIPS_COLLISION_GROUP, CHARACTERS_COLLISION_GROUP },
	{ AI_SHIPS_COLLISION_GROUP, LOCAL_CHARACTER_COLLISION_GROUP },
	{ AI_SHIPS_COLLISION_GROUP, GANGPLANKS_COLLISION_GROUP },
	{ AI_SHIPS_COLLISION_GROUP, SINKING_SHIPS_COLLISION_GROUP },
}
local SHIPS_FOLDER_NAME = "Ships"
local PROJECTILES_FOLDER_NAME = "Projectiles" -- [M2] cannonballs in flight (ProjectileService)
local LOOT_FOLDER_NAME = "Loot" -- [M4] spawned, carried and floating chests (CargoService)
local REQUIRED_REMOTES = {
	"Helm_Command",
	"Ship_ReturnRequest",
	"Ui_Notify",
	"Cannon_Command",
	"Shipwright_Equip",
	"Shipwright_Buy",
	"Cargo_Drop",
	"Voyage_Request",
	"Harbor_FriendHint",
	"Harbor_Join",
	"Harbor_FriendList",
	"Crew_Splash", -- [cycle 18, M5c2] StealService connects it on every server (rate limit, then _live)
	"Steal_State", -- [cycle 18, M5c2] server -> one client (StealService FireClient; no handler)
}
local RAW_SEED_MODE = "raw" -- [M4] DevHooks Rejoin: store the seed verbatim (PlayerData SeedRaw)
local DEV_HOOKS_NAME = "DevHooks" -- [M3] Studio play sessions only
local DATA_STATE_LOADING = "Loading"
local DEV_SERVER_MODE_ATTRIBUTE = "DevServerMode" -- [cycle 14] Edit-only, read in Studio only
local STUDIO_INVALID_REASON = "StudioInvalid" -- [cycle 14] MatchmakingRules.modeFor's warn case
local DEV_VOYAGES_DARK_ATTRIBUTE = "DevVoyagesDark" -- [cycle 15] Edit-only, read in Studio only
local VOYAGES_LIVE_ATTRIBUTE = "VoyagesLive" -- [cycle 15] fixed at boot

-- 1. Balance, Content and VoxelParts must load before anything else.
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
assert(
	type(Balance) == "table" and type(Content) == "table" and type(VoxelParts) == "table",
	"Main: config failed to load"
)

-- 2. Collision groups, registered idempotently (the place may already hold them from Edit):
-- ships never collide with gangplanks or other ships (Risk: harbor lanes), server-side characters
-- never collide with ships, and [M2] the cannonball, sinking and AI pairs above. A failed pair warns.
for _, groupName in COLLISION_GROUPS do
	if not PhysicsService:IsCollisionGroupRegistered(groupName) then
		local ok, err = pcall(PhysicsService.RegisterCollisionGroup, PhysicsService, groupName)
		if not ok then
			warn("Main: could not register collision group " .. groupName .. ": " .. tostring(err))
		end
	end
end
for _, pair in NON_COLLIDING_GROUP_PAIRS do
	local groupA, groupB = pair[1], pair[2]
	local ok, err =
		pcall(PhysicsService.CollisionGroupSetCollidable, PhysicsService, groupA, groupB, false)
	if not ok then
		warn(`Main: could not set {groupA}/{groupB} non-colliding: {err}`)
	end
end

-- 3. Workspace.Ships holds every runtime ship, [M2] Workspace.Projectiles every cannonball in
-- flight, and [M4] Workspace.Loot every spawned, carried and floating chest.
for _, folderName in { SHIPS_FOLDER_NAME, PROJECTILES_FOLDER_NAME, LOOT_FOLDER_NAME } do
	if not workspace:FindFirstChild(folderName) then
		local folder = Instance.new("Folder")
		folder.Name = folderName
		folder.Parent = workspace
	end
end

-- 4. [cycle 14, M5a] The server mode, decided once here by MatchmakingRules.modeFor and fixed for
-- the server's life: ShipRegistry.init caches it, and a later write to the attribute (a replica
-- for clients) is put back with a warning. Studio reads the Edit-only ServerStorage attribute
-- DevServerMode, else Balance.Dev.StudioServerMode; a live server never reads it, and stays a
-- Harbor while Balance.Server.OpenSeaEnabled is false (until M5g).
local MatchmakingRules = require(script.Parent.Services.MatchmakingRules)
local isStudio = RunService:IsStudio()
local serverMode, serverModeReason = MatchmakingRules.modeFor({
	isStudio = isStudio,
	devMode = if isStudio then ServerStorage:GetAttribute(DEV_SERVER_MODE_ATTRIBUTE) else nil,
	privateServerId = game.PrivateServerId,
	privateServerOwnerId = game.PrivateServerOwnerId,
	openSeaEnabled = Balance.Server.OpenSeaEnabled,
	studioDefault = Balance.Dev.StudioServerMode,
})
if serverModeReason == STUDIO_INVALID_REASON then
	warn("Main: DevServerMode or Dev.StudioServerMode is invalid; using " .. serverMode)
end
ReplicatedStorage:SetAttribute("ServerMode", serverMode)
ReplicatedStorage:SetAttribute("ServerModeReason", serverModeReason)
ReplicatedStorage:GetAttributeChangedSignal("ServerMode"):Connect(function()
	if ReplicatedStorage:GetAttribute("ServerMode") ~= serverMode then
		warn("Main: ServerMode is fixed at boot; restoring " .. serverMode)
		ReplicatedStorage:SetAttribute("ServerMode", serverMode)
	end
end)

-- 4b. [cycle 15, M5b] Voyages and friends routing: live in Studio (unless the Edit-only
-- DevVoyagesDark is true) and on a live server only while Balance.Server.OpenSeaEnabled is exactly
-- true (never before M5g). Fixed for the server's life and replicated for clients: while false, no
-- port is called, no M5b world object or UI shows, and every new remote refuses after its rate limit.
local voyagesLive = MatchmakingRules.voyagesLive({
	isStudio = isStudio,
	openSeaEnabled = Balance.Server.OpenSeaEnabled,
	devDark = if isStudio then ServerStorage:GetAttribute(DEV_VOYAGES_DARK_ATTRIBUTE) else nil,
})
ReplicatedStorage:SetAttribute(VOYAGES_LIVE_ATTRIBUTE, voyagesLive)
ReplicatedStorage:GetAttributeChangedSignal(VOYAGES_LIVE_ATTRIBUTE):Connect(function()
	if ReplicatedStorage:GetAttribute(VOYAGES_LIVE_ATTRIBUTE) ~= voyagesLive then
		warn("Main: VoyagesLive is fixed at boot; restoring " .. tostring(voyagesLive))
		ReplicatedStorage:SetAttribute(VOYAGES_LIVE_ATTRIBUTE, voyagesLive)
	end
end)

-- 5. The remotes (the three M1 ones, [M2] Cannon_Command, [M3] Shipwright_Equip, [M4]
-- Shipwright_Buy and Cargo_Drop, and [cycle 15] Voyage_Request, Harbor_FriendHint,
-- Harbor_Join and Harbor_FriendList, and [cycle 18] Crew_Splash and Steal_State) must exist before any service binds.
local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
assert(remotesFolder, "Main: ReplicatedStorage.Remotes is missing")
for _, remoteName in REQUIRED_REMOTES do
	local remote = remotesFolder:FindFirstChild(remoteName)
	assert(
		remote and remote:IsA("RemoteEvent"),
		"Main: ReplicatedStorage.Remotes." .. remoteName .. " is missing"
	)
end

-- 6. Services, initialised in dependency order. ShipController, BoardingService, HelmService,
-- HullService and CannonService register ShipRegistry spawn listeners in this order, so a new ship
-- is attached, then bound. AiShipService spawns the practice ship in a deferred thread after every
-- init. The require graph has no cycle: HullService reaches CannonService and AiShipService only
-- through its listeners, and never requires TutorialService. [M3] PlayerSchema requires nothing;
-- PlayerData requires no service; LoadoutService reaches spawnFor step 7 only through
-- ShipRegistry.onShipPreparing, so ShipRegistry requires neither of them. [M4] CargoService (after
-- LoadoutService, so a restored rack is added after the look), TreasureSpawner (its fill tick
-- starts in init) and BankService, before ShipwrightService, which requires BankService. Only
-- BankService, TreasureSpawner and Main require CargoService; ShipRegistry reaches it only through
-- its listeners, and BoardingService, HelmService, CourseService and TutorialService read its
-- attributes only. [cycle 12] ChartService right after BankService (it requires BankService,
-- BoardingService, ShipRegistry, PlayerData and RateLimiter); only Main requires it, and
-- CourseService reads only its ChartState attribute. [cycle 15] MatchmakingService after
-- ShipwrightService (it requires RateLimiter, ShipRegistry, PlayerData, BoardingService,
-- CargoService and the three ports); only Main requires it.
local RateLimiter = require(script.Parent.Services.RateLimiter)
local ShipRegistry = require(script.Parent.Services.ShipRegistry)
local PlayerData = require(script.Parent.Services.PlayerData)
local CrewService = require(script.Parent.Services.CrewService) -- [cycle 19, M5d1]
local ShipController = require(script.Parent.Services.ShipController)
local BoardingService = require(script.Parent.Services.BoardingService)
local HelmService = require(script.Parent.Services.HelmService)
local HullService = require(script.Parent.Services.HullService)
local CannonService = require(script.Parent.Services.CannonService)
local ProjectileService = require(script.Parent.Services.ProjectileService)
local CourseService = require(script.Parent.Services.CourseService)
local TutorialService = require(script.Parent.Services.TutorialService)
local LoadoutService = require(script.Parent.Services.LoadoutService)
local CargoService = require(script.Parent.Services.CargoService)
local TreasureSpawner = require(script.Parent.Services.TreasureSpawner)
local BankService = require(script.Parent.Services.BankService)
local ChartService = require(script.Parent.Services.ChartService)
local StealService = require(script.Parent.Services.StealService) -- [cycle 17, M5c1]
local MatchmakingService = require(script.Parent.Services.MatchmakingService)
local ShipwrightService = require(script.Parent.Services.ShipwrightService)
local AiShipService = require(script.Parent.Services.AiShipService)

ShipRegistry.init()
PlayerData.init() -- picks the store mode, binds BindToClose and starts the autosave
CrewService.init() -- [cycle 19, M5d1] config asserts; binds only on an open-sea server
ShipController.init()
BoardingService.init()
HelmService.init()
HullService.init()
CannonService.init()
ProjectileService.init()
CourseService.init()
TutorialService.init()
LoadoutService.init() -- registers ShipRegistry.onShipPreparing
CargoService.init() -- [M4] its onShipPreparing restore runs after the look
TreasureSpawner.init() -- [M4] starts the chest fill tick
BankService.init() -- [M4] asserts Bank.MaxPayout against the rows and every price
ChartService.init() -- [cycle 12] the ChartPrompt, the DigPrompts, the board text and the day tick
StealService.init() -- [cycle 17, M5c1] config asserts; binds only on an open-sea server
ShipwrightService.init()
MatchmakingService.init({ live = voyagesLive, isStudio = isStudio, reason = serverModeReason }) -- [cycle 15]
AiShipService.init()

local _joined: { [Player]: boolean } = {}
-- Each player's CharacterAdded connection, dropped in PlayerRemoving.
local _characterAdded: { [Player]: RBXScriptConnection } = {}

local function safeCall(label: string, callback: (Player) -> ...any, player: Player)
	local ok, err = pcall(callback, player)
	if not ok then
		warn("Main: " .. label .. " failed for " .. player.Name .. ": " .. tostring(err))
	end
end

-- Every character part joins the Characters collision group, now and as parts are added.
local function bindCharacter(player: Player, character: Model)
	local ok, err = pcall(BoardingService.bindCharacter, character)
	if not ok then
		warn(`Main: BoardingService.bindCharacter failed for {player.Name}: {err}`)
	end
end

-- [cycle 15] The rest of the join, split out of joinData: the tutorial and the course from the
-- saved progress, the saved look on the live ship, one Heartbeat, markReady, the gift and the chart.
-- MatchmakingService calls it too, when a voyage started at join does not leave. skipGift (only
-- from a watchdog resume after a teleport was sent) skips the daily gift, so a late departure can
-- never destroy a claimed gift chest; the next join grants it.
local function finishJoin(player: Player, skipGift: boolean?)
	if player.Parent ~= Players then
		return
	end
	local progress = PlayerData.getProgress(player) -- nil after a Failed load: a fresh tutorial
	safeCall("TutorialService.start", function(joiningPlayer: Player)
		TutorialService.start(joiningPlayer, progress)
	end, player)
	if progress and progress.tutorialComplete then
		safeCall("CourseService.restoreComplete", CourseService.restoreComplete, player)
	end
	-- A Sinking ship is skipped: its respawn's step 7 applies the loadout.
	local ship = ShipRegistry.getShip(player)
	if ship and ship:GetAttribute("Sinking") ~= true then
		local applied, err = pcall(LoadoutService.apply, ship, PlayerData.getLoadout(player))
		if not applied then
			warn("Main: LoadoutService.apply failed for " .. player.Name .. ": " .. tostring(err))
		end
	end
	RunService.Heartbeat:Wait()
	if player.Parent == Players then
		safeCall("PlayerData.markReady", PlayerData.markReady, player)
	end
	-- [M4] The daily gift chest: claimed and stowed in one frame (BankService.grantGift).
	if player.Parent == Players and not skipGift then
		safeCall("BankService.grantGift", BankService.grantGift, player)
	end
	-- [cycle 12] The daily chart: the invitation (a first bank restored at join) and ChartState.
	if player.Parent == Players then
		safeCall("ChartService.onJoin", ChartService.onJoin, player)
	end
end

-- [M3] The profile, after the ship: load (in pcall, the last guard; load resolves its own errors
-- as Failed), then [cycle 15] the route, then finishJoin.
local function joinData(player: Player)
	local loadStart = os.clock()
	local loadOk, loadResult = pcall(PlayerData.load, player)
	local outcome = if loadOk then loadResult else "Failed"
	if not loadOk then
		warn("Main: PlayerData.load failed for " .. player.Name .. ": " .. tostring(loadResult))
		safeCall("PlayerData.failSession", PlayerData.failSession, player)
	end
	if outcome == "Left" or player.Parent ~= Players then
		return -- load has already cleared its lock
	end
	-- [cycle 15, M5b] Route on join. Dark (every live server before M5g): onJoin returns false at once,
	-- with no yield and no port call, and the join goes on exactly as before. True: a voyage is under
	-- way, and MatchmakingService runs finishJoin itself if the player does not leave.
	local routed, voyaging =
		pcall(MatchmakingService.onJoin, player, outcome, os.clock() - loadStart, finishJoin)
	if not routed then
		warn(
			"Main: MatchmakingService.onJoin failed for "
				.. player.Name
				.. ": "
				.. tostring(voyaging)
		)
	elseif voyaging == true then
		return
	end
	finishJoin(player)
end

-- The ship at once (template look, no wait), a fresh course, then the profile in its own thread.
local function join(player: Player)
	safeCall("ShipRegistry.spawnFor", ShipRegistry.spawnFor, player)
	safeCall("CourseService.reset", CourseService.reset, player)
	task.spawn(joinData, player)
end

-- Every service's clear, the despawn, then the release last: in its own thread (a slow save never
-- keeps a departed player's ship in its berth), or inline when awaited (DevHooks Rejoin).
local function leave(player: Player, awaitRelease: boolean)
	RateLimiter.clear(player)
	-- [cycle 19] First: the player's crew (a captain's disbands, a member leaves), so seats on a crew ship are
	-- released while the ships exist. Nothing on a Harbor server.
	safeCall("CrewService.clear", CrewService.clear, player)
	-- [M4] Then every chest of the leaving player (carried, rack, held, floating) is destroyed,
	-- so nothing of theirs is left for anyone, and the despawn below finds no rack to hold.
	-- [cycle 17] A stolen chest lets go to its victim instead (CargoService.releaseStolen).
	safeCall("CargoService.clear", CargoService.clear, player)
	safeCall("StealService.clear", StealService.clear, player) -- [cycle 17] the hold record (CargoService.clear already let go any stolen chest)
	safeCall("ChartService.clear", ChartService.clear, player) -- [cycle 12] the session-only map (a DevHooks Rejoin keeps the Player)
	safeCall("MatchmakingService.clear", MatchmakingService.clear, player) -- [cycle 15] the panel, the list, a handoff record (never endHandoff: the release below writes the frozen snapshot)
	safeCall("TutorialService.clear", TutorialService.clear, player)
	safeCall("ShipwrightService.clear", ShipwrightService.clear, player)
	safeCall("CourseService.clear", CourseService.clear, player)
	safeCall("CannonService.clear", CannonService.clear, player) -- releases a cannon claim
	safeCall("HelmService.clear", HelmService.clear, player)
	safeCall("HullService.clear", HullService.clear, player)
	safeCall("AiShipService.clear", AiShipService.clear, player)
	safeCall("BoardingService.clear", BoardingService.clear, player)
	-- Also cancels a pending sink respawn and frees a berth held for the player.
	safeCall("ShipRegistry.despawn", ShipRegistry.despawn, player)
	if awaitRelease then
		safeCall("PlayerData.release", PlayerData.release, player)
	else
		task.spawn(safeCall, "PlayerData.release", PlayerData.release, player)
	end
end

-- PlayerAdded fires before CharacterAdded: every service guards a missing character.
local function onPlayerAdded(player: Player)
	if _joined[player] or player.Parent ~= Players then
		return -- already joined, or left before this ran (nothing would drop its connection)
	end
	_joined[player] = true
	_characterAdded[player] = player.CharacterAdded:Connect(function(character: Model)
		bindCharacter(player, character)
	end)
	local character = player.Character
	if character then
		bindCharacter(player, character)
	end
	join(player)
end

local function onPlayerRemoving(player: Player)
	_joined[player] = nil
	local characterAdded = _characterAdded[player]
	if characterAdded then
		characterAdded:Disconnect()
		_characterAdded[player] = nil
	end
	leave(player, false)
end

-- [M3] Studio only: ServerStorage.DevHooks for the Game Master's and the scripter's data drills.
-- It never exists in Edit or on a live server, and no client can reach a BindableFunction.
-- Rejoin and Respawn hold _devBusy for their whole run, so two dev calls never interleave.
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

-- Seated, at the helm, at a cannon or aboard: a Respawn would pull the deck from under them.
local function isOccupied(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.SeatPart ~= nil then
		return true
	end
	if player:GetAttribute("AtHelm") == true or player:GetAttribute("AtCannon") == true then
		return true
	end
	local aboardShipId = player:GetAttribute("AboardShipId")
	return type(aboardShipId) == "string" and aboardShipId ~= ""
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

-- A simulated rejoin: leave (awaiting the release), re-bind the current character (the clears
-- unbound it; a real rejoin brings a new one through CharacterAdded), seed, then join. [M4] The
-- leave destroys the player's cargo, as a real leave does; mode "raw" stores the seed verbatim
-- (PlayerData SeedRaw: a v1 or v3 profile) instead of merging it (Seed).
local function devRejoin(player: Player, seedJson: unknown, mode: unknown): string
	leave(player, true)
	PlayerData.endHandoff(player) -- [cycle 15] a DevHooks Rejoin keeps the Player; its session is gone, so this clears only a frozen Handoff attribute (a real leave destroys the Player)
	if player.Parent ~= Players then
		return "left"
	end
	local character = player.Character
	if character then
		bindCharacter(player, character)
	end
	local seedResult: string? = nil
	if seedJson ~= nil then
		local seedOp = if mode == RAW_SEED_MODE then "SeedRaw" else "Seed"
		local seeded, result = pcall(PlayerData.dev, seedOp, player.UserId, seedJson)
		seedResult = if seeded then result else "error: " .. tostring(result)
	end
	join(player)
	if seedResult ~= nil and seedResult ~= "seeded" and seedResult ~= "seeded raw" then
		return "started (seed " .. tostring(seedResult) .. ")"
	end
	return "started"
end

-- [cycle 14] berth: an optional preferred berth index, honoured only when it is in the mode's
-- order and free (ShipRegistry.spawnFor); validated before the despawn.
local function devRespawn(player: Player, berth: unknown): string
	local preferred: number? = nil
	if berth ~= nil then
		if type(berth) ~= "number" then
			return "bad berth"
		end
		local index = berth :: number
		if index ~= index or index % 1 ~= 0 or index < 1 or index > Balance.World.BerthCount then
			return "bad berth"
		end
		preferred = index
	end
	ShipRegistry.despawn(player)
	local ship = ShipRegistry.spawnFor(player, preferred)
	if ship == nil then
		return "none"
	end
	if preferred == nil then
		return ship.Name
	end
	return ship.Name .. " berth=" .. tostring(ship:GetAttribute("BerthIndex"))
end

local function forwardDev(op: string, first: unknown, second: unknown): string
	local ok, result = pcall(PlayerData.dev, op, first, second)
	if not ok then
		return "error: " .. tostring(result)
	end
	return result
end

-- [M4] A Studio-only dev call into a service; an error comes back as a string, never a throw.
local function callDev(label: string, body: () -> string): string
	local ok, result = pcall(body)
	if not ok then
		return "error: " .. label .. ": " .. tostring(result)
	end
	return result
end

local function onDevInvoke(op: unknown, first: unknown, second: unknown, third: unknown): string
	if type(op) ~= "string" then
		return "unknown op"
	end
	if op == "Rejoin" or op == "Respawn" then
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		if _devBusy[target] then
			return "busy"
		end
		if op == "Rejoin" then
			if target:GetAttribute("DataState") == DATA_STATE_LOADING then
				return "busy"
			end
			return runDevOp(target, function(): string
				return devRejoin(target, second, third)
			end)
		end
		if isOccupied(target) then
			return "busy"
		end
		return runDevOp(target, function(): string
			return devRespawn(target, second)
		end)
	elseif op == "SeedLock" or op == "FailNext" or op == "PeekStore" then
		return forwardDev(op, first, second)
	elseif op == "SaveNow" or op == "Session" then
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		return forwardDev(op, player, nil)
	elseif
		op == "Cargo"
		or op == "UpdateProbe"
		or op == "Bank"
		or op == "GiveChest"
		or op == "PopLid"
		or op == "Chart"
	then
		-- [M4] Each resolves the player by name first. [cycle 12] Chart is a pure read.
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		if op == "Cargo" then
			return callDev(op, function(): string
				return CargoService.devState(target)
			end)
		elseif op == "UpdateProbe" then
			return forwardDev(op, target, second)
		elseif op == "Bank" then
			return callDev(op, function(): string
				return BankService.devState(target)
			end)
		elseif op == "GiveChest" then
			return callDev(op, function(): string
				return CargoService.devGive(target, second, third)
			end)
		elseif op == "Chart" then
			return callDev(op, function(): string
				return ChartService.devState(target)
			end)
		end
		return callDev(op, function(): string
			return BankService.devPopLid(target, second)
		end)
	elseif
		op == "Voyage"
		or op == "VoyageFake"
		or op == "NextJoinFacts"
		or op == "FriendHint"
		or op == "Registry"
		or op == "Handoff"
	then
		-- [cycle 15, M5b] Each resolves the player by name first. Voyage and Registry peek are reads.
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		if op == "Handoff" then
			return forwardDev(op, target, second)
		end
		return callDev(op, function(): string
			return MatchmakingService.dev(op, target, second, third)
		end)
	elseif
		op == "SpawnRival"
		or op == "RaidMe"
		or op == "RivalLetGo"
		or op == "RivalBank"
		or op == "ShieldEnd"
		or op == "HitOwn"
		or op == "Steal"
		or op == "StealRay"
		or op == "SinkOwn" -- [cycle 18, M5c2]
		or op == "GraceStart"
		or op == "GraceEnd"
	then
		-- [cycle 17, M5c1] Studio synthetic rivals and steal reads (StealService.dev; OpenSea only). Each
		-- resolves the player by name first.
		-- [cycle 18, M5c2] SinkOwn, GraceStart and GraceEnd; RaidMe also takes "carry".
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		return callDev(op, function(): string
			return StealService.dev(op, target, second, third)
		end)
	elseif
		op == "Crew"
		or op == "CrewProbe"
		or op == "CrewAddSynth"
		or op == "CrewKickSynth"
		or op == "CrewJoinRival"
		or op == "CrewLeave"
		or op == "CrewLockEnd"
		or op == "CrewBank"
		or op == "CrewBankLast"
	then
		-- [cycle 19, M5d1] Studio crews (CrewService.dev; its mutators answer "dark" off the open sea) and the crew
		-- bank reads (BankService). Each resolves the player by name first.
		local player = findPlayer(first)
		if player == nil then
			return "no player"
		end
		local target: Player = player
		if op == "CrewBank" then
			return callDev(op, function(): string
				return BankService.devCrewBank(target)
			end)
		elseif op == "CrewBankLast" then
			return callDev(op, function(): string
				return BankService.devCrewBankLast()
			end)
		end
		return callDev(op, function(): string
			return CrewService.dev(op, target, second, third)
		end)
	elseif op == "Mode" then
		-- [cycle 14, M5a] A pure read: the fixed server mode, why, and ShipRegistry's berth state;
		-- with two numbers (x, z), the live ShipRegistry.inSafeZone at (x, 0, z) instead.
		return callDev(op, function(): string
			if type(first) == "number" and type(second) == "number" then
				local point = Vector3.new(first :: number, 0, second :: number)
				return "inSafe=" .. tostring(ShipRegistry.inSafeZone(point))
			end
			return string.format(
				"mode=%s reason=%s %s",
				tostring(ReplicatedStorage:GetAttribute("ServerMode")),
				tostring(ReplicatedStorage:GetAttribute("ServerModeReason")),
				ShipRegistry.devState()
			)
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
