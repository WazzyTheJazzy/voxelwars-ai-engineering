<!-- Drop 2 contest server re-review 1 (2026-10-13): luau-reviewer, focused, c48f9f4 -> 6ab59b9; filed verbatim by the
     Game Master from its handback. VERDICT: PASS, 0 issues. The contest server (step 3a + fix round 1) is reviewed. -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), re-review 1 of the contest server (focused, after fix round 1)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/52-luau-reviewer-rereview-d2-1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (read: A3, A5, A6, B1, B2, B3.1-B3.7, B4, E (the walkthrough, D11, the playtester deltas), Game Master decisions 1-15, especially 12)
Task: Focused re-review of fix round 1, c48f9f4 → 6ab59b9: review 50 #1-#4 in ContestService and Game Master decision 12 in StageService (scripter report 51).
Scope: FOCUSED — 2 scripts read in full (ContestService 609 and StageService 725: 1,334 lines), 13 integration points checked; out of scope: the other 33 scripts (git diff c48f9f4 6ab59b9 on src-mirror touches only these two files and the manifest, and Studio equals the 6ab59b9 mirror 35/35), and client step 5, which is not built yet.
Completeness: every in-scope script read to its last line, counts matched: ContestService ends `return table.freeze(ContestService)` and StageService ends `return table.freeze(StageService)`, at the manifest's 609 and 725 lines. I read both in the mirror and read back Studio's changed regions with script_read (ContestService 239-247 and 304-349, StageService 602-616). My Edit hash run found 35 scripts, each equal to the 6ab59b9 manifest by class, lines, bytes and djb2.
Play session: none (get_studio_state: Edit, Edit datamodel only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed in reports/last-gate.json (committed in 6ab59b9): the run at 2026-10-13T02:23:04.071Z on the mirror written at 02:23:03.253Z checked 35 files and found 0 findings, 0 blocking.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)
- None. The task's five questions, answered in detail under VERIFIED CORRECT:
  1. #1-#4 are applied exactly as review 50's replacement code. The one extra hunk is a correct header comment (Cross-system).
  2. Decision 12 works with #2's byHarvest and with the token rule. A show that ends during the ceremony skips the line for that ceremony and never defers it. The StageService header sentence is accurate (Memory and lifecycle; Cross-system).
  3. The scripter's ISSUES #1 is accepted with no change (Cross-system).
  4. The grant's mutator, its idempotency and the transform contract are byte-identical. Only the send order moved (Data).
  5. The play evidence in report 51 matches the code at every point I checked (Cross-system).

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385 (byte-identical, djb2 2016259987). The only PurchaseFinished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386). Contest coins are free game economy, granted in ContestService.grant with no purchase involved.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading; prizes are deterministic coins by weight.
- Free text between players: none.
  - The game has no TextBox. The only TextBox in the Edit tree is Studio's own Material Picker, under RobloxPluginGuiService.
  - This round adds no text path. The display shows either Text.DisplayWeighOff or the DisplayName line from startShow; both are server-written and unchanged.
- Client-supplied amount/reward/position/outcome: none.
  - No remote was added or touched: 7 OnServerEvent handlers (GardenService:2010-2013, ShopService:422-424).
  - byHarvest is a literal at its two server call sites.
  - enter's weight is still GardenService's weightOf.

VERIFIED CORRECT:
- Security:
  - No remote, handler or FireServer site changed: the c48f9f4 → 6ab59b9 diff touches only two server modules.
  - byHarvest is never client data. onHeartbeat passes false (ContestService:348) and enter passes true (365).
    - enter's only caller is GardenService's hook call (GardenService:1334).
    - That call comes after Garden_Harvest's unchanged validation (RateLimiter 1244, slotRequest 1247, unlocked 1248, crop and reach 1254, ripe 1259) and after its update commits (1270-1317).
  - Grants are still one PlayerData.update per entrant.
    - Rows 27/28 and publish both sit behind `ok and applied` (ContestService:239).
    - Growers have no player, so they are never in entrants (292).
- Data (question 4: nothing else changed in the grant):
  - The grant's mutator (ContestService:219-238) is byte-identical to c48f9f4 (all 20 lines compared).
    - The outputs reset at its top (220).
    - lastRound is checked and set inside it (222-226).
    - The coins are whole (prizeFor).
  - The only changes in grant are the doc comment (211-214) and the move of `GardenService.publish(player)` from before the two notifies to after them (242-246).
    - notify (GardenService:382-395) only fires Ui_Notify.
    - publish (GardenService:881-895) reads PlayerData.get's copy and writes attributes, slots and the rail.
    - Neither writes the profile or calls back into ContestService. So the move changes the send order and nothing that is saved or granted.
  - PlayerData.update (PlayerData:1058-1085) is byte-identical.
    - It runs the mutator once, in pcall, on a deep copy, and commits only when reconcile leaves the draft unchanged.
    - It never yields.
    - A committed no-op returns true, so `applied` is still the send gate.
  - Idempotency is unchanged:
    - Same server: openRound moves _endsAt past now (184).
    - Two servers and rejoin: contest.lastRound inside the mutator, the session lock, and clear on leave.
  - Under #3's pcall, a throw after the commit costs that entrant only the sends still to come. The coins are saved, the next publish shows them, and lastRound blocks a second grant. As in review 50, I found no path that throws.
  - PlayerSchema and PlayerData are byte-identical; schema-guard is 0 at v2 f8bac6048cbe344a.
