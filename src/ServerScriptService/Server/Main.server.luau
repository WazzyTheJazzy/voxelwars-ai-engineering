--!strict
--[[
	Main (Script)
	=============
	Server entry point: creates remotes, wires the services together and
	registers every game mode. Add a new minigame by dropping a module into
	Server.Modes, adding its tuning to Config.Modes and listing it in MODE_ORDER.

	Boot order (architecture-hub, fidelity, kit): KitArt (kit art) -> Stats -> PolicyGate -> Pass ->
	Receipt -> Inventory, Voxel, Combat -> AnimationCues -> Shop -> Cosmetic -> CosFx (Slice 11 effects, KitArt) ->
	ArenaDecor (Polish) -> Match
	(rewards hook) -> Character (installs the blocky StarterCharacter) -> Gravity, Fall (Gameplay) ->
	Explosion (Explosives) -> Bot -> Queue -> Lobby -> Class -> Upgrade -> Crate -> Store -> ClassKit -> Index ->
	Leaderboard -> HubStatus -> hub bots -> Studio harnesses.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
require(Shared:WaitForChild("Net")) -- creates ReplicatedStorage.Remotes before anything else
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))

local Server = script.Parent
local Services = Server:WaitForChild("Services")
local ModesFolder = Server:WaitForChild("Modes")

local InventoryService = require(Services:WaitForChild("InventoryService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local LobbyService = require(Services:WaitForChild("LobbyService"))
local StatsService = require(Services:WaitForChild("StatsService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local BotService = require(Services:WaitForChild("BotService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local PassService = require(Services:WaitForChild("PassService"))
local ReceiptService = require(Services:WaitForChild("ReceiptService"))
local RewardService = require(Services:WaitForChild("RewardService"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local ClassService = require(Services:WaitForChild("ClassService"))
local UpgradeService = require(Services:WaitForChild("UpgradeService"))
local CrateService = require(Services:WaitForChild("CrateService"))
local StoreService = require(Services:WaitForChild("StoreService"))
local ClassKitService = require(Services:WaitForChild("ClassKitService"))
local IndexService = require(Services:WaitForChild("IndexService"))
local LeaderboardService = require(Services:WaitForChild("LeaderboardService"))
local HubStatusService = require(Services:WaitForChild("HubStatusService"))
local AnimationCues = require(Services:WaitForChild("AnimationCues"))
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))

local MODE_ORDER = { "BedWars", "SkyWars", "Duels", "TNTRun", "Spleef", "MurderMystery" }

local modes: { any } = {}
local modeNames: { [string]: string } = {}
for _, name in MODE_ORDER do
	local module = ModesFolder:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, mode = pcall(require, module)
		if ok and type(mode) == "table" then
			table.insert(modes, mode)
			modeNames[mode.Id] = mode.DisplayName
		else
			warn("[Main] failed to load mode", name, mode)
		end
	end
end

local hooks = {
	GetMatch = MatchService.GetMatch,
	GetSelected = function(p: Participant.Participant): string?
		return (InventoryService.GetSelected(p))
	end,
	Take = InventoryService.Take,
}

RateLimiter.SetGuardHooks({
	IsLoaded = StatsService.IsLoaded,
	InMatch = function(player: Player): boolean
		return MatchService.GetMatch(player) ~= nil
	end,
	Error = function(player: Player, code: string)
		StatsService.Result(player, "Error", { code = code })
	end,
})
Participant.OnRemoving(RateLimiter.Clear)
Participant.OnRemoving(PolicyGate.Clear)
Participant.OnRemoving(PassService.Clear)

-- Release 2 kit art (architecture-kit.md 8a): ServerStorage.KitArt copied to the replicated family folders before
-- anyone is dressed. Studio only until Release 2 (Theme.KitArt). A failure leaves every kit key on its fallback (wear
-- keys wear nothing) with one warning; FindFirstChild, so a missing module cannot stall the boot.
if Theme.KitArt.Enabled then
	local module = Services:FindFirstChild("KitArt")
	local ok, err = pcall(function()
		if module and module:IsA("ModuleScript") then
			(require(module) :: any).Init()
		end
	end)
	if not ok then
		warn("[Main] KitArt boot copy failed:", err)
	end
end

StatsService.Init()
PolicyGate.Init()
PassService.Init()
ReceiptService.Init()
InventoryService.Init()
VoxelService.Init(hooks)
CombatService.Init(hooks)
AnimationCues.Init()
ShopService.Init()
CosmeticService.Init()

-- Slice 11 effects (roblox-architect-slice11-vfx.md): the server's kill and win effect sends. Studio only until Release 2
-- (Theme.KitArt), as KitArt above; FindFirstChild and a pcall, so a missing module or an Init error costs one warning.
if Theme.KitArt.Enabled then
	local module = Services:FindFirstChild("CosFxService")
	local ok, err = pcall(function()
		if module and module:IsA("ModuleScript") then
			(require(module) :: any).Init()
		end
	end)
	if not ok then
		warn("[Main] CosFxService failed:", err)
	end
end

-- Match-map decor (architecture-arenas.md). A missing module or an Init error leaves every match undressed with one
-- warning; FindFirstChild, never WaitForChild, so a missing module cannot stall the boot.
local arenaDecor: any = nil
if Theme.Polish.Enabled then
	local module = Services:FindFirstChild("ArenaDecor")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(function()
			local m = require(module) :: any
			m.Init()
			return m
		end)
		if ok then
			arenaDecor = result
		else
			warn("[Main] ArenaDecor failed; matches start undressed:", result)
		end
	end
end

MatchService.OnStat = StatsService.Add
MatchService.Init({
	SendToLobby = LobbyService.SendToLobby,
	ReleaseBot = BotService.Release,
	OnMatchEnded = RewardService.OnMatchEnded,
	Dress = if arenaDecor then arenaDecor.Dress else nil,
})

CharacterService.Init({
	OnDied = function(p: Participant.Participant)
		if Participant.IsBot(p) then
			-- A bot that died outside a match has nothing to go back to.
			if not MatchService.HandleDeath(p) then
				BotService.Release(p)
			end
			return
		end
		local player = p :: Player
		if MatchService.HandleDeath(player) then
			return
		end
		-- Died in the lobby (fell off): just respawn there.
		task.delay(Config.Character.LobbyRespawnDelay, function()
			if player.Parent and not MatchService.GetMatch(player) then
				LobbyService.SendToLobby(player)
			end
		end)
	end,
	KillY = function(p: Participant.Participant): number?
		return MatchService.KillY(p) or LobbyService.KillY()
	end,
})

if Theme.Polish.Enabled then
	require(Services:WaitForChild("StanceService")).Init()
end

-- Release 3 Wave 1 (scratchpad r3w1/contract.md 2.12), read once at boot: the floaty jump's gravity, which replicates
-- to every client and moves the server's bots too, and FallService (crits and fall damage). Off, neither runs: the
-- place keeps its saved gravity and nothing requires FallService. FindFirstChild and a pcall, as ArenaDecor's.
if Config.Gameplay.Enabled and Config.Gameplay.Gravity.Enabled then
	workspace.Gravity = Config.Gameplay.Gravity.Value
end
if Config.Gameplay.Enabled and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled) then
	local module = Services:FindFirstChild("FallService")
	if module and module:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(module) :: any).Init()
		end)
		if not ok then
			warn("[Main] FallService failed; no crits or fall damage:", err)
		end
	end
end

-- Release 3 Wave 3 (scratchpad r3w2/contract.md 3.7), read once at boot: ExplosionService sets VoxelService's place
-- hook, so a TNT placed in Bed Wars is primed and goes off. Off, nothing requires it and TNT stays an inert block.
-- FindFirstChild and a pcall, as FallService's.
if Config.Explosives.Enabled then
	local module = Services:FindFirstChild("ExplosionService")
	if module and module:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(module) :: any).Init()
		end)
		if not ok then
			warn("[Main] ExplosionService failed; TNT stays an inert block:", err)
		end
	end
