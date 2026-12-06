<!-- Drop 2 fix round 1 (2026-10-13): luau-scripter, review 50 fixes #1-#4 in ContestService plus GM decision 12 in
     StageService; filed verbatim by the Game Master from its handback. -->
=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), fix round 1 for the contest server (step 3a)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697). This is the live game's place; I never saved or published it.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/51-luau-scripter-fixes-d2-1.md (returned here for the Game Master to file; I did not write it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (read: A3, A5, A6, B2, B3.1-B3.5, B4, E D11, Game Master decisions 1-12)
Mode: B targeted fixes
Task: Apply review 50's fixes #1-#4 to ContestService in the review's FIX ORDER. Then apply the Game Master's mid-task addition, decision 12: StageService.showWeighOff does nothing while a scale show is active. Prove both in play.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Services.ContestService (ModuleScript, 591 -> 609 lines; 21,439 -> 22,449 bytes; djb2 1217885878 -> 2922100486) [rewrite: one guarded full-Source write, rebuilt from Studio's own lines]
  - Review #1-#4, exactly as the review's code blocks give them.
  - One more comment-only hunk in the header (lines 11-13), which the task allows: "the display's weigh-off line (StageService)" was now wrong, because a weigh still on the scale keeps its own line.
- ServerScriptService.Services.StageService (ModuleScript, 719 -> 725 lines; 23,376 -> 23,690 bytes; djb2 2863555180 -> 1657245715) [surgical: 2 hunks, in the same guarded write]
  - Decision 12: showWeighOff returns at once while `_show ~= nil`, and its comment says so.
  - I also corrected one header sentence, comment only: "puts the weigh-off line on the display at each weigh-off" became "... at a weigh-off (ContestService) unless a pumpkin is still on the scale". The addition named only the function and its comment, so this sentence is outside its letter. It is flagged here so it can be reverted if unwanted.

REMOTES:
- No remote was added, removed or rewired: 8 RemoteEvents, 7 handlers, 8 FireServer sites. remote-audit: handlers 7, callers 8, 0 findings.
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex, a?, b?, c?, d?). Fired by ContestService (26 FireAllClients; 27/28 through GardenService.notify), handled by StarterPlayer.StarterPlayerScripts.Client.Notify (unchanged).
  - Only the send order changed (#1): the grant now sends [27] and 28, then publishes. So the result rows reach the entrant before the Coins change.
- Garden_Harvest (RemoteEvent, client->server, payload: slotIndex): fired by the unchanged client, handled by GardenService. Unchanged.

INTERFACE CONTRACT:
- N/A (Mode B). One value changes form: ReplicatedStorage.ContestCeremonyUntil is now the close's DateTime in milliseconds + CeremonySeconds (for example 1791857316.835), no longer whole seconds. It is still 0 when no ceremony runs, and ContestService is still its one writer.

INSTANCES CREATED:
- None. ServerStorage DevContestRoundSeconds = 90 was set in Edit before the two Play sessions and removed afterwards.
  - A whole-DataModel scan now finds 0 Dev* attributes.
  - ServerStorage holds only Templates: no attributes and no AgentHelpers.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 2)

REVIEWER COPY CHECK (before any write):
- Studio's ContestService, the gated copy, and T-Interactive/games/giant-pumpkin/src-mirror at c48f9f4 are byte-equal: 591 lines, 21,439 bytes, djb2 1217885878.
  - The Studio inventory hash 401000726 equals studio-after-s2.txt, and the gp copy matches it 35/35.
- The reviewer's scratch copy (rev50\fix\src\ContestService.luau): 609 lines, 22,402 bytes, djb2 1797423876.
  - `diff -u` against Studio's file shows 8 hunks and nothing else: #4's declaration comment, #1's doc comment, #1's publish move, the closeRound doc and signature (#2), the `_ceremonyUntil` line (#4), the showWeighOff guard plus the delay-before-grants plus pcall loop (#2/#3), advance's doc and signature (#2), and the two advance calls (#2).
  - f1\tools\apply-review.mjs proves it mechanically. It pulls the 8 lua code blocks out of reports/v2/50 and checks that #3's blocks sit inside #2's. It then applies them to Studio's file in FIX ORDER: #1, then #2 (carrying #3), then enter's call, then #4's two lines. Each "current" text was found exactly once. The result is **IDENTICAL** to the scratch copy, byte for byte.
