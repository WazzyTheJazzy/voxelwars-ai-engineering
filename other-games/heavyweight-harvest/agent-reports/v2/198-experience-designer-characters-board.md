=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2, Drop 4.1.3 (working name "The fair's people"): custom fair people and the Say hello button
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405). The brief's 10cb55cd disconnected, and your later message gave this id. I used it read-only: one execute_luau that read the rig joints of Hub.People.Fairgoer2 and Assets.People.FolkChild. No capture (the world-builder's proofs were running) and no write.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/198-experience-designer-characters-board.md (this text is for you to file)
Architecture: architecture-v2-drop4-1.md (B1-B7), architecture-v2-drop5.md (Part Budget, decisions to 39), src-mirror (Content.luau names, lines and FairFolk rows with shirtHex; FolkRules; FairFolk; FairLife.badgeOffset and makeBadge; FolkTalk; ActionBubble.place), buglist #94 and #95
Mode: board

SUMMARY: All ten people and Marmalade are now Meshy-sourced storybook voxel characters. Each has an expressive 8 x 8 face, an outfit from Meshy's texture and one signature prop. The real choice is the body: A keeps today's R15 joints with a 2-stud head; B is a chibi frame. Say hello moves off the person to the end of their name tag, and steps aside while they wave. I recommend A plus the name-tag placement.

BOARD:
- File: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\board-characters\index.html (61 KB, ASCII; no doctype or head, as the Drop 5 board). It uses 39 pictures in img\ (2.4 MB, each under 300 KB). Publish it with all 39 as supporting files at img/<name>. Frames: 9 game frames (3 today, 6 mocks) plus 30 renders. Directions: A and B.
- Checked at 375 px in the Browser pane (with a viewport meta injected, since the page has none until the Artifact skeleton adds it): no horizontal scroll, no missing images. At 1100 px: no overflow.
- The choices: four questions.
  - The body frame, with line-up thumbnails.
  - Say hello: placement 1 or 2.
  - Marmalade: sits, alive, or not this update.
  - Mabel's bun, and the props.
- Today:
  - Aiden's screenshot, and fresh-eyes Studio phone captures 05 (Fern) and 11 (Rosie).
  - Three pains: the bubble's edge sits 14 px from the head's centre, so it covers the person; it stays up during the answer; everyone has the default face.
- The cast sheet: 11 cards (A, offline render). Each card gives name, role, a real line from Content, who they are, what they wear, carry and have on their head, and their Halloween costume. Two Halloween looks are rendered: Hattie (starry purple hat) and Fern (orange cat ears).
- Meshy to voxel: 10 strips, each concept, Meshy mesh, voxel A, voxel B. Hattie, Pip and Theo are open; the other seven are in a details block.
- Direction A: all 11 at one scale in two rows, what changes and what stays, and a head-size picture (1.5 against 2.0 studs: why 2).
- Direction B:
  - All 11 at one scale.
  - A beside B for Hattie, Pip and Theo, with a player stand-in.
  - The wave in A and B.
  - Pip at the 3-stud stall counter.
- Marmalade: a strip (concept, untextured mesh, that mesh voxelized, hand-built), plus where she lives, what she does and what she costs.
- Say hello, all mocks (offline render under drawn HUD, tags and buttons):
  - Placement 1 on phone and desktop.
  - Placement 2 on phone and desktop, each at the offer and at the answer.
  - Why the tag, and the motion and sound kit.
- Build plan: six pipeline steps, files, parts per rig, triangles, the union build-time note, world-builder work, luau-scripter work, and the Meshy log.
- Same in both.

DIRECTIONS:
- A "Fair folk": storybook voxel people on today's R15 joints. Every part below the neck keeps today's box, so the walks, poses, PivotAboveFeet 3.19 and the 6.68 and 5.39 walk speeds all stand, with no rig code. The head grows from 1.16 to 2 studs for an 8 x 8 face, and the wave rises clear of it. Trade-off: the sturdy Roblox build stays (4-stud shoulders), so it is less toy-like than B. The head top rises 0.8 stud; tags follow on their own.
- B "Storybook chibi": a 2-stud head on a 4.75-stud body, closest to Aiden's Gemini board. Trade-off:
  - All 15 joints move on all ten rigs, so every walk, sole, track and costume fit is measured again.
  - Roblox's wave only reaches the cheek on the short arm (offline pose), so new wave and point animations are likely.
  - Pip shows only from the chin up over the 3-stud counter unless a step is added.

CHOICES FOR AIDEN:
- The people's bodies: A Fair folk (recommended) | B Storybook chibi
- Say hello: 1 beside the shoulder, buglist #95 (it covers the next person, Mabel, and stays up during the wave) | 2 on the name tag (recommended)
  - Placement 2 is a 44 px button at the tag's free end: the right end, or the left if the right touches another tag.
  - It leaves while the person answers and pops back after Talk.TapCooldownSeconds (5 s).
  - #94's step-aside comes with it.
- Marmalade: sits (1 part, no code) | comes alive (3 parts; about 60 client lines in FairLife for the tail flick and a glance; recommended) | not this update
- Mabel: keep Meshy's grey bun | bring back the red beret
- Props: keep all ten (each fused into a hand or the back; 0 new parts) | name any to drop

