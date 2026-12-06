=== PLAYTEST REPORT ===

Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v686 = Drop 4.1.3), Drop 4.1.4 "Marmalade's rounds", the rendered run (report 213b). Items are listed in place of Tests 1-8, as the brief allows.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697; every Edit chunk that wrote began with the place assert; the play-session chunks, including the server's DevHooks call, did not)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/213b-roblox-playtester-cat-rendered.md (I did not write it; the GM files this text)
Architecture: reports/v2/213 (the structural run and its RENDERED LIST), 209b, 210, 210b, 211, 212, 212b, 205c; architecture-v2-drop5.md GM decisions 55-64
Task: run 213's rendered list now that Studio draws, and take the board's pictures. Nothing 213 passed was re-run.
Foreman gate: not in this brief; carried from 213: PASS (55 scripts, mirror 2748546, gate-d414-fix1.json). I re-read the place after each session: 55 scripts, djb2 sum 118,879,002,620 (the mirror's sum), Workspace BaseParts 845.
Change scope: none. Read-only. The only writes were ServerStorage DevPlayLock and DevSeedJson, and Studio-only dev hooks in play; all cleared (see DISCLOSURES).

RESULT IN ONE LINE: items 1, 2, 3, 4, 6, 7 PASS; item 5 judged (reads only in a close low camera, LOW, designer's call); item 8 NOT RUN (a script cannot set ReducedMotion; branch read only). 0 CRITICAL, 0 HIGH, 0 MEDIUM. 2 LOW (1 new, 1 carried). Console 0 errors, 0 game warnings in 3 play sessions. 10 pictures, 10 images returned.

DRAW STATE (checked first, and after every play start)
- Edit at the start (12:55 UTC): RenderStepped 26 in 1 s, Heartbeat 25, ViewportSize 1651 x 1153. Edit at the end (after session 3): 27 in 1 s.
- Play client, read in each session: S1 (about 20 s after the start) RenderStepped 26 / Heartbeat 25 in 1 s, 1651 x 1153. S2: my first read, a chunk that did not yield, gave ViewportSize 1 x 1 and RenderStepped 0 (nothing can count inside a non-yielding chunk; the viewport had not sized yet); the re-measure about 48 s after the start read 26 / 25 and 1651 x 1153. S3 (about 30 s in) 26 / 25 and 1651 x 1153. My first Client call came later than "t+10 s" each time (call round trip); none of the three failed.
- Captures: 10 screen_capture calls, 10 images, none timed out, none retried. 1 is a discard (capture 4); capture 3 is off its planned framing but usable.

PLAY SESSIONS (lock "roblox-playtester <os.time>" set in Edit before each, cleared in the next Edit call; DevPlayLock read nil before each set; no other agent's lock appeared)
- S1: lock 1792674090, DevSeedJson {"tutorialStep":5}. About 4.7 min of play. Items 1 (the lantern + pet outing), 2, 3, 4, and the first 4 captures. Lock cleared 1792674464 (held 6.2 min: I used the gap after the stop to plan).
- S2: lock 1792674509, same seed. About 4.2 min. Pictures, #112, #113, the heart/plate geometry, the Halloween flip. Cleared 1792674796.
- S3: lock 1792674910, same seed. About 3.4 min. #110 (3 presses), the plain wash round, ReducedMotion read. Cleared 1792675123.
- Each stopped with start_stop_play false; get_studio_state read Edit after S3 (and the Edit reads after S1 and S2 ran in Edit).

HOW I MEASURED (what is mine, so you can judge it)
- Harness: a Client chunk in each session kept in _G (gone with the session): CatRules required in my own VM (pure functions) to find a cycle n and the outing's startsAt for a forced round; Studio-only DevCatForce and DevCatOffset on Workspace.ClientFx.Cat to bring the outing on; a RenderStep sampler (priority after the game's steps) logging every change of CatTier, CatState/CatAct, CatWatching, KeeperPet, Eyes.UsePartColor, each CatHeart anchor's Enabled / StudsOffsetWorldSpace.Y / Heart.GroupTransparency / PopScale.Scale per frame, the pooled spot Sounds playing id 9113849445, and the DirtPuff Attachments' positions.
- "Pin": a Heartbeat loop holding DevCatOffset so the cat stands at one moment of the outing (for pictures); "loop": the same, replaying tau 20.75-24.55 (Pip's stroke) so a heart is up most of the time. Events fire only on crossings, so a pin or a loop starts nothing it should not.
- The Assistant plugin resets a Scriptable camera to Custom after every execute_luau ("The execute_luau changed camera type" in the console). My first two pictures of S1 (3 and 4) came out from the player's own camera because of it; from S2 on a RenderStep bound after the Camera priority holds the pose every frame. (Worth a line in luau-notes.)
- K.geo: 205c's source is not in the repo (205c says so), so I rebuilt it from 205c's description and calibrated it against the game's own docking (below). It is mine, not 205c's code.
- The avatar was placed with PivotTo (a transport). The three presses of item 6 are real E presses through user_keyboard_input (each stamped by UserInputService.InputBegan with gameProcessed true).

ITEMS

1. CatTier "Near" with the player's own camera at the counter, and a whole outing watched: PASS
 - S1: avatar at the CustomerMark (-35, 4.64, 0) facing -x; the player's own Custom camera (default zoom), its look vector set once toward the stall, read at (-22.78, 8.34, -1.47) FOV 70. CatTier "Near" from the first sampled frame to the end of the run: no flip logged. CatWatching true on his seat from that first frame (the avatar is 6.4 studs from CAT_SEAT).
 - Lantern + pet, whole outing (n 23902323, startsAt 34.303, duration 27.006, landedAt 18.270; times are seconds from the Rise frame, then CatRules' time): Rise 0.00; HopDown 0.35 (0.36); bell 1.29 (landing 1.320, floor); Walk 1.44 (1.48); Sniff 3.08 (3.10); Rub 4.63 (4.66); Walk 6.46 (6.50); Look 9.42 (9.44); Walk 14.40 (14.42); HopUp 17.01 (17.02); bell 18.10 (landing 18.120, counter); Loaf 18.26 (18.28). Pip: Going 18.45, Stroking 20.63, Back 24.64, KeeperPet "" 26.82 (home 26.84); eyes shut 20.98 (21.006) to 24.29 (24.306); hearts at 20.98 / 22.07 / 23.20 (strokes 21.006 / 22.106 / 23.206); Stretch 24.99 (25.02); Settle 26.36 (26.36); Seat 26.98 (27.02). Every transition within 0.04 s (one frame is 0.038 s) of CatRules; a constant 0.03-0.04 s lead from my Rise reference.
 - Plain round (S3): wash, CatPet false, same avatar and own camera. CatTier Near from the first frame to the last. Rise 3.02, HopDown 3.37, bell 4.35, Walk 4.50, Wash 5.67, Walk 11.67, HopUp 12.68, bell 13.77, Settle 13.92, Seat 14.74, for an outing started at +3.0 (CatRules: Rise 3.00, HopDown 3.36, Walk 4.48, Wash 5.68, Walk 11.64, HopUp 12.66, Settle 13.92, Seat 14.74). KeeperPet "" the whole round: Pip did not move.
 - Pictures: 1, 2 (own camera), 5, 6, 7, 9 (below).

2. The hearts, drawn: PASS (one LOW, issue #1)
 - At most 2 Enabled: maxEnabled 2 in S1's outing (hearts 1.09 and 1.13 s apart; two up together for 0.156 s and 0.116 s) and in S2's loops (7 more hearts). Never 3.
 - Per heart (3 in the S1 outing, all three alike; Enabled 1.206, 1.207, 1.208 s; 32 frames each): StudsOffsetWorldSpace.Y 0.000 > 1.200 (0.076 at 0.04 s, 0.922 at 0.6 s, 1.200 on the last frame; settle easing). Heart.GroupTransparency 0.000 for the first 0.7 s, then 0.004 (0.70 s), 0.105 (0.86 s), 0.508 (1.09 s), 0.823 on the last drawn frame (1.206 s; the six hearts of S1 and S2: 0.823-0.827). PopScale 0.600 > 0.897 (0.04 s) > 1.021 > peak 1.037 (0.12 s) > 1.000 from 0.2 s. TweenService steps now; this is the first time the rise, fade and pop have been sampled.
 - The fade does not reach 1: the last drawn frame is about 18% opaque, then Enabled goes false (issue #1).
 - The tip over his ear tips: NOT measured to the voxel. Live (loaf, stroking): head centre 5.734, size (1.4, 1.4, 1.2); anchor 6.834 = 5.734 + 0.7 + 0.4 (HeartAboveStuds); tip start 6.579 (anchor minus the heart's half height 0.255). A live raycast down onto the head hit its Box collision shape (my write of PreciseConvexDecomposition did not take; read back Box): top 6.577, the box's highest corner 6.583. A box corner is not geometry, so this only bounds it; 210's offline voxel ear tips (6.539 left, 6.379 right) still give +0.040 and I did not re-derive them. The pictures agree with the heart sitting clear above his head (captures 2, 9, 10).
 - The heart's top under Pip's name plate: with the player's own camera at the CustomerMark (own Custom camera, (-22.78, 8.34, -1.47)): 119 heart frames (several hearts), 0 frames where a heart's screen rect meets the plate's rect, min vertical gap (heart top minus plate bottom) +35.0 px (the heart stays 35 px below the plate's bottom edge; 210's model said +0.2 to +18.7). With my closer shop camera (9.5 studs, FOV 52) the heart's top rises 69 px past the plate's bottom edge at Y 1.2 (about 80% faded) but beside the plate, not over it (capture 9: heart at x about 825-905, plate 683-808 in image px); I did not run the 2D test on that camera.

3. The slow blink, player within 12 studs while he sits: PASS
 - S1's 21-s lead-in on his seat, avatar 6.4 studs away: CatWatching true in 4.0-s spells (21.11-25.13, 29.96-33.97, 39.69-43.11), false between. Eyes.UsePartColor true 29.958-30.580 (0.622 s) and 40.505-41.128 (0.623 s). The first blink came 8.9 s after he first had me in range, the second 9.9 s after the first ended (the second came due during a look-away and waited 0.8 s into his next look, as 212's fix says). Both inside 8-20 s. The glance turned his head to me (capture 7).

4. The landings: PASS (logic and positions; no picture of the dust)
 - The bell, two per outing in all three runs (lantern + pet: 44.398 and 61.216 on FairSfxSpot3 and FairSfxSpot4; wash: 4.35 and 13.77 on FairSfxSpot5 and FairSfxSpot6), each within 0.04 s of CatRules' landing, SoundGroup World, Volume 0.12, PlaybackSpeed 1.588 / 1.641, IsLoaded true, id 9113849445. Played; nobody can hear it.
 - The dust, floor landing only: the DirtPuff pool (4 Attachments) did not exist before the first floor landing; at that frame one was placed at (-36.00, 1.00, 6.90) = CAT_LAND (lantern 44.400, the bell's frame; wash 4.58, found by my 0.5-s rescan). No Attachment moved at either counter landing (61.2, 13.77). Not seen on a picture: no capture landed on the burst.

5. Buglist #113, the paws in the counter top during the stretch: judged, LOW stays (issue #2)
 - Pinned at the peak (tau 25.874, Stretch window 25.01-26.36; the same window as the 25.4 s in the brief's rough number): live clone, box bound, depth into the counter top (y 4.00): LegFL and LegFR 0.333, LegHL and LegHR 0.241 (213: 0.33).
 - Capture 8 (close, low: camera 0.9 over the top, 5.5 studs, FOV 40): the cream paw tips are cut by the top's edge, so a third of each front paw is hidden; the hind paws show thin cream slivers. Reads as sunk only here. Capture 3 (player-like distance, about 11 studs) and the shop-view pictures (7, 9): the paws look planted on the counter. For the look pass: not visible at the distances a player stands at.

6. #110 measured with a K.geo sampler at both ends of a line: PASS, 0 overlapping frames
 - Calibration (the mapping of the holders' AbsolutePosition and the billboards' WorldToScreenPoint rects is right): Top dock, TagHello (789,409)-(845,465), 56 x 56, centre x 817, 4 px above Theo's plate (752,469)-(884,509), centre x 818. Left dock, TagHello (643,391)-(699,447), 12 px left of the plate (711,400)-(843,440), centre y 419 against 420. HelloFloat (743,483)-(905,539), 162 x 56 (205c: 162 x 56).
 - Three real E presses after the 60-s quiet start (S3, E down 70 s after the start, gtn 1792674981; seeded {"tutorialStep":5}):
   - Top dock, Theo (Fairgoer2): avatar (62.5, 4.19, 20) behind him, camera (28, 6.99, 20) toward (58, 7.8, 20), FOV 70. E down 43.326; the card was drawn on 43.327 and TagHello hidden on the same frame; the line ran to 49.626 (6.30 s) and TagHello was back on the same frame the card went. 997 frames, 302 with the card, 0 overlapping. Also in this run: an unrequested line (30.688-36.132, 140 frames) drawn with TagHello on screen, 0 overlapping.
   - Float, the Records Board regular (Fairgoer4, at (-12.5, 4.19, -45.5)): avatar 3.5 studs behind him, camera 10 studs in front, FOV 70. E down 69.423; card on 69.424 with HelloFloat hidden the same frame; HelloFloat back on 75.528 on the frame the card went (6.10 s). 390 frames, 157 with the card, 0 with both drawn, 0 overlapping.
   - Left dock, Theo: avatar (50, 4.19, 20), camera (38, 7.5, 12) toward (58, 6, 21). E down 94.621; card 94.622, TagHello hidden the same frame; back on 100.920. 437 frames, 162 with the card, 0 with both drawn, 0 overlapping.
 - So at each of the 6 transitions (3 starts, 3 ends) the holder and the card were never drawn together: 0 frames with both for the requested lines, 0 overlapping frames in every run. 205c measured 6-8 overlapping frames at each start and 6-7 at each end. The residual in 212 (the card's Back Out pop beyond its footprint) never counted an edge frame.

7. The Halloween flip during a pet beat: PASS
 - S2: the stroke loop held Pip's beat on KeeperPet "Stroking". Server: DevHooks Season Clock 1793277000 returned "clock 1793277000 offset 602291" (os.time 1792674709). Before: Dressing "", SeasonState "Before", the straw hat (Accessory StrawHat on Keeper, handle (0, 1.375, -0.25) in his Head's space), badge Enabled, Adornee Head, StudsOffset (0, 2.10, 0).
 - After (12.7 s later): Dressing "halloween", SeasonState "Open", KeeperPet still "Stroking"; only CostumeHat (Accessory) on Keeper, handle (0.000, 1.375, -0.250) in his Head's space on all 715 sampled frames (min equals max: drift 0.00000); StrawHat gone (it was sampled on 6 frames, then replaced about 0.1-0.25 s after the call); badge Enabled true, Adornee Head, StudsOffset Y 2.1000 > 2.6477 (refit +0.548). The beat and the hearts carried on. Console: 0 errors (nothing from the flip).
 - Capture 10 (12.7 s after the flip, same camera as 9): Pip in the CostumeHat, a wide straw hat with an orange band; the name plate lifted; a heart under the plate.

8. ReducedMotion: NOT RUN (a script cannot set it); the branch read only
 - GuiService.ReducedMotionEnabled reads false in the client (S3). StallCat.onRender's `_reduced` branch (lines 746-761, polled once a second through reducedMotion()): FairLife.keeperPet(nil), restOverlays(), setEyes(false), draws the seat pose once (poseAt(cycle, -math.huge, true)), `_lastTau = nil` (playEvents is never reached: no heart, bell or dust), setHooks(cycle, seated, false): CatState "Seat", CatWatching false, KeeperPet "". Read in the mirror, not observed.

#112 (head into the Counter face at the hop up): reads fixed. Live clone at the Near tier, sampled every 0.04 s over tau 17.0-18.4, box-bound depth into the Counter: Head 0.046 at 17.60 (the crouch), LegFL and LegFR 0.169, LegHL and LegHR 0.09 at 18.08 (the landing on the counter top); 209b got 0.07 / 0.19 / 0.10 at 0.02 s. Capture 6 (the crouch from CAT_TAKEOFF (-35.70, 1.00, 7.60)): head and ears fully in view, nothing cut by the counter's face. The union is smaller than its box, so the true overlap is under these numbers.

PICTURES (all in C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\tool-results\)
1. mcp-Roblox_Studio-blob-1792674190336-rpprzr.jpg: S1. The player's own Custom camera at (-22.78, 8.34, -1.47), looking -x, FOV 70; avatar on the CustomerMark. Marmalade on his seat at the counter's left end, head turned to the player, Near, CatWatching true.
2. mcp-Roblox_Studio-blob-1792674227510-wvy40d.jpg: S1, same camera, real time during the pet beat. Pip in the straw boater leaning in, Marmalade lying on the counter with eyes shut, a pink heart under the plate "Pip Furrow Seed stall". Two fair people walk through the foreground (a purple beret, a teal cap).
3. mcp-Roblox_Studio-blob-1792674333502-sk4urk.jpg: S1. The stretch peak (pinned 25.874) from the player's own camera behind the avatar at (-28, 4.2, -9), because the plugin reset my camera. Front paws out on the counter, tail up, Pip behind. Not the planned framing.
4. mcp-Roblox_Studio-blob-1792674357054-cn7xjn.jpg: S1. Discard. The camera was reset to the player's again; the cat is behind the stall pillar.
5. mcp-Roblox_Studio-blob-1792674569537-6rl5so.jpg: S2. Held camera (-31.64, 4.20, 20.05) toward (-32.31, 1.9, 12.47), FOV 55. A round in progress: Marmalade mid-stride on the lantern round (pinned 7.9, Walk), tail up with its white tip, the stall, Pip and the Fair Records board behind.
6. mcp-Roblox_Studio-blob-1792674591576-ci63ku.jpg: S2. Held camera (-31.5, 3.0, 11.5) toward (-37.3, 2.4, 7.0), FOV 50. The hop up at its crouch (pinned 17.5) from CAT_TAKEOFF, seen from behind: head, ears and the white tail tip clear of the counter's face; the stall's right pillar at left, the seed cards on the counter.
7. mcp-Roblox_Studio-blob-1792674622285-o4edro.jpg: S2. Held camera (-27.0, 6.6, 5.0) toward (-40.0, 5.0, 4.0), FOV 60. The cat on his seat from the shop view (pinned at tau -6), head turned toward the avatar (right of frame), Pip behind with his plate.
8. mcp-Roblox_Studio-blob-1792674631815-v7u2d9.jpg: S2. Held camera (-33.2, 4.9, 4.3) toward (-39.2, 4.5, 5.0), FOV 40. The stretch at its peak (pinned 25.874), close and low: the evidence for #113.
9. mcp-Roblox_Studio-blob-1792674660690-c1498c.jpg: S2. Held camera (-30.8, 6.4, 4.4) toward (-40.0, 5.5, 4.9), FOV 52. Pip stroking Marmalade (eyes shut, head toward Pip) with a heart up, under Pip's plate (the stroke loop, tau 20.75-24.55).
10. mcp-Roblox_Studio-blob-1792674722343-8wsl0m.jpg: S2. Same camera as 9, 12.7 s after the Halloween flip: Pip in the CostumeHat, plate lifted, a heart under it.

STATS
- Parts: Workspace BaseParts 845 (unchanged from 213); scripts 55 at djb2 sum 118,879,002,620 after each session; no scratch in the place.
- Remotes: not re-counted (nothing changed); 0 remote calls of mine.
- Console, 3 play sessions: 0 errors, 0 game warnings; the designed "PlayerData: mode Memory" notice, 5 engine UIBlox "FoundationProvider not found" blocks each session, and 2-3 Assistant plugin notes "execute_luau changed camera type" (from my camera).
- Frames: play client 26 a second in all three sessions; Edit 26 and 27.
- Studio calls used: about 72 (3 sessions, 10 captures, 3 key presses, a long item list; over the 25-40 budget)
- Time: about 28 minutes, 12:53-13:21 UTC.

ISSUES FOUND: 2

#1 [LOW]: The hearts blink out at about 18% opacity instead of fading to 0
Location: StarterPlayer.StarterPlayerScripts.Client.StallCat, sendHeart (the leave tween started by task.delay(HeartSeconds / 2), and the task.delay(HeartSeconds) that sets gui.Enabled = false)
Expected: Heart.GroupTransparency from 0 to 1 over 1.2 s (the contract in 210/211: held for the first half, then fades over the second)
Actual: 0.000 until 0.7 s, 0.508 at 1.09 s, 0.823 on the last drawn frame (1.206 s; 0.823-0.827 on all six hearts of two sessions), then Enabled false. The leave tween starts about 0.07-0.1 s after the half-way delay and so outlasts the 1.2-s timer by a frame or two.
Impact: for one 38-ms frame a faint heart (0.6 stud) disappears instead of finishing its fade. Barely visible; no gameplay effect.
Fix: luau-scripter, after the board's look decision (or accept) - let the fade finish before the gui is disabled: disable at HeartSeconds plus one frame, or start the leave tween a frame early, or set GroupTransparency = 1 in the same call that disables it. StallCat only; Balance unchanged; review and gate as usual.

#2 [LOW]: Paws sink into the counter top at the stretch peak (buglist #113, carried, now judged on a drawn viewport)
Location: Content.CatPoses row Stretch on Workspace.Map.Hub.SeedStall.Counter (top y 4.00); Marmalade's LegFL, LegFR, LegHL, LegHR
Expected: paws on the counter top
Actual: box-bound depth 0.333 (front) and 0.241 (hind) at the peak (tau 25.874 of the lantern + pet outing; capture 8 close and low: a third of each front paw hidden). Capture 3 (about 11 studs) and the shop-view pictures 7 and 9: the paws read as planted.
Impact: only a close, low camera shows it, for about a second per pet outing.
Fix: experience-designer decides (accept, as the shop view reads); if wanted, luau-scripter retunes the Stretch row (its drop 0.224 and Root x -14 push the front paws under the top), then the proofs and a re-capture.

WAITING ON AIDEN:
- None. The Studio window drew for the whole run (about 28 minutes: Edit 26-27 frames a second at the start and the end, the play client 26 in each session), so HQ gp-d414-studio-window can close once the computer-player has also run.

Notes for the preflight (not issues): ServerStorage.D414Stage (Superseded.Marmalade, 7 descendants) is still in the place, as 213 said; AgentHelpers absent; no Dev* attribute anywhere (only Lighting's engine RBX_ attributes).

NOT RUN or not to the voxel: the heart tip against the ear voxels (box bound only; 210's offline +0.040 stands), ReducedMotion (live), the dust and the bell as a picture or a sound, the 2D heart-versus-plate test on the close shop camera.

DISCLOSURES
- Writes: only ServerStorage attributes DevPlayLock (three times) and DevSeedJson {"tutorialStep":5} (three times), each cleared in the next Edit call (final read: both nil, no Dev* attribute on game, Workspace, ReplicatedStorage, ServerStorage, StarterPlayer, Lighting or StarterGui apart from Lighting's engine RBX_ ones). In play only (gone with the session): Studio-only DevCatForce and DevCatOffset on the client-made Workspace.ClientFx.Cat, the server's DevHooks Season Clock 1793277000 in S2 (Edit read-back afterwards: ReplicatedStorage has no attribute, children Assets, Remotes, Shared), my avatar placed with PivotTo (a transport), the harness (_G.PT, _G.K, BindToRenderStep PTsample / PTcam / Kgeo / Kcam, Heartbeat connections), and in S2 a local CanQuery and CollisionFidelity write on the client clone's Head, restored. Nothing saved, published or committed; I wrote no repo file.
- Scratch: none created in the place. The final Edit scan found no scratch, no ClientFx, 55 scripts at the mirror sum.
- Edit camera: never moved (all camera work was in the play client). Read at the start and at the end: Scriptable, (-8, 5.5, 4), FOV 70, the same twelve components.
- Time: S1 about 4.7 min of play (the lock held 6.2 min until my next Edit call), S2 about 4.2, S3 about 3.4: none over the 5-minute cap. The whole run was about 28 minutes against the 30 asked.
- Rules kept: no window fronting, resizing or PrintWindow, no computer-use; captures only through screen_capture, one at a time; the HOLD FAST place and universe 10767863521 and gamemaster/ were not touched. The harness code lives only in this run's chunks; I can write the K.geo and pin chunks to a file if you want them kept, since 205c's kit is not in the repo either.

PLAY SESSION STOPPED: yes (three sessions, each stopped by me; get_studio_state read Edit after the last; the Edit scans after each found DevPlayLock nil, no ClientFx, 55 scripts at 118,879,002,620)
VERDICT: PASS
