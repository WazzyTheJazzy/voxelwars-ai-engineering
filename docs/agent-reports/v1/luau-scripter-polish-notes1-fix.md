=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 1, review fix
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-notes1-fix.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md; review: reports/v1/luau-reviewer-polish-notes1.md, #1
Mode: B targeted fixes
Task: stop a wall behind the player becoming their hub zoom; add C82 with a control; re-run C82, C75, C78, C79, C50, C51 and a Polish-off boot.

SUMMARY:
A wall behind the player no longer becomes their hub zoom. With a wall 2 studs behind and a chosen zoom of 10, the camera is pulled in to 2.15 and the zoom still comes back at 10.00. The old read, as the control in the same session, comes back at 2.15.
I did not apply the reviewer's replacement as written, because two parts of it were wrong (see WHY NOT THE REVIEWER'S CODE AS WRITTEN). I kept its idea, its settle wait and its rows, and added three rows.
T17 can be struck: the settle wait closes it (see T17).
C82, C75, C78, C79, C50 and C51 passed in one session, ChecksPassed=6 ChecksFailed=0. The Polish-off boot is clean. Nothing is saved, committed or mirrored. Studio is in Edit, console clean, and Studio and my scratch tree agree: 94 scripts, combined djb2 3550747677.

WHY NOT THE REVIEWER'S CODE AS WRITTEN:
1. The ray did not match the engine's camera. I read the engine's rule in this Studio's own PlayerModule (Popper): a part stops the camera if it is collidable, under 25% total transparency and not a truss, and no player's character counts. One-off table in play, chosen zoom 10:
   - opaque wall: camera 2.15, reviewer's ray hit, mine hit
   - glass (0.5, collidable): camera 10.00, reviewer's ray HIT, mine clear
   - CanCollide off: camera 10.00, both clear
   - truss: camera 10.00, reviewer's ray HIT, mine clear
   - 1-stud post on the line: camera 2.15, both hit
   So MatchCamera's ray now follows the engine's rule and passes through what the engine passes through.
2. "The last good reading stands" was not good enough with a single read. rememberHub ran only as the hub was left, so the last good reading was from the previous match, or the default 12.5. A player who chose 10 and stood at a wall would have got 12.5 back, not 10. The hub now reads every 0.25 s and skips any doubtful moment, so the last good reading is only moments old. The read at the moment of leaving is gone.
3. I also looked at reading the engine's own zoom target instead of any ray, and rejected it. This place runs PlayerModule's input-action layout (StarterPlayer.PlayerModule, nothing under PlayerScripts), whose public API exposes no camera, and requiring the wrong copy can start a second one.

T17:
Strike it. No read happens for 1 s after a restored zoom, and by then the camera has arrived. I held the race open by setting Mode on the client for a chosen length, so this is a staged hub visit and not a real server restart:
- Over view, chosen 20, 1 frame in the hub: old read 14.43, fixed 20.00
- Over view, chosen 20, 0.1 s: old read 18.73, fixed 20.00
- Over view, chosen 20, 1.1 s: old read 20.00, fixed 20.00, so 1 s is long enough
- First person, chosen 10, 1 frame: old read 3.35, fixed 10.00
A real new match started straight from an end phase did not reproduce it even on the old read (20.00): that gap outlasts the camera's move. T17's text is also slightly off: going down from Over the camera snaps, because Max clamps it, so the race only shows going up.
T19 stays open for the third-person views; its hub half is what this fix closes.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
Before counts are from src-mirror at be6e4bb.
- ReplicatedStorage.Shared.Config (ModuleScript, 1189 -> 1194) — rows ZoomSettleSeconds, ZoomSampleSeconds, PopSlack, PopMaxClear, PopPartsPassed [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera (ModuleScript, 270 -> 334) — somethingBehind, readHubZoom on a 0.25 s loop in the hub, settledAt, Debug's behind, control _OldHubRead (Studio only); rememberHub removed [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 804 -> 839) — C82Zoom, C82Flip, C82Mark, C82Clear, C82Client, OldHubRead [surgical]
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 2805 -> 2924) — C82, t82Stage, t82Wall [surgical]

HASHES (bytes, djb2; Studio and tree agree):
- ReplicatedStorage.Shared.Config 42620 2793900591
- Controllers.MatchCamera 10469 4294946706
- Controllers.TrainingProbe 25572 812230219
- ServerStorage.VoxelTest.TrainingHarness 95120 3908605617
- Theme, unchanged: 38983 2298077630
- Combined: 94 scripts 3550747677 (start: 94 scripts 1304227398)

REMOTES:
- None added or changed. TestEvidence and TestCall were session-only bridges made by a Server chunk; neither is in Edit.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None in the place. C82TestWall exists only during C82's legs; the check fails if it is still up, and Edit holds none.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged)

