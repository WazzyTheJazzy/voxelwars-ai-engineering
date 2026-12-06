=== TEST REPORT ===
Cycle: 2 (HYPE DROP: "Showtime" moments; step 6 play-test)
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/computer-player-2-showtime.md (written; full copy at C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\c2\computer-player-2-showtime.md)
Architecture: T-Interactive/games/drop/architecture.md (rev 2, A:1239-1300) as amended by reports/06 and reports/09; Showtime additions in reports/c2/roblox-architect-showtime.md; DevHooks per the scripter reports named in the task
Task: play HYPE DROP once as a new player through the real input path on the finished cycle 2 build (Showtime moments)
Walkthrough: tap to the first drop, buy first gear from its hologram (Gear Unbox), headline drop, fight DJ VOLT in a Boss Set (result moment), book the Club keeping gear (Venue Unlock); win signal VenueIndex = 2, Gear_lightbars >= 1, TutorialStep = 3, ReplicatedStorage HeadlineDrops >= 1, Client ShowGui ShowtimePlayed >= 3

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.Partydude896 VenueIndex = 2, Gear_lightbars >= 1, TutorialStep = 3; ReplicatedStorage HeadlineDrops >= 1; Client PlayerGui.ShowGui ShowtimePlayed >= 3 (backup Drops >= 1, Fans >= 1)
- Observed (Server read, os.time 1793078773, 2.5 s after clicking DropGui.VenuePanel.BookButton, round 25): `VenueIndex=2 LevelCap=10 Booth4.Venue=2 SwapBeat=113 TrackLen=112 Backdrop.VenueId=garage | Cheers=2335 (C2=2285) Gear_lightbars=1 TutorialStep=3 HeadlineDrops=1 Fans=2510 Drops=5 | gear=[lightbars:Model:4,haze:Model:2,speakers:Model:4,confetti:Model:2] leaderstatsVenue=2`
  - Final Server read (os.time 1793079250, before the stop): `PROOF: VenueIndex=2 LevelCap=10 Gear_lightbars=1 TutorialStep=3 HeadlineDrops(RS)=1 | Drops=5 Fans=2510 Cheers=2335 BossClears=1 Booth4.BossWins=1 Booth4.Venue=2 Backdrop.VenueId=club gearParts=[lightbars:4,haze:2,speakers:4,confetti:2]`; bridge `isAlive=true recentErrors=[]`
  - Final Client read: `ShowGui: CameraFades=0, CameraShots=4, CountInShown=28, DjLoop=DJ_Groove, ShowtimeLast=BetweenSongs:short, ShowtimePlayed=45, ShowtimeState=Idle, TickerShown=32, TrophiesRisen=1, ZoneOn=false`
- Match: yes (all four Server values and ShowtimePlayed 45 >= 3; backup Drops 5, Fans 2510 also hold)
- Game responded: BookButton moved VenueIndex 1 -> 2, LevelCap 5 -> 10, Booth4.Venue 1 -> 2; nothing reset (Cheers 2335 >= C2 2285, Gear_lightbars 1, all four gear Models kept, lightbars still 4 BaseParts); VenuePanel closed by itself; the swap came after the song (SwapBeat 113 = TrackLengthBeats + 1); the natural Gap then played the Venue Unlock: Client ShowtimeLast "VenueUnlock:long", CameraShots 1 -> 3 (+2), Backdrop VenueId "club"; capture 8 shows the Club arch, speaker towers, haze, light bar and crowd.
- Pre-session state: fresh (round 1: VenueIndex 1, Gear_lightbars 0, TutorialStep 0, HeadlineDrops 0, Cheers 0, Fans 0)

MOVEMENT AUDIT (adapted: the server anchors the DJ):
- character_navigation: N/A by design, not exercised (round 1: DJ at (-12, 7.5, -28), walkSpeed 0)
- user_keyboard_input: WORKS (round 3: first Space press -> TapGui TapsSent 0 -> 1, LastJudgement "Perfect"; Server TapsScored 1, Hits 1, TutorialStep 1, Cheers 1), one press per call
- user_mouse_input by instance path: WORKS (HoloTagButton, LeftColumn.VenueButton, VenuePanel.BookButton, each on the first click)
- Mode used: KEYBOARD plus MOUSE by GUI path
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: - None
- Rendering: Client RenderStepped read before input steps (30 frames per 0.5 s, 18 once near the end); never 0.

