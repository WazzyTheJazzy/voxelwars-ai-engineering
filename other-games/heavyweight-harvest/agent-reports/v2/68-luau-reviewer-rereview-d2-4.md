=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), re-review after fix round 4 (the contest clarity pass, wired)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/68-luau-reviewer-rereview-d2-4.md (returned here, not written, as the Game Master asked)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md. I read A1, A2, A3, A5, A6, A8, B4 and B12, and Game Master decisions 20, 25, 28, 30 and 31.
Task: Re-review fix round 4. That is reports/v2/67, read whole with its four play logs and f4\diffs, against the clarity spec in reports/v2/66 (CONTENT, HANDOFF items 1-5), plus buglist #34 and #35. The round changes eight client and config ModuleScripts.
Scope: MEDIUM — 8 scripts read in full (6188 lines), 16 integration points checked. Out of scope:
- the other 32 scripts. They are byte-identical to the repo mirror at e1154ec, which passed re-review 64. The exceptions are the functions these eight call or are called by;
- GUI structure and visuals (experience-designer);
- runtime (I read the play logs and started no session).
Completeness: every in-scope script read to its last line, counts matched.
- What I read:
  - Balance 1-446, Content 1-834, FairLife 1-708, WeighIn 1-940;
  - Satchel 1-722, ActionBubble 1-751, Hud 1-982, ContestCard 1-805.
  - Each count includes the empty line after its `return`.
- Parity:
  - All eight lines/bytes/djb2 equal the Game Master's table.
  - The sum over the 40 gated files is 96455286551.
  - `diff -rq` against the repo mirror lists exactly these eight. HEAD faee2d0 differs from e1154ec only by report 67; src-mirror is unchanged.
  - My `diff -u` per script equals f4\diffs\<Script>.diff hunk for hunk.
  - f4\orig equals the repo mirror, and f4\out equals the gated copy, byte for byte.
Play session: running per the Game Master (its capture session), not started by me. As instructed, I made no Studio call and read the gated copy on disk.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Received: "clean". That is 40 scripts with 0 findings in remote-audit, exploit-lint, content-lint, schema-guard (v2, hash f8bac6048cbe344a), selene and stylua.
- I also ran the gate on a private copy (scratchpad\rr-d2-4\gp), so gp\reports\last-gate.json is untouched:
  - MIRROR GATE PASSED, 40 scripts, 0 findings, 0 blocking;
  - remote-audit: handlers 7, callers 8.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: FairLife.hostTextNow keeps a waiting priority line's slot, but the line gap it opens can then time that line out. Judgement: LATER (buglist), with the block ready.