FIXES APPLIED:
- #1 [MEDIUM] Controllers.MatchCamera — the hub zoom is read all the while in the hub, skipping moments when something stands behind the camera or a restored zoom is on its way — VERIFIED: C82 below, hashes above

C82, CONTROL FIRST, SAME SESSION:
- Control (_OldHubRead on): wall near=2.15 remembered=2.15 camera=2.15; plain remembered=7.50; flips over0=14.43 over100=18.73 over1100=20.00 first0=3.35; failed=[wall remembered 2.15, chose 10.00; wall camera 2.15, chose 10.00; over0 remembered 14.43, chose 20.00; over0 camera 14.43, chose 20.00; over100 remembered 18.73, chose 20.00; over100 camera 18.73, chose 20.00; first0 remembered 3.35, chose 10.00; first0 camera 3.35, chose 10.00]
- Fixed: wall near=2.15 remembered=10.00 camera=10.00; glass near=9.00 remembered=9.00; plain remembered=7.50 camera=7.50; restart over=12.00 remembered=20.00; flips over0=20.00 over100=20.00 over1100=20.00 first0=10.00; ghost=10.00 truss=10.00 post=2.15 behind=true failed=[]
- The chosen zoom is what was asked for, and each leg also requires the camera in the open to agree, so it is not the read being checked. Tolerance 0.25 studs. Zoom set by limits.
- By real wheel, outside the check: chose 16.00, wall pulled the camera to 2.15, remembered 16.00, camera back at 16.00.

RE-RUN (same session):
- C75 modes=7 hubs=7 startZoom=10.00 worstHubOff=0.00 queue=Classic dead=LockFirstPerson back=LockFirstPerson over=Over
- C78 slot=2->1->2 zoom=0.50,0.50,0.50 (real scroll)
- C79 closed icon=false cross=true at 825.5,576.5 crossOff=0.000 aimOff=0.000; open icon=true cross=false; wool 24->40 (real E, real click on cost, real click on close)
- C50 samples=440 times=10; C51 exits=8 fallback2D=true
- Polish off: no Training or Stance remotes, no gate, no TrainingHud, no Crosshair, no probe Run; in a match Classic, zoom 12.50, icon=true, limits 0.5/128. Console clean. Theme restored.

RETRIES AND WHY:
- C75 failed once (back=Classic): my chunk ended the match right after the death, so the new life was read in the end phase. Not the code. It passed with a 2.5 s wait.
- C82 needed a second session. In the first, the T17 legs used zoom 10, which cannot show the race (see T17). I moved them to 20, added C82Flip, and ran the control first again in a new session.

STUDIO AND THE FRONT WINDOW:
Studio was never fronted. A game tab (OpenFront in Opera) was in front when I first looked, then YouTube in Opera on the second monitor; Studio stayed uncovered on the main monitor at about 26 fps. Play start did not take focus. Real scroll, E, clicks and L all worked without focus.

WALLET AND LOOKS:
- Before and after: 37,190 gold, 2,260 gems, LV 3, Xp 617, class Knight
- Looks, same before and after: Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_Crown Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin= Cos_Title=Title_Starter

NOT PROVEN:
- The engine also tests the view's four corners; my ray tests the centre. An edge that stops only a corner would give a pulled-in reading, which lasts until the next clear moment in the hub. I did not build that case.
- The ray can be more cautious than the engine. At zoom 3.33 with the wall at about 2.15, the engine left the camera at 3.33 and the read said behind, so that moment is skipped. I did not find out why the engine let that one through. It is harmless: the last reading stands.
- A zoom changed by wheel while something stands behind the player is not taken until they step clear.
- The rule is copied from this Studio's Popper (version-7062aec9dbe74b14). If Roblox changes it, C82's glass and truss legs fail in Studio; a live client's copy can lag or lead Studio's, and I cannot read that.
- A bot behind the player, a second real client, a phone's pinch zoom.

VERIFICATION:
- [x] Every script read back by hash after writing; line counts match; --!strict on line 1 (94 of 94)
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt not touched
- [x] Every handler: none added or changed (E5, R3)
- [x] Every DataStore write: none added or changed (E4); SCHEMA_VERSION = 3, unchanged
- [x] No magic numbers outside Config rows; no loadstring (E3); no permission flag false (E2)
- [x] Instances: no test wall and no bridge in Edit, read after the last stop
- [x] get_console_output clean in Edit after the last stop; StyLua clean; Selene exit 0; Foreman scratch gate PASSED, 94 scripts, 0 findings

ISSUES:
- None

WAITING ON AIDEN:
- None

TOTAL: 94 scripts, 62798 lines
READY FOR REVIEW
