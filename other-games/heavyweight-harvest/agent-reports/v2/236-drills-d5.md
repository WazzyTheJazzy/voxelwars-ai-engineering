# 236: D5, the fair's drills for Drop 5's core games (luau-scripter, 2026-10-25)

**Result: 79 of 79 checks PASS, none FAIL.** Edit ended clean: no Dev attribute anywhere, the kits removed, 67 scripts with the same djb2 sum as before the night, and Studio in Edit.

- **What ran:** the plan `drills/d5-fair-drills.md` (report 232; committed in 375622e; 281,724 bytes, djb2 3978528864).
- **Who and where:** luau-scripter, at the Game Master's request (decision 84: no Balance change tonight). Studio 243a5d40-e977-4672-8c47-bb1fe08dd8d9, place Heavyweight Harvest (94361761899405), account Partydude896 (45671162).
- **When:** Sun 25 Oct 2026, 22:43 to 23:21 UTC, about 38 minutes with E0, E1, E2 and E4. Studio showed Edit with no DevPlayLock when the night began: roblox-playtester's Test 8 session had ended.
- **Drill stores:** Studio drill stores `GiantPumpkinPlayer_v1_Studio_d5xa` to `d5xd` only.

## Deviations from the plan text

1. **Assumption 0 failed: `loadstring()` is not available in a play datamodel through the MCP.**
   - **What happened:** S0 errored at once with "loadstring() is not available" (Server datamodel, session A). In Edit, E0's own `loadstring` compile check had worked.
   - **The fallback:** every session used the plan's written fallback. The server kit file itself (14,230 bytes) was sent as S0, and the client kit file itself (23,919 bytes) as C0. No drill block changed.
   - **What E0 still did:** its ServerStorage kits (DevD5KitS1, DevD5KitC1-2) served only E2's precondition. The night's last E4 removed them.
2. **The sessions ran about 8 minutes each, not 5.** The cause is the fallback's 38 KB of kit text per session:

   | Session | Start (E2) | End (E4) |
   |---|---|---|
   | A | 22:48:35 | ~22:56 |
   | B | 22:57:12 | ~23:04 |
   | C | 23:05:04 | ~23:12 |
   | D | 23:12:56 | ~23:20 |

   No session was split. A split would have sent the kits a second time, and the playtester's session had already ended.
3. **`AGENT "luau-scripter"` in E2 and E4**, not `"game-master"`, so the lock named who held it. Both were the same in every pair, and every E4 removed its own lock.
4. **D3 was sent once, after the races.** Instead of re-sending D3 until it stopped saying WAITING, four small read-only client waits (up to 45 s each for `_G.D5RacesDone`) ran first. They return the same information without re-sending 5 KB each time.
5. **Read-only calls outside the plan.** None of them wrote anything:
   - the opening lock and attribute read: `lock nil | running false | attrs: none | utc 2026-10-25 22:43:24`;
   - a transport test in Edit: a literal string came back as `9,120,10,9,9,121,10`, so tabs and line feeds arrive intact;
   - `server _G.D5KitS persists: true`, after the fallback S0;
   - in session C, when the census watcher took its censuses: `start at 1792969675 (revealAt 0, hits 0) | before at 1792969704 (revealAt 1792969770, hits 0) | after at 1792969770 (revealAt 0, hits 0)`. So "after" was taken in the reveal's own second, not at C3's Rejoin.

## The assumptions, as the night found them

| # | Held? | What the night showed |
|---|---|---|
| 0 | No | The fallback above was used. |
| 1 | Yes | DevHooks Fair answered State, Result, Featured, Rounds, Race and Guess exactly as written. |
| 2 | Yes | Every race (R1-R8) started `via FairTest start`; `Fair_Start direct` never appeared. FairPlay pinned and released the rider, and every race ended with FairTest "done". |
| 3 | Not triggered | No round was left by FairPlay. |
| 4 | Yes | `_G` lasted between calls in both datamodels. The background threads ran to the end: R4, R7/R8, the census watcher, the director, the recorder and D2's four races. |
| 5 | Yes | The server's finishAt sat 0.055-0.059 s above the schedule, the remote's latency. |
| 6-10 | Yes | — |

## The Edit calls

**E1, before the night:**

`E1 PASS | 67 scripts (expected 67), djb2 sum 141290392332 (expected 141290392332) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | AgentHelpers none | Balance and Main rows: all present | Remotes 14 RemoteEvents, Fair_* 4 | missing modules: none | step 3b: Regatta present, GuessStand present, Ducklings present | Dev attributes in Edit: none`

**E0:**

`E0 kits on ServerStorage: server 14230 bytes in 1 parts (djb2 3254956013), client 23919 bytes in 2 parts (djb2 241158672), both compile`

## Session A (tag d5xa): the closed fair, the leavers and #64. 20 of 20 PASS

