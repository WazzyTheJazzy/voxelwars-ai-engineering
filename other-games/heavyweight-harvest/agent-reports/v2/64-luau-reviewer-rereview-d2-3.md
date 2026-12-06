=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), re-review after fix round 3 (the first weigh-off card is never dropped)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/64-luau-reviewer-rereview-d2-3.md (returned here and not written, as the Game Master asked)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md. Read:
- A2, A6, A8 and A13;
- B4 rows 26-28 and the client hooks;
- B9's ContestCard entry (770-775). ContestCard is NEW, so B10 has no entry for it;
- B12's Contest rows;
- Game Master decisions 20, 21, 24 and 25.
Task: Re-review fix round 3 (reports/v2/63, read whole with its play logs, plus the full logs f3\play\session1-log.txt and session2-log.txt): Client.ContestCard goes from 689 to 698 lines in three hunks.
Scope: FOCUSED — 1 script read in full (698 lines), 12 integration points checked; out of scope: the other 39 scripts, which are byte-identical to the repo mirror at c34ba4f and were reviewed through re-review 58. The exceptions are the functions ContestCard calls or is called by, and Satchel.onSecond for the scripter's note #1.
Completeness: every in-scope script read to its last line, counts matched.
- ContestCard: I read lines 1-697. Line 697 is `return ContestCard`, and the final newline makes 698 lines by Studio's count.
- 25530 bytes, djb2 672443159. This equals the Game Master's Studio read and the scripter's inventory row.
- `diff -u` against the repo mirror (c34ba4f: 689 lines, 24885 bytes, djb2 3909922707) gives exactly report 63's three hunks.
- The other 39 files are byte-identical to the repo mirror: `diff -rq` lists ContestCard only.
- The djb2 sum over the 40 files is 77332436027, the Game Master's figure.
Play session: running per the Game Master (its capture session), not started by me. As instructed, this run made no Studio call; it read the gated copy on disk.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Received: "clean". That covers 40 scripts, with 0 findings in remote-audit, exploit-lint, content-lint, schema-guard (v2, hash f8bac6048cbe344a), selene and stylua.
- My own run used a private copy of the gated tree (scratchpad\rr-d2-3\gp), so the Game Master's gp\reports\last-gate.json is untouched:
  - MIRROR GATE PASSED, 40 scripts, 0 findings, 0 blocking;
  - remote-audit: handlers 7, callers 8.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: The gift pop-up can open over a First card already on screen, and decision 20 then sends the card off early (scripter's note #1). Judgement: LATER (buglist), with the block below ready.
Location: StarterPlayer.StarterPlayerScripts.Client.Satchel:493-518 (Satchel.onSecond)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/Satchel.luau:493)
Expected: no automatic panel cuts the First card's hold short.
- Decision 25 makes this card the contest's only introduction.
- A6 says it settles in, holds 4 s, then leaves into the marker.
- Decision 20's send-off answers a panel the player opens.
Actual: the pop's gate checks only busy() and openPanelName() (506-508), and ContestCard's Panel handler (686-694) sends any showing card off when a panel opens.
- So a gift that is still unpopped when the card shows can pop during the card's 4.55 s on screen.
- That needs TutorialStep ≥ 6, the gift ready, and no stretch of 3 s since then that was idle, not busy and with no panel open. Idle counts taps, clicks, keys and walking (ClientState:253-260, 783-785).
- The likely sequence:
  - the player has a panel other than the gift open (the stall, for example) across T, and the First card waits behind it;
  - the player closes the panel, and the card shows in that frame;
  - the player stops to read;
  - the gift opens about PopIdleSeconds (3 s) after the close tap, and the card leaves after about 3 of its 4.35 s.
- It is shorter if the player was already idle before the card showed.
- This is confirmed by reading only: report 63's drills stayed at TutorialStep 3, so the gift never armed.
Impact: the introduction is shortened, not lost.
- The card still shows (CardKind "First"), flies into the marker and reveals it, and the coins are already counted. Decision 25's three guarantees hold.
- The window is narrow.
- The fix lives in Satchel, outside this round's one-module scope, and needs its own write, gate and capture. So this is LATER, not FIX now. If Satchel is touched before release anyway, apply it in that round.
- The same class is already accepted: the stall's first-visit auto-open (ActionBubble.onRender 603-611, which calls Stall.openOnce at TutorialStep 3), from re-review 58's Not confirmed 3, and it stays accepted.
  - The block below does not cover it.
  - openOnce fires only when the player enters the stall zone, so deferring it would need a re-trigger. I do not recommend changing it this drop.
