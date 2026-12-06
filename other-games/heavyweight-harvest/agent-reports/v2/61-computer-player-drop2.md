=== TEST REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), step 6: the play-test walkthrough
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/61-computer-player-drop2.md (the Game Master files this text; I wrote no file)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (Drop 2 delta) on architecture-v2.md (Drop 1) and architecture.md (v1)
Task: play the Drop 2 build as a brand-new player along the walkthrough, real input first, and prove both goals through server attributes: onboarding (TutorialStep 6) and the first weigh-off (ContestEntered >= 1)
Walkthrough: plant, water, weigh, buy a seed, replant; win signals Players.<name> TutorialStep = 6 within 6 s of the replant, and Players.<name> ContestEntered >= 1 within 15 s after T (T = ReplicatedStorage ContestEndsAt read at step 5)

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): TWO goals. (1) Players.Partydude896 attribute TutorialStep = 6 within 6 s of the replant (backup PumpkinsSold >= 1). (2) Players.Partydude896 attribute ContestEntered >= 1 within 15 s after T; T = ReplicatedStorage ContestEndsAt read at step 5 = 1791885990.
- Observed (1, onboarding; Server, round 10, after the real mouse click on PlayerGui.ActionGui.Bubble.Buttons.PlantButton). My read-only Server logger (it samples the same attributes GameStateBridge returns and writes only to the Lua `shared` table) logged, in server seconds:
    "1791886030.40 P.TutorialStep: 4 -> 5"
    "1791886034.37 P.TutorialStep: 5 -> 6"
  Step 6 arrived 3.97 s after step 5 (limit 6 s). GameStateBridge.snapshot read at t=1791886036.31: "TutorialStep=6 PumpkinsSold=1 Coins=66 Heaviest=76 Seeds_patch=0 DataState=Ready ContestEntered=1". The Client copy agreed: "1791886030.33 TutorialStep(c): 4 -> 5", "1791886034.41 TutorialStep(c): 5 -> 6".
- Observed (2, contest; Server, rounds 7-8, T = 1791885990). Logger lines:
    "1791885990.74 P.ContestEntered: 0 -> 1"   (T + 0.74 s; limit 15 s)
    "1791885990.74 P.Coins: 56 -> 66"          (+10)
    "1791885990.74 P.ContestEntryLbs: 76 -> 0", "P.ContestPlace: 4 -> 0", "RS.ContestEntrants: 1 -> 0"
    "1791885990.74 RS.ContestStartsAt: 1791885870 -> 1791885990", "RS.ContestEndsAt: 1791885990 -> 1791886110"
    "1791885990.74 RS.ContestCeremonyUntil: 0 -> 1791885996.696"
  GameStateBridge.snapshot read at t=1791885994.74: "ContestEntered=1 ... ContestEntryLbs=0 ContestPlace=0 ... ContestEndsAt=1791886110 ContestCeremonyUntil=1791885996.696". Before T the entry was "ContestEntryLbs=76 ContestPlace=4" with "ContestEntrants=1", read at t=1791885923.75.
- Observed (final raw JSON, GameStateBridge.snapshotJson, round 18, os=1791886340), verbatim fragments:
    "TutorialStep":6  "PumpkinsSold":2  "ContestEntered":2  "ContestEntryLbs":0  "ContestPlace":0  "Coins":163  "Heaviest":87  "DataState":"Ready"  "PatchIndex":1  "GiftReady":true
    "ContestStartsAt":1791886230  "ContestEndsAt":1791886350  "ContestEntrants":0  "ContestCeremonyUntil":0  "PodiumRoundEndsAt":1791886350
    "recentErrors":[]
