--!strict
--[[
	BotService
	==========
	Server bots: lifecycle (Acquire / Release), the queue fill policy
	(FillCount while a queue waits, LaunchFill at its launch), and the brain
	loop. A bot is a Participant that reaches the same server functions a
	player's remotes reach, so it obeys every rule.
	Bots never touch DataStore, never receive FireClient, never count toward
	saved Wins or Kills and never appear in Players.

	BRAINS maps a mode id to its brain module; a new mode is a new row.

	Hub bots (Config.Meta.HubBots): up to Count idle [BOT]s stroll between
	HubWaypoint parts so the hub feels alive. They are evicted first when a
	match needs seats, never take the last KeepFreeForFill seats, wear only
	Config looks and are off in Studio unless the harness turns them on.
	CloneRig / StandRig also serve the hub mannequins and NPCs. The rig template is
	the blocky CharacterRig (built from Config, no engine avatar), and a cloned
	static rig anchors only its HumanoidRootPart so client poses still move it.

	Config.Scale.Bots (Release 4 Wave A, scratchpad r4wa/contract.md), read at each
	fill: FillCount (and LaunchFill through it) counts the hub bots as free seats,
	since Acquire evicts them for a match first (buglist Q1-2), and keeps the
	pool's last Scale.Bots.Reserve seats for the bots a queue needs to reach its
	mode's own MinPlayers (QueueService's leftover rule). Off, every fill is the
	build before it.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))

local Server = script.Parent.Parent
local Participant = require(Server:WaitForChild("Participant"))
local BotsFolder = Server:WaitForChild("Bots")
local Bot = require(BotsFolder:WaitForChild("Bot"))
local BotNav = require(BotsFolder:WaitForChild("BotNav"))
local Commands = require(BotsFolder:WaitForChild("Commands"))
local Brains = BotsFolder:WaitForChild("Brains")
local MatchService = require(script.Parent:WaitForChild("MatchService"))
local CharacterService = require(script.Parent:WaitForChild("CharacterService"))
local CosmeticService = require(script.Parent:WaitForChild("CosmeticService"))
local HubBrain = require(BotsFolder:WaitForChild("Brains"):WaitForChild("Hub"))

type Bot = Bot.Bot
type BotCommand = Bot.BotCommand

