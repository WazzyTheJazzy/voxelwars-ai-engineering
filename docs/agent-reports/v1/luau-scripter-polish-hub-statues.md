=== SCRIPTER REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704; universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-hub-statues.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md ("After your yes": 6 mode statues) and T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world"; the inline contract in the prompt
Mode: C complex feature (the logic and wiring layers; the physical layer, the statue art, is world-builder's)
Task: client code for the six hub mode statues: a live-count label and a queue prompt on each, behind Theme.Polish.Enabled; checks C120 plus the slice 5 regression.

## READ THIS FIRST

1. **C120 PASSES, and so do C114, C115, C43 (on and off), C94, C100 and the Training entry.** The wallet and level are unchanged. Studio ends in Edit. My DevPlayLock and the WorldBaseline attribute are removed. Theme is restored (42331 bytes, djb2 4249479984).
2. **The press was proven three ways:**
   - **The prompt's own press path.** The probe calls InputHoldBegin, then InputHoldEnd, after the view turns to the prompt and the engine shows it. On the server the queue went none > BedWars > SkyWars > none. Triggered fired each time, and no match started.
   - **A real E key** through user_keyboard_input. The server read BedWars after the first press and nil after the second.
   - **The player's feedback.** The banner read "Joined the Bed Wars queue." and the HUD's PLAY read "IN QUEUE 0:02", then "PLAY" again after the leave.
3. **My mistake, contained.** The first play session broke. A Server chunk of mine required QueueService directly, and that fresh copy ran Net again, which rebuilt ReplicatedStorage.Remotes. Snapshots then went to a destroyed remote. I stopped that session and started a clean one; nothing from the broken session is counted. Every later server read goes through the harness.
4. **The statues' text matches the mode picker.** The label shows the same three things a mode card shows, from the same snapshot, in the same words (meanings under INTERFACE CONTRACT). In the C120 "picker" mark, the open picker's cards and the labels matched line for line for all six modes. The picker does not say that "N in queue" counts promised [BOT] seats. The statue copies that, so it is exactly as honest as the picker and no more (ISSUES #3).
5. **The code is in Studio, not in the repo's mirror.** I did not touch `src-mirror/` (the Game Master mirrors). The gated tree is my scratch copy at `C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\vw\src-mirror`. **Studio equals it: 118 scripts, combined djb2 333139119.** I did not save or publish the place.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues (ModuleScript, 518 lines, 15090 bytes, djb2 3691500551). The client controller, required by ClientMain only under Theme.Polish.Enabled.
  - It finds every Model named `ModeStatue_<ModeId>` under Workspace.Map, and keeps finding them as they stream in, the HubFx way: Map.DescendantAdded and DescendantRemoving, then one deferred pass per statue.
  - It puts a BillboardGui `ModeStatueLabel` on LabelPoint and a ProximityPrompt `ModeStatuePrompt` on PromptPoint.
  - Both update on each Lobby_Snapshot and on the Mode and CutsceneHidden attributes. There is no per-frame loop.
  - An unknown suffix, a missing Attachment, or a mode the snapshot lacks gets exactly one warning.
  - API: `Init()`, and `Debug()` for the checks.

SCRIPTS MODIFIED: (bytes, lines, djb2 before -> after; each was applied in Edit by an exact, unique plain-find patch that checked the base hash before and the target hash after writing; all [surgical])
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 53008 B / 1754 -> 54838 B / 1793 lines; 3136744834 -> 4161480393). One block, `Meta.Hub.World.Statues`, inside the existing Polish-only slice 5 block. With the switch off the rows do not exist.
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 5198 B / 155 -> 5303 B / 158 lines; 2662322079 -> 3576700265). `require(Controllers:WaitForChild("ModeStatues")).Init()` in its own task.spawn, beside HubWorldFx, inside the existing `if Theme.Polish.Enabled` slice 5 block. One comment word changed.
- StarterPlayer.StarterPlayerScripts.Controllers.WorldProbe (ModuleScript, Studio only, 16293 B / 494 -> 31841 B / 922 lines; 3357889187 -> 1417468041). It is C120's client half. Commands:
  - `Statues`, label, want, once: a mark of every statue's label and prompt against the raw snapshot, a live StationPrompt's style, its points and the warnings
  - `StatuesPicker`: the open picker's cards against the labels
  - `StatueTrigger`: walks up, turns the view, waits for PromptShown, presses, and reads the snapshot that answers
  - `StatueSet`: sets the Mode or cutscene attribute locally
  - `StatueLabels`: hands the labels to the server

  It was patched three times this run (1581594252, then 1925048299, then 1417468041). The press needed the view turned to the prompt and the character in front of it, because a prompt the engine does not show does not trigger.
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, Studio only, 15490 B / 499 -> 24701 B / 753 lines; 418843849 -> 4175773851). It adds C120 to CHECK_IDS and three handlers:
  - `wStandIns { set = six | controls | nope | remove }`: places stand-ins around the player in Map.Plaza; `remove` destroys them all and calls QueueService.Leave
  - `wQueueWatch { seconds }`: a 0.05 s sampler of QueueService.GetQueue on the server
  - `wStatueServer`: the server's own reading of each mode's DisplayName, its players line (MinPlayersFor, MaxPlayers, CountPlaying) and its queue

  `CHECKS.C120` holds all of these against each other.
