# VoxelWars Release 4 Wave A, A2b + A4: the Studio run sheet after the apply

Written offline by the completeness critic (`ROOT4\reports\critic.md`). No Studio call was made to write it. It starts
where `ROOT4\apply-plan.md` section 2 ends: W14 has answered `place 163/100518707 = T14`, the lock is held as
`r4wa4-apply <os.time>`, ScalePreview is nil and there are no AgentHelpers. It replaces apply-plan.md section 5 and
contract.md section 11 for the sessions. The apply calls, their expected lines, the undo table and the gates stay in
apply-plan.md sections 0-4, 6 and 7.

Before the apply (apply-plan.md section 0), treat step 4's read-only require probe as required, not optional
(integrate-r2 #1): it must read `require probe: true true` before 00-lib-p1 is sent. Lib-2's load path has never run
in Studio. A failed probe means stop and report; nothing is written.

- ROOT4 = `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r4wa4`
- SCRATCH = `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad`
- REPO = `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox`
- The place: VoxelWars, game 10773531246, place 102398406188704. The studio id was 43697cd7-1b65-4c63-a916-b959bd245ebe.
  Run `list_roblox_studios` after every play start and stop, because a Team Create drop changes the id and can lose the
  last edits.

States: T14 = 163 / 100518707 (Scale off, publish-safe), TFS = 163 / 1648978288 (T14 with Wave A's master line on). No
other state name is used here.

## Legend and rules

- **[GATE]**: a hard gate. If it fails, the run stops before SS. Apply the strike rule below, then the stop path
  (section 11).
- **[FRAME]**: a session precondition. If it fails, the session is **void**. That is not a strike: stop the session,
  wake nothing (no input to any window, no display wake), and rerun the session later.
- **[RECORD]**: a reading for the board only.
- One harness command at a time. Between commands the player stays in the hub unless a step says otherwise. No match
  may be open when a mark or a tLoad starts, since each one refuses otherwise.
- Never require a game module in a Server or Client chunk.
- Never write the lock (`ServerStorage.VoxelTest.DevPlayLock`), and tell every agent (the computer-player too) that it
  is held as `r4wa4-apply` and must be neither set nor cleared.
- A foreign lock, a play session you did not start, or an id you cannot account for: stop and report.
- **A failing check:** read its evidence, then rerun it once in the same good session.
  - The rerun passes: record both readings and go on.
  - It fails again: that is one failed check of its feature. Apply the strike rule.
  - A `CONTROL BROKEN`, "control not run" or harness error is neither a pass nor a strike. It is a harness fault: stop,
    and fix it offline.
- **BotHarness keeps a pass.** BotHarness.luau:3082-3085 keeps a check's earlier pass for the whole session. A repeated
  `check` answers `pass = true` with evidence that starts `kept earlier pass; re-run now: ...`. Judge every repeated
  check by the text after `re-run now:`, never by its `pass` field. This matters for C174 at 60, and for any rerun.
- **The strike rule** (the plan, "How it runs"): two failed checks after a fix, and that feature ships switched off.

  | Feature | Its checks | Its own switch line (Config) | Generated off call |
  |---|---|---|---|
  | Wave A queue and bots (A2) | C172, C16/C17/C128 with Scale on, R42's queue timings | `Scale.Queue.Enabled` (:1473), `Scale.Bots.Enabled` (:1490) | none (these lines are `\t\t\tEnabled = true,`, one of 13 identical lines, so an off call needs a block anchor) |
  | A2b, waiting from Training | C175, C63 (A2b branch), N4, C120 on, C94-C103 and C70 on, R42's Training items | `TrainWhileQueued = true,` (:1479, unique) | none |
  | A3, spacing 1401 | STREAM-1401, C124's Arena1 reads | `Scale.Arenas.Enabled` (:1497, not unique) | none |
  | A4, the build budget | C174's build and close bands, C176, C124's paced dress and close, C19, C69 | `Enabled = true, -- A4's own switch: ...` (:1505, unique) | none (review-publish-r2 #3 gives the EB code) |
  | All of Wave A | C174's p95, C170, C171 | the master line (:1465) | ES; or simply no SS |

  - This run is the first Studio run of every A2b and A4 check. A first failed check (one rerun included) stops the run
    before SS. The place stays T14, Scale off. The fix is a new prep round.
  - After that fix, two failed checks of the same feature mean that feature ships switched off: its own line goes false
    through a generated, replayed one-line call in that round, never by hand.
  - C174's build band already failed once (13a.3 AFTER_56, 733 ms), and A4 is its fix. So a C174 build-band or
    close-band fail here, confirmed by its rerun, means A4 has failed twice after its fix.
    - A4 switched off brings back S6's build frames (935 ms baseline), so C174 cannot pass and the master stays off.
    - Shipping Wave A anyway, judged "no worse than the S6 baseline", is the Game Master's decision on the bands
      (contract D1). Write it on the board; the sheet does not make it.

## Chunks and calls used below

- `H(c, a)`, Server chunk: `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<c>", <a>)`. Every
  answer is JSON.
- `Run(c, a)`, Client chunk: `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.TrainingProbe.Run:Invoke("<c>", <a>)`.
- `WP(c, a)`, Client chunk: `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.WorldProbe.Run:Invoke("<c>", <a>)`.
- `ev <id>`: `H("clientEvidence", {id = "<id>", json = <the JSON the client call returned>})`.
- `ATTR(n)`, Server chunk: `return game:GetService("ServerStorage").VoxelTest:GetAttribute("<n>")`.
- `ARENAS`, Server chunk: `local a = workspace:FindFirstChild("Arenas") return if a then #a:GetChildren() else -1`.
- `IDLE`, Server chunk (Wave A's R11):
  ```lua
  local RunService = game:GetService("RunService"); local frames = {}; for i = 1, 120 do frames[i] = RunService.Heartbeat:Wait() end; table.sort(frames); local sum = 0; for _, dt in frames do sum += dt end; return string.format("idle mean %.2f ms p95 %.2f ms worst %.2f ms", sum / #frames * 1000, frames[math.ceil(0.95 * #frames)] * 1000, frames[#frames] * 1000)
  ```
  - Go: mean at most 20 ms (expect about 16.7 ms, p95 at most about 18.2 ms).
  - Over 20 ms means the server is throttled: the session is void. Stop it and wake nothing.
- `RENDER`, Client chunk, for the sessions that use real input:
  ```lua
  local RunService = game:GetService("RunService"); local n = 0; local c = RunService.RenderStepped:Connect(function() n += 1 end); task.wait(1); c:Disconnect(); local v = workspace.CurrentCamera.ViewportSize; return string.format("render %d in 1 s, viewport %dx%d", n, v.X, v.Y)
  ```
  - Go: render above 0 and the viewport not 1x1.
  - Otherwise the display has slept: the session is void. Ask Aiden to wake it; never ask for a Studio restart.
- `STREAM-1401`, Client chunk. It is Wave A's STREAM with a solid count and an outside count added.
  ```lua
  local HttpService = game:GetService("HttpService"); local out = { total = 0, arenas = {}, solid = {}, outside = 0 }; local inArenas = 0; local arenas = workspace:FindFirstChild("Arenas"); if arenas then for _, folder in arenas:GetChildren() do local n, s = 0, 0; for _, d in folder:GetDescendants() do if d:IsA("BasePart") then n += 1; if d.CanCollide then s += 1 end end end; out.arenas[folder.Name] = n; out.solid[folder.Name] = s; inArenas += n end end; for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then out.total += 1 end end; out.outside = out.total - inArenas; local character = game:GetService("Players").LocalPlayer.Character; local root = character and character.PrimaryPart; out.at = if root then tostring(root.Position) else "none"; return HttpService:JSONEncode(out)
  ```
- `PROPS`, Edit chunk, read-only. This is the plugin-side read the harness cannot make, because a game thread lacks
  PluginOrOpenCloud (LoadHarness:41-43, :267-268).
  ```lua
  return string.format("StreamingEnabled=%s StreamingTargetRadius=%d StreamingMinRadius=%d StreamOutBehavior=%s Gravity=%.1f", tostring(workspace.StreamingEnabled), workspace.StreamingTargetRadius, workspace.StreamingMinRadius, tostring(workspace.StreamOutBehavior), workspace.Gravity)
  ```
- `GAMECHECK`, run in PowerShell:
  `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leadproof\run4\gamecheck.ps1"`
  - That file is 1607 bytes, md5 bf5c55ef93527218e0b429f87afb10c0, and the same as the copy 13a used.
  - It prints `FOREGROUND: '<title>' pid <n> (<process>)`, `IDLE s: <n>`, and one `PROC` line for each game process.
  - Blocking: only a game in front. That is RobloxPlayerBeta, deadlock, OpenFront, Overwatch, valorant, tf_win64, hl2,
    javaw/Minecraft, Fortnite, or any process under a steamapps or Epic Games path.
  - Not blocking: a browser or a video in front (13a.1 ran with Opera playing a video), Claude, or Studio.
  - A game PROC with a window that is not in front: record it. IDLE is what judges then.
- `X2` = `X2-where.luau` (680 B, djb2 1544808995), Edit. It answers
  `place 163/<digest> = <state> | VoxelTest.DevPlayLock=r4wa4-apply <t> (held here: r4wa4-apply <t>) | GameplayPreview=nil LoopPreview=nil ExplosivesPreview=nil ScalePreview=<nil|true> | staged 0 | lib r4wa-apply-lib-2 | ...`.
  - `LIB MISSING`: follow apply-plan.md section 0 step 5 (00-lib-p1, 00-lib-p2, then X3-adopt), then send X2 again.
- `MIX60` = `{{mode = "BedWars", matches = 4, size = 8}, {mode = "SkyWars", matches = 2, size = 8}, {mode = "Duels", matches = 2, size = 2}, {mode = "TNTRun", matches = 2, size = 4}}`.
  That is 60 participants in 10 matches, Wave A's R16.

## The session frame (every play session, steps F1-F8)

- **F1** [Edit]: X2 names T14, with the ScalePreview the session needs and the r4wa4-apply lock. [GATE]
- **F2**: GAMECHECK shows no game in front. [FRAME]
- **F3**: `start_stop_play is_start: true`.
  - get_studio_state shows the Client and Server DataModels.
  - list_roblox_studios shows the same id (re-list it if it moved).
- **F4**: `H("ping", {})` reads ok true, templateReady true, players 1, activeBots 0. Repeat until templateReady.
- **F5**: IDLE, as above. [FRAME]
- **F6**: only in sessions 2, 2b and 7 (real input): Studio covered by another window, not minimised (ask 105; Studio
  in front runs at 45 Hz on the 180 Hz monitor and voids F5), then RENDER. [FRAME]
- **F7**, at the session's end: `get_console_output` shows none of the following. [GATE]
  - an error naming one of the fourteen scripts (Config, BuildBudget, VoxelService, MatchService, ArenaDecor,
    QueueService, TrainingService, TrainingHarness, LoadHarness, TrainingPanel, MetaUI, BotService, MetaHarness,
    WorldProbe);
  - a `[BuildBudget]` warning;
  - "a closed arena's build did not stop";
  - `[Match] failed to build`;
  - "Unable to cast value to Object".

  If the console tail is all VWDUMP lines, read `LogService:GetLogHistory()` instead, in a read-only Edit chunk.
- **F8**: `start_stop_play is_start: false`.
  - get_studio_state shows Edit; list_roblox_studios shows the id.
  - X2 names T14 with the same ScalePreview and lock. [GATE]
  - If X2 names another state, a drop lost an edit. Stop and report.

## 1. Edit, after the apply and before any session

1. **X2** reads `place 163/100518707 = T14 | VoxelTest.DevPlayLock=r4wa4-apply <t> ... | ... ScalePreview=nil | staged 0`. [GATE]
2. **The dump equals T14.** (If the apply stopped at Tk, use Tk wherever T14 appears in this step.) [GATE]
   - Copy `SCRATCH\vwdump-r4was6.luau` to `SCRATCH\vwdump-r4wa4t14.luau`, changing only line 3 to
     `local RUN = "GMr4wa4T14"`. `diff` must show that one line.
   - Run the copy through `execute_luau` (Edit). It answers `GMr4wa4T14 scripts=163 pages=... lines=...`.
   - Studio hangs while it prints (about 33 s at S6), so re-list the id afterwards.
   - `node SCRATCH\mirror_from_log.mjs GMr4wa4T14 ROOT4\dump-t14` answers `tags=... bad=0`, exit 0.
   - `node ROOT4\apply\compare-dump.mjs ROOT4\dump-t14 T14` exits 0 with
     `IDENTICAL: the dump is T14 (163/100518707) byte for byte`.
   - `node REPO\T-Interactive\tools\mirror\write-mirror.mjs ROOT4\dump-t14\manifest.json ROOT4\dump-t14\page-*.json --out REPO\T-Interactive\games\voxelwars\src-mirror --prune`
     answers `mirror: 163 file(s) written`.
   - `node REPO\T-Interactive\pipeline\foreman.mjs mirror-gate REPO\T-Interactive\games\voxelwars` answers
     `MIRROR GATE PASSED — 163 mirrored script(s)`, with totals clean, schema v4 b9bec3aff5c16421 and remote-audit
     29 handlers / 57 callers.
   - `diff -rq` against `ROOT4\apply\gate\T14\src-mirror` shows only the manifest's `at`.
   - The Game Master commits that mirror: BuildBudget.luau new, thirteen files changed.
   - Anything else (DIFFERENT, a finding, a dump that will not finish): no session. Go to section 11, "before SS".
3. **Script Analysis.** The MCP has no tool to read it (ROOT\reports\studio-apply.md:76), so this is Aiden's
   `studio_ui` step. Ask him, when he is at the machine, to open View > Script Analysis at T14 and read the fourteen
   scripts' rows.
   - Must show: no Error row in any of the fourteen. [GATE]
   - Warnings: record them for the next prep round (build-a4 #8, contract D8). They are not a gate, because a type
     warning does not stop a script.
   - If he is not available: record "Script Analysis not read (no MCP tool)" and go on. Each session's F7 console read
     is the stand-in: a parse or runtime error shows there at boot.
4. **PROPS** reads `StreamingEnabled=true StreamingTargetRadius=1024 StreamingMinRadius=64`, plus the
   StreamOutBehavior and Gravity it reports. [GATE]
   - The 1401 decision rests on the 1024 radius plus an arena's ~150 studs. Any other radius: stop and report.
   - The board takes this as the streaming row of every tLoad (the harness row carries only `note`).
   - It is also step 0 of C124 (session 6).
5. **X2** again, after the dump's hang: T14, ScalePreview nil, the lock held. [GATE]

## 2. Session 1 (T14-OFF): Scale off, as it ships on a rollback (ScalePreview nil)

Frame F1-F5. Every check here is a [GATE]. A fail here means the off path is not S6's, so T14 is not proven
publish-safe. The stop path is the full restore to T0 (section 11, "an off-path fail"), not staying at T14.

6. `ATTR("QueueMarks")` reads 0 and `ATTR("TrainMarks")` reads 0.
7. Off answers:
   - `H("t172Mark", {mark = "Queue9"})`, `H("t175Mark", {mark = "EnterQueued"})` and `H("t176Mark", {})` each answer
     `{ok = false, error = "switch off"}`.
   - `H("check", {id = "C172"})` reads 'QueueMarks 0 of 5; Queue9=switch off | ... | Fill=switch off'.
   - `H("check", {id = "C175"})` reads every mark "switch off".
   - `H("check", {id = "C176"})` reads "switch off: Config.Scale.Build (under the Scale master) is off in this session".
8. **C16** (Wave A's R8):
   - `H("setFill", {enabled = true, fillAfter = 3, realMinimums = true})` reads ok.
   - Client: `game:GetService("ReplicatedStorage").Remotes.Queue_Request:FireServer("Join", "Duels")`.
   - Within 15 s, `H("check", {id = "C16"})` reads pass, 'queue Duels match with 1 bot=<id> snapshot Bots=1 seen=true'
     (launch at about 7 s).
   - `H("ping", {})` reads activeBots 1. `H("stop", {})` reads ok with C16's matchId. `H("ping", {})` reads activeBots 0.
   - `H("setFill", {reset = true})` reads ok.
9. **C17**: `H("check", {id = "C17"})` reads pass (FILL_CASES 9/0, LAUNCH_CASES 10/0).
10. **C128**:
    - `H("t128Queue", {case = "default"})` reads ok, row.source "queue", row.botCount 3, row.inMatch true,
      row.launchedAfter about 10.
    - `H("t128Queue", {case = "race"})` reads the same, plus row.queueBotsMax 0.
    - `H("check", {id = "C128"})` reads pass.
11. **C120, off.** Run it as filed in REPO\T-Interactive\games\voxelwars\reports\v1\luau-scripter-polish-hub-statues.md:
    WorldProbe's Statues, StatuesPicker, StatueTrigger and StatueLabels; WorldHarness's wStandIns, wQueueWatch and
    wStatueServer; then `H("check", {id = "C120"})`.
    - It reads pass, "C120Client clean | C120Labels clean | C120Server clean | C120Queue clean".
    - His card reads "Finding players m:ss" (S6's want).
    - It ends with `H("wStandIns", {set = "remove"})`, which leaves no queue.
12. **C63, BASE branch.** Use the current filed sequence,
    REPO\T-Interactive\games\voxelwars\reports\v1\luau-scripter-polish-fixes1.md:201 (3.1 s between entries, t63Race
    before t63Place). Do not use slice2.md:271, whose 1.2 s waits and missing t63Race make C63 fail falsely.
    - Run the control first, as filed, so that BotHarness cannot keep a pass over it:
      - `H("tPatch", {names = {"queue", "cap", "rate"}})`, then the sequence, then `H("check", {id = "C63"})`. It
        must read pass false (the patched rules acting).
    - Then `H("tPatch", {})`, then the whole sequence again, then `H("check", {id = "C63"})`. It must read pass, with
      the BASE wants: entry refused while queued, and "Leave the queue first." seen.
13. **The panel, off.**
    - `H("t63Stage", {reset = false})`; wait 3.1 s; `Run("Enter")` reads entered true.
    - `Run("Panel")` reads tabs 5 and no queue field.
    - `Run("Leave")`; wait 1 s.
14. **The A4 off proof**:
    `H("tLoad", {mix = {{mode = "TNTRun", matches = 1, size = 4}}, seconds = 10, refill = false, player = false})`
    must read:
    - ok;
    - `build.paced = false` and `build.stats.begun = 0`;
    - closedAll true;
    - `arenas[1].clear = nil`;
    - `streaming.note` present;
    - `scale.ranWith = false`, `scale.spacing = 900`.
15. Recommended, not a gate (review-publish-r2 #2): IDLE, then C170 and C171 exactly as steps 51-52, with Scale off.
    Record them; Scale off is what CS and ES ship.
16. Frame end: F7, then F8 (X2: T14, ScalePreview nil).

## 3. P1S [Edit]

17. `P1S-scale-preview-on.luau` (389 B, djb2 2719522483) answers `OK ReplicatedStorage.ScalePreview now true | T14 ALL OK`. [GATE]
    - It refuses unless the place is T14 exactly, with the lock held and no AgentHelpers.
    - Never use a bare SetAttribute.

## 4. Session 2 (UI, apply-plan's D): C94-C103, then C70, before anything opens the Training panel

Run this as the first preview session. Use a new session, and keep Studio in front with the display awake: C94's
clicks and C102/C103's presses and wheel are real input (ui-motion.md:149-170; k3a-play.md:77 #2). Nothing in this
session may open the Training panel before step 21d. Once the panel has been opened, its Items page keeps the chest's
still icon mounted, and C94Client then fails with "close: icons left mounted 1" (ROOT2 review-publish-r2 #1;
ui-motion.md:184).

Frame F1-F6 (F1: ScalePreview true). Every check is a [GATE].

18. `H("check", {id = "C172"})` reads every mark 'not run: t172Mark { mark = ..., background = true }', none 'switch
    off'. That proves the preview took.
19. **C94 in the hub**, as filed in REPO\T-Interactive\games\voxelwars\reports\v1\luau-scripter-k3a-play.md:81 and
    luau-scripter-polish-ui-motion.md:65:
    - `Run("C94Client")`, then ev C94Client. This runs before Training.
    - `Run("C94LogStart")`.
    - Real clicks (`user_mouse_input`) on the 7 HUD openers (Upgrades, Crates, Classes, Play/ModePicker, Locker, Index,
      Shop) and on each TitleBar.CloseButton. Never click a BuyButton.
    - `Run("C94Clicks")`, then ev C94Clicks (22 log rows).
20. **C95-C103 in the hub**, as filed in luau-scripter-polish-ui-motion.md (:65-72 for C94-C101; :151-170 for C102 and
    C103), each with its control first as filed.
    - C102: five strips, real presses.
    - C103: the Locker strip, `Run("UiSlow", 30)`, two real wheel notches, then `Run("UiSlow", 1)`.
    - C101Idle runs after C101.
21. **C94Menus in Training**:
    - a. `H("t63Stage", {reset = false})`; wait 3.1 s; `Run("Enter")` reads entered true.
    - b. `Run("Panel")` reads tabs 6, with Play after Dummies (A2b's tab).
    - c. `Run("C94Menus")`, then ev C94Menus.
    - d. `H("check", {id = "C94"})` reads pass, "C94Clicks clean | C94Client clean | C94Menus clean". Then
      `H("check", {id = "<C95..C103>"})` for each: pass.
22. **C70, in Training, after C94-C103** (fixes1.md:199 points to slice2.md:278):
    - `Run("C70Panel")`, ev; `Run("C70Clips")`, ev; `Run("C70Sounds")`, ev (it plays every AudioMix.AllRows row, 111
      at T14); `Run("C70Hud")`, ev.
    - `Run("Open", false)`.
    - `H("check", {id = "C70"})` reads pass with failed=[] and sounds 111/111; unloaded is a [RECORD] (only Loop rows,
      which Preload skips, are expected there). The Play tab's actions (Queue_<id>, LeaveQueue) avoid C70's counted
      prefixes. (GM ruling 2026-11-30, run-sheet-s2b.md: the old want "unloaded 0 and sounds 31/31" dated from slice 2.)
23. `Run("Leave")`. Frame end: F7, then F8 (X2: T14, ScalePreview true).

Session 2 (2026-11-30) passed C94, C97-C101, C103 and C70 and left C95, C96 and C102: they run in section 4b,
`ROOT4\run-sheet-s2b.md`, as their own session before session 3.

## 5. Session 3 (TRAIN, apply-plan's E): A2b with Scale on

Frame F1-F5. The player is in the hub, no match is open, and no tPatch is set. Every check is a [GATE].

24. **C120, on.** Run it as in step 11. It reads pass. His card reads A2b's copy,
    "Next <Mode> in m:ss - practise while you wait" or "Waiting for <Mode> - practise while you wait" (WorldProbe's
    CARD_TRAINING). It ends with `wStandIns {set = "remove"}`.
25. `H("check", {id = "C175"})` reads every mark "not run: t175Mark { mark = '<m>', background = true }", none "switch
    off". `ATTR("TrainMarks")` reads 0.
26. **C175**, in the foreground, one mark at a time, about 25-40 s each:
    - `H("t175Mark", {mark = "EnterQueued"})`, then `{mark = "QueueFromTraining"}`, then `{mark = "EnterLoading"}`.
    - Each reads ok, pass true, controlFailed true.
    - Real evidence: "pass: entered true, queued in Training true, trial <Class>, then Duels at ~4.3 s (within 8: true)
      ..., closed true, arena gone true, left [] ...". The "arena gone" read now waits for the paced clear.
    - EnterLoading also reads "Training past starting at ~6 s", then Duels at that time or later.
    - Controls read "fail: ... today's rule true". QueueFromTraining's control reads "then Training at nil s".
    - If a call does not return, poll `H("check", {id = "C175"})` every 10 s until the mark stops reading "running".
27. `H("check", {id = "C175"})` reads pass, "TrainMarks 3 of 3; EnterQueued=pass | QueueFromTraining=pass |
    EnterLoading=pass".
28. **C63, A2b branch**, the fixes1.md:201 sequence, with the control first:
    - `H("tPatch", {names = {"queue", "cap", "rate"}})`, the sequence, then `H("check", {id = "C63"})`. It reads pass
      false, by cap and rate (A2b build ISSUES #5).
    - `H("tPatch", {})`, the sequence again, then `H("check", {id = "C63"})`. It reads pass: let in while queued
      (modeWhileQueued "Training").
    - Its t63Race also proves that the Training cap still counts an entry in the same frame, under A4's pacing.
29. **N4**, A2b's client half (ROOT2 contract section 10 N4, as review-publish-r2 #1 placed it). It uses the real
    remotes, with one snapshot (1.5 s) between presses, and it runs last because it ends in a match.
    - `H("t63Stage", {reset = false})`; wait 3.1 s; `Run("Enter")` reads entered true.
    - `Run("Panel")` reads tabs 6, queue {shown = false}.
    - `Run("Open", true)`; `Run("Tab", "Play")`; `Run("PressPanel", "Queue_Duels")`.
    - `Run("Panel")` reads queue {shown = true, text "Next Duels in 0:1x - practise while you wait"}.
    - `Run("PressPanel", "LeaveQueue")`; `Run("Panel")` reads queue.shown false, and Mode is still "Training".
    - `Run("PressPanel", "Queue_Duels")`.
    - Within 15 s, Mode is "Duels" (Studio's solo minimum and fill: one bot). His Training arena is closed, and
      TrainingClass and TrainingAttacker are nil.
    - Then `H("stop", {})`, and `ARENAS` reads 0 within 3 s.
30. Frame end: F7, then F8.

## 6. Session 4 (LOAD, apply-plan's B): C172, C176, C174 at 56 and 60, STREAM at 1401

Frame F1-F5.

31. `H("check", {id = "C172"})` reads every mark "not run ...", none "switch off". `ATTR("QueueMarks")` reads 0.
32. **C172, the foreground form** (review-publish-r2 #2 of A2b: only the foreground return carries the launches and
    "first wave"). Each mark is about 30-40 s and reads ok, pass true, controlFailed true. [GATE]
    - `H("t172Mark", {mark = "Queue9"})`:
      - Real: 9 of 9, launches [~4.25 s 8+0, ~8.25 s 1+3].
      - Control: 8 of 9, [~4.25 s 8+0].
    - `H("t172Mark", {mark = "Queue17"})`:
      - Real: "first wave 2 full (want 2)", [4.25 8+0, 4.25 8+0, ~8.25 1+3].
      - Control: "first wave 1 full", 16 of 17.
    - `H("t172Mark", {mark = "Queue23"})`:
      - Real: 23 of 23, "first wave 2 full", [4.25 8+0, 4.25 8+0, 4.25 7+0].
      - Control: 16 of 23.
    - `H("t172Mark", {mark = "DuelsOdd"})`:
      - Real: 3 of 3, "odd one at about 8.25 s with a bot true".
      - Control: 2 of 3, [~4.25 s 2+0].
    - `H("t172Mark", {mark = "Fill"})`:
      - Control: 'control fail: hubSeats 0 (want 1), reserve 3 (want 1), needed 2 (want 2), open 3 (want 3)'.
      - Real: 'real pass: hubSeats 1, reserve 1, needed 2, open 3'.
    - Any CONTROL BROKEN is a harness fault, not a pass.
33. `H("check", {id = "C172"})` reads pass, 'QueueMarks 5 of 5; Queue9=pass | Queue17=pass | Queue23=pass |
    DuelsOdd=pass | Fill=pass'. [GATE]
34. get_console_output shows no FireClient or "Unable to cast value to Object" line (Wave A's R28). [GATE]
35. **C176.**
    - `H("check", {id = "C176"})` reads "not run: t176Mark { background = true }, then check C176".
    - `H("t176Mark", {})`, in the foreground (about 15-30 s), reads pass true, controlFailed true. [GATE]
    - The control's evidence: "control fail: paced false, closed while Loading, ... clearing false, probe in slot 0
      (closed slot 0, taken true), Start returned a match, then Ended, ... today's rule true". Or "Start returned nil,
      then Closed" with "failed to build" among its warnings: that is today's rule too.
    - The real run's evidence: "real pass: paced true, closed while Loading, listed after the close false, clearing
      true, probe in slot 1 (closed slot 0, taken false), Start returned nil, then Closed, cleared true, blocks left 0,
      warnings 0 [], today's rule false".
    - Then `H("check", {id = "C176"})` reads pass. [GATE]
36. IDLE. [FRAME]
37. **C174's control at 56**: `H("tLoad", {control = true, seconds = 30, background = true})` reads ok, running true,
    participants 56, matches 9, control true.
    - Poll `H("tLoad", {read = true, control = true})` every 15 s until it stops reading running.
    - It must read ok with no error, `build.paced = false`, `heartbeat.buildWorstMs` over 50, and
      `scale {ranWith = true, spacing = 1401}`. If not, C174 will read CONTROL BROKEN: a harness fault.
38. **C174 at 56**: `H("tLoad", {background = true})` (the default mix, 120 s) reads ok, running true,
    participants 56, matches 9, seconds 120, control false.
39. **STREAM-1401**, 45-60 s after step 38, while the player is in his match (`out.at` inside his arena).
    - His own arena folder holds his map.
    - Every other `Arenas` child reads `solid` 0 and at most 160 parts. That is backdrop decor only (PartsPerArena,
      every decor part non-solid), which the Game Master accepted at 1401.
    - Record `outside` (the hub and bodies streamed in): at 1500 studs on Z, the hub should be out of range.
    - A neighbour with solid parts above 0 fails A3's premise. [GATE, A3]
40. Poll `H("tLoad", {read = true})` every 15 s until it stops reading running. It must show: [RECORD; the bands are
    judged in step 41]
    - ok with no error; closedAll true; backInHub true;
    - planned {participants = 56, matches = 9}; ceiling {saved = 16, run = 63};
    - scale {ranWith = true, spacing = 1401};
    - streaming with `note` (and `enabled` true where it reads);
    - participants.peakInPlay at least 50; shortfalls 0; builds.failed 0; bots.after 0;
    - parts.after about equal to parts.before;
    - build {paced = true, control = false, budgetMs = 4, enabled = true};
    - heartbeat {p95Hz, buildFrames, buildWorstMs, closeFrames, closeWorstMs}.

    File heartbeat, memoryMb, parts, the arena rows, `phases`, `pacedStarts`, `pacedClears`, `build.stats`,
    lobbySnapshot and fallTick as AFTER_56 (T14).
41. `H("check", {id = "C174"})`, read right after step 40, reads pass true. [GATE]
    - Its evidence contains "scale true spacing 1401; in play <n, at least 50>; ... failed=[]", "A4: paced true budget 4
      ms" and "control failed the build band as it should (build worst <ms over 50> ...)".
    - A band within about 5 ms of its limit is inconclusive: run steps 38 and 40-41 once more.
    - **p95 alone fails** (contract D1): rerun once at the default budget (steps 36, 38, 40, 41).
      - If it fails again, the place stops before SS.
      - For the board only, you may then run `H("tLoad", {background = true, budgetMs = 8})` and then `budgetMs = 12`,
        reading each with `H("tLoad", {read = true})` and recording it as a trial.
      - Never read `check C174` after a trial: BotHarness would keep its pass (review-publish-r2 #1 of A4). A trial is
        never C174. Any BudgetMs change is an offline Config row.
    - **The build or close band fails**: rerun once. If it fails again, record the arena rows' `job.maxRunMs` and
      `clear.maxRunMs`, which name the unit that would not split, then apply the strike rule (A4, its second fail
      after the fix).
42. IDLE. [FRAME]
43. **C174's control at 60**: `H("tLoad", {control = true, seconds = 30, background = true, mix = MIX60})` reads
    participants 60, matches 10.
    - Poll `H("tLoad", {read = true, control = true})`. It must read `build.paced = false` and a build worst over 50.
    - C174 pairs the last real reading with the last control of the same mix.
44. **C174 at 60**: `H("tLoad", {background = true, mix = MIX60})` reads participants 60, matches 10, seconds 120.
    - Take STREAM-1401 again 45-60 s in. [RECORD]
    - Poll the read as in step 40, but with planned {60, 10} and ceiling.run 67. File it as AFTER_60 (T14).
45. `H("check", {id = "C174"})`. If step 41 passed, BotHarness answers "kept earlier pass; re-run now: ...". Judge the
    text after `re-run now:`:
    - no error, closedAll, paced true, the control valid, no build frame over 50 ms, and no close frame over 50 ms
      (with at least one close). [GATE: A4's one-bounded-frame rule holds at any mix, and the place's Max Players is
      60]
    - p95 at 60: [RECORD]. It is the input to Aiden's A5 choice (keep 60 or set 50). The plan's band is at 50
      participants.
46. Frame end: F7, then F8.

## 7. Session 5 (RERUN, review-publish-r2 #2's B2): no load before it

Frame F1-F5. Every check is a [GATE].

47. **C16, on** (R36): exactly step 8 (launch at about 7 s with 1 bot), then `H("stop", {})` and
    `H("setFill", {reset = true})`.
48. **C17** (R37): `H("check", {id = "C17"})` reads pass (FILL 9/0, LAUNCH 10/0).
49. **C128** (R38): step 10's three calls (botCount 3, launchedAfter about 10, race queueBotsMax 0); check C128 reads
    pass.
50. IDLE, right before C170. [FRAME]
51. **C170** (R39): `H("t170Mark", {mark = "<m>", background = true})` for KnockBot, KnockPlayer, SprintHit, Immunity,
    Crit, Fall, SpawnSafe, Gravity and Refill, one at a time.
    - Poll `H("check", {id = "C170"})` every 10 s until the mark stops reading running.
    - Then `H("check", {id = "C170"})` reads pass, 'GameplayMarks 9 of 9'.
    - An Immunity fail with "control PASSED": read IDLE at once. Over 20 ms means it is the known false FAIL (frames
      over 20 ms, r3w1 fix3-tests #3). The session is void, and it is not a strike.
52. **C171** (R40), as in SCRATCH\r3w2\reports\tests.md:94 "Exact Studio sequence for the Game Master".
    - `C(cmd, arg)` = `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.Rewards._PlayAgainFired:Invoke("<cmd>", <arg>)`.
    - `ATTR("LoopMarks")` reads 0.
    - `H("t171Mark", {mark = "Upgrades"})` reads pass and controlFailed.
    - `H("t171Mark", {mark = "Tiers", background = true})`, polling check C171.
    - `H("t171Mark", {mark = "Tnt"})` reads pass and controlFailed.
    - The PlayAgain control:
      - `C("clear")`; `C("break", true)`;
      - `H("t171PlayAgain", {step = "start", control = true})`;
      - the Client poll-and-press chunk;
      - wait closesIn + 3 s;
      - `C("state")` = S; `H("clientEvidence", {id = "C171PlayAgain", json = S})`;
      - `H("t171PlayAgain", {step = "check", control = true})` reads controlFailed true;
      - `C("break", false)`.
    - The PlayAgain real run is the same with control = false. It reads pass and controlFailed, with one Join BedWars
      (inMatch false, queued false).
    - `H("check", {id = "C171"})` reads pass, 'LoopMarks 4 of 4; needs Upgrades, Tiers, PlayAgain, Tnt'.
53. Frame end: F7, then F8.

## 8. Session 6 (ARENA, apply-plan's F, or F and F2): C124 on A4's paced dress and close at 1401

Frame F1-F5. Every check is a [GATE].

54. Run steps 0-12 of REPO\T-Interactive\games\voxelwars\architecture-arenas.md:804-834 as filed. That is REVISION 2's
    PLAY-TEST WALKTHROUGH (:779-842), which supersedes revision 1's copy at :1782-1843.
    - Step 0 is step 4's PROPS.
    - Step 4's `Arena1_Duels` is the 1401 neighbour.
    - Step 8 enters Training by the gate, or with `H("t124Start", {mode = "Training"})`.
    - The screen captures are evidence, not marks.
55. Step 11 is the regression list (architecture-arenas.md:643-648), with ScalePreview true:
    - BotHarness C07-C10, C12, C13-C15 and C19;
    - MetaHarness C34 and C38;
    - TrainingHarness C69 and C72;
    - the town suite C115-C123.

    It may run in its own new session F2, framed as this one, right after it.
    - **C19**: read `H("check", {id = "C19"})` only after `H("reset", {})` has returned and a second has passed. A C19
      that fails on `harnessArenasLeft` alone is read once more at the filed bound (EndScreenTime + 2 s;
      architecture.md:790) before it counts.
    - **C69**: a fail only on `arenas` (left or released 0 -> 1), with matches, trainingArenas, bots and identities
      equal, is the fixed 0.3 s wait meeting a paced clear (contract D9). Record it and run C69 once more in full. A
      second such fail is an A4 finding (strike rule).
56. Step 12 reads ArenaMarks 9 (`ATTR("ArenaMarks")`), and `H("check", {id = "C124"})` reads pass.
    - None of the abort lines of :836-842 may appear.
    - No `[BuildBudget]` warning and no "a closed arena's build did not stop" in the console.
    - Record t124Close's line ("Decor left 0, dressed 0, live <n> vs fresh <n>"): it is the counter proof (D3).
57. Frame end: F7, then F8.

## 9. Session 7 (PLAY): the computer-player's real-input test

58. [Edit] AgentHelpers:
    - `node REPO\scripts\build-install.mjs --out SCRATCH\r4wa4-install.luau`, then run it through `execute_luau`
      (Edit). It answers "AgentHelpers installed: GameStateBridge ...".
    - ServerStorage.AgentHelpers holds both modules.
    - X2 now names no T state, since the helpers are scripts. That is expected until step 63.
59. Frame F2-F6. F1 is replaced by step 58's read.
60. The computer-player plays with real input only (character_navigation, user_keyboard_input, user_mouse_input,
    screen_capture). Its state comes from GameStateBridge (Server) and ClientUiQuery (Client). Tell it the lock is held
    as r4wa4-apply and must be neither set nor cleared, that no BuyButton is ever clicked, and that the round budget is
    30.
    - **a. Bed Wars from the hub, then Training while queued.** [GATE]
      - Walk to `Workspace.Map.TrainingYard.TrainingGate.GatePromptAnchor`, inside its prompt range.
      - Open the mode picker by a real click and click Bed Wars. The Bed Wars card reads "Waiting for Bed Wars -
        practise while you wait" or "Next Bed Wars in 0:0x - practise while you wait".
      - At once, press E at the gate: he is in Training. The TrainingHud queue card reads "Next Bed Wars in 0:0x -
        practise while you wait", with LEAVE QUEUE. `Run("Panel")` reads queue.shown true with that text.
      - [BOT] seats fill (3 at about 8 s).
      - At the launch (about 10 s from the join; up to TrainingHoldSeconds 10 s more if his Training was still
        starting), his Training closes and he is in an `Arena<n>_BedWars` with 3 bots.
      - Capture the load: he stands in the hub while the arena builds, then spawns. No frozen frame.
      - Play about 30 s, then press L. He is back in the hub. `ARENAS` and `H("ping", {})` activeBots fall back
        within a few seconds: the paced clear went.
    - **b. Duels, the same way.** [GATE]
      - From the gate, join Duels by a real click, then press E.
      - The queue card reads "Next Duels in 0:0x - practise while you wait" (or Waiting).
      - One [BOT]. Within about 15 s he is pulled into Duels, and his Training arena is gone.
      - Leave with L.
    - **c. Optional:** in Training, queue from the Play tab (QueueFromTraining by real input).
    - Evidence: a screen_capture of each state, H("ping", {}), GameStateBridge snapshots and the Run("Panel") reads.
    - It ends with "PLAY SESSION STOPPED: yes". If it does not, run `start_stop_play is_start: false`.
61. F7.
62. Stop, if it is not stopped already. get_studio_state shows Edit; list_roblox_studios shows the id.
63. [Edit] Run `REPO\scripts\Uninstall.luau`. ServerStorage.AgentHelpers is gone. Then X2 reads
    `place 163/100518707 = T14 | ... ScalePreview=true | staged 0`, with the lock held. [GATE]

## 10. The switch: ScalePreview off, SS, the dump equals TFS, mirror-gate, release

64. [Edit] `P0S-scale-preview-off.luau` (415 B, djb2 3537412377) answers
    `OK ReplicatedStorage.ScalePreview now nil | place 163/100518707 = T14`. [GATE]
65. **The board.** Every [GATE] from step 1 to step 63 passed with T14 readings.
    - 13a.1's BASELINE_56/60 stand as S6's baseline. 13a.3's S6 readings are history.
    - Record the deferrals with their numbers (contract section 10), and STREAM at 900, 1400 and 1401.
    - The Game Master says go. Nobody says "gates passed" before the board, the clean-up and the preflight: Aiden may
      press Alt+P on that phrase.
66. [Edit] `SS-scale-on.luau` (1590 B, djb2 3869883424) answers [GATE]:
    `OK scaleon build Config from 1 hunks: 104465/2041854928/3135 | SS scaleon Config: WRITTEN ReplicatedStorage.Shared.Config (ModuleScript) T14 104466/861120155 -> 104465/2041854928/3135 line1=--!strict last=return Config final="" = reviewed | ScalePreview now nil | place 163/1648978288 want TFS | post state ALL OK | staged left 0 | ...`
    - Then read the Config's last 10 lines with `script_read`.
    - From here the place is TFS, which is live behaviour if it is published.
67. **The dump equals TFS** (as step 2, with the tag `GMr4wa4TFS`, `SCRATCH\vwdump-r4wa4tfs.luau` and
    `ROOT4\dump-tfs`). [GATE]
    - `node ROOT4\apply\compare-dump.mjs ROOT4\dump-tfs TFS` exits 0 with
      `IDENTICAL: the dump is TFS (163/1648978288) byte for byte`.
    - write-mirror `--prune`, then mirror-gate: `MIRROR GATE PASSED — 163 mirrored script(s)`, totals clean, schema
      v4 b9bec3aff5c16421, remote-audit 29 / 57.
    - The Game Master commits that mirror.
68. Recommended: one short boot of TFS's own Source, since nothing has yet booted the master line on its own without
    the preview. Use frame F1-F5 with X2 at TFS and ScalePreview nil.
    - `H("check", {id = "C172"})` and `H("check", {id = "C176"})` read "not run ...", never "switch off".
    - Then F7 and F8.
    - X2 must still read TFS. If it reads T14, a Team Create drop lost SS: send SS again, then repeat step 67.
69. [Edit] `X1-release.luau` (429 B, djb2 1265823340) answers
    `OK VoxelTest.DevPlayLock was r4wa4-apply ..., now nil | place 163/1648978288 = TFS | staged left 0`. [GATE]

After the sheet (not Studio steps of this sheet): the one-chunk clean-up and the preflight; then Aiden's Alt+P
(`live_publish`); then the version proof (published-versions plus the .rbxl script-chunk sizes); then
`foreman.mjs schema-snapshot`. Waiting on Aiden after the publish: his first-hour Developer Console reading of server
memory and heartbeat (closes GC-3), and A5 (`studio_ui`: keep Max Players 60, or set 50, with steps 44-45 as his
reading).

## 11. Stop paths

- **Before SS**, after any [GATE] fail:
  - P0S, if ScalePreview is set.
  - `scripts\Uninstall.luau`, if AgentHelpers are in.
  - `X1-release.luau`.
  - The place stays T14 (Scale off, publish-safe). Its mirror is the one committed at step 2.
  - Fix offline in a new prep round that regenerates every call against a fresh dump. Never fix by hand: a hand edit
    strands the chain (apply-plan.md section 6).
- **An off-path fail (session 1)**:
  - The off path did not behave as S6, so T14 is not proven publish-safe, and Aiden may press Alt+P at any time.
  - With the lock held, restore T0 by apply-plan.md section 6's T14 row: U01, U02, ... U14, then `X1-release.luau`.
    It ends at `place 162/79154748 = T0`.
  - Then step 2's dump with T0 (`compare-dump.mjs <dump> T0`: IDENTICAL), write-mirror, mirror-gate and the commit.
- **After SS, before the publish**:
  - `K15-claim-tfs.luau` (only if the lock was released), `CS-scale-rollback.luau`, then `X1-release.luau`. It ends
    at T14.
  - Or `X1-release.luau`, then `ES-scale-off-any.luau`.
  - Then the dump with that state's name, mirror-gate and the commit.
- **A void session** (a game in front, IDLE over 20 ms, RENDER 0, a drop, a GPU crash):
  - Stop the session and wake nothing. Check X2 and the id.
  - Rerun the same session later from its frame. Its readings since the last good IDLE are void, not strikes.
