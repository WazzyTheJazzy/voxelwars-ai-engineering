=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW cause 3, P-EMIT (D10), 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s11-leadproof.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (D7, D8, D10, D11)
Mode: diagnosis (P-EMIT, the proof that Emit ignores the graphics level). No Studio script written.
Task: run D10 in one play session in the hub, write the report, change nothing in Studio

LEAD PROOF: NOT TAKEN

VERDICT (D10's table, applied exactly):
- L10 was taken: 57 valid stills over 10.1 s at level 13. The A median is 6 and the B median is 10.
- L1 was not captured within 10 minutes of my "L10 done; ready for L1" message (sent 22:48:33Z).
  - Studio stayed in front at every check, and the level read 13, until 22:59:05Z.
  - Per the table's NOT TAKEN row, (b) waits and R2-S11-QUALITYTHIN stays open (MEDIUM).
- PASS was out of reach even with an L1 leg.
  - Its L10 clause needs A between 7 and 13, but A read 6: level 13 already thins the Rate control to 2.46 cards/s, about 13/21 of its Rate 4.
  - So no Studio session at the usual 13-14 can meet that clause as written (issue #1).
- What the data does show about the question itself:
  - Level 1 was reached once, from 22:47:46 to 22:47:54Z, before the message and with no stills.
  - In that window, B's Heartbeat driver kept emitting at 3.82 cards/s (Heartbeat 60/s, render 15/s), the same as its 3.82/s during the L10 burst.
  - So the driver runs at a low level. Whether the engine draws those Emit cards at level 1 is still unproven, because no frame was taken at level 1.

| Clause | Needed | Measured | Holds |
|---|---|---|---|
| L10 A median | 7-13 | 6 (57 frames; 46 frames read 6, 11 read 7) | no |
| L10 B median | 7-13 | 10 (57 frames; range 9-13) | yes |
| L1 A median <= 0.35 x A(L10) | <= 2.1 | no L1 frames | not taken |
| L1 B median >= 0.7 x B(L10) | >= 7 | no L1 frames | not taken |
| L1 reached within 10 min of the message | yes | no (level 13 from 22:48:32Z to 22:59:05Z) | NOT TAKEN |

SESSION (one play session in the hub, 22:43:40-22:59:30Z):
- Before play:
  - list_roblox_studios showed the same id, Edit only.
  - Foreground was "VoxelWars - Roblox Studio" (pid 34464).
  - No game had a visible window: RobloxPlayerBeta 17084, steam 58584 and EpicGamesLauncher 56008 all had window handle 0.
  - DevPlayLock was nil (the attribute, any child, and Workspace). No AgentHelpers.
  - 155 scripts, digest 1876576668.
  - CosFx_* 0 under Workspace, Terrain and the camera. LeadProof* 0.
  - Edit read 46/s render, 46/s Heartbeat, AutoFRMLevel 14.
  - Quality was Automatic for all three (read only).
- Claimed ServerStorage DevPlayLock "s11-leadproof 1795128204" (22:43:24Z) and started play.
  - Client: root (-4, 210.75, 76), facing -Z.
  - The hub wear is Head_Crown (3 CosmeticFx CosFx_Item holders), Cape_Phoenix and Trail_Emerald, with no Aura.
  - Assets.Fx.Cos had 34 templates. Level 3 at boot, 13 by install.
- Install (scratchpad s11-leadproof\lead-proof.client.luau, execute_luau Client, 22:44:23Z).
  - Two Attachments on HumanoidRootPart:
    - LeadProof_Rate at root * (-3, -3, -1);
    - LeadProof_Emit at root * (3, -3, -1).
  - Each holds a clone of Assets.Fx.Cos.Fx_Aura_Frost.Snow_2.Fx_Snow, set exactly to D10's table.
  - Template properties left as cloned: FacingCamera, texture rbxassetid://99375055300562, LightInfluence 0, Brightness 1, Shape Box.
  - A (LeadProof_SnowA): #FF00FF, Rate 4.
  - B (LeadProof_SnowB): #FFFF00, Rate 0, driven by a Heartbeat connection running D8's algorithm.
    - It uses `Carry = min(Carry + 4 * dt, MaxCarry 1)`, then Emit(1) and Carry -= 1 when Carry >= 1, with dt from os.clock.
    - Carry is set to MaxCarry when it goes live.
  - RenderStep binding LeadProofCam: Scriptable, from root * (0, 2, -14) looking at root * (0, 2, 0), FOV 70.
  - Sampler, every 0.25 s into a client buffer: unix ms, AutoFRMLevel, RenderStepped/s and Heartbeat/s over 1 s, viewport, B's cumulative emits, live flag.
  - Control: PlayerScripts.LeadProof_Cfg (Configuration) with the LeadProof_Api BindableFunction.
  - Emitters started disabled, for the background burst.
  - Property watchers saw no Rate change on either emitter and exactly one Enabled change on each (the go-live). No game code touched them.
- Background burst (emitters off), 22:44:39Z: 16 stills, level 13.
- Live at 22:45:49.811Z (A and B Enabled, B's driver on).
- L10 burst: 22:45:55.600-22:46:05.671Z (5.8 s after live), 57 stills over 10.1 s.
  - Every sample within 2 s before and after read level 13, render 44-45/s, Heartbeat 44-45/s, viewport 2554x1153.
  - The foreground was Studio before and after.
- 22:48:33Z: SendMessage to the Game Master: "L10 done; ready for L1".
- Foreground polls every 3-5 s until 22:59:00Z: Studio in front throughout, no game window at any check.
  - The level was also polled through execute_luau (22:52, 22:56) and is in the 0.25 s buffer: 13 throughout.
- 10 minutes ended at 22:58:33Z. Closed:
  - dumped the buffer (3312 samples, lossless run-length, to 22:59:05.7Z);
  - ran the removal chunk: api remove, 0 swept, LeadProof* left 0, camera Custom, FOV 70;
  - stopped play;
  - in Edit, cleared my lock and read it back nil.
- No game came to the front at any time. Studio never dropped (same studio_id before, during and after).

LEVEL LOG (client buffer, 0.25 s samples, 3312 dumped; runs.txt):

| UTC | Level | Render/s | Heartbeat/s | B emits | What |
|---|---|---|---|---|---|
| 22:44:23.6-22:45:49.7 | 13 | 37-45 | 37-45 | 0 | installed, emitters off; render 37-38 for about 1 s while the background burst ran |
| 22:45:49.8 | 13 | 45 | 45 | 1 | live; B's first card at once (Carry 1) |
| 22:45:55.6-22:46:05.7 | 13 | 44-45 | 44-45 | +38 (3.82/s) | L10 burst |
| 22:46:05.7-22:47:41.3 | 13 | 43-45 | 43-45 | 3.76/s | idle, counting L10 offline |
| 22:47:41.5-22:47:42.6 | 13 to 12 | 42 to 15 | 46 to 60 | | render fell (another window in front; no foreground check was running then) |
| 22:47:42.3-22:47:45.9 | 12 to 2 | 15 | 60 | | level stepped down about once every 0.3 s |
| 22:47:46.2-22:47:54.0 | 1 | 14-15 | 60 | +30 in 7.85 s (3.82/s) | level 1; no stills (before the ready message) |
| 22:47:54.3-22:47:55.1 | 1 | 16 to 39 | 56 to 44 | | render recovering |
| 22:47:55.3-22:47:58.3 | 2 | 45 | 45 | | level <= 2 for 12.6 s in all (22:47:45.6-22:47:58.3) |
| 22:47:58.5-22:48:32.0 | 3 to 12 | 40-45 | 40-45 | | the level climbs back about 1 step every 3.3 s |
| 22:48:32.1-22:59:05.7 | 13 | 42-45 | 42-45 | 3.75/s | after the message: Studio in front at every check, level never below 13 |

Not dumped: 83 samples from 22:59:05.7 to about 22:59:27Z, removed with the helper. The foreground checks at 22:58:54 and 22:58:59 showed Studio.

B'S EMIT RATE (to prove the driver ran at 4/s; D8's clamp at MaxCarry 1 drops the fractional carry, so it reads just under 4):
- L10 burst (level 13, Heartbeat 44-45/s): 3.82/s.
- Level-1 window (Heartbeat 60/s, render 15/s): 3.82/s.
- Whole level-13 live time: 3.76/s.
- Measured from the frames too: B's cards sit 1.031 studs apart, which at Speed 4 is 3.88/s, against the counter's 3.82/s.

COUNT (scratchpad s11-leadproof\count.py, python -I; connected components, 8-connected, >= 12 px; magenta R>=180 G<=90 B>=180, yellow R>=180 G>=180 B<=90; frames 1600x722 from the 2554x1153 viewport):
- Deviation 1, the halves: D10's camera faces the character, so the columns are on the other halves from the ones D10 names.
  - The client's WorldToViewportPoint projections:
    - A (character's left, x -3): image x 1467 of 2554, from y 893 (base) to 260 (top);
    - B: image x 1087.
  - So A draws on the image's RIGHT half and B on the LEFT.
  - The literal count (magenta left, yellow right) measures only the background (table below).
- Deviation 2, the background: the hub frame holds static magenta and yellow.
  - Magenta: the gem and Index HUD icons.
  - Yellow: the coin icon, the PLAY button, the VIP tag, the crown, the lamp, and the gold compass rose under the character's feet.
  - With the emitters off, the halves read magenta-right 2 and yellow-left 23.
- The verdict counts are therefore column bands ("roi"), and they read 0/0 on all 16 background frames:
  - a 60 px band round each column's projected x (A x 889-949, B x 650-710);
  - from y 132 to 589;
  - minus a static mask: pixels of that colour in >= 30% of the 16 background frames, grown by 2 px. That is 1826 px of compass-rose ring inside B's band and 0 inside A's.
- The literal and corrected halves are kept in counts-l10.json and stills.jsonl for the record.

| Leg | Frames | roi A median | roi B median | A row-profile | B row-profile | halves A (right) | halves B (left) | literal A (left) | literal B (right) |
|---|---|---|---|---|---|---|---|---|---|
| background, emitters off (level 13) | 16 | 0 | 0 | 0 | 0 | 2 | 23 | 3 | 17 |
| L10 (level 13, 44-45/s) | 57 | 6 | 10 | 6 | 10 | 8 | 29 | 3 | 16 |
| L1 | 0 | not taken | not taken | | | | | | |

Distributions at L10:
- roi A: 6 in 46 frames, 7 in 11.
- roi B: 9 x9, 10 x26, 11 x5, 12 x5, 13 x12. A count of 13 is a card split in two by the masked ring, which is why the row-profile, at 9-11, is also given.

Measured from card spacing:
- A's cards are 1.624 studs apart: 2.46 cards/s, which is 0.62 of Rate 4 at level 13.
- B's are 1.031 studs apart: 3.88/s.

PER-FRAME COUNTS, L10 (raw/l10/b-1795128<ms>.jpg). Each entry is ms-suffix: roiA roiB | profA profB | halvesA halvesB | literalA literalB.

355640: 7 10 | 7 9 | 9 30 | 3 15; 356053: 6 10 | 6 10 | 8 26 | 3 15; 356191: 6 10 | 6 10 | 8 28 | 3 18; 356494: 6 13 | 6 11 | 8 30 | 3 17; 356644: 7 9 | 7 9 | 9 27 | 3 18; 356828: 6 10 | 6 10 | 9 24 | 3 16; 356981: 6 10 | 6 9 | 8 29 | 3 16; 357118: 7 10 | 7 9 | 9 27 | 3 17; 357275: 6 10 | 6 10 | 8 29 | 3 15; 357413: 6 9 | 6 9 | 8 27 | 3 16; 357569: 6 13 | 6 10 | 8 32 | 3 13; 357708: 6 9 | 6 9 | 8 30 | 3 13; 357850: 6 12 | 6 11 | 8 28 | 3 13; 358005: 6 10 | 6 9 | 8 30 | 3 13; 358166: 6 10 | 6 9 | 8 28 | 3 13; 358323: 7 13 | 7 11 | 9 29 | 3 14; 358484: 6 9 | 6 9 | 8 29 | 3 14; 358658: 7 11 | 7 11 | 9 29 | 3 15; 358830: 6 10 | 6 10 | 9 28 | 3 17; 358996: 6 10 | 6 9 | 8 27 | 3 19; 359162: 6 12 | 6 10 | 8 26 | 3 16; 359323: 6 10 | 6 10 | 8 27 | 3 16; 359500: 7 9 | 7 9 | 9 25 | 3 17; 359768: 6 10 | 6 9 | 8 28 | 3 17; 359945: 7 13 | 7 10 | 9 27 | 3 15; 360102: 6 10 | 6 9 | 9 29 | 3 17; 360256: 6 10 | 6 10 | 8 29 | 3 16; 360411: 6 13 | 6 11 | 8 30 | 3 13; 360567: 6 10 | 6 9 | 8 27 | 3 14; 360731: 7 12 | 7 11 | 9 27 | 3 13; 360964: 6 12 | 6 10 | 8 29 | 3 14; 361144: 7 10 | 7 9 | 9 30 | 3 13; 361302: 6 10 | 6 10 | 8 29 | 3 15; 361485: 6 13 | 6 10 | 8 28 | 3 17; 361648: 6 10 | 6 9 | 8 28 | 3 16; 361813: 6 11 | 6 10 | 8 27 | 3 16; 361977: 6 13 | 6 10 | 8 27 | 3 18; 362163: 6 11 | 6 9 | 9 26 | 3 17; 362340: 7 10 | 7 10 | 9 26 | 3 17; 362506: 6 13 | 6 10 | 8 29 | 3 17; 362693: 6 10 | 6 9 | 8 29 | 3 16; 362878: 6 9 | 6 9 | 8 30 | 3 13; 363070: 6 13 | 6 10 | 8 30 | 3 13; 363223: 6 10 | 6 9 | 8 28 | 3 14; 363402: 6 9 | 6 9 | 9 29 | 3 13; 363583: 6 13 | 6 10 | 8 31 | 3 13; 363752: 6 10 | 6 9 | 8 29 | 3 13; 363906: 6 11 | 6 10 | 8 28 | 3 13; 364062: 6 13 | 6 11 | 8 29 | 3 15; 364223: 6 9 | 6 9 | 8 32 | 3 15; 364459: 6 9 | 6 9 | 8 30 | 3 15; 364621: 6 12 | 6 10 | 8 34 | 3 17; 364793: 7 10 | 7 9 | 9 29 | 3 17; 364947: 6 11 | 6 10 | 8 30 | 3 19; 365109: 6 13 | 6 11 | 8 32 | 3 19; 365265: 6 10 | 6 9 | 8 27 | 3 19; 365497: 6 10 | 6 9 | 9 27 | 3 21.

Background, emitters off (raw/bg-l10/b-1795128<ms>.jpg). Each entry is ms-suffix: roiA roiB | halvesA halvesB | literalA literalB.

279181: 0 0 | 2 22 | 3 18; 279597: 0 0 | 2 23 | 3 17; 279751: 0 0 | 2 21 | 3 17; 279907: 0 0 | 2 25 | 3 17; 280186: 0 0 | 2 26 | 3 13; 280367: 0 0 | 2 23 | 3 14; 280526: 0 0 | 2 23 | 3 13; 280681: 0 0 | 2 25 | 3 17; 280841: 0 0 | 2 24 | 3 20; 280999: 0 0 | 2 24 | 3 20; 281159: 0 0 | 2 20 | 3 17; 281322: 0 0 | 2 21 | 3 16; 281480: 0 0 | 2 19 | 3 17; 281762: 0 0 | 2 20 | 3 16; 281952: 0 0 | 2 20 | 3 15; 282149: 0 0 | 3 23 | 3 16.

STILL LOG (D11 fields; stills.jsonl, 73 lines):
- Fields per still: file, unixMs, level (the last sample at or before the still), levelAfter (the first sample at or after it), levelRange4s, renderPerSec, renderMin2s, heartbeatPerSec, viewport, quality, secSinceLiveChange, bEmitsCumulative, valid, label and the counts.
- L10: 57 of 57 valid. Level 13 before and after every still, render 44-45/s, viewport 2554x1153, 5.8-15.9 s after going live.
- Background: 16, labelled "background, emitters off".
- L1: none.
- Quality: QualityLevel, EditQualityLevel and SavedQualityLevel all Automatic. They were read in Edit before and after the session and never written.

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
- RenderStep binding LeadProofCam: unbound.
- ServerStorage DevPlayLock attribute "s11-leadproof 1795128204": claimed, cleared, read back nil.

ASSETS USED:
- None new. The Fx_Snow clone carries its template's texture rbxassetid://99375055300562, which is already in the place.

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  No script was written. Digest 155 / 1876576668 before the claim and after the stop.
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged (no money code touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = unchanged (no data code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2): no game code written. The helper's constants are D10's test values in a scratch chunk.
- [x] Instances proved: the removal chunk read LeadProof* left 0 on the client. Edit after the stop read LeadProof* 0 over game, and CosFx_ 0 under Workspace, Terrain and the camera.
- [x] get_console_output clean: no errors. It shows the usual BotHarness, MetaHarness and server-ready lines, two Assistant "plugin version changed" lines, and two Assistant camera-type resets from execute_luau (the binding re-held Scriptable).

END STATE (Edit, 22:59:47Z):
- list_roblox_studios showed the same id 0623995e-..., mode Edit, Edit datamodel only. IsRunning false.
- DevPlayLock was "s11-leadproof 1795128204" (mine), now nil. No DevPlayLock child. No AgentHelpers.
- scripts=155, digest=1876576668 (unchanged).
- LeadProof* 0 in the place. CosFx_ 0 under Workspace, Terrain and the camera.
- AutoFRMLevel 13. QualityLevel and EditQualityLevel Automatic (never written).
- Nothing saved or published. No script, Theme row or template changed.

ISSUES:
#1 [MEDIUM]: Level 13 already thins Rate emitters, so D10's L10 clause cannot pass and D11's "level 10 and above is unthinned" is false
Location: roblox-architect-s11-auradraw.md D10 (verdict table, L10 row) and D11 (validity rule, "Why 10")
Expected: at level >= 10, Rate 4 shows 10 cards (2.5 s x 4/s).
Actual: at level 13 (render 44-45/s) Rate 4 emits 2.46 cards/s (card spacing 1.624 studs, about 13/21 of the rate), so A reads 6-7 (median 6). B, driven by Emit, reads 10 at the same moment.
Impact:
- No Studio session at the usual level 13-14 can meet "A 7-13", so P-EMIT can never return PASS as written.
- Every "valid" look still at level 13-14 still under-shows Rate emitters by about a third.
- After Studio returns to the front, the level takes about 37 s to climb from 1 back to 13. A still taken in that time reads level 3-12.
Fix: architect — two amendments:
- Restate the L10 clause, for example: B 7-13, and A at its expected count for the read level (Rate x level / 21 x 2.5 = 6.2 at 13).
- Update D11's premise: level >= 10 is a floor, not an unthinned state. Add a 40 s settle after a window returns.

#2 [LOW]: D10's count halves are swapped against its camera, and whole halves are contaminated in the hub
Location: D10 "Count" (left half magenta, right half yellow)
Expected: A on the left, B on the right.
Actual:
- The camera at root * (0, 2, -14) faces the character, so A (x -3) projects to image x 1467 of 2554 (right) and B to 1087 (left).
- Background frames with the emitters off read magenta-left 3 and yellow-right 17: HUD icons, the PLAY button, the coin, the crown and the gold compass rose.
Impact: the literal count measures the background, not the columns.
Fix: architect — define the count as column bands round the projected x with a background-frame mask (as this run did, 0/0 on the background), or swap the halves and require an emitters-off background burst.

#3 [MEDIUM]: The L1 leg was not captured; R2-S11-QUALITYTHIN stays open
Location: P-EMIT L1 leg
Expected: level <= 2 within 10 minutes of "L10 done; ready for L1".
Actual: Studio stayed in front at level 13 from 22:48:32 to 22:59:05Z.
- The one level-1 window (22:47:46-22:47:54Z, <= 2 for 12.6 s) came before the message, while I was counting L10 offline, and no foreground poll was running.
- B's driver ran at 3.82/s through it.
Impact: (b) is not prepared. The question "does the engine draw Emit cards at level 1" is unanswered.
Fix: Game Master:
- After #1 is amended, rerun P-EMIT with the same scratch chunks.
- Start the foreground poll and the L1 burst trigger before L10 is reported, so a dip is captured whenever it comes.
- Ask Aiden for a non-game window in front once L10 is in hand.

WAITING ON AIDEN:
- None

FILES (scratchpad C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11-leadproof\):
- Chunks:
  - lead-proof.client.luau (install);
  - lead-proof-remove.client.luau (removal);
  - dump-rle.client.luau;
  - edit-claim.luau (preconditions and claim).
- Scripts:
  - count.py (python -I);
  - spacing.py;
  - stills.py;
  - crop.py.
- Tools (BOM kept): gamecheck.ps1, bcap.ps1, cap.ps1, poll.ps1.
- Data:
  - raw\bg-l10\ (16 stills) and raw\l10\ (57 stills);
  - counts-l10.json;
  - stills.jsonl (73);
  - runs.txt (the level log, 101 runs = 3312 samples);
  - legs.json, quality.json;
  - z-l10-b.jpg (a 2x crop of both columns at L10: 6 magenta, 10 yellow).

TOTAL: 0 scripts, 0 lines (diagnosis; nothing written in Studio)
READY FOR REVIEW