ROUTE TAKEN:
- Planned: base steps 1-9, Gear Unbox, one Boss Set (loss and win), Venue Unlock, the three looks.
- Actual (one session): helpers installed first ("AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)"). Step 1 boot values all as expected (BoothIndex 4, root exactly (-12, 7.5, -28), OwnerUserId = my UserId, SetState Playing, camera Scriptable). Step 2 LightFloor "ok" and capture 1 legible. Step 3 Window "slot". Steps 4-6: 21 Space taps all scored, Drops 1, Fans 10, TutorialStep 1 -> 2, hologram label "Light Bar · TAP TO ADD · 50" at Cheers 50 (C1 = 50). Step 7: HoloTagButton click -> Gear_lightbars 1, Cheers 0, TutorialStep 3, Gear.lightbars Model with 4 parts; Gear Unbox: ShowtimeLast "GearUnbox:long", ShowtimePlayed 3 -> 4, TickerShown 2 -> 3 (read after the fact, not captured). Step 8: FillCrowd "ok 79/80" with 54.5 beats left, 2 taps -> HeadlineArmed true, HeadlineDrops 1. Boss: four Track("boss1") runs: runs 1-2 no hits (no BossLoss moment); run 3 with 3 taps -> "BossLoss:short" with Rival_Dance playing, card "So close! Rematch in 3 songs" (capture 4); run 4 with AutoGroove -> BossVictory:long, BossClears 1, BossWins 1; Space about 1.3 s after it began -> "BossVictory:long:skipped", Idle, TrophiesRisen 1, Workspace.Map.Booths.Booth4.ClientFx.ShowTrophy pivot (-12, 6, -22.75), pivot Y 6 = Booth4.NamePlate top 6. Step 9: Fans 2500 plus haze/speakers/confetti -> VenueReady true, C2 2285, VenueButton -> panel, BookButton -> proof above, then VenueUnlock:long.

ROUND BUDGET:
- Rounds used: 29/30 | wall clock: about 26/30 min | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 3 (two result watchers started after the result window, one capture with ignored camera arguments)

DEATHS: 0 total

WHAT WORKED:
- Boot and anchoring, LightFloor, real tap path (21 of 21 presses landed in the main sequence), tutorial chain 0 -> 3, first drop, hologram label and exact -50 Cheers, Gear Unbox within 3 s, headline via FillCrowd, boss TugBar and BossClears/BossWins, victory skip with the trophy on the plate (pivot Y 6.0 = NamePlate top 6.0), BossLoss moment for a participant, venue booking with all gear kept, VenueUnlock:long with CameraShots +2.
- Buglist #4 (Club nameplate label): "Club" reads in full beside the fans count in captures 8 and 9; the haze cylinders stand outside the label. Looks fixed (the text is small at 1920 px).
- Console: the two expected lines only; no error from Main, a Service, Showtime, ShowFx or any Client module.

BUGS FOUND:
- #1 (MEDIUM): first-time VOLT entrance always plays :short, never :long.
- #2 (MEDIUM): VOLT not visible in any booth-camera capture while his panel reports visible and animating; needs a human eye.
- #3 (LOW): TAP ring still crosses the name plate text.

Issues Found:
#1 [MEDIUM]: The first-time VOLT entrance never plays its long version (always VoltEntrance:short)
Location: StarterPlayer.StarterPlayerScripts.Client.Showtime (chooseVersion / longWanted, about lines 2080-2145) with Balance.Set.BossGapSeconds and Balance.Showtime.Times.VoltEntrance
Expected: for BossClears 0 and no long shown yet, the pre-boss Gap plays "VoltEntrance:long" (wall shot, glitch, sunglasses, reveal, VS card), as architect step 6 and scripter W6 state.
Actual: three natural runs via DevHooks Track("boss1") each read ShowtimeLast "VoltEntrance:short" (BossClears 0, boothIndex 4, no panel open, camera Scriptable); ShowtimeState "VoltEntrance" lasted about 2.4 s (= short.done), CameraShots did not rise for it, ShowLayer.Eyes stayed Visible false. Server log: Gap start +0.12 s with startIn=6.38, Playing at +6.60 s, so the Gap matches BossGapSeconds 6.5. By arithmetic the window is about 6.38 - 1.24 (3 beats at 145 BPM) - 0.4 = 4.7 s, above the 3.95 s the long version needs, so another gate fails (cameraOk terms, a held stage, or a shorter window than it looks). I could not read the live Showtime locals (a require from execute_luau returns a fresh ClientState), so the failing input is not pinned. Forced through DevHooks Showtime(name, "VoltEntrance", "long") plus Track("groove"), the long entrance plays: camera to (-12, 19, -4), Glitch 0-1.9 s, Eyes visible 0.92-1.91 s, Idle at about 4.2 s.
Impact: no new player sees VOLT's headline introduction or the sunglasses reveal; every fresh player gets the 2.4 s version.
Fix: luau-scripter - add a Studio-only log of chooseVersion's inputs for VoltEntrance (window, PlanSlackSeconds, cameraOk terms, _stage, longWanted) and find the failing one for a fresh solo player.

