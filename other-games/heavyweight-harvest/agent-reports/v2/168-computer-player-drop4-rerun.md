=== TEST REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", step 6: Drop 4's walkthrough re-run on the 4.1 release candidate (commit 6dea240), as a regression walk
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/168-computer-player-drop4-rerun.md (I wrote no report file; the Game Master files this message)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (PLAY-TEST WALKTHROUGH steps 1-12; decisions 13, 19, 24; 4.1 amendments from the brief; compared with reports/v2/122)
Task: play Drop 4's walkthrough as a new player inside an open season (onboarding, plant the Prize Pumpkin at Bed1, the extra tend after 3 h, the next day's tend, an evening, this week's variety), and check that 4.1's loading programme and walking people do not get in its way
Walkthrough: win signal Players.<name> PrizeTendDays = 2 and PrizeLbs = 470 within 5 s of step 11's tend (Server); backup TutorialStep 6

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.Partydude896 attributes PrizeTendDays = 2 and PrizeLbs = 470 within 5 s of step 11's tend. Backup TutorialStep 6 (reached at 1792226475.04).
- Observed (Server, step 11's real E key press; fragments verbatim):
  - Read-only Server watcher (AttributeChanged, stamped workspace:GetServerTimeNow()), all in one server frame:
    "1792226796.26 P.PrizeLbs=470", "1792226796.26 P.PrizeTendDays=2", "1792226796.26 P.PrizeTendsToday=1", "1792226796.26 P.PrizeNextTendAt=1792856108", "1792226796.26 P.PrizeReady=false".
  - Client watcher: "1792226796.31 PrizeBanner.BannerKind=Tend", +0.05 s after the write, visible until 798.52 (2.21 s).
  - GameStateBridge snapshot, serverNow 1792226804.84, after the tend: "PrizeTendDays":2 "PrizeLbs":470 "PrizeTendsToday":1 "PrizeReady":false "TutorialStep":6 "PumpkinsSold":2 "isAlive":true "health":100 "rsSeasonState":"Open" "recentErrors":[]
    - The first read ran 8.6 s after the write because of call latency. The watcher stamp is what proves the 5-s window: both values were written in the tend's own frame.
- Match: yes
- Game responded:
  - Workspace.Runtime.Prize.Prize_45671162 Lbs 470.
  - Bed1 sign: "Partydude896's Prize Pumpkin" / "Tended 2 days".
  - Season tab (real clicks on HudGui.BagButton, then Tabs.SeasonTab): SatchelGui.Satchel OpenTab "Season"; PrizeCard WeightLabel "470 lbs", DaysLabel "Tended 2 days", StatusLabel "Next tend in 3h", NextMedalLabel "Bronze at 2,500 lbs".
  - PrizeRace Row1 "1 / Partydude896 / 470 lbs", YouLabel "You: 470 lbs · #1" (read at 854.92).
  - Standings (Memory mode): rows [{"name":"Partydude896","tie":999,"userId":45671162,"lbs":470}].
- Pre-session state: fresh. First Server read at serverNow 1792226306.98: TutorialStep 0, PumpkinsSold 0, PrizeTendDays 0, PrizeLbs 0, PrizeReady true, PrizeNextTendAt 0. SeasonState "Open", SeasonId 1, SeasonWeek 1, FairEvent 1 ending 1792772850. SeasonClockOffset 545835, so the season clock was 1792772142, 708 s before Golden Hour's end. Memory mode.

STEP-BY-STEP CHECKS (walkthrough numbering; server times are workspace:GetServerTimeNow(); "122" = report 122):
- Step 1, the 4.1 loading programme:
  - It left by itself in both boots; I could not click Skip. The programme was already gone at the first read, about 3 s after start_stop_play returned.
  - Boot 1 (the walkthrough boot), first Client read at 1792226304.82: LoadingGui and LoadingBackdrop gone, SkipButton absent, LoadingScreen hooks ClosedBy "Ready", LoadingPhase "Done", ShownSeconds 4.1076, FirstRow "eveningnow", Rows 5, PreloadDone 17 / PreloadTotal 17. HudGui Enabled, CameraType Custom, RenderStepped 23 frames in 0.51 s.
  - Boot 2, a short extra, read at 1792227099.84: ClosedBy "Ready", ShownSeconds 3.1668, FirstRow "eveningnow", Rows 5, preload 17/17.
    - There I sent the Skip click in the same block as the start call. user_mouse_input returned "Success", but the hooks still read ClosedBy "Ready", so the Skip path (ClosedBy "Skip") was not exercised.
    - The click may have hit the button during its 0.35 s leave fade. I cannot tell.
  - FirstRow "eveningnow" is the dev clock's row (Fri 23 Oct 16:15 lists eveningnow, season, week, lantern, weighoff). The decision-36 real-date draw ("opening") did not occur in either boot, so no restart was needed.
  - Drop 4's step 1 otherwise:
    - Character at (-44.0, 4.64, -72.0), the Patch1 ArrivalPoint.
    - SeasonState "Open" at the first Server read, 3 s after start. Stock_porcelain 2 (122: 3), Stock_blackfutsu 0.
    - FairEvent 1 ends 708 s after the season clock. Entrance.GateOpen present; ServerStorage.SeasonParked holds Gate (14 parked).
    - PrizeTendDays 0, PrizeReady true. EventChip hidden, GoalKind "FirstRibbon". Bed1 OwnerUserId 45671162, TendAnchor (116, 2.5, -142).
  - NOT read this run: the camera against SpawnCameraMark, the Trail Target at arrival, and the host's HostWelcome.
- Step 2 (plant, water, weigh, all by real keys):
  - E plant: TutorialStep 1 at 356.53 (Seeds_patch 1 to 0, Slot1 crop patch, WaterGainLbs 44).
  - R water: TutorialStep 2 at 369.29.
  - Ripe about 33.9 s after planting (GoalProgress 100 at 390.41).
  - E weigh: Coins 73, PumpkinsSold 1, TutorialStep 3 at 397.65 (122: Coins 82).
  - Camera Scriptable 397.70 to Custom 401.33 = 3.63 s (122: 3.60 s; limit 5 s).
  - EventChip.Visible became true at 401.33, the same stamp as the camera's return to Custom: 0.00 s after the weigh-in's end (122: 0.00 s; limit 2 s). Chip "Golden Hour" / "10:06 left" (122: "8:57 left").
  - Trail Target Hub.SeedStall.CustomerMark, same as 122.
- Step 3 (stall, buy, replant):
  - One navigation arrived 3.64 studs from CustomerMark at (-34.85, 4.64, -0.86), with no short stop (122: a stop and one retry). The stall auto-opened at 430.9.
  - Card_porcelain Visible, NewBadge Visible, UntilLabel "Until Fri 12 PM" (identical to 122). Card_blackfutsu hidden.
  - Real click on Card_patch.BuyButton: Coins 73 to 53, Seeds_patch 0 to 1, TutorialStep 3 to 4 at 447.94. Real click on Stall.CloseButton: panel closed, chip back at 449.65.
  - Replant by E: TutorialStep 5 at 471.02, then 6 at 475.04 = +4.02 s (122: +4.01 s; limit 6 s).
  - The Gift satchel opened by itself 1.21 s later (122: 0.60 s), OpenTab "Gift". I closed it with a real click on SatchelGui.Satchel.CloseButton (decision 19 #5) before step 4.
- Step 4 (second weigh):
  - Slot1 was ripe at 72 lbs after a water press. E weigh: PumpkinsSold 2, Coins 53 to 129 (+76; 122: +70) at 520.70.
  - GoalChip GoalKind "Prize" at 520.72 (+0.02 s; 122: +0.05 s). GoalLabel "Plant your free Prize Pumpkin" (decision 27's copy; 122 read "Plant your Prize Pumpkin").
  - Trail Target Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor when read at 534.98 (+14.3 s). The Trail's own change was not stamped (122: +3.84 s, 16 dots).
  - CHANGED, issue #1: the second weigh-in was a full 3.62 s moment (Scriptable 520.72 to 524.34), where 122's was a Quick moment. The host said "HostBest", and Host LastLineKey never became "HostSeasonIntro". The player stood 17.2 studs from the ArrivalPoint, inside the 40-stud radius.
- Step 5:
  - The route (-44,1,-45), (90,1,-45), (90,1,-147), then Bed1.TendAnchor: every hop arrived, 0 stops short, 0 retries, 0 stuck rounds (122: 15 stuck-recovery rounds, since fixed by the Trail fences of report 125).
  - After the second hop I stood at (89.32, 4.64, -45.22). The Prize bubble appeared at 710.89.
  - I did not time the 16.7-s route to the second. Hop calls were separated by call latency, and the bubble came 14.9 s after the read at the second hop.
  - Arrival at (115.28, 3.65, -142.52), 1.46 studs from the TendAnchor (122: 1.5). ActionGui.Bubble Mode "Prize", TendButton Visible with KeyHint "E", client TendPrompt Enabled, range 12; Trail Target cleared on arrival. All identical to 122.
- Step 6 (real E at about 734.5):
  - At 734.53: PrizeLbs 200, PrizeTendDays 1, PrizeTendsToday 1, PrizeNextTendAt 1792783369 (exactly +3 h of season clock), PrizeReady false. PrizeRank 1 at 734.56.
  - Prize_45671162 Lbs 200, BedIndex 1. Sign OwnerLabel "Partydude896's Prize Pumpkin", DaysLabel "Tended 1 day".
  - PrizeBanner BannerKind "Planted" at 734.59 (+0.06 s; 122: +0.05 s; limit 1 s), visible until 737.80 = 3.21 s (122: 3.21 s).
- Step 7: second E: PrizeTendsToday stayed 1, PrizeLbs 200 (read at 768.06). The abort did not fire.
- Step 8: DevHooks Season Clock with the player's own PrizeNextTendAt (1792783369) returned "clock 1792783369 offset 556601". PrizeReady true in the same server frame (stamp 768.06; 122: 0.02 s; limit 2 s).
- Step 9: a real mouse click on ActionGui.Bubble.Buttons.TendButton: PrizeLbs 250, PrizeTendsToday 2, PrizeTendDays 1, PrizeNextTendAt 1792794180, PrizeReady false at 779.54 (122: E key; the same 250 and 2).
- Step 10: DevHooks Season Clock 1792845300 returned "clock 1792845300 offset 618512". PrizeReady true in the same frame (788.36); PrizeTendsToday reset to 0; FairEvent 0 (no evening at Sat 12:35 UTC). EventChip hidden.
- Step 11: real E: see GOAL VERIFICATION (+220: 200 + 50 + 220 = 470).
- Step 12: real clicks on BagButton then SeasonTab; Season tab as in GOAL VERIFICATION.
  - The evening and the week's variety, as a player sees them:
    - The EventChip "Golden Hour".
    - The Season page's Fair evenings: Golden Hour 9:07 AM, First Frost 10:07 AM, Harvest Moon 11:07 AM (this machine's local time, with the evening look lines).
    - The stall's Porcelain Doll card "New this week" / "Until Fri 12 PM".
    - The Season page's WeekCard "Porcelain Doll / Until Fri 30 Oct, 12:00 PM / Next: Black Futsu · Fri 30 Oct".
    - WeekRace "This week's heaviest Porcelain Doll", "Race ends Fri 12:00 PM", note "Boosts and passes count in the weekly race".
    - Header "Grand Weigh-Off · Sat 28 Nov, 1:00 PM", "35 days to go".
- Countdown caption HudGui.RoundMarker.Caption.Face.CaptionLabel (decision 24): "Weigh-off in 4:01", "4:00", "3:59" at 1.1-s samples, CaptionKind "Countdown", TextBounds 155 x 18 in a 212 x 27 label, so one line (122: 6:48 / 6:20 / 6:14).
  - With the Satchel open on the Season tab its Text read "" and the pill is absent from capture 05. That matches 122's finding that nothing countdown-like shows over a panel.
- GoalChip tap (real click, after closing the Satchel): the chip read GoalKind "Ribbon", and Trail Target went from "" to Hub.SeedStall.CustomerMark with 16 trail children. 122 did not cover this tap.
- Not covered: the EventChip tap (the chip was hidden at the bed, after the evening), touch, the Treats page, a second player, the lantern face picker (Halloween only), the in-world race board texts, Skip.
- 4.1's people did not get in the way:
  - No navigation stopped short or climbed anything. The Server position at every arrival had y 4.64 or 3.65, normal.
  - A "Talk" bubble (Say hello) flicked for 1.6 s on the North Walk at 684.25 without blocking.
  - ClientFx.People at 880.35: Shown 6, Animated 3, Walking 0, LastNotice "board", LastCheer "Tend", LastLine "BoardHello". ClientFx.Growers Giants 5.
  - Bert (Fair grower) walks the field path in capture 03.
- Changes since 122, summarised:
  - The 4.1 programme (new).
  - Step 3 arrived without a stop.
  - 0 stuck rounds against 15.
  - The Gift satchel opened 1.21 s after TutorialStep 6, against 0.60 s.
  - The Prize goal's words are the free-Prize copy.
  - The second weigh was a full moment with HostBest, and HostSeasonIntro did not play (issue #1).
  - 122 #3 (the Prize bubble stays under an open Satchel) no longer reproduces. When the Bag opened, the Client log shows "1792226820.44 Bubble.Mode=" then "820.63 Bubble.Visible=false", and it came back at 887.83 after the close.
  - 122 #1 and #2 (the Trail through fences, Fairgoer4 climbing) were not re-tested through the Trail's dots: the brief's hops were used.
  - Captures were made with screen_capture and the live Client view rendered each time, where 122 used PrintWindow.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (-44.0, 4.6, -72.0) -> (-39.3, 4.6, -56.9), 15.8 studs, to Patch1.Slot1.PromptAnchor, 2.3 studs from it)
- user_keyboard_input: WORKS (round 2: W held 1 s, (-39.3, 4.6, -56.9) -> (-39.8, 4.0, -48.5), 8.4 studs)
- Mode used: BOTH (navigation for walking; keyboard for E and R and the W audit; user_mouse_input by instance path for every button)
- Rounds spent on movement diagnosis: 2 (the audit rounds) and 0 beyond them
- AgentControl fallbacks: - None. AgentControl.log() returned [] at round 20. No teleport, moveTo, resetCharacter or InputHoldBegin.
- Transport line committed at round 2: "# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH".
- Studio-only dev hooks prescribed by the brief (not transports):
  - ServerStorage.DevHooks Invoke("Season","Clock", 1792783369) and Invoke("Season","Clock", 1792845300), steps 8 and 10.
  - One read, Invoke("Standings","State"), at round 20.
  - Setup attributes DevPlayLock and DevSeasonClock (set in Edit, removed after each stop).
- One read-only probe I should disclose: a require() of ClientState on the Client in round 11 returned a separate module copy (canAct false, idle 0), so I discarded it. It changed nothing.
- Studio drew every frame (RenderStepped 23 in 0.51 s at the start), so world/d4-93-front-studio.ps1 was not needed.

ROUTE TAKEN:
- Planned: spawn -> loading programme (Skip or leave) -> Patch1 Slot1 (plant, water, weigh) -> stall (buy) -> Slot1 (replant, weigh again) -> gate front (-44,1,-45), (90,1,-45), (90,1,-147) -> Bed1.TendAnchor -> tend, hook, tend, hook, tend -> Bag -> Season tab.
- Actual (rounds are action plus read cycles):
  - Patch1, rounds 1-5: nav audit, key audit, E plant, R water, E weigh.
  - Stall, rounds 6-7: one navigation, buy and close by real clicks.
  - Replant, rounds 8-10: navigate to Slot1.PromptAnchor, E plant, close the Gift satchel, R water, E weigh #2.
  - Round 11: the host-line diagnosis (issue #1).
  - Travel, rounds 12-13: the four hops, all arrived.
  - Field, rounds 14-22:
    - step 5 reads and capture;
    - step 6 E and capture;
    - step 7 E plus the step 8 hook;
    - step 9 click plus the step 10 hook;
    - step 11 E;
    - the bed-sign capture;
    - Bag and Season tab;
    - the final reads;
    - the GoalChip tap, the caption read and the final snapshot.
  - Boot 2, rounds 23-24: the Skip attempt, reads, stop.
  - No zone INCOMPLETE. Session 1 stopped about 10.4 min after its start (limit 12). Both sessions stopped, and the cleanup ran in the Edit call right after each stop.

ROUND BUDGET:
- Rounds used: 24/30 | wall clock: about 13.5/20 min (start call about 08:38:20 UTC, last stop about 08:51:50 UTC; session 1 about 10.4 min) | time-boxed: no
- Zone use against HARD MAX (zones: Patch1 6, stall and replant 6, travel 6, field 12): Patch1 5/6, stall and replant 5/6 (plus 1 diagnosis round), travel 2/6, field 9/12, boot 2 2.
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 1 (the round-11 host-line diagnosis, and one chunk that failed to parse)

DEATHS: 0 total

WHAT WORKED:
- The whole season loop played end to end by real input, with the exact attribute values of report 122 (200, +50, +220 = 470; PrizeTendDays 2).
- The loading programme left by itself both times:
  - ClosedBy "Ready", ShownSeconds 4.11 and 3.17, preload 17/17, FirstRow "eveningnow", HudGui up and CameraType Custom.
  - The brief's step 1 check "it never gets in the way" holds: the Hud, the Prize bubble and every prompt were usable at the first read.
- Walking people never blocked a navigation or the Prize bubble, and Giants 5, Shown 6 and Animated 3 stayed within their caps.
- The 4.1 client changes did not disturb Drop 4's timings: the chip came back in the camera's return frame, the banner took 0.06 s, TutorialStep 6 took 4.02 s, and the hooks flipped PrizeReady in the same frame.
- Real clicks worked on BuyButton, Stall.CloseButton, SatchelGui.Satchel.CloseButton, TendButton, BagButton, SeasonTab and the GoalChip.
- The Prize bubble now hides under an open Satchel (122 #3).
- The bed sign and the Season tab update at once: "Tended 1 day", then "Tended 2 days", "470 lbs".
- Console clean of game errors; recentErrors [] at every snapshot.

BUGS FOUND:
- #1 (MEDIUM): the season intro's host line (HostSeasonIntro) never plays after a second weigh-in that is a new best; the host's own "HostBest" line is said instead.

Issues Found:
#1 [MEDIUM]: HostSeasonIntro never plays; Host LastLineKey stays "HostBest" after a second weigh-in that is a new best
Location: Workspace.Map.Hub.People.Host (client copy); StarterPlayer.StarterPlayerScripts.Client.Season (introDue/checkIntro, mirror lines 681-709) with StarterPlayer.StarterPlayerScripts.Client.FairLife (tryLine line 481, greetAt line 619, say/request line 503); StarterPlayer.StarterPlayerScripts.Client.WeighIn (hostLine, line 464-479).
Expected: walkthrough step 4: within 10 s of idle after the second weigh-in, Host LastLineKey "HostSeasonIntro" (the player 17.2 studs from the ArrivalPoint, inside Season's 40-stud radius). Report 122 saw it.
Actual: LastLineKey read "HostBest" at 534.98 (+14.3 s), 563.40 (+42.7 s, host standing at the Stage (42.3, 6.19, 8)), 695.97 and 854.92, and never "HostSeasonIntro".
  - The second weigh-in was a new best (the slot read 72 lbs at ripe and Coins rose +76, against a 73-lb first weigh, so it settled heavier), a full 3.62 s moment. WeighIn.hostLine says "HostBest" for a best weigh-in (HostBest reached the host at some time inside the moment).
  - Likely cause, from the code read; I did not catch the drop in play:
    - Season's A1 intro becomes due when busy() clears (moment end 524.34 + ShowWaitSeconds 0.5) and 3 s idle have passed, that is within about 3-5 s of HostBest.
    - FairLife.tryLine drops any non-priority line requested inside Npc.LineGapSeconds (6 s) of the previous one.
    - checkIntro already sets _introDone = true before FairLife.greetAt asks to speak, so the line is dropped for good ("once a session").
  - Report 122's second weigh was a Quick moment and not a best, so it never hit this.
  - It may be latent since Drop 4 rather than caused by 4.1 (Season.luau and the 6-s gap are Drop 4 / v1 code); I cannot tell.
Impact: the one spoken pointer "It's Prize Pumpkin season! Plant a free one at the Prize Pumpkin Field." (decision 27's wording) is lost for a new player whose second weigh-in is a best, plausibly about half of all new players. The goal chip "Plant your free Prize Pumpkin" and the Trail to Bed1 still appear in the same frame as the weigh, so the loop is playable.
Fix: luau-scripter — in Client/Season.luau make introDue() also require os.clock() - FairLife.lastLineAt() >= Balance.Npc.LineGapSeconds (lastLineAt exists since 4.1 B5), or request the intro with FairLife.sayPriority, or set _introDone only after FairLife.greetAt's line was accepted. Re-prove by a heavier second weigh-in, then 10 s idle at the patch: Host LastLineKey must read "HostSeasonIntro". If the cause is something else, the reviewer should say so.

Console: clean for game scripts.
- Read once, at round 20: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" (designed), and one MCP line "VirtualInput::SendMousePosition: position (302.3, 216.4) hits CoreGUI" from the Assistant's own mouse tool (same line as in 122 and 167).
- I did not read the console right after either start, nor after boot 2. GameStateBridge recentErrors was [] at every Server snapshot, including the last (1792226921.37), and the Client hooks showed LoadingScreen clean.
Screenshots: 8 taken with screen_capture (1 Edit-mode view at setup, not kept; 7 kept), 0 timed out, 0 white. Every in-play capture rendered the live Client view. Each was viewed before being cited. Folder T-Interactive/games/giant-pumpkin/reports/v2/168-player-captures/:
- 00-patch1-water-bubble-no-event-chip-before-first-weigh.jpg: Patch1 Slot1 at 62 lbs with the "R Water" bubble, goal chip "Weigh your first pumpkin", no event chip yet (hidden before the first weigh-in).
- 01-event-chip-golden-hour-after-first-weigh.jpg: the EventChip "Golden Hour 9:55 left" top left, coins 73, "Next ribbon: 100 lbs", trail dots toward the stall and the "E Seed stall" bubble, about 11 s after the first weigh-in's end.
- 02-prize-bubble-at-bed1-plant-your-free-prize-pumpkin.jpg: the Prize bubble "E Plant" at Bed1's TendAnchor, goal chip "Plant your free Prize Pumpkin", "Golden Hour 4:54 left", "Weigh-off in 7:09", Fern's neighbouring sign, Bed1's sign "Prize bed - Plant it here".
- 03-planted-banner-and-bed1-sign-tended-1-day.jpg: about 1 s after step 6's E: banner "Your Prize Pumpkin! Tend it once a day · Grand Weigh-Off Sat 28 Nov", sign "Partydude896's Prize Pumpkin / Tended 1 day", Bert the Fair grower walking the path; the bubble is mid-swap (empty). The planted giant is hidden behind the avatar from this camera.
- 04-bed1-sign-tended-2-days-and-tended-today-bubble.jpg: after step 11: sign "Tended 2 days", bubble "Tended today / Next tend in 3h", no event chip (the dev clock moved past the evening), "Weigh-off in 5:38".
- 05-season-tab-470-lbs-tended-2-days.jpg: the Season tab: "470 LBS", "Tended 2 days", "Next tend in 3h", "Bronze at 2,500 lbs", Show me, "35 days to go", the Gift tab's red dot. The Prize bubble is hidden while the Satchel is open.
- 06-boot2-first-arrival-programme-already-gone.jpg: boot 2's first frame after start_stop_play returned: Patch 1 and the HUD already up. This is NOT a programme frame; it shows the programme had left (ClosedBy "Ready", 3.17 s).
- No legible programme frame was caught in two boots. Real ones exist in reports/v2/142-design-captures/ and 152-ui-captures/.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (ServerStorage.AgentHelpers: GameStateBridge 10,061 bytes and AgentControl 5,242 bytes; left in place as the brief says). Clean-up after each stop, in the Edit call right after it: DevSeasonClock and DevPlayLock removed (no DevDataMode or DevSeedJson was set). The sweep shows ServerStorage, ReplicatedStorage, ReplicatedFirst and Workspace attributes all [], so no Dev* attribute and no SeasonClockOffset; no ClientFx and no DevHooks in Edit; Map Layout "Drop4". Nothing saved or published.

PLAY SESSION STOPPED: yes (start_stop_play is_start false after both sessions; get_studio_state lists Edit only)