local BOTS = Config.Bots
local HUB_BOTS = Config.Meta.HubBots
local SCALE = Config.Scale -- the table itself: its Enabled rows are read at each use (Studio's harness writes them)
local HUB_WAYPOINT_TAG = "HubWaypoint"

local CommonBrain = require(Brains:WaitForChild("Common"))
local BRAINS: { [string]: { Tick: (Bot, any, { [string]: any }) -> () } } = {
	BedWars = require(Brains:WaitForChild("BedWars")),
	SkyWars = require(Brains:WaitForChild("SkyWars")),
	Duels = CommonBrain,
	TNTRun = require(Brains:WaitForChild("TNTRun")),
	Spleef = require(Brains:WaitForChild("Spleef")),
	MurderMystery = require(Brains:WaitForChild("MurderMystery")),
}

export type Overrides = {
	fillEnabled: boolean?,
	fillAfter: number?,
	realMinimums: boolean?,
	seed: number?,
	aimSpread: number?,
	activeCountStub: number?, -- harness fillPolicy only
	hubCountStub: number?, -- harness fill rows only: how many of activeCountStub are hub bots (Scale.Bots)
}

local BotService = {}
BotService.TemplateReady = false

local overrides: Overrides = {}
local nextBotId = 0
local workspaceFolder: Folder? = nil
local storageFolder: Folder? = nil
local hubBots: { [Bot]: boolean } = {}
local hubLooks: { [Bot]: number } = {}
local hubBotsOverride: number? = nil
local nextHubLook = 0

-- ─── Lifecycle ─────────────────────────────────────────────────────────────

function BotService.IsHubBot(bot: any): boolean
	return hubBots[bot] == true
end

-- The bots MaxBotsPerServer counts. Training's dummies are their own pool (Config.Training.MaxDummies).
local function pooledCount(): number
	local n = 0
	for _, bot in Participant.ActiveBots() do
		if not bot.Training then
			n += 1
		end
	end
	return n
end

-- The hub bots walking now (UpdateHubBots and the Scale.Bots fill read it).
local function hubBotCount(): number
	local n = 0
	for _ in hubBots do
		n += 1
	end
	return n
end

function BotService.ActiveCount(): number
	if overrides.activeCountStub then
		return overrides.activeCountStub
	end
	return pooledCount()
end

local function pickName(): string
	local used: { [string]: boolean } = {}
	for _, bot in Participant.ActiveBots() do
		used[bot.DisplayName] = true
	end
	for suffix = 1, BOTS.MaxBotsPerServer + 1 do
		for _, name in BOTS.Names do
			local display = BOTS.NamePrefix .. name .. (if suffix > 1 then tostring(suffix) else "")
			if not used[display] then
				return display
			end
		end
	end
	return BOTS.NamePrefix .. tostring(nextBotId)
end

local function seedFor(id: number): number
	local seed = overrides.seed or BOTS.Seed
	if seed == 0 then
		seed = math.floor(os.clock() * 1000) % 1000000
	end
	return seed + id
end

local function newBot(store: Folder, modeId: string): Bot
	nextBotId += 1
	local identity = Instance.new("Configuration")
	identity.Name = "Bot_" .. nextBotId
	identity:SetAttribute("Mode", modeId)
	identity.Parent = store
	local bot = Bot.new(nextBotId, pickName(), identity, Random.new(seedFor(nextBotId)))
	Participant.RegisterBot(bot)
	return bot
end

-- Creates up to `count` bots (bounded by the server cap). Empty when bots are
-- off or the rig template is not ready.
function BotService.Acquire(count: number, modeId: string): { Bot }
	local list: { Bot } = {}
	local store = storageFolder
	if not BOTS.Enabled or not BotService.TemplateReady or not store then
		return list
	end
	local room = BOTS.MaxBotsPerServer - pooledCount()
	if room < count and modeId ~= HUB_BOTS.ModeId then
		-- Hub bots give their seats to a real match first.
		for hubBot in table.clone(hubBots) do
			if room >= count then
				break
			end
			BotService.Release(hubBot)
			room += 1
		end
	end
	for _ = 1, math.max(0, math.min(count, room)) do
		table.insert(list, newBot(store, modeId))
	end
	return list
end

-- `count` of Training's dummies from their own pool, or none when the pool has not room for them all.
function BotService.AcquireTraining(count: number, modeId: string): { Bot }
	local list: { Bot } = {}
	local store = storageFolder
	local used = #Participant.ActiveBots() - pooledCount()
	if
		not BOTS.Enabled
		or not BotService.TemplateReady
		or not store
		or used + count > Config.Training.MaxDummies
	then
		return list
	end
	for _ = 1, count do
		local bot = newBot(store, modeId)
		bot.Training = true
		table.insert(list, bot)
	end
	return list
end

-- Removes a bot from its match and the world. Idempotent.
function BotService.Release(bot: Bot)
	if not Participant.IsBot(bot) or bot.Releasing or not bot.Active then
		return
	end
	bot.Releasing = true
	bot.Command = nil
	hubBots[bot] = nil
	hubLooks[bot] = nil
	if MatchService.GetMatch(bot) then
		MatchService.LeaveMatch(bot, true)
	end
	Participant.FireRemoving(bot)
	bot:DestroyCharacter()
	bot.Identity:Destroy()
	Participant.UnregisterBot(bot)
	bot.Active = false
end

-- ─── Fill policy ───────────────────────────────────────────────────────────

local function fillOn(): boolean
	if overrides.fillEnabled ~= nil then
		return overrides.fillEnabled
	end
	return BOTS.FillEnabled and (not Config.IsStudio or BOTS.FillInStudio)
end

-- Release 4 Wave A's fill (Config.Scale.Bots), read at each fill. Off, FillCount is the build before it.
local function scaleBotsOn(): boolean
	return SCALE.Enabled and SCALE.Bots.Enabled
end

-- The pool's free seats as a Scale.Bots fill sees them (Q1-2): a hub bot's seat is free, since Acquire evicts hub
-- bots for a match before it creates one. The harness's stubs stand in for both counts.
local function fillFree(): number
	if overrides.activeCountStub then
		return BOTS.MaxBotsPerServer - overrides.activeCountStub + (overrides.hubCountStub or 0)
	end
	return BOTS.MaxBotsPerServer - pooledCount() + hubBotCount()
end

-- The seats a Scale.Bots fill may take out of `free`: the bots it needs to reach the mode's own MinPlayers (live's
-- minimum, so Studio's solo rule does not move it) from all of them, every seat past that only from those above the
-- last Scale.Bots.Reserve. A busy server so keeps seats for a group a launch left under its minimum.
local function fillRoom(mode: any, realCount: number, free: number): number
	local needed = math.max(0, mode.MinPlayers - realCount)
	return math.max(math.min(needed, free), free - SCALE.Bots.Reserve)
end

--[[
	How many bot seats a queue holding `realCount` players should have after
	waiting `waited` seconds, given `current` promised seats. Pure apart from
	ActiveCount. A real joiner takes a bot's seat (the MaxPlayers clamp).
	With Scale.Bots on, free counts the hub bots' seats (fillFree) and the last
	Reserve seats serve only the bots the queue needs to reach its minimum
	(fillRoom).
]]
function BotService.FillCount(mode: any, realCount: number, waited: number, current: number): number
	if realCount <= 0 then
		return 0
	end
	local scaled = scaleBotsOn()
	local free = if scaled then fillFree() else BOTS.MaxBotsPerServer - BotService.ActiveCount()
	if not fillOn() then
		if Config.IsStudio and BOTS.StudioQueueBots > 0 then
			return math.max(0, math.min(BOTS.StudioQueueBots, mode.MaxPlayers - realCount, free))
		end
		return 0
	end
	local fillAfter = overrides.fillAfter or BOTS.FillAfterSeconds
	local want = 0
	if waited >= fillAfter then
		local target = BOTS.FillTo[mode.Id] or 0
		want = math.clamp(target - realCount, 0, BOTS.MaxBotsPerMatch)
	end
	want = math.max(want, current)
	want = math.min(want, mode.MaxPlayers - realCount)
	want = math.min(want, if scaled then fillRoom(mode, realCount, free) else free)
	return math.max(0, want)
end

--[[
	The bot seats a queue gets at launch, whatever it waited (Q1): FillCount
	with every wait run out, so the seats top up to FillTo under FillCount's
	own clamps (MaxPlayers - realCount, MaxBotsPerMatch, free server bots) and
	never drop below `current` but for them. With fill off it is FillCount's
	answer. The countdown can end before FillAfterSeconds (two real players
	start it at once), so launch asks this.
]]
function BotService.LaunchFill(mode: any, realCount: number, current: number): number
	return BotService.FillCount(mode, realCount, math.huge, current)
end

function BotService.MinPlayersFor(mode: any): number
	if overrides.realMinimums then
		return mode.MinPlayers
	end
	return Config.MinPlayersFor(mode.MinPlayers)
end

-- ─── Harness hooks (Studio) ────────────────────────────────────────────────

function BotService.SetCommand(bot: Bot, cmd: BotCommand?)
	bot.Command = cmd
	bot.CommandStatus = if cmd then "running" else "none"
	bot.Brain.Cmd = nil
end

-- Studio only: the harnesses' overrides (fill, minimums, seed, aim, and the pool stubs activeCountStub / hubCountStub).
function BotService.SetOverrides(o: Overrides?)
	assert(Config.IsStudio, "BotService.SetOverrides runs in Studio only")
	overrides = if o then table.clone(o) else {}
end

function BotService.GetOverrides(): Overrides
	return table.clone(overrides)
end

-- ─── Brain loop ────────────────────────────────────────────────────────────

local function tickBot(bot: Bot, now: number, dt: number)
	if bot.Busy or bot.Releasing then
		return
	end
	local match = MatchService.GetMatch(bot)
	if not match and hubBots[bot] then
		local root = Participant.Root(bot)
		if root and Participant.Humanoid(bot) then
			BotNav.SetSpeed(bot, HUB_BOTS.WalkSpeed)
			local ok, err = pcall(function()
				if root:GetNetworkOwner() ~= nil then
					root:SetNetworkOwner(nil) -- no client may ever simulate a bot
				end
				HubBrain.Tick(bot, { dt = dt, now = now, rng = bot.Rng })
			end)
			if not ok then
				warn("[Bots] brain error Hub", err)
			end
		end
		return
	end
	if not match then
		-- Outside every match a bot has no purpose: release it after a grace period.
		local since = bot.Brain.UnmatchedSince or now
		bot.Brain.UnmatchedSince = since
		if now - since >= BOTS.OrphanReleaseSeconds then
			BotService.Release(bot)
		end
		return
	end
	bot.Brain.UnmatchedSince = nil
	if match.State ~= "Playing" or not match:IsAlive(bot) then
		return
	end
	local root = Participant.Root(bot)
	if not root or not Participant.Humanoid(bot) then
		return
	end
	BotNav.SetSpeed(bot, BOTS.WalkSpeed)
	local ctx = {
		dt = dt,
		now = now,
		rng = bot.Rng,
		aimSpread = overrides.aimSpread or BOTS.AimSpreadDegrees,
	}
	local ok, err = pcall(function()
		if root:GetNetworkOwner() ~= nil then
			root:SetNetworkOwner(nil) -- no client may ever simulate a bot
		end
		if bot.Command then
			Commands.Tick(bot, match, ctx)
		else
			local brain = BRAINS[match.Mode.Id]
			if brain then
				brain.Tick(bot, match, ctx)
			end
		end
	end)
	if not ok then
		warn("[Bots] brain error", match.Mode.Id, err)
		bot.Command = nil
	end
end

local function buildTemplate(store: Folder)
	local ok, err = pcall(function()
		local rig = CharacterRig.Build()
		rig.Name = "RigTemplate"
		rig.Parent = store
	end)
	BotService.TemplateReady = ok and store:FindFirstChild("RigTemplate") ~= nil
	if not BotService.TemplateReady then
		warn("[Bots] rig template failed; bot fill is off", err)
	end
end

function BotService.Init()
	local wsFolder = Instance.new("Folder")
	wsFolder.Name = "VoxelBots"
	wsFolder.Parent = workspace
	workspaceFolder = wsFolder
	local ssFolder = Instance.new("Folder")
	ssFolder.Name = "VoxelBots"
	ssFolder.Parent = ServerStorage
	storageFolder = ssFolder
	task.spawn(buildTemplate, ssFolder)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(BOTS.TickInterval)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, bot in Participant.ActiveBots() do
				tickBot(bot, now, dt)
			end
		end
	end)
