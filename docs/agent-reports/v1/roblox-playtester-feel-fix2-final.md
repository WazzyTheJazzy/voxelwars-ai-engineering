=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2, last checks (in play)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704; id unchanged, no Team Create drop)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-feel-fix2-final.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (FEEL spec, C153); procedure from roblox-playtester-feel-fix2-recheck.md
Task: C153 7/7 (Rows at 40+ fps), C133 13/13, C152 10/10, C104, C130 8/8, C50 and C51 server checks, Test 7 scene 1
Foreman gate: PASS (147 scripts, commit 0f8cb42e)
Change scope: CODE (verification only; no edit, no save, no publish)

How I mapped Test 1-8: T1 session start and end state (digest, lock, strays); T2 the three changed scripts exercised live by C153/C133; T3 Locker_Equip by real Main and Wear all clicks, harness server halves; T4 world and stage (C133 Open/Turn/Close, C153 Stands); T5 room UI by real clicks (LockerButton, tabs, chips, cards, Main, WearAll, Close); T6 tag/config wiring is the C153 server check and the C133/C152/C130/C104/C50/C51 marks; T7 GraphicsTexture memory; T8 boot, console, clean end.

MANIFEST: 3 changed scripts, 7 C153 marks, 13 C133 marks, 10 C152 marks, 8 C130 marks, C104, C50, C51; memory cap 150 MB

