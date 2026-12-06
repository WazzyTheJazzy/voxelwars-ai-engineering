--!strict
-- ModeService: what this server is, and how each player reaches the arena booth, the solo story
-- booth or a story server (reports/c4/roblox-architect-story.md, Scripts Detail: ModeService).
--
-- detect() (Main, before PlayerData.init): in Studio the ServerStorage attribute DevServerMode
-- "Story" makes a story server (anything else, or none, an arena); live, a reserved server (a
-- PrivateServerId with PrivateServerOwnerId 0) is a story server and anything else, a player-bought
-- VIP server included, is an arena. It writes ReplicatedStorage ServerMode.
-- Arena join (onJoin): AwaitingMode true and BoothIndex 0 while the player chooses on the title;
-- Mode_Choose(1, 0) claims a booth (claimArena), and Story.ChooseTimeoutSeconds later a player still
-- waiting (and not teleporting) is given one anyway; a failed teleport arms that timeout again, so an
-- idle title never ends without a booth. A player who already chose the arena in this server (a
-- reconnect, DevHooks Rejoin) claims at once.
-- Mode_Choose(2, chapter) sends the player to a story server: live, saveNow must succeed, then a
-- reserved-server TeleportAsync carrying { chapter } (Story.TeleportRetries attempts,
-- Story.TeleportRetrySeconds apart; the last failure, or TeleportInitFailed, sends TeleportFailed);
-- in Studio (teleports cannot run) the running server converts itself when it holds one player.
-- Story join: the first player becomes the owner (StoryOwnerUserId, kept for a reconnect) on booth
-- Story.SoloBooth, and the chapter hint is read once from GetJoinData (TeleportData.chapter, a whole
-- number in 0..#Chapters; StoryService validates it again). Anyone else gets BoothIndex 0, the
-- StageFull toast and a best-effort trip to the arena. On a story server only Mode_Choose(1, 0) is
-- taken: back to a public arena server (a writable profile saves first; an Unsaved one has nothing
-- to save).
-- Mode_Choose validation, failing silently: RateLimiter -> both whole numbers -> modeIndex
-- 1..#Content.Modes -> chapterIndex 0..#Content.Chapters -> not teleporting -> the profile: the
-- arena choice (it writes nothing) takes any resolved profile, Ready or Unsaved, so a DataStore
-- outage never strands a player on the title or in a story server; the story choice needs
-- PlayerData.canWrite (review 4a #2, the Game Master's recorded deviation from the spec's canWrite
-- for every mode) -> state (arena server: mode 1 needs AwaitingMode, mode 2 needs chapter 0 or
-- StoryService.isOpen; story server: mode 1 only).
-- Sole writer of the ReplicatedStorage attributes ServerMode and StoryOwnerUserId and the player
-- attribute AwaitingMode. StoryService is required lazily (it requires this module).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TeleportService = game:GetService("TeleportService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Analytics = require(script.Parent.Analytics)
local PlayerData = require(script.Parent.PlayerData)
local ProgressionService = require(script.Parent.ProgressionService)
local RateLimiter = require(script.Parent.RateLimiter)
local RhythmService = require(script.Parent.RhythmService)
local SetService = require(script.Parent.SetService)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile

-- What this module calls in StoryService (required lazily: StoryService requires this module).
type StoryApi = {
	isOpen: (profile: Profile, chapterIndex: number) -> boolean,
	begin: (player: Player, chapterIndex: number, freePlayOnZero: boolean) -> boolean,
}

local Attr = Content.Attributes
local Values = Content.Values
local StoryCfg = Balance.Story

local REMOTE_MODE_CHOOSE = "Mode_Choose"
local MESSAGE_TELEPORT_FAILED = "TeleportFailed"
local STORY_SERVICE = "StoryService"
local NO_OWNER = 0 -- StoryOwnerUserId before a story server's first player
local NO_CHAPTER = 0 -- a chapter index of 0: the default chapter (or free play from the menu)
local SOLO_PLAYERS = 1 -- Studio converts the running server only while it holds one player
local DEV_MODE = "Mode"
local TELEPORT_CHAPTER_KEY = "chapter" -- the TeleportData field the story server reads

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ModeService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Mode_Choose = remoteEvent(REMOTE_MODE_CHOOSE),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local ModeService = {}

local _initialized = false
local _mode = Values.ModeArena
local _ownerUserId = NO_OWNER
local _story: StoryApi? = nil
local _chosen: { [number]: string } = {} -- UserId -> the mode chosen in this server (a reconnect)
local _teleporting: { [Player]: boolean } = {}
local _hints: { [Player]: number } = {} -- story server: the TeleportData chapter, taken once
local _hintRead: { [number]: boolean } = {} -- UserIds whose join data was read in this server
local _awaitToken: { [Player]: number } = {} -- the join whose choice timeout may still claim
local _tokens = 0

local function story(): StoryApi
	local api = _story
	if api == nil then
		local module = (script.Parent :: Instance):FindFirstChild(STORY_SERVICE)
		assert(module and module:IsA("ModuleScript"), "ModeService: StoryService is missing")
		local loaded: StoryApi = require(module) :: any
		api = loaded
		_story = loaded
	end
	return api :: StoryApi
end

local function isWhole(value: unknown): boolean
	return typeof(value) == "number"
		and value == value
		and math.abs(value :: number) ~= math.huge
		and (value :: number) % 1 == 0
end

-- Ready or Unsaved: the profile has resolved (an Unsaved one plays on and is never written).
local function isResolved(player: Player): boolean
	local dataState = player:GetAttribute(Attr.DataState)
	return dataState == Values.DataReady or dataState == Values.DataUnsaved
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function setMode(mode: string)
	_mode = mode
	ReplicatedStorage:SetAttribute(Attr.ServerMode, mode)
end

local function setOwner(userId: number)
	_ownerUserId = userId
	ReplicatedStorage:SetAttribute(Attr.StoryOwnerUserId, userId)
end

-- The booth the player now holds: the character on the deck, the profile on the booth, every
-- attribute that depends on it, and no title.
local function settle(player: Player)
	local character = player.Character
	if character then
		StageService.placeAtDeck(player, character)
	end
	StageService.applyProfile(player)
	ProgressionService.publish(player)
	RhythmService.publish(player)
	player:SetAttribute(Attr.AwaitingMode, false)
end

-- TeleportAsync with Story.TeleportRetries attempts; true once one call went through (the player
-- stays marked teleporting until they leave or TeleportInitFailed fires).
local function teleportWithRetries(player: Player, options: TeleportOptions?): boolean
	for attempt = 1, StoryCfg.TeleportRetries do
		if player.Parent ~= Players then
			return false
		end
		local ok, err =
			pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, { player }, options)
		if ok then
			return true
		end
		warn(
			"ModeService: teleport try "
				.. attempt
				.. " failed for "
				.. player.Name
				.. ": "
				.. tostring(err)
		)
		if attempt < StoryCfg.TeleportRetries then
			task.wait(StoryCfg.TeleportRetrySeconds)
		end
	end
	return false
end

-- The story server's chapter hint, read once per user from the join data.
local function readHint(player: Player)
	if _hintRead[player.UserId] then
		return
	end
	_hintRead[player.UserId] = true
	local ok, joinData = pcall(player.GetJoinData, player)
	if not ok or type(joinData) ~= "table" then
		return
	end
	local teleportData = (joinData :: any).TeleportData
	local chapter = if type(teleportData) == "table"
		then teleportData[TELEPORT_CHAPTER_KEY]
		else nil
	if isWhole(chapter) and chapter >= NO_CHAPTER and chapter <= #Content.Chapters then
		_hints[player] = chapter
	end
end

-- Public: moving players (defined before the joins and the handler that use them) ---------------------

-- The arena booth: assignBooth, the character on the deck, the profile on the booth, AwaitingMode
-- false, and the choice remembered for a reconnect in this server.
function ModeService.claimArena(player: Player)
	if player.Parent ~= Players then
		return
	end
	_awaitToken[player] = nil
	_chosen[player.UserId] = Values.ModeArena
	StageService.assignBooth(player)
	settle(player)
end

-- The title's default: Story.ChooseTimeoutSeconds from now, a player still awaiting a choice (and not
-- teleporting) on an arena server gets a booth. A newer arm, a claim or a leave cancels it.
local function armChoiceTimeout(player: Player)
	_tokens += 1
	local token = _tokens
	_awaitToken[player] = token
	task.delay(StoryCfg.ChooseTimeoutSeconds, function()
		if
			player.Parent == Players
			and _awaitToken[player] == token
			and player:GetAttribute(Attr.AwaitingMode) == true
			and not _teleporting[player]
			and _mode == Values.ModeArena
		then
			ModeService.claimArena(player)
		end
	end)