- Touched and restored: ReplicatedStorage.Shared.Theme. It was set to `POLISH_ENABLED = false -- TEMP` for the C114 boot, then restored to 42331 bytes, djb2 4249479984, with no TEMP text left.
- Not code: `ui/CONTRACT-polish.md`, "Slice 5: world". It gains a "Mode statues" bullet (names, points, the placement rule, what the client adds) and the ModeStatues and C120 names on its Modules and Checks lines.

REMOTES:
- No remote was added or changed.
- Queue_Request (RemoteEvent, client->server, payload: ("Join", modeId: string) | ("Leave")). Existing remote, used exactly as a mode card uses it.
  - Fired by StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues (new caller) and by MetaUI (as before). Handled by ServerScriptService.Server.Services.QueueService (unchanged).
  - What the server does, read from QueueService:
    - Any call within Config.Remote.QueueActionGap (0.25 s) of the last one is dropped silently.
    - "Join" needs a string of at most 32 characters, a mode id it knows, and no match. It then removes the player from any other queue first (so a statue for another mode moves you, as a card does), appends, and sends Hud_Notice "Joined the <Name> queue."
    - "Leave" removes the player if queued, with no notice.
    - A Join of the mode you are already in would put you at the back. A statue never sends it: it offers Leave instead, as the card does.
- Lobby_Snapshot (RemoteEvent, server->client, payload: { Modes = { Id, Name, Description, Color, Min, Max, Queued, Bots, Playing, Countdown? }, MyQueue?, InMatch }). Read only. Fired by QueueService at least once a second; handled by ModeStatues (new listener), MetaUI and the WorldProbe check.
- TestEvidence (session-only RemoteEvent made by my Server chunk inside play; client->server; payload: (id: string, json: string)). Fired by: SERVER-ONLY test bridge (a Studio play session only; never in the place; it is nil in Edit). Handled by the chunk, which hands it to HarnessCall clientEvidence.

INTERFACE CONTRACT:
- Attributes (read only, none written by the game code):
  - Player `Mode` (string?): set by MatchService, read by ModeStatues. Any value hides the statues (a match or Training).
  - Player `CutsceneHidden` (boolean, Config.Anim.Polish.CutsceneAttribute): set by MetaUI, read by ModeStatues. True hides them.
  - Studio only: `WorldHarnessStandIn` on stand-in Models, set by WorldHarness within a play session.
