=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3, P-EMIT (D10 with amendment G9), run 3, 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-leadproof-3.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D10, D11; amendment G9 wins where they differ)
Mode: diagnosis (P-EMIT run 3, the proof that Emit ignores the graphics level). No Studio script written.
Task: run D10 as amended by G9 in one play session, both legs (L10 and L1), write the report, change nothing in Studio

LEAD PROOF: NOT TAKEN

VERDICT (D10's table with G9.2, applied exactly):
- L10 was taken, with Studio in front:
  - an emitters-off background of 35 stills at level 13, every one reading 0/0 in both bands;
  - then 70 valid stills over 11.9 s at level 13, render 44-45/s;
  - A median 6, B median 9.5.
  - Both L10 clauses hold: A >= 4, and B within 7-13.
- L1 was NOT TAKEN.
  - At about 14:26:27Z I sent "L10 done; ready for L1" to main. The tool answered "Message queued for the main conversation's next turn".
  - Studio stayed the foreground window for the whole 15 minutes after that, and the level read 13 throughout. I closed at 14:42:06Z.
  - The Windows input-idle counter read 1568 s at 14:44:06Z: there was no keyboard or mouse input on the PC after about 14:17:58Z, before this run began.
- So the two relative L1 clauses cannot be computed from this session. Per the NOT TAKEN row, (b) waits and R2-S11-QUALITYTHIN stays open (MEDIUM).

| Clause (G9.2) | Needed | Measured this session | Holds |
|---|---|---|---|
| Background, emitters off: bands read 0/0 | 0/0 | 0/0 on all 35 frames (level 13) | yes |
| L10 A median | >= 4 | 6 (70 frames: 6 x55, 7 x15) | yes |
| L10 B median | 7-13 | 9.5 (70 frames: 8 x1, 9 x34, 10 x35) | yes |
| L1 A median <= 0.35 x A(L10) | <= 2.1 | no L1 frames | not taken |
| L1 B median >= 0.7 x B(L10) | >= 6.65 | no L1 frames | not taken |
| L1 reached | yes | no: level 13 from install to close, no low episode | NOT TAKEN |

What the data does show (for the Game Master and the architect; I am not ruling on it):
- This L10 repeats run 1's L10 almost exactly. Run 1 read A 6 and B 10 at level 13; this run read A 6 and B 9.5 at level 13.
  - A's cards sit 1.627 studs apart: 2.46 cards/s, 0.62 of its Rate 4. Run 1 measured 1.624 studs.
  - B's cards sit 1.067 studs apart: 3.75/s, which equals its emit counter.
- This run stood at run 2's spot, (4, 210.75, 73), facing -Z. The bands project to the same pixels as in runs 1 and 2.
- Cross-session reading, not a verdict (the Game Master ruled on 2026-11-20 that runs 1 and 2 do not stand in). Take run 2's L1 (A 1, B 9; same chunk, same spot, 193 frames) against this run's thresholds: A 1 <= 2.1 holds, and B 9 >= 6.65 holds.
  - Across the three runs, every leg that was taken points the same way. Each run lacks one leg, and in each case the leg needed a window change on the PC that never came.

SESSION (one play session in the hub, about 14:23:40Z to 14:43:05Z):
- Before play:
  - list_roblox_studios showed the same id, in Edit, with only the Edit datamodel.
  - Game check at 14:23:03Z:
    - The foreground was 'VoxelWars - Roblox Studio' (RobloxStudioBeta, pid 34464).
    - RobloxPlayerBeta 35872, steam 58584, EpicGamesLauncher 56008 and both EpicWebHelpers had window handle 0. wallpaper32 was running with no window.
    - No Overwatch, Deadlock or OpenFront process was running.
    - The input-idle counter read 305 s.
  - Host watcher (run3\watch.ps1, read only, 45 min) started at 14:23:24.7Z. Its first foreground line: Studio.
  - Edit claim chunk (run3\edit-claim.luau) at about 14:23:25Z:
    - ids 10773531246 / 102398406188704; not running.
    - DevPlayLock was nil: the attribute, any child, and Workspace. No AgentHelpers.
    - scripts=155, digest=1876576668.
    - CosFx_ 0 under Workspace, Terrain and the camera. LeadProof* 0.
    - render 46/s, Heartbeat 46/s, AutoFRMLevel 1 in Edit; viewport 2554x1153.
    - QualityLevel, EditQualityLevel and SavedQualityLevel were all Automatic (read only).
  - Claimed ServerStorage DevPlayLock "s11-leadproof3 1795184605".
- Started play.
  - Client at 14:23:49.6Z: level 4, render 45/s, Heartbeat 44/s, root (-2, 210.75, 80) facing -Z, camera Custom, FOV 70, 3 CosFx_ holders on the character (CosmeticFx's own).
  - 14:23:59.7Z: I set the HumanoidRootPart's CFrame on the client to run 2's spot, (4, 210.75, 73) facing -Z. The level was 7.
- Install at 14:24:45.172Z (run3\lead-proof.client.luau, execute_luau Client). The level read 13.
  - It is run 2's chunk with one addition: an armed L1 background (deviation 2). Everything else is unchanged:
    - A = LeadProof_Rate/LeadProof_SnowA (#FF00FF, Rate 4);
    - B = LeadProof_Emit/LeadProof_SnowB (#FFFF00, Rate 0, D8's Heartbeat driver at 4/s, MaxCarry 1);
    - the LeadProofCam binding, the 0.25 s sampler with G9.4's trigger marks, and LeadProof_Cfg/LeadProof_Api.
  - The emitters started disabled.
  - Template properties as cloned: FacingCamera, texture rbxassetid://99375055300562, LightInfluence 0, Brightness 1, Shape Box.
  - Projections from the client: A (1467,893)-(1467,260) and B (1087,893)-(1087,260).
    - They are identical to runs 1 and 2.
    - They read the same at 14:24:52, 14:25:12, 14:25:37, 14:35:51 and 14:42:06.
- G9.1 settle: Studio had been in front since at least 14:23:24.7Z, the watcher's start.
  - At the background burst that was 96 s; at the L10 burst, 116-128 s.
  - The level read 13 and render 44-45/s from install on.
- Background burst, emitters off (bcap.ps1, label bg10): 35 stills from 14:25:00.8 to 14:25:06.8Z (6.0 s), level 13, 15.6-21.6 s after install.
- Live at 14:25:12.308Z: A and B Enabled, B's driver on with Carry 1.
- L10 burst (bcap.ps1, label l10): 70 valid stills from 14:25:20.6 to 14:25:32.6Z (11.9 s), 8.3-20.2 s after live.
  - Every sample within 2 s before and after each still read level 13.
  - Render was 44-45/s, Heartbeat 44-45/s, viewport 2554x1153, Studio in front.
- 14:25:50.654Z: armed the L1 background schedule.
- About 14:26:27Z: SendMessage to main, "L10 done; ready for L1". The result said "Message queued for the main conversation's next turn."
- The wait, 15 minutes, to 14:41:27Z (polled to 14:41:40Z):
  - waitfront.ps1 -UntilBehind polled the foreground every 1 s from 14:26:28.6Z and timed out at 14:35:29Z with Studio in front.
  - A read-only wait on the watcher log ran from about 14:30:45 to 14:38:43Z, then a second from 14:39:00 to 14:41:40Z. Neither saw an episode.
  - The watcher log has no foreground change from 14:23:24.7Z to its stop at 14:42:54.3Z, and it captured 0 auto stills.
  - The client read at 14:35:51.7Z showed level 13, render 45, no low episode, armed, 0 schedules.
  - The game check at 14:35:52Z showed Studio in front, input idle 1074 s, and the same processes, each with handle 0.
- Close:
  - Dumped the buffer at 14:42:06.1Z: 3905 samples, run-length, 3 runs, all level 13.
  - Ran the removal chunk at 14:42:24.8Z:
    - api remove true; swept 0; LeadProof* left 0;
    - Custom set in the chunk, and set again by `task.delay` at 3 s and 6 s after the call (run 2's issue #2, now folded in).
  - Waited 8 s on the Server.
  - A fresh Client read at 14:42:44.8Z showed:
    - camera Custom, FOV 70, subject the character's Humanoid;
    - LeadProof* 0 over the whole client game;
    - level 13.
  - Stopped the watcher at 14:42:54.3Z with stop.flag.
  - Stopped play.
  - In Edit at 14:43:14.7Z, cleared my lock and read it back nil.
  - Final game check at 14:44:06Z: Studio in front, input idle 1568 s, the same processes, each with handle 0.
- No game came to the front or showed a window at any time.
- Studio never dropped: the studio_id was the same before, during and after the session.

LEVEL LOG (client buffer, 0.25 s samples, 3905 dumped; run3\runs.txt):

| UTC | Level | Render/s | Heartbeat/s | B emits | What |
|---|---|---|---|---|---|
| 14:23:49.6 | 4 | 45 | 44 | | client read just after play start (Studio in front) |
| 14:23:59.7 | 7 | | | | moved to run 2's spot |
| 14:24:45.193-14:25:12.285 | 13 | 44-45 (first sample 0 by construction) | 44-45 | 0 | installed, emitters off; background burst 14:25:00.8-14:25:06.8 |
| 14:25:12.551 | 13 | 44-45 | 44-45 | 1 | live; B's first card at once (Carry 1) |
| 14:25:20.6-14:25:32.6 | 13 | 44-45 | 44-45 | about 31 to 76 | L10 burst |
| 14:25:32.6-14:42:05.875 | 13 | 44-45 | 44-45 | to 3803 | armed at 14:25:50.7, message at about 14:26:27, then the 15-minute wait with Studio in front throughout |

- The level never left 13 from the first sample to the last: 3905 samples in 3 runs.
- There was no L1trigger, no low2s and no lowEnd event, so the armed schedule never ran (schedules 0).
- Events: install 14:24:45.172, live true 14:25:12.308, arm true 14:25:50.654.
- Not dumped: 70 samples from 14:42:05.9 to the removal at 14:42:24.8Z. The fresh read at 14:42:44.8Z still showed level 13.

B'S EMIT RATE (D8's clamp drops the fractional carry, so it reads just under 4/s):
- L10 burst (level 13, Heartbeat 44-45/s): 3.75/s.
- Whole live time (all level 13): 3.75/s, 3802 emits in 1013.3 s.
- From the frames: B's cards sit 1.067 studs apart, which is 3.75/s at Speed 4 (594 gaps).
- L1: not taken.
- For comparison, run 2 read 3.86/s at level 1 with Heartbeat 60/s, and run 1 read 3.82/s at level 13. The driver's rate tracks the Heartbeat cadence, not the level.

COUNT (run3\analyze.py, python -I; G9.3; connected components, 8-connected, >= 12 px; magenta R>=180 G<=90 B>=180, yellow R>=180 G>=180 B<=90; 1600x722 frames from the 2554x1153 viewport):
- The bands are 60 px round each column's projected x, from 30 px above its top to 30 px below its base:
  - A: x 889-949, y 132-589;
  - B: x 650-710, y 132-589.
- Static mask: pixels of that colour in >= 30% of the background frames, grown by 2 px.
  - Built from the 35 level-13 background frames, it holds 0 px in both bands. At this spot no HUD or set colour falls inside either band.
  - The compass rose under the character's feet now sits beside A's column. It is gold, not magenta, and it is outside B's band, so it cannot split or add a card.
  - analyze.py would union an L1 background mask with this one, but no L1 background was taken.
- A row-profile count (runs of >= 6 rows with >= 3 coloured pixels) equals the component count in all 105 counted frames.
- Classification is from the buffer alone, in stills.jsonl:
  - L10 needs level >= 10 within 2 s before and after, render >= 40 within 1 s, Studio in front for >= 40 s (G9.1), and the emitters live for >= 3 s.
  - The background needs the same level rule, with the emitters off >= 3 s or never on.
  - No still fell outside these groups.

| Leg | Frames | Span | Level | Render/s | roi A median | roi B median | A distribution | B distribution |
|---|---|---|---|---|---|---|---|---|
| background, emitters off | 35 | 6.0 s | 13 | 44-45 | 0 | 0 | 0 x35 | 0 x35 |
| L10 | 70 | 11.9 s | 13 | 44-45 | 6 | 9.5 | 6 x55, 7 x15 | 8 x1, 9 x34, 10 x35 |
| background at L1, emitters off | 0 | | | | not taken | not taken | | |
| L1 | 0 | | | | not taken | not taken | | |

PER-FRAME COUNTS
- L10 (raw\l10\b-1795184<ms>.jpg). Each entry is the ms suffix, then A/B:
  720607 7/10, 721035 6/9, 721191 7/9, 721351 6/10, 721507 6/9, 721666 6/10, 721845 6/9, 721985 7/10, 722146 6/10, 722304 6/9, 722462 6/10, 722622 6/9, 722779 7/10, 722940 6/10, 723101 6/9, 723265 6/10, 723458 6/10, 723642 7/9, 723804 6/10, 723966 6/10, 724128 6/9, 724288 6/10, 724450 7/9, 724651 6/9, 724829 7/10, 724994 6/9, 725164 6/9, 725328 6/10, 725506 6/9, 725705 6/9, 725864 6/10, 726063 7/10, 726243 6/9, 726416 7/10, 726589 6/9, 726740 6/9, 726897 6/10, 727087 6/9, 727267 7/9, 727420 6/10, 727583 6/9, 727770 6/9, 727945 6/10, 728105 7/9, 728268 6/10, 728441 7/10, 728605 6/9, 728761 6/10, 728916 6/9, 729096 6/9, 729263 7/10, 729417 6/9, 729590 6/9, 729797 6/10, 730003 6/10, 730186 6/9, 730365 6/10, 730530 6/10, 730700 6/9, 730895 7/10, 731051 6/10, 731208 6/9, 731372 6/10, 731531 6/9, 731694 7/10, 731844 6/10, 732045 6/8, 732228 6/9, 732389 6/10, 732553 6/9.
- Background, emitters off (raw\bg10\b-1795184<ms>.jpg): all 35 frames read 0/0. They run from 700805 to 706786; every suffix is in stills.jsonl.
- Evidence crops, 2x of both columns:
  - run3\z-l10.jpg (still 726063): 10 yellow cards in a column and 7 magenta cards spaced wider;
  - run3\z-bg-l10.jpg (still 703877): no cards.

STILL LOG (D11 fields; run3\stills.jsonl, 105 lines):
- Fields per still:
  - file, unixMs, group, level (the last sample at or before the still), levelAfter, levelRange4s;
  - renderPerSec (the run's min-max), renderMin2s, heartbeatPerSec, viewport;
  - live, secSinceLiveChange, studioInFront, secSinceStudioFront, bEmitsCumulative;
  - quality, label, and the counts.
- L10 stills are labelled "valid".
- Background stills are labelled "background, emitters off (level 13, 44.0-45.0 fps)".
- Quality: QualityLevel, EditQualityLevel and SavedQualityLevel were all Automatic. I read them in Edit before (14:23:25Z) and after (14:43:14Z) the session and never wrote them.

DEVIATIONS (the reasons are given so the architect can amend if needed):
1. The spot.
   - Play spawned the character at (-2, 210.75, 80). Before installing, I set its HumanoidRootPart CFrame on the client to run 2's spot, (4, 210.75, 73) facing -Z, as the task asked.
   - This was a play-session state change only; nothing in Edit changed.
2. The armed L1 background, new in run 3's chunk.
   - Once armed after L10, each marked low episode (level <= 2 for 2 s) would run on its own:
     - 14 s of the live L1 burst;
     - then the emitters off for 9 s, for an emitters-off background at L1 (about 30 frames once 3 s of fade are dropped);
     - then live again.
     - A level rise cancels the off step.
   - The reason: the dip's timing is a human's, and an MCP round trip is too slow to toggle the emitters inside it.
   - It never ran, because no low episode came. Everything else in the chunk is run 2's.
3. The L10 bursts were manual (bcap.ps1, Studio in front), as in run 1. The watcher captures only while Studio is behind (the L1 path, run 2's G9.4 deviation 1), and it logged the foreground for G9.1's 40 s rule.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None (nothing written to any script, Theme row or template; no Rendering, QualityLevel or EditQualityLevel write)

REMOTES:
- None (no remote touched; the helper sent nothing to the server)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED: (client-only play-session helpers, all destroyed before stop)
- Players.LocalPlayer.Character.HumanoidRootPart.LeadProof_Rate (Attachment) + LeadProof_SnowA (ParticleEmitter): the Rate control A.
- Players.LocalPlayer.Character.HumanoidRootPart.LeadProof_Emit (Attachment) + LeadProof_SnowB (ParticleEmitter): the driven B.
- Players.LocalPlayer.PlayerScripts.LeadProof_Cfg (Configuration) + LeadProof_Api (BindableFunction): live, arm, read, dump and remove.
- RenderStep binding LeadProofCam: unbound. The camera was handed back to Custom with the delayed set and confirmed by a fresh read.
- ServerStorage DevPlayLock attribute "s11-leadproof3 1795184605": claimed, cleared, read back nil.

ASSETS USED:
- None new. The Fx_Snow clone carries its template's texture rbxassetid://99375055300562, which is already in the place.

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No script was written. The digest read 155 / 1876576668 before the claim (14:23:25Z) and after the stop (14:43:14Z).
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged (no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = unchanged (no data code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): no game code written. The helper's constants are D10's test values in a scratch chunk.
- [x] Instances proved:
  - the removal chunk read LeadProof* left 0 on the client;
  - a fresh Client read showed 0 over the client game, with the camera Custom, FOV 70 and the subject the Humanoid;
  - in Edit after the stop, LeadProof* was 0 over game, and CosFx_ was 0 under Workspace, Terrain and the camera.
- [x] get_console_output clean: no errors. It shows:
  - the usual BotHarness, MetaHarness and "Server ready with 6 modes" lines;
  - two Assistant "plugin version changed from ef6b1b3 to 3e3e2ca" lines (Studio's own, as in run 2);
  - two execute_luau camera-type resets. The install call's reset (Scriptable to Custom) was overridden at once by the LeadProofCam binding. The removal call's reset (Custom to Scriptable) was undone by the delayed hand-back, which the fresh read confirmed.

END STATE (Edit, 14:43:14Z):
- list_roblox_studios showed the same id 0623995e-..., mode Edit, Edit datamodel only. IsRunning false.
- DevPlayLock was "s11-leadproof3 1795184605" (mine) and is now nil. No DevPlayLock child, none on Workspace. No AgentHelpers.
- scripts=155, digest=1876576668 (unchanged).
- LeadProof* 0 in the place. CosFx_ 0 under Workspace, Terrain and the camera.
- AutoFRMLevel 13, with Studio in front. QualityLevel, EditQualityLevel and SavedQualityLevel are Automatic (never written).
- The watcher has exited (stop.flag). No helper process is left running.
- Nothing saved or published. No script, Theme row or template changed.

ISSUES:
#1 [MEDIUM]: The L1 leg was not captured, so LEAD PROOF is NOT TAKEN and R2-S11-QUALITYTHIN stays open
Location: P-EMIT run 3, L1 leg (D10 with G9.2 and G9.4)
Expected: a non-game window over Studio within 15 minutes of "L10 done; ready for L1" (about 14:26:27Z).
Actual:
- SendMessage returned "Message queued for the main conversation's next turn". I cannot see whether it reached Aiden.
- Studio was the foreground window from 14:23:03Z to 14:44:06Z. The watcher logged no foreground change.
- No keyboard or mouse input reached the PC after about 14:17:58Z (idle 1568 s at 14:44:06Z).
- The level read 13 throughout.
- Each of the three runs lacks the one leg that needed a mid-run window change on the PC: run 1 missed L1, run 2 missed L10, and run 3 missed L1.
Impact: (b) is not prepared. This run's L10 is clean (A 6, B 9.5, background 0/0, 0 mask px), and it matches run 1's L10. G9.2 needs an L1 from the same session.
Fix: Game Master or architect. Choose one:
- (a) Rerun with the window change arranged before launch, not by a mid-run message. For example, Aiden is told at launch: "about 4 minutes after this starts, put any non-game window over Studio for 1 minute, then bring Studio back."
  - The run3 chunk's armed schedule then takes the L1 burst and an L1 background by itself, and the watcher captures them. No message is needed.
  - The L10 leg needs only Studio in front at launch, which held in runs 1 and 3. It takes about 1.5 minutes after install.
  - Reuse run3's chunks and tools.
- (b) Decide whether run 2's L1 (A 1, B 9; same chunk and spot, 193 frames) may pair with this run's L10 (A 6, B 9.5). Against it, both L1 clauses hold: 1 <= 2.1, and 9 >= 6.65. On 2026-11-20 the Game Master ruled that earlier runs do not stand in, so this is a change to that decision.
That choice is not mine.

WAITING ON AIDEN:
- studio_ui: P-EMIT's L1 leg needs a manual step in the same play session as the L10 leg. While the test runs, put any non-game window over the VoxelWars Studio window for about 1 minute, with no click inside Studio, then bring Studio back to the front. It works best as a timed step agreed before the run starts, because the mid-run "ready for L1" message did not lead to a window change in runs 1 or 3. Alternatively, the Game Master or architect accepts run 2's L1 with run 3's L10 (issue #1, option b). This is an ask for a manual step; it is not a decision.

FILES (scratchpad C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leadproof\run3\):
- Chunks:
  - lead-proof.client.luau (run 2's chunk plus the armed L1 background);
  - lead-proof-remove.client.luau (now with the delayed camera hand-back);
  - dump-rle.client.luau;
  - edit-claim.luau (lock "s11-leadproof3").
- Tools (BOM kept): watch.ps1, waitfront.ps1, cap.ps1, bcap.ps1, gamecheck.ps1, poll.ps1.
- Scripts (run with python -I):
  - analyze.py (classify, mask, count, still log);
  - cents.py (L1 centroids);
  - cents-l10.py (L10 centroids and the A and B spacing).
- Data:
  - raw\bg10\ (35 stills) and raw\l10\ (70 stills), 16 MB in all; raw\auto\ is empty;
  - runs.txt and events.txt (the final dump);
  - runs-interim-l10.txt and events-interim-l10.txt;
  - fglog.txt, proj.json, quality.json, stills.jsonl, summary.json, dump-note.txt;
  - z-l10.jpg and z-bg-l10.jpg.

TOTAL: 0 scripts, 0 lines (diagnosis; nothing written in Studio)
READY FOR REVIEW
