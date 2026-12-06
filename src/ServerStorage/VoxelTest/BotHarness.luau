--!strict
--[[
	BotHarness (Studio only)
	========================
	Lets the Game Master run real multi-participant matches from a solo MCP
	play session. Main requires this module only when RunService:IsStudio();
	Init creates ServerStorage.VoxelTest.HarnessCall (BindableFunction) whose
	OnInvoke runs inside the game VM, so it sees the live services. Clients
	cannot reach ServerStorage. Every entry point errors outside Studio.

	Call (execute_luau, datamodel "Server", during a play session):
	  game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("ping")
	Commands: ping, start, script, place, shell, kill, report, check, setFill,
	fillPolicy, rush, stop, reset. Each returns a JSON string.
	start { meta = true } marks the match Data.Meta, so it pays rewards and
	applies loadouts like a live match. Extend() lets MetaHarness add checks
	(C20-C38) and commands; recount covers every registered check. A check
	that passed once in this session keeps its pass (buglist B2: a bare check
	after reset re-evaluated against cleared logs).
	start { ..., map = "A" | "B", merge = boolean, angle = number }: Release 4 Wave B's Studio
	seams (scratchpad r4wb/contract.md section 9.2), into match.Data.MapFit, MapMerge and RingAngle.
	C126 (T33, Murder Mystery keeps the killer secret): t126Kill { mode = "BedWars" }
	(the control, first), then t126Kill { mode = "MurderMystery" }, then check C126.
	C127 (S67 final-checks #2, no client simulates a freshly spawned bot): t127Owner { mode = "Duels",
	control = true } (the control, first), then t127Owner { mode = "BedWars" } twice,
	t127Owner { mode = "Duels" } four times and t127Owner { mode = "Hub" } once (the player in the hub,
	out of every match; near = 3..17 studs, default 15), then check C127.
	C128 (Q1, a queued match launches with its bots): t128Queue { case = "default" }, then
	t128Queue { case = "race" }, then check C128. Each is a real queue join of the player into Bed Wars
	(about 15 s, from the hub); hubBots = n on a run keeps n hub bots for it, a reading C128 does not judge.
	C129 (Q1-3, a Bed Wars bot pressed against its own bed walks free): t129Rule, then t129Stuck
	{ rule = "velocity", fixture = "wall" } (the control, FIRST: the old rule can only jump, so the 9-stud wall should
	hold it), then t129Stuck {} (live, "pressed"), t129Stuck { fixture = "spawn" } and t129Stuck { fixture = "wall" },
	then optionally t129Stuck { rule = "velocity" } (recorded data, not judged), then check C129. Each walk starts and
	closes its own harness Bed Wars (about 10-20 s; wall about 31 s).
	stop with no matchId closes the last harness match, or, when that is closed or there is none and the server holds
	exactly one player, that player's own match (walkthrough step 14 closes C16's queue Duels this way).
	rush (BOT-RUSH-PACE, the Bed Wars hold): rush { seconds = n } makes every match but
	a harness one hold n seconds on this server (0 = no hold, today's timing), rush
	{ reset = true } restores the Config rows (reset does too), and rush {} only reads.
	It answers per open Bed Wars match: source, age, hold, the real players'
	AccountLevel, the beds broken (match age at each break) and each bot's phase,
	whether it stands (BotNav.Stop) and blocks placed (its Place|ok counter). Every
	participant also carries its Iron and its flat studs to its team spawn and iron
	pad (players: the pad's position too). Harness matches never hold.
]]

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Theme = require(Shared:WaitForChild("Theme"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local MatchService = require(Services:WaitForChild("MatchService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local BotService = require(Services:WaitForChild("BotService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local Commands = require(Server:WaitForChild("Bots"):WaitForChild("Commands"))
local BotNav = require(Server:WaitForChild("Bots"):WaitForChild("BotNav"))
local BedWarsBrain =
	require(Server:WaitForChild("Bots"):WaitForChild("Brains"):WaitForChild("BedWars"))
local MapRows = require(Server:WaitForChild("MapRows"))

type Bot = Participant.Bot
type Entry = { [string]: any }
type HarnessMatch = {
	Match: any,
	Player: Player?,
	Snapshot: { Wins: number, Kills: number },
	Hints: { [string]: any },
	BedKeys: { [string]: boolean },
	Headline: string?,
}

local HARNESS = Config.Bots.Harness
local VERSION = 1
-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.2): the player and 7 bots, so a start reaches Sky Wars'
-- and Bed Wars' MaxPlayers 8 (C124's REQUIRED_B SkyWars:8; decision 11's 8-player Sky Wars). Was 6.
local MAX_BOTS_PER_START = 7
local POLL_INTERVAL = 0.1
local DEALT_TOLERANCE = 0.01
local MELEE_DEALT = 18 -- IronSword 30 x (1 - Duels armor 0.4)
local CHECK_IDS = {
	"C01",
	"C02",
	"C03",
	"C04",
	"C05",
	"C06",
	"C07",
	"C08",
	"C09",
	"C10",
	"C11",
	"C12",
	"C13",
	"C14",
	"C15",
	"C16",
	"C17",
	"C18",
	"C19",
	"C126",
	"C127",
	"C128",
	"C129",
}

local BotHarness = {}

local modesById: { [string]: any } = {}
local harnessMatches: { [number]: HarnessMatch } = {}
local harnessArenas: { Instance } = {}
local lastMatchId: number? = nil
local initialized = false

local logs: { [string]: { Entry } } = {}
local counters: { [number]: { [any]: { [string]: number } } } = {}
local lobbySeen: { [string]: { [number]: boolean } } = {}
local startedMatches: { any } = {}

local function assertStudio()
	assert(RunService:IsStudio(), "BotHarness runs in Studio only")
end

-- ─── Logging ───────────────────────────────────────────────────────────────

local function push(kind: string, entry: Entry)
	local list = logs[kind]
	if not list then
		list = {}
		logs[kind] = list
	end
	entry.t = os.clock()
	table.insert(list, entry)
	while #list > HARNESS.LogLimit do
		table.remove(list, 1)
	end
end

local function matchIdOf(p: any): number?
	local match = MatchService.GetMatch(p)
	return if match then match.Id else nil
end

local function count(matchId: number?, actor: any, key: string)
	if not matchId then
		return
	end
	local perMatch = counters[matchId]
	if not perMatch then
		perMatch = {}
		counters[matchId] = perMatch
	end
	local perActor = perMatch[actor]
	if not perActor then
		perActor = {}
		perMatch[actor] = perActor
	end
	perActor[key] = (perActor[key] or 0) + 1
end

local function clearLogs()
	logs = {}
	counters = {}
	lobbySeen = {}
	startedMatches = {}
end

local function subscribe()
	MatchEvents.Connect("Damage", function(e)
		push("damage", {
			matchId = matchIdOf(e.victim),
			victim = e.victim,
			attacker = e.attacker,
			dealt = e.dealt,
			source = e.source,
			itemId = e.itemId,
			crit = e.crit, -- Config.Gameplay.Crit: true on a crit, else no key
		})
	end)
	MatchEvents.Connect("Death", function(e)
		push(
			"deaths",
			{ matchId = e.match.Id, victim = e.victim, killer = e.killer, cause = e.cause }
		)
	end)
	MatchEvents.Connect("Action", function(e)
		local matchId = matchIdOf(e.actor)
		push("actions", {
			matchId = matchId,
			actor = e.actor,
			action = e.action,
			target = e.target,
			key = e.key,
			block = e.block,
			entryId = e.entryId,
			result = e.result,
		})
		count(
			matchId,
			e.actor,
			string.format("%s|%s|%s", e.action, e.result, e.block or e.entryId or "")
		)
		count(matchId, e.actor, e.action .. "|" .. e.result)
	end)
	MatchEvents.Connect("ChestOpened", function(e)
		push("chests", { matchId = e.match.Id, actor = e.actor, index = e.index })
	end)
	MatchEvents.Connect("GoldCollected", function(e)
		push("gold", { matchId = e.match.Id, actor = e.actor, total = e.total })
	end)
	MatchEvents.Connect("BedDestroyed", function(e)
		push("beds", { matchId = e.match.Id, team = e.team, breaker = e.breaker })
	end)
	MatchEvents.Connect("MatchStarted", function(e)
		table.insert(startedMatches, e.match)
	end)
	MatchEvents.Connect("MatchEnded", function(e)
		local record = harnessMatches[e.match.Id]
		if record then
			record.Headline = e.headline
		end
		push("ended", { matchId = e.match.Id, headline = e.headline })
	end)
	MatchEvents.Connect("LobbySnapshot", function(e)
		for modeId, n in e.bots do
			local seen = lobbySeen[modeId]
			if not seen then
				seen = {}
				lobbySeen[modeId] = seen
			end
			seen[n] = true
		end
	end)
end

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function vec(v: any): Vector3?
	if
		type(v) == "table"
		and type(v.x) == "number"
		and type(v.y) == "number"
		and type(v.z) == "number"
	then
		return Vector3.new(v.x, v.y, v.z)
	end
	return nil
end

local function round(n: number): number
	return math.round(n * 100) / 100
end

local function encodeVec(v: Vector3): { x: number, y: number, z: number }
	return { x = round(v.X), y = round(v.Y), z = round(v.Z) }
end

local function currentRecord(matchId: any): HarnessMatch?
	local id = if type(matchId) == "number" then matchId else lastMatchId
	return if id then harnessMatches[id] else nil
end

local function refOf(p: any, match: any): string?
	if p == nil then
		return nil
	end
	if match then
		local bots = 0
		local firstPlayer = true
		for _, q in match.Players do
			if Participant.IsBot(q) then
				bots += 1
				if q == p then
					return "@" .. bots
				end
			elseif q == p then
				return if firstPlayer then "@player" else Participant.Name(p)
			else
				firstPlayer = false
			end
		end
	end
	return Participant.Name(p)
end

local function resolve(ref: any, match: any): any
	if type(ref) ~= "string" then
		return nil
	end
	return Participant.FindByRef(ref, match)
end

local function leaderstat(player: Player?, name: string): number
	local stats = player and player:FindFirstChild("leaderstats")
	local value = stats and stats:FindFirstChild(name)
	return if value and value:IsA("IntValue") then value.Value else -1
end

local function filter(kind: string, matchId: number?, pred: (Entry) -> boolean): { Entry }
	local out: { Entry } = {}
	for _, e in logs[kind] or {} do
		if (matchId == nil or e.matchId == matchId) and pred(e) then
			table.insert(out, e)
		end
	end
	return out
end

local function counter(matchId: number, actor: any, key: string): number
	local perMatch = counters[matchId]
	local perActor = perMatch and perMatch[actor]
	return if perActor then perActor[key] or 0 else 0
end

local function sameList(a: { any }, b: { any }): boolean
	if #a ~= #b then
		return false
	end
	for _, v in b do
		if not table.find(a, v) then
			return false
		end
	end
	return true
end

local function waitFor(seconds: number, pred: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if pred() then
			return true
		end
		task.wait(POLL_INTERVAL)
	end
	return pred()
end

-- ─── Hints ─────────────────────────────────────────────────────────────────

local STAND_HEIGHT = Config.BLOCK / 2 + 2.6

local function standWorld(match: any, x: number, z: number): Vector3
	return match:WorldAt(x, 0, z) + Vector3.new(0, STAND_HEIGHT, 0)
end

local function localCellOf(match: any, world: Vector3): Vector3
	return Grid.ToCell(world) - match.Arena.OriginCell
end

local function bedCells(match: any, teamName: string): { any }
	local list = {}
	VoxelService.ForEachInArena(match.Arena.Id, function(record)
		if record.Type == "Bed" and record.Team == teamName then
			table.insert(list, record)
		end
	end)
	return list
end

local function buildHints(record: HarnessMatch)
	local match, player = record.Match, record.Player
	local hints = record.Hints
	local team = player and match:GetTeam(player)
	if match.Mode.Id == "SkyWars" and team then
		-- Island centre p; the edge cell sits 2 cells out on the side away from
		-- the island's chest and tree, so the push path is clear void.
		local p = localCellOf(match, team.Data.Spawn.Position - Vector3.new(0, STAND_HEIGHT, 0))
		local flat = Vector3.new(p.X, 0, p.Z)
		local out = if flat.Magnitude > 0 then flat.Unit else Vector3.xAxis
		-- Release 4 Wave B (scratchpad r4wb/contract.md section 9.2): IslandRadius - 1 cells out (A 2, B 4).
		local rows = MapRows.ForMatch(match)
		local edge = if rows then rows.IslandRadius - 1 else 2
		local ex, ez = p.X + math.round(out.Z * edge), p.Z - math.round(out.X * edge)
		hints.playerEdge = encodeVec(standWorld(match, ex, ez))
		hints.botBehind = encodeVec(standWorld(match, p.X, p.Z))
	elseif match.Mode.Id == "BedWars" and team then
		local c = team.Data.SpawnCell
		local cells = {}
		local nearest, nearestDistance = nil, math.huge
		for _, bed in bedCells(match, team.Name) do
			local l = bed.Cell - match.Arena.OriginCell
			table.insert(cells, encodeVec(l))
			record.BedKeys[bed.Key] = true
			local d = (Vector3.new(l.X, 0, l.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude
			if d < nearestDistance then
				nearest, nearestDistance = l, d
			end
		end
		hints.playerBedCells = cells
		if nearest then
			local toward = Vector3.new(nearest.X - c.X, 0, nearest.Z - c.Z)
			local step = if math.abs(toward.X) >= math.abs(toward.Z)
				then Vector3.new(math.sign(toward.X), 0, 0)
				else Vector3.new(0, 0, math.sign(toward.Z))
			hints.besideShell = encodeVec(standWorld(match, c.X + step.X, c.Z + step.Z))
		end
	elseif match.Mode.Id == "MurderMystery" then
		local roles = {}
		for _, p in match.Players do
			local ps = match:GetState(p)
			roles[refOf(p, match) or "?"] = if ps then ps.Data.Role else nil
		end
		hints.roles = roles
	end
end

local function participantRows(match: any): { Entry }
	local rows: { Entry } = {}
	for _, p in match.Players do
		local ps = match:GetState(p)
		local root = Participant.Root(p)
		local humanoid = Participant.Humanoid(p)
		local inventory = {}
		if Participant.IsPresent(p) then
			for _, slot in InventoryService.Snapshot(p) do
				if slot then
					table.insert(inventory, slot.Id .. " x" .. slot.Count)
				end
			end
		end
		table.insert(rows, {
			ref = refOf(p, match),
			name = Participant.Name(p),
			display = Participant.DisplayName(p),
			isBot = Participant.IsBot(p),
			team = match:GetTeamName(p),
			role = if ps then ps.Data.Role else nil,
			alive = match:IsAlive(p),
			eliminated = if ps then ps.Eliminated else nil,
			kills = if ps then ps.Kills else 0,
			finalKills = if ps then ps.FinalKills else 0,
			deaths = if ps then ps.Deaths else 0,
			bedsBroken = if ps then ps.Data.BedsBroken or 0 else 0,
			gold = if ps then ps.Data.Gold else nil,
			health = if humanoid then round(humanoid.Health) else 0,
			attrs = {
				Iron = Participant.GetAttribute(p, "Iron"),
				Gold = Participant.GetAttribute(p, "Gold"),
				Armor = Participant.GetAttribute(p, "Armor"),
			},
			inventory = inventory,
			commandStatus = if Participant.IsBot(p) then (p :: Bot).CommandStatus else nil,
			pos = if root then encodeVec(root.Position) else nil,
		})
	end
	return rows
end

-- ─── Commands ──────────────────────────────────────────────────────────────

local handlers: { [string]: (args: { [string]: any }) -> { [string]: any } } = {}

handlers.ping = function()
	return {
		ok = true,
		templateReady = BotService.TemplateReady,
		activeBots = #Participant.ActiveBots(),
		players = #Players:GetPlayers(),
		version = VERSION,
	}
end

handlers.start = function(args)
	local mode = modesById[args.mode]
	if not mode then
		return { ok = false, error = "unknown mode" }
	end
	local botCount = math.clamp(math.floor(tonumber(args.bots) or 0), 0, MAX_BOTS_PER_START)
	if botCount > 0 and not BotService.TemplateReady then
		return { ok = false, error = "template not ready" }
	end
	local player: Player? = nil
	if args.player ~= false then
		player = Players:GetPlayers()[1]
		if not player then
			return { ok = false, error = "no player" }
		end
		local p = player :: Player
		QueueService.Leave(p)
		if MatchService.GetMatch(p) then
			MatchService.LeaveMatch(p)
		end
		waitFor(HARNESS.LobbyWaitSeconds, function()
			return MatchService.GetMatch(p) == nil and Participant.Humanoid(p) ~= nil
		end)
	end

	local o = BotService.GetOverrides()
	if args.seed ~= nil then
		o.seed = tonumber(args.seed)
	end
	if args.aimSpread ~= nil then
		o.aimSpread = tonumber(args.aimSpread)
	end
	BotService.SetOverrides(o)

	local bots = BotService.Acquire(botCount, mode.Id)
	if #bots < botCount then
		for _, bot in bots do
			BotService.Release(bot)
		end
		return { ok = false, error = "bot cap reached" }
	end
	local list: { any } = {}
	if player then
		table.insert(list, player)
	end
	for _, bot in bots do
		table.insert(list, bot)
		if args.brains == "idle" then
			BotService.SetCommand(bot, { Kind = "Idle" })
		elseif args.brains == "fight" and player then
			BotService.SetCommand(bot, { Kind = "Attack", Target = player })
		end
	end
	if #list == 0 then
		return { ok = false, error = "no participants" }
	end

	local data: { [string]: any }? = if args.meta == true then { Meta = true } else nil
	if type(args.roles) == "table" then
		local forced: { [any]: string } = {}
		for role, ref in args.roles do
			local who: any = nil
			if ref == "@player" then
				who = player
			else
				local n = tonumber(string.match(tostring(ref), "^@(%d+)$"))
				who = if n then bots[n] else nil
			end
			if who then
				forced[who] = role
			end
		end
		local merged: { [string]: any } = data or {}
		merged.ForcedRoles = forced
		data = merged
	end
	-- Release 4 Wave B: the Studio seams MapRows.Pin and Modes.SkyWars read (MatchService.Start merges Data in Studio).
	if
		args.map == "A"
		or args.map == "B"
		or type(args.merge) == "boolean"
		or type(args.angle) == "number"
	then
		local merged: { [string]: any } = data or {}
		if args.map == "A" or args.map == "B" then
			merged.MapFit = args.map
		end
		if type(args.merge) == "boolean" then
			merged.MapMerge = args.merge
		end
		if type(args.angle) == "number" then
			merged.RingAngle = args.angle
		end
		data = merged
	end

	task.spawn(MatchService.Start, mode, list, { Source = "harness", Data = data })
	local probe = list[1]
	local started = waitFor(HARNESS.StartWaitSeconds, function()
		local m = MatchService.GetMatch(probe)
		return m ~= nil and m.State == "Playing"
	end)
	local match = MatchService.GetMatch(probe)
	if not started or not match then
		return { ok = false, error = "match did not start" }
	end
	local record: HarnessMatch = {
		Match = match,
		Player = player,
		Snapshot = { Wins = leaderstat(player, "Wins"), Kills = leaderstat(player, "Kills") },
		Hints = {},
		BedKeys = {},
		Headline = nil,
	}
	harnessMatches[match.Id] = record
	table.insert(harnessArenas, match.Arena.Folder)
	lastMatchId = match.Id
	buildHints(record)
	local participants = {}
	for _, row in participantRows(match) do
		table.insert(participants, {
			ref = row.ref,
			name = row.name,
			display = row.display,
			isBot = row.isBot,
			team = row.team,
			role = row.role,
		})
	end
	return { ok = true, matchId = match.Id, participants = participants, hints = record.Hints }
end

handlers.script = function(args)
	local record = currentRecord(args.matchId)
	local match = record and record.Match
	local bot = resolve(args.bot, match)
	if not Participant.IsBot(bot) then
		return { ok = false, error = "bot ref" }
	end
	local kind = args.cmd
	if type(kind) ~= "string" or not Commands.IsKnown(kind) then
		return { ok = false, error = "unknown command" }
	end
	local teamName: string? = nil
	if args.team ~= nil and match then
		local member = resolve(args.team, match)
		teamName = if member then match:GetTeamName(member) else nil
		if not teamName then
			return { ok = false, error = "team ref" }
		end
	end
	local target = if args.target ~= nil then resolve(args.target, match) else nil
	if args.target ~= nil and not target then
		return { ok = false, error = "target ref" }
	end
	BotService.SetCommand(bot, {
		Kind = kind,
		Target = target,
		Cell = vec(args.cell),
		Normal = vec(args.normal),
		Distance = tonumber(args.distance),
		Direct = args.direct == true,
		Entry = if type(args.entry) == "string" then args.entry else nil,
		Team = teamName,
		Index = tonumber(args.index),
	})
	return { ok = true, status = (bot :: Bot).CommandStatus }
end

handlers.place = function(args)
	local record = currentRecord(args.matchId)
	local bot = resolve(args.ref, record and record.Match)
	if not Participant.IsBot(bot) then
		return { ok = false, error = "only bots are placed; move players with character_navigation" }
	end
	local pos = vec(args.pos)
	if not pos and record and type(args.hint) == "string" then
		pos = vec(record.Hints[args.hint])
	end
	local character = Participant.Character(bot)
	local root = Participant.Root(bot)
	if not pos or not character or not root then
		return { ok = false, error = "position or character" }
	end
	character:PivotTo(CFrame.new(pos))
	root.AssemblyLinearVelocity = Vector3.zero
	return { ok = true, pos = encodeVec(pos) }
end

handlers.shell = function(args)
	local record = currentRecord(args.matchId)
	local match = record and record.Match
	local member = match and resolve(args.team, match)
	local teamName = member and match:GetTeamName(member)
	local team = teamName and match.Teams[teamName]
	if not match or not team then
		return { ok = false, error = "team ref" }
	end
	local block = if type(args.block) == "string" then args.block else "Wool"
	local beds = bedCells(match, team.Name)
	if #beds == 0 then
		return { ok = false, error = "no bed" }
	end
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, bed in beds do
		local l = bed.Cell - match.Arena.OriginCell
		lo, hi = lo:Min(l), hi:Max(l)
	end
	local placed = 0
	for _, y in { lo.Y, lo.Y + 1 } do
		for x = lo.X - 1, hi.X + 1 do
			for z = lo.Z - 1, hi.Z + 1 do
				if not match:GetBlock(x, y, z) then
					match:SetBlock(
						x,
						y,
						z,
						block,
						{ Placed = true, Team = team.Name, Color = team.Color }
					)
					placed += 1
				end
			end
		end
	end
	return { ok = true, cells = placed }
end

handlers.kill = function(args)
	local record = currentRecord(args.matchId)
	local p = resolve(args.ref, record and record.Match)
	local humanoid = p and Participant.Humanoid(p)
	if not humanoid then
		return { ok = false, error = "ref" }
	end
	humanoid.Health = 0
	return { ok = true }
end

local function describe(e: Entry, match: any): Entry
	local out: Entry = {}
	for k, v in e do
		if Participant.Is(v) then
			out[k] = refOf(v, match)
		elseif typeof(v) == "number" then
			out[k] = round(v)
		elseif type(v) == "string" or type(v) == "boolean" then
			out[k] = v
		end
	end
	return out
end

local function lastEntries(kind: string, matchId: number, match: any): { Entry }
	local list = filter(kind, matchId, function()
		return true
	end)
	local out: { Entry } = {}
	for i = math.max(1, #list - HARNESS.ReportEntries + 1), #list do
		table.insert(out, describe(list[i], match))
	end
	return out
end

handlers.report = function(args)
	local record = currentRecord(args.matchId)
	if not record then
		return { ok = false, error = "no harness match" }
	end
	local match = record.Match
	local winners, winCounted = {}, {}
	for _, p in match.Winners do
		table.insert(winners, refOf(p, match))
	end
	for p, counted in match.WinCounted do
		winCounted[refOf(p, match) or "?"] = counted
	end
	local teams = {}
	for _, team in match.TeamOrder do
		table.insert(teams, { name = team.Name, bedAlive = team.Data.BedAlive })
	end
	return {
		ok = true,
		match = {
			id = match.Id,
			mode = match.Mode.Id,
			state = match.State,
			source = match.Source,
			winners = winners,
			headline = record.Headline,
			winCounted = winCounted,
			bots = match.BotCount,
		},
		participants = participantRows(match),
		teams = teams,
		damage = lastEntries("damage", match.Id, match),
		deaths = lastEntries("deaths", match.Id, match),
		actions = lastEntries("actions", match.Id, match),
		chests = lastEntries("chests", match.Id, match),
		gold = lastEntries("gold", match.Id, match),
		beds = lastEntries("beds", match.Id, match),
	}
end

handlers.setFill = function(args)
	if args.reset == true then
		BotService.SetOverrides(nil)
		return { ok = true }
	end
	local o = BotService.GetOverrides()
	if type(args.enabled) == "boolean" then
		o.fillEnabled = args.enabled
	end
	if type(args.fillAfter) == "number" then
		o.fillAfter = args.fillAfter
	end
	if type(args.realMinimums) == "boolean" then
		o.realMinimums = args.realMinimums
	end
	BotService.SetOverrides(o)
	return { ok = true }
end

-- BOT-RUSH-PACE: the Bed Wars hold (Brains.BedWars.RushAfter); the header says what
-- rush takes and returns.
local rushSeconds: number? = nil -- the override this harness set, echoed back

-- Flat studs from `p` to its team spawn and to its team's iron pad (the Iron generator nearest
-- that spawn), and the pad's position. Read here, not from the brain, so it checks the brain.
local function homeReadings(match: any, p: any): (number?, number?, Vector3?)
	local team = match:GetTeam(p)
	if not team then
		return nil, nil, nil
	end
	local spawn = team.Data.Spawn.Position
	local pad: Vector3? = nil
	local best = math.huge
	for _, gen in match.Data.Generators or {} do
		local d = (gen.Pos - spawn).Magnitude
		if gen.Resource == "Iron" and d < best then
			pad, best = gen.Pos, d
		end
	end
	local root = Participant.Root(p)
	if not root then
		return nil, nil, pad
	end
	local toPad = if pad then round(BotNav.FlatDistance(root.Position, pad)) else nil
	return round(BotNav.FlatDistance(root.Position, spawn)), toPad, pad
end

handlers.rush = function(args)
	if args.reset == true then
		BedWarsBrain._SetRushAfter(nil)
		rushSeconds = nil
	elseif args.seconds ~= nil then
		local seconds = tonumber(args.seconds)
		if seconds == nil or seconds ~= seconds or seconds < 0 or seconds == math.huge then
			return { ok = false, error = "seconds is a finite number, 0 or more" }
		end
		BedWarsBrain._SetRushAfter(seconds)
		rushSeconds = seconds
	end
	local rows = {}
	for _, match in MatchService.ListMatches() do
		if match.Mode.Id == "BedWars" and match.State ~= "Closed" then
			local players, bots = {}, {}
			for _, p in match.Players do
				local toSpawn, toPad, pad = homeReadings(match, p)
				if Participant.IsBot(p) then
					local bot = p :: Bot
					local command = bot.Command
					table.insert(bots, {
						name = bot.Name,
						display = bot.DisplayName,
						team = match:GetTeamName(p),
						alive = match:IsAlive(p),
						phase = bot.Brain.Phase,
						stopped = bot.Brain.Stopped == true, -- BotNav.Stop: standing, not walking
						command = if command then command.Kind else nil,
						places = counter(match.Id, p, "Place|ok"),
						iron = Participant.GetAttribute(p, "Iron"),
						toSpawn = toSpawn,
						toPad = toPad,
					})
				elseif Participant.IsPlayer(p) then
					local ps = match:GetState(p)
					table.insert(players, {
						name = Participant.Name(p),
						team = match:GetTeamName(p),
						level = Participant.GetAttribute(p, "AccountLevel"),
						inMatch = ps ~= nil and ps.InMatch,
						iron = Participant.GetAttribute(p, "Iron"),
						toSpawn = toSpawn,
						toPad = toPad,
						pad = if pad then encodeVec(pad) else nil,
					})
				end
			end
			local beds = {}
			local broken = filter("beds", match.Id, function(_: Entry): boolean
				return true
			end)
			for _, e in broken do
				table.insert(beds, {
					team = e.team,
					breaker = Participant.Name(e.breaker),
					at = round(e.t - match.StartedAt),
				})
			end
			table.insert(rows, {
				id = match.Id,
				source = match.Source,
				state = match.State,
				age = round(os.clock() - match.StartedAt),
				holdSeconds = BedWarsBrain.RushAfter(match),
				players = players,
				bots = bots,
				beds = beds,
			})
		end
	end
	return { ok = true, override = rushSeconds, matches = rows }
end

-- C17: the live fill rule on fixed cases. FillAfterSeconds is 8: waited 5 still gives 0, waited 16 still fills.
local FILL_CASES = {
	{ mode = "Duels", real = 0, waited = 99, current = 0, expect = 0 },
	{ mode = "Duels", real = 1, waited = 5, current = 0, expect = 0 },
	{ mode = "Duels", real = 1, waited = 16, current = 0, expect = 1 },
	{ mode = "BedWars", real = 1, waited = 16, current = 0, expect = 3 },
	{ mode = "BedWars", real = 2, waited = 16, current = 0, expect = 2 },
	{ mode = "Duels", real = 2, waited = 16, current = 1, expect = 0 },
	{ mode = "SkyWars", real = 7, waited = 16, current = 3, expect = 1 },
	{ mode = "BedWars", real = 1, waited = 16, current = 0, active = 15, expect = 1 },
	{ mode = "MurderMystery", real = 1, waited = 16, current = 0, expect = 4 },
}

--[[
	C17 too: the seats a queue gets at launch (BotService.LaunchFill, Q1), whatever it waited. Each row runs
	under { fillEnabled = true, activeCountStub = active or 0 } plus its fillAfter, or { fillEnabled = false }
	when fillOff. SkyWars real 7 current 3 gives 1: FillTo 4 adds nothing over 7 real players, the max keeps the
	3 promised seats, and the MaxPlayers clamp (8 - 7) cuts them to 1. The fillAfter row is live v53's 15 s
	fill, which the 10 s countdown beats: launch still fills.
]]
type LaunchCase = {
	mode: string,
	real: number,
	current: number,
	expect: number,
	active: number?,
	fillAfter: number?,
	fillOff: boolean?,
}
local LAUNCH_CASES: { LaunchCase } = {
	{ mode = "BedWars", real = 2, current = 0, expect = 2 },
	{ mode = "BedWars", real = 1, current = 0, expect = 3 },
	{ mode = "Duels", real = 1, current = 0, expect = 1 },
	{ mode = "Duels", real = 2, current = 0, expect = 0 },
	{ mode = "MurderMystery", real = 1, current = 0, expect = 4 },
	{ mode = "SkyWars", real = 7, current = 3, expect = 1 },
	{ mode = "BedWars", real = 1, current = 0, active = 15, expect = 1 },
	{ mode = "BedWars", real = 0, current = 0, expect = 0 },
	{ mode = "BedWars", real = 2, current = 0, fillAfter = 15, expect = 2 },
	{ mode = "BedWars", real = 1, current = 0, fillOff = true, expect = 0 },
}

local function launchOverrides(c: LaunchCase): BotService.Overrides
	if c.fillOff then
		return { fillEnabled = false }
	end
	return { fillEnabled = true, fillAfter = c.fillAfter, activeCountStub = c.active or 0 }
end

handlers.fillPolicy = function()
	local saved = BotService.GetOverrides()
	local passed, failed = 0, 0
	local cases = {}
	for _, c in FILL_CASES do
		BotService.SetOverrides({ fillEnabled = true, activeCountStub = c.active or 0 })
		local ok, got = pcall(BotService.FillCount, modesById[c.mode], c.real, c.waited, c.current)
		local pass = ok and got == c.expect
		if pass then
			passed += 1
		else
			failed += 1
		end
		table.insert(cases, {
			mode = c.mode,
			real = c.real,
			waited = c.waited,
			current = c.current,
			active = c.active,
			expect = c.expect,
			got = if ok then got else tostring(got),
			pass = pass,
		})
	end
	local launchPassed, launchFailed = 0, 0
	local launch = {}
	for _, c in LAUNCH_CASES do
		BotService.SetOverrides(launchOverrides(c))
		local ok, got = pcall(BotService.LaunchFill, modesById[c.mode], c.real, c.current)
		local pass = ok and got == c.expect
		if pass then
			launchPassed += 1
		else
			launchFailed += 1
		end
		table.insert(launch, {
			mode = c.mode,
			real = c.real,
			current = c.current,
			active = c.active,
			fillAfter = c.fillAfter,
			fillOff = c.fillOff,
			expect = c.expect,
			got = if ok then got else tostring(got),
			pass = pass,
		})
	end
	BotService.SetOverrides(saved)
	return {
		ok = true,
		passed = passed,
		failed = failed,
		cases = cases,
		launchPassed = launchPassed,
		launchFailed = launchFailed,
		launch = launch,
	}
end

handlers.stop = function(args)
	local id = tonumber(args.matchId)
	local match = if id then MatchService.GetMatchById(id) else nil
	if not match then
		local record = currentRecord(nil)
		match = record and record.Match
	end
	if not id and (not match or match.State == "Closed") then
		-- No open harness match (C16's queue Duels, walkthrough step 14): the player's own match,
		-- only with exactly one player in the server (C01), so player order never picks another's.
		local players = Players:GetPlayers()
		local own = if #players == 1 then MatchService.GetMatch(players[1]) else nil
		if not own then
			return { ok = false, error = "no match" }
		end
		match = own
	end
	if not match then
		return { ok = false, error = "no match" }
	end
	MatchService.Close(match)
	return { ok = true, matchId = match.Id }
end

handlers.reset = function()
	for _, record in harnessMatches do
		if record.Match.State ~= "Closed" then
			MatchService.Close(record.Match)
		end
	end
	BotService.SetHubBotsOverride(nil)
	for _, bot in Participant.ActiveBots() do
		BotService.Release(bot)
	end
	BotService.SetOverrides(nil)
	BedWarsBrain._SetRushAfter(nil)
	rushSeconds = nil
	clearLogs()
	return { ok = true, activeBots = #Participant.ActiveBots() }
end

-- ─── Checks ────────────────────────────────────────────────────────────────

type CheckResult = { pass: boolean, evidence: string }

local function stateOf(match: any, p: any): any
	return if p then match:GetState(p) else nil
end

-- C02 and C04's hit (Config.Gameplay.Crit): MELEE_DEALT, or Multiplier times it when the "Damage" event says crit.
local function meleeDealt(e: Entry): number
	return if e.crit == true then MELEE_DEALT * Config.Gameplay.Crit.Multiplier else MELEE_DEALT
end

-- The crits among those hits, for the evidence; nothing at all when there were none.
local function critNote(hits: { Entry }): string
	local crits = 0
	for _, e in hits do
		if e.crit == true then
			crits += 1
		end
	end
	return if crits > 0
		then string.format(
			" (crits=%d at %.1f)",
			crits,
			MELEE_DEALT * Config.Gameplay.Crit.Multiplier
		)
		else ""
end

local CHECKS: { [string]: (HarnessMatch?) -> CheckResult } = {}

CHECKS.C01 = function()
	local callable = script.Parent:FindFirstChild("HarnessCall") ~= nil
	local pass = callable and BotService.TemplateReady and #Players:GetPlayers() == 1
	return {
		pass = pass,
		evidence = string.format(
			"HarnessCall=%s templateReady=%s players=%d activeBots=%d",
			tostring(callable),
			tostring(BotService.TemplateReady),
			#Players:GetPlayers(),
			#Participant.ActiveBots()
		),
	}
end

CHECKS.C02 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local attacks = filter("actions", m.Id, function(e)
		return e.actor == p and e.action == "Attack" and e.target == b and e.result == "ok"
	end)
	local hits = filter("damage", m.Id, function(e)
		return e.attacker == p
			and e.victim == b
			and e.source == "melee"
			and e.itemId == "IronSword"
			and math.abs(e.dealt - meleeDealt(e)) < DEALT_TOLERANCE
	end)
	return {
		pass = p ~= nil and b ~= nil and #attacks >= 1 and #hits >= 1,
		evidence = string.format("ok attacks=%d melee hits dealt 18=%d", #attacks, #hits)
			.. critNote(hits),
	}
end

CHECKS.C03 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local deaths = filter("deaths", m.Id, function(e)
		return e.victim == b and e.killer == p and e.cause == "damage"
	end)
	local wins, kills = leaderstat(r.Player, "Wins"), leaderstat(r.Player, "Kills")
	local pass = #deaths >= 1
		and sameList(m.Winners, { p })
		and m.WinCounted[p] == false
		and wins == r.Snapshot.Wins
		and kills == r.Snapshot.Kills
	return {
		pass = pass,
		evidence = string.format(
			"deaths=%d winners=%d winCounted=%s wins %d->%d kills %d->%d",
			#deaths,
			#m.Winners,
			tostring(m.WinCounted[p]),
			r.Snapshot.Wins,
			wins,
			r.Snapshot.Kills,
			kills
		),
	}
end

CHECKS.C04 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local hits = filter("damage", m.Id, function(e)
		return e.attacker == b
			and e.victim == p
			and math.abs(e.dealt - meleeDealt(e)) < DEALT_TOLERANCE
	end)
	local deaths = filter("deaths", m.Id, function(e)
		return e.victim == p and e.killer == b and e.cause == "damage"
	end)
	local ps = stateOf(m, b)
	local pass = #hits >= 1 and #deaths >= 1 and sameList(m.Winners, { b }) and ps and ps.Kills == 1
	return {
		pass = pass == true,
		evidence = string.format(
			"hits=%d deaths=%d winners=%d botKills=%s",
			#hits,
			#deaths,
			#m.Winners,
			tostring(ps and ps.Kills)
		) .. critNote(hits),
	}
end

CHECKS.C05 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local deaths = filter("deaths", m.Id, function(e)
		return e.victim == p and e.killer == b and e.cause == "void"
	end)
	return { pass = #deaths >= 1, evidence = string.format("player void deaths by @1=%d", #deaths) }
end

CHECKS.C06 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local deaths = filter("deaths", m.Id, function(e)
		local ks = stateOf(m, e.killer)
		return Participant.IsBot(e.victim)
			and Participant.IsBot(e.killer)
			and e.cause == "void"
			and ks ~= nil
			and ks.Kills >= 1
	end)
	local first = deaths[1]
	return {
		pass = first ~= nil,
		evidence = if first
			then string.format(
				"%s void-killed %s",
				refOf(first.killer, m) or "?",
				refOf(first.victim, m) or "?"
			)
			else "no bot-on-bot void death",
	}
end

CHECKS.C07 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local b = resolve("@1", m)
	local opened = filter("chests", m.Id, function(e)
		return e.actor == b
	end)
	local first = opened[1]
	local chest = first and (m.Data.Chests or {})[first.index]
	local items = 0
	if b and Participant.IsPresent(b) then
		for _, slot in InventoryService.Snapshot(b) do
			if slot then
				items += 1
			end
		end
	end
	local armor = b and Participant.GetAttribute(b, "Armor")
	local gotLoot = items > 0 or (typeof(armor) == "number" and armor > 0)
	local promptOff = chest ~= nil and chest.Prompt.Enabled == false
	return {
		pass = first ~= nil and gotLoot and promptOff,
		evidence = string.format(
			"chestsOpened=%d slots=%d armor=%s promptEnabled=%s",
			#opened,
			items,
			tostring(armor),
			tostring(chest and chest.Prompt.Enabled)
		),
	}
end

local function playerTeam(r: HarnessMatch): any
	local m = r.Match
	local p = resolve("@player", m)
	local name = p and m:GetTeamName(p)
	return name and m.Teams[name]
end

CHECKS.C08 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local b = resolve("@1", m)
	local team = playerTeam(r)
	local blocked = filter("actions", m.Id, function(e)
		return e.actor == b
			and e.action == "Break"
			and r.BedKeys[e.key] == true
			and e.result == "los"
	end)
	local bedAlive = team and team.Data.BedAlive
	return {
		pass = #blocked >= 1 and bedAlive == true,
		evidence = string.format(
			"bed breaks rejected los=%d bedAlive=%s",
			#blocked,
			tostring(bedAlive)
		),
	}
end

CHECKS.C09 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local b = resolve("@1", m)
	local team = playerTeam(r)
	local woolBreaks = filter("actions", m.Id, function(e)
		return e.actor == b and e.action == "Break" and e.result == "ok" and e.block == "Wool"
	end)
	local beds = filter("beds", m.Id, function(e)
		return team ~= nil and e.team == team.Name and e.breaker == b
	end)
	local ps = stateOf(m, b)
	local broken = if ps then ps.Data.BedsBroken or 0 else 0
	local pass = #woolBreaks >= 1
		and #beds >= 1
		and team
		and team.Data.BedAlive == false
		and broken == 1
	return {
		pass = pass == true,
		evidence = string.format(
			"wool breaks ok=%d bedDestroyed=%d bedAlive=%s bedsBroken=%d",
			#woolBreaks,
			#beds,
			tostring(team and team.Data.BedAlive),
			broken
		),
	}
end

CHECKS.C10 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local b = resolve("@1", m)
	local buys = counter(m.Id, b, "Buy|ok|" .. Config.Bots.BedWars.WoolEntryId)
	local places = counter(m.Id, b, "Place|ok")
	local beds = filter("beds", m.Id, function(e)
		return e.breaker == b
	end)
	return {
		pass = buys >= 2 and places >= 20 and #beds >= 1,
		evidence = string.format("wool buys=%d places=%d bedsDestroyed=%d", buys, places, #beds),
	}
end

CHECKS.C11 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local fell = filter("deaths", m.Id, function(e)
		return e.victim == p and e.cause == "void"
	end)
	local noAttacker = filter("deaths", m.Id, function(e)
		return e.killer == nil
	end)
	return {
		pass = #fell >= 1 and #noAttacker >= 1 and sameList(m.Winners, { b }),
		evidence = string.format(
			"player void deaths=%d deaths without killer=%d winners=%d",
			#fell,
			#noAttacker,
			#m.Winners
		),
	}
end

CHECKS.C12 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b = resolve("@player", m), resolve("@1", m)
	local snowBreaks = counter(m.Id, b, "Break|ok|Snow")
	local fell = filter("deaths", m.Id, function(e)
		return e.victim == p and e.cause == "void"
	end)
	return {
		pass = snowBreaks >= 1 and #fell >= 1 and sameList(m.Winners, { b }),
		evidence = string.format(
			"snow breaks=%d player void deaths=%d winners=%d",
			snowBreaks,
			#fell,
			#m.Winners
		),
	}
end

CHECKS.C13 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local b3 = resolve("@3", m)
	local gold = filter("gold", m.Id, function(e)
		return e.actor == b3
	end)
	return { pass = #gold >= 1, evidence = string.format("@3 gold pickups=%d", #gold) }
end

CHECKS.C14 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b1, b2, b3 =
		resolve("@player", m), resolve("@1", m), resolve("@2", m), resolve("@3", m)
	local shots = filter("actions", m.Id, function(e)
		return e.actor == b2 and e.action == "Shoot" and e.result == "ok"
	end)
	local deaths = filter("deaths", m.Id, function(e)
		return e.victim == b1 and e.killer == b2
	end)
	local pass = #shots >= 1
		and #deaths >= 1
		and r.Headline == "The murderer has been stopped!"
		and table.find(m.Winners, p) ~= nil
		and table.find(m.Winners, b3) ~= nil
		and m.WinCounted[p] == false
	return {
		pass = pass,
		evidence = string.format(
			"@2 ok shots=%d @1 killed by @2=%d headline=%s winCounted[player]=%s",
			#shots,
			#deaths,
			tostring(r.Headline),
			tostring(m.WinCounted[p])
		),
	}
end

CHECKS.C15 = function(r)
	if not r then
		return { pass = false, evidence = "no harness match" }
	end
	local m = r.Match
	local p, b1, b2 = resolve("@player", m), resolve("@1", m), resolve("@2", m)
	local killedPlayer = filter("deaths", m.Id, function(e)
		return e.victim == p and e.killer == b1
	end)
	local killedBot = filter("deaths", m.Id, function(e)
		return e.victim == b2 and e.killer == b1
	end)
	return {
		pass = #killedPlayer >= 1
			and #killedBot >= 1
			and sameList(m.Winners, { b1 })
			and r.Headline == "The murderer killed everyone!",
		evidence = string.format(
			"player killed by @1=%d @2 killed by @1=%d winners=%d headline=%s",
			#killedPlayer,
			#killedBot,
			#m.Winners,
			tostring(r.Headline)
		),
	}
end

CHECKS.C16 = function()
	local player = Players:GetPlayers()[1]
	local found = nil
	for _, match in startedMatches do
		if
			match.Source == "queue"
			and match.Mode.Id == "Duels"
			and match.BotCount == 1
			and table.find(match.Players, player) ~= nil
		then
			found = match
		end
	end
	local seen = lobbySeen.Duels
	local snapshot = seen ~= nil and seen[1] == true
	return {
		pass = found ~= nil and snapshot,
		evidence = string.format(
			"queue Duels match with 1 bot=%s snapshot Bots=1 seen=%s",
			tostring(found and found.Id),
			tostring(snapshot)
		),
	}
end

CHECKS.C17 = function()
	local result = handlers.fillPolicy({})
	local fails: { string } = {}
	for _, row in result.launch do
		if not row.pass then
			table.insert(
				fails,
				string.format(
					"%s real=%d current=%d got=%s",
					row.mode,
					row.real,
					row.current,
					tostring(row.got)
				)
			)
		end
	end
	return {
		pass = result.passed == #FILL_CASES
			and result.failed == 0
			and result.launchPassed == #LAUNCH_CASES
			and result.launchFailed == 0,
		evidence = string.format(
			"fill passed=%d failed=%d launch passed=%d failed=%d launch failed=[%s]",
			result.passed,
			result.failed,
			result.launchPassed,
			result.launchFailed,
			table.concat(fails, "; ")
		),
	}
end

CHECKS.C18 = function()
	local botPlayers = 0
	for _, player in Players:GetPlayers() do
		if string.sub(player.Name, 1, 4) == "Bot_" then
			botPlayers += 1
		end
	end
	local _, store = BotService.Folders()
	local statsOnBots = 0
	for _, identity in if store then store:GetChildren() else {} do
		if identity:FindFirstChild("leaderstats") then
			statsOnBots += 1
		end
	end
	local botErrors = 0
	for _, line in LogService:GetLogHistory() do
		if string.find(line.message, "[Bots]", 1, true) then
			botErrors += 1
		end
	end
	local skipped = Participant.SkippedBotFires()
	return {
		pass = #Players:GetPlayers() == 1
			and botPlayers == 0
			and statsOnBots == 0
			and skipped > 0
			and botErrors == 0,
		evidence = string.format(
			"players=%d botPlayers=%d leaderstatsOnBots=%d skippedBotFires=%d [Bots] log lines=%d",
			#Players:GetPlayers(),
			botPlayers,
			statsOnBots,
			skipped,
			botErrors
		),
	}
end

CHECKS.C19 = function()
	local ws, store = BotService.Folders()
	local storeNames = {}
	for _, child in if store then store:GetChildren() else {} do
		table.insert(storeNames, child.Name)
	end
	local arenasLeft = 0
	for _, folder in harnessArenas do
		if folder.Parent ~= nil then
			arenasLeft += 1
		end
	end
	local wsChildren = if ws then #ws:GetChildren() else -1
	return {
		pass = #Participant.ActiveBots() == 0
			and wsChildren == 0
			and #storeNames == 1
			and storeNames[1] == "RigTemplate"
			and arenasLeft == 0,
		evidence = string.format(
			"activeBots=%d workspaceBots=%d serverStorage=[%s] harnessArenasLeft=%d",
			#Participant.ActiveBots(),
			wsChildren,
			table.concat(storeNames, ","),
			arenasLeft
		),
	}
end

-- ─── C126: a Murder Mystery kill names nobody (T33) ────────────────────────
-- The real kill path, once per mode: the harness player deals a bot a lethal hit through CombatService.Damage,
-- so HandleDeath, the Death event, Mode.OnDeath and Match.AddKill run as in play. A solo Studio session has no
-- second real player to kill, so Config.Bots.KillsOnBotsCount is opened for that one death (as TrainingHarness
-- t64End does) and restored on every path. Bed Wars is the control and runs first: its kill must show (Kills +1
-- at once, a kill line naming the killer, Kill_Flex with the voxel pack on), or the probe proves nothing. Then
-- Murder Mystery: at the kill no value another client sees may change (leaderstats, the player's and the
-- character's attributes) and no Notice may name him; after End the held Kill lands, so it is held, not lost.
-- Each run adds one lifetime Kill to the Studio profile.

local T126_CONTROL_MODE = "BedWars"
local T126_SECRET_MODE = "MurderMystery"
local T126_KILL_DAMAGE = 1000
local T126_VICTIM_WAIT = 5 -- seconds for the victim bot's character
local T126_DEATH_WAIT = 5 -- seconds for HandleDeath to record the death
-- Seconds the victim stands before the hit: a Humanoid brought to 0 health before its first simulated steps never
-- fires Died (a Bed Wars bot hit at once after its start stayed at 0 health, Running, with no Death).
local T126_SPAWN_SETTLE = 1
local T126_SETTLE = 0.5 -- seconds for the kill's writes (leaderstats, cues) to land
local T126_FLEX = "Kill_Flex"
local t126Runs: { [string]: { [string]: any } } = {}
local t126Seq = 0

-- Everything of the killer's that replicates to every client: leaderstats and the attributes of the
-- Player and its character.
local function t126Visible(player: Player): { [string]: any }
	local out: { [string]: any } = {}
	local stats = player:FindFirstChild("leaderstats")
	for _, value in if stats then stats:GetChildren() else {} do
		if value:IsA("ValueBase") then
			out["leaderstats." .. value.Name] = (value :: any).Value
		end
	end
	for name, value in player:GetAttributes() do
		out["player." .. name] = value
	end
	local character = player.Character
	for name, value in if character then character:GetAttributes() else {} do
		out["character." .. name] = value
	end
	return out
end

local function t126Changed(before: { [string]: any }, after: { [string]: any }): { string }
	local out: { string } = {}
	for key, value in after do
		if before[key] ~= value then
			table.insert(out, key)
		end
	end
	for key in before do
		if after[key] == nil then
			table.insert(out, key)
		end
	end
	table.sort(out)
	return out
end

local function t126IsFlex(cue: any): boolean
	local index = table.find(Config.Anim.Clips, T126_FLEX)
	return index ~= nil and typeof(cue) == "number" and cue % Config.Anim.CueEncodeBase == index
end

handlers.t126Kill = function(args)
	local modeId = args.mode
	if modeId ~= T126_CONTROL_MODE and modeId ~= T126_SECRET_MODE then
		return { ok = false, error = "mode is BedWars or MurderMystery" }
	end
	local secret = modeId == T126_SECRET_MODE
	local started = handlers.start({
		mode = modeId,
		bots = if secret then 2 else 1,
		brains = "idle",
		roles = if secret then { Murderer = "@player", Detective = "@1" } else nil,
	})
	if not started.ok then
		return started
	end
	local record = currentRecord(started.matchId)
	local match = record and record.Match
	local p = record and record.Player
	local victim = resolve(if secret then "@2" else "@1", match)
	if not match or not p or not victim then
		if match then
			MatchService.Close(match)
		end
		return { ok = false, error = "no player or victim" }
	end
	local killer: Player = p
	if
		not waitFor(T126_VICTIM_WAIT, function()
			return Participant.Humanoid(victim) ~= nil
		end)
	then
		MatchService.Close(match)
		return { ok = false, error = "victim has no character" }
	end
	task.wait(T126_SPAWN_SETTLE)
	local notices, named = 0, 0
	local notice = match.Notice
	match.Notice = function(self: any, text: string, kind: string?, by: any?)
		notices += 1
		if
			by == killer
			or string.find(text, killer.Name, 1, true) ~= nil
			or string.find(text, killer.DisplayName, 1, true) ~= nil
		then
			named += 1
		end
		return notice(self, text, kind, by)
	end
	local opened = Config.Bots.KillsOnBotsCount
	Config.Bots.KillsOnBotsCount = true
	local before = t126Visible(killer)
	local died = false
	local okKill, killError = pcall(function()
		CombatService.Damage(victim, T126_KILL_DAMAGE, killer, true, "melee")
		died = waitFor(T126_DEATH_WAIT, function()
			return #filter("deaths", match.Id, function(e)
				return e.victim == victim and e.killer == killer
			end) > 0
		end)
		if died then
			task.wait(T126_SETTLE)
		end
	end)
	Config.Bots.KillsOnBotsCount = opened
	match.Notice = nil -- back to Match.Notice through the metatable
	local during = t126Visible(killer)
	local cue = during["character.AnimCue"]
	if match.State == "Playing" then
		match:End({ killer }, "Harness end")
	end
	local killsEnded = leaderstat(killer, "Kills")
	MatchService.Close(match)
	t126Seq += 1
	local run = {
		seq = t126Seq,
		died = died,
		killError = if okKill then nil else tostring(killError),
		killsBefore = tonumber(before["leaderstats.Kills"]) or -1,
		killsDuring = tonumber(during["leaderstats.Kills"]) or -1,
		killsEnded = killsEnded,
		changed = t126Changed(before, during),
		notices = notices,
		named = named,
		flexed = cue ~= before["character.AnimCue"] and t126IsFlex(cue),
		voxel = Config.Anim.Voxel ~= nil,
	}
	t126Runs[modeId] = run
	return { ok = true, mode = modeId, run = run }
end

CHECKS.C126 = function()
	local control, secret = t126Runs[T126_CONTROL_MODE], t126Runs[T126_SECRET_MODE]
	if not control or not secret then
		return {
			pass = false,
			evidence = "run t126Kill { mode = BedWars } (the control), then { mode = MurderMystery }",
		}
	end
	local fails: { string } = {}
	if control.seq > secret.seq then
		table.insert(fails, "the control ran after Murder Mystery")
	end
	if not control.died then
		table.insert(fails, "control: no kill " .. tostring(control.killError))
	end
	if control.killsDuring ~= control.killsBefore + 1 then
		table.insert(fails, "control: Kills did not rise at the kill")
	end
	if control.named < 1 then
		table.insert(fails, "control: no kill line named the killer")
	end
	if control.voxel and not control.flexed then
		table.insert(fails, "control: no Kill_Flex")
	end
	if control.killsEnded ~= control.killsBefore + 1 then
		table.insert(fails, "control: Kills after End")
	end
	if not secret.died then
		table.insert(fails, "secret: no kill " .. tostring(secret.killError))
	end
	if #secret.changed > 0 then
		table.insert(fails, "secret: changed " .. table.concat(secret.changed, ","))
	end
	if secret.named > 0 then
		table.insert(fails, "secret: a notice named the killer")
	end
	if secret.flexed then
		table.insert(fails, "secret: Kill_Flex")
	end
	if secret.killsEnded ~= secret.killsBefore + 1 then
		table.insert(fails, "secret: the held Kill did not land at End")
	end
	return {
		pass = #fails == 0,
		evidence = string.format(
			"control Kills %d->%d->%d named=%d flex=%s | secret Kills %d->%d->%d changed=[%s] named=%d notices=%d flex=%s | failed=[%s]",
			control.killsBefore,
			control.killsDuring,
			control.killsEnded,
			control.named,
			tostring(control.flexed),
			secret.killsBefore,
			secret.killsDuring,
			secret.killsEnded,
			table.concat(secret.changed, ","),
			secret.named,
			secret.notices,
			tostring(secret.flexed),
			table.concat(fails, "; ")
		),
	}
end

-- ─── C127: no client simulates a freshly spawned bot (S67 final-checks #2) ──
-- A bot's first-frame welds (the held item, its rebuild in InventoryService.Sync's deferred thread, the cosmetics)
-- put its assembly back on automatic ownership, which Bot.LoadCharacter's claim did not survive: the player's
-- client simulated a new bot for a few frames, until the next brain tick. Match.SpawnPlayer claims it again after
-- the last of them. Each run samples every bot rig of one harness start from the first Heartbeat after it
-- appears: T127_FRAMES frames of root:GetNetworkOwner(), which must stay nil (the server). Bed Wars runs with
-- meta, so with Polish on the player's class gear welds in the Spawned listener of the same start; it samples
-- the start and T127_RESPAWNS_PER_RUN respawns. Duels has no respawn and samples its start. The control runs
-- first: a Duels start whose bot root the harness hands to the player at its first sampled frame must read
-- client-owned frames, or the sampler proves nothing. The player's own root is only read, and must be the
-- player's at the end of every run.
-- Hub (S67 close-fix2 #1): a hub bot never reaches Match.SpawnPlayer. BotService's spawnHubBot dresses it
-- (DressBotLook's hat and cape welds) after Bot.LoadCharacter's claim. The run stands the player args.near studs
-- from the waypoint nearest it, then spawns hub bots one at a time through BotService's own path until
-- T127_HUB_SPAWNS of them land on a waypoint within near + T127_HUB_SLACK studs of the player. A try that lands
-- farther is released in its own frame, before any Heartbeat, so it is never simulated or sampled. A kept spawn
-- is sampled like a match spawn, and its row keeps the player's distance from its spawn waypoint at the first
-- sampled frame, which must be within T127_HUB_MAX_NEAR. Then the player goes back where it stood.

local T127_FRAMES = 45 -- Heartbeats sampled per spawn
local T127_BW_BOTS = 2
local T127_RESPAWNS_PER_RUN = 2 -- Bed Wars: each bot is killed once after it settles; the beds stand
local T127_WANT_BW_STARTS = 4 -- bot spawns at Bed Wars starts (two runs)
local T127_WANT_RESPAWNS = 4
local T127_WANT_DUELS_STARTS = 4
local T127_SETTLE = 1 -- seconds a bot stands before its kill: a kill in its creation frame never dies (S67-1)
local T127_SAMPLE_WAIT = 5 -- seconds for every sampled spawn to finish its frames
local T127_RESPAWN_WAIT = Config.Modes.BedWars.RespawnTime + T127_SAMPLE_WAIT
local T127_GEAR: any = (Config.Meta :: any).ClassGear -- nil with Theme.Polish off
local T127_HUB_SPAWNS = 4 -- kept hub bot spawns per Hub run
local T127_WANT_HUB_SPAWNS = 4
local T127_HUB_NEAR = 15 -- studs across the ground from the player to the waypoint it is stood by
local T127_HUB_NEAR_MIN = 3
local T127_HUB_SLACK = 3 -- a try is kept when its waypoint is within near + this of the player's root
local T127_HUB_MAX_NEAR = 20 -- the farthest a Hub row's player may be from its spawn waypoint
local T127_HUB_TRIES = 400 -- spawn tries per kept spawn: 61 waypoints, one or two of them in reach
local T127_HUB_ABOVE = 4 -- the stand point's ground is looked for from this far above the waypoint
local T127_HUB_BELOW = 12 -- down to this far below it
local T127_HUB_LIFT = 3 -- the player's root above that ground
local T127_HUB_WAYPOINT_TAG = "HubWaypoint"

type T127Row = {
	botId: number,
	kind: string,
	frames: number,
	client: number,
	unreadable: number,
	firstClient: number?,
	near: number?, -- Hub: the player's distance from the spawn waypoint at the first sampled frame
}

local t127Runs: { { [string]: any } } = {}
local t127Seq = 0

local function t127GearOn(character: Model?): number
	local n = 0
	if T127_GEAR and character then
		for _, child in character:GetChildren() do
			if string.sub(child.Name, 1, #T127_GEAR.Prefix) == T127_GEAR.Prefix then
				n += 1
			end
		end
	end
	return n
end

local function t127Read(root: BasePart): (boolean, Player?)
	local read, owner = pcall(function(): Player?
		return root:GetNetworkOwner()
	end)
	return read, if read then owner else nil
end

-- The player's distance from a hub rig's spawn waypoint (spawnHubBot sets HubSpawnPos as it spawns the rig).
local function t127Near(player: Player, rig: Instance): number?
	local spawnPos = rig:GetAttribute("HubSpawnPos")
	local playerRoot = Participant.Root(player)
	if typeof(spawnPos) ~= "Vector3" or not playerRoot then
		return nil
	end
	return (playerRoot.Position - spawnPos).Magnitude
end

local function t127Place(player: Player, at: CFrame)
	local character = player.Character
	local playerRoot = Participant.Root(player)
	if character and playerRoot then
		character:PivotTo(at)
		playerRoot.AssemblyLinearVelocity = Vector3.zero
	end
end

-- Stands the player near studs across the ground from the waypoint nearest it, toward that waypoint's nearest
-- neighbour (hub waypoints sit on open walks), on the first collidable ground there, facing the waypoint.
local function t127StandNear(player: Player, near: number): string?
	local character = player.Character
	local playerRoot = Participant.Root(player)
	if not character or not playerRoot then
		return "no player character"
	end
	local function across(from: Vector3, to: Vector3): Vector3
		return Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	end
	local points: { BasePart } = {}
	for _, point in CollectionService:GetTagged(T127_HUB_WAYPOINT_TAG) do
		if point:IsA("BasePart") then
			table.insert(points, point)
		end
	end
	local chosen: BasePart? = nil
	local nearest = math.huge
	for _, point in points do
		local distance = across(playerRoot.Position, point.Position).Magnitude
		if distance < nearest then
			chosen, nearest = point, distance
		end
	end
	if not chosen then
		return "no " .. T127_HUB_WAYPOINT_TAG
	end
	local waypoint = chosen.Position
	local direction = -Vector3.zAxis
	local neighbour = math.huge
	for _, point in points do
		local away = across(waypoint, point.Position)
		if point ~= chosen and away.Magnitude > 0 and away.Magnitude < neighbour then
			direction, neighbour = away.Unit, away.Magnitude
		end
	end
	local stand = waypoint + direction * near
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(
		Vector3.new(stand.X, waypoint.Y + T127_HUB_ABOVE, stand.Z),
		Vector3.new(0, -(T127_HUB_ABOVE + T127_HUB_BELOW), 0),
		params
	)
	local y = (if hit then hit.Position.Y else waypoint.Y) + T127_HUB_LIFT
	t127Place(
		player,
		CFrame.lookAt(Vector3.new(stand.X, y, stand.Z), Vector3.new(waypoint.X, y, waypoint.Z))
	)
	return nil
end

-- Hub bots through BotService's own spawn path, one at a time, until T127_HUB_SPAWNS of them land within
-- near + T127_HUB_SLACK studs of the player; each kept one is sampled, then released.
local function t127HubSpawns(
	player: Player,
	near: number,
	botIds: { [number]: boolean },
	sampled: (string, number) -> boolean
)
	local problem = t127StandNear(player, near)
	if problem then
		error(problem)
	end
	task.wait(T127_SETTLE)
	BotService.SetHubBotsOverride(0)
	local keep = near + T127_HUB_SLACK
	for kept = 1, T127_HUB_SPAWNS do
		local landed = false
		for _ = 1, T127_HUB_TRIES do
			BotService.SetHubBotsOverride(1)
			local bot = BotService.HubBots()[1]
			local character = if bot then Participant.Character(bot) else nil
			local spawnPos = if character then character:GetAttribute("HubSpawnPos") else nil
			local playerRoot = Participant.Root(player)
			if
				bot
				and playerRoot
				and typeof(spawnPos) == "Vector3"
				and (playerRoot.Position - spawnPos).Magnitude <= keep
			then
				botIds[bot.Id] = true
				landed = true
				break
			end
			BotService.SetHubBotsOverride(0) -- landed too far: released in its own frame, never simulated
		end
		if not landed then
			error(
				string.format(
					"no hub spawn within %.1f studs of the player in %d tries",
					keep,
					T127_HUB_TRIES
				)
			)
		end
		waitFor(T127_SAMPLE_WAIT, function()
			return sampled("hub", kept)
		end)
		BotService.SetHubBotsOverride(0)
	end
end

handlers.t127Owner = function(args)
	local modeId = args.mode
	if modeId ~= "BedWars" and modeId ~= "Duels" and modeId ~= "Hub" then
		return { ok = false, error = "mode is BedWars, Duels or Hub" }
	end
	local control = args.control == true
	if control and modeId ~= "Duels" then
		return { ok = false, error = "the control is a Duels start" }
	end
	local hub = modeId == "Hub"
	local near = math.clamp(
		tonumber(args.near) or T127_HUB_NEAR,
		T127_HUB_NEAR_MIN,
		T127_HUB_MAX_NEAR - T127_HUB_SLACK
	)
	local folder = BotService.Folders()
	local player = Players:GetPlayers()[1]
	if not folder or not player then
		return { ok = false, error = "no Workspace.VoxelBots or no player" }
	end
	if hub and MatchService.GetMatch(player) then
		return { ok = false, error = "the Hub run starts in the hub: the player is in a match" }
	end
	local homeRoot = Participant.Root(player)
	local home = if hub and homeRoot then homeRoot.CFrame else nil
	local rows: { T127Row } = {}
	local phase = "start"
	local connections: { RBXScriptConnection } = {}
	local function watch(rig: Instance)
		local botId = rig:GetAttribute("BotId")
		if not rig:IsA("Model") or type(botId) ~= "number" or not rig:IsDescendantOf(workspace) then
			return -- a Hub try released in its own frame is gone before any Heartbeat
		end
		local row: T127Row = {
			botId = botId,
			kind = phase,
			frames = 0,
			client = 0,
			unreadable = 0,
			firstClient = nil,
			near = nil,
		}
		table.insert(rows, row)
		table.insert(
			connections,
			RunService.Heartbeat:Connect(function()
				local root = rig:FindFirstChild("HumanoidRootPart")
				if
					row.frames >= T127_FRAMES
					or not root
					or not root:IsA("BasePart")
					or not root:IsDescendantOf(workspace)
				then
					return
				end
				row.frames += 1
				if row.kind == "hub" and row.frames == 1 then
					row.near = t127Near(player, rig)
				end
				if control and row.frames == 1 then
					pcall(function()
						root:SetNetworkOwner(player) -- the control: what automatic ownership did
					end)
				end
				local read, owner = t127Read(root)
				if not read then
					row.unreadable += 1
				elseif owner ~= nil then
					row.client += 1
					row.firstClient = row.firstClient or row.frames
				end
			end)
		)
	end
	table.insert(connections, folder.ChildAdded:Connect(watch))
	local match: any = nil
	local botIds: { [number]: boolean } = {}
	local killed, gearOnPlayer = 0, 0
	local function sampled(kind: string, want: number): boolean
		local n = 0
		for _, row in rows do
			if row.kind == kind and botIds[row.botId] and row.frames >= T127_FRAMES then
				n += 1
			end
		end
		return n >= want
	end
	local okRun, runError = pcall(function()
		if hub then
			phase = "hub"
			t127HubSpawns(player, near, botIds, sampled)
			return
		end
		local started = handlers.start({
			mode = modeId,
			bots = if modeId == "BedWars" then T127_BW_BOTS else 1,
			brains = "idle",
			meta = modeId == "BedWars",
		})
		if not started.ok then
			error("start: " .. tostring(started.error))
		end
		local record = currentRecord(started.matchId)
		match = record and record.Match
		if not match then
			error("no harness match")
		end
		local startBots = 0
		for _, q in match.Players do
			if Participant.IsBot(q) then
				botIds[(q :: Bot).Id] = true
				startBots += 1
			end
		end
		waitFor(T127_SAMPLE_WAIT, function()
			return sampled("start", startBots)
		end)
		gearOnPlayer = t127GearOn(player.Character)
		if modeId == "BedWars" then
			task.wait(T127_SETTLE)
			phase = "respawn"
			for _, q in match.Players do
				local humanoid = if Participant.IsBot(q) and killed < T127_RESPAWNS_PER_RUN
					then Participant.Humanoid(q)
					else nil
				if humanoid then
					humanoid.Health = 0
					killed += 1
				end
			end
			waitFor(T127_RESPAWN_WAIT, function()
				return sampled("respawn", killed)
			end)
		end
	end)
	for _, connection in connections do
		connection:Disconnect()
	end
	if hub then
		BotService.SetHubBotsOverride(nil) -- Config again: no hub bots in Studio
		if home then
			t127Place(player, home)
		end
	end
	local playerRoot = Participant.Root(player)
	local ownedAtEnd = false
	if playerRoot then
		local read, owner = t127Read(playerRoot)
		ownedAtEnd = read and owner == player
	end
	if match and match.State ~= "Closed" then
		MatchService.Close(match)
	end
	local kept: { T127Row } = {}
	for _, row in rows do
		if botIds[row.botId] then
			table.insert(kept, row)
		end
	end
	t127Seq += 1
	local run = {
		seq = t127Seq,
		mode = modeId,
		control = control,
		error = if okRun then nil else tostring(runError),
		rows = kept,
		killed = killed,
		ownedAtEnd = ownedAtEnd,
		polish = Theme.Polish.Enabled,
		spawnedListeners = MatchEvents.Count("Spawned"),
		gearOnPlayer = gearOnPlayer,
		near = if hub then near else nil,
	}
	table.insert(t127Runs, run)
	return { ok = okRun, run = run }
end

CHECKS.C127 = function()
	local first = t127Runs[1]
	if not first then
		return {
			pass = false,
			evidence = "run t127Owner { mode = Duels, control = true } (the control), then "
				.. "{ mode = BedWars } twice, { mode = Duels } four times and { mode = Hub } once",
		}
	end
	local fails: { string } = {}
	if not first.control then
		table.insert(fails, "the control did not run first")
	end
	local controlFrames, controlClient = 0, 0
	local bwStarts, respawns, duelsStarts = 0, 0, 0
	local hubSpawns, hubClient, hubNear = 0, 0, 0
	local frames, client, unreadable = 0, 0, 0
	local runs, owned, gearRuns, listeners = 0, 0, 0, 0
	local polish = false
	for _, run in t127Runs do
		if run.error then
			table.insert(fails, string.format("run %d: %s", run.seq, run.error))
		end
		if run.control then
			for _, row in run.rows do
				controlFrames += row.frames
				controlClient += row.client
			end
			continue
		end
		runs += 1
		polish = polish or run.polish
		listeners = math.max(listeners, run.spawnedListeners)
		if run.ownedAtEnd then
			owned += 1
		end
		if run.mode == "BedWars" and run.gearOnPlayer > 0 then
			gearRuns += 1
		end
		for _, row in run.rows do
			if row.frames < T127_FRAMES then
				table.insert(
					fails,
					string.format("run %d bot %d sampled %d frames", run.seq, row.botId, row.frames)
				)
			end
			frames += row.frames
			client += row.client
			unreadable += row.unreadable
			if row.kind == "respawn" then
				respawns += 1
			elseif row.kind == "hub" then
				hubSpawns += 1
				hubClient += row.client
				hubNear = math.max(hubNear, row.near or math.huge)
				if not row.near or row.near > T127_HUB_MAX_NEAR then
					local away = if row.near
						then string.format("%.1f", row.near)
						else "an unknown number of"
					table.insert(
						fails,
						string.format(
							"run %d bot %d: the player was %s studs from its waypoint",
							run.seq,
							row.botId,
							away
						)
					)
				end
			elseif run.mode == "BedWars" then
				bwStarts += 1
			else
				duelsStarts += 1
			end
		end
	end
	if controlClient == 0 then
		table.insert(fails, "control: no client-owned frame")
	end
	if bwStarts < T127_WANT_BW_STARTS or respawns < T127_WANT_RESPAWNS then
		table.insert(fails, "Bed Wars sampled too few spawns")
	end
	if duelsStarts < T127_WANT_DUELS_STARTS then
		table.insert(fails, "Duels sampled too few starts")
	end
	if hubSpawns < T127_WANT_HUB_SPAWNS then
		table.insert(fails, "Hub sampled too few spawns")
	end
	if client > 0 then
		table.insert(fails, client .. " client-owned frames")
	end
	if unreadable > 0 then
		table.insert(fails, unreadable .. " unreadable frames")
	end
	if owned < runs then
		table.insert(fails, "the player's root was not the player's after a run")
	end
	if polish and gearRuns == 0 then
		table.insert(fails, "no Bed Wars run wore class gear")
	end
	return {
		pass = #fails == 0,
		evidence = string.format(
			"control client=%d/%d | Bed Wars starts=%d respawns=%d, Duels starts=%d, Hub spawns=%d (client=%d, "
				.. "player within %.1f studs): frames=%d client=%d unreadable=%d | player owned %d/%d | polish=%s "
				.. "spawnedListeners=%d gearRuns=%d | failed=[%s]",
			controlClient,
			controlFrames,
			bwStarts,
			respawns,
			duelsStarts,
			hubSpawns,
			hubClient,
			hubNear,
			frames,
			client,
			unreadable,
			owned,
			runs,
			tostring(polish),
			listeners,
			gearRuns,
			table.concat(fails, "; ")
		),
	}
end

-- ─── C128: a queued match launches with its bots (Q1) ──────────────────────
-- A real queue join: QueueService.Join(player, "BedWars") on the server, the call Queue_Request's "Join" makes
-- (the transport, named in each row). The run waits for the match that queue launches (its MatchStarted), reads
-- its Source, BotCount and whether the player is in it, then closes it and releases its bots so the next run
-- starts clean. The overrides are saved, set to the case's and restored. default ({}) is Studio's own settings;
-- race ({ fillEnabled = true, fillAfter = 15 }) is live v53 with two real players: the 10 s countdown ends before
-- the 15 s fill, so its lobby snapshots must never show a Bed Wars bot seat before the launch, or the run did not
-- race. Both want a "queue" Bed Wars match holding the player and FillTo.BedWars - 1 bots. ActiveCount and the hub
-- bots are read before the join: hub bots hold server seats.
-- The run is in one pcall and its clean-up in another, so a timeout or a throw still closes the player's Bed Wars
-- match (a launch that missed the wait gets the start wait to finish starting, then is closed: strayClosed and
-- strayState in the row), leaves the queue and restores both overrides. A row with an error fails C128.

local T128_MODE = "BedWars"
local T128_RACE_FILL_AFTER = 15 -- live v53's FillAfterSeconds, longer than Config.QueueCountdown
local T128_EXPECT_BOTS = Config.Bots.FillTo[T128_MODE] - 1 -- one real player
local T128_LAUNCH_WAIT = Config.QueueCountdown + HARNESS.StartWaitSeconds -- the countdown, then the build
local T128_CASES: { { name: string, overrides: BotService.Overrides } } = {
	{ name = "default", overrides = {} },
	{ name = "race", overrides = { fillEnabled = true, fillAfter = T128_RACE_FILL_AFTER } },
}
local t128Runs: { [string]: { [string]: any } } = {}

local function t128InHub(p: Player): boolean
	return waitFor(HARNESS.LobbyWaitSeconds, function()
		return MatchService.GetMatch(p) == nil and Participant.Humanoid(p) ~= nil
	end)
end

handlers.t128Queue = function(args)
	local case = nil
	for _, row in T128_CASES do
		if row.name == args.case then
			case = row
		end
	end
	if not case then
		return { ok = false, error = "case is default or race" }
	end
	local p = Players:GetPlayers()[1]
	if not p then
		return { ok = false, error = "no player" }
	end
	QueueService.Leave(p)
	if MatchService.GetMatch(p) then
		MatchService.LeaveMatch(p)
	end
	t128InHub(p)
	local hubBots = if type(args.hubBots) == "number"
		then math.max(0, math.floor(args.hubBots))
		else nil
	local saved = BotService.GetOverrides()
	local row: { [string]: any } = {
		case = case.name,
		transport = 'QueueService.Join(player, "BedWars") on the server',
		judged = hubBots == nil,
	}
	local match: any = nil
	-- Both overrides are set inside the run: SetHubBotsOverride runs UpdateHubBots, which can throw.
	local ran, err = pcall(function()
		if hubBots then
			BotService.SetHubBotsOverride(hubBots)
		end
		BotService.SetOverrides(case.overrides)
		row.hubBots = #BotService.HubBots()
		row.activeBefore = BotService.ActiveCount()
		-- This run's own snapshot values: no check reads earlier Bed Wars ones (C16 reads Duels).
		lobbySeen[T128_MODE] = nil
		local from = #startedMatches
		local joinedAt = os.clock()
		QueueService.Join(p, T128_MODE)
		row.queued = QueueService.GetQueue(p)
		waitFor(T128_LAUNCH_WAIT, function()
			for i = from + 1, #startedMatches do
				local m = startedMatches[i]
				if m.Mode.Id == T128_MODE and table.find(m.Players, p) ~= nil then
					match = m
					return true
				end
			end
			return false
		end)
		row.launchedAfter = round(os.clock() - joinedAt)
		row.found = match ~= nil
		local queueBotsMax = 0
		for n in lobbySeen[T128_MODE] or {} do
			queueBotsMax = math.max(queueBotsMax, n)
		end
		row.queueBotsMax = queueBotsMax
		if match then
			row.matchId = match.Id
			row.source = match.Source
			row.botCount = match.BotCount
			row.realCount = match.StartRealCount
			row.inMatch = MatchService.GetMatch(p) == match
		end
	end)
	-- The clean-up runs whatever the run did. With no stray nothing yields from the read below to
	-- QueueService.Leave, so a launch cannot slip between them; a player with a stray is out of the queue.
	local cleaned, cleanErr = pcall(function()
		local stray: any = if match then nil else MatchService.GetMatch(p)
		-- Only a queue Bed Wars can be this run's launch, never a harness start that holds the player.
		local strayOwn = stray ~= nil and stray.Mode.Id == T128_MODE and stray.Source == "queue"
		local toClose: any = match or (if strayOwn then stray else nil)
		row.strayClosed = match == nil and toClose ~= nil
		if not toClose then
			return
		end
		if row.strayClosed then
			-- Still inside MatchService.Start, which carries on over a Close: let it finish starting first.
			waitFor(HARNESS.StartWaitSeconds, function()
				return toClose.State == "Closed"
					or toClose.State == "Ended"
					or table.find(startedMatches, toClose) ~= nil
			end)
			row.strayState = toClose.State
		end
		table.insert(harnessArenas, toClose.Arena.Folder)
		local bots: { Bot } = {}
		for _, member in toClose.Players do
			if Participant.IsBot(member) then
				table.insert(bots, member)
			end
		end
		MatchService.Close(toClose)
		for _, bot in bots do
			BotService.Release(bot)
		end
	end)
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
	end
	QueueService.Leave(p)
	row.backInHub = t128InHub(p)
	BotService.SetOverrides(saved)
	if hubBots then
		BotService.SetHubBotsOverride(nil)
	end
	row.activeAfter = BotService.ActiveCount()
	t128Runs[case.name .. (if hubBots then "+hub" .. hubBots else "")] = row
	return { ok = row.error == nil, row = row, error = row.error }
end

CHECKS.C128 = function()
	local fails: { string } = {}
	local parts: { string } = {}
	for _, case in T128_CASES do
		local row = t128Runs[case.name]
		local function want(ok: boolean, text: string)
			if not ok then
				table.insert(fails, case.name .. ": " .. text)
			end
		end
		if not row then
			want(false, "not run")
		elseif row.error ~= nil then
			want(false, "error " .. tostring(row.error))
		else
			want(row.found == true, "no Bed Wars match launched")
			want(row.source == "queue", "source " .. tostring(row.source))
			want(row.inMatch == true, "the player is not in it")
			want(row.botCount == T128_EXPECT_BOTS, "bots " .. tostring(row.botCount))
			if case.name == "race" then
				want(
					row.queueBotsMax == 0,
					"no race: the queue showed " .. row.queueBotsMax .. " bots first"
				)
			end
			table.insert(
				parts,
				string.format(
					"%s source=%s bots=%s inMatch=%s queueBotsMax=%d launchedAfter=%.1f activeBefore=%d hubBots=%d",
					case.name,
					tostring(row.source),
					tostring(row.botCount),
					tostring(row.inMatch),
					row.queueBotsMax,
					row.launchedAfter,
					row.activeBefore,
					row.hubBots
				)
			)
		end
	end
	return {
		pass = #fails == 0,
		evidence = string.format(
			"want source=queue bots=%d; %s; failed=[%s]",
			T128_EXPECT_BOTS,
			table.concat(parts, " | "),
			table.concat(fails, "; ")
		),
	}
end

-- ─── C129: a Bed Wars bot pressed against its own bed walks free (Q1-3) ─────
-- t129Stuck starts a harness Bed Wars (the player and 1 idle bot), stands the bot as the fixture says, facing its home
-- iron generator, and samples its root every Heartbeat for the fixture's bound. "pressed" is Bot_18 on C10 seed 7:
-- centred on the bed cell nearest its spawn, gap studs from the bed's near face (lateral studs across its way);
-- "spawn" walks in from its spawn; "wall" is "pressed" with Wool stacked on that bed cell (T129_WALL_LAYERS), too tall
-- to jump, so only a sidestep gets it round. rule "live" hands the bot to its Bed Wars brain (Collect walks it to the
-- generator through BotNav.MoveTo). rule "velocity" is the control: the bot stays idle and the harness walks it with
-- humanoid:MoveTo at the brain's tick under the old MoveTo jump rule, copied here (t129LegacyStep). A run reaches when
-- the root is past the bed and within Brains.BedWars' GENERATOR_REACH of the generator.
-- t129Rule runs the rule on stand-in bots (BotService.CloneRig, outside Workspace, root anchored) whose position and
-- velocity the harness sets every tick, through live BotNav.MoveTo and through the copied velocity rule side by side.
-- check C129 wants every rule case as it expects on the live rule, with the copied velocity rule not jumping on
-- "pressed" (that case's control: the C10 seed 7 blind spot); the first walk the velocity control on "wall" at the
-- defaults that did not reach in its bound (the old rule can only jump); after it, a live walk on each of "pressed",
-- "spawn" and "wall" at the defaults, and every live walk reaching within its bound. A later velocity walk on
-- "pressed" is recorded data, marked "data" and not judged; any other later velocity walk fails it.

local T129_BOUNDS: { [string]: number } = { pressed = 6, spawn = 6, wall = 12 }
local T129_PRESS_GAP = 0.32 -- studs from the root to the bed's near face, where Bot_18 stood on C10 seed 7
local T129_SEED = 7 -- C10's seed, on which Bot_18 stood still
local T129_LIVE_FIXTURES = { "pressed", "spawn", "wall" } -- C129 wants a live walk on each, after the control
local T129_LEGACY_STUCK_SPEED = 1.5 -- the old Config.Bots.StuckSpeed, for the copied velocity rule
local T129_GENERATOR_REACH = Config.Modes.BedWars.GeneratorPickupRadius * 0.5 -- Brains.BedWars' GENERATOR_REACH
local T129_STALL_STUDS = 0.01 -- a Heartbeat whose root moved less than this (flat) counts as stalled
local T129_STILL_STUDS = 1 -- the longest stay within this many studs (flat) is reported
local T129_SETTLE_SECONDS = 0.5 -- the placed bot lands before it walks
local T129_WALL_LAYERS = { 2, 3 } -- Wool on the bed cell for "wall": the bed and these stand 9 studs tall
local T129_RULE_SECONDS = 3
local T129_RULE_ORIGIN = Vector3.new(0, 1000, 0) -- the stand-ins' ground: no voxel record is there
local T129_PRESSED_SPEED = 3.1 -- Bot_18's flat velocity while it stood still on C10 seed 7
local T129_STALLED_SPEED = 1.1 -- the seed 11 retry's, which the old rule caught
local T129_TICK = Config.Bots.TickInterval
local T129_JUMP_WITHIN = Config.Bots.StuckSeconds + 2 * T129_TICK
local T129_RESUME_AT = 1.4 -- the "resumed" stand-in waits from 0.4 s to here without a MoveTo call
local T129_PAUSE_FROM = 0.4

type T129Case = {
	name: string,
	speed: number, -- the flat velocity the stand-in's root reads
	step: number, -- studs per second it really moves toward the goal
	goalAhead: number, -- studs from the root to the goal at the start
	expect: string, -- "jump" or "none" on the live rule
	notBefore: number?, -- the first jump no earlier than this
	within: number?, -- the first jump no later than this
	pause: boolean?, -- no MoveTo call from T129_PAUSE_FROM to T129_RESUME_AT
	stopAt: number?, -- BotNav.Stop once here, then MoveTo again at once
}

local T129_CASES: { T129Case } = {
	{
		name = "pressed",
		speed = T129_PRESSED_SPEED,
		step = 0,
		goalAhead = 8,
		expect = "jump",
		within = T129_JUMP_WITHIN,
	},
	{
		name = "stalled",
		speed = T129_STALLED_SPEED,
		step = 0,
		goalAhead = 8,
		expect = "jump",
		within = T129_JUMP_WITHIN,
	},
	{
		name = "walking",
		speed = Config.Bots.WalkSpeed,
		step = Config.Bots.WalkSpeed,
		goalAhead = 60,
		expect = "none",
	},
	{
		name = "bridging",
		speed = Config.Bots.BridgeWalkSpeed,
		step = Config.Bots.BridgeWalkSpeed,
		goalAhead = 60,
		expect = "none",
	},
	{
		name = "arrived",
		speed = 0,
		step = 0,
		goalAhead = Config.Bots.ArriveDistance * 0.75,
		expect = "none",
	},
	{
		name = "resumed",
		speed = 0,
		step = 0,
		goalAhead = 8,
		expect = "jump",
		pause = true,
		notBefore = T129_RESUME_AT + Config.Bots.StuckSeconds - T129_TICK / 2,
		within = T129_RESUME_AT + T129_JUMP_WITHIN,
	},
	{
		name = "stopped",
		speed = 0,
		step = 0,
		goalAhead = 8,
		expect = "jump",
		stopAt = T129_PAUSE_FROM,
		notBefore = T129_PAUSE_FROM + Config.Bots.StuckSeconds - T129_TICK / 2,
		within = T129_PAUSE_FROM + T129_JUMP_WITHIN,
	},
}

local t129Runs: { { [string]: any } } = {}
local t129Rules: { [string]: any }? = nil
local t129Seq = 0

local function t129Flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- The old BotNav.MoveTo jump rule, copied for the controls: a new goal (over 1 stud away) or a Stop restarts it;
-- slower than T129_LEGACY_STUCK_SPEED across the ground for StuckSeconds while short of the goal, it jumps.
local function t129LegacyStep(
	state: { [string]: any },
	humanoid: Humanoid,
	root: BasePart,
	goal: Vector3,
	now: number
)
	local last: Vector3? = state.Goal
	if not last or (last - goal).Magnitude > 1 then
		state.Goal = goal
		state.SlowSince = nil
	end
	humanoid:MoveTo(goal)
	local speed = t129Flat(root.AssemblyLinearVelocity).Magnitude
	local distance = t129Flat(root.Position - goal).Magnitude
	if distance > Config.Bots.ArriveDistance and speed < T129_LEGACY_STUCK_SPEED then
		local since: number = state.SlowSince or now
		state.SlowSince = since
		if now - since >= Config.Bots.StuckSeconds then
			humanoid.Jump = true
			state.SlowSince = nil
		end
	else
		state.SlowSince = nil
	end
end

-- The fixture's places: the home iron generator (as Brains.BedWars picks it), the team's bed cell nearest its spawn
-- (as Brains.BedWars' bedPosition does), and the way from the spawn to the generator.
local function t129Places(match: any, bot: Bot): { [string]: any }
	local team = match:GetTeam(bot)
	assert(team, "no team")
	local spawn: Vector3 = team.Data.Spawn.Position
	local gen: Vector3? = nil
	local best = math.huge
	for _, g in match.Data.Generators or {} do
		local d = (g.Pos - spawn).Magnitude
		if g.Resource == "Iron" and d < best then
			gen, best = g.Pos, d
		end
	end
	assert(gen, "no iron generator")
	local bed: any = nil
	best = math.huge
	for _, record in bedCells(match, team.Name) do
		local d = (record.Part.Position - spawn).Magnitude
		if d < best then
			bed, best = record, d
		end
	end
	assert(bed, "no bed")
	local toward = t129Flat((gen :: Vector3) - spawn).Unit
	return {
		team = team,
		spawn = spawn,
		gen = gen,
		bed = bed,
		toward = toward,
		across = Vector3.new(-toward.Z, 0, toward.X),
	}
end

handlers.t129Stuck = function(args)
	local rule = if args.rule == nil then "live" else args.rule
	if rule ~= "live" and rule ~= "velocity" then
		return { ok = false, error = "rule is live or velocity" }
	end
	local fixture = if args.fixture == nil then "pressed" else args.fixture
	local bound = if type(fixture) == "string" then T129_BOUNDS[fixture] else nil
	if not bound then
		return { ok = false, error = "fixture is pressed, spawn or wall" }
	end
	local seed = tonumber(args.seed) or T129_SEED
	local gap = tonumber(args.gap) or T129_PRESS_GAP
	local lateral = tonumber(args.lateral) or 0
	local started = handlers.start({ mode = "BedWars", bots = 1, brains = "idle", seed = seed })
	if started.ok ~= true then
		return { ok = false, error = "start: " .. tostring(started.error) }
	end
	local match = (harnessMatches[started.matchId] :: HarnessMatch).Match
	local bot = resolve("@1", match) :: Bot
	t129Seq += 1
	local row: { [string]: any } = {
		seq = t129Seq,
		rule = rule,
		fixture = fixture,
		seed = seed,
		gap = gap,
		lateral = lateral,
		bound = bound,
		matchId = match.Id,
		transport = if rule == "live"
			then "the bot's Bed Wars brain (BotNav.MoveTo), placed with PivotTo"
			else "harness humanoid:MoveTo with the copied velocity rule, placed with PivotTo",
	}
	local connections: { RBXScriptConnection } = {}
	local refused: string? = nil -- Release 4 Wave B (scratchpad r4wb/contract.md section 9.2): a layout C129 cannot use
	local ran, err = pcall(function()
		local places = t129Places(match, bot)
		local character = Participant.Character(bot)
		local root = Participant.Root(bot)
		local humanoid = Participant.Humanoid(bot)
		assert(character and root and humanoid, "no character")
		local bedPos: Vector3 = places.bed.Part.Position
		local bedFlat = t129Flat(bedPos)
		local toward: Vector3 = places.toward
		local gen: Vector3 = places.gen
		if fixture == "wall" then
			local l = places.bed.Cell - match.Arena.OriginCell
			for _, y in T129_WALL_LAYERS do
				if not match:GetBlock(l.X, y, l.Z) then
					local team = places.team
					match:SetBlock(
						l.X,
						y,
						l.Z,
						"Wool",
						{ Placed = true, Team = team.Name, Color = team.Color }
					)
				end
			end
		end
		local at: Vector3 = if fixture == "spawn"
			then places.spawn
			else Vector3.new(bedPos.X, places.spawn.Y, bedPos.Z)
				- toward * (Config.BLOCK / 2 + gap)
				+ places.across * lateral
		character:PivotTo(CFrame.lookAt(at, at + toward))
		root.AssemblyLinearVelocity = Vector3.zero
		task.wait(T129_SETTLE_SECONDS)
		row.bed = encodeVec(bedPos)
		row.gen = encodeVec(gen)
		row.bedOnWay = math.abs((bedFlat - t129Flat(places.spawn)):Dot(places.across))
			< Config.BLOCK / 2
		if not row.bedOnWay then
			refused =
				"harness fault: the bed is not between the spawn and the Iron pad (bedOnWay false); this layout cannot stage C129's fixture"
			return
		end
		row.start = encodeVec(root.Position)

		local frames, stalled, jumps, sidesteps = 0, 0, 0, 0
		local stalledMin, stalledMax, longestStill = math.huge, 0, 0
		local reachedAt: number?, passedAt: number? = nil, nil
		local legacy: { [string]: any } = {}
		local t0 = os.clock()
		local nextTick = t0
		local lastFlat = t129Flat(root.Position)
		local stillFrom, stillAt = lastFlat, t0
		local stepping = false
		table.insert(
			connections,
			humanoid.StateChanged:Connect(function(_, new)
				if new == Enum.HumanoidStateType.Jumping then
					jumps += 1
				end
			end)
		)
		if rule == "live" then
			BotService.SetCommand(bot, nil)
		end
		table.insert(
			connections,
			RunService.Heartbeat:Connect(function()
				local now = os.clock()
				local here = t129Flat(root.Position)
				frames += 1
				if (here - lastFlat).Magnitude < T129_STALL_STUDS and not reachedAt then
					stalled += 1
					local speed = t129Flat(root.AssemblyLinearVelocity).Magnitude
					stalledMin, stalledMax =
						math.min(stalledMin, speed), math.max(stalledMax, speed)
				end
				lastFlat = here
				if (here - stillFrom).Magnitude > T129_STILL_STUDS then
					longestStill = math.max(longestStill, now - stillAt)
					stillFrom, stillAt = here, now
				end
				if not passedAt and (here - bedFlat):Dot(toward) > Config.BLOCK / 2 then
					passedAt = now - t0
				end
				if
					not reachedAt
					and passedAt
					and (here - t129Flat(gen)).Magnitude <= T129_GENERATOR_REACH
				then
					reachedAt = now - t0
				end
				local side = bot.Brain.SidestepTo ~= nil
				if side and not stepping then
					sidesteps += 1
				end
				stepping = side
				if rule == "velocity" and now >= nextTick then
					nextTick = now + T129_TICK
					if (here - t129Flat(gen)).Magnitude > T129_GENERATOR_REACH then
						t129LegacyStep(legacy, humanoid, root, gen, now)
					else
						humanoid:MoveTo(root.Position)
					end
				end
			end)
		)
		waitFor(bound, function()
			return reachedAt ~= nil
		end)
		local finish = os.clock()
		for _, connection in connections do
			connection:Disconnect()
		end
		longestStill = math.max(longestStill, finish - stillAt)
		row.reached = reachedAt ~= nil
		row.reachedAfter = if reachedAt then round(reachedAt) else nil
		row.passedBed = passedAt ~= nil
		row.frames = frames
		row.stalledFrames = stalled
		row.stalledSpeed = if stalled > 0
			then string.format("%.2f-%.2f", stalledMin, stalledMax)
			else "none"
		row.stalledSpeedMax = round(stalledMax)
		row.jumps = jumps
		row.sidesteps = sidesteps
		row.longestStill = round(longestStill)
		row.finish = encodeVec(root.Position)
		row.genDistance = round(t129Flat(root.Position - gen).Magnitude)
		row.phase = bot.Brain.Phase
		row.alive = match:IsAlive(bot)
	end)
	local cleaned, cleanErr = pcall(function()
		for _, connection in connections do
			connection:Disconnect()
		end
		MatchService.Close(match)
		BotService.Release(bot)
	end)
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
	end
	if refused then
		row.refused = refused -- not in t129Runs: C129 neither counts nor fails it
		return { ok = false, refused = refused, row = row }
	end
	table.insert(t129Runs, row)
	return { ok = row.error == nil, row = row, error = row.error }
end

handlers.t129Rule = function()
	local stands: { { [string]: any } } = {}
	local ran, err = pcall(function()
		for i, case in T129_CASES do
			local live, legacy = BotService.CloneRig(), BotService.CloneRig()
			local row: { [string]: any } = { case = case, models = { live, legacy } }
			table.insert(stands, row)
			assert(live and legacy, "no RigTemplate")
			row.base = T129_RULE_ORIGIN + Vector3.new(i * 20, 0, 0)
			row.live = { IsBot = true, Id = 0, Name = "C129_Live", Character = live, Brain = {} }
			row.legacyState = {}
			row.liveHumanoid = live:FindFirstChildOfClass("Humanoid")
			row.legacyHumanoid = legacy:FindFirstChildOfClass("Humanoid")
			row.roots = {
				live:FindFirstChild("HumanoidRootPart"),
				legacy:FindFirstChild("HumanoidRootPart"),
			}
			assert(
				row.liveHumanoid and row.legacyHumanoid and row.roots[1] and row.roots[2],
				"no rig parts"
			)
			row.liveJumps, row.legacyJumps = {}, {}
		end
		local t0 = os.clock()
		local stoppedDone: { [number]: boolean } = {}
		while os.clock() - t0 < T129_RULE_SECONDS do
			local at = os.clock() - t0
			for i, row in stands do
				local case: T129Case = row.case
				local paused = case.pause == true and at >= T129_PAUSE_FROM and at < T129_RESUME_AT
				local position = row.base + Vector3.new(0, 0, case.step * at)
				local goal = row.base + Vector3.new(0, 0, case.goalAhead)
				local velocity = Vector3.new(0, 0, case.speed)
				for _, root: BasePart in row.roots do
					root.CFrame = CFrame.new(position)
					root.AssemblyLinearVelocity = velocity
				end
				row.readBack = round(t129Flat(row.roots[1].AssemblyLinearVelocity).Magnitude)
				local stopAt = case.stopAt
				if stopAt and at >= stopAt and not stoppedDone[i] then
					stoppedDone[i] = true
					BotNav.Stop(row.live)
					row.legacyState.Goal = nil
				end
				if not paused then
					local liveHumanoid: Humanoid, legacyHumanoid: Humanoid =
						row.liveHumanoid, row.legacyHumanoid
					liveHumanoid.Jump = false
					legacyHumanoid.Jump = false
					BotNav.MoveTo(row.live, goal)
					t129LegacyStep(row.legacyState, legacyHumanoid, row.roots[2], goal, os.clock())
					if liveHumanoid.Jump then
						table.insert(row.liveJumps, round(at))
					end
					if legacyHumanoid.Jump then
						table.insert(row.legacyJumps, round(at))
					end
				end
			end
			task.wait(T129_TICK)
		end
	end)
	local cases: { [string]: any } = {}
	local allPass = ran
	local controlHeld = false
	for _, row in stands do
		local case: T129Case = row.case
		local first: number? = row.liveJumps and row.liveJumps[1]
		local notBefore, within = case.notBefore, case.within
		local pass: boolean
		if case.expect == "none" then
			pass = first == nil
		else
			pass = first ~= nil
				and within ~= nil
				and first <= within
				and (notBefore == nil or first >= notBefore)
		end
		if case.name == "pressed" then
			controlHeld = row.legacyJumps ~= nil
				and row.legacyJumps[1] == nil
				and (row.readBack or 0) >= T129_LEGACY_STUCK_SPEED
		end
		allPass = allPass and pass
		cases[case.name] = {
			expect = case.expect,
			liveJumps = row.liveJumps or {},
			legacyJumps = row.legacyJumps or {},
			sidestep = row.live ~= nil and row.live.Brain.SidestepTo ~= nil,
			readBack = row.readBack,
			pass = pass,
		}
		for _, model in row.models do
			if model then
				model:Destroy()
			end
		end
	end
	t129Seq += 1
	local result: { [string]: any } = {
		seq = t129Seq,
		cases = cases,
		pass = allPass and controlHeld,
		controlHeld = controlHeld,
		error = if ran then nil else tostring(err),
	}
	t129Rules = result
	return { ok = ran, rules = result, error = result.error }
end

-- A walk C129 judges runs at the defaults: seed T129_SEED, gap T129_PRESS_GAP, lateral 0.
local function t129AtDefaults(row: { [string]: any }): boolean
	return row.seed == T129_SEED and row.gap == T129_PRESS_GAP and row.lateral == 0
end

CHECKS.C129 = function()
	local fails: { string } = {}
	local parts: { string } = {}
	local rules = t129Rules
	if not rules then
		table.insert(fails, "rule cases not run")
	else
		if rules.error then
			table.insert(fails, "rule error " .. tostring(rules.error))
		end
		if not rules.controlHeld then
			table.insert(fails, "rule control: the velocity rule jumped on pressed")
		end
		local names: { string } = {}
		for name, case in rules.cases do
			table.insert(names, name)
			if not case.pass then
				table.insert(fails, "rule " .. name)
			end
		end
		table.sort(names)
		for _, name in names do
			local case = rules.cases[name]
			table.insert(
				parts,
				string.format(
					"%s live=[%s] velocity=[%s]",
					name,
					table.concat(case.liveJumps, ","),
					table.concat(case.legacyJumps, ",")
				)
			)
		end
	end
	local control = t129Runs[1]
	if
		not control
		or control.rule ~= "velocity"
		or control.fixture ~= "wall"
		or not t129AtDefaults(control)
	then
		table.insert(fails, "the first walk is not the velocity control on wall at the defaults")
	elseif
		control.error ~= nil
		or control.reached ~= false
		or control.passedBed ~= false
		or control.alive ~= true
	then
		table.insert(
			fails,
			string.format(
				"control reached=%s passedBed=%s alive=%s error=%s",
				tostring(control.reached),
				tostring(control.passedBed),
				tostring(control.alive),
				tostring(control.error)
			)
		)
	end
	local liveSeen: { [string]: boolean } = {}
	for index, row in t129Runs do
		local later = index > 1
		local data = later and row.rule == "velocity" and row.fixture == "pressed"
		table.insert(
			parts,
			string.format(
				"#%d %s %s reached=%s after=%s still=%s stalledSpeed=%s jumps=%s sidesteps=%s%s",
				row.seq,
				row.rule,
				row.fixture,
				tostring(row.reached),
				tostring(row.reachedAfter),
				tostring(row.longestStill),
				tostring(row.stalledSpeed),
				tostring(row.jumps),
				tostring(row.sidesteps),
				if data then " data" else ""
			)
		)
		if later and row.rule == "live" then
			local bound = T129_BOUNDS[row.fixture]
			if
				row.error ~= nil
				or row.reached ~= true
				or bound == nil
				or (row.reachedAfter or math.huge) > bound
			then
				table.insert(
					fails,
					string.format("#%d live %s did not reach", row.seq, row.fixture)
				)
			elseif t129AtDefaults(row) then
				liveSeen[row.fixture] = true
			end
		elseif later and not data then
			table.insert(
				fails,
				string.format("#%d velocity %s after the control", row.seq, row.fixture)
			)
		end
	end
	for _, fixture in T129_LIVE_FIXTURES do
		if not liveSeen[fixture] then
			table.insert(fails, "no live walk on " .. fixture)
		end
	end
	return {
		pass = #fails == 0,
		evidence = string.format(
			"%s; failed=[%s]",
			table.concat(parts, " | "),
			table.concat(fails, "; ")
		),
	}
end

local function recount()
	local folder = script.Parent
	local passed, failed = 0, 0
	for _, id in CHECK_IDS do
		local value = folder:GetAttribute("Check_" .. id)
		if value == true then
			passed += 1
		elseif value == false then
			failed += 1
		end
	end
	folder:SetAttribute("ChecksPassed", passed)
	folder:SetAttribute("ChecksFailed", failed)
end

handlers.check = function(args)
	local id = args.id
	local fn = if type(id) == "string" then CHECKS[id] else nil
	if not fn then
		return { ok = false, error = "unknown check" }
	end
	local result = fn(currentRecord(args.matchId))
	local attr = "Check_" .. id
	local evidence = result.evidence
	local pass = result.pass
	if not pass and script.Parent:GetAttribute(attr) == true then
		pass = true -- B2: keep a pass from earlier in this session
		evidence = "kept earlier pass; re-run now: " .. evidence
	end
	script.Parent:SetAttribute(attr, pass)
	recount()
	return { ok = true, id = id, pass = pass, evidence = evidence }
end

-- ─── Extension (MetaHarness) ──────────────────────────────────────────────

type CheckFn = (any) -> CheckResult

function BotHarness.Extend(ext: {
	checkIds: { string },
	checks: { [string]: CheckFn },
	handlers: { [string]: (args: { [string]: any }) -> { [string]: any } },
}): { [string]: (args: { [string]: any }) -> { [string]: any } }
	assertStudio()
	for _, id in ext.checkIds do
		if not table.find(CHECK_IDS, id) then
			table.insert(CHECK_IDS, id)
			script.Parent:SetAttribute("Check_" .. id, nil)
		end
	end
	for id, fn in ext.checks do
		CHECKS[id] = fn
	end
	for name, fn in ext.handlers do
		handlers[name] = fn
	end
	recount()
	return handlers
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

local function invoke(command: unknown, args: unknown): string
	assertStudio()
	local handler = if type(command) == "string" then handlers[command] else nil
	if not handler then
		return HttpService:JSONEncode({ ok = false, error = "unknown command" })
	end
	local ok, result = pcall(handler, if type(args) == "table" then args :: any else {})
	if not ok then
		return HttpService:JSONEncode({ ok = false, error = tostring(result) })
	end
	local encoded, json = pcall(HttpService.JSONEncode, HttpService, result)
	if not encoded then
		return HttpService:JSONEncode({ ok = false, error = "encode: " .. tostring(json) })
	end
	return json
end

function BotHarness.Init(deps: { Modes: { any } })
	assertStudio()
	if initialized then
		return
	end
	initialized = true
	for _, mode in deps.Modes do
		modesById[mode.Id] = mode
	end
	local folder = script.Parent
	for _, id in CHECK_IDS do
		folder:SetAttribute("Check_" .. id, nil)
	end
	folder:SetAttribute("ChecksPassed", 0)
	folder:SetAttribute("ChecksFailed", 0)
	local existing = folder:FindFirstChild("HarnessCall")
	if existing then
		existing:Destroy()
	end
	local call = Instance.new("BindableFunction")
	call.Name = "HarnessCall"
	call.OnInvoke = invoke
	call.Parent = folder
	subscribe()
	print("[BotHarness] ready (Studio only)")
end

return BotHarness