#2 [MEDIUM]: VOLT is not visible on the headline screen in the booth view during his entrance, the boss or his loss dance
Location: Workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView (ViewportFrame, WorldModel.Volt, Camera)
Expected: VOLT's bust animates visibly in the 144x144 RivalPanel above Booth4 (Rival_Challenge, Rival_Groove, Rival_Dance).
Actual: in the short entrance (capture 2), the boss GO count-in (capture 6) and BossLoss (capture 4) the strip above the DJ shows no character; the region at the panel's place (canvas x 768-912, y 9.6-153.6) is dark. At those times RivalPanel.Visible true, RivalView.Visible true, ImageTransparency 0, animator playing Rival_Challenge / Rival_Groove / Rival_Dance (4.7 s into BossLoss). Probe: the Volt model has 2 BaseParts (average Transparency 0.5), pivot (0, 0, 0); RivalView camera at (0, 4.21, 7.67), FOV 30; the part named "Head" projects at NDC y -1.93, below the frame (the camera sees about y 2.2-6.3 at that depth). That hints at a framing miss, but I did not see the viewport itself: screen_capture ignores camera arguments in play (capture 6 returned the booth view), so this is a hint, not proof.
Impact: the rival, his entrance and his loss dance may be invisible to every player; Rival_Dance cannot be judged until it is visible.
Fix: experience-designer (look mode) or luau-scripter - view the RivalPanel in a capture with the strip in frame during a boss (human eye or a taller camera), then fix the RivalView camera framing vs the Volt model's size and pivot; confirm no Volt part is Transparency 1.

#3 [LOW]: The TAP beat ring crosses the name plate text (Phase 0 issue #2, still open)
Location: PlayerGui.TapGui beat ring over Workspace.Map.Booths.Booth4.NamePlate
Expected: the player's name stays readable under the ring.
Actual: in captures 6, 8 and 9 the ring's lower arc and gold dots pass through "Partydude896" ("Pu...ude896"); captures 4 and 7 are clean.
Impact: cosmetic and brief.
Fix: ui-designer - raise the ring's centre or cut its maximum radius so the lower arc clears the plate.

OBSERVATIONS:
- Looks: VOLT's loss dance (Rival_Dance) NOT SEEN (issue #2); the DJ side of BossLoss (bow, "So close! / Rematch in 3 songs") reads clearly in capture 4. Club label readable in full (see WHAT WORKED). VOLT's sunglasses measured, not seen: ShowLayer.Eyes at canvas (814, 63.6), size (52, 12); RivalPanel at (768, 9.6), size (144, 144); glasses centred horizontally on the panel (840 = 840) and sitting 0.417 of the panel height from its top; visible 0.92-1.91 s into the forced long entrance, but RivalPanel.Visible was false in that forced run, so they sat over an empty wall. Capture 9 was taken before the wall shot began and capture 10 timed out; whether the glasses sit on VOLT's face needs a human eye (and depends on issue #2).
- BossLoss seems gated on participation: runs 1-2 (BossHits 0) gave no BossLoss moment, run 3 (3 landed taps) did. I did not read the code to confirm it is intended.
- Tap transport: in boss run 1 only one of three queued presses landed (TapsSent 23 -> 24); all others landed (21 of 21 main sequence, 3 of 3 in run 3). Cause not proven.
- Gear Unbox and Venue Unlock were read (ShowtimeLast, CameraShots) but not seen in captures because my watchers started late.
- Not sampled: the BossVictory card text (skipped at about 1.3 s), TierUp, FanMilestone, InTheZone, Reduced Motion versions, touch, audio, a second player.
- Balance note: one AutoGroove boss win took Cheers 111 -> 1,041 and Fans 70 -> 270 (captures 6 and 7).

Console: clean of errors; the two expected lines only (PlayerData: mode Memory; DropClient: PlayerScripts.PlayerModule has not arrived after 10 s); bridge recentErrors [] at rounds 1 and 29.
Screenshots: 10 taken, 2 timed out (after the BossLoss, and after the forced VOLT entrance). The 8 images were read by a model, not a human eye. Files under C:\Users\aiden\.claude\projects\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\tool-results\: mcp-Roblox_Studio-blob-1793077758495-y0lwqf.jpg (1, step 2), ...-1793078294414-lrom8z.jpg (4, BossLoss card), ...-1793078706021-a6g6u5.jpg (7, after the skip), ...-1793078812322-veyjhf.jpg (8, Club), ...-1793078916801-kecxo3.jpg (9, forced entrance, pre-shot), ...-1793077970720-py86xh.jpg (2), ...-1793078180130-msyrsf.jpg (3), ...-1793078664537-g786t4.jpg (6). A human should look at 4, 8 and 9.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (GameStateBridge and AgentControl present in Edit after the stop, as instructed)

PLAY SESSION STOPPED: yes (start_stop_play false; get_studio_state shows Edit only)
