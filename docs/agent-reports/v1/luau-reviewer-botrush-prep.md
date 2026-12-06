=== REVIEW REPORT ===
Cycle: VoxelWars, live gameplay tuning BOT-RUSH-PACE (offline review of a PREPARED change; nothing applied; goes live on Aiden's next publish)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-botrush-prep.md
Architecture: inline (Game Master spec for BOT-RUSH-PACE: RushAfterSeconds 60, NewPlayerRushAfterSeconds 120 at AccountLevel <= NewPlayerMaxLevel 2 or missing, harness unchanged, Studio-only override, Option B hold at the team spawn, issue #3 intended)
Task: Review revision 2 of the scripter's prepared Config, Brains.BedWars and BotHarness edits (scratch botrush/new, edits, calc, plan) as live code.
Scope: FOCUSED — 3 prepared scripts: new/BedWars.luau read in full (352 lines) plus calc/BedWars.diff against orig (262 lines); the Config hunk with its Bots table (new lines 1043-1149); the 5 BotHarness hunks plus every helper they call (new/BotHarness.luau lines 120-330, 457-470, 703-712, 3090-3140) and the checks they touch (Studio lines C18 1339-1375, t129Stuck 2507-2686). BotHarness line numbers below are Studio (mirror) lines unless marked "new". 18 integration points checked (MatchService Start/LeaveMatch/Eliminate/SpawnPlayer/endIfNoRealPlayers, BotService.tickBot, BotNav MoveTo/Stop/PathTo/unstick, Participant, Bot, StatsService.setAttributes, Modes.BedWars Build/Respawn/CanPlace/CanBreak/tickGenerators, VoxelService handleBreak and SetBlock, CharacterService.Spawn, AudioEvents Block_Changed, TrainingProbe Fire/Leave, GearHarness t125Match, Main's harness require). Out of scope: the rest of BotHarness (3140 lines; unchanged code), every other brain and mode (untouched).
Completeness: every in-scope script or range read to its last line; new/BedWars.luau 352/352. Studio equals orig/ and the mirror by bytes and djb2 for the 3 targets and the 7 dependencies read from the mirror (Config 79694/3336447993, Brains.BedWars 7260/3769280151, BotHarness 96049/77876618, BotNav 14666/2205971747, BotService 17946/3422324835, MatchService 30187/2943401180, Modes.BedWars 17596/862764380, Participant 7502/1542899355, VoxelService 17713/4052637486, CharacterService 7595/2962341448; 146 scripts), so mirror line numbers are Studio line numbers. Cited Studio lines confirmed with script_read (Brains.BedWars 89-141, MatchService 776-784).
Play session: none (get_studio_state: Edit only). Read-only: one hash chunk and one TextBox count, no require, no write.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Real mirror (66027f5c): no findings. Scratch preview: gate/gate-preview-new.json reads blocking 0, findings 0 on 146 files, and I confirmed its three swapped files are byte-equal to new/ (cmp), so the preview judged this revision. No finding to judge.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 3)

#1 [MEDIUM]: A holding bot parks on the spawn point where its teammate respawns and idles (reach B is too short)
Location: ServerScriptService.Server.Bots.Brains.BedWars (prepared: botrush/new/BedWars.luau:49-50 and 207-221; mirror after apply: ServerScriptService/Server/Bots/Brains/BedWars.luau)
Expected: Option B: the bot waits at its team spawn, off the pad, and leaves the respawn clean (scripter's #4).   Actual: walkHome stops only on the first brain tick within B = 3 studs. A bot walks WalkSpeed 14 x TickInterval 0.2 = 2.8 studs between ticks, and Humanoid:MoveTo carries it all the way to the target (Config's BridgeCenterTolerance comment: R6 MoveTo stops about 0.8 short). So it ends 0.2 to 3 studs from the spawn point, usually about 0.8 to 2: on the point, not beside it.
- CharacterService.Spawn pivots every respawn to exactly team.Data.Spawn (CharacterService.luau:161), and no script sets a CollisionGroup, so characters collide.
- During the 60-120 s hold, a player who dies (or falls into the void) respawns inside or against the bot. Their client resolves the overlap with a pop or shove.
- An idle new player standing on the spawn (the R1-20 case and the audience of this change) is walked into by the teammate bot. The bot aims at the exact spawn point and stops only on contact. It does this again after every fight and every knockback.
- Blue's two bots aim at one point. The second presses into the first until it slides round.
- A ring of player blocks next to the spawn (cells 3 studs out) holds a bot about 5 studs away for the rest of the hold. It can never get within 3, so it jumps and sidesteps, and it spends a path token every PathRecomputeSeconds.
- Two blocks (6 studs) removes all four cases. The bot stops between 3.2 and 6 studs out, which is clear of a respawning torso (2 studs for two half-widths) and of an adjacent ring. It is still at least 9.00 studs from any pad on the real map (15.00 - 6; pickup radius 4.50), and it is inside the island (radius 6 cells) and short of the bed (9.00).
- The match start still spawns team members at one CFrame, as today. That is unchanged and out of scope.
Impact: For 1-2 minutes of every queued Bed Wars match, a respawn or an idle player beside a holding teammate can be shoved or popped, and two same-team bots can jostle. This is cosmetic but visible to exactly the new players this change is for, and it ships on sight. Not confirmed in play: case (e) in #4 confirms it.
Fix: luau-scripter — add the named constant HOLD_REACH = 2 * B and pass it in hold(); no new Config row, still no magic number outside a named constant (the same form as GENERATOR_REACH).
Current code (new/BedWars.luau:49-50):
```lua
local RAID_REACH = Config.BlockReach - B -- studs from the bed before breaking
local LEVEL_ATTRIBUTE = "AccountLevel" -- StatsService sets it on every real player
```
Replacement code (complete block, paste as-is):
```lua
local RAID_REACH = Config.BlockReach - B -- studs from the bed before breaking
-- A holding bot stops on the first brain tick within two blocks of its spawn. Between ticks it
-- walks at most WalkSpeed * TickInterval (2.8 studs), so it stops 3.2 to 6 studs off the spawn
-- point: clear of a teammate who respawns or idles there, and at least 9 studs from any pad.
local HOLD_REACH = 2 * B
local LEVEL_ATTRIBUTE = "AccountLevel" -- StatsService sets it on every real player
```
Current code (new/BedWars.luau:207-221):
```lua
--[[
	Home with its wool until the hold ends: at its team spawn, five blocks from the iron pad
	(Modes.BedWars builds the pad at spawn + 5 cells), far outside GeneratorPickupRadius, so a
	real teammate keeps the team's iron. Its reach is one block, the reach bridge() gives a
	waypoint, so a teammate or the second bot of its team standing on the spawn cannot leave
	it pressing in BotNav's unstick.
]]
local function hold(bot: Bot, match: any, team: any)
	if not holding(match) then
		bot.Brain.CollectByPath = nil
		setPhase(bot.Brain, "Bridge")
		return
	end
	walkHome(bot, team.Data.Spawn.Position, B)
end
```
Replacement code (complete function, paste as-is):
```lua
--[[
	Home with its wool until the hold ends: within HOLD_REACH of its team spawn, so it never
	stands on the spawn point where a teammate respawns or idles (CharacterService.Spawn pivots
	there, and characters collide), and at least three blocks from the iron pad (Modes.BedWars
	builds the pad at spawn + 5 cells), far outside GeneratorPickupRadius, so a real teammate
	keeps the team's iron. Two bots of one team, or a ring of blocks next to the spawn, leave
	room inside that reach, so neither presses in BotNav's unstick.
]]
local function hold(bot: Bot, match: any, team: any)
	if not holding(match) then
		bot.Brain.CollectByPath = nil
		setPhase(bot.Brain, "Bridge")
		return
	end
	walkHome(bot, team.Data.Spawn.Position, HOLD_REACH)
end
```
Also update the scripter report's "Hold's reach is one block" paragraph and the map-proof column ("within 3 studs ... 12.00" becomes "within 6 studs ... 9.00"; calc/map-distances.txt the same).

#2 [LOW]: A wrong apply order stalls every queued Bed Wars bot, and no harness check would see it; add a fail-soft guard that C18 still catches
Location: ServerScriptService.Server.Bots.Brains.BedWars (prepared: botrush/new/BedWars.luau:54 and 107-131)
Expected: Config, then BedWars, then BotHarness is publish-safe at every step. I confirmed this: Config alone adds rows nothing reads; nothing iterates Config.Bots.BedWars (BotHarness:1156 reads WoolEntryId only); Config is not frozen; BotHarness is Studio-only.   Actual: if the brain lands without the rows, every non-harness path through RushAfter compares against a nil row:
- `level <= nil`;
- `os.clock() - startedAt < nil`, after `return TUNING.RushAfterSeconds`;
- `TUNING.NewPlayerRushAfterSeconds` nil for a missing level.
Each errors at every Buy exit and every Hold tick. BotService's pcall (BotService.luau:325-341) contains it to a `[Bots] brain error BedWars` warning, 5 per second per bot, and the bots stand at the kiosk. RushAfter returns 0 for a harness match before it reads a row, and play case (a) sets override 0, so C01-C19, C128 (closed at age about 0) and case (a) would all pass on the broken build. Only plan cases (b) and (c) would show it.
Impact: Only an operator error causes this (the order is stated, and every write is read back). But Aiden publishes on sight and a Team Create drop can lose edits, and the failure would break Bed Wars live. The guard turns it into today's timing plus one boot-time `[Bots]` line, which C18 (BotHarness:1353-1358 counts every `[Bots]` line in LogService history) fails on in every Studio session. So the fallback does not hide the missing row from tests: it makes the miss visible to the harness, which it is not today.
Fix: luau-scripter — check the three rows once at module load, warn once with the "[Bots]" prefix, and return 0 from RushAfter while they are missing. Recommended in the same rewrite as #1.
Current code (new/BedWars.luau:54):
```lua
local rushOverride: number? = nil -- Studio only (_SetRushAfter)
```
Replacement code (paste as-is; the blank line before `local function homeGenerator` stays):
```lua
local rushOverride: number? = nil -- Studio only (_SetRushAfter)

-- The three BOT-RUSH-PACE rows. Without them (this brain applied before its Config rows) no match
-- holds, today's timing, and the boot log carries one "[Bots]" line, which C18 fails on.
local RUSH_ROWS_PRESENT = typeof(TUNING.RushAfterSeconds) == "number"
	and typeof(TUNING.NewPlayerMaxLevel) == "number"
	and typeof(TUNING.NewPlayerRushAfterSeconds) == "number"
if not RUSH_ROWS_PRESENT then
	warn("[Bots] Config.Bots.BedWars lacks the BOT-RUSH-PACE rows: Bed Wars bots do not hold")
end
```
Current code (new/BedWars.luau:107-121):
```lua
--[[
	Seconds after match.StartedAt before this match's bots may bridge (BOT-RUSH-PACE).
	A harness match gets 0, today's timing, whatever the override. Otherwise the
	Studio override when set, else NewPlayerRushAfterSeconds while any real player
	still in the match is new (AccountLevel at or below NewPlayerMaxLevel, or none
	yet), else RushAfterSeconds.
]]
function BedWars.RushAfter(match: any): number
	if match.Source == "harness" then
		return 0
	end
	if rushOverride ~= nil then
		return rushOverride
	end
	for _, p in match.Players do
```
Replacement code (the rest of RushAfter, lines 122-131, is unchanged):
```lua
--[[
	Seconds after match.StartedAt before this match's bots may bridge (BOT-RUSH-PACE).
	A harness match gets 0, today's timing, whatever the override. Otherwise the
	Studio override when set, else 0 while Config lacks the rows, else
	NewPlayerRushAfterSeconds while any real player still in the match is new
	(AccountLevel at or below NewPlayerMaxLevel, or none yet), else RushAfterSeconds.
]]
function BedWars.RushAfter(match: any): number
	if match.Source == "harness" then
		return 0
	end
	if rushOverride ~= nil then
		return rushOverride
	end
	if not RUSH_ROWS_PRESENT then
		return 0
	end
	for _, p in match.Players do
```

#3 [LOW]: The brain's header says the hold changes in a case where it cannot
Location: ServerScriptService.Server.Bots.Brains.BedWars (prepared: botrush/new/BedWars.luau:11-24)
Expected: the comment states the rule the code runs.   Actual: the header says "when the last one above NewPlayerMaxLevel leaves, the hold is NewPlayerRushAfterSeconds again". RushAfter returns 120 while ANY real player still InMatch is new, so a veteran leaving never changes the hold. The live change goes the other way:
- when the last new player leaves (LeaveMatch sets InMatch false, MatchService.luau:830-831; an eliminated player follows after EliminateDelay, 438-442), the hold drops from 120 to 60;
- a match already 60-120 s old then bridges at its next decision.
- In live play RushAfter can only fall: Players is fixed at Start (MatchService.luau:703), and InMatch only goes false. So Hold cannot flap.
- This is the behaviour the Game Master accepted as #3 ("follows the real players still in the match"); only the example is wrong.
Impact: none at run time; a wrong comment misleads the next scripter and reviewer.
Fix: luau-scripter — replace the paragraph. The text names HOLD_REACH (#1) and the C18 line (#2). If #2 is not taken, drop the sentence beginning "Without its three Config rows".
Current code (new/BedWars.luau:11-24):
```lua
	The hold (BOT-RUSH-PACE, Aiden 2026-11-14, "Soften the start"): a bot with
	its wool waits at its team spawn (phase Hold, still defending), off the
	iron pad so a real teammate keeps the team's iron, until its match has been
	Playing for RushAfter(match) seconds, then bridges. That is
	Config.Bots.BedWars.RushAfterSeconds, or NewPlayerRushAfterSeconds while a
	real player still in the match is at NewPlayerMaxLevel or lower (no
	AccountLevel counts as new). It follows the real players still in the
	match at every decision: when the last one above NewPlayerMaxLevel leaves,
	the hold is NewPlayerRushAfterSeconds again (Game Master, 2026-11-14), and
	a bot that respawns while the match is young holds too. Harness matches
	never hold. The spawn is always a good stand: its map block cannot be
	broken, and Modes.BedWars.CanPlace keeps the two cells above it clear.
	Studio only: _SetRushAfter(seconds?) forces the hold of every other match on
	this server; nil restores the rows.
```
Replacement code (paste as-is, inside the existing --[[ ]] header):
```lua
	The hold (BOT-RUSH-PACE, Aiden 2026-11-14, "Soften the start"): a bot with
	its wool waits within HOLD_REACH of its team spawn (phase Hold, still
	defending), off the spawn point and the iron pad, so a real teammate keeps
	the team's iron and respawns clear, until its match has been Playing for
	RushAfter(match) seconds, then bridges. That is
	Config.Bots.BedWars.RushAfterSeconds, or NewPlayerRushAfterSeconds while a
	real player still in the match is at NewPlayerMaxLevel or lower (no
	AccountLevel counts as new). It follows the real players still in the
	match at every decision (Game Master, 2026-11-14): when the last new one
	leaves, the hold drops to RushAfterSeconds and a match already older than
	that bridges at its next decision; a bot that respawns while the match is
	young holds too. Harness matches never hold. The spawn is always a good
	stand: its map block cannot be broken, and Modes.BedWars.CanPlace keeps the
	two cells above it clear. Without its three Config rows no match holds and
	the boot log carries one "[Bots]" line (C18 fails on it). Studio only:
	_SetRushAfter(seconds?) forces the hold of every other match on this
	server; nil restores the rows.
```
Proof the three blocks are paste-ready: I applied #1-#3 to a copy of new/BedWars.luau (reviewer scratch reviewer-botrush/BedWars.candidate.luau: 371 lines, 12206 bytes, LF only, line 1 --!strict, ends `return BedWars`). The vendored StyLua 2.5.2 `--check` with the game's stylua.toml is clean; Selene 0.29.0 with the game's selene.toml gives 0 errors and 0 warnings, and a planted control gave 1 error and 1 warning; no line is over 100 columns. These numbers are a check, not the target: the scripter regenerates new/ and edits/BedWars.json and reports its own bytes and hash.

#4 [LOW]: The play-test plan's thresholds follow the old reach, and the plan never respawns the player beside a holding teammate
Location: scripter report "Play-test plan", plan/chunks.md
Expected: every threshold follows HOLD_REACH, #1 is proved in play, and a forced AccountLevel survives the run.   Actual:
- (b) and (c) read `toSpawn <= 3` and `toPad >= 12`.
- No case kills the player during a hold.
- Case (b) forces level 5 even when the Studio player's real level would give the 60 s hold anyway. A forced value is rewritten by any profile change: StatsService.changed calls setAttributes (StatsService.luau:779-781), which writes AccountLevel from Xp (751), so a kill, death or reward voids the run.
Impact: with #1 applied, the plan as written would fail a correct build on `toSpawn`, and #1 would stay unproved.
Fix: luau-scripter, in the report and plan/chunks.md:
- (b), (c) and pass rule B step 1: `toSpawn <= 6` (HOLD_REACH) and `toPad >= 9`. Pass rule B steps 2-3 are unchanged: I1 to I2 is still at least 15 and at most 48 at age about 45.
- New case (e), the respawn beside a holding teammate (#1's proof):
  - `H("rush", { seconds = 120 })`. The override does not read AccountLevel, so the death's profile change cannot void it. Then client-clear, client-join, and leave the player idle at its spawn.
  - At age about 30, once the teammate bot reads Hold, `stopped` true and `toSpawn` in (2, 6], set the player's Humanoid.Health = 0 on the server. Report it as the transport.
  - After RespawnTime (5 s), and 1 s after the new character appears: `players[1].toSpawn <= 1.5` (it stayed where CharacterService.Spawn put it), and the teammate bot is still Hold with `toSpawn > 2` and `iron` unchanged.
  - Then `H("rush", { reset = true })` and client-leave.
- Setup: note L0. If L0 >= 3, run (b) without setting the attribute, and force a value only for the case the native level does not give.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82 (unchanged). PassService's PromptGamePassPurchaseFinished handler is server-side and re-checks ownership (PassService:225, 294; reviewed in earlier cycles). This change touches no purchase code. Bots buy wool with in-match Iron through ShopService, not Robux.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (script_grep "ProcessReceipt =").
- PolicyService: not applicable to this change (no paid random item or trade touched).
- Free text between players: no TextBox in the place (execute_luau count: 0); no UI touched.
- Client-supplied amount/reward/position/outcome: none; no remote added or changed. The hold reads the server clock (os.clock against match.StartedAt, set by os.clock at Playing, MatchService.luau:779) and the server-written AccountLevel (StatsService.luau:751).

VERIFIED CORRECT:
- Security:
  - REMOTES none: the diffs add no remote, handler or fire.
  - `rush` is a handler on the Studio-only BindableFunction HarnessCall:
    - invoke runs assertStudio() and pcalls every handler (BotHarness:2981-2996);
    - Main requires BotHarness only `if Config.IsStudio` (Main.server.luau:207-210).
  - `_SetRushAfter` asserts Config.IsStudio, and `rushOverride` is written nowhere else.
  - No ServerStorage.AgentHelpers in the place.
- Data: no DataStore, profile or schema code touched; SCHEMA_VERSION 3 unchanged (schema-guard preview clean). AccountLevel is read, never written. The plan's forced attribute is session-only.
- Memory and lifecycle:
  - No new connection, table or per-player state. `rushOverride` is one module upvalue, cleared by `rush { reset = true }` and by harness `reset`.
  - Bot.LoadCharacter resets Brain = {} (Bot.luau:100), so a respawn restarts at Collect.
  - Brains tick only while match.State == "Playing" and the bot is alive (BotService.luau:311), so a match that ends during the hold simply stops ticking.
  - Each bot's tick is pcalled (325-341): an error is one warning and the loop goes on.
  - Hold to Bridge clears CollectByPath. A stale Stuck from the walk home is cleared by Bridge's first MoveTo to a new goal (BotNav.luau:169-174) before Bridge reads it.
- Brain correctness:
  - All three of buy()'s former Bridge exits call leaveHome, and nothing else enters Bridge before the hold ends: Raid's "done" is reachable only from Bridge, and Bridge's noblocks goes to Collect.
  - Tick dispatches Hold, and the defend check covers Collect, Buy and Hold (DefendRadius 15 from a bot within 6 studs of the spawn covers the bed at 9).
  - walkHome is Collect's old body with gen.Pos and GENERATOR_REACH turned into parameters: the same calls in the same order (hunk @@ -94,23 against Studio lines 96-114 read by script_read), and Collect passes exactly those values.
  - C129's t129Stuck starts through handlers.start (Source "harness"), so its Collect walk and `row.phase` are unaffected.
  - Hold cannot stall. `holding` turns false once the match age reaches RushAfter, which is a finite row, 0 for harness, or the harness-validated override (finite, >= 0; the brain's own assert refuses NaN).
  - Own bed gone during the hold: the bot keeps holding and defending, then bridges, and does not respawn.
  - Respawn mid-hold: Collect, then Buy, then leaveHome, which holds while the match is young.
  - No kiosk: the same Bridge, noblocks, Collect loop as today, only delayed.
  - Strict reading by hand:
    - `seconds == nil or seconds >= 0` refines `seconds`;
    - `rushOverride` is refined before it is returned;
    - TUNING's rows are plain table literals with no type cast (Config Bots table, new/Config.luau lines 1043-1149).
- Performance:
  - RushAfter runs once per Buy exit and once per Hold tick. Each call loops over at most 8 participants (Bed Wars MaxPlayers 8), with one table lookup, typeof and IsA, and one GetAttribute each. It allocates nothing.
  - Worst case is MaxBotsPerServer 16 at 5 Hz, about 640 attribute reads a second. No cache is warranted, since one would need invalidation on a level change and on a leave.
  - Path budget: the walk home is MoveTo first; PathTo starts only after MoveTimeoutSeconds (4) and costs at most one token per PathRecomputeSeconds (1.5) per bot, as Collect does today.
- Cross-system and apply order:
  - Config, then BedWars, then BotHarness is publish-safe at every step (see #2).
  - BedWars before Config errors on every non-harness Buy exit and Hold tick (#2).
  - BotHarness before BedWars would make `rush` and `reset` error on a nil `_SetRushAfter`. That is Studio only, and the stated order avoids it.
  - The edit lists: my own replay of edits/*.json on orig/ gives new/ byte for byte, with each old_string unique at its turn, LF only and line 1 `--!strict`. orig/ equals the mirror (cmp) and Studio (hashes above).
  - BotHarness requiring Brains.BedWars makes no cycle, and it shares BotService's module copy in the game VM.
  - `rush` itself:
    - no match gives `matches` []; several give one row each; Closed matches are skipped, and Ended ones read nil roots safely;
    - `toSpawn` and `toPad` come from team.Data.Spawn and match.Data.Generators, with the same pad choice as homeGenerator; `iron` and `level` are attributes; `beds[].at` uses push's os.clock stamp (BotHarness:132), the same clock as StartedAt;
    - `holdSeconds`, `phase` and `stopped` are the brain's own state by necessity. The client watcher is the independent check: Block_Changed carries the actor's Character (AudioEvents.luau:112-117), and bot characters carry IsBot (Bot.luau:111).
    - TrainingProbe Run "Fire" and "Leave" exist (TrainingProbe.luau:2382-2390).
  - Map proof, recomputed from source rather than a require:
    - Grid.Center = cell*3 + 1.5, and ArenaOrigin (0,100,1500) gives origin cell (0,33,500).
    - Modes.BedWars.Build (155-179) puts Red's spawn at (1.5, 104.6, 1411.5) and its iron top at (1.5, 102, 1396.5): 15.00 flat. Gold is at 16.16, bedA at 9.00 and the kiosk at 12.37, equal to calc/map-distances.txt.
    - Arena slots differ only in X (ArenaSpacing 900), so every slot and team is the same.
    - The spawn cell cannot be broken: map blocks store Placed = (o.Placed == true) = false (VoxelService.luau:223); CanBreak returns record.Placed (Modes/BedWars.luau:277-286), and handleBreak refuses `== false` (VoxelService.luau:499-501). No explosive or other break path exists.
    - CanPlace refuses local y 1-2 over every SpawnCell (256-266).
- Harness and checks: I agree that no expectation changes.
  - C07-C15, C19, C126, C127, C129 and ArenaHarness t124 run on harness matches, where RushAfter is 0.
  - C128 reads launch facts and closes at age about 0.
  - C125 on the queue path judges dressing only; its overlap query includes just the player's own character (GearHarness:1278-1290), so a bot beside the respawn cannot fail it, and the hold keeps its bed up longer.
  - C16 and TrainingProbe use Duels; C17 is pure.
  - C18 counts every "[Bots]" line, so it also guards #2.
  - Only BotHarness joins a queued Bed Wars, through C128 (BotHarness:2126).
- Conventions:
  - `--!strict` is line 1 of all three files.
  - task.* only; no new wait/spawn/delay.
  - No literal tunable outside a named constant: the rows, LEVEL_ATTRIBUTE, B, and HOLD_REACH after #1.
  - Vendored StyLua 2.5.2 `--check` is clean, and Selene 0.29.0 gives 0/0/0 on all three new files; my planted control was flagged.
- Not confirmed (static read; needs the play session after apply):
  - the (a)-(c) timings;
  - pass rule B;
  - the respawn beside a holding teammate (case (e));
  - the walk home past the bed (PathTo and the C129 unstick);
  - Script Analysis (strict) on the three applied scripts.

WAITING ON AIDEN:
- None. The change is Aiden's decision of 2026-11-14 and rides his normal publish; no gate is new.

FIX ORDER: #1, #2 and #3 together in one regenerated new/BedWars.luau (#3's text names HOLD_REACH and the C18 line), then edits/BedWars.json (one whole-Source edit) and summary.json, with the replay, StyLua, Selene and the scratch mirror-gate preview. Then #4 in the report and plan/chunks.md. Then a FOCUSED re-review of the brain diff and the plan. Config.json and BotHarness.json do not change. The apply order stays Config, then BedWars, then BotHarness, each with its read-back.

VERDICT: NEEDS FIXES
