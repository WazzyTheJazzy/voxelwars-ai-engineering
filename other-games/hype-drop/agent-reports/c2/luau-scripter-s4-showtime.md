=== SCRIPTER REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), luau-scripter run S4 (Showtime + ShowFx): Phase 1, Phase 2 and FIX ROUND 3 complete
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s4-showtime.md
Architecture: reports/c2/roblox-architect-showtime.md (FD1, FD3, FD6, FD7, PLAY-TEST WALKTHROUGH), reports/c2/experience-designer-build.md (HANDOFF), the S2 and S3 contracts, reviews 2, 3a and 3b
Mode: E cross-cutting
Task: Build Client.Showtime and Client.ShowFx and their config rows, commit them with hash checks, apply review round 3 (3a #1-#8, 3b #1-#8) in two more commits, and play-check each stage.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.Showtime (ModuleScript, 3,166 lines, 98,840 B, FNV 67c18cc2) — the client's moment director: the stage, versions and windows, frozen timelines, Venue Unlock windows, VOLT, the boss result, flourishes, Between Songs, letterbox, skip, cards, ticker, test hooks, DevShowtime (Studio). Round 3 added the 3a fixes.
- StarterPlayer.StarterPlayerScripts.Client.ShowFx (ModuleScript, 2,237 lines, 68,793 B, FNV 1b25171c) — the wall layer, screen close-ups, the Print and Shutter builds, trophy and phones, every switch through the governor. Round 3 added the 3b fixes.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 750 -> 852 lines; 33,821 -> 38,245 B; 253cbd23 -> f3287384) — S4's Audio and Showtime rows and the ShowTimes section; 3a #7 (TitleSeconds removed, comment "-- Boss Victory."); 3b #4 (SparkPassGapSeconds 0.34). [surgical]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1,547 -> 1,550 lines; 46,604 -> 46,769 B; 5ba115d2 -> b6640a7f) — Copy.ShowTickerNext. [surgical]
- StarterPlayer.StarterPlayerScripts.Client.StageFx (ModuleScript, 3,927 -> 3,932 lines; 121,708 -> 121,977 B; e165eed1 -> b75292a7) — review 3a #8 (accepted by the Game Master): holdVenueLights(boothIndex, held, currentRoom?) holds the room on stage only when currentRoom is set. This is S3's module; the Game Master directed the commit. [surgical]

REMOTES:
- None. No new remote, and no FireServer or InvokeServer in either module; remote-audit 6 handlers / 6 callers.

INTERFACE CONTRACT:
- Attributes:
  - ShowGui hooks (Showtime the only writer): ShowtimeLast, ShowtimeState, ShowtimePlayed, CountInShown, TickerShown, TrophiesRisen, CameraShots, CameraFades, ZoneOn, DjLoop.
  - Player DevShowtime "<id>|<version>|<n>[|Print|Shutter]" (Studio only).
  - Reads: Booth SwapBeat, Venue, BossWins, OwnerUserId; ReplicatedStorage SetState, BossActive; player Fans, BestCombo, Gear_<id>; gear SpawnBeat.
- Calls:
  - ClientState: setShowtime and setZone (Showtime only), showtimeReady (3a #2 gates every handler). Never setShowtimeReady.
  - CameraRig: playShot, fadeShot, releaseShot.
  - StageFx: flashSoon, holdVenueLights(booth, held, currentRoom?) (Showtime passes `late`), snapVenueLight, djPlay, djLoop, djLoopPlaying, rivalPlay, rivalSettle, rivalHold, rivalShown, sweepSpot, fireAll.
  - CrowdFx: showMood, holdArrivals, backRowHands, runIn ("back" only, never with a count).
  - Notify: skipToast, fanMailShowing.
  - Sfx: play.
  - ShowFx: 21 functions (venueSwapped removed).
- Config keys: as listed under Balance; Content Copy.ShowTickerNext.
- Authority: the server decides every outcome; both modules only present it on this client's copy of the world.

INSTANCES CREATED:
- None besides the two ModuleScripts.
- Runtime clones live under Booth<i>.ClientFx and in viewports, client-only.
- Studio holds no leftovers: no S4LoadTest, no AgentHelpers, and shared.S4Write is cleared.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [Game Master, Phase 2] Showtime Fan Milestone: no CrowdFx.runIn. The pit cheers and hops in place (showMood Celebrate). — VERIFIED: W4 and X7 (Phase 2).
- #2 [MEDIUM, Phase 2] ShowFx: a deferred reveal skipped its part. — VERIFIED: W8 and X5 (Phase 2).
- Review 3b #1-#8 (ShowFx; #8 also removes ShowFxApi.venueSwapped from Showtime) — the file is byte-identical to review3b/patched. — VERIFIED in play:
  - W9: the trophy lands, pivot Y 6.00.
  - VOLT skip: the glitch ramps over 0.2 s.
  - VenueUnlock skip: the end state lands in one frame.
  - X5: governed spacing holds.
- Review 3a #1-#7 (Showtime and Balance) — equal to review3a/patched minus the venueSwapped line. — VERIFIED in play: W1 after-boss (NextPlate hidden under VOLT), W6, W7, W9, W10 (the frame-driven card hides land on time).
- Review 3a #8 (StageFx and Showtime): the room on stage keeps its light until the swap. — VERIFIED: X5, natural path, in two runs; W8; X1.

FIX ROUND 3 (review rounds 3a and 3b):
- Offline:
  - ShowFx: the eight 3b fixes applied in its FIX ORDER from the report's blocks (#6's replace-all hit 20 calls). The result is byte-identical to review3b/patched (1b25171c).
  - Showtime: 3a's apply.mjs gave 14 edits, 0 problems, and reproduced e079bc7c; then 3b #8's one line came out (7bf2307d). After 3a #8: 67c18cc2, equal to review3a/patched-r3b.
  - StageFx: 3a #8 gives b75292a7, equal to review3a/patched-r3b.
  - Checks before each commit:
    - StyLua clean;
    - Selene 0 errors, 0 warnings;
    - contract check 361 references, 0 missing;
    - 32-file scratch mirror-gate PASSED, 0 findings.