- Memory and lifecycle (question 2, decision 12; and #3):
  - #3:
    - task.delay(CeremonySeconds, endCeremony, _ceremonyUntil) at 318 now comes before the grant loop (319-329), and each grant runs in its own pcall with a warn.
    - Between `_frozen` being set (307) and the delay there are only attribute writes, the FireAllClients and showWeighOff, and none of them throws on these values.
    - No new connection, table or thread; still one Heartbeat connection (605).
  - Decision 12 with #2's byHarvest: no bad interaction. Both are skip guards in series, an OR. Neither writes the display, and neither bumps _displayToken.
    - On the harvest path, startShow (GardenService:1321) runs just before the hook (1334). It sets _show whenever the slot has a grown model (StageService:551-554), so there the two guards agree (the Tc drill).
    - #2 is still needed on its own. With no grown model (GardenService:1318-1323), startShow writes the harvester's line and its 30 s token, but it returns before setting _show (StageService:529-532). Only byHarvest keeps that line. Keep both guards.
    - byHarvest never suppresses a line that decision 12 wants written: it is true only when that harvest has just written its own line.
  - Decision 12 with the token rule: correct.
    - The early return leaves _displayToken on the weigh's own token. The weigh's line goes idle DisplayIdleAfterSeconds (30) after the weigh, like any weigh.
    - "The Weigh-Off!" is never written in that case, so nothing stale or orphaned is left.
    - With an idle scale the path is unchanged: the weigh-off line, then its own 6 s token, and a weigh during it replaces it (D11 case h).
  - `_show ~= nil` means the display is showing that show's own line. Only three things write the display:
    1. startShow writes its line, then sets _show.
    2. A token's idle. A weigh's 30 s token outlives its 6.6 s show, and a weigh-off's 6 s token is always replaced by the startShow that makes a new show.
    3. showWeighOff, which is now guarded.
    So the guard protects exactly the weigh-in's line. This holds while DisplayIdleAfterSeconds (30) ≥ FlightSeconds + ScaleShowSeconds (0.6 + 6), as in v99.
  - _show clears in only three places: endShow (StageService:475-481, 6.6 s after startShow), the next startShow (517-521), and clear on leave (594-600). So the guard lasts at most 6.6 s after a weigh, and a leaver's show never blocks a later weigh-off line.
  - A show that ends during the ceremony's 6 s: the line is skipped for that ceremony and never deferred.
    - showWeighOff has one caller (ContestService:316), closeRound runs once per boundary (openRound moves _endsAt forward), and endShow writes no text.
    - The weigh's line stays until its own idle, 30 s after the weigh. This is the intended behaviour.
  - Nothing interleaves. closeRound runs from Heartbeat or inside the Garden_Harvest handler, and startShow only inside that handler. Everything runs on one Luau thread with no yield.
- Cross-system (questions 1, 3 and 5):
  - Question 1, applied exactly:
    - I re-applied review 50's code blocks to c48f9f4's ContestService with my own script, in this order: #1, then #2 (which carries #3), then enter's call, then #4's two lines. Each current text was found exactly once.
    - The result is byte-identical to my review-50 scratch copy (22,402 bytes). The script is at scratchpad\rr52\apply50.mjs.
    - 6ab59b9's file differs from that copy in one hunk only: the header comment at lines 11-13 (+47 bytes, still 609 lines).
    - That hunk is correct. After #2 and decision 12, the old header's unconditional "the display's weigh-off line (StageService)" was wrong. Accepted.
    - StageService's diff is the header sentence (11-14) and showWeighOff's comment and guard (604-615), and nothing else.
    - Studio equals the 6ab59b9 mirror now, 35/35, on GameId 10770294697 and PlaceId 94361761899405:
      - ContestService: 609 lines, 22,449 bytes, djb2 2922100486.
      - StageService: 725 lines, 23,690 bytes, djb2 1657245715.
  - The extra StageService header sentence: accepted.
    - The old wording, "at each weigh-off", would now be false.
    - "unless a pumpkin is still on the scale" states the guard. The guard also covers the 0.6 s flight, because _show is set at startShow. That is what decision 12 wants: a weigh keeps its line from the moment the line is written.
    - It is a comment only.
  - Question 3, the scripter's ISSUES #1: accepted, no change.
    - The value is the close's DateTime plus CeremonySeconds. The switch is a task.delay of CeremonySeconds, scheduled in the same frame, which resumes on the first Heartbeat after the delay. So the attribute is at most one frame before the switch and, barring a wall-clock step, never after it. Measured: +16, +0, +16, +15 and about +15 ms.
    - No server code reads the attribute: endCeremony's token is the exact module value (265-268).
    - Step 5 decides "frozen" by PodiumRoundEndsAt ~= ContestEndsAt (review 50 #4), not by this value.
    - A margin key would only move the one-frame error to the other side, and it would add a tunable that no player could see.
    - The skew between os.time()/DateTime and GetServerTimeNow (1.5-2 s in Studio, review 50) is about a hundred times larger, and step 5 must handle it either way.
    - Optional doc note for the Game Master: B4's row could say "os.time()'s clock, ms".
  - Question 5, the play evidence matches the code:
    - Row 28 came before the Coins change at all five grants: T1 #15 → #16, T2 #36 → #37, Ta #16 → #17, Tb #34 → #35, Tc #63 → #64. In grant, the rows are sent at 243 and 245, then publish runs at 246.
    - The amounts match prizeFor: 130 lbs in 3rd → 26, 957 in 1st → 478, 147 in 3rd → 29, 127 in 3rd → 25. Row 27 comes only at a profile's first weigh-off (T1, Ta).
    - The Tc + 0.1 boundary harvest:
      - In frame f14581, startShow's display writes come before the round attributes (enter → advance(..., true) → closeRound → openRound).
      - NameLabel changed once, to the harvester, and still read that at Tc + 5.5.
      - The client order 26 → 28 → Coins → Thirds → Entered → 18 → 25 → 4 is closeRound's sends inside the hook, then onHarvest's group (GardenService:1346-1368). The new round's 149 lbs entry at rank 3 is enter running after the close.
    - Heartbeat closes on an idle scale (T1, Ta, Tb) wrote "The Weigh-Off!".
      - Each earlier show had ended 6.6 s after its weigh (279.170, 563.974, and case h's after 582.026), so _show was nil.
      - At T1 the display went idle 6.015 s after the close, on showWeighOff's own token.
      - At Tb, the harvest that landed 65 ms after the close replaced the line (B2).
    - T2 (decision 12, a heartbeat close with a show on the scale):
      - The harvest at T2 − 1.97 s kept its pumpkin on the scale until 404.647.
      - The close at 400.615 wrote nothing to the display.
      - NameLabel still held at 411.681. That weigh's own 30 s idle is due at 428.0.
    - The logged checks at 757.850, 758.866 and 759.867 are 1 s plus up to one frame apart. That fits onHeartbeat resetting its accumulator to 0 at each check.
  - Callers:
    - one closeRound call (338);
    - two advance calls (348 false, 365 true);
    - one showWeighOff call (316);
    - one enter path (GardenService:1334);
    - Main reaches only init, onJoin, clear and dev (121, 180, 195, 318).
  - Readers:
    - No client reads ContestCeremonyUntil or the display's text yet. WeighIn:943 uses only the ScaleDisplay part.
    - ContestRound.lanternsLit compares `now < ceremonyUntil` (40), which is safe with a fractional value.
    - No walkthrough line, D11 case or playtester delta asserts the weigh-off line over an active show (architecture 1270, 1342-1350, 1356-1363).
- Conventions:
  - Both files: --!strict on line 1, task.* only, and no wait(, spawn(, delay(, loadstring, TODO or InvokeClient.
  - No new top-level local (ContestService 52, StageService 66, the same as c48f9f4).
  - byHarvest is typed boolean in both signatures, and both call sites pass a literal.
  - Dev cleanup in Edit is complete:
    - no Dev* attribute anywhere in the DataModel;
    - ServerStorage holds only Templates (no AgentHelpers);
    - no Contest* or Podium* attribute is set in Edit.
- Not confirmed:
  - #3's pcall path was not forced. No path throws, and the services are frozen tables, so I proved it by reading.
  - #2 on its own (a boundary harvest with no grown model) was not drilled. The Tc drill proves the two guards together; reaching #2 alone would need a code change, so I relied on reading.
  - D11 cases e, f, g and i were not re-run in this round. The paths they test (the mutator, the `ok and applied` gate, clear, dev) are byte-identical to c48f9f4, and the Game Master's D1-D11 run before release covers them.
  - Live delivery order: in Studio, row 28 arrived before the Coins change, in one client frame, at all five grants. Live replication uses the same ordered stream, so the first live ceremony should agree.
  - For step 5:
    - ContestCeremonyUntil now carries milliseconds (for example 1791857316.835). Never test it for equality against whole seconds. If the client needs the exact switch, treat a nonzero value as "ceremony running" until it reads 0.
    - At a boundary harvest by an entrant, the grant's Coins change also carries the harvest's sale, and it arrives before rows 18 and 4 (Tc: 28 #63 → Coins #64 → 18 #67 → 4 #69). The Contest purse holder taken at row 28 must cover it (review 50, step 5 item 4).

WAITING ON AIDEN:
- None:
  - There is no schema, product, price or pass change.
  - Decision 12 is the Game Master's call within the architecture, not an Aiden gate.
  - Nothing suggests the live v99 game is exploitable, and the Drop 2 build is not published.

FIX ORDER: n/a

VERDICT: PASS