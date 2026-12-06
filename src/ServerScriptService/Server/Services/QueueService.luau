--!strict
--[[
	QueueService
	============
	One queue per mode. When a queue reaches the mode's minimum a countdown
	starts (shortened when the queue fills); at zero, up to MaxPlayers are
	pulled into a new match. Lobby clients get a live snapshot of every queue.
	Join/Leave only mark the snapshot dirty; the update loop broadcasts once.

	Bot fill: a queue with real players waiting gets [BOT] seats from
	BotService.FillCount (after Config.Bots.FillAfterSeconds), which the lobby
	shows. At launch BotService.LaunchFill tops the seats up to FillTo whatever
	the wait, since the countdown can end first (Q1). Bots are a seat count
	here, never queued objects; they are acquired only at match start.
	A real joiner lowers the count on the next update (eviction).

	Config.Scale.Queue (Release 4 Wave A, scratchpad r4wa/contract.md), read at
	each update; off, every queue is the build before it (updateQueue). When a
	countdown runs out, launchScaled starts one match as today and, with
	MultiLaunch, another while the rest still reach the mode's minimum, all in
	that update. Players a launch leaves under the minimum get
	Scale.Queue.LeftoverSeconds, shown as the countdown with the seats
	LaunchFill gives them as bots, then launch with those bots at once. With
	no bots to give (fill off, the pool full) no leftover countdown starts and
	they wait as today; a leftover launch that still falls short (the pool
	filled since) waits as today too.

	Config.Scale.Queue.TrainWhileQueued (Release 4 A2b, waiting from Training:
	scratchpad r4wa2/contract.md), under Scale.Queue: a queued player may
	enter Training (TrainingService.Enter asks TrainWhileQueued), and a player
	in his own Training may join a queue. The update keeps him queued while he
	trains. A launch that would take him waits while his Training is still
	starting (it never takes him from an arena that is not Playing), and he
	leaves the queue as from any other match once that has lasted
	Scale.Queue.TrainingHoldSeconds. Each launch waits at most that long in
	all (q.HoldSince), however many of its picks enter Training in turn; then
	the picks still starting leave the queue and it takes the rest. Once his
	Training is Playing the launch takes him out through
	Training's own leave (MatchService.LeaveMatch, as his L key: the arena
	closes and he is sent to the hub) before his match starts. A Studio
	stand-in is never kept in Training (Training's leave releases a bot). Off,
	any match refuses a join and drops a queued player, as before.

	Studio only (C172, LoadHarness): _InjectStandIn queues a server bot as a
	stand-in for a player, so a check can queue more entries than the session
	holds players, and _ClearStandIns takes them all out. A stand-in is never
	sent a remote. Both assert Config.IsStudio, so a live server holds none.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local MatchService = require(script.Parent:WaitForChild("MatchService"))
local BotService = require(script.Parent:WaitForChild("BotService"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))

type Queue = {
	Players: { Player },
	EndsAt: number?,
	Bots: number,
	WaitingSince: number?,
	LeftoverUntil: number?, -- Scale.Queue: when the leftover countdown runs out, while one runs
	HoldSince: number?, -- A2b: when this queue's next launch first waited for a pick's Training to finish starting
}

local QueueService = {}

local modes: { any } = {}
local modeById: { [string]: any } = {}
local queues: { [string]: Queue } = {}
local playerQueue: { [Player]: string } = {}
local lobbyRemote = Net.Get("Lobby_Snapshot")
local noticeRemote = Net.Get("Hud_Notice")

local QUEUE_ACTION_GAP = Config.Remote.QueueActionGap -- seconds between Queue_Request calls per player
local MODE_ID_MAX_LENGTH = Config.Remote.ModeIdMaxLength
local SCALE = Config.Scale -- the table itself: its Enabled rows are read at each update (Studio's harness writes them)
local FILL_NOTICE = "Filling with %d [BOT] players so the match can start."
local TRAINING_MODE_ID = Config.Training.ModeId
local PLAYING = "Playing" -- MatchService's state once a match has finished starting
local lastQueueAction: { [Player]: number } = {}
local dirty = false -- set by Join/Leave; the update loop broadcasts once
-- Studio only (C172): queued server bots standing in for players, weak so a forgotten one never stays alive here.
local standIns: { [any]: boolean } = {}
setmetatable(standIns, { __mode = "k" })

-- Release 4 Wave A's queue (Config.Scale.Queue), read at each update. Off, every queue is the build before it.
local function scaleQueueOn(): boolean
	return SCALE.Enabled and SCALE.Queue.Enabled
end

local function multiLaunchOn(): boolean
	return scaleQueueOn() and SCALE.Queue.MultiLaunch
end

-- Release 4 A2b, waiting from Training (Config.Scale.Queue.TrainWhileQueued), read at each use.
local function trainWhileQueuedOn(): boolean
	return scaleQueueOn() and SCALE.Queue.TrainWhileQueued
end

-- `match` is `p`'s own Training arena (Training's owner is its first participant). A real player's only: Training's
-- leave releases a bot, so a Studio stand-in in one is dropped as from any other match.
local function ownTraining(p: any, match: any): boolean
	return Participant.IsPlayer(p) and match.Mode.Id == TRAINING_MODE_ID and match.Players[1] == p
end

-- Whether a queued `p` in `match` stays queued: only in his own Training, once it has started or while its start is
-- inside Scale.Queue.TrainingHoldSeconds. Past that he goes as from any other match, so no queue waits for ever on an
-- arena that never finishes starting.
local function keepsQueue(p: any, match: any, now: number): boolean
	return trainWhileQueuedOn()
		and ownTraining(p, match)
		and (match.State == PLAYING or now - match.StartedAt < SCALE.Queue.TrainingHoldSeconds)
end

-- The index in `q` of the first of its next launch's picks (the front min(#q.Players, MaxPlayers), what `launch`
-- takes) whose own Training is still starting (Loading or Spawning), or nil.
local function startingTrainee(mode: any, q: Queue): number?
	for i = 1, math.min(#q.Players, mode.MaxPlayers) do
		local p = q.Players[i]
		local match = MatchService.GetMatch(p)
		if match and ownTraining(p, match) and match.State ~= PLAYING then
			return i
		end
	end
	return nil
end

-- True while the next launch of `q` waits for a pick whose own Training is still starting, so he only ever leaves a
-- Training that is Playing, by the leave its L key takes. One wait per launch, however many of its picks enter
-- Training in turn: q.HoldSince is set by its first hold and cleared by launchScaled after each launch. Once
-- Scale.Queue.TrainingHoldSeconds of it are spent, every pick still starting leaves the queue (he stays in his
-- Training, as a player dropped from any other match does), the wait is cleared and the launch takes the rest.
local function trainingHolds(mode: any, q: Queue, now: number): boolean
	if not trainWhileQueuedOn() or startingTrainee(mode, q) == nil then
		return false
	end
	local since = q.HoldSince or now
	q.HoldSince = since
	if now - since < SCALE.Queue.TrainingHoldSeconds then
		return true
	end
	while true do
		local at = startingTrainee(mode, q)
		if at == nil then
			break
		end
		local p = table.remove(q.Players, at :: number) :: Player
		playerQueue[p] = nil
	end
	-- Spent: this launch goes now (launchScaled launches the rest right after, and clears the wait there too).
	q.HoldSince = nil
	dirty = true
	return false
end

-- A queued entry still here: a player in the server, or a Studio stand-in bot still active.
local function present(p: any): boolean
	if standIns[p] then
		return Participant.IsPresent(p)
	end
	return p.Parent == Players
end

local function removeFromQueue(player: Player)
	local modeId = playerQueue[player]
	if not modeId then
		return
	end
	playerQueue[player] = nil
	local q = queues[modeId]
	local i = table.find(q.Players, player)
	if i then
		table.remove(q.Players, i)
	end
end

local function snapshotFor(player: Player)
	local list = {}
	local now = os.clock()
	for _, mode in modes do
		local q = queues[mode.Id]
		local endsAt = q.EndsAt
		table.insert(list, {
			Id = mode.Id,
			Name = mode.DisplayName,
			Description = mode.Description,
			Color = mode.Color,
			Min = BotService.MinPlayersFor(mode),
			Max = mode.MaxPlayers,
			Queued = #q.Players + q.Bots,
			Bots = q.Bots,
			Playing = MatchService.CountPlaying(mode.Id),
			Countdown = if endsAt then math.max(0, math.ceil(endsAt - now)) else nil,
		})
	end
	return {
		Modes = list,
		MyQueue = playerQueue[player],
		InMatch = MatchService.GetMatch(player) ~= nil,
	}
end

function QueueService.Broadcast()
	for _, player in Players:GetPlayers() do
		lobbyRemote:FireClient(player, snapshotFor(player))
	end
	if MatchEvents.HasListeners("LobbySnapshot") then
		local bots: { [string]: number } = {}
		for _, mode in modes do
			bots[mode.Id] = queues[mode.Id].Bots
		end
		MatchEvents.Fire("LobbySnapshot", { bots = bots })
	end
end

local function notifyQueued(q: Queue, text: string)
	for _, p in q.Players do
		if p.Parent == Players then
			noticeRemote:FireClient(p, text)
		end
	end
end

-- Starts a match from a queue whose countdown ran out. Returns true when
-- the queue changed, and then whether a match started (false: everyone was put back).
local function launch(mode: any, q: Queue): (boolean, boolean)
	local min = BotService.MinPlayersFor(mode)
	local picked: { Player } = {}
	for _ = 1, math.min(#q.Players, mode.MaxPlayers) do
		local p = table.remove(q.Players, 1) :: Player
		playerQueue[p] = nil
		table.insert(picked, p)
	end
	local seats = BotService.LaunchFill(mode, #picked, q.Bots)
	local bots = BotService.Acquire(math.min(seats, mode.MaxPlayers - #picked), mode.Id)
	if #picked + #bots < min then
		-- Not enough seats after all (bot cap or template): put everyone back.
		for _, bot in bots do
			BotService.Release(bot)
		end
		for i = #picked, 1, -1 do
			local p = picked[i]
			table.insert(q.Players, 1, p)
			playerQueue[p] = mode.Id
		end
		q.EndsAt = nil
		return true, false
	end
	local list: { any } = table.clone(picked)
	for _, bot in bots do
		table.insert(list, bot)
	end
	q.EndsAt = nil
	q.Bots = 0
	q.WaitingSince = nil
	if trainWhileQueuedOn() then
		-- A2b: a player in his own Training leaves it as his L key does (the arena closes and he is sent to the hub,
		-- which his match's spawn then supersedes) before the match takes him. updateScaled kept him queued and
		-- launchScaled waited for that Training to be Playing; this launch has decided to start, so none is put back.
		for _, p in picked do
			local current = MatchService.GetMatch(p)
			if current and ownTraining(p, current) then
				MatchService.LeaveMatch(p)
			end
		end
	end
	task.spawn(MatchService.Start, mode, list, { Source = "queue" })
	return true, true
end

--[[
	A countdown ran out with Scale.Queue on: one launch as today (up to MaxPlayers, topped up by LaunchFill), then,
	with MultiLaunch, another while the rest still reach the mode's minimum. Each of those holds at least the
	minimum in real players, so it always starts and the loop ends when the queue runs short. Players the launches
	leave under the minimum start their leftover countdown when LaunchFill can seat them up to it; with no bots to
	give they wait as today, with no countdown shown. A first launch that is put back (the leftover's own, the pool
	filled since) leaves them waiting as today. Returns true when the queue changed.
	A2b: while a launch would take a player whose own Training is still starting (trainingHolds), it waits: before
	the first launch nothing changes and the next update tries again; between launches the rest keep a countdown
	that has run out, so the update after his Training starts takes them. Each launch waits at most
	Scale.Queue.TrainingHoldSeconds in all (q.HoldSince), then goes without the picks still starting.
]]
local function launchScaled(mode: any, q: Queue, now: number): boolean
	if trainingHolds(mode, q, now) then
		return false
	end
	q.LeftoverUntil = nil
	local _, started = launch(mode, q)
	q.HoldSince = nil -- the next launch waits on its own budget
	if not started then
		return true
	end
	local min = BotService.MinPlayersFor(mode)
	if multiLaunchOn() then
		-- At least one player per launch, whatever the minimum: an empty queue never launches.
		while #q.Players >= math.max(min, 1) do
			if trainingHolds(mode, q, now) then
				q.EndsAt = now
				return true
			end
			-- A guard only: this launch's wait starts here (the launch before it cleared q.HoldSince in this update), so
			-- with Scale.Queue.TrainingHoldSeconds above 0 trainingHolds holds rather than drops. Only a budget of 0 or
			-- less drops the picks still starting here; then the rest take the leftover rule.
			if #q.Players < math.max(min, 1) then
				break
			end
			local _, again = launch(mode, q)
			q.HoldSince = nil
			if not again then
				return true
			end
		end
	end
	local rest = #q.Players
	-- The leftover countdown only when its seats exist: LaunchFill (pure; it sees the pool after this update's
	-- launches) with no seats promised yet, as the leftover's own update and launch will ask it.
	if rest > 0 and rest < min and rest + BotService.LaunchFill(mode, rest, 0) >= min then
		local leftoverUntil = now + SCALE.Queue.LeftoverSeconds
		q.LeftoverUntil = leftoverUntil
		q.EndsAt = leftoverUntil
	end
	return true
end

function QueueService.GetQueue(player: Player): string?
	return playerQueue[player]
end

-- Release 4 A2b's switch (Config.Scale.Queue.TrainWhileQueued under Scale and Scale.Queue), read at each call: for
-- TrainingService.Enter, which then lets a queued player in, and for the Studio checks.
function QueueService.TrainWhileQueued(): boolean
	return trainWhileQueuedOn()
end

function QueueService.Join(player: Player, modeId: string)
	local mode = modeById[modeId]
	local current = MatchService.GetMatch(player)
	-- Any match refuses, but with TrainWhileQueued on his own Training (A2b): he queues from there.
	if not mode or (current and not (trainWhileQueuedOn() and ownTraining(player, current))) then
		return
	end
	removeFromQueue(player)
	playerQueue[player] = modeId
	table.insert(queues[modeId].Players, player)
	noticeRemote:FireClient(player, "Joined the " .. mode.DisplayName .. " queue.")
	dirty = true
end

function QueueService.Leave(player: Player)
	if playerQueue[player] then
		removeFromQueue(player)
		dirty = true
	end
end

-- Today's queue (Scale.Queue off): the build before Wave A. Returns true when the queue changed.
local function updateQueue(mode: any, q: Queue, now: number): boolean
	local changed = false
	-- Drop anyone who left or is somehow already in a match.
	for i = #q.Players, 1, -1 do
		local p = q.Players[i]
		if not present(p) or MatchService.GetMatch(p) then
			table.remove(q.Players, i)
			playerQueue[p] = nil
			changed = true
		end
	end

	local real = #q.Players
	if real == 0 then
		if q.Bots ~= 0 or q.WaitingSince then
			changed = true
		end
		q.Bots = 0
		q.WaitingSince = nil
	else
		local since = q.WaitingSince or now
		q.WaitingSince = since
		local bots = BotService.FillCount(mode, real, now - since, q.Bots)
		if bots ~= q.Bots then
			if bots > q.Bots then
				notifyQueued(q, string.format(FILL_NOTICE, bots))
			end
			q.Bots = bots
			changed = true
		end
	end

	local min = BotService.MinPlayersFor(mode)
	local count = real + q.Bots
	if count < min then
		if q.EndsAt then
			q.EndsAt = nil
			changed = true
		end
	else
		local endsAt = q.EndsAt
		if not endsAt then
			endsAt = now + Config.QueueCountdown
			changed = true
		end
		if count >= mode.MaxPlayers then
			endsAt = math.min(endsAt, now + Config.QueueFullCountdown)
		end
		q.EndsAt = endsAt
		if now >= endsAt and launch(mode, q) then
			changed = true
		end
	end
	return changed
end

--[[
	Scale.Queue's queue: today's, but a leftover countdown holds its own end (and its seats show at once, from
	LaunchFill), and every launch goes through launchScaled. Returns true when the queue changed.
	A2b: a player in his own Training stays queued (keepsQueue); in any other match he is dropped as today.
]]
local function updateScaled(mode: any, q: Queue, now: number): boolean
	local changed = false
	for i = #q.Players, 1, -1 do
		local p = q.Players[i]
		local current = MatchService.GetMatch(p)
		if not present(p) or (current and not keepsQueue(p, current, now)) then
			table.remove(q.Players, i)
			playerQueue[p] = nil
			changed = true
		end
	end

	local real = #q.Players
	local leftoverUntil = q.LeftoverUntil
	local bots = q.Bots
	if real == 0 then
		if q.Bots ~= 0 or q.WaitingSince or leftoverUntil then
			changed = true
		end
		bots = 0
		q.WaitingSince = nil
		q.LeftoverUntil = nil
		q.HoldSince = nil
		leftoverUntil = nil
	elseif leftoverUntil then
		bots = BotService.LaunchFill(mode, real, q.Bots)
	else
		local since = q.WaitingSince or now
		q.WaitingSince = since
		bots = BotService.FillCount(mode, real, now - since, q.Bots)
	end
	if bots ~= q.Bots then
		if bots > q.Bots then
			notifyQueued(q, string.format(FILL_NOTICE, bots))
		end
		q.Bots = bots
		changed = true
	end

	if leftoverUntil then
		if q.EndsAt ~= leftoverUntil then
			q.EndsAt = leftoverUntil
			changed = true
		end
		if now >= leftoverUntil and launchScaled(mode, q, now) then
			changed = true
		end
		return changed
	end

	local min = BotService.MinPlayersFor(mode)
	local count = real + q.Bots
	if count < min then
		if q.EndsAt then
			q.EndsAt = nil
			changed = true
		end
		q.HoldSince = nil -- the countdown is gone: its launch's Training wait with it
	else
		local endsAt = q.EndsAt
		if not endsAt then
			endsAt = now + Config.QueueCountdown
			changed = true
		end
		if count >= mode.MaxPlayers then
			endsAt = math.min(endsAt, now + Config.QueueFullCountdown)
		end
		q.EndsAt = endsAt
		if now >= endsAt and launchScaled(mode, q, now) then
			changed = true
		end
	end
	return changed
end

local function update(): boolean
	local now = os.clock()
	local changed = false
	local scaled = scaleQueueOn()
	for _, mode in modes do
		local q = queues[mode.Id]
		if scaled then
			if updateScaled(mode, q, now) then
				changed = true
			end
		else
			q.LeftoverUntil = nil
			q.HoldSince = nil -- A2b: no wait left by a Studio switch write carries into a scaled launch
			if updateQueue(mode, q, now) then
				changed = true
			end
		end
	end
	return changed
end

-- ─── Studio only: C172's stand-ins ─────────────────────────────────────────

-- Queues `bot` (a server bot from BotService.Acquire) for `modeId` in a player's place. It is never sent a remote;
-- the harness keeps it Busy, so the brain loop's orphan release leaves it waiting. False when it cannot queue.
function QueueService._InjectStandIn(bot: any, modeId: string): boolean
	assert(Config.IsStudio, "QueueService._InjectStandIn is Studio only")
	local mode = modeById[modeId]
	if not mode or not Participant.IsPresent(bot) or not Participant.IsBot(bot) then
		return false
	end
	if MatchService.GetMatch(bot) then
		return false
	end
	removeFromQueue(bot)
	standIns[bot] = true
	playerQueue[bot] = modeId
	table.insert(queues[modeId].Players, bot)
	dirty = true
	return true
end

-- Takes every stand-in out of its queue and forgets them all.
function QueueService._ClearStandIns()
	assert(Config.IsStudio, "QueueService._ClearStandIns is Studio only")
	for bot in standIns do
		removeFromQueue(bot)
	end
	table.clear(standIns)
	dirty = true
end

function QueueService.Init(modeList: { any })
	modes = modeList
	for _, mode in modes do
		modeById[mode.Id] = mode
		queues[mode.Id] = { Players = {}, Bots = 0 }
	end

	Net.Get("Queue_Request").OnServerEvent
		:Connect(function(player: Player, action: unknown, modeId: unknown)
			local now = os.clock()
			if now - (lastQueueAction[player] or -math.huge) < QUEUE_ACTION_GAP then
				return
			end
			lastQueueAction[player] = now
			if action == "Join" and type(modeId) == "string" and #modeId <= MODE_ID_MAX_LENGTH then
				QueueService.Join(player, modeId)
			elseif action == "Leave" then
				QueueService.Leave(player)
			elseif action == "LeaveMatch" then
				if MatchService.GetMatch(player) then
					MatchService.LeaveMatch(player)
				end
			elseif action == "Refresh" then
				lobbyRemote:FireClient(player, snapshotFor(player))
			end
		end)

	Players.PlayerRemoving:Connect(function(player)
		removeFromQueue(player)
		lastQueueAction[player] = nil
		dirty = true
	end)

	task.spawn(function()
		local lastBroadcast = 0
		while true do
			task.wait(Config.Match.QueueUpdateInterval)
			local changed = update()
			local now = os.clock()
			-- Countdown numbers tick every second; otherwise refresh slowly.
			if changed or dirty or now - lastBroadcast >= Config.Match.QueueRefreshInterval then
				dirty = false
				lastBroadcast = now
				QueueService.Broadcast()
			end
		end
	end)
end

return QueueService
