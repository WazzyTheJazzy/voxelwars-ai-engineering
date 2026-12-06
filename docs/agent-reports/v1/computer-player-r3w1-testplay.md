=== TEST REPORT ===
Cycle: VoxelWars Release 3 Wave 1, step 13a test play by real input
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); id unchanged after re-list
Report path: T-Interactive/games/voxelwars/reports/v1/computer-player-r3w1-testplay.md
Walkthrough: testplay-checklist.md (place 159 / 3258418676 per correction), steps A-H

Level completed: yes

GOAL VERIFICATION (decider steps A, C, D, F; all PASS)
- A PASS: recorder keys [6.582 W down processed=false],[6.647 W up],[6.715 W down processed=false] (0.133 s apart); stance [6.779 Sprint]; speed [6.779 20.8]; SW while held "Sprint 20.79999".
- C PASS (Duels, idle bot, Iron sword): hits [194.406 Bot_3 Sword mine=true crit=false]; stance Sprint -> [194.406 Walk] and speed 20.8 -> [194.406 16] in the same frame as the hit, no later Sprint row (checked to +8 s while W stayed held); SD while W held: sprinting=false, current "Walk", attribute "Walk", speed 16, sprintButton=false; SW "Walk 16". RP damage {attacker @player, victim @1, source melee, dealt 18}, no crit key.
- D PASS: RP damage {melee, crit=true, dealt 27} vs standing hit dealt 18 = 1.50x; recorder hits [259.869 Bot_3 Sword mine=true crit=true]; debris 6 rows at 259.869, all "DebrisPiece" Neon ffec96; AL after the crit HitCrit {"2D":1}; AL after the later standing hit (277.536, crit=false) has no HitCrit key and the recorder added 0 debris rows. DC read 0 pieces/0 sparks because the read landed over 0.7 s (piece life) after the crit; the recorder rows are the spark evidence.
- F PASS (BedWars, WoodSword):
  - F1: sprint hit stance [574.574 Sprint] -> [574.841 Walk] at the hit; bot x 6.34 -> -11.21 = 17.55 studs (12-19). Walking hit from the same spot: 6.34 -> -2.74 = 9.08 (6-11), 8.47 less than the sprint hit (min 4). Both RP damage rows melee, dealt 20, attacker @player.
  - F2: crit = Step D (same crit code path, Duels); not repeated in Bed Wars.
  - F3: RP damage {victim @player, source fall, t 123455.54, dealt 10}, no attacker key; recorder health 100 -> 90 (then regen 90, 91.02, 92.03). Pillar of 5 Wool placed by real right-clicks (root y 105.25 -> 120.25), walked off without a jump. The 15 (jump off) and 0 (3-block step-off) readings were not taken.
  - F4: RP deaths {victim @1, killer @player, cause void, t 123286.49} 1.2 s after the hit at 123285.29; @player kills 0 -> 1.

OTHER STEPS
- B PASS: Slash down (processed true), W down 18.248 / 18.513 both processed=true, Return down 18.983; no Sprint row; SW "Walk 16".
- E1 RECORDED: GO! title at 293.452. Space presses at 293.254, 293.653 (+0.2 after GO), 294.053, 294.386, 294.786, 295.186. A fall of 0.27 s (Freefall 293.552 -> Landed 293.819) and several 0.5 s jumps after GO; health rows none, RP damage empty. No fall-5 row and no 100 -> 95 health change. Standing release gave no fall row (PASS for that half). Result differs from the "expect 5" note in the checklist: nothing was dealt in my run.
- E2 PASS: before: inventory empty, Armor none. After one hold-E (0.7 s, real key, camera aimed at the chest, 3.3 studs): StoneSword x4 (4 slots), Wood x32, Armor 0.25. Server prompt Enabled=false after the open.
- E3 PASS: titles [468.428 CHESTS REFILLED / Every chest has new loot.] = t_go + 174.98 s. Refill line 0:00 -> 2:29 at 468.894, counting down. Second hold-E opened the chest again: inventory 5 StoneSword, Wood x64 (+32), Wood x24 (mined), Steak x7, IronAxe x1; chests log shows 2 opens. Second refill (t_go+325) not waited for.
- G PASS (Sky Wars tree Log by held left mouse, ~1.9 s hold): 8 pieces in flight at 1.0 s of hold; hold rows 22 "DebrisPiece" Wood 664e30; breaks [407.98 Break Log]; burst rows 10, all 664e30, in [t_b-0.05, t_b+0.25]; 0 pieces 5.9 s after the break. The one-line `Blocks.Log.Color` read was blocked by the permission classifier (a require), so the colour comes from the recorder against the checklist value 664e30.
- H RECORDED, partial: 1.1 gravity 115 Server and Client; 1.2 ReducedMotionEnabled false; standing jump Jumping 832.147 -> Landed 832.663 = 0.516 s (PASS band 0.50-0.60). One sprint jump at Podium_TopKills from RiverBed_N (floor top 201.10): overshot the podium and landed on Workspace.Map.LeaderboardRow.Hall.HallOfFame_Paving top 201.50, root (-21.1, 204.75, -131.9): a designed surface. Other targets (Locker, Crate, Shop, Upgrades, statues, roofs) NOT EXERCISED; the 196.2 control was not run. Static list of low collidable props (tops 202.9-205.5 against floor 201.1-201.5) for the world-builder: Counter_Tailor/Counter_Shop/Counter_Forge top 205.5, Plinth_Chest_Wood/Gem 205.0, Podium_* 204.5, ForgeHearth 204.1, Grindstone 204.3. All are within one 4.3 jump from the floor at any gravity, so gravity does not newly reach them.

