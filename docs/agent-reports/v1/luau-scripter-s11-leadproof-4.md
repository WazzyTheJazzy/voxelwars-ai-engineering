=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3, P-EMIT (D10 with amendment G9), run 4, 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704, universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-leadproof-4.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D10, D11; amendment G9 wins where they differ)
Mode: diagnosis (P-EMIT run 4, both legs in one play session, Windows toast cues). No Studio script, Theme row, template or setting written. Nothing saved or published.
Task: run P-EMIT once more, both legs (L10 and L1) in ONE play session, with the low-graphics leg cued by Windows toast notifications instead of a chat message, then write the report

LEAD PROOF: NOT TAKEN

VERDICT (D10's table with G9.2, applied exactly):
- Order: normal (Studio in front at install, level 13).
- L10 was taken, with Studio in front:
  - an emitters-off background of 34 stills at level 13, every one reading 0/0 in both bands;
  - then 69 valid stills over 11.8 s at level 14, render 44-45/s;
  - A median 7, B median 9. Both L10 clauses hold: A >= 4, and B within 7-13.
- L1 was NOT TAKEN.
  - COVER toast sent at about 16:30:10Z, right after arming. No foreground change in 3 minutes.
  - The same toast was sent again; Windows registered it at 16:33:16.533Z.
  - Studio stayed the foreground window to the 8-minute limit (16:38:10Z), and on to the watcher's stop at 16:39:12.97Z.
  - The level read 13-14 throughout. There was no low episode, so the armed schedule never ran.
- So the two relative L1 clauses cannot be computed from this session. Per the NOT TAKEN row, (b) waits and R2-S11-QUALITYTHIN stays open (MEDIUM).

| Clause (G9.2) | Needed | Measured this session | Holds |
|---|---|---|---|
| Background, emitters off: bands read 0/0 | 0/0 | 0/0 on all 34 frames (level 13) | yes |
| L10 A median | >= 4 | 7 (69 frames: 6 x25, 7 x44) | yes |
| L10 B median | 7-13 | 9 (69 frames: 9 x37, 10 x32) | yes |
| L1 A median <= 0.35 x A(L10) | <= 2.45 | no L1 frames | not taken |
| L1 B median >= 0.7 x B(L10) | >= 6.3 | no L1 frames | not taken |
| L1 reached | yes | no: level 13-14 from install to close, no low episode | NOT TAKEN |

For comparison only (the Game Master ruled on 2026-11-20 that earlier runs do not stand in):
- Run 2's L1 was A 1, B 9 (same chunk, same spot, 193 frames).
- Against this run's thresholds, A 1 <= 2.45 holds, and B 9 >= 6.3 holds.
- Against run 3's L10 (A 6, B 9.5), the thresholds were 2.1 and 6.65; both held there too.

What the data shows (for the Game Master and the architect; I am not ruling on it):
- This L10 matches runs 1 and 3. B reads 9-10 in every one of the three L10 legs.
- A's count follows the level, as G9.1 predicts:
  - level 13 (run 3): cards 1.627 studs apart, 2.46 cards/s;
  - level 14 (this run): cards 1.511 studs apart, 2.65 cards/s.
  - Rate 4 x level / 21 gives 2.48/s at level 13 and 2.67/s at level 14.
  - That is why A's median moved from 6 to 7.
- B's cards sit 1.072 studs apart: 3.73/s, the same as its emit counter (3.75/s). B ignores the level here as in every earlier leg.

TOASTS AND THE FOREGROUND (fglog.txt, waitfront, gamecheck, registry read):

| UTC | What |
|---|---|
| about 16:25 | Game Master's first toast, "VoxelWars test starting" (before this run) |
| 16:27:38 | game check: Studio in front, input idle 163.4 s (last input about 16:24:55) |
| 16:28:05.324 | watcher's first line: FG RobloxStudioBeta 34464 'VoxelWars - Roblox Studio' |
| 16:30:03.493 | armed (client) |
| about 16:30:10 | COVER toast sent: "VoxelWars test: cover Studio now". The tool returned success. The next local timestamp was 16:30:14.9. |
| 16:30:15-16:33:10 | waitfront -UntilBehind, polling every 1 s: TIMEOUT with Studio in front |
| 16:33:16.533 | REPEAT of the COVER toast. Windows' LastNotificationAddedTime for the PowerShell app id. |
| 16:33:22-16:38:03 | waitfront -UntilBehind: TIMEOUT with Studio in front |
| 16:38:03 | game check: Studio in front, input idle 129.4 s. Some keyboard or mouse input reached the PC at about 16:35:54, but the foreground did not change. |
| 16:38:10 | 8-minute limit for the cue; the leg closed NOT TAKEN |
| 16:39:12.966 | watcher stopped (stop.flag). Its log has no foreground change from 16:28:05.3 to here, and 0 auto stills. |
| 16:39:45 | final game check: Studio in front, input idle 30 s. Input at about 16:39:15 (around the play stop); Studio still in front. |

- No BACK or FRONT toast was sent, because Studio never went behind.
- Registry, read only:
  - toasts are on (PushNotifications ToastEnabled 1);
  - the PowerShell app id key reads PeriodicNotificationCount 3 (the 16:25, 16:30 and 16:33 toasts).
  - So Windows accepted all three toasts.
- I cannot tell whether a banner was drawn on the screen, or whether Aiden saw it.
  - Windows 11 can hold banners back under Do Not Disturb (for example, its automatic rules for games or full-screen apps). I did not read that state.

SESSION (one play session in the hub, about 16:28:10Z to 16:39:15Z; claim to stop 11.3 minutes):
- Before play:
  - list_roblox_studios showed the same id, in Edit, with only the Edit datamodel.
  - Game check at 16:27:38Z:
    - The foreground was 'VoxelWars - Roblox Studio' (RobloxStudioBeta, pid 34464).
    - RobloxPlayerBeta 10468, steam 58584, EpicGamesLauncher 56008 and EpicWebHelper 38800 and 55088 all had window handle 0.
    - wallpaper32 40776 was running with no window. No Overwatch, Deadlock or OpenFront process was running.
  - Edit claim chunk (run4\edit-claim.luau) at 16:27:57Z:
    - ids 10773531246 / 102398406188704; not running.
    - DevPlayLock was nil: the attribute, any child, and Workspace. No AgentHelpers.
    - scripts=155, digest=1876576668.
    - CosFx_ 0 under Workspace, Terrain and the camera. LeadProof* 0.
    - render 46/s, Heartbeat 46/s, AutoFRMLevel 13; viewport 2554x1153.
    - QualityLevel, EditQualityLevel and SavedQualityLevel were all Automatic (read only).
  - Claimed ServerStorage DevPlayLock "s11-leadproof4 1795192077".
  - Started the host watcher at 16:28:05.271Z (run4\watch.ps1, read only, 40 min). Its caps were raised by parameter to 1500 per episode and 2500 in total, so a 2-3 minute cover could not be cut short. The script was not edited.
- Started play.
  - Client at 16:28:17.681Z: level 4, root (2, 210.75, 73) facing -Z, camera Custom, FOV 70, 3 CosFx_ holders on the character (CosmeticFx's own).
  - 16:28:24.191Z: set the HumanoidRootPart's CFrame on the client to run 2's spot, (4, 210.75, 73) facing -Z. The level was 6.
- Install at 16:29:06.776Z (run4\lead-proof.client.luau, execute_luau Client). This is run 3's chunk, unchanged:
  - A = LeadProof_Rate/LeadProof_SnowA (#FF00FF, Rate 4);
  - B = LeadProof_Emit/LeadProof_SnowB (#FFFF00, Rate 0, D8's Heartbeat driver at 4/s, MaxCarry 1);
  - the LeadProofCam binding, the 0.25 s sampler with G9.4's trigger marks, the armed L1 schedule (14 s burst, 9 s off, live again), and LeadProof_Cfg/LeadProof_Api.
  - The emitters started disabled.
  - Template as cloned: FacingCamera, texture rbxassetid://99375055300562, LightInfluence 0, Brightness 1, Shape Box.
  - Projections: A (1467,893)-(1467,260) and B (1087,893)-(1087,260). These are identical to runs 1-3, and read the same at 16:29:11, 16:29:29 and 16:30:03.
- G9.1 settle: Studio was in front from at least 16:27:38Z (game check) and from the watcher's first line at 16:28:05.3Z.
  - That is 74-80 s at the background burst and 100-112 s at the L10 burst.
  - The level read 13 from install, and 14 from 16:29:39.989Z. Render was 44-45/s throughout.
- Background burst, emitters off (bcap.ps1, label bg10): 34 stills from 16:29:19.398 to 16:29:25.257Z (5.9 s), level 13, 12.6-18.5 s after install.
- Live at 16:29:29.901Z: A and B Enabled, B's driver on with Carry 1.
- L10 burst (bcap.ps1, label l10): 69 valid stills from 16:29:45.177 to 16:29:57.013Z (11.8 s), 15.3-27.1 s after live.
  - Every sample within 2 s before and after each still read level 14.
  - Render was 44-45/s, Heartbeat 44-45/s, viewport 2554x1153, Studio in front.
- 16:30:03.493Z: armed the L1 schedule. COVER toast at about 16:30:10Z, and again at 16:33:16.5Z. The waits are in the table above.
- Close:
  - Dumped the buffer at about 16:38:31Z: 2118 samples, run-length, 4 runs, levels 13 and 14 only.
  - Ran the removal chunk at 16:38:48.005Z:
    - api remove true; swept 0; LeadProof* left 0;
    - Custom set in the chunk, and set again by `task.delay` at 3 s and 6 s.
  - Waited 8 s on the Server (to 16:39:00.110Z).
  - A fresh Client read at 16:39:05.813Z showed:
    - camera Custom, FOV 70, subject the character's Humanoid;
    - LeadProof* 0 over the whole client game;
    - level 14.
  - Stopped the watcher at 16:39:12.966Z with stop.flag.
  - Stopped play; get_studio_state showed Edit, with only the Edit datamodel.
  - In Edit at 16:39:25.825Z, cleared my lock (it read "s11-leadproof4 1795192077") and read it back nil.
  - Final game check at 16:39:45Z: Studio in front, the same processes, each with handle 0.
- No game came to the front or showed a window at any time (no GAME.flag, no GAMEWINDOW line).
- Studio never dropped: the studio_id was the same before, during and after the session.

LEVEL LOG (client buffer, 0.25 s samples, 2118 dumped; run4\runs.txt):

| UTC | Level | Render/s | Heartbeat/s | B emits | What |
|---|---|---|---|---|---|
| 16:28:17.7 | 4 | | | | client read just after play start (Studio in front) |
| 16:28:24.2 | 6 | | | | moved to run 2's spot |
| 16:29:06.797-16:29:29.855 | 13 | 44-45 (first sample 0 by construction) | 44-45 | 0 | installed, emitters off; background burst 16:29:19.4-16:29:25.3 |
| 16:29:30.122-16:29:39.722 | 13 | 45 | 45 | 1 to 37 | live; B's first card at once (Carry 1) |
| 16:29:39.989-16:38:30.956 | 14 | 44-45 | 44-45 | 38 to 2030 | L10 burst 16:29:45.2-16:29:57.0; armed 16:30:03.5; COVER about 16:30:10 and 16:33:16.5; Studio in front throughout |

- The level never fell below 13: 2118 samples in 4 runs.
- There was no L1trigger, no low2s and no lowEnd event, so the armed schedule never ran (schedules 0).
- Events: install 16:29:06.776, live true 16:29:29.901, arm true 16:30:03.493.
- Not dumped: 62 samples from 16:38:31.0 to the removal at 16:38:48.0Z (2180 at removal). The fresh read at 16:39:05.8Z still showed level 14.

B'S EMIT RATE (D8's clamp drops the fractional carry, so it reads just under 4/s):
- L10 burst (level 14, Heartbeat 44-45/s): 3.75/s.
- Whole live time (all level 13-14): 3.75/s, 2029 emits after the first in 540.8 s.
- From the frames: B's cards sit 1.072 studs apart, which is 3.73/s at Speed 4 (584 gaps).
- L1: not taken. Run 2 read 3.86/s at level 1 with Heartbeat 60/s.

COUNT (run4\analyze.py, python -I, unchanged from run 3; G9.3):
- Method:
  - connected components, 8-connected, >= 12 px;
  - magenta R>=180 G<=90 B>=180, yellow R>=180 G>=180 B<=90;
  - 1600x722 frames from the 2554x1153 viewport.
- The bands are 60 px round each column's projected x, from 30 px above its top to 30 px below its base:
  - A: x 889-949, y 132-589;
  - B: x 650-710, y 132-589.
- Static mask: pixels of that colour in >= 30% of the background frames, grown by 2 px.
  - Built from the 34 level-13 background frames, it holds 0 px in both bands.
  - There is no L1 background to union with it.
- A row-profile count (runs of >= 6 rows with >= 3 coloured pixels) equals the component count in all 103 counted frames.
- Classification is from the buffer alone, in stills.jsonl:
  - L10 needs level >= 10 within 2 s before and after, render >= 40 within 1 s, Studio in front for >= 40 s (G9.1), and the emitters live for >= 3 s.
  - The background needs the same level rule, with the emitters off >= 3 s or never on.
  - No still fell outside these groups (other: 0).

| Leg | Frames | Span | Level | Render/s | roi A median | roi B median | A distribution | B distribution |
|---|---|---|---|---|---|---|---|---|
| background, emitters off | 34 | 5.9 s | 13 | 44-45 | 0 | 0 | 0 x34 | 0 x34 |
| L10 | 69 | 11.8 s | 14 | 44-45 | 7 | 9 | 6 x25, 7 x44 | 9 x37, 10 x32 |
| background at L1, emitters off | 0 | | | | not taken | not taken | | |
| L1 | 0 | | | | not taken | not taken | | |

PER-FRAME COUNTS
- L10 (raw\l10\b-1795192<ms>.jpg). Each entry is the ms suffix, then A/B:
  185177 6/9, 185725 7/10, 185888 6/9, 186048 7/9, 186205 6/10, 186406 7/9, 186571 7/9, 186730 7/10, 186882 7/9, 187064 6/9, 187225 7/10, 187400 6/9, 187594 7/9, 187772 6/10, 187926 7/9, 188085 6/10, 188247 7/10, 188422 7/9, 188591 6/10, 188760 7/9, 188939 6/9, 189108 7/10, 189267 6/9, 189432 7/10, 189591 6/10, 189811 7/9, 189982 6/9, 190150 7/10, 190307 7/9, 190467 7/10, 190625 7/10, 190788 6/9, 190952 7/10, 191156 6/10, 191324 7/9, 191490 6/10, 191646 7/9, 191832 7/9, 191999 7/10, 192147 7/9, 192319 6/9, 192501 7/10, 192672 6/9, 192828 7/10, 192986 6/10, 193152 7/9, 193309 7/10, 193470 7/9, 193642 7/10, 193800 6/10, 193990 7/9, 194192 6/9, 194344 7/10, 194511 6/9, 194689 7/9, 194873 6/10, 195034 7/9, 195198 7/10, 195355 7/10, 195512 7/9, 195666 6/10, 195841 7/9, 196010 6/9, 196196 7/10, 196367 6/9, 196540 7/9, 196696 7/10, 196858 7/9, 197013 7/10.
- Background, emitters off (raw\bg10\b-1795192<ms>.jpg): all 34 frames read 0/0. They run from 159398 to 165257; every suffix is in stills.jsonl.
- Evidence crops, 2x of both columns (720x1000):
  - run4\z-l10.jpg (still 190150): 10 yellow cards in a column, and 7 magenta cards spaced wider;
  - run4\z-bg-l10.jpg (still 162438): no cards.
  - z-l1.jpg and z-bg-l1.jpg do not exist, because no L1 or L1 background frame was taken.

STILL LOG (D11 fields; run4\stills.jsonl, 103 lines):
- Fields per still:
  - file, unixMs, group, level, levelAfter, levelRange4s;
  - renderPerSec, renderMin2s, heartbeatPerSec, viewport;
  - live, secSinceLiveChange, studioInFront, secSinceStudioFront, bEmitsCumulative;
  - quality, label, and the counts.
- L10 stills are labelled "valid". Background stills are labelled "background, emitters off (level 13, 44.0-45.0 fps)".
- secSinceStudioFront is counted from the watcher's first line (16:28:05.3Z). Studio was in front earlier than that, so the true figure is at least as large.
- Quality: QualityLevel, EditQualityLevel and SavedQualityLevel were all Automatic. I read them in Edit before (16:27:57Z) and after (16:39:47Z) the session and never wrote them.

DEVIATIONS:
1. The spot: the character spawned at (2, 210.75, 73). Before installing, I set its HumanoidRootPart CFrame on the client to run 2's spot, as the task asked. This was a play-session state change only.
2. The watcher's capture caps were passed as parameters (-EpisodeCap 1500 -TotalCap 2500, with run 3's defaults at 450/1800), so a full 2-3 minute cover would have been captured. The file was not changed, and its BOM was kept. Nothing was captured, because Studio never went behind.
3. The COVER cue was sent twice (the REPEAT rule). No BACK or FRONT toast was needed.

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
- RenderStep binding LeadProofCam: unbound. The camera was handed back to Custom with the delayed set, and a fresh read confirmed it.
- ServerStorage DevPlayLock attribute "s11-leadproof4 1795192077": claimed, cleared, read back nil.

ASSETS USED:
- None new. The Fx_Snow clone carries its template's texture rbxassetid://99375055300562, which is already in the place.

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No script was written. The digest read 155 / 1876576668 before the claim (16:27:57Z) and after the stop (16:39:47Z).
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged (no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = unchanged (no data code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): no game code written. The helper's constants are D10's test values in a scratch chunk.
- [x] Instances proved:
  - the removal chunk read LeadProof* left 0;
  - a fresh Client read showed 0 over the client game, with the camera Custom, FOV 70 and the subject the Humanoid;
  - in Edit after the stop, LeadProof* was 0 over game, and CosFx_ was 0 under Workspace, Terrain and the camera.
- [x] get_console_output clean: no errors. It shows:
  - the usual BotHarness, MetaHarness and "Server ready with 6 modes" lines;
  - two Assistant "plugin version changed from ef6b1b3 to 3e3e2ca" lines (Studio's own, as in runs 2 and 3);
  - two execute_luau camera-type resets. The install call's reset (Scriptable to Custom) was overridden at once by LeadProofCam. The removal call's reset (Custom to Scriptable) was undone by the delayed hand-back, which the fresh read confirmed.

END STATE (Edit, 16:39:47Z):
- list_roblox_studios / get_studio_state: the same id 0623995e-..., mode Edit, Edit datamodel only. IsRunning false.
- DevPlayLock was "s11-leadproof4 1795192077" (mine) and is now nil. No DevPlayLock child, none on Workspace. No AgentHelpers.
- scripts=155, digest=1876576668 (unchanged).
- LeadProof* 0 in the place. CosFx_ 0 under Workspace, Terrain and the camera.
- AutoFRMLevel 14, render 46/s, with Studio in front. QualityLevel, EditQualityLevel and SavedQualityLevel are Automatic (never written).
- The watcher has exited (stop.flag). No helper process is left running.
- The game check at 16:39:45Z showed Studio in front. No game window: RobloxPlayerBeta 10468, steam, EpicGamesLauncher and both EpicWebHelpers all had handle 0.
- Nothing saved or published. No script, Theme row or template changed. No repo file changed except this report. Nothing committed.

ISSUES:
#1 [MEDIUM]: The L1 leg was not captured again, so LEAD PROOF is NOT TAKEN and R2-S11-QUALITYTHIN stays open
Location: P-EMIT run 4, L1 leg (D10 with G9.2 and G9.4)
Expected: a non-game window over Studio within 8 minutes of the COVER toast (about 16:30:10Z, repeated at 16:33:16.5Z).
Actual:
- Windows accepted both toasts: PeriodicNotificationCount 3 for the PowerShell app id, the last at 16:33:16.533Z, and toasts are on.
- Studio was the foreground window from 16:27:38Z to 16:39:45Z. The watcher logged no foreground change from 16:28:05.3 to 16:39:13Z, and waitfront polled every 1 s with the same result.
- Some keyboard or mouse input reached the PC at about 16:35:54Z and again at about 16:39:15Z, but neither changed the foreground window.
- The level read 13-14 throughout.
- Across the four runs, every leg that needed a window change on the PC mid-run was missed: run 1 L1, run 2 L10, run 3 L1, run 4 L1. Every leg that needed no change was taken.
Impact: (b) is not prepared. This run's L10 is clean (A 7, B 9, background 0/0, 0 mask px), and it matches runs 1 and 3.
Fix: Game Master. Choose one; the choice is not mine:
- (a) Ask Aiden in chat whether he saw the 16:30 and 16:33 toasts. If he did not, the banner may be held back (for example by Do Not Disturb); that is not something I may check or change.
- (b) Rerun with a cue that needs no notification: a clock-timed step agreed in chat before launch, for example "at hh:mm:00 by the taskbar clock, click the Claude window; at hh:mm+2 click Studio".
  - L10 needs only Studio in front for about 2 minutes after play starts; this held in runs 1, 3 and 4.
  - The armed schedule takes the L1 burst and the L1 background by itself.
  - Reuse run4's chunks and tools as they are.
- (c) Decide whether run 2's L1 (A 1, B 9) may pair with this run's L10 (A 7, B 9). Both L1 clauses hold against it: 1 <= 2.45, and 9 >= 6.3. That would change the 2026-11-20 ruling.

WAITING ON AIDEN:
- studio_ui: P-EMIT's L1 leg needs one manual window change in the same play session as the L10 leg: cover the VoxelWars Studio window with any non-game window for about 2 minutes, then bring Studio back. Two toasts ("VoxelWars test: cover Studio now", about 16:30:10Z and 16:33:16Z) did not lead to a window change. Did you see them? A clock-timed step agreed before launch would avoid the cue altogether. This is an ask for a manual step; it is not a decision.

FILES (scratchpad C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leadproof\run4\):
- Chunks:
  - lead-proof.client.luau (run 3's, unchanged);
  - lead-proof-remove.client.luau;
  - dump-rle.client.luau;
  - edit-claim.luau (lock "s11-leadproof4");
  - edit-check.luau.
- Tools (BOM kept, unchanged): watch.ps1, waitfront.ps1, cap.ps1, bcap.ps1, gamecheck.ps1, poll.ps1.
- Scripts (run with python -I): analyze.py, cents.py, cents-l10.py (unchanged; analyze.py takes the folder as its argument).
- Data:
  - raw\bg10\ (34 stills) and raw\l10\ (69 stills); raw\auto\ is empty;
  - runs.txt, events.txt, dump-note.txt;
  - fglog.txt, proj.json, quality.json, stills.jsonl, summary.json, stop.flag;
  - z-l10.jpg and z-bg-l10.jpg.

TOTAL: 0 scripts, 0 lines (diagnosis; nothing written in Studio)
READY FOR REVIEW