- My final file is the scratch copy plus the one header hunk (+47 bytes, same 609 lines).
- The write was one atomic chunk with the final content, so Studio never held a partial state. The content equals the fixes applied in order.

FIXES APPLIED:
- #1 [MEDIUM] ContestService.grant: [27] and 28 are sent first, then GardenService.publish (lines 242-246), with the review's doc comment.
  - VERIFIED: read back at lines 242-246. In play, row 28 reached the client before the Coins change at all five grants:

    | Boundary | Rows, in arrival order | Coins after |
    |---|---|---|
    | T1 (first weigh-off) | 26 #13, 27 #14, 28 #15 | #16 |
    | T2 | 26 #35, 28 #36 | #37 |
    | Ta (first weigh-off) | 26 #14, 27 #15, 28 #16 | #17 |
    | Tb | 26 #33, 28 #34 | #35 |
    | Tc | 26 #62, 28 #63 | #64 |

  - Each group arrived in one client frame, in this order.
- #2 [MEDIUM] closeRound(now, byHarvest) skips StageService.showWeighOff when byHarvest is true.
  - advance(now, byHarvest) passes it through: onHeartbeat calls advance(os.time(), false) and enter calls advance(os.time(), true).
  - VERIFIED: read back (284, 315-317, 336-338, 348, 365). script_grep finds one closeRound call and two advance calls.
  - In play at Tc + 0.1, the harvest itself closed the round. The server frame f14581 shows the display write (startShow) before the round attributes changed.
  - NameLabel changed once, to "Partydude896", and still read that at Tc + 5.5. "The Weigh-Off!" was never written.
  - Client order: 26 → 28 → (Coins) → 18 → 25 → 4.
  - Note: decision 12's guard would also have skipped this call, because the show had just started. The play test proves the two guards together; #2 alone is proven by reading.
- #3 [MEDIUM] closeRound schedules task.delay(CeremonySeconds, endCeremony, _ceremonyUntil) before the grant loop (318). Each grant runs in pcall and warns "ContestService: the weigh-off grant failed for <name>: <err>" (319-329).
  - VERIFIED by reading. Forcing a failure would need a code change:
    - ContestService, GardenService, PlayerData and StageService all return table.freeze(...), so a play chunk cannot swap a function in.
    - grant's failure paths return instead of throwing: PlayerData.update runs the mutator in its own pcall and returns false.
  - Runtime support: all five ceremonies switched 6.0 s after the close (+0 to 16 ms), and no grant-failed warning appeared.