MOVEMENT AUDIT (real input only)
- character_navigation: WORKS (used to reposition). One call to (28.5, 105.2, 1501.5) answered "Can not find a route".
- user_keyboard_input: WORKS (W double-tap, Space, E, Slash, Return, hotbar 2).
- user_mouse_input: WORKS (left/right clicks, held left mouse). mouseButtonDown needs explicit x/y on every call.
- AgentControl fallbacks: none.
- Camera: I bound a Scriptable camera (BindToRenderStep "W1Cam") so W runs along one axis; removed at the end. Characters can pass through bots, so a sprint hit was clicked mid-run or against the arena barrier.

ROUND BUDGET: about 60 tool rounds, over the 75 min box? no; time-boxed: no.

DEATHS: 2, both my own overshoot (held W through the island edge in Bed Wars; void; cause "void"), expected, not a game bug. Duels had 1 bot void death from an off-arena placement (my error).

ISSUES FOUND
#1 [LOW]: Sky Wars cage release gave no fall damage in this run (checklist expected 5 for a jump at release)
Location: Arena0_SkyWars island spawn (-1.5, 105.25, 1567.5)
Expected (checklist): build-movement #10 / critic #8 expect a jump at release to cost 5.
Actual: jumps at GO+0.2 and after produced no fall row and no health change. Behaviour is gentle, not harmful.
Impact: none on play; the "cage-release jump hurting" feel concern does not occur here.
Fix: none unless Aiden wants the 5 back (spec decision).

#2 [LOW]: Sky Wars chest prompt shows Enabled=true on the client right after the open while the server value is false
Location: Workspace.Arenas.Arena0_SkyWars.Blocks.Chest.ChestPrompt
Expected: Enabled false on both after the open. Actual: Server false; the client read true for 10+ s (client read at 352.3, 12 s after the open); the second open worked only after the refill.
Impact: possible cosmetic only (prompt still shows but the server ignores it). Not verified that the prompt displays.
Fix: luau-scripter, check that the client replicated value or whether a client script re-enables the prompt locally.

#3 [LOW]: Sky Wars chest rolls four to five StoneSwords
Location: Sky Wars chest loot, inventory after open 1: StoneSword x1 in 4 slots; after open 2: 5 slots of StoneSword.
Expected: one guaranteed sword plus mixed loot. Actual: 4 identical StoneSword slots.
Impact: feel (filler loot), no function bug.
Fix: luau-scripter / balance, check the loot table against the guarantee.

#4 [LOW]: checklist DC read cannot catch sparks in practice
Location: harness test method. The DC chunk always runs 0.7 s or more after the click because of tool latency; rely on the recorder rows. No game fault.

Console: clean (game errors none). The only errors are my own chunk mistakes (Arena0_Duels not found after the match closed, a readonly table edit, DevPlayLock lookup), plus the Assistant plugin version notice.
Screenshots: 1 taken, 0 timed out

WHAT FELT OFF (for Aiden)
- Knockback: sprint hit throws 17.55 studs, walking hit 9.08. Strong on a Bed Wars island of about 36 studs across (a 17-stud throw plus any follow-up leaves little edge); the void kill landed in 1.2 s. Not too weak.
- Crit: the jump-click timing is tight. The window is about 0.4-0.55 s after a jump at gravity 115 (a click at 0.25 s did not crit, one at 0.47 s did). With a 15 fps client, players will crit by accident or miss it often. The 6 neon sparks and the HitCrit sound did show.
- Fall damage: a 5-block drop takes 10 of 100 (10 percent). Feels mild.
- Cage release: nothing hurts (see #1).
- Debris: 8 pieces in flight while mining and a 10-piece burst; not busy.
- A double-tap W sprint triggers cleanly (0.064 s after the second press). Typing "ww" in chat does not sprint.
- Sprint ends on hit immediately (same frame): chaining sprint hits needs a new double-tap each time.

WAITING ON AIDEN: - None
AgentHelpers still installed: not checked (not used by this run)

PLAY SESSION STOPPED: yes (get_studio_state: Edit only)
