=== PLAYTEST REPORT ===

Cycle: giant-pumpkin v2 (named "Heavyweight Harvest"; live v634 = Drop 4.1.2), Drop 4.1.3 "The fair's people": the rendered re-run (report 205c). The nine rendered items are listed in place of Tests 1-8, as the brief allows.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405; GameId 10770294697 asserted in every Edit write chunk)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/205c-roblox-playtester-rendered-rerun.md (I did not write it; the GM files this text)
Architecture: architecture-v2-drop5.md GM decisions 40-53; reports 202b, 200, 203, 205b; world/d413-91-folk-play-kit.luau
Task: run the eight items 205b could not run, plus the load read, now that Studio draws; take the board's pictures. Nothing 205b passed was re-run.
Foreman gate: not in this brief; carried from 205: PASS (53 scripts, mirror d8dcbd3). I re-read the place: 53 scripts, djb2 sum 102,285,578,391, at the start and again at the end.
Change scope: none. Read-only. The only writes were ServerStorage DevPlayLock and DevSeedJson, and my scratch module (see DISCLOSURES); all cleared.

RESULT IN ONE LINE: items 1-7 PASS; item 8 splits: 8a (Say hello and the line card never drawn over each other) FAIL, MEDIUM, at the two transitions only (issue #1), 8b (which tags meet the card) PASS; item 9 NOT RUN for the question asked (when each rig draws), with the load numbers I could read. 0 CRITICAL, 0 HIGH. Console 0 errors, 0 game warnings in 3 play sessions.

DRAW STATE (the first check, and after every play start)
- Edit at the start: RenderStepped 26 in 1.0 s, viewport 1651 x 1153. Edit at the end: 26 in 1.0 s.
- Play, Client, read after each start: S1 (about Done+4 s) RenderStepped 26 / Heartbeat 25 in 1.0 s, ViewportSize 1651 x 1153, ClockTime 16.50, Brightness 2.20. S2 and S3 read the same (26 / 25, 1651 x 1153, ClockTime 16.50).
- 16 screen_capture calls, 16 images returned, none timed out. Two I discard: #5 (the click call before it failed with "x and y required", so no click happened) and #14 (my chosen camera stood inside the Fair Records sign).
- No window-fronting, resizing, PrintWindow or computer-use; the capture-burst kit was not touched.

PLAY SESSIONS (lock "roblox-playtester <os.time>" set in Edit before each, cleared in the next Edit call)
- S1 lock 1792637375, DevSeedJson {"tutorialStep":5}: about 5 min of play. Items 1, 6, 7, 8, 4, and the first load read.
- S2 lock 1792637707, no seed: about 3.8 min. Items 2, 5, 3, the board's wave press, the second load read.
- S3 lock 1792637946, seed again: about 2.3 min. The board's line (Float case) and the third load read.
- Console read after each stop: 0 errors, 0 game warnings. Lines present: the designed "PlayerData: mode Memory", 4-5 engine UIBlox "FoundationProvider not found" blocks, and the Assistant plugin's "execute_luau changed camera type" note (from my probe camera). No "FairClient: <step> step failed".

How I measured: my kit is the 205b kit trimmed (ReplicatedStorage.D413Tmp.Kit, 31,492 bytes) plus three additions: a UserInputService logger (so the real E and the real click are stamped on the monitor clock), a Wave logger on the hub rigs, and K.geo, a render-step sampler that, every frame a FolkSay card is drawn, takes the card's drawn rect (its Card frame AbsolutePosition/AbsoluteSize plus the billboard origin, in the same WorldToScreenPoint px as the holders) and tests it against TagHello and HelloFloat (AbsolutePosition/AbsoluteSize, PopScale included) and against every FolkBadge's plate rect (+6 px margin, RowYield.MarginPx). A Scriptable probe camera set each pose (the clock in the corner of every capture is the probe's). The character was moved with PivotTo (a transport, not a walk test). Times below are monitor seconds unless marked.

ITEMS

1. Say hello, the press (205b R3) and the growers' row picture (R14): PASS
 - Picture (capture 2): camera (38.0, 7.5, 12.0) looking at (58, 6, 21), FOV 70; character at (50, 4.2, 20). HelloFor 'theo' and HelloDock 'Left' read together (pose read 3.5 s before the capture; the monitor shows dock=Left for=theo unchanged from 0.04 to 21.87). The wave button sits at the left end of Theo's tag, between Fern's tag and his; Mabel's tag is behind the character.
 - Press 1 (real E through user_keyboard_input, Client): E down 21.86 (gameProcessed true). 21.87, the same frame: hooks cleared (dock= for=), LastLine=TheoHello, card on Fairgoer2, ONE UiTap, Mabel's tag aside. TagHello hidden 22.14 (0.27 s leave). Card closed 28.13 (6.26 s). Mabel's tag back 28.75. The answer was the card; the Wave on Theo (20.70-22.76) began 1.16 s before the press (his own notice wave) and is not a press effect. The silent return was NOT observed here: the round was at 541 of 600 s, the gathered crowd had the FolkParent 3.9 studs from my character, so the offer moved to him at 27.94 (Float for 'parent', one UiTap as a new person's first show).
 - Press 2 (Theo isolated: character at (62.5, 4.2, 20), 4.5 studs behind him; camera 30 studs back): E down 174.62; the same frame hooks cleared, LastLine=TheoTip3, card on Fairgoer2, ONE UiTap, Fern's and Mabel's tags aside. TagHello hidden 174.89 (0.27 s). TagHello back on the Top dock at 180.70 (6.08 s, the line's hold) with NO UiTap. Card closed 180.89. Mabel's tag back 181.51, Fern's 181.78.
 - Press 3 (S2, Float case, no seed, so a wave): E down 114.76; 114.77 hooks cleared, ONE UiTap, Wave starts on Fairgoer4; Float hidden 115.04 (0.28 s); Wave ends 116.86 (2.09 s); Float back 119.78 with no UiTap (5.02 s = TapCooldown 5).
 - Press 4 (S3, Float case, seeded): E down 54.50; 54.51 hooks cleared, LastLine=BoardTip1, card on Fairgoer4, ONE UiTap; Float hidden 54.78; back 60.31 with no UiTap (5.81 s); card closed 60.50.
 - So the real E works on a drawn viewport (205b's InputHoldBegin did nothing): one UiTap, the card or the wave, Say hello leaving in 0.27 s, back silently after the later of the line and 5 s.

2. The stall with Marmalade and Pip in play (R15): PASS
 - Capture 10: Scriptable probe camera at (-27.0, 6.8, 5.5) along (-0.97, -0.10, -0.22), i.e. toward (-40, 5.4, 2.6), FOV 70; character at (-30, 4.2, 0), out of frame to the right, 10.2 studs from her neck (flat). CatWatching was true from unix 1792637761.02 (logger), the capture was at probe clock 44.92 (unix 1792637761.49, 0.47 s into the spell), and a read at 762.00 still said true (the spell ran 4.0 s in the earlier cycles of the log: 726.45-730.46, 734.89-738.90, 742.55-746.56, 751.73-755.73, 761.02 on).
 - It shows Marmalade (orange tabby, white chest and paws, red collar) upright on the counter end, head turned toward the player, touching no goods; Pip behind the counter in the straw boater with his tag "Pip Furrow, Seed stall"; the seed cards and the Seeds button. Capture 9 (an earlier try) caught the cat 0.73 s after a spell ended and has the avatar in front of her; ignore it.

3. One Halloween dressing frame of the hub rigs (R16): PASS
 - Server, play only: DevHooks Season Clock 1793277000 returned "clock 1793277000 offset 639172" at os.time 1792637828. Six seconds later (Client read): RS Dressing 'halloween', SeasonState 'Open'; each of the six hub rigs (Host, Keeper, Fairgoer1-4) wears only its CostumeHat (ShowWhen Halloween, CanCollide false).
 - Capture 13: camera (34.0, 8.5, 16.0) along (0.96, -0.12, -0.24), FOV 70, character parked behind the camera. Shows Hattie at the podium in a purple witch hat with gold stars, Fern in the eared hat, Theo in the orange crown hat, Mabel in the orange witch hat, tags drawn, the field arch dressed behind. Capture 12 (camera (40.0, 6.5, 14.0) along (0.95, 0.01, 0.32)) is the same row with the avatar in front of Mabel.

4. The face glow at ClockTime 16.5 (R6): PASS
 - In play Lighting read ClockTime 16.50, Brightness 2.20. Capture 7: Theo's face, camera (52.3, 6.7, 19.8) along (1.00, -0.10, -0.01), FOV 35, 6 studs. Capture 8: Hattie's face, camera (36.4, 8.7, 8.0) along (1.00, -0.09, -0.01), FOV 35, 6 studs. Judged by eye (no image library here to measure): both skins read cream and peach with distinct cheeks, eyes and mouth, crisp voxel edges against the sky and fence, no halo or bleed around either face and no blown-out patch. The pale skins stay clean under the Bloom.
 - In capture 7 the Say hello button sits pinned at the screen top (HelloDock 'Edge', Theo's tag off screen at 6 studs): by design (H4), not a finding.

5. TagHello within 1 px of its dock candidate while a person walks across the view (R7, 202b #1): PASS
 - Setup: character (-3, 4.2, -39) on Workspace.Map.FairPaths.NorthWalk (floor y 1.00), camera (3, 7, -28) looking at (3, 5.5, -41.5), FOV 70; ClientFx.People DevRoundOffset set for round time 17.0 (the field is closed, so Rosie walks her away route). Rosie read state Walk at (12.87, 4.19, -41.5) 7.3 s in, as 205b computed.
 - rosie/Right: 58 frames (8.4-10.6 s), all in state Walk; the tag anchor moved more than 1 px on 57 of them (up to 14.8 px a frame); TagHello's error against the candidate computed from that frame's head: mean 0.673, max 0.992 px. The live-plate check (the drawn Plate's own rect) agrees: mean 0.673, max 0.992.
 - bert/Right: 47 frames (10.7-12.5 s), 5 with the anchor moving (up to 5.2 px a frame): mean 0.663, max 0.990.
 - At rest it is the same: theo/Left 561 frames mean 0.710 max 0.999 (21 moving frames, max 0.969); theo/Top 1,870 frames mean 0.693 max 1.000 (9 moving, max 0.904). The holders' Position offsets read whole numbers (909, 399, 826, 434), so the sub-pixel residual is rounding, not lag. 202b said the error was 3-6 px before the fix.

6. The world tap's silent return (R11): PASS
 - Mouse.Target was confirmed as Workspace.Map.Hub.People.Fairgoer2.UpperTorso at (825, 618) (inset-corrected) before the click, then user_mouse_input moveTo plus left click. Click stamped 127.59 (Mouse.Target Fairgoer2.UpperTorso). 127.60: hooks cleared, LastLine=TheoTip1, card on Fairgoer2, ONE UiTap, Fern's and Mabel's tags aside. TagHello hidden 127.87 (0.28 s). TagHello back (Top) at 133.67, 6.08 s later, with NO UiTap (5 taps before, 5 after). Card closed 133.86. Mabel's tag back 134.48, Fern's 134.79.

7. The Top dock (R10): PASS
 - Capture 4: camera (28.0, 7.0, 20.0) along (1.00, 0.03, 0.00), FOV 70 (30 studs from the row), character (62.5, 4.2, 20). HelloDock 'Top', HelloFor 'theo' (pose read 7 s before the capture; the monitor shows dock=Top for=theo unchanged from 97.96 to 127.60). The button sits centred above Theo's tag with Fern's tag on the left and Mabel's on the right, plates 155-172 px apart, so Right and Left both meet a neighbour. Error 0.693 mean, 1.000 max over 1,870 frames (item 5).

8. The overlap geometry (R8, R9)
 8a. Say hello and the line card never drawn over each other: FAIL (MEDIUM #1). In the steady state they never touch: the holder is hidden for the whole line (5.8-6.3 s) in all four presses. At the two transitions of every line they do:
   - Start of a line: the card pops in on the first frame while the holder is still drawn (its 0.27 s leave). Top dock (world tap): 8 frames, 127.59-127.83, holder 56 x 56 px against the card, overlap 56 x 31 px at the first frame, up to 56 x 46, still 48 x 38 at the last (PopScale 1.00 down to 0.85). Float (board, press): 6 frames, 54.50-54.74, 162 x 56 float against a 182-267 px card, overlap 138-162 x 25-37 px. Left dock (press 1): 1 frame, 10 x 7 px (a corner; with the rounded corners probably not visible).
   - End of a line: Say hello returns (pop 0.70 to 1.0) while the card is still drawn in its 0.19 s leave. Top dock: 133.66-133.86, 7 frames, overlap 39-58 x 35-48 px. Float: 60.30-60.50, 6 frames, 114-167 x 30-36 px. The same happened at the board's own unrequested line (38.78-38.98 and 44.58-44.78).
   - Seen in the pictures: capture 6 (Top dock, a frame after the tap) shows the wave button with its E hint over the card's text "Every waterin... pounds. I keep a ..."; capture 16 (Float, a frame after the press) shows "E SAY HELLO" over the card with only "...ne day!" showing at its right.
 8b. Which neighbouring tags meet the card: PASS. At 30 studs (Theo's tap card, 162 card frames): Fern's tag met the card's rect +6 px on 162 frames and Mabel's on up to 141; both were hidden (TagAside, Enabled false) on every one of those frames except 1 (Mabel, 16 ms), and drawn on none after that. Plates at the last frame: Fern (578,461)-(727,501), Theo's own (750,475)-(899,515), Mabel (905,475)-(1054,515); card (722,423)-(945,466) at its last size, larger while popping. At 21 studs (camera (38, 7.5, 12), Theo's press card) only Mabel's tag met it, hidden on all 139 frames; Fern's never met it. The speaker's own tag is not counted as a neighbour (the card's footprint takes in its plate). The tags came back 0.62 s (Mabel) and 0.89-0.93 s (Fern) after the card closed.

9. The load read (R1, kit chunk 1): NOT RUN for the question (when each hub rig draws after Done); the load numbers I could read, from three starts:
 - Phases (probe clock): S3 Programme 0.00, Leaving 2.76, Done 5.80 (Leaving to Done 3.04 s). S1 and S2 started the probe inside Leaving: Done at 2.45 s and 1.29 s.
 - Frame hitches over 50 ms: S1 61 and 67 ms, both before Done; S2 66 ms at 1.51 s (0.22 s after Done) and 55 ms at 85.86 s; S3 69 ms at 4.50 s (1.30 s before Done). None over 69 ms near any arrival.
 - ContentProvider.RequestQueueSize: one burst of 78 requests, cleared inside 0.25-0.35 s: S1 1.70 to 1.93 (0.52 s before Done), S2 1.51 to 1.86 (0.22-0.57 s AFTER Done), S3 4.50 to 4.74 (1.06 s before Done).
 - Why it stays NOT RUN: the earliest frame the MCP could capture was Done+17 s (the loading screen's Done comes 3 s after Leaving and a tool round trip is longer), and the PrintWindow burst is barred. No hub rig was seen drawing late, and no frame hitched beyond 69 ms, but a pop-in inside the first second is not proved either way. A real answer needs a Client-side draw signal for unions, or a burst of captures from the loading screen, which is not available without fronting.

PICTURES (all in C:\Users\aiden\.claude\projects\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\ea123f95-0d02-4ebf-ab54-bd3a1f5b2c0e\tool-results\, FOV 70 unless stated; Scriptable probe camera, not the Custom player camera)
- 1 mcp-Roblox_Studio-blob-1792637410673-cn4hnk.jpg: camera (46, 7, 20) at (58, 5.2, 20); Fern, Theo, Mabel with tags, no Say hello yet (probe clock Done+17 s).
- 2 mcp-Roblox_Studio-blob-1792637447788-v00cqt.jpg: ITEM 1. Camera (38.0, 7.5, 12.0) at (58, 6, 21): TagHello docked Left on Theo's tag; Rosie-side clone's line "Lovely day for the fair!" at the right.
- 3 mcp-Roblox_Studio-blob-1792637480465-m6w50t.jpg: same camera, after press 1; Float "Say hello" over the FolkParent.
- 4 mcp-Roblox_Studio-blob-1792637547682-rmfto7.jpg: ITEM 7. Camera (28.0, 7.0, 20.0) at (58, 8, 20): TagHello on the Top dock of Theo's tag, Fern's and Mabel's tags either side.
- 5 mcp-Roblox_Studio-blob-1792637564961-ocf7ws.jpg: discard (the click did not happen).
- 6 mcp-Roblox_Studio-blob-1792637571607-6x4zj4.jpg: ITEM 6 and the evidence for #1. Same camera as 4, a frame after the world tap: Theo's card with the wave button drawn over it, Fern's and Mabel's tags gone aside.
- 7 mcp-Roblox_Studio-blob-1792637642125-6060yc.jpg: ITEM 4. Theo's face, camera (52.3, 6.7, 19.8), FOV 35.
- 8 mcp-Roblox_Studio-blob-1792637654386-2u6gvo.jpg: ITEM 4. Hattie's face, camera (36.4, 8.7, 8.0), FOV 35.
- 9 mcp-Roblox_Studio-blob-1792637731754-zcun9v.jpg: stall, avatar in front, CatWatching false 0.73 s earlier (a miss).
- 10 mcp-Roblox_Studio-blob-1792637761889-l9gxut.jpg: ITEM 2. Stall frame, camera (-27.0, 6.8, 5.5) toward (-40, 5.4, 2.6), CatWatching true.
- 11 mcp-Roblox_Studio-blob-1792637791257-m85k1x.jpg: ITEM 5 context. Camera (3, 7, -28) at (3, 5.5, -41.5), Rosie mid-stride with her tag, the board's Float at the left (the offer was on the board until she came near).
- 12 mcp-Roblox_Studio-blob-1792637838149-2je3aa.jpg: ITEM 3. Camera (40.0, 6.5, 14.0), the growers in costume hats, avatar in front of Mabel.
- 13 mcp-Roblox_Studio-blob-1792637865337-qe5r5v.jpg: ITEM 3 (the one to use). Camera (34.0, 8.5, 16.0) at (50, 6.5, 12): Hattie's witch hat plus Fern, Theo, Mabel.
- 14 mcp-Roblox_Studio-blob-1792637888825-740axz.jpg: discard (camera inside the Fair Records sign).
- 15 mcp-Roblox_Studio-blob-1792637998221-girdtp.jpg: camera (-26.5, 7.2, -42.2) at the records-board regular's head: HelloFloat "Say hello" over him, before the press.
- 16 mcp-Roblox_Studio-blob-1792638039456-yiv7vw.jpg: ITEM 8a evidence. Same camera as 15, a frame after press 4: the Float "E SAY HELLO" over the line card.

STATS
- Parts: Map 847, Hub 200 (unchanged; read at the end).
- Scripts: 53, djb2 sum 102,285,578,391 at the start and the end (54 while my scratch module existed).
- Tags/remotes: not re-counted (nothing changed).
- Console at boot and play: 0 errors, 0 game warnings.
- Studio calls used: about 75 (3 play sessions, 16 captures, 4 E presses, 1 click).

ISSUES FOUND: 1

#1 [MEDIUM]: Say hello is drawn over the line card for about 0.2 s at each end of every line (start and end), in the Top dock and the Float cases
Location: StarterGui.ActionGui.TagHello and HelloFloat against Workspace.ClientFx.People.FolkSay; ActionBubble (leave and return of the holder) and FolkTalk (card pop and close, _currentRequested)
Expected: "Say hello never covers the line of the person it is for" (the board's promise; review 202 #2; item 8's check).   Actual: steady state is clean, but the card pops in on the same frame the holder starts its 0.27 s leave (Top dock: 8 frames, up to 56 x 46 px; Float: 6 frames, 138-162 x 25-37 px; Left dock 1 frame, 10 x 7 px), and the holder pops back (0.70 to 1.0) while the card still draws its 0.19 s leave (Top: 7 frames, up to 58 x 48 px; Float: 6 frames, up to 167 x 36 px). It happens for the player's own request and for unrequested lines. Captures 6 and 16.
Impact: for about 0.45 s of a 6 s line the wave button covers the first and last of the person's words; small and brief, no blocked action, but it is the very overlap Aiden asked to be rid of.
Fix: luau-scripter (experience-designer rules which motion goes first) - at a line start hide the holder at once when its rect meets the card's footprint, or start the card's pop after the holder's leave; bring Say hello back only once the card's leave has ended (card Enabled false), not when close() runs. Re-measure with the same sampler: overlapping frames 0 at both ends.

Observations, not issues:
- The Host's 0.2-stud lift (205b #1, buglist #109) is pre-existing and was not re-measured; Hattie's face capture shows her on the podium.
- With the round near its end (round time 541 of 600) the gathered crowd (FolkParent, FolkChild) takes the Say hello offer from the growers; that is the nearest-answerable rule, not a fault. Any press test near a round's end should isolate the person (as press 2 did).
- The notice lines (FamilyHello1, MabelHello, the board's own) fired by themselves during the seeded sessions, each with the neighbours' tags stepping aside.

DISCLOSURES
- Scratch: ReplicatedStorage.D413Tmp (Folder) with ModuleScript Kit (31,492 bytes, 803 lines) existed in the open place from os.time 1792637375 to my last Edit chunk (about 1792638100); the place had 54 scripts in that window. Destroyed; the final scan reads 53 and the same djb2 sum. The kit source is not in the repo (it derives from kit205b.luau; the additions are listed under "How I measured"). No ReplicatedStorage attribute was set (D413Boxes was not needed).
- ServerStorage attributes DevPlayLock (three times) and DevSeedJson (S1 and S3, {"tutorialStep":5}) were set in Edit and cleared in the next Edit call each time; last read at the end: both nil. In play only: ServerStorage.DevHooks (made by the game at play start) Season Clock 1793277000 in S2's server; the client-local ClientFx.People DevRoundOffset in S2; the probe's ScreenGui and the _G tables. All gone with the session; _G is empty in Edit.
- The Edit camera was never moved: Scriptable, (-8, 5.5, 4), FOV 70, read back equal at the end.
- Inputs: four real E presses (user_keyboard_input, each stamped by InputBegan with gameProcessed true) and one real left click (user_mouse_input); the character was placed with PivotTo, a transport.
- A scan for "Dev*" names listed only engine objects (Stats.FrameRateManager.DeviceFeatureLevel and DeviceShadingLanguage, VisualizationModeService.GUI.DeviceEmulation). The D413 marks and D413Stage contents it listed are the world-builder's own (the GM's preflight finalizes them), not mine.

WAITING ON AIDEN:
- None. The Studio window drew for the whole run (about 25 minutes; Edit 26 frames a second at the end), so the HQ ask gp-d413-studio-window can be closed once the computer-player has also run.

Clean-up state (read in the final Edit chunk): no Dev* attribute or instance of mine anywhere; DevPlayLock nil; DevSeedJson nil; ReplicatedStorage attributes none (RS Dressing and SeasonState nil: preopen); ServerStorage children Templates, SeasonParked, Drop5Stage, LayoutProof, D413Stage; all six SeasonParked CostumeHat Handles CanCollide false (no dress pass ran in Edit); Map 847, Hub 200; Workspace children Map, Terrain, Camera; no AgentHelpers; 53 scripts, djb2 sum 102,285,578,391.
PLAY SESSION STOPPED: yes (get_studio_state read Edit after S3; Edit drew 26 frames in 1.0 s).
VERDICT: PASS
