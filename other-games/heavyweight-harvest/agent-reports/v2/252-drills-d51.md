# 252: Drop 5.1's drills (luau-scripter, 2026-10-26)

**Result: 40 of 41 items PASS. One FAIL: D25 as written (its premise is gone now that Fair.LiveEnabled is true; not a code defect).** Edit ended clean: no Dev* attribute anywhere, no kit or clone instance, the 71 game scripts byte-equal to mirror 1c76274, and Studio in Edit.

- **Cycle:** giant-pumpkin v2, Drop 5.1 step 5b, the DRILLS (fast build; Aiden: "Let's get Drop 5.1 published asap").
- **Studio:** 243a5d40-e977-4672-8c47-bb1fe08dd8d9, place "Heavyweight Harvest" (placeId 94361761899405, universe 10770294697), account Partydude896 (45671162).
- **Report path:** T-Interactive/games/giant-pumpkin/reports/v2/252-drills-d51.md.
- **Architecture:** report 239 section 7, the 239b rulings (D20.6 closed loop 60/60 at +200 ms ±80 ms over 20 seeds; D20.6b open loop with no jitter; D20.11), and GM decision 90 (D20.11 at ≥95 % within GraceShare at +200 ±40 ms and ≥85 % at ±80 ms; Regatta.CheerStuds 52, so D37 is "within 52").
- **Method:** drills/d5-fair-drills.md and report 236. **Code:** mirror 1c76274 (71 scripts).
- **When:** Mon 26 Oct 2026, 08:27 to 10:33 UTC. Sims at 08:27-08:33 (Edit only, no play), then 13 play sessions.
- **Drill stores:** `GiantPumpkinPlayer_v1_Studio_d36` (S1-S6) and `GiantPumpkinPlayer_v1_Studio_d39` (S9) only. Every other session ran in Memory mode. The launch store `GiantPumpkinPlayer_v1` was never touched (every Store session's own log line reads "PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_<tag>)").

## How it ran

- **The DevPlayLock protocol, every session.** E2 (Edit) asserted the place, refused in play, under any lock or with any Dev* attribute present, then set `DevPlayLock = "drills-252 <iso>"` and the session's Dev* attributes. Every E2 found the lock nil. E4 ran in the Edit call right after each stop: it removed my lock and every Dev* attribute I set, then scanned for Dev* left (none, all 13 times).
- **Kits.** Each session's test code went in as two Dev* attributes set under my lock: ServerStorage `DevD51KitS` and ReplicatedStorage `DevD51KitC`. In play they were loaded as unparented runtime ModuleScripts in the Server and Client VMs. E4 removed the attributes. No script, instance or world property of the place was changed.
- **Transport.** I used FairTest (start, tap, down, up, slider, done, again, leave), DevHooks, raw remotes where a drill asks for them, ProximityPrompt InputHoldBegin/End (as E presses it), character pivots, and two Satchel clicks through `user_mouse_input` to open the card panel.
- **Simulations.** These ran in Edit on unparented fresh clones of ReplicatedStorage.Shared: D20.6, D20.6b, D20.11, D21.8-10 and D19's model. I made the open and dark variants by rewriting the clones' requires. Nothing was parented or saved.
- **Nothing saved or published.** I never touched gamemaster/, the HOLD FAST place or T-Interactive/.secrets.

## Sessions

Times are UTC. A play window is start_stop_play start to stop, and every one is under 5 minutes.

| Session | Lock set → cleared | Play | Mode, clock | Drills |
|---|---|---|---|---|
| S7 | 09:06:36 → 09:13:15 | 09:08:54-09:13:03 (4.2 min) | Memory, Sat 7 Nov 12:00 | D20.1-.5, .7, .8, .9 (first try), .10 (first try), D20.6b live, D40 pull rail |
| S8 | 09:14:05 → 09:20:11 | 09:15:26-09:19:54 (4.5 min) | Memory, Sat 7 Nov | D21.1-.7, D40 kite rail |
| S1 | 09:20:56 → 09:28:44 | 09:26:04-09:28:24 (2.3 min) | d36, day A, **dark**, rounds 30 s | D25b; D36.1 dark half |
| S2 | 09:32:28 → 09:38:18 | 09:34:06-09:38:01 (3.9 min) | d36, day A then B, open | D36.1, D36.2, D36.4 setup, D41 |
| S3 | 09:40:36 → 09:41:55 | 09:40:46-09:41:39 (0.9 min) | d36, day B, dark | D36.4 dark pay |
| S4 | 09:44:22 → 09:46:32 | 09:44:32-09:46:17 (1.7 min) | d36, day B, open | D36.4 open, D38, D41 Pat retry |
| S5 | 09:47:04 → 09:48:00 | 09:47:27-09:47:45 (0.3 min) | d36, day B then C, dark | holes never fall; D36.3 setup |
| S6 | 09:48:39 → 09:49:46 | 09:48:52-09:49:29 (0.6 min) | d36, day C, open | D36.3 |
| S9 | 09:57:43 → 10:01:27 | 09:57:51-10:01:08 (3.3 min) | d39 (fresh), day A, open | D37, D39, D40 |
| S10a | 10:04:10 → 10:09:00 | 10:04:19-10:08:49 (4.5 min) | Memory, day A | D19 R1, card hold, Again 1, D37 in-race |
| S10b | 10:11:58 → 10:15:54 | 10:12:07-10:15:38 (3.5 min) | Memory, day A | D19 Again 2-5 |
| S11 | 10:20:50 → 10:23:29 | 10:20:58-10:23:17 (2.3 min) | Memory, rounds 30 s, ripe lumina seeded | D18, D35, D24 live, D25 |
| S12 | 10:25:34 → 10:27:20 | 10:25:45-10:27:07 (1.4 min) | Memory | D20.9, D20.10 (clean re-runs) |
| S13 | 10:31:36 → 10:32:46 | about 10:31:50-10:32:35 | Memory | D37 reach band (50 / 52.5 studs) |

Day A is FairDay 20764 (Sat 7 Nov, prize row 5, lumina ×3), day B is 20765 (row 6, 2,500 coins) and day C is 20766 (row 1, lumina ×2). The Regatta is featured on all three.

## Results

| # | Item | Verdict | Measured | Session |
|---|---|---|---|---|
| 1 | D20.1 paper = server | PASS | R1 and R2: each pull's PullFt equals the paper `pullStep` timeline (50.000 / 50 three times in each round). Tier 3 and 150 ft total equal; 0 arrivals dropped by the limiter | S7 |
| 2 | D20.2 0.37 green, 0.35 crawls | PASS | Server VM: 0.37 gives 6.00 ft/s (green; drawn low 0.40, server 0.36); 0.35 gives 1.50 ft/s (crawl) | S7 |
| 3 | D20.3 the 3-s hold | PASS | 0.85 at GO+2.56 s; wheel spin at GO+3.06 s; PullStallUntil = spin + 1.00 s; PullNeedle 0.50; ft frozen at 13.2 through the stall | S7 |
| 4 | D20.4 pennant and +850 once | PASS | R1: Pennant_pull 3, coins 1000 → 1850 (+850). R2: +0, no new pennant. The kit's own line printed FAIL because it read the start coins as 0; the kit status line shows 1000 | S7 |
| 5 | D20.5 whole feet, best, sign | PASS | Mark 150 ft (whole). Best_pull 150 kept through R2 and through a lower result (tier 1). PullSign "Today's best here: Partydude896 · 150 ft" | S7 |
| 6 | D20.6 closed loop | PASS | Sim, +200 ms ±80 ms uniform, 20 seeds: 60/60 full pulls (iid and fifo; slowest 11.92 s) | Edit |
| 7 | D20.6b open loop, no jitter | PASS | Live (the walkthrough's rhythm): loads 50.00/50.00/50.00, ending 8.70/9.78/10.64 s. The 60-fps sim keeps loads 1-2 full but not load 3 (issue 3) | S7, Edit |
| 8 | D20.7 the repeat corrects | PASS | Release 0.05 s after its press dropped by the 0.08-s limiter. The repeat corrected it 0.267 s and 0.101 s after the release (≤ 0.35 s) | S7 |
| 9 | D20.8 nearest lane, "full" | PASS | Lane 2 held: a start at Lane2's mark took lane 3. All three held: refused "full", FairRound "" | S7 |
| 10 | D20.9 a mid-pull leave | PASS | Left at GO+2.5 s (PullFt 11.1): Lane1UserId 0, FairRound "", no row 34, no row 31, CardPunched 0 → 0 (the server log agrees). S7's FAIL line was my own D20.5c DevHooks result (row 34, tier 1) landing in that window | S12 |
| 11 | D20.10 after Done | PASS | Done 1 s after the card showed. 1.52 s later: the rider 0.00 studs from Lane1Exit on the ground plane, Sit false, FairRound "", camera Custom; round row (34,4,150,1,0) | S12 |
| 12 | D20.11 needle within GraceShare | PASS | Sim. ±40 ms: 95.99 % over 100 seeds (≥ 95 %). ±80 ms: 89.38 % (≥ 85 %). The 20-seed ±40 run read 94.9 % (issue 4) | Edit |
| 13 | D21.1 perfect script | PASS | Paper at phases 0/0.25/0.5/0.75: 535/535/537/535 ft (spread 2, tier 3). Live at phase 0: 535 ft, tier 3 | S8 |
| 14 | D21.2 250 ms late | PASS | Paper: 532/529/531/532, tier 3 at every phase. Live at phase 0.5, +250 ms: 535 ft, tier 3 | S8 |
| 15 | D21.3 looks | PASS | Option 2 refused without frosted; after a seeded `lumina:frosted` rejoin, option 2 accepted (KiteLook 2). Option 1 accepted. Options 0 and 6 refused | S8 |
| 16 | D21.4 the result | PASS | Results at KiteStartsAt + 45 + 0.064 s and + 0.081 s, whole feet (535); paper tiers flip at 100/200/300/400 | S8 |
| 17 | D21.5 seven spots | PASS | Six spots held (dev Kite Hold 1-6): the seventh start refused "full" | S8 |
| 18 | D21.6 a leave | PASS | Leave from spot 1: KiteSpot nil, FairRound "", no row 34 | S8 |
| 19 | D21.7 GustCue and sails | PASS | Cue leads 1.95/1.93/1.97/1.95 s (2.0 expected); sails 18.3 → 54.8 deg/s (×3.00, SailBoost 3) | S8 |
| 20 | D21.8 parked slider | PASS | Sim, every notch 0-20 at 45 phases: max 69 ft (≤ 85) | Edit |
| 21 | D21.9 swing follower | PASS | Sim: median 151 ft (≥ 100), min 148, max 174 | Edit |
| 22 | D21.10 0.3-s-late follower | PASS | Sim: min 535 ft (≥ 400) | Edit |
| 23 | D25b 5.1 dark | PASS | Both VMs: FairGames[4] and [5] off, Holes 3, strokeQuality(0.64) 0.45. Raw Fair_Start(4,0) and (5,1) leave no FairRound. A raw Fair_Cheer 39 studs off while a ghost race Raced: no row 38, FairCheer 0. No Pull, Kite, Cheer, Ride or Pat offer (pond, lane 1, 7 studs off the moving RideSpot, Cow_04). Tile_pull and Tile_kite hidden; Hole4 hidden with the holes at Size3/Position3. Pull and Kite signs have no SignGui; Board_Pull's faces are off; 0 of 12 rail rows shown. A seeded fullDays 7 got no keepsake (session and store). The no-entrant boundary kept the quiet reset (ContestCeremonyUntil 0). Cleared at E4 | S1 |
| 24 | D36.1 dark fill, then open | PASS | Dark: regatta (featured, +2) and ducks (+1) made 3 of 3 and paid once (lumina ×3), then SaveNow. Open rejoin: CardHoles 3, CardPrizeDay 20764, CardPunched 6; panel "Full! New card in 12 h"; GoalKind FirstRibbon; Hole4 hidden | S1, S2 |
| 25 | D36.2 the pull's fourth hole | PASS | CardHoles 4, row (31,4,4,1,0) with d = 0, no row 32, PunchKind "Punch". PeekStore: coins 1000 and lumina 3 unchanged | S2 |
| 26 | D36.3 2 of 3 dark, then open | PASS | Dark day C: regatta made 2 of 3, no prize. Open: 2 of 4. Ducks made 3, then pull made 4 and paid once (row (32,1,0,3,2), lumina 3 → 5). Kite: holes stay 4, no pay (its bit recorded, 14 → 30) | S5, S6 |
| 27 | D36.4 3 of 4 open, then dark | PASS | Open day B: 3 of 4, unpaid. Dark: the next result (guess) paid once (row (32,6,2500), coins 1000 → 3500); ducks and regatta paid nothing. Open: pull made 4 of 4, no pay. Also: dark on day B with 4 > Holes 3 kept holes 4 and CardPunched 14 | S2-S5 |
| 28 | D37 the cheer | PASS | Ghost race. Idle and Gathering cheers refused. Racing at 39.4 studs: Cheer offer; CheerPrompt gave row (38,45671162,3) once, a CheerPuff 0.02 studs from head + 2, FairCheer 0 → 1. Refused: a second press 0.4 s later, a raw cheer inside 2 s, one at 60.1 studs, one from lane 3 at GO+4.8 (S10a) and one while dark (S1). Reach (server-measured): accepted at 50.2 studs, refused at 52.5 | S9, S10a, S13, S1 |
| 29 | D38 the ride | PASS | Ride offer 5.2 studs from the moving RideSpot. Ride 1: 36.0 s (lap 36); pin within 0.52 studs over 2,136 frames; set down 5.2 studs from the trailer's centre on Terrain; root 3.64 over the ground (standing 3.64); Sit false. Ride 2: a jump released in 0.05 s. Ride 3: camera 440 studs off (AnimateWithinStuds 300), ended in 0.17 s. 0 remotes from the player during the rides | S4 |
| 30 | D39 the keepsake | PASS | fullDays 6 with all five home gave DuckFullDays 7 and DuckKeepsake true in one step (2 µs apart); stored fullDays 7 and `keepsakes.fair_duckling` true; one notice, "A duckling moved in at your patch!". A second homecoming changed nothing (DuckKeepsake analytics stays 1, no notice, no row 37). A raw fullDays 8 with no keepsake was granted once at join (analytics 1 → 2, stored); a plain rejoin granted nothing. At the gate: the Ducklings hook rose 5 → 6 as the keepsake was drawn, then fell to 1 as the five went home; Keepsake_45671162 moved 2.24 studs in 2 s | S9 |
| 31 | D40 the rail | PASS | Both faces showed each game's flag with stars = tier (guess 1, ducks 3, regatta 2, pull 2, kite 1; S7/S8 pull 3 and kite 3). Five new pennants held at PopScale ≈ 0 on both faces while the camera was 111-123 studs off (RailInViewStuds 60). With the camera 27 studs off and the board on screen, all ten frames popped to 1.00, 0.46 s later. A rejoin blanked the flags at +0.00 s and showed the next profile's row (regatta 1 only) at +0.92 s | S9 |
| 32 | D41 the react hook | PASS | Pat turned the cow to the 60° clamp (S2: 30 → -60 with the player at -94°; S4: 0 → 60 at +90°). Nod: a 24.9° dip (CowHeadDegrees 25) 3.03 s after a press at rest. S2's press fell inside a grazing dip, so that run showed no nod at the turn (issue 5). Splash: 3.01/3.01/2.97 studs at 0.63 s, back on the loop by 4.2 s. Hat: one tip in 22 s at 6 studs (17.6°). No remote; no warning in either VM's log | S2, S4 |
| 33 | D18 with Holes 4 | PASS | Featured regatta +2 (2), pull +1 (3), kite +1 (4, full, the prize once: row 5, lumina ×3), ducks +0 (nothing) | S11 |
| 34 | D19 Node model | PASS | Sim, 10,000 runs at 0.80 s ±80 ms (seed 252): top tier missed 20 times (0.20 % ≤ 1 %) | Edit |
| 35 | D19 steady rushed rhythms | PASS | Sim, 0.45/0.55/0.65/0.69 s: at most 1.2800 studs/s (≤ 1.28); the 0.95-s good rhythm 1.3474 | Edit |
| 36 | D19 R1 = 372 ds | PASS | Paper 372. Live 372 in both races where the first stroke registered (S10a). In 5 of the 7 live races the GO+0.03 tap fell before the client's first render frame after GO (RoundPhase Countdown at tap 1, Playing at tap 2; RenderStepped 15/s) and FairPlay dropped it. In S10b's four races the server's first stroke came at GO+0.85 and the race read 380 with a 48th tap, exactly R1 one stroke late. S10a's Again race (no extra tap in that kit) stopped at 46 strokes, progress 58.88 (issue 2) | S10a, S10b |
| 37 | D19 the card holds | PASS | Left alone: hidden at 10.7 s (ResultTimeoutSeconds 10), FairRound "", RaceState Idle. Again closes it (FairPlay.again hides it at once; the next round taken 5/5). Done closed FairPlay's shared card and released the rider (D20.10) | S10a, S10b, S12 |
| 38 | D19 Again from lane 6 at Idle | PASS | 5 of 5 taken (0.68, 0.97, 0.87, 0.77, 0.87 s). Each pressed at RaceState Idle with the card showing, the rider moved 55.0 studs off the start mark (Lane6Exit) in FairPlay's release frame | S10a, S10b |
| 39 | D24 featured and GuessOpen | PASS | Paper: regatta until Fri 13 Nov 15:59:59, then pull, kite (20 Nov), ducks (27 Nov), guess (4 Dec). Finale pausedAt -601/-600/-300/+1199/+1200: false/true/true/true/false. Live at the same five clocks: FairFeatured 3/4/5/2/1. Sat 28 Nov 17:55: FairPaused true, GuessOpen false | Edit, S11 |
| 40 | D25 the closed fair | **FAIL** (as written) | DevSimulateLive set on the play server: FairCardService live true, liveEnabled true, open true; FairOpen stayed true. With Fair.LiveEnabled true no simulated-live server can close (issue 1) | S11 |
| 41 | D35 P1, the bows | PASS | No-weigh round: ContestCeremonyUntil > 0 at -0.02 s; CeremonyPhase "Ceremony"; Host "HostWinners" with the player in the podium's view; row 26 b = 0; coins 1550 → 1550; contest.entered 0 → 0. Next round, with a weigh (lumina, 1,402 lbs): granted once (+701 coins, entered 1, firsts 1, row 26 b = 1). People LastCheer "Podium" was seen at that ceremony; after the no-weigh round it already read "Podium" from the session's first ceremony, so no change event fired. Dark (S1): the quiet reset | S11, S1 |

## ISSUES

1. **[LOW] D25 cannot run as written.**
   - **Cause:** FairCardService.isOpen() = LiveEnabled or not countsAsLive(), and Balance.Fair.LiveEnabled is true (since Drop 5's release), so DevSimulateLive leaves the fair open. Measured: live true, open true, FairOpen true. Report 236 ran D25 with liveEnabled false.
   - **Impact:** none for players; the drill's premise is gone.
   - **Owner:** roblox-architect. Retire D25, or define a Studio-only way to drill the closed path (any such hook is a code change).
2. **[LOW] A stroke in the client's GO frame is dropped.**
   - **Cause:** Client.Regatta.updateRound turns Countdown into Playing on RenderStepped. The Studio play client renders at 15/s while FairTest taps run on Heartbeat at 60/s, so R1's tap at GO+0.03 often lands while FairPlay still reads Countdown (5 of 7 live races; measured RoundPhase Countdown at tap 1).
   - **Server side:** the judge was exact in every race (372 with 47 strokes, 380 when stroke 1 was dropped).
   - **Impact:** a human cannot react to GO within one frame, so the drill is the only thing affected.
   - **Owner:** roblox-architect: move R1's first stroke to GO+0.1 s, or accept 372/380. luau-scripter only if a press inside the GO frame should count.
3. **[LOW] D20.6b at 60 fps leaves load 3 short.**
   - **Cause:** a port of the shipped code at 60 fps runs the walkthrough's open-loop rhythm to 40/60 full pulls: loads 1-2 full, load 3 short in every seed (FairPlay's repeat and gap timing). The live run at Studio's 15 fps pulled all three full.
   - **Owner:** luau-scripter: confirm on a 60-fps client before release. roblox-architect: say whether D20.6b needs all three loads or only 240's 8.70-s first load.
4. **[INFO] D20.11's margin at ±40 ms is thin.** 20 seeds read 94.9 %; 100 seeds read 96.0 % (PASS on the larger sample). **Owner:** roblox-architect: name the sample size in the drill.
5. **[LOW] A Pat during a grazing dip shows no nod at the turn.**
   - **Cause:** by design ("a grazing dip already under way finishes instead, never cut short", CountrysideLife.lookAt). In S2 the press came at the dip's bottom, and that run showed no nod as the turn landed.
   - **Owner:** roblox-architect: accept it, or queue the nod after the dip.
6. **[INFO] A Prop "Sit" offer shows at the kite stand while 5.1 is dark** (D25b tour). It is not one of the five offers D25b forbids. **Owner:** roblox-architect: confirm that seat is meant to work while dark.
7. **[INFO] The Studio Assistant resets camera changes during execute_luau calls.**
   - **What happens:** it logs "The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to …" and puts the camera type back whenever it changes inside a call's window.
   - **Where it bit:** it undid S9's Scriptable rail view (the pop was then measured with a character pivot instead) and touched the weigh-off camera during an S11 call. The S7/S8 pops went unseen for the same reason.
   - **Owner:** Game Master, as a drill-method note: keep camera transitions out of call windows and poll from the Server VM.
8. **[INFO] One drill-script timing miss.** In S10a, FairTest start fired 1.2 s after a pivot that followed a race, before the bubble offered the race, so nothing was sent. It was offered seconds later. **Owner:** none; this is a method note.

**Also present:** ServerStorage.AgentHelpers (AgentControl and GameStateBridge, the Game Master's play-test helpers). This run did not install, use or remove them.

## Clean-up proof

- **After every session:** E4 reported "Dev* left anywhere: none".
- **After S13:** the full-tree scan of Workspace, ServerStorage, ReplicatedStorage, ReplicatedFirst, ServerScriptService, StarterGui, StarterPlayer and Lighting read: "place 94361761899405 / universe 10770294697 | running false | Dev* attributes anywhere: none | kit or clone instances: none".
- **Studio state:** Edit; DataModels Edit only.
- **Scripts:** all 71 game scripts byte- and djb2-equal to the committed mirror 1c76274 (71 of 71, none missing, none extra).
- **Tagged stores left behind:**
  - `GiantPumpkinPlayer_v1_Studio_d36`: unlocked, v4, coins 3500, lumina 5, card day 20766, holes 4, punched 30.
  - `GiantPumpkinPlayer_v1_Studio_d39`: unlocked, v4, keepsake held, fullDays 8, pennants regatta_1.

DRILLS: 40 of 41 PASS

GAME MASTER (2026-10-26): accepted as 40 of 41 with these rulings (GM decision 91):
- #1 D25 is retired: its premise (a closed fair under Fair.LiveEnabled false) ended with Drop 5's release. D25b (the 5.1 dark switch) is the live-safety drill now, and it passed.
- #2 the GO-frame stroke: accepted (no human reacts inside one frame); the next D19 run puts R1's first stroke at GO+0.1 s.
- #3 D20.6b: passes on load 1, as 240 measured (8.70 s) and as 239b asked; the player's real model is the closed loop D20.6 (60 of 60).
- #4 D20.11 is judged on 100 seeds (96.0 % at +-40 ms, 89.4 % at +-80 ms).
- #5 the Pat inside a grazing dip, by design (CountrysideLife's never-cut-short rule): accepted.
- #6 the KiteBench's Sit offer while dark is Drop 5's lookout seat, live since v796: as intended.
- #7 and #8 are method notes for the next drills.
- The tagged Studio stores (GiantPumpkinPlayer_v1_Studio_d36, _d39) are test stores; the launch store was never touched.