SPEC: none as a separate file. The build plan is on the board (#plan) and in T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-folk\README.md.

PRINCIPLES CHECK:
- 1 World first: PASS — the hello lives on the person's own world tag, not in a panel. Marmalade sits on the stall counter, and nothing new reaches the HUD.
- 2 Show, don't tell: PASS — the faces, outfits, props (bell, sack, ukulele, clipboard, rosette, notebook, can, mug, basket, pinwheel) and costumes carry each personality. Every picture is labelled Meshy, offline render or capture.
- 3 Every action answers back: PASS — a press gives UiTap and the button leaves (0.2 s). The person turns (settle, 0.35 s) and waves or says a line, and the button pops back after 5 s. Marmalade's glance answers your approach. The purr is optional and the audio is not yet chosen.
- 4 One clear goal: PASS — the goal chip is unchanged ("Next ribbon: 250 lbs" in the mocks), and nothing new competes with it.
- 5 The fair is alive: PASS — eleven distinct silhouettes and colours plus a cat that moves; A keeps them at the player's own scale.
- 6 Players' words: PASS — only Content's names, roles, lines and "Say hello" appear in game UI; the numbers on the board are for Aiden.
- 7 Phone first: RISK — at 844 x 390 the button is 44 px and clear of the top bar, HUD row, stick and jump. A tag high on the screen still falls under the HUD row; the existing pushBelow then drops the button below the row, away from the tag.
- 8 Calm, kind and honest: PASS — friendly faces; cute costumes (cat ears, starry hats, pumpkin hat, scarecrow straw); no gambling look, prices or pressure. "Back in 5 s" is a board note, not game UI.
- 9 Test hooks never shape the UI: PASS — the rigs keep every R15 part and joint name, the TalkButton, the TalkPrompt and the LastLine hook; the button's place comes from game data (the tag rect), not test needs.

HANDOFF:
- none (board). The build plan for the pick (world-builder and luau-scripter lists) is on the board and in the meshy-folk README.

ISSUES:
#1 [MEDIUM]: Today's bubble placement would cover half of a new 2-stud face
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble place() (SIDE_GAP_PX 14; the target is FolkTalk.offer's head.Position)
Expected: the button never on the greeted person   Actual: its edge starts 14 px from the head's centre, centred on the head (Aiden's screenshot)
Impact: with direction A's 90 px heads it covers the right half of the face, and the wave is hidden
Fix: luau-scripter — ship the board's placement 2 in the same build as the new rigs:
  - dock the Talk mode to the target's tag rect (FolkTalk's footprint math) as a 44 px TalkButton, at the right end, or the left if the right touches another tag;
  - FolkTalk.offer returns nil while the person answers (TapCooldownSeconds);
  - add #94's step-aside for tags the target's tag or button touches.

#2 [MEDIUM]: The rigs add about 160 UnionOperations to what the client builds at join
Location: Hub.People (6 rigs, about 16 unions each) and ReplicatedStorage.Assets.People (4 templates); decision 50 (530 map unions already cost 3.5-6 s of fill-in after Done)
Expected: no slower arrival   Actual: not measured
Impact: the arrival could fill in about 1-2 s later on phones (an estimate)
Fix: world-builder — build one rig and time its union build on a phone-class client before building all ten. Fallback: the parts go in as greedy-meshed MeshParts, uploaded by the Game Master (about 150 meshes; fewer triangles, no build).

#3 [LOW]: The architecture and manifest describe today's rigs
Location: architecture-v2-drop4-1 B7 ("R15 Blocky, 15 MeshParts", "the engine's default face"); the playtester's manifest
Expected: 15 voxel parts with the same names (UnionOperation, or MeshPart on the fallback), painted faces, no face Decal   Actual: MeshParts and the default face
Impact: Test 1 and Test 5 checks would flag the new rigs
Fix: architect — update B7, the Templates table and the manifest when the pick lands.

#4 [LOW]: Heights proven with today's heads change in A (head top +0.8 stud)
Location: the host's stage and podium shots, the growers'-row tags (#94), the FolkSay card and engine-bubble heights
Expected: the same framing   Actual: everything above the neck sits 0.8 stud higher (tags and cards follow on their own)
Impact: a hat could touch the top of a weigh-in or podium frame
Fix: world-builder and Game Master — recapture those frames after the build.

#5 [LOW]: Meshy's 3D step drops hand-held props, and its faces are finer than 0.25-stud voxels
Location: 7 of the 10 props; every face
Expected: Meshy-only characters   Actual: the props and the 8 x 8 faces are hand rules (cast.py, faces.json); landmarks are checked by eye (landmarks.json)
Impact: about an hour of hand work per new person
Fix: none now; this is documented in the meshy-folk README.

WAITING ON AIDEN:
- None (no formal gate). The board's picks above are his design gate before any build.
  - Meshy spend: 221 credits within your 250 budget, under his standing OK (11 pictures at 6, ten textured models at 15, the cat's untextured model at 5). The balance went from 1,418 to 1,197, with no retries.
  - Every task id is in the board's Meshy log and in the meshy-folk README.

Files (all new; nothing else in the worktree changed; not committed):
- T-Interactive\games\giant-pumpkin\art\board-characters\index.html and img\ (39 files)
- T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-folk\
  - README.md (task ids, rebuild)
  - build.py, bake_character.py, character.py, frames.py, cast.py
  - faces.json, landmarks.json
  - marmalade.py, rig_render.py
  - pyflakes clean; build.py tested on Theo with --no-bake.
- T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-folk\ (31 models, 712 KB)
  - <Name>_A, <Name>_A_Halloween, <Name>_B and Marmalade.
  - Each rig is embedded under "rig".
  - d5-17: 31 models, 0 overlaps, 0 Z-fights, 0 floaters.
- Outside git: GLBs, concept images and tasks.md in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\meshy-folk\. The board's scratch tools are in ...\scratchpad\d198\.

READY FOR REVIEW
