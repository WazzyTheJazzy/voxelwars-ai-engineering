<!-- Drop 2 client re-review (2026-10-13): luau-reviewer, focused, 0e9a443 -> f72d0ec; filed verbatim by the Game Master from
     its handback. VERDICT: PASS (1 LOW: comment drift, buglist #24, at the next touch). All code reviews now PASS. -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), focused re-review of client fix round 2
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/58-luau-reviewer-rereview-d2-2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md. I read Game Master decisions 18–21 first, then A3, A5, A6, B9 and B10 where the fixes touch them.
Task: Focused re-review of client fix round 2 (reports/v2/57). It applies review A (55) and review B (56) as decisions 18–21 merge them, over the diff 0e9a443..f72d0ec.
Scope: FOCUSED — 6 scripts read in full (4,635 lines), 12 integration points checked; out of scope: the server and the other 14 client modules, except the functions these six call or are called by.
- Lines per script: Podium 1263, WeighIn 938, ActionBubble 735, ContestCard 689, FairLife 681, Notify 329.
- The server is byte-identical to its reviewed state, which I confirmed by hash below.
Completeness: every in-scope script was read to its last line, and the counts match the manifest.
- Each script ends `return <Module>` at the manifest's line count.
- Studio equals the mirror at f72d0ec: 40 of 40 by bytes and djb2.
  - I ran my own Edit hash after a place guard (10770294697 / 94361761899405).
  - There are 0 extra scripts, no ServerStorage.AgentHelpers, and no Dev* attribute on ServerStorage.
- The issue's lines were re-read with script_read in Studio (Podium 11-21 and 934-967, WeighIn 12-19 and 794-801). Every other line cited comes from the mirror, which hashes equal to Studio.
Play session: none (get_studio_state: Edit, Edit datamodel only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The committed reports/last-gate.json:
  - ran at 2026-10-13T07:19:17.622Z on the mirror written at 07:19:16.668Z (complete, 40 of 40);
  - checked 40 files: 0 findings, 0 blocking.
- My own run on the six changed files, with the game's selene.toml and stylua.toml: Selene 0.29.0 gives 0 errors, 0 warnings and 0 parse errors, and StyLua --check is clean.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: Four comments name only the old hand-over paths, and hopFrom's says a between-moments pop-on re-arcs, which it never does
Location: StarterPlayer.StarterPlayerScripts.Client.Podium:11-21 and 934-938; Client.WeighIn:12-19 and 796-797   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Client/Podium.luau:11 and :934, WeighIn.luau:12 and :796)
Expected: After decision 18, the module headers and the two hand-over comments name every path that takes this player's pumpkin from the scale:
- a join (an arrival, the hop, the re-fill);
- drawNow at the ceremony row;
- WeighIn.onRender's hand-over once the podium owns the show.
They should also say the own entry waits through the moment lock (busy()).
Actual:
- Podium:14-15 says the own entry waits "for the moment to end". It now waits for the lock to end.
- Podium:19-21 and WeighIn:17-18 name only the re-fill.
- WeighIn:796-797 names only "The ceremony's re-fill". Since decision 18, the ceremony row's drawNow also triggers that hand-over: 0.3–1.0 s after T in all four drill runs of report 57. A pop-on before a queued moment triggers it too.
- Podium:937-938 says an entry that "popped on between two moments" arcs again from cframe. It does not:
  - that pop owned its show (arrivalOf gives the pop its show at Podium:422-423, and join owns it at 442-444);
  - so WeighIn.onRender (798-801) hands the copy over on the next moment's first frame;
  - hop (563-567) then returns on run.hopped.
  - The re-arc runs only for an entry drawn while no show carried its weight. See VERIFIED CORRECT (3a).
Impact:
- None at run time.
- A reader who debugs a copy leaving the scale at row 26, or at a moment's first frame, finds comments that say it cannot happen.
- A drill written from hopFrom's comment would wait for an arc that never comes.
Fix: luau-scripter — at the next touch of Podium and WeighIn, replace these four comment blocks. They change comments only, no code.
- Podium grows by 6 lines and WeighIn by 2.
- I applied all four to scratch copies: Selene gives 0 errors and 0 warnings, and StyLua --check is clean, with the game's configs.
Current code (Podium:11-21):
```lua
-- Between ceremonies the standings follow the replicated Podium attributes (ClientState.contest()),
-- never while they are frozen: an entry that stays keeps its step, one that moves slides, a player's
-- new entry hops from the scale at its show's LandAt + PodiumHopAfterLandSeconds (the show is hidden
-- here from then; this player's own entry waits for WeighIn's hand-over, hopFrom, or for the moment
-- to end, then pops on), a grower swaps with its trolley pumpkin by a fade (decision 10), and an entry
-- that leaves hops off. Names come from the Player by UserId (PlateNameAway once that player has gone)
-- or Content.FairGrowers. The server owns every standing; this module only draws them.
-- Hooks: Map.Hub.Podium ShownRound and CeremonyPhase; ClientFx.Podium.PodiumPumpkin1..3 Lbs, UserId,
-- Grower. hopFrom answers whether the podium took the pumpkin, and WeighIn drops its copy the moment
-- the re-fill owns this player's show (ownsShow), so a pumpkin weighed during a ceremony is never on
-- the scale and on the podium at once (client part 1, ISSUE #1).
```
Replacement code (Podium, replaces 11-21, paste as-is):
```lua
-- Between ceremonies the standings follow the replicated Podium attributes (ClientState.contest()),
-- never while they are frozen: an entry that stays keeps its step, one that moves slides, a
-- player's new entry hops from the scale at its show's LandAt + PodiumHopAfterLandSeconds (the show
-- is hidden here from then; this player's own entry waits for WeighIn's hand-over, hopFrom, or for
-- the moment lock to end, then pops on), a grower swaps with its trolley pumpkin by a fade
-- (decision 10), and an entry that leaves hops off. Names come from the Player by UserId
-- (PlateNameAway once that player has gone) or Content.FairGrowers. The server owns every standing;
-- this module only draws them.
-- Hooks: Map.Hub.Podium ShownRound and CeremonyPhase; ClientFx.Podium.PodiumPumpkin1..3 Lbs,
-- UserId, Grower. hopFrom answers whether the podium took the pumpkin. Every draw of a player's
-- entry takes the show on the scale that carries its weight (join: an arrival, the hop, the
-- re-fill; drawNow: the ceremony row, a joiner's first view), and WeighIn drops its copy the moment
-- the podium owns this player's show (ownsShow), so a pumpkin weighed in a round's last seconds or
-- during a ceremony is never on the scale and on the podium at once (client part 1, ISSUE #1; Game
-- Master decision 18).
```
Current code (Podium:934-938, the comment above `function Podium.hopFrom`):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: the entry of exactly this weigh
-- (userId and lbs) hops onto its step from cframe. False, and nothing is taken, while a ceremony runs
-- (the re-fill takes it then) or when the shown podium no longer holds this weigh's entry (pushed off,
-- or replaced by a heavier harvest since): WeighIn keeps its copy. An entry already drawn (it popped on
-- between two moments) arcs again from cframe, so the copy never just vanishes from the scale.
```
Replacement code (Podium, replaces 934-938, paste as-is):
```lua
-- WeighIn hands this player's pumpkin over at PodiumHopAtSeconds: the entry of exactly this weigh
-- (userId and lbs) hops onto its step from cframe. False, and nothing is taken, while a ceremony
-- runs (the re-fill takes it then) or when the shown podium no longer holds this weigh's entry
-- (pushed off, or replaced by a heavier harvest since): WeighIn keeps its copy. An entry drawn
-- before its show was on the scale (that draw could not take the show) arcs again from cframe, so
-- the copy never just vanishes. An entry drawn while its show was on the scale took the show at
-- that draw, and WeighIn handed its copy over then (ownsShow), so no hop comes for it.
```
Current code (WeighIn:12-19):
```lua
-- fairgoers at each show's LandAt. The weigh-off (architecture-v2-drop2 A3, B10): the host's line
-- starts at HostLineAtSeconds (#22); when the harvest set or raised the entry (a ContestEntry rank)
-- and it is not the first weigh-in, the place tag drops from the display at PlaceTagAtSeconds
-- (ContestCard), and a top-three pumpkin hops onto its podium step at PodiumHopAtSeconds (Podium
-- takes the copy's pose; the copy goes and the camera returns at ReturnAtPlacedSeconds), unless a
-- ceremony runs: then the podium's re-fill takes it, and the copy goes the moment the podium owns its
-- show, so the player's pumpkin is never in two places. A skip pops the tag and hands the copy over
-- at once. The server owns every number.
```
Replacement code (WeighIn, replaces 12-19, paste as-is):
```lua
-- fairgoers at each show's LandAt. The weigh-off (architecture-v2-drop2 A3, B10): the host's line
-- starts at HostLineAtSeconds (#22); when the harvest set or raised the entry (a ContestEntry rank)
-- and it is not the first weigh-in, the place tag drops from the display at PlaceTagAtSeconds
-- (ContestCard), and a top-three pumpkin hops onto its podium step at PodiumHopAtSeconds (Podium
-- takes the copy's pose; the copy goes and the camera returns at ReturnAtPlacedSeconds), unless a
-- ceremony runs: then the podium takes it at the ceremony row (a weigh in the round's last seconds,
-- Game Master decision 18) or at the re-fill, and the copy goes the moment the podium owns its
-- show, so the player's pumpkin is never in two places. A skip pops the tag and hands the copy over
-- at once. The server owns every number.
```
Current code (WeighIn:796-797, inside WeighIn.onRender; each line starts with one tab, as in the source):
```lua
	-- The ceremony's re-fill (Podium) took this pumpkin from the scale while the moment still runs: the
	-- copy goes the moment the podium owns the show, so the pumpkin is in one place at a time.
```
Replacement code (WeighIn, replaces 796-797, paste as-is; each line starts with one tab):
```lua
	-- The podium took this pumpkin from the scale while the moment still runs (the ceremony row,
	-- the re-fill, or a pop-on before this moment began): the copy goes the moment the podium owns
	-- the show, so the pumpkin is in one place at a time.
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385.
  - MonetizationService is byte-identical (djb2 2016259987).
  - The only purchase-finished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386). No client file has one, and Satchel's buy path only prompts (Satchel:250-258).
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385. Main:120 only calls MonetizationService.init.
- PolicyService: not applicable. There are no paid random items and no trading; weigh-off prizes are deterministic server coins (ContestRound.prizeFor, ContestService:217).
- Free text between players: none.
  - There are 0 TextBoxes in StarterGui, ReplicatedStorage, Workspace, ServerStorage, StarterPlayer and ReplicatedFirst (Edit scan).
  - This round adds no text path. The notice wait reads only NoticeCard.Visible, and FairLife's lines stay Content keys.
- Client-supplied amount/reward/position/outcome: none.
  - The 8 FireServer sites are textually unchanged: ActionBubble 358, 364, 370, 376, 382; Satchel 147, 669; Stall 251.
  - No remote was added. remote-audit counts handlers 7 and callers 8.

VERIFIED CORRECT:
- Security:
  - The diff has no remote, handler or FireServer change.
  - All 11 server scripts hash equal to the manifest. The server is untouched since re-review 52 and reviews 55 and 56.
  - The new client reads are all local: NoticeCard.Visible, the open panel name, the moment lock and ContestCard's showing flag. Nothing new is sent.
- Data: the client saves nothing.
  - The new state is session-only: ContestCard `_notice` (138), WeighIn OWN_SHOW_NAME (103) and Podium LIT_COLOR (117).
  - No schema, product or server change (SCHEMA_VERSION 2).
- Memory and lifecycle:
  - No new connection. The Panel handler replaces `tryShow` in the one ClientState.on registration made at init (ContestCard:677-685).
  - Podium.onRender walks `_leaving` backwards (1045-1047), which is safe:
    - stepDisplay's done is only park(display), which removes the current spare (311-322);
    - takeSpare (324-331) is never reached from a step, so no index is skipped or read as nil.
  - LIT_COLOR and OWN_SHOW_NAME are built once, and hudRow builds no table (ActionBubble:497-513, 555-558).
  - dropPriorityLine only clears a field (FairLife:298-303).
- Cross-system (the four judgements):
  - (1) Every fix is applied exactly as its review's code, as the decisions merge them.
    - Every replacement fence of review B occurs verbatim in the new sources (15 fences: #1 ×2, #2, #3 ×3, #4 ×4, #5 ×5).
    - From review A, #3 (startFull), #4 (LIT_COLOR, updateLanterns, onRender) and #5 (dropPriorityLine, greetAt, comeBackStroll) occur verbatim.
    - A#4's makePulseLight line reads `light.Color = LIT_COLOR` (Podium:1197).
    - A#6's four lines and the blank after them are gone. Nothing in the mirror or the repo calls Podium.lanternsLit.
    - Decision 18: drawNow is B#2's block (Podium:505-540, own at 523-528). It is code-identical to A#2's; the two differ only in the comment.
    - Decision 19:
      - hopFrom is review B's block, `(userId: number, lbs: number, cframe: CFrame)` (Podium:934-967);
      - it is keyed on `string.format(KEY_PLAYER_FORMAT, userId, lbs)` and keeps the re-arc loop;
      - ownJoinWaits tests `ClientState.busy()` (634-649), B#3's block, code-identical to A#1's;
      - WeighIn.hop calls `Podium.hopFrom(localPlayer.UserId, run.weigh.lbs, copy:GetPivot())` (WeighIn:569). It is the only caller, by mirror and repo grep;
      - review A's optional-lbs variant is not used, as decided.
    - Decision 20: any open panel sends a showing card off (ContestCard:677-685), and leave's comment says so (353-356).
    - Decision 21 needs no code, and none changed.
    - The diff touches only the six named files:
      - git diff --stat 0e9a443 f72d0ec over src-mirror lists ActionBubble, ContestCard, FairLife, Notify, Podium and WeighIn, plus the manifest (its header and those six rows);
      - the 26 hunks equal report 57's diff (136 changed lines, identical).
  - (2) The merge has no broken seam.
    - In Podium, review A's hunks never share a line with review B's:
      - A: LIT_COLOR (117), the lantern writes (717, 719, 1080, 1197), the backwards walk (1045-1047) and the deletion;
      - B: drawNow (505-540), ownJoinWaits (634-649) and hopFrom (934-967).
    - Everything the re-arc loop uses is defined above it: join (433), showOf (336), KEY_PLAYER_FORMAT (100), PumpkinLook (30) and `_shown` (147).
    - LIT_COLOR follows Tuning (90), and no `litColor` local is left.
    - WeighIn's argument order matches the new signature.
    - Read for --!strict:
      - hopFrom's arrival literal fits the Arrival type;
      - hudRow returns (boolean, number, number, number);
      - startFull now returns a boolean on every path, so the old valueless return in a `: boolean` function is gone.
  - (3a) B's re-arc branch, drawNow's ownership and WeighIn's onRender hand-over never hand a copy over twice.
    - handOver (WeighIn:545-557) sets run.hopped and clears run.copy and run.pin. hop returns on run.hopped (566), and onRender's hand-over needs run.copy and not run.hopped (798). So each run hands over once, whichever path comes first.
    - The re-arc never follows a drawNow:
      - drawNow runs only at a ceremony row (Podium:904-906) or a joiner's first draw (1120-1131);
      - hopFrom returns false while inCeremony (940-942);
      - a moment (≤ 3.4 s plus the 0.6 s ease) cannot outlast a ceremony (about 8 s).
    - Every draw that finds this weigh's show on the scale owns it:
      - join through arrivalOf (414-431; own at 442-444), including the own entry's pop;
      - drawNow (523-528);
      - the re-fill (853).

      WeighIn.onRender then takes the copy on its next frame. So the re-arc runs only for an entry drawn while no show carried its weight. There it is correct:
      - ContestService.enter keeps an entry only for a strictly heavier weigh (ContestService:367), so the key names one pumpkin;
      - join re-dresses that pumpkin, owns its show and arcs from the copy's pose;
      - WeighIn destroys the copy in the same call.
    - busy() closes the gap between queued moments:
      - endMoment sets the 0.5 s lock (ClientState:341-347);
      - afterFull starts the next full weigh after task.delay(0), or 0.2 s per quick stamp ahead of it (WeighQueue:77-87);
      - only 3 or more quick stamps ahead (0.6 s) outlast the lock. That needs 4 harvests in flight at a moment's start, since the bubble, the prompts and world taps are off while busy (ActionBubble:151, 454, 684);
      - even then there is one pumpkin: the pop owned the show, and the copy goes at the moment's first frame. That is the case hopFrom's comment gets wrong (#1).
    - The server builds the show, then the entry, then fires Harvest in the same frame (GardenService:1321-1368). So an own full weigh's entry waits for its own hop: dueAt holds it to LandAt + 1.8 s, then busy() holds it. That is why report 57's six moments never reached the branch.
  - (3b) A card leaving on a panel works with the first-result marker reveal on Treats.
    - Satchel.open marks section Panel through openPanel and selectTab (Satchel:360-374, 345-347). The flush is deferred (ClientState:289-294), so the handler sees the open panel and its tab. Hud's Panel handler is registered before ContestCard's.
    - On Seeds, Index or Gift, or with the stall open:
      - leave stages the marker at MIN_POP, so it shows and is laid out (Hud:611-626);
      - the card flies into it, and revealMarker pops it 0.2 s later (630-645).
    - Straight onto Treats (ActionBubble.treat 388-391, the pass-plot sign tap 465):
      - markerInRow is false (Hud:129-131), so staging keeps the marker hidden;
      - the card shrinks to 0.2 toward the marker's last spot for LeaveSeconds;
      - revealMarker then sets `_markerOn` and PopScale 1 while the marker stays hidden (646-648);
      - the marker appears in place, at full size, when Treats closes (839-843; `_laidOut` is cleared at 144-146).

      This matches review B's note and decision 20.
    - A second Panel mark during the leave is ignored (`_leftToken`, ContestCard:359). When a panel closes, the handler only calls tryShow.
    - `_showing` cannot stick: only show() moves `_showToken`, and show() needs `_showing` false, so leave's delayed reset always runs.
  - (3c) The NoticeCard wait cannot deadlock in either direction.
    - The two waits need opposite values of one flag:
      - the card waits on the notice only while it is not showing (tryShow checks `_showing` first, 429-436);
      - the notice waits on the card only while `_showing` is true (Notify:93).
    - Neither release depends on the other:
      - the notice closes on NoticeSeconds (6 s) or its CloseButton, and NoticeCard.Visible falls with Notify's `_showing` in the same delayed step (Notify:72-88, 113-117);
      - the card leaves on its hold timer, a moment or a panel.
    - Both cards are direct children of MomentGui (Edit: NoticeCard ZIndex 20, ContestCard ZIndex 5). FairClient passes the same MomentGui to both inits, ContestCard first (158-160, 165-167).
    - A due card gets the first turn when both wait on the lock: ContestCard.onSecond runs before Notify.onSecond (FairClient:204-205), and ContestCard's Moment handler is registered first.
    - Starvation is bounded:
      - only a queue of notices can hold a due card (closeNotice's delayed showNext starts the next one at once);
      - a notice waits for at most one card (≤ 4.55 s).
  - (3d) dropPriorityLine is right when a ceremony meets the host's greet, in either order.
    - Greet first, ceremony after: no priority line can exist.
      - toPodium is refused while she greets (FairLife:424-426), and namesBeat skips when she is not at the podium (Podium:786-789).
      - clearBeat's homeFromPodium is a no-op (FairLife:447-454).
      - The greet ends on its own token (379-383) or at the first plant (672-676).
    - Call or ceremony first, greet after: a pending HostCall or HostWinners is cleared.
      - `pending` is the only holder; tryLine re-reads it each second (240-260, 574-583), and nothing else captured the line. So it is never said at the gate.
      - greetAt's `host.fade = nil` (374) also cancels a toPodium fade whose done would request HostCall (435-442). comeBackStroll's fadeTo (407) replaces that fade.
    - The gate's own line then follows v1's gap rule (245-249, 275-281).
  - (4) The play evidence in report 57 agrees with the code.
    - Drill A#1/B#3:
      - At A + 2.4 s, hopFrom(uid, 303) finds no :303 key (B had raised the entry to 362). A keeps its copy, LastHop stays 0, and A ends at ReturnAtSeconds 3.0.
      - B starts 0.66 s later (EaseCamSeconds 0.6 + task.delay(0)), with no podium change in the gap (busy()).
      - At B + 2.41 s, hopFrom takes the undrawn key: `_handOver` is set, applyDiff runs, and B's entry arcs from the copy's pose.
      - Theo slides, and Fern's spare shrinks in GrowerSwapSeconds 0.3 (677.378 → 677.689).
      - B ends at 3.42 s (ReturnAtPlacedSeconds).
    - Drill A#2/B#2:
      - drawNow is logged 3 ms after row 26, and the copy goes one render frame later (onRender hand-over, LastHop = rank 1).
      - The show stays hidden until the server removes it (about harvest + 6.6 s).
      - The moment ends at 3.42 s, and the card shows at the lock's end (done + 0.5 s ≈ T+3.65–3.70).
      - I opened the run-4 capture. The scale is empty, and Step1 holds "1 Partydude896 1,301 lbs", with Mabel 900 and Theo 350 beside it. The host is at the podium, all five pips are lit, and the display keeps the weigh's line (decision 12).
    - Drill B#1: the card is hidden 0.189 s after the satchel is seen open. That fits LeaveSeconds 0.2 between two Heartbeat samples at about 26 fps. CardCount stays 7.
    - Drill B#5: the card shows at the next server second after the notice left (+0.62 s), and the queued notice shows at the next second after the card left (+0.43 s).
    - Studio holds no leftover Dev* attribute and no AgentHelpers (my Edit read).
  - Integration points checked (12):
    - ClientState's moment lock, panel API and deferred flush;
    - WeighQueue.afterFull and the startFull contract;
    - Hud's marker functions and Panel handler;
    - Satchel.open, selectTab and currentTab;
    - ActionBubble's Treats and stall openers and its busy gating;
    - FairClient's init and step order;
    - GardenService.onHarvest's order;
    - ContestService.enter's strict raise;
    - MomentGui's layering (Edit read);
    - the Balance timings: ShowWaitSeconds 0.5, LeaveSeconds 0.2, SettleSeconds 0.35, CardHoldSeconds 4, NoticeSeconds 6, ReturnAtPlacedSeconds 3.4, EaseCamSeconds 0.6, GrowerSwapSeconds 0.3, HopSeconds 0.6, LineGapSeconds 6, PriorityWaitSeconds 6, GreetHoldSeconds 20;
    - hopFrom and lanternsLit callers (mirror and repo grep);
    - Studio parity.
  - Documentation note for the Game Master (not an issue): architecture-v2-drop2.md still shows the old hopFrom signature, at line 767 (B9, `hopFrom(userId, cframe)`) and line 871 (B10, `Podium.hopFrom(localUserId, copy pivot)`). Decision 19 (line 1537) overrides both, and the code follows the decision.
- Conventions:
  - --!strict is line 1 of all six scripts, and the code uses task.* only.
  - No wait(, spawn(, delay(, loadstring or TODO appears in the diff.
  - The new constants derive from existing ones: LIT_COLOR from Balance.Contest.PulseLightHex, OWN_SHOW_NAME from SHOW_FORMAT. There is no new tunable.
  - Names are descriptive.
- Not confirmed:
  1. Review B's re-arc branch in play. It needs an own entry drawn while no show carried its weight, and the server's order (3a) keeps that out of normal play. It is proven by reading under (3a).
  2. Decision 18's other boundary cases:
     - a weigh in the last ~0.6 s before T: the copy goes in mid-flight at row 26;
     - a first weigh-in that places top three at the boundary: the copy goes, and LastHop and LastPlaceTag stay 0, because contestRank returns 0 for a first weigh-in (WeighIn:518-520);
     - a queued full moment whose entry the frozen podium shows: the copy goes at that moment's first frame.

     All three follow decision 18's one-pumpkin rule, with the camera on an empty scale until ReturnAtPlacedSeconds. A capture on the before/after board would judge them. Drill for the first-weigh-in case:
     - Rejoin with a fresh profile (DevHooks).
     - Harvest a first pumpkin heavier than Fern's 120 lbs at ContestEndsAt − 0.8 s.
     - At T + 3 s on the Client, expect LocalTransparencyModifier 1 on every part of Show_<UserId>, MomentGui.WeighIn LastHop 0 and LastPlaceTag 0, and a PodiumPumpkinN whose UserId is this player's.
  3. Decision 20 when a panel opens straight onto Treats:
     - The card shrinks for LeaveSeconds over the Treats page.
     - If Treats opens within about 1.35 s of the card (SettleSeconds + 2 × CoinFlySeconds), the coin sprites and the rosette sprite still fly through FlyLayer over the page, for at most 0.5 s each. FlyLayer is in MomentGui, DisplayOrder 40.
     - This is the same send-off a full weigh-in gives, which the decision names. The before/after board can judge it.
     - The stall's first-visit auto-open (ActionBubble:606-610) also sends a showing card off, as "any panel" intends.
  4. A queue of several notices (PurchaseThanks, PassActive, NotSaved) holds a due card for NoticeSeconds + LeaveSeconds each, with no drop. This is rare and cosmetic. The coins still count in by Hud's 3.5 s clear.
  5. A#3 (a forced throw in beginFull) and A#5 (a greet inside the line gap after a podium line) were proven by reading in report 57. My reading agrees: (3d) covers A#5, and startFull returns true at WeighIn:722.

WAITING ON AIDEN:
- None:
  - There is no schema, product, price, pass or questionnaire change, and the client sends nothing new.
  - Nothing suggests the live v99 game is exploitable, and Drop 2 is not published.

FIX ORDER: n/a for this verdict. Apply #1 (LOW, comments only) at the scripter's next touch of Podium and WeighIn, then run the usual mirror and mirror-gate.

VERDICT: PASS