# VoxelWars Release 4 Wave A, A4 "arena build and close budget": cross-file contract

Plan: `C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md`, "Wave A", A3 (spacing) and A4 (hot paths).
Wave A's contract is `ROOT\contract.md`; A2b's is `ROOT2\contract.md`. This file is the third, for one delta on top of
A2b.

- ROOT = `...\scratchpad\r4wa`, ROOT2 = `...\scratchpad\r4wa2` (A2b, reviewed), THIS = `...\scratchpad\r4wa4`.
- BASE = S6, what Studio holds now: 162 scripts, digest 162/79154748, sources `ROOT\apply\gate\S6\src-mirror`, which equal
  the repo mirror at HEAD 6e781c10 (= 8ee038c2 for every script; only the manifest's `at` differs). Live v787 = S0.
- `THIS\orig` holds the S6 bytes of all thirteen existing files touched (A2b's ten included). BuildBudget is new and has
  no orig. `THIS\new` holds the fourteen full Sources: A2b's ten from `ROOT2\new` (seven unchanged, three moved by A4:
  Config, QueueService, LoadHarness, plus MetaHarness's header), and A4's four (BuildBudget new; VoxelService,
  MatchService and ArenaDecor from S6).
- No Studio call was made. Nothing here has run in a play session.
- Review round 1 (A4's review r0: correctness #1, security #1, publish #1, the three MEDIUM issues) is folded into
  `THIS\new` and this text; section 14 lists what moved. Every digest below is the round-1 tree's.

Game Master's decisions (not reopened): spacing 1400 -> 1401; A4 is built for the build and close frames only; the
Lobby_Snapshot, FallService, MaxArenas/ServerPartBudget and memory items are deferrals (section 10); A2b ships in the
same publish as Wave A.

## 1. The switch and its predicate

| Row | Value | Read by |
|---|---|---|
| `Config.Scale.Enabled` | `false` (Wave A's master, unchanged, its line unique) | every predicate |
| `Config.Scale.Build.Enabled` | `true`, on its own unique line `Enabled = true, -- A4's own switch: ...` | `BuildBudget.On()` |
| `Config.Scale.Build.BudgetMs` | `4` | BuildBudget's dispatcher, read each frame |
| `Config.Scale.Build.CloseWaitSeconds` | `30` | MatchService's paced clear, read at each close |
| `Config.Scale.Arenas.Spacing` | `1400 -> 1401` (467 cells, on the 3-stud grid) | MatchService `arenaSpacing()` (Wave A, unchanged code) |

Type: `ScaleBuildRows = { Enabled: boolean, BudgetMs: number, CloseWaitSeconds: number }`, `ScaleRows.Build`.

Predicate: `BuildBudget.On() = Config.Scale.Enabled and Config.Scale.Build.Enabled`, read at each `MatchService.Start`
(the one decision point). A match keeps the pacing its Start read, for its build and for its close, as it keeps its
origin (Wave A's rule for spacing). This is "read at each use" for the one use that decides; everything else follows
the match (MatchService's `pacedMatches`) or the running thread (`BuildBudget.Paced()`: is this thread a job). So a
Studio harness write of the switch never mixes a paced build with an unpaced close or the reverse.

The A2b write guard (`ROOT2\contract.md` section 2: refuse unless Config holds Wave A's SCALE_OFF line exactly once)
heads every one of the fourteen writes. In `THIS\new` Config: SCALE_OFF 1, A4's Build line 1, A2b's
`TrainWhileQueued = true,` line 1, `Spacing = 1401,` 1, `Spacing = 1400` 0.

## 2. Off = S6, file by file

With `Config.Scale.Enabled` false (live), `BuildBudget.On()` is false, so MatchService never begins a job. Then
`BuildBudget.Step`, `Paced`, `Settle` and `Wait` find no job for the running thread and return at their first line,
the dispatcher never connects to Heartbeat, and `pacedMatches`, `buildJobs` and `clearing` stay empty. Every textual
difference on the off path:

- **Config**: a type, three rows and a comment; `Spacing` is read only with the master on.
- **BuildBudget** (new): required by VoxelService, MatchService, ArenaDecor and LoadHarness; at load it builds empty
  tables and reads nothing. Off, no job is ever begun.
- **VoxelService**: `SetBlock` gains `BuildBudget.Step()` before `return record` (no job: returns at once). `Fill`'s
  test is `count % FILL_YIELD_EVERY == 0 and not BuildBudget.Paced()`: `Paced()` is false, so it yields as S6 does.
  `ClearArena` gains `if BuildBudget.Paced() then clearPaced(...) return end` before S6's loop: false, so S6's loop
  runs. `clearPaced` (new local) is reached only on a job thread.
- **MatchService**:
  - `AddProp` and the end of `SpawnPlayer` gain `BuildBudget.Step()`: no-ops off a job.
  - `allocateSlot` tests `matches[slot] or clearing[slot]`: `clearing` is empty, so S6's test.
  - `Start`: `local job = if BuildBudget.On() and not BuildBudget.Paced() then Begin(...) else nil` is nil. Every new
    line sits under `if job`, `job and ...` or `not job or ...`:
    - the Phase calls are skipped;
    - the two cancelled checks are false;
    - the spawn chain is `if job then ... elseif mode.SpawnAll then (S6) else (S6) end`;
    - the stamp is `if not job or stillIn(...)`, so every participant is stamped, as S6 does;
    - the start loadout is `pcall(applyStartLoadout, match, job ~= nil)`: with `paced` false the local calls
      `LoadoutService.ApplyStart(match)` and returns, so it is S6's call inside the same pcall (review-security-r0 #1
      of A4). Only a paced match loops `LoadoutService.ApplyStartFor` over those still in it.
  - `Close` gains `if pacedMatches[match] then closePaced(match) return end`: nil, so S6's three lines run.
  - `PendingClears()` and `IsClearing()` are new reads (0 and false off).
- **ArenaDecor**: `local paced = BuildBudget.Paced()` is false, so no Settle; `live = if paced then liveParts else
  countParts(workspace)` is S6's fresh count; the `BuildBudget.Step()` before `return tier` is a no-op.
- **QueueService**: two comments only (review-security-r1 #1); no code moves.
- **LoadHarness**, **MetaHarness**: Studio only (ServerStorage.VoxelTest, required under `Config.IsStudio`); MetaHarness
  changes in its header comment only.
- **The seven A2b files A4 does not touch** (TrainingService, TrainingHarness, TrainingPanel, MetaUI, BotService,
  WorldProbe; MetaHarness apart from its header) are A2b's reviewed bytes. Their off path is `ROOT2\contract.md`
  section 1.

## 3. The budget (ServerScriptService.Server.Services.BuildBudget)

A **job** is one thread doing one arena's large instance work:
- `MatchService.Start`'s thread from Build to the spawns (kind "Start"), or
- a paced Close's clear thread (kind "Close").

`Begin(kind, tag)` registers the running thread; `Finish(job)` unregisters it. Its records (CPU and wall clock per
phase, units, slices, waits, longest run) go to a Studio-only observer (`_SetObserver`, which asserts Config.IsStudio).

**A unit** is the work between two `Step()` calls:

| Unit | Where the step is |
|---|---|
| a block | `VoxelService.SetBlock`: every Fill, Kit.Island, Kit.Cage, chest, tree, bed, Training row |
| a prop | `Match.AddProp`: a generator pad, a hologram, a whole kiosk rig (clone, look, stand, keeper props) |
| a body | the spawn loop's `task.spawn(mode.Respawn)` (a bot's body is made inside it at once), or `Match.SpawnPlayer` on the job's own thread (Training's SpawnAll spawns its dummies there) |
| the decor | ArenaDecor's clone and parenting, at most PartsPerArena (160) parts |
| a cleared block | the paced `VoxelService.ClearArena` |
| a cleared folder item | the paced clear: a prop, a rig, a hologram or a decor group, whole |

**Step()**: off a job thread it returns. On one it:
1. counts the unit;
2. raises `CANCELLED` if the job was cancelled;
3. returns while `os.clock() < deadline`;
4. else the job waits (`coroutine.yield`) for the dispatcher. The dispatcher is the only thing that resumes a waiting
   job, with `task.spawn(thread)`.

`Settle()` waits for the next frame, first in line. `Wait()` waits for the next frame, in turn.

**The dispatcher** is one Heartbeat connection, made when a job first waits and dropped when none waits. Each frame
it does this:

```
frameDeadline = now + BudgetMs/1000
order = Settle's jobs, then the rest, in waiting order
for i, job in order:
    if i > 1 and now >= frameDeadline:
        the rest go first in next frame's list, ahead of every job resumed now; stop
    deadline = now + (frameDeadline - now) / (jobs left this frame)    -- an equal share of what is left
    resume job (pcall(task.spawn, thread)); a job whose thread died without Finish is finalized
deadline = frameDeadline   -- code that runs later in this frame shares what is left; stale by the next frame
```

Invariants:
- **I1, one bounded frame.** In one frame every arena loading or closing together spends at most BudgetMs, plus one
  unit per job resumed (the unit that crosses its share), plus any unit that cannot be split (section 4). Today's first
  wave put 9 arenas' whole builds into one 935 ms frame.
- **I2, progress, with no livelock.**
  - A resumed job always does at least one unit before it can wait again: Step checks the clock only after a unit.
  - The first job of every frame runs even when the frame's budget is already gone (`i > 1`).
  - The deadline a resumed job sees is set by the dispatcher just before the resume, never a stamp from an earlier
    frame. So a builder that resumes "before the frame stamp" cannot exist.
  - A job resumed by the engine instead (one that yielded inside its work, such as a harness's wrapped Build with a
    `task.wait`) does at least one unit, then waits for the dispatcher if the frame's share is gone.
- **I3, fairness, with no starvation.**
  - Within a frame, each job gets an equal share of what is left.
  - Across frames, the jobs a frame could not reach go first in the next frame, ahead of every job it resumed, and the
    first job of a frame always runs. So a job waits at most as many frames as there are jobs ahead of it.
  - Builds and clears share one queue. A close never starves a build, and a build never starves a close.
  - Settle puts a job first only once per dress.
- **I4, a close while the match builds.**
  1. `Close` sets the state to Closed, runs Cleanup, and makes every participant leave. These are S6's lines.
  2. `closePaced` then cancels the Start job, takes the match out of `matches` (as S6's close does, so it is not
     listed), reserves the slot in `clearing`, and starts the clear on its own thread.
  3. The build raises `CANCELLED` at its next Step, or at its resume from the wait it is in. No unit follows the Close,
     because Close can only run while the build's thread is suspended.
  4. Build, Setup, Dress and the spawns run inside pcalls. Start sees `job.Cancelled`, finishes the job and returns
     nil, with no "failed to build" warning and no notice.
  5. The clear first waits (`Wait()`, each frame) until the build has stopped: `Stopped(job)` means Finish ran or the
     thread died. It gives up after `CloseWaitSeconds` (30) with one warning. Then it clears the blocks a block a step
     (`ClearArena` on a job thread), so blocks the build placed before it stopped go too. Then it clears the rest of
     the folder an item a step, then destroys the folder.
  6. Only then does it release the slot. Nothing is left: no part, no VoxelService record, no folder, and no error.
  7. A Close of a paced match after Playing takes the same path without the wait.
  8. A cancelled Start's thread never reaches Playing. Today's path does: it carries on over a Close and writes Playing
     over Closed. Then its CheckWin finds nobody left in it and ends it, and End queues a second Close
     EndScreenTime (6 s) away, which clears whatever holds the slot by then (C176's control closes it first, section 7).
- **I5, slot reuse.** `allocateSlot` skips `clearing`, so a new arena never builds into a slot that still holds old
  parts. A paced clear also skips any key that now holds another arena's block (`record.ArenaId ~= arenaId`). That can
  only happen with two spacings in one Studio session.
- **I6, Playing means Start is done** (the A2b hold relies on it). The Start job finishes before `State = "Playing"`,
  so nothing from Playing on waits on the budget. The transition (Mode.Start, the start loadout, the bot notices,
  MatchStarted, CheckWin, endIfNoRealPlayers) runs in one frame, as in S6.
- **I6a, Playing's grants reach only the match's own** (review-security-r0 #1 of A4). A paced load can take seconds,
  long enough for one who left it to be launched into his next match. So a paced match stamps MatchStartedAt and gives
  the start loadout (class StartItems, the Block Pouch blocks, the Iron Purse, the Apple Pouch's GoldenApple, through
  `LoadoutService.ApplyStartFor`) only to participants still in it (`stillIn`). InventoryService.Give has no match
  check, so without this the items would land in his next match's inventory. Unpaced, both are S6's lines.
- **I7, closes and builds overlap.** They are jobs in one queue. A close of match A never touches match B's slot. A
  close of A while A builds is I4.

Failure paths:
- A Build or Setup error that is not a cancel takes S6's path: warn, notice, then Close (paced), then finish the job.
- A SpawnAll error is re-raised after the job finishes, as S6's unprotected SpawnAll error leaves Start.
- A clear that errors finishes its job and takes the rest at once with S6's two lines.

## 4. What else ran over ~5 ms without yielding in a start (item 4), and where it went

I read every Modes/*.Build, Setup and SpawnAll, Kit, ShopService.CreateKiosk, BedWars.addGenerator, SkyWars.addChest
and ArenaDecor.Dress. The facts behind today's numbers:
- **VoxelService.Fill's counter restarts on every call, and almost no call reaches 400.**
  - Bed Wars' team island (radius 6, depth 4) is about 380 cells, each diamond isle about 80, and the centre about
    380. So Bed Wars never yields in Build: its whole ~2,400-block build plus 4 kiosks runs at once (startMs 122-170 ms
    in the first wave, single refill frames 83-119 ms).
  - Sky Wars' islands are about 80 cells each, so its whole build runs at once too (313-375 ms in the first wave).
  - TNT Run's 625-block layers yield once each.
  - Today the 400-block counter is the only yield, and it does not cover direct SetBlock calls at all.
- **Now every block is a step, wherever it is placed** (Fill, Kit.Island, Kit.Cage, chests, trees, beds). On a job
  thread Fill skips its counter (`not BuildBudget.Paced()`), so no paced build ever engine-yields mid-Fill.
- **Kiosks** (`ShopService.CreateKiosk`: rig clone, MakeStatic, ApplyLook, StandRig, AttachKeeperProps, tag, prompt)
  are one unit each, stepped by AddProp. They cannot be split without changing ShopService. My estimate is 1-3 ms each;
  `job.maxRunMs` and `pacedStarts.longestRun` measure it.
- **Generators and holograms**: one AddProp unit each, a few instances each.
- **Bodies.**
  - Today every respawn thread starts in the same frame, and a bot's body (template clone, dress, welds) is made
    inside its `task.spawn`.
  - Now the spawn loop steps after each one. Bodies spread over frames while the match is Spawning, and Playing comes
    after the last.
  - Training's SpawnAll spawns its dummies on Start's own thread, so `Match.SpawnPlayer`'s step paces them.
  - A respawn on its own thread (every spawn after Playing) is not a job and never waits.
- **ArenaDecor's fresh count** walked the whole Workspace (4-10 ms at a full server) on every dressed start. A paced
  start now reads the running counter (section 5).
- **The decor clone and its parenting**: at most PartsPerArena = 160 parts (ValidateSet refuses a larger set), so one
  unit, under ~5 ms by size.
- **Cannot be split:**
  - The Playing transition (I6): Mode.Start, the start loadout (paced: only those still in it, I6a), the notices,
    MatchStarted's listeners, CheckWin, endIfNoRealPlayers. Splitting it would let a reader see Playing with its start
    half done. The A2b hold, `TrainingService.ownMatch` and every Tick rely on that never happening.
  - Close's synchronous head: Mode.Cleanup and each participant's LeaveMatch, whose bot release destroys a body inside
    its own `task.spawn`. It must leave the match empty at once (S6's rule, which every harness reads).
  - The C174 close band measures both.
- **Small, left as they are**: MurderMystery.Setup (a shuffle over the players) and its FloorCells scan (about 841 x 2
  table reads); Kit.Ring; AssignTeams.

## 5. ArenaDecor: the running count (item 3)

A paced start is dressed on its job's thread. Dress first calls `Settle()`, so it resumes first in the next frame, then
admits against `liveParts`, the counter Init seeds and keeps with Workspace.DescendantAdded and DescendantRemoving.

S6's comment says why it counted afresh: signals are deferred in this place, so the counter had not yet seen the map
that Build had just made in the same resumption (measured: Bed Wars admitted at base0). With pacing the map was built
over earlier frames. Every DescendantAdded of a part made before the dispatcher's previous frame ended has run by the
next Heartbeat, and the settling job runs before any other job in that frame. The read is exact up to the parts that
non-job code made earlier in the same frame (a character spawn, a player's block): a few at most against
PartCeiling 5000.

The shed is unchanged: it was already driven by the counter. A paced dress's skip paths wait one frame (the Settle)
before they return. Report() costs exclude the Settle wait (`t0` is taken after it).

## 6. LoadHarness (item 5) and the folds (item 7)

`ServerStorage.VoxelTest.LoadHarness` is Studio only. Every new write is restored in tLoad's finally step.
- **Per-phase times.** The run wraps the mix's modes' Build, Setup, SpawnAll and Respawn (module fields, which Start
  calls through the mode table) and puts them back afterwards. Each arena row gets these, in wall-clock ms:

  | Phase | From | To |
  |---|---|---|
  | `head` | Start's call | Build |
  | `build` | Build's start | Build's end |
  | `setup` | Setup's start | Setup's end |
  | `dress` | the end of Build or Setup | the first spawn |
  | `spawn` | the first spawn | Start's return |

  - `job`: BuildBudget's record of its paced Start (CPU by phase, units, slices, waits, longest run).
  - `clear`: the record of its paced close (wall clock to the slot's release, CPU by Wait/Blocks/Folder, units, longest
    run).
  - Aggregates: `phases.<name>`, `pacedStarts`, `pacedClears`, `build.stats` (BuildBudget's counters over the run).
- **Close times.** `closeMs` stays the Close call, as before. A paced close continues until MatchService releases its
  slot: `IsClearing`, polled each frame.
- **Bands.**
  - Build frames: a frame counts while an arena of the run was starting (Loading, Spawning, or its Start not yet back)
    as the frame began. So the paced spawn phase and Playing's transition count too, where S6's harness counted Loading
    only.
  - Close frames: a frame counts when a close of the run was in progress at any time in it. The Close wrapper marks
    the frame it is called in.
  - Each band takes one frame more after its last start or close ends, since the dispatcher also runs on Heartbeat.
  - `heartbeat.closeFrames` and `closeWorstMs` are new. buildMs (Start to the first frame past Loading) keeps S6's
    meaning, so readings compare with the baseline.
- **The control.**
  - `tLoad { control = true }` writes `Config.Scale.Build.Enabled = false` for its run and is kept apart as
    `lastControl`.
  - `tLoad { read = true, control = true }` reads it.
  - `budgetMs` (0.5-50) writes `BudgetMs` for a run, so a session can try another budget without an Edit write.
  - `reading.build = { paced, control, budgetMs, enabled, stats }`.
- **The streaming row.** StreamingTargetRadius is never read from the game thread. StreamingEnabled is read in a
  pcall and kept only when it reads. The row's `note` says the run sheet reads both plugin-side.
- **closeRun.** `closedAll` also needs every paced clear done within StartWaitSeconds. `closeStandIns` waits for the
  clears (not judged), and the scale-changing writes of tLoad, queueRun and trainRun refuse while a slot still clears.
  An old spacing's arena may still stand while a new spacing's builds.
- **C175's `arenaGone`** waits up to TRAIN_CLOSE_WAIT for the folder to go, since a paced close destroys it a few
  frames after Close. It was read at once.
- **The new t176Mark and check C176** are in section 7.

Folds:

| Fix | File | What changed | Off |
|---|---|---|---|
| review-correctness-r0 #1 (ROOT2) | LoadHarness `trainRun` | every real player leaves every queue, then the open-match assert, before the control's `Scale.Enabled` write (the reviewer's block); plus A4's clears assert | Studio only |
| review-correctness-r0 #2 (ROOT2) | LoadHarness | `TRAIN_COUNTDOWN_END = QueueFullCountdown + 2 * QueueUpdateInterval`; `row.held` also needs `playingAt >= TRAIN_COUNTDOWN_END` (the reviewer's blocks) | Studio only |
| review-correctness-r0 #3 (ROOT2) | MatchService `Start` | MatchStartedAt is stamped only on participants still in the match, only for a paced match (`not job or stillIn(...)`), since S6's off path must not change; a paced load is what makes a leave during loading common | off: S6 stamps all |
| review-security-r1 #1 (ROOT2) | QueueService | the reviewer's two comment replacements at :156-158 and :304-310, verbatim | comments only |
| review-publish-r2 #1-#4 (ROOT2) | run sheet | section 11 below takes them: the C94-C103 order (sessions D then E), the foreground C172 marks, A00 and the stop path, and the state names (P1-P14, never S<n>) | docs |

## 7. C174's bands and control; C176

**C174** passes on the last real reading when all of these hold:
- no error;
- at least 50 participants in play;
- Heartbeat p95 at or above 55 Hz;
- no build frame over 50 ms;
- no close frame over 50 ms, with at least one close in the window (new);
- the run was paced, `build.paced == true` (new);
- everything closed and cleared.

The last control reading must also exist. It must have run with no error, with `build.paced == false` and the same mix,
and it must have failed the build band (worst build frame over 50 ms, as the baseline's 935 ms and the after's 733 ms
did). Anything else reads "CONTROL BROKEN: <why>" or "control not run". The evidence adds A4's line: paced, budget,
close frames, the worst of each phase, the paced starts' CPU and longest run, the paced clears' wall, CPU and longest
run, and the control's state.

**C176 BuildClose** (`t176Mark`, its control first, the run sheet's foreground form). Bots only; no match open; the
switch on in the session.
1. Start a TNT Run of 4 bots. Its build takes several frames even unpaced: three 625-block layers, a yield in each.
2. Close it 1 frame into its build, while it is Loading. The run asserts that it is Loading and records an error if
   not.
3. At once, start a Duels probe of 2 bots.
4. Watch until Start returns and the clear ends. A LogService.MessageOut watch collects every warning or error that
   names [Match], [ArenaDecor] or [BuildBudget].

The real run must have all of these:
- paced;
- Start returned nil with no error;
- the match stays Closed and is not listed after the Close;
- IsClearing is true after the Close;
- the probe's slot is not the closed slot;
- the slot cleared within 10 s, with the folder destroyed and 0 of its blocks left in VoxelService;
- no such warning.

The control (Scale.Build written false) counts as failed only with today's rule seen acting:
- any state but Closed written over the Close (today: Spawning, then Playing, then Ended at once, since its CheckWin
  finds nobody left in it; TNT Run has no CheckWin of its own and no teams, so the default ends it as a draw), or
- blocks left behind, or
- its build failing into the closed arena ("failed to build").

So the control's evidence reads "Start returned a match, then Ended" (or "Start returned nil, then Closed" with
"failed to build" among its warnings). Its probe takes the same slot (today's reuse). Clean-up:
1. Close the probe once it has started.
2. If the closed match is in any state but Closed (today's Start carried it on), close it again now, after the probe:
   its End queued a second Close EndScreenTime away that would clear whatever holds the slot by then (the real run's
   TNT Run, or the next command's first arena). Closed now, that queued Close finds it Closed and returns
   (review-correctness-r0 #1 of A4).
3. Remove any block the closed arena left, one record at a time, never another arena's.
4. Release every bot, wait for the clears, and put the rows back.

## 8. Cross-file names

| Name | Kind | Writer | Readers |
|---|---|---|---|
| `Config.Scale.Build` (`ScaleBuildRows`: Enabled, BudgetMs, CloseWaitSeconds) | rows + type | Config | BuildBudget, MatchService (CloseWaitSeconds), LoadHarness (control, budgetMs) |
| `Config.Scale.Arenas.Spacing` = 1401 | row | Config | MatchService (Wave A) |
| `BuildBudget` (`On`, `Begin`, `Step`, `Settle`, `Wait`, `Paced`, `Phase`, `Cancel`, `Stopped`, `Finish`, `Stats`; types `Job`, `Record`, `Observer`) | new server module | BuildBudget | VoxelService, MatchService, ArenaDecor, LoadHarness |
| `BuildBudget._SetObserver(fn?)` | Studio-only seam (asserts Config.IsStudio) | LoadHarness | BuildBudget |
| `MatchService.PendingClears(): number`, `MatchService.IsClearing(match): boolean` | public reads | MatchService | LoadHarness (tLoad, C172, C175, C176) |
| MatchService locals `pacedMatches`, `buildJobs`, `clearing`, `finishLoad`, `stillIn`, `applyStartLoadout`, `spawnPaced`, `clearPaced`, `closePaced` | private | MatchService | MatchService |
| VoxelService local `clearPaced` | private | VoxelService | VoxelService.ClearArena |
| HarnessCall `tLoad { control?, budgetMs? }`, `tLoad { read, control? }`, `t176Mark`, check `C176` | harness API | LoadHarness | the Game Master |
| reading fields `build`, `phases`, `pacedStarts`, `pacedClears`, `heartbeat.closeFrames/closeWorstMs`, `arenas[i].phases/job/clear`, `streaming.note` | evidence | LoadHarness | the board |

- No new remote, RemoteEvent, payload or handler. remote-audit reads 29 handlers and 57 callers, as A2b (S6: 56).
- No DataStore call added (MetaHarness's Studio-only reads are S6's, unchanged); SCHEMA_VERSION stays 4 (schema-guard
  b9bec3aff5c16421, 0 findings).
- No player-facing text.
- The only new instance in Studio is the BuildBudget ModuleScript (write 2).
- Script count 162 -> 163.

## 9. Files and write order: one apply from S6 (A2b + A4)

| # | Instance | Base | Lines (S6 -> new) | Characters | Why here |
|---|---|---|---|---|---|
| 1 | ReplicatedStorage.Shared.Config | A2b | 3088 -> 3134 | 104,466 | rows first, the master off: every later file finds Scale.Build and A2b's rows |
| 2 | ServerScriptService.Server.Services.BuildBudget (**new** ModuleScript) | - | 364 | 11,053 | requires Config only; must exist before 3, 4, 5 and 9, which `WaitForChild` it at load |
| 3 | ...Services.VoxelService | S6 | 637 -> 675 | 20,353 | requires BuildBudget (2); its paced branches run only on a job thread, which only 4 makes |
| 4 | ...Services.MatchService | S6 | 1028 -> 1214 | 37,715 | requires BuildBudget (2); calls VoxelService.ClearArena (3: paced branch) |
| 5 | ...Services.ArenaDecor | S6 | 1302 -> 1316 | 41,378 | requires BuildBudget (2); MatchService's dress hook calls it |
| 6 | ...Services.QueueService | A2b | 472 -> 600 | 21,189 | A2b's step 2; adds `TrainWhileQueued()` for 7, 8, 9 |
| 7 | ...Services.TrainingService | A2b | 414 -> 417 | 13,717 | calls QueueService.TrainWhileQueued (6) |
| 8 | ServerStorage.VoxelTest.TrainingHarness | A2b | 4876 -> 4882 | 159,523 | C63 calls 6 |
| 9 | ServerStorage.VoxelTest.LoadHarness | A2b | 1550 -> 3014 | 102,982 | requires BuildBudget (2) and VoxelService (3); calls MatchService.PendingClears/IsClearing (4) and QueueService/TrainingService (6, 7) |
| 10 | StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel | A2b | 697 -> 852 | 27,791 | reads 1's rows |
| 11 | ...Controllers.MetaUI | A2b | 3222 -> 3241 | 110,082 | reads 1's rows |
| 12 | ...Services.BotService | A2b | 605 -> 607 | 19,629 | the A2b fold (SetOverrides asserts Config.IsStudio) |
| 13 | ServerStorage.VoxelTest.MetaHarness | A2b | 4933 -> 4934 | 159,223 | header comment (A2b's, and C176) |
| 14 | ...Controllers.WorldProbe | A2b | 2740 -> 2749 | 91,540 | A2b's fix round 1, Studio only, last |

Every Source is under 200,000 characters (the largest is TrainingHarness at 159,523).

**Why every step leaves a working place.**
- Scripts run only in a new play session after the writes.
- **With Config.Scale.Enabled false in Source**, every prefix behaves as S6 on every live path:
  - After 1, only rows have changed.
  - After 2, a module that nothing requires yet.
  - After 3, VoxelService's new lines are no-ops without a job.
  - After 4, MatchService never begins a job with the master off.
  - After 5 and on, the same.
  - A2b's 6-14 are its own reviewed order (ROOT2 section 2).
- **A Studio preview session (master on) also works at every prefix:**
  - Before 4: S6's MatchService never begins a job, so nothing is paced.
  - After 4 with 3 and 5 in place: fully paced.
  - Had 4 come before 3: a paced close's ClearArena would be S6's synchronous one (still correct, unpaced).
  - Had 4 come before 5: a paced start's dress would be S6's (fresh count, no yield; correct).
- **The one hard order is 2 first.** A requirer written before BuildBudget exists would wait in `WaitForChild` (an
  infinite-yield warning and a server that never finishes Init).
- LoadHarness (9) comes after everything it calls.

**Digests** (the r4wa lib's method; `tools\gate-a4.mjs`, `tools\gate-prefix-a4.mjs`):
- S6: 162/79154748.
- A4 (Scale off, the publish-safe state): **163/100518707** (round 0: 163/742992053).
- A4-FS (master on; it differs from A4 at Config's master line only): **163/1648978288** (round 0: 163/2291451634).
- Prefixes from S6, each MIRROR GATE PASSED with 0 findings and schema v4:

  | Prefix | After writing | Digest |
  |---|---|---|
  | P1 | Config | 162/777661052 |
  | P2 | BuildBudget | 163/4238012755 |
  | P3 | VoxelService | 163/3683982809 |
  | P4 | MatchService | 163/1740422567 |
  | P5 | ArenaDecor | 163/322608171 |
  | P6 | QueueService | 163/796175214 |
  | P7 | TrainingService | 163/1802332214 |
  | P8 | TrainingHarness | 163/2685554871 |
  | P9 | LoadHarness | 163/651235671 |
  | P10 | TrainingPanel | 163/126754099 (callers 56 -> 57) |
  | P11 | MetaUI | 163/3205165026 |
  | P12 | BotService | 163/1250391686 |
  | P13 | MetaHarness | 163/696800645 |
  | P14 | WorldProbe | 163/100518707 = A4 |

- A2b's own A2B and P1-P10 digests (ROOT2) are superseded: the integrator's chain is S6 -> P1 ... P14 = A4.

**Undo.**
- A4 alone goes off with one Config line: `\t\t\tEnabled = true, -- A4's own switch: ...` -> `false` (unique). Wave A
  and A2b stay on.
- A2b alone: its own line, `TrainWhileQueued = true,` -> `false`.
- All of Release 4 Wave A: ES-scale-off-any, the master line.
- Every prefix P<k> -> P<k-1> undo call is generated with the chain.

## 10. Deferrals (not built; the numbers behind each)

| Item | Reading (13a.1 BASELINE_56 / 13a.3 AFTER_56) | Why deferred | What would bring it in |
|---|---|---|---|
| Lobby_Snapshot to hub players only | 0.09 ms mean, 0.17 ms worst per send burst, 114 sends in 120 s, 1 real player | negligible; A2b's queue card and Play tab read Lobby_Snapshot in Training, so a hub-only send must keep players in Training | a live reading with many real players |
| FallService early exit and per-tick ray params | replica 1.23 ms per 20 Hz tick at 36 bodies (1.42 at 40): about 0.41-0.47 ms per server frame on average | not a frame spike | **the first lever if C174's p95 fails after A4** (section 12, D1): it frees about as much average frame time as A4's spread work costs |
| MaxArenas / ServerPartBudget | parts peak 20,409 / 20,148 (hub 1,979); arenas 1,182-2,499 parts each | no reading binds on parts | Wave B's bigger islands (Bed Wars ~2,333 -> ~3,400) or a live part-count reading |
| Memory | 2116 -> peak 2271 -> after 2245 MB; a second run in the same session added only +74 MB (a high-water mark, not a leak) | a plateau | Aiden's first-hour live Developer Console reading (GC-3) |

## 11. Run sheet (for the integrator; review-publish-r2 #1-#4 folded in)

States are named only S6, P1-P14, A4 and A4-FS, never S<n> for A4's writes (publish-r2 #4).

`H(c, a)` = `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<c>", <a>)`.

Where Studio stands (task facts): S6 162/79154748, the r4wa-apply-lib-1 lib loaded, DevPlayLock nil, every preview
nil. So Wave A's A0 (P0S) and A1 (X1 release) are not needed.

**Edit, before any write:**
- **A00** [Edit]: get_studio_state shows the Edit DataModel alone (list_roblox_studios again if the studio_id moved).
  - X2-where should read 'place 162/79154748 = S6 | VoxelTest.DevPlayLock=nil | ... previews nil | staged 0'.
  - If it reads LIB MISSING: 00-lib-1, 00-lib-2 (self-test 'place 162/79154748 = S6').
  - Any other place, state or lock: stop and report it; nothing is written.
- **A1**: A4's lib claims its lock at S6 (no lock, every preview nil). The lib names its states S6, P1-P14, A4, A4-FS.
- **A2**: W1-W14 in section 9's order. Each call:
  - is headed by A2b's SCALE_OFF guard;
  - refuses unless the place is at P<k-1> (P0 = S6);
  - reads the write back (line count, last 10 lines);
  - answers P<k>.
  - W2 creates `ServerScriptService.Server.Services.BuildBudget` (ModuleScript): the only new instance.
- **A3** [Edit], after W14 and before any play session:
  - VWDUMP the place and run mirror-gate on the dump: 163 scripts reading 163/100518707 = A4, the fourteen dumped
    files equal to THIS\new byte for byte, MIRROR GATE PASSED with 0 findings and schema v4.
  - The Game Master commits that mirror. The lock stays held.
- **Stops**:
  - A refusing write leaves the place at its pre state, publish-safe with Scale off.
  - Stopping anywhere from P1 to A4, or a failed check below: P0S if a preview is set, then the release; VWDUMP,
    mirror-gate and commit, so the repo mirror equals Studio; fix offline in a new prep round, never by hand.
  - After SS (A4-FS), Wave A's K07 and CS refuse (the place is not FS). The one-write rollback is A4's own generated
    rollback, or the release and then ES-scale-off-any.

**A4-OFF session** (ScalePreview nil; a new play session; no AgentHelpers):
- **O1** `H("ping", {})` reads templateReady and players 1.
  - QueueMarks and TrainMarks read 0.
  - get_console_output has no error from the fourteen files.
  - Studio Script Analysis on the fourteen shows no error.
- **O2** `H("t172Mark", {mark = "Queue9"})`, `H("t175Mark", {mark = "EnterQueued"})` and `H("t176Mark", {})` each
  answer `{ok = false, error = "switch off"}`. `H("check", {id = "C176"})` reads "switch off".
- **O3** C16, C17, C128 (S6's sequences).
- **O4** The full C63, BASE branch, then its tPatch "queue" control, which must fail.
- **O5** TrainingProbe "Panel" reads tabs 5 with no queue field. C120 with a queue joined from a statue passes.
- **O6** The A4 off proof:
  `H("tLoad", {mix = {{mode = "TNTRun", matches = 1, size = 4}}, seconds = 10, refill = false, player = false})`.
  It must read:
  - ok, `build.paced = false`, `build.stats.begun = 0` (no job is ever begun with the master off);
  - closedAll true;
  - `arenas[1].clear = nil`;
  - `streaming.note` present.
- **O7** stop; X2-where reads A4, ScalePreview nil, the lock held.

**Preview sessions** (ScalePreview true set in Edit with A4's lib, as P1S; each a new session: start; ping; IDLE about
16.7 ms before the first mark; at its end get_console_output clean for the fourteen files; stop; X2-where reads A4,
ScalePreview true, the lock held):
- **Session B** (Wave A's 13a.3 on A4):
  - R21-R27, with R22-R25 each in the foreground form `H("t172Mark", {mark = "<m>"})` (publish-r2 #2). They read the
    launches, "first wave 2 full (want 2)" and any CONTROL BROKEN. C172 reads 5 of 5.
  - **N0, C176**: `H("t176Mark", {})` in the foreground (about 15-30 s). It must read pass and controlFailed true, with
    evidence like "control fail: paced false, closed while Loading, ... clearing false, probe in slot 0 (closed slot
    0, taken true), Start returned a match, then Ended, ... today's rule true | real pass:
    paced true, closed while Loading, listed after the close false, clearing true, probe in slot 1 (closed slot 0,
    taken false), Start returned nil, then Closed, cleared true, blocks left 0, warnings 0 [], today's rule false".
    The control reads "then Ended" (review-correctness-r0 #1 of A4): today's Start carries on over the Close to
    Playing, and its CheckWin, finding nobody left in it, ends it at once; the clean-up closes it, so End's queued
    Close finds it Closed. A control whose build failed into the closed arena reads "Start returned nil, then Closed"
    with "failed to build" among its warnings: today's rule too (section 7).
    Then `H("check", {id = "C176"})` passes.
  - **C174** (R28-R33 with A4):
    1. `H("tLoad", {control = true, seconds = 30, background = true})`, then poll `H("tLoad", {read = true, control =
       true})` until it stops reading running. It must read `build.paced = false` and a build worst over 50 ms.
    2. `H("tLoad", {background = true})` (the default mix of 56, 120 s), then read it.
    3. `H("check", {id = "C174"})`.
    - For AFTER_60, run its own control on the 60 mix first: C174 pairs the last real reading with the last control of
      the same mix.
    - Read `phases`, `pacedStarts`, `pacedClears`, `heartbeat.closeWorstMs` and `build.stats` into the board.
    - If C174 fails on p95 alone, rerun with `budgetMs = 8`, then 12, with no Edit write, and record each reading.
      Any BudgetMs change is an offline Config row (section 12, D1).
    - If it fails on the build or close band, the arena rows' `job.maxRunMs` and `clear.maxRunMs` name the unit that
      would not split.
  - R36-R40: C16, C17, C128, C170 (9 of 9 in one session at IDLE about 16.7 ms), and C171 in full.
- **Session F**, C124 on A4's paced dress and close (a NEW session framed as session B is: ScalePreview true, no
  AgentHelpers, start, ping, IDLE about 16.7 ms, console clean for the fourteen files at its end, stop, X2-where; it
  runs before session D, since its step 8 enters Training; review-publish-r0 #1 of A4, step 11 by review-publish-r1
  #1):
  - Steps 0-12 of T-Interactive\games\voxelwars\architecture-arenas.md:804-834 as filed. That is REVISION 2's
    PLAY-TEST WALKTHROUGH (:779-842, with the 2026-11-10 proof run's timing notes), which supersedes revision 1's copy
    at :1782-1843. Step 0 is its read-only Edit read. Step 8 enters Training by the gate, or with
    `H("t124Start", {mode = "Training"})`, which ArenaHarness's header names. The screen captures are evidence, not
    marks.
  - Step 11 is the walkthrough's regression list (architecture-arenas.md:643-648: BotHarness C07-C10, C12, C13-C15
    and C19; MetaHarness C34 and C38; TrainingHarness C69 and C72; the town suite C115-C123), as filed, with
    ScalePreview true. No other session of this board runs it. It may run in its own NEW session F2, framed as F is,
    right after F and before D (C69 and C72 enter Training).
    - C19 and C69 must pass: they are the list's "nothing left behind" checks, and they read what A4's paced close
      delays (D9). C19 counts the harness arena folders still parented; C69's t69Leave and t69Release count
      `workspace.Arenas` children 0.3 s after the leave, so a paced Training clear must end inside that wait.
    - Read `H("check", {id = "C19"})` only after `H("reset", {})` has returned and a second has passed. The reset
      closes every harness arena at once and their paced clears share one frame budget (BuildBudget), and the filed
      step (architecture.md:790) gives the arenas EndScreenTime + 2 s to go: a C19 that fails on `harnessArenasLeft`
      alone before then is read once more at that bound before it counts.
    - A C69 that fails only on `arenas` (left or released 0 -> 1), with matches, trainingArenas, bots and identities
      equal, is that fixed wait meeting a paced clear, not a leak: record it and run C69 once more in full. A second
      such fail is an A4 finding for a new prep round, not a pass.
  - It must read ArenaMarks 9 and `H("check", {id = "C124"})` pass, with none of the abort lines of :836-842 and
    no `[BuildBudget]` warning or "a closed arena's build did not stop" in get_console_output.
  - The board records t124Close's line ("Decor left 0, dressed 0, live <n> vs fresh <n>"): it is the paced clear's
    counter proof (D3).
  - Why: A4 changes what C124 reads. A paced start's Dress Settles, then admits against `liveParts`, then steps after
    the clone (ArenaDecor's Dress); a paced close takes the decor groups one a step and destroys the folder last
    (MatchService's clearPaced). C124's Dressed, Shed and Close marks read exactly these. No session ran it at 1400 or
    1401 spacing before.
- **Session D**, the hub UI checks, before the player enters Training in this session (publish-r2 #1, its block
  verbatim in substance):
  - **N3** C120 as filed in reports\v1\luau-scripter-polish-hub-statues.md: "C120Client clean | C120Labels clean |
    C120Server clean | C120Queue clean".
  - **N2a** C94-C103 as filed in reports\v1\luau-scripter-polish-ui-motion.md: C94Clicks and C94Client in the hub
    first, C94Menus in Training after them. Each must pass. The Training panel has six tabs.
- **Session E** (the player in the hub, no match open, no tPatch set):
  - **N1** C175 3 of 3, each `t175Mark` in the foreground. Each control fails by today's rule. Each real run's
    "arena gone true" now waits for the paced clear. This runs before C63.
  - **N2b** The full C63 (A2b branch), then `H("tPatch", {})`, then C70 as filed.
  - **N4** A2b's client half through the TrainingProbe bridge (ROOT2 section 10's N4). It runs last.
- **R42** The computer-player plays by real input (Wave A's session C). In addition: join a Bed Wars and watch it load
  without a hitch, play, leave, and see the arena go. Also the A2b items.
- **R43** P0S clears ScalePreview before any board, clean-up or publish.

**Then**: SS (the master line, P14 -> A4-FS 163/1648978288), the board, clean-up, preflight, and Aiden's Alt+P
(`live_publish`). Then the version proof (published-versions plus the .rbxl script-chunk sizes) and the schema snapshot.
The board cites only A4 readings for every Wave A, A2b and A4 check. 13a.1's BASELINE_56/60 stand as S6's baseline,
and 13a.3's S6 and A2B readings are history.

## 12. Doubts (also the report's ISSUES)

- **D1, p95 may fail after A4 whatever the budget, if the server has no per-frame headroom.**
  - A4 bounds the worst build and close frame by construction: about the frame's base plus BudgetMs plus the largest
    unit.
  - It does not remove work. About 3.5-3.6 s of build and close CPU per 120 s window (9 first-wave starts about
    0.8 s, about 24 refills about 1.8 s, 31-33 closes about 1.0 s) now spreads over roughly 900 frames at 4 ms,
    instead of about 37.
  - The baseline p95 is 18.09 ms (55.27 Hz), 0.09 ms inside the band. If the frames have no headroom, those frames
    lengthen and p95 falls under 55 Hz.
  - Spreading the work thinner (a smaller budget) raises more frames. Thicker (a larger budget) moves toward the
    build band. At no headroom the two bands cannot both hold.
  - The non-build frames' mean of 16.93 ms against the 16.67 ms cap suggests small overruns, but the headroom is
    unknown offline.
  - The levers: tLoad's `budgetMs` (try 4, 8, 12 in one session); the deferred FallService early exit (about
    0.41-0.47 ms per frame on average, about what A4's spread work costs); or a Game Master decision on the bands.
- **D2, coroutine.yield and task.spawn.**
  - BuildBudget yields a job with `coroutine.yield` and resumes it with `task.spawn(thread)`. That is the pattern
    Promise libraries use in engine threads (RemoteEvent and BindableFunction handlers, task.spawn threads), and yields
    across pcall are allowed in Luau.
  - Not proven offline: that no Start is ever called from a non-yieldable context (none found: QueueService,
    TrainingService.Enter's remote handler, and every harness call Start from yieldable threads, and S6's Fill already
    yields there); and that the engine finishes a BindableFunction OnInvoke whose thread a user `task.spawn` resumed.
  - C176, C174, C175 and the tLoad runs exercise both kinds of caller.
- **D3, deferred signals before Settle.** The running count's exactness assumes every DescendantAdded from the previous
  frame's dispatch has run by the next Heartbeat. Off by a few parts if not; PartCeiling is 5000.
- **D4, the spawn phase lasts frames now.** Bodies spread over frames while the match is Spawning. A2b's
  keepsQueue/trainingHolds treat Spawning as starting (a hold), so the hold may last a few frames longer.
  TrainingHoldSeconds is 10; a Training start under heavy load (16 jobs sharing 4 ms) is estimated under 5 s.
- **D5, a mode's Start acting on a participant who left during a long load.**
  - BedWars.Start zeroes Iron, Gold, Diamond and Emerald for every `match.Players`, Duels' and TNT Run's Titles skip
    non-InMatch.
  - A player who left a paced Bed Wars while it loaded and is already Playing in another match by the time it finishes
    loading would have his four resources zeroed. It is rare (he must be re-queued and launched inside the first load)
    and S6 has the same path with a 0.2 s window.
  - Not fixed here: it is in the modes, which A4 does not touch. MatchStartedAt is fixed (fold #3), and so is the
    start loadout (review-security-r0 #1 of A4, I6a): a paced match gives the class StartItems, the Block Pouch, the
    Iron Purse and the Apple Pouch only to those still in it, so one who left during the load gets no item in his next
    match. Unpaced, `LoadoutService.ApplyStart` runs as in S6.
- **D6, C176's control** relies on a TNT Run build still Loading 1 frame after its Start (three yields today). If a
  future TNT Run stops yielding, the control records an error ("its build ended before the close") and never counts.
- **D7, the 30 s give-up.** A build that does not stop within CloseWaitSeconds (only an engine-yielding harness wrap
  could) is cleared anyway, with a warning. One block it places after that can stay as an orphan record in the slot's
  set until the slot's next close. It is out of the workspace, so it cannot be hit or seen.
- **D8, strict types.** No offline analyzer exists. By hand:
  - `BuildBudget.Job?` refinements in MatchService.Start's closure and `and` chains;
  - `table.move` typing;
  - `local controlState: string` assigned in every branch (A2b's c172 pattern);
  - `task.spawn` inside `pcall`.
  O1's Studio Script Analysis is the proof.
- **D9, harness reads right after Close.** A paced close's folder stays for a few frames. ArenaHarness (t124Close,
  t124Start) already `waitFor` it to go, and C175 now does. Two do not:
  - TrainingHarness C69 counts `workspace.Arenas` children 0.3 s after the leave (t69Leave, t69Release: a fixed
    `task.wait`, TrainingHarness.luau:1640-1660);
  - BotHarness C19 counts every harness arena folder whose Parent is set, at the moment it is checked
    (BotHarness.luau:1521-1526).
  Session F's step 11 runs both with A4 on (section 11). Any other rerun that reads the folders at once would read a
  lingering folder.

## 13. Proof (re-runnable from THIS)

- `sh tools/lint-a4.sh` (`reports\lint-output.txt`):
  - StyLua 2.5.2: 14 of 14 new and 13 of 13 orig clean.
  - Selene 0.29.0: new 0 errors and 0 warnings, orig 0/0, both controls live.
  - --!strict, LF, no BOM, one final LF, a final `return` and under 200,000 characters on all 14.
- `node tools/gate-a4.mjs` (`gate\results.json`, `reports\gate-output.txt`): GATES AS EXPECTED, 5 of 5.
  - S6 162/79154748 PASSED.
  - A4 163/100518707 PASSED.
  - A4-FS 163/1648978288 PASSED.
  - Each with 0 findings, schema v4 b9bec3aff5c16421 and remote-audit 29/57.
  - CTL-F1 reports F1 LOW; CTL-L1 FAILED with L1 HIGH (the planted controls).
- `node tools/gate-prefix-a4.mjs` (`gate\prefix\results.json`, `reports\prefix-output.txt`): PREFIXES PASS 14 of 14,
  and P14 = A4.
- `sh tools/make-diffs-a4.sh` (`reports\diffs-output.txt`):
  - `diffs\<Name>.diff`: S6 -> new, 14 files, each re-applied with `patch` and equal to new.
  - `diffs\A4-from-S6.diff`: the one apply.
  - `diffs\A4-only.diff`: A4 alone on A2b, re-applied to A2b's tree and equal to new, 14 of 14.
- `node tools/summary-a4.mjs`: `diffs\summary.json`, with lines, characters, bytes, djb2 and sha256 of every orig, A2b
  and new file, plus the gate and prefix states.
- `tools\a4lib.mjs` refuses to run if any orig differs from the S6 gate copy, or any A2b base's orig differs from S6.
  `tools\walib.mjs` is a byte-equal copy of `ROOT\apply\walib.mjs`.

## 14. Review round 1 (A4's review r0, the three MEDIUM issues)

Only two Sources move; the other twelve are round 0's bytes. `reports\fix-r1-code.diff` is round 0 -> round 1.

| Issue | File | What changed | Off (Scale or Scale.Build off) |
|---|---|---|---|
| review-correctness-r0 #1 | LoadHarness `buildCloseRun` (C176) | The clean-up closes the closed match again, after the probe, when it is in any state but Closed, before removing its blocks: today's Start carried it on to Playing, its CheckWin ended it, and End's queued Close would have cleared slot 0 six seconds later (the real run's TNT Run, or the next command's arena). `todaysRule` reads any state but Closed (`row.stateAfter ~= CLOSED`), so the control is judged by what today does ("then Ended"); section 7 and section 11 N0 say so | Studio only: C176 answers "switch off" |
| review-security-r0 #1 | MatchService | New local `applyStartLoadout(match, paced)` after `stillIn`; Start calls `pcall(applyStartLoadout, match, job ~= nil)`. Unpaced it calls `LoadoutService.ApplyStart(match)` and returns. Paced it calls `LoadoutService.ApplyStartFor` only for participants still in the match (I6a, D5). The header comment says so | `job` is nil, so S6's call inside the same pcall |
| review-publish-r0 #1 | run sheet (section 11; `apply\make-apply-plan.mjs`, `apply-plan.md`) | Session F, C124 on A4's paced dress and close, before session D. It cites REVISION 2's walkthrough (architecture-arenas.md:804-834, abort lines :836-842), not the review's :1806-1835 and :1837-1844, which are revision 1's superseded copy (:1782-1843) | docs |

Sizes (round 1): MatchService 1214 lines, 37,715 characters, 38,233 bytes, djb2 1725233456, sha256
985224a60642de1a4b57bd0797d8fdd7ceafbb70a8b1fd52fb00ceb7622ab3eb. LoadHarness 3014 lines, 102,982 characters,
104,434 bytes, djb2 3518850774, sha256 a2baddef5b87cf5163c02c3edb703b033db833bed3cc49c5d68a9e97f8c99400.

Digests: P1-P3 do not move (Config, BuildBudget and VoxelService are round 0's bytes); P4 on moves; A4 = P14 =
163/100518707, A4-FS = 163/1648978288 (section 9). The integrator's apply chain (`apply\`: gen.mjs, its T-chain,
calls and gates) was built on round 0 and is stale from T4 on: it is regenerated from this `THIS\new` before any
apply. `apply-plan.md` was regenerated once for the docs only, from the round-0 chain as it stands.

Not taken in this round (LOW, not in the round's list): correctness #2-#5, publish #2-#4.

## 15. Review round 2 (A4's review r1, publish #1)

Docs only. No Source moves: ROOT4\new is round 1's bytes (14 of 14 sha256 equal, `out\fix-r2\before\new-sha256.txt`),
so every size, state and digest above stands: A4 = P14 = T14 = 163/100518707, A4-FS = TFS = 163/1648978288. The
integrator's round-1 chain (`apply\plan.json`, lib r4wa-apply-lib-2) is built on these bytes, so its calls do not move.

| Issue | File | What changed | Off (Scale or Scale.Build off) |
|---|---|---|---|
| review-publish-r1 #1 | run sheet (section 11 Session F; section 12 D9; `apply\make-apply-plan.mjs`, `apply-plan.md`) | Session F runs C124's steps 0-12 as filed, step 11's regression list (architecture-arenas.md:643-648) included, with ScalePreview true, or step 11 in a NEW session F2 right after F and before D. C19 and C69 must pass. C19 is read a second after the reset, and once more at the filed EndScreenTime + 2 s bound (architecture.md:790) if it fails on `harnessArenasLeft` alone. A C69 fail on `arenas` alone gets one full rerun. D9 now names C19 and C69 as the two harness reads that do not wait for a paced close | docs |

`apply-plan.md` is regenerated by `apply\make-apply-plan.mjs` from the round-1 chain as it stands (before the edit, the
same command rebuilt the round-1 file byte for byte). Against the round-1 file, three lines change (section 2's
sessions row, section 4's F row, section 5's Session F steps line) and three are added (the Docs round 2 note and its
blank line, and section 5's step 11 line): `reports\fix-r2-docs.diff`.

Not taken in this round (not in the round's list): publish r1 #2-#5 (LOW) and correctness r1's five LOW items. Security
r1 found nothing.