Fix: luau-scripter — at the next Satchel touch (buglist LOW), replace Satchel.onSecond with the block below, so the pop also waits while MomentGui.ContestCard is visible.
- That wait is at most SettleSeconds + CardHoldSeconds + LeaveSeconds, about 4.55 s.
- The block reads the GUI because Satchel cannot require ContestCard: ContestCard requires Hud (ContestCard:34), and Hud requires Satchel (Hud:27).
- I applied it to a private copy of the gated tree: Selene 0, StyLua clean, MIRROR GATE PASSED, and every new line is 100 columns or less.
Current code:
```lua
-- Once per server second: the gift pop rule (A4), once per session. While onboarding runs
-- (TutorialStep below Balance.Tutorial.DoneStep: the plant, weigh, stall buy and replant) the pop
-- waits, so it never competes with the trail to the stall and back; the Gift tab's dot still shows
-- the gift. TutorialStep is saved, so a return visit that has not replanted yet waits the same way;
-- once onboarding is done the A4 rule runs unchanged.
function Satchel.onSecond()
	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
		return
	end
	if ClientState.step() < Balance.Tutorial.DoneStep then
		_popAfter = nil -- a welcome back during onboarding does not pop later; the idle rule does
		return
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil then
		return
	end
	local Gift = Balance.Gift
	local afterWelcome = _popAfter ~= nil and os.clock() >= _popAfter
	local settled = ClientState.sessionSeconds() >= Gift.PopMinSessionSeconds
		and ClientState.sold() >= 1
		and ClientState.idleSeconds() >= Gift.PopIdleSeconds
	if afterWelcome or settled then
		_popped = true
		Satchel.open("Gift", 0)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- Once per server second: the gift pop rule (A4), once per session. While onboarding runs
-- (TutorialStep below Balance.Tutorial.DoneStep: the plant, weigh, stall buy and replant) the pop
-- waits, so it never competes with the trail to the stall and back; the Gift tab's dot still shows
-- the gift. TutorialStep is saved, so a return visit that has not replanted yet waits the same way;
-- once onboarding is done the A4 rule runs unchanged. It also waits while the weigh-off's result
-- card is on screen (MomentGui.ContestCard by its Visible; Satchel cannot require ContestCard,
-- which requires Hud, which requires Satchel), so this automatic panel never sends that card off
-- early; decision 20 is for a panel the player opens.
function Satchel.onSecond()
	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
		return
	end
	if ClientState.step() < Balance.Tutorial.DoneStep then
		_popAfter = nil -- a welcome back during onboarding does not pop later; the idle rule does
		return
	end
	local card = ClientState.find(ClientState.guis().MomentGui, "ContestCard", "GuiObject")
	local cardUp = card ~= nil and card.Visible
	if ClientState.busy() or ClientState.openPanelName() ~= nil or cardUp then
		return
	end
	local Gift = Balance.Gift
	local afterWelcome = _popAfter ~= nil and os.clock() >= _popAfter
	local settled = ClientState.sessionSeconds() >= Gift.PopMinSessionSeconds
		and ClientState.sold() >= 1
		and ClientState.idleSeconds() >= Gift.PopIdleSeconds
	if afterWelcome or settled then
		_popped = true
		Satchel.open("Gift", 0)
	end
end
```