- Match: yes (both goals)
- Game responded:
    - plant -> Slot1 Crop "patch", WaterGainLbs 56, Bubble Mode "Pumpkin".
    - water -> TutorialStep 2.
    - weigh -> full moment, Purse shown, ContestEntrants 1, entry 76 lbs rank 4.
    - stall opened by itself on arrival, buy -> Seeds_patch 1, TutorialStep 4.
    - replant -> TutorialStep 5, then 6.
    - at T -> ceremony, +10 coins, "Your first weigh-off!" card (CardKind "First"), then the round marker appeared.
- Pre-session state: fresh (round 0, before any input: TutorialStep 0, PumpkinsSold 0, Coins 0, Seeds_patch 1, ContestEntered 0, ContestEntryLbs 0, ContestPlace 0, ContestEntrants 0, DataState "Ready", PatchIndex 1)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (-44.0, 4.6, -40.0) -> (-44.0, 4.6, -44.4), 4.4 studs)
- user_keyboard_input: WORKS (round 2: (-44.0, 4.6, -44.4) -> (-47.4, 4.6, -50.3), 6.8 studs; W held 0.4 s)
- Mode used: BOTH (navigation for every walk; keyboard for E and R and the W audit; mouse by instance path for every button)
- Rounds spent on movement diagnosis: 0 beyond the two audit rounds
- AgentControl fallbacks: - None. No prompt InputHoldBegin, no direct remote fire, no teleport, no moveTo, no resetCharacter. `AgentControl.log()` read once at the end returned []. execute_luau was used for reads only: GameStateBridge reads, plus a Server and a Client logger that wrote only to the Lua `shared` table, never to the DataModel.

ROUTE TAKEN:
- Planned: Hub spawn -> Patch1.Gate.ArrivalPoint -> Slot1.PromptAnchor (plant, water, weigh; record T) -> Hub.SeedStall.CustomerMark (buy, close) -> Slot1.PromptAnchor (replant) -> wait for T (no panel open)
- Actual, in rounds (a round is one input or one wait; round 0 is the start and the reads):
  - Round 0: tools/front.ps1 ("front2 245416 wasIconic=False nowIconic=False foreground=True", window management only). Pre-flight in Edit. Start, console, Server snapshot and Client read (step 1), both loggers started.
  - Patch1, rounds 1-5:
    - 1: navigation audit.
    - 2: keyboard audit.
    - 3: E plant.
    - 4: R water.
    - 5: E weigh (first weigh-in). T recorded = 1791885990.
  - Hub Seed Stall, rounds 6-8: navigation to CustomerMark (6), mouse click Card_patch.BuyButton (7), mouse click Stall CloseButton (8).
  - T arrived during step 6, as the walkthrough allows. The stall closed 0.51 s before T (server 989.49 vs T 990.00).
  - Patch1 replant, rounds 9-10: navigation back to Slot1.PromptAnchor (9), mouse click on PlantButton (10).
  - Extras, rounds 11-18, after both goals were proven:
    - 11: R on a second pumpkin.
    - 12: close the gift pop-up by mouse.
    - 13: E second weigh-in.
    - 14: mouse tap on HudGui.RoundMarker.
    - 15: navigation to Podium.ViewMark.
    - 16: wait for T3, screenshot, card read.
    - 17: mouse BagButton, then RibbonsTab.
    - 18: mouse Satchel CloseButton, final reads, stop.
  - Zone use against HARD MAX: Patch1 first loop 5/6, Stall 3/6, replant 2/6, wait and verify with extras 8/12. No zone INCOMPLETE.

ROUND BUDGET:
- Rounds used: 18/30 (plus the round-0 start) | wall clock: about 10.8/20 min (about 650 s from the start call to the stop call, estimated from the server clock stamps) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total

