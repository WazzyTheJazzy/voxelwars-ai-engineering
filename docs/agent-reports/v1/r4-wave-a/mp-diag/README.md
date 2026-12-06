# r4wa4 diag: attributing C174's 281 ms build frame (r4mp-2)

Prep for the Game Master (2026-11-30), revised after the skeptic's review. Built and tested in Studio
**Edit** only (studio f5201c20-54bb-499f-b1e7-f01a421fe8e4, place at T14, ScalePreview true, lock
`r4wa4-apply 1795568982` untouched). Nothing here has run in a play session yet.

The finding: in Session 4, C174 at 56 failed its build band twice on one server Heartbeat frame
(281.27 ms, 280.99 ms). These chunks capture that frame with the MicroProfiler (LibMP) and say
which thread, job instance and scope held it (H1: the real player's own client in the Studio
process; H2: server work outside the build jobs). char-watch says where the real player's
character was at the time.

## Files

| File | Bytes | md5 | DataModel | Job |
|---|---|---|---|---|
| mp-arm.luau | 8587 | 93b280eab39fdb153aab25c97b3994ec | Server (play) | arm the stall watcher and the Srv markers, watch mode (the default) |
| mp-arm-test.luau | 8586 | d7940178b18dca09c6c732b6c98272c5 (mp-arm with MODE = "test") | Server (play) | one capture at about 46 frames, to prove LibMP works there |
| mp-mark-client.luau | 1637 | 7f49f95695e2824ae28c14039d9858af | **Client** (play) | zero-length Cli markers for 300 s, so a capture can tell the Client's job instances |
| mp-status.luau | 1837 | 049dacd8f525f9ba0e0c23f67b7abe97 | same as arm | cheap state of the watcher, no LibMP call; `STOP = true` ends the watcher and keeps the buffers |
| mp-read.luau | 20663 | 902f690dc27cb1c6d312eb4c290c3c2e | same as arm | analyse capture K (default 1) |
| mp-disarm.luau | 2660 | 8543ef14727b24708909d57b25f53593 | same as arm, or Edit (see rule R) | stop, profiler off, frame limit 256, drop buffers, prove it |
| char-watch.luau | 5124 | 6cf5bc4704d6b89b7925afca6a6fb8ac | Server (play) | the real player's character events and arena, 300 s (unchanged) |
| char-read.luau | 1226 | 4b2aabfbeca898b221199d25080cbb27 | same as char-watch | char-watch's record as JSON (unchanged) |