- `E2 session A: lock luau-scripter 1792968515 (found nil) | GiantPumpkinPlayer_v1_Studio_d5xa fresh | DevSeasonClock 1794657600 (Sat 14 Nov 12:00:00 UTC) | DevContestRoundSeconds nil | DevSimulateLive true | DevSeedJson {"tutorialStep":6,"coins":1000,"daily":{"lastDay":20751,"tile":1}} | os.time 1792968515 (Sun 25 Oct 22:48:35 UTC)`
- S0 (the plan's): `loadstring() is not available`. Fallback S0, the server kit: `D5 server kit installed: Partydude896 (45671162), store GiantPumpkinPlayer_v1_Studio_d5xa, the Fair op answers, Balance as the plan assumes`
- Fallback C0, the client kit: `D5 client kit installed: Partydude896, PatchIndex 1, FairOpen false, FairTest present`

**A1 (Server)**
- `D25.1 PASS | DataState Ready | FairOpen=false FairDay=20771 FairFeatured=2 FairPrize=6 FairPaused=false | dev State open false, live true, liveEnabled false`
- `D25.2 PASS | stand and duckling attributes: none | Runtime.Guess.Mystery false | Mill Pond race attributes: none | signs 3, enabled 0 | player fair attributes: none | card attributes (published while closed, read by nothing open): CardDay=20771 CardHoles=0 CardPunched=0`
- `D25.3 PASS | DevHooks Fair Result regatta 380 while closed: {"cleared":false,"day":20771,"full":false,"gameIndex":3,"holes":0,"holesAdded":0,"newBest":false,"newPennants":{},"pennantCoins":0,"pennantTier":0,"prizeCoins":0,"prizeIndex":0,"prizePaid":false,"prizeSeeds":0,"punched":false,"recorded":false,"tier":0,"todayBest":false} | baseline SaveNow saved`
- `D26.1s PASS | at the start (DistributedGameTime 184 s) | groups registered true, FolkRigs-Characters collide false, Default and Characters-Characters collide true | Hub.People 101 parts, off FolkRigs: none | character 19 parts, off Characters: none`

**A2 (Client)**
- `D25.4 PASS | Fair_Start(3, 0), 3 x Fair_Input(1, 0), Fair_Leave on the dock; Fair_Guess(50) 6.6 studs from the GuessAnchor; 1.5 s on DuckSpot 1 | FairRound nil, RaceState nil, GuessDay nil, DucksFound nil | Ui_Notify rows 31-37 since: none`
- `D25.6 PASS | the closed fair on this client: GameGui enabled false, CardGui enabled false, the bubble offered the regatta on the dock false, GoalChip GoalKind FirstRibbon`
- `D26.1c PASS | walk round 1, at the start (DistributedGameTime 235 s): Fairgoer1 closest 0.2 (walked through), states none; Fairgoer2 closest 0.2 (walked through), states none; Fairgoer3 closest 0.3 (walked through), states none; Fairgoer4 closest 0.0 (walked through), states none; Host closest 0.2 (walked through), states none | taps: the keeper: Keeper UpperTorso (FolkRigs); Fern: Fairgoer1 UpperTorso (FolkRigs) | this client sees: Hub.People 101 parts, 0 off FolkRigs; character 19 parts, 0 off Characters`

**A3 (Server)**
- `D25.5 PASS | the store against A1's baseline (lastSeen aside): none | DevHooks Fair Rounds: {} | FairRound nil | coins 1000, fair {"card":{"day":0,"holes":0,"introDay":0,"prizeDay":0,"punched":0},"ducks":{"day":0,"found":0,"fullDays":0,"home":0},"guess":{"day":0,"lbs":0,"revealAt":0,"trueLbs":0}}`
- `D25.7 PASS | FairOpen true after 0.16 s | dev State open true, live false | GuessOpen=true GuessCrop=jarrahdale GuessDayShown=20771 | Mystery true | DuckDay 20771, spots {1:7,2:4,3:15,4:16,5:3} (spotsFor {1:7,2:4,3:15,4:16,5:3}) | RaceState Idle | signs lit 3 of 3 | GuessDay=0 GuessRevealAt=0 DucksFound=0 DucksHome=0 DuckFullDays=0`

**A4 (Client)**
- `D19.6 PASS | R6 via FairTest start, lane 3, GO 3.08 s after the start | strokes sent 3 | Fair_Leave at 2.54 s | row 34 (34, 3, 0, 0, 0), 0.12 s after the leave | FairRound now "" | R7 and R8 armed`

**A5 (Server)**
- `D19.7s PASS | R7 (RaceId 2) racing true | Rejoin started, DataState Ready | FairRound "" | the race now Done`
- `D25.8 PASS | R8 (RaceId 3) racing true | DevSimulateLive true: FairOpen false after 0.08 s | FairRound "", rounds {} | Mill Pond race attributes none | GuessOpen nil, DuckDay nil | player GuessDay nil, DucksFound nil | the store before and after (lastSeen aside): none`
- `D25.9 PASS | DevSimulateLive off: FairOpen true after 0.54 s | RaceState Idle | GuessOpen true, DuckDay 20771 | GuessDay=0 DucksFound=0 DuckFullDays=0`
- `D26.2s PASS | after 60 s (DistributedGameTime 331 s) | groups registered true, FolkRigs-Characters collide false, Default and Characters-Characters collide true | Hub.People 101 parts, off FolkRigs: none | character 19 parts, off Characters: none`

**A6 (Client)**
- `D19.7c PASS | R7 via FairTest start, lane 3 | strokes 3 | FairRound left the regatta at 23.03 s after GO (the Rejoin) | row 34 (34, 3, 0, 0, 0)`
- `D25.10 PASS | R8 via FairTest start | FairOpen false seen at 1.72 s after GO | FairRound gone true, Mill Pond cleared true | row 34 since GO: none | reopened true`
- `D26.2c PASS | walk round 2 (DistributedGameTime 365 s): Fairgoer1 closest 0.3 (walked through), states none; Fairgoer2 closest 0.1 (walked through), states none; Fairgoer3 closest 0.2 (walked through), states none; Fairgoer4 closest 0.3 (walked through), states none; Host closest 0.3 (walked through), states none | taps: the keeper: Keeper UpperTorso (FolkRigs); Fern: Fairgoer1 UpperTorso (FolkRigs) | this client sees: Hub.People 101 parts, 0 off FolkRigs; character 19 parts, 0 off Characters`

**A7 (Server)**
- `D26.3s PASS | clock 1793275200 offset 306293 | costume hats on 6 rigs (6 parts, off FolkRigs: none), everyday hats left 0 | groups registered true, FolkRigs-Characters collide false, Default and Characters-Characters collide true | Hub.People 102 parts, off FolkRigs: none | character 19 parts, off Characters: none`
- `D26.4s PASS | after a respawn (P:LoadCharacter) | groups registered true, FolkRigs-Characters collide false, Default and Characters-Characters collide true | Hub.People 102 parts, off FolkRigs: none | character 19 parts, off Characters: none`

**A8 (Client)**
- `D26.3c PASS | walk round 3, after the swap (costume hats on 6 rigs here) and the respawn: Fairgoer1 closest 0.3 (walked through), states none; Fairgoer2 closest 0.2 (walked through), states none; Fairgoer3 closest 0.2 (walked through), states none; Fairgoer4 closest 0.3 (walked through), states none; Host closest 0.2 (walked through), states none | taps: the keeper: Keeper UpperTorso (FolkRigs); Fern: Fairgoer1 UpperTorso (FolkRigs) | this client sees: Hub.People 102 parts, 0 off FolkRigs; character 19 parts, 0 off Characters`

**Console (session A):**
- `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d5xa)`;
- Roblox's UIBlox FoundationProvider warnings;
- the S0 `loadstring() is not available` error;
- one MCP line: `The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to Enum.CameraType.Custom`. A call that returns while FairPlay holds the race camera gets the camera reset by the tool. It is the tool's own behaviour and changes no check.

No game script error or warning.

**Stop:** `get_studio_state`: Edit only.

`E4 DevDataMode removed (Store) | DevStoreTag removed (d5xa) | DevSeasonClock removed (1794657600) | DevSimulateLive removed (true) | DevSeedJson removed ({"tutorialStep":6,"coins) | DevPlayLock removed (luau-scripter 1792968515) | 3 DevD5Kit parts kept for the next session | ServerStorage attributes now: none | GiantPumpkinPlayer_v1_Studio_d5xa u_45671162: v4, lock none, coins 1000 | seeds [] | fair {"guess":{"lbs":0,"trueLbs":0,"day":0,"revealAt":0},"ducks":{"fullDays":0,"found":0,"day":0,"home":0},"card":{"day":20771,"prizeDay":0,"introDay":0,"holes":0,"punched":0}} | pennants [] | bests [] | running false`

The closed fair and both abandoned rounds granted nothing: coins 1000 as seeded, no pennant, no best. The card's day is 20771 because the two DNF results (R6 and R7) rolled the card. There are no holes.

## Session B (tag d5xb): the card, the season ties and the long race. 24 of 24 PASS

- `E2 session B: lock luau-scripter 1792969032 (found nil) | GiantPumpkinPlayer_v1_Studio_d5xb fresh | DevSeasonClock 1794052800 (Sat 07 Nov 12:00:00 UTC) | DevContestRoundSeconds nil | DevSimulateLive nil | DevSeedJson {"tutorialStep":6,"coins":1000,"daily":{"lastDay":20751,"tile":1}} | os.time 1792969032 (Sun 25 Oct 22:57:12 UTC)`
- Fallback S0: `D5 server kit installed: Partydude896 (45671162), store GiantPumpkinPlayer_v1_Studio_d5xb, the Fair op answers, Balance as the plan assumes`
- Fallback C0: `D5 client kit installed: Partydude896, PatchIndex 1, FairOpen true, FairTest present`

**B1 (Client)**
- `D19.4a PASS | R4 via FairTest start | GO 3.12 s after the start (a lone player: CountdownSeconds 3, never GatherSeconds 8) | lane 3 | GO at server time 1792969201.1; R4 is over at about 1792969358.1 (B6 reads it)`

**B2 (Server)**
- `D19.4b PASS | R4 at 26.8 s: state Racing, lane 3 | kinds {"good":2,"late":1,"rushed":1,"splash":21} (expect good 2, splash 21, rushed 1, late 1) | strokes kept 4 (4) | progress 4.16 studs (1.28 x (1 + 0.45 + 1 + 0.8) = 4.16)`
- `D18.1 PASS | regatta 420: punched true, +2, holes 2 | 380: punched false, +0, holes 2 | 450: punched false, +0, holes 2 | day 20764 | CardDay=20764 CardHoles=2 CardPunched=4`
- `D18.2 PASS | FairFeatured 3 (the regatta) | its first clear added 2 holes (FairCard.FeaturedPunches 2)`
- `D18.5 PASS | 420 under 44 s: pennants {1:1,2:2}, 350 coins | 380 under 40 s: {1:3}, 500 | 450: {}, 0 | Coins 1000 -> 1850 | Pennant_regatta 3 | bests 420 (new true), 380 (new true), 380 (new false) | Best_regatta 380`
- `D18.7 PASS | ducks 1 (the third hole): {"best":1,"cleared":true,"day":20764,"full":true,"gameIndex":2,"holes":3,"holesAdded":1,"newBest":true,"newPennants":{1:1},"pennantCoins":100,"pennantTier":1,"prizeCoins":0,"prizeCropId":"lumina","prizeIndex":5,"prizePaid":true,"prizeSeeds":3,"punched":true,"recorded":true,"tier":1,"todayBest":false} | the store after one SaveNow moved: bests.ducks nil -> 1; coins 1850 -> 1950; fair.card.holes 2 -> 3; fair.card.prizeDay 0 -> 20764; fair.card.punched 4 -> 6; pennants.ducks_1 nil -> true; seeds.lumina nil -> 3`
- `D18.3a PASS | a repeat ducks clear the same day: prizePaid false, punched false, pennants {}`

**B3 (Server)**
- `D18.4 PASS | clock 1794182399 offset 1213152: regatta 400 on day 20765, punched true, +2, holes 2 | clock 1794182401 offset 1213154: day 20766, punched true, +2, holes 2 | CardDay=20766 CardHoles=2 (both days one later: the second ticked; re-run only this step with T1, T2 = 1794355199, 1794355201)`

  The bracketed text is the line's fixed guidance. The days are the expected ones (20765 at 23:59:59, 20766 at 00:00:01), so no re-run was needed.

**B4 (Server)**
- `D18.6a PASS | Thu 12 Nov: regatta +2, ducks +1, full true | prize row 4: 1 x fairytale | Seeds_fairytale 0 -> 1`
- `D24.1 PASS | 15:59:30 FairFeatured 3, ducks +1 | 16:00:01 FairFeatured 2, regatta +1, holes 2 | the signs' badge {"ducks":true,"guess":false,"regatta":false}`
- `D24.2 PASS | dev Featured at the anchor - 1 s, the anchor, + 1 week - 1 s, + 1 week, + 2, + 3 weeks and Mon 30 Nov 12:00: 1793980799 regatta, 1793980800 regatta, 1794585599 regatta, 1794585600 ducks, 1795190400 guess, 1795795200 regatta, 1796040000 regatta (expect regatta, regatta, regatta, ducks, guess, regatta, regatta: the Tractor Pull and Kite Hill are cut)`

**B5 (Server)**
- `D18.6b PASS | FairRules.prizeFor: 20745 race1 lumina x2 +0; 20763 race1 fairytale x1 +0; 20764 lumina3 lumina x3 +0; 20765 coins2500 nil x0 +2500; 20769 race1 fairytale x1 +0; 20775 race1 kabocha x1 +0; 20781 race1 blackfutsu x1 +0; 20787 race1 lumina x2 +0`
- `D24.3p PASS | FairRules.pausedAt on Sat 28 Nov: 17:49:59 false, 17:50:00 true, 17:55:00 true, 18:19:59 true, 18:20:00 false | dayGameAt 17:55 nil, 17:49:59 2`
- `D22.6 PASS | FairRules.bandFor(guess, 1000): 1000:4 980:4 1020:4 970:3 950:3 1050:3 940:2 900:2 1100:2 890:1 800:1 1200:1 790:0 1210:0 (2, 5, 10 and 20 % are in their band)`
- `D23.1 PASS | 16 DuckSpot marks | FairRules.spotsFor: 20764 14,8,11,2,9; 20765 4,16,1,12,7; 20766 13,10,1,11,14; 20767 10,13,5,7,4; 20768 1,16,2,11,7; 20769 9,6,8,10,1; 20770 8,4,5,1,10 | 7 distinct sets in 7 days`

**B6 (Client, sent once: R4 was already over)**
- `D19.4c PASS | R4: 25 strokes sent, FairRules judges good 2, splash 21, rushed 1, late 1, 4 kept | Lane3Progress 4.2 (4.16 studs, one decimal) | row 34 (34, 3, 0, 0, 0) at 150.19 s after GO | lane 4 racer 1 FinishDs 390 at 39.19 s (pace 39.0); lane 2 racer 2 FinishDs 435 at 43.58 s (pace 43.5); lane 5 racer 3 FinishDs 460 at 46.19 s (pace 46.0); lane 1 racer 4 FinishDs 490 at 49.18 s (pace 49.0); lane 6 racer 5 FinishDs 530 at 53.19 s (pace 53.0)`
- `D18.9 PASS | rows 31-34 seen: (34, 3, 420, 1, 0) (33, 3, 1, 100, nil) (33, 3, 2, 250, nil) (31, 3, 2, 2, 0) (34, 3, 380, 1, 0) (33, 3, 3, 500, nil) (34, 3, 450, 0, 0) (33, 2, 1, 100, nil) (31, 2, 3, 1, 1) (32, 5, 0, 3, 3) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (31, 2, 3, 1, 1) (32, 4, 0, 10, 1) (31, 2, 1, 1, 0) (34, 3, 400, 0, 0) (31, 3, 2, 1, 0) | expected: (34, 3, 420, 1, 0) (33, 3, 1, 100, nil) (33, 3, 2, 250, nil) (31, 3, 2, 2, 0) (34, 3, 380, 1, 0) (33, 3, 3, 500, nil) (34, 3, 450, 0, 0) (33, 2, 1, 100, nil) (31, 2, 3, 1, 1) (32, 5, 0, 3, 3) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (34, 3, 400, 0, 0) (31, 3, 2, 2, 0) (31, 2, 3, 1, 1) (32, 4, 0, 10, 1) (31, 2, 1, 1, 0) (34, 3, 400, 0, 0) (31, 3, 2, 1, 0)`

**B7 (Server)**
- `D19.4d PASS | after the DNF: Best_regatta=380 Pennant_regatta=3 FairRound=`
- `D24.3 PASS | 17:49:30 FairPaused false | 17:55:00 FairPaused true | dev Featured paused true, dayGame 0 | signs: regatta "After the Grand Weigh-Off" badge false, ducks "After the Grand Weigh-Off" badge false, guess "After the Grand Weigh-Off" badge false | GuessOpen true while paused (the stand's window ignores the pause; Fair_Guess refuses)`

  GuessOpen stays true during the pause, as report 232's ISSUES #2 (INFO) predicted. B8 shows the server refuses the guess. Since 70eb25a, GuessStand's offer reads the pause.

**B8 (Client)**
- `D24.4 PASS | dock: FairOpen true, FairRound "", RaceState Idle, 2.1 studs; FairPlay offered the regatta false | Fair_Start -> FairRound "", RaceState Idle | stand: GuessOpen true, 6.6 studs, GuessDay 0 on FairDay 20785 | Fair_Guess(50) -> GuessDay 0`

**B9 (Server)**
- `D24.5 PASS | Session fair.guess {"day":0,"lbs":0,"revealAt":0,"trueLbs":0} | dev Rounds {}`
- `D18.6c PASS | Mon 30 Nov: regatta +2 (featured), ducks +1, full true | row 4: 2 x lumina | Seeds_lumina 3 -> 5`
- `D18.3b PASS | Rejoin started, DataState Ready | CardDay=20787 CardHoles=3 CardPrizeDay=20787 | ducks again: prize false, punched false | regatta 380 again: prize false, punched false | Coins 1950 -> 1950`
- `D18.8 PASS | Rejoin raw (v5) started -> DataState Unsaved, outcome Newer, writable false | regatta 300: recorded false | the store against the v5 seed: none | Best_regatta 380`

**Stop:** `get_studio_state`: Edit only.

`E4 DevDataMode removed (Store) | DevStoreTag removed (d5xb) | DevSeasonClock removed (1794052800) | DevSeedJson removed ({"tutorialStep":6,"coins) | DevPlayLock removed (luau-scripter 1792969032) | 3 DevD5Kit parts kept for the next session | ServerStorage attributes now: none | GiantPumpkinPlayer_v1_Studio_d5xb u_45671162: v5, lock none, coins 1950 | seeds {"fairytale":1,"lumina":5} | fair {"guess":{"lbs":0,"trueLbs":0,"day":0,"revealAt":0},"ducks":{"fullDays":0,"found":0,"day":0,"home":0},"card":{"day":20787,"prizeDay":20787,"introDay":20764,"holes":3,"punched":6}} | pennants {"regatta_3":true,"regatta_2":true,"regatta_1":true,"ducks_1":true} | bests {"ducks":1,"regatta":380} | running false`

The store holds B9's v5 seed, as D18.8 intends. The read-only profile wrote nothing over it.

## Session C (tag d5xc): guess and ducks. 21 of 21 PASS

- `E2 session C: lock luau-scripter 1792969504 (found nil) | GiantPumpkinPlayer_v1_Studio_d5xc fresh | DevSeasonClock 1794225600 (Mon 09 Nov 12:00:00 UTC) | DevContestRoundSeconds 60 | DevSimulateLive nil | DevSeedJson {"tutorialStep":6,"coins":1000,"daily":{"lastDay":20751,"tile":1}} | os.time 1792969504 (Sun 25 Oct 23:05:04 UTC)`
- Fallback S0: `D5 server kit installed: Partydude896 (45671162), store GiantPumpkinPlayer_v1_Studio_d5xc, the Fair op answers, Balance as the plan assumes`
- Fallback C0: `D5 client kit installed: Partydude896, PatchIndex 1, FairOpen true, FairTest present`

**C1 (Server)**
- `D22.1 PASS | DataState Ready | weigh-off round 60 s | guess 1370 lbs atlantic day 20766 | GuessOpen=true GuessCrop=atlantic GuessDayShown=20766 | Mystery true, 5 parts, extra none | scale 1.591901 reads 1383.7 lbs (1.00 % off the true weight, within +-6.1 %: SizeJitterShare 0.02)`
- `D22.1c PASS | census at the start (the weight set, no guess yet): none`
- `D23.1s PASS | DuckDay 20766, DuckSpot1..5 {1:13,2:10,3:1,4:11,5:14}`

**C2 (Client)**
- `D22.2 PASS | 17.9 studs (reach 16): GuessDay 0 | 8.4 studs: taken true, GuessRevealAt 1792969770 (65.7 s after the guess) | a second guess: GuessRevealAt 1792969770 | the Player's Guess attributes: GuessDay, GuessRevealAt`
- `D23.2 PASS | DuckSpot 13: 8.40 studs -> DucksFound 0, 7.60 studs -> 1 | DuckSpot 10 -> 3 | the nest: 12.07 studs -> DucksHome 0, 11.12 studs -> 3 | rows 36 (36, 1, 1, nil, nil) (36, 2, 2, nil, nil) | 37 (37, 2, 0, nil, nil)`

**C3 (Server)**
- `D22.3 PASS | census at the guess: none, the Player's Guess attributes GuessDay, GuessRevealAt | GuessRevealAt at the guess 1792969770, that round's end 1792969710 | stored fair.guess {"day":20766,"lbs":1340,"revealAt":1792969770,"trueLbs":1370} (revealAt 0 once revealed)`
- `D23.3 PASS | stored fair.ducks {"day":20766,"found":3,"fullDays":0,"home":3} | Rejoin started, DataState Ready | DucksFound=3 DucksHome=3 DuckFullDays=0 GuessRevealAt=1792969770 | Session fair.guess {"day":20766,"lbs":1340,"revealAt":1792969770,"trueLbs":1370}`

**C4 (Client)**
- `D23.4 PASS | DuckSpots {1:13,2:10,3:1,4:11,5:14}: DucksFound 31 | the nest: DucksHome 31, DuckFullDays 1 | rows 36 (36, 3, 3, nil, nil) (36, 4, 4, nil, nil) (36, 5, 5, nil, nil) | 37 (37, 5, 0, nil, nil) | 33 (33, 2, 1, 100, nil) | 31 (31, 2, 1, 1, 0) | Pennant_ducks=1 Best_ducks=1`

**C5 (Client, sent once: the reveal had come)**
- `D22.4 PASS | row 35 (35, 1340, 1370, 3, 1) at 1792969770.8 (GuessRevealAt was 1792969770) | rows 33 for the guess (33, 1, 1, 100, nil) (33, 1, 2, 250, nil) | GuessRevealAt=0 Best_guess=30 Pennant_guess=2`
- `D22.4b PASS | Fair_Guess(150) 8.4 studs from the anchor after the reveal: GuessRevealAt 0, GuessDay 20766`

**Census probe (read only, not a plan block):**

`start at 1792969675 (revealAt 0, hits 0) | before at 1792969704 (revealAt 1792969770, hits 0) | after at 1792969770 (revealAt 0, hits 0) | os.time 1792969808`

**C6 (Server)**
- `D22.5 PASS | census at the reveal: none | stored fair {"card":{"day":20766,"holes":2,"introDay":20766,"prizeDay":0,"punched":3},"ducks":{"day":20766,"found":31,"fullDays":1,"home":31},"guess":{"day":20766,"lbs":1340,"revealAt":0,"trueLbs":1370}} | pennants {"ducks_1":true,"guess_1":true,"guess_2":true} | bests {"ducks":1,"guess":30} | coins 1450 (+450)`
- `D23.5 PASS | DucksFound=0 DucksHome=0 DuckFullDays=1 | DuckDay 20767, DuckSpot1..5 {1:10,2:13,3:5,4:7,5:4} (yesterday {1:13,2:10,3:1,4:11,5:14})`
- `D22.7 PASS | Rejoin with yesterday's due guess: started, Ready | fair.guess {"day":20766,"lbs":1000,"revealAt":0,"trueLbs":1000} | card {"day":20767,"holes":0,"introDay":20766,"prizeDay":0,"punched":0} | pennants {"ducks_1":true,"guess_1":true,"guess_2":true,"guess_3":true} | bests {"ducks":1,"guess":0} | Coins +500`
- `D22.8 PASS | Rejoin with today's due guess: started, Ready | fair.guess {"day":20767,"lbs":800,"revealAt":0,"trueLbs":1000} | card {"day":20767,"holes":1,"introDay":20766,"prizeDay":0,"punched":1} | bests {"ducks":1,"guess":0}`

**C7 (Client)**
- `D23.6 PASS | Tue 10 Nov: ready true, spots {1:10,2:13,3:5,4:7,5:4}, found 31, home 31, fullDays 2, pennant row none, Best_ducks 2, Pennant_ducks 1`
- `D23.7 PASS | Wed 11 Nov: ready true, spots {1:1,2:16,3:2,4:11,5:7}, found 31, home 31, fullDays 3, pennant row (33, 2, 2, 250, nil), Best_ducks 3, Pennant_ducks 2`
- `D23.8 PASS | Thu 12 Nov, after the seed fullDays 6: ready true, spots {1:9,2:6,3:8,4:10,5:1}, found 31, home 31, fullDays 7, pennant row (33, 2, 3, 500, nil), Best_ducks 7, Pennant_ducks 3`
- `D22.78c PASS | row 35 for yesterday's guess (35, 1000, 1000, 4, 0), for today's (35, 800, 1000, 1, 1)`

**C8 (Server)**
- `D22.9 PASS | the director: 366 fullDays 2; clock 1794398400 offset 1428524; 374 fullDays 3; clock 1794484800 offset 1514917; 377 seed fullDays 6: started Ready; 385 boundary: GuessOpen true at 23:58:25, false at 23:59:35`
- `D23.9 PASS | stored pennants {"ducks_1":true,"ducks_2":true,"ducks_3":true,"guess_1":true,"guess_2":true,"guess_3":true} | bests {"ducks":7,"guess":0} | fair.ducks {"day":20769,"found":31,"fullDays":7,"home":31} | coins 2700 (+1700: 350 + 100 + 500 + 250 + 500)`
- `D22.10 PASS | census at the end: none`

**Stop:** `get_studio_state`: Edit only.

`E4 DevDataMode removed (Store) | DevStoreTag removed (d5xc) | DevSeasonClock removed (1794225600) | DevContestRoundSeconds removed (60) | DevSeedJson removed ({"tutorialStep":6,"coins) | DevPlayLock removed (luau-scripter 1792969504) | 3 DevD5Kit parts kept for the next session | ServerStorage attributes now: none | GiantPumpkinPlayer_v1_Studio_d5xc u_45671162: v4, lock none, coins 2700 | seeds [] | fair {"guess":{"lbs":800,"trueLbs":1000,"day":20767,"revealAt":0},"ducks":{"fullDays":7,"found":31,"day":20769,"home":31},"card":{"day":20769,"prizeDay":0,"introDay":20766,"holes":1,"punched":2}} | pennants {"ducks_2":true,"guess_3":true,"ducks_1":true,"ducks_3":true,"guess_1":true,"guess_2":true} | bests {"ducks":7,"guess":0} | running false`

## Session D (tag d5xd): the regatta's finishes. 14 of 14 PASS

- `E2 session D: lock luau-scripter 1792969976 (found nil) | GiantPumpkinPlayer_v1_Studio_d5xd fresh | DevSeasonClock 1794484800 (Thu 12 Nov 12:00:00 UTC) | DevContestRoundSeconds nil | DevSimulateLive nil | DevSeedJson {"tutorialStep":6,"coins":1000,"daily":{"lastDay":20751,"tile":1}} | os.time 1792969976 (Sun 25 Oct 23:12:56 UTC)`
- Fallback S0: `D5 server kit installed: Partydude896 (45671162), store GiantPumpkinPlayer_v1_Studio_d5xd, the Fair op answers, Balance as the plan assumes`
- Fallback C0: `D5 client kit installed: Partydude896, PatchIndex 1, FairOpen true, FairTest present`

**D1 (Server)**
- `D19.1 PASS | FairRules.strokeQuality(gap): nil:good 1, 0.4499:splash 0, 0.45:rushed 0.45, 0.6999:rushed 0.45, 0.7:good 1, 0.95:good 1, 0.9501:late 0.8`
- `D19.2 PASS | the slowest good rhythm (0.71-0.94 s) finishes at 43.658 s, the fastest rushed one (0.46-0.69 s) at 47.409 s (RushedShare 0.45)`
- `D19.0 PASS | FairRules.finishTime: the blueprint's 47 at 0.80 from 0.5 s 37.6879 s (376 ds) | R1 from GO + 0.03 s 37.2179 (372) | R2 + 200 ms 37.4179 (374) | R3 +-80 ms (J_MS sum 1043) 38.6201 (386), {"good":46,"late":0,"rushed":2,"splash":0} | R5 at 0.90 41.8179 (418, tier 2) | 46 strokes: never finishes`

**D2 (Client)**
- `D19.3a PASS | R1 via FairTest start, lane 3, GO 3.08 s after the start | the four races end about 200 s from now (D3 reads them)`

**The waits (read only, not plan blocks):**
- `races done false | 2 begun, last R2 done nil`
- `races done false | 3 begun, last R3 done nil`
- `races done false | 4 begun, last R5 done nil`
- `races done true | 4 begun, last R5 done true`

**D3 (Client)**
- `D19.R1 PASS | R1 via FairTest start: GO 3.08 s after the start, lane 3 | 47 strokes, first at 0.067 s | FairRules: good 47, splash 0, rushed 0, late 0, 47 kept, finish 37.2377 s | row 34 (34, 3, 372, 1, 1) | tier 3 | racers at Done 490,435,372,390,460,530`
- `D19.R2 PASS | R2 via FairTest start: GO 3.04 s after the start, lane 3 | 47 strokes, first at 0.230 s | FairRules: good 47, splash 0, rushed 0, late 0, 47 kept, finish 37.4375 s | row 34 (34, 3, 374, 0, 1) | tier 3 | racers at Done 490,435,374,390,460,530`
- `D19.R3 PASS | R3 via FairTest start: GO 3.12 s after the start, lane 3 | 48 strokes, first at 0.506 s | FairRules: good 46, splash 0, rushed 2, late 0, 48 kept, finish 38.6437 s | row 34 (34, 3, 386, 0, 1) | tier 3 | racers at Done 490,435,386,390,460,530`
- `D19.R5 PASS | R5 via FairTest start: GO 3.08 s after the start, lane 3 | 47 strokes, first at 0.034 s | FairRules: good 47, splash 0, rushed 0, late 0, 47 kept, finish 41.8372 s | row 34 (34, 3, 418, 0, 2) | tier 2 | racers at Done 490,435,418,390,460,530`
- `D19.8 PASS | rows 31 (31, 3, 2, 2, 0) | rows 33 (33, 3, 1, 100, nil) (33, 3, 2, 250, nil) (33, 3, 3, 500, nil)`

**D4 (Server)**
- `D19.R1s PASS | race 1 (R1): kinds {"good":47}, kept 47, finishAt 37.2732 (FairRules on the schedule 37.2179; above it by the remote's latency), FinishDs 372, done true`
- `D19.R2s PASS | race 2 (R2): kinds {"good":47}, kept 47, finishAt 37.4746 (FairRules on the schedule 37.4179; above it by the remote's latency), FinishDs 374, done true`
- `D19.R3s PASS | race 3 (R3): kinds {"good":46,"rushed":2}, kept 48, finishAt 38.6796 (FairRules on the schedule 38.6201; above it by the remote's latency), FinishDs 386, done true`
- `D19.R5s PASS | race 4 (R5): kinds {"good":47}, kept 47, finishAt 41.8759 (FairRules on the schedule 41.8179; above it by the remote's latency), FinishDs 418, done true`
- `D19.9 PASS | 4 races recorded | stored pennants {"regatta_1":true,"regatta_2":true,"regatta_3":true} | bests {"regatta":372} (R1 372) | coins +850 | card {"day":20769,"holes":2,"introDay":20769,"prizeDay":0,"punched":4}`

**Console (session D):**
- `PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_d5xd)`;
- Roblox's UIBlox FoundationProvider warnings;
- the MCP's camera-type reset line.

No game script error or warning.

**Stop:** `get_studio_state`: Edit only.

`E4 DevDataMode removed (Store) | DevStoreTag removed (d5xd) | DevSeasonClock removed (1794484800) | DevSeedJson removed ({"tutorialStep":6,"coins) | DevPlayLock removed (luau-scripter 1792969976) | the D5 kits removed (DROP_KIT) | ServerStorage attributes now: none | GiantPumpkinPlayer_v1_Studio_d5xd u_45671162: v4, lock none, coins 1850 | seeds [] | fair {"guess":{"lbs":0,"trueLbs":0,"day":0,"revealAt":0},"ducks":{"fullDays":0,"found":0,"day":0,"home":0},"card":{"day":20769,"prizeDay":0,"introDay":20769,"holes":2,"punched":4}} | pennants {"regatta_1":true,"regatta_2":true,"regatta_3":true} | bests {"regatta":372} | running false`

## The end state

**E1, after the night's last E4:**

`E1 PASS | 67 scripts (expected 67), djb2 sum 141290392332 (expected 141290392332) | ProcessReceipt assignments 1: ServerScriptService.Services.MonetizationService | AgentHelpers none | Balance and Main rows: all present | Remotes 14 RemoteEvents, Fair_* 4 | missing modules: none | step 3b: Regatta present, GuessStand present, Ducklings present | Dev attributes in Edit: none`

- **Studio:** in Edit. No DevPlayLock. No Dev*, Fair*, Guess* or Duck* attribute on ServerStorage or the other scanned services. The DevD5Kit attributes are gone. No script, part or Source was written. Nothing was saved or published.
- **The stores:** only the four drill stores were written, each with its lock released:
  - `_Studio_d5xa`: v4, coins 1000;
  - `_Studio_d5xb`: v5, the D18.8 seed;
  - `_Studio_d5xc`: v4, coins 2700;
  - `_Studio_d5xd`: v4, coins 1850.

  The live store was never opened. PlayerData printed `mode DataStore (store GiantPumpkinPlayer_v1_Studio_d5x?)` in every session.

## Notes for the Game Master

- **D19's literals held exactly** under decision 84: RushedShare 0.45, the bands unchanged.
  - FinishDs were 372, 374, 386 and 418.
  - The server's finishAt sat 0.055-0.059 s above the schedule, which is the remote's latency.
  - The racers' finishes appeared 0.08-0.19 s after their paces.
- **Every regatta start went through FairPlay** (`via FairTest start`) now that 3b's Client.Regatta is in. The pin and release worked: no chunk errored, and D26 walked from the dock after each race.
- **The plan needs one revision before it runs again.** Assumption 0 is false: `loadstring` is not available in a play datamodel through the MCP.
  - S0 and C0 should simply be the kit files.
  - E0 and the `DevD5Kit` attributes can go; E2's kit precondition goes with them.
  - The sessions should be budgeted at about 8 minutes each.
  - The re-runs and Drop 5.1's D20 and D21 drills should reuse the kit files the same way.
- **Seen on the way, no FAIL:**
  - GuessOpen reads true during the finale pause (D24.3's printed value). This is report 232's ISSUES #2, INFO: the server refuses the guess (D24.4), and the 3b client does not offer it.
  - The MCP resets a Scriptable camera to Custom after a call returns. This is tool behaviour, not the game's.