end

-- ─── Rigs for the hub (mannequins, NPCs, statues) ─────────────────────────

--[[
	A fresh static copy of the rig template, or nil before it is ready. Only the
	HumanoidRootPart is anchored: the other parts hang from it on Motor6Ds, so the
	client's AnimationPlayer can still pose a mannequin, keeper or statue.
]]
function BotService.CloneRig(): Model?
	local store = storageFolder
	local template = store and store:FindFirstChild("RigTemplate")
	if not template or not template:IsA("Model") then
		return nil
	end
	local rig = template:Clone()
	BotService.MakeStatic(rig)
	return rig
end

-- Anchors only the root; every part stops colliding, querying and touching.
function BotService.MakeStatic(rig: Model)
	for _, part in rig:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = part.Name == "HumanoidRootPart"
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
end

-- Stands an anchored rig with its feet on `ground`, facing `facing`.
function BotService.StandRig(rig: Model, ground: Vector3, facing: Vector3)
	local boxCFrame, size = rig:GetBoundingBox()
	local offset = boxCFrame:ToObjectSpace(rig:GetPivot())
	local center = ground + Vector3.new(0, size.Y / 2, 0)
	local flat = Vector3.new(facing.X, 0, facing.Z)
	local look = if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
	rig:PivotTo(CFrame.lookAt(center, center + look) * offset)
