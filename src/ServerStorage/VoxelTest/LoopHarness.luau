--!strict
--[[
	LoopHarness (Studio only)
	=========================
	C171, Release 3 Waves 2 and 3, the Bed Wars loop and TNT (scratchpad r3w2/design.md "Tests", contract.md 3.9), added
	to BotHarness the way GameplayHarness adds C170. Loaded by MetaHarness. With Config.Loop.Enabled and
	Config.Explosives.Enabled both false it adds nothing. Four marks, each running its control first: a mark passes only
	when its control failed (the build before the wave came back) and its real path then passed. A mark whose switch
	is off answers "switch off" and never counts. ServerStorage.VoxelTest's LoopMarks counts the marks passed, 0 to 4.

	  Upgrades   Bed Wars, the player and one idle bot, on teams of their own, at the player's island. With
	             START_DIAMONDS Diamonds the player buys Keen Blades and keeps START_DIAMONDS less its Cost; a second
	             buy is "rule" with the Owned line, and the bot's buy is "rule" (bots never buy team upgrades).
	             Wooden Sword hits, grounded (no crit), on armour that is not 0 (BOT_ARMOR, PLAYER_ARMOR): before Keen,
	             the player's hit and the bot's are Wave 1's numbers, sword x (1 - armour); after it the player's is
	             (sword + Keen) x (1 - armour) and the bot's, a team with no upgrades, is still Wave 1's. Forge Boost:
	             the player team's Iron and Gold intervals become their rows / Value (Iron 1 to 0.667), the other
	             team's stay. Plating II before Plating I is "rule" with the NeedsFirst line; after Plating I the bot's
	             hit on the player is (1 - Plating I) of the one before, and after Plating II, bought next, it is
	             sword x (1 - Plating II) x (1 - armour): the highest level owned. One "TeamUpgrade" event per
	             purchase, and one title per purchase to the buyer's team only: Copy.Bought with his DisplayName and
	             the row's Name, the row's Blurb under it.
	  Tiers      Bed Wars, TIER_BOTS idle bots, Data.TierAt = TIER_TIMES: every Diamond and Emerald generator's
	             interval changes exactly once at each step, to that step's row, within TIER_LATE_SECONDS of its time;
	             Iron and Gold never change; one "GeneratorTier" event and one title to everyone per step; TiersDone
	             counts the steps; the labels count down from the new intervals; the scoreboard's Next line names
	             each step in turn (Tier II, Tier III), then sudden death.
	  PlayAgain  two commands around the Game Master's Client walk (contract 3.9): exactly one Queue_Request "Join"
	             with mode "BedWars" reaches the server after the return to the hub, and the server's logger finds him
	             in no match and in no queue (QueueService.GetQueue as of the frame before) when it lands; the
	             client's evidence says the button was pressed, one Join was sent, and nothing is pending.
	  Tnt        Bed Wars, the player and TNT_BOTS idle bots (three teams of two), on the player's island: the player
	             buys TNT for its Cost (the bot's buy is "rule") and places it on map Grass beside his bed, among
	             placed Wool, Wood and Clay, placed Glass with placed Wool behind it, End Stone on top of it and
	             End Stone NEAR_BLOCKS away. A Break during the fuse is "primed". He then stands SELF_BLOCKS from it,
	             in its radius. After the fuse: one "Explosion"; the TNT, the Wool, the Wood, the Clay and the
	             End Stone on top (point-blank) are gone; the Glass, the Wool it shields, the End Stone NEAR_BLOCKS
	             away, both bed halves (BedAlive true) and every map block in the radius stay; an enemy bot
	             NEAR_BLOCKS away takes the falloff's damage, credited to the player, and moves MIN_TRAVEL studs or
	             more (a wall it cannot break holds it on the island); the player takes SelfScale of his own falloff
	             with no attacker, is thrown, and no one holds a kill credit on him; an enemy FAR_BLOCKS away and a
	             teammate in the radius take nothing and are not thrown; an enemy on LOW_HEALTH dies, credited to the
	             player.

	  Controls   each runs first, must fail the mark's judge, and must show design.md's control column:
	             BedWars._Break("Upgrades"): every upgrade purchase is NO_ENTRY, nothing is owned, no "TeamUpgrade"
	             and no team title, and the player's hit is Wave 1's. BedWars._Break("Tiers"): no interval change, no
	             "GeneratorTier", no tier title, no step counted, and the scoreboard keeps today's line. The Client
	             hook's "break" (the Game Master's walk): no button to press, no Join sent by the client and none
	             logged by the server. ExplosionService._Break("Prime"): the TNT is placed as an inert block (no
	             Data.Primed, its Break is "ok" at once) and nothing explodes. Each server control is switched back
	             in a pcall-protected finally step, and every mark ends with all of them off.

	Commands (HarnessCall:Invoke(name, args); JSON back):
	  t171Mark { mark = "Upgrades" | "Tiers" | "Tnt", background = true? }
	      runs one server mark, control then real, in harness matches of its own, and closes them. background
	      answers at once; check C171 then shows the mark running, and its result when it is done
	  t171PlayAgain { step = "start", control = boolean }
	      a harness Bed Wars for the player and one idle bot, a Studio-only Queue_Request logger for the player (a
	      Join it logs is left again at once, so no real match starts from the queue) and a frame poll of his
	      queue for it. Once it plays, the match ends PLAY_AGAIN_END_AFTER seconds later with the bot's team winning
	      (the player's GAME OVER). It answers at once: { ok, matchId, endsIn, closesIn }, both counted from the
	      answer. A run whose check never comes ends on its own PLAY_AGAIN_ABANDON_SECONDS after its close: the
	      logger and the poll are disconnected and busy is cleared
	  t171PlayAgain { step = "check", control = boolean }
	      waits for the close and the Join, reads the logger and clientEvidence C171PlayAgain (the Client hook's
	      answer), disconnects the logger and the poll, leaves the queue and records the run: the control (true)
	      first, then the real run (false)
	  check C171
	      Upgrades, Tiers and PlayAgain passed, and Tnt too while Config.Explosives.Enabled
	Every match a command starts is closed before it answers (PlayAgain's at its check), its bots go with it, every
	listener it connects is disconnected, every block it sets is removed, and the player's Armor and currencies are put
	back.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))

local Server = ServerScriptService:WaitForChild("Server")
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local Modes = Server:WaitForChild("Modes")
local BotService = require(Services:WaitForChild("BotService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local MatchService = require(Services:WaitForChild("MatchService"))
local QueueService = require(Services:WaitForChild("QueueService"))
local ShopService = require(Services:WaitForChild("ShopService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Reading = { [string]: any }
type Record = VoxelService.Record
type Session = { Match: any, Player: Player?, Bots: { any } }
type Capture = { Rows: { [string]: { Reading } }, Stops: { () -> () } }
-- A team island's own axes: Out from the arena's middle through the team's spawn, Across as Bed Wars' perp. A layout
-- vector is (out, up, across) cells from the spawn cell.
type Frame = { Match: any, Team: any, Spawn: Vector3, Out: Vector3, Across: Vector3 }
type Cast = {
	Match: any,
	Player: Player,
	Team: any,
	Frame: Frame,
	Teammate: any,
	Near: any,
	Far: any,
	Dying: any,
}
type PlayAgainRun = {
	Match: any,
	Player: Player,
	Control: boolean,
	Rows: { Reading },
	Connection: RBXScriptConnection, -- the Queue_Request logger
	Poll: RBXScriptConnection, -- the frame poll of his queue the logger reads
	ClosesAt: number,
}

-- ─── Bands: design.md's C171 table; Studio tuning moves them here ──────────────────────────

local START_DIAMONDS = 20 -- the Upgrades mark's Diamonds before Keen Blades (design.md: 20, then 16)
local BOT_ARMOR = Config.ArmorLevels.Iron -- the bot's Armor for the hits, so (1 - armour) is not 1
local PLAYER_ARMOR = Config.ArmorLevels.Chain -- the player's, for the bot's hits
local TIER_TIMES = { 8, 16 } -- the Tiers mark's Data.TierAt, seconds after the match start
local TIER_LATE_SECONDS = 0.5 -- a step lands within this of its time (Match.TickInterval 0.1)
local NEAR_BLOCKS = 2 -- the Tnt mark's near bots and the End Stone that stays, blocks from the TNT
local FAR_BLOCKS = 12 -- its far bot, blocks from the TNT
local LOW_HEALTH = 10 -- the bot the blast must kill
local MIN_TRAVEL = 3 -- studs the near bot must move
local FUSE_EARLY = 0.2 -- the blast comes no earlier than Fuse less this after the placement
local FUSE_LATE = 1 -- and no later than Fuse plus this
local SELF_BLOCKS = 1 -- the placer's distance from his own TNT at the blast: in its radius, thrown toward the wall
local BLAST_HITS = 3 -- the near bot, the dying one and the placer: the teammate is spared, the far bot out of reach
local PLAY_AGAIN_END_AFTER = 5 -- seconds from Playing to the PlayAgain match's End (contract 3.9)
local PLAY_AGAIN_ABANDON_SECONDS = 120 -- a run whose check never came ends this long after its close

-- ─── The harness's own names, places and timing (test values, not gameplay tunables) ───────

local CHECK_ID = "C171"
local MARK_ATTRIBUTE = "LoopMarks" -- on ServerStorage.VoxelTest: the C171 marks passed
local UPGRADES = "Upgrades"
local TIERS = "Tiers"
local PLAY_AGAIN = "PlayAgain"
local TNT = "Tnt"
local MARK_NAMES = { UPGRADES, TIERS, PLAY_AGAIN, TNT }
local HOW_TO_RUN: { [string]: string } = {
	[UPGRADES] = "t171Mark { mark = 'Upgrades' }",
	[TIERS] = "t171Mark { mark = 'Tiers', background = true }",
	[PLAY_AGAIN] = "t171PlayAgain start and check with control = true, then with control = false",
	[TNT] = "t171Mark { mark = 'Tnt' }",
}
local BREAK_UPGRADES = "Upgrades" -- BedWars._Break's names
local BREAK_TIERS = "Tiers"
local BREAK_PRIME = "Prime" -- ExplosionService._Break's
local HARNESS_SOURCE = "harness" -- every match here starts as BotHarness's start does
local BEDWARS = "BedWars"
local PLAYING = "Playing"
local CLOSED = "Closed"
local OK = "ok" -- ShopService's and VoxelService's reasons
local RULE = "rule"
local NO_ENTRY = "noentry" -- ShopService's reason for an id no catalog offers
local PRIMED = "primed"
local PLACE = "Place"
local BREAK = "Break"
local MELEE_SOURCE = "melee"
local DAMAGE_CAUSE = "damage" -- CharacterService.TakeDeathCause: every death but the void's
local ARMOR_ATTRIBUTE = "Armor"
local WOOD_SWORD = "WoodSword"
local SWORD_BONUS = "SwordBonus" -- Config.Loop.Upgrades row Effects
local PLATING = "Plating"
local FORGE = "Forge"
local IRON = "Iron"
local GOLD = "Gold"
local DIAMOND = "Diamond"
local EMERALD = "Emerald"
local GRASS = "Grass"
local WOOL = "Wool"
local WOOD = "Wood"
local CLAY = "Clay"
local GLASS = "Glass"
local END_STONE = "EndStone"
local BED = "Bed"
local WALL_BLOCK = "Obsidian" -- the near bot's wall: immune and outside the radius
local PLATFORM_BLOCK = "Stone" -- the far bot's floor, a map block
local QUEUE_REMOTE = "Queue_Request"
local JOIN = "Join"
local PLAY_AGAIN_EVIDENCE = "C171PlayAgain" -- the Client hook's answer id (contract 3.8)
local START_STEP = "start"
local CHECK_STEP = "check"
local DAMAGE_EVENT = "Damage"
local DEATH_EVENT = "Death"
local KNOCKBACK_EVENT = "Knockback"
local EXPLOSION_EVENT = "Explosion"
local TEAM_UPGRADE_EVENT = "TeamUpgrade"
local TIER_EVENT = "GeneratorTier"
local CAPTURED = {
	DAMAGE_EVENT,
	DEATH_EVENT,
	KNOCKBACK_EVENT,
	EXPLOSION_EVENT,
	TEAM_UPGRADE_EVENT,
	TIER_EVENT,
}
local COUNTDOWN_PATTERN = "(%d+)s</font>" -- Bed Wars' generator label countdown
-- The Upgrades reading's purchase reasons besides Keen Blades' first: under its control each is NO_ENTRY.
local CONTROL_BUYS = { "keenAgain", "botKeen", "forge", "plating2", "plating1", "plating2Bought" }
local UPGRADE_BOTS = 1
local TIER_BOTS = 2
local TNT_BOTS = 5 -- with the player six, so AssignTeams makes three teams of two: one teammate, four enemies
local PLAY_AGAIN_BOTS = 1

-- Bed Wars' island, in layout vectors from a team's spawn cell (Modes.BedWars Build; Config.MapFit.Maps.BedWars A and B
-- alike): the bed halves at out 3 and Iron at out 5 on both; Gold and the shopkeeper differ by variant (A: (5, 0, 2)
-- and (1, 0, -4); B: (4, 0, -2) and (3, 0, -3)), and every stand below holds on both (scratchpad r4wb/contract.md 9.3).
local BED_HALVES = { Vector3.new(3, 1, 0), Vector3.new(3, 1, 1) }
local HIT_PLAYER_STAND = Vector3.new(0, 0, 0) -- the Upgrades hits: the player on his spawn, the bot a block out
local HIT_BOT_STAND = Vector3.new(1, 0, 0)
local TNT_AT = Vector3.new(2, 1, 0) -- on the Grass at (2, 0, 0), beside the bed half at (3, 1, 0)
local WOOL_OFFSETS = { Vector3.new(0, 0, -1), Vector3.new(1, 0, -1) } -- from the TNT: 1 and 1.41 blocks, they go
-- Placed blocks that resist and still go, from the TNT: Wood at 1.41 blocks (Power there 2.11), Clay at 2.24
-- (1.02) and End Stone point-blank on top of it (1 block: 2.67), each above its Resistance; the End Stone
-- NEAR_BLOCKS away (1.33) stays. The top is the TNT's one free face cell (Wool, Glass, a bed half, the placer's
-- cell and the Grass hold the other five), no sample of the blast's line lies between the two, and the placer's
-- throw goes the other way. No cell is a stand, a bed half or the shopkeeper's, or lies on a line to the Glass.
local RESISTING_BREAKS: { { Block: string, Offset: Vector3 } } = {
	{ Block = WOOD, Offset = Vector3.new(-1, 0, -1) },
	{ Block = CLAY, Offset = Vector3.new(-1, 0, -2) },
	{ Block = END_STONE, Offset = Vector3.new(0, 1, 0) },
}
local GLASS_OFFSET = Vector3.new(0, 0, 1)
local SHIELDED_OFFSET = Vector3.new(0, 0, 2) -- Wool behind the Glass: it stays
local END_STONE_OFFSET = Vector3.new(0, 0, -NEAR_BLOCKS) -- Power x (1 - 2/3) = 1.33, below its Resistance: it stays
local PLACER_STAND = Vector3.new(2, 0, -5) -- the purchase and the placement: inside reach, beside the shopkeeper
-- The blast: SELF_BLOCKS from the TNT, on the line to the near bot, so his throw goes toward the same wall.
local PLACER_BLAST_STAND = Vector3.new(TNT_AT.X - SELF_BLOCKS, 0, TNT_AT.Z)
local NEAR_STAND = Vector3.new(TNT_AT.X - NEAR_BLOCKS, 0, TNT_AT.Z) -- the spawn: thrown toward its wall
local DYING_STAND = Vector3.new(TNT_AT.X + NEAR_BLOCKS, 0, TNT_AT.Z) -- past the bed
local FAR_STAND = Vector3.new(TNT_AT.X - FAR_BLOCKS, 0, TNT_AT.Z) -- off the island, on its platform
local TEAMMATE_STAND = Vector3.new(1, 0, 2) -- 2.24 blocks: in the radius
local WALL_GAP_BLOCKS = 3 -- the wall stands this far behind the near bot, across WALL_HALF_WIDTH each side
local WALL_HALF_WIDTH = 1
local WALL_HEIGHT_BLOCKS = 3 -- above a throw's peak
local PLATFORM_HALF_WIDTH = 1

local POLL_SECONDS = 0.05
local PLAYER_SETTLE_SECONDS = 0.6 -- a placed player's replicated root catches up with the server's move
local READY_SECONDS = 5 -- every body, and its Wooden Sword, after the start
local LOBBY_RESPAWN_SECONDS = 5
local GROUNDED_SECONDS = 1 -- a hit waits this long at most for its attacker to stand
local IMMUNITY_SLACK = 0.05
local PURCHASE_SLACK = 0.05 -- past Config.Remote.PurchaseGap between two purchases
local THROW_WATCH_SECONDS = 1.5 -- after the blast: the hold, the landing, the death
local TIER_WATCH_SLACK = 2 -- seconds watched past the last step's window
local PLAY_AGAIN_JOIN_WAIT = 3 -- seconds past the close the check waits for the Join
local DEALT_TOLERANCE = 0.01
local INTERVAL_TOLERANCE = 0.001

local HARNESS = Config.Bots.Harness
local GAMEPLAY = Config.Gameplay -- the table itself: its rows are read, never written
local EXPLOSIVES = Config.Explosives
local LOG_LIMIT = HARNESS.LogLimit -- logger rows kept per PlayAgain run

local LoopHarness = {}

local handlers: { [string]: Handler } = {}
local MARKS: { [string]: () -> Mark } = {}
local results: { [string]: Mark } = {}
local sessions: { any } = {} -- every match this harness started and has not closed yet
local found: { [string]: any } = {}
local busy: string? = nil
local evidence: { [string]: any } = {} -- MetaHarness's clientEvidence, from Init
local markBaseline: () -> () = function() end
local playAgainRun: PlayAgainRun? = nil
local playAgainControl: { failed: boolean, evidence: string }? = nil
local initialized = false

-- ─── The predicates (contract 1.1), read at each use ──────────────────────────────────────

local function upgradesOn(): boolean
	return Config.Loop.Enabled and Config.Loop.Upgrades.Enabled
end

local function tiersOn(): boolean
	return Config.Loop.Enabled and Config.Loop.Tiers.Enabled
end

local function playAgainOn(): boolean
	return Config.Loop.Enabled and Config.Loop.PlayAgain.Enabled
end

local function explosivesOn(modeId: string): boolean
	if not Config.Explosives.Enabled then
		return false
	end
	local row = (Config.Modes :: { [string]: any })[modeId]
	return type(row) == "table" and row.Explosives == true
end

local function markOn(name: string): boolean
	if name == UPGRADES then
		return upgradesOn()
	elseif name == TIERS then
		return tiersOn()
	elseif name == PLAY_AGAIN then
		return playAgainOn()
	end
	return explosivesOn(BEDWARS)
end

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function firstPlayer(): Player?
	return Players:GetPlayers()[1]
end

-- A wave's module, found at its first use and never waited for: a missing one fails its mark, not MetaHarness's Init.
local function lazy(parent: Instance, name: string): any
	local known = found[name]
	if known then
		return known
	end
	local module = parent:FindFirstChild(name)
	assert(
		module and module:IsA("ModuleScript"),
		"LoopHarness needs " .. parent:GetFullName() .. "." .. name
	)
	local loaded = require(module :: ModuleScript) :: any
	found[name] = loaded
	return loaded
end

local function bedWars(): any
	return lazy(Modes, BEDWARS)
end

local function explosionService(): any
	return lazy(Services, "ExplosionService")
end

local function knockbackHold(): any
	return lazy(Shared, "KnockbackHold")
end

local function round(n: number): number
	return math.round(n * 100) / 100
end

local function near(value: any, want: number, tolerance: number): boolean
	return type(value) == "number" and math.abs(value - want) <= tolerance
end

local function nameOf(who: any): string
	return if who == nil then "nil" else Participant.Name(who)
end

local function numberText(value: any): string
	return if type(value) == "number" then string.format("%.3f", value) else tostring(value)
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

local function heal(who: any)
	local humanoid = Participant.Humanoid(who)
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = humanoid.MaxHealth
	end
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- Past the victim's melee immunity, whichever row is in force.
local function immunityWait(): number
	return math.max(GAMEPLAY.HitImmunity, Config.HitInvulnerability) + IMMUNITY_SLACK
end

-- Until `who` stands, as FallService.Falling (CombatService's crit probe) sees it. Without FallService no hit crits.
local function waitGrounded(who: any)
	local module = Services:FindFirstChild("FallService")
	if not (module and module:IsA("ModuleScript")) then
		return
	end
	local fall = require(module) :: any
	waitFrames(GROUNDED_SECONDS, function(): boolean
		local probed, falling = pcall(fall.Falling, who)
		return not (probed and falling == true)
	end)
end

-- The participant's attributes named here, to put back after a mark (nil stays nil).
local function savedAttributes(who: any, names: { string }): { [string]: any }
	local saved: { [string]: any } = {}
	if who then
		for _, name in names do
			saved[name] = Participant.GetAttribute(who, name)
		end
	end
	return saved
end

local function restoreAttributes(who: any, names: { string }, saved: { [string]: any })
	if who and Participant.IsPresent(who) then
		for _, name in names do
			Participant.SetAttribute(who, name, saved[name])
		end
	end
end

-- ─── Events, while a run lasts ─────────────────────────────────────────────

-- Every CAPTURED event, each row stamped `at`; a Damage row also keeps the victim's root position as it was hit
-- (MatchEvents.Fire is synchronous, so that is the position the damage was decided on, before any push moved it).
local function capture(): Capture
	local cap: Capture = { Rows = {}, Stops = {} }
	for _, name in CAPTURED do
		local list: { Reading } = {}
		cap.Rows[name] = list
		table.insert(
			cap.Stops,
			MatchEvents.Connect(name, function(e: Reading)
				local row = table.clone(e)
				row.at = os.clock()
				if name == DAMAGE_EVENT then
					local root = Participant.Root(e.victim)
					row.victimAt = if root then root.Position else nil
				end
				table.insert(list, row)
			end)
		)
	end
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

local function rowsOf(
	cap: Capture,
	name: string,
	since: number,
	test: (Reading) -> boolean
): { Reading }
	local out: { Reading } = {}
	for _, row in cap.Rows[name] or {} do
		if row.at >= since and test(row) then
			table.insert(out, row)
		end
	end
	return out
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

local function breakBedWars(name: string, on: boolean): () -> ()
	return function()
		bedWars()._Break(name, on)
	end
end

local function breakPrime(on: boolean): () -> ()
	return function()
		explosionService()._Break(BREAK_PRIME, on)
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
		if match.State ~= CLOSED then
			pcall(MatchService.Close, match)
		end
	end
	table.clear(sessions)
	if p and was then
		awaitLobby(p, was)
	end
end

-- A harness Bed Wars with `botCount` idle bots, and the player when `withPlayer`, as BotHarness's start makes one,
-- with `data` merged into match.Data before Build (Studio only, MatchService.Start).
local function startMatch(botCount: number, withPlayer: boolean, data: { [string]: any }?): Session
	local mode = bedWars()
	local p: Player? = nil
	if withPlayer then
		p = firstPlayer()
		assert(p, "no player in the server")
		assert(toLobby(p :: Player), "the player did not come back to the hub")
	end
	assert(botCount == 0 or BotService.TemplateReady, "the bot template is not ready")
	local bots = BotService.Acquire(botCount, BEDWARS)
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
		return m ~= nil and m.State == PLAYING
	end)
	local match = MatchService.GetMatch(first)
	if match then
		table.insert(sessions, match)
	else
		for _, bot in bots do
			BotService.Release(bot)
		end
	end
	assert(started and match, "the Bed Wars match did not start")
	return { Match = match, Player = p, Bots = bots :: { any } }
end

-- Until everyone in `list` has a body, and a Wooden Sword when `sword` (Bed Wars' loadout gives one at each spawn).
local function waitReady(list: { any }, sword: boolean)
	assert(
		waitFor(READY_SECONDS, function(): boolean
			for _, who in list do
				if not Participant.Humanoid(who) or not Participant.Root(who) then
					return false
				end
				if sword and InventoryService.Count(who, WOOD_SWORD) < 1 then
					return false
				end
			end
			return true
		end),
		"not everyone spawned with a body and a Wooden Sword"
	)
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

-- ─── A team's island ───────────────────────────────────────────────────────

local function frameOf(match: any, team: any): Frame
	local spawn = team.Data.SpawnCell
	assert(typeof(spawn) == "Vector3", "the team has no spawn cell")
	local out = Vector3.new(math.sign(spawn.X), 0, math.sign(spawn.Z))
	assert(math.abs(out.X) + math.abs(out.Z) == 1, "the team's island is not on an axis")
	return {
		Match = match,
		Team = team,
		Spawn = spawn,
		Out = out,
		Across = Vector3.new(-out.Z, 0, out.X),
	}
end

-- A layout vector's local cell in the arena.
local function localOf(f: Frame, v: Vector3): Vector3
	return f.Spawn + f.Out * v.X + Vector3.new(0, v.Y, 0) + f.Across * v.Z
end

-- A layout vector's global cell, as VoxelService keys it.
local function cellOf(f: Frame, v: Vector3): Vector3
	local l = localOf(f, v)
	return f.Match:Cell(l.X, l.Y, l.Z)
end

-- Standing on the block at layout vector `v` (its Y is the block's layer), facing `look`.
local function standOf(f: Frame, v: Vector3, look: Vector3): CFrame
	local l = localOf(f, v)
	return f.Match:StandOn(l.X, l.Y, l.Z, localOf(f, look))
end

-- ─── Purchases and hits ────────────────────────────────────────────────────

-- One purchase through ShopService.Purchase, the remote's own path, past the purchase gap. Answers its reason.
local function buy(who: any, entryId: string): string
	task.wait(Config.Remote.PurchaseGap + PURCHASE_SLACK)
	local _, reason = ShopService.Purchase(who, entryId)
	return reason
end

-- The line Bed Wars' CanBuy gives `who` for the ExtraCatalog entry `entryId` now, or nil (no such entry, or no line).
local function refusal(match: any, who: any, entryId: string): string?
	local mode = bedWars()
	for _, e in mode.ExtraCatalog(match) do
		if e.Id == entryId then
			local _, reason = mode.CanBuy(match, who, e)
			return reason
		end
	end
	return nil
end

local function upgradeRow(effect: string, level: number?): Config.TeamUpgradeRow
	for _, row in Config.Loop.Upgrades.Rows do
		if row.Effect == effect and (level == nil or row.Level == level) then
			return row
		end
	end
	error("no Config.Loop.Upgrades row with Effect " .. effect, 0)
end

-- A team's own generator's interval (Bed Wars' addGenerator Team), or nil.
local function intervalOf(match: any, teamName: string, resource: string): number?
	for _, gen in match.Data.Generators do
		if gen.Resource == resource and gen.Team == teamName then
			return gen.Interval
		end
	end
	return nil
end

local function swordDamage(): number
	return (Items :: any)[WOOD_SWORD].Damage
end

-- One Wooden Sword hit by `attacker` on `victim`, both stood again and healed, past the victim's immunity, the
-- attacker standing (a grounded hit is no crit), the victim's Armor set to `armor` just before it.
local function meleeHit(
	cap: Capture,
	attacker: any,
	victim: any,
	from: CFrame,
	to: CFrame,
	armor: number
): Reading
	place(attacker, from)
	place(victim, to)
	heal(attacker)
	heal(victim)
	InventoryService.SelectItem(attacker, WOOD_SWORD)
	task.wait(math.max(PLAYER_SETTLE_SECONDS, immunityWait()))
	waitGrounded(attacker)
	Participant.SetAttribute(victim, ARMOR_ATTRIBUTE, armor)
	local held = InventoryService.GetSelected(attacker)
	local since = os.clock()
	local ok, reason = CombatService.Attack(attacker, victim)
	local row = rowsOf(cap, DAMAGE_EVENT, since, function(r: Reading): boolean
		return r.attacker == attacker and r.victim == victim and r.source == MELEE_SOURCE
	end)[1]
	return {
		ok = ok,
		reason = reason,
		held = held,
		armor = armor,
		dealt = if row then row.dealt else nil,
		crit = row ~= nil and row.crit == true,
	}
end

-- A landed, grounded Wooden Sword hit that dealt `want`.
local function hitIs(h: Reading?, want: number): boolean
	return h ~= nil
		and h.ok == true
		and h.held == WOOD_SWORD
		and not h.crit
		and near(h.dealt, want, DEALT_TOLERANCE)
end

local function hitText(h: Reading?): string
	if not h then
		return "no hit"
	end
	return string.format(
		"%s %s%s",
		tostring(h.reason),
		if type(h.dealt) == "number" then string.format("%.2f", h.dealt) else "none",
		if h.crit then " CRIT" else ""
	)
end

-- ─── Upgrades ──────────────────────────────────────────────────────────────

-- Whether a title's target is exactly `team`'s members: a list (not everyone, not one participant), each of them
-- on the team, and every member there.
local function toTeamOnly(match: any, team: any, target: any): boolean
	if target == nil or Participant.Is(target) or type(target) ~= "table" then
		return false
	end
	local list = target :: { any }
	if #list ~= #team.Members then
		return false
	end
	for _, who in list do
		if match:GetTeam(who) ~= team then
			return false
		end
	end
	for _, member in team.Members do
		if not table.find(list, member) then
			return false
		end
	end
	return true
end

-- The Upgrades mark's whole walk in one match; the control and the real run walk it alike. Its titles are read by
-- wrapping this harness match's own Title for the run, as tiersRun does, and the wrap is removed after it.
local function upgradesRun(session: Session): Reading
	local match = session.Match
	local p = session.Player :: Player
	local bot = session.Bots[1]
	local team, other = match:GetTeam(p), match:GetTeam(bot)
	assert(team and other and team ~= other, "the player and the bot share a team")
	local f = frameOf(match, team)
	local playerAt = standOf(f, HIT_PLAYER_STAND, HIT_BOT_STAND)
	local botAt = standOf(f, HIT_BOT_STAND, HIT_PLAYER_STAND)
	local currency = Config.Loop.Upgrades.Currency
	local keen = upgradeRow(SWORD_BONUS, nil)
	local plating1, plating2 = upgradeRow(PLATING, 1), upgradeRow(PLATING, 2)
	local forge = upgradeRow(FORGE, nil)
	-- Back at the stands for the shopkeeper's range: a push the player's own client still holds ends first.
	local function standBoth()
		task.wait(PLAYER_SETTLE_SECONDS)
		place(p, playerAt)
		place(bot, botAt)
		task.wait(PLAYER_SETTLE_SECONDS)
	end
	local titles: { Reading } = {}
	local original = match.Title
	match.Title = function(
		self: any,
		target: any,
		text: string,
		subtitle: string?,
		color: Color3?,
		duration: number?
	)
		-- The reading never stands in the way of the title: it sits inside the purchase's own grant.
		local read, teamOnly = pcall(toTeamOnly, self, team, target)
		table.insert(titles, {
			everyone = target == nil,
			teamOnly = read and teamOnly == true,
			text = text,
			subtitle = subtitle,
		})
		original(self, target, text, subtitle, color, duration)
	end
	local ok, result = pcall(withCapture, function(cap: Capture): any
		local r: Reading = { team = team.Name, player = p, buyerName = Participant.DisplayName(p) }
		standBoth()
		Participant.SetAttribute(p, currency, START_DIAMONDS)
		Participant.SetAttribute(bot, currency, START_DIAMONDS)
		-- Wave 1's numbers, before any upgrade.
		r.before = meleeHit(cap, p, bot, playerAt, botAt, BOT_ARMOR)
		r.botBefore = meleeHit(cap, bot, p, botAt, playerAt, PLAYER_ARMOR)
		-- Keen Blades, once, at the shopkeeper's range; the bot is refused.
		standBoth()
		r.keen = buy(p, keen.Id)
		r.afterKeen = Participant.GetAttribute(p, currency)
		r.keenAgain = buy(p, keen.Id)
		r.keenAgainLine = refusal(match, p, keen.Id)
		r.afterAgain = Participant.GetAttribute(p, currency)
		r.botKeen = buy(bot, keen.Id)
		r.botDiamonds = Participant.GetAttribute(bot, currency)
		r.otherOwned = other.Data.Upgrades ~= nil
		-- The hits after it: the player's sword gains Keen, the bot's team (no upgrades) deals Wave 1's.
		r.keenHit = meleeHit(cap, p, bot, playerAt, botAt, BOT_ARMOR)
		r.botKeenHit = meleeHit(cap, bot, p, botAt, playerAt, PLAYER_ARMOR)
		-- Forge Boost, then Plating II refused before Plating I, then Plating I.
		standBoth()
		r.ironBefore = intervalOf(match, team.Name, IRON)
		r.forge = buy(p, forge.Id)
		r.iron = intervalOf(match, team.Name, IRON)
		r.gold = intervalOf(match, team.Name, GOLD)
		r.otherIron = intervalOf(match, other.Name, IRON)
		r.otherGold = intervalOf(match, other.Name, GOLD)
		r.plating2 = buy(p, plating2.Id)
		r.plating2Line = refusal(match, p, plating2.Id)
		r.plating1 = buy(p, plating1.Id)
		r.platedHit = meleeHit(cap, bot, p, botAt, playerAt, PLAYER_ARMOR)
		-- Plating II now that Plating I is owned: the highest level owned is what a hit takes off.
		standBoth()
		r.plating2Bought = buy(p, plating2.Id)
		r.plated2Hit = meleeHit(cap, bot, p, botAt, playerAt, PLAYER_ARMOR)
		r.final = Participant.GetAttribute(p, currency)
		r.owned = table.clone(team.Data.Upgrades or {})
		local events: { Reading } = {}
		for _, row in
			rowsOf(cap, TEAM_UPGRADE_EVENT, 0, function(e: Reading): boolean
				return e.match == match
			end)
		do
			table.insert(events, { team = row.team, upgrade = row.upgrade, buyer = row.buyer })
		end
		r.events = events
		r.titles = titles
		return r
	end)
	match.Title = nil -- back to Match.Title
	if not ok then
		error(result, 0)
	end
	return result
end

-- The titles of `r` whose text is the team's line for `row`'s purchase by the buyer (Copy.Bought).
local function boughtTitles(r: Reading, row: Config.TeamUpgradeRow): { Reading }
	local want = string.format(Config.Loop.Upgrades.Copy.Bought, tostring(r.buyerName), row.Name)
	local out: { Reading } = {}
	for _, t in r.titles or {} do
		if t.text == want then
			table.insert(out, t)
		end
	end
	return out
end

-- Exactly one title per purchased row, to the buyer's team only, with the row's Blurb under it.
local function teamTitlesOk(r: Reading, rows: { Config.TeamUpgradeRow }): boolean
	for _, row in rows do
		local list = boughtTitles(r, row)
		local t = list[1]
		if #list ~= 1 or t.teamOnly ~= true or t.subtitle ~= row.Blurb then
			return false
		end
	end
	return true
end

local function upgradesJudge(r: Reading): boolean
	local keen = upgradeRow(SWORD_BONUS, nil)
	local plating1, plating2 = upgradeRow(PLATING, 1), upgradeRow(PLATING, 2)
	local forge = upgradeRow(FORGE, nil)
	local copy = Config.Loop.Upgrades.Copy
	local gens = Config.Modes.BedWars.Generators
	local sword = swordDamage()
	local resources = forge.Resources or {}
	local goldWant = if table.find(resources, GOLD)
		then gens.Gold.Interval / forge.Value
		else gens.Gold.Interval
	local ironWant = if table.find(resources, IRON)
		then gens.Iron.Interval / forge.Value
		else gens.Iron.Interval
	local events: { Reading } = r.events or {}
	local bought = { keen, forge, plating1, plating2 }
	local eventsOk = #events == #bought
	for i, row in bought do
		local e = events[i]
		if not (e and e.upgrade == row.Id and e.team == r.team and e.buyer == r.player) then
			eventsOk = false
		end
	end
	local owned = r.owned or {}
	local platedWant = sword * (1 - plating1.Value) * (1 - PLAYER_ARMOR)
	local plated2Want = sword * (1 - plating2.Value) * (1 - PLAYER_ARMOR)
	local botKeenDealt = r.botKeenHit and r.botKeenHit.dealt
	return hitIs(r.before, sword * (1 - BOT_ARMOR))
		and hitIs(r.botBefore, sword * (1 - PLAYER_ARMOR))
		and r.keen == OK
		and r.afterKeen == START_DIAMONDS - keen.Cost
		and r.keenAgain == RULE
		and r.keenAgainLine == string.format(copy.Owned, keen.Name)
		and r.afterAgain == START_DIAMONDS - keen.Cost
		and r.botKeen == RULE
		and r.botDiamonds == START_DIAMONDS
		and r.otherOwned == false
		and hitIs(r.keenHit, (sword + keen.Value) * (1 - BOT_ARMOR))
		and hitIs(r.botKeenHit, sword * (1 - PLAYER_ARMOR))
		and near(r.ironBefore, gens.Iron.Interval, INTERVAL_TOLERANCE)
		and r.forge == OK
		and near(r.iron, ironWant, INTERVAL_TOLERANCE)
		and near(r.gold, goldWant, INTERVAL_TOLERANCE)
		and near(r.otherIron, gens.Iron.Interval, INTERVAL_TOLERANCE)
		and near(r.otherGold, gens.Gold.Interval, INTERVAL_TOLERANCE)
		and r.plating2 == RULE
		and r.plating2Line == string.format(copy.NeedsFirst, plating1.Name)
		and r.plating1 == OK
		and hitIs(r.platedHit, platedWant)
		and type(botKeenDealt) == "number"
		and near(r.platedHit.dealt, botKeenDealt * (1 - plating1.Value), DEALT_TOLERANCE)
		and r.plating2Bought == OK
		and hitIs(r.plated2Hit, plated2Want)
		and r.final == START_DIAMONDS - keen.Cost - forge.Cost - plating1.Cost - plating2.Cost
		and owned[keen.Id] == true
		and owned[forge.Id] == true
		and owned[plating1.Id] == true
		and owned[plating2.Id] == true
		and eventsOk
		and teamTitlesOk(r, bought)
end

local function upgradesText(r: Reading): string
	local upgrades: { string } = {}
	for _, e in r.events or {} do
		table.insert(upgrades, tostring(e.upgrade))
	end
	local owned: { string } = {}
	for id in r.owned or {} do
		table.insert(owned, tostring(id))
	end
	table.sort(owned)
	local titles: { string } = {}
	for _, t in r.titles or {} do
		table.insert(
			titles,
			string.format(
				"%q/%q to %s",
				tostring(t.text),
				tostring(t.subtitle),
				if t.everyone then "everyone" elseif t.teamOnly then "the team" else "others"
			)
		)
	end
	return string.format(
		"before %s, bot %s | keen %s (%s left), again %s %q (%s left), bot's %s (%s) | keen hit %s, bot %s | forge %s iron %s -> %s gold %s, other %s/%s | plating2 %s %q, plating1 %s | plated %s | plating2 then %s | plated2 %s | final %s | owned [%s] | events [%s] | titles [%s]",
		hitText(r.before),
		hitText(r.botBefore),
		tostring(r.keen),
		tostring(r.afterKeen),
		tostring(r.keenAgain),
		tostring(r.keenAgainLine),
		tostring(r.afterAgain),
		tostring(r.botKeen),
		tostring(r.botDiamonds),
		hitText(r.keenHit),
		hitText(r.botKeenHit),
		tostring(r.forge),
		numberText(r.ironBefore),
		numberText(r.iron),
		numberText(r.gold),
		numberText(r.otherIron),
		numberText(r.otherGold),
		tostring(r.plating2),
		tostring(r.plating2Line),
		tostring(r.plating1),
		hitText(r.platedHit),
		tostring(r.plating2Bought),
		hitText(r.plated2Hit),
		tostring(r.final),
		table.concat(owned, ","),
		table.concat(upgrades, ","),
		table.concat(titles, "; ")
	)
end

MARKS[UPGRADES] = function(): Mark
	local session = startMatch(UPGRADE_BOTS, true, nil)
	waitReady({ session.Player, session.Bots[1] }, true)
	local control: Reading = withControl(
		breakBedWars(BREAK_UPGRADES, true),
		breakBedWars(BREAK_UPGRADES, false),
		function(): any
			return upgradesRun(session)
		end
	)
	local real: Reading = upgradesRun(session)
	closeSessions()
	local keen = upgradeRow(SWORD_BONUS, nil)
	local plating1, plating2 = upgradeRow(PLATING, 1), upgradeRow(PLATING, 2)
	local forge = upgradeRow(FORGE, nil)
	local sword = swordDamage()
	-- The design's control column too: Keen Blades is "noentry", nothing is owned and the hit is Wave 1's.
	local controlIsBase = control.keen == NO_ENTRY
		and next(control.owned or {}) == nil
		and hitIs(control.keenHit, sword * (1 - BOT_ARMOR))
	-- And every other upgrade purchase is "noentry" too, with no "TeamUpgrade" and no team title.
	for _, key in CONTROL_BUYS do
		controlIsBase = controlIsBase and control[key] == NO_ENTRY
	end
	controlIsBase = controlIsBase and #(control.events or {}) == 0
	for _, row in { keen, forge, plating1, plating2 } do
		controlIsBase = controlIsBase and #boughtTitles(control, row) == 0
	end
	return {
		pass = upgradesJudge(real),
		controlFailed = not upgradesJudge(control) and controlIsBase,
		evidence = string.format(
			"want hits %.2f/%.2f before, %.2f/%.2f after Keen, %.2f plated, %.2f plated II; %d Diamonds to %d, then %d; one team title per purchase; the control all %q | real %s | control %s",
			sword * (1 - BOT_ARMOR),
			sword * (1 - PLAYER_ARMOR),
			(sword + keen.Value) * (1 - BOT_ARMOR),
			sword * (1 - PLAYER_ARMOR),
			sword * (1 - plating1.Value) * (1 - PLAYER_ARMOR),
			sword * (1 - plating2.Value) * (1 - PLAYER_ARMOR),
			START_DIAMONDS,
			START_DIAMONDS - keen.Cost,
			START_DIAMONDS - keen.Cost - forge.Cost - plating1.Cost - plating2.Cost,
			NO_ENTRY,
			upgradesText(real),
			upgradesText(control)
		),
	}
end

-- ─── Tiers ─────────────────────────────────────────────────────────────────

local function inStepWindow(at: any, stepAt: number): boolean
	return type(at) == "number" and at >= stepAt and at <= stepAt + TIER_LATE_SECONDS
end

-- One Bed Wars with Data.TierAt = TIER_TIMES, watched every frame past the last step, then closed. Its titles are
-- read by wrapping this match's own Title for the watch (the match is the harness's, and it is closed after).
local function tiersRun(): Reading
	local session = startMatch(TIER_BOTS, false, { TierAt = table.clone(TIER_TIMES) })
	local match = session.Match
	local titles: { Reading } = {}
	local original = match.Title
	match.Title = function(
		self: any,
		target: any,
		text: string,
		subtitle: string?,
		color: Color3?,
		duration: number?
	)
		table.insert(titles, {
			everyone = target == nil,
			text = text,
			subtitle = subtitle,
			at = os.clock() - self.StartedAt,
		})
		original(self, target, text, subtitle, color, duration)
	end
	local ok, result = pcall(withCapture, function(cap: Capture): any
		local gens = match.Data.Generators
		local last: { [any]: number } = {}
		for _, gen in gens do
			last[gen] = gen.Interval
		end
		local steps = math.min(#Config.Loop.Tiers.Steps, #TIER_TIMES)
		local changes: { Reading } = {}
		-- The scoreboard's second line (contract 3.2.8): each event the Next line names, in the order it names them.
		local mode = bedWars()
		local tierRows = Config.Loop.Tiers
		local eventNames: { string } = {}
		for _, step in tierRows.Steps do
			table.insert(eventNames, step.Name)
		end
		table.insert(eventNames, tierRows.SuddenDeathName)
		local nextNames: { string } = {}
		local deadline = match.StartedAt + TIER_TIMES[steps] + TIER_LATE_SECONDS + TIER_WATCH_SLACK
		while os.clock() < deadline and match.State == PLAYING do
			local at = os.clock() - match.StartedAt
			local boardOk, _, board = pcall(mode.Scoreboard, match, session.Bots[1])
			local hasLine = boardOk and type(board) == "table" and type(board[2]) == "string"
			local line = if hasLine then board[2] else ""
			for _, name in eventNames do
				local prefix = string.format(tierRows.Line, name)
				if string.sub(line, 1, #prefix) == prefix and nextNames[#nextNames] ~= name then
					table.insert(nextNames, name)
				end
			end
			for i, gen in gens do
				if gen.Interval ~= last[gen] then
					table.insert(changes, {
						index = i,
						resource = gen.Resource,
						from = last[gen],
						to = gen.Interval,
						at = at,
					})
					last[gen] = gen.Interval
				end
			end
			RunService.Heartbeat:Wait()
		end
		local labels: { Reading } = {}
		for i, gen in gens do
			if gen.Resource == DIAMOND or gen.Resource == EMERALD then
				table.insert(labels, {
					index = i,
					resource = gen.Resource,
					interval = gen.Interval,
					shown = tonumber(string.match(gen.Shown or "", COUNTDOWN_PATTERN)),
				})
			end
		end
		local events: { Reading } = {}
		for _, row in
			rowsOf(cap, TIER_EVENT, 0, function(e: Reading): boolean
				return e.match == match
			end)
		do
			table.insert(events, {
				step = row.step,
				diamond = row.diamond,
				emerald = row.emerald,
				at = row.at - match.StartedAt,
			})
		end
		local resources: { [number]: string } = {}
		for i, gen in gens do
			resources[i] = gen.Resource
		end
		return {
			steps = steps,
			changes = changes,
			labels = labels,
			titles = titles,
			events = events,
			done = match.Data.TiersDone,
			resources = resources,
			nextNames = nextNames,
		}
	end)
	match.Title = nil -- back to Match.Title
	closeSessions()
	if not ok then
		error(result, 0)
	end
	return result
end

local function tiersJudge(r: Reading): boolean
	local steps = Config.Loop.Tiers.Steps
	local n: number = r.steps
	if n < 1 or r.done ~= n then
		return false
	end
	-- One GeneratorTier per step, in order, with its rows, on time.
	local events: { Reading } = r.events
	if #events ~= n then
		return false
	end
	for i = 1, n do
		local e, step = events[i], steps[i]
		if
			e.step ~= i
			or e.diamond ~= step.Diamond
			or e.emerald ~= step.Emerald
			or not inStepWindow(e.at, TIER_TIMES[i])
		then
			return false
		end
	end
	-- One title to everyone per step, on time.
	local tierTitles = 0
	for i = 1, n do
		local count = 0
		for _, t in r.titles do
			if t.everyone and t.text == steps[i].Title and t.subtitle == steps[i].Sub then
				tierTitles += 1
				if inStepWindow(t.at, TIER_TIMES[i]) then
					count += 1
				end
			end
		end
		if count ~= 1 then
			return false
		end
	end
	if tierTitles ~= n then
		return false
	end
	-- Each Diamond and Emerald generator changes once per step, to that step's row, on time; Iron and Gold never.
	local diamonds, emeralds = 0, 0
	for index, resource in r.resources do
		local mine: { Reading } = {}
		for _, c in r.changes do
			if c.index == index then
				table.insert(mine, c)
			end
		end
		if resource == DIAMOND or resource == EMERALD then
			if resource == DIAMOND then
				diamonds += 1
			else
				emeralds += 1
			end
			if #mine ~= n then
				return false
			end
			for k = 1, n do
				local want = (steps[k] :: any)[resource]
				if mine[k].to ~= want or not inStepWindow(mine[k].at, TIER_TIMES[k]) then
					return false
				end
			end
		elseif #mine ~= 0 then
			return false
		end
	end
	if diamonds == 0 or emeralds == 0 then
		return false
	end
	-- The labels count down from the new intervals.
	for _, label in r.labels do
		local want = (steps[n] :: any)[label.resource]
		if type(label.shown) ~= "number" or label.shown < 0 or label.shown > want then
			return false
		end
	end
	-- The Next line named each watched step in turn, then the one after them: the next step, or sudden death.
	local wantNames: { string } = {}
	for i = 1, n do
		table.insert(wantNames, steps[i].Name)
	end
	local after = steps[n + 1]
	table.insert(wantNames, if after then after.Name else Config.Loop.Tiers.SuddenDeathName)
	if table.concat(r.nextNames or {}, "|") ~= table.concat(wantNames, "|") then
		return false
	end
	return true
end

-- Tier titles to everyone in a reading: titles whose text and subtitle are a step's own.
local function tierTitleCount(r: Reading): number
	local count = 0
	for _, t in r.titles or {} do
		for _, step in Config.Loop.Tiers.Steps do
			if t.everyone and t.text == step.Title and t.subtitle == step.Sub then
				count += 1
				break
			end
		end
	end
	return count
end

local function tiersText(r: Reading): string
	local events: { string } = {}
	for _, e in r.events or {} do
		table.insert(
			events,
			string.format(
				"%s:%s/%s@%.2f",
				tostring(e.step),
				tostring(e.diamond),
				tostring(e.emerald),
				e.at
			)
		)
	end
	local changes: { string } = {}
	for _, c in r.changes or {} do
		table.insert(
			changes,
			string.format(
				"%s#%d %s->%s@%.2f",
				tostring(c.resource),
				c.index,
				numberText(c.from),
				numberText(c.to),
				c.at
			)
		)
	end
	local titles = 0
	for _, t in r.titles or {} do
		if t.everyone then
			titles += 1
		end
	end
	local labels: { string } = {}
	for _, label in r.labels or {} do
		table.insert(
			labels,
			string.format("%s#%d %ss", label.resource, label.index, tostring(label.shown))
		)
	end
	return string.format(
		"done=%s events [%s] changes [%s] titles to everyone %d labels [%s] next [%s]",
		tostring(r.done),
		table.concat(events, " "),
		table.concat(changes, " "),
		titles,
		table.concat(labels, " "),
		table.concat(r.nextNames or {}, ", ")
	)
end

MARKS[TIERS] = function(): Mark
	local control: Reading =
		withControl(breakBedWars(BREAK_TIERS, true), breakBedWars(BREAK_TIERS, false), tiersRun)
	local real: Reading = tiersRun()
	-- The design's control column too: no interval change, no "GeneratorTier", no tier title, no step counted, and
	-- the scoreboard keeps today's line (it never reads as a Next line).
	local controlIsBase = #control.changes == 0
		and #control.events == 0
		and control.done == nil
		and tierTitleCount(control) == 0
		and #(control.nextNames or {}) == 0
	return {
		pass = tiersJudge(real),
		controlFailed = not tiersJudge(control) and controlIsBase,
		evidence = string.format(
			"want Data.TierAt {%s}: each Diamond and Emerald interval once per step within %gs, one GeneratorTier and one title each, Iron and Gold unchanged, the Next line through every step then sudden death; the control none of it | real %s | control %s",
			table.concat(TIER_TIMES :: { any }, ", "),
			TIER_LATE_SECONDS,
			tiersText(real),
			tiersText(control)
		),
	}
end

-- ─── Tnt ───────────────────────────────────────────────────────────────────

local function tntItem(): string
	return EXPLOSIVES.Shop.Item or EXPLOSIVES.Block
end

-- The Tnt match's roles: the player's teammate, and three of the four enemies (the fourth stays at its own spawn).
local function castOf(session: Session): Cast
	local match = session.Match
	local p = session.Player :: Player
	local team = match:GetTeam(p)
	assert(team, "the player has no team")
	local teammate: any = nil
	local enemies: { any } = {}
	for _, bot in session.Bots do
		if match:GetTeam(bot) == team then
			teammate = bot
		else
			table.insert(enemies, bot)
		end
	end
	assert(teammate ~= nil and #enemies >= 3, "the teams are not three of two")
	local f = frameOf(match, team)
	for _, half in BED_HALVES do
		local bed = VoxelService.Get(cellOf(f, half))
		assert(
			bed and bed.Type == BED and bed.Team == team.Name,
			"the Bed Wars layout moved: no bed half at " .. tostring(half)
		)
	end
	waitReady({ p, teammate, enemies[1], enemies[2], enemies[3] }, false)
	return {
		Match = match,
		Player = p,
		Team = team,
		Frame = f,
		Teammate = teammate,
		Near = enemies[1],
		Far = enemies[2],
		Dying = enemies[3],
	}
end

-- Every map block (not player-placed) within the radius of `centre`, before the blast.
local function mapWithin(centre: Vector3, radius: number): { Record }
	local out: { Record } = {}
	local reach = math.floor(radius)
	for x = -reach, reach do
		for y = -reach, reach do
			for z = -reach, reach do
				local offset = Vector3.new(x, y, z)
				if offset.Magnitude <= radius then
					local record = VoxelService.Get(centre + offset)
					if record and not record.Placed then
						table.insert(out, record)
					end
				end
			end
		end
	end
	return out
end

local function stays(record: Record?): boolean
	return record ~= nil and VoxelService.Get(record.Key) == record
end

-- The Tnt mark's whole walk in its match; the control and the real run walk it alike, and each ends by removing
-- every block it set.
local function tntRun(cast: Cast): Reading
	local match, f, p = cast.Match, cast.Frame, cast.Player
	local shop = EXPLOSIVES.Shop
	local item = tntItem()
	local tntCell = cellOf(f, TNT_AT)
	local created: { Record } = {}
	-- Sets a block on an empty cell (a placed one for the player's team when `placed`); nil when the cell was taken.
	local function setBlock(v: Vector3, blockId: string, placed: boolean): Record?
		local cell = cellOf(f, v)
		if VoxelService.Get(cell) then
			return nil
		end
		local record = VoxelService.SetBlock(match.Arena, cell, blockId, {
			Placed = placed,
			Team = if placed then cast.Team.Name else nil,
		})
		if record then
			table.insert(created, record)
		end
		return record
	end
	local ok, result = pcall(withCapture, function(cap: Capture): any
		local r: Reading = { player = p }
		-- The near bot's wall and the far bot's platform: outside the radius, and neither can break.
		local wallOut = NEAR_STAND.X - WALL_GAP_BLOCKS
		for across = -WALL_HALF_WIDTH, WALL_HALF_WIDTH do
			for up = 1, WALL_HEIGHT_BLOCKS do
				setBlock(Vector3.new(wallOut, up, NEAR_STAND.Z + across), WALL_BLOCK, false)
			end
		end
		for out = -PLATFORM_HALF_WIDTH, PLATFORM_HALF_WIDTH do
			for across = -PLATFORM_HALF_WIDTH, PLATFORM_HALF_WIDTH do
				setBlock(FAR_STAND + Vector3.new(out, 0, across), PLATFORM_BLOCK, false)
			end
		end
		-- Everyone at their stand, facing the TNT's cell.
		local look = Vector3.new(TNT_AT.X, 0, TNT_AT.Z)
		place(p, standOf(f, PLACER_STAND, look))
		place(cast.Near, standOf(f, NEAR_STAND, look))
		place(cast.Dying, standOf(f, DYING_STAND, look))
		place(cast.Far, standOf(f, FAR_STAND, look))
		place(cast.Teammate, standOf(f, TEAMMATE_STAND, look))
		for _, who in { p, cast.Near, cast.Dying, cast.Far, cast.Teammate } do
			heal(who)
		end
		task.wait(PLAYER_SETTLE_SECONDS)
		-- The shop's TNT row: bought for its Cost; a bot is refused it.
		local before = InventoryService.Count(p, item)
		Participant.SetAttribute(p, shop.Currency, shop.Cost)
		Participant.SetAttribute(cast.Near, shop.Currency, shop.Cost)
		r.bought = buy(p, shop.Id)
		r.currencyLeft = Participant.GetAttribute(p, shop.Currency)
		r.gained = InventoryService.Count(p, item) - before
		r.botBought = buy(cast.Near, shop.Id)
		r.botCurrency = Participant.GetAttribute(cast.Near, shop.Currency)
		-- The placement, through VoxelService.Request (reach, sight, rate, bounds, spawn cells), on map Grass.
		InventoryService.SelectItem(p, item)
		local grass = VoxelService.Get(cellOf(f, TNT_AT - Vector3.yAxis))
		assert(grass, "no block under the TNT's cell")
		r.onGrass = grass.Type == GRASS and not grass.Placed
		local _, placedReason = VoxelService.Request(p, PLACE, grass.Key, Vector3.yAxis)
		local placedAt = os.clock()
		r.placed = placedReason
		local tnt = VoxelService.Get(tntCell)
		r.primed = tnt ~= nil and tnt.Type == EXPLOSIVES.Block and tnt.Data.Primed == true
		local centre = Grid.Center(tntCell)
		-- A Break during the fuse: "primed" (the control's inert block breaks at once, Hardness 0).
		local _, breakReason = VoxelService.Request(p, BREAK, Grid.Key(tntCell))
		r.breakDuringFuse = breakReason
		-- The blast's fixture, set once the TNT stands (the placer's line of sight to the Grass is clear before it).
		local wool: { { cell: Vector3, record: Record? } } = {}
		for _, offset in WOOL_OFFSETS do
			local cell = cellOf(f, TNT_AT + offset)
			table.insert(wool, { cell = cell, record = setBlock(TNT_AT + offset, WOOL, true) })
		end
		local resisting: { { block: string, record: Record? } } = {}
		for _, row in RESISTING_BREAKS do
			table.insert(resisting, {
				block = row.Block,
				record = setBlock(TNT_AT + row.Offset, row.Block, true),
			})
		end
		local glass = setBlock(TNT_AT + GLASS_OFFSET, GLASS, true)
		local shielded = setBlock(TNT_AT + SHIELDED_OFFSET, WOOL, true)
		local endStone = setBlock(TNT_AT + END_STONE_OFFSET, END_STONE, true)
		local fixture = glass ~= nil and shielded ~= nil and endStone ~= nil
		for _, w in wool do
			fixture = fixture and w.record ~= nil
		end
		for _, b in resisting do
			fixture = fixture and b.record ~= nil
		end
		r.fixture = fixture
		-- The placer into his own radius for the blast, facing the TNT; his push goes the near bot's way, to its wall.
		place(p, standOf(f, PLACER_BLAST_STAND, look))
		heal(p)
		local beds: { Record } = {}
		for _, half in BED_HALVES do
			local bed = VoxelService.Get(cellOf(f, half))
			if bed then
				table.insert(beds, bed)
			end
		end
		local map = mapWithin(tntCell, EXPLOSIVES.RadiusBlocks)
		r.mapCount = #map
		-- The fuse: the dying bot held at LOW_HEALTH until the blast, against any regeneration.
		local starts: { [any]: Vector3 } = {}
		for _, who in { cast.Near, cast.Far, cast.Teammate } do
			local root = Participant.Root(who)
			if root then
				starts[who] = root.Position
			end
		end
		local function blastRows(): { Reading }
			return rowsOf(cap, EXPLOSION_EVENT, placedAt, function(e: Reading): boolean
				return e.match == match
			end)
		end
		local deadline = placedAt + EXPLOSIVES.Fuse + FUSE_LATE
		while os.clock() < deadline and #blastRows() == 0 do
			local humanoid = Participant.Humanoid(cast.Dying)
			if humanoid and humanoid.Health > LOW_HEALTH then
				humanoid.Health = LOW_HEALTH
			end
			RunService.Heartbeat:Wait()
		end
		local blast = blastRows()[1]
		r.blast = if blast
			then {
				placer = blast.placer,
				broken = blast.broken,
				hit = blast.hit,
				after = blast.at - placedAt,
			}
			else nil
		-- His own blast is never kill credit: the last-hit record a death would read names no one for him.
		-- (GetKiller also clears that record, which a passing run leaves empty anyway.)
		r.placerCredit = CombatService.GetKiller(p)
		-- The throw, the landing and the death.
		local travel: { [any]: number } = {}
		waitFrames(THROW_WATCH_SECONDS, function(): boolean
			for who, start in starts do
				local root = Participant.Root(who)
				if root then
					travel[who] = math.max(travel[who] or 0, flatDistance(root.Position, start))
				end
			end
			return false
		end)
		r.blasts = #blastRows()
		r.tntGone = VoxelService.Get(tntCell) == nil
		local woolGone = #wool > 0
		for _, w in wool do
			woolGone = woolGone and w.record ~= nil and VoxelService.Get(w.cell) == nil
		end
		r.woolGone = woolGone
		local resistingGone = #resisting > 0
		local resistingLeft: { string } = {}
		for _, b in resisting do
			local record = b.record
			local gone = record ~= nil and VoxelService.Get(record.Key) == nil
			resistingGone = resistingGone and gone
			if not gone then
				table.insert(resistingLeft, b.block)
			end
		end
		r.resistingGone = resistingGone
		r.resistingLeft = resistingLeft
		r.glassStays = stays(glass)
		r.shieldedStays = stays(shielded)
		r.endStoneStays = stays(endStone)
		local bedsStay = #beds == #BED_HALVES
		for _, bed in beds do
			bedsStay = bedsStay and stays(bed)
		end
		r.bedsStay = bedsStay
		r.bedAlive = cast.Team.Data.BedAlive == true
		r.grassStays = stays(grass)
		local mapStays = #map > 0
		for _, record in map do
			mapStays = mapStays and stays(record)
		end
		r.mapStays = mapStays
		local function damageTo(who: any): { Reading }
			return rowsOf(cap, DAMAGE_EVENT, placedAt, function(e: Reading): boolean
				return e.victim == who
			end)
		end
		local function thrown(who: any): number
			return #rowsOf(cap, KNOCKBACK_EVENT, placedAt, function(e: Reading): boolean
				return e.victim == who
			end)
		end
		-- `who`'s first hit since the placement, and what the falloff at the root's own position when the blast
		-- decided it gives, times `scale`, after `who`'s armour.
		local function blastHitOf(who: any, scale: number): Reading?
			local row = damageTo(who)[1]
			if not row then
				return nil
			end
			local armor = Participant.GetAttribute(who, ARMOR_ATTRIBUTE)
			local kept = 1 - (if type(armor) == "number" then armor else 0)
			local at: Vector3? = row.victimAt
			local studs = EXPLOSIVES.RadiusBlocks * Config.BLOCK
			local share = if at then 1 - (at - centre).Magnitude / studs else nil
			return {
				attacker = row.attacker,
				source = row.source,
				itemId = row.itemId,
				dealt = row.dealt,
				want = if share then EXPLOSIVES.Damage * share * scale * kept else nil,
			}
		end
		r.nearHit = blastHitOf(cast.Near, 1)
		r.nearHits = #damageTo(cast.Near)
		r.nearThrown = #rowsOf(cap, KNOCKBACK_EVENT, placedAt, function(e: Reading): boolean
			return e.victim == cast.Near and e.attacker == p
		end)
		r.nearTravel = travel[cast.Near] or 0
		r.farHits, r.farThrown = #damageTo(cast.Far), thrown(cast.Far)
		r.farTravel = travel[cast.Far] or 0
		r.mateHits, r.mateThrown = #damageTo(cast.Teammate), thrown(cast.Teammate)
		r.mateTravel = travel[cast.Teammate] or 0
		-- The placer in his own radius: SelfScale of his falloff, no attacker, one push with no attacker, alive.
		r.playerHits = #damageTo(p)
		r.placerHits = #rowsOf(cap, DAMAGE_EVENT, placedAt, function(e: Reading): boolean
			return e.victim == p and e.source == EXPLOSIVES.DamageSource
		end)
		r.placerHit = blastHitOf(p, EXPLOSIVES.SelfScale)
		r.placerThrown = #rowsOf(cap, KNOCKBACK_EVENT, placedAt, function(e: Reading): boolean
			return e.victim == p and e.attacker == nil
		end)
		r.placerDeaths = #rowsOf(cap, DEATH_EVENT, placedAt, function(e: Reading): boolean
			return e.victim == p
		end)
		local death = rowsOf(cap, DEATH_EVENT, placedAt, function(e: Reading): boolean
			return e.victim == cast.Dying
		end)[1]
		r.death = if death then { killer = death.killer, cause = death.cause } else nil
		return r
	end)
	-- Clean-up: every block this run set, and a TNT left standing; the dying bot back to full, if it lives.
	for _, record in created do
		if stays(record) then
			VoxelService.Remove(record.Key)
		end
	end
	local left = VoxelService.Get(tntCell)
	if left and left.Type == EXPLOSIVES.Block then
		VoxelService.Remove(left.Key)
	end
	heal(cast.Dying)
	if not ok then
		error(result, 0)
	end
	return result
end

local function tntJudge(r: Reading): boolean
	local shop = EXPLOSIVES.Shop
	local blast = r.blast
	local hit = r.nearHit
	local own = r.placerHit
	local death = r.death
	return r.bought == OK
		and r.currencyLeft == 0
		and r.gained == (shop.Amount or 1)
		and r.botBought == RULE
		and r.botCurrency == shop.Cost
		and r.onGrass == true
		and r.placed == OK
		and r.primed == true
		and r.breakDuringFuse == PRIMED
		and r.fixture == true
		and r.blasts == 1
		and blast ~= nil
		and blast.placer == r.player
		and blast.after >= EXPLOSIVES.Fuse - FUSE_EARLY
		and blast.after <= EXPLOSIVES.Fuse + FUSE_LATE
		and blast.broken == 1 + #WOOL_OFFSETS + #RESISTING_BREAKS
		and blast.hit == BLAST_HITS
		and r.tntGone == true
		and r.woolGone == true
		and r.resistingGone == true
		and r.glassStays == true
		and r.shieldedStays == true
		and r.endStoneStays == true
		and r.bedsStay == true
		and r.bedAlive == true
		and r.grassStays == true
		and r.mapStays == true
		and hit ~= nil
		and r.nearHits == 1
		and hit.attacker == r.player
		and hit.source == EXPLOSIVES.DamageSource
		and hit.itemId == EXPLOSIVES.Block
		and type(hit.dealt) == "number"
		and hit.dealt > 0
		and type(hit.want) == "number"
		and near(hit.dealt, hit.want, DEALT_TOLERANCE)
		and r.nearThrown >= 1
		and r.nearTravel >= MIN_TRAVEL
		and r.farHits == 0
		and r.farThrown == 0
		and r.mateHits == 0
		and r.mateThrown == 0
		and own ~= nil
		and r.placerHits == 1
		and own.attacker == nil
		and own.source == EXPLOSIVES.DamageSource
		and own.itemId == EXPLOSIVES.Block
		and type(own.dealt) == "number"
		and own.dealt > 0
		and type(own.want) == "number"
		and near(own.dealt, own.want, DEALT_TOLERANCE)
		and r.placerThrown == 1
		and r.placerCredit == nil
		and r.placerDeaths == 0
		and death ~= nil
		and death.killer == r.player
		and death.cause == DAMAGE_CAUSE
end

local function tntText(r: Reading): string
	local blast = r.blast
	local hit = r.nearHit
	local own = r.placerHit
	local death = r.death
	return string.format(
		"bought %s (%s left, +%s), bot's %s (%s) | on Grass %s, placed %s, primed %s, break during the fuse %s, fixture %s | blasts %s%s | TNT gone %s, Wool gone %s, Wood, Clay and End Stone on top gone %s (left [%s]), Glass %s, shielded Wool %s, End Stone further out %s, beds %s alive %s, Grass %s, map %s of %s | near %s travel %.2f thrown %s | far hits %s thrown %s travel %.2f | teammate hits %s thrown %s travel %.2f | placer hits %s (%s from the blast) %s, thrown %s, credit %s, deaths %s | death %s",
		tostring(r.bought),
		tostring(r.currencyLeft),
		tostring(r.gained),
		tostring(r.botBought),
		tostring(r.botCurrency),
		tostring(r.onGrass),
		tostring(r.placed),
		tostring(r.primed),
		tostring(r.breakDuringFuse),
		tostring(r.fixture),
		tostring(r.blasts),
		if blast
			then string.format(
				" (placer %s, after %.2fs, broken %s, hit %s)",
				nameOf(blast.placer),
				blast.after,
				tostring(blast.broken),
				tostring(blast.hit)
			)
			else "",
		tostring(r.tntGone),
		tostring(r.woolGone),
		tostring(r.resistingGone),
		table.concat(r.resistingLeft or {}, ","),
		tostring(r.glassStays),
		tostring(r.shieldedStays),
		tostring(r.endStoneStays),
		tostring(r.bedsStay),
		tostring(r.bedAlive),
		tostring(r.grassStays),
		tostring(r.mapStays),
		tostring(r.mapCount),
		if hit
			then string.format(
				"%s by %s dealt %s want %s",
				tostring(hit.source),
				nameOf(hit.attacker),
				numberText(hit.dealt),
				numberText(hit.want)
			)
			else "not hit",
		r.nearTravel or 0,
		tostring(r.nearThrown),
		tostring(r.farHits),
		tostring(r.farThrown),
		r.farTravel or 0,
		tostring(r.mateHits),
		tostring(r.mateThrown),
		r.mateTravel or 0,
		tostring(r.playerHits),
		tostring(r.placerHits),
		if own
			then string.format(
				"%s by %s dealt %s want %s",
				tostring(own.source),
				nameOf(own.attacker),
				numberText(own.dealt),
				numberText(own.want)
			)
			else "not hit",
		tostring(r.placerThrown),
		nameOf(r.placerCredit),
		tostring(r.placerDeaths),
		if death
			then string.format("killer %s cause %s", nameOf(death.killer), tostring(death.cause))
			else "none"
	)
end

MARKS[TNT] = function(): Mark
	local session = startMatch(TNT_BOTS, true, nil)
	local cast = castOf(session)
	local control: Reading = withControl(breakPrime(true), breakPrime(false), function(): any
		return tntRun(cast)
	end)
	local real: Reading = tntRun(cast)
	closeSessions()
	-- The design's control column too: the placed TNT is an inert block (placed, never primed, its Break "ok" at
	-- once) and nothing explodes.
	local controlIsBase = control.placed == OK
		and control.primed == false
		and control.breakDuringFuse == OK
		and control.blasts == 0
	return {
		pass = tntJudge(real),
		controlFailed = not tntJudge(control) and controlIsBase,
		evidence = string.format(
			"want: bought for %d %s, a bot refused; Break during the fuse %q; one blast after %gs; the TNT, %d Wool, the Wood, the Clay and the End Stone on top gone; Glass, shielded Wool, End Stone at %d, the bed and the map stay; the near bot hit by the player and moved %g+ studs; the placer at %d hit for %g of his falloff with no attacker and no credit; the one at %d blocks and the teammate untouched; the one on %d HP killed by the player; the control an inert TNT and no blast | real %s | control %s",
			EXPLOSIVES.Shop.Cost,
			EXPLOSIVES.Shop.Currency,
			PRIMED,
			EXPLOSIVES.Fuse,
			#WOOL_OFFSETS,
			NEAR_BLOCKS,
			MIN_TRAVEL,
			SELF_BLOCKS,
			EXPLOSIVES.SelfScale,
			FAR_BLOCKS,
			LOW_HEALTH,
			tntText(real),
			tntText(control)
		),
	}
end

-- ─── Running marks ─────────────────────────────────────────────────────────

local SAVED_ATTRIBUTES = { ARMOR_ATTRIBUTE, IRON, GOLD, DIAMOND, EMERALD }

-- Every control off and every match this harness started closed.
local function restoreAll()
	pcall(breakBedWars(BREAK_UPGRADES, false))
	pcall(breakBedWars(BREAK_TIERS, false))
	local module = Services:FindFirstChild("ExplosionService")
	if module and module:IsA("ModuleScript") then
		pcall(function()
			(require(module) :: any)._Break(BREAK_PRIME, false)
		end)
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
	local p = firstPlayer()
	local saved = savedAttributes(p, SAVED_ATTRIBUTES)
	local ok, result = pcall(MARKS[name])
	pcall(restoreAll)
	restoreAttributes(p, SAVED_ATTRIBUTES, saved)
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

-- The marks check C171 needs: the loop's three, and Tnt while Explosives is on.
local function needed(): { string }
	local list = { UPGRADES, TIERS, PLAY_AGAIN }
	if Config.Explosives.Enabled then
		table.insert(list, TNT)
	end
	return list
end

local function c171(): Check
	local passed = tally()
	local need = needed()
	local all = true
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = results[name]
		local done = m ~= nil and m.pass and m.controlFailed
		if table.find(need, name) and not done then
			all = false
		end
		local state: string
		if busy == name then
			state = "running"
		elseif not markOn(name) then
			state = "switch off"
		elseif not m then
			local control = playAgainControl
			if name == PLAY_AGAIN and control then
				state = string.format(
					"control ran (it %s); now t171PlayAgain with control = false",
					if control.failed
						then "failed, as it must"
						else "did not fail with its control column: " .. control.evidence
				)
			else
				state = "not run: " .. HOW_TO_RUN[name]
			end
		elseif done then
			state = "pass"
		else
			state = string.format(
				"FAIL (real %s, control %s) %s",
				if m.pass then "passed" else "failed",
				if m.controlFailed
					then "failed"
					else "did not fail with its control column, or was not run first",
				m.evidence
			)
		end
		table.insert(parts, name .. "=" .. state)
	end
	return {
		pass = all,
		evidence = string.format(
			"LoopMarks %d of %d; needs %s; ",
			passed,
			#MARK_NAMES,
			table.concat(need, ", ")
		) .. table.concat(parts, " | "),
	}
end

-- ─── PlayAgain ─────────────────────────────────────────────────────────────

local function joinsOf(rows: { Reading }): { Reading }
	local out: { Reading } = {}
	for _, row in rows do
		if row.action == JOIN then
			table.insert(out, row)
		end
	end
	return out
end

-- The run's logger and poll off, and its matches closed. `leaveQueue` also takes the player out of a queue: the
-- check and the next start do; a run that ends on its own does not (the logger left every Join it saw already).
local function endPlayAgainRun(run: PlayAgainRun, leaveQueue: boolean)
	run.Connection:Disconnect()
	run.Poll:Disconnect()
	if leaveQueue then
		QueueService.Leave(run.Player)
	end
	closeSessions()
end

-- The assertion, without the client's switch: one Join for "BedWars" on the server, which found the player in no
-- match and in no queue when it landed (the server's own readings, so both can fail), and the client's evidence of
-- a press, one Join sent, and nothing pending. The client's own inMatch / queued are only logged: it records a row
-- after its guard, so they are false whenever a row exists.
local function playAgainCore(e: Reading?, rows: { Reading }): boolean
	local joins = joinsOf(rows)
	local join = joins[1]
	local fired = if e and type(e.fired) == "table" then e.fired else {}
	local sent = fired[1]
	return e ~= nil
		and e.pressed == true
		and e.pending == nil
		and #fired == 1
		and type(sent) == "table"
		and sent.mode == BEDWARS
		and #joins == 1
		and join.modeId == BEDWARS
		and join.inMatch == false
		and join.queued == false
end

local function playAgainText(e: Reading?, rows: { Reading }): string
	local server: { string } = {}
	for _, row in rows do
		table.insert(
			server,
			string.format(
				"%s %s inMatch=%s queued=%s",
				tostring(row.action),
				tostring(row.modeId),
				tostring(row.inMatch),
				tostring(row.queued)
			)
		)
	end
	local client =
		"no client evidence: Rewards._PlayAgainFired:Invoke('state'), then clientEvidence"
	if e then
		local fired: { string } = {}
		for _, f in if type(e.fired) == "table" then e.fired else {} do
			table.insert(
				fired,
				string.format(
					"%s (logged after its guard: inMatch=%s queued=%s)",
					tostring(f.mode),
					tostring(f.inMatch),
					tostring(f.queued)
				)
			)
		end
		client = string.format(
			"shown=%s pressed=%s pending=%s mode=%s broken=%s fired [%s]",
			tostring(e.shown),
			tostring(e.pressed),
			tostring(e.pending),
			tostring(e.mode),
			tostring(e.broken),
			table.concat(fired, "; ")
		)
	end
	return string.format("server [%s] | client %s", table.concat(server, "; "), client)
end

local function playAgainStart(args: { [string]: any }): { [string]: any }
	if not playAgainOn() then
		return { ok = false, error = "switch off" }
	end
	if type(args.control) ~= "boolean" then
		return { ok = false, error = "control is true (the control, first) or false" }
	end
	if busy and busy ~= PLAY_AGAIN then
		return { ok = false, error = "busy: " .. busy .. " is running" }
	end
	local old = playAgainRun
	if old then
		playAgainRun = nil
		pcall(endPlayAgainRun, old, true)
	end
	busy = PLAY_AGAIN
	local ok, result = pcall(function(): any
		evidence[PLAY_AGAIN_EVIDENCE] = nil -- this run's client evidence only
		local session = startMatch(PLAY_AGAIN_BOTS, true, nil)
		local match = session.Match
		local p = session.Player :: Player
		local bot = session.Bots[1]
		local rows: { Reading } = {}
		-- His queue as of the frame before each request: QueueService's own handler may run before or after the
		-- logger's, so the logger reads this poll, never the queue after the request.
		local queuedBefore: string? = QueueService.GetQueue(p)
		local poll = RunService.Heartbeat:Connect(function()
			queuedBefore = QueueService.GetQueue(p)
		end)
		-- Studio only, this player only: what he sends. A Join is left again at once, so no real match starts.
		local connection = Net.Get(QUEUE_REMOTE).OnServerEvent
			:Connect(function(from: Player, action: unknown, modeId: unknown)
				if from ~= p or #rows >= LOG_LIMIT then
					return
				end
				local actionName = if type(action) == "string" then action else typeof(action)
				table.insert(rows, {
					action = actionName,
					modeId = if type(modeId) == "string" then modeId else nil,
					inMatch = MatchService.GetMatch(from) ~= nil,
					queued = queuedBefore ~= nil,
					at = os.clock(),
				})
				if actionName == JOIN then
					task.defer(QueueService.Leave, from)
				end
			end)
		task.delay(PLAY_AGAIN_END_AFTER, function()
			if match.State == PLAYING then
				local winners = match:GetTeam(bot)
				match:End(if winners then winners.Members else { bot })
			end
		end)
		-- A walk that never reaches its check must not leave the logger un-queueing the player for the session.
		local abandonAfter = PLAY_AGAIN_END_AFTER
			+ Config.EndScreenTime
			+ PLAY_AGAIN_ABANDON_SECONDS
		task.delay(abandonAfter, function()
			local current = playAgainRun
			if current and current.Connection == connection then
				playAgainRun = nil
				pcall(endPlayAgainRun, current, false)
				if busy == PLAY_AGAIN then
					busy = nil
				end
			end
		end)
		local now = os.clock()
		playAgainRun = {
			Match = match,
			Player = p,
			Control = args.control,
			Rows = rows,
			Connection = connection,
			Poll = poll,
			ClosesAt = now + PLAY_AGAIN_END_AFTER + Config.EndScreenTime,
		}
		return {
			ok = true,
			mark = PLAY_AGAIN,
			control = args.control,
			matchId = match.Id,
			endsIn = PLAY_AGAIN_END_AFTER,
			closesIn = PLAY_AGAIN_END_AFTER + Config.EndScreenTime,
		}
	end)
	if not ok then
		local run = playAgainRun
		playAgainRun = nil
		if run then
			pcall(endPlayAgainRun, run, true)
		else
			pcall(closeSessions)
		end
		busy = nil
		return { ok = false, error = tostring(result) }
	end
	return result
end

local function playAgainCheck(args: { [string]: any }): { [string]: any }
	local run = playAgainRun
	if not run then
		return { ok = false, error = "no Play again run: t171PlayAgain { step = 'start' } first" }
	end
	if args.control ~= run.Control then
		return { ok = false, error = "this run started with control = " .. tostring(run.Control) }
	end
	-- The match's own close, then the Join it brings (a control's never comes).
	waitFor(math.max(0, run.ClosesAt + PLAY_AGAIN_JOIN_WAIT - os.clock()), function(): boolean
		return #joinsOf(run.Rows) > 0
	end)
	playAgainRun = nil
	pcall(endPlayAgainRun, run, true)
	busy = nil
	if not playAgainOn() then
		return { ok = false, error = "switch off" }
	end
	local e: Reading? = evidence[PLAY_AGAIN_EVIDENCE]
	local core = playAgainCore(e, run.Rows)
	local text = playAgainText(e, run.Rows)
	if run.Control then
		-- A control counts only when the client's own switch was off (its "break"), and the assertion then failed.
		-- The design's control column too: no button was there to press, and no Join left either side.
		local sentByClient = if e and type(e.fired) == "table" then #e.fired else 0
		local failed = e ~= nil
			and e.broken == true
			and e.pressed == false
			and sentByClient == 0
			and #joinsOf(run.Rows) == 0
			and not core
		playAgainControl = { failed = failed, evidence = text }
		results[PLAY_AGAIN] = nil -- the real run comes next
		return {
			ok = true,
			mark = PLAY_AGAIN,
			control = true,
			controlFailed = failed,
			evidence = text,
			marks = tally(),
		}
	end
	local control = playAgainControl
	local m: Mark = {
		pass = e ~= nil and e.broken == false and core,
		controlFailed = control ~= nil and control.failed,
		evidence = string.format(
			"want one Join %q on the server, from no match and no queue, the client's press and one Join sent, nothing pending; the control no button and no Join | real %s | control %s",
			BEDWARS,
			text,
			if control then control.evidence else "not run first"
		),
	}
	results[PLAY_AGAIN] = m
	return {
		ok = true,
		mark = PLAY_AGAIN,
		control = false,
		pass = m.pass,
		controlFailed = m.controlFailed,
		evidence = m.evidence,
		marks = tally(),
	}
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t171Mark = function(args: { [string]: any }): { [string]: any }
	local name = args.mark
	if type(name) ~= "string" or not MARKS[name] then
		return {
			ok = false,
			error = "mark is Upgrades, Tiers or Tnt (PlayAgain runs through t171PlayAgain)",
		}
	end
	if not markOn(name) then
		return { ok = false, error = "switch off" }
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

handlers.t171PlayAgain = function(args: { [string]: any }): { [string]: any }
	if args.step == START_STEP then
		return playAgainStart(args)
	elseif args.step == CHECK_STEP then
		return playAgainCheck(args)
	end
	return { ok = false, error = "step is 'start' or 'check'" }
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function LoopHarness.Init(deps: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"LoopHarness runs in Studio only"
	)
	if not Config.Loop.Enabled and not Config.Explosives.Enabled then
		return -- both switches off: every Wave 2 and 3 path is the build before it, and C171 has nothing to measure
	end
	if initialized then
		return
	end
	initialized = true
	evidence = deps.Evidence
	markBaseline = deps.Mark
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c171)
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

return LoopHarness
