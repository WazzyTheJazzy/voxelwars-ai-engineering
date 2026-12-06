<!-- Filed by the Game Master from workflow wf_35bebe2a-041 (2026-11-09); the agent could not write report files. -->

=== SCRIPTER REPORT ===
Cycle: voxelwars Part A (bots fix Q1), luau-scripter, post-fix proof run (no edits)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id is unchanged.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-q1-proof.md. I did not write it, because my harness forbids report files. This message is the report.
Architecture: T-Interactive/games/voxelwars/architecture.md (walkthrough steps 7-9, 14, 15, 15b, 16-18), with the run sheets in reports/v1/luau-scripter-q1-bots.md, luau-scripter-s67-fixes-3.md and luau-scripter-polish-fixes1.md
Mode: B targeted fixes (proof run only, nothing written)
Task: Prove the Q1 bots fix and the regression set in one play session.

**Result: every check passed, so the Q1 fix is proven in play.**
- C10 failed on its first run (seed 7): the bot got stuck against its own bed (ISSUES #1). It passed on the one retry with seed 11 that the walkthrough allows.
- I ran one play session, 22:34Z to 22:47Z, and needed no second session.
- Studio is back in Edit, with no lock, no match, no bots and no overrides.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None

REMOTES:
- None (no remote added or changed)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. I set the attribute ServerStorage DevPlayLock = "luau-scripter 1794263619" for the session and cleared it afterwards; it reads nil on Workspace, ServerStorage and ReplicatedStorage.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

CHECKS:
| Check | Result | Evidence |
|---|---|---|
| Game check | PROVEN clear | At 22:31:47Z, 22:33:35Z (just before play) and 22:47:34Z, none of the 11 listed processes was running. The foreground window was "VoxelWars - Roblox Studio", maximised. Opera's only window is "Picture in Picture". The Riot Client launcher is open, with no VALORANT or League process. I brought no window forward. |
| DevPlayLock | PROVEN | No lock before. I set mine, played, stopped, and get_studio_state shows Edit. Lock cleared. |
| 1. ping | PROVEN | `{"ok":true,"activeBots":0,"version":1,"templateReady":true,"players":1}`. Studio was drawing: viewport 1651x877, 26 RenderStepped and 25 Heartbeat per second. |
| 2. C17 | PROVEN | "fill passed=9 failed=0 launch passed=10 failed=0 launch failed=[]" |
| 3. C128 | PROVEN | Rows quoted below. Both judged rows have source=queue, botCount=3, inMatch=true. The race row has queueBotsMax=0. No row has an error; strayClosed is false in all three. |
| 4. C16 | PROVEN | Passed 4.0 s after the client fired Queue_Request "Join" "Duels": "queue Duels match with 1 bot=4 snapshot Bots=1 seen=true". Then setFill reset gave {"ok":true}. H("stop",{}) found no match (ISSUES #2); the queue match ended on its own and activeBots read 0. |
| 5. C125 Match | PROVEN on the queue path, first try | The client fired Queue_Request "Join" "BedWars"; Arena0_BedWars launched with 3 bots after 13.2 s. t125Match: "class=Builder bots=3 respawned=true duelsGear=0 workspaceParts=3657 gearParts=25 classPlayers=1 transport=queue controlFailed=true failed=[]". The player judged is the queue player (class Builder, classPlayers=1), and the control dressed bot @1, which failed as it should (controlFailed=true). t125End returned {"ok":true,"marks":3}. The queue match then ended on its own (Arenas empty, 0 bots). The setFill-off rerun was not needed. |
| 6. C08 | PROVEN | "bed breaks rejected los=1 bedAlive=true" (shell of 22 cells) |
| 6. C09 | PROVEN | Passed after 2.0 s: "wool breaks ok=2 bedDestroyed=1 bedAlive=false bedsBroken=1" |
| 6. C10 | PROVEN on the allowed retry | Seed 7 FAILED at 241.2 s: "wool buys=0 places=0 bedsDestroyed=0" (#1). Seed 11 passed at 45.3 s: "wool buys=3 places=34 bedsDestroyed=1". |
| 6. C127, all cases | PROVEN | Run order: Duels control, then BedWars ×2, Duels ×4, Hub ×1. The control read 11 client-owned frames out of 45, the first at frame 1. Check: "control client=11/45 \| Bed Wars starts=4 respawns=4, Duels starts=4, Hub spawns=4 (client=0, player within 15.2 studs): frames=720 client=0 unreadable=0 \| player owned 7/7 \| polish=true spawnedListeners=2 gearRuns=2 \| failed=[]" |
| 6. C63 | PROVEN | Run sheet followed, waits 3.1 s; client evidence came through TrainingProbe.Run and was passed on with clientEvidence. "enter=true queued=1 range=1 match=1 full=1 banner=\"Training is full. Try again soon.\" burst=42->106 give.rate=2 race=3->4 failed=[]" |
| 6. C74 | PROVEN | "early state=Spawning arenas=0 bots=0 walked=11.3 queue=Duels; late state=Playing arenas=0 bots=0 walked=11.3 queue=Duels; left state=Spawning arenas=0 bots=0 walked=11.3 queue=Duels seat=true failed=[]" |
| 7. C18 | PROVEN | "players=1 botPlayers=0 leaderstatsOnBots=0 skippedBotFires=358 [Bots] log lines=0" |
| 7. reset, then C19 | PROVEN | reset returned {"ok":true,"activeBots":0}; 8 s later: "activeBots=0 workspaceBots=0 serverStorage=[RigTemplate] harnessArenasLeft=0". Workspace.Arenas had 0 children, so the step 15b and C125 queue Bed Wars arenas are gone too. Workspace.VoxelBots had 0 children. |
| 8. Console | PROVEN (only known lines) | No game-code error. The only non-ready lines: 3× "ContentId: rbxassetid://89382427372974 failed due to: Asset content representation is being generated" (an engine warning already on the buglist as S67-3; the asset is verified) and 3× "[Training] start failed ServerStorage.VoxelTest.TrainingHarness:2205: C74: a planned error" (C74's expected planned errors). |
| Session totals | Read | ChecksPassed=11, ChecksFailed=0. The true flags are C08, C09, C10, C16, C17, C18, C19, C63, C74, C127, C128. Only these checks ran, so this is not the walkthrough's full total of 20. |

C128 ROWS (verbatim):
- default: `{"ok":true,"row":{"source":"queue","launchedAfter":10.76,"backInHub":true,"botCount":3,"activeAfter":0,"case":"default","realCount":1,"queueBotsMax":3,"matchId":1,"activeBefore":0,"found":true,"hubBots":0,"strayClosed":false,"inMatch":true,"judged":true,"queued":"BedWars","transport":"QueueService.Join(player, \"BedWars\") on the server"}}`
- race: `{"ok":true,"row":{"source":"queue","launchedAfter":10.26,"backInHub":true,"botCount":3,"activeAfter":0,"case":"race","realCount":1,"queueBotsMax":0,"matchId":2,"activeBefore":0,"found":true,"hubBots":0,"strayClosed":false,"inMatch":true,"judged":true,"queued":"BedWars","transport":"QueueService.Join(player, \"BedWars\") on the server"}}`
- default+hub2 (a reading C128 does not judge): `{"ok":true,"row":{"source":"queue","launchedAfter":10.27,"backInHub":true,"botCount":3,"activeAfter":0,"case":"default","realCount":1,"queueBotsMax":3,"matchId":3,"activeBefore":2,"found":true,"hubBots":2,"strayClosed":false,"inMatch":true,"judged":false,"queued":"BedWars","transport":"QueueService.Join(player, \"BedWars\") on the server"}}`
- check: `{"ok":true,"evidence":"want source=queue bots=3; default source=queue bots=3 inMatch=true queueBotsMax=3 launchedAfter=10.8 activeBefore=0 hubBots=0 | race source=queue bots=3 inMatch=true queueBotsMax=0 launchedAfter=10.3 activeBefore=0 hubBots=0; failed=[]","pass":true,"id":"C128"}`

VERIFICATION:
- [x] No script written. Before and after the session: 127 scripts, and these Sources equal the mirror at d57a70c0 (bytes / djb2): BotHarness 75080 / 3496638353, BotService 17896 / 4127709360, QueueService 7830 / 3123707923, Config 73646 / 3294962679, GearHarness 51138 / 836970960. Config contains `FillInStudio = true`, `FillAfterSeconds = 8` and `StudioQueueBots = 0`.
- [ ] Remote cross-reference (R1)
  Not applicable: no remote was added or changed. The Queue_Request "Join" path was exercised in play (C16, C125).
- [ ] Purchase-finished handlers (R2); ProcessReceipt assignments
  Not applicable: no code written.
- [ ] Handler checks (E5, R3)
  Not applicable: no code written.
- [ ] DataStore pcall (E4); SCHEMA_VERSION = N/A
  Not applicable: no code written.
- [ ] Magic numbers, loadstring (E3), permission flags (E2)
  Not applicable: no code written.
- [x] Instances proved: lock attribute set and cleared, and no Workspace.Arenas or Workspace.VoxelBots left in Edit.
- [x] get_console_output: no game-code error (known lines listed under CHECKS).
- [x] Studio is in Edit, no DevPlayLock, no match running, overrides cleared (setFill reset and reset, both ok), hub-bot override cleared by reset. Nothing saved, published or committed.

ISSUES:
#1 [MEDIUM]: A Bed Wars bot can stay stuck against its own bed for the whole match
Location: ServerScriptService.Server.Bots.BotNav, in MoveTo's stuck rule. It works together with Bots.Brains.BedWars `collect`, which walks straight to the home iron generator (at c + d*5); the bed (at c + d*3) stands on that same line.
Expected: the bot jumps the bed and collects iron, and C10 passes within 240 s.   Actual: on seed 7, after 241.2 s: "wool buys=0 places=0 bedsDestroyed=0".
- From about 57 s to 241 s, Bot_18's root stayed at (901.5, 105.24, 1598.68-1598.69), pressed against a Bed block at z=1600.5 (top 105.0, ground 102.0).
- Its WalkToPoint was the generator (901.5, 102, 1606.5), so the brain was ticking and calling MoveTo.
- The root's flat AssemblyLinearVelocity read 3.07-3.22 studs/s on 40 of 40 Heartbeats while its position did not change. That is above Config.Bots.StuckSpeed (1.5), so the jump rule (slow for StuckSeconds 0.6) never fired. Jump stayed false, state Running, network owner nil (the server).
- BotNav does set brain.Stuck after MoveTimeoutSeconds (4), but `collect` never reads it.
- On the seed 11 retry the bot reached the same spot at 1 s with a flat speed of 1.1, jumped, stood at the generator by 2 s, and C10 passed at 45.3 s.
- Q1 did not cause this: it touches no navigation or brain code. Seed 7 passed on its first try in earlier sessions (2026-10-29 to 11-02), so why the velocity now reads high while stuck is not known.
Impact: after Q1 every queued Bed Wars launches with 3 bots. A stuck bot never collects, buys, bridges or raids (it still defends at home), so the match has fewer real opponents. It happened in 1 of 2 runs here.
Fix: luau-scripter — in BotNav.MoveTo, judge "stuck" by how far the root moved over StuckSeconds (a new Config.Bots row), not by AssemblyLinearVelocity. Add a harness check that spawns a bot against its bed and wants it past within a few seconds, with the old velocity rule as the control. The Game Master routes this.

#2 [LOW]: The walkthrough's `H("stop", {})` in step 14 does not close C16's queue match
Location: architecture.md PLAY-TEST WALKTHROUGH step 14, and BotHarness `handlers.stop`, which without a matchId only looks for the last harness match.
Expected: the C16 queue Duels match closes.   Actual: `{"ok":false,"error":"no match"}` while activeBots was 1. Match 4 then ended by itself; `H("stop",{matchId=4})` a few seconds later also said "no match", with activeBots 0 and Arenas empty.
Impact: harness only. The player stays in a queue Duels against a full-brain bot until it ends; nothing was left behind.
Fix: architect — make step 14 `H("stop", {matchId = <the id in C16's evidence>})`. Or luau-scripter — make `stop` fall back to the player's current match.

WAITING ON AIDEN:
- live_publish: carried over from the Q1 report. Q1 changes the live queue: Bed Wars and the other modes get their bots at launch, and a lone player sees bot seats after 8 s. It is now proven in Studio play (C17, C128, C16, C125, regression set). If it goes out before #1 is fixed, live queued Bed Wars matches can sometimes have a bot stuck at its own bed.

TOTAL: 0 scripts, 0 lines
READY FOR REVIEW