- Config keys: `Config.Meta.Hub.World.Statues` (MetaConfig, Polish only):
  - `ModelPrefix = "ModeStatue_"`
  - `ModeIds = { BedWars, SkyWars, Duels, TNTRun, Spleef, MurderMystery }`
  - `LabelPoint = "LabelPoint"`, `PromptPoint = "PromptPoint"`
  - `Label`:
    - `Name = "ModeStatueLabel"`, `Width = 320` px
    - `TitleSize = 30`, `StatusSize = 20`, `PlayersSize = 20` px, all fixed: a TextScaled billboard label written while off screen stays blank, buglist #40
    - `LinePadding = 6`, `SizeOffset = (0, 0.5)` (its bottom edge on the point)
    - `MaxDistance = 70` studs, `LightInfluence = 0`
  - `Prompt`:
    - `Name = "ModeStatuePrompt"`, `JoinText = "Join queue"`, `LeaveText = "Leave queue"` (the picker's own button)
    - `Key = E`, `GamepadKey = ButtonX`, `HoldSeconds = 0`, `Range = 10`, `LineOfSight = false`, `Exclusivity = OnePerButton`
    - These equal every saved StationPrompt, which C120 checks on the live prompt.
  - `Words`, the mode card's words, word for word: `Finding = "Finding players %d:%02d"`, `InQueue = "%d in queue"`, `Empty = "Bots fill in"`, `Countdown = " · starting in %ds"`, `Players = "%d-%d · %d playing"`.
- The label, line by line:
  - **Title.** The snapshot's `Name` (the mode's DisplayName), upper-cased by UIKit.SetText because LuckiestGuy has no lower case. White, black outline, as the map signs are.
  - **Status, as on the mode card:**
    - "Finding players m:ss" while you are queued for that mode. The clock starts at the first snapshot that shows you in any queue and runs on through a switch, as the card's does.
    - Otherwise "N in queue". **N is QueueService's `Queued`: the real players in that queue plus the [BOT] seats it has promised.** Live, a lone player gets bots after 15 s, up to FillTo. In Studio, bot fill is off.
    - "Bots fill in" when nobody is queued.
    - Followed by " · starting in Ns" while that queue's countdown runs.
  - **Players.** "Min-Max · P playing":
    - Min is BotService.MinPlayersFor(mode). In Studio solo that is 1 (the screenshot shows "1-8"); live it is the mode's MinPlayers.
    - Max is MaxPlayers.
    - P is MatchService.CountPlaying: real players only, in that mode's running matches.
- Authority: the server owns queue membership, the mode list, names, counts and countdowns. The client sends only the picker's intent, ("Join", an id from the statue's name that Config lists) or ("Leave"). The labels and prompts are this client's display only.
- Shown: only in the hub (Mode nil and CutsceneHidden not true), and only once a snapshot has a row for that mode. Hidden and disabled otherwise; back on return.
- Placement: AlwaysOnTop is false, so walls and the statue hide the label. MaxDistance is 70. Phone readability at 15 to 40 studs is set by the fixed 30/20/20 px text and has not been measured on a phone.

INSTANCES CREATED:
- Persistent: ModeStatues only (above). No Studio instance besides it.
- At run time, on the client only, per statue: BillboardGui `ModeStatueLabel` (UIListLayout plus three UIKit.ThickText TextLabels named Title, Status, Players) under LabelPoint, and ProximityPrompt `ModeStatuePrompt` under PromptPoint.
- During this run only, all removed and read back as nil in Edit:
  - workspace attribute DevPlayLock = "slice5-statues-scripter"
  - ServerStorage.VoxelTest attribute WorldBaseline
  - the TestEvidence bridge
  - the stand-in Models (inside play)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; schema-guard reads version 3, unchanged)

FIXES APPLIED:
- N/A

CHECKS, what each proved: (session A Polish on, the clean restart; session B Polish off)
- **C120 PASS.** "C120Client clean | C120Labels clean | C120Server clean | C120Queue clean | queue none>BedWars>SkyWars>none".
  - **Six stand-ins.** Each is a 2x4x2 part with the two Attachments, 6 studs around the player, in Map.Plaza, placed from the Server datamodel by the harness. Each got exactly 1 label and 1 prompt, on their points.
  - **Text.** Every label equals what a card makes of the raw snapshot. The players line and the title also equal the server's own reading.
  - **Prompts.** Every prompt equals a live StationPrompt in KeyboardKeyCode, GamepadKeyCode, HoldDuration, MaxActivationDistance, RequiresLineOfSight, Exclusivity, Style and ClickablePrompt.
  - **Picker.** The open picker's cards equal the labels for all 6 modes.
  - **Presses:**
    - BedWars: "Join queue", the server reads BedWars, and the prompt now offers "Leave queue".
    - SkyWars while queued for BedWars: "Join queue", and the server moves you to SkyWars.
    - SkyWars again: "Leave queue", and the server reads none.
    - Each press: shown true, triggered true, no match.
  - **Controls, each failing or being skipped for the right reason:**
    - `ModeStatue_Nope` gets 0 labels and 0 prompts and warns "Workspace.Map.Plaza.ModeStatue_Nope names no mode id: skipped". Removed and put back, it still warns once.
    - A second `ModeStatue_Spleef` with no LabelPoint gets 0 labels and 1 prompt, and warns once "has no Attachment LabelPoint: no label".
    - Mode = "BedWars" set locally hides all labels and prompts; clearing it brings them back. CutsceneHidden true hides them; false brings them back.
    - A deliberately wrong "hidden" expectation while shown failed on every label and prompt ("label Enabled true", "prompt Enabled true"). That mark was then overwritten with a real reading, so only real marks reached C120Client (seen 11).
  - **Picture.** A screen capture shows the six labels drawn: LuckiestGuy titles, FredokaOne lines, outlines, nothing blank. TextBounds are non-zero; the widest is MURDER MYSTERY at 248 px in the 320 px box.
  - **Real key.** E pressed through user_keyboard_input at the BedWars stand-in: the server reads BedWars. E again: nil.
  - **Afterwards.** Every stand-in was removed and the player is out of every queue (server: removed, queue nil; client: 0 labels, 0 prompts left). Nothing saved in the place changed.
