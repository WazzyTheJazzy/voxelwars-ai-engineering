# roblox-playtester: FEEL final regressions

2026-11-16T00:02:29.505Z · session 8ff8459d · 3924 characters

---

Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2, last checks (in play)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (VoxelWars, placeId 102398406188704, Team Create). Re-list with list_roblox_studios first.
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-feel-fix2-final.md (write it there and return the same text)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (the FEEL spec and C153). The previous run is reports/v1/roblox-playtester-feel-fix2-recheck.md. Use it for procedure, commands, evidence shapes and the driver notes; for example, scroll a card into view before a real click.
Foreman gate: PASS (147 scripts, commit 0f8cb42e). Studio readback digest: 2384208247.

Task: run the checks the previous re-check could not finish on the final fix round 2 code. No strips are needed this time.
1. **C153 7/7.** It must reach FeelMarks 7 with the server check C153 pass true and controls 7/7, forwarding the Rows evidence string verbatim this time. Last run, Rows read ok false 3 of 3 at 15 fps, with loudness swinging about 5 to 55. In fix round 1's re-check it passed at 45 fps with the same sound rows. Run C153Rows only at Client RenderStepped of 40 or more. Record the fps with each Rows run.
   - If Rows passes at 40 or more: the 15 fps failure was the measurement. Say so.
   - If Rows fails at a stable 40 or more: report every row's onset and peak x Volume for each run (at least 2 runs), and name the probe's loudness window code location. luau-scripter will make it time-bound.
2. **C133 13/13.** First-tap waits are now 0.19-0.76 s, against motionDone's bound of 1.2 + 0.5 + 0.1 s. Report each TryOn / KitOnly / Parity timing.
3. **C152 10/10.**
4. **C104** (it loads the sound picks).
5. **C130 8/8** (resolver rollback).
6. **C50 and C51 server checks,** with the client evidence forwarded verbatim.
7. **Test 7 scene 1,** only if time allows (last run: 109.17 MB).
C125 is the computer-player's; do not attempt it.

Session conditions (Aiden said "Studio's in front", but at 21:5x UTC the Game Master read the foreground as Steam and Edit RenderStepped as 15/s; Deadlock is closed):
- Check the foreground and RenderStepped at the start and before each frame-sensitive check (C153 Rows, C133, C152).
- **Frame rate:**
  - Under 40/s: run the frame-insensitive checks first (C130, C104, C50/C51 server). Then wait up to 10 minutes for 40 or more, checking every couple of minutes.
  - Still under 40 after that: run the rest anyway, mark each result with its fps, and do not judge Rows at under 40.
- **Never touch a window,** use OS input or wake the display.
- **If a game process starts and comes to the front** (e.g. deadlock): stop play and report.
- **If MCP calls time out,** re-list studios once. If the Studio window title reads "Error", stop and report.

Standing rules:
- Re-prove the digest before play: 147 / 2384208247 (scratchpad\feel-fix2\calc\readback-hash.luau).
- Claim DevPlayLock "fx2-final <unix>" and clear it after.
- execute_luau:
  - never `require` game modules (use HarnessCall:Invoke and the probes' Run functions);
  - keep chunks under about a minute, with background loggers for waits;
  - never wait on PreloadAsync;
  - no Studio shortcuts through user_keyboard_input.
- After a room close: task.delay(4, ...Custom), then a Server task.wait(7), then read CameraType Custom in a fresh Client chunk.
- Forward evidence to the Server check verbatim; never rebuild it in code.
- No edits, no save, no publish. Restore every profile (t153End differences [], and any End command).
- End in Edit with play stopped, lock nil, 147 / 2384208247, and 0 TryOnWarm folders.

Return the PLAYTEST REPORT in your standard format:
- Test 1. to Test 8. mapped to these checks (say how), with the fps for each frame-sensitive one;
- numbered issues with severity, owner and fix;
- VERDICT;
- WAITING ON AIDEN.