end

-- Welds what a keeper holds in its AnimIdle clip. A prop with no template is simply left out.
function BotService.AttachKeeperProps(rig: Model)
	local idle = rig:GetAttribute("AnimIdle")
	local hub = Config.Meta.Hub
	local props = if type(idle) == "string" then hub.KeeperProps[idle] else nil
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	if not props or not models then
		return
	end
	for _, row in props do
		local template = KitAssets.Model(row.Prop)
		local arm = rig:FindFirstChild(row.Arm)
		if template and template:IsA("BasePart") and arm and arm:IsA("BasePart") then
			local prop = template:Clone()
			prop.Anchored = false
			prop.CanCollide = false
			prop.CanQuery = false
			prop.CanTouch = false
			prop.Massless = true
			prop.CFrame = arm.CFrame * row.C0
			local weld = Instance.new("Weld")
			weld.Part0 = arm
			weld.Part1 = prop
			weld.C0 = row.C0
			weld.Parent = prop
			prop.Parent = rig
		end
	end
end

-- Workspace.HubActors: runtime home of mannequins, NPCs and statues.
function BotService.HubActorsFolder(): Folder
	local name = Config.Meta.Hub.NpcFolderName
	local existing = workspace:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = workspace
	return folder
end

-- ─── Hub bots ──────────────────────────────────────────────────────────────

local function hubBotTarget(): number
	if hubBotsOverride ~= nil then
		return hubBotsOverride
	end
	if not HUB_BOTS.Enabled or (Config.IsStudio and not HUB_BOTS.InStudio) then
		return 0
	end
	return HUB_BOTS.Count
end

local function spawnHubBot(): boolean
	local points = CollectionService:GetTagged(HUB_WAYPOINT_TAG)
	if #points == 0 then
		return false
	end
	local bot = BotService.Acquire(1, HUB_BOTS.ModeId)[1]
	if not bot then
		return false
	end
	hubBots[bot] = true
	nextHubLook += 1
	hubLooks[bot] = (nextHubLook - 1) % #HUB_BOTS.Looks + 1
	local point = points[bot.Rng:NextInteger(1, #points)]
	local at = if point:IsA("BasePart") then point.Position else Vector3.zero
	local character = CharacterService.Spawn(bot, CFrame.new(at))
	if not character or not bot.Active then
		BotService.Release(bot)
		return false
	end
	character:SetAttribute("HubIdle", true)
	character:SetAttribute("HubSpawnPos", at)
	bot.Brain.HubIdle = true
	CosmeticService.DressBotLook(bot, character, hubLooks[bot])
	-- The look's hat and cape weld in the rig's first frame, after Bot.LoadCharacter's claim, which puts the
	-- assembly back on automatic ownership (S67 final-checks #2). Claim it after the last weld: a hub bot gets
	-- no deferred inventory rebuild, so this claim is the last.
	local root = Participant.Root(bot)
	if root then
		pcall(function()
			root:SetNetworkOwner(nil) -- no client may ever simulate a bot
		end)
	end
	return true
end

-- Keeps the hub bot count; called by the loop and the harness.
function BotService.UpdateHubBots()
	local target = hubBotTarget()
	while hubBotCount() > target do
		local victim = next(hubBots)
		if not victim then
			break
		end
		BotService.Release(victim)
	end
	while hubBotCount() < target and BotService.TemplateReady do
		local free = BOTS.MaxBotsPerServer - BotService.ActiveCount()
		if free <= HUB_BOTS.KeepFreeForFill or not spawnHubBot() then
			break
		end
	end
end

function BotService.StartHubBots()
	task.spawn(function()
		while true do
			local ok, err = pcall(BotService.UpdateHubBots)
			if not ok then
				warn("[Bots] brain error Hub", err)
			end
			task.wait(HUB_BOTS.LoopSeconds)
		end
	end)
end

-- Studio only: the harness sets the hub bot count (nil = Config).
function BotService.SetHubBotsOverride(count: number?)
	assert(Config.IsStudio, "SetHubBotsOverride runs in Studio only")
	hubBotsOverride = count
	BotService.UpdateHubBots()
end

function BotService.HubBots(): { Bot }
	local list = {}
	for bot in hubBots do
		table.insert(list, bot)
	end
	return list
end

function BotService.Folders(): (Folder?, Folder?)
	return workspaceFolder, storageFolder
end

return BotService
