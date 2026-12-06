<!-- Filed by the Game Master from workflow wf_35bebe2a-041 (2026-11-09). The Game Master could not reproduce its #1 and #2: see game-master-q1-statues.md, where a statue E in each of the six modes queued and launched a match with bots in a fresh session minutes later. -->

=== TEST REPORT ===
Cycle: voxelwars Part A (bots fix Q1), computer-player statue pass
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). The id is unchanged.
Report path: T-Interactive/games/voxelwars/reports/v1/computer-player-q1-statues.md (not written, so this message is the report)
Architecture: not read for this run. The Walkthrough in the task was the plan.
Task: from the hub, start each of the six modes by pressing E at its Plaza statue and see [BOT] players.
Walkthrough: win only on 6 of 6 matches with Source "queue" and the expected BotCount.

Level completed: no

GOAL VERIFICATION:
- Win signal: six server reads (mode, Source, BotCount, StartRealCount) with Source "queue" and BotCount = FillTo - 1 for every mode.
- Observed: 0 of 6 modes reached a match, so there is no BotCount, Source or StartRealCount read for any of them. No statue E press produced a queue join or a match.
- Match: no
- Game responded: the prompt GUI showed and `Triggered` fired on the client, but no `Queue_Request` reached the server.
- Pre-session state: fresh. The player started in the hub at about (-3, 210.7, 72), with no Mode attribute and no match.

Game check: the process scan found no game processes. The foreground window was "Quiz: q8 - Opera". The Opera OpenFront window did not block the run. No DevPlayLock was set before I started. Mine was set and then cleared.

Studio drawing: viewport 1651x877 and 26 RenderStepped frames in 1 s, so the display was awake.

Statues: all six `ModeStatuePrompt` ProximityPrompts exist, each with Key E, hold 0 and range 10, and each reads "Join queue" with its mode name (Duels, Bed Wars, Sky Wars, TNT Run, Spleef, Murder Mystery).
- Duels: (-25.2, 204, 4)
- BedWars: (-25.2, 204, 30)
- SkyWars: (25.2, 204, 30)
- TNTRun: (25.2, 204, 4)
- Spleef: (-25.2, 204, -22)
- MurderMystery: (25.2, 204, -22)

MOVEMENT AUDIT:
- character_navigation: WORKS. In round 1 it moved the character from (-3, 210.7, 72) to (-16, 204.7, 4.3) (about 70 studs).
- user_keyboard_input: WORKS. E reached the client; the prompt's `Triggered` fired on each press I counted (4 on Duels, 1 on BedWars).
- Mode used: BOTH
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: none

ROUTE TAKEN:
- Planned: the six statues in order Duels, BedWars, SkyWars, TNTRun, Spleef, MurderMystery.
- Actual: I tested Duels (about 9.3 studs from its prompt) and BedWars. SkyWars, TNTRun, Spleef and MurderMystery were NOT RUN. The first two modes already failed the same way, and rerunning the other four would have added nothing without a fix.

ROUND BUDGET: about 45 Studio calls against the 40-round budget, about 12 minutes of wall clock. Not time-boxed. All of it went to diagnosing the stuck join, not to the six modes.

DEATHS: 0

WHAT WORKED:
- Studio drawing, the prompt GUI (ProximityPrompts ScreenGui shown with "Join queue / Duels") and E delivery to the client prompt.
- Raw `Queue_Request` "Refresh" reaches the server. My server listener logged it.
- A raw `Queue_Request` "Join" "Duels" from a Client chunk also reaches the server. It logged "Join Duels".

BUGS FOUND: see Issues Found.

Issues Found:
#1 [HIGH]: A statue E press sends no Queue_Request, so no mode can be started the way a player does
Location: StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues, `choose()` (around line 201) and its `prompt.Triggered` handler (around line 290).
Expected: E at a statue prompt fires `Queue_Request` "Join" <ModeId>, the server queues the player and the countdown starts.
Actual: the client prompt fired `Triggered` on every press, but a listener on ReplicatedStorage.Remotes.Queue_Request saw nothing. That was 3 E presses after the listener was attached; a later press was not checked against the log. The statue prompt still read "Join queue" afterwards.
Impact: Aiden's bug ("when playing, the bots don't spawn in") cannot be tested or shipped through a statue. `choose()` returns early when `queueRemote` is nil, `inHub()` is false, or `rows[ModeId]` is nil. I confirmed `inHub()` is true (Mode and CutsceneHidden attributes are nil) and that the Duels statue label has its row. I could not read the module's live state.
Fix: luau-scripter. Add a temporary warn at each early return in `choose()` and find which condition fails in play. Also check that `ModeStatues.Init` ran.

#2 [HIGH, needs reproduction]: A raw Queue_Request "Join" "Duels" does not queue the player
Location: ServerScriptService.Server.Services.QueueService, `Join` (line 145) and the `Queue_Request` handler (line 234).
Expected: the player is queued, the client prompt flips to "Leave queue", and the lobby snapshot shows MyQueue.
Actual: the server received "Join Duels", yet the Duels prompt on the client stayed "Join queue" and the status stayed "Bots fill in". I polled for 24 s and saw no queue and no match, and no Mode attribute appeared. I fired the diagnostic join twice and checked the client prompt text after the second.
Impact: the queue path is dead in this session for any trigger. A second possible cause is that `MatchService.GetMatch(player)` is truthy for this player, which is the only early return I can see in `Join`.
Fix: luau-scripter, with the Game Master. Log `Join`'s early-return reason.
Caveat: my server reads `QueueService.GetQueue`, `MatchService.GetMatch` and `ListMatches` through `require` from `execute_luau` may use separate module copies. A require of the Client ModeStatues module showed snapshots=0 and no statues even though the statues were live. So my "nil" server reads are weak evidence. The strong evidence is the client-side prompt text and status, which never changed.

#3 [MEDIUM]: Boot-time remote events are dropped
Location: console, Client.
Seen: "Remote event invocation queue exhausted for Lobby_Snapshot / Hud_Scoreboard; did you forget to implement OnClientEvent?" appeared repeatedly, with counts up to 64.
Impact: on the client the Lobby_Snapshot and Hud_Scoreboard listeners were absent or late while the server kept firing. This may be related to #1 and #2: if `ModeStatues.Init` connects `Lobby_Snapshot` late, the statue's `myQueue` and rows can be stale.
Fix: luau-scripter. Check the ClientMain boot order. `ModeStatues.Init` runs in a `task.spawn` after `WaitForChild` calls, and other controllers listen on the same remotes.

Console: the only other entry was an `AssistantCommand` error from my own bad Luau chunk, which is not a game error.
Screenshots: 0 taken. `screen_capture` is edit-time only.
WAITING ON AIDEN:
- None
AgentHelpers still installed: not installed by this run, as instructed.

Cleanup: I did not edit any script or the world. The camera hold I bound for facing the statue is unbound. The harness was never used beyond `ping`, `report` and a few unknown-command probes. No match was started and no harness overrides were set. The DevPlayLock is cleared and Studio is back in Edit.

PLAY SESSION STOPPED: yes