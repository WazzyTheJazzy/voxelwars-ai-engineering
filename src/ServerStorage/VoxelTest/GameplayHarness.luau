--!strict
--[[
	GameplayHarness (Studio only)
	=============================
	C170, Release 3 Wave 1, the fight and the fall (scratchpad r3w1/design.md "Tests", contract.md 2.15), added to
	BotHarness the way FeelHarness adds C153. Loaded by MetaHarness. With Config.Gameplay.Enabled false it adds nothing.
	Nine marks, each running its control first: a mark passes only when its control failed (the build before Wave 1
	came back) and its real path then passed. ServerStorage.VoxelTest's GameplayMarks counts the marks passed, 0 to 9.

	  KnockBot     a player's hit throws an idle bot KNOCK_BOT_TRAVEL studs and lifts it KNOCK_BOT_RISE
	  KnockPlayer  a bot's hit moves the idle player's replicated root KNOCK_PLAYER_TRAVEL studs (B1)
	  SprintHit    sprint and hit in one frame: SPRINT_TRAVEL studs, SPRINT_MIN_EXTRA past the same hit walking, and the
	               attacker's Stance is Walk after it
	  Immunity     the player swings at an idle bot from Config.HitInvulnerability past each hit that landed: IMMUNITY_HITS
	               land, and the smallest gap between two of them is IMMUNITY_MIN_GAP or more (Gameplay.HitImmunity)
	  Crit         lifted CRIT_LIFT_STUDS and swinging on the way down: a crit dealing Crit.Multiplier times the grounded
	               hit, which is no crit
	  Fall         every leg reads its mode's FallDamage row first, and a false row fails it. Bed Wars: a FALL_DROP_BLOCKS
	               drop is one "fall" hit of FALL_DROP_DAMAGE with no attacker; hit by the player, then dropped
	               FALL_LETHAL_BLOCKS, that drop's one "fall" hit with no attacker comes before the bot's death, which is a
	               "damage" death credited to the player. Training: a dummy's FALL_DROP_BLOCKS drop is the same one hit.
	               Sky Wars: once the cages are open, a bot's FALL_DROP_BLOCKS drop onto its island is the same one hit.
	               Duels: its row only (a flat floor, nothing to drop from)
	  SpawnSafe    no fall damage from Bed Wars spawn (with a lift inside the grace) and respawn, Sky Wars spawn and cage
	               release, Training spawn and its harness teleports, while the Sky Wars and Training rows are true
	  Gravity      workspace.Gravity is Gravity.Value, and a bot's jump is JUMP_AIRTIME in the air and clears STEP_BLOCKS
	  Refill       Sky Wars with Data.RefillAt = REFILL_TIMES: each refill once, an opened chest opens again, and the
	               guarantee holds on REFILL_ROLLS island rolls

	  Controls     CombatService._Break("Knockback") for the three pushes and Immunity (it puts HitInvulnerability back),
	               _Break("Crit"), FallService._Break("Fall") (every Fall leg must fail under it),
	               FallService._Break("Grace") with a lift of SafeBlocks + SPAWN_LIFT_EXTRA_BLOCKS inside the grace (it must
	               hurt), workspace.Gravity = CONTROL_GRAVITY, and the match's Data.NoRefill. Each is switched back in a
	               pcall-protected finally step, and every mark ends with all of them off.

	Commands (HarnessCall:Invoke(name, args); JSON back):
	  t170Mark { mark = name, background = true? }
	      runs one mark, control then real, in harness matches of its own, and closes them. background answers at once;
	      check C170 then shows the mark running, and its result when it is done
	  tKnockSweep { horizontal = { n }?, vertical = { n }?, sprintBonus = { n }?, trials = n?, victim = "bot" | "player"?,
	                background = true?, read = true? }
	      writes the server's Config.Gameplay.Knockback Horizontal, Vertical and SprintBonus for each combination,
	      measures a KnockBot-style throw (and a sprint throw when sprintBonus is given), and puts the three rows back, on
	      success and on error. A player's hold reads its own client's rows, so only H, V and the bonus sweep for him.
	      read answers the last sweep
	  check C170
	      GameplayMarks 9 of 9
	Every match a command starts is closed before it answers, its bots go with it, and every listener it connects is
	disconnected.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local Theme = require(Shared:WaitForChild("Theme"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local Modes = Server:WaitForChild("Modes")
local BotService = require(Services:WaitForChild("BotService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Reading = { [string]: any }
type Session = { Match: any, Player: Player?, Bots: { any } }
type Capture = {
	Damage: { Reading },
	Deaths: { Reading },
	Spawned: { Reading },
	Refills: { Reading },
	Stops: { () -> () },
}
type Throw = {
	ok: boolean,
	reason: string,
	travel: number,
	rise: number,
	held: boolean,
	sprinted: boolean,
	stance: string?,
}
type Hit = {
	ok: boolean,
	reason: string,
	crit: boolean,
	dealt: number?,
	itemId: string?,
	falling: boolean,
	delay: number,
	lifted: boolean,
	graceLeft: number?, -- FallService's spawn grace at the lift: nil on the grounded hit, or untracked then
	air: string, -- FallService.Debug at the swing
}

-- ─── Bands: design.md's C170 table, the starting bands; Studio tuning moves them here ─────────────────

local KNOCK_BOT_TRAVEL = { 6, 11 } -- studs a player's plain hit throws an idle bot
local KNOCK_BOT_RISE = { 2, 4 } -- studs it rises on the way
local KNOCK_PLAYER_TRAVEL = { 6, 11 } -- studs a bot's hit moves the idle player's replicated root (B1)
local SPRINT_TRAVEL = { 12, 19 } -- studs a sprint hit throws
local SPRINT_MIN_EXTRA = 4 -- studs a sprint hit throws past the same hit walking
-- seconds: the smallest gap between two hits that land on one bot. HitImmunity 0.5 keeps every gap at 0.5 or more;
-- the build before's HitInvulnerability 0.45 lands the swing made 0.45 past a hit, within a frame of it (under this).
local IMMUNITY_MIN_GAP = 0.47
local IMMUNITY_HITS = 6 -- hits that must land in one run, so the smallest of 5 gaps is read
local CRIT_LIFT_STUDS = 8 -- the attacker's lift before a falling swing
local CRIT_HIT_DELAY = 0.15 -- seconds from the lift to the swing, at the least
local FALL_DROP_BLOCKS = 7
local FALL_DROP_DAMAGE = 20 -- (7 - SafeBlocks 3) x PerBlock 5
local FALL_LETHAL_BLOCKS = 25 -- (25 - 3) x 5 = 110, past a full 100
local SPAWN_LIFT_EXTRA_BLOCKS = 2 -- SpawnSafe's lift is SafeBlocks + this: a fall that hurts once the grace is gone
local SPAWN_WATCH_SECONDS = 3 -- watched after a spawn, a respawn and the cage release
local JUMP_AIRTIME = { 0.5, 0.6 } -- seconds a bot's jump is in the air (Gravity.Value 115, JumpHeight 4.3: 0.55)
local STEP_BLOCKS = 1 -- a jump's feet rise past this many blocks
local CONTROL_GRAVITY = 196.2 -- the place's saved workspace.Gravity: the build before Wave 1
local REFILL_TIMES = { 12, 24 } -- the Refill mark's Data.RefillAt, seconds after the match start
local REFILL_ROLLS = 20 -- island rolls the guarantee must hold on

-- ─── The harness's own names, places and timing (test values, not gameplay tunables) ───────────────

local CHECK_ID = "C170"
local MARK_ATTRIBUTE = "GameplayMarks" -- on ServerStorage.VoxelTest: the C170 marks passed
local MARK_NAMES = {
	"KnockBot",
	"KnockPlayer",
	"SprintHit",
	"Immunity",
	"Crit",
	"Fall",
	"SpawnSafe",
	"Gravity",
	"Refill",
}
local HARNESS_SOURCE = "harness" -- every match here starts as BotHarness's start does
local DUELS = "Duels"
local BEDWARS = "BedWars"
local SKYWARS = "SkyWars"
local MELEE_SOURCE = "melee"
local FALL_SOURCE = "fall"
local DAMAGE_CAUSE = "damage" -- CharacterService.TakeDeathCause: every death but the void's
local SKY_ISLAND_TOP = 0 -- Modes.SkyWars builds each island's top on local cell y 0, under its cage on y 3
local WALK = "Walk"
local SPRINT = "Sprint"
local SWORD_KIND = "Sword"
local BLOCK_KIND = "Block"
local SWEEP_BUSY = "tKnockSweep"
local VICTIM_PLAYER = "player"
local VICTIM_BOT = "bot"
-- Duels local cells (a 25 x 15 floor at y 0, walls past x = +-12): the attacker on LANE_FROM, the victim one block on,
-- so every throw runs the floor's length with 22 blocks to the far wall.
local LANE_FROM = Vector3.new(-11, 0, 0)
local LANE_TO = Vector3.new(-10, 0, 0)
local LANE_END = Vector3.new(12, 0, 0)
local HIT_STAND_OFF = 3 -- studs from the player a bot stands for Fall's hit
local TRAINING_STAND_OFF = 7 -- TrainingHarness's STAND_OFF: studs off a dummy, on the spawn's side
local FLAT_EPSILON = 0.1 -- studs: a flat offset shorter than this has no direction
local SETTLE_SECONDS = 0.3 -- a placed bot comes to rest
local PLAYER_SETTLE_SECONDS = 0.6 -- a placed player's replicated root catches up with the server's move
local THROW_WATCH_SECONDS = 1.2 -- the hold ends by MaxHoldSeconds; this also sees the landing and the slide
local HOLD_SECONDS = 0.25 -- a body pinned in the air before a drop: several samples at Fall.SampleSeconds
local LAND_WAIT_SECONDS = 2 -- past a drop's own fall time
local AFTER_LAND_SECONDS = 0.3
local DEATH_WAIT_SECONDS = 1
local LIFT_READY_SECONDS = 1 -- for a new life's first sample, standing
local GRACE_WAIT_SLACK = 1
local RESPAWN_SLACK = 3
local CAGE_SLACK = 2
local TELEPORT_WATCH_SECONDS = 0.5
local LOBBY_RESPAWN_SECONDS = 5
local DAMAGE_OPEN_SECONDS = 10 -- Duels' grace, Sky Wars' cages
local IMMUNITY_SLACK = 0.05
-- The Immunity mark's next swing waits this long after a hit lands: the build before's immunity, so under the control
-- that swing lands at once, and under HitImmunity it is refused and the swing after the rate gate lands.
local IMMUNITY_SWING_AFTER = Config.HitInvulnerability
local IMMUNITY_NEXT_SECONDS = 1 -- the next hit lands within this of the last one, or the run stops short
local STANCE_SLACK = 0.05
local STANCE_TRIES = 5
local JUMP_WATCH_SECONDS = 1.2
local JUMP_LIFT_EPSILON = 0.05 -- studs of feet over the start that count as off the ground
local REFILL_SLACK = 1.5 -- seconds past a refill time before it is judged
local REFILL_BOTS = 2
local FLOOR_TOLERANCE = 0.1 -- studs between the drop column's floor and the floor under the spawn
local DEALT_TOLERANCE = 0.01
local GRAVITY_TOLERANCE = 0.01
local POLL_SECONDS = 0.05
local SWEEP_LIMITS = { 0, 200 } -- studs a second a swept row may take
local SWEEP_MAX_TRIALS = 5
local SWEEP_MAX_THROWS = 60 -- about 100 s, inside a Duels match's 180

local GAMEPLAY = Config.Gameplay -- the table itself: tKnockSweep writes its Knockback rows and CombatService reads them
local HARNESS = Config.Bots.Harness
local STANCE_ATTRIBUTE = Config.Stance.Attribute

local GameplayHarness = {}

local handlers: { [string]: Handler } = {}
local MARKS: { [string]: () -> Mark } = {}
local results: { [string]: Mark } = {}
local sessions: { any } = {} -- every match this harness started and has not closed yet
local found: { [string]: any } = {}
local busy: string? = nil
local lastSweep: { [string]: any }? = nil
local markBaseline: () -> () = function() end
local combatControls: any = CombatService -- _Break is Wave 1's: any keeps this module loadable on an older build

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function firstPlayer(): Player?
	return Players:GetPlayers()[1]
end

-- A Wave 1 module, found at its first use and never waited for: a missing one fails its mark, not MetaHarness's Init.
local function lazy(parent: Instance, name: string): any
	local known = found[name]
	if known then
		return known
	end
	local module = parent:FindFirstChild(name)
	assert(
		module and module:IsA("ModuleScript"),
		"GameplayHarness needs " .. parent:GetFullName() .. "." .. name
	)
	local loaded = require(module :: ModuleScript) :: any
	found[name] = loaded
	return loaded
end

local function fallService(): any
	return lazy(Services, "FallService")
end

local function knockbackHold(): any
	return lazy(Shared, "KnockbackHold")
end

local function modeModule(id: string): any
	return lazy(Modes, id)
end

-- StanceService exists only with Theme.Polish.Enabled.
local function stanceService(): any
	if not Theme.Polish.Enabled then
		return nil
	end
	return lazy(Services, "StanceService")
end

local function round(n: number): number
	return math.round(n * 100) / 100
end

local function inBand(value: number, band: { number }): boolean
	return value >= band[1] and value <= band[2]
end

local function bandText(band: { number }): string
	return string.format("%g-%g", band[1], band[2])
end

local function nameOf(who: any): string
	return if who == nil then "nil" else Participant.Name(who)
end

local function waitFor(seconds: number, test: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if test() then
			return true
		end
		task.wait(POLL_SECONDS)
	end
	return test()
end

-- As waitFor, a frame at a time, for the tests that race a 20 Hz sampler.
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

local function heal(who: any)
	local humanoid = Participant.Humanoid(who)
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
end

local function stanceOf(who: any): string?
	local character = Participant.Character(who)
	local value = if character then character:GetAttribute(STANCE_ATTRIBUTE) else nil
	return if type(value) == "string" then value else nil
end

-- Past the victim's melee immunity, whichever row is in force (_Break("Knockback") puts HitInvulnerability back).
local function immunityWait(): number
	return math.max(GAMEPLAY.HitImmunity, Config.HitInvulnerability) + IMMUNITY_SLACK
end

-- The floor's top under `from`, as FallService finds it: past every character and through what does not collide.
local function floorBelow(from: Vector3, depth: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = Participant.AllCharacters()
	params.RespectCanCollide = true
	local hit = workspace:Raycast(from, Vector3.new(0, -depth, 0), params)
	return if hit then hit.Position.Y else nil
end

-- ─── Events, while a mark runs ─────────────────────────────────────────────

local function capture(): Capture
	local cap: Capture = { Damage = {}, Deaths = {}, Spawned = {}, Refills = {}, Stops = {} }
	local function into(list: { Reading }, event: string)
		table.insert(
			cap.Stops,
			MatchEvents.Connect(event, function(e: Reading)
				local row = table.clone(e)
				row.at = os.clock()
				table.insert(list, row)
			end)
		)
	end
	into(cap.Damage, "Damage")
	into(cap.Deaths, "Death")
	into(cap.Spawned, "Spawned")
	into(cap.Refills, "ChestsRefilled")
	return cap
end

local function release(cap: Capture)
	for _, stop in cap.Stops do
		stop()
	end
	table.clear(cap.Stops)
end

-- body(capture), with every listener disconnected after it, on success and on error.
local function withCapture(body: (Capture) -> any): any
	local cap = capture()
	local ok, result = pcall(body, cap)
	release(cap)
	if not ok then
		error(result, 0)
	end
	return result
end

local function rowsSince(list: { Reading }, since: number, test: (Reading) -> boolean): { Reading }
	local out: { Reading } = {}
	for _, row in list do
		if row.at >= since and test(row) then
			table.insert(out, row)
		end
	end
	return out
end

local function dealtOf(rows: { Reading }): number
	local total = 0
	for _, row in rows do
		total += row.dealt
	end
	return total
end

-- The "fall" hits on anyone in `match` since `since`.
local function fallsIn(cap: Capture, match: any, since: number): { Reading }
	return rowsSince(cap.Damage, since, function(row: Reading): boolean
		return row.source == FALL_SOURCE and table.find(match.Players, row.victim) ~= nil
	end)
end

local function spawnedSince(cap: Capture, who: any, since: number): boolean
	return #rowsSince(cap.Spawned, since, function(row: Reading): boolean
		return row.participant == who
	end) > 0
end

-- on(), body(), then off() in a finally step: the control is off again on success and on error.
local function withControl(on: () -> (), off: () -> (), body: () -> any): any
	local onOk, onError = pcall(on)
	if not onOk then
		pcall(off)
		error("the control did not switch on: " .. tostring(onError), 0)
	end
	local ok, result = pcall(body)
	local offOk, offError = pcall(off)
	if not ok then
		error(result, 0)
	end
	if not offOk then
		error("the control did not switch off: " .. tostring(offError), 0)
	end
	return result
end

local function breakCombat(name: string, on: boolean): () -> ()
	return function()
		combatControls._Break(name, on)
	end
end

local function breakFall(name: string, on: boolean): () -> ()
	return function()
		fallService()._Break(name, on)
	end
end

-- ─── Matches ───────────────────────────────────────────────────────────────

-- Until the player stands in the hub, on a new body when `was` names the one he had in a match.
local function awaitLobby(p: Player, was: Model?)
	waitFor(LOBBY_RESPAWN_SECONDS, function(): boolean
		return MatchService.GetMatch(p) == nil
			and Participant.Humanoid(p) ~= nil
			and (was == nil or p.Character ~= was)
	end)
end

local function toLobby(p: Player): boolean
	QueueService.Leave(p)
	if MatchService.GetMatch(p) then
		local was = p.Character
		MatchService.LeaveMatch(p)
		awaitLobby(p, was)
	end
	return waitFor(HARNESS.LobbyWaitSeconds, function(): boolean
		return MatchService.GetMatch(p) == nil and Participant.Humanoid(p) ~= nil
	end)
end

local function closeSessions()
	local p = firstPlayer()
	local was: Model? = nil
	for _, match in sessions do
		if p and MatchService.GetMatch(p) == match then
			was = p.Character
		end
		if match.State ~= "Closed" then
			pcall(MatchService.Close, match)
		end
	end
	table.clear(sessions)
	if p and was then
		awaitLobby(p, was)
	end
end

-- A harness match of `modeId` with `botCount` idle bots, and the player when `withPlayer`, as BotHarness's start makes
-- one, with `data` merged into match.Data before Build (Studio only, MatchService.Start).
local function startMatch(
	modeId: string,
	botCount: number,
	withPlayer: boolean,
	data: { [string]: any }?
): Session
	local mode = modeModule(modeId)
	local p: Player? = nil
	if withPlayer then
		p = firstPlayer()
		assert(p, "no player in the server")
		assert(toLobby(p :: Player), "the player did not come back to the hub")
	end
	assert(botCount == 0 or BotService.TemplateReady, "the bot template is not ready")
	local bots = BotService.Acquire(botCount, modeId)
	if #bots < botCount then
		for _, bot in bots do
			BotService.Release(bot)
		end
		error("the bot cap is reached", 0)
	end
	local list: { any } = {}
	if p then
		table.insert(list, p)
	end
	for _, bot in bots do
		BotService.SetCommand(bot, { Kind = "Idle" })
		table.insert(list, bot)
	end
	assert(#list > 0, "a match needs someone in it")
	task.spawn(MatchService.Start, mode, list, { Source = HARNESS_SOURCE, Data = data })
	local first = list[1]
	local started = waitFor(HARNESS.StartWaitSeconds, function(): boolean
		local m = MatchService.GetMatch(first)
		return m ~= nil and m.State == "Playing"
	end)
	local match = MatchService.GetMatch(first)
	if match then
		table.insert(sessions, match)
	else
		for _, bot in bots do
			BotService.Release(bot)
		end
	end
	assert(started and match, "the " .. modeId .. " match did not start")
	return { Match = match, Player = p, Bots = bots :: { any } }
end

local function waitDamageOpen(session: Session, attacker: any, victim: any)
	local match = session.Match
	local can = match.Mode.CanDamage
	if can then
		assert(
			waitFor(DAMAGE_OPEN_SECONDS, function(): boolean
				return can(match, attacker, victim) == true
			end),
			"damage never opened in " .. tostring(match.Mode.Id)
		)
	end
end

-- Stands `who` at `at`, still and with no hold. An idle bot's walk goal moves with it, so it never walks back.
local function place(who: any, at: CFrame)
	local character = Participant.Character(who)
	local root = Participant.Root(who)
	if not character or not root then
		return
	end
	knockbackHold().Clear(root)
	character:PivotTo(at)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	local humanoid = Participant.Humanoid(who)
	if humanoid and Participant.IsBot(who) then
		humanoid:MoveTo(at.Position)
	end
end

-- Pins `who` at `at` every frame for `seconds`, then lets it go at rest.
local function holdAt(who: any, at: CFrame, seconds: number): boolean
	local deadline = os.clock() + seconds
	while true do
		local character = Participant.Character(who)
		local root = Participant.Root(who)
		if not character or not root then
			return false
		end
		character:PivotTo(at)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		if os.clock() >= deadline then
			return true
		end
		RunService.Heartbeat:Wait()
	end
end

-- ─── Stance (StanceService.Request is the remote's own path, rate limit included) ─────────────────

-- Sprint, as the remote asks for it. True with the stance on; it never yields after the request that set it.
local function sprintNow(who: any): boolean
	local stance = stanceService()
	if not stance or not Participant.IsPlayer(who) then
		return false
	end
	for _ = 1, STANCE_TRIES do
		task.wait(Config.Meta.Remote.Gaps.Move_Stance + STANCE_SLACK)
		stance.Request(who, SPRINT)
		if stanceOf(who) == SPRINT then
			return true
		end
	end
	return false
end

local function walkNow(who: any)
	local stance = stanceService()
	if not stance or not Participant.IsPlayer(who) or stanceOf(who) ~= SPRINT then
		return
	end
	for _ = 1, STANCE_TRIES do
		task.wait(Config.Meta.Remote.Gaps.Move_Stance + STANCE_SLACK)
		stance.Request(who, WALK)
		if stanceOf(who) ~= SPRINT then
			return
		end
	end
end

-- ─── Throws ────────────────────────────────────────────────────────────────

-- One hit down the Duels lane: the attacker on LANE_FROM, the victim on LANE_TO. travel is the victim's flat distance
-- from the hit to where it is THROW_WATCH_SECONDS later, rise its highest root over the start.
local function throwOnce(session: Session, attacker: any, victim: any, sprint: boolean): Throw
	local match = session.Match
	local hold = knockbackHold()
	if not sprint then
		walkNow(attacker)
	end
	place(attacker, match:StandOn(LANE_FROM.X, LANE_FROM.Y, LANE_FROM.Z, LANE_TO))
	place(victim, match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END))
	heal(attacker)
	heal(victim)
	local settle = if Participant.IsPlayer(attacker) or Participant.IsPlayer(victim)
		then PLAYER_SETTLE_SECONDS
		else SETTLE_SECONDS
	task.wait(math.max(settle, immunityWait()))
	local sprinted = if sprint then sprintNow(attacker) else false
	local root = Participant.Root(victim)
	if not root then
		return {
			ok = false,
			reason = "no victim",
			travel = 0,
			rise = 0,
			held = false,
			sprinted = sprinted,
			stance = stanceOf(attacker),
		}
	end
	local start = root.Position
	local ok, reason = CombatService.Attack(attacker, victim) -- in the frame the sprint was set
	local stance = stanceOf(attacker)
	local held = Participant.IsBot(victim) and hold.Held(root) == true
	local top, last = start.Y, start
	local deadline = os.clock() + THROW_WATCH_SECONDS
	while ok and os.clock() < deadline do
		RunService.Heartbeat:Wait()
		local body = Participant.Root(victim)
		if not body then
			break
		end
		last = body.Position
		top = math.max(top, last.Y)
	end
	return {
		ok = ok,
		reason = reason,
		travel = round(Vector3.new(last.X - start.X, 0, last.Z - start.Z).Magnitude),
		rise = round(top - start.Y),
		held = held,
		sprinted = sprinted,
		stance = stance,
	}
end

local function throwText(t: Throw): string
	return string.format(
		"%s travel=%.2f rise=%.2f held=%s sprinted=%s stance=%s",
		t.reason,
		t.travel,
		t.rise,
		tostring(t.held),
		tostring(t.sprinted),
		tostring(t.stance)
	)
end

local function knockBotJudge(t: Throw): boolean
	return t.ok and inBand(t.travel, KNOCK_BOT_TRAVEL) and inBand(t.rise, KNOCK_BOT_RISE)
end

local function knockPlayerJudge(t: Throw): boolean
	return t.ok and inBand(t.travel, KNOCK_PLAYER_TRAVEL)
end

local function sprintJudge(r: Reading): boolean
	local walk: Throw, sprint: Throw = r.walk, r.sprint
	return walk.ok
		and sprint.ok
		and sprint.sprinted
		and inBand(sprint.travel, SPRINT_TRAVEL)
		and sprint.travel >= walk.travel + SPRINT_MIN_EXTRA
		and sprint.stance == WALK
end

local function duelsWithPlayer(): (Session, Player, any)
	local session = startMatch(DUELS, 1, true, nil)
	local p = session.Player :: Player
	local bot = session.Bots[1]
	waitDamageOpen(session, p, bot)
	waitDamageOpen(session, bot, p)
	return session, p, bot
end

MARKS.KnockBot = function(): Mark
	local session, p, bot = duelsWithPlayer()
	local control: Throw = withControl(
		breakCombat("Knockback", true),
		breakCombat("Knockback", false),
		function(): any
			return throwOnce(session, p, bot, false)
		end
	)
	local real = throwOnce(session, p, bot, false)
	closeSessions()
	return {
		pass = knockBotJudge(real),
		controlFailed = not knockBotJudge(control),
		evidence = string.format(
			"want travel %s rise %s | real %s | control %s",
			bandText(KNOCK_BOT_TRAVEL),
			bandText(KNOCK_BOT_RISE),
			throwText(real),
			throwText(control)
		),
	}
end

MARKS.KnockPlayer = function(): Mark
	local session, p, bot = duelsWithPlayer()
	local control: Throw = withControl(
		breakCombat("Knockback", true),
		breakCombat("Knockback", false),
		function(): any
			return throwOnce(session, bot, p, false)
		end
	)
	local real = throwOnce(session, bot, p, false)
	closeSessions()
	return {
		pass = knockPlayerJudge(real),
		controlFailed = not knockPlayerJudge(control),
		evidence = string.format(
			"want travel %s (replicated root) | real %s | control %s",
			bandText(KNOCK_PLAYER_TRAVEL),
			throwText(real),
			throwText(control)
		),
	}
end

MARKS.SprintHit = function(): Mark
	assert(stanceService(), "SprintHit needs StanceService (Theme.Polish on)")
	local session, p, bot = duelsWithPlayer()
	local function pair(): any
		local walk = throwOnce(session, p, bot, false)
		local sprint = throwOnce(session, p, bot, true)
		walkNow(p)
		return { walk = walk, sprint = sprint }
	end
	local control: Reading =
		withControl(breakCombat("Knockback", true), breakCombat("Knockback", false), pair)
	local real: Reading = pair()
	closeSessions()
	return {
		pass = sprintJudge(real),
		controlFailed = not sprintJudge(control),
		evidence = string.format(
			"want sprint travel %s and %g past walking, stance %s after | real walk %s; sprint %s | control walk %s; sprint %s",
			bandText(SPRINT_TRAVEL),
			SPRINT_MIN_EXTRA,
			WALK,
			throwText(real.walk),
			throwText(real.sprint),
			throwText(control.walk),
			throwText(control.sprint)
		),
	}
end

-- ─── Immunity ──────────────────────────────────────────────────────────────

-- The player's swings at the bot down the lane until IMMUNITY_HITS have landed: the first at once, then each from
-- IMMUNITY_SWING_AFTER past the last hit that landed, every frame (CombatService's rate gate refuses the ones too soon
-- after a swing). After each hit the bot goes back to its spot, healed and with no hold, so every swing is in reach.
-- A gap is the time between two hits that landed.
local function immunityRun(session: Session): Reading
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local spot = match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END)
	walkNow(p)
	place(p, match:StandOn(LANE_FROM.X, LANE_FROM.Y, LANE_FROM.Z, LANE_TO))
	place(bot, spot)
	heal(p)
	heal(bot)
	task.wait(math.max(PLAYER_SETTLE_SECONDS, immunityWait()))
	local landed: { number } = {}
	local refused: { [string]: number } = {}
	local swingAt = os.clock()
	local deadline = swingAt + IMMUNITY_NEXT_SECONDS
	while #landed < IMMUNITY_HITS and os.clock() <= deadline do
		if os.clock() >= swingAt then
			local ok, reason = CombatService.Attack(p, bot)
			if ok then
				-- Read after the hit returned, so it is never before CombatService's own clock for that hit.
				local at = os.clock()
				table.insert(landed, at)
				place(bot, spot)
				heal(bot)
				swingAt = at + IMMUNITY_SWING_AFTER
				deadline = at + IMMUNITY_NEXT_SECONDS
			else
				refused[reason] = (refused[reason] or 0) + 1
			end
		end
		RunService.Heartbeat:Wait()
	end
	local gaps: { number } = {}
	local smallest: number? = nil
	for i = 2, #landed do
		local gap = landed[i] - landed[i - 1]
		table.insert(gaps, gap)
		if smallest == nil or gap < smallest then
			smallest = gap
		end
	end
	return { landed = #landed, gaps = gaps, smallest = smallest, refused = refused }
end

local function immunityJudge(r: Reading): boolean
	local smallest: number? = r.smallest
	return r.landed == IMMUNITY_HITS and smallest ~= nil and smallest >= IMMUNITY_MIN_GAP
end

local function immunityText(r: Reading): string
	local gaps: { string } = {}
	for _, gap in r.gaps do
		table.insert(gaps, string.format("%.3f", gap))
	end
	local refused: { string } = {}
	for reason, n in r.refused do
		table.insert(refused, reason .. "=" .. tostring(n))
	end
	table.sort(refused)
	local smallest: number? = r.smallest
	return string.format(
		"%d of %d landed, gaps [%s], smallest %s, refused {%s}",
		r.landed,
		IMMUNITY_HITS,
		table.concat(gaps, ", "),
		if smallest then string.format("%.3fs", smallest) else "none",
		table.concat(refused, ", ")
	)
end

MARKS.Immunity = function(): Mark
	local session = duelsWithPlayer()
	local control: Reading = withControl(
		breakCombat("Knockback", true),
		breakCombat("Knockback", false),
		function(): any
			return immunityRun(session)
		end
	)
	local real: Reading = immunityRun(session)
	closeSessions()
	return {
		pass = immunityJudge(real),
		controlFailed = not immunityJudge(control),
		evidence = string.format(
			"want %d hits on the bot, the smallest gap %gs or more (HitImmunity %g; the build before %g) | real %s | control %s",
			IMMUNITY_HITS,
			IMMUNITY_MIN_GAP,
			GAMEPLAY.HitImmunity,
			Config.HitInvulnerability,
			immunityText(real),
			immunityText(control)
		),
	}
end

-- ─── Crit ──────────────────────────────────────────────────────────────────

-- Before a lift: until FallService tracks the player with its spawn grace spent, as the Fall mark waits. Inside the
-- grace every sample starts the fall over, so no swing there is falling.
local CRIT_GRACE_DEADLINE = GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK

-- The grace `who` has left once FallService tracks it with the grace spent, CRIT_GRACE_DEADLINE at the latest; nil
-- while it is still untracked.
local function critGraceLeft(fall: any, who: any): number?
	waitFor(CRIT_GRACE_DEADLINE, function(): boolean
		local d = fall.Debug(who)
		return d.tracked and d.graceLeft <= 0
	end)
	local d = fall.Debug(who)
	return if d.tracked then d.graceLeft else nil
end

-- What FallService holds for `who` now, for the evidence: which of Falling's tests a swing met.
local function airText(fall: any, who: any): string
	local d = fall.Debug(who)
	if not d.tracked then
		return "untracked"
	end
	return string.format(
		"airborne=%s air=%.2fs vy=%.1f drop=%.2f",
		tostring(d.airborne),
		d.airSeconds,
		d.vy,
		d.peakY - d.feetY
	)
end

-- The player's hit on the bot down the lane: standing, or lifted CRIT_LIFT_STUDS and swinging on the way down, as
-- soon as FallService.Falling (CombatService's own air probe) says so. The lift is the server's move of a client-owned
-- root, so the server can see its fall up to PLAYER_SETTLE_SECONDS late: the swing waits for Falling that long plus
-- the lift's own fall time at workspace.Gravity, then swings, falling or not.
local function critHit(session: Session, cap: Capture, lifted: boolean): Hit
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local fall = fallService()
	walkNow(p)
	place(p, match:StandOn(LANE_FROM.X, LANE_FROM.Y, LANE_FROM.Z, LANE_TO))
	place(bot, match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END))
	heal(p)
	heal(bot)
	task.wait(math.max(PLAYER_SETTLE_SECONDS, immunityWait()))
	local delay = 0
	local graceLeft: number? = nil
	if lifted then
		graceLeft = critGraceLeft(fall, p)
		local character = Participant.Character(p)
		if character then
			character:PivotTo(character:GetPivot() + Vector3.new(0, CRIT_LIFT_STUDS, 0))
		end
		local liftedAt = os.clock()
		local window = PLAYER_SETTLE_SECONDS + math.sqrt(2 * CRIT_LIFT_STUDS / workspace.Gravity)
		task.wait(CRIT_HIT_DELAY)
		waitFrames(math.max(0, window - (os.clock() - liftedAt)), function(): boolean
			return fall.Falling(p) == true
		end)
		delay = os.clock() - liftedAt
	end
	local falling = fall.Falling(p) == true
	local air = airText(fall, p) -- no yield from here to the swing: the sample Attack's probe reads
	local since = os.clock()
	local ok, reason = CombatService.Attack(p, bot)
	local rows = rowsSince(cap.Damage, since, function(row: Reading): boolean
		return row.attacker == p and row.victim == bot and row.source == MELEE_SOURCE
	end)
	local e = rows[1]
	return {
		ok = ok,
		reason = reason,
		crit = e ~= nil and e.crit == true,
		dealt = if e then e.dealt else nil,
		itemId = if e then e.itemId else nil,
		falling = falling,
		delay = round(delay),
		lifted = lifted,
		graceLeft = if graceLeft then round(graceLeft) else nil,
		air = air,
	}
end

local function hitText(h: Hit): string
	local grace = if not h.lifted
		then "none"
		elseif h.graceLeft then string.format("%.2fs", h.graceLeft)
		else "untracked"
	return string.format(
		"%s crit=%s dealt=%s item=%s falling=%s after=%.2fs grace at lift=%s, at swing %s",
		h.reason,
		tostring(h.crit),
		if h.dealt then string.format("%.2f", h.dealt) else "none",
		tostring(h.itemId),
		tostring(h.falling),
		h.delay,
		grace,
		h.air
	)
end

local function critJudge(r: Reading): boolean
	local ground: Hit, lifted: Hit = r.ground, r.lifted
	local groundDealt, liftedDealt = ground.dealt, lifted.dealt
	return ground.ok
		and lifted.ok
		and not ground.crit
		and lifted.crit
		and groundDealt ~= nil
		and liftedDealt ~= nil
		and math.abs(liftedDealt - groundDealt * GAMEPLAY.Crit.Multiplier) <= DEALT_TOLERANCE
end

MARKS.Crit = function(): Mark
	local session = duelsWithPlayer()
	local function pair(): any
		return withCapture(function(cap: Capture): any
			return { ground = critHit(session, cap, false), lifted = critHit(session, cap, true) }
		end)
	end
	local control: Reading =
		withControl(breakCombat("Crit", true), breakCombat("Crit", false), pair)
	local real: Reading = pair()
	closeSessions()
	return {
		pass = critJudge(real),
		controlFailed = not critJudge(control),
		evidence = string.format(
			"want the lifted hit crit at x%g of the grounded one | real ground %s; lifted %s | control ground %s; lifted %s",
			GAMEPLAY.Crit.Multiplier,
			hitText(real.ground),
			hitText(real.lifted),
			hitText(control.ground),
			hitText(control.lifted)
		),
	}
end

-- ─── Fall ──────────────────────────────────────────────────────────────────

-- `who`'s own team spawn in `match` (Bed Wars, Sky Wars).
local function teamSpawn(match: any, who: any): CFrame
	local team = match:GetTeam(who)
	assert(team and team.Data.Spawn, "the bot has no team spawn")
	return team.Data.Spawn
end

-- Where `who` stands on its own Sky Wars island once the cages are gone: the island's top, under its cage.
local function islandStand(match: any, who: any): CFrame
	local cell = Grid.ToCell(teamSpawn(match, who).Position) - match.Arena.OriginCell
	return match:StandOn(cell.X, SKY_ISLAND_TOP, cell.Z)
end

-- Until FallService tracks `who` with its spawn grace spent: inside the grace a pinned body's fall starts over at
-- every sample, so every drop waits it out.
local function awaitGraceEnd(who: any)
	local fall = fallService()
	assert(
		waitFor(GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK, function(): boolean
			local d = fall.Debug(who)
			return d.tracked and d.graceLeft <= 0
		end),
		"the bot's spawn grace never ended"
	)
end

-- The bot stood at `stand`, then pinned with its feet exactly `blocks` blocks over that floor and let go.
local function dropFrom(bot: any, stand: CFrame, blocks: number, cap: Capture): Reading
	local fall = fallService()
	local rows = GAMEPLAY.Fall
	place(bot, stand)
	task.wait(SETTLE_SECONDS)
	local character = Participant.Character(bot)
	local feet = CharacterRig.FeetY(character)
	assert(character and feet, "the bot has no body")
	local at = stand.Position
	local floorY = floorBelow(
		Vector3.new(at.X, feet + rows.RayUpStuds, at.Z),
		rows.RayUpStuds + rows.RayDownStuds
	)
	assert(floorY, "no floor under the bot's stand")
	local height = blocks * Config.BLOCK
	local pinned = character:GetPivot() + Vector3.new(0, floorY + height - feet, 0)
	-- The column must be clear: the first floor under the pinned feet is the stand's.
	local columnY = floorBelow(Vector3.new(at.X, floorY + height, at.Z), height + Config.BLOCK)
	assert(
		columnY and math.abs(columnY - floorY) <= FLOOR_TOLERANCE,
		"the drop column is blocked at " .. tostring(columnY)
	)
	assert(holdAt(bot, pinned, HOLD_SECONDS), "the bot lost its body in the pin")
	local released = os.clock()
	local fallSeconds = math.sqrt(2 * height / workspace.Gravity)
	waitFrames(fallSeconds + LAND_WAIT_SECONDS, function(): boolean
		return os.clock() - released >= fallSeconds and not fall.Debug(bot).airborne
	end)
	task.wait(AFTER_LAND_SECONDS)
	local falls = rowsSince(cap.Damage, released, function(row: Reading): boolean
		return row.victim == bot and row.source == FALL_SOURCE
	end)
	return { blocks = blocks, floorY = round(floorY), falls = falls }
end

-- The bot set beside the player, toward the arena's middle, and the player's hit on it.
local function hitBeside(session: Session, p: Player, bot: any): Reading
	local root = Participant.Root(p)
	assert(root, "the player has no body")
	local middle = session.Match:WorldAt(0, 0, 0)
	local flat = Vector3.new(middle.X - root.Position.X, 0, middle.Z - root.Position.Z)
	local dir = if flat.Magnitude > FLAT_EPSILON then flat.Unit else Vector3.xAxis
	local at = root.Position + dir * HIT_STAND_OFF
	place(bot, CFrame.lookAt(at, Vector3.new(root.Position.X, at.Y, root.Position.Z)))
	heal(bot)
	task.wait(math.max(SETTLE_SECONDS, immunityWait()))
	waitDamageOpen(session, p, bot)
	local ok, reason = CombatService.Attack(p, bot)
	return { ok = ok, reason = reason }
end

-- One FALL_DROP_BLOCKS drop: exactly one "fall" hit of FALL_DROP_DAMAGE, with no attacker.
local function dropJudge(drop: Reading): boolean
	local falls: { Reading } = drop.falls
	local first = falls[1]
	return #falls == 1
		and first.attacker == nil
		and math.abs(first.dealt - FALL_DROP_DAMAGE) <= DEALT_TOLERANCE
end

-- Bed Wars: the drop, the player's hit, then the lethal drop, whose one "fall" hit with no attacker comes before the
-- bot's death. That death is a "damage" death (never the void's) credited to the player.
local function bedFallJudge(bed: Reading): boolean
	local lethal: { Reading } = bed.lethal.falls
	local fatal = lethal[1]
	local death = bed.death
	return Config.Modes.BedWars.FallDamage == true
		and dropJudge(bed.seven)
		and bed.hit.ok
		and #lethal == 1
		and fatal.attacker == nil
		and death ~= nil
		and death.at >= fatal.at
		and death.cause == DAMAGE_CAUSE
		and death.killer == bed.player
end

local function trainingFallJudge(training: Reading): boolean
	return Config.Training.FallDamage == true and (training.skipped or dropJudge(training.seven))
end

local function skyFallJudge(sky: Reading): boolean
	return Config.Modes.SkyWars.FallDamage == true and sky.released and dropJudge(sky.seven)
end

-- Every leg, and Duels' row: Duels is a flat floor with nothing to drop from, so its row is all there is to read.
local function fallJudge(r: Reading): boolean
	return Config.Modes.Duels.FallDamage == true
		and bedFallJudge(r.bed)
		and trainingFallJudge(r.training)
		and skyFallJudge(r.sky)
end

-- The control failed only when every leg it measured failed (a skipped Training leg measures nothing).
local function fallControlFailed(r: Reading): boolean
	return not bedFallJudge(r.bed)
		and (r.training.skipped or not trainingFallJudge(r.training))
		and not skyFallJudge(r.sky)
end

local function rowText(row: any): string
	return if row == true then "on" else "OFF"
end

local function dropText(drop: Reading): string
	local first = drop.falls[1]
	return string.format(
		"drop %d onto %.2f: fall hits=%d dealt=%.2f attacker=%s",
		drop.blocks,
		drop.floorY,
		#drop.falls,
		dealtOf(drop.falls),
		if first then nameOf(first.attacker) else "none"
	)
end

local function fallText(r: Reading): string
	local bed, training, sky = r.bed, r.training, r.sky
	local lethal, death = bed.lethal, bed.death
	return string.format(
		"Bed Wars %s | hit %s | drop %d: fall hits=%d dealt=%.2f | death killer=%s cause=%s | Training %s | Sky Wars released %s, %s",
		dropText(bed.seven),
		tostring(bed.hit.reason),
		lethal.blocks,
		#lethal.falls,
		dealtOf(lethal.falls),
		if death then nameOf(death.killer) else "no death",
		if death then tostring(death.cause) else "none",
		if training.skipped then "skipped (Polish off)" else dropText(training.seven),
		tostring(sky.released),
		dropText(sky.seven)
	)
end

-- Bed Wars, the player and one idle bot: the drop from its spawn, the player's hit, the lethal drop and the death.
local function bedWarsFall(cap: Capture): Reading
	local session = startMatch(BEDWARS, 1, true, nil)
	local p = session.Player :: Player
	local bot = session.Bots[1]
	awaitGraceEnd(bot)
	local stand = teamSpawn(session.Match, bot)
	local seven = dropFrom(bot, stand, FALL_DROP_BLOCKS, cap)
	heal(bot)
	local hit = hitBeside(session, p, bot)
	local since = os.clock()
	local lethal = dropFrom(bot, stand, FALL_LETHAL_BLOCKS, cap)
	local function death(): Reading?
		return rowsSince(cap.Deaths, since, function(row: Reading): boolean
			return row.victim == bot
		end)[1]
	end
	waitFor(DEATH_WAIT_SECONDS, function(): boolean
		return death() ~= nil
	end)
	local reading = { player = p, seven = seven, hit = hit, lethal = lethal, death = death() }
	closeSessions()
	return reading
end

-- Training's own start (TrainingService.StartArena, the gate's path) for the player back in the hub, until it plays.
local function startTraining(p: Player): any
	local match = lazy(Services, "TrainingService").StartArena(p, HARNESS_SOURCE)
	assert(match, "Training did not start")
	table.insert(sessions, match)
	assert(
		waitFor(HARNESS.StartWaitSeconds, function(): boolean
			return match.State == "Playing"
		end),
		"Training did not reach Playing"
	)
	return match
end

-- Training: the first dummy's drop at its own post. There is no Training arena without Polish.
local function trainingFall(cap: Capture): Reading
	if not Theme.Polish.Enabled then
		return { skipped = true }
	end
	local p = firstPlayer() :: Player
	assert(p ~= nil, "no player in the server")
	assert(toLobby(p), "the player did not come back to the hub")
	local match = startTraining(p)
	local dummy = match.Data.Dummies[1]
	assert(dummy, "Training has no dummy")
	assert(
		waitFor(LIFT_READY_SECONDS, function(): boolean
			return match:IsAlive(dummy.Bot)
		end),
		"Training's first dummy is not standing"
	)
	awaitGraceEnd(dummy.Bot)
	local seven = dropFrom(dummy.Bot, dummy.Home, FALL_DROP_BLOCKS, cap)
	closeSessions()
	return { skipped = false, seven = seven }
end

-- Sky Wars, idle bots only: once the cages are open, a bot's drop onto its own island. The stand moves it there
-- whether or not its fall off the cage floor (3 blocks, which deals nothing) has landed yet.
local function skyWarsFall(cap: Capture): Reading
	local session = startMatch(SKYWARS, Config.Modes.SkyWars.MinPlayers, false, nil)
	local match = session.Match
	local bot = session.Bots[1]
	local released = waitFor(Config.Modes.SkyWars.CageTime + CAGE_SLACK, function(): boolean
		return match.Data.Released == true
	end)
	assert(released, "the Sky Wars cages never opened")
	awaitGraceEnd(bot)
	local seven = dropFrom(bot, islandStand(match, bot), FALL_DROP_BLOCKS, cap)
	closeSessions()
	return { released = released, seven = seven }
end

MARKS.Fall = function(): Mark
	-- Each run is its own matches, one leg after another: the player cannot be in Bed Wars and Training at once.
	local function run(): any
		return withCapture(function(cap: Capture): any
			return { bed = bedWarsFall(cap), training = trainingFall(cap), sky = skyWarsFall(cap) }
		end)
	end
	local control: Reading = withControl(breakFall("Fall", true), breakFall("Fall", false), run)
	local real: Reading = run()
	return {
		pass = fallJudge(real),
		controlFailed = fallControlFailed(control),
		evidence = string.format(
			"rows Bed Wars %s, Training %s, Sky Wars %s, Duels %s | want each drop one fall hit of %g with no attacker, and the Bed Wars lethal drop's one fall hit before a %s death credited to the player | real %s | control %s",
			rowText(Config.Modes.BedWars.FallDamage),
			rowText(Config.Training.FallDamage),
			rowText(Config.Modes.SkyWars.FallDamage),
			rowText(Config.Modes.Duels.FallDamage),
			FALL_DROP_DAMAGE,
			DAMAGE_CAUSE,
			fallText(real),
			fallText(control)
		),
	}
end

-- ─── SpawnSafe ─────────────────────────────────────────────────────────────

-- A new life's bot, lifted SafeBlocks + SPAWN_LIFT_EXTRA_BLOCKS once it stands at its first sample, inside its grace.
local function liftInGrace(bot: any, cap: Capture): Reading
	local fall = fallService()
	waitFrames(LIFT_READY_SECONDS, function(): boolean
		local d = fall.Debug(bot)
		return d.tracked and not d.airborne
	end)
	local graceLeft = fall.Debug(bot).graceLeft
	local character = Participant.Character(bot)
	local root = Participant.Root(bot)
	assert(character and root, "the bot has no body")
	local height = (GAMEPLAY.Fall.SafeBlocks + SPAWN_LIFT_EXTRA_BLOCKS) * Config.BLOCK
	knockbackHold().Clear(root)
	character:PivotTo(character:GetPivot() + Vector3.new(0, height, 0))
	root.AssemblyLinearVelocity = Vector3.zero
	local liftedAt = os.clock()
	local fallSeconds = math.sqrt(2 * height / workspace.Gravity)
	waitFrames(fallSeconds + LAND_WAIT_SECONDS, function(): boolean
		return os.clock() - liftedAt >= fallSeconds and not fall.Debug(bot).airborne
	end)
	task.wait(AFTER_LAND_SECONDS)
	local falls = rowsSince(cap.Damage, liftedAt, function(row: Reading): boolean
		return row.victim == bot and row.source == FALL_SOURCE
	end)
	return {
		graceLeft = round(graceLeft),
		fallSeconds = round(fallSeconds),
		dealt = dealtOf(falls),
	}
end

local function bedWarsSpawns(cap: Capture): Reading
	local since = os.clock()
	local session = startMatch(BEDWARS, 1, true, nil)
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local lift = liftInGrace(bot, cap)
	task.wait(math.max(0, match.StartedAt + SPAWN_WATCH_SECONDS - os.clock()))
	local startFalls = fallsIn(cap, match, since)
	-- Both die with their beds standing, and both come back.
	local diedAt = os.clock()
	for _, who in { p, bot } :: { any } do
		local humanoid = Participant.Humanoid(who)
		if humanoid then
			humanoid.Health = 0
		end
	end
	local back = waitFor(Config.Modes.BedWars.RespawnTime + RESPAWN_SLACK, function(): boolean
		return spawnedSince(cap, p, diedAt) and spawnedSince(cap, bot, diedAt)
	end)
	task.wait(SPAWN_WATCH_SECONDS)
	local respawnFalls = fallsIn(cap, match, diedAt)
	closeSessions()
	return {
		lift = lift,
		startFalls = #startFalls,
		startDealt = dealtOf(startFalls),
		respawned = back,
		respawnFalls = #respawnFalls,
		respawnDealt = dealtOf(respawnFalls),
	}
end

local function skyWarsSpawns(cap: Capture): Reading
	local since = os.clock()
	local session = startMatch(SKYWARS, 1, true, nil)
	local match = session.Match
	local released = waitFor(Config.Modes.SkyWars.CageTime + CAGE_SLACK, function(): boolean
		return match.Data.Released == true
	end)
	task.wait(SPAWN_WATCH_SECONDS)
	local falls = fallsIn(cap, match, since)
	closeSessions()
	return { released = released, falls = #falls, dealt = dealtOf(falls) }
end

-- TrainingHarness's standNear: STAND_OFF studs off a world position, on the spawn's side, at the spawn's height.
local function trainingStandNear(p: Player, match: any, target: Vector3)
	local from = match.Data.Spawn.Position
	local flat = Vector3.new(from.X - target.X, 0, from.Z - target.Z)
	local dir = if flat.Magnitude > FLAT_EPSILON then flat.Unit else Vector3.zAxis
	local at = target + dir * TRAINING_STAND_OFF
	place(
		p,
		CFrame.lookAt(Vector3.new(at.X, from.Y, at.Z), Vector3.new(target.X, from.Y, target.Z))
	)
end

-- Training's own start (TrainingService.StartArena, the gate's path), then the moves TrainingHarness makes.
local function trainingSpawns(cap: Capture): Reading
	if not Theme.Polish.Enabled then
		return { skipped = true } -- no Training arena without Polish
	end
	local p = firstPlayer() :: Player
	assert(p ~= nil, "no player in the server")
	assert(toLobby(p), "the player did not come back to the hub")
	local since = os.clock()
	local match = startTraining(p)
	task.wait(SPAWN_WATCH_SECONDS)
	local spawnFalls = fallsIn(cap, match, since)
	local movedAt = os.clock()
	local moves = 0
	for _, dummy in match.Data.Dummies do
		if match:IsAlive(dummy.Bot) then
			place(dummy.Bot, dummy.Home)
			local root = Participant.Root(dummy.Bot)
			if root then
				trainingStandNear(p, match, root.Position)
				moves += 1
			end
			task.wait(TELEPORT_WATCH_SECONDS)
		end
	end
	place(p, match.Data.Spawn)
	task.wait(TELEPORT_WATCH_SECONDS)
	local moveFalls = fallsIn(cap, match, movedAt)
	closeSessions()
	return {
		skipped = false,
		spawnFalls = #spawnFalls,
		moves = moves,
		moveFalls = #moveFalls,
		dealt = dealtOf(spawnFalls) + dealtOf(moveFalls),
	}
end

-- The lift inside the grace hurt nobody, and it landed while the grace still ran.
local function liftSafe(lift: Reading): boolean
	return lift.dealt == 0 and lift.graceLeft > lift.fallSeconds + GAMEPLAY.Fall.SampleSeconds
end

local function liftText(lift: Reading): string
	return string.format(
		"lift %d blocks with %.2fs of grace, falling %.2fs: fall dealt %.2f",
		GAMEPLAY.Fall.SafeBlocks + SPAWN_LIFT_EXTRA_BLOCKS,
		lift.graceLeft,
		lift.fallSeconds,
		lift.dealt
	)
end

MARKS.SpawnSafe = function(): Mark
	-- The control: no grace, so the same lift inside the window must hurt.
	local control: Reading = withControl(
		breakFall("Grace", true),
		breakFall("Grace", false),
		function(): any
			return withCapture(function(cap: Capture): any
				local session = startMatch(BEDWARS, 1, true, nil)
				local lift = liftInGrace(session.Bots[1], cap)
				closeSessions()
				return lift
			end)
		end
	)
	local real: Reading = withCapture(function(cap: Capture): any
		return { bed = bedWarsSpawns(cap), sky = skyWarsSpawns(cap), training = trainingSpawns(cap) }
	end)
	local bed, sky, training = real.bed, real.sky, real.training
	-- The Sky Wars and Training legs mean "safe" only while those modes really take fall damage.
	local rowsOn = Config.Modes.SkyWars.FallDamage == true and Config.Training.FallDamage == true
	local pass = rowsOn
		and liftSafe(bed.lift)
		and bed.startFalls == 0
		and bed.respawned
		and bed.respawnFalls == 0
		and sky.released
		and sky.falls == 0
		and (
			training.skipped
			or (training.spawnFalls == 0 and training.moves > 0 and training.moveFalls == 0)
		)
	return {
		pass = pass,
		controlFailed = control.dealt > 0,
		evidence = string.format(
			"Bed Wars %s, spawn falls %d, respawned %s, respawn falls %d | Sky Wars (row %s) released %s, falls %d | Training (row %s) %s | control (no grace) %s",
			liftText(bed.lift),
			bed.startFalls,
			tostring(bed.respawned),
			bed.respawnFalls,
			rowText(Config.Modes.SkyWars.FallDamage),
			tostring(sky.released),
			sky.falls,
			rowText(Config.Training.FallDamage),
			if training.skipped
				then "skipped (Polish off)"
				else string.format(
					"spawn falls %d, %d moves, move falls %d",
					training.spawnFalls,
					training.moves,
					training.moveFalls
				),
			liftText(control)
		),
	}
end

-- ─── Gravity ───────────────────────────────────────────────────────────────

-- One standing bot's jump: the seconds its feet are off the floor and how high they go.
local function jumpOnce(session: Session): Reading
	local match = session.Match
	local bot = session.Bots[1]
	place(bot, match:StandOn(LANE_TO.X, LANE_TO.Y, LANE_TO.Z, LANE_END))
	task.wait(SETTLE_SECONDS)
	local humanoid = Participant.Humanoid(bot)
	local startFeet = CharacterRig.FeetY(Participant.Character(bot))
	assert(humanoid and startFeet, "the bot has no body")
	local leftAt: number?, landedAt: number? = nil, nil
	local top = startFeet
	local deadline = os.clock() + JUMP_WATCH_SECONDS
	while os.clock() < deadline do
		if not leftAt then
			humanoid.Jump = true
		end
		RunService.Heartbeat:Wait()
		local feet = CharacterRig.FeetY(Participant.Character(bot))
		if not feet then
			break
		end
		top = math.max(top, feet)
		local up = feet - startFeet > JUMP_LIFT_EPSILON
		if not leftAt then
			if up then
				leftAt = os.clock()
			end
		elseif not up then
			landedAt = os.clock()
			break
		end
	end
	return {
		gravity = workspace.Gravity,
		airtime = if leftAt and landedAt then round(landedAt - leftAt) else nil,
		rise = round(top - startFeet),
	}
end

local function gravityJudge(r: Reading): boolean
	return math.abs(r.gravity - GAMEPLAY.Gravity.Value) <= GRAVITY_TOLERANCE
		and r.airtime ~= nil
		and inBand(r.airtime, JUMP_AIRTIME)
		and r.rise >= STEP_BLOCKS * Config.BLOCK
end

local function jumpText(r: Reading): string
	return string.format(
		"gravity %g airtime %s rise %.2f",
		r.gravity,
		if r.airtime then string.format("%.2fs", r.airtime) else "no jump",
		r.rise
	)
end

MARKS.Gravity = function(): Mark
	local session = startMatch(DUELS, 2, false, nil)
	local saved = workspace.Gravity
	local control: Reading = withControl(function()
		workspace.Gravity = CONTROL_GRAVITY
	end, function()
		workspace.Gravity = saved
	end, function(): any
		return jumpOnce(session)
	end)
	local real: Reading = jumpOnce(session)
	closeSessions()
	return {
		pass = gravityJudge(real),
		controlFailed = not gravityJudge(control),
		evidence = string.format(
			"want gravity %g, airtime %s, rise %g+ | real %s | control %s",
			GAMEPLAY.Gravity.Value,
			bandText(JUMP_AIRTIME),
			STEP_BLOCKS * Config.BLOCK,
			jumpText(real),
			jumpText(control)
		),
	}
end

-- ─── Refill ────────────────────────────────────────────────────────────────

local function islandChest(match: any): number?
	for index, chest in match.Data.Chests or {} do
		if chest.Island == true then
			return index
		end
	end
	return nil
end

-- A bot stood on chest `index`, inside its range, then SkyWars.OpenChest: the path a bot's own open takes.
local function openChest(skyWars: any, match: any, opener: any, index: number): (boolean, string)
	local chest = match.Data.Chests[index]
	local cell = Grid.ToCell(chest.Record.Part.Position) - match.Arena.OriginCell
	place(opener, match:StandOn(cell.X, cell.Y, cell.Z))
	task.wait(SETTLE_SECONDS)
	return skyWars.OpenChest(match, opener, index)
end

-- Modes.SkyWars.Guarantee in one roll: a sword, Blocks of one block, an armour piece.
local function guaranteeHeld(rolls: { Reading }): boolean
	local want = Config.Modes.SkyWars.Guarantee
	local sword, blocks, armour = not want.Sword, want.Blocks <= 0, not want.Armour
	for _, roll in rolls do
		local item = if roll.Item then (Items :: any)[roll.Item] else nil
		if roll.Armor then
			armour = true
		elseif item and item.Kind == SWORD_KIND then
			sword = true
		elseif item and item.Kind == BLOCK_KIND and roll.Amount >= want.Blocks then
			blocks = true
		end
	end
	return sword and blocks and armour
end

-- A Sky Wars match of idle bots with Data.RefillAt = REFILL_TIMES (and Data.NoRefill for the control): an island
-- chest opened after the cages, opened again past the last time judged, the refills seen, and REFILL_ROLLS rolls.
local function refillRun(noRefill: boolean): Reading
	return withCapture(function(cap: Capture): any
		local data: { [string]: any } = { RefillAt = table.clone(REFILL_TIMES) }
		if noRefill then
			data.NoRefill = true
		end
		local skyWars = modeModule(SKYWARS)
		local session = startMatch(SKYWARS, REFILL_BOTS, false, data)
		local match = session.Match
		local opener = session.Bots[1]
		local released = waitFor(Config.Modes.SkyWars.CageTime + CAGE_SLACK, function(): boolean
			return match.Data.Released == true
		end)
		local index = islandChest(match)
		assert(index, "no island chest")
		local firstOk, firstReason = openChest(skyWars, match, opener, index)
		-- The control has failed once its first time passes with no refill; the real path is judged past the last.
		local horizon = REFILL_TIMES[if noRefill then 1 else #REFILL_TIMES] + REFILL_SLACK
		task.wait(math.max(0, match.StartedAt + horizon - os.clock()))
		local elapsed = os.clock() - match.StartedAt
		local secondOk, secondReason = openChest(skyWars, match, opener, index)
		local held = 0
		for _ = 1, REFILL_ROLLS do
			if guaranteeHeld(skyWars._RollLoot(match, index)) then
				held += 1
			end
		end
		local refills: { Reading } = {}
		for _, row in cap.Refills do
			if row.match == match then
				table.insert(refills, {
					refill = row.refill,
					reopened = row.reopened,
					after = round(row.at - match.StartedAt),
				})
			end
		end
		closeSessions()
		return {
			released = released,
			firstOk = firstOk,
			firstReason = firstReason,
			secondOk = secondOk,
			secondReason = secondReason,
			held = held,
			refills = refills,
			elapsed = round(elapsed),
		}
	end)
end

-- Each time due by the reading came once, in order and not early; both opens worked; every roll held the guarantee.
local function refillJudge(r: Reading): boolean
	local due = 0
	for _, t in REFILL_TIMES do
		if t + Config.Match.TickInterval <= r.elapsed then
			due += 1
		end
	end
	local refills: { Reading } = r.refills
	if #refills ~= due then
		return false
	end
	for i, row in refills do
		if row.refill ~= i or row.after < REFILL_TIMES[i] then
			return false
		end
	end
	return r.released and r.firstOk and r.secondOk and r.held == REFILL_ROLLS
end

local function refillText(r: Reading): string
	local seen: { string } = {}
	for _, row in r.refills do
		table.insert(
			seen,
			string.format("#%d at %.2fs reopened %d", row.refill, row.after, row.reopened)
		)
	end
	return string.format(
		"open %s, again at %.2fs %s, refills [%s], guarantee %d/%d",
		r.firstReason,
		r.elapsed,
		r.secondReason,
		table.concat(seen, "; "),
		r.held,
		REFILL_ROLLS
	)
end

MARKS.Refill = function(): Mark
	-- The control is the match's own Data.NoRefill: it lives and ends with that match, which refillRun closes.
	local control: Reading = withControl(function() end, closeSessions, function(): any
		return refillRun(true)
	end)
	local real: Reading = refillRun(false)
	return {
		pass = refillJudge(real),
		controlFailed = not refillJudge(control),
		evidence = string.format(
			"Data.RefillAt {%g, %g} | real %s | control (NoRefill) %s",
			REFILL_TIMES[1],
			REFILL_TIMES[2],
			refillText(real),
			refillText(control)
		),
	}
end

-- ─── Running marks ─────────────────────────────────────────────────────────

-- Every control off, the player walking, every match this harness started closed.
local function restoreAll()
	pcall(breakCombat("Knockback", false))
	pcall(breakCombat("Crit", false))
	local module = Services:FindFirstChild("FallService")
	if module and module:IsA("ModuleScript") then
		pcall(function()
			local fall = require(module) :: any
			fall._Break("Fall", false)
			fall._Break("Grace", false)
		end)
	end
	local p = firstPlayer()
	if p then
		pcall(walkNow, p)
	end
	closeSessions()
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
	local ok, result = pcall(MARKS[name])
	pcall(restoreAll)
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

local function c170(): Check
	local passed = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = results[name]
		local state: string
		if busy == name then
			state = "running"
		elseif not m then
			state = "not run: t170Mark { mark = '" .. name .. "' }"
		elseif m.pass and m.controlFailed then
			state = "pass"
		else
			state = string.format(
				"FAIL (real %s, control %s) %s",
				if m.pass then "passed" else "failed",
				if m.controlFailed then "failed" else "PASSED",
				m.evidence
			)
		end
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = passed == #MARK_NAMES,
		evidence = string.format("GameplayMarks %d of %d; ", passed, #MARK_NAMES)
			.. table.concat(parts, " | "),
	}
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t170Mark = function(args: { [string]: any }): { [string]: any }
	local name = args.mark
	if type(name) ~= "string" or not MARKS[name] then
		return { ok = false, error = "mark is one of " .. table.concat(MARK_NAMES, ", ") }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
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
		marks = tally(),
		seconds = round(os.clock() - started),
	}
end

-- A list of row values from a command, each a number inside SWEEP_LIMITS; nil means the row as it is now.
local function numberList(value: any, current: number): ({ number }?, string?)
	if value == nil then
		return { current }, nil
	end
	if type(value) ~= "table" then
		return nil, "a list of numbers"
	end
	local list: { number } = {}
	for _, v in value do
		if type(v) ~= "number" or v ~= v or v < SWEEP_LIMITS[1] or v > SWEEP_LIMITS[2] then
			return nil, string.format("numbers from %g to %g", SWEEP_LIMITS[1], SWEEP_LIMITS[2])
		end
		table.insert(list, v)
	end
	if #list == 0 then
		return nil, "a list with at least one number"
	end
	return list, nil
end

local function mean(values: { number }): number?
	if #values == 0 then
		return nil
	end
	local total = 0
	for _, v in values do
		total += v
	end
	return round(total / #values)
end

-- Each combination's throws, with the three rows put back to what they were, on success and on error.
local function sweep(plan: Reading): { [string]: any }
	local rows = GAMEPLAY.Knockback
	local saved =
		{ horizontal = rows.Horizontal, vertical = rows.Vertical, sprintBonus = rows.SprintBonus }
	local out: { Reading } = {}
	local ok, err = pcall(function()
		local session, p, bot = duelsWithPlayer()
		for _, combo in plan.combos do
			rows.Horizontal = combo.horizontal
			rows.Vertical = combo.vertical
			rows.SprintBonus = combo.sprintBonus
			local travels: { number }, rises: { number } = {}, {}
			local sprintTravels: { number }, sprintRises: { number } = {}, {}
			local refused = 0
			for _ = 1, plan.trials do
				local t = if plan.victim == VICTIM_PLAYER
					then throwOnce(session, bot, p, false)
					else throwOnce(session, p, bot, false)
				if t.ok then
					table.insert(travels, t.travel)
					table.insert(rises, t.rise)
				else
					refused += 1
				end
				if plan.sprint then
					local s = throwOnce(session, p, bot, true)
					if s.ok and s.sprinted then
						table.insert(sprintTravels, s.travel)
						table.insert(sprintRises, s.rise)
					else
						refused += 1
					end
				end
			end
			walkNow(p)
			table.insert(out, {
				horizontal = combo.horizontal,
				vertical = combo.vertical,
				sprintBonus = combo.sprintBonus,
				travel = mean(travels),
				rise = mean(rises),
				sprintTravel = mean(sprintTravels),
				sprintRise = mean(sprintRises),
				refused = refused,
			})
		end
	end)
	rows.Horizontal = saved.horizontal
	rows.Vertical = saved.vertical
	rows.SprintBonus = saved.sprintBonus
	pcall(restoreAll)
	return {
		ok = ok,
		error = if ok then nil else tostring(err),
		victim = plan.victim,
		trials = plan.trials,
		rows = out,
		restored = {
			horizontal = rows.Horizontal,
			vertical = rows.Vertical,
			sprintBonus = rows.SprintBonus,
		},
		note = "bands: KnockBot travel "
			.. bandText(KNOCK_BOT_TRAVEL)
			.. " rise "
			.. bandText(KNOCK_BOT_RISE)
			.. ", sprint "
			.. bandText(SPRINT_TRAVEL)
			.. ". A player's hold (KeepOld, AirKeepPerSecond, Min/MaxHoldSeconds, MaxForce) reads his client's Config:"
			.. " only a Config write moves those for him",
	}
end

handlers.tKnockSweep = function(args: { [string]: any }): { [string]: any }
	assert(Config.IsStudio, "tKnockSweep is Studio only")
	if args.read == true then
		return lastSweep or { ok = false, error = "no sweep has run in this session" }
	end
	if busy then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	if not (GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled) then
		return {
			ok = false,
			error = "Knockback is off: a sweep would measure the build before Wave 1",
		}
	end
	local rows = GAMEPLAY.Knockback
	local horizontals, horizontalError = numberList(args.horizontal, rows.Horizontal)
	local verticals, verticalError = numberList(args.vertical, rows.Vertical)
	local bonuses, bonusError = numberList(args.sprintBonus, rows.SprintBonus)
	if not horizontals or not verticals or not bonuses then
		return {
			ok = false,
			error = "horizontal, vertical and sprintBonus take "
				.. tostring(horizontalError or verticalError or bonusError),
		}
	end
	local victim = if args.victim == VICTIM_PLAYER then VICTIM_PLAYER else VICTIM_BOT
	local sprint = args.sprintBonus ~= nil
	if sprint and victim == VICTIM_PLAYER then
		return {
			ok = false,
			error = "a sprint hit is the player's own: sweep sprintBonus with victim = bot",
		}
	end
	local trials = math.clamp(math.floor(tonumber(args.trials) or 1), 1, SWEEP_MAX_TRIALS)
	local combos: { Reading } = {}
	for _, h in horizontals do
		for _, v in verticals do
			for _, s in bonuses do
				table.insert(combos, { horizontal = h, vertical = v, sprintBonus = s })
			end
		end
	end
	local throws = #combos * trials * (if sprint then 2 else 1)
	if throws > SWEEP_MAX_THROWS then
		return {
			ok = false,
			error = string.format("%d throws: at most %d in one sweep", throws, SWEEP_MAX_THROWS),
		}
	end
	local plan = { combos = combos, trials = trials, victim = victim, sprint = sprint }
	busy = SWEEP_BUSY
	if args.background == true then
		task.spawn(function()
			lastSweep = sweep(plan)
			busy = nil
		end)
		return { ok = true, running = true, throws = throws }
	end
	local answer = sweep(plan)
	lastSweep = answer
	busy = nil
	return answer
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function GameplayHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"GameplayHarness runs in Studio only"
	)
	if not GAMEPLAY.Enabled then
		return -- the switch off: every Wave 1 path is the build before it, and C170 has nothing to measure
	end
	markBaseline = deps.Mark
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c170)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	BotHarness.Extend({ checkIds = { CHECK_ID }, checks = checks, handlers = handlers })
end

return GameplayHarness