SESSION CONDITIONS
- Before play: foreground "VoxelWars - Roblox Studio" (GetForegroundWindow), no deadlock process, Edit RenderStepped 45.5/s. 147 scripts, digest 2384208247 (matches), DevPlayLock nil, TryOnWarm 0. Claimed "fx2-final 1794787408".
- Client RenderStepped 45/s at play start and through C153 and C133 (logger: average 44.7, slowest second 38 during C133Turn, 34 during C133Wear/Phone).
- At about 19:08 EST (just after the C133 exits drove a death and respawn) the foreground became Opera (a game tab, the user's own change). Client RenderStepped then read 15/s (800 s logger average 15.0) and stayed there the whole 15 minutes I watched (checked every minute for 10+ minutes). It never returned to 40. No game process came to the front. No OS input, no window touched, no display wake.
- Frame-insensitive checks (C130, C104, C50/C51 server, memory) ran during the low-fps stretch. C152 ran at 15 fps (marked below). C153 Rows and C133 both ran BEFORE the drop, at 45 fps.
- No MCP timeout, no GPU "Device removed", Studio title never "Error".
- Ending: play stopped (get_studio_state = Edit only), DevPlayLock nil, 147 scripts, digest 2384208247, TryOnWarm 0, AgentHelpers 0. Profile restored: t153End restored true, differences []; t133End restored true; t152End restored true, differences [] (twice); t130End restored (Cape_Phoenix / Outfit "" / Head_Crown), probesLeft 0. Gems 685 as at the start. Client RoomOn restored.

Test 1. Game Structure:        PASS
   Digest 147 / 2384208247 before and after; lock claimed and cleared; harness (HarnessCall, WardrobeProbe, AudioProbe, CutsceneProbe) answered.
Test 2. Scripts Substance:     PASS
   WardrobeStage, Theme, WardrobeRules final code ran in C153 Choice, Played, Sparkle, Motion and C133 Open/TryOn/KitOnly/Parity with no script error.
Test 3. RemoteEvents:          PASS
   Real Main click: server Cos_Head Head_Beanie; real Wear all (2): Cos_Cape / Cos_Title set paced (min gap 0.355 s, rule 0.25); C133 TryOn server half: 0 Locker_Equip and 0 Cos_* changes in the try-on window. No purchase prompt.
Test 4. World/Spatial/Path:    PASS
   C153 Stands, C133 Open, Turn, Close (4 exits: button, close, match, died: camera, HUD, PlayerList, clones all restored).
Test 5. UI Structure:          PASS
   LockerButton, Look/Name/Effects tabs, Head/Cape/Title/DropTrail chips, ItemCard_* (scrolled into view first), Main, WearAllButton, StageControls.CloseButton and old-Locker CapeTab/CloseButton worked by real clicks.
Test 6. Tags/Config Wiring:    PASS
   C153 7/7, C133 13/13, C152 10/10, C130 8/8, C104 clean, C50 and C51 pass (details below).
Test 7. Performance/Content:   PASS
   GraphicsTexture 108.79 MB (total 2074 MB) after the C153 and C133 try-ons including all 36 kit pieces in C133KitOnly; cap 150 MB (fix round 1 peak 108.92 MB; last re-check 109.17 MB). The flat-card A/B was not repeated.
Test 8. Server Boots Clean:    PASS
   Console: "[VoxelWars] Server ready with 6 modes"; no game script error. Only expected or known lines (see Console).

## 1. C153 7/7 (each control first; evidence forwarded as a hand-copied string, verbatim)
- t153Begin ok (locked Head_FlameHalo, granted Head_Beanie).
- Flap: first try live 3 ok false (sprints held 1.5 s); re-armed, two sprints of 0.7 s with a 0.5 s gap: ok true, live 2, gapped 9, control failed (noCape true). Forwarded.
- Real clicks: LockerButton, HeadChip, Beanie card, MainButton (server Cos_Head Head_Beanie); Head reset with metaGrant wear Head "" (Cos_Head ""); CapeChip, Phoenix card.
- Played: ok true (control TryOn 1 / WearCloth 0 failed; Beanie WearCloth 1; locked FlameHalo WearMetal 1 + WearRare 1; Phoenix WearCloth 1 + WearRare 1; Title TryOn 1; Main Equip 1, Wear 1, WearCloth 1, cosHead Head_Beanie). Forwarded.
- Sparkle: ok. Control Wear burst 10 grey; Beanie Room burst 12, colour fff6e6,fff6e6; Phoenix Wear 12 ffb02e; Prism Wear 14 with six colours; total 24; reduced no burst. Forwarded.
- Motion: ok. Cape folds 36 x5 to 0 at 0.49 s (23 samples, 0 fails); Beanie lift 0.45 to 0 at 0.25 s, seated; Outfit 0.35 at first frame, window torso 0.148 < arms 0.316 < legs 0.35, final 0 at 0.4 s; matchLookMoved false. Control (reduced) no lift. Forwarded.
- **Rows (frame rate recorded: 45/s, every second of the run 45; logger frames=1054 over 23.4 s, avg 45.0, slowest second 45): ok TRUE on the first run.** Control BAD_ID loaded false (Failure). Run took 15.717 s; judged 12 rows, every row loaded and passed. Per row (onset s / loudness = peak x Volume): TryOn 0.044 / 25.18; WardrobeOpen 0.044 / 40.42; WearMetal 0.043 / 54.40; Swish 0.043 / 10.95 (Volume 0.4, thin margin as known); TakeOff 0.043 / 49.66; CapeFlap 0.043 / 49.11; WearCloth 0.066 / 42.56; Wear onset 0.132 (onsetJudged false) / 25.20; WearRare 0.043 / 38.24; WardrobeClose 0.044 / 17.80; TurnTick 0.043 / 47.19; RoomTone loop true, TimeLength 36.011. These match round 1's values (TakeOff 49.66, WearRare 38.24, Swish 10.55-10.95, Wear 25.20). Forwarded verbatim (copy checked by the probe's own field count and the server's Rows=pass).
- **Conclusion on item 1: the 15 fps failure in the last re-check was the measurement (a frame-bound probe at 15 fps), not the game.** Rows passes at a stable 45 fps with the same sound rows. I did not re-run Rows at 15 fps on purpose (the task says not to judge it there).
- Stands (room closed by a real Close, Server wait 7 s, CameraType Custom, no Wardrobe folder): ok true. Control heading failed (frontDot -0.915, helmFrontDot -0.941); real outfitHeading 0.915/0.915, helm heading 0.941/0.941, Crown built unparented and anchorError 0.0005 at rest, yaw -180 at the half turn, cape backDot 0.928, gearAdded 2, band d8d8d8, title sway -158 to 162, reduced rise 0. Forwarded.
- **Server check C153: {"ok":true,"evidence":"FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass","pass":true}**
- t153End: restored true, differences [].

## 2. C133 13/13 (45 fps through the readings; slowest second 38)
Order: t133Begin, C133Off, real room open, C133Open, real LookTab/HeadChip/Beanie/Main, CapeChip/Cape_Red, NameTab/TitleChip/Title_Rookie, LookTab/HeadChip/FlameHalo (tray "Wear all (2)"), real WearAllButton, EffectsTab/DropTrailChip/Trail_Leaves, then C133Trail, Turn, TryOn, KitOnly, Parity, Wear, Phone, real Close, C133CloseArm, t133Exits (steps q, respawned, backInHub, match true; exits 3), C133Close, t133Server, t133Tally, check C133, t133End.
- Server check C133: {"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true}. t133Tally of 13, controls 13. t133End restored true.
- Timings the probes and server expose (the probes do not print their internal first-tap waits; the mark passes only if they are within motionDone's 1.2 + 0.5 + 0.1 s bound, and all three passed, so every wait was inside it):
  - TryOn: real window 12.81 s for all chips (owned + locked try-on per chip, 10 chips, 17 taps); 0 Locker_Equip and 0 Cos_* changes server-side; control window 2 events; hatBack true.
  - KitOnly: worn kit art for 15 Heads, 13 Capes, 8 Outfits (36 pieces), voxelPieces 0, mannequin true; control (renamed template) warned "model coming".
  - Parity: probe chunk 1.47 s; worn, tag and TagParity equal; control Cape JointC0 y 1.225 vs real 1.125 differs.
  - Wear: paced Wear all window 2 events, min gap 0.355 s (rule 0.25); unpaced control 3 events, min gap 0.091 s.
  - Trail: moved 16.34 studs, radiusGap 0.00003; control 0.
  - Close: 4 exits, all restore camera, focus, HUD, PlayerList, clones 0.

## 3. C152 10/10 (CLIENT RENDERSTEPPED 15/s, Opera in front; marked, not a frame-rate-proof result)
- C152Hair ok (crown does not hide hair, beanie does); Cull ok (far 6/6 hidden, near 0, 4 Torso skin textures far, 0 near); Cards ok (8/8 corners inside); Mythic ok (78 frames in the 3 s window, spin 60.0 deg, lag 0.95, pulse 0.92-1.08, breath/trail live); Hinge ok (5 rows, hem 60.0 at run, stop overshoot -5.99). Controls all failed.
- Server check C152: {"ok":true,"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":true}. t152End restored, differences [], probes 0.
- Low fps may only make a frame-timed mark slower, never turn a fail into a pass (controls must still fail, they did); the windows are time-based (3 s, 1 s), so I accept it but flag it.

## 4. C104 (loads the sound picks)
C104Start then C104Client after 25 s: done true, 24 engine rows all loaded (0.26-1.31 s each), fails [], licensed 86, rows 110. Server check C104: {"ok":true,"evidence":"C104Client clean","pass":true}.

## 5. C130 8/8 (resolver rollback; the room switched off with RoomOff, the old Locker used, as the harness needs)
- t130Begin ok (boot ran, 38 Wearables templates, 204 parts). First pass read 6/8 (Sites and WearOnly FAIL: "equip Head_Beanie in the Locker first" / "worn cape is not the Cape_Red kit Model"): driver miss, I had not worn the Beanie and Cape_Red. After metaGrant wear { Head = "Head_Beanie", Cape = "Cape_Red" } (a real card click in the old Locker did not equip, see issue #4) and reopening the Cape tab, the re-run read:
- Server check C130: {"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true}. Rollback: 265 keys, off identity fails 0, on differs 60 of 60 Head and Cape keys (here and on the client). t130End: probesLeft 0.
- The client C130Client, ArrowRead and Worn were forwarded verbatim; ArrowRead seen true, probe true.

## 6. C50 and C51 server checks
- C51: client evidence forwarded verbatim (8 exits ok, enteredStage true, fallback2D true); server {"ok":true,"evidence":"exits=8 fallback2D=true failed=[]","pass":true}.
- C50: client evidence 6005 characters forwarded verbatim (length checked equal in the Server chunk); server {"ok":true,"evidence":"samples=460 times=10 failed=[] first difference: nil","pass":true}.

## 7. Test 7 scene 1
GraphicsTexture 108.79 MB, total 2074 MB, at 15 fps after all the try-ons above. PASS against 150 MB. The flat-card A/B was not repeated.

## Console (after the whole session)
"[VoxelWars] Server ready with 6 modes"; no game script error. Expected: rbxassetid://1 lines (C153 Rows BAD_ID control, once), "a planned error" and "Chest_Wood is missing, using the 2D reveal" (C51), "[KitAssets] no Wearables template Head_Beanie" x5 (C133KitOnly and C130 controls), the Assistant plugin version warning, the camera-reset notes. The three "ContentId 85397430223604 ... No asset content representation" lines appeared again (round 1 re-check saw two ids; the last re-check saw none): see issue #5. The "Stack Begin" lines are my own two failed chunks (gsub inside table.insert; a wrong Enum member), not the game.

STATS:
- Parts: not re-measured (no world change)
- Scripts: 147 (digest 2384208247 before and after)
- Remotes: Locker_Equip exercised (real Main, Wear all); no remote changed
- Tags: not re-measured
- Sounds: 12 rows judged, all loaded, loudness stable at 45 fps   Bad asset ids: 0 from the game (rbxassetid://1 is the Rows control)
- Console at boot: 0 game errors, 0 game warnings
- Studio calls used: about 120

ISSUES FOUND: 5

#1 [LOW]: C153 Rows loudness probe is frame-bound, so it fails at low render rates
Location: StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe, measure function (RenderStepped sampler of sound.PlaybackLoudness, about lines 851-890; constants MEASURE_MAX 3, MEASURE_QUIET 0.75, MEASURE_THRESHOLD 1 at lines 57-60; C153 rule C153_LOUD near line 1403)
Expected: Rows judges loudness and onset the same at any frame rate.
Actual: at a stable 45 fps Rows passes (12/12, onsets 0.043-0.066, all loudness at round 1's values); at 15 fps, last run, it failed 3 of 3 with loudness swinging 5 to 55. The peak is sampled once per rendered frame, so a slow client misses the short peaks. This is not a game defect (no audio row changed); it is a test-tool limit. The last re-check's HIGH issue #1 is closed: the failure was the measurement.
Impact: none for players; a C153 gate run in a session where Studio is behind another window reads false FAIL.
Fix: luau-scripter (optional, test tool only): sample on a time base (task.wait or Heartbeat with os.clock interpolation) or refuse to judge when the client renders under 40/s ("not judged: fps"). No game change.

#2 [LOW]: C133 first-tap waits are not printed by the probes
Location: Controllers.WardrobeProbe C133TryOn / C133KitOnly / C133Parity
Expected: a per-tap wait to compare with motionDone's 1.8 s bound (1.2 + 0.5 + 0.1).
Actual: only the pass/fail and the TryOn window (12.81 s for all chips) are returned; each mark passed, so every wait was inside the bound, but I cannot give the 0.19-0.76 s per tap from this evidence.
Impact: none; the evidence is a pass.
Fix: luau-scripter (optional): have the probes return State load.last waited per tap.

#3 [LOW]: Driver notes for the next run
Location: this report, sections 1, 5
Actual: (a) C153Flap needs sprints of about 0.7 s (1.5 s sprints read live 3 and ok false); (b) C130 needs RoomOff first, the old Locker Cape tab open, and the Beanie and Cape_Red WORN (metaGrant wear { Head = "Head_Beanie", Cape = "Cape_Red" }; the harness says "equip in the Locker" but a card click in the old Locker did not equip); metaGrant wear closes the panel and leaves CameraType Scriptable, so reopen after a task.delay Custom; (c) C104 needs C104Start before C104Client; (d) C153Played needs Head unworn (reset with metaGrant wear Head "").
Impact: driver time only.
Fix: Game Master: put these into the re-check plan.

#4 [LOW]: In the old Locker (RoomOff) a real card click does not equip
Location: LockerPanel.Body.ItemGrid.ItemCard_Cape_Red (RoomOff path)
Expected: unknown; the old Locker's equip control was not found in 4 button listings, only ghost WardrobeList buttons are listed as visible.
Actual: Cos_Cape stayed Cape_Phoenix after the click.
Impact: the RoomOff path is the pre-room Locker the room replaces; no player impact seen; not investigated further (not in scope).
Fix: none unless Aiden wants the RoomOff path kept; computer-player's C125 play could look.

#5 [LOW]: "No asset content representation" for ContentId 85397430223604 returned (3 lines)
Location: console; origin not located (not in the script mirror or the reports)
Expected: none (the last re-check saw none).
Actual: 3 lines for 85397430223604 during the room draws; no visible effect, no blank or grey piece seen by the probes.
Impact: none seen.
Fix: Game Master: keep watching; if it persists, trace the id (likely an avatar or Studio-side content).

WAITING ON AIDEN:
- None (Studio holds unsaved edits from both fix rounds; the Studio save and publish stay his, as before). C125 is the computer-player's and was not attempted.

VERDICT: PASS