Location: StarterPlayer.StarterPlayerScripts.Client.FairLife:497-508   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau:497)
Expected: handoff item 2 says "A waiting priority line keeps its pending slot". A5 says HostCall and HostWinners "wait out the 6-second line gap instead of being dropped".   Actual:
- hostTextNow never touches `host.pending`, so the slot is kept.
- But speak() moves `lastLineAt` to now (201-206).
- tryLine (256-261) keeps a waiting priority line in the gap only while `now - requestedAt < PriorityWaitSeconds` (6), counted from its own request.
- So a HostCall or HostWinners requested at r, and still waiting when hostTextNow speaks at t > r, is dropped at the first once-per-second check between r + 6 and t + 6.
Impact: on that client a HostCall or HostWinners bubble is never shown. It is cosmetic and rare:
- it needs a host line in the 6 s before the priority request (on live, in practice another player's shout);
- and the newcomer's first weigh-in, once per profile, landing its 1.4 s beat inside the next few seconds.
- The bell, the lanterns and the podium still mark the call.
Why LATER, not FIX now:
- it is cosmetic, rare and once per profile;
- the fix needs its own write, gate and focused re-review.
- If FairLife is touched again before release, take it then.
Fix: luau-scripter — replace FairLife.hostTextNow (the comment and the function) with the block below by exact string.
- Npc.PriorityWaitSeconds (6) is at least Npc.LineGapSeconds (6), so restarting the wait at the new line means the priority line speaks at the first check after the gap.
- Applied to a private copy: Selene 0, StyLua clean, MIRROR GATE PASSED, widest new line 100 columns.
Current code:
```lua
-- The host speaks a filled message at once: the first weigh-in's line, the contest's first word
-- (Game Master decision 31). No line gap and no head check, since the weigh-in frames its own shot,
-- so a recent shout or a pending HostCall can no longer drop it; a line still waiting keeps its
-- pending slot.
function FairLife.hostTextNow(key: string, text: string)
	local host = _host
	if host == nil or text == "" then
		return
	end
	local now = os.clock()
	speak(host, { key = key, text = text, priority = false, requestedAt = now, coveredSince = nil })
end
```
Replacement code (complete function, paste as-is):
```lua
-- The host speaks a filled message at once: the first weigh-in's line, the contest's first word
-- (Game Master decision 31). No line gap and no head check, since the weigh-in frames its own shot,
-- so a recent shout or a pending HostCall can no longer drop it. A line still waiting keeps its
-- pending slot, and a waiting priority line (HostCall, HostWinners) starts its
-- Npc.PriorityWaitSeconds again from now, so the line gap this line opens cannot time it out (A5).
function FairLife.hostTextNow(key: string, text: string)
	local host = _host
	if host == nil or text == "" then
		return
	end
	local now = os.clock()
	speak(host, { key = key, text = text, priority = false, requestedAt = now, coveredSince = nil })
	local waiting = host.pending
	if waiting and waiting.priority then
		waiting.requestedAt = now
	end
end
```

SCRIPTER'S NOTES (report 67 ISSUES #1-#3 and "Not proven in play"):
- #1 CardFirstRule says "every 10 minutes": not an issue (accept).
  - RoundSeconds is the brief's fixed ten minutes (B12: "a weigh-off every ten minutes (brief)").
  - The string is report 66's measured, approved copy ("exact strings").
  - In Studio, DevContestRoundSeconds changes only the server's round, not Balance, so a {minutes} fill from Balance would also read 10 there.
  - Changing RoundSeconds would be a design change that reopens this line anyway, since its width was measured at 14 px. The Game Master may note the pairing in decision 31.
- #2 Buglist #24 was not applied: LATER, and #24 stays open as written.
  - It is comments only, with no run-time effect.
  - It is not in decision 31's list, and half of it is in Podium.
  - Apply all four blocks in one write at the next Podium or WeighIn touch.
- #3 A resume skips its flights in one case: not an issue (accept). It needs the original card's flights (at 0.35 s) to see a newer `_showToken`:
  - A moment cannot do that: a full weigh-in holds the lock for at least 3 s plus ShowWaitSeconds.
  - A panel can only by opening within 0.15 s of the card showing and closing before 0.35 s. That is two taps on different controls; BagButton only opens.
  - Even then the Contest holder clears itself after 3.5 s (Hud.holdPurse 333-342) and the purse counts the replicated Coins (renderPurse 319-328). Nothing is lost or doubled; only the flight animation and the bag wiggle are skipped.
- Not proven 1 (the Placed-first card's two beats): not an issue, proven by reading (VERIFIED CORRECT, Cross-system). Not confirmed 2 gives the drill.
- Not proven 2 (the join caption for a returning newcomer): not an issue, proven by reading. Not confirmed 3.
- Not proven 3 (#34 in play): not an issue. Satchel.onSecond (493-523) is byte-equal to re-review 64's 31-line block (diffed). Not confirmed 4.
- Not proven 4 (#3's clamp with a bubble under a showing caption): not an issue, proven by reading. Not confirmed 5.
- The harness's CameraType reset lines come from the Assistant's execute_luau, not from the game. Not an issue.

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (byte-identical to e1154ec).
  - The only purchase-finished connection is the server's PromptGamePassPurchaseFinished (MonetizationService:386).
  - No client file has one (grep of the 40 gated files).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading (MonetizationService:13), and weigh-off prizes are server coins. Unchanged.
- Free text between players: none.
  - No script references TextBox (grep of the 40 gated files).
  - The post-play Edit preflight reads textboxes=0 (f4\studio-postplay-f4-preflight.txt). I made no Studio scan.
  - All new text is fixed Content copy shown on this client only: the CaptionLabel, the card's lines and the host's DisplayBubble.
  - Nothing contest-related sits beside a Robux price:
    - Robux appears only on the satchel's Treats tab (Copy.TreatPrice, Satchel:241).
    - The caption is a child of RoundMarker, which hides on Treats (Hud.markerInRow 148-150, through syncMarker). Log A 84-92 and capture A3 show only the purse and the chip on Treats.
    - The result card leaves when any panel opens (ContestCard:793-801), and a resume waits for every panel to close (tryShow 548-551).
- Client-supplied amount/reward/position/outcome: none.
  - No remote or handler changed (remote-audit: handlers 7, callers 8).
  - The 8 client FireServer calls are the same as at e1154ec; only line numbers moved in ActionBubble (363-387) and Satchel (674).
  - The diff adds no FireServer, InvokeServer or Remotes line.

VERIFIED CORRECT:
- Security: the change is display-only, on the client.
  - The `first` flag still comes only from server row 27: Notify:219, then ContestCard.firstEntry, then result:603.
  - A resume is a table.clone of the Result on screen (ContestCard:441), so it can only re-show what the server sent.
  - Places, coins and the kept counts stay server-owned.
- Data: no DataStore, profile or schema change (schema-guard v2, hash f8bac6048cbe344a). The client saves nothing.
- Memory and lifecycle:
  - Connection ledger over the diff:
    - no Connect, Once, RunService or Instance.new is added;
    - the only new scheduling is nine one-shot task.delay calls, each token-guarded.
  - ContestCard, the two beats and the turn:
    - show (515-518) schedules the turn at SettleSeconds + CardFirstBeatSeconds (4.35 s) and the leave at 8.35 s for every first card, First or Placed; any other card keeps CardHoldSeconds (520).
    - turn (409-419) returns unless the card and `_current` exist, `token == _showToken`, and the card has not begun to leave (`token ~= _leftToken`).
    - It sets `_beat` and `_beatAt` before dressing.
    - Log A 42-49: beat 1 at 96823.143, beat 2 at +4.356 s, hidden at +8.563 s.
  - No stuck `_showing`:
    - It is set at 490 and cleared only in leave's delayed end (472).
    - Every show schedules a leave (507, 518, 520), and leave's guards (430-433) make the timed and the early leave idempotent.
    - No show can start while `_showing` (540), so the delayed end's token check (461) never skips the reset.
    - Nothing added to show can throw after 490: ClientState.copy and find never throw, and allGrowers reads typed numbers.
  - The resume is queued only on an early leave of a first card:
    - leave (436-446) requires `early == true` (passed only by the Moment and Panel handlers, 789 and 798), `current.first`, and `_beat < BEAT_TWO or os.clock() - _beatAt < CardFirstBeatSeconds / 2`.
    - The timed leaves (507, 518, 520) pass no second argument.
    - It is inserted at index 1. At most one exists at a time, because the shown result left the queue in tryShow (561).
    - A resume is re-queued only by another early send-off within 2 s of its show, so it is bounded by the player's own panels and weigh-ins.
  - Hud's caption:
    - one `_captionToken` per caption (574-575). The hold's leave tween and the hide both check it (590-602).
    - A newer caption cancels the old hide. Its bump replaces a running leave tween on the same Scale (TweenService cancels the older tween on a property), and Fx.bump settles back to 1 (Fx:108-119).
    - Holds in the logs are 4.55-4.59 s: A 50-51, A 83-92, B 61-64.
  - The pending kind is one string, consumed only when syncMarker turns the marker visible (169-173).
    - Every write of the marker's Visible is in syncMarker (165) or initMarker (882), so a pending kind cannot be stranded while the marker shows.
  - The clamps: FairLife.hudBottom (230-233) and ActionBubble.hudRow (517-524) read the cached Face rectangle only while marker.Visible and caption.Visible.
    - Four numbers and locals, no table.
    - hudRow runs per frame in place (568-571). hudBottom runs only in headClear, for a pending line.
    - Hud adds no per-frame work; ClientState.ribbons() allocates only on caption events.
- Cross-system:
  - Coins and CardCount on a resume:
    - The resume branch (504-509) returns before `_shownCount += 1`, the CardCount hook and flights (510-514).
    - leave resets only CardKind and CardBeat (470-471).
    - The only purse hold is at ContestCard.result:595, so a resume neither flies coins again nor releases another result's Contest holder.
    - Logs B 63 and C 48 read count=1 on the resume.
  - Decision 25:
    - tryShow's first-result branch (549-551) is unchanged, and the clone keeps first = true, so a resume waits for any panel however long.
    - drop() (554-558) is reachable only for a non-first head, and later results queue behind the resume.
  - allGrowers (204-215) needs the snapshot to exist, `snapshot.endsAt == result.endsAt`, exactly 3 places, and every `grower > 0`.
    - endsAt is the ceremony row's a, kept by both Podium.ceremony (903) and ContestCard.noteCeremony (570).
    - Podium stores only filled places (885-899), and grower is a typed number, 0 for a player (Podium:39-47).
    - An untied result (endsAt 0) or a later ceremony's snapshot gives CardFirstDetail. That is true for any First form, which has place 0.
  - The mini podium (318) shows when `(far or result.first) and snapshot ~= nil and snapshot.endsAt == result.endsAt`.
    - It is set once per show (497), not at the turn.
    - Log A shows mini=true at 80.4 studs, and log C at 0.0 studs.
  - The Placed-first card, proven by reading:
    - formOf (186-188) gives Placed before First.
    - Beat 1 keeps CardPlaced over CardPlacedDetail, with Prize, CardCount + 1 and the flights (236-242, 510-514).
    - The turn swaps only the detail to CardFirstRule (243-245), and the rosette stays the place rosette (276).
    - An early send-off resumes it as Placed on beat 2 with the rule (494-496, 504-509).
  - Hud:
    - newcomer() (524-527) is false until ContestEntered is published (ClientState.ribbons 737-749), and true while entered < MarkerCaptionEntries (3). Log A (g), with entered 3 and 4: no caption at the call, at a place change or at a card's leave.
    - showCaption (552-603) returns unless `_markerOn`, so nothing shows before the first result: the first minute stays clean. In logs A-D the caption stays hidden through every first weigh-in.
    - The text is chosen when the caption shows: Call only while `_pips == 5`; Place from the current `_place` ("Place" for 1-3, "Entered" for 4, nothing at 0).
    - Triggers:
      - captionNext (770-772) shows "Next" after PopSeconds. It is called from ContestCard.leave (475-477, only when no resume was queued, after revealMarker) and drop (531, after revealMarker);
      - onRibbons (722) calls it once per session on the first published counts, only when it turns the marker on;
      - renderPlace (639-643) shows "Place" after 1 s on a change after the first draw;
      - renderPips (690-693) shows "Call" beside glowAtCall.
  - FairLife.hostTextNow (501-508):
    - It speaks at once and runs once per profile (WeighIn.hostLine 462-469, weigh.first).
    - It writes no `pending`, so it cannot starve or reorder the one-slot queue.
    - A waiting non-priority line is lost in either version (the old hostText replaced it).
    - Its one side effect is #1. Log D 15-27: FirstWeighIn 2.178 s after HostCall.
    - ClientState.fill returns a text without placeholders unchanged (427-438).
    - Row 23 reaches only WeighQueue as a fact (Notify:47-56, 204-205), so the new text appears only as the host's bubble.
  - Satchel.onSecond: MomentGui is typed in ClientState.Guis (93-99). Satchel.onSecond runs before ContestCard.onSecond in FairClient's second steps (201, 204), and both are pcall'd (209-218).
  - Content and Balance:
    - every string is byte-equal to report 66 CONTENT (scripted compare; the separator is U+00B7, already in use);
    - Copy goes 93 → 97 rows, Messages stays 28 (FirstWeighIn still row 23), and Attributes goes 77 → 79 (CardBeat, CaptionKind);
    - Balance.Contest has CardFirstBeatSeconds 4 (192), MarkerCaptionSeconds 4 (201) and MarkerCaptionEntries 3 (202);
    - #35's two lines (193-194) match re-review 64;
    - every new key has a reader: CardFirstBeatSeconds in ContestCard 435, 507, 516 and 518; MarkerCaptionSeconds in Hud 590; MarkerCaptionEntries in Hud 526; CardFirstRule, CardFirstGrowers and CardFirstDetail in dress; MarkerCaptionNext and MarkerCaptionCall in Hud; CardBeat and CaptionKind as hooks;
    - Balance.Audio.PlaceTag exists (420).
  - The 16 integration points checked:
    1. ClientState: find, copy, fill, ribbons, setHook, busy and endMoment's lock, the panel API, and the deferred, pcall'd section flush.
    2. Fx: tween, bump, popIn.
    3. Podium: snapshot and ceremony.
    4. Podium.viewMark.
    5. Sfx's Audio rows.
    6. FairClient: init order, the second steps and the render steps.
    7. Notify: FACTS routing, showNext and rows 26-28.
    8. WeighQueue: `first`, and that the first weigh-in is always full.
    9. WeighIn: hostLine's call site, beginFull's closes and stepAside, and the skip handler.
    10. Hud: stepAside, stepBack, markerIcon and revealMarker.
    11. Satchel: currentTab, selectTab and Treats.
    12. Stall: no Robux.
    13. GardenService: the FirstWeighIn notify (1360).
    14. MonetizationService.
    15. Balance: Npc, Motion, Gift and WeighIn.
    16. Parity with the Game Master's Studio read.
- Conventions:
  - `--!strict` is on line 1 of all eight, and the code uses task.* only (no wait, spawn or delay calls, no loadstring, no TODO).
  - There are three new Balance keys. New code constants are named handoff locals with comments (CAPTION_*, TURN_PEAK, BEAT_ONE/BEAT_TWO), as these modules already do.
  - Every added line is 100 columns or less.
  - Strict types by reading: no error found. The new code uses only idioms already in reviewed scripts:
    - a forward-declared local assigned by `function name()` (ContestCard:372);
    - refinement in `and` chains and early-return guards;
    - table.clone on a typed record (GardenService.settledCopy 508-509, GoalPicker.doneView 282-283);
    - UDim2 subtraction (Hud.renderChip 466).
- Not confirmed:
  1. The Luau strict type check. No analyzer exists on this machine, and I made no Studio call. Check: open Studio's Script Analysis on the eight scripts and expect 0 errors.
  2. The Placed-first card in play. Drill: a fresh profile, then a first pumpkin seeded over Fern's 120 lbs (the drills' Rejoin path, never d10), weighed before T. Expect:
     - at T + 2.4 s: CardKind "Placed", CardBeat 1, "3rd place!" with CardPlacedDetail, CardCount 1;
     - at about +4.4 s: CardBeat 2 and the detail "Top 3 win rosettes every 10 minutes";
     - at about +8.6 s: the card hidden, then CaptionKind "Next".
  3. The returning newcomer's join caption. It needs a saved profile with contest.entered 1 or 2 in a new session (not Memory mode, never DevStoreTag d10). Expect RoundMarker.Visible true at join and, about 0.2 s later, CaptionKind "Next" for about 4.55 s.
  4. #34 in play. Use re-review 64's Not confirmed 1 drill, now expecting OpenTab "Gift" only after MomentGui.ContestCard.Visible is false.
  5. The clamps. While a newcomer's caption shows, bring the action bubble or a host or keeper head up under the pill. Expect the bubble's top at or below the Face's bottom + Bubble.EdgeMarginPx (8), and the NPC line deferred while the head is above it.
  6. #1's path. On a dev round, have the host speak (a shout or RareRestock) 1-5 s before lantern 5, then fire the first weigh-in so its 1.4 s beat lands while HostCall waits.
     - Today: LastLineKey goes to FirstWeighIn and never to HostCall.
     - With the block: HostCall about 6 s later.
  7. Pre-existing, outside this round's spec: a skip tap before 1.4 s loses the first weigh-in's new line.
     - The skip ends WeighIn's timeline before hostLine (waitUntil 602-605). The full-screen SkipButton is live on the first weigh-in (684), though its hint is hidden (SkipHintFromHarvest 2).
     - Steps 2 and 3 (the card's rule, the caption) still explain the contest, and A3's skip rule does not promise the line.
     - Check: tap MomentGui.WeighIn.SkipButton 0.6-1.3 s into a first weigh-in; LastLineKey keeps its previous value.
     - Whether a skip should still say the line is a call for the Game Master and experience-designer.
  8. An accepted race, by reading: a resume queued behind the moment lock can lose the frame the lock frees to the gift pop. Satchel.onSecond runs first in the second steps. The resume then waits for the gift panel to close (decision 25): delayed, never dropped.

WAITING ON AIDEN:
- None:
  - no schema, product, price, pass or questionnaire change, and the client sends nothing new;
  - nothing suggests the live game is exploitable, and Drop 2 is not published.

FIX ORDER: n/a. #1 is LATER (buglist LOW) and independent. If the Game Master takes it now: one exact-string replacement in Client.FairLife, then the mirror, mirror-gate and a focused re-review of that function.

VERDICT: PASS