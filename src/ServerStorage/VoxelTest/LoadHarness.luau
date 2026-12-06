--!strict
--[[
	LoadHarness (Studio only)
	=========================
	Release 4 Wave A (plans/published-i-am-testing-rippling-moon.md "Wave A", scratchpad r4wa/contract.md): the load
	reading tLoad with its check C174, and the queue check C172, added to BotHarness the way LoopHarness adds C171.
	Loaded by MetaHarness either way: tLoad measures the build the session runs, Config.Scale on or off (its scale
	argument writes the master switch for the run only), and a C172 mark whose switch is off answers "switch off" and
	never counts. Bots are server-simulated, so a reading is the server's CPU, parts and memory, never 50 clients'
	bandwidth.

	Commands (HarnessCall:Invoke(name, args); JSON back):
	  tLoad { mix?, seconds?, player?, refill?, scale?, control?, budgetMs?, background? }
	      raises Config.Bots.MaxBotsPerServer for the run only (the runtime table, as tKnockSweep writes
	      Config.Gameplay rows; put back in a finally step), then starts every match of the mix at once, as
	      BotHarness's start does (BotService.Acquire, then MatchService.Start with Source "harness", the bots on their
	      own brains). LOAD_MIX_DEFAULT is 4 Bed Wars of 8, 2 Sky Wars of 8, 2 Duels and 1 TNT Run of 4: 56
	      participants, the first real player among them in the first match (player = false leaves him in the hub).
	      mix = { { mode = id, matches = n, size = n }, ... } names another. With refill (default true) a match that
	      closes inside the window starts again, so the mix holds its size. It records over seconds (default 120):
	      every server Heartbeat (mean, p95 and worst frame), Stats:GetTotalMemoryUsageMb before, peak and after, the
	      workspace BasePart count before, peak (a running count from DescendantAdded and DescendantRemoving) and
	      after, each arena's build (Start to the end of "Loading": Build, Setup and dress), its start (to Playing),
	      its worst frame while it built and its teardown (MatchService.Close, wrapped for the run), and each
	      Lobby_Snapshot send (QueueService.Broadcast, wrapped for the run). FallService's tick is a local connected
	      in its Init, which no harness can wrap: the reading says so, and after the window replays that tick's floor
	      rays (FallService.floorUnder, copied, over every live body, LOAD_FALL_REPLICA_TICKS times) as an estimate.
	      Then it closes every match it started, releases their bots, and puts every row and wrapper back. scale =
	      true | false writes Config.Scale.Enabled for the run (refused while a match is open or an arena still
	      clears, so no two arena spacings mix). background answers at once; tLoad { read = true } and check C174
	      then show it running, and the reading once it is done.
	      A4 (scratchpad r4wa4/contract.md): control = true is C174's control, the same run with
	      Config.Scale.Build.Enabled written false for it (every arena loads and closes as before A4), kept apart as
	      the last control reading; budgetMs (LOAD_MIN_BUDGET_MS to LOAD_MAX_BUDGET_MS) writes
	      Config.Scale.Build.BudgetMs for the run, to try another budget without an Edit write. Each arena row also
	      times its phases (head, Build, Setup, dress, spawn: the mix's mode functions wrapped for the run), its paced
	      job's CPU by phase, its waits and its longest run (BuildBudget's records), and its close: the call, then the
	      paced clear to its slot's release. The heartbeat counts close frames beside build frames: a frame counts as a
	      build frame while an arena of the run was starting (Loading, Spawning, or its Start not yet back) as it began,
	      and as a close frame while a close of the run was in progress at any time in it, each with one frame after
	      the end (BuildBudget's dispatcher also runs on Heartbeat). StreamingTargetRadius is never read here (a game
	      thread lacks PluginOrOpenCloud): the run sheet reads it plugin-side, and StreamingEnabled too where the
	      reading has no streaming.enabled
	  tLoad { read = true, control? }
	      the last reading, or with control = true the last control reading
	  t172Mark { mark = "Queue9" | "Queue17" | "Queue23" | "DuelsOdd" | "Fill", background = true? }
	      one C172 mark, its control first. Each control runs with Config.Scale.Enabled written false for its run (the
	      build before Wave A on every path), put back in a finally step; the real run needs the switch on as the
	      session has it (ScalePreview).
	        Queue9, Queue17, Queue23  that many stand-ins (server bots that QueueService._InjectStandIn queues in a
	                                  player's place, kept Busy so the orphan release leaves them waiting) join Bed Wars
	                                  at once, with live minimums (override realMinimums) and fill on: each must be in
	                                  a match within 15 s of joining. Today one match launches per countdown and the
	                                  last few wait an 8 s fill and a fresh 10 s countdown, so the control misses it.
	                                  Queue17 and Queue23 (MultiLaunch) also need the first countdown's end to start
	                                  MULTI_FIRST_WAVE full matches ("8+0") in that one update, which today never does
	        DuelsOdd                  three stand-ins join Duels: the odd one out must be in a match with a fill bot
	                                  within 12 s
	        Fill                      BotService.LaunchFill on FILL_ROWS' stubbed pools (activeCountStub, hubCountStub):
	                                  a full pool holding two hub bots still gives a lone player the bot he needs
	                                  (buglist Q1-2), and the last Scale.Bots.Reserve seats go only to the bots a queue
	                                  needs to reach its mode's minimum
	      A queue mark refuses while any match is open (its control's arenas take today's spacing), and each of its runs
	      first takes every real player out of every queue and fails (a recorded error) while a match is open, so its
	      arenas never sit beside another spacing's. It raises MaxBotsPerServer by its stand-ins for its run, closes
	      every match its stand-ins launched once it has finished starting (a match still starting after
	      StartWaitSeconds fails the run's clean-up), releases every bot it made, and takes the stand-ins out of the
	      queue. A queue control counts as failed only when its first match launched: today's path ran, too slowly
	  check C172
	      all five marks passed, each after its control failed. ServerStorage.VoxelTest's QueueMarks counts them, 0-5
	  check C174
	      the last tLoad: at least C174_MIN_PARTICIPANTS in play at once, server Heartbeat p95 at or above
	      C174_P95_HZ, no frame over C174_BUILD_FRAME_MS while an arena started, no frame over C174_CLOSE_FRAME_MS
	      while one closed (and at least one close in the window), run with Config.Scale.Build on (paced), and
	      everything it started closed and cleared again (every Start back within StartWaitSeconds). A4's control: the
	      last control reading ran the same mix with Scale.Build off and failed the build band, as the baseline did;
	      otherwise C174 reads CONTROL BROKEN (or control not run)
	  t175Mark { mark = "EnterQueued" | "QueueFromTraining" | "EnterLoading", background = true? }
	      Release 4 A2b, waiting from Training (scratchpad r4wa2/contract.md): one C175 mark, its control first, with
	      Config.Scale.Enabled written false for it as C172's controls are. The session's player trains, through the
	      functions behind the real remotes (TrainingService.Enter from in front of the gate, TrainingService.SetClass,
	      QueueService.Join), since only a real player in front of the gate can enter and Training's leave releases a
	      bot; one stand-in fills the second Duels seat, so its join starts the full countdown. realMinimums and a
	      fill wait that never runs out keep the lone player waiting until then.
	        EnterQueued        he queues for Duels, enters Training and tries a class; then the stand-in joins
	        QueueFromTraining  he enters Training and tries a class, then queues for Duels; then the stand-in joins
	        EnterLoading       he and the stand-in queue, then he enters Training, whose Build waits
	                           TRAIN_SLOW_BUILD_SECONDS, so the countdown runs out while it loads
	      The real run must have him in his own Training and still queued, then in a queue Duels match within its
	      seconds of the stand-in's join, out of his queue, with his Training closed, its arena gone, nothing of it on
	      him (class, fighter, resources) or in the server (Training arenas, dummies, starts), his profile's
	      attributes and leaderstats unchanged, the class tried (EnterQueued, QueueFromTraining) and, for
	      EnterLoading, his Training past starting before the launch took him. A control counts as failed only with
	      today's rule seen acting: the entry refused as "queued", or his join from Training refused. Each run closes
	      every match it made, releases its stand-in, puts the player back in the hub and every row back (a match still
	      starting after StartWaitSeconds fails the run's clean-up, after the player is back)
	  check C175
	      all three marks passed, each after its control failed. ServerStorage.VoxelTest's TrainMarks counts them, 0-3
	  t176Mark { background = true? }
	      Release 4 A4 (scratchpad r4wa4/contract.md): a close while an arena builds. A TNT Run of bots (its build takes
	      several frames even unpaced) is closed BUILD_CLOSE_FRAMES frames into its build, a Duels probe starts at once,
	      and the run watches until Start returns and the clear ends. The real run (Config.Scale.Build on, as the session
	      has it) must have Start return nil without an error or a [Match], [ArenaDecor] or [BuildBudget] warning, the
	      match stay Closed and out of the list, its slot held (IsClearing) and not given to the probe, and then its
	      folder gone and none of its blocks left. The control (Scale.Build written false for its run) counts as failed
	      only with today's rule seen acting: its Start carried on over the Close (the match Playing again, or its
	      blocks left behind). Each run closes the probe once it has started, takes any block the control left,
	      releases every bot and puts the rows back
	  check C176
	      the mark passed after its control failed
	Nothing here reaches the Edit place: every command runs inside a play session and undoes itself there.
]]

local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Stats = game:GetService("Stats")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local Modes = Server:WaitForChild("Modes")
local BotService = require(Services:WaitForChild("BotService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local BuildBudget = require(Services:WaitForChild("BuildBudget"))
local VoxelService = require(Services:WaitForChild("VoxelService"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Reading = { [string]: any }
type MixRow = { mode: string, matches: number, size: number }
type LoadPlan = {
	mix: { MixRow },
	seconds: number,
	player: boolean,
	refill: boolean,
	scale: boolean?,
	control: boolean, -- A4: C174's control (Config.Scale.Build.Enabled false for the run)
	budgetMs: number?, -- A4: Config.Scale.Build.BudgetMs for the run
}
-- One match a tLoad started (a refill is a new one).
type Arena = {
	Row: MixRow,
	Refill: boolean,
	First: any, -- its first participant: MatchService.GetMatch(First) is the match while Start builds it
	Members: { any },
	Match: any,
	SpawnedAt: number,
	BuiltAt: number?,
	ReturnedAt: number?,
	Failed: boolean,
	Error: string?,
	Loading: boolean,
	Starting: boolean, -- A4: until the frame that sees its Start back (Loading, Spawning and Playing's transition)
	WorstBuildFrame: number,
	CloseSeconds: number?,
	Parts: number?,
	Replaced: boolean,
	-- A4: its phases (os.clock() marks from the mix's wrapped mode functions), BuildBudget's records of its paced
	-- Start and close, and its close in the window (the call, then a paced clear until its slot is released).
	BuildIn: number?,
	BuildOut: number?,
	SetupIn: number?,
	SetupOut: number?,
	SpawnIn: number?,
	StartJob: Reading?,
	CloseJob: Reading?,
	CloseCalledAt: number?,
	Clearing: boolean,
}
type LoadRun = {
	Plan: LoadPlan,
	Arenas: { Arena },
	ByMatch: { [any]: Arena },
	Refills: number,
	Shortfalls: number,
}
type Recorder = {
	Running: boolean,
	Frames: { number },
	BuildFrames: number,
	BuildWorst: number,
	BuildTail: boolean, -- A4: count the next frame as a build frame too (a start ended in this one)
	CloseFrames: number, -- A4: the close band
	CloseWorst: number,
	Closing: number, -- closes of the run in progress (a paced one until its slot is released)
	CloseTouched: boolean, -- a close of the run was in progress at some time in the frame now running
	Parts: number,
	PartsPeak: number,
	MemoryPeak: number,
	InPlayPeak: number,
	BotsPeak: number,
	Broadcasts: { number },
	BroadcastPlayers: number,
	Connections: { RBXScriptConnection },
}
-- A4: a mode function the run wrapped, to put back.
type Wrapped = { mode: any, key: string, original: any }
type QueueCase = { mode: string, entries: number, within: number, oddBot: boolean, multi: boolean }
type FillRow =
	{ name: string, mode: string, real: number, free: number, hub: number, expect: number }

-- ─── Bands and rows: the plan's Wave A verification; Studio tuning moves them here ──────────────────

local LOAD_DEFAULT_SECONDS = 120
local LOAD_MIN_SECONDS = 10
local LOAD_MAX_SECONDS = 600
local LOAD_MAX_PARTICIPANTS = 80 -- a mix past this is refused (the place's Max Players is 60)
local LOAD_MAX_MATCHES = 16
local LOAD_MAX_MATCHES_PER_ROW = 8
local LOAD_CEILING_SLACK = 8 -- bot seats over the mix: a refill's bots, before the closed match's are released
local LOAD_SAMPLE_SECONDS = 1 -- memory, participants in play and bots, this often
local LOAD_POLL_SECONDS = 0.25 -- the refill watch
local LOAD_SETTLE_SECONDS = 5 -- after the close: bots gone, then the memory and part readings
local LOAD_FALL_REPLICA_TICKS = 20
local LOAD_HEARTBEAT_HZ = 60 -- the server's Heartbeat cap, only for the frame buffer's size
local LOAD_MAX_FRAMES = LOAD_MAX_SECONDS * LOAD_HEARTBEAT_HZ * 2 -- frames kept: twice the cap, never unbounded
local LOAD_PERCENTILE = 0.95
local MS_PER_SECOND = 1000
local ROUND_TO = 100 -- readings keep two decimals
local LOAD_MIX_DEFAULT: { MixRow } = {
	{ mode = "BedWars", matches = 4, size = 8 },
	{ mode = "SkyWars", matches = 2, size = 8 },
	{ mode = "Duels", matches = 2, size = 2 },
	{ mode = "TNTRun", matches = 1, size = 4 }, -- Config.Bots.FillTo's TNT Run: a bot-filled live match
}
local LOAD_MODES: { [string]: boolean } = {
	BedWars = true,
	SkyWars = true,
	Duels = true,
	TNTRun = true,
	Spleef = true,
	MurderMystery = true,
}
-- C174 (the plan's Wave A verification): Heartbeat p95 at or above 55 Hz, no frame over 50 ms while arenas build.
local C174_P95_HZ = 55
local C174_BUILD_FRAME_MS = 50
local C174_MIN_PARTICIPANTS = 50
-- A4: no frame over this while an arena of the run closes (its call, and a paced clear until the slot is free).
local C174_CLOSE_FRAME_MS = 50
local C174_MIN_CLOSE_FRAMES = 1 -- the close band must have seen a close
-- A4: tLoad's budgetMs, the range a run may try (Config.Scale.Build.BudgetMs is 4).
local LOAD_MIN_BUDGET_MS = 0.5
local LOAD_MAX_BUDGET_MS = 50
local JOB_START = "Start" -- BuildBudget's kinds, as MatchService begins them
local JOB_CLOSE = "Close"
-- C176 (A4, a close while an arena builds). TNT Run's build yields even unpaced (VoxelService.Fill's 400-block
-- counter inside each layer), so today's path is still loading when the close lands too.
local CHECK_BUILD_CLOSE = "C176"
local BUILD_CLOSE_BUSY = "t176Mark"
local BUILD_CLOSE_MODE = "TNTRun"
local BUILD_CLOSE_SIZE = 4
local BUILD_CLOSE_PROBE_MODE = "Duels"
local BUILD_CLOSE_PROBE_SIZE = 2
local BUILD_CLOSE_FRAMES = 1 -- frames into its build before the close (today's TNT Run build spans about four)
local BUILD_CLOSE_CLEAR_WAIT = 10 -- seconds for the closed arena's clear
local BUILD_CLOSE_WARN_TAGS = { "[Match]", "[ArenaDecor]", "[BuildBudget]" }
local STREAMING_NOTE = "StreamingTargetRadius is not read here (a game thread lacks PluginOrOpenCloud): the run sheet "
	.. "reads it plugin-side, and StreamingEnabled too when this row has no enabled"

-- C172. within: seconds from joining to a match (the plan: 15 s for Bed Wars, 12 s for the odd Duels player).
local QUEUE_CASES: { [string]: QueueCase } = {
	Queue9 = { mode = "BedWars", entries = 9, within = 15, oddBot = false, multi = false },
	Queue17 = { mode = "BedWars", entries = 17, within = 15, oddBot = false, multi = true },
	Queue23 = { mode = "BedWars", entries = 23, within = 15, oddBot = false, multi = true },
	DuelsOdd = { mode = "Duels", entries = 3, within = 12, oddBot = true, multi = false },
}
local C172_OBSERVE_SLACK = 1 -- seconds watched past `within`, so a late launch shows as late, not missing
local MULTI_FIRST_WAVE = 2 -- MultiLaunch: full matches the first countdown's end must start in that one update
local MULTI_WAVE_SLACK = Config.Match.QueueUpdateInterval / 2 -- one update's launches read within a frame
local QUEUE_SETTLE_SECONDS = 2 * Config.Match.QueueUpdateInterval -- the queue forgets a run before the next
--[[
	Fill rows: LaunchFill (waited past every fill wait) for `real` players with `free` seats left in the pool before
	the hub bots' credit and `hub` of the active bots walking the hub. The expects hold for Scale.Bots.Reserve 2 to
	13, FillTo BedWars 4 and MurderMystery 5, MinPlayers 2 and 3, and MaxBotsPerMatch 3 or more. The control column
	is today's: hubSeats 0 (the lone player stranded), reserve 3 (FillTo's top-up out of the last seats).
]]
local FILL_ROWS: { FillRow } = {
	{ name = "hubSeats", mode = "BedWars", real = 1, free = 0, hub = 2, expect = 1 },
	{ name = "reserve", mode = "BedWars", real = 1, free = 3, hub = 0, expect = 1 },
	{ name = "needed", mode = "MurderMystery", real = 1, free = 2, hub = 0, expect = 2 },
	{
		name = "open",
		mode = "BedWars",
		real = 1,
		free = Config.Bots.MaxBotsPerServer,
		hub = 0,
		expect = 3,
	},
}
-- C175 (Release 4 A2b, waiting from Training). The player and one stand-in queue for Duels, whose two seats the
-- stand-in's join fills (QueueFullCountdown). within: seconds from that join to the player in his match.
local TRAIN_ENTER_QUEUED = "EnterQueued"
local TRAIN_QUEUE_FROM = "QueueFromTraining"
local TRAIN_ENTER_LOADING = "EnterLoading"
local TRAIN_MODE = "Duels"
local TRAIN_WITHIN = 8 -- QueueFullCountdown 4, the update that ends it, and slack
local TRAIN_SLOW_BUILD_SECONDS = 5 -- EnterLoading: past the countdown, and well inside Scale.Queue.TrainingHoldSeconds
-- EnterLoading: seconds from the stand-in's join by which an update has found the full countdown run out (the update
-- that starts it, QueueFullCountdown, the update that ends it). A Training still starting then was held.
local TRAIN_COUNTDOWN_END = Config.QueueFullCountdown + 2 * Config.Match.QueueUpdateInterval
local TRAIN_ENTER_WAIT = 10 -- seconds for an entry's arena to be Playing with him alive in it
local TRAIN_CLOSE_WAIT = 3 -- seconds for the arena he left to close and its dummies to go
local TRAIN_OBSERVE_SLACK = 1 -- seconds watched past `within`, so a late launch shows as late, not missing
local TRAIN_GAP_SLACK = 0.1 -- seconds past a Config.Meta.Remote.Gaps row, so a refusal is never the rate limit's
local TRAIN_NO_FILL_SECONDS = math.huge -- the runs' fillAfter: a lone queued player gets no bot, so no countdown
local ENTER_REMOTE = "Training_Enter" -- TrainingService.Debug's refusal rows, by remote
local QUEUED_REASON = "queued"
local GATE_ANCHOR = "GatePromptAnchor" -- TrainingService's prompt part in the gate model
local GATE_STAND_STUDS = 8 -- in front of the gate, inside Gate.PromptRange
local GATE_STAND_LIFT = 0.5
local EQUIPPED_CLASS = "EquippedClass"
-- What the saved profile shows on the player (StatsService's attributes), with the leaderstats beside them.
local PROFILE_ATTRIBUTES = { "HubGold", "Gems", "AccountLevel", "AccountXp", EQUIPPED_CLASS }

local CHECK_QUEUE = "C172"
local CHECK_LOAD = "C174"
local MARK_ATTRIBUTE = "QueueMarks" -- on ServerStorage.VoxelTest: the C172 marks passed
local FILL = "Fill"
local MARK_NAMES = { "Queue9", "Queue17", "Queue23", "DuelsOdd", FILL }
local CHECK_TRAIN = "C175"
local TRAIN_MARK_ATTRIBUTE = "TrainMarks" -- on ServerStorage.VoxelTest: the C175 marks passed
local TRAIN_MARK_NAMES = { TRAIN_ENTER_QUEUED, TRAIN_QUEUE_FROM, TRAIN_ENTER_LOADING }
local LOAD_BUSY = "tLoad"
local HARNESS_SOURCE = "harness" -- every match tLoad starts is a harness match, as BotHarness's start makes one
local QUEUE_SOURCE = "queue" -- MatchService's Source for a match a queue launched
local LOADING = "Loading"
local SPAWNING = "Spawning"
local PLAYING = "Playing"
local CLOSED = "Closed"
-- FallService.floorUnder's footprint, copied for the replica: the centre and four points out along X and Z.
local FOOTPRINT = { Vector3.zero, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

local HARNESS = Config.Bots.Harness
local BOTS = Config.Bots -- the table itself: tLoad and the queue marks write MaxBotsPerServer for their run
local SCALE = Config.Scale -- the table itself: the controls write Enabled for their run
local BUILD = Config.Scale.Build -- the table itself: tLoad's control writes Enabled, and its budgetMs BudgetMs, for its run
local TRAINING = Config.Training
local GAPS = Config.Meta.Remote.Gaps
local RESOURCES = Config.Meta.MatchHud.Resources -- Training fills these to Training.Resources

local LoadHarness = {}

local handlers: { [string]: Handler } = {}
local results: { [string]: Mark } = {}
local runs: { [string]: Reading } = {} -- each mark's control and real rows, for its answer
local trainResults: { [string]: Mark } = {} -- C175's, as results and runs are C172's
local trainRuns: { [string]: Reading } = {}
local found: { [string]: any } = {}
local busy: string? = nil
local lastLoad: Reading? = nil
local lastControl: Reading? = nil -- A4: the last tLoad { control = true }
local buildCloseResult: Mark? = nil -- A4: C176's mark, and its control and real rows
local buildCloseRuns: Reading? = nil
local lastEnterAt = -math.huge -- this harness's last TrainingService.Enter (Training_Enter's rate gap)
local markBaseline: () -> () = function() end
local initialized = false

-- ─── The predicates, read at each use ─────────────────────────────────────

local function scaleQueueOn(): boolean
	return SCALE.Enabled and SCALE.Queue.Enabled
end

local function markOn(name: string): boolean
	if name == FILL then
		return SCALE.Enabled and SCALE.Bots.Enabled
	end
	local case = QUEUE_CASES[name]
	return case ~= nil and scaleQueueOn() and (not case.multi or SCALE.Queue.MultiLaunch)
end

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function firstPlayer(): Player?
	return Players:GetPlayers()[1]
end

-- A mode module, found at its first use and never waited for: a missing one fails its run, not MetaHarness's Init.
local function lazy(parent: Instance, name: string): any
	local known = found[name]
	if known then
		return known
	end
	local module = parent:FindFirstChild(name)
	assert(
		module and module:IsA("ModuleScript"),
		"LoadHarness needs " .. parent:GetFullName() .. "." .. name
	)
	local loaded = require(module :: ModuleScript) :: any
	found[name] = loaded
	return loaded
end

local function modeOf(id: string): any
	local mode = lazy(Modes, id)
	assert(type(mode) == "table" and mode.Id == id, "Modes." .. id .. " is not that mode")
	return mode
end

local function round(n: number): number
	return math.round(n * ROUND_TO) / ROUND_TO
end

local function ms(seconds: number?): number?
	return if seconds then round(seconds * MS_PER_SECOND) else nil
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(LOAD_POLL_SECONDS)
	end
	return test()
end

-- As waitFor, a frame at a time.
local function waitFrames(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		RunService.Heartbeat:Wait()
	end
	return test()
end

-- A4: true once no paced close is still clearing a slot (MatchService.PendingClears), within `seconds`.
local function clearsDone(seconds: number): boolean
	return waitFor(seconds, function(): boolean
		return MatchService.PendingClears() == 0
	end)
end

-- The bots MaxBotsPerServer counts (BotService's pooledCount): every active bot but Training's dummies.
local function pooled(): number
	local n = 0
	for _, bot in Participant.ActiveBots() do
		if not bot.Training then
			n += 1
		end
	end
	return n
end

local function partCount(): number
	local n = 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

local function mean(values: { number }): number?
	if #values == 0 then
		return nil
	end
	local total = 0
	for _, v in values do
		total += v
	end
	return total / #values
end

local function percentile(values: { number }, p: number): number?
	if #values == 0 then
		return nil
	end
	local sorted = table.clone(values)
	table.sort(sorted)
	return sorted[math.clamp(math.ceil(p * #sorted), 1, #sorted)]
end

local function worst(values: { number }): number?
	local top: number? = nil
	for _, v in values do
		if top == nil or v > top then
			top = v
		end
	end
	return top
end

local function hz(seconds: number?): number?
	return if seconds and seconds > 0 then round(1 / seconds) else nil
end

-- Until the player stands in the hub, on a new body when `was` names the one he had in a match.
local function awaitLobby(p: Player, was: Model?): boolean
	return waitFor(
		HARNESS.LobbyWaitSeconds + Config.Character.LobbyRespawnDelay,
		function(): boolean
			return MatchService.GetMatch(p) == nil
				and Participant.Humanoid(p) ~= nil
				and (was == nil or p.Character ~= was)
		end
	)
end

-- The player out of his queue and his match, back in the hub.
local function toLobby(p: Player): boolean
	QueueService.Leave(p)
	if MatchService.GetMatch(p) then
		local was = p.Character
		MatchService.LeaveMatch(p)
		return awaitLobby(p, was)
	end
	return awaitLobby(p, nil)
end

-- ─── tLoad: the mix ────────────────────────────────────────────────────────

local function defaultMix(): { MixRow }
	local rows: { MixRow } = {}
	for _, row in LOAD_MIX_DEFAULT do
		table.insert(rows, table.clone(row))
	end
	return rows
end

local function wholeNumber(value: any, low: number, high: number): number?
	local n = tonumber(value)
	if n == nil or n ~= math.floor(n) or n < low or n > high then
		return nil
	end
	return n
end

local function parseMix(value: any): ({ MixRow }?, string?)
	if value == nil then
		return defaultMix(), nil
	end
	if type(value) ~= "table" then
		return nil, "mix is a list of { mode, matches, size }"
	end
	local rows: { MixRow } = {}
	local participants, matches = 0, 0
	for _, row in value do
		if type(row) ~= "table" or type(row.mode) ~= "string" or not LOAD_MODES[row.mode] then
			return nil,
				"each mix row names a mode: BedWars, SkyWars, Duels, TNTRun, Spleef or MurderMystery"
		end
		local mode = modeOf(row.mode)
		local count = wholeNumber(row.matches, 1, LOAD_MAX_MATCHES_PER_ROW)
		local size = wholeNumber(row.size, 1, mode.MaxPlayers)
		if not count or not size then
			return nil,
				string.format(
					"%s: matches is 1 to %d and size 1 to its MaxPlayers %d",
					row.mode,
					LOAD_MAX_MATCHES_PER_ROW,
					mode.MaxPlayers
				)
		end
		table.insert(rows, { mode = row.mode, matches = count, size = size })
		participants += count * size
		matches += count
	end
	if #rows == 0 then
		return nil, "mix has no rows"
	end
	if participants > LOAD_MAX_PARTICIPANTS or matches > LOAD_MAX_MATCHES then
		return nil,
			string.format(
				"%d participants in %d matches: at most %d in %d",
				participants,
				matches,
				LOAD_MAX_PARTICIPANTS,
				LOAD_MAX_MATCHES
			)
	end
	return rows, nil
end

local function mixTotals(mix: { MixRow }): (number, number)
	local participants, matches = 0, 0
	for _, row in mix do
		participants += row.matches * row.size
		matches += row.matches
	end
	return participants, matches
end

-- ─── tLoad: the recorder ───────────────────────────────────────────────────

local function newRecorder(): Recorder
	return {
		Running = false,
		Frames = {},
		BuildFrames = 0,
		BuildWorst = 0,
		BuildTail = false,
		CloseFrames = 0,
		CloseWorst = 0,
		Closing = 0,
		CloseTouched = false,
		Parts = 0,
		PartsPeak = 0,
		MemoryPeak = 0,
		InPlayPeak = 0,
		BotsPeak = 0,
		Broadcasts = {},
		BroadcastPlayers = 0,
		Connections = {},
	}
end

-- One Heartbeat: the frame, each arena still starting and each close still clearing. A frame counts toward the build
-- band when an arena was starting as the frame began (A4: Loading, Spawning, or its Start not yet back, so a paced
-- spawn phase counts too); an arena's first frame is the one its Start began in (Start runs to its first yield inside
-- the task.spawn that calls it). A frame counts toward the close band when a close of the run was in progress at any
-- time in it (the Close wrap marks the frame it is called in). Each band takes one frame more after its last start or
-- close ends, since BuildBudget's dispatcher also runs on Heartbeat and its last work for one can land after this
-- handler saw it end. An arena's buildMs still ends at its first frame past Loading.
local function onFrame(rec: Recorder, run: LoadRun, dt: number)
	if #rec.Frames < LOAD_MAX_FRAMES then
		table.insert(rec.Frames, dt)
	end
	local now = os.clock()
	local building = rec.BuildTail
	rec.BuildTail = false
	for _, a in run.Arenas do
		if a.Starting then
			building = true
			if dt > a.WorstBuildFrame then
				a.WorstBuildFrame = dt
			end
			local current = a.Match or MatchService.GetMatch(a.First)
			if current then
				a.Match = current
				run.ByMatch[current] = a
			end
			if
				a.Loading and (a.ReturnedAt ~= nil or (current ~= nil and current.State ~= LOADING))
			then
				a.Loading = false
				a.BuiltAt = now
			end
			if a.ReturnedAt ~= nil then
				a.Starting = false
				rec.BuildTail = true
			end
		end
	end
	if building then
		rec.BuildFrames += 1
		if dt > rec.BuildWorst then
			rec.BuildWorst = dt
		end
	end
	local closing = rec.CloseTouched
	local cleared = false
	for _, a in run.Arenas do
		if a.Clearing and not MatchService.IsClearing(a.Match) then
			a.Clearing = false
			rec.Closing -= 1
			cleared = true
		end
	end
	if closing then
		rec.CloseFrames += 1
		if dt > rec.CloseWorst then
			rec.CloseWorst = dt
		end
	end
	rec.CloseTouched = rec.Closing > 0 or cleared
end

-- Participants in play (in a Playing match of this run and not eliminated), active bots and memory, once.
local function sample(rec: Recorder, run: LoadRun)
	local memory = Stats:GetTotalMemoryUsageMb()
	if memory > rec.MemoryPeak then
		rec.MemoryPeak = memory
	end
	local inPlay = 0
	for _, a in run.Arenas do
		local current = a.Match
		if current and current.State == PLAYING then
			inPlay += #current:Remaining()
		end
	end
	if inPlay > rec.InPlayPeak then
		rec.InPlayPeak = inPlay
	end
	local bots = pooled()
	if bots > rec.BotsPeak then
		rec.BotsPeak = bots
	end
end

local function startRecorder(rec: Recorder, run: LoadRun)
	rec.Running = true
	rec.Parts = partCount()
	rec.PartsPeak = rec.Parts
	table.insert(
		rec.Connections,
		RunService.Heartbeat:Connect(function(dt: number)
			onFrame(rec, run, dt)
		end)
	)
	table.insert(
		rec.Connections,
		workspace.DescendantAdded:Connect(function(d: Instance)
			if d:IsA("BasePart") then
				rec.Parts += 1
				if rec.Parts > rec.PartsPeak then
					rec.PartsPeak = rec.Parts
				end
			end
		end)
	)
	table.insert(
		rec.Connections,
		workspace.DescendantRemoving:Connect(function(d: Instance)
			if d:IsA("BasePart") then
				rec.Parts -= 1
			end
		end)
	)
	task.spawn(function()
		while rec.Running do
			sample(rec, run)
			task.wait(LOAD_SAMPLE_SECONDS)
		end
	end)
end

-- Idempotent: every listener off and the sampler told to stop.
local function stopRecorder(rec: Recorder)
	rec.Running = false
	for _, connection in rec.Connections do
		connection:Disconnect()
	end
	table.clear(rec.Connections)
end

-- ─── tLoad: arenas ─────────────────────────────────────────────────────────

-- One match of `row`, started at once as BotHarness's start does: its bots acquired here, Start in its own thread.
-- Nil when the pool is short (its bots go straight back).
local function startArena(run: LoadRun, row: MixRow, player: Player?, refill: boolean): Arena?
	local mode = modeOf(row.mode)
	local botCount = row.size - (if player then 1 else 0)
	local bots = BotService.Acquire(botCount, mode.Id)
	if #bots < botCount then
		for _, bot in bots do
			BotService.Release(bot)
		end
		run.Shortfalls += 1
		return nil
	end
	local members: { any } = {}
	if player then
		table.insert(members, player)
	end
	for _, bot in bots do
		table.insert(members, bot)
	end
	if #members == 0 then
		return nil
	end
	local arena: Arena = {
		Row = row,
		Refill = refill,
		First = members[1],
		Members = members,
		Match = nil,
		SpawnedAt = os.clock(),
		BuiltAt = nil,
		ReturnedAt = nil,
		Failed = false,
		Error = nil,
		Loading = true,
		Starting = true,
		WorstBuildFrame = 0,
		CloseSeconds = nil,
		Parts = nil,
		Replaced = false,
		BuildIn = nil,
		BuildOut = nil,
		SetupIn = nil,
		SetupOut = nil,
		SpawnIn = nil,
		StartJob = nil,
		CloseJob = nil,
		CloseCalledAt = nil,
		Clearing = false,
	}
	table.insert(run.Arenas, arena)
	task.spawn(function()
		local ok, started = pcall(MatchService.Start, mode, members, { Source = HARNESS_SOURCE })
		arena.ReturnedAt = os.clock()
		if ok and started then
			arena.Match = started
			run.ByMatch[started] = arena
		else
			arena.Failed = true
			arena.Error = if ok then "the build failed" else tostring(started)
		end
	end)
	return arena
end

-- The window's refills: a match of this run that played and closed starts again, bots only.
local function refill(run: LoadRun)
	for _, a in table.clone(run.Arenas) do
		local current = a.Match
		if
			not a.Replaced
			and not a.Failed
			and a.ReturnedAt ~= nil
			and current ~= nil
			and current.State == CLOSED
		then
			if startArena(run, a.Row, nil, true) then
				a.Replaced = true
				run.Refills += 1
			end
		end
	end
end

-- Every match of the run closed once its Start returned (Start carries on over a Close), and every bot it made
-- released. True when every Start returned within StartWaitSeconds and nothing of the run is left (A4: every paced
-- clear done, its slot free).
local function closeRun(run: LoadRun): boolean
	local allReturned = waitFor(HARNESS.StartWaitSeconds, function(): boolean
		for _, a in run.Arenas do
			if a.ReturnedAt == nil then
				return false
			end
		end
		return true
	end)
	for _, a in run.Arenas do
		local current = a.Match or MatchService.GetMatch(a.First)
		a.Match = current
		if current and current.State ~= CLOSED then
			pcall(MatchService.Close, current)
		end
	end
	for _, a in run.Arenas do
		for _, member in a.Members do
			if Participant.IsBot(member) then
				BotService.Release(member)
			end
		end
	end
	local settled = waitFor(LOAD_SETTLE_SECONDS, function(): boolean
		for _, a in run.Arenas do
			local current = a.Match
			if current and current.State ~= CLOSED then
				return false
			end
			for _, member in a.Members do
				if Participant.IsBot(member) and Participant.IsPresent(member) then
					return false
				end
			end
		end
		return true
	end)
	-- A4: every paced clear the closes started, done (their parts gone, their slots free), within StartWaitSeconds.
	local cleared = clearsDone(HARNESS.StartWaitSeconds)
	-- A Start still running after StartWaitSeconds carries on into its closed arena: that is not a clean close.
	return allReturned and settled and cleared
end

local function arenaParts(a: Arena): number?
	local current = a.Match
	if not current or current.State == CLOSED then
		return nil
	end
	local n = 0
	for _, d in current.Arena.Folder:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

-- ─── tLoad: FallService's rays, replayed ──────────────────────────────────

-- One tick's floor rays as FallService.floorUnder casts them, over every live body in a playing match. Its track
-- bookkeeping, pcalls and landings are not copied, so this is the rays' cost, not FallService's own time.
local function fallReplicaTick(params: RaycastParams): (number, number)
	local rows = Config.Gameplay.Fall
	local started = os.clock()
	params.FilterDescendantsInstances = Participant.AllCharacters()
	local bodies = 0
	local down = Vector3.new(0, -(rows.RayUpStuds + rows.RayDownStuds), 0)
	for _, current in MatchService.ListMatches() do
		if current.State == PLAYING then
			for _, p in current.Players do
				local root = Participant.Root(p)
				local feet = CharacterRig.FeetY(Participant.Character(p))
				if current:IsAlive(p) and root and feet then
					bodies += 1
					local centre =
						Vector3.new(root.Position.X, feet + rows.RayUpStuds, root.Position.Z)
					for _, offset in FOOTPRINT do
						local side = offset * rows.FootprintStuds
						if
							offset == Vector3.zero
							or workspace:Raycast(centre, side, params) == nil
						then
							workspace:Raycast(centre + side, down, params)
						end
					end
				end
			end
		end
	end
	return os.clock() - started, bodies
end

local function fallReplica(): Reading
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local times: { number } = {}
	local bodies = 0
	for _ = 1, LOAD_FALL_REPLICA_TICKS do
		RunService.Heartbeat:Wait()
		local seconds, n = fallReplicaTick(params)
		table.insert(times, seconds)
		bodies = math.max(bodies, n)
	end
	return {
		ticks = #times,
		bodies = bodies,
		meanMs = ms(mean(times)),
		worstMs = ms(worst(times)),
	}
end

-- ─── tLoad: the run ────────────────────────────────────────────────────────

-- A4: seconds between two marks, or nil when either is missing.
local function span(from: number?, to: number?): number?
	if from and to then
		return to - from
	end
	return nil
end

-- A4: an arena's phases, wall clock from the wrapped mode functions' marks: head (Start's call to Build), Build,
-- Setup, dress (Build or Setup's end to the first spawn: StartTeamCount and Dress) and spawn (the first spawn to
-- Start's return: the spawns and Playing's transition).
local function phasesOf(a: Arena): { [string]: number? }
	return {
		head = span(a.SpawnedAt, a.BuildIn),
		build = span(a.BuildIn, a.BuildOut),
		setup = span(a.SetupIn, a.SetupOut),
		dress = span(a.SetupOut or a.BuildOut, a.SpawnIn),
		spawn = span(a.SpawnIn, a.ReturnedAt),
	}
end

local PHASE_NAMES = { "head", "build", "setup", "dress", "spawn" }

-- A4: a BuildBudget record as a reading (its tag, the match itself, stays out of the JSON).
local function jobRow(record: BuildBudget.Record): Reading
	local cpu = 0
	for _, value in record.cpuMs do
		cpu += value
	end
	return {
		cancelled = record.cancelled,
		units = record.units,
		slices = record.slices,
		waits = record.waits,
		wallMs = record.wallMs,
		cpuMs = round(cpu),
		maxRunMs = record.maxRunMs,
		cpuByPhaseMs = record.cpuMs,
		wallByPhaseMs = record.phaseMs,
	}
end

local function arenaRow(a: Arena): Reading
	local builtAt, returnedAt = a.BuiltAt, a.ReturnedAt
	local phases: Reading = {}
	for name, seconds in phasesOf(a) do
		phases[name .. "Ms"] = ms(seconds)
	end
	return {
		mode = a.Row.mode,
		size = #a.Members,
		refill = a.Refill,
		buildMs = ms(if builtAt then builtAt - a.SpawnedAt else nil),
		startMs = ms(if returnedAt then returnedAt - a.SpawnedAt else nil),
		worstBuildFrameMs = ms(a.WorstBuildFrame),
		closeMs = ms(a.CloseSeconds),
		parts = a.Parts,
		failed = a.Failed,
		error = a.Error,
		phases = phases,
		job = a.StartJob,
		clear = a.CloseJob,
	}
end

local function spreadOf(values: { number }): Reading
	return {
		count = #values,
		meanMs = ms(mean(values)),
		worstMs = ms(worst(values)),
	}
end

-- A4: as spreadOf, for values already in milliseconds.
local function spreadMs(values: { number }): Reading
	local m, w = mean(values), worst(values)
	return {
		count = #values,
		meanMs = if m then round(m) else nil,
		worstMs = if w then round(w) else nil,
	}
end

-- A4: the run's arena of `match`. Known once a frame or its Start's return has seen it; while Start builds it, it is
-- the starting arena whose first participant MatchService already puts in that match.
local function phaseArena(run: LoadRun, match: any): Arena?
	local known = run.ByMatch[match]
	if known then
		return known
	end
	for _, a in run.Arenas do
		if a.Starting and a.Match == nil and MatchService.GetMatch(a.First) == match then
			return a
		end
	end
	return nil
end

-- A4: the mix's modes get Build, Setup, SpawnAll and Respawn wrapped for the run (Start calls each through the mode
-- table), so each arena's phases get marks; each wrap goes into `wrapped` as it is made, for unwrapModes.
local function wrapModes(run: LoadRun, plan: LoadPlan, wrapped: { Wrapped })
	local function wrap(mode: any, key: string, mark: (Arena, any, boolean) -> ())
		local original = mode[key]
		if type(original) ~= "function" then
			return
		end
		table.insert(wrapped, { mode = mode, key = key, original = original })
		mode[key] = function(match: any, ...: any)
			local a = phaseArena(run, match)
			if a then
				mark(a, match, false)
			end
			original(match, ...)
			if a then
				mark(a, match, true)
			end
		end
	end
	local seen: { [string]: boolean } = {}
	for _, row in plan.mix do
		if not seen[row.mode] then
			seen[row.mode] = true
			local mode = modeOf(row.mode)
			wrap(mode, "Build", function(a: Arena, _match: any, done: boolean)
				if done then
					a.BuildOut = os.clock()
				elseif a.BuildIn == nil then
					a.BuildIn = os.clock()
				end
			end)
			wrap(mode, "Setup", function(a: Arena, _match: any, done: boolean)
				if done then
					a.SetupOut = os.clock()
				elseif a.SetupIn == nil then
					a.SetupIn = os.clock()
				end
			end)
			wrap(mode, "SpawnAll", function(a: Arena, _match: any, done: boolean)
				if not done and a.SpawnIn == nil then
					a.SpawnIn = os.clock()
				end
			end)
			wrap(mode, "Respawn", function(a: Arena, match: any, done: boolean)
				if not done and a.SpawnIn == nil and match.State == SPAWNING then
					a.SpawnIn = os.clock()
				end
			end)
		end
	end
end

local function unwrapModes(wrapped: { Wrapped })
	for i = #wrapped, 1, -1 do
		local w = wrapped[i]
		w.mode[w.key] = w.original
	end
	table.clear(wrapped)
end

-- A4: BuildBudget's counters over the run (peakWaiting is the server's own high-water mark).
local function budgetDiff(before: { [string]: number }, after: { [string]: number }): Reading
	local out: Reading = {}
	for key, value in after do
		if key == "active" or key == "waiting" or key == "peakWaiting" then
			out[key] = value
		else
			out[key] = value - (before[key] or 0)
		end
	end
	return out
end

local function runLoad(plan: LoadPlan): Reading
	local reading: Reading = { ok = false, plan = { mix = plan.mix, seconds = plan.seconds } }
	local run: LoadRun = { Plan = plan, Arenas = {}, ByMatch = {}, Refills = 0, Shortfalls = 0 }
	local rec = newRecorder()
	local savedCeiling = BOTS.MaxBotsPerServer
	local savedScale = SCALE.Enabled
	local savedBuild = BUILD.Enabled
	local savedBudget = BUILD.BudgetMs
	-- The two wraps go through these: each times its call and passes it through, and both go back in the finally step.
	local queueModule: any = QueueService
	local matchModule: any = MatchService
	local savedBroadcast = QueueService.Broadcast
	local savedClose = MatchService.Close
	local wrapped: { Wrapped } = {}
	local statsBefore = BuildBudget.Stats()
	local pacedRun: boolean? = nil
	local runBudget: number? = nil
	local p: Player? = nil
	local partsEnd: number? = nil
	local replica: Reading? = nil
	local before: Reading = {}
	local ran, err = pcall(function()
		if plan.player then
			p = firstPlayer()
			local who = p
			if who then
				assert(toLobby(who), "the player did not come back to the hub")
			end
		end
		if plan.scale ~= nil and plan.scale ~= SCALE.Enabled then
			assert(
				#MatchService.ListMatches() == 0,
				"a match is open: scale changes the arena spacing, so close every match first"
			)
			assert(
				clearsDone(LOAD_SETTLE_SECONDS),
				"an arena is still clearing: scale changes the arena spacing, so let it clear first"
			)
			SCALE.Enabled = plan.scale
		end
		-- A4: C174's control loads and closes every arena as before A4; budgetMs tries another budget. Both are read by
		-- MatchService at each Start, so every match of the run keeps them.
		if plan.control then
			BUILD.Enabled = false
		end
		local budget = plan.budgetMs
		if budget then
			BUILD.BudgetMs = budget
		end
		pacedRun = BuildBudget.On()
		runBudget = BUILD.BudgetMs
		wrapModes(run, plan, wrapped)
		BuildBudget._SetObserver(function(record: BuildBudget.Record)
			local a = phaseArena(run, record.tag)
			if a and record.kind == JOB_START then
				a.StartJob = jobRow(record)
			elseif a and record.kind == JOB_CLOSE then
				a.CloseJob = jobRow(record)
			end
		end)
		local participants, matchCount = mixTotals(plan.mix)
		local botsNeeded = participants - (if p then 1 else 0)
		before = {
			memoryMb = round(Stats:GetTotalMemoryUsageMb()),
			bots = pooled(),
			matches = #MatchService.ListMatches(),
		}
		BOTS.MaxBotsPerServer =
			math.max(savedCeiling, before.bots + botsNeeded + LOAD_CEILING_SLACK)
		reading.ceiling = { saved = savedCeiling, run = BOTS.MaxBotsPerServer }
		reading.planned = { participants = participants, matches = matchCount }
		queueModule.Broadcast = function()
			local t0 = os.clock()
			savedBroadcast()
			if rec.Running then
				table.insert(rec.Broadcasts, os.clock() - t0)
				rec.BroadcastPlayers = #Players:GetPlayers()
			end
		end
		-- The close band (A4): a close of the run is in progress from this call to its return, or for a paced close
		-- until MatchService releases its slot (onFrame watches IsClearing).
		matchModule.Close = function(match: any)
			local a = run.ByMatch[match]
			local tracked: Arena? = if a
					and a.CloseCalledAt == nil
					and match.State ~= CLOSED
				then a
				else nil
			if tracked then
				tracked.CloseCalledAt = os.clock()
				rec.Closing += 1
				rec.CloseTouched = true
			end
			local t0 = os.clock()
			savedClose(match)
			if a and a.CloseSeconds == nil then
				a.CloseSeconds = os.clock() - t0
			end
			if tracked then
				if MatchService.IsClearing(match) then
					tracked.Clearing = true
				else
					rec.Closing -= 1
				end
			end
		end
		startRecorder(rec, run)
		before.parts = rec.Parts
		-- Every match of the mix in one go: several arenas building at once is what this measures.
		local seat = p
		for _, row in plan.mix do
			for _ = 1, row.matches do
				startArena(run, row, seat, false)
				seat = nil
			end
		end
		local windowEnd = os.clock() + plan.seconds
		while os.clock() < windowEnd do
			task.wait(LOAD_POLL_SECONDS)
			if plan.refill then
				refill(run)
			end
		end
		stopRecorder(rec)
		partsEnd = partCount()
		for _, a in run.Arenas do
			a.Parts = arenaParts(a)
		end
		replica = fallReplica()
	end)
	stopRecorder(rec)
	local closedOk, closed = pcall(closeRun, run)
	queueModule.Broadcast = savedBroadcast
	matchModule.Close = savedClose
	unwrapModes(wrapped)
	BuildBudget._SetObserver(nil)
	BOTS.MaxBotsPerServer = savedCeiling
	SCALE.Enabled = savedScale
	BUILD.Enabled = savedBuild
	BUILD.BudgetMs = savedBudget
	local statsAfter = BuildBudget.Stats()
	local back = p
	local backInHub = if back then awaitLobby(back, nil) else nil
	task.wait(LOAD_SETTLE_SECONDS)

	local frames = rec.Frames
	local p95 = percentile(frames, LOAD_PERCENTILE)
	local arenas: { Reading } = {}
	local builds: { number } = {}
	local closes: { number } = {}
	local failed = 0
	for _, a in run.Arenas do
		table.insert(arenas, arenaRow(a))
		local builtAt = a.BuiltAt
		if builtAt and not a.Failed then
			table.insert(builds, builtAt - a.SpawnedAt)
		end
		local closeSeconds = a.CloseSeconds
		if closeSeconds then
			table.insert(closes, closeSeconds)
		end
		if a.Failed then
			failed += 1
		end
	end
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not closedOk then
		table.insert(errors, "clean-up: " .. tostring(closed))
	end
	reading.ok = #errors == 0
	reading.error = if #errors > 0 then table.concat(errors, "; ") else nil
	reading.closedAll = closedOk and closed == true
	reading.backInHub = backInHub
	local ranWith = if plan.scale ~= nil then plan.scale else savedScale
	reading.scale = {
		enabled = SCALE.Enabled,
		ranWith = ranWith,
		spacing = if ranWith and SCALE.Arenas.Enabled
			then SCALE.Arenas.Spacing
			else Config.ArenaSpacing,
	}
	-- A4: StreamingTargetRadius is never read from this game thread (it needs PluginOrOpenCloud, 13a.1 R14), and
	-- StreamingEnabled only in a pcall, kept when it reads; the run sheet reads both plugin-side.
	local streaming: Reading = { note = STREAMING_NOTE }
	local enabledRead, enabled = pcall(function(): boolean
		return workspace.StreamingEnabled
	end)
	if enabledRead then
		streaming.enabled = enabled
	end
	reading.streaming = streaming
	reading.build = {
		paced = pacedRun, -- BuildBudget.On() as the run's Starts read it
		control = plan.control,
		budgetMs = runBudget,
		enabled = BUILD.Enabled, -- the row after the run
		stats = budgetDiff(statsBefore, statsAfter),
	}
	reading.participants =
		{ planned = (reading.planned or {}).participants, peakInPlay = rec.InPlayPeak }
	reading.heartbeat = {
		frames = #frames,
		meanMs = ms(mean(frames)),
		p95Ms = ms(p95),
		worstMs = ms(worst(frames)),
		meanHz = hz(mean(frames)),
		p95Hz = hz(p95),
		buildFrames = rec.BuildFrames,
		buildWorstMs = ms(rec.BuildWorst),
		closeFrames = rec.CloseFrames,
		closeWorstMs = ms(rec.CloseWorst),
	}
	reading.memoryMb = {
		before = before.memoryMb,
		peak = round(rec.MemoryPeak),
		after = round(Stats:GetTotalMemoryUsageMb()),
	}
	local partsAfter = partCount()
	reading.parts = {
		before = before.parts,
		peak = rec.PartsPeak,
		atWindowEnd = partsEnd,
		runningAtWindowEnd = rec.Parts,
		after = partsAfter,
	}
	reading.bots = { before = before.bots, peak = rec.BotsPeak, after = pooled() }
	reading.arenas = arenas
	reading.builds = spreadOf(builds)
	reading.builds.failed = failed
	reading.closes = spreadOf(closes)
	-- A4: where a start's time goes (each phase's wall clock), what a paced start and a paced clear cost on their own
	-- threads, and their longest run between two waits (their largest piece of one frame).
	local phaseLists: { [string]: { number } } = {}
	for _, name in PHASE_NAMES do
		phaseLists[name] = {}
	end
	local startCpu: { number } = {}
	local startRuns: { number } = {}
	local clearWall: { number } = {}
	local clearCpu: { number } = {}
	local clearRuns: { number } = {}
	for _, a in run.Arenas do
		for name, seconds in phasesOf(a) do
			if seconds then
				table.insert(phaseLists[name], seconds)
			end
		end
		local startJob = a.StartJob
		if startJob then
			table.insert(startCpu, startJob.cpuMs)
			table.insert(startRuns, startJob.maxRunMs)
		end
		local closeJob = a.CloseJob
		if closeJob then
			table.insert(clearWall, closeJob.wallMs)
			table.insert(clearCpu, closeJob.cpuMs)
			table.insert(clearRuns, closeJob.maxRunMs)
		end
	end
	local phases: Reading = {}
	for _, name in PHASE_NAMES do
		phases[name] = spreadOf(phaseLists[name])
	end
	reading.phases = phases
	reading.pacedStarts = { cpu = spreadMs(startCpu), longestRun = spreadMs(startRuns) }
	reading.pacedClears =
		{ wall = spreadMs(clearWall), cpu = spreadMs(clearCpu), longestRun = spreadMs(clearRuns) }
	reading.refills = run.Refills
	reading.shortfalls = run.Shortfalls
	local broadcast = spreadOf(rec.Broadcasts)
	broadcast.wrapped = true
	broadcast.players = rec.BroadcastPlayers
	reading.lobbySnapshot = broadcast
	reading.fallTick = {
		wrapped = false,
		reason = "FallService's tick is a local connected to Heartbeat in FallService.Init: no harness can wrap it",
		sampling = Config.Gameplay.Enabled
			and (Config.Gameplay.Fall.Enabled or Config.Gameplay.Crit.Enabled),
		ticksPerSecond = round(1 / Config.Gameplay.Fall.SampleSeconds),
		replica = replica,
		note = "replica: FallService.floorUnder's rays copied over every live body, after the window; not its own time",
	}
	return reading
end

local function loadPlan(args: { [string]: any }): (LoadPlan?, string?)
	local mix, mixError = parseMix(args.mix)
	if not mix then
		return nil, mixError
	end
	local seconds =
		wholeNumber(args.seconds or LOAD_DEFAULT_SECONDS, LOAD_MIN_SECONDS, LOAD_MAX_SECONDS)
	if not seconds then
		return nil,
			string.format(
				"seconds is a whole number from %d to %d",
				LOAD_MIN_SECONDS,
				LOAD_MAX_SECONDS
			)
	end
	local budgetMs: number? = nil
	if args.budgetMs ~= nil then
		local n = tonumber(args.budgetMs)
		if n == nil or n ~= n or n < LOAD_MIN_BUDGET_MS or n > LOAD_MAX_BUDGET_MS then
			return nil,
				string.format(
					"budgetMs is a number from %s to %s",
					tostring(LOAD_MIN_BUDGET_MS),
					tostring(LOAD_MAX_BUDGET_MS)
				)
		end
		budgetMs = n
	end
	return {
		mix = mix,
		seconds = seconds,
		player = args.player ~= false,
		refill = args.refill ~= false,
		scale = if type(args.scale) == "boolean" then args.scale else nil,
		control = args.control == true,
		budgetMs = budgetMs,
	},
		nil
end

-- ─── C174 ──────────────────────────────────────────────────────────────────

-- A4: two readings' mixes, row by row.
local function mixesMatch(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then
		return false
	end
	for i, row in a do
		local other = b[i]
		if
			type(other) ~= "table"
			or other.mode ~= row.mode
			or other.matches ~= row.matches
			or other.size ~= row.size
		then
			return false
		end
	end
	return true
end

local function c174(): Check
	if busy == LOAD_BUSY then
		return { pass = false, evidence = "tLoad is running: check again when it is done" }
	end
	local r = lastLoad
	if not r then
		return {
			pass = false,
			evidence = "not run: tLoad { background = true }, then check C174 when it is done",
		}
	end
	local heart = r.heartbeat or {}
	local peak = (r.participants or {}).peakInPlay or 0
	local p95Hz = heart.p95Hz or 0
	local buildWorst = heart.buildWorstMs or math.huge
	local fails: { string } = {}
	if not r.ok then
		table.insert(fails, "error " .. tostring(r.error))
	end
	if peak < C174_MIN_PARTICIPANTS then
		table.insert(fails, string.format("%d in play, under %d", peak, C174_MIN_PARTICIPANTS))
	end
	if p95Hz < C174_P95_HZ then
		table.insert(fails, string.format("p95 %.1f Hz, under %d", p95Hz, C174_P95_HZ))
	end
	if buildWorst > C174_BUILD_FRAME_MS then
		table.insert(
			fails,
			string.format(
				"a build frame of %s ms, over %d",
				tostring(heart.buildWorstMs),
				C174_BUILD_FRAME_MS
			)
		)
	end
	if r.closedAll ~= true then
		table.insert(fails, "something it started is still open")
	end
	-- A4: the close band, the run paced, and the control.
	local closeFrames = heart.closeFrames or 0
	local closeWorst = heart.closeWorstMs or math.huge
	if closeFrames < C174_MIN_CLOSE_FRAMES then
		table.insert(fails, "no close in the window: the close band saw nothing")
	elseif closeWorst > C174_CLOSE_FRAME_MS then
		table.insert(
			fails,
			string.format(
				"a close frame of %s ms, over %d",
				tostring(heart.closeWorstMs),
				C174_CLOSE_FRAME_MS
			)
		)
	end
	local build = r.build or {}
	if build.paced ~= true then
		table.insert(fails, "it ran with Config.Scale.Build off (that is the control's run)")
	end
	local controlState: string
	local ctl = lastControl
	if not ctl then
		controlState = "not run"
		table.insert(fails, "control not run: tLoad { control = true, background = true }")
	else
		local ctlHeart = ctl.heartbeat or {}
		local ctlWorst = ctlHeart.buildWorstMs
		local sameMix = mixesMatch((ctl.plan or {}).mix, (r.plan or {}).mix)
		local broken: string? = nil
		if not ctl.ok then
			broken = "its run had an error: " .. tostring(ctl.error)
		elseif (ctl.build or {}).paced ~= false then
			broken = "it ran with Config.Scale.Build on"
		elseif not sameMix then
			broken = "it ran another mix"
		elseif ctlWorst == nil or ctlWorst <= C174_BUILD_FRAME_MS then
			broken = string.format("its build band passed (worst %s ms)", tostring(ctlWorst))
		end
		if broken then
			controlState = "CONTROL BROKEN: " .. broken
			table.insert(fails, controlState)
		else
			controlState = string.format(
				"failed the build band as it should (build worst %s ms, close worst %s ms, p95 %s Hz, %s s)",
				tostring(ctlWorst),
				tostring(ctlHeart.closeWorstMs),
				tostring(ctlHeart.p95Hz),
				tostring((ctl.plan or {}).seconds)
			)
		end
	end
	local phases = r.phases or {}
	local starts = r.pacedStarts or {}
	local clears = r.pacedClears or {}
	local function worstOf(t: any): string
		return tostring((t or {}).worstMs)
	end
	local a4 = string.format(
		"; A4: paced %s budget %s ms; close frames %s worst %s ms; phases worst head %s build %s setup %s dress %s"
			.. " spawn %s ms; paced starts cpu worst %s ms longest run %s ms; paced clears wall worst %s ms cpu worst"
			.. " %s ms longest run %s ms; control %s",
		tostring(build.paced),
		tostring(build.budgetMs),
		tostring(heart.closeFrames),
		tostring(heart.closeWorstMs),
		worstOf(phases.head),
		worstOf(phases.build),
		worstOf(phases.setup),
		worstOf(phases.dress),
		worstOf(phases.spawn),
		worstOf(starts.cpu),
		worstOf(starts.longestRun),
		worstOf(clears.wall),
		worstOf(clears.cpu),
		worstOf(clears.longestRun),
		controlState
	)
	local memory = r.memoryMb or {}
	local parts = r.parts or {}
	local snapshot = r.lobbySnapshot or {}
	local fall = (r.fallTick or {}).replica or {}
	local scale = r.scale or {}
	return {
		pass = #fails == 0,
		evidence = string.format(
			"scale %s spacing %s; in play %d; heartbeat mean %s ms p95 %s ms (%s Hz) worst %s ms, build frames %s worst %s ms;"
				.. " memory %s / %s / %s MB; parts %s / %s / %s; builds %s mean %s worst %s ms (failed %s), closes mean"
				.. " %s worst %s ms, refills %s; Lobby_Snapshot %s sends mean %s worst %s ms; fall replica %s bodies mean"
				.. " %s worst %s ms; failed=[%s]",
			tostring(scale.ranWith),
			tostring(scale.spacing),
			peak,
			tostring(heart.meanMs),
			tostring(heart.p95Ms),
			tostring(heart.p95Hz),
			tostring(heart.worstMs),
			tostring(heart.buildFrames),
			tostring(heart.buildWorstMs),
			tostring(memory.before),
			tostring(memory.peak),
			tostring(memory.after),
			tostring(parts.before),
			tostring(parts.peak),
			tostring(parts.after),
			tostring((r.builds or {}).count),
			tostring((r.builds or {}).meanMs),
			tostring((r.builds or {}).worstMs),
			tostring((r.builds or {}).failed),
			tostring((r.closes or {}).meanMs),
			tostring((r.closes or {}).worstMs),
			tostring(r.refills),
			tostring(snapshot.count),
			tostring(snapshot.meanMs),
			tostring(snapshot.worstMs),
			tostring(fall.bodies),
			tostring(fall.meanMs),
			tostring(fall.worstMs),
			table.concat(fails, "; ")
		) .. a4,
	}
end

-- ─── C172: the queue marks ────────────────────────────────────────────────

-- Every match a stand-in of this run sits in, once each has finished starting, closed; every bot of them released.
-- Errors after all of that when a match was still starting after StartWaitSeconds (closed mid-build: not clean).
local function closeStandIns(standIns: { any }, matches: { any })
	for _, bot in standIns do
		local current = MatchService.GetMatch(bot)
		if current and not table.find(matches, current) then
			table.insert(matches, current)
		end
	end
	-- Still inside MatchService.Start, which carries on over a Close: let each finish starting first.
	local started = waitFor(HARNESS.StartWaitSeconds, function(): boolean
		for _, current in matches do
			if current.State == LOADING or current.State == SPAWNING then
				return false
			end
		end
		return true
	end)
	for _, current in matches do
		local members = table.clone(current.Players)
		if current.State ~= CLOSED then
			MatchService.Close(current)
		end
		for _, member in members do
			if Participant.IsBot(member) then
				BotService.Release(member)
			end
		end
	end
	for _, bot in standIns do
		BotService.Release(bot)
	end
	-- A4: a paced close clears over a few frames; the next run starts with every slot free (a slow clear is not a fault
	-- of this run, so it is waited for, not judged).
	clearsDone(LOAD_SETTLE_SECONDS)
	assert(
		started,
		"a stand-in match was still starting after StartWaitSeconds: it was closed mid-build"
	)
end

-- One queue run, the control (Config.Scale.Enabled false for it) or the real one.
local function queueRun(case: QueueCase, control: boolean): Reading
	local row: Reading =
		{ control = control, entries = case.entries, within = case.within, ran = false }
	local savedScale = SCALE.Enabled
	local savedCeiling = BOTS.MaxBotsPerServer
	local savedOverrides = BotService.GetOverrides()
	local standIns: { any } = {}
	local launchedAt: { [any]: number } = {}
	local matches: { any } = {}
	local ran, err = pcall(function()
		for _, p in Players:GetPlayers() do
			QueueService.Leave(p)
		end
		assert(
			#MatchService.ListMatches() == 0,
			"a match is open: this run's arenas would take another spacing, so close every match first"
		)
		assert(
			clearsDone(LOAD_SETTLE_SECONDS),
			"an arena is still clearing: this run's arenas could sit beside another spacing's"
		)
		if control then
			SCALE.Enabled = false
		end
		local o = BotService.GetOverrides()
		o.realMinimums = true
		o.fillEnabled = true
		BotService.SetOverrides(o)
		BOTS.MaxBotsPerServer = savedCeiling + case.entries
		local bots = BotService.Acquire(case.entries, case.mode)
		for _, bot in bots do
			bot.Busy = true -- the brain loop's orphan release leaves a waiting stand-in alone
			table.insert(standIns, bot)
		end
		assert(#bots == case.entries, "the bot cap is reached")
		local queuedAt = os.clock()
		for _, bot in bots do
			assert(QueueService._InjectStandIn(bot, case.mode), "a stand-in did not queue")
		end
		waitFrames(case.within + C172_OBSERVE_SLACK, function(): boolean
			local now = os.clock()
			local all = true
			for _, bot in standIns do
				if launchedAt[bot] == nil then
					local current = MatchService.GetMatch(bot)
					if current then
						launchedAt[bot] = now - queuedAt
						if not table.find(matches, current) then
							table.insert(matches, current)
						end
					else
						all = false
					end
				end
			end
			return all
		end)
		local isStandIn: { [any]: boolean } = {}
		for _, bot in standIns do
			isStandIn[bot] = true
		end
		local launched, latest = 0, 0
		for _, bot in standIns do
			local at = launchedAt[bot]
			if at then
				launched += 1
				latest = math.max(latest, at)
			end
		end
		local launches: { Reading } = {}
		for _, current in matches do
			local first: number? = nil
			local ownCount, fillCount = 0, 0
			for _, member in current.Players do
				if isStandIn[member] then
					ownCount += 1
					local at = launchedAt[member]
					if at and (first == nil or at < first) then
						first = at
					end
				elseif Participant.IsBot(member) then
					fillCount += 1
				end
			end
			table.insert(launches, {
				matchId = current.Id,
				at = if first then round(first) else nil,
				standIns = ownCount,
				fillBots = fillCount,
				source = current.Source,
			})
		end
		row.launched = launched
		row.latest = round(latest)
		row.allWithin = launched == case.entries and latest <= case.within
		row.launches = launches
		if case.oddBot then
			-- The odd one out is the last to join: the first launch takes the queue from its front.
			local odd = standIns[#standIns]
			local oddMatch = if odd then MatchService.GetMatch(odd) else nil
			local oddAt = if odd then launchedAt[odd] else nil
			local withBot = false
			for _, member in if oddMatch then oddMatch.Players else {} do
				if Participant.IsBot(member) and not isStandIn[member] then
					withBot = true
				end
			end
			row.oddAt = if oddAt then round(oddAt) else nil
			row.oddWithBot = withBot
			row.pass = row.allWithin and withBot and oddAt ~= nil and oddAt <= case.within
		else
			row.pass = row.allWithin
		end
		if case.multi then
			-- MultiLaunch's own proof: the first countdown's end starts several full matches ("8+0") in that one
			-- update. Without it Queue17 still lands inside 15 s (8, then 8 after a fresh 4 s, then the leftover at
			-- about 12.5 s).
			local full = modeOf(case.mode).MaxPlayers
			local earliest: number? = nil
			for _, l in launches do
				if l.at ~= nil and (earliest == nil or l.at < earliest) then
					earliest = l.at
				end
			end
			local firstWave = 0
			for _, l in launches do
				if
					l.at ~= nil
					and earliest ~= nil
					and l.at - earliest <= MULTI_WAVE_SLACK
					and l.standIns == full
					and l.fillBots == 0
				then
					firstWave += 1
				end
			end
			row.firstWave = firstWave
			row.pass = row.pass and firstWave >= MULTI_FIRST_WAVE
		end
		row.ran = true
	end)
	local cleaned, cleanErr = pcall(function()
		QueueService._ClearStandIns()
		closeStandIns(standIns, matches)
	end)
	SCALE.Enabled = savedScale
	BOTS.MaxBotsPerServer = savedCeiling
	BotService.SetOverrides(savedOverrides)
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
		row.ran = false
		row.pass = false
	end
	row.botsAfter = pooled()
	task.wait(QUEUE_SETTLE_SECONDS)
	return row
end

local function queueText(r: Reading): string
	if r.error then
		return "error " .. tostring(r.error)
	end
	local launches: { string } = {}
	for _, l in r.launches or {} do
		table.insert(
			launches,
			string.format("%s s %d+%d", tostring(l.at), l.standIns or 0, l.fillBots or 0)
		)
	end
	return string.format(
		"%s: %d of %d in a match, the last at %s s (within %d: %s)%s%s; launches [%s]",
		if r.pass then "pass" else "fail",
		r.launched or 0,
		r.entries,
		tostring(r.latest),
		r.within,
		tostring(r.allWithin),
		if r.oddAt ~= nil or r.oddWithBot ~= nil
			then string.format(
				", odd one at %s s with a bot %s",
				tostring(r.oddAt),
				tostring(r.oddWithBot)
			)
			else "",
		if r.firstWave ~= nil
			then string.format(", first wave %d full (want %d)", r.firstWave, MULTI_FIRST_WAVE)
			else "",
		table.concat(launches, ", ")
	)
end

local function queueMark(name: string): Mark
	local case = QUEUE_CASES[name]
	local controlRun = queueRun(case, true)
	local realRun = queueRun(case, false)
	runs[name] = { control = controlRun, real = realRun }
	-- A control fails on time, never because today's path started nothing: its first match must have launched.
	local firstMatch = math.min(case.entries, modeOf(case.mode).MaxPlayers)
	local controlLaunched = (controlRun.launched or 0) >= firstMatch
	return {
		pass = realRun.pass == true,
		controlFailed = controlRun.ran == true and controlRun.pass == false and controlLaunched,
		evidence = string.format(
			"control %s%s | real %s",
			queueText(controlRun),
			if controlLaunched then "" else " (CONTROL BROKEN: its first match never launched)",
			queueText(realRun)
		),
	}
end

-- FILL_ROWS through LaunchFill, the control with Config.Scale.Enabled false. LaunchFill never yields.
local function fillRun(control: boolean): Reading
	local savedScale = SCALE.Enabled
	local savedOverrides = BotService.GetOverrides()
	local rows: { Reading } = {}
	local ran, err = pcall(function()
		if control then
			SCALE.Enabled = false
		end
		for _, r in FILL_ROWS do
			BotService.SetOverrides({
				fillEnabled = true,
				activeCountStub = math.max(0, BOTS.MaxBotsPerServer - r.free),
				hubCountStub = r.hub,
			})
			local got = BotService.LaunchFill(modeOf(r.mode), r.real, 0)
			table.insert(
				rows,
				{ name = r.name, expect = r.expect, got = got, pass = got == r.expect }
			)
		end
	end)
	SCALE.Enabled = savedScale
	BotService.SetOverrides(savedOverrides)
	local all = ran and #rows == #FILL_ROWS
	for _, r in rows do
		if not r.pass then
			all = false
		end
	end
	return {
		control = control,
		ran = ran,
		error = if ran then nil else tostring(err),
		rows = rows,
		pass = all,
	}
end

local function fillText(r: Reading): string
	if not r.ran then
		return "error " .. tostring(r.error)
	end
	local parts: { string } = {}
	for _, row in r.rows do
		table.insert(parts, string.format("%s %d (want %d)", row.name, row.got, row.expect))
	end
	return (if r.pass then "pass: " else "fail: ") .. table.concat(parts, ", ")
end

local function fillMark(): Mark
	local controlRun = fillRun(true)
	local realRun = fillRun(false)
	runs[FILL] = { control = controlRun, real = realRun }
	return {
		pass = realRun.pass == true,
		controlFailed = controlRun.ran == true and controlRun.pass == false,
		evidence = string.format("control %s | real %s", fillText(controlRun), fillText(realRun)),
	}
end

local function tally(): number
	local passed = 0
	for _, name in MARK_NAMES do
		local m = results[name]
		if m and m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed
end

local function runMark(name: string): Mark
	local ok, result = pcall(function(): Mark
		if name == FILL then
			return fillMark()
		end
		return queueMark(name)
	end)
	local m: Mark = if ok
		then result
		else {
			pass = false,
			controlFailed = false,
			evidence = "mark error: " .. tostring(result),
		}
	results[name] = m
	tally()
	return m
end

local function c172(): Check
	local passed = tally()
	local all = true
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = results[name]
		local done = m ~= nil and m.pass and m.controlFailed
		if not done then
			all = false
		end
		local state: string
		if busy == name then
			state = "running"
		elseif not markOn(name) then
			state = "switch off"
		elseif not m then
			state = string.format("not run: t172Mark { mark = '%s', background = true }", name)
		elseif done then
			state = "pass"
		else
			state = string.format(
				"FAIL (real %s, control %s) %s",
				if m.pass then "passed" else "failed",
				if m.controlFailed then "failed" else "did not fail, or did not run",
				m.evidence
			)
		end
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = all,
		evidence = string.format("QueueMarks %d of %d; ", passed, #MARK_NAMES)
			.. table.concat(parts, " | "),
	}
end

-- ─── C175: waiting from Training ──────────────────────────────────────────

-- The player's own Training arena while he is in one (its owner is its first participant).
local function ownTraining(p: Player): any
	local current = MatchService.GetMatch(p)
	if current and current.Mode.Id == TRAINING.ModeId and current.Players[1] == p then
		return current
	end
	return nil
end

local function trainingBots(): number
	local n = 0
	for _, bot in Participant.ActiveBots() do
		if bot.Training then
			n += 1
		end
	end
	return n
end

-- What a Training arena holds while it runs, on the server and on him: the same before he enters and after he has
-- left, or the arena left something behind.
local function trainingState(p: Player): Reading
	local trainingService = lazy(Services, "TrainingService")
	local filled = 0
	for _, name in RESOURCES do
		local value = p:GetAttribute(name)
		if type(value) == "number" and value >= TRAINING.ResourceFloor then
			filled += 1
		end
	end
	return {
		arenas = trainingService.ArenaCount(),
		dummies = trainingBots(),
		starting = trainingService.Debug().starting,
		class = p:GetAttribute(TRAINING.ClassAttribute),
		fighter = p:GetAttribute(TRAINING.AttackerAttribute),
		resourcesFilled = filled,
	}
end

-- What his saved profile shows: StatsService's attributes on him and his leaderstats.
local function profileRow(p: Player): Reading
	local row: Reading = {}
	for _, name in PROFILE_ATTRIBUTES do
		row[name] = p:GetAttribute(name)
	end
	local stats = p:FindFirstChild("leaderstats")
	if stats then
		for _, value in stats:GetChildren() do
			if value:IsA("IntValue") then
				row["leaderstats." .. value.Name] = value.Value
			end
		end
	end
	return row
end

-- Each key whose value differs between `a` and `b`, as "label key a -> b".
local function moved(label: string, a: Reading, b: Reading, out: { string })
	for key, value in a do
		if b[key] ~= value then
			table.insert(
				out,
				string.format("%s %s %s -> %s", label, key, tostring(value), tostring(b[key]))
			)
		end
	end
	for key, value in b do
		if a[key] == nil then
			table.insert(out, string.format("%s %s nil -> %s", label, key, tostring(value)))
		end
	end
end

-- Training's gate prompt part, or nil (Theme.Polish off, or a map without the yard).
local function gateAnchor(): BasePart?
	local map = workspace:FindFirstChild("Map")
	local yard = map and map:FindFirstChild(TRAINING.Gate.Parent)
	local gate = yard and yard:FindFirstChild(TRAINING.Gate.Name)
	local anchor = gate and gate:FindFirstChild(GATE_ANCHOR)
	if anchor and anchor:IsA("BasePart") then
		return anchor
	end
	return nil
end

-- Stands him in front of the gate, inside its prompt's range, as walking up to it does.
local function standAtGate(p: Player): boolean
	local anchor = gateAnchor()
	local character = p.Character
	local root = Participant.Root(p)
	if not anchor or not character or not root then
		return false
	end
	local at = anchor.Position
	local spot = at
		+ anchor.CFrame.LookVector * GATE_STAND_STUDS
		+ Vector3.new(0, GATE_STAND_LIFT, 0)
	character:PivotTo(CFrame.lookAt(spot, Vector3.new(at.X, spot.Y, at.Z)))
	root.AssemblyLinearVelocity = Vector3.zero
	return true
end

-- Past Training_Enter's rate gap since this harness's last entry.
local function waitEnterGap()
	local left = GAPS.Training_Enter + TRAIN_GAP_SLACK - (os.clock() - lastEnterAt)
	if left > 0 then
		task.wait(left)
	end
end

-- TrainingService.Enter, the function behind Training_Enter, from in front of the gate. On its own thread, since it
-- returns only once the arena has finished starting; a refusal or a registered arena is there when this returns.
local function enterTraining(p: Player)
	waitEnterGap()
	assert(standAtGate(p), "no Training gate to stand at, or no body")
	lastEnterAt = os.clock()
	task.spawn(lazy(Services, "TrainingService").Enter, p)
end

-- His own arena once it is Playing with him alive in it; nil at once when the entry was refused.
local function settleTraining(p: Player): any
	if not ownTraining(p) then
		return nil
	end
	waitFrames(TRAIN_ENTER_WAIT, function(): boolean
		local current = ownTraining(p)
		return current ~= nil and current.State == PLAYING and current:IsAlive(p)
	end)
	return ownTraining(p)
end

-- A class trial in his arena (TrainingService.SetClass, behind Training_SetClass): the arena he leaves then holds
-- something of his, and none of it may follow him. The class tried, or nil.
local function startTrial(p: Player): string?
	local equipped = p:GetAttribute(EQUIPPED_CLASS)
	for _, id in Config.Meta.Classes.Order do
		if id ~= equipped then
			task.wait(GAPS.Training_SetClass + TRAIN_GAP_SLACK)
			lazy(Services, "TrainingService").SetClass(p, id)
			return if p:GetAttribute(TRAINING.ClassAttribute) == id then id else nil
		end
	end
	return nil
end

local function queuedRefusals(): number
	local refused = lazy(Services, "TrainingService").Debug().refused
	local row = refused[ENTER_REMOTE]
	return if row then row[QUEUED_REASON] or 0 else 0
end

-- One C175 run, the control (Config.Scale.Enabled false for it: today's rules on every path) or the real one.
local function trainRun(name: string, control: boolean): Reading
	local within = if name == TRAIN_ENTER_LOADING
		then TRAIN_WITHIN + TRAIN_SLOW_BUILD_SECONDS
		else TRAIN_WITHIN
	local row: Reading = { control = control, within = within, ran = false }
	local p = firstPlayer()
	local savedScale = SCALE.Enabled
	local savedCeiling = BOTS.MaxBotsPerServer
	local savedOverrides = BotService.GetOverrides()
	local trainingMode = modeOf(TRAINING.ModeId)
	local savedBuild = trainingMode.Build
	local standIns: { any } = {}
	local matches: { any } = {}
	local ran, err = pcall(function()
		assert(p, "no player in the session")
		local player = p :: Player
		-- As queueRun: nobody else queued and no match open, so this run's arenas take one spacing and only the
		-- trainee and the stand-in share the Duels queue.
		for _, other in Players:GetPlayers() do
			QueueService.Leave(other)
		end
		assert(
			#MatchService.ListMatches() == 0,
			"a match is open: this run's arenas would take another spacing, so close every match first"
		)
		assert(
			clearsDone(LOAD_SETTLE_SECONDS),
			"an arena is still clearing: this run's arenas could sit beside another spacing's"
		)
		if control then
			SCALE.Enabled = false
		end
		local o = BotService.GetOverrides()
		o.realMinimums = true
		o.fillEnabled = true
		o.fillAfter = TRAIN_NO_FILL_SECONDS
		BotService.SetOverrides(o)
		BOTS.MaxBotsPerServer = savedCeiling + 1
		local standIn = BotService.Acquire(1, TRAIN_MODE)[1]
		assert(standIn, "the bot cap is reached")
		standIn.Busy = true -- the brain loop's orphan release leaves a waiting stand-in alone
		table.insert(standIns, standIn)
		if name == TRAIN_ENTER_LOADING then
			trainingMode.Build = function(match: any)
				savedBuild(match)
				task.wait(TRAIN_SLOW_BUILD_SECONDS)
			end
		end
		local before = trainingState(player)
		local profile = profileRow(player)
		local refusedBefore = queuedRefusals()
		local joinedAt = os.clock()
		local function join()
			QueueService.Join(player, TRAIN_MODE) -- the function behind Queue_Request "Join"
			row.joined = QueueService.GetQueue(player) == TRAIN_MODE
		end
		local function standInJoins()
			assert(QueueService._InjectStandIn(standIn, TRAIN_MODE), "the stand-in did not queue")
			joinedAt = os.clock()
		end
		local training: any = nil
		if name == TRAIN_ENTER_QUEUED then
			join()
			enterTraining(player)
			training = settleTraining(player)
			row.queuedInTraining = training ~= nil and QueueService.GetQueue(player) == TRAIN_MODE
			row.trial = if training then startTrial(player) else nil
			standInJoins()
		elseif name == TRAIN_QUEUE_FROM then
			enterTraining(player)
			training = settleTraining(player)
			row.trial = if training then startTrial(player) else nil
			join()
			row.queuedInTraining = training ~= nil and row.joined == true
			standInJoins()
		else
			waitEnterGap() -- so the entry below starts at once, with the countdown already running
			join()
			standInJoins()
			enterTraining(player)
			training = ownTraining(player) -- registered before Start's first yield, so still Loading here
			row.queuedInTraining = training ~= nil and QueueService.GetQueue(player) == TRAIN_MODE
		end
		row.entered = training ~= nil
		row.refusedQueued = queuedRefusals() - refusedBefore
		if training then
			table.insert(matches, training)
		end
		-- Each frame until he is in a Duels match: when his Training was first past starting, and whether the queue
		-- let him go while he was still in it.
		local launchedAt: number? = nil
		local playingAt: number? = nil
		local dropped = false
		waitFrames(within + TRAIN_OBSERVE_SLACK, function(): boolean
			local since = os.clock() - joinedAt
			if
				training
				and playingAt == nil
				and training.State ~= LOADING
				and training.State ~= SPAWNING
			then
				playingAt = since
			end
			local current = MatchService.GetMatch(player)
			if current and current.Mode.Id == TRAIN_MODE then
				launchedAt = since
				return true
			end
			if
				row.queuedInTraining
				and current == training
				and QueueService.GetQueue(player) == nil
			then
				dropped = true
			end
			return false
		end)
		local launched = MatchService.GetMatch(player)
		if launched and launched.Mode.Id == TRAIN_MODE and not table.find(matches, launched) then
			table.insert(matches, launched)
		end
		row.launchedAt = if launchedAt then round(launchedAt) else nil
		row.playingAt = if playingAt then round(playingAt) else nil
		row.inMatch = launched ~= nil
			and launched.Mode.Id == TRAIN_MODE
			and launched.Source == QUEUE_SOURCE
		row.inTime = launchedAt ~= nil and launchedAt <= within
		-- Held: still starting when the countdown had run out, and past starting on the frame the launch took him.
		row.held = playingAt ~= nil
			and launchedAt ~= nil
			and playingAt <= launchedAt
			and playingAt >= TRAIN_COUNTDOWN_END
		row.dropped = dropped
		row.queueAfter = QueueService.GetQueue(player)
		row.mode = player:GetAttribute("Mode")
		if training then
			row.trainingClosed = waitFor(TRAIN_CLOSE_WAIT, function(): boolean
				return training.State == CLOSED and trainingBots() == before.dummies
			end)
			-- A4: a paced close destroys the folder once its last part is gone, a few frames after Close.
			row.arenaGone = waitFor(TRAIN_CLOSE_WAIT, function(): boolean
				return training.Arena.Folder.Parent == nil
			end)
		end
		local left: { string } = {}
		moved("training", before, trainingState(player), left)
		moved("profile", profile, profileRow(player), left)
		row.leftBehind = left
		row.pass = row.entered == true
			and row.queuedInTraining == true
			and row.inMatch
			and row.inTime
			and row.queueAfter == nil
			and row.mode == TRAIN_MODE
			and row.trainingClosed == true
			and row.arenaGone == true
			and #left == 0
			and (name ~= TRAIN_ENTER_LOADING or row.held)
			and (name == TRAIN_ENTER_LOADING or row.trial ~= nil)
		-- Today's rule seen acting, for the control: his join from Training refused, or his entry refused as queued.
		row.todaysRule = if name == TRAIN_QUEUE_FROM
			then training ~= nil and row.joined == false
			else training == nil and row.refusedQueued >= 1
		row.ran = true
	end)
	local cleaned, cleanErr = pcall(function()
		QueueService._ClearStandIns()
		if p then
			QueueService.Leave(p)
		end
		-- closeStandIns closes and releases everything before it errors (a match still starting): the player still
		-- goes back to the hub first, and its error is then the clean-up's.
		local closedOk, closeErr = pcall(closeStandIns, standIns, matches)
		if p then
			assert(awaitLobby(p, nil), "the player did not come back to the hub")
		end
		if not closedOk then
			error(closeErr, 0)
		end
	end)
	SCALE.Enabled = savedScale
	BOTS.MaxBotsPerServer = savedCeiling
	BotService.SetOverrides(savedOverrides)
	trainingMode.Build = savedBuild
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
		row.ran = false
		row.pass = false
	end
	row.botsAfter = pooled()
	task.wait(QUEUE_SETTLE_SECONDS)
	return row
end

local function trainText(r: Reading): string
	if r.error then
		return "error " .. tostring(r.error)
	end
	return string.format(
		"%s: entered %s, queued in Training %s, trial %s, then %s at %s s (within %d: %s), Training past starting at %s s, dropped %s, closed %s, arena gone %s, left [%s], today's rule %s",
		if r.pass then "pass" else "fail",
		tostring(r.entered),
		tostring(r.queuedInTraining),
		tostring(r.trial),
		tostring(r.mode),
		tostring(r.launchedAt),
		r.within,
		tostring(r.inTime),
		tostring(r.playingAt),
		tostring(r.dropped),
		tostring(r.trainingClosed),
		tostring(r.arenaGone),
		table.concat(r.leftBehind or {}, "; "),
		tostring(r.todaysRule)
	)
end

local function trainMark(name: string): Mark
	local controlRun = trainRun(name, true)
	local realRun = trainRun(name, false)
	trainRuns[name] = { control = controlRun, real = realRun }
	return {
		pass = realRun.pass == true,
		-- Failed by today's path itself: its own refusal is in the run, not just any failure.
		controlFailed = controlRun.ran == true
			and controlRun.pass == false
			and controlRun.todaysRule == true,
		evidence = string.format("control %s | real %s", trainText(controlRun), trainText(realRun)),
	}
end

local function trainTally(): number
	local passed = 0
	for _, name in TRAIN_MARK_NAMES do
		local m = trainResults[name]
		if m and m.pass and m.controlFailed then
			passed += 1
		end
	end
	script.Parent:SetAttribute(TRAIN_MARK_ATTRIBUTE, passed)
	return passed
end

local function runTrainMark(name: string): Mark
	local ok, result = pcall(trainMark, name)
	local m: Mark = if ok
		then result
		else {
			pass = false,
			controlFailed = false,
			evidence = "mark error: " .. tostring(result),
		}
	trainResults[name] = m
	trainTally()
	return m
end

local function c175(): Check
	local passed = trainTally()
	local all = true
	local parts: { string } = {}
	for _, name in TRAIN_MARK_NAMES do
		local m = trainResults[name]
		local done = m ~= nil and m.pass and m.controlFailed
		if not done then
			all = false
		end
		local state: string
		if busy == name then
			state = "running"
		elseif not QueueService.TrainWhileQueued() then
			state = "switch off"
		elseif not m then
			state = string.format("not run: t175Mark { mark = '%s', background = true }", name)
		elseif done then
			state = "pass"
		else
			state = string.format(
				"FAIL (real %s, control %s) %s",
				if m.pass then "passed" else "failed",
				if m.controlFailed then "failed" else "did not fail by today's rule, or did not run",
				m.evidence
			)
		end
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = all,
		evidence = string.format("TrainMarks %d of %d; ", passed, #TRAIN_MARK_NAMES)
			.. table.concat(parts, " | "),
	}
end

-- ─── C176: a close while an arena builds (A4) ─────────────────────────────

-- From now until the returned function is called: every server warning or error naming MatchService, ArenaDecor or
-- BuildBudget (a close mid-build must make none).
local function watchWarnings(): () -> { string }
	local seen: { string } = {}
	local connection = LogService.MessageOut:Connect(
		function(message: string, kind: Enum.MessageType)
			if
				kind ~= Enum.MessageType.MessageWarning
				and kind ~= Enum.MessageType.MessageError
			then
				return
			end
			for _, tag in BUILD_CLOSE_WARN_TAGS do
				if string.find(message, tag, 1, true) then
					table.insert(seen, message)
					return
				end
			end
		end
	)
	return function(): { string }
		connection:Disconnect()
		return seen
	end
end

-- The blocks of `match` VoxelService still holds: its slot's records whose part is in its own Blocks folder.
local function blocksOf(match: any): { any }
	local left: { any } = {}
	VoxelService.ForEachInArena(match.Arena.Id, function(record: any)
		if record.Part.Parent == match.Arena.BlockFolder then
			table.insert(left, record)
		end
	end)
	return left
end

-- One C176 run, the control (Config.Scale.Build.Enabled false for it: today's close) or the real one.
local function buildCloseRun(control: boolean): Reading
	local row: Reading = { control = control, ran = false }
	local savedBuild = BUILD.Enabled
	local savedCeiling = BOTS.MaxBotsPerServer
	local bots: { any } = {}
	local closed: any = nil
	local probe: any = nil
	local stopWatch: (() -> { string })? = nil
	local ran, err = pcall(function()
		assert(#MatchService.ListMatches() == 0, "a match is open: close every match first")
		assert(clearsDone(LOAD_SETTLE_SECONDS), "an arena is still clearing: let it clear first")
		if control then
			BUILD.Enabled = false
		end
		row.paced = BuildBudget.On()
		BOTS.MaxBotsPerServer = savedCeiling + BUILD_CLOSE_SIZE + BUILD_CLOSE_PROBE_SIZE
		local mode = modeOf(BUILD_CLOSE_MODE)
		local members = BotService.Acquire(BUILD_CLOSE_SIZE, mode.Id)
		for _, bot in members do
			table.insert(bots, bot)
		end
		assert(#members == BUILD_CLOSE_SIZE, "the bot cap is reached")
		local watch = watchWarnings()
		stopWatch = watch
		local returned = false
		local result: any = nil
		local startError: string? = nil
		task.spawn(function()
			local ok, value = pcall(MatchService.Start, mode, members, { Source = HARNESS_SOURCE })
			returned = true
			if ok then
				result = value
			else
				startError = tostring(value)
			end
		end)
		local match = MatchService.GetMatch(members[1])
		assert(match, "the match did not register")
		closed = match
		for _ = 1, BUILD_CLOSE_FRAMES do
			RunService.Heartbeat:Wait()
		end
		row.stateAtClose = match.State
		assert(
			match.State == LOADING,
			"its build ended before the close: " .. tostring(match.State)
		)
		row.slot = match.Arena.Id
		MatchService.Close(match)
		row.listedAfterClose = table.find(MatchService.ListMatches(), match) ~= nil
		row.clearingAfterClose = MatchService.IsClearing(match)
		-- The probe: a match starting now must not take the slot that is still being cleared.
		local probeMode = modeOf(BUILD_CLOSE_PROBE_MODE)
		local probeBots = BotService.Acquire(BUILD_CLOSE_PROBE_SIZE, probeMode.Id)
		for _, bot in probeBots do
			table.insert(bots, bot)
		end
		assert(#probeBots == BUILD_CLOSE_PROBE_SIZE, "the bot cap is reached")
		task.spawn(function()
			pcall(MatchService.Start, probeMode, probeBots, { Source = HARNESS_SOURCE })
		end)
		probe = MatchService.GetMatch(probeBots[1])
		row.probeSlot = if probe then probe.Arena.Id else nil
		row.slotTaken = probe ~= nil and probe.Arena.Id == row.slot
		row.returned = waitFrames(HARNESS.StartWaitSeconds, function(): boolean
			return returned
		end)
		row.startResult = if not returned
			then "running"
			elseif startError then "error"
			elseif result then "a match"
			else "nil"
		row.startError = startError
		row.cleared = waitFor(BUILD_CLOSE_CLEAR_WAIT, function(): boolean
			return not MatchService.IsClearing(match) and match.Arena.Folder.Parent == nil
		end)
		row.stateAfter = match.State
		row.blocksLeft = #blocksOf(match)
		local warnings = watch()
		stopWatch = nil
		row.warnings = warnings
		local failedBuild = false
		for _, message in warnings do
			if string.find(message, "failed to build", 1, true) then
				failedBuild = true
			end
		end
		row.pass = row.paced == true
			and row.returned == true
			and row.startResult == "nil"
			and row.stateAfter == CLOSED
			and row.listedAfterClose == false
			and row.clearingAfterClose == true
			and row.slotTaken == false
			and row.cleared == true
			and row.blocksLeft == 0
			and #warnings == 0
		-- Today's rule seen acting: Start carried on over the Close (any state but Closed after it: Playing, or Ended
		-- once its CheckWin found nobody left in it; or blocks left behind), or its build ran on into the closed arena
		-- and failed there.
		row.todaysRule = row.paced == false
			and (row.stateAfter ~= CLOSED or row.blocksLeft > 0 or failedBuild)
		row.ran = true
	end)
	local cleaned, cleanErr = pcall(function()
		local watching = stopWatch
		if watching then
			watching()
		end
		-- The probe once it has finished starting (today's Start carries on over a Close), then closed.
		local started = probe
		if started then
			waitFor(HARNESS.StartWaitSeconds, function(): boolean
				return started.State ~= LOADING and started.State ~= SPAWNING
			end)
			if started.State ~= CLOSED then
				MatchService.Close(started)
			end
		end
		-- Any block of the closed arena that today's path left (the control's), one by one: never another arena's.
		local gone = closed
		if gone then
			-- Today's Start carried on over the Close to Playing and its CheckWin ended it at once, so End queued a
			-- second Close EndScreenTime away that would clear whatever holds this slot by then. Closed now, after the
			-- probe, that queued Close finds it Closed and returns.
			if gone.State ~= CLOSED then
				MatchService.Close(gone)
			end
			for _, record in blocksOf(gone) do
				VoxelService.Remove(record.Key)
			end
		end
		for _, bot in bots do
			BotService.Release(bot)
		end
		clearsDone(LOAD_SETTLE_SECONDS)
	end)
	BUILD.Enabled = savedBuild
	BOTS.MaxBotsPerServer = savedCeiling
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
		row.ran = false
		row.pass = false
	end
	row.botsAfter = pooled()
	task.wait(QUEUE_SETTLE_SECONDS)
	return row
end

local function buildCloseText(r: Reading): string
	if r.error then
		return "error " .. tostring(r.error)
	end
	local warnings: { string } = r.warnings or {}
	return string.format(
		"%s: paced %s, closed while %s, listed after the close %s, clearing %s, probe in slot %s (closed slot %s, taken %s), Start returned %s, then %s, cleared %s, blocks left %s, warnings %d [%s], today's rule %s",
		if r.pass then "pass" else "fail",
		tostring(r.paced),
		tostring(r.stateAtClose),
		tostring(r.listedAfterClose),
		tostring(r.clearingAfterClose),
		tostring(r.probeSlot),
		tostring(r.slot),
		tostring(r.slotTaken),
		tostring(r.startResult),
		tostring(r.stateAfter),
		tostring(r.cleared),
		tostring(r.blocksLeft),
		#warnings,
		table.concat(warnings, " / "),
		tostring(r.todaysRule)
	)
end

local function buildCloseMark(): Mark
	local controlRun = buildCloseRun(true)
	local realRun = buildCloseRun(false)
	buildCloseRuns = { control = controlRun, real = realRun }
	return {
		pass = realRun.pass == true,
		controlFailed = controlRun.ran == true
			and controlRun.pass == false
			and controlRun.todaysRule == true,
		evidence = string.format(
			"control %s | real %s",
			buildCloseText(controlRun),
			buildCloseText(realRun)
		),
	}
end

local function c176(): Check
	if busy == BUILD_CLOSE_BUSY then
		return { pass = false, evidence = "t176Mark is running: check again when it is done" }
	end
	if not BuildBudget.On() then
		return {
			pass = false,
			evidence = "switch off: Config.Scale.Build (under the Scale master) is off in this session",
		}
	end
	local m = buildCloseResult
	if not m then
		return {
			pass = false,
			evidence = "not run: t176Mark { background = true }, then check C176",
		}
	end
	local done = m.pass and m.controlFailed
	return {
		pass = done,
		evidence = if done
			then "pass; " .. m.evidence
			else string.format(
				"FAIL (real %s, control %s) %s",
				if m.pass then "passed" else "failed",
				if m.controlFailed then "failed" else "did not fail by today's rule, or did not run",
				m.evidence
			),
	}
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.tLoad = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "tLoad is Studio only")
	if args.read == true then
		if busy == LOAD_BUSY then
			return { ok = true, running = true }
		end
		if args.control == true then
			return lastControl or { ok = false, error = "no tLoad control has run in this session" }
		end
		return lastLoad or { ok = false, error = "no tLoad has run in this session" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if not BotService.TemplateReady then
		return { ok = false, error = "the bot template is not ready" }
	end
	local plan, planError = loadPlan(args)
	if not plan then
		return { ok = false, error = planError }
	end
	local participants, matchCount = mixTotals(plan.mix)
	local loadPlanned = plan :: LoadPlan
	-- A4: a control's reading is kept apart from the real one's, so check C174 can read both.
	local function measure(): Reading
		local ok, result = pcall(runLoad, loadPlanned)
		local reading: Reading = if ok then result else { ok = false, error = tostring(result) }
		if loadPlanned.control then
			lastControl = reading
		else
			lastLoad = reading
		end
		return reading
	end
	busy = LOAD_BUSY
	if args.background == true then
		task.spawn(function()
			measure()
			busy = nil
		end)
		return {
			ok = true,
			running = true,
			participants = participants,
			matches = matchCount,
			seconds = plan.seconds,
			control = plan.control,
		}
	end
	local reading = measure()
	busy = nil
	return reading
end

handlers.t172Mark = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "t172Mark is Studio only")
	local name = args.mark
	if type(name) ~= "string" or not table.find(MARK_NAMES, name) then
		return { ok = false, error = "mark is Queue9, Queue17, Queue23, DuelsOdd or Fill" }
	end
	if not markOn(name) then
		return { ok = false, error = "switch off" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if name ~= FILL then
		if not BotService.TemplateReady then
			return { ok = false, error = "the bot template is not ready" }
		end
		local p = firstPlayer()
		if p and MatchService.GetMatch(p) and not toLobby(p) then
			return { ok = false, error = "the player did not come back to the hub" }
		end
		if #MatchService.ListMatches() > 0 then
			return {
				ok = false,
				error = "a match is open: the control's arenas take today's spacing, so close every match first",
			}
		end
	end
	busy = name
	if args.background == true then
		task.spawn(function()
			runMark(name)
			busy = nil
		end)
		return { ok = true, mark = name, running = true }
	end
	local started = os.clock()
	local m = runMark(name)
	busy = nil
	return {
		ok = true,
		mark = name,
		pass = m.pass,
		controlFailed = m.controlFailed,
		evidence = m.evidence,
		runs = runs[name],
		marks = tally(),
		seconds = round(os.clock() - started),
	}
end

handlers.t175Mark = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "t175Mark is Studio only")
	local name = args.mark
	if type(name) ~= "string" or not table.find(TRAIN_MARK_NAMES, name) then
		return { ok = false, error = "mark is EnterQueued, QueueFromTraining or EnterLoading" }
	end
	if not QueueService.TrainWhileQueued() then
		return { ok = false, error = "switch off" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if not BotService.TemplateReady then
		return { ok = false, error = "the bot template is not ready" }
	end
	if not gateAnchor() then
		return { ok = false, error = "no Training gate: Theme.Polish is off or the map has no yard" }
	end
	local p = firstPlayer()
	if not p then
		return { ok = false, error = "no player in the session" }
	end
	if (MatchService.GetMatch(p) or QueueService.GetQueue(p)) and not toLobby(p) then
		return { ok = false, error = "the player did not come back to the hub" }
	end
	if #MatchService.ListMatches() > 0 then
		return {
			ok = false,
			error = "a match is open: the control's arenas take today's spacing, so close every match first",
		}
	end
	busy = name
	if args.background == true then
		task.spawn(function()
			runTrainMark(name)
			busy = nil
		end)
		return { ok = true, mark = name, running = true }
	end
	local started = os.clock()
	local m = runTrainMark(name)
	busy = nil
	return {
		ok = true,
		mark = name,
		pass = m.pass,
		controlFailed = m.controlFailed,
		evidence = m.evidence,
		runs = trainRuns[name],
		marks = trainTally(),
		seconds = round(os.clock() - started),
	}
end

handlers.t176Mark = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "t176Mark is Studio only")
	if not BuildBudget.On() then
		return { ok = false, error = "switch off" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if not BotService.TemplateReady then
		return { ok = false, error = "the bot template is not ready" }
	end
	if #MatchService.ListMatches() > 0 then
		return { ok = false, error = "a match is open: close every match first" }
	end
	local function runIt(): Mark
		local ok, result = pcall(buildCloseMark)
		local m: Mark = if ok
			then result
			else {
				pass = false,
				controlFailed = false,
				evidence = "mark error: " .. tostring(result),
			}
		buildCloseResult = m
		return m
	end
	busy = BUILD_CLOSE_BUSY
	if args.background == true then
		task.spawn(function()
			runIt()
			busy = nil
		end)
		return { ok = true, mark = CHECK_BUILD_CLOSE, running = true }
	end
	local started = os.clock()
	local m = runIt()
	busy = nil
	return {
		ok = true,
		mark = CHECK_BUILD_CLOSE,
		pass = m.pass,
		controlFailed = m.controlFailed,
		evidence = m.evidence,
		runs = buildCloseRuns,
		seconds = round(os.clock() - started),
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function LoadHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"LoadHarness runs in Studio only"
	)
	if initialized then
		return
	end
	initialized = true
	markBaseline = deps.Mark
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	script.Parent:SetAttribute(TRAIN_MARK_ATTRIBUTE, 0)
	local checks: { [string]: (any) -> Check } = {
		[CHECK_QUEUE] = function(): Check
			local ok, r = pcall(c172)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
		[CHECK_LOAD] = function(): Check
			local ok, r = pcall(c174)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
		[CHECK_TRAIN] = function(): Check
			local ok, r = pcall(c175)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
		[CHECK_BUILD_CLOSE] = function(): Check
			local ok, r = pcall(c176)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	BotHarness.Extend({
		checkIds = { CHECK_QUEUE, CHECK_LOAD, CHECK_TRAIN, CHECK_BUILD_CLOSE },
		checks = checks,
		handlers = handlers,
	})
end

return LoadHarness
