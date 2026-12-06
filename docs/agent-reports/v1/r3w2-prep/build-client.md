=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: offline task, no Studio call of any kind.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\build-client.md
Architecture: r3w2\design.md and the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 2", "Wave 3"), under r3w2\contract.md (sections 1.1, 3.8, 4, 6 followed exactly)
Mode: E cross-cutting (the client slice of C8: Theme rows plus Rewards, written with Mode D discipline)
Task: Build Wave 2 C8, Play again, in the client file map (Controllers/Rewards.luau) and Theme.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 2556 -> 2578 lines): one insertion, the Theme.PlayAgain rows, between Moments and Reveal [surgical: 0 BASE lines changed]
- StarterPlayer.StarterPlayerScripts.Controllers.Rewards (ModuleScript, 1764 -> 1974 lines): the Play again button, the flag and the one Join, plus the Studio hook [full Source written from 11 anchored insertions: 0 BASE lines changed or removed, checked by diff]

Files (full Sources): ROOT\new\ReplicatedStorage\Shared\Theme.luau, ROOT\new\StarterPlayer\StarterPlayerScripts\Controllers\Rewards.luau. BASE copies (byte-exact to the mirror, which is BASE for both since Wave 1 changed neither): ROOT\orig\ at the same paths. The generator is scratchpad\r3w2-client-build\build.py (it asserts each anchor occurs exactly once).

