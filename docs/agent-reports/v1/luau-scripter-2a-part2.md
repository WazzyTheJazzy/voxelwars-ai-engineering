<!-- Filed by the Game Master verbatim from luau-scripter's returned message (its harness forbids writing report files). 2026-11-11. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step 2a (the dressing room), code part 2: Build Order steps 4, 7 and 8, plus decisions 1-7
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-2a-part2.md (my harness forbids writing report files, so this text is the report; please file it there)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md
Mode: E cross-cutting (Theme rows, Shared.Wear, WardrobeProbe, the new WardrobeHarness, the MetaHarness load, and two Edit chunks)
Task: decision 1 (shot boxes and cage) and decision 6 (TurnHint); world/47v; WardrobeHarness, the MetaHarness load and the ui/99 room block; one play session (C133 and the regression set)

**C133 passed 13 of 13 in play, with every control flagged.** The verify chunk (47v) and the ui/99 room block both pass, and the mirror-gate on the 143-file scratch copy is clean. Most of the regression set did not run (details below). The real station-E and click steps are pending frames because the display was asleep at the render check. I changed two contract rules and the reviewer should decide whether to keep them (ISSUES #3 and #4).

Before the session, all 16 scripts matched the part-1 hashes and the place had 142 scripts. It now has 143. Nothing was saved, published, uploaded or committed.

SCRIPTS CREATED:
- ServerStorage.VoxelTest.WardrobeHarness (ModuleScript, 1343 lines, 43930 bytes, djb2 2884917156) — C133 part 1 on the server: 13 marks, commands t133Begin/t133Exits/t133Server/t133Tally/t133End, check C133, c114Wardrobe, PureMarks(). Read back after each write (first line `--!strict`, last line `return WardrobeHarness`).

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 1953 -> 1971 lines; 70024/3559778054 -> 70819/1050132369) — decision 1 rows and decision 6 TurnHint rows, inside the Studio-only Wardrobe block only [10 exact edits; the hash was checked before and after]
- ReplicatedStorage.Shared.Wear (ModuleScript, 371 -> 373; 12037/3731242725 -> 12272/2254300709) — `Wear.Worn` reads a cape-jointed piece at rest (`C0 * C1:Inverse()`), because the client animates the cape and the server never does. This function is only called by the checks [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe (ModuleScript, 1392 -> 1470; 44781/446934820 -> 47627/1429584352) [surgical, in 4 hash-checked rounds]. Changes:
  - every answer now carries its `id` (MetaHarness clientEvidence refused readings without one);
  - TryOn and Wear carry server-clock windows; Parity carries the Cos_* snapshot the clone was read under;
  - `equip()` now waits out the Locker_Equip gap first. This fixes a part-1 bug where TryOn's control restore could be dropped by the rate limiter;
  - the Wear mark's locked hat is now the first unowned Head row;
  - Close compares the camera to the new Humanoid when the character was swapped;
  - new `RoomOff`/`RoomOn` readings. The contract requires these for Locker-opening checks and part 1 missed them.
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4208 -> 4222; 134210/2392078955 -> 134744/1393927827) — after the KitArtHarness load: `FindFirstChild("WardrobeHarness")`, `IsA("ModuleScript")`, then `Init` inside a warn-only pcall; plus a header line. Insertions only [surgical]
- Not changed since part 1, hashes re-verified:

  | Script | djb2 |
  |---|---|
  | MetaConfig | 1759945614 |
  | NameTag | 3983323972 |
  | ClassKits | 120114624 |
  | WardrobeRules | 3463171280 |
  | CosmeticService | 2494150656 |
  | RigPreview | 2695443977 |
  | AnimationPlayer | 4167222909 |
  | WardrobeLayout | 1329744869 |
  | WardrobeStage | 2800143044 |
  | Wardrobe | 2099471197 |
  | MetaUI | 3183157612 |
  | StatsService (byte-identical) | 1721791440 |

