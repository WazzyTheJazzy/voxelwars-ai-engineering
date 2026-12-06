# The other games

VoxelWars (the repository root) is the fourth game built with the same agent system. The three
before it, and one side project, are here because they are where the method was worked out. Each
one changed how the next was built. The cited record is
[`../docs/ai-engineering-evidence-studio.md`](../docs/ai-engineering-evidence-studio.md).

| Game | Dates (2026) | What it is | Reached | Size | What it taught |
|---|---|---|---|---|---|
| [Hold Fast](hold-fast/) | Sep 23 to Oct 10 | Naval game: your ship is your base, and only unbanked cargo can be stolen | Playable; 13 private stage versions (v28 to v235); never public | 50 scripts, 31,557 lines; 19 cycles | A correct process can still fail to ship. Nineteen cycles passed every gate and released nothing |
| [Heavyweight Harvest](heavyweight-harvest/) | Oct 10 to Oct 26 | Grow giant pumpkins that keep growing while you are away; fair games and a contest | **Public on Roblox** since Oct 11; latest verified v867 | 71 scripts, 59,901 lines; 21 published versions | One session can ship a game. Passing gates does not mean it is good to play |
| [Hype Drop](hype-drop/) | Oct 21 to Oct 28 | Rhythm clicker: tap on the beat until the drop | Playable, private, never staged | 36 scripts, 38,771 lines; 5 cycles | Generated 3D art and music at scale: what worked, and what the GPU could not do |
| [Hooked After Dark](hooked-after-dark/) | Nov 2 | Idle fishing game | Source and a headless test rig (52 of 52 tests); never run in Studio | 34 source files, 18 test files | A game can be tested outside the engine, up to a point |

Each folder holds:

| Folder | Contents |
|---|---|
| `src/` | Every script, mirrored from Studio |
| `docs/` | Architecture as the architect agent wrote it, the state file, the bug list, release notes, briefs |
| `agent-reports/` | One report per agent call, and gate results |
| `studio-build/`, `tests/`, `tools/`, `music/` | Where they exist: build chunks, drills, art and audio tooling |
| `screenshots/` | Stills from the build; for Hype Drop and Heavyweight Harvest, also the AI-generated concept images and the models made from them |

None of these four uses purchased kit source. Both Hold Fast's and Heavyweight Harvest's
blueprints record "KITS USED: none".

## What each one changed in the method

**Hold Fast** ran the full cycle from `CLAUDE.md` nineteen times. It produced the stage-proof
tooling (after the publisher agent twice sent me down a publish route that could not work), the
rule that the orchestrator reproduces a failure itself before specifying a fix, design rounds
checked by adversarial verifiers, and "dark" slices that ship switched off. A cycle cost about
10 million tokens and five hours. On October 10 I stopped it: "We struggle to release a project.
I want to switch it up." (S088)

**Heavyweight Harvest** was the answer: one game, designed, built, reviewed, tested and public in
one session of about 17 hours. Then I played it and wrote: "the ui feels like its meant to assist
the ai developer while building the game rather than for the user playing it" (S095). Every gate
had passed. The fix was structural, not cosmetic: a new `experience-designer` agent, a direction
board I choose from before anything visual is built, and two new gates, "fresh eyes" and "blind
play", which failed twice for real reasons before passing. Ten more drops followed. It also has
the first generated art that shipped (ten fair characters and a cat, made with Nano Banana 2 and
Meshy, then rebuilt as voxel rigs), a rejected video, and a rejected ad.

**Hype Drop** was built in parallel on a second PC. It is the one game where generated meshes ship
as they are ("Smooth Meshy everywhere"), under a cap I set of 1,000 credits; 976 were used. Its
soundtrack was to come from a local open music model (YuE2); 10 of 40 takes failed when the 16 GB
GPU ran out of memory, and nothing from that run is confirmed in the game.

**Hooked After Dark** tried the opposite test strategy: a headless rig that models Roblox's
behaviour so tests run outside Studio. It passes 52 of 52 and has never been run in the engine,
which is exactly the gap the rig cannot close.

**VoxelWars** inherited all of it: one-shot mode, the experience-designer and its boards, feature
switches, published-version proof, and the habit of playing every build myself.