REMOTES:
- Queue_Request (RemoteEvent, client->server, payload: ("Join", modeId: string)) existing and unchanged. New caller: fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards (firePlayAgain, exactly as MetaUI's mode cards send it), handled by ServerScriptService.Server.Services.QueueService (QueueActionGap, type, ModeIdMaxLength, known mode, not in a match).
- Lobby_Snapshot (RemoteEvent, server->client, payload: { Modes: { { Id: string, ... } }, MyQueue: string?, InMatch: boolean }) existing and unchanged. New listener in Rewards (reads Modes[].Id and MyQueue only); fired by QueueService.Broadcast.
- No new remote, no argument change.

INTERFACE CONTRACT:
- Attributes: Player.Mode (string) set by MatchService (Start sets, LeaveMatch clears), read by Rewards for the remembered mode. No new attribute; the flag is the module-local playAgainMode, never an attribute.
- Run-time instances: PlayerGui.Moments.Victory.PlayAgainButton and Moments.Defeated.PlayAgainButton (TextButton, a kit PriceButton), built on their moment's first show while the predicate holds, then reused. PlayerScripts.Controllers.Rewards._PlayAgainFired (BindableFunction), created in Rewards.Init only when Config.IsStudio.
- Config keys read (all exist in ROOT\new Config): Config.Loop.Enabled, Config.Loop.PlayAgain.Enabled, .Label, .ShowSeconds; Config.IsStudio; Config.Match.EliminateDelay; Config.Meta.MatchHud.EndMomentSeconds.
- Theme keys (new, mine): Theme.PlayAgain.State = "Normal", .Studs = true, .ZIndex = 5, .Desk { AnchorPoint (0.5, 0.5), Position fromScale(0.5, 0.76), Size fromOffset(200, 56) }, .Phone { AnchorPoint (0.5, 0.5), Position fromScale(0.5, 0.79), Size fromOffset(176, 46) }.
- Predicate (contract 1.1, exact): LOOP.Enabled and LOOP.PlayAgain.Enabled and not broken.PlayAgain, with LOOP = Config.Loop (the same table), read at each title, each click and each return to the hub.
- Authority: the server owns whether the Join does anything (QueueService.Join validates the mode and refuses a player in a match; the handler rate-limits). The client sends only the existing Queue_Request("Join", modeId) with a mode id the server itself put in the Mode attribute and the snapshot.

CHANGED FUNCTIONS (Rewards), each with its reason:
- New, before hideEndMoments:
  - playAgainOn(): the contract's PlayAgain predicate, in one place.
  - rememberMode(): keeps lastMatchMode, the last string Mode, past the attribute's clearing.
  - hidePlayAgain(): hides the shown button and ends its timer (token).
  - firePlayAgain(): the fire step. Takes the flag and clears it first, then sends one Join only when the mode is a string, Mode is nil, lobbyQueue is nil and the predicate holds. In Studio it logs { mode, inMatch, queued, at }.
  - onPlayAgainClicked(): the button's click. Sets the flag to lastMatchMode (predicate on), hides the button, and fires at once if already in the hub.
  - playAgainButtonFor(m): builds the moment's button once as UIKit.PriceButton (IconKey "", Theme rows), Modal = true, Activated -> onPlayAgainClicked.
  - showPlayAgain(m, seconds): remembers the mode; shows the button only when the predicate holds, the player is in a match, and the mode is in queueModes. Places it from Theme.PlayAgain.Phone or .Desk by UIKit.IsPhone(), sets the Label, and hides it after min(ShowSeconds, seconds).
  - onLobbySnapshot(info): validates and keeps queueModes (the snapshot's Modes[].Id) and lobbyQueue (MyQueue).
- New, Studio only, beside _TestApi: Rewards._PlayAgainFired(command?, arg?) -> string, as contract 3.8 specifies.
- Modified:
  - hideEndMoments(): +1 line, hidePlayAgain(), so the button hides with its moments (a new title, the return to the hub).
  - Rewards.ShowEnd(title): +1 line before return true, showPlayAgain(m, MH.EndMomentSeconds).
  - Rewards.ShowEliminated(headline, subtitle): +1 line before return true, showPlayAgain(m, Config.Match.EliminateDelay). A respawn title returns false earlier, so it never shows the button.
  - onModeChanged(): +1 line in the in-match branch (rememberMode()) and +1 at the end of the hub branch (firePlayAgain(), after BASE's hideEndMoments, rewards, missed rolls and pumpHub).
  - Rewards.Init(...): +13 lines at its end. They connect the Lobby_Snapshot listener inside task.spawn, so a slow remote never holds up or breaks Init or MetaUI.Init after it. In Studio they also create the _PlayAgainFired BindableFunction (idempotent).
- Module top: the header paragraph, HttpService, five constants (LOOP, PLAY_AGAIN, PLAY_AGAIN_NAME, PLAY_AGAIN_HOOK, PLAY_AGAIN_EVIDENCE) and the state locals.

OFF-PATH ARGUMENT (Config.Loop.Enabled false, or PlayAgain.Enabled false, or broken):
- Module scope only adds locals and GetService("HttpService"): no instance and no connection.
- showPlayAgain returns before building anything, because playAgainOn() is false. So no PlayAgainButton ever exists, no Modal button, and ShowEnd and ShowEliminated return true exactly as BASE.
- No click can happen, so playAgainMode stays nil. firePlayAgain returns at its first check, so Queue_Request is never sent by Rewards.
- hideEndMoments' extra call only increments a local counter when nothing is shown.
- The snapshot listener only writes two locals.
- On live clients, then, every visible behaviour, remote send and instance is BASE's (Wave 1 switched on). In Studio the only addition is the _PlayAgainFired BindableFunction, which changes nothing until invoked.
- Each prefix of the write order holds: Theme before Rewards (step 8). A Rewards written before Theme would read PLAY_AGAIN = nil only on the on path; Config's Loop rows exist from step 1a.
- On rollback (reverse order), Rewards goes before Config.

HOW A TEST OR A PLAY SEES IT:
- Off (BASE): no PlayAgainButton under Moments.Victory or Moments.Defeated, and no Join from Rewards. In Studio, _PlayAgainFired:Invoke("state") answers shown=false, fired=[], broken=false.
- On (LoopPreview in Studio, or Loop.Enabled true):
  - On "ELIMINATED" (or another out title) and on "VICTORY!", "GAME OVER" or "DRAW" in a Bed Wars, Sky Wars or other queued match, a lime "Play again" button sits under the gold and XP lines. On an eliminated first-person player, the mouse frees while it shows.
  - It hides at 3 s, on a click, or on a new title.
  - Back in the hub after a click, QueueService's own notice "Joined the <mode> queue." appears and the mode card shows queued.
  - Training never shows it (not a queue mode). A Studio preview in the hub never shows it.
- C171 PlayAgain:
  - Control ("break", true): press answers pressed=false and fired=[], and the server logger sees no Join. The assertion fails, as the mark requires.
  - Real run: the state answer after the return has pressed=true, exactly one fired entry { mode="BedWars", inMatch=false, queued=false }, and no pending. The server logger has one "Join" "BedWars" with inMatch=false.

DECISIONS BEYOND THE CONTRACT (none renames a cross-file name):
1. The button also needs Mode set at show time. Real titles come only from MatchHud's in-match Hud_Title path, so this only keeps Studio previews in the hub (RewardPreview "Victory", "Defeat", "Eliminated") from showing a button whose click would send a Join. That holds the module header's rule that a preview "sends nothing to the server".
2. pressed persists until "clear". The contract's check reads pressed == true from the evidence the walk takes at step 5 ("state"), not from the step-3 "press" answer, so a press-only field would always be nil there. "press" still answers whether it pressed; "clear" resets it with the log.
3. "break" with either value clears the flag and hides the button. True is the control; false is the walk's reset before the real run.
4. Modal = true on the button. An eliminated player stays in MatchCamera's LockFirstPerson with the mouse locked to centre, and a visible Modal button is the engine's way to free it (ClientMain's MenuMouse does the same). The end titles' "Over" view is already free. Interact ignores GUI-processed clicks, so a click never also swings.
5. One button per moment frame, built on first show and reused, so a show never adds instances or BindPress handles (at most two buttons per client).
6. The fired log is kept only in Studio, so a live client never grows a table per click.
7. Not added: the optional Theme.ItemShopIcons rows for keen, plating1, plating2 and forge. Off they never draw, and on, ItemShop shows the row's Diamond swatch. A sword or armour icon could read as buying the item itself, which is the ui-designer's call.
8. No gamepad selection is set on the button, matching WEAR and NICE today.

INSTANCES CREATED:
- None in Studio (offline). Run-time only, on the on path: PlayerGui.Moments.Victory.PlayAgainButton and Moments.Defeated.PlayAgainButton (TextButton); Studio only: PlayerScripts.Controllers.Rewards._PlayAgainFired (BindableFunction).

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data; the flag and the remembered mode are client-local)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every file written in full to ROOT\new. Line counts: Theme 2578, Rewards 1974. --!strict on line 1, a final return (return Theme, return Rewards), LF only, no BOM, a final LF, every added line ASCII, under 200,000 characters (Theme 100,857, Rewards 59,012), checked with Python.
- [x] ROOT\orig copies are byte-exact to BASE, the mirror (cmp, run again after the build).
- [x] diff orig -> new: 0 lines removed or changed in either file; only insertions, each at an anchor asserted unique.
- [x] StyLua --check with games/voxelwars/stylua.toml: exit 0 on both. Selene with games/voxelwars/selene.toml: 0 errors, 0 warnings, 0 parse errors on both (BASE was also clean before the change).
- [x] Remote cross-reference:
  - The one new client send is Queue_Request("Join", string), the payload QueueService's handler already accepts.
  - Lobby_Snapshot is read as QueueService.snapshotFor builds it (Modes[].Id, MyQueue).
  - MatchService.LeaveMatch clears playerMatch before the Mode attribute, so a Join sent on seeing Mode nil is not refused as "in a match".
  - MetaUI's "Refresh" fires only when the ModePicker opens, so it does not collide with the return.
- [x] No purchase-finished handler, no ProcessReceipt (0 assignments touched), no PolicyService: nothing paid.
- [x] No new server handler. The existing Queue_Request handler rate-limits first and type-checks (E5, R3 hold).
- [x] No DataStore (E4 n/a); SCHEMA_VERSION = N/A.
- [x] No magic numbers outside Theme and Config (Rewards adds only a counter); no loadstring (E3); no permission flag (E2); no asset id (C1, C3).
- [x] Contract names used exactly: PlayAgainButton, _PlayAgainFired, C171PlayAgain, and the answer fields id, shown, pressed, pending, mode, broken, fired. MetaHarness.clientEvidence (r3w1\new) needs decoded.id == id, which holds.
- [ ] Strict type check by a Luau analyzer
  Not run. The vendor folder has StyLua, Selene and Rojo only. A luau-analyze.exe sits in scratchpad\dl-luau-0747, but its origin could not be verified, so it was not executed. Types were checked by reading against house patterns: broken as { [string]: boolean } with "if on then true else nil", Activated:Connect with a no-argument function, "info :: { [string]: any }" after a type check. Studio's Script Analysis after the step-8 write is the first machine check.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable: offline task, Studio forbidden.
- [ ] get_console_output clean
  Not applicable: offline task, Studio forbidden.
- [x] The repo was not edited (git status clean); r3w1 was only read; no file outside my two owned paths and this report was touched in ROOT.

ISSUES:
#1 [MEDIUM]: The button shows for 3 s, so ShowSeconds (8) never binds today
Location: Rewards showPlayAgain; MetaConfig Meta.MatchHud.EndMomentSeconds = 3; Config.Match.EliminateDelay = 3
Expected: design.md's "visible for ShowSeconds and while the title shows".   Actual: as the contract and Config's own row comment say ("at most this long, and never past its title"), the earlier time wins, and both moments hide after 3 s.
Impact: a player has 3 s to tap it, on either screen. The GM's PlayAgain walk step 3 ("press") must run within 3 s of the GAME OVER title, well inside closesIn = 6 s, or pressed reads false and the real run fails for the wrong reason.
Fix: Game Master. Press promptly in the walk. If a longer window is wanted, that is a design change: either MetaConfig's EndMomentSeconds (unowned this wave) or a contract change that lets the button outlive its moment.

#2 [LOW]: A Join right after the Lobby key can be dropped by QueueActionGap
Location: Rewards firePlayAgain -> QueueService Queue_Request handler (Config.Remote.QueueActionGap = 0.25)
Expected: Play again, then [L] Lobby, still queues.   Actual: L sends Queue_Request "LeaveMatch". The Join follows one round trip later, and with a ping under 250 ms the server drops it as too soon. The contract accepts this (no retry).
Impact: rare. A player who taps Play again and then presses L arrives in the hub unqueued and taps the mode card. Nothing breaks, and nothing is queued twice.
Fix: Game Master / contract, optional. A follow-up could delay the fire step by QueueActionGap and check again; it was not done, because it opens a second-Join race with a mode card tapped in that window.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 4552 lines (Theme 2578, Rewards 1974)
READY FOR REVIEW