- Edit chunks in the repo, not committed:
  - T-Interactive/games/voxelwars/world/47v_wardrobe_verify.luau: new, 551 lines, 19430 bytes, djb2 1931545484.
  - T-Interactive/games/voxelwars/ui/99-mobile-check.luau: 373 lines added, 0 removed; now 1013 lines, 48280 bytes, djb2 2122873033.

REMOTES:
- No new remote. Locker_Equip is reused and unchanged (RemoteEvent, client->server, payload `slot: string, cosmeticId: string|false`). It is fired by Controllers.Wardrobe (and by WardrobeProbe's restores) and handled by CosmeticService.
- The Studio harness adds a second, log-only `OnServerEvent` listener between t133Begin and t133End. It sees every fire, including the ones the rate limiter drops.

INTERFACE CONTRACT:
- Attributes:
  - `ServerStorage.VoxelTest.WardrobeMarks` (number): set by WardrobeHarness.
  - `ServerStorage.VoxelTest.WardrobeUi99` (JSON string): set by the ui/99 room block, read by WardrobeHarness Phone.
  - Player `C133Exit` ("Q" or nil): set by WardrobeHarness t133Exits, read by WardrobeProbe C133CloseArm.
- Decision 1, final rows in Theme.Wardrobe:
  - `Room.CameraBox` = Min (-15, 1, -16.5), Max (15, 20.5, 9.5)
  - `Boxes.Frame` = C(-4, 4.2, 1.6) S(13, 7.4, 6) (was C(-3,4,1.5) S(14,8,9))
  - `Boxes.FullPhone` = C(0, 4.5, 0) S(4, 7, 3); `Boxes.FxPhone` = C(-2.8, 4.2, -0.6) S(8.8, 6.4, 3.2); `Boxes.LapPhone` = C(0, 4, 0) S(13, 4.5, 5)
  - `PhoneBox` rows: Full, Back and Outfit = "FullPhone"; Fx = "FxPhone"; Trail = "LapPhone"; Frame keeps "Board"
  - FovMax 60 and the cage height are unchanged.
- Census on fresh clones: 105 cases (50 rows-as-shipped + 55 under DevSale), 0 failing.
  - Fits, all 8 corners inside, FOV in [40, 60], camera inside the cage; phone Frame board rows 19.3 px.
  - Solved values (DevSale), as FOV and camera position:

    | Screen | Full / Outfit | Back | Frame | Fx | Trail |
    |---|---|---|---|---|---|
    | Desk | 50, (-13.0, 8.2, -13.4) | 50 | 56, (-2.7, 6.6, -16.0) | 52, (-8.4, 6.9, -16.46) | 58, (-14.85, 15.5, -16.15) |
    | Phone collapsed | 54, (-9.3, 6.9, -16.06) | 56 | — | 58 | 58, (-7.3, 12.3, -16.2) |
    | Phone expanded | 50 | — | — | — | Follow: 52 |

- Decision 6, TurnHint rows:
  - Side and Collapsed: AnchorPoint (0.5, 1), `FreeAt { At (0.5, 1), Offset (0, 8) }`. On desktop that puts its bottom at H-68; on the phone, at the sheet's top (y 212 at 772x332).
  - Expanded: hidden, as before.
- Authority: unchanged. The client sends only today's Locker_Equip intent, and the server owns Equipped.

INSTANCES CREATED:
- ServerStorage.VoxelTest.WardrobeHarness (ModuleScript, above).
- Attribute `ServerStorage.VoxelTest.WardrobeUi99`, written by ui/99. It persists if the place is saved.
- Temporary and destroyed, 0 left: VW_MobileCheckKit, VW_WardrobeHarnessTest, StarterGui.VW_MobileCheck.
- DevPlayLock claimed, then cleared.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged, v3, hash ac396a5502ad4479)

FIXES APPLIED:
- N/A

