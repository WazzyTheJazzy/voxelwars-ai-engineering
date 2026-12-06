--!strict
--[[
	MatchService
	============
	Runs any number of concurrent matches, each in its own arena slot.
	A match is a generic container (players, teams, arena, timer); everything
	game-specific lives in the mode module it was created with.

	Mode module contract (all optional except Build and Spawn*):
	  Id, DisplayName, Description, Color, MinPlayers, MaxPlayers
	  Duration                      seconds before OnTimeout
	  AllowBuilding                 see VoxelService
	  Build(match)                  generate the arena (may yield)
	  Setup(match)                  teams/roles/state, before anyone spawns
	  SpawnAll(match)               place every player (default: mode.Respawn each)
	  Respawn(match, player)        spawn one player with their loadout
	  Start(match)                  after spawning, when State becomes "Playing"
	  Tick(match, dt)               10 Hz while Playing
	  OnDeath(match, player, killer?)   default: eliminate
	  OnLeave(match, player)        a player quit or left mid-game
	  OnTimeout(match)              default: draw
	  Scoreboard(match, player) -> (title, { lines })
	  CheckWin(match)               called after deaths/leaves
	  Cleanup(match)
	  NoRewards                     nothing of this match reaches the saved profile (Training)

	A participant is a real Player or a server Bot (Server.Participant); every
	Player-API access goes through Participant helpers, and only real players
	ever reach OnStat (Wins, Kills).

	Decor (Polish, architecture-arenas.md): Init's Dress hook (ArenaDecor.Dress) dresses each map after
	Build/Setup and before Spawning, in its own pcall. A failed Build is never dressed, a dress fault only
	warns, and with the hook nil (Polish off) every map stays bare.

	Slots (Release 4 Wave A, scratchpad r4wa/contract.md): slot s starts at ArenaOrigin + (s * spacing, 0, 0), the
	spacing Config.Scale.Arenas.Spacing while Scale and Scale.Arenas are on, read at each Start, else ArenaSpacing.
	A running match keeps the origin it started with.

	Paced loading and closing (Release 4 Wave A, A4; scratchpad r4wa4/contract.md): BuildBudget.On() is read once at
	each Start. A match started with it on is paced for its whole life, as it keeps its origin: Start's thread is a
	BuildBudget job through Build, Setup, dress and the spawns (every block, prop and body one step on the shared frame
	budget), and finishes being one before Playing, so Playing still means Start is done. A Close of it cancels a
	build still running (the build stops at its next step; Start then returns nil quietly), frees its place in the
	match list at once, keeps its slot reserved, and clears its blocks (a block a step), then the rest of its folder
	(a prop, rig or decor group a step), on a thread of its own; only then is the slot free. Playing stamps
	MatchStartedAt and gives the start loadout only to those still in it (A2b's review-correctness-r0 #3, A4's
	review-security-r0 #1). A match started with it off runs every line as before. PendingClears() and
	IsClearing(match) read the reservations.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local KitAssets = require(Shared:WaitForChild("KitAssets"))
local Net = require(Shared:WaitForChild("Net"))

local Services = script.Parent
local VoxelService = require(Services:WaitForChild("VoxelService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local CharacterService = require(Services:WaitForChild("CharacterService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local BuildBudget = require(Services:WaitForChild("BuildBudget"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))

type Participant = Participant.Participant

local B = Config.BLOCK
local STAND_HEIGHT = B / 2 + 2.6 -- studs from a cell centre up to a standing root
local WEAR_CONTEXT_MATCH = "Match" -- Shared.Wear Options.Context for a life in a match (Slice 10)
local titleRemote = Net.Get("Hud_Title")
local noticeRemote = Net.Get("Hud_Notice")
local scoreboardRemote = Net.Get("Hud_Scoreboard")

export type TeamDef = { Name: string, Color: Color3 }

export type PlayerState = {
	Team: string?,
	Alive: boolean,
	Eliminated: boolean,
	InMatch: boolean,
	Quit: boolean,
	Kills: number,
	FinalKills: number,
	RealKills: number, -- kills on real players (meta rewards)
	RealFinalKills: number,
	BotKills: number,
	HeldKills: number, -- lifetime Kills a HideKiller mode holds back until End
	Deaths: number,
	Data: { [string]: any },
}

export type Team = {
	Name: string,
	Color: Color3,
	Members: { Participant },
	Index: number,
	Data: { [string]: any },
}

export type Arena = {
	Id: number,
	Origin: Vector3,
	OriginCell: Vector3,
	Folder: Folder,
	BlockFolder: Folder,
	PropFolder: Folder,
	BuildMin: Vector3?,
	BuildMax: Vector3?,
}

type MatchFields = {
	Id: number,
	Mode: any,
	Players: { Participant },
	PlayerStates: { [any]: PlayerState },
	Teams: { [string]: Team },
	TeamOrder: { Team },
	StartTeamCount: number,
	State: string,
	Data: { [string]: any },
	EndsAt: number?,
	StartedAt: number,
	EndedAt: number?,
	Winners: { Participant },
	WinCounted: { [any]: boolean },
	Arena: Arena,
	Source: string,
	StartRealCount: number,
	BotCount: number,
	StartParticipants: { Participant },
}

export type StartOptions = { Source: string?, Data: { [string]: any }? }

local TEAM_DEFS: { TeamDef } = {
	{ Name = "Red", Color = Color3.fromRGB(255, 85, 85) },
	{ Name = "Blue", Color = Color3.fromRGB(85, 85, 255) },
	{ Name = "Green", Color = Color3.fromRGB(85, 255, 85) },
	{ Name = "Yellow", Color = Color3.fromRGB(255, 255, 85) },
	{ Name = "Aqua", Color = Color3.fromRGB(85, 255, 255) },
	{ Name = "White", Color = Color3.fromRGB(240, 240, 240) },
	{ Name = "Pink", Color = Color3.fromRGB(255, 120, 200) },
	{ Name = "Gray", Color = Color3.fromRGB(150, 150, 150) },
}

-- ─── Match class ───────────────────────────────────────────────────────────

local Match = {}
Match.__index = Match

export type Match = typeof(setmetatable({} :: MatchFields, Match))

local MatchService = {}
MatchService.TeamDefs = TEAM_DEFS

local matches: { [number]: Match } = {} -- by arena slot
local playerMatch: { [any]: Match } = {}
local sendToLobby: ((Player) -> ())? = nil
local releaseBot: ((any) -> ())? = nil
local onMatchEnded: ((Match, { Participant }) -> ())? = nil
local dressArena: ((Match) -> any)? = nil -- ArenaDecor.Dress under Polish; nil leaves every map bare
local nextMatchId = 0
-- A4 (BuildBudget): the matches started paced (each kept until its clear is done), the Start job of each one still
-- loading, and the slots whose old parts a paced close is still clearing. All three stay empty while the switch is off.
local pacedMatches: { [Match]: boolean } = {}
local buildJobs: { [Match]: BuildBudget.Job } = {}
local clearing: { [number]: Match } = {}

local function newPlayerState(): PlayerState
	return {
		Team = nil,
		Alive = false,
		Eliminated = false,
		InMatch = true,
		Quit = false, -- left before being eliminated or before the end: no win credit
		Kills = 0,
		FinalKills = 0,
		RealKills = 0,
		RealFinalKills = 0,
		BotKills = 0,
		HeldKills = 0,
		Deaths = 0,
		Data = {},
	}
end

function Match.GetState(self: Match, player: Participant): PlayerState?
	return self.PlayerStates[player]
end

function Match.GetTeamName(self: Match, player: Participant): string?
	local ps = self.PlayerStates[player]
	return if ps then ps.Team else nil
end

function Match.GetTeam(self: Match, player: Participant): Team?
	local name = self:GetTeamName(player)
	return if name then self.Teams[name] else nil
end

function Match.IsAlive(self: Match, player: Participant): boolean
	local ps = self.PlayerStates[player]
	return ps ~= nil and ps.Alive and ps.InMatch
end

-- Players still in the match and not eliminated (alive or waiting to respawn).
function Match.Remaining(self: Match): { Participant }
	local list = {}
	for _, player in self.Players do
		local ps = self.PlayerStates[player]
		if ps and ps.InMatch and not ps.Eliminated then
			table.insert(list, player)
		end
	end
	return list
end

function Match.RemainingTeams(self: Match): { Team }
	local list = {}
	for _, team in self.TeamOrder do
		for _, member in team.Members do
			local ps = self.PlayerStates[member]
			if ps and ps.InMatch and not ps.Eliminated then
				table.insert(list, team)
				break
			end
		end
	end
	return list
end

-- Deals players round-robin into the fewest teams that respect teamSize.
function Match.AssignTeams(self: Match, teamSize: number, maxTeams: number?)
	local shuffled = table.clone(self.Players)
	for i = #shuffled, 2, -1 do
		local j = math.random(1, i)
		shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
	end
	-- At least two teams whenever there are two players, so nobody starts alone
	-- on one side; a solo Studio test gets a single team.
	local teamCount = math.ceil(#shuffled / teamSize)
	if #shuffled >= 2 then
		teamCount = math.max(2, teamCount)
	end
	teamCount = math.clamp(teamCount, 1, math.min(maxTeams or #TEAM_DEFS, #TEAM_DEFS))
	self.Teams = {}
	self.TeamOrder = {}
	for i = 1, teamCount do
		local def = TEAM_DEFS[i]
		local team: Team =
			{ Name = def.Name, Color = def.Color, Members = {}, Index = i, Data = {} }
		self.Teams[def.Name] = team
		table.insert(self.TeamOrder, team)
	end
	for i, player in shuffled do
		local team = self.TeamOrder[(i - 1) % teamCount + 1]
		table.insert(team.Members, player)
		local ps = self.PlayerStates[player]
		if ps then
			ps.Team = team.Name
		end
		Participant.SetAttribute(player, "TeamColor", team.Color)
	end
end

-- Each player is their own "team" (free-for-all). Handy for RemainingTeams.
function Match.AssignSolo(self: Match)
	self:AssignTeams(1, #TEAM_DEFS)
end

-- ─── Arena coordinates (local cells relative to the arena origin) ──────────

function Match.Cell(self: Match, x: number, y: number, z: number): Vector3
	return self.Arena.OriginCell + Vector3.new(x, y, z)
end

function Match.WorldAt(self: Match, x: number, y: number, z: number): Vector3
	return Grid.Center(self:Cell(x, y, z))
end

-- CFrame standing on top of local cell (x, y, z), facing `lookAt` (local cell).
function Match.StandOn(self: Match, x: number, y: number, z: number, lookAt: Vector3?): CFrame
	local pos = self:WorldAt(x, y, z) + Vector3.new(0, STAND_HEIGHT, 0)
	if lookAt then
		local target = self:WorldAt(lookAt.X, y, lookAt.Z) + Vector3.new(0, STAND_HEIGHT, 0)
		if (target - pos).Magnitude > 0.1 then
			return CFrame.lookAt(pos, target)
		end
	end
	return CFrame.new(pos)
end

function Match.SetBlock(self: Match, x: number, y: number, z: number, id: string, opts: any?)
	return VoxelService.SetBlock(self.Arena, self:Cell(x, y, z), id, opts)
end

function Match.GetBlock(self: Match, x: number, y: number, z: number)
	return VoxelService.Get(self:Cell(x, y, z))
end

function Match.RemoveBlock(self: Match, x: number, y: number, z: number)
	return VoxelService.Remove(Grid.Key(self:Cell(x, y, z)))
end

function Match.Fill(self: Match, a: Vector3, b: Vector3, pick: any, opts: any?)
	local origin = self.Arena.OriginCell
	VoxelService.Fill(self.Arena, origin + a, origin + b, function(cell: Vector3): string?
		if type(pick) == "function" then
			return pick(cell - origin)
		end
		return pick
	end, opts)
end

function Match.SetBuildBounds(self: Match, a: Vector3, b: Vector3)
	local o = self.Arena.OriginCell
	self.Arena.BuildMin = o
		+ Vector3.new(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z))
	self.Arena.BuildMax = o
		+ Vector3.new(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z))
end

-- Non-block decoration/props (NPCs, generators, pickups) live here.
function Match.AddProp(self: Match, instance: Instance): Instance
	instance.Parent = self.Arena.PropFolder
	BuildBudget.Step() -- A4: a paced build's unit (a kiosk's whole rig is one); a no-op off a job thread
	return instance
end

-- ─── Messaging ─────────────────────────────────────────────────────────────

-- target: nil = everyone in the match, one participant, or a list of them.
-- Bots are skipped by Participant.FireClient.
function Match.Title(
	self: Match,
	target: (Participant | { Participant })?,
	text: string,
	subtitle: string?,
	color: Color3?,
	duration: number?
)
	local list: { Participant }
	if target == nil then
		list = self.Players
	elseif Participant.Is(target) then
		list = { target :: Participant }
	else
		list = target :: { Participant }
	end
	for _, player in list do
		local ps = self.PlayerStates[player]
		if ps and ps.InMatch then
			Participant.FireClient(
				titleRemote,
				player,
				text,
				subtitle or "",
				color or Color3.new(1, 1, 1),
				duration or 2.5
			)
		end
	end
end

-- kinds "Kill" and "FinalKill" go to MatchHud's KillFeed; mine is true for the killer or breaker.
function Match.Notice(self: Match, text: string, kind: string?, killer: Participant?)
	for _, player in self.Players do
		local ps = self.PlayerStates[player]
		if ps and ps.InMatch then
			Participant.FireClient(noticeRemote, player, text, kind, killer == player)
		end
	end
end

-- ─── Lifecycle helpers used by modes ───────────────────────────────────────

-- A bot's root back on the server: no client may ever simulate a bot. Never called for a player, whose
-- character is theirs to simulate.
local function claimBotRoot(bot: Participant)
	local root = Participant.Root(bot)
	if root then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
end

--[[ Spawns a player at cframe with an empty hotbar, then runs loadout(player). ]]
function Match.SpawnPlayer(
	self: Match,
	player: Participant,
	cframe: CFrame,
	loadout: ((Participant) -> ())?
)
	local ps = self.PlayerStates[player]
	if not ps or not ps.InMatch or ps.Eliminated then
		return
	end
	InventoryService.Clear(player)
	local character = CharacterService.Spawn(player, cframe)
	if not character or playerMatch[player] ~= self or self.State == "Closed" or ps.Eliminated then
		return
	end
	ps.Alive = true
	if loadout then
		loadout(player)
	end
	LoadoutService.ApplySpawn(self, player)
	InventoryService.RefreshHeld(player)
	local team = self:GetTeam(player)
	-- Release 2 (Slice 10 decision 13): a class outfit shows in a match only on its own class, so the wear context
	-- names this life's class (nil in a mode without classes, for bots and harness matches without Meta). nil while
	-- kit art is off, where nothing reads it.
	local wearContext = if KitAssets.Enabled()
		then {
			Context = WEAR_CONTEXT_MATCH,
			ClassId = if LoadoutService.Applies(self, player)
				then LoadoutService.ClassOf(self, player :: any)
				else nil,
		}
		else nil
	CosmeticService.Dress(
		player,
		character,
		if team and not self.Mode.HideTeams then team.Color else nil,
		wearContext
	)
	MatchEvents.Fire("Spawned", { match = self, participant = player })
	if Participant.IsBot(player) then
		-- The spawn's welds land in the rig's first frame (the held item here and again in InventoryService.Sync's
		-- deferred rebuild, the cosmetics) and put its assembly back on automatic ownership, which
		-- Bot.LoadCharacter's claim does not survive (S67 final-checks #2). So it is claimed after them: now, after
		-- the Spawned listeners, and once more after the deferred rebuild queued by InventoryService.Clear above.
		claimBotRoot(player)
		task.defer(claimBotRoot, player)
	end
	-- A4: a body made on a paced Start's own thread (Training's SpawnAll spawns its dummies there) is one step; a
	-- respawn on its own thread, every spawn after Playing included, is not a job and never waits here.
	BuildBudget.Step()
end

function Match.Eliminate(self: Match, player: Participant, headline: string?, subtitle: string?)
	local ps = self.PlayerStates[player]
	if not ps or ps.Eliminated then
		return
	end
	ps.Eliminated = true
	ps.Alive = false
	if ps.InMatch then
		local delaySeconds = Config.Match.EliminateDelay
		self:Title(
			player,
			headline or Config.Meta.MatchHud.Copy.Eliminated,
			subtitle or "Returning to the lobby...",
			Color3.fromRGB(255, 85, 85),
			delaySeconds
		)
		task.delay(delaySeconds, function()
			-- Stay for the victory screen if the match just ended.
			if playerMatch[player] == self and self.State == "Playing" then
				MatchService.LeaveMatch(player)
			end
		end)
	end
	self:CheckWin()
end

function Match.CheckWin(self: Match)
	if self.State ~= "Playing" then
		return
	end
	if self.Mode.CheckWin then
		self.Mode.CheckWin(self)
		return
	end
	-- Default: last team (or player) standing wins.
	local teams = self:RemainingTeams()
	if #self.TeamOrder > 0 then
		if #teams <= 1 and (self.StartTeamCount >= 2 or #teams == 0) then
			local winner = teams[1]
			self:End(
				if winner then winner.Members else {},
				if winner then winner.Name .. " wins!" else "Draw"
			)
		end
	else
		local remaining = self:Remaining()
		if #remaining <= 1 and (#self.Players >= 2 or #remaining == 0) then
			local winner = remaining[1]
			self:End(
				remaining,
				if winner then Participant.DisplayName(winner) .. " wins!" else "Draw"
			)
		end
	end
end

-- Match-local counters always count; lifetime Kills only for a real killer, and
-- only on a real victim unless Config.Bots.KillsOnBotsCount. A mode whose rules hide
-- the killer (Mode.HideKiller: Murder Mystery) holds the lifetime Kill until End:
-- leaderstats show in every client's player list, so a live +1 would name him.
function Match.AddKill(self: Match, killer: Participant, final: boolean?, victim: Participant?)
	local ps = self.PlayerStates[killer]
	if ps then
		ps.Kills += 1
		if final then
			ps.FinalKills += 1
		end
		if victim ~= nil and Participant.IsPlayer(victim) then
			ps.RealKills += 1
			if final then
				ps.RealFinalKills += 1
			end
		elseif victim ~= nil then
			ps.BotKills += 1
		end
	end
	if
		not self.Mode.NoRewards
		and Participant.IsPlayer(killer)
		and (victim == nil or Participant.IsPlayer(victim) or Config.Bots.KillsOnBotsCount)
	then
		if self.Mode.HideKiller and ps then
			ps.HeldKills += 1
		else
			MatchService.OnStat(killer :: Player, "Kills", 1)
		end
	end
end

function Match.TimeLeft(self: Match): number
	local endsAt = self.EndsAt
	if not endsAt then
		return 0
	end
	return math.max(0, endsAt - os.clock())
end

function Match.End(self: Match, winners: { Participant }, headline: string?)
	if self.State == "Ended" or self.State == "Closed" then
		return
	end
	self.State = "Ended"
	self.EndedAt = os.clock()
	self.Winners = winners
	-- The lifetime Kills a HideKiller mode held back (Match.AddKill) land now, once the round is over.
	for p, ps in self.PlayerStates do
		if ps.HeldKills > 0 and Participant.IsPlayer(p) then
			MatchService.OnStat(p :: Player, "Kills", ps.HeldKills)
		end
		ps.HeldKills = 0
	end
	local winnerSet: { [any]: boolean } = {}
	for _, p in winners do
		winnerSet[p] = true
	end
	-- A saved Win needs a real player who did not quit, facing enough real
	-- opponents from the start of the match.
	local realOpponents = 0
	for _, p in self.StartParticipants do
		if Participant.IsPlayer(p) and not winnerSet[p] then
			realOpponents += 1
		end
	end
	for _, p in winners do
		local ps = self.PlayerStates[p]
		local counted = not self.Mode.NoRewards
			and Participant.IsPlayer(p)
			and ps ~= nil
			and not ps.Quit
			and realOpponents >= Config.Bots.MinRealOpponentsForWin
		self.WinCounted[p] = counted
		if counted then
			MatchService.OnStat(p :: Player, "Wins", 1)
		end
	end
	local showFor = Config.EndScreenTime - 1
	for _, player in self.Players do
		local ps = self.PlayerStates[player]
		if ps and ps.InMatch then
			if winnerSet[player] then
				self:Title(
					player,
					"VICTORY!",
					headline or "",
					Color3.fromRGB(255, 200, 40),
					showFor
				)
			elseif #winners == 0 then
				self:Title(
					player,
					"DRAW",
					headline or "Nobody won this time.",
					Color3.new(1, 1, 1),
					showFor
				)
			else
				self:Title(
					player,
					"GAME OVER",
					headline or "",
					Color3.fromRGB(255, 85, 85),
					showFor
				)
			end
		end
	end
	local ended = onMatchEnded
	if ended and not self.Mode.NoRewards then
		local ok, err = pcall(ended, self, winners)
		if not ok then
			warn("[Meta] reward error", err)
		end
	end
	MatchEvents.Fire("MatchEnded", {
		match = self,
		winners = winners,
		headline = headline,
		winCounted = self.WinCounted,
	})
	task.delay(Config.EndScreenTime, function()
		MatchService.Close(self)
	end)
end

-- ─── Service ───────────────────────────────────────────────────────────────

-- A live (non-harness) match with no real player still in it ends at once,
-- so bots never play on for nobody. Safe to call in any state.
local function endIfNoRealPlayers(match: Match)
	if
		not Config.Bots.EndWhenNoRealPlayers
		or match.Source == "harness"
		or match.State ~= "Playing"
	then
		return
	end
	for _, p in match.Players do
		local state = match.PlayerStates[p]
		if Participant.IsPlayer(p) and state and state.InMatch then
			return
		end
	end
	match:End({}, "Everyone left.")
end

-- Studs between arena slots on X for a match starting now (Config.Scale.Arenas, read at each Start).
local function arenaSpacing(): number
	local scale = Config.Scale
	if scale.Enabled and scale.Arenas.Enabled then
		return scale.Arenas.Spacing
	end
	return Config.ArenaSpacing
end

local function allocateSlot(): number
	local slot = 0
	while matches[slot] or clearing[slot] do -- A4: a slot a paced close still clears is not free yet
		slot += 1
	end
	return slot
end

-- ─── A4: paced loading and closing (BuildBudget; only for a match started with the switch on) ─────────

-- The Start job of a paced match ends: before Playing, or when the match closed while it loaded.
local function finishLoad(match: Match, job: BuildBudget.Job)
	if buildJobs[match] == job then
		buildJobs[match] = nil
	end
	BuildBudget.Finish(job)
end

-- A participant still in this match (one who left while it loaded may be in his next one by now).
local function stillIn(match: Match, player: Participant): boolean
	local ps = match.PlayerStates[player]
	return ps ~= nil and ps.InMatch
end

-- Playing's start loadout (class items, Block Pouch, Iron Purse, Apple Pouch). Unpaced: LoadoutService.ApplyStart,
-- as before. Paced (A4): only those still in the match, since one who left while it loaded may be in his next match by
-- now, and InventoryService.Give would put this match's items in his inventory there.
local function applyStartLoadout(match: Match, paced: boolean)
	if not paced then
		LoadoutService.ApplyStart(match)
		return
	end
	for _, player in match.Players do
		if stillIn(match, player) then
			LoadoutService.ApplyStartFor(match, player)
		end
	end
end

-- The spawns, on Start's job thread: each spawn's own work (a bot's body is made at once inside task.spawn) is a step.
local function spawnPaced(match: Match, mode: any)
	if mode.SpawnAll then
		mode.SpawnAll(match)
		BuildBudget.Step()
	else
		for _, player in match.Players do
			task.spawn(mode.Respawn, match, player)
			BuildBudget.Step()
		end
	end
end

-- A paced close's clear, on its own thread (a "Close" job): first the build, if one is still running, stops (at its
-- next step, or Scale.Build.CloseWaitSeconds pass), then the blocks go a block a step, then the rest of the folder an
-- item a step (each prop, kiosk rig, hologram or decor group whole, so no rig loses its parts one by one), then the
-- folder; only then is the slot free for a new arena. If anything fails, the rest goes at once, as an unpaced close
-- takes it.
local function clearPaced(match: Match, build: BuildBudget.Job?)
	local slot = match.Arena.Id
	local folder = match.Arena.Folder
	local job = BuildBudget.Begin("Close", match)
	local ok, err = pcall(function()
		BuildBudget.Phase(job, "Wait")
		local giveUp = os.clock() + Config.Scale.Build.CloseWaitSeconds
		while build and not BuildBudget.Stopped(build) and os.clock() < giveUp do
			BuildBudget.Wait()
		end
		if build and not BuildBudget.Stopped(build) then
			warn("[Match] a closed arena's build did not stop; clearing it anyway", match.Mode.Id)
		end
		BuildBudget.Phase(job, "Blocks")
		VoxelService.ClearArena(slot)
		BuildBudget.Phase(job, "Folder")
		for _, holder in folder:GetChildren() do
			if holder:IsA("Folder") or holder:IsA("Model") then
				for _, item in holder:GetChildren() do
					item:Destroy()
					BuildBudget.Step()
				end
			else
				holder:Destroy()
				BuildBudget.Step()
			end
		end
	end)
	BuildBudget.Finish(job)
	if not ok then
		warn("[Match] paced clear failed", match.Mode.Id, err)
		VoxelService.ClearArena(slot) -- no longer a job: the rest at once
	end
	folder:Destroy()
	if clearing[slot] == match then
		clearing[slot] = nil
	end
	pacedMatches[match] = nil
end

-- Close's part for a paced match, after its players have left: the build cancelled, the match out of the list (as an
-- unpaced close leaves it), the slot reserved, and the clear started on its own thread.
local function closePaced(match: Match)
	local slot = match.Arena.Id
	local build = buildJobs[match]
	if build then
		BuildBudget.Cancel(build)
	end
	if matches[slot] == match then
		matches[slot] = nil
	end
	clearing[slot] = match
	task.spawn(clearPaced, match, build)
end

function MatchService.GetMatch(player: Participant): Match?
	return playerMatch[player]
end

function MatchService.GetMatchById(id: number): Match?
	for _, match in matches do
		if match.Id == id then
			return match
		end
	end
	return nil
end

function MatchService.ListMatches(): { Match }
	local list: { Match } = {}
	for _, match in matches do
		table.insert(list, match)
	end
	return list
end

-- Real players in this mode's matches (the lobby "Playing" count).
function MatchService.CountPlaying(modeId: string): number
	local n = 0
	for _, match in matches do
		if match.Mode.Id == modeId and match.State ~= "Closed" then
			for _, player in match.Players do
				local ps = match.PlayerStates[player]
				if ps and ps.InMatch and Participant.IsPlayer(player) then
					n += 1
				end
			end
		end
	end
	return n
end

--[[
	Starts a match for real players and bots. opts.Source is "queue" (default),
	"training" or "harness"; opts.Data is merged into match.Data before Build in Studio
	only. Returns the match, or nil when the build fails.
]]
function MatchService.Start(mode: any, players: { Participant }, opts: StartOptions?): Match?
	local o: StartOptions = opts or {}
	local slot = allocateSlot()
	nextMatchId += 1
	local origin = Config.ArenaOrigin + Vector3.new(slot * arenaSpacing(), 0, 0)

	local folder = Instance.new("Folder")
	folder.Name = string.format("Arena%d_%s", slot, mode.Id)
	local blockFolder = Instance.new("Folder")
	blockFolder.Name = "Blocks"
	blockFolder.Parent = folder
	local propFolder = Instance.new("Folder")
	propFolder.Name = "Props"
	propFolder.Parent = folder
	local arenasRoot = workspace:FindFirstChild("Arenas")
	if not arenasRoot then
		local created = Instance.new("Folder")
		created.Name = "Arenas"
		created.Parent = workspace
		arenasRoot = created
	end
	folder.Parent = arenasRoot

	local fields: MatchFields = {
		Id = nextMatchId,
		Mode = mode,
		Players = table.clone(players),
		PlayerStates = {},
		Teams = {},
		TeamOrder = {},
		StartTeamCount = 0,
		State = "Loading",
		Data = {},
		EndsAt = nil,
		StartedAt = os.clock(),
		Winners = {},
		WinCounted = {},
		Source = o.Source or "queue",
		StartRealCount = 0,
		BotCount = 0,
		StartParticipants = table.clone(players),
		Arena = {
			Id = slot,
			Origin = origin,
			OriginCell = Grid.ToCell(origin),
			Folder = folder,
			BlockFolder = blockFolder,
			PropFolder = propFolder,
			BuildMin = nil,
			BuildMax = nil,
		},
	}
	local match: Match = setmetatable(fields, Match)
	matches[slot] = match
	-- A4: this match's pacing, read once here and kept for its build and its close, as its origin is.
	local job = if BuildBudget.On() and not BuildBudget.Paced()
		then BuildBudget.Begin("Start", match)
		else nil
	if job then
		pacedMatches[match] = true
		buildJobs[match] = job
	end

	for _, player in players do
		match.PlayerStates[player] = newPlayerState()
		playerMatch[player] = match
		Participant.SetAttribute(player, "Mode", mode.Id)
		if Participant.IsBot(player) then
			match.BotCount += 1
		else
			match.StartRealCount += 1
		end
	end
	if Config.IsStudio and o.Data then
		for k, v in o.Data do
			match.Data[k] = v
		end
	end
	match:Title(nil, string.upper(mode.DisplayName), "Loading map...", mode.Color, 2)

	if job then
		BuildBudget.Phase(job, "Build")
	end
	local ok, err = pcall(function()
		mode.Build(match)
		if mode.Setup then
			if job then
				BuildBudget.Phase(job, "Setup")
			end
			mode.Setup(match)
		end
	end)
	if job and job.Cancelled then
		finishLoad(match, job) -- A4: closed while it loaded; Close's clear takes what the build placed
		return nil
	end
	if not ok then
		warn("[Match] failed to build", mode.Id, err)
		match:Notice("Something went wrong building the map. Returning to the lobby.")
		MatchService.Close(match)
		if job then
			finishLoad(match, job)
		end
		return nil
	end
	match.StartTeamCount = #match.TeamOrder
	local dress = dressArena
	if dress then
		if job then
			BuildBudget.Phase(job, "Dress")
		end
		local dressOk, dressErr = pcall(dress, match)
		if job and job.Cancelled then
			finishLoad(match, job)
			return nil
		end
		if not dressOk then
			warn("[ArenaDecor] dress failed", mode.Id, dressErr)
		end
	end

	match.State = "Spawning"
	if job then
		-- A4: the job ends before Playing, so nothing from Playing on waits on the budget.
		BuildBudget.Phase(job, "Spawn")
		local spawned, spawnErr = pcall(spawnPaced, match, mode)
		finishLoad(match, job)
		if job.Cancelled or match.State == "Closed" then
			return nil
		end
		if not spawned then
			error(spawnErr, 0) -- as an unpaced SpawnAll's error leaves Start
		end
	elseif mode.SpawnAll then
		mode.SpawnAll(match)
	else
		for _, player in match.Players do
			task.spawn(mode.Respawn, match, player)
		end
	end
	match.State = "Playing"
	match.StartedAt = os.clock()
	-- Server-clock stamp the client reads for the grace countdown (display only). A4 (review-correctness-r0 #3): a
	-- paced match, whose load can take seconds, stamps only those still in it; one who left while it loaded may be in
	-- his next match already.
	local startedAt = workspace:GetServerTimeNow()
	for _, player in match.Players do
		if not job or stillIn(match, player) then
			Participant.SetAttribute(player, "MatchStartedAt", startedAt)
		end
	end
	if mode.Duration then
		match.EndsAt = os.clock() + mode.Duration
	end
	if mode.Start then
		mode.Start(match)
	end
	local loadoutOk, loadoutErr = pcall(applyStartLoadout, match, job ~= nil)
	if not loadoutOk then
		warn("[Meta] loadout error", loadoutErr)
	end
	if match.BotCount > 0 and not mode.NoRewards then
		local copy = Config.Meta.MatchHud.Copy
		match:Notice(
			string.format(
				if match.BotCount == 1 then copy.BotJoined else copy.BotsJoined,
				match.BotCount
			)
		)
		match:Notice(copy.BotNote)
	end
	MatchEvents.Fire("MatchStarted", { match = match })
	-- Anyone who left while the map loaded
	match:CheckWin()
	endIfNoRealPlayers(match)
	return match
end

--[[
	Removes a participant from their match. From the lobby button or after an
	elimination a player is sent back to the lobby and a bot is released.
	`leavingGame` is true from PlayerRemoving or a bot release: the participant
	is being destroyed, so nothing may respawn them or write state for them.
]]
function MatchService.LeaveMatch(player: Participant, leavingGame: boolean?)
	local match = playerMatch[player]
	if not match then
		return
	end
	local ps = match.PlayerStates[player]
	playerMatch[player] = nil
	if not leavingGame then
		Participant.SetAttribute(player, "Mode", nil)
		Participant.SetAttribute(player, "TeamColor", nil)
		Participant.SetAttribute(player, "MatchStartedAt", nil)
	end
	if ps and ps.InMatch then
		ps.InMatch = false
		ps.Alive = false
		if match.State ~= "Ended" and match.State ~= "Closed" and not ps.Eliminated then
			ps.Quit = true
		end
		if match.State == "Playing" and not ps.Eliminated then
			ps.Eliminated = true
			if match.Mode.OnLeave then
				match.Mode.OnLeave(match, player)
			end
			match:CheckWin()
		end
	end
	-- A live match with no real player left ends instead of running for bots.
	endIfNoRealPlayers(match)
	local lobby = sendToLobby
	local release = releaseBot
	if Participant.IsBot(player) then
		if not leavingGame and release then
			task.spawn(release, player)
		end
	elseif not leavingGame and Participant.IsPresent(player) and lobby then
		task.spawn(lobby, player :: Player)
	end
end

function MatchService.Close(match: Match)
	if match.State == "Closed" then
		return
	end
	match.State = "Closed"
	if match.Mode.Cleanup then
		pcall(match.Mode.Cleanup, match)
	end
	for _, player in match.Players do
		if playerMatch[player] == match then
			MatchService.LeaveMatch(player)
		end
	end
	if pacedMatches[match] then
		closePaced(match) -- A4: started paced, so it clears on the frame budget
		return
	end
	VoxelService.ClearArena(match.Arena.Id)
	match.Arena.Folder:Destroy()
	if matches[match.Arena.Id] == match then
		matches[match.Arena.Id] = nil
	end
end

-- A4: slots a paced close is still clearing (their parts are not all gone, so no new arena takes them yet).
function MatchService.PendingClears(): number
	local n = 0
	for _ in clearing do
		n += 1
	end
	return n
end

-- A4: true while a paced close of `match` is still clearing its slot.
function MatchService.IsClearing(match: Match): boolean
	return clearing[match.Arena.Id] == match
end

-- Routed from CharacterService when any character dies.
function MatchService.HandleDeath(player: Participant): boolean
	local cause = CharacterService.TakeDeathCause(player)
	local match = playerMatch[player]
	if not match then
		return false
	end
	local ps = match.PlayerStates[player]
	if not ps or not ps.Alive then
		return true
	end
	ps.Alive = false
	ps.Deaths += 1
	local killer = CombatService.GetKiller(player)
	if match.State ~= "Playing" then
		return true
	end
	MatchEvents.Fire("Death", { match = match, victim = player, killer = killer, cause = cause })
	if match.Mode.OnDeath then
		match.Mode.OnDeath(match, player, killer)
	else
		if killer and killer ~= player then
			match:AddKill(killer, true, player)
			match:Notice(CosmeticService.KillLine(killer, player), "Kill", killer)
		else
			match:Notice(Participant.DisplayName(player) .. " died.", "Kill")
		end
		match:Eliminate(player)
	end
	return true
end

function MatchService.KillY(player: Participant): number?
	local match = playerMatch[player]
	if match then
		return match.Arena.Origin.Y - Config.VoidDepth
	end
	return nil
end

-- Overwritten by Main to hook into StatsService.
function MatchService.OnStat(_player: Player, _stat: string, _amount: number) end

-- One timed-out match: try its OnTimeout (or a draw) once; close it if that fails.
local function runTimeout(match: Match)
	match.EndsAt = nil -- one attempt; TimeLeft() reads 0 from here on
	local ok, err = pcall(function()
		if match.Mode.OnTimeout then
			match.Mode.OnTimeout(match)
		else
			match:End({}, "Time's up!")
		end
	end)
	if not ok then
		warn("[Match] timeout error", match.Mode.Id, err)
		task.delay(Config.EndScreenTime, MatchService.Close, match)
	end
end

function MatchService.Init(h: {
	SendToLobby: (Player) -> (),
	ReleaseBot: ((any) -> ())?,
	OnMatchEnded: ((Match, { Participant }) -> ())?,
	Dress: ((Match) -> any)?,
})
	sendToLobby = h.SendToLobby
	releaseBot = h.ReleaseBot
	onMatchEnded = h.OnMatchEnded
	dressArena = h.Dress

	Participant.OnRemoving(function(player)
		if playerMatch[player] then
			MatchService.LeaveMatch(player, true)
		end
	end)

	-- Mode ticks and timers (10 Hz). Every mode call is protected: one broken
	-- match must never stop the others.
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.Match.TickInterval)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, match in matches do
				if match.State == "Playing" then
					if match.Mode.Tick then
						local ok, err = pcall(match.Mode.Tick, match, dt)
						if not ok then
							warn("[Match] tick error", match.Mode.Id, err)
						end
					end
					local endsAt = match.EndsAt
					if match.State == "Playing" and endsAt and now >= endsAt then
						runTimeout(match)
					end
				end
			end
		end
	end)

	-- Scoreboards (2 Hz)
	task.spawn(function()
		while true do
			task.wait(Config.Match.ScoreboardInterval)
			for _, match in matches do
				if
					match.Mode.Scoreboard and (match.State == "Playing" or match.State == "Ended")
				then
					for _, player in match.Players do
						local ps = match.PlayerStates[player]
						if
							ps
							and ps.InMatch
							and Participant.IsPresent(player)
							and Participant.IsPlayer(player)
						then
							local ok, title, lines = pcall(match.Mode.Scoreboard, match, player)
							if ok then
								Participant.FireClient(scoreboardRemote, player, title, lines)
							else
								warn("[Match] scoreboard error", match.Mode.Id, title)
							end
						end
					end
				end
			end
		end
	end)
end

-- Formats seconds as M:SS for scoreboards.
function MatchService.FormatTime(seconds: number): string
	local whole = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

return MatchService
