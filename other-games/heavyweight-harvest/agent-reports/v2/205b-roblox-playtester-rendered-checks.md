=== PLAYTEST REPORT ===

Cycle: giant-pumpkin v2, Drop 4.1.3 "The fair's people": the rendered checks (report 205b). I list the rendered items in place of Tests 1-8, as the brief allows.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697 asserted in every Edit chunk)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/205b-roblox-playtester-rendered-checks.md (I did not write it; the GM files this text)
Architecture: architecture-v2-drop5.md (GM decisions 40-51); reports/v2/199, 200, 201b, 202, 202b, 203, 204, 205; world/d413-91-folk-play-kit.luau
Task: run every rendered check that 205 marked NOT RUN and give each a verdict.
Foreman gate: not in this brief; carried from 205: PASS (MIRROR GATE PASSED, 53 scripts, 0 findings, mirror d8dcbd3). I read all 53 scripts before the first session and after every session: 1,341,926 bytes, djb2 sum 102,285,578,391, same as 205 each time.
Change scope: none. Read-only run; the only writes were the DevPlayLock, DevSeedJson, and my scratch (below), all cleared.

RESULT IN ONE LINE: 0 FAIL. 10 items PASS, 8 NOT RUN, 2 PARTIAL (the PARTIAL items are split into PASS and NOT RUN halves below). Studio's play viewport never drew (see DRAW STATE), so the NOT RUN items are exactly those that need a drawn frame or an aimed click. Everything that could be proved in logic, I proved.