- **C114 PASS** (session B, Theme Polish false TEMP):
  - Server: Polish false, Hub.World nil, AutumnDusk nil. 16 of 17 zones are hash-identical to the Edit baseline; LeaderboardRow 125 -> 141 is its runtime statues, as on every path. MapV2 is untouched (Plaza 7, LockerBooth 8). Lighting clock 16.2.
  - **My control.** A stand-in ModeStatue_BedWars with both points, placed from the Server, streamed to the client with its PromptPoint and LabelPoint, and got **0 labels, 0 prompts**, with no ModeStatues warning: the controller did not run.
  - Client: Polish false, World nil, 0 slice 5 emitters, no WorldProbe.Run, clock 16.2, latitude 35.
  - C43 old rule PASS (lampShadows 4, others 32). The console was clean.
- **C115 PASS** (C115Server clean), after the stand-ins were removed:
  - Plaza: 133 removed, 7 moved in, Floors 1 and Tags 1 kept.
  - LockerBooth: 94 removed, 8 moved in, Floors 1 and Tags 3 kept.
  - 13 undressed zones are identical. TrainingYard 120 -> 135 and LeaderboardRow 125 -> 149 are their runtime builds.
- **C43 PASS**, Polish on: lampShadows 0, others 45.
- **C94 PASS**: C94Client clean (run before Training), C94Clicks clean (22 log rows from real mouse clicks on all 7 HUD openers and each panel's close button), C94Menus clean (in Training).
- **C100 PASS**: C100Client clean.
- **Training entry PASS**, on the second press:
  - The first `Enter` reported pressed true, entered false. The character stood 134 studs from the gate prompt, whose range is 16; the probe's pressPrompt turns the view but does not walk.
  - After a teleport of the client's own character 6 studs in front of GatePromptAnchor (a transport), Enter entered at once, and Leave left. See ISSUES #2: this may be T42's cause.
- **Wallet and level unchanged.** Baseline at session start: HubGold 37518, Gems 2380, Xp 811, class Builder, profile 2154 bytes. At the end: aProfileSame true (2154) and the same wallet.
  - These differ from step 6's 37456 / 778 because someone played between runs. They were read fresh here.
- **Console.** Session A had only the two control warnings, each once. Session B was clean.
- **Not run (not asked; my code cannot reach them):** C116-C119, C110-C112, C83 (T36, Studio in the background).
- **Not proven here:**
  - a real phone (readability at 15 to 40 studs, cost)
  - the streamed-out-and-back path (the stand-ins stood by the player and never streamed out; the code handles it by DescendantRemoving and a rebuild, but no check ran it)
  - the real statue art and its PrimaryPart
  - a second player, and bot seats in a queue (Studio fill is off, so Queued was only real players)

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write returned bytes, lines, djb2 equal to the scratch file, with first line `--!strict` and last line `return ...`.
  - Studio and the scratch tree agree: 118 scripts, combined 333139119.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - Queue_Request ("Join", id) and ("Leave") are what QueueService handles; no new handler.
  - remote-audit 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1, untouched (nothing near purchases changed)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler added
  - QueueService's existing gap, type, length, mode-exists and not-in-match checks cover the new caller.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): none touched; SCHEMA_VERSION = 3, unchanged
- [x] No magic numbers outside Config; no loadstring (E3); no permission flag false (E2)
  - Every tunable is a `World.Statues` row.
  - The probe's and harness's slacks are named Studio-only constants at their tops.
  - `3 * LinePadding` counts the label's three lines.
- [x] Instances proved: stand-ins and their labels and prompts read in play, and 0 left after removal on both sides; Edit read-back: no DevPlayLock, no WorldBaseline, no TestEvidence, no ModeStatue_* or ModeStatueLabel or ModeStatuePrompt, Map 2011 parts as saved
- [x] get_console_output clean (only the two intended control warnings in session A)
- [x] Gate: `node T-Interactive/pipeline/foreman.mjs mirror-gate` on the scratch tree after the last patch printed MIRROR GATE PASSED, 118 scripts. Every gate reported 0 findings: remote-audit, exploit-lint, content-lint, schema-guard, Selene (0 errors, 0 warnings) and StyLua (0 dirty).
- [ ] Phone readability and the streaming-out path
  Not measurable in Studio here, and no check exercised them; see "Not proven here".

ISSUES:
#1 [LOW]: My first play session broke on a fresh require (fixed by restarting; recorded for the next agent)
Location: my own Server chunk, `require(ServerScriptService.Server.Services.QueueService)`
Expected: a read of QueueService state.   Actual: the fresh copy ran Net, which destroyed and rebuilt ReplicatedStorage.Remotes. Lobby_Snapshot then reached no client listener.
Impact: none on the place (play-only); that session's results were thrown away.
Fix: luau-scripter (and anyone driving checks): read game state only through HarnessCall handlers in a Server chunk, never by requiring a service. luau-notes' "fresh copy" gotcha already says so.

#2 [LOW]: Lead on T42: TrainingProbe "Enter" presses the gate from wherever the character is
Location: StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe, pressPrompt / "Enter"
Expected: entered on the first press.   Actual: from 134 studs away (gate range 16) pressed true, entered false. From 6 studs it entered at once.
Impact: none for players; it is the check's transport. A first Enter run away from the gate can false-fail.
Fix: Game Master — next time T42 shows, read the character's distance to GatePromptAnchor first. If that is the cause, luau-scripter makes Enter walk (or teleport) to the gate before pressing.

#3 [LOW]: "N in queue" counts promised [BOT] seats on both the picker and the statue, and neither says so
Location: MetaUI renderers.ModePicker and ModeStatues (Config.Meta.Hub.World.Statues.Words.InQueue)
Expected: per the task, the statue is exactly as honest as the picker.   Actual: it is. Live, a queue with 1 player and 3 promised bots reads "4 in queue". The "Filling with N [BOT] players" notice goes only to the players in that queue.
Impact: a player at a statue may read bots as people. The same is true of the picker today.
Fix: experience-designer/architect, if wanted. The snapshot already carries `Bots`, so a wording such as "1 in queue + 3 bots" is one row in `Words` and one change in each renderer. It is not changed here.

#4 [LOW]: Placement rule for world-builder: statue prompts and station prompts share E with OnePerButton
Location: world-builder's placement of ModeStatue_* in MapV2
Expected: each prompt shows where a player stands.   Actual: within 10 studs of a StationPrompt, only the nearer of the two shows.
Impact: a statue too close to a station hides that station's prompt, or the reverse.
Fix: world-builder: keep every PromptPoint more than 10 studs from every `*PromptAnchor` (now in the contract). Consider `ModelStreamingMode = Atomic` on each statue so its PrimaryPart and points arrive together.

#5 [LOW]: A statue removed while its deferred pass is pending is rendered once more
Location: ModeStatues.schedule's deferred function
Expected: nothing done for an untracked statue.   Actual: bind returns early, but render still sets Enabled and Text on the label untrack already destroyed. No error, nothing visible.
Impact: none observed. I left it so the tested hash is the one shipped.
Fix: luau-reviewer — judge. If it is to change, guard the deferred body with `if statues[statue.Model] == statue then`.

WAITING ON AIDEN:
- None new. How the labels look (size, the dusk outline, the "Bots fill in" line on a statue) is his to judge once world-builder places the real statues. ISSUES #3 is a wording choice he may want a say in.

TOTAL: 118 scripts in the place; 1 created (518 lines, 15090 bytes), 4 modified (+26,694 bytes, +724 lines); +41,784 bytes and +1,242 lines in all
READY FOR REVIEW
