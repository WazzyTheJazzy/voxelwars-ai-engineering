=== SCRIPTER REPORT ===
Cycle: VoxelWars, live gameplay tuning (BOT-RUSH-PACE), between Release 2 slices
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-botrush-prep.md
Architecture: inline (the Game Master's spec for BOT-RUSH-PACE; its decisions on issue #1, Option B, and on issue #3, intended; and the review reports/v1/luau-reviewer-botrush-prep.md, NEEDS FIXES #1-#4); game architecture T-Interactive/games/voxelwars/architecture*.md
Mode: B targeted fixes (revision 3 of an offline prepare: the reviewer's #1-#4; nothing applied)
Task: Prepare Aiden's "Soften the start". Queued Bed Wars bots hold at home 60 s (120 s with a new player) before they bridge, waiting within two blocks of their team spawn, off the spawn point and the iron pad. Harness timing is unchanged, there is a Studio-only override, and a one-session play-test plan.

## In short

- **Nothing was applied.** Studio was read-only this run, in six execute_luau chunks:
  - three hash checks, the last at 2026-11-15T01:00:50Z, all unchanged;
  - two map-layout computations;
  - the revision-3 reach proof.
- No multi_edit, no Source write, no play session. src-mirror and every other repo file are untouched; this report is the only repo write.
- **Revision 3 takes the reviewer's replacement code as written:**
  - **#1 MEDIUM:** `HOLD_REACH = 2 * B` is a named constant, and `hold()` passes it. A holding bot now stops 3.2-6 studs off the spawn point: clear of a teammate who respawns or idles there, and at least **9.00 studs** from any pad on the real map.
  - **#2 LOW:** a load-time `RUSH_ROWS_PRESENT` guard. If the brain ever lands before its Config rows, no match holds (today's timing) and one `[Bots]` warning appears at boot, which C18 fails on. Before, every queued bot stalled.
  - **#3 LOW:** the corrected header paragraph. When the last new player leaves, the hold drops from 120 to 60 s; a veteran leaving changes nothing.
  - **#4 LOW:** plan thresholds `toSpawn <= 6` and `toPad >= 9`; a new case (e), a respawn beside a holding teammate; and L0 noted at setup, with a level forced only for the case the native level does not give.
- **Only BedWars changed in this revision.** `edits/Config.json` and `edits/BotHarness.json` are byte-identical to revision 2 (sha1 checked), and the apply order is unchanged: Config, then BedWars, then BotHarness.
- **The rule, as before:**
  - every place where Buy used to enter Bridge now goes to Hold while the match is younger than its hold;
  - Hold defends and waits within HOLD_REACH of the team spawn;
  - it bridges when the hold ends;
  - harness matches get 0 (today's timing) and no check's expectation changes.
- **Gate preview:** mirror-gate on a scratch copy with the 3 files swapped in passes, totals clean.
  - A planted control in the swapped brain was flagged (L2 at BedWars.luau:371, and F1).
  - StyLua 2.5.2 and Selene 0.29.0 are clean on all 3.
  - The new brain has the same size as the reviewer's candidate (12206 bytes).
- **Live-affecting on the next publish** (Aiden's decision): queued Bed Wars matches change. Brain and Config are live code; BotHarness is Studio-only (Main requires it only under `Config.IsStudio`).

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/botrush/`
- `new/BedWars.luau` (revision 3), `new/Config.luau`, `new/BotHarness.luau` (revision 2, unchanged): the full new Sources.
- `orig/` (same three names): the starting Sources, unchanged, equal to src-mirror and to Studio.
- `edits/`, the multi_edit lists, each with `target` and `datamodel_type`:
  - `BedWars.json`: 1 whole-Source edit, regenerated;
  - `Config.json`: 1 edit;
  - `BotHarness.json`: 5 edits;
  - `summary.json`: bytes, djb2 and lines before and after, regenerated.
- `calc/`:
  - `make_edits.cjs` builds the lists from git-diff hunks, growing each hunk's context until its old_string is unique at its turn;
  - `replay.py` is the independent replay;
  - `*.hunks.json` are the surgical forms, kept for review;
  - `*.diff`;
  - `map-distances.txt` holds the real-map spawn and pad positions, with the revision-3 reach rows;
  - `rev2-unchanged.sha1` proves Config.json and BotHarness.json did not change;
  - `studio-all-start.txt` and `compare-studio.cjs` hold the 146-script start proof;
  - `selene-ctl/` holds the planted Selene control.
- `gate/gate-preview-new.json`, `gate/gate-preview-base.json` and `gate/gate-preview-ctl.txt`: Foreman reports from the scratch copies, and the planted-control run.
- `plan/client-watch.luau` and `plan/chunks.md` (updated): the play-test chunks.

**Starting point proved.** One read-only execute_luau computed bytes and djb2 (h=5381; h=(h*33+byte) % 2^32) for every Script, LocalScript and ModuleScript in Studio.
- 146 of 146 equal `.mirror-manifest.json` (mirrored 2026-11-14T21:36:38Z; mirror last committed at 899650b6, HEAD 9245cfa3 changed no script), with 0 differences.
- Every mirror file on disk also equals its manifest entry.
- At 01:00:50Z these were re-hashed, unchanged, with 146 scripts: the three targets, Modes.BedWars (17596 bytes, djb2 862764380), Grid (1193, 1724232410) and CharacterService (7595, 2962341448).

| Script | bytes | djb2 |
|---|---|---|
| Shared.Config | 79694 | 3336447993 |
| Bots.Brains.BedWars | 7260 | 3769280151 |
| VoxelTest.BotHarness | 96049 | 77876618 |
| Bots.BotNav (read, unchanged) | 14666 | 2205971747 |
| Bots.Bot (read, unchanged) | 3686 | 2916948947 |
| Bots.Brains.Common (read, unchanged) | 6281 | 410149201 |
| Server.Participant (read, unchanged) | 7502 | 1542899355 |
| Services.BotService (read, unchanged) | 17946 | 3422324835 |
| Services.MatchService (read, unchanged) | 30187 | 2943401180 |
| Services.StatsService (read, unchanged) | 40407 | 1721791440 |
| VoxelTest.GearHarness (read, unchanged) | 51802 | 784779635 |
| Controllers.TrainingProbe (read, unchanged) | 93630 | 2282731930 |

**Each edit list was checked offline** (`calc/replay.py`, a different code path from the builder):
- `edits/*.json` and `calc/*.hunks.json` are each applied in order to `orig/`, with every old_string occurring exactly once at its turn;
- each result equals `new/` byte for byte;
- line 1 is `--!strict`, the files are LF only (no CR), and each ends `return <Module>`.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared, NOT applied; line counts in the manifest's convention)
- ReplicatedStorage.Shared.Config (ModuleScript, 2471 -> 2485 lines; 79694 -> 80217 bytes; djb2 3336447993 -> 2457352561) — the one-line `Bots.BedWars` row becomes a multi-line table; the four existing keys and values are unchanged, and three new rows follow under a BOT-RUSH-PACE comment [surgical, 1 edit; unchanged since revision 2]
  - The only reader of the new rows is Brains.BedWars. Config is not frozen, and nothing iterates `Bots.BedWars`; BotHarness C10 reads only `WoolEntryId`.
- ServerScriptService.Server.Bots.Brains.BedWars (ModuleScript, 262 -> 372 lines; 7260 -> 12206 bytes; djb2 3769280151 -> 1662790330) — the Hold phase within HOLD_REACH of the team spawn, RushAfter with its rows guard, walkHome and the Studio override [rewrite: one whole-Source edit]
  - The change is 10 hunks with 110 new lines and a new phase, so the house rule makes it a rewrite.
  - `edits/BedWars.json` is one edit whose old_string is the whole original Source. It lands only while Studio still equals orig/, so a drifted Source fails the edit instead of being overwritten.
- ServerStorage.VoxelTest.BotHarness (ModuleScript, Studio only, 3026 -> 3140 lines; 96049 -> 100166 bytes; djb2 77876618 -> 1085897060) — the `rush` command with its `homeReadings` helper, its require, its header lines, and the override cleared in `reset` [surgical, 5 edits; unchanged since revision 2]
  - The 100 KB Source is too big for one transport, so a whole-Source write is not possible here. The OUTFITGAP precedent applies, and the replay proves the list.

### The rule (new BedWars lines 2-28 header, 53-70 constants and guard, 123-161 RushAfter, holding and leaveHome, 163-182 walkHome, 226-241 hold, 363-369 _SetRushAfter)

```lua
local HOLD_REACH = 2 * B
...
local RUSH_ROWS_PRESENT = typeof(TUNING.RushAfterSeconds) == "number"
	and typeof(TUNING.NewPlayerMaxLevel) == "number"
	and typeof(TUNING.NewPlayerRushAfterSeconds) == "number"
if not RUSH_ROWS_PRESENT then
	warn("[Bots] Config.Bots.BedWars lacks the BOT-RUSH-PACE rows: Bed Wars bots do not hold")
end
...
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
		local state = match.PlayerStates[p]
		if Participant.IsPlayer(p) and state and state.InMatch then
			local level = Participant.GetAttribute(p, LEVEL_ATTRIBUTE) -- "AccountLevel"
			if typeof(level) ~= "number" or level <= TUNING.NewPlayerMaxLevel then
				return TUNING.NewPlayerRushAfterSeconds
			end
		end
	end
	return TUNING.RushAfterSeconds
end

local function holding(match: any): boolean
	local startedAt = match.StartedAt
	return typeof(startedAt) == "number" and os.clock() - startedAt < BedWars.RushAfter(match)
end

local function leaveHome(brain: { [string]: any }, match: any)
	setPhase(brain, if holding(match) then "Hold" else "Bridge")
end

-- Collect's walk, unchanged but for its target and reach being parameters
local function walkHome(bot: Bot, pos: Vector3, reach: number) ... end
-- collect(): walkHome(bot, gen.Pos, GENERATOR_REACH)

local function hold(bot: Bot, match: any, team: any)
	if not holding(match) then
		bot.Brain.CollectByPath = nil
		setPhase(bot.Brain, "Bridge")
		return
	end
	walkHome(bot, team.Data.Spawn.Position, HOLD_REACH)
end
```

- **Where the hold sits.** buy()'s three Bridge entries (wool at WoolTarget, no kiosk, a failed purchase with wool > 0) call `leaveHome`. Nothing else enters Bridge before the hold ends:
  - Raid's `"done" -> Bridge` is reachable only through Bridge, so only after the hold. It is untouched, keeping rule 6.
  - Bridge's `noblocks -> Collect` is untouched.
- **Hold's behaviour.**
  - The defend check in `Tick` covers Collect, Buy and Hold. DefendRadius is 15, and from within 6 studs of the spawn it still covers the bed at 9.
  - Otherwise the bot walks home and stands within HOLD_REACH of its team spawn.
  - It enters Bridge on the first tick after the hold ends, clearing the walk's path flag first, so a later Collect starts with MoveTo as today.
- **The walk is reused, not copied.** Collect's walk became `walkHome(bot, pos, reach)`. Its lines are moved with `gen.Pos` and `GENERATOR_REACH` turned into the parameters `pos` and `reach`, and Collect passes exactly those, so Collect makes the same calls in the same order (C129 drives it). The walk:
  - uses MoveTo until it is within `reach`;
  - switches to the PathTo fallback after `Brain.Stuck` (MoveTimeoutSeconds);
  - then calls `BotNav.Stop`, which is idempotent (`Stopped`), so a standing bot never calls MoveTo or unstick and never jumps or sidesteps in place.
- **Hold's reach is HOLD_REACH = 2 * B (6 studs; the reviewer's #1).**
  - A bot walks at most WalkSpeed 14 x TickInterval 0.2 = 2.8 studs between brain ticks, and Humanoid:MoveTo carries it nearly to its target. So with reach B (revision 2) it would have stopped 0.2-3 studs out, on the spawn point CharacterService.Spawn pivots every respawn onto. Characters collide (no CollisionGroup).
  - With two blocks it stops on the first tick within 6 studs, which is 3.2-6 studs off the point. That keeps it clear of a teammate who respawns or idles there, of the second bot of its team, and of a ring of player blocks next to the spawn.
  - It is still **at least 9.00 studs from any pad** (pickup radius 4.50), inside the island (radius 6.4 cells) and short of the bed (9.00).
  - HOLD_REACH is a named constant in the same form as GENERATOR_REACH. There is no new Config row and no magic number.
- **The walk home passes the bed.** From the Buy spot (about 3 studs from the pad) toward the spawn, the line crosses the team's bed (spawn + 3 cells), and the bot stops on reaching 6 studs from the spawn. That is the case the PathTo fallback and C129's displacement unstick exist for.
- **Fail soft.**
  - A missing or non-number AccountLevel counts as new, so the hold is 120 s.
  - A missing `StartedAt` (it is typed `number` and always set at Playing, MatchService.luau:779) means no hold.
  - Missing Config rows mean no hold, plus one boot-time `[Bots]` warning (the reviewer's #2).
  - Nothing raises an error.
- **Decision time.**
  - `holding` is evaluated at every Buy exit and on every Hold tick.
  - Only real players still in the match (`state.InMatch`, the same reading `endIfNoRealPlayers` uses) count.
  - In live play RushAfter can only fall. `match.Players` is fixed at Start, and `InMatch` only goes false. When the last new player leaves, the hold drops from 120 s to 60 s, and a match already older than that bridges at its next decision. A veteran leaving changes nothing (the Game Master's #3, now stated correctly in the header).
- **Respawns:** `Bot.LoadCharacter` resets `Brain = {}`, so the bot starts at Collect, as today. Its Buy exit holds while the match is younger than its hold.
- **Studio override:** `_SetRushAfter(seconds?)` follows ArenaDecor's `_Set*` and `BotService.SetHubBotsOverride` pattern:
  - it begins `assert(Config.IsStudio, "BedWars._SetRushAfter runs in Studio only")`;
  - `seconds >= 0` or nil (nil restores the rows);
  - it affects every non-harness match on this server and never a harness one.
- **Cost:** one loop over at most 8 participants (Bed Wars MaxPlayers) per Buy exit and per Hold tick (5 Hz), plus one load-time row check. There is no yield, no new connection and no per-player state.

### The hold spot on the real Bed Wars map (read-only proof)

From `Modes.BedWars.Build` (Modes/BedWars.luau, 862764380, equal to the mirror):
- `c = d * IslandDistance`;
- `Spawn = StandOn(c)`, the centre cell of the island;
- the iron pad on the top of `c + 5d`;
- the gold pad on `iron + 2·perp`;
- the bed at `c + 3d` (and `+ perp`);
- the kiosk at `c - 4·perp + d`.

Two read-only execute_luau chunks evaluated these with the live Config and Grid modules for arena slot 0 (`calc/map-distances.txt`). Distances are flat (X/Z), as `tickGenerators` measures them; arena slots differ only in X.

| Team | Spawn (world) | Iron pad (world) | Spawn to iron | Spawn to gold | Spawn to bed | Spawn to kiosk | Least distance from a bot within 6 studs (HOLD_REACH) of the spawn to any pad |
|---|---|---|---|---|---|---|---|
| Red | (1.5, 104.6, 1411.5) | (1.5, 102.0, 1396.5) | 15.00 | 16.16 | 9.00 | 12.37 | 9.00 |
| Blue | (1.5, 104.6, 1591.5) | (1.5, 102.0, 1606.5) | 15.00 | 16.16 | 9.00 | 12.37 | 9.00 |
| Green | (91.5, 104.6, 1501.5) | (106.5, 102.0, 1501.5) | 15.00 | 16.16 | 9.00 | 12.37 | 9.00 |
| Yellow | (-88.5, 104.6, 1501.5) | (-103.5, 102.0, 1501.5) | 15.00 | 16.16 | 9.00 | 12.37 | 9.00 |

- **Pickup radius:** `GeneratorPickupRadius` is 4.50 (height 7). The hold spot clears it by 4.50 studs at the worst point of its reach.
- **Other pads:** diamond pads are at least 65.9 studs from any spawn and emerald pads 84 studs.
- **A solo queue** (4 seats, TeamSize 2) uses Red and Blue.
- **The spawn is always standable:**
  - its cell is island Grass, and `CanBreak` refuses any non-bed block that was not placed by a player (VoxelService handleBreak refuses `Placed == false`);
  - `CanPlace` refuses local cells y 1 and 2 above every SpawnCell, which are BotNav's two clear cells.
  - No "nearest standable cell" fallback is needed.

### BotHarness `rush` (Studio only; unchanged since revision 2)

- `H("rush", { seconds = n })` sets the override (finite, n >= 0); `{ reset = true }` clears it; `{}` only reads. `reset` also clears it.
- It returns `{ ok, override, matches = [ ... ] }`, one row per open Bed Wars match:
  - `id`, `source`, `state`, `age` (s since StartedAt), `holdSeconds` (from `BedWars.RushAfter`);
  - `players = [{ name, team, level, inMatch, iron, toSpawn, toPad, pad }]`;
  - `bots = [{ name, display, team, alive, phase, stopped, command, places, iron, toSpawn, toPad }]`;
  - `beds = [{ team, breaker, at }]`.
- `homeReadings` computes `toSpawn` and `toPad` from `team.Data.Spawn` and `match.Data.Generators`, not through the brain.

REMOTES:
- None (no remote, handler or fire added or changed; BotHarness's `rush` is a handler on the existing Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall, not a remote)

INTERFACE CONTRACT:
- Attributes:
  - AccountLevel (number): set by StatsService.setAttributes; read by Brains.BedWars.RushAfter and BotHarness `rush`.
  - Iron (number): set by Modes.BedWars tickGenerators and ShopService; read by BotHarness `rush`.
  - Nothing new is written.
- Config keys: Config.Bots.BedWars.RushAfterSeconds = 60; Config.Bots.BedWars.NewPlayerMaxLevel = 2; Config.Bots.BedWars.NewPlayerRushAfterSeconds = 120. Hold's reach is the brain constant HOLD_REACH = 2 * Config.BLOCK (6), and its spot the existing `team.Data.Spawn`.
- Brain phase: Brain.Phase gains "Hold". The only reader outside the brain is the harness (t129 `row.phase`, `rush`). The AnimationPlayer "Hold" layer is unrelated.
- Log line: if the rows are missing, the brain warns once at load: `[Bots] Config.Bots.BedWars lacks the BOT-RUSH-PACE rows: Bed Wars bots do not hold`. C18 counts it.
- Authority: all server. Match age is measured on the server clock (os.clock vs match.StartedAt), and the level comes from a server-set attribute. No client input is involved.
- Studio only: `BedWars._SetRushAfter(seconds: number?)` and `HarnessCall:Invoke("rush", {...})`.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved-data change; the schema-guard preview shows version 3, hash ac396a5502ad4479, equal to the baseline)

FIXES APPLIED: (prepared, not applied; the reviewer's numbering)
- #1 [MEDIUM] new/BedWars.luau — `HOLD_REACH = 2 * B` (line 56, under its 3-line comment) and `walkHome(bot, team.Data.Spawn.Position, HOLD_REACH)` in hold() (lines 226-241), with the reviewer's comment block — VERIFIED: the replay of edits/BedWars.json gives new/ byte for byte, and `grep` shows `walkHome(bot, team.Data.Spawn.Position, B)` absent, HOLD_REACH defined at line 56 and passed at line 240 (and named in the header and in hold's comment). calc/map-distances.txt has the 6-stud rows: 9.00 from any pad on all four islands.
- #2 [LOW] new/BedWars.luau — the `RUSH_ROWS_PRESENT` guard (lines 63-70) with its one `[Bots]` warn, and `if not RUSH_ROWS_PRESENT then return 0 end` in RushAfter after the override, with the reviewer's comment — VERIFIED: the replay; StyLua and Selene clean; the guard is the reviewer's text as written.
- #3 [LOW] new/BedWars.luau header — the reviewer's paragraph as written (it names HOLD_REACH and the C18 line) — VERIFIED: the old sentence "the hold is NewPlayerRushAfterSeconds again" is absent, and "the hold drops to RushAfterSeconds" is present.
- #4 [LOW] this report and plan/chunks.md:
  - the thresholds `toSpawn <= 6` and `toPad >= 9`;
  - case (e);
  - L0 at setup, and a forced level only where L0 does not give the case.
  - VERIFIED: by reading both files.
- The rule itself (BOT-RUSH-PACE, revision 3) is not proved in play; that needs the play test below.

## Checks and harnesses that depend on when Bed Wars bots bridge or raid (rule 3)

A match started by BotHarness `start` has Source "harness" (BotHarness.luau:536 in the original), and every harness that starts Bed Wars goes through it (ArenaHarness `bot.start`, GearHarness `api.start`, MetaHarness through Extend). Only QueueService starts a "queue" match (QueueService.luau:137); Training uses "training" and never runs this brain.

| Check | Match it runs on | Does it read bridge or raid timing? | Expectation change |
|---|---|---|---|
| BotHarness C10 (at least 2 wool buys, 20 placements and a bed destroyed within 240 s; seeds 7 and 11) | harness | yes | none: RushAfter is 0, so Buy enters Bridge as today |
| BotHarness C07-C09, C11-C15, C19 (architecture-arenas.md's list) | harness | some read beds or places | none |
| C126 t126Kill { mode = "BedWars" }, C127 t127Owner BedWars | harness | no | none |
| C129 t129Stuck (the live brain's Collect walk; row.phase) | harness | Collect only | none: `walkHome(bot, gen.Pos, GENERATOR_REACH)` makes Collect's old calls in the same order; phase still reads Collect |
| **C128 t128Queue** (walkthrough 15b) | **queue** | no: it reads Source, BotCount and inMatch at MatchStarted, then closes the match at once (age about 0 s) | none |
| C16 | queue **Duels** | not Bed Wars | none |
| C17 fillPolicy | none (pure) | no | none |
| C18 ("[Bots]" log lines = 0) | any | through a brain error, or the guard's load-time warn if the rows were missing | none with the stated apply order; with the brain first it now fails on one boot line instead of a stall (#2) |
| **GearHarness C125 t125Match** (architecture-gear.md step 10) | **queue** when open with bots, else harness | indirectly: it kills the player once and expects a dressed respawn, which needs the bed alive | none; the hold keeps the bed up longer, and its overlap query includes only the player's own character |
| ArenaHarness t124* (C124, BedOut) | its own harness starts | the BreakBed command, not the brain | none |
| MetaHarness, KitHarness, KitArtHarness, TrainingHarness, World, Wardrobe and Wear harnesses, client probes | harness starts, Training, statue presses that never reach a match (C120), or queue Duels (TrainingProbe) | no | none |
| computer-player screen runs and the R1-20 repro | queue | yes | an idle lone player now loses the bed later (estimate: about 95 s at level 3 or more, about 155 s at level 2 or less); the buglist R1-20 note already sends long runs to BotHarness start |

## Play-test plan (one session, through the real queue; only after review and apply)

The chunks are in `plan/chunks.md`. `H` means `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke` (Server datamodel). Ages are match ages from Playing: the server's `rush.age`, and on the client `GetServerTimeNow() - MatchStartedAt`.

**Thresholds (HOLD_REACH 6):** a holding bot reads `toSpawn` <= 6 (usually 3.2-6) and `toPad` >= 9.

**What to read:**
- **Enemy bridging:** Block_Changed "Place" by a bot (client watcher: `FirstBotPlaceAt`, `FirstBotPlaceBy`, `BotPlaces`) and `rush` `bots[].places`. All bots hold alike, so "no bot Place" is the strict reading.
- **Brain.Phase and where a bot holds:** `rush` `bots[].phase`, `stopped`, `toSpawn` and `toPad`.
- **Iron:** `rush` `players[].iron` and `bots[].iron`.
- **The hold the brain uses:** `rush` `holdSeconds`, `players[].level` and `override`.
- **Bed-break time:** `rush` `beds[].at`, and the client's `BedDestroyedAt` (the player's own "BED DESTROYED!" title).
- **The console:** no `[Bots]` line at all; C18's reading covers the guard's warning and brain errors.

**0. Setup.**
- Claim the DevPlayLock as usual, `start_stop_play` true, wait for `[VoxelWars] Server ready` and `ProfileLoaded` true.
- `H("reset", {})`, then `H("rush", {})`: `override` nil, no matches.
- **Note L0**, the player's native `AccountLevel`. A forced value is rewritten by any profile change (StatsService.changed calls setAttributes, which writes AccountLevel from Xp: a kill, a death or a reward). So force a level only for the case L0 does not give, and set it in the hub after the previous match's reward:
  - L0 >= 3 gives (b) natively;
  - L0 <= 2, or no attribute, gives (c) natively.
- Client: run `plan/client-watch.luau`, which returns "watching".

**(a) Control, hold 0 (today's behaviour).**
- `H("rush", { seconds = 0 })`, client-clear, then client-join (TrainingProbe `Fire` Queue_Request {"Join","BedWars"}). The match launches about 10 s later with 3 bots.
- Leave the player idle at spawn.
- Poll `rush` at age about 5 s: `source` "queue", `holdSeconds` 0.
- Then at about 25 s:
  - at least one bot is in Bridge or Raid with `places` > 0;
  - client-read gives `FirstBotPlaceAt` **about 17 s** (accept 12-25), as in the R1-20 repro;
  - optionally wait for `BedDestroyedAt` about 52 s.
- client-leave.

**(d) Optional, the override never reaches a harness match.**
- `H("rush", { seconds = 120 })`, then `H("start", { mode = "BedWars", bots = 1, seed = 7 })`.
- `rush` shows that match with `source` "harness" and `holdSeconds` 0, and by age about 25 s its bot is in Bridge with `places` > 0.
- `H("stop", {})`.

**(e) The respawn beside a holding teammate (the proof of the reviewer's #1).**
- `H("rush", { seconds = 120 })`. The override does not read AccountLevel, so the death's profile change cannot void this case.
- client-clear, client-join, and leave the player idle at its spawn.
- At about age 30, once the teammate bot (the bot with `team == players[1].team`) reads Hold, `stopped` true and `toSpawn` in (2, 6]:
  - note its `iron`;
  - set the player's Humanoid.Health = 0 on the server (the `kill` chunk). Report it as the transport.
- After RespawnTime (5 s), and 1 s after the new character appears:
  - `players[1].toSpawn` <= 1.5: it stayed where CharacterService.Spawn put it, with no shove;
  - the teammate bot is still Hold with `toSpawn` > 2 and its `iron` unchanged.
- Then `H("rush", { reset = true })` and client-leave.

**(b) Hold 60, with pass rule B.**
- `H("rush", { reset = true })` (`override` nil).
- If L0 >= 3, run without touching the attribute. Otherwise, in the hub at least 3 s after the last match's reward, set `AccountLevel` 5 and read it back.
- client-clear, then client-join. Leave the player idle at its spawn: `players[1].toPad` about 15, off the pad.
- Poll `rush` at ages about 5, 20, 30, 40, 55 and 58:
  - `holdSeconds` 60, and `players[1].level` is the value the case uses;
  - every bot's phase in {Collect, Buy, Hold}, `places` 0;
  - once a bot reads Hold it has `toSpawn` <= 6, `toPad` >= 9 and `stopped` true, unless it is fighting.
- **Pass rule B (the hold never takes the player's iron).** The teammate bot is the bot with `team == players[1].team`.
  1. From the first poll where it reads Hold with `toSpawn` <= 6 until the hold ends: at every poll its `toPad` is >= 9 (the pickup radius is 4.5), and its `iron` stays at the same value.
  2. At about age 45, with the bot holding for at least 15 s, read `players[1].iron` (I1).
     - Move the player onto its pad with character_navigation to `players[1].pad`.
     - Within 2 s of `toPad` < 4.5, read `players[1].iron` again (I2).
     - **15 <= I2 - I1 <= 48**: the stack built up at 1 per second while the player stood off the pad and the bot held, up to the pad's Cap of 48.
  3. Two more reads 3 s apart while the player stays on the pad: `iron` rises by about 3 each time, while the teammate bot's `iron` stays flat.
- At about 68 s: at least one bot is in Bridge or Raid with `places` > 0.
- client-read: `FirstBotPlaceAt` **>= 60**, expected 61-68. If waited, the bed falls at about 95 s (an estimate).
- client-leave.

**(c) Hold 120.**
- If L0 <= 2 or has no attribute, run without touching it. Otherwise, in the hub after the reward, set `AccountLevel` 1 and read it back.
- client-clear, then client-join.
- Poll `rush` at about 5, 60, 115 and 118:
  - `holdSeconds` 120;
  - phases at home, `places` 0;
  - every holding bot has `toSpawn` <= 6 and `toPad` >= 9, and the teammate bot's `iron` is flat.
- At about 128 s: Bridge, with `places` > 0.
- `FirstBotPlaceAt` **>= 120**, expected 121-128.
- client-leave.

**Close.**
- `H("rush", { reset = true })`.
- get_console_output: 0 `[Bots]` lines (C18's reading).
- `start_stop_play` false, and `get_studio_state` shows Edit.
- Any forced AccountLevel was session-only, and no profile was written for it.

**A run is void if:**
- in (b) or (c), `rush` shows a level other than the one the case uses;
- `source` is not "queue" in (a), (b), (c) or (e);
- the player is not on a bot's team in (b) or (e) (the solo queue always pairs them: TeamSize 2, 4 seats).

## How to apply (after review; Aiden publishes on sight)

**Order: Config (`edits/Config.json`), then BedWars (`edits/BedWars.json`), then BotHarness (`edits/BotHarness.json`).** One `multi_edit` per script, `datamodel_type` "Edit", with the edits in the order given.
- Every intermediate state is publish-safe:
  - Config alone adds rows nothing reads;
  - Config plus the brain is the intended live change;
  - BotHarness is Studio-only.
- Brain before Config is now fail-soft, with today's timing and one `[Bots]` line, but it is still wrong; see issue #2.

**Read-back after each write:** bytes and djb2 must equal the "after" values above, line 1 must be `--!strict`, and the last 10 lines must end `return Config`, `return BedWars` or `return BotHarness`.

**Then:**
- Re-mirror and run mirror-gate.
- Read Script Analysis on the three scripts (strict types were not checkable offline).
- Run the play test above.

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - the edit lists replay to `new/` byte for byte (`calc/replay.py`; both the applied lists and the hunk lists);
  - line counts were computed (372, 2485 and 3140);
  - line 1 is `--!strict` in all three new Sources, with LF only;
  - Config.json and BotHarness.json are byte-identical to revision 2 (`calc/rev2-unchanged.sha1`).
- [x] Remote cross-reference: no remote touched (R1 n/a); remote-audit in the preview: 0 findings, handlers 28, callers 53, the same as the base
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (unchanged; not touched)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged in the schema-guard preview
- [x] No magic numbers outside Config: 60, 2 and 120 are Config rows; HOLD_REACH (2 * B) and LEVEL_ATTRIBUTE are named constants; the spot is `team.Data.Spawn`. No loadstring (E3), no permission flag (E2)
- [x] Instances proved: none created. Studio state proved read-only:
  - all 146 Sources equal the manifest at the start;
  - re-hashes at 00:22Z, 00:33:56Z and 01:00:50Z are unchanged;
  - the map computations built nothing.
- [ ] get_console_output: not run (nothing was written to Studio).
  - StyLua 2.5.2 `--check` is clean on all three new files with the game's stylua.toml.
  - Selene 0.29.0 (roblox std) gives 0 findings, and a planted control was flagged.
  - mirror-gate on a scratch copy: PASS, totals clean, the same as the base copy; a planted control in the swapped brain gave L2 at BedWars.luau:371 and F1.
  - No added line exceeds 100 columns.
- [ ] Strict type check: not run (no luau-analyze on this machine). Every new expression's type was read by hand:
  - `RUSH_ROWS_PRESENT` is a boolean from three `typeof` tests;
  - `HOLD_REACH` is a number;
  - `walkHome` is typed `(Bot, Vector3, number)`;
  - `rushOverride: number?` is refined before it is returned;
  - the harness types are unchanged since revision 2.
  - Script Analysis must be read after apply.

ISSUES:

#2 [LOW]: Apply order still matters: Config before BedWars
Location: edits/Config.json, edits/BedWars.json
Expected: the brain reads its three new rows.   Actual: with revision 3's guard, a brain applied first runs today's timing (RushAfter returns 0) and warns once at load: `[Bots] Config.Bots.BedWars lacks the BOT-RUSH-PACE rows: Bed Wars bots do not hold`. Before the guard, every queued bot stalled.
Impact: no stall and no error loop. The hold simply would not happen until Config lands, and C18 fails on the boot line in every Studio session, so the miss is visible.
Fix: Game Master. Apply Config, then BedWars, then BotHarness, each with its read-back (How to apply).

Resolved:
- **Revision 2:**
  - #1 (MEDIUM, a holding teammate took the team's iron) is resolved by the Game Master's Option B.
  - #3 (the hold re-lengthening): the Game Master confirmed the behaviour as intended. Revision 3 corrects the header's example; the hold only falls.
- **Revision 3 (the reviewer's #1-#4):**
  - my former #4 (a holding teammate on the respawn point) is the reviewer's #1, fixed by HOLD_REACH and proved by case (e) in play;
  - the reviewer's #2, #3 and #4 are applied as written.

**Not confirmed** (it needs Studio play after apply):
- the timings in (a), (b) and (c);
- pass rule B (the player's iron jump, and the bot's iron staying flat);
- case (e) (the respawn beside a holding teammate);
- the walk home past the bed (PathTo and the C129 unstick);
- Script Analysis (strict) on the three applied scripts.

WAITING ON AIDEN:
- None. The rule is Aiden's decision of 2026-11-14 (state.json). The next live publish carries it, as he publishes on sight; that is his usual press, not a new gate.

TOTAL: 3 scripts prepared, 5997 lines after the change (372 + 2485 + 3140); none applied
READY FOR REVIEW
