=== PLAYTEST REPORT ===

Cycle: giant-pumpkin v2 drop 4.1.1 "the top row yields" (buglist #89), playtest rerun 182b of step 2, at commit 5c17de9
Studio: c434c83a-6f50-40f8-93a5-aefc0a7f4dea (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697); every Edit write chunk asserted GameId and PlaceId
Report path: T-Interactive/games/giant-pumpkin/reports/v2/182b-roblox-playtester-drop4-1-1-rerun.md (I did not write it; the task says the Game Master files this text)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md, section "Drop 4.1.1", GM decisions 54-55. Contract: reports/v2/179-experience-handoff-drop4-1-1.md section 8. Also read: 180b (the fix), my own 182.
Task: rerun after fix round 1 (182 issue #1, `ClientState.guiRect`): Test 1/2 identity, Case 1 clean in the unmodified device view, Cases 2-4, negatives (a)-(e), console
Foreman gate: PASS (reports/v2/gate-d411-fix1.json; given, not re-run)
Change scope: CODE. `git diff fc97449 5c17de9 -- src-mirror` = the manifest, ClientState (guiRect now `local corner = element.AbsolutePosition; return corner, corner + element.AbsoluteSize`; the IgnoreGuiInset branch and the GuiService local gone) and FairLife (comments only): 3 files, 17 insertions, 23 deletions. ServerScriptService is byte-identical to e925dcb.

RUN STATUS: COMPLETE. Studio rendered for the whole run.
- Precondition at my start (os.time 1792351989, 19:33:09 UTC): Edit RenderStepped 25.7/s over 1.5 s, Edit viewport 1651x877 (limit 965 tall), no lock, no Dev* attribute.
- Every play session: Client RenderStepped 24.1-24.8/s, viewport 1651x877. At the end: Edit RenderStepped 26.3/s (20:05 UTC).
- Eleven play sessions, each under the lock "roblox-playtester <os.time()>", none over 5 minutes (shortest about 20 s, longest about 3 min), each stopped in the same batch as its last probe, every Dev attribute and the lock cleared in the next Edit call.
- `tools/device-view-v2.luau` was pasted unmodified every time, after a wait for the five screens. No compensation recipe. It printed "phone: viewport 1651x877, phone area 844x390 at (403,243) 1:1, FieldOfView 115.2, 14 GuiObjects moved into 5 holders, bubble hook yes".
- I did not move, front, resize or cover the window, ran no window or PrintWindow script, did not touch the Output panel or the display hold.

MANIFEST: 53 scripts (Script 1, LocalScript 2, ModuleScript 50), 10 remotes, 9 Map zones (unchanged), 10 world tags (unchanged), 4 hook attributes on each of the 4 units plus 2 on HudGui, 5 Balance.RowYield keys and 4 Content.Attributes keys, 6 ScreenGuis in StarterGui plus the 2 loading guis; part budget 827 (hard limit 1200)

Test 1. Game Structure:        PASS
   - Studio inventory against the repo mirror manifest at 5c17de9 (class, RunContext, Enabled, lines, bytes, djb2 of every script): 0 differences, 0 missing, 0 extra. 53 scripts, 1,295,681 bytes, 36,382 lines, djb2 sum 108,987,993,995 (the figure in the brief). Read at the start and again at the end after eleven sessions: identical. All 53 start with `--!strict`.
   - `git diff --quiet 5c17de9 HEAD -- src-mirror` exits 0 (HEAD is 5c17de9).
   - Remotes: 10 RemoteEvents in ReplicatedStorage.Remotes (counted again from the Server datamodel). No Dev*, SeasonClockOffset or RowYield attribute anywhere, no AgentHelpers, no DevPlayLock attribute or instance, at the start and at the end.
   - World, parts and tags were not touched by the diff and were not re-scanned (Map 827 in 182).
Test 2. Scripts Substance:     PASS
   - The diff from fc97449 changes ClientState (+7/-13), FairLife (+4/-4) and the manifest, nothing else. Added lines are comments plus the two-line `guiRect`.
   - No GetGuiInset or IgnoreGuiInset is left in any client script (counted: 0 in Client/, 0 in StarterPlayerScripts/).
   - `git diff --quiet e925dcb 5c17de9 -- src-mirror/ServerScriptService` exits 0: the server is byte-identical to e925dcb. No remote, handler, TextBox, loadstring, DataStore or ProcessReceipt in the diff.
Test 3. RemoteEvents:          PASS
   - 10 of 10, unchanged (no remote in either diff).
Test 4. World/Spatial/Path:    PASS
   - Not touched by the diff. Spawn Workspace.Map.Hub.SpawnLocation, joined at (-44, 4.64, -72) in play (all sessions).
   - Positions used and read back: Hub growers Fern (58,14), Theo (58,20), Mabel (58,26); Host stage home (42.3, 6.19, 8); HostCall stands on Podium.PodiumMark, head (42.5, 5.96, -12.0); Rosie's tend spot (102, 3.21, -165).
   - A collider band around x about 56, z -6 to 5.6 (the stage yard) ejected the character from (55.9, 4.2) to z 5.57 and collapsed the camera (kept as a record frame).
Test 5. UI Structure:          PASS
   - 0 TextBox in PlayerGui at runtime. Runtime ScreenGuis: ActionGui, Freecam (Roblox's own), HudGui, MomentGui, SatchelGui, SeasonGui, StallGui (LoadingGui and LoadingBackdrop gone after the programme).
   - Paths used by input: HudGui.BagButton (ImageButton), SatchelGui.Satchel.CloseButton (ImageButton), HudGui.GoalChip (TextButton).
Test 6. Tags/Config Wiring:    PASS
   - Balance.RowYield and Content.Attributes keys are wired (182). At boot the hooks exist as "" on all four units and on HudGui.
   - The 182 failure is gone: in the unmodified device view a live host bubble now sets GoalChip RowYield "Bubble", RowYieldSpeaker "Host", RowYieldUnits "GoalChip" within 0.04 s.
   - The new `guiRect` was also exercised in the plain layout (no device view) by the walker scan.
Test 7. Performance/Content:   PASS
   - Not touched by the diff; not re-scanned. The yield's per-frame work ran at 24-26 render steps a second under a four-footprint load with no visible hitch (not profiled).
Test 8. Server Boots Clean:    PASS
   - Boot chunk (Server, 5 s after the start, run twice): found ReplicatedStorage.Remotes (10 RemoteEvents), Shared.Config.Balance, Assets, Map, Map.Hub.SpawnLocation, Workspace.Runtime (4 children, made by Main) and ServerStorage.Templates. Missing: none. 1 player, character present, DataState "Ready", coins 2000 from the seed, no AgentHelpers.
   - Console read after 9 of the 11 sessions (the log resets at each play start, so the Rosie retake and the boot/scan session were not read separately): only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" plus the engine's 5 UIBlox "FoundationProvider not found" blocks. 0 game-script errors or warnings.
   - "Hud: a yield source failed" never appeared. None of `error`, `attempt to`, `is not a valid member`, `Requested module experienced an error`, `Infinite yield possible` or `Stack Begin` occurred. I used no Scriptable camera, so the 182 harness line is gone too.
   - Play stopped after every session. Edit state confirmed at the end.

THE CASES AND NEGATIVES (handoff 179 section 8), all in the unmodified device view

| Check | Result | Evidence |
|---|---|---|
| Case 1, arrival | PASS | Fresh profile, Thu 22 Oct 12:00, no input. At HostWelcome: GoalChip RowYield "Bubble" in 0.039 s (twice: 0.0385, 0.0387), RowYieldSpeaker "Host", RowYieldUnits "GoalChip", Face 0.8000 in 0.231 s (0.2307, 0.2327; limit 2 s). The whole line "Welcome to the fair! This patch is yours." reads under the faint chip (frame at +3.0 s). Hooks "" at 16.148 s and Face 0 at 16.499 s, 0.95 s after her footprint ended (15.55 s). |
| Case 1, 17-piece draw | PASS | Faint read at +0.25 s, all 17 chip pieces equal their authored values drawn by `1 - (1 - rest) x 0.2` (maxDev 2.4e-8); after the return all 17 are exactly their authored values again (maxDev 0). Table below. |
| Case 2, the call | PASS | HostCall (os.time 1792353090, tau 540). At the ViewMark (37, 4.9, -19), camera yaw 76.7 degrees, 20.1 studs from her head. Purse and GoalChip both RowYield "Bubble" / "Host", Face 0.8 in 0.199 s, RowYieldUnits "Purse,GoalChip"; 7 purse and 17 chip pieces at faint values (maxDev 1.2e-8 and 2.4e-8). The two-line call reads whole. |
| Case 3, a grower's tip (Rosie) | PASS | Halloween clock (1793277000), Rosie "Tend" at (102, 3.21, -165) (her round clock shifted to tau 265 with the client-local DevRoundOffset), 7.3 studs away, yaw 143 degrees. After 60 s E gave "Morning! My giant's drinking well today.": Purse and GoalChip RowYield "Card", RowYieldSpeaker "rosie", Face 0.8, no re-fade (the Badge-to-Card hand-over changed no Face). Her card, tail and "Rosie / Fair grower" show under the faint units. The same mechanics with Fern: "Shh, my pumpkins are napping. Hello!", Card/fern. |
| Case 4, the talk target's name (Fern) | PASS | Returning seed, Thu 22 Oct. At (69.5, 3.65, 14) facing west, Fern 11.5 studs: ActionGui Bubble Mode "Talk". Purse and GoalChip RowYield "Badge", RowYieldSpeaker "fern", Face 0.8, RowYieldUnits "Purse,GoalChip". Four tags were drawn over the row (mabel, theo, fern, Host) and RowYieldRects held only "Badge fern". My own computation of Fern's badge rect equals the game's footprint exactly (742,246,892,308). |
| (a) satchel open over a host line | PASS | Over the faint chip (Bubble/Host), Bag clicked at about +1.3 s: RowYieldUnits "" at 1.368 s, chip settles to 0 by 1.743 s, and stays "" with the Satchel visible for the next 2.4 s while RowYieldRects still read "Bubble Host 747,254,1060,315" (the footprint alive). CloseButton clicked: units "GoalChip", RowYield "Bubble", Face 0.8 again 0.3 s later (leave fit from 4.754 s). The Satchel was opened over an already-faint chip, not before the line. |
| (b) coins landing while the purse is faint | PASS (gain beat; not a weigh-in) | Purse faint (Badge/fern), 7 pieces at faint before. Player attribute Coins 2000 to 2700 set from a Server chunk. Purse Face 0.8 to 0 in 0.351 s (Quad Out fit), 0 through the count (coins text 2,057 to 2,700 in 0.94 s, "+700" shown to about 0.9 s), then back to 0.8 in 0.233 s starting at 0.935 s. 7 purse pieces at 0.8 again after the count (maxDev 1.2e-8). GainLabel untouched. The Weigh, Quick and Contest holder paths were not exercised live. |
| (c) a walker's tag under the row | PASS | A real walker: Bert, FolkState "Walk", 33.2 studs from the camera, his tag (phone px 319,76,469,138) over both Purse and GoalChip, Mode "" (no offer): 45 frames, 0 yielded, RowYieldUnits "" and RowYieldRects "". Also four standing growers' tags over the chip (phone px 378,69-528,131 for Fern and the others near it) with no offer: no yield. |
| (d) host more than 40 studs from the camera | PASS | Fresh profile, character at (72, 3.65, 14), camera 129.4 studs from the host's head (-48.5, 5.96, -51.0). LastLineKey "HostWelcome" at 7.2 s. For the next 5 s (14 samples): RowYieldUnits "", RowYieldRects "", chip Face 0. Control: Case 1 (the same line, 33 studs, yields). |
| (e) tap on the faint chip | PASS (input path) | Over the faint chip, MCP click on HudGui.GoalChip: Activated count 1, MouseButton1Down 1, ButtonFeel's PressScale dipped 1 to 0.94, the chip stayed faint (Bubble/Host, 0.8). GoalPicker's effect (Trail to the goal) was not separately visible: Workspace.ClientFx.Trail Target already read "Workspace.Map.Patches.Patch1.Slot1" before and after (goalKind "FirstRibbon"). |
| Camera turn (Case 1 "or of a camera turn") | PASS | Right arrow held 1.6 s from +2.04 s (yaw 12 to -175). Hooks cleared at 3.590 s, 0.6 s after the footprint left the row (about 2.99 s, yaw about -86), Face 0 at 3.943 s, with the turn still finishing. |

The 17 chip pieces at faint (authored rest > drawn at 0.8 faint): DoneGlow 0.450>0.890, DoneGlow.Stroke 0>0.8, Shadow 0>0.8, Shadow.Stroke 0>0.8, Face 0>0.8, Face.Stroke 0>0.8, Icon.ImageTransparency 0>0.8, GoalLabel.TextTransparency 0>0.8, Progress 0.780>0.956, Progress.Fill 0>0.8, Progress.Ghost 0.450>0.890, Progress.Flag.Pole 0>0.8, Progress.Flag.Pennant 0>0.8, Pips.Pip1 0>0.8, Pip2 0>0.8, Pip3 0>0.8, Pip4 0.780>0.956. The purse's 7: Shadow, Shadow.Stroke, Face, Face.Stroke, CoinIcon.ImageTransparency, CoinsLabel.TextTransparency, CoinsLabel.Outline: 0>0.8. These match handoff 179 section 4.2's table.

THE MOTION (recorded every render frame, about 25.6 fps)
- Leave, Case 1 (seconds after the line, Face): 0.034 0, 0.073 0.0311, 0.112 0.1212, 0.150 0.2732, 0.189 0.4841, 0.228 0.7578, 0.267 0.8000. Quad In over 0.2 s from 0.034.
- Hold: the footprint ended at 15.55 s; hooks cleared at 16.148 s (0.60 s).
- Settle: 16.187 0.6320, 16.226 0.4840, 16.265 0.3551, 16.304 0.2469, 16.342 0.1579, 16.381 0.0888, 16.420 0.0395, 16.459 0.0099, 16.499 0. Quad Out over 0.35 s from 16.148.
- Repeated: the Satchel-open settle (units "" at 1.368 s, Face 0 by 1.743 s), the leave after Close (from 4.754 s), the call's leave on both units in lockstep, the purse's beat settle and its return leave all fit the same tokens to within a frame.
- ReducedMotion: `GuiService.ReducedMotionEnabled` is read-only (error "Property is read only", as in 182). The at-once snap with the hold kept stays static-only (Hud.luau 273-295).

PHONE-PX CONVERSIONS: phone px = (x - 403, y + 58 - 243), from the device view's printed phone area (403, 243). GUI px are RowYieldRects.

| Footprint | GUI px | Phone px |
|---|---|---|
| Case 1 Bubble Host | 747,254,1060,315 | (344,69)-(657,130); the bubble drawn about x 361-641, y 98-128 |
| Case 2 Bubble Host (HostCall) | 741,265,1071,326 | (338,80)-(668,141); the bubble drawn about x 338-668, y 93-139 |
| Case 4 Badge fern | 742,246,892,308 (yaw -93.75) | (339,61)-(489,123) |
| Case 3 Card fern | 686,212,946,303 | (283,27)-(543,118) |
| Case 3 Badge fern (with it) | 741,246,891,308 | (338,61)-(488,123) |
| Case 3 Card rosie | 700,198,960,305 | (297,13)-(557,120) (one frame later 296,13,556,120) |
| Case 3 Badge rosie (with it) | 754,249,904,311 | (351,64)-(501,126) |
| Bert's tag (negative c) | 722,261,872,323 | (319,76)-(469,138) |

Units' true rects (phone px): GoalChip alone (287,64)-(557,114); with the purse showing GoalChip (370,64)-(640,114), Purse (204,64)-(360,114). These match handoff 179 section 7. Every drawn bubble lies inside its estimate (HostWelcome 281x30 in 313x61; HostCall 330x46 in 330x61), so the 330 and 258 constants need no change.

FRAMES (viewed with Read; crop-device.py --device phone --min-hits 12 --keep gave "844x390 from 842x392 at (404,242)" every time). Folder: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\182b-phone-frames\ (untracked; raw captures in raw\, 1651x877):
- case1-arrival-plus3s.png: Case 1, the faint chip under "Welcome to the fair! This patch is yours." at +3.0 s.
- case2-call.png: Case 2, the call over the faint purse ("2,000") and chip.
- case3-rosie-card.png: Case 3, Rosie's card and her tag under the faint units.
- case3-fern-card.png: the card mechanics with Fern.
- case4-fern-badge.png: Case 4, Fern's tag (and Theo's, Mabel's) partly under the faint row, "E SAY HELLO".
- Record frames, not evidence: case1-arrival-early-plus0.5s.png (the engine's bubble still fading in), case3-rosie-first-capture-no-card.png (taken before the card popped in), case4-fern-south-camera-collapsed.png (the camera pushed into the avatar's back by the collider band).
- To get a good bubble or card frame, capture at +2.5 to 3 s after the line or after E.

STATS:
- Parts: Map 827 / 827 (not re-scanned; unchanged since 182); hard limit 1200
- Scripts: 53 (Script 1, LocalScript 2, ModuleScript 50)
- Remotes: 10 found / 10 expected
- Zones: 9 (not re-scanned; unchanged)
- Tags: unchanged (no tag change in either diff); 6 FairNpc tagged models at runtime
- Sounds: not re-run   Emitters: not re-run   Bad asset ids: not re-run
- Console at boot: 0 errors, 0 game-script warnings
- Studio calls used: about 150

DEVIATIONS AND NOTES (all mine)
- Transports used, none in a way that changes the proof: client-side CFrame sets of my own character (the Fern, Rosie, call and walker positions), the client-local `DevRoundOffset` attribute on Workspace.ClientFx.People (Rosie's tau, the walker scan; it lives on a client-local instance and goes with the session), the Player `Coins` attribute set from a Server chunk (negative b), the Left/Right arrow keys for camera yaw (about 115 degrees a second), E, and MCP mouse clicks on the Bag, CloseButton and GoalChip. No Scriptable camera, no teleport past a door, no remote fired, no save, no publish.
- Captures: 8, one per message, each viewed. The Case 2 capture sat inside the call bubble's 15.5 s.
- First attempts that taught the rest: a Rosie capture before the card appeared; a south approach to Fern into the stage-yard colliders; a walker scan in the plain desktop layout (no overlap possible there, redone in the device view and found Bert).
- Handoff 179 sections 3.0 and 6 (R7) still state the inverted inset premise (the scripter noted it in 180b). That file is the experience-designer's; the code is now right. A documentation fix, no player impact.
- Not covered live: the Weigh, Quick and Contest purse holders, and ReducedMotion's snap (a read-only setting). A real weigh-in moves the camera to the stage and drops the footprint within the count, so it cannot be combined with a persistent faint purse; the gain beat itself is proven.
- END STATE: Studio in Edit. No Dev*, SeasonClockOffset or RowYield attribute anywhere, no DevPlayLock, no AgentHelpers, 53 scripts at the same sum, Edit renders 26.3/s. Nothing saved or published.

ISSUES FOUND: 0

WAITING ON AIDEN:
- None

VERDICT: PASS
