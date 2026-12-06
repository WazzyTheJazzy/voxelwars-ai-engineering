=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 2b
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-notes2b.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: B targeted fixes
Task: the bow at rest, review #1 (T21), the mid-swing restart trace, Eat and Equip stills. Studio in Edit, nothing saved, committed or mirrored.

YOUR CALL, ONE DISPLAY DECISION: 09_bow was not the rest row. The bow drew when selected and stayed drawn until the shot, so the player never saw its rest, and changing the rest row alone would change nothing on screen.
- Now, in first person: a ready bow rests. A click shoots at once, as before. The hand gives a small shove (BowRelease, .3 s), comes in and draws while the bow reloads (Bow, 2.25 s), then eases back to rest (BowEase, .3 s). It is at rest .15 s before the 3 s cooldown ends, so a bow at rest can always shoot.
- This reads "drawn" as reloading and "lowered" as ready, the opposite of the third-person clip, which still holds drawn while ready. I don't know how that feels in the hand; Aiden should judge it.
- One row goes back to today's triggers with the new pose: Anim.Polish.ViewModel.BowHoldsDrawn = true. That row and its draw rate were not run on true.
- Switching away from a reloading bow and back shows it at rest while it still can't shoot. Read in code, display only.
- Timing, charge and arrow are untouched: Interact, CombatService and BowCooldown 3 are as they were. Third person is unchanged.

BOW, Kind Gun: one item, Gun ("Detective Bow"). Looked at by eye: its rest, draw at 50% and 100%, just after release, and the hotbar icon zoomed.
What I tuned and why:
- Your Tip and Facing, tried with each sign flipped (not your exact pair): limbs and arrow leaned about 45 deg in the bow's plane, because Tip runs along a blade's diagonal and the bow's art runs along its model's axes. So the row is now Head (-.15,.336,-.93), where the arrow's iron end points, and Limb (0,-.94,-.34), where the model's Y points.
- Not mirrored: the eye sees the model's +Z face, the one the icon shows (side +.56). Limb down makes it the icon's art rolled 180 deg on screen, which its top-and-bottom symmetry hides. The iron end points away and the fletching toward the eye.
- Fist (.99,-1.25,-2.2) and Shoulder (.99,-4,-1.4): the Tool row, a little higher than the Hold row's -1.36, to bring the fist closer under the bow. No forearm.
- Scale .58, up from .5, by eye against the other items. Offset (.22,1.02,-.75) places its centre at x/|z| .5, y/|z| -.2.
- Draw target: new, not today's. Today's drawn pose lay flat across the view, which was the complaint. Now the iron end is .04,-.06 from the crosshair, limbs 29 deg (your 25 limit is at rest), fist at the bottom edge, -.69.
Numbers, C81 at rest: limbs 20.0 deg, flat 56.2 deg, side .56, fist y -.57, widest .75 (screen .70 x 1.43 = 1.00), full draw iron end .04,-.06. Pose table: nearest .294, deepest .627 through rest, draw and release; wall contact .87.
Real shot, frame trace in a dry-run session on the same game hashes: rest; BowRelease worst .028 studs per frame; Bow worst .058; BowEase worst .035; back at rest +2.84 s; hidden 0, remade 0. No snap at any join.

REVIEW #1 (T21): the reviewer's replacement applied at Rewards:1409, plus a Studio-only control behind _TestApi.
Read first:
- missedRolls is module state (Rewards:113), and flushMissedRolls swaps it for a new table, so the insert always reaches the live one.
- WalletDisplay.Release clears awaitingOpen, counts to the truth if held, and does nothing if not. So an Open's freeze lets go at once.
- On the return, onModeChanged calls flushMissedRolls, then pumpHub. It plays as the medium banner, not the full reveal, as any missed roll does. It holds no wallet.
C86 fires the Roll on the real Meta_Result remote, with Mode set, after WalletDisplay.Freeze stands in for the Open press:
- Control, old path: reveal up, moment up, mouse freed, missed 0, wallet held: FAIL.
- Real: reveal false, moment down, guard off, missed 1, wallet not held; back in the hub missed 0, banner STARTER CAPE: PASS.
- Polish-off boot, read by hand: same remote, no reveal in the match, guard off, banner STARTER CAPE on the return.

RESTART MID-SWING: hand shown on every frame, no rebuild, in both traces.
- Plain swing, real click: worst .572 (its first frame); moves .572 .151 .074 .095 .132 .163 .180.
- Real clicks, 11 asked at .2 s apart: restarts came about .27 s apart (7 frames per swing at 26 fps), the same with a shorter wait between clicks. I take that as the tool's floor, not measured further. So each restart lands late in the swing. 72 frames, 49 in Swing, hidden 0, remade 0, worst .578.
- True .2 s gate, through CutsceneProbe SwingSpam (Interact._TestAction, the real local-action path, not a real click): a restart every 6 frames. 61 frames, 55 in Swing, hidden 0, remade 0, worst .30. A restart moves less than a first swing, because it starts part way home.