WHAT WORKED (measured, in walkthrough order; times are server seconds, T = 1791885990):
- Step 1 (first read at 1791885755.41, about 25 s after the start call):
  - Server:
    - Character at (-44.0, 4.6, -40.0) = Patch1.Gate.ArrivalPoint (-44, 4, -40).
    - DataState "Ready", PatchIndex 1, TutorialStep 0, Seeds_patch 1, PumpkinsSold 0.
    - ContestStartsAt 1791885750, ContestEndsAt 1791885870 (diff 120), ContestEntrants 0, ContestCeremonyUntil 0.
    - Podium1Grower 3, Podium2Grower 2, Podium3Grower 1, Podium1/2/3UserId 0 (Podium1/2/3Lbs 900/350/120).
    - ContestEntered 0, ContestEntryLbs 0.
    - Passes: Pass_BrassCan, Pass_ExtraSlot and Pass_Growth2x all true (SlotsUnlocked 2).
  - Client:
    - HudGui.RoundMarker.Visible false.
    - GoalChip GoalKind "FirstRibbon", "Weigh your first pumpkin".
    - Purse hidden.
    - WeighIn LastPlaceTag 0, LastHop 0, MomentKind "".
    - ContestCard hidden (CardKind "", CardCount 0).
    - Bubble Mode "EmptyPlot", SlotIndex 1, PlantButton visible.
    - Podium ShownRound 1791885870 = ContestEndsAt.
    - Camera Custom.
    - RenderStepped 26 frames in 1 s (Studio ticks at about 25.7 Hz, as in report 60; viewport 1651 x 1153).
  - Not re-read from Drop 1's step 1: Trail Target at spawn, Host LastLineKey, Patch1.FreeDecor placement.
- Steps 2-3: the Bubble was on Slot1, Mode "EmptyPlot", PlantButton visible.
  - Real E at 6.7 studs from the prompt at 867.56: Slot1 Crop "patch", TutorialStep 0 -> 1, Seeds_patch 1 -> 0, Slot1 WaterGainLbs 0 -> 56 (then 45 at 870.12 as it grew; > 0 as required).
  - Client: Bubble Mode -> "Pumpkin", WaterButton.GainLabel.Visible true (text "+34 lbs" at the read, 20 s later).