end

BotService.Init()
QueueService.Init(modes)
if Theme.Polish.Enabled then
	-- The finished hub zones are dressed before the first read of the map, which is LobbyService.Init's. A dressing
	-- that throws must not stop the boot: it can leave decoration half gone, never a kept item, so the hub still binds.
	local ok, err = pcall(function()
		require(Services:WaitForChild("HubDress")).Run()
	end)
	if not ok then
		warn("[Main] HubDress failed; the hub binds as it is:", err)
	end
end
LobbyService.Init({
	GetQueue = QueueService.GetQueue,
	ModeName = function(id: string): string
		return modeNames[id] or id
	end,
})
ClassService.Init()
UpgradeService.Init()
CrateService.Init()
StoreService.Init()
ClassKitService.Init()
IndexService.Init()
LeaderboardService.Init()
HubStatusService.Init()
if Theme.Polish.Enabled then
	require(Services:WaitForChild("TrainingService")).Init()
	require(Services:WaitForChild("AudioEvents")).Init({ GetMatch = MatchService.GetMatch })
end
BotService.StartHubBots()

-- Studio-only bot test harness (ServerStorage.VoxelTest.BotHarness). Never required live.
if Config.IsStudio then
	local testFolder = ServerStorage:FindFirstChild("VoxelTest")
	local harness = testFolder and testFolder:FindFirstChild("BotHarness")
	if harness and harness:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(harness) :: any).Init({ Modes = modes })
		end)
		if not ok then
			warn("[Main] bot harness failed to start", err)
		end
	end
	local metaHarness = testFolder and testFolder:FindFirstChild("MetaHarness")
	if metaHarness and metaHarness:IsA("ModuleScript") then
		local ok, err = pcall(function()
			(require(metaHarness) :: any).Init()
		end)
		if not ok then
			warn("[Main] meta harness failed to start", err)
		end
	end
end

print(string.format("[VoxelWars] Server ready with %d modes", #modes))