- Commit 3 (Balance, Showtime, ShowFx; scratchpad\s4\chunks-r3), run by a helper agent sending the files verbatim:
  - preflight OK (32 scripts, 1,014,242 B);
  - 1 upload carrying 78 patches;
  - dry run OK;
  - the load test first FAILED on a harness bug: it set Content's Source, and Content is not in this commit, so the value was nil. Only the sandbox was affected. I fixed the generator and regenerated that one chunk (the other five were byte-identical); it then passed;
  - commit read back: f3287384, 7bf2307d, 1b25171c;
  - verify: 32 scripts, 1,021,257 B, all match.
- Commit 4 (3a #8: StageFx, Showtime; chunks-r4):
  - preflight OK (1,021,257 B);
  - 5 patches;
  - dry run and load test OK;
  - commit read back: b75292a7, 67c18cc2;
  - verify: 32 scripts, 1,021,795 B, all match.
- Play, batch 1 (session 3, after commit 3; t is seconds from the moment's start, b the track beat):
  - P1 — PASS: ModulesStarted 15, ModulesSkipped "", ShowtimeState Idle.
  - W1 — PASS:
    - Normal Gaps: NextPlate shows at the Gap start (RivalPanel hidden); count 3/2/1 on the plate at b -2.96/-1.96/-0.96; clear at b 0.5.
    - After-boss Gap: RivalPanel visible from the Gap start to b -2.89 while NextPlate stays hidden (Visible false, bt 1.00). At the count NextPlate appears (bt 1.00 -> 0.10) and RivalPanel hides.
  - W6 — PASS: VoltEntrance:long; CameraShots 0 -> 1; Glitch 0-2.0 s; SkipHint 1.26 s; VsCard 3.40-4.20 s (hidden in the frame Idle comes); Idle 4.20 s (b -5.32).
  - W7 — PASS:
    - BossClears 1, BossWins 1, BossVictory:long.
    - The timeline: SkipHint 1.20 s; push 1.39 s; trophy 1.80 s; card 2.40-4.66 s; Idle 4.59 s.
    - The card: "YOU BEAT DJ VOLT!" | "+150 👏 +200 👥 🏆" | "New glow: Lime ✨".
    - VOLT: RivalPanel up until b -2.89.
  - W9 — PASS: Space at about 1.33 s gives "BossVictory:long:skipped" and Idle in the same frame; ShowTrophy pivot Y 6.00 = NamePlate top 6.00; the trophy is visible.
  - W10 — PASS: UI Set_reducedMotion 2 gives VenueUnlock:rm; CameraFades 0 -> 2 (0.33 s, 6.07 s); card 4.87 s; Idle 6.47 s. Restored to Auto.
  - VOLT skip at about 1.3 s — PASS: Glitch bt 1.00 -> 0.00 over 0.93 s. Skipped at 1.334 s, it ramps 0.11 (1.399 s), 0.45 (1.465 s), then 1.00 and hidden (1.534 s). VoltEntrance:long:skipped.
  - Also seen: a Space press during VoltEntrance:short does not skip it, as decided.
- Play, batch 2 (session 4, after commit 4; the watcher sampled every frame):
  - X5, natural path (REQUIRED), with 3a #8's verify and 3b #3's frame watcher:
    - Run 1 (garage -> club) — PASS on the path and on 3a #8:
      - the window opened at the closing beat and the swap came 0.62 s later;
      - the garage's pulse part stayed lit up to the swap (darkest R+G+B 1.42);
      - VenueUnlock:long; CameraShots +2; card "THE CLUB" | "60 FANS".
      - The club room has no Light instances; run 2 measured its light from the Neon parts' colour.
    - Run 2 (club -> festival) — PASS on the path and on 3a #8:
      - the club's pulse parts stayed lit to the swap (darkest 1.26);
      - the festival room was dark from its first rendered frame until the governed snap at 3.93 s;
      - the plane ran 0.01-3.93 s; reveals at 2.61, 3.26 and 3.59 s; card "THE FESTIVAL" | "2,000 FANS".
    - Governed spacing (3b #3) — PASS: the plane's removal came 0.34 s after the last reveal; the hologram handover came 0.33 s after the last swap; reveals were at least 0.33 s apart.
    - "Some copy or hologram part shows in every frame from 1.6 s to the first reveal" (3b #3) — FAIL, see issue #5: the facade was empty for 8 frames (1.81-1.94 s) in run 2 and about 0.14 s (1.62-1.77 s) in run 1.
  - W8, swap first (festival -> stadium via Track) — PASS:
    - Backdrop "stadium" read at once (within 1 s); gap 10.00 s; VenueUnlock:long.
    - The build: the plane ran 0.35-3.82 s; 6 holograms at 1.62 s; reveals at 2.40, 2.73, 3.48 and 3.82 s.
    - The room stayed dark until the snap at 3.82 s; 0 empty frames after 1.6 s.
    - CameraShots +2; card "THE STADIUM" | "40,000 FANS".
  - X1, Shutter replay — PASS: VenueUnlock:long; ShowShutter 0.02-1.72 s; one pop about every 0.41 s (1.65, 2.07, 2.48, 2.90, 3.30, 3.98 s); dark until the snap at 3.63 s; CameraShots +2.
  - VenueUnlock skip at about 2.5 s (Print replay) — PASS: VenueUnlock:long:skipped. In one frame at 2.73 s (0.35 s after the last governed reveal), the remaining 5 parts show, the plane goes, the holograms go and the room lights up.
- Console: only the two known lines in every session. Showtime and ShowFx printed nothing.
- Skipped by the Game Master's decision: the failed-start check (accepted as verified by reading).

PHASE 2 (summary of the earlier report; all PASS):
- Commits 1 and 2: the first S4 commit verified 32 scripts, 1,014,159 B; fix #2's patch gave 1,014,242 B.
- Play: P1, W1-W10 and X1-X7, with the values in that report. X5's first run found fix #2.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (four commits, each read back by FNV and bytes; verify chunks 32/32)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). No remote added; 6 handlers / 6 callers.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService, untouched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No server handler added.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance (verify: 32 scripts, 1,021,795 B, all match; no leftovers)
- [x] get_console_output clean (every session; Edit)
- [x] StyLua and Selene clean; contract check 361 / 0; 32-file scratch mirror-gate PASSED for each tree committed.

ISSUES:
#1 [LOW]: No Luau type checker ran
Location: Client.Showtime, Client.ShowFx
Expected: a strict-mode analysis pass.   Actual: types were checked by reading only.
Impact: none at run time.
Fix: luau-reviewer — the review 3a and 3b reads stand; Studio's Script Analysis when someone opens the place.
#2 [LOW]: Hides could wait on tweens — CLOSED by 3a #5 (frame-driven card hides). Batch 1: VsCard and ShowCard hid on time.
#3 [LOW]: A trophy rose 0.4 s late in Phase 2 session 2 — not reproduced. It was 1.80 s on time in batch 1; review 3b attributes it to DropClient's Heartbeat fallback while Studio rendered no frames.
#4 [INFO]: The walkthrough's "ZoneOn false within 3 beats" counts from AutoGroove off, but the zone ends with the server's combo break (ScoreLagBeats 2).
Fix: architect — "within 3 beats of the first missed beat".
#5 [LOW]: The Print build's facade can be empty for about 0.13-0.15 s before the hologram handover
Location: Client.ShowFx stepCopy, venueBuild (3b #3's handover)
Expected: 3b #3's verify, "some ShowHologram or ShowOldBackdrop part shows in every frame from 1.6 s until the first reveal".   Actual: in both natural X5 runs, the last old part's swap landed at about 1.4-1.6 s, and its Motion.Leave fade (stepCopy) ended before the governed handover, which waits 1/3 s after that swap. The copy was gone 0.13-0.15 s before the holograms came (1.81-1.94 s and 1.62-1.77 s). W8's late path showed 0 such frames after 1.6 s.
Impact: cosmetic; a fade, not a flash. The room dissolves a beat early.
Fix: luau-reviewer, then luau-scripter in a later round — keep the copy's last part from fading out completely while a handover is pending (hold it at its hologram look until the holograms' frame).
#6 [LOW]: In a boss Gap, a DevShowtime "VoltEntrance|long" plays short (Studio only)
Location: Client.Showtime onGapStart (candidates)
Expected: the forced version.   Actual: the Gap's own VOLT candidate (auto) plays first and takes the stage, so the forced one becomes its card. In a normal Gap the forced long plays.
Impact: Studio tests only.
Fix: luau-scripter — a dev candidate replaces the Gap's candidate of the same id; low priority.

WAITING ON AIDEN:
- None new. The existing studio_ui place-save ask covers these writes. Nothing was saved or published.

TOTAL: 5 scripts (2 created, 3 modified), Showtime 3,166 + ShowFx 2,237 new lines; Studio now 32 scripts, 1,021,795 B
READY FOR REVIEW