DRAW STATE (read this first)
- Edit drew at the start: RenderStepped 20 in 1.5 s, viewport 1651 x 1153 (matches the GM's 14 in 1 s). One Edit capture (the stall end) worked then.
- Every play client, in all five sessions: RenderStepped 0 and PreRender 0 per second, Heartbeat 59-60, camera.ViewportSize 1 x 1 (read at t+11..15 s of each session, again at t+87 and t+142 in session 1).
- My first play capture (right after the first start) returned "Request timed out" after about 70 s inside that session's 5 minutes. I did not retry it in play: the client read RenderStepped 0, and a retry would hang the same way and break the 5-minute rule.
- From then on Edit also read 0 frames (about 10 reads over ~25 min, two 50-s polls). My Edit capture of Theo's face timed out too and left the Studio camera at (52.3, 6.6, 20); I restored it to its original (-8, 5.5, 4, Scriptable, FOV 70) and read it back equal at the end. I stopped capturing after that.
- No window-fronting, resizing, PrintWindow or computer-use was used; world/d4-93-front-studio.ps1 and the capture-burst kit were not touched.
- How the logic checks still ran: FairClient runs its frame steps from Heartbeat when RenderStepped stalls for 0.5 s (FairClient lines 57 and 374-384). So FairFolk, FairLife, FolkTalk and ActionBubble ran their per-frame bodies for about 17 minutes of play in total. This corrects 205's limitation, which said they never ran. Since nothing renders, I placed the camera by CFrame assignment near the people (the harness resets CameraType to Custom after each chunk; the CFrame stays); the game's tiers read that camera and went Near.

PLAY SESSIONS (all started and stopped by me; DevPlayLock "roblox-playtester <os.time>" set in Edit before each play and cleared in my next Edit call)
- S1 lock 1792633782: stopped about t+280 s. Probe, load phases, Marmalade, the real wave on all six rigs.
- S2 lock 1792634316: stopped about t+195 s. Rigs, collide, Say hello, templates, Halloween read.
- S3 lock 1792634571, DevSeedJson {"tutorialStep":5} (read back TutorialStep=6): about t+215 s. Board line, growers' row, restore timing.
- S4 lock 1792634923, same seed: about t+235 s. Line protection alone, Mabel (badged) line, Halloween hats.
- S5 lock 1792635334: about t+190 s. The Host's ground question.
Console read after every stop: 0 errors and 0 game-script warnings. Lines present: the designed "PlayerData: mode Memory" notice, 5 engine UIBlox "FoundationProvider not found" blocks, and the Assistant plugin's "execute_luau changed camera type" notes (from my camera chunks). No "FairClient: <step> step failed" line.

RENDERED ITEMS

R1. Kit chunk 1, the load read: NOT RUN for the question asked (when each hub rig draws after Done); the phase log was read.
  - Phases on the probe clock: Programme 0.00 s, Leaving 3.33 s, Done 6.34 s (Done at unix 1792633802.907, probe started 1792633796.563). FairClient LoadingMomentEnd "Done", ModulesStarted 27.
  - No frame drew, so the hitch log and ContentProvider queue log are empty and the fill-in table is not read. PrintWindow bursts are barred.

R2. Chunk 2a, six hub rigs: PASS.
  - Every rig: tag [FairNpc], D413 true, head UnionOperation, 17 BaseParts (board 16).
  - Idle lowest-foot median: Keeper +0.001, Fern +0.001, Theo +0.001, Mabel +0.001, board -0.001 (right foot +0.003..+0.004).
  - Walk track (913402848, speed 0.75), lowest foot over 3 s: Keeper, Fern, Theo, Mabel left -0.038 / right -0.009, median +0.004..+0.005; board -0.041 / -0.012, median +0.002. This equals 199's -0.036 / -0.009, so the 1.0-stud feet hold.
  - Host: the kit read +0.201 idle and 0.162..0.567 left because the Host stood at the patch-1 gate (greeting) with her feet on an invisible mark 0.2 above the soil; against that mark the walk minimum is -0.038 too. See issue #1.
  - Name tag anchor above the head/hat top: Host 0.28, Keeper 0.26, Fern 0.29, Theo 0.28, Mabel 0.32 (199: 0.28-0.31). The board has no tag, as designed.
  - Dress, preopen: BoaterHat, StrawHat, KnitHat, FlatCap, Beret: ShowWhen NotHalloween, Handle UnionOperation, CanCollide false, Plastic. Fairgoer4 has no accessory.

R3. Chunk 2b: collide PASS; Say hello offer state PASS; the press NOT RUN.
  - Collide, walking east from x 50: z 14 (Fern) blocked at x 57.33 (root y 4.64..6.26); z 20 (Theo) climbed over to x 68.41 (y to 8.74); z 26 (Mabel) climbed over to 68.41 (y to 8.79). The same as 199's known #64: Fern blocks, the others climb.
  - Offer: Fern, Theo, Mabel and board each showed TalkPrompt Enabled true, Style Custom, ActionText "Say hello", MaxActivationDistance 12, HoldDuration 0, on the root, with HelloFor fern / theo / mabel / board. TagHello for the badged three, HelloFloat for the badgeless board, never both. Exactly one UiTap on each new person's first show.
  - HelloDock reads "Edge" for every offer because the 1 x 1 viewport leaves no room to dock.
  - The press (InputHoldBegin/End) did nothing: no UiTap, no hook change, no track. A ProximityPrompt is not "shown" without a drawn viewport. The Wave that played on Theo in that window had no press effect and is most likely FairFolk's own notice wave.

R4. Chunk 2c, the real wave per arm part: PASS. The transport is the Wave track (507770239) played on each rig's Animator, because the press path does not work (R3). The track is the real asset. Gaps are voxel-box separation, negative = overlap, using the kit's boxes (I regenerated the boxes with tools/d413-pack-folk.mjs --kit and they equal the kit's embedded registry byte for byte).
  - Upper arm against the head, wave minimum: Hattie -0.081, Pip -0.081, Fern -0.079, Theo -0.081, Mabel -0.090, board -0.081. 203 predicted -0.17; measured about half. At rest the upper arms read +0.218 (left) / +0.237 (right) (203: +0.250). The right upper arm never overlaps (+0.134..+0.136 in the wave).
  - Waving forearm against the head +0.461..+0.473 (203: +0.39). Waving hand against the head +0.748..+0.765. Against the everyday cap: closest arm part Fern +0.562, Theo +0.814, Hattie +1.062, Pip +1.062, Mabel +1.245 (board has no cap). The hand and forearm clear the head and hat.

R5. Chunk 4, the template clones: PASS (camera placed near them, round time held at 300 s).
  - Rosie: Linger, Near; 17 BaseParts (16 unions); head 2 x 2 x 2.5; feet +0.006 (0.005..0.011); root 3.190 above the ground; badge anchor 0.27 above the hat top.
  - Bert: Near; head 2.5 x 2 x 2.5; feet +0.006; badge 0.27.
  - FolkParent: Mid; head 2 x 2 x 2.25; feet +0.005; no badge.
  - FolkChild: Mid; head 1.6 x 1.6 x 1.8 (0.8 of the parent's); feet +0.004; root 2.570 (PivotAboveFeet 2.57; 205's 0.016 note stands); no badge.

R6. Chunk 5, face glow at ClockTime 16.5: NOT RUN (capture hung). Partial evidence only: in the one Edit frame I got (R15), Pip's face, with the capped skin, reads clean at 16.5 with no halo. Theo's and Hattie's faces, the palest, are not seen.

R7. 202b #1, TagHello within 1 px for a walker: NOT RUN. The ActionGui area is 1 x 1 px, so every dock candidate fails the margin rule and the dock reads "Edge". The probe's pixel errors would be meaningless. For the re-run I computed the walkers in Edit with FolkRules on the 83 FolkMarks. Rosie walks west along z -41.5 at 5.00 studs/s in round time 18.4-31.4 s (x 43 to -22). Bert walks west 19.7-27.7 s, then east 33.7-38.7 s. Set ClientFx.People DevRoundOffset to place them.

R8. 202b #2, the board's own line, clear and silent return: PASS in logic (seed {"tutorialStep":5}, 60-s quiet start waited out). Monitor times in seconds:
  - Board (badgeless, HelloFloat). Standing behind him, outside the notice cone: 56.40 HelloFor=board, float shown, one UiTap. I stepped into the cone at 57.98. 58.43 LastLine=BoardHello, card on Fairgoer4. 58.45 hooks cleared, 58.66 float hidden (0.21 s leave). Float hidden for the whole 5.6 s line. 64.25 Say hello back for board, no UiTap since 56.40.
  - Mabel (badged, TagHello), same sequence, in S4. 154.78 TagHello for mabel, one UiTap. 158.86 LastLine=MabelTip1. 158.88 hooks cleared, 159.09 hidden (0.21 s). 164.88 back, no UiTap since 154.78.
  - The visual overlap of Say hello with the line is NOT RUN. By state, both holders are hidden for the whole line.

R9. Line protection (b), neighbours step aside for a FolkSay card: the mechanism PASSES; the geometry is NOT RUN. In a 1 x 1 viewport every rect meets every other, so which tags meet the card was not observed.
  - Line alone (S4; character 13.5 studs from the row, no offer): 60.86 Mabel's line starts. 60.88 Fern and Theo badges TagAside=true, Enabled=false (0.02 s). Mabel's own badge stays enabled.
  - Say hello target (S2/S3): Fern and Mabel step aside the moment Say hello shows for Theo. When Mabel's line started, her own badge was restored in 0.01 s while Fern stayed aside.
  - Restore: the card's leave tween never completes with RenderStepped at 0 (FolkTalk.close waits on Tween.Completed), so the card stays Enabled after its line and (b) stays on. I closed it by hand at 149.48. Fern's badge was back (TagAside nil, Enabled true) at 150.09: 0.61 s later, RowYield.HoldSeconds is 0.6.

R10. The Top dock: NOT RUN. It needs a drawn viewport and the row seen from about 30 studs.

R11. The world tap's silent return: NOT RUN. A click cannot be aimed into a 1 x 1 viewport. The silent-return mechanism (noteAnswered) is shown through the line path in R8; the tap, press and button paths are not.

R12. Marmalade moving: PASS (S1; character 9.1 studs from her neck, flat, bearing -49.5 degrees; 15.0 s, 901 frames).
  - Head yaw against her Body 0.00..49.47 degrees (clamp 60), changing on 172 frames.
  - Tail yaw -12.00..0.00 degrees (TailSwingDegrees 12, swinging away from her body), changing on 301 frames. Two flicks, 2.4 s each, at t 4.4 and 10.9 (rest 4.1 s, inside {4, 8}).
  - CatWatching flipped: true 3.2 s (already watching when sampling began), false 4.7 s, true 4.0 s (WatchSeconds 4), false 3.0+ s (LookAway {3, 6}).
  - Not sampled: the out-of-range return and the camera-beyond-60 rule.

R13. Halloween dressing, read in logic (dev clock 1793277000 via DevHooks, in play only): PASS. RS Dressing "halloween". Each of the six hub rigs wears only its CostumeHat (ShowWhen Halloween, Handle UnionOperation, CanCollide false, Plastic, tops 7.9-9.4, resting 0.07-0.56 into the head's bounding-box top). The four clones wear RosieCostumeHat, BertCostumeHat, FolkParentCostumeHat, FolkChildCostumeHat (CanCollide false; the child's top 6.954 over a head top 5.946). The everyday caps are gone. No game error followed the flip.

CAPTURES
R14. The growers' row with Say hello docked on a tag: NOT RUN.
R15. The seed stall end with Marmalade and Pip: PARTIAL. An Edit-time frame from (-27, 6.8, 5.5) toward (-40, 5.4, 2.6) was taken while Edit still drew: C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\tool-results\mcp-Roblox_Studio-blob-1792633110093-smadm6.jpg.
  - It shows Marmalade (orange tabby, white chest and paws, red collar) upright on the counter's end beside the goods, touching none of them. Pip stands behind the counter in the straw boater, painted face clean, the four seed cards in front.
  - It is a static Edit frame (no tags, no motion, HUD drawn by Studio). The play frame is NOT RUN.
R16. One Halloween dressing frame of the hub rigs: NOT RUN (the numbers are in R13).

STATS
- Parts: 847 / 900 (Hub 200 / 205), unchanged.
- Scripts: 53 (Script 1, LocalScript 2, ModuleScript 50), identical to the mirror's hash sum after every session.
- Tags: not re-counted (nothing changed). FairNpc read 6 on the rigs in R2.
- Console: 0 errors, 0 game warnings across 5 sessions.
- Studio calls used: about 85 (five play sessions; over the usual budget by design).

ISSUES FOUND: 1

#1 [LOW]: The Host's feet stand 0.2 stud above the ground at the seven FairLife marks (pre-existing, not 4.1.3)
Location: Workspace.Map.Patches.Patch1..6.Gate.HostMark and Workspace.Map.Hub.Podium.PodiumMark: Part, Transparency 1, CanQuery false, size 2 x 0.2 x 2, centre y 1.10, so top 1.200
Expected: the Host's soles on the visible floor (top 1.000), as at her stage home (sole 3.000 = StageDeck top)   Actual: FairLife.poseOn stands her pivot at mark top + lift (3.191), so her feet read 1.201 over soil and yard at 1.000. Measured at the patch-1 gate in S2 and S5; the old Host has the same lift (3.192 in both rigs) and the marks are untouched by this drop.
Impact: her shoes hover a fifth of a stud over the ground at the gates and the podium during her greet, the come-back stroll and the call; small, but visible up close.
Fix: world-builder - lower the seven marks 0.2 (centre y 0.90) or confirm the offset is intended. Not a Drop 4.1.3 blocker.

For the GM, how I could prove the rest later: the kit, K.board, K.row, K.walk, the frame monitor and the dock probe are in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\scratchpad\kit205b.luau (outside the repo; the K.mon ending differs slightly from the module I pasted). They need a drawn viewport.

DISCLOSURES
- A scratch ModuleScript ReplicatedStorage.D413Tmp.Kit (the kit plus drivers) and the ReplicatedStorage attribute D413Boxes (19,065 characters, the kit's chunk 0) existed in the open place from about 01:50 to 02:13 UTC on 22 Oct, five play sessions' worth. The place had 54 scripts in that window. Destroyed and cleared; the final count is 53 again.
- DevSeedJson was set before S3 and S4 and cleared after each. The dev clock was set in the play servers only and never in Edit.
- Three screen_capture calls: one worked, two timed out (above). The Studio camera was displaced once and restored.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Bring Studio to the front (not minimized, not behind other windows) and leave it there for about 10 minutes, so the playtester can re-run the eight NOT RUN items. In this run every play client read RenderStepped 0 and ViewportSize 1 x 1, and Edit stopped drawing after the first capture. The restore from the earlier ask did not hold.", "since": "2026-10-21" }

PLAY SESSION STOPPED: yes (get_studio_state read Edit). DevPlayLock cleared: yes (read back nil; ServerStorage children are Templates, SeasonParked, Drop5Stage, LayoutProof, D413Stage). No Dev* attribute or instance anywhere (full scan of attributes and names), no scratch, no AgentHelpers, _G empty. Dressing preopen again: Edit's RS has no Dressing or SeasonState attribute and SeasonParked holds its 14 pieces. All six SeasonParked CostumeHat Handles read CanCollide false (no dress pass ran in Edit). Map 847, Hub 200, Workspace children Map, Terrain, Camera. Edit camera restored.
VERDICT: PASS
