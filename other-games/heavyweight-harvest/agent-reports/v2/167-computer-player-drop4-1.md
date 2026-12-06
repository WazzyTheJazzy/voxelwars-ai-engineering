=== TEST REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", step 6, 4.1's own walkthrough on the release candidate (commit 6dea240)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/167-computer-player-drop4-1.md (I did not write this file; the brief says the Game Master files this message)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (PLAY-TEST WALKTHROUGH; Game Master decisions 16, 28, 29 and later, 36 and 37)
Task: play 4.1's walkthrough as a returning player in Halloween week
Walkthrough: see the proofs below (win signals: Giants 5; Grower_rosie 2520/7; Gathered ≥ 4 at ContestEndsAt − 50; LastCheer "Podium" within 3 s of the ceremony; server honesty check)

Level completed: yes

GOAL VERIFICATION:
- Win signals (Walkthrough, Client reads; server time τ = serverNow − ContestStartsAt 1792224750, round end 1792225350 = 08:22:30 UTC):
  1. Giants 5, and Grower_rosie Lbs 2520 with TendDays 7, at the field.
  2. Gathered ≥ 4 at ContestEndsAt − 50.
  3. LastCheer "Podium" within 3 s of that round's ceremony.
  4. Server honesty check.
  5. Amendment (decision 16 #1): Gathered 0 at +30 s and Walking ≥ 3 at +40 s.
- Observed 1 (Client, round 9, first read after navigating to Bed1.TendAnchor, serverNow 1792224926.47, τ 176.5, me (115.0, 3.85, −142.7)):
  `"growersAttrs":{"Giants":5}`
  `"Grower_rosie|BedIndex=4|Lbs=2520|TendDays=7|Medal=1|Face=2|faceParts=Face:Neon"`
  `"rosieSign":{"adornee":"Workspace.Map.FestivalField.PrizeBeds.Bed4.BedSign","class":"SurfaceGui","enabled":true,"texts":["OwnerLabel=Rosie's Prize Pumpkin","GrowerMark=Fair grower","DaysLabel=Tended 7 days · Bronze"]}`
  `"anyGrowerOnBed1":false`, `"bed1OwnerUserId":45671162` with `"myUserId":45671162`
  The other four giants matched the walkthrough's table exactly, each Face Neon:
  - fern: bed 2, 1820, 7 days
  - theo: bed 3, 2145, 7 days
  - bert: bed 5, 1250, 5 days
  - mabel: bed 6, 2875, 7 days, Medal 1
  Giants had been 5 since my read-only watcher was installed at τ 36, and never changed (no Growers.Giants line in its log). So the "within 5 s of reaching the field" window holds trivially.
- Observed 2 (Client):
  - Direct reads: serverNow 1792225291.64 (ContestEndsAt − 58.4 s) `"Gathered":5`; serverNow 1792225319.41 (ContestEndsAt − 30.6 s) `"people":{"Animated":4,"Walking":0,"LastNotice":"board","Shown":8,"LastCheer":"Record","Gathered":5,"LastLine":"BoardHello"}`.
  - Watcher (GetAttributeChangedSignal on ClientFx.People, server-time stamps): `1792225270.01 People.Gathered=4`, `1792225271.01 People.Gathered=5`, no further Gathered line until `1792225364.02 People.Gathered=0`.
  - So Gathered was 5 at exactly ContestEndsAt − 50 (1792225300). I did not get a direct read at −50: my read ran 19 s late (MCP latency plus my own thinking), so the state at −50 is proved by the two bracketing reads and the unbroken watcher, not read at that instant.
  - At −30.6 s each gathered person stood on its mark: bert C10, parent C5, child C6, rosie C9 and board C2 (hub Fairgoer4), each `dxz=0.000`, `feetY=1.00`.
- Observed 3 (Client): `1792225351.80 People.LastCheer=Podium` = ContestEndsAt + 1.80 s (limit 3 s). Direct read at serverNow 1792225360.00: `"people":{"Animated":2,"Walking":0,"LastNotice":"board","Shown":8,"LastCheer":"Podium","Gathered":5,"LastLine":"BoardHello"}`.
  - The player's own weigh was in that round (round 16, τ ≈ 512-518, before the −70 cut-off at τ 530): `ContestEntryLbs=1015 ContestPlace=1 ContestEntrants=1` at serverNow 1792225270.2. `1792225270.22 People.LastCheer=Record` was the weigh's own cheer.
- Observed 4 (Server honesty check, twice):
  - serverNow 1792224786.5: `"players":1`, `"clientFxOnServer":false`, `"PrizeRace1UserId":0`.
  - serverNow 1792225421.48: `"playersCount":1`, `"clientFxOnServer":false`, `"PrizeRace1UserId":0`, `"recentErrors":[]`, `"folkNamesOnBoards":[]`, `"isAlive":true`, `"health":100`.
- Observed 5 (Client):
  - +30 s (serverNow 1792225380.06): `"label":"+30"` ... `"Gathered":0,"Walking":2` (folk: bert Linger, parent Pause, child Pause, rosie Walk, fern Walk, board Linger).
  - +40 s (serverNow 1792225390.01): `"label":"+40"` ... `"Walking":4` ... `"Gathered":0` (parent, child, rosie and fern walking).
  - The gathering broke up at +14.0 s (`1792225364.02 People.Gathered=0`).
- Match: yes
- Game responded: the five giants and signs at the field; Rosie and Bert tending and speaking; the podium took my 1,015 lbs weigh as place 1; the people gathered at the stage, cheered, dispersed and walked.
- Pre-session state: fresh (Gathered 0 and LastCheer nil at the first read; no Dev attribute or ClientFx in Edit at the start)

STEP-BY-STEP CHECKS (walkthrough numbering):
- Step 1 (programme), only partly seen:
  - Four boots, ClosedBy "Ready" every time, PreloadDone 17/17: ShownSeconds 3.11 (the walkthrough boot), 3.27, 2.77, 2.92.
  - The walkthrough boot's first read (serverNow 1792224754.90) found Phase Done, ClosedBy Ready, FirstRow "lantern", Rows 5, LoadingGui and LoadingBackdrop gone, HudGui enabled, CameraType Custom, RenderStepped 23 in 0.5 s.
  - I never saw Phase Splash or Programme, nor Row1's on-screen text, in that boot. `start_stop_play` returns about 2.8-3.3 s after the client starts, which is when the programme leaves.
  - In boot 4 the first read caught the programme in its leave (Phase "Leaving"): LoadingGui and LoadingBackdrop present, Skip button visible, 215 x 86 px. That boot drew the real date (see NOTES #4): rows "Prize Pumpkin Season", "The Weigh-Off", "Grow a giant"; Rows 3; FirstRow "opening".
  - The Halloween-week programme the screen draws, computed by the real FairShowcase.programmeAt in the client at the dev clock (Thu 29 Oct 12:30):
    - Heading: "Today at the fair · Thu 29 Oct".
    - Row 1: lantern, "Lantern Nights" / "Halloween week".
    - Row 2: season, "Prize Pumpkin Season" / "Grand Weigh-Off in 30 days".
    - Row 3: week, "Porcelain Doll week" / "Until Fri 30 Oct".
    - Row 4: evenings, "Fair evenings" / "Next: First Frost, 9:07 AM".
    - Row 5: weighoff, "The Weigh-Off" / "Every 10 minutes".
- Step 2 (Skip): not exercised. In all four boots PlayerGui.LoadingGui.SkipButton was gone ("Instance not found") when my click ran. The programme closed itself, ClosedBy "Ready", ShownSeconds ≤ 3.3 ≤ 15, LoadingGui gone, HudGui enabled. The walkthrough accepts that outcome, but I did not click the real Skip button.
- Step 3 (Client, τ 36.4):
  - People Shown 8, Animated 8, Walking 4, Gathered 0.
  - Mabel (Hub.People.Fairgoer3): `"FolkBadge.Plate.NameLabel=Mabel","FolkBadge.Plate.Role=Fair grower"`.
  - `"taggedUnderPeople":[]`: no tag under Assets.People or ClientFx.People. FairNpc tag total 6.
- Daily gift and Satchel:
  - The Satchel was not open at τ 36 (`"visible":false`). It was open on the gift page when ClientUiQuery ran, between τ 36 and ≈ 60, so it did not open at the join.
  - A real click on `SatchelGui.Satchel.Pages.GiftPage.ClaimButton`: Coins 2000 → 2150, GiftReady false, GiftTile 1.
  - A real click on `SatchelGui.Satchel.CloseButton`: Satchel.Visible false (τ 89.8).
- Step 5: see Observed 1.
- Step 6 (tenders):
  - Both read "Tend": Rosie at (102.0, 3.21, −165.0), Bert at (132.0, 3.21, −165.0). Theo (Hub Fairgoer2) tended at (176, 3.21, −115) at τ 176.
  - Within 9.3 studs of Rosie (round 10, τ 229) she was Tend/Mid and off screen, and gave no notice.
  - After I turned the camera onto her with the Right arrow (rounds 11-12), she was Near/onScreen, and the watcher stamped `1792224993.01 People.LastNotice=rosie` and `1792224993.01 People.LastLine=RosieHello` (τ 243). Card text "Morning! My giant's drinking well today." per report 146; I did not read it this run.
  - Bert: `1792225051.01 People.LastNotice=bert` and `People.LastLine=BertHello`, as I reached (111.2, 4.64, −147.2), 27.4 studs from him (τ 301).
  - Lines in the session, one at a time, none before 60 s:
    - KidHello, τ 96
    - RosieHello, τ 243
    - BertHello, τ 301
    - BertTip1, τ 405
    - RosieTip2, τ 430
    - BoardHello, τ 547
  - Gaps 147, 58, 104, 25 and 117 s. Per speaker: Rosie 187 s, Bert 104 s.
  - The card for RosieTip2 was read as `Adornee Workspace.ClientFx.People.Rosie.Head, Label=Missed a day? It still grows a little., MaxDistance 40`.
- Step 7: the weigh and the gathering are in Observed 2 and 3.
  - At Patch1.Slot1.PromptAnchor (−39.3, 4.64, −55.3) the Bubble showed Mode "Pumpkin" with WaterButton and WeighButton; Slot1 was Ripe, WeightLbs 1014.
  - A real click on `ActionGui.Bubble.Buttons.WeighButton` gave ContestEntryLbs 1015, ContestPlace 1, ContestEntrants 1, PumpkinsSold 6 → 7, Coins 2150 → 6695 (+4545), Heaviest 1015, Slot1 emptied.
  - Gathered went 4 then 5 at τ 520-521 (GatherLeadSeconds 80).
  - The ceremony's reward then took Coins to 7202 (the Server read at 1792225421).
- Step 8: Observed 5.
- Abort conditions: none triggered.
  - Programme gone by ≤ 3.3 s.
  - HudGui enabled at the first read (≈ +4 s).
  - No error from LoadingScreen, FairShowcase, FolkRules, GrowerBeds, FairFolk, FolkTalk, FairLife or FairClient.
  - Players 1, and no folk name on any board.
  - Shown never above 8, Giants never above 5.
  - CameraType Custom at every read after the weigh-in (first sample τ 541.6). I did not sample it inside the moment itself.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 5: (−44.0, 4.6, −72.0) → (−44.0, 4.6, −45.8), 26.2 studs). Every later navigation arrived.
- user_keyboard_input: WORKS (round 6: W held 1 s, (−44.0, 4.6, −45.8) → (−40.7, 3.65, −30.1), 16.0 studs). It also turned the camera: Right arrow ≈ 116°/s.
- Mode used: BOTH (navigation for walking; keyboard for the W test and the camera; user_mouse_input clicks by instance path for ClaimButton, CloseButton and WeighButton)
- Rounds spent on movement diagnosis: 0 beyond the two audit rounds
- AgentControl fallbacks: - None (no teleport, no moveTo, no InputHoldBegin)
- Transport TRACKER line committed at round 6: `# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`

ROUTE TAKEN:
- Planned: spawn → loading screen and Skip → gift and Satchel → (−44, 1, −45) → (90, 1, −45) → (90, 1, −147) → Bed1.TendAnchor → near a tender → Patch1 Slot1 weigh → Hub.Podium.ViewMark → the gathering, ceremony and dispersal.
- Actual (rounds are action-plus-read cycles; τ in seconds from ContestStartsAt):
  - Hub, rounds 1-6, τ 0-117.
    - The character joined at (−44.0, 4.64, −72.0), at Patch 1, not at Hub.SpawnLocation (0, 1.5, 0).
    - Round 1: start, programme gone, Skip not found. Round 2: step 3 reads and the honesty check. Rounds 3-4: gift claimed, Satchel closed. Rounds 5-6: the audit.
  - Route and field, rounds 7-15, τ 117-509.
    - Round 7: (−44, 1, −45) then (90, 1, −45), reached (89.2, 4.64, −45.2) at τ 146.7.
    - Round 8: (90, 1, −147) then Bed1.TendAnchor, reached (115.0, 3.85, −142.7).
    - Round 9: step 5 reads, at τ 176.5.
    - Rounds 10-12: Rosie's notice (the camera had to face her).
    - Round 13: (112, 0.5, −147), Bert's notice and line, and a live capture.
    - Rounds 14-15: the way back through (90, 1, −147), (90, 1, −45), (−44, 1, −45) to Slot1.PromptAnchor, at τ 509.
  - Patch1 and Podium, rounds 16-20, τ 509-603.
    - Round 16: the weigh. Round 17: Hub.Podium.ViewMark, standing at (36.2, 4.64, −19.3) at τ 541.6. Rounds 18-20: gathering, ceremony, cheer.
  - Aftermath, rounds 21-22: +30 and +40 reads, console, server check, stop.
  - No zone INCOMPLETE.

ROUND BUDGET:
- Rounds used: 25/30 (22 walkthrough rounds plus 3 extra boots, rounds 23-25, that only tried to eye the programme) | wall clock 15.4/20 min (08:12:20 to 08:27:45 UTC) | time-boxed: no
- Session 1 (the walkthrough) ran 08:12:20 to 08:24:05, about 11.8 min.
- Zone use against HARD MAX: Hub 6/6, field 9/10, Patch1 and Podium 5/8, aftermath 2/6.
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 2 (rounds 11-12, the camera had to face Rosie before she noticed me)

DEATHS: 0 total

WHAT WORKED:
- The loading programme: it left by itself every time (ClosedBy "Ready", 2.77-3.27 s, preload 17/17), with HudGui up and the camera Custom. The Halloween rows were right for the dev clock in 3 of 4 boots.
- The giants and signs, exactly as the walkthrough's table:
  - Giants 5; every Face Neon.
  - Rosie's sign reads "Rosie's Prize Pumpkin / Fair grower / Tended 7 days · Bronze" on Bed4.BedSign.
  - Bed 1 is mine, and no grower has BedIndex 1.
- The people: Mabel's badge "Mabel / Fair grower"; no tag on any template or clone; Shown 8 and never above.
- The tenders and the talk: Rosie, Bert and Theo tending; notices and lines honour the quiet start, one line at a time, the 25-s line gap and the 90-s speaker gap.
- The weigh and the podium: the seeded ripe slot weighed 1015 lbs as place 1 through a real click on the bubble's WeighButton, before the −70 cut-off.
- The ceremony: five people gathered exactly on C2, C5, C6, C9 and C10, feet at y 1.00. Gathered 4 → 5 at τ 520-521. LastCheer "Podium" at +1.80 s. They dispersed at +14.0 s and Walking was 4 at +40 s.
- Honesty: the server holds 1 player and no ClientFx; PrizeRace1UserId 0; no person on any board.
- Console clean: no error or warning from any game script (see Console).

CAPTURES (reports/v2/167-player-captures/; each viewed, taken with the Studio MCP's screen_capture, which rendered the live Client view 6 of 6 times):
- 01-programme-splash-backdrop-only.jpg: boot 2, about 0.5 s in. The loading backdrop and bunting on the brown ground; the programme text is still fading in and barely visible. NOT a legible programme frame.
- 02-programme-leaving-backdrop-lifting.jpg: boot 4 (the real-date draw), just after the leave. The backdrop's bunting dissolving over the first arrival at Patch 1 ("New plot 300 coins"). Not the programme itself.
- 03-field-grower-line-and-rosie-sign.jpg: step 5-6 at τ 432. Rosie's bed sign "Rosie's Prize Pumpkin / Fair grower / Tended 7 days · Bronze" on Bed 4, with her FolkSay card "Missed a day? It still grows a little." (RosieTip2) over her Fair-grower badge. Bert and his sign are in the distance. This is the Rosie's-sign and a-grower's-line capture.
- 04-stage-gathering-at-minus-30s.jpg: step 7 at τ 570 (ContestEndsAt − 30 s; the −50 s moment was missed). The stage from the ViewMark: my 1,015 lbs pumpkin on the podium, the host Hattie Marrow (Fair host badge) in a witch hat, Rosie's and Bert's badges at the back. The gatherers behind the podium are small or out of frame.
- 05-ceremony-plus-1.6s-before-cheer-stamp.jpg: the ceremony at ContestEndsAt + 1.58 s, first confetti specks over the podium. LastCheer "Podium" was stamped 0.2 s later (+1.80 s). No frame shows the cheer itself.
- Not obtainable: a legible programme frame, and a frame of the cheer or of the −50 s gathering at the instant.

NOTES FOR THE GAME MASTER (not issues):
1. Capture kit on this display. The screen is now 1920x1080, so the Studio window is 1936x1048.
   - world/d4-62, d41-114 and d41-128 refuse it: they require ≥ 2000 px wide and crop for 2556 x 1153.
   - My scratch copies with the size check relaxed (scratchpad/cp167: cap167.ps1, burst167.ps1, burst167s.ps1) made ordinary-looking JPEGs of a STALE viewport, the last frame of an earlier play session. Frame after frame was byte-identical, and the kit's blank check does not catch it.
   - CopyFromScreen returned the same stale frame.
   - Meanwhile the client ran at 46 fps (RenderStepped 46 / Heartbeat 45 in 1.02 s), the window was fronted before the first bursts, and the display idle clock was under 8 min.
   - I cited none of those frames. screen_capture worked every time in play.
2. The programme cannot be eyed after `start_stop_play`. It returns about 2.8-3.3 s after the client starts, which is when the programme leaves. A capture or a Skip click sent after it found the screen gone or leaving in all four boots.
   - The brief forbids the ReplicatedFirst hook that would hold it.
   - Real programme frames exist in reports/v2/142-design-captures/ and 152-ui-captures/.
   - The Skip button's real click is still unexercised by me (decision 14 #3 gave the playtester Return and the cap drill).
3. The step-7 read at exactly −50 s is hard through the MCP. For the next brief: install the read-only watcher at step 3 (a GetAttributeChangedSignal listener on ClientFx.People, log stamped with workspace:GetServerTimeNow()). It proved Gathered, LastNotice, LastLine and LastCheer times to 0.01 s here, and a bracketing read does the rest. Put the wait loop inside the read call.
4. Dev-clock boot and the real date (decision 36): 1 of 4 boots drew the real date's programme (boot 4: FirstRow "opening", Rows 3, heading "Today at the fair · Sat 17 Oct").
   - The walkthrough boot (boot 1) drew "lantern" correctly, and boots 2 and 3 did too. Boot 4 was an extra, so I did not restart it.
   - The programme redraws when SeasonClockOffset arrives, so this is the known Studio-only race (164 #3).
5. Step 6 wording: a tender notices only when she is Near, which needs her on screen. `character_navigation` does not turn the camera.
   - Within 9.3 studs but off screen she was Tend/Mid and silent for about 13 s. After I turned the camera, notice and greeting came in the same 1-s tick.
   - Suggested wording: "face her".
6. Join position: the character appears at the patch, (−44.0, 4.64, −72.0), not at Hub.SpawnLocation. The route's first waypoint (−44, 1, −45) is 27 studs ahead.
7. The Satchel's gift page was not open 35 s after the join; it opened by τ ≈ 60. Decision 16 #3 says it opens at the join.
8. The Studio MCP prints `VirtualInput::SendMousePosition: position (x, y) hits CoreGUI` from its own TestAutomationUtils when a mouse move crosses the top bar. These are not game output.

BUGS FOUND:
- None

Issues Found:
- None

Console: clean for game scripts. Rounds 22-25: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" and four MCP `VirtualInput::SendMousePosition ... hits CoreGUI` lines (NOTES #8). Server recentErrors [] at τ 671.
Screenshots: 6 taken with screen_capture (5 kept in reports/v2/167-player-captures/; the sixth, a boot-3 arrival frame, not kept), 0 timed out, 0 white. About 85 PrintWindow/CopyFromScreen frames were taken and discarded as stale (NOTES #1).
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (GameStateBridge and AgentControl in ServerStorage.AgentHelpers; the Game Master removes them before the release)

CLEAN-UP: after every stop (4 stops in all) the next Edit call removed DevSeasonClock, DevDataMode, DevSeedJson and DevPlayLock. The last sweep shows ServerStorage attributes [], no Dev* or SeasonClockOffset attribute on Workspace, ReplicatedStorage, ReplicatedFirst or ReplicatedFirst.LoadingScreen, and no ClientFx in Edit. get_studio_state shows Edit only. Nothing was saved or published.

PLAY SESSION STOPPED: yes