- #4 [LOW] `_ceremonyUntil = DateTime.now().UnixTimestampMillis / 1000 + Tuning.CeremonySeconds` (306), with the declaration comment as the review gives it (109).
  - VERIFIED: the attribute carries milliseconds: 1791857316.835, 1791857406.614, 1791857586.258, 1791857676.055, 1791857766.135.
  - Compared with the podium's switch on the server (endCeremony), the switch landed 16 / 0 / 16 / 15 / about 15 ms after the attribute's value. Tc's switch time is inferred from the client's +48 ms and the 33 ms replication lag seen at the other four.
  - The old whole-second value would have been 851 / 614 / 274 / 70 / about 150 ms early.
  - So the attribute is never earlier than the switch by more than one server frame. It is not strictly at or after it (ISSUES #1).
- Decision 12 [Game Master] StageService.showWeighOff: `if _show ~= nil then return end`, then the unchanged write and idle (609-615), with the new comment.
  - VERIFIED: read back. script_grep finds one caller (ContestService:316).
  - Show active: at T2 (s3 harvested at T2 − 1.97 s), the heartbeat close wrote nothing to the display. It kept "Partydude896 | Jack-o'-Lantern Jarrahdale | 957 lbs" through T2; the show model left at T2 + 4.6, and NameLabel still read Partydude896 at T2 + 11.7.
  - Idle scale: the heartbeat closes at T1, Ta and Tb, with no harvest at the boundary, each wrote "The Weigh-Off!" with empty kind and weight lines. It went idle 6 s later (T1: 316.851).

DIFF HUNKS (Studio before -> after):
ContestService. Hunk 1 is my header fix; hunks 2-9 are the reviewer's copy.
```diff
@@ -8,9 +8,9 @@
 -- seq from a server counter above them, one entry each per round (a heavier weigh raises it). At each
 -- boundary with a player entry still here comes the ceremony: ContestCeremony to every client, the
 -- podium frozen on the closed round for Contest.CeremonySeconds, the display's weigh-off line
--- (StageService), and one grant per entrant (ContestRound.prizeFor; one PlayerData.update with the
--- coins and the contest block, once per weigh-off per profile through contest.lastRound). Growers are
--- never granted anything.
+-- (StageService; a weigh still on the scale keeps its own line), and one grant per entrant
+-- (ContestRound.prizeFor; one PlayerData.update with the coins and the contest block, once per
+-- weigh-off per profile through contest.lastRound). Growers are never granted anything.
 --
@@ -106,7 +106,7 @@
-local _ceremonyUntil = 0 -- os.time() end of the running ceremony; 0 = none
+local _ceremonyUntil = 0 -- the running ceremony's end (os.time()'s clock, ms); 0 = none
@@ -208,8 +208,10 @@
--- cannot write gets nothing and hears nothing. Then publish (coins, the counts, the gate rail), the
--- result rows and the analytics. Never yields.
+-- cannot write gets nothing and hears nothing. Then the result rows, then publish (coins, the counts,
+-- the gate rail): the rows reach the client before the coins they announce, so ContestCard can hold
+-- the purse from the result's arrival (A6), as Drop 1's harvest sends its group before publish. Then
+-- the analytics. Never yields.
@@ -237,11 +239,11 @@
 	if not (ok and applied) then
 		return
 	end
-	GardenService.publish(player)
 	if firstEver then
 		GardenService.notify(player, MESSAGE.ContestFirstEntry)
 	end
 	GardenService.notify(player, MESSAGE.ContestResult, place, coins, entry.lbs, entry.cropIndex)
+	GardenService.publish(player)
@@ -272,9 +274,14 @@
--- ContestCeremony to every client, the display's weigh-off line, one grant per entrant in rank order,
--- and the podium's switch to the open round after CeremonySeconds. Never yields.
-local function closeRound(now: number)
+-- ContestCeremony to every client, the display's weigh-off line, the podium's switch to the open
+-- round after CeremonySeconds, then one grant per entrant in rank order. The switch is scheduled
+-- before the grants and each grant runs in its own pcall, so one entrant's error never costs the
+-- others their grant and never leaves the podium frozen. byHarvest: a harvest's enter closed the
+-- round; that harvest's own weigh (StageService.startShow runs just before the hook) came after the
+-- boundary, so it keeps the display, as any weigh during the weigh-off line replaces it (B2). Never
+-- yields.
+local function closeRound(now: number, byHarvest: boolean)
@@ -296,7 +303,7 @@
-	_ceremonyUntil = now + Tuning.CeremonySeconds
+	_ceremonyUntil = DateTime.now().UnixTimestampMillis / 1000 + Tuning.CeremonySeconds
@@ -305,19 +312,30 @@
-	StageService.showWeighOff(Tuning.CeremonySeconds)
-	for _, result in entrants do
-		grant(result.player, closedEndsAt, result.rank, result.entry)
+	if not byHarvest then
+		StageService.showWeighOff(Tuning.CeremonySeconds)
 	end
 	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
+	for _, result in entrants do
+		local granted, err = pcall(grant, result.player, closedEndsAt, result.rank, result.entry)
+		if not granted then
+			warn(
+				"ContestService: the weigh-off grant failed for "
+					.. result.player.Name
+					.. ": "
+					.. tostring(err)
+			)
+		end
+	end
 end
 
--- The boundary check (the Heartbeat accumulator and enter): once now reaches the open round's end,
--- the round closes and the round that holds now opens, so an entry never lands in a closed round. A
--- long stall closes once (the skipped rounds had no entries); a clock that steps back moves nothing.
-local function advance(now: number)
+-- The boundary check (the Heartbeat accumulator, and enter with byHarvest true): once now reaches the
+-- open round's end, the round closes and the round that holds now opens, so an entry never lands in a
+-- closed round. A long stall closes once (the skipped rounds had no entries); a clock that steps back
+-- moves nothing.
+local function advance(now: number, byHarvest: boolean)
 	if now >= _endsAt then
-		closeRound(now)
+		closeRound(now, byHarvest)
@@ -327,7 +345,7 @@
-	advance(os.time())
+	advance(os.time(), false)
@@ -344,7 +362,7 @@
-	advance(os.time())
+	advance(os.time(), true)
```
StageService:
```diff
@@ -9,8 +9,9 @@
 -- Drop 2 (architecture-v2-drop2 B2): showWeighOff(seconds) puts the weigh-off line on the display at
--- each weigh-off (ContestService), then the display goes idle through the weigh's token rule. The
--- record shout's id is exported (RecordShoutId), so GardenService's FairRecord fact cannot drift.
+-- a weigh-off (ContestService) unless a pumpkin is still on the scale, then the display goes idle
+-- through the weigh's token rule. The record shout's id is exported (RecordShoutId), so
+-- GardenService's FairRecord fact cannot drift.
@@ -602,8 +603,13 @@
 -- the kind and weight lines empty, then idle after seconds through the same token rule as a weigh
--- (a weigh during it replaces it, as any weigh does).
+-- (a weigh during it replaces it, as any weigh does). While a scale show is active (a pumpkin still
+-- on the scale) it does nothing for that ceremony and is never deferred: the weigh-in keeps its
+-- line, and the podium carries the weigh-off (architecture-v2-drop2, Game Master decision 12).
 function StageService.showWeighOff(seconds: number)
+	if _show ~= nil then
+		return
+	end
 	writeDisplay(Text.DisplayWeighOff, "", "")
 	scheduleIdleDisplay(seconds)
 end
```

PLAY LOGS (Memory mode, DevContestRoundSeconds 90; the creator account, which owns all 3 passes)
- Method:
  - Times are DateTime seconds on the shared machine clock. Server entries are "time f<frame>"; client entries are "time #<seq>".
  - Recorders and timers ran in _G. Every MCP call stayed under about 5 s.
  - Every harvest came through the real Garden_Harvest from the Client, after a server standAt (5.8 studs from the PromptAnchor).
  - The server recorder's attribute handlers run deferred and read the current value. So at f14581 the ContestEntryLbs and ContestEntrants entries show end-of-frame values; the entry order is still the write order.
  - A server Heartbeat mirror of ContestService's 1 s accumulator, synced at the first close, logs the predicted checks. It matched the real closes to the frame (400.614/400.615 and 670.055).
- Session 1, about 3.7 min (Play ~1791857206 to ~1791857427), the D11 seed: coins 0, tutorialStep 6, goldenDone, slotsBought 2, records heaviest 1000 / harvests 10; s1 patch 600 → 128 lbs, s2 patch 120 → 60, s3 jarrahdale 17900 → 950, all ripe.
  - Case a (needed for c): harvest s1 at 272.570.
    - Display "Partydude896 | Patch Pumpkin | 130 lbs"; the show model sat on the scale from 272.570 to 279.170.
    - Rows: 18,1 · 22,1,…,0 · 25,3,130 · 4,1,130,130,0. Podium3 130/45671162/0.
  - Case c at T1 = 1791857310: heartbeat close at 310.836, idle scale.
    - Server: CeremonyUntil 1791857316.835. Display "The Weigh-Off!" with empty kind and weight. Coins 156 (+26 = max(15, 130 // 5)), ContestThirds 1, ContestEntered 1.
    - Client, all at 310.868: `26,1791857310,1` #13 → `27` #14 → `28,3,26,130,1` #15 → Coins=156 #16 → Thirds #17 → Entered #18.
    - DevHooks Contest at +1 s: frozen {endsAt 1791857310, top [Mabel 900 seq 3, Theo 350 seq 2, player 130 seq 4]}.
    - Switch at 316.851: CeremonyUntil 0, Podium3 120/0/1, PodiumRoundEndsAt 1791857400; the display idled at the same moment.
    - Analytics: `economy Source Coins 26 ending=156 Gameplay WeighOff_3rd`, `custom WeighOffEntered 1`, `custom WeighOffPlace 3`, `custom FirstWeighOff 1`.
    - Session: contest {lastRound 1791857310, entered 1, firsts 0, seconds 0, thirds 1}.
  - Case d and decision 12 at T2 = 1791857400: a client timer fired the s3 harvest at T2 − 2.0 (sent 398.015, landed 398.032).
    - Display "Partydude896 | Jack-o'-Lantern Jarrahdale | 957 lbs". Rank 1 (`25,1,957`). Podium1 957/player, Podium2 900/Grower 3 (Mabel), Podium3 350/Grower 2 (Theo).
    - FairRecord 21 and the shout 13 to all. Coins 76,716.
    - Heartbeat close at 400.615: CeremonyUntil 1791857406.614, and **no display write**. The show left at 404.647; NameLabel was still "Partydude896" at 411.681.
    - Grant: Coins 77,194 (+478 = 957 // 2), ContestFirsts 1, ContestEntered 2.
    - Client, at 400.649: `26,1791857400,1` #35 → `28,1,478,957,4` #36 → Coins #37 → Firsts #38 → Entered #39. No row 27.
    - Then row 2 (Restock) #40: the 90 s dev boundary 1791857400 is also a cart window (300 × 5972858). The live 600/150 rounds never land on a cart window.
    - Switch at 406.614: CeremonyUntil 0, podium 900/3 · 350/2 · 120/1, PodiumRoundEndsAt 1791857490.
- Session 2, about 4.95 min (Play ~1791857494 to ~1791857790). It ran long because the first T + 0.1 attempt lost the race and I repeated it one boundary later.
  - Seed: coins 500 and the D11 fields; s1/s2/s3 patch 600/720/840.
  - Ra entry: harvest s1 at 557.359 (130 lbs, rank 3); the show left at 563.974.
  - Ta = 1791857580: heartbeat close at 580.259.
    - CeremonyUntil 1791857586.258; display "The Weigh-Off!"; Coins 656 (+26).
    - Client 580.291: `26` #14 → `27` #15 → `28,3,26,130,1` #16 → Coins #17.
  - Case h: the timer fired s2 at Ta + 2.0 (sent 582.007, landed 582.026).
    - Display "Partydude896 | Patch Pumpkin | 147 lbs": a weigh during the weigh-off line replaces it.
    - Entry rank 3 in the new round; no Podium attribute changed.
    - Client: `18,2` · `25,3,147` · `4,1,147,147,0`. The client's PodiumRoundEndsAt stayed 1791857580 until the switch.
    - Switch at 586.274: Podium3Lbs 147, PodiumRoundEndsAt 1791857670.
  - Tb = 1791857670, first T + 0.1 attempt: **the heartbeat won**.
    - The mirror predicted a check at 670.055. The heartbeat closed then and wrote "The Weigh-Off!".
    - The harvest (sent 670.104, landed 670.120, f9180) then replaced it with the harvester's line.
    - Grant: Coins 832 (+29). Client: `26` #33 → `28,3,29,147,1` #34 → Coins #35 → `18,3` #41 → `25,3,171`.
  - Re-setup: a Rejoin seeding s1/s2 ripe at 703.1, which cleared the entry. Harvest s1 at 708.787 (127 lbs, rank 3) gave Rc its entrant; the show left at 715.402.
    - Mirror checks before Tc: 757.850, 758.866, 759.867, so the next was due at about 760.87.
  - Tc = 1791857760, **the boundary harvest**: the timer fired s2 at Tc + 0.1 (sent 760.116, landed 760.135).
    - Server, all in frame f14581, in this order: DISPLAY Name "Partydude896", Kind "Patch Pumpkin", Weight "149 lbs", SHOW + (startShow). Then RS ContestStartsAt 1791857760 and ContestEndsAt 1791857850, CeremonyUntil 1791857766.135, Coins 1304 (sale 149 + prize 25 = 127 // 5), ContestThirds 3, ContestEntered 3, and the new entry 149 at rank 3.
    - Only one NameLabel change; NameLabel read "Partydude896" at 765.500.
    - Client, all at 760.169: ContestEndsAt #60 · CeremonyUntil #61 · **`26,1791857760,1` #62 → `28,3,25,127,1` #63** → Coins #64 → Thirds #65 → Entered #66 → **`18,2` #67** → `25,3,149` #68 → `4,1,149,149,0` #69. No 27 (not a first weigh-off). Switch seen by the client at 766.183.
- Both sessions' consoles held only "PlayerData: mode Memory …" (the designed Studio notice) and the Studio Assistant's camera-reset line, which is not game code.
- Both sessions were stopped, and get_studio_state shows Edit.
- After cleanup, the Studio inventory still hashes to 2417206079: no Source changed during play.
- Notes and recorders: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d2-build\f1\play\

GATE AND 35/35:
- The gated copy (scratchpad\d2-build\gp\src-mirror) received f1\out\ContestService.luau and f1\out\StageService.luau. `cmp` shows them byte-identical to the Studio write.
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <gp>` exited 0: **MIRROR GATE PASSED, 35 mirrored scripts, 0 findings, blocking 0** (gp\reports\last-gate.json, 2026-10-13T02:00:25.851Z).
  - remote-audit 0 {handlers 7, callers 8}; exploit-lint 0; content-lint 0; schema-guard 0 (version 2, hash f8bac6048cbe344a); selene 0; stylua 0.
  - Output: scratchpad\d2-build\f1\gate-f1.txt.
- Inventory: scratchpad\d2-build\studio-after-f1.txt, 35 rows only.
  - Its djb2 (2417206079) equals the hash Studio computed over its own rows.
  - It differs from studio-after-s2.txt in exactly the ContestService and StageService rows.
- `node T-Interactive/games/giant-pumpkin/tools/mirror-from-copy.mjs studio-after-f1.txt gp\src-mirror mirror-input-f1` printed **"35 Studio scripts, 35 local matches, 0 problems"**. It wrote manifest.json and page-1.json to scratchpad\d2-build\mirror-input-f1.
- T-Interactive/games/giant-pumpkin/src-mirror was not written: git status for it is empty.
- Working files are in scratchpad\d2-build\f1:
  - orig\ and out\, the before and after sources;
  - tools\apply-review.mjs and tools\gen-chunks-f1.mjs, the write generator;
  - part-f1-1.luau, the write chunk;
  - contest.diff and stage.diff.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - The one write chunk first asserts GameId 10770294697 and PlaceId 94361761899405.
  - It then checks that both Studio sources equal the pristine copies (djb2 + bytes) and rebuilds each target from Studio's own lines plus literals.
  - It checks djb2 + bytes again and compile-checks each target with loadstring inside the chunk (nothing runs), and only then sets both.
  - It returned 725/23,690/1657245715 and 609/22,449/2922100486.
  - script_read confirms line 1 is `--!strict`, the changed regions, and the last lines `return table.freeze(StageService)` / `return table.freeze(ContestService)`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload, and every handler has a caller (R1). No remote changed: 7 handlers, 8 callers, R1 0.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was added or touched; ContestService and StageService have none.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2. No DataStore code changed; E4 is 0.
- [x] No magic numbers outside Balance (ContestService 52 and StageService 66 top-level locals, unchanged); no loadstring in game code (E3); no permission flag false (E2).
  - Both new files have no wait(, spawn(, delay(, TODO, FIXME or InvokeClient.
- [x] Instances proved: the Edit inventory has 35 scripts at their paths; the Dev* scan finds 0; ServerStorage holds only Templates.
- [x] get_console_output clean: the Edit console showed nothing new after the write, and both play sessions showed only the designed Memory notice and the Assistant camera line.

ISSUES:
#1 [LOW]: ContestCeremonyUntil can still sit up to one server frame before the podium's switch
Location: ServerScriptService.Services.ContestService:306 (the value) and :318 (task.delay to endCeremony)
Expected: Fix round 1's #4 acceptance: "not earlier than the podium's switch".
Actual:
- The switch is task.delay's resume, so it lands 0-16 ms after the value: T1 +16, T2 +0, Ta +16, Tb +15, Tc about +15 ms.
- The old whole-second value was 70-851 ms early.
Impact: Nothing a player can see. A client comparing GetServerTimeNow with the value is off by under one frame plus replication lag, and step 5 reads "frozen" as PodiumRoundEndsAt ~= ContestEndsAt (review 50 #4).
Fix: luau-reviewer / Game Master: accept as is (my recommendation). If strict order is required, luau-scripter can publish the attribute with a one-frame margin from a new Balance.Contest key; the endCeremony token stays the exact value. No change made.

WAITING ON AIDEN:
- None. There is no schema, product, price or pass change, and nothing suggests the live game is exploitable.

TOTAL: 2 scripts, 1,334 lines
READY FOR REVIEW