end

-- A teleport that failed: the player may choose again, and an arena player still on the title gets
-- the choice timeout again (an idle title never ends without a booth).
local function teleportFailed(player: Player)
	_teleporting[player] = nil
	notify(player, MESSAGE_TELEPORT_FAILED)
	if
		_mode == Values.ModeArena
		and player.Parent == Players
		and player:GetAttribute(Attr.AwaitingMode) == true
	then
		armChoiceTimeout(player)
	end
end

local function onTeleportInitFailed(player: Instance, result: Enum.TeleportResult, message: string)
	if not player:IsA("Player") or not _teleporting[player] then
		return
	end
	warn(
		"ModeService: teleport failed for "
			.. player.Name
			.. " ("
			.. result.Name
			.. "): "
			.. message
	)
	teleportFailed(player)
end

-- From a story server back to a public arena server (Studio: TeleportFailed). Yields. A writable
-- profile saves first (a failed save never teleports); an Unsaved one has nothing to save; one still
-- loading stays.
function ModeService.goArena(player: Player)
	if RunService:IsStudio() then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return
	end
	if _teleporting[player] or player.Parent ~= Players then
		return
	end
	_teleporting[player] = true
	local saved = if PlayerData.canWrite(player)
		then PlayerData.saveNow(player)
		else player:GetAttribute(Attr.DataState) == Values.DataUnsaved
	if not saved or not teleportWithRetries(player, nil) then
		teleportFailed(player)
	end
end

-- Studio only, with one player: this server becomes their story server (ServerMode Story, the
-- owner, the story clock, booth Story.SoloBooth), then StoryService.begin. True when the chapter
-- began.
function ModeService.convertToStory(player: Player, chapterIndex: number): boolean
	if not RunService:IsStudio() then
		error("ModeService.convertToStory is Studio only")
	end
	if player.Parent ~= Players or #Players:GetPlayers() ~= SOLO_PLAYERS then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return false
	end
	setMode(Values.ModeStory)
	setOwner(player.UserId)
	_awaitToken[player] = nil
	SetService.enterStory()
	if StageService.boothIndexOf(player) ~= StoryCfg.SoloBooth then
		RhythmService.clear(player) -- the old booth's drop beats and combo reset
		StageService.clear(player)
		StageService.assignBoothAt(player, StoryCfg.SoloBooth)
		RhythmService.onJoin(player)
	end
	settle(player)
	local profile = PlayerData.get(player)
	Analytics.custom(
		player,
		Analytics.Custom.StoryEntered,
		nil,
		if profile then profile.venue else nil
	)
	return story().begin(player, chapterIndex, false)
end

-- To a story server for chapterIndex (0 = the default chapter). Studio converts this server; live
-- saves first (a failed save never teleports) and teleports to a fresh reserved server. Yields.
function ModeService.goStory(player: Player, chapterIndex: number)
	if RunService:IsStudio() then
		ModeService.convertToStory(player, chapterIndex)
		return
	end
	if _teleporting[player] or player.Parent ~= Players then
		return
	end
	_teleporting[player] = true
	if not PlayerData.saveNow(player) then
		teleportFailed(player)
		return
	end
	local options = Instance.new("TeleportOptions")
	options.ShouldReserveServer = true
	options:SetTeleportData({ [TELEPORT_CHAPTER_KEY] = chapterIndex })
	if not teleportWithRetries(player, options) then
		teleportFailed(player)
	end
end

local function joinStory(player: Player)
	player:SetAttribute(Attr.AwaitingMode, false)
	if _ownerUserId == NO_OWNER then
		setOwner(player.UserId)
	end
	if _ownerUserId ~= player.UserId then
		StageService.markBoothless(player, true)
		task.spawn(ModeService.goArena, player)
		return
	end
	StageService.assignBoothAt(player, StoryCfg.SoloBooth)
	settle(player)
	readHint(player)
end

local function joinArena(player: Player)
	if _chosen[player.UserId] == Values.ModeArena then
		ModeService.claimArena(player)
		return
	end
	StageService.markBoothless(player, false)
	player:SetAttribute(Attr.AwaitingMode, true)
	armChoiceTimeout(player)
end

-- The handler ------------------------------------------------------------------------------------------

local function onModeChoose(player: Player, modeIndex: unknown, chapterIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_MODE_CHOOSE) then
		return
	end
	if not isWhole(modeIndex) or not isWhole(chapterIndex) then
		return
	end
	local modeRow = Content.Modes[modeIndex :: number]
	local chapter = chapterIndex :: number
	if modeRow == nil or chapter < NO_CHAPTER or chapter > #Content.Chapters then
		return
	end
	if _teleporting[player] then
		return
	end
	if modeRow.id == Values.ModeArena then
		-- The arena writes nothing: any resolved profile (Ready or Unsaved) may take a booth here, or
		-- leave a story server for a public one.
		if not isResolved(player) then
			return
		end
		if _mode == Values.ModeStory then
			task.spawn(ModeService.goArena, player)
		elseif player:GetAttribute(Attr.AwaitingMode) == true then
			ModeService.claimArena(player)
		end
		return
	end
	if _mode == Values.ModeStory or not PlayerData.canWrite(player) then
		return -- a story server takes only the arena; the story needs a writable profile
	end
	if chapter ~= NO_CHAPTER then
		local profile = PlayerData.get(player)
		if profile == nil or not story().isOpen(profile, chapter) then
			return
		end
	end
	if RunService:IsStudio() and #Players:GetPlayers() ~= SOLO_PLAYERS then
		notify(player, MESSAGE_TELEPORT_FAILED)
		return
	end
	task.spawn(ModeService.goStory, player, chapter)
end

-- Public -------------------------------------------------------------------------------------------------

-- Decides and publishes this server's mode (Main, before PlayerData.init).
function ModeService.detect(): string
	local mode = Values.ModeArena
	if RunService:IsStudio() then
		if ServerStorage:GetAttribute(Attr.DevServerMode) == Values.ModeStory then
			mode = Values.ModeStory
		end
	elseif game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
		mode = Values.ModeStory -- a reserved server: only ModeService's teleports reach it
	end
	setMode(mode)
	setOwner(NO_OWNER)
	return mode
end

-- Values.ModeArena or Values.ModeStory.
function ModeService.mode(): string
	return _mode
end

function ModeService.isStory(): boolean
	return _mode == Values.ModeStory
end

-- The story server's owner (StoryOwnerUserId), 0 before its first player.
function ModeService.ownerUserId(): number
	return _ownerUserId
end

-- Join (Main, after leaderstats, before the profile loads): the title, the arena booth or the solo
-- story booth.
function ModeService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	if _mode == Values.ModeStory then
		joinStory(player)
	else
		joinArena(player)
	end
end

-- The story server's chapter hint for this player, once (StoryService.onJoin takes it).
function ModeService.takeHint(player: Player): number?
	local hint = _hints[player]
	_hints[player] = nil
	return hint
end

-- Leave (Main, before StageService.clear). The arena choice (by UserId) and the story owner stay
-- for a reconnect in this server.
function ModeService.clear(player: Player)
	_teleporting[player] = nil
	_hints[player] = nil
	_awaitToken[player] = nil
end

-- Studio only; only Main's DevHooks reaches it. Mode(player, "Story", chapter?): convertToStory
-- (one player; chapter defaults to 0, the default chapter). Mode(player, "Arena"): claimArena while
-- the player awaits a choice; from a story server, "restart play". Returns a short string.
function ModeService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("ModeService.dev is Studio only")
	end
	if op ~= DEV_MODE then
		return "unknown op"
	end
	if first == Values.ModeStory then
		local chapter: any = if second == nil then NO_CHAPTER else second
		if not isWhole(chapter) or chapter < NO_CHAPTER or chapter > #Content.Chapters then
			return "bad arguments"
		end
		if not PlayerData.canWrite(player) then
			return "not ready"
		end
		if #Players:GetPlayers() ~= SOLO_PLAYERS then
			return "needs one player"
		end
		local begun = ModeService.convertToStory(player, chapter)
		return if begun then "ok story " .. tostring(chapter) else "story (chapter not begun)"
	elseif first == Values.ModeArena then
		if _mode == Values.ModeStory then
			return "restart play"
		end
		if player:GetAttribute(Attr.AwaitingMode) ~= true then
			return "not awaiting"
		end
		ModeService.claimArena(player)
		return "ok arena"
	end
	return "bad arguments"
end

-- Binds Mode_Choose and TeleportInitFailed. Main runs it last, after StoryService.init.
function ModeService.init()
	if _initialized then
		return
	end
	_initialized = true
	assert(
		Content.ModeById[Values.ModeArena] ~= nil and Content.ModeById[Values.ModeStory] ~= nil,
		"ModeService: Content.Modes must hold Arena and Story"
	)
	Remotes.Mode_Choose.OnServerEvent:Connect(onModeChoose)
	TeleportService.TeleportInitFailed:Connect(onTeleportInitFailed)
end

return table.freeze(ModeService)