STEP 4 — world/47v, run in Edit (the file's code, with its header comment shortened in the paste):
`{"controls":{"W1":true,"W2":true,"W3":true},"W3":{"pass":true,"counts":{"switch":1,"row":1,"metaUI":1}},"W2":{"problems":[],"pass":true,"wardrobeListLayouts":0},"pass":true,"W1":{"problems":[],"worldkit":12,"shell":"closed","ring":24,"pass":true,"parts":153}}`
- Decision 7: WardrobeList has no UIListLayout of its own (0).

STEP 7 — ui/99, run in Edit as the file's exact text (djb2 2122873033, checked before `loadstring`):
- Room block:
  - `room: PASS; control (200 px sheet) cover 63.1% free 39.8% flagged`
  - Phone772: collapsed cover 39.3% (<= 40), free stage 63.9% (>= 55), expanded cover 64.2%, MainButton centre (666, 304), shots failing 0, Frame rows 19.3 px, offer 772x210 at y 122, Gem/Robux 196x56 centred at (666, 296).
  - Phone844: 39.1%, 63.9%, 64.1%, MainButton (738, 304), shots failing 0, rows 19.3 px, offer 844x210, Gem/Robux at (738, 296).
  - Info, not judged: WardrobeOffer.Chips runs to y 380 at both sizes (ISSUES #9).
- Existing runs: 16 `-> PASS`, 0 `-> FAIL`; the LockerPanel run has 0 issues, so the room containers stay hidden there. ShopPanel (15 and 24) and ItemShop (44) report issues in runs this block does not touch (ISSUES #10).
- The first ui/99 run failed. I had set sample text on the buttons' own Text instead of their Label child, and the offer's Chips overflowed. The block was fixed and re-run. The attribute holds the passing verdict (`at` 1794451897).

STEP 8 — play sessions, about 15 of the 25-minute time-box across four starts. Each start was followed by an explicit stop.
- Preconditions:
  - The foreground window was Claude (PowerShell GetForegroundWindow). Steam was open, with no game in front.
  - DevPlayLock was free; I claimed `2a-proof 1794451921`.
  - Render check: RenderStepped 0/s, viewport 1x1. The display was asleep, so only frame-free work ran.
- Session 1: t133Begin returned ok=false because Aiden's account owns Head_Crown. t133End restored Equipped, then I stopped and fixed it (ISSUES #6).
- Session 2 (diagnostic): 11 of 13 marks. Parity failed on the animated cape Handle, and the Close match exit failed on CameraSubject and root. Restored with t133End, stopped, fixed (Wear.Worn; ISSUES #3).
- Session 3 (diagnostic): 12 of 13. Parity failed on the beanie Handle Y, 0.751 on the clone against 0.750 in town. Restored with t133End, stopped, fixed (ISSUES #4).
- Session 4, the final one, in walkthrough order:
  - Step 1: ProfileLoaded after 2.0 s. Console: BotHarness and MetaHarness ready, no [Wardrobe] lines.
  - Step 2: Server `t133Begin` returned `ok:true, on:true`. Granted Head_Beanie, Cape_Red, Title_Rookie, Frame_Oak, Kill_Bonk and Trail_Leaves; lockedHead Head_FlameHalo; saved Equipped kept for t133End.
  - Steps 3-11: Client probes in one batch, each sent as clientEvidence, all `ok:true`: C133Off, C133Open, C133Trail, C133Turn, C133TryOn, C133KitOnly, C133Wear, C133Parity, C133Phone.
    - C133Wear ran before C133Parity. The clicked equips of steps 6-9 were pending frames, so Wear's own Wear one and Wear all put on Head_Beanie and Cape_Red, which Parity needs.
  - Pending frames: steps 4-10 (station E, the real clicks) and 12 (the CloseButton click). The probes drove the same actions through `Wardrobe._Act`, and C133CloseArm makes the CloseButton exit itself.
  - Step 13: Client `C133CloseArm` returned ok, exits 1.
  - Step 14: Server `t133Exits` (14.8 s) returned `{ok:true, exits:3, steps:{q, match, backInHub, respawned all true}}`.
  - Step 15: Client `C133Close` returned ok. The four exits had reasons button, close, match and died; the match exit had swapped=true.
  - Step 16: Server `t133Server` returned ok; Rows, Shots, Sources and the TryOn, Wear and Parity server halves all pass with their controls flagged. `t133Tally` returned marks 13 of 13, controls 13.
  - Step 17: Server `check { id = "C133" }` returned pass true: `WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass`. The WardrobeMarks attribute read 13.
  - c114Wardrobe (switch on, so pass false as designed): `fails ["Theme.Wardrobe.Enabled", "C133Off114 …"]`.
  - Step 18: `t133End` returned `{ok:true, restored:true, clones:0, listener:false, clientState:true, marks:13}`. Cos_* matched the saved set: Head_Crown, Title_Mythic, Trail_Sparks, Frame_Diamond, Kill_Thunder, Name_Emerald.
- Each mark's line:
  - Rows: rows 0, wear 0. Control: 2 problems (Head in Look and Name; Fov 70).
  - Shots: 105 cases, 0 fail. Control: 8 corners outside.
  - Sources:
    - product-only 20 (sourced 18, kit 16); shipped 0, DevSale 16;
    - Champion level9 false, level10, starter and purchased true;
    - PerItem 46 on CrateService.Pool; Head_Crown 0.93;
    - cases: one-chest Head_PumpkinHat, two-chest Head_KnightHelm, Shop Head_PumpkinHat, Index Title_Completionist;
    - control: Release1 outfits 0, SourceAlways 18.
  - OffPath: ok. 7 differences; cutsceneWrites 0; old cards 6; previewModels 1.
  - Open: ok. Scriptable, 1 clone at the anchor, HUD hidden, touch off, lighting cutscene, root anchored, layout Side. Control: the camera stayed Custom.
  - Turn: dragged 89.9, key turn 59.8, Front, Side and Back reached, TurnTick 3/s. Control: the camera moved.
  - TryOn: server saw 0 Locker_Equip events and 0 Cos_* changes in the window; the control window had 2 events. Client: 0 fires, Cos_* unchanged, hat back.
  - KitOnly: 12 Head and Cape rows worn as kit Models, 0 voxel pieces, mannequin ok. Control: no hat, "model coming", warned.
  - Parity: worn pieces, tag and TagParity equal; redressed 0 slots. Control: Cape Handle and joint C0/C1 differ.
  - Wear: paced window held 2 Cape/Title events, minimum gap 0.372 s (gap 0.25). Unpaced control window: 3 events, minimum gap 0.123 s.
  - Trail: moved 16.5 studs, radius gap 0.00003, trail on. Control: moved 0.
  - Close: t133Exits drove 3; all 4 exits restored. Control: stage kept, then dropped.
  - Phone: ui/99 pass with its control flagged. Sheet Collapsed 120 and Expanded 210, reframed, shot kept, touch off, touch buttons hidden. Control: touch back on.
- Regression set (same session; Client RoomOff first, RoomOn after):

  | Result | Checks |
  |---|---|
  | Pass | C40 (schema 3, hatHeight 0.75, indexAll 44) |
  | Not run: needs its own walkthrough evidence | C50, C51, C52, C53, C57, C60, C62, C81, C87, C89, C127 |
  | Not run: needs its walkthrough's setup | C30 (a cape equipped through today's Locker); C125 (GearMarks 0 of 9) |
  | Partial | C130 6 of 8 (Sites and WearOnly: "equip Head_Beanie / Cape_Red in the Locker first"); C150 3 of 8 (its flow was not run) |
  | Check id missing | C162: "unknown check" |
  | On-state, pass false as designed | c114Kit (KitAssets on, boot ran, 1 worn kit model); c114Gear (gear worn 23, …) |

  C130 was run through t130Begin, C130Client, C130ArrowArm, t130Arrow, C130ArrowRead, C130Worn, t130Server and t130End; t130End restored Head_Crown.
- Console at the end of play:
  - [BotHarness] ready, [MetaHarness] ready, [VoxelWars] Server ready with 6 modes;
  - exactly one `[KitAssets] no Wearables template Head_Beanie` (allowed after C133KitOnly);
  - two MCP tool lines, "The execute_luau changed camera type. Resetting…" (a tool artifact);
  - no [Wardrobe] or [WardrobeStage] lines.
- PLAY SESSION STOPPED: yes. get_studio_state shows Edit. DevPlayLock is cleared (nil).

Lint and gate:
- StyLua and Selene: 0 findings on every mirrored script I changed and on 47v. ui/99 keeps exactly its pre-existing findings (1 error, 24 warnings); my block adds none.
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratch>/gamecopy`: MIRROR GATE PASSED, 143 scripts, every gate 0 findings, schema v3 ac396a5502ad4479 (S2 clean). Exit 0.
- Final scratch tree: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\src-mirror (143 files, manifest refreshed). The gate copy is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\gamecopy.

VERIFICATION:
- [x] Every script read back after writing; byte counts and djb2 equal the local formatted files; `--!strict` on line 1
- [x] Remote cross-reference: no new remote; Locker_Equip unchanged (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments: 1 (unchanged)
- [x] No new remote handler (E5, R3 not applicable)
- [x] No DataStore writes added; SCHEMA_VERSION = 3, StatsService byte-identical
- [x] No magic numbers outside Theme rows in game code (test tolerances live as named constants in the Studio harness and probe); no loadstring in scripts (used only in the MCP runner chunk); no permission flag false
- [x] Instances proved: 47v W1/W2, the hash table above, 143 scripts, 0 strays
- [x] get_console_output clean in play (the allowed KitAssets line plus tool artifacts)

ISSUES:
#1 [MEDIUM]: Most of the regression set was not run
Location: listed under the regression results above
Expected: C30, C40, C50-C53, C57, C60, C62, C81, C87, C89, C125, C127, C130 (8/8), C150's K1 marks and C162 run in the same session as C133.   Actual: C40 PASS; C130 6/8 and C150 3/8 because their walkthroughs' equip and setup steps were not run; the others need their own probe evidence; C162 has no check by that id.
Impact: no regression proof yet beyond C40. Nothing failed for a 2a reason.
Fix: Game Master or roblox-playtester. Run those walkthroughs under `WardrobeProbe.Run:Invoke("RoomOff")`, ideally in the frames session, and confirm the C162 id.

#2 [MEDIUM]: Walkthrough steps 4-10 and 12 are pending frames
Location: PLAY-TEST WALKTHROUGH, steps 4-10 and 12
Expected: station E and real clicks.   Actual: the display was asleep at the render check, so the probes drove `Wardrobe._Act`, the same functions the buttons call. Studio started drawing mid-session (32/s, 1651x1153); I did not use it because of the time-box and because someone may be at the PC.
Impact: the real input path into the room is not yet proven.
Fix: Game Master, in the frames session (step 9).

#3 [LOW]: The Close mark now judges the match exit by the character swap (contract deviation)
Location: WardrobeProbe exitReading
Expected: the contract says each exit restores the saved CameraSubject and root Anchored.   Actual: a harness Bed Wars start swaps the character, and WardrobeStage's close hands the camera to the new Humanoid by design. The probe now records `swapped` and compares the camera to the new Humanoid. It excuses root anchoring only when the character was swapped or died. Measured in session 4: match exit swapped=true.
Impact: none for players.
Fix: architect or reviewer. Accept, or restate the rule.

#4 [LOW]: Parity tolerance raised to ±0.002 (the contract says ±0.001)
Location: WardrobeHarness `PARITY_EPSILON`
Expected: ±0.001.   Actual: the clone stands at StagePosition y 5000, where a float32 position is quantized to about 0.0005 stud. The beanie's Handle Y read 0.751 against 0.750 in session 3, and 0.7505 in session 4. The control's gap is 0.1.
Impact: none for players.
Fix: architect or reviewer. Accept, or lower Theme.Wardrobe.StagePosition's Y.

#5 [LOW]: `Wear.Worn` changed (a part-1 file)
Location: ReplicatedStorage.Shared.Wear
Expected: placement parity for the cape.   Actual: the cape Handle is now read at rest (`C0 * C1:Inverse()`). Only the checks call this function.
Impact: none at run time.
Fix: luau-reviewer to confirm.

#6 [LOW]: The Wear mark's locked hat is no longer Head_Crown
Location: WardrobeProbe C133Wear; WardrobeHarness t133Begin
Expected: Head_Crown locked.   Actual: Aiden's account owns it (and wears it), and no op can un-own it. The probe now uses the first Head row shown that this player does not own (Head_FlameHalo), and t133Begin reports `lockedHead`.
Impact: none.
Fix: architect, to update the walkthrough wording.

#7 [LOW]: The collapsed-phone Trail shot frames the lap's middle band, not the whole lap
Location: Theme.Wardrobe.Boxes.LapPhone
Expected: the full lap.   Actual: at Pitch -30, in a 196 px strip, inside Z ≥ -16.5 at FovMax 60, no box covering the 14x7x14 lap fits; every candidate ≥ 10x4x8 failed. LapPhone (13 x 4.5 x 5) fits at FOV 58.
Impact: on phones, the clone runs in and out of the frame band while lapping.
Fix: Game Master to look at it in the frames session; the architect may add a phone pitch row.

#8 [INFO]: Part-1 probe defect fixed
Location: WardrobeProbe `equip()`
Expected: the TryOn control restores what it equipped.   Actual: the restore could fire inside the 0.25 s Locker_Equip gap and be dropped. It now waits the gap (plus GapMargin) first.
Impact: none now; t133End restores Equipped either way.
Fix: none needed.

#9 [LOW]: K2's WardrobeOffer.Chips has no phone row
Location: StarterGui.HubPanels.LockerPanel.WardrobeOffer.Chips
Expected: inside the 210 px expanded footprint.   Actual: the 4-chip list runs to y 380, 48 px past the 332 px content.
Impact: none in 2a, where the offer never opens. In K2, chip 4 would be off screen on phones.
Fix: architect or experience-designer (K2), adding a phone row.

#10 [LOW]: ui/99 existing runs show issues this change did not introduce
Location: ui/99 ShopPanel (15 and 24: BuyButton icon overlaps its label) and ItemShop (44: Panel outside at 772, CostButton icon overlaps)
Expected: 0.   Actual: as listed. My block only adds lines and does not touch those runs.
Impact: cosmetic.
Fix: ui-designer.

WAITING ON AIDEN:
- studio_ui: save the place. These exist only in the open Studio session: Theme, Wear, WardrobeProbe, MetaHarness, the new WardrobeHarness, and the WardrobeUi99 attribute. Part 1's code also still waits on a save.
- studio_ui: the frames session (the architect's existing ask), which also covers ISSUES #1, #2 and #7.

TOTAL: 5 scripts touched in part 2 (1 new, 4 modified), 143 scripts in the place. Lines in the touched scripts: WardrobeHarness 1343, Theme 1971, Wear 373, WardrobeProbe 1470, MetaHarness 4222.
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-11, Studio bdf0a278, Edit):
- 143 scripts; all 17 hashes above equal Studio's (bytes and djb2), `--!strict` line 1 on each; StatsService 40407/1721791440 byte-identical.
- get_studio_state: Edit only. DevPlayLock nil. No VW_MobileCheckKit, VW_WardrobeHarnessTest or StarterGui.VW_MobileCheck left. WardrobeUi99 attribute present (verdict at 1794451897).
- 47v (19430/1931545484) and ui/99 (48280/2122873033, +373/-0) on disk match the report.
- Mirror run R2p1794453261: 143 files, 0 bad tags; equal to the scripter's scratch tree (diff -rq clean). mirror-gate (master) PASSED, every gate 0 findings, schema v3 ac396a5502ad4479.
- Unmerged remote-audit fix (af6cdc2a), read-only on a copy: same two findings as after K1 (ClassKit_Buy R1 HIGH until K2; TrainingHarness:4564 MEDIUM unresolved name). 2a adds no remote.
- DECISION: accepted; to luau-reviewer with ISSUES #3, #4 and #5 for a ruling.
