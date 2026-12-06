=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3, P-EMIT (D10 with amendment G9), run 2, 2026-11-19/20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-leadproof-2.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D10, D11; amendment G9 wins where they differ)
Mode: diagnosis (P-EMIT run 2, the proof that Emit ignores the graphics level). No Studio script written.
Task: run D10 as amended by G9 in one play session, write the report, change nothing in Studio

LEAD PROOF: NOT TAKEN

VERDICT (D10's table with G9.2, applied exactly):
- L1 was taken first, because Studio sat behind the Claude window from the start.
  - 193 valid stills over 34.5 s at level 1, render 14-16/s.
  - The A median is 1 (all 193 frames read 1). The B median is 9 (range 8-10).
  - The emitters-off background burst took 64 frames at level 1, and all of them read 0/0 in both bands.
- L10 was NOT TAKEN.
  - At about 03:10:55Z I sent "L1 done; need Studio in front for L10" to main.
  - Studio did not come to the front in the 15 minutes after that. The level read 1 at every check, until I closed at 03:26:23Z.
  - The Windows input-idle counter shows no keyboard or mouse input on the PC after 02:58:53Z, for the whole session.
- So the L10 clauses and the two relative L1 clauses cannot be computed from this session. The verdict is NOT TAKEN, which means (b) waits and R2-S11-QUALITYTHIN stays open (MEDIUM).

| Clause (G9.2) | Needed | Measured this session | Holds |
|---|---|---|---|
| Background, emitters off: bands read 0/0 | 0/0 | 0/0 on all 64 frames (level 1) | yes |
| L10 A median | >= 4 | no L10 frames | not taken |
| L10 B median | 7-13 | no L10 frames | not taken |
| L1 A median <= 0.35 x A(L10) | A(L10) >= 2.86 | A(L1) = 1 (193 frames) | needs L10 |
| L1 B median >= 0.7 x B(L10) | B(L10) <= 12.86 | B(L1) = 9 (193 frames) | needs L10 |
| L1 reached | yes | yes, level 1 from install to close | yes |
| A thinned in L1 | yes | A draws 1 card where Rate 4 x 2.5 s is 10 | yes |

What the data does show (for the Game Master and the architect; I am not ruling on it):
- At level 1, the Emit-driven column draws in full and the Rate column does not.
  - B shows 9 of the 9.6 cards its driver emits in 2.5 s: 3.85 emits/s by the counter, and cards 1.054 studs apart in the frames (3.79/s).
  - A shows one card at a time. Strobing the 193 stills (one every 0.16 s; every 12th is 2.1 s apart) shows one card rising every 2.5 s, about 0.4 cards/s, or 0.1 of its Rate 4. G9.1's Rate x level / 21 gives 0.19/s at level 1; the engine seems to keep at least one particle alive.
- Cross-session reading, not a verdict. Run 1's L10 used the same chunk, emitters and camera offsets at level 13, and read A 6, B 10.
  - Against it, both L1 clauses hold: A 1 <= 2.1, and B 9 >= 7.
  - Run 1 stood at root (-4, 210.75, 76), and this run at (4, 210.75, 73). The bands project to the same pixels in both runs, but the backgrounds differ.
  - Whether a cross-session L10 may stand in is the architect's or the Game Master's call (issue #1).
- One margin to watch on a rerun: B(L1) = 9 holds only while B(L10) reads at most 12.86.
  - In run 1, B(L10) frames read 13 when the masked compass-rose ring split a card (row profile 9-11).
  - This spot puts no mask pixels in B's band (0 px), so a split cannot happen here.

SESSION (one play session in the hub, 03:09:01Z to about 03:27:20Z):
- Before play:
  - list_roblox_studios showed the same id, in Edit.
  - Game check at 03:08:31Z:
    - The foreground was 'Claude' (claude, pid 24524), a non-game window.
    - RobloxPlayerBeta 12996, steam 58584 and EpicGamesLauncher 56008 all had window handle 0. wallpaper32 was running with no window.
    - The input-idle counter read 578 s.
  - Edit claim chunk (scratchpad run2\edit-claim.luau) at 03:08:54Z:
    - ids 10773531246 / 102398406188704; not running.
    - DevPlayLock was nil (the attribute, any child, and Workspace). No AgentHelpers.
    - scripts=155, digest=1876576668.
    - CosFx_ 0 under Workspace, Terrain and the camera. LeadProof* 0.
    - render 15/s, Heartbeat 62/s, AutoFRMLevel 14; viewport 2554x1153.
    - QualityLevel, EditQualityLevel and SavedQualityLevel were all Automatic (read only).
  - Claimed ServerStorage DevPlayLock "s11-leadproof2 1795144134".
- Started play at 03:09:01Z.
  - Client at 03:09:11.7Z: root (4, 210.75, 73) facing -Z, level 1 already, viewport 2554x1153.
  - The hub wear was three CosFx_Item holders (Shell), as in run 1. No Aura.
- Install at 03:09:54.644Z (run2\lead-proof.client.luau, execute_luau Client). It is run 1's chunk with one addition, G9.4's trigger mark:
  - the sampler logs "L1trigger" the first time the level reads <= 2 for 2 s, "low2s" for later low episodes, and "lowEnd" when one ends;
  - plus an "install" event.
  - Everything else is unchanged: A = LeadProof_Rate/LeadProof_SnowA (#FF00FF, Rate 4), B = LeadProof_Emit/LeadProof_SnowB (#FFFF00, Rate 0, D8's Heartbeat driver at 4/s, MaxCarry 1), the LeadProofCam binding, the 0.25 s sampler, and LeadProof_Cfg/LeadProof_Api.
  - The emitters started disabled.
  - Template properties as cloned: texture rbxassetid://99375055300562, LightInfluence 0, Brightness 1, Shape Box.
  - Projections from the client: A (1467,893)-(1467,260) and B (1087,893)-(1087,260). These are identical to run 1, and read the same at 03:10:02 and 03:10:43.
- L1 trigger at 03:09:56.775Z. The level was <= 2 from the first sample, 03:09:54.659Z.
- Host watcher (run2\watch.ps1, read only) started at 03:10:02.357Z.
  - The foreground was Claude, so it captured at once: PrintWindow, 5.4 stills/s.
  - Its log shows no foreground change from 03:10:02 to 03:27:17Z.
- Background burst, emitters off: 64 stills, 03:10:02.657-03:10:13.697Z (11.0 s), level 1, 8.0-19.1 s after install.
- Live at 03:10:13.809Z (A and B Enabled; B's driver on, Carry 1).
- L1 burst: 193 valid stills, 03:10:17.270-03:10:51.768Z (34.5 s), 3.5-38.0 s after live.
  - Every sample within 2 s before and after each still read level 1.
  - Render was 14-16/s, Heartbeat 60/s, viewport 2554x1153, Studio behind Claude.
- 03:10:51.9Z: auto captures paused (pause.flag); 276 stills in all.
- About 03:10:55Z: SendMessage to main: "L1 done; need Studio in front for L10".
- The wait, 15 minutes, until 03:25:55Z:
  - waitfront.ps1 polled the foreground every 1 s, from 03:11:58 to 03:21:04Z and from 03:21:16 to 03:26:04Z. Both runs timed out with Claude in front.
  - Client level reads came every ~53 s from 03:15:52 to 03:26:06Z, and read level 1 throughout.
  - The game check at 03:26:12Z: foreground Claude, input idle 1639 s.
    - RobloxPlayerBeta now had pid 15140, still with window handle 0.
    - steam and Epic still had handle 0.
- Close:
  - Dumped the buffer: 3803 samples, run-length, to 03:26:23.268Z.
  - Ran the removal chunk at 03:26:50.6Z: api remove true, swept 0, LeadProof* left 0.
  - The chunk's own camera read said Custom, but a fresh Client read showed Scriptable. The console line: "The execute_luau changed camera type. Resetting from Enum.CameraType.Custom back to Enum.CameraType.Scriptable".
    - I set Custom again with `task.delay(4, ...)` and waited 7 s on the Server.
    - A fresh Client read then showed Custom, FOV 70, subject Humanoid.
  - Stopped the watcher at 03:27:17Z.
  - Stopped play.
  - In Edit, cleared my lock and read it back nil (03:27:36Z).
- No game came to the front or showed a window at any time. Studio never dropped: the studio_id was the same before, during and after.

LEVEL LOG (client buffer, 0.25 s samples, 3803 dumped; run2\runs.txt):

| UTC | Level | Render/s | Heartbeat/s | B emits | What |
|---|---|---|---|---|---|
| 03:09:11.7 | 1 | | | | client read just after play start (Studio behind Claude) |
| 03:09:54.659-03:10:13.575 | 1 | 14-16 (first sample 0 by construction) | 60 | 0 | installed, emitters off; L1 trigger 03:09:56.775; background burst 03:10:02.7-03:10:13.7 |
| 03:10:13.824 | 1 | 15 | 60 | 1 | live; B's first card at once (Carry 1) |
| 03:10:17.3-03:10:51.8 | 1 | 14-16 | 60 | 14 to 147 (3.86/s) | L1 burst |
| 03:10:51.8-03:26:23.268 | 1 | 14-16 | 60 | to 3729 | message, then 15-minute wait; Studio behind Claude throughout |

The level never left 1 from the first sample to the last: 3803 samples in 2 runs. There was no low2s or lowEnd event, and no L10 window.

B'S EMIT RATE (D8's clamp drops the fractional carry, so it reads just under 4/s):
- L1 burst (level 1, Heartbeat 60/s, render 14-16/s): 3.86/s (133 emits in 34.5 s).
- Whole live time (all level 1): 3.85/s (3728 emits in 969.4 s).
- From the frames: B's cards sit 1.054 studs apart, which is 3.79/s at Speed 4.
- L10: not taken. Run 1 read 3.82/s at level 13 and Heartbeat 44-45/s.
- Emits since live equal samples since live (3728 and 3729). The driver and the sampler are the same clamped 0.25 s Heartbeat timer (each drops its overshoot), so they fire on the same cadence. This is expected, not a fault.

COUNT (run2\analyze.py, python -I; G9.3; connected components, 8-connected, >= 12 px; magenta R>=180 G<=90 B>=180, yellow R>=180 G>=180 B<=90; 1600x722 frames from the 2554x1153 viewport):
- The bands are 60 px round each column's projected x, from 30 px above its top to 30 px below its base:
  - A: x 889-949, y 132-589;
  - B: x 650-710, y 132-589.
- Static mask: pixels of that colour in >= 30% of the background frames, grown by 2 px.
  - Built from the 64 level-1 background frames, it holds 0 px in both bands. At this spot no HUD or set colour falls inside either band.
  - analyze.py would union a level-10 background mask with it, but no L10 background was taken (L10 was never reached).
- A row-profile count (runs of >= 6 rows with >= 3 coloured pixels) equals the component count in all 257 counted frames.
- Classification is from the buffer alone, in stills.jsonl:
  - L1 needs every sample within 2 s before and after at level <= 2, with the emitters live >= 3 s.
  - The background needs the same level rule, with the emitters off >= 3 s or never on.
  - L10 needs level >= 10 within 2 s before and after, render >= 40 within 1 s, Studio in front, and >= 40 s since it came to the front (G9.1).
  - The other 19 stills were taken 0.05-2.95 s after going live and are labelled "not judged".

| Leg | Frames | Span | Level | Render/s | roi A median | roi B median | A distribution | B distribution |
|---|---|---|---|---|---|---|---|---|
| background, emitters off | 64 | 11.0 s | 1 | 14-16 | 0 | 0 | 0 x64 | 0 x64 |
| L1 | 193 | 34.5 s | 1 | 14-16 | 1 | 9 | 1 x193 | 8 x46, 9 x128, 10 x19 |
| L10 | 0 | | | | not taken | not taken | | |

PER-FRAME COUNTS
- L1 (raw\auto\b-1795144<ms>.jpg): A reads 1 in every one of the 193 frames. Each entry below is ms-suffix and roi B:
  217270 10, 217414 9, 217558 10, 217709 9, 217860 10, 218008 9, 218154 9, 218328 10, 218474 9, 218619 10, 218764 9, 218925 9, 219280 9, 219426 9, 219592 9, 219741 9, 219888 9, 220034 8, 220205 9, 220354 9, 220505 9, 220661 9, 220818 8, 220981 9, 222108 9, 222262 10, 222415 9, 222559 9, 222704 9, 222860 9, 223014 9, 223375 9, 223530 9, 223692 8, 223867 9, 224021 9, 224175 9, 224350 9, 224505 8, 224660 9, 224814 10, 224970 9, 225132 9, 225505 8, 225663 9, 225818 9, 225971 9, 226126 9, 226290 8, 226457 9, 226611 8, 226765 8, 226927 8, 227082 8, 227240 8, 227607 8, 227761 9, 227932 9, 228090 8, 228261 9, 228418 9, 228563 9, 228727 9, 228890 9, 229061 10, 229217 10, 229372 9, 229733 9, 229890 9, 230045 10, 230201 9, 230357 10, 230527 9, 230683 9, 230863 10, 231019 9, 231174 9, 231330 9, 231481 8, 231848 9, 232000 9, 232155 9, 232329 8, 232483 9, 232639 9, 232797 9, 232958 9, 233129 8, 233284 8, 233458 9, 233612 9, 233976 9, 234129 8, 234284 9, 234436 9, 234595 9, 234750 9, 234930 8, 235084 9, 235242 9, 235395 9, 235548 10, 235701 9, 236073 9, 236232 9, 236397 9, 236543 9, 236697 8, 236863 9, 237018 9, 237174 9, 237332 9, 237489 8, 237642 9, 237796 8, 238161 9, 238331 9, 238485 9, 238642 9, 238803 8, 238962 9, 239130 9, 239288 8, 239459 9, 239614 9, 239769 9, 239930 9, 240311 9, 240459 9, 240616 8, 240770 9, 240932 9, 241086 9, 241241 10, 241402 9, 241553 10, 241708 9, 241864 10, 242026 9, 242403 9, 242555 9, 242710 8, 242871 9, 243028 9, 243201 9, 243363 9, 243531 8, 243687 9, 243843 8, 244010 8, 244164 8, 244542 8, 244690 9, 244866 9, 245021 8, 245176 9, 245332 8, 245492 9, 245666 9, 245821 8, 245977 9, 246138 9, 246294 9, 246678 10, 246831 9, 246997 10, 247148 9, 247305 10, 247465 9, 247623 8, 247794 9, 247949 9, 248128 9, 248282 9, 248434 8, 248804 9, 248961 8, 249128 9, 249284 8, 249434 8, 249594 8, 249756 9, 249929 9, 250084 9, 250239 8, 250414 9, 250565 9, 250937 8, 251095 8, 251261 8, 251424 8, 251609 9, 251768 8.
- Background, emitters off (raw\auto\b-1795144<ms>.jpg): all 64 frames read 0 0. They run from 202657 to 213697; every suffix is in stills.jsonl.
- Evidence crops, 2x of both columns (run2\z-l1.jpg and z-bg-l1.jpg):
  - an L1 still (230045): 10 yellow cards in a column and 1 magenta card;
  - a background still (208020): no cards.

STILL LOG (D11 fields; run2\stills.jsonl, 276 lines):
- Fields per still:
  - file, unixMs, group, level (the last sample at or before the still), levelAfter, levelRange4s;
  - renderPerSec (the run's min-max), renderMin2s, heartbeatPerSec, viewport;
  - live, secSinceLiveChange, studioInFront, secSinceStudioFront, bEmitsCumulative;
  - quality, label, and the counts.
- L1 stills are labelled "slow-device sample (level 1, 14-16 fps)", the D11 exception: they are judged only for what the label claims.
- Background stills are labelled "background, emitters off (level 1, ...)".
- The 19 stills from the first 3 s after going live are labelled "level 1, ... fps: not judged".
- Quality: QualityLevel, EditQualityLevel and SavedQualityLevel all Automatic. They were read in Edit before (03:08:54Z) and after (03:27:32Z) the session and never written.

DEVIATIONS (the reasons are given so the architect can amend if needed):
1. G9.4's trigger.
   - A client cannot start a host capture.
   - So the host watcher (run2\watch.ps1) captured whenever Studio was not the foreground window, and for 15 s after it returned.
   - The client sampler marked the trigger: "L1trigger", the first time the level read <= 2 for 2 s. The buffer then kept as L1 only the stills with level <= 2 for 2 s before and after.
   - A dip with Studio in front would not have been captured automatically. Neither run saw one.
2. The background burst was taken at L1, the level at hand, before going live. G9.3's "first" holds.
   - There is no L10 background, because L10 was never reached.
3. Order: L1 first, because Studio was behind from play start, as G9 allows for a dip that comes first.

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
- Players.LocalPlayer.PlayerScripts.LeadProof_Cfg (Configuration) + LeadProof_Api (BindableFunction): live, read, dump and remove.
- RenderStep binding LeadProofCam: unbound. The camera was handed back to Custom with a delayed set.
- ServerStorage DevPlayLock attribute "s11-leadproof2 1795144134": claimed, cleared, read back nil.

ASSETS USED:
- None new. The Fx_Snow clone carries its template's texture rbxassetid://99375055300562, which is already in the place.

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No script was written. Digest 155 / 1876576668 before the claim (03:08:54Z) and after the stop (03:27:32Z).
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged (no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = unchanged (no data code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): no game code written. The helper's constants are D10's test values in a scratch chunk.
- [x] Instances proved:
  - the removal chunk read LeadProof* left 0 on the client;
  - a fresh Client read showed 0 over the client game, with the camera Custom and FOV 70;
  - in Edit after the stop, LeadProof* was 0 over game, and CosFx_ was 0 under Workspace, Terrain and the camera.
- [x] get_console_output clean: no errors. It shows the usual BotHarness, MetaHarness and "Server ready with 6 modes" lines, two Assistant "plugin version changed" lines, and the one camera-type reset (issue #2).

END STATE (Edit, 03:27:36Z):
- list_roblox_studios showed the same id 0623995e-..., mode Edit, Edit datamodel only. IsRunning false.
- DevPlayLock was "s11-leadproof2 1795144134" (mine) and is now nil. No DevPlayLock child, none on Workspace. No AgentHelpers.
- scripts=155, digest=1876576668 (unchanged).
- LeadProof* 0 in the place. CosFx_ 0 under Workspace, Terrain and the camera.
- AutoFRMLevel 1 (Studio still behind Claude). QualityLevel, EditQualityLevel and SavedQualityLevel are Automatic (never written).
- Nothing saved or published. No script, Theme row or template changed.

ISSUES:
#1 [MEDIUM]: The L10 leg was not captured, so LEAD PROOF is NOT TAKEN and R2-S11-QUALITYTHIN stays open
Location: P-EMIT run 2, L10 leg (D10 with G9.2)
Expected: Studio in front within 15 minutes of "L1 done; need Studio in front for L10" (about 03:10:55Z).
Actual:
- The foreground was Claude (pid 24524) from 03:08:31 to 03:26:12Z. The watcher logged no foreground change from 03:10:02 to 03:27:17Z.
- No input reached the PC after 02:58:53Z.
- The level read 1 throughout.
Impact: (b) is not prepared. The L1 leg is in hand and strongly suggests a PASS (B 9 vs A 1 at level 1), but G9.2's relative clauses need an L10 from the same session.
Fix: Game Master or architect. Choose one:
- (a) Rerun P-EMIT when Aiden can keep Studio in front for about 2 minutes. That covers a 40 s settle, an emitters-off background, the live leg and a 10 s burst. The L1 leg needs only a non-game window over Studio, or no action at all, since the level falls by itself whenever Studio is behind. Reuse the run2 chunks.
- (b) Decide whether run 1's L10 (A 6, B 10 at level 13; same chunk, emitters and camera offsets; a different spot and background) may stand in. Against it, both L1 clauses hold: 1 <= 2.1 and 9 >= 7.
That choice is not mine.

#2 [LOW]: The removal chunk's camera hand-back is undone by execute_luau
Location: scratchpad s11-leadproof\lead-proof-remove.client.luau (run 1 and run2 copies)
Expected: CameraType Custom after the chunk.
Actual: the chunk's own read says Custom, but the MCP resets the camera type to what it was when the call started (Scriptable) as the call returns. Console: "Resetting from Enum.CameraType.Custom back to Enum.CameraType.Scriptable".
- Run 1's "camera Custom" came from that same in-chunk read, so its camera was most likely left Scriptable until play stopped.
- This run fixed it with `task.delay(4, ...)`, a 7 s Server wait, and a fresh Client read showing Custom.
Impact: none after the stop, because the camera belongs to the play session. A later in-session check after the removal would start from a Scriptable camera.
Fix: luau-scripter: before the next P-EMIT run, fold the delayed hand-back and the fresh read into lead-proof-remove.

WAITING ON AIDEN:
- studio_ui: P-EMIT's L10 leg needs the VoxelWars Studio window in front for about 2 minutes, with no click inside Studio, while a play session runs. Alternatively, the Game Master or architect accepts run 1's L10 (issue #1, option b). This is an ask for a manual step; it is not a decision.

FILES (scratchpad C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leadproof\run2\):
- Chunks:
  - lead-proof.client.luau (run 1's install plus the G9.4 trigger mark);
  - lead-proof-remove.client.luau;
  - dump-rle.client.luau (paged, coarse run key);
  - edit-claim.luau (lock "s11-leadproof2").
- Tools (BOM kept): watch.ps1 (the foreground watcher and auto-capture), waitfront.ps1, cap.ps1, bcap.ps1, gamecheck.ps1, poll.ps1.
- Scripts: analyze.py (classify, mask, count, still log), cents.py (card centroids and spacing). Run both with python -I.
- Data:
  - raw\auto\ (276 stills, 41 MB);
  - runs.txt and events.txt (the final dump);
  - runs-interim-0311.txt and events-interim-0311.txt;
  - fglog.txt, proj.json, quality.json, stills.jsonl, summary.json;
  - z-l1.jpg and z-bg-l1.jpg.

TOTAL: 0 scripts, 0 lines (diagnosis; nothing written in Studio)
READY FOR REVIEW