All LF, 0 CR. selene 0.29.0 (`gamemaster/selene.toml`) on every file: 0 errors, 0 parse errors; the
only warnings are the intended uses of `shared` (mp-mark-client has none). Run `md5sum` again
before sending. The r4mp-1 files are kept in `..\diag-v1\`; the test copies and every retest answer
are in `..\diag-test\` (`out\00-...` to `out\10-...`).

**How to send a chunk:** the file's whole text, verbatim, as `execute_luau`'s `code`, with
`datamodel_type` as in the table. Change only the lines marked "Edit only" at the top of a file.

## What every chunk does and never does

- Writes nothing to the place: no instance, attribute or Source. All state is a Lua table in the
  running DataModel's `shared` (`shared.R4MP`, `shared.R4CW`). A Server chunk's `shared` is the
  server VM's own; Edit's and the Client's are separate. mp-mark-client keeps no state at all.
- Never requires a game module. LibMP comes from `require("@rbx/LibMP")` (the engine library).
- Never calls `ShowUI`, never touches a Studio setting, never sends input, never plays or stops.
- Prints nothing (every Heartbeat callback is wrapped in pcall; an error is stored, not printed),
  so F7's console check sees nothing from these chunks.
- The MicroProfiler is one per Studio process: arming from the Server DataModel profiles the
  whole process (Edit, Server and Client together). That is what lets one capture test H1, and it
  is also why the profiler outlives a play session that stops early (rule R).
- **Markers.** mp-arm emits a zero-length scope `R4MP_<side>HB` at the top of its Heartbeat
  callback and `R4MP_<side>Sim` on PreSimulation; mp-mark-client emits `R4MP_<side>HB`,
  `R4MP_<side>Sim` and `R4MP_<side>Render` (PreRender). `<side>` is read from RunService in the
  DataModel the chunk really runs in: `Srv` (IsServer), `Edt` (IsEdit, or not IsRunning), `Cli`
  (IsClient while running), else `Unk`. A chunk sent to the wrong DataModel therefore cannot label
  another side's jobs; check the `side` field of every answer.

## Rule R: play stopped before mp-disarm answered

If play stops (F8, a void, a Team Create drop, a fault) while a watcher may still be live, its
Heartbeat dies without the auto-restore, and the process-wide profiler keeps capturing into every
later session's F5 IDLE. So: **if play stops before mp-disarm has answered, send mp-disarm.luau
with `datamodel_type` Edit right after F8's `list_roblox_studios`** (`shared.R4MP` reads `R4MP
none` there; it still disables both, sets the limit to 256 and proves it). The verdict must be
`off (no frames held)` or `paused (frames held, not advancing)`, never `STILL CAPTURING`, and this
comes before the next session's F5. Tested in Edit: `{"state":"R4MP none", ..., "verdict":"paused
(frames held, not advancing)"}`.

## Proposed session order (the Game Master decides where it fits the run sheet)

After F1-F5 (F6 if the session uses it), player in the hub, no match open, no harness command
running:

1. **Client: mp-mark-client.luau.** Expect `R4MP CLIENT MARKS armed for 300 s ...: side Cli
   (IsClient true IsServer false IsRunning true IsEdit false) LocalPlayer <the real player>`. Any
   other side: stop and report (the markers would not mean Client).
2. **Server: mp-arm-test.luau.** Expect `{"armed":true,"side":"Srv","mode":"test",...}` with
   `prior.inferred` `off (no frames held)` or `paused (frames held, not advancing)`.
   - `R4MP ARM REFUSED: prior profiler state reads capturing ...` means someone else (Aiden's
     MicroProfiler, a side session) has the profiler capturing. Nothing was changed. Stop and
     report; do not disarm it (that would turn their profiler off).
   - The first `require("@rbx/LibMP")` in a DataModel took 1765 ms in Edit (later ones are cached).
     If it blocks, the Server pays it as one long frame here, so do this step first, before
     anything that is measured.
3. About 2 s later, Server: **mp-status.luau**. Expect `done:true`, `doneReason:"captures"`, one
   capture with `held:true`, `heldBytes`, `restored:"auto (captures): ... SetFrameLimit(256)=true"`.
4. Server: **mp-read.luau** (`K = 1`). This proves LibMP works in the Server DataModel during play,
   and it is the marker proof. Expected in `ref.jobs` (and `stall.jobs`): one
   `Heartbeat(Heartbeat;Game)` instance whose `marks` holds `SrvHB` and one whose `marks` holds
   `CliHB`, plus unmarked ones (Edit's, and the extra DataModel seen in Edit, see below). The
   PreSimulation marks (`SrvSim`, `CliSim`) show which job each side's Simulation runs in (they
   cannot fire in Edit, so this is their first test). `marksSeen` lists every marker by thread;
   expect `CliRender@ RBX Main` (PreRender runs on RBX Main, outside any job). If no instance
   carries `SrvHB` or `CliHB`, the job split does not work in play: H1 versus H2 then rests on scope
   names and the `player = false` comparison only.
5. Server: **mp-disarm.luau**. Expect a `verdict` other than `STILL CAPTURING`.
6. Optional: IDLE again, to see the server back at about 16.7 ms (22.2 ms with Studio visible).
7. Server: **char-watch.luau**. Expect `armed:true`, the player's name, `startWhere:"hub"`.
8. Client: **mp-mark-client.luau** again, then Server: **mp-arm.luau** (watch, 0.15 s, 240 s), just
   before the measured command. The client markers last 300 s; resend them if the window would
   outlast that (two live copies only double the marks, which is harmless).
9. The measured command, for example `H("tLoad", {background = true})` at 56 as in Session 4, with
   its polls. mp-status (STOP false) may be sent between polls (it makes no LibMP call).
10. As soon as the measured window is over: **mp-status with `STOP = true`** once `pending` is null
    (a pending capture would be dropped). The profiler goes off now instead of at 240 s, and the
    buffers stay. Then **mp-read** with `K = 1` (then `K = 2`, `K = 3` if held), then **char-read**,
    then **mp-disarm**. Save every answer under `sessions/<S>/diag-*`.
11. If play stops anywhere before step 10's mp-disarm answered: rule R.

For the comparison the finding names (the real player left in the hub), the same order applies
around tLoad with `player = false`.

**The diag run's C174 is a reading for attribution, not the strike verdict.** The profiler is on
for the whole window, markers run every frame on both sides, and each capture runs inside one
server Heartbeat (1.1-1.3 ms in Edit for 4-5 MB; unmeasured in play). If `captureMs` in mp-status
is near 50 ms, that frame lands in C174's build band. Whether a diag run can count toward C174 is
the Game Master's call.

## How to read a stall (mp-read's answer)

1. **`stall.found`.** `true` means the picked frame lasts about the trigger's dt (within `tolMs`
   = max(30 ms, 20 % of dt)). `found:false` means the trigger frame is not in this capture
   (evicted, not yet published, or incomplete: see `unranked`). Do not attribute from its rows.
   `pick:"incomplete frame matching dt"` with `incomplete:true` means the only frame matching dt
   is flagged incomplete (see below); its CPU rows were read the same way, and the flag says so.