STILLS: T-Interactive/games/voxelwars/reports/v1/captures-polish-notes2/ — 3x_bow_rest, 3x_bow_draw_50, 3x_bow_draw_100, 3x_bow_after_release, 3x_eat, 3x_equip.
- Eat: the hand comes to the bottom middle and a lot of forearm shows, unlike every rest pose. It is brief, and I left it. Say if it should change.
- Equip at .07 s: the sword rising from the lower right, large for that moment.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (base e93c099; bytes djb2 now)
- ReplicatedStorage.Shared.Config (ModuleScript, 1232 -> 1238) — bow rows, BowHoldsDrawn [surgical] 44837 1290823965
- ReplicatedStorage.Shared.ViewModelClips (ModuleScript, 391 -> 439) — generated: Bow rekeyed, BowRelease and BowEase new; regenerating and formatting gives this file byte for byte [surgical] 12462 1790614344
- Controllers.ViewModel (ModuleScript, 606 -> 632) — Head and Limb rest, motionAfter, the bow's triggers [surgical] 20461 2969155215
- Controllers.Rewards (ModuleScript, 1689 -> 1702) — T21, on both Polish paths [surgical] 48611 1251392857
- Controllers.TrainingProbe (ModuleScript, 1216 -> 1358) — test probe [surgical] 43436 2686091728
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 3295 -> 3423) — C81 bow row, C86 [surgical] 112461 4102997061
All 94 scripts: Studio 3090527853 = tree 3090527853. Theme back at 39222 100712487. StyLua clean, Selene 0, scratch mirror-gate PASSED, all gates 0.

REMOTES:
- None

INTERFACE CONTRACT: N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no shape change)

FIXES APPLIED:
- #1 T21 [LOW] Controllers.Rewards — a Roll with Mode set waits in missedRolls and releases the wallet — VERIFIED: C86 with control, Polish-off read above.

VERIFICATION: one regression session on the final hashes, controls first, every chunk under 60 s.
- [x] C81 control, last round's sword and bow rows: limbs 79.5, flat 82.8, arrow points back, drawn arrow off at .31,-.56, sword fails too: FAIL. Real: PASS.
- [x] C83 control, MenuMouseOff: free 0/15: FAIL. Real: free 15/15, three real clicks landed: PASS.
- [x] C85 control, OldShowRule: hidden 5, remade 1, jump .474: FAIL. Real: hidden 0, remade 0, worst .180 on the way home: PASS.
- [x] C86 control as above: FAIL. Real: PASS.
- [x] Bow checks: C81; C65 (shoot=1, the server's shot); C56 (pins BowCooldown 3, clips=40); C60 (third-person Bow_Draw_New on the rig, combos=315). All PASS.
- [x] Reveal checks: C83, C86, C50 (samples=440), C51 (exits=8, 2D fallback), C62 (with C62Cutscene), C48 (big roll at 4.59 s, reveal 4.30 s). All PASS.
- [x] C41, C42: PASS.
- [x] Polish-off boot: console clean, Roll read above. Voxel3D-off boot: SkyWars starts, 6 chests VW_Chest with 0 textures, console clean.
- [x] Wallet, level, Xp and looks identical before and after: 37,604 gold, 2,260 gems, LV 3, Xp 745, Knight; Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_Crown Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin=Skin_Tan Cos_Title=Title_Starter. Not read in the Voxel3D-off boot, where the Training harness does not load.
- [x] Ends in Edit; no bridges, no C82TestWall.
- [x] Regression console: only test-caused lines (Chest_Wood hidden by the probe, the planned C51 error, the tool's camera-type reset).

RETRIES AND MISSES:
- Dry-run sessions before the regression tuned the bow and found one test bug: the banner sets its title in capitals, so C86's name check could never pass. Fixed before the regression.
- No check failed unexpectedly in the regression session.
- The SwingSpam trace ran in one extra session after the regression, on the same 94 hashes.
- Not run, on purpose: C27 and C28, which spend real gold through Crate_Open. The server's crate path is untouched; the change is in the client's handler.
- tools/anim/render_viewmodel_strip.py was not re-run, so the strip is not redrawn with the new bow clips.

ISSUES:
- None new. notes 2's #1 (the chest's old atlas cell) and #2 (the lock at 27 px) stand.

UNPROVEN:
- Whether the bow's reload draw reads right, and the match to Aiden's references: numbers and stills only, no human eye in play.
- BowHoldsDrawn = true was not run.
- T21's real race, a chest opened in the same packet as a match start: C86 fires the Roll a moment after Mode is set, on the same handler, with a stand-in for the Open press.
- Real clicks at a true .2 s: none landed that fast, so that trace is the local-action path.
- A real hardware mouse, a phone, a second client.

WAITING ON AIDEN:
- None

Repo files changed, uncommitted: tools/anim/make_viewmodel_clips.py, art/anim/ViewModelClips.luau, this report, the 3x stills. Commit, mirror and File > Save are yours.

TOTAL: 6 scripts changed, 64,236 lines in the tree
READY FOR REVIEW
