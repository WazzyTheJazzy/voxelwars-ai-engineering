# Giant Pumpkin Weigh-Off Drop 3: room to breathe (the environment)

Working title. Aiden names the drop if he wants a different one. This brief adds to `prompts/v2-player-first.md`:
its principles 1-9, "Who we're designing for" and "Hard constraints" all still apply.

## Mission

Aiden, 2026-10-13, after playing the live Drop 2 (place version 173):

> "I want to focus on the environment next. Take a look at the screenshots. Everything is in too close of
> proximity. Space it out. Add some more environmental visuals. It feels empty outside of our little space. We
> also need to account for future updates."

Today (measured in `reports/v2/74-world-baseline.md`, with his screenshots and three Studio captures):
- The whole fair is 207 x 147 studs.
- The plaza is a 56-stud square holding the stage, the podium, the seed stall, the records board, the grower trolleys and six people.
- The patches start about 5 studs from the plaza.
- Beyond the tree ring at +/-100 studs there is only flat grass to the fog, and the camera zooms out far enough (128 studs) to show it.

## Goals

1. **Room to breathe.** Each landmark gets its own space and a clear view from a phone camera: the stage with the podium, the seed stall, the records board, and the patch gates. No two landmarks overlap in any default view. Walking stays short. Target: about 6 s or less at 16 studs/s from any patch gate to the stage or the stall, and the trail still leads.
2. **A world outside.** At every zoom and from every spot the view fills with countryside up to the fog, never a void. For example: fields and crop rows, a barn and a silo, an orchard, a pond or stream, a corn maze, hills on the horizon, and a road that arrives at the fair.
   - Use Terrain for ground and hills; it is cheap on parts.
   - Tune the sky, fog and atmosphere to close the distance.
   - Principle 5 ("the fair is alive") now reaches the horizon: small motion and sound out there too, such as birds, a turning windmill, a tractor, a scarecrow or wind in the corn.
3. **Room for future updates.** A master plan for the whole map:
   - **Reserved districts** for later drops. Each is named and has a path already leading to it, a tidy "coming soon" edge (a fence, a sign, a field) and its own `Workspace.Map.<District>` folder with a connection point. A later drop then plugs in without moving the core again.
   - **Conventions:** folder names, markers and where new landmarks go.
   - **A phone budget:** parts, Terrain extent, draw distance, and a StreamingEnabled decision with its trade-offs. Streaming changes what the client can assume exists: the trail's pathfinding, the podium, the NPCs.

## Design limits

- **Same game, same look:** the painted voxel fair of Drop 1 and the Drop 2 contest unchanged in what they do. Nothing scary, cosy at dusk (ClockTime 16.5 today).
- **Nothing new to buy.** No new Robux product, price or pass change, and no new free-text surface.
- **Save-safe:** no saved-field change is expected. Saves store slots by key and the patch by index at join, not positions. Schema v2 stays, and schema-guard must report UNCHANGED.
- **Every system keeps working in the new layout:**
  - patches (6, one per player), slots and gates;
  - the stall and its keeper, the stage, the weigh-in camera, the podium, the records board and display;
  - the seed cart, the NPCs, the trails, the round marker's trail, the gate rails and the gift.
  - Their world markers move with them, and Balance distances are re-tuned (see the baseline's list).
- **Fold in the world items** where the plan touches them: buglist #2, #13, #17, #21, #23, #28, #30, #32, #44.

## How the run works

1. **Baseline** (Game Master): done, `reports/v2/74-world-baseline.md`.
2. **Direction board** (experience-designer, Mode board). This is Aiden's design gate.
   - Two layouts where a real choice exists, each a coherent package with a pitch and an honest trade-off: walking time against room, a compact square against a fair road, which scenery, where growth goes.
   - Each layout shows a to-scale top-down map: the core, the countryside ring and the reserved districts, with walk times.
   - It also shows phone-height views (844 x 390) of the arrival, the plaza, a patch lane and the edge looking out, plus a desktop frame, and a growth page (what each reserved district could hold and how it connects).
   - Mock frames are labelled as mocks. Today's captures are the "before".
   - Build nothing in Studio before Aiden picks.
3. **Blueprint delta** (roblox-architect, TYPE B): `architecture-v2-drop3.md`.
   - The world layout with positions and dimensions in studs (zones, landmarks, markers, paths, districts, Terrain regions).
   - The marker migration list, the Balance distance retune, the part and performance budget, the streaming decision.
   - The build-beside-and-swap method and a play-test walkthrough.
4. **Build:**
   - world-builder: the new layout, scenery and Terrain, built beside the live layout and swapped in at release, so the live layout stays publishable for a hotfix.
   - luau-scripter: distance keys and any coupling the move needs.
   - experience-designer: an ambient FX and sound kit for the countryside.
   - Game Master tooling: asset search and uploads.
5. **Verify:**
   - reviewer PASS on any code change, mirror-gate PASS;
   - playtester 8/8 with Test 4 (world, spatial, path) in full and Test 7 (performance) at phone sizes;
   - drills where saves or purchases are near;
   - walkthrough player `Level completed: yes`;
   - blind play, which now also proves a new player finds the patch, the stall and the stage in the bigger world;
   - fresh eyes with a new judge;
   - a before/after board.
6. **Release:**
   - the swap, then the clean-up and preflight, BEFORE any text says the gates passed (Aiden presses Alt+P on that text);
   - Aiden's review and Alt+P;
   - read-only verification, the schema snapshot (UNCHANGED expected) and the records.

## Hard constraints (from v2, unchanged)

- **The game is live.** Never publish work in progress (Alt+P is Aiden's). Every Studio write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.
- **Isolation:** never touch `gamemaster/`, the HOLD FAST place or its universe. The CI key is never used for this public universe.
- **Process:** never `--force` a gate, delete repo files, or request computer-use for Studio. When Studio needs a click, ask Aiden.
- **Kid safety:** label Minimal, no free text, no paid random items, no gambling look.
- **Purchases:** product and pass ids are fixed.
- **Scripts:** changes go through luau-scripter, the only code writer.

## Definition of done

- **Gates:** every gate in step 5 passes, with no open CRITICAL or HIGH bug.
- **Experience:** in Aiden's words, nothing is "in too close of proximity", nothing "feels empty outside", and the map has room for what comes next.
- **Data:** saves untouched (schema-guard UNCHANGED).
- **Records:** state.json (a `v2.drop3` block), decisions.md, session-log.md, STUDIO.md "Now", a release record in `releases/`, committed and pushed. The worktree branch merges to master at release.