2. **`stall.jobs`** (longest first; the top 12 plus every marked instance, at most 24): each job
   instance (a Jobs-group timer named `<job>(<kind>;<DataModel>)`) on its thread in the stall
   frame, with `ms`, `at` (ms from the frame start) and `marks`. Every side's job shares one timer
   id (the play sessions registered only `;Game` job labels, apart from DefaultArbiter queues), so
   the name alone does not say whose job it is. **The longest instance's `marks` names the side:**
   `SrvHB`/`SrvSim` = the Server's job, `CliHB`/`CliSim` = the Client's.
3. An unmarked instance is neither Server nor Client: Edit's own, or another DataModel. In Edit,
   every capture showed a second `Heartbeat(Heartbeat;Game)` instance (Worker A, about 0.15 ms,
   with `RunService.Heartbeat` connections under it) that no Edit chunk marks, so the Studio
   process runs at least one more DataModel than Edit. Only a marked instance can be given a side.
4. The jobs that carry no markers (Replicator, streaming, physics jobs other than Simulation, the
   LuaGc, Write Marshalled ...) fall back to their scope names in `rows`, `deep` and `self`:
   `SlimReplicationService::onHeartbeatServer`/`onHeartbeatClient`, `Streaming Solver V2`,
   `Replicator StreamData` (server), `InstanceObjectManager` (probably client),
   `loadCharacterModel`/`loadCharacterScripts` (group Player, server), and render work or
   `Present`/`waitOnGpu` on RBX Main (the client's view). A stall in `Script_Unknown` under
   `delayedThreads`/`deferredThreads` is given its side only by the job instance that holds it.
5. `marksSeen` (`<mark>@<thread> x<n>`) proves which markers ran in the frame and on which thread.

## Chunk reference

### mp-arm.luau / mp-arm-test.luau (Server)

Edit only lines 4-7:

- `MODE`: `"watch"` (default) or `"test"`.
  - watch: capture 16 Heartbeats after a Heartbeat whose dt is at or over `THRESHOLD`.
  - test: trigger at Heartbeat 30 and capture 16 Heartbeats later (Heartbeat 46), whatever the
    frame times, then end.
- `THRESHOLD = 0.15` seconds (watch only).
- `MAX_SECONDS = 240`. The watcher disconnects itself after this long; a pending capture finishes
  first.
- `AUTO_RESTORE = true`. When the watcher ends (3 captures, 1 in test, 200 MB held, the timeout, an
  error, or mp-status STOP) it calls `EnableCapture(false)`, `EnableProfiler(false)` and
  `SetFrameLimit(256)` itself.

Fixed constants: `FRAMES_AFTER = 16`, `FRAME_LIMIT = 64` (while armed), `RESTORE_FRAME_LIMIT = 256`
(the limit prep left; there is no getter), `MAX_HELD_BYTES = 200 MB`, `MAX_STALLS_LOGGED = 50`.

What it does:

1. It refuses if `shared.R4MP` exists and is not disarmed (`R4MP ARM REFUSED: already armed ...`).
2. It requires LibMP and checks `Control:IsBackendReady()` (`R4MP ARM FAILED: ...` otherwise).
3. Prior state. **LibMP has no getter for "profiler enabled" or "capture active"** (the skill's API
   reference lists none; library 65537's `Control` has none either). The chunk infers it from two
   `CaptureToBufferSync` snapshots 10 Heartbeats apart: `off (no frames held)`, `capturing` (the
   last frame's absolute id moved), or `paused (frames held, not advancing)`.
4. **It refuses any prior state but `off` or `paused`** (`R4MP ARM REFUSED: prior profiler state
   reads <state>; disarm only disables, so it could not be put back. Nothing was changed.`), since
   the auto-restore and mp-disarm only ever disable.
5. `SetFrameLimit(64)`, `EnableProfiler(true)`, `EnableCapture(true)` (each returned `true` in
   Edit; that is success, not the prior state).
6. A `RunService.Heartbeat` connection (marker `R4MP_<side>HB` first, then the watcher) and a
   `RunService.PreSimulation` connection (marker `R4MP_<side>Sim`). Rules:
   - Every dt at or over THRESHOLD is logged, up to 50.
   - A trigger records `{at = os.clock(), dtMs, utcMs, hb}`. 16 Heartbeats later it calls
     `Control:CaptureToBufferSync()` and stores the buffer with `captureAt` and `captureMs`.
   - The first Heartbeat after a capture is logged with `self = true` and never triggers, because
     its dt carries the capture's own cost.
   - It stops after 3 captures (1 in test) or once the held buffers reach 200 MB.
7. Output:
   `{armed, tag:"r4mp-2", side, marks[2], mode, threshold, framesAfter, maxCaptures, maxSeconds, maxHeldBytes, autoRestore, libmp{library, dataFormat}, prior{getter:"none", inferred, before{min,max,lastAbs,len}, after{...}}, set{frameLimit:64, frameLimitOk, profiler, capture}, armedAt, armedUtcMs}`.

### mp-mark-client.luau (Client)

Constant `SECONDS = 300`. It refuses in a Server DataModel (`R4MP CLIENT MARKS REFUSED: not a
Client DataModel`). Otherwise it connects Heartbeat, PreSimulation and PreRender to zero-length
`R4MP_<side>HB/Sim/Render` scopes and disconnects them with `task.delay(SECONDS)`. No `shared`, no
require, no state, nothing written. It answers the side and the RunService flags it read, plus
`LocalPlayer`. In Edit it answered `side Edt (IsClient true IsServer false IsRunning false IsEdit
true) LocalPlayer Partydude896` (Team Create puts the collaborator in Edit's Players, so LocalPlayer
does not tell Edit from Client; IsEdit/IsRunning do).

### mp-status.luau (same DataModel as mp-arm)

Edit only `STOP` (line 3). `STOP = true` calls the watcher's `finish("stop")`: connections off,
the auto-restore runs (profiler off, limit 256), the buffers stay for mp-read. Send it only when
`pending` is null. Output:

`{tag, side, mode, threshold, stop, now, age, armedAt, armedUtcMs, connected, heartbeats, maxDtMs, maxDtAt, stallsLogged, stalls[<=20]{at, dtMs, hb, self}, pending{at, dtMs, left}?, captures[{k, at, dtMs, utcMs, hb, captureAt, captureMs, ok, len, held, err}], heldBytes, done, doneReason, doneAt, restored, err, disarmed, prior}`

`stop` reads `stopped now`, `already done (<reason>)`, or nothing when STOP is false. It answers
`R4MP none` if nothing was armed.

### mp-read.luau (same DataModel as mp-arm)

Edit only `K` (line 5): `1` (the default), `2` or `3` reads that capture alone; `nil` reads every
capture held, one JSON line each. Use one capture per chunk in play.

Other constants (normally left alone):

| Constant | Value | Meaning |
|---|---|---|
| `LIMIT` | 16000 | characters of JSON per capture; trimmed in steps past it, `trimmed` says how far (Edit answers were 11.5-14 KB with the job rows, untrimmed) |
| `STALL_TOP` | 30 | rows for the stall frame |
| `REF_TOP` | 15 | rows for the reference frame |
| `MAX_DEPTH` | 3 | depth limit for those rows |
| `DEEP_TOP` | 12 | rows deeper than MAX_DEPTH |
| `SELF_TOP` | 15 | self-time rows |
| `LONGEST_N` | 5 | frames in the longest list |
| `YIELD_SLICE` | 0.05 | `task.wait()` after every 50 ms of work |
| `BUDGET` | 32 | seconds for the whole chunk, then an error naming K |
| `IDLE` | `{Sleep = true}` | idle timers, left out of the ranked rows |
| `WINDOW_MARGIN_MS` | 500 | slack on the trigger window |
| `JOB_TOP` | 12 | job instances listed for the stall frame (4 for the reference), plus every marked one |
| `JOB_ROWS_MAX` | 24 | at most this many job rows |

Method, all from the skill:

1. It opens `Session.OpenFromBuffer(buf)` on the stored buffer, never live data.
2. Ticks become ms with `FetchGlobalDesc().TickToMsCpu`, or `TickToMsGpu` on the GPU thread.
3. Frames come from `GetFrameDesc` views, read at once.
4. **Only the last continuous segment is ranked.** The profiler keeps old frames while it is off,
   so a capture can begin with stale frames from an earlier arm, joined by a stitch (an absolute
   id jump). Incomplete and paused frames are counted, not ranked.
5. **The stall frame is the longest frame in this capture's trigger window**, not in the whole
   capture. The window is the frames that started at most `captureAt - at + dtMs + 500 ms` before
   the newest tick. Captures 2 and 3 still hold the frames of the stalls before them.
6. **`found`, `tolMs`, `unranked`, `incomplete`.** The pick must last within `tolMs` of the
   trigger's dt. `unranked` lists up to 5 in-window frames left out of the ranking, with `ms`,
   `inc` and `pa`. If the ranked pick misses, an in-window frame flagged incomplete (not paused)
   whose CPU length matches dt becomes the stall (`pick:"incomplete frame matching dt"`,
   `incomplete:true`). Reason: in Edit, every capture had incomplete frames mid-segment, in runs of
   four, each with 54 thread logs, 1,078-2,744 entries, sound CPU bounds and a degenerate GPU span
   (start = end, or one ~66 ms span over four frames). Ranking only complete frames could drop a
   stall frame for a GPU reason.
7. Job timers (`FetchTimerIdsByGroupNames("Jobs")` whose name holds `;`, 58 in Edit) and marker
   timers (`FindTimerIds("*R4MP_*")`) are resolved before any iteration; no session call is made
   while iterating.
8. Attribution is frame-local with full stack reconstruction: the skill's
   `iterateLogFullReconstruct`, one `LogIterator` with `SkipEvents` and `EmitThreadFrameEnd`,
   warmed up from the frame before. Only the target frame's portions are recorded. At each
   thread's frame end, every job instance on that thread gets the markers whose span lies inside
   its span.
9. Rows are summed by (thread, depth, timer). Self time is inclusive time minus the children's.
10. The iterator and the session are disposed on every path. Only `Fetch***` arrays are used, so
    there are no wrapped arrays to dispose.

Output, one line per capture:

```
{ k, rec{at, dtMs, utcMs, hb, captureAt, captureMs, len},
  tickToMsCpu, tickToMsGpu, jobTimers, markTimers,
  frames{min, max, n, segment{from, to, stale}, ranked, incomplete, paused, stitches, absMin, absMax, meanMs, medianMs},
  longest[5]{id, abs, ms},                         -- whole segment
  threads["<id>:<name>"...],
  utcSamples, utcLast{frameId, value},             -- one sample per capture, Unix seconds
  stall{ id, abs, cpuMs, pick ("window" | "segment (window empty)" | "incomplete frame matching dt"),
         found, incomplete?, tolMs, unranked[<=5]{id, abs, ms, inc?, pa?}, windowMs, inWindow,
         startBeforeNewestMs, startClockEst, lagEstMs, utc,
         rows[<=30]{th, tm, gr, d, ms, n},          -- inclusive, depth <= 3, idle excluded
         deep[<=12]{th, tm, gr, d, ms, n},          -- inclusive, depth > 3
         self[<=15]{th, tm, gr, ms},                -- exclusive, any depth, idle excluded
         depth0[]{th, ms, idle, busy},              -- per thread, sorted by busy
         jobs[<=24]{th, tm, ms, at, marks},         -- job instances, longest first
         jobInstances, marksSeen["<mark>@<thread> x<n>"], scopes, steps },
  ref{ id, abs, cpuMs, rows[<=15], depth0[], jobs[], jobInstances, marksSeen[], scopes, steps },   -- the median-length frame
  readMs, trimmed?, err? }
```

Frame ids: give both `id` and `abs` when naming a frame. Frame ids are per buffer and were
renumbered (to 1-256) after the limit changed; `abs` is stable.

`startClockEst` is late by the profiler's publish lag: frames reach the capture a few frames late.
That lag was 116-117 ms (about 7 frames at 60 Hz) in Edit, and `lagEstMs` gives it when the stall
is the trigger frame (`found:true` in watch mode). For the trigger frame itself,
`rec.at - rec.dtMs / 1000` is exact on the server's `os.clock`. char-watch uses the same clock in
the same DataModel. `rec.utcMs` maps it to the session logs' UTC.

### mp-disarm.luau (same DataModel; or Edit under rule R)

No constants. It does the following:

1. Disconnects the watcher (Heartbeat and PreSimulation).
2. Drops every buffer: the captures' `buf` become nil, `heldBytes = 0`, `disarmed = true`. The small
   record stays in `shared.R4MP`.
3. Calls `EnableCapture(false)`, `EnableProfiler(false)` and `SetFrameLimit(256)`. This is always
   "disable both", because there is no getter to restore anything else from; mp-arm refuses to arm
   over any other prior state.
4. Proves the result with two snapshots 10 Heartbeats apart.

Output:
`{tag, wasConnected, side, prior, autoRestored, droppedBuffers, droppedBytes, enableCapture, enableProfiler, frameLimit, after{a{min,max,lastAbs,len}, b{...}}, verdict, libmpMemUsed}`
(with `state:"R4MP none"` in place of the record fields when nothing was armed in this DataModel).

`verdict` reads `off (no frames held)`, `paused (frames held, not advancing)` or `STILL CAPTURING`.
`STILL CAPTURING` would be a failure: report it.

### char-watch.luau (Server) and char-read.luau

Unchanged from r4mp-1. Constants (normally left alone): `SECONDS = 300`, `PERIOD = 0.1`,
`GAP_LOG_MS = 250`. The arena geometry comes from the src-mirror and holds while ScalePreview is
true: `ARENA_ORIGIN = (0, 100, 1500)` (Config.luau:255), `SPACING = 1401` (Config.luau:1498),
`HALF = 700` studs on X and on Z, `LOBBY_ORIGIN = (0, 200, 0)` (Config.luau:252), `HUB_RADIUS = 600`.

What it records, for `Players:GetPlayers()[1]`:

- `CharacterAdded`, `CharacterRemoving` (and `PlayerRemoving`) as `{event, at = os.clock(), where}`.
  A CharacterAdded event's `where` is read before CharacterService.Spawn's PivotTo (CharacterService
  .luau:146-160), so it shows the spawn pad; the arena shows in the next `moves` row.
- A 0.1 s sampler of the character root's location, kept as changes only:
  `moves[{at, where, p = "x,y,z" rounded}]`. `where` is the arena folder's name
  (`Arena<slot>_<mode>`), or `hub`, `elsewhere`, `none` (no character) or `no root`.
  `workspace.Arenas`' children are Folders (MatchService.luau:821), which have no pivot, so a
  position is matched to a slot by the numbers above, and the slot to its folder by name.
- Sampler gaps of 250 ms or more as `gaps[{at, gapMs, where}]`. A long server frame shows as one,
  with the player's location at that moment.

It touches no character, writes nothing, and stops itself after 300 s or when the player leaves.
char-read: edit only `STOP` (line 3); `true` also stops the watcher. Output:
`{tag, player, armedAt, armedUtcMs, now, samples, maxGapMs, maxGapAt, startWhere, events[], moves[], gaps[], done, doneReason, doneAt, err}`.

## Edit retest of r4mp-2 (2026-11-30, 04:13-04:28 UTC)

Answers saved in `..\diag-test\out\`. Every chunk below was the file's text as listed above,
except the copies named (test variants differ only in their "Edit only" lines).

- **Baseline (read-only, before anything).** Profiler disabled and not advancing: frames
  14462-14717, abs 1003119-1003374, 9.6 MB, two snapshots equal; `GetMemUsed` 8464. RunService in
  Edit: IsEdit true, IsClient true, IsServer false, IsRunning false. X2: T14, lock
  `r4wa4-apply 1795568982`, ScalePreview true (04:13:10Z).
- **mp-mark-client (Edit).** `side Edt (IsClient true IsServer false IsRunning false IsEdit true)`.
- **Test arm** (mp-arm-test with THRESHOLD 0, copy `diag-test\t1-arm-test-th0.luau`).
  `side:"Edt"`, `prior.inferred:"paused (frames held, not advancing)"` (allowed by fix 2),
  `set{frameLimit:64, frameLimitOk:true, profiler:true, capture:true}`.
- **mp-status** (STOP false). Trigger hb 30, capture hb 46: 4.20 MB, 1.09 ms, `heldBytes` 4202344,
  `done:true`, `doneReason:"captures"`,
  `restored:"auto (captures): EnableCapture(false)=true EnableProfiler(false)=true SetFrameLimit(256)=true"`.
- **mp-read K=1** (untrimmed, read 100-108 ms). 64 frames (26 stale, 1 stitch), 30 ranked, 8
  incomplete, mean 16.62 ms. `jobTimers` 58, `markTimers` 3. Stall (test mode: just the longest
  in-window frame) id 88 / abs 1108274, 17.49 ms, `found:true`. `stall.jobs`:
  `Heartbeat(Heartbeat;Game)` Worker B 0.15 ms `marks:"EdtHB,EdtHB"` (mp-arm's and
  mp-mark-client's), `Heartbeat(Heartbeat;Game)` Worker A 0.12 ms unmarked, RenderJob, Replicator
  GC, Sound, Net PacketReceive and others, all unmarked. `marksSeen`:
  `EdtHB@ RBX Worker B x2`, `EdtRender@ RBX Main x1`. No `EdtSim` (PreSimulation does not fire in
  Edit). `ref.jobs` the same pattern (marked Worker B, unmarked Worker A).
- **Incomplete frames (read-only probe of the same buffer).** Frames 90-93 and 102-105 were
  incomplete, with 54 thread logs, 1,078-2,744 entries and 16.5-17.2 ms CPU each, and degenerate
  GPU spans. A copy of mp-read with `found` forced false (`diag-test\t2-read-force-fallback.luau`,
  smoke test only) took the fallback: `pick:"incomplete frame matching dt"`, `incomplete:true`, id
  104 / abs 1108290, 17.18 ms, 30 rows, 12 jobs, the same marks; 11,476 chars, 114 ms.
- **mp-disarm.** `verdict:"paused (frames held, not advancing)"`, `frameLimit:true`, one 4.2 MB
  buffer dropped, `libmpMemUsed` 8464.
- **Fix 2, the refusal, against a really capturing profiler.** With a 90 s watcher live (copy
  `diag-test\t3-arm-watch-90s.luau`; its own arm read `paused` and armed), the record was hidden
  from `shared.R4MP` and mp-arm.luau was sent verbatim: `R4MP ARM REFUSED: prior profiler state
  reads capturing; disarm only disables, so it could not be put back. Nothing was changed.` After
  the record was put back, the watcher was untouched (connected, not done, 2837 Heartbeats).
- **End-to-end** (the same 90 s watcher, defaults otherwise). A chunk ran `task.wait()` then a
  220.00 ms busy-wait inside `debug.profilebegin("R4DIAG_SyntheticStall")`.
  - The watcher logged dt 221.95 ms (hb 3348); the capture followed 16 Heartbeats later: 5.37 MB,
    1.32 ms, 64 frames, 0 stale, 4 incomplete.
  - mp-status with `STOP = true`: `stop:"stopped now"`, `restored:"auto (stop): ...
    SetFrameLimit(256)=true"`, buffer held.
  - mp-read K=1: stall id 3419 / abs 1138473, `cpuMs` 221.23, `pick:"window"`, `found:true`
    (`tolMs` 44.39), `unranked:[]`, `lagEstMs` 117.13, 9 frames before the newest (3428).
  - **`stall.jobs[1]`: `Heartbeat(Heartbeat;Game)`, RBX Worker B, at 0.26 ms, 220.24 ms,
    `marks:"EdtHB"`.** The second and third Heartbeat instances (Worker A, 0.17 and 0.02 ms) were
    unmarked. Deep: `Heartbeat` d4 > `delayedThreads` d5 > `Script_Unknown` d6 >
    `::R4DIAG_SyntheticStall` d7 220.00 ms; self 220.00 ms on Worker B; every other thread busy at
    most 1.21 ms. Reference: id 3373 / abs 1138427, 16.62 ms, its Heartbeat marked `EdtHB` on
    Worker C. Read 129.6 ms, untrimmed.
  - mp-disarm: `verdict:"paused (frames held, not advancing)"`, last abs 1139170 (the frame at the
    STOP), 5.37 MB dropped, `libmpMemUsed` 8464.
- **Rule R's path.** After `shared.R4MP` was cleared in Edit, mp-disarm answered `state:"R4MP
  none"`, `verdict:"paused (frames held, not advancing)"`, `frameLimit:true`.
- **The profiler at the end:** disabled and not capturing (two snapshots, last abs 1139170 both),
  frame limit 256, 256 frames held (6.9 MB), `GetMemUsed` 8464. That is the state found at the
  start (disabled, paused, limit 256 as prep left it); only the held frames are newer (no
  documented call clears them).
- **The place afterwards.** X2: `place 163/100518707 = T14 | VoxelTest.DevPlayLock=r4wa4-apply
  1795568982 (held here: r4wa4-apply 1795568982) | ... ScalePreview=true | staged 0 | lib
  r4wa-apply-lib-2 | last: nil | UTC 2026-11-30T04:28:28Z`. Studio in Edit; the console shows only
  the three earlier harness lines. `shared.R4MP`, `shared.R4MP_hold` and `shared.R4CW` are nil in
  the Edit VM. Nothing was written, saved or published; no game module was required; ShowUI was
  never called. The Edit client-marker connections expired by themselves after 300 s.

The r4mp-1 Edit results (prep, 03:3x-03:49 UTC) still hold for the unchanged parts: the probe
(first require 1764.8 ms; Library and DataFormat 65537; backend ready), the thread list (GPU, RBX
Main, RBX Worker A-P, HttpClientHandler x4, WorkerThreadTaskFactory x8, CacheableContentProvider
x8, RBX IO, RBX IoEvLoop 0 x2, HttpClient, HttpThreadPool, DeferredEphemeral TimerThread,
RbxStorage::Cleanup, FMOD), Lua and job work on the worker threads under
`Thread (FG) > TS::ArbiterStep > <Job>(<kind>;<DataModel>) > TS::JobStep`, the timeout and
already-armed refusals, and char-watch arming on the Team Create collaborator in Edit (no
character; its events and arena matching cannot be exercised in Edit).

## Limits

- **Frames per capture.** The frame limit is 64 while armed (about 1.4 s at 45 Hz, 1.1 s at 60 Hz).
  A capture holds about 9 frames after the stall (16 Heartbeats minus the ~7-frame publish lag)
  and about 55 before it. The skill says fewer frames may fit the profiler's buffers; `found` and
  `unranked` say when the stall is not there.
- **Captures.** At most 3 per arm (1 in test), and none after the held buffers reach 200 MB. In
  Edit a 64-frame buffer was 4.2-5.4 MB; in play it will be larger (more scopes, two DataModels).
  They live in server Luau memory until mp-disarm.
- **Output size.** At most 16,000 characters per capture; Edit's were 11.5-14 KB untrimmed. K = nil
  returns one line per capture.
- **Read time.** 100-130 ms per capture in Edit (3,100-5,000 steps per frame). In play it is
  unknown: it yields every 50 ms of work and gives up at 32 s.
- **Watcher lifetimes.** mp-arm: 240 s (or STOP), 3 captures, a 50-entry stall log. mp-mark-client:
  300 s. char-watch: 300 s, 200 moves, 100 gaps.
- **Stall pick.** The 500 ms window margin assumes the trigger frame is the stall. A stall that ends
  more than about 1 s before the capture falls outside the window; the read then falls back to the
  segment's longest frame and says so in `pick` (and `found` checks it).

## Not tested, and open doubts

1. **Nothing has run in a play session.** Untested there: `require("@rbx/LibMP")` in the Server,
   the watcher, the capture, the markers, and whether connections and `shared` survive between
   execute_luau calls in the Server and Client DataModels. mp-mark-client plus mp-arm-test plus
   mp-read is the proof step (session order steps 1-4). Whether the first require (1.8 s in Edit)
   blocks the server's frame is unknown.
2. **The side split in play rests on the markers landing inside each side's job instance.** In
   Edit the Heartbeat marker sat inside its own `Heartbeat(Heartbeat;Game)` instance, and the
   stall's job instance carried it. PreSimulation never fires in Edit, so the Sim markers are
   untested. If a Client and a Server job instance ever run nested or interleaved on one thread,
   a marker could fall inside both; read `marksSeen` and `at` with the jobs rows.
3. **Unmarked instances are not "Edit's".** Edit already showed a second, unmarked
   `Heartbeat(Heartbeat;Game)` instance from another DataModel in the process. In play, unmarked
   means "neither Srv nor Cli". The markers cover only Heartbeat and Simulation jobs (and PreRender
   on RBX Main); a stall in a Replicator, streaming or other job is given a side only by scope
   names and by the `player = false` comparison.
4. **The side flags are read, not proven, in play.** The Client is expected to read IsEdit false
   and IsRunning true (side `Cli`); every answer prints the flags so a wrong side shows at once.
5. **No script names.** Game Luau shows as `Script_Unknown` / `$Script` under `delayedThreads` /
   `deferredThreads` (the skill's stated limitation; the VoxelWars source has no
   `debug.profilebegin`). A game script's stall is named only by the job instance that holds it.
6. **The probe changes what it measures.** The profiler runs for the whole window, the markers run
   every frame on both sides, and each capture runs inside one server Heartbeat (1.1-1.3 ms in
   Edit; unknown in play). The run is not Session 4's.
7. **"paused" covers two states.** The snapshot method cannot tell "profiler disabled with frames
   held" from "profiler enabled, capture paused". Disarm leaves it disabled, which is the state prep
   left. If someone had the profiler enabled and paused, it ends disabled.
8. **Incomplete frames.** What sets `IsIncomplete` is not documented in the skill; in Edit it came
   with degenerate GPU spans and complete CPU logs. The fallback that reads an incomplete frame
   matching dt is marked `incomplete:true`; treat its rows with that caveat.
9. **Held frames and the frame limit.** Disarm leaves the profiler holding its last 256 frames (the
   first prep start held 0; no documented call clears them; `ResetSlot` is undocumented and was not
   used). The frame limit cannot be read; it is set to 64 while armed and back to 256 (prep's value)
   afterwards. Changing it clears the counter history (the skill), which these chunks do not use.
10. **The finding's own 69 s location reading is in doubt.** STREAM-1401's `at` then was
    `3, 210.75, 72`, the hub spawn pad by the src-mirror (LobbyOrigin (0, 200, 0); SpawnPad
    SpawnLocation at (0, 207.6, 76), MetaConfig.luau:3182), while arena slot 0's centre is
    (0, 100, 1500). His client still held Arena0's parts, but he had respawned in the hub. So run
    1's stall matches a hub respawn, not a 2,400-part stream-in; both runs match a real-player
    LoadCharacter. Look for `loadCharacterModel` / `loadCharacterScripts` in the stall rows;
    tLoad with `player = false` decides whether it is his character at all. char-watch's `moves`
    will settle the location.
11. **The arena match is only as good as Config's numbers.** With Scale off (900 spacing), or after a
    Config change, ARENA_ORIGIN/SPACING must be edited.
12. **A stall that does not make one long profiler frame.** The pick assumes the server's long
    Heartbeat gap is one long Studio frame (true in Edit: 221.95 ms dt, 221.23 ms frame). If the
    server's gap were spread over several normal Studio frames, `found` reads false with nothing in
    `unranked`; then the stall is not a frame-level stall of the process, which itself argues
    away from H1.