#2 [LOW]: Balance's comment on CardPanelWaitSeconds still describes the drop for every result (scripter's note #2). Judgement: LATER (buglist), comment only.
Location: ReplicatedStorage.Shared.Config.Balance:192   (mirror: src-mirror/ReplicatedStorage/Shared/Config/Balance.luau:192)
Expected: the row states decision 25's exception, as ContestCard's header (9-13) and tryShow's comment (429-432) now do.
Actual: "with the stall or satchel open it waits this long, then drops". That is right for every result except a first weigh-off's.
Impact: none at run time; someone reading only Balance misreads the rule. It is not FIX now: writing Balance for a comment would change the shared config's hash mid-release with no visible change for players.
Fix: luau-scripter — at the next Balance touch, insert two comment lines above the row; no value changes. Selene 0 and StyLua clean in the private copy.
Current code:
```lua
		CardPanelWaitSeconds = 20, -- with the stall or satchel open it waits this long, then drops
```
Replacement code (block, paste as-is):
```lua
		-- CardPanelWaitSeconds: a first weigh-off's result (row 27) never drops; it waits for the
		-- panel however long (Game Master decision 25).
		CardPanelWaitSeconds = 20, -- with the stall or satchel open it waits this long, then drops
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (byte-identical to c34ba4f).
  - The only purchase-finished connection is the server's PromptGamePassPurchaseFinished (MonetizationService:386).
  - No client file has one (grep of the 40 gated files).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading (MonetizationService:13), and weigh-off prizes are server coins. Unchanged.
- Free text between players: none.
  - No script references TextBox (grep of the 40 gated files).
  - This round changes one ModuleScript and no GUI.
  - I made no Edit scan this run, because I made no Studio calls. Re-review 58's Edit scan found 0 TextBoxes.
- Client-supplied amount/reward/position/outcome: none.
  - ContestCard has no FireServer, InvokeServer or Remotes reference.
  - No remote, handler or FireServer site changed (remote-audit: handlers 7, callers 8, 0 findings).

VERIFIED CORRECT:
- Security: the change is display-only, on the client.
  - The `first` flag comes from server row 27: Notify:218-219, then firstEntry (472-475), then result (498).
  - It changes only how long a card waits. The server still owns every place and every coin.
- Data: the client saves nothing, and the schema is unchanged (schema-guard v2, hash f8bac6048cbe344a).
- Memory and lifecycle:
  - No new connection, table, timer or field. The early return adds no state.
  - While a First waits, the queue grows by at most one row per round the player enters with a panel open. That is bounded by the session.
  - `_showing` still cannot stick, because show and leave are unchanged.
- Cross-system (the Game Master's checks):
  1. A First result is never dropped by the panel wait, and every other result still is.
     - `_queue` is touched only at 124 (declared), 434 (head read), 450 (drop), 456 (show) and 493 (insert).
     - The only drop() call (451) comes after the new `if result.first then return end` (444-446). So a First leaves the queue only through show() (456-457).
     - Every other result reaches the unchanged panelSince and drop block (447-454).
     - Drill (b) agrees: showAt was about T2 + 2.54 and panelSince was set there. The drop came on the first whole server second after +20 s (T2 + 23.04). CardCount stayed 1, the bag wiggled and the marker bumped.
  2. The card shows when the panel closes, by two independent paths.
     - Section Panel:
       - closePanel clears `_panel` before it marks the section (ClientState:363-368);
       - the deferred flush pcalls each handler (271-287);
       - ContestCard's handler calls tryShow (686-694);
       - Satchel.close and Stall.close call closePanel at once, before their 0.2 s hide (Satchel:381-405, Stall:302-328);
       - in both sessions the card showed in the frame of the close click (89388.778 and 89988.977).
     - The once-a-second check: FairClient's Heartbeat runs ContestCard.onSecond, which calls tryShow, every whole server second. Each run is pcall'd, and the connection is never disconnected (FairClient:204, 227-236).
     - The one-shot task.delay at the row (504) is only the first call.
     - `_panel` cannot get stuck:
       - only Satchel and Stall call openPanel (Satchel:364, Stall:277);
       - `_panel == name` implies that panel is Visible, because open sets both and the hide timer runs only when a close is not interrupted by a reopen;
       - the ScreenGuis are ResetOnSpawn false (architecture-v2 B9).
     - A full weigh-in closes both panels when it starts (WeighIn:669-671). The First then waits only for the moment lock (the Moment handler, 680-685).
  3. The queue stays in order, and nothing is lost.
     - tryShow reads only `_queue[1]`, so a later result waits behind a waiting First.
     - A later result starts its own panelSince only once it is at the head (447-448). Then it shows or drops by A6.
     - A drop is never silent: it releases the purse holder, wiggles the bag and pops the marker (423-427).
     - A waiting First blocks nothing, because `_showing` stays false:
       - Notify.showNext (91-95, `ContestCard.showing()`) behaves as before;
       - the Moment handler (680-685) behaves as before;
       - WeighIn and Podium read nothing from the queue.
  4. The marker stays hidden while a First waits, and only leave() and drop() reveal it.
     - Hud shows the marker only when `_markerOn or _staged` (markerInRow 129-131, through syncMarker 134-147).
     - `_staged` is set only in markerIcon (611-626), which only ContestCard.leave (370) and revealMarker (641) call.
     - `_markerOn` is set by revealMarker (642), which only leave (392) and drop (426) call.
     - The one other setter is onRibbons (591-607). It acts once per session, on the first non-nil read:
       - that read happens at join, where publishPlayer writes ContestEntered 0 for a fresh profile (GardenService:817);
       - so the grant's change from 0 to 1 never reaches it.
     - stepAside and stepBack touch the marker only through syncMarker, or when it is already visible (446-481).
     - Logs: the marker read vis=false from the row until the card left, in both sessions (89350.890 to 89393.141, and 89951.047 to 89993.340).
  5. The purse never double-counts or loses coins.
     - holdPurse takes a fresh token. Its timer clears the holder after PurseHoldMaxSeconds (3.5 s) only if the holder was not taken again in the meantime (Hud:306-315).
     - renderPurse counts the replicated Coins once no holder is left (292-301), so a hold only delays the display.
     - A First card whose flights run more than 3.5 s after the row finds isHolding false and takes the "counted in already" branch (346-354). The logs show the count-up at 89354.429-89354.973 and no purse line after the card.
     - A card that shows sooner flies its coins in as before.
     - One edge, found by reading only:
       - if a later round's result takes "Contest" again within the 3.5 s before a long-waiting First shows, the First's flight releases that hold;
       - the later coins then count in with the wrong card's flight;
       - that is cosmetic and never a double count. It also needs a panel held open across a boundary while the player enters through a quick weigh-in.
  6. Decision 20 is unchanged.
     - The Panel handler (686-694) and leave (361-395) are outside the diff.
     - tryShow returns at 435-437 while `_showing`, so the new branch never runs for a card already on screen.
  7. The play evidence agrees with the code.
     - Drill (a), run twice:
       - there was no drop at T + 22.4 s;
       - the card showed in the close frame with CardKind "First" and CardCount 1;
       - it stayed on screen 4.56 s (SettleSeconds 0.35 + CardHoldSeconds 4 + LeaveSeconds 0.2);
       - the marker was staged at 0.01, then popped.
     - Drill (b): as in check 1.
  - The 12 integration points checked:
    - Hud's purse holders and marker paths;
    - ClientState's moment lock, panel API, deferred flush, idleSeconds and ribbons;
    - Satchel's open, close, onSecond and Panel hook;
    - Stall's open, openOnce, close and Panel hook;
    - WeighIn's full-moment start;
    - Notify.showNext and the routing of rows 26-28 (Notify:214-224);
    - FairClient's second steps and Heartbeat;
    - GardenService.publishPlayer;
    - ActionBubble.onRender's stall auto-open;
    - Balance:
      - Contest: ResultAtSeconds 2.4, CardHoldSeconds 4, CardPanelWaitSeconds 20, PurseHoldMaxSeconds 3.5;
      - Gift: PopMinSessionSeconds 60, PopIdleSeconds 3, PopAfterJoinSeconds 4;
      - Motion: SettleSeconds 0.35, LeaveSeconds 0.2;
    - MonetizationService, for kid safety;
    - parity with the Game Master's Studio read.
  - Note for the Game Master (tooling, not a code issue): the gated copy's src-mirror\.mirror-manifest.json still holds the pre-fix ContestCard row.
    - That row reads 689 lines, 24885 bytes, hash 3909922707, with `at` 07:19:16.668Z. That is why the gate's header names that time.
    - The gate passes because it reads the files themselves.
    - scratchpad\d2-build\mirror-input-f3\manifest.json has the new row: 698 lines, 25530 bytes, hash 672443159.
    - Write the repo mirror from mirror-input-f3 with write-mirror.mjs --prune, not by copying gp\src-mirror. Otherwise the committed manifest, which stage-diff reads by default, keeps the old hash.
- Conventions:
  - `--!strict` is on line 1, and `result.first` is the typed `boolean` field (54).
  - The code uses task.* only, with no wait(, spawn(, delay(, loadstring or TODO.
  - There is no new tunable or constant.
  - The new comments are 100 columns or less and name decision 25. They are true against the code: the coins count in when the holder clears itself, and the marker stays hidden until the card leaves.
- Not confirmed:
  1. #1's path in play.
     - Drill: start a fresh profile and finish onboarding to TutorialStep 6. Open the stall before T and keep it open past T + 2.4 s, then close it and stop all input.
     - Today, expect SatchelGui.Satchel OpenTab "Gift" about 3 s after the close tap, and MomentGui.ContestCard CardKind "" sooner than 4.55 s.
     - With #1's block, expect OpenTab "Gift" only after ContestCard.Visible is false.
  2. A later result queued behind a waiting First, proven by reading only.
     - Drill: keep the satchel open across two boundaries, with a round-2 entry made by a quick weigh-in.
     - On closing, expect CardKind "First" (CardCount n+1), then the round-2 card (n+2) after the First leaves.

WAITING ON AIDEN:
- None:
  - There is no schema, product, price, pass or questionnaire change, and the client sends nothing new.
  - Nothing suggests the live v99 game is exploitable, and Drop 2 is not published.

FIX ORDER: n/a for this verdict. #1 and #2 are LATER (buglist, LOW) and independent. Apply each at the scripter's next touch of Satchel or Balance, then run the mirror, mirror-gate and a focused re-review.

VERDICT: PASS