- Step 4: real R at 893.69: TutorialStep 1 -> 2, Slot1.WaterReadyAt 0 -> 1791885953. Slot1 Ripe false -> true at 900.22 (32.7 s after planting).
- Step 5: real E at 917.49. All of these changed at that one server instant (inside the 2 s bound):
    - TutorialStep 2 -> 3
    - PumpkinsSold 0 -> 1
    - Coins 0 -> 76
    - Heaviest 0 -> 76
    - ContestEntryLbs 0 -> 76 (== Heaviest)
    - ContestPlace 0 -> 4 (rank 4: 76 lbs is under the lightest grower's 120)
    - ReplicatedStorage ContestEntrants 0 -> 1
    - Slot1 emptied
  - Client, the first weigh-in stayed quiet: no WeighIn LastPlaceTag or LastHop event at all (both stayed 0).
  - MomentKind "Full" 917.49 -> "" 920.52 (3.03 s). Camera Scriptable 917.49 -> Custom 921.23 (3.74 s, never stuck).
  - Purse shown at 919.94. Chip "White ribbon earned!" at 921.70, then GoalKind "Ribbon" and "Next ribbon: 100 lbs" at 924.14 (2.44 s).
  - No contest UI before the first result: HudGui.RoundMarker.Visible stayed false from 817.63 until 997.66, and MomentGui.ContestCard was never shown, from round 0 to T.
- Step 6: navigation to CustomerMark ended at (-0.4, 4.6, -11.0).
  - The Stall opened by itself on arrival at 965.10 (Bubble Mode "Stall"). Card_patch.StockLeft.Visible true ("6 left").
  - Real mouse click on Card_patch.BuyButton at 987.46: TutorialStep 3 -> 4, Coins 76 -> 56 (-20), Seeds_patch 0 -> 1, ShopBought_patch 0 -> 1.
  - Real mouse click on Stall CloseButton: Stall.Visible false at 989.49.
- Step 8 (it ran before step 7 here, because T landed during the stall trip):
  - Server: see GOAL VERIFICATION (ContestEntered 0 -> 1 at T + 0.74; Coins +10, the minimum).
  - Client:
    - Podium.CeremonyPhase "Call" at 978.05 (T - 12), "Ceremony" at 990.78, "Clear" at 996.85, "" at 998.83. Podium.ShownRound moved to 1791886110 at 998.24.
    - MomentGui.ContestCard: Visible true, CardKind "First", CardCount 1 at 993.23 (T + 3.23). Title "Your first weigh-off!", detail "Thanks for entering · +10 coins". It left at 997.78 (visible 4.55 s) and CardKind went back to "".
    - HudGui.RoundMarker.Visible false -> true at 997.66 (0.12 s before the card left, as it slid into the marker). LanternsLit 5 -> 0 at 996.85 and 0 -> 1 at 997.08, so it was 1 when the marker appeared (required: between 0 and 1).
- Step 7: real mouse click on the bubble PlantButton at Slot1 (-43.6, 4.6, -44.7).
  - TutorialStep 4 -> 5 at 1791886030.40 (Seeds_patch 1 -> 0, Slot1 Crop "patch").
  - TutorialStep 5 -> 6 at 034.37 (+3.97 s).
- Extras beyond the walkthrough:
  - Gift pop-up.
    - The Satchel opened itself on the Gift tab at 1791886035.13 (0.76 s after TutorialStep 6; GiftReady true; the screenshot shows Day 1, 150 coins). I did not claim it.
    - It had been open 37 s when the round-11 screenshot showed it. I closed it with a real click on SatchelGui.Satchel.CloseButton at 087.21 (open 52.3 s in all), 22.5 s before the next boundary. It did not reopen.
  - T2 = 1791886110 with no entry in that round: CeremonyPhase "Call" -> "" at 110.23 with no "Ceremony". No card, Coins unchanged at 66, ContestEntered stayed 1. No grant for a round without an entry.
  - Second weigh-in (real E at 113.88, 3.7 s after T2):
    - Coins 66 -> 153 (+87), Heaviest 76 -> 87, ContestEntryLbs 0 -> 87, ContestPlace 0 -> 4, ContestEntrants 0 -> 1.
    - WeighIn LastPlaceTag 0 -> 4 at 115.94 (+1.98 s, the "in the weigh-off" tag). LastHop stayed 0 (no hop for rank 4).
    - RoundMarker stepped aside at 114.19 and came back at 116.99. MomentKind "Full" -> "" took 3.03 s. Camera Scriptable -> Custom took 3.62 s.
  - Marker tap (real click on HudGui.RoundMarker): Workspace.ClientFx.Trail Target = "Workspace.Map.Hub.Podium.ViewMark", 16 dots from (-42.1, 1.75, -43.4) toward (3.1, 2.4, -3.9).
  - Navigation from Patch1 to Podium.ViewMark ended at (18.7, 4.6, 9.7), 0.4 studs horizontally from the mark (19, 1.1, 10). Plates read "Mabel / 900 lbs", "Theo / 350 lbs", "Fern / 120 lbs".
  - T3 = 1791886230, player standing at the ViewMark:
    - Server: Coins 153 -> 163, ContestEntered 1 -> 2, ContestEntryLbs 87 -> 0, ContestPlace 4 -> 0, ContestCeremonyUntil 1791886236.368 (grant at 230.52). Coins ledger: 76 - 20 + 10 + 87 + 10 = 163.
    - Client: Phase "Call" 218.14, "Ceremony" 230.53, "Clear" 236.48. The card appeared at 232.98 (T3 + 2.98): CardKind "Thanks", CardCount 2, "Thanks for entering!" / "+10 coins · 87 lbs Patch Pumpkin". It was visible 4.56 s, until 237.54.
    - Screenshot 3 (T3 + 6.4 s) shows that card and the Host's bubble line "1st Mabel! 2nd Theo! 3rd Fern! Well grown, everyone!".
  - Ribbons tab (real clicks: HudGui.BagButton, then SatchelGui.Satchel.Tabs.RibbonsTab):
    - Titles "Personal best" and "Weigh-off rosettes". Rosettes First ×0, Second ×0, Third ×0, "Entered ×2".
    - Ladder: White (no lbs), Green 100, Red 250, Blue 500, Purple 1,000, Gold 2,000 lbs. RibbonsTab.Dot hidden (no place 1-3).
    - Closed with a real click on CloseButton at 338.56 (11 s before T4, which had no entry).
  - PlayerGui in play: HudGui, ActionGui, MomentGui, StallGui, SatchelGui plus Roblox's own "Freecam" ScreenGui; TextBoxes 0.
- Abort list: none of it fired. No PatchIndex or DataState delay, Ripe 32.7 s after planting, ContestEndsAt present at spawn, ContestEntryLbs set at the weigh-in instant, ContestEntered 1 at T + 0.74 s, camera Scriptable at most 3.74 s, no error from Main, a Service, FairClient or a Client module.
- No purchase or Robux prompt appeared, so nothing was dismissed or confirmed.
- Not exercised:
  - F / BoostPrompt: Instant Grow carries Price_InstantGrow 32 (a Robux product; GrowTokens 0 would open a purchase prompt). It is off the route, so deliberately not pressed.
  - Bubble clicks on WaterButton, WeighButton, StallButton and FindSeedsButton (E and R were used for water and weigh; the stall opened by itself).
  - MomentGui.WeighIn.SkipButton.
  - Top-3 ranks, so the Placed card, mini podium, hop, place medal and the rail pop were not seen. Both entries were rank 4 (76 and 87 lbs against growers at 120, 350 and 900).
  - The A6 path (a panel still open at T; the stall closed 0.51 s before T here, so a slower click-through would have hit it).
  - Drop 1 step 3 and step 5 model checks (Runtime.Pumpkins.P1_S1, proxy, ScaleShow).
  - A second player, the Host's walk to PodiumMark, bell and fanfare audibility (ids load, nobody listened).
- Method notes:
  - From round 7 on, an input call and its read calls went out in one block, with the reads starting on task.wait. The loggers stamped every change with the server clock, so each effect is attributed to its input.
  - A bigger wall-clock margin than the 120 s round: the stall trip ran 72 s from weigh-in to T.

BUGS FOUND:
- None

Issues Found:
- None

Console: clean of game errors, read at rounds 0, 11, 15 and 18.
- "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" is the designed Studio-only notice, present from the start.
- One Studio Assistant harness line first seen at the round-11 read: "[Roblox][sabuiltin_Assistant...TestAutomationUtils] VirtualInput::SendMousePosition: position (184.8, 249.1) hits CoreGUI." It comes from the MCP mouse tool's own script, not a game script, and every click still had its intended effect (same as report 38).
- GameStateBridge recentErrors was [] in every snapshot and at the end.
Screenshots: 3 taken, 0 timed out.
- ScreenCapture_1, round 11: HUD, Gift pop-up open, pumpkin "73 LBS RIPE".
- ScreenCapture_2, round 15: round marker with the entry-ribbon icon and 2 lit pips, Seed stall bubble.
- ScreenCapture_3, T3 + 6.4 s: the "Thanks for entering!" card and the Host's line.
- The first capture came at round 11, not round 1: I skipped it to save wall clock; the loggers carried the evidence.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (ServerStorage.AgentHelpers with GameStateBridge and AgentControl present in Edit after the stop; ServerStorage attribute DevContestRoundSeconds = 120 still set and untouched; Edit otherwise untouched, nothing saved or published)

PLAY SESSION STOPPED: yes (start_stop_play is_start false; get_studio_state lists Edit only)