# Heavyweight Harvest

Formerly Giant Pumpkin Weigh-Off. **Public on Roblox since 11 October 2026:** [play it](https://www.roblox.com/games/94361761899405/Heavyweight-Harvest).

**Hook:** "Your pumpkin keeps growing while you're away." Each patch holds one giant that never
stops growing. Harvest when you like; it sells by weight. Around it: a ten-minute Weigh-Off contest,
a season, and fair games (a pumpkin-boat regatta, a tractor pull, kite flying, guess the weight).

| | |
|---|---|
| Status | Public. Latest verified live version v867. On hold since 26 October while I worked on retention |
| Size | 71 scripts, 59,901 lines (the first one-session build was 14 scripts) |
| Published versions | 21 |
| Blueprints | [`docs/architecture.md`](docs/architecture.md) and one per drop (`architecture-v2*.md`) |
| Release notes | `docs/release-*.md`, one per release |
| Kits used | None |

## How it was built

**One session.** Designed, built, reviewed, tested and made public in about 17 hours with 19 agent
calls. Three review lenses, six data drills, eight structural tests and a play-through all passed.

**Then I played it.** "The ui feels like its meant to assist the ai developer while building the
game rather than for the user playing it." The blueprint had specified the UI as a list of element
names and coordinates. Nobody owned what the player sees. Every gate had passed.

**The fix was to the method.** A new `experience-designer` agent; a direction board I choose from
before anything visual is built; and two new gates. "Fresh eyes" shows the game to an agent that
knows nothing about it. "Blind play" has one play it with no instructions. Fresh eyes failed twice,
for real reasons, before it passed. The brief that set this up is
[`docs/prompts/v2-player-first.md`](docs/prompts/v2-player-first.md).

**Ten drops followed**, from "Feel, goals and life" to "The fair's games".

## AI-generated art that shipped

The fair's ten characters and its cat, Marmalade, began as text.

1. An image model (Nano Banana 2, through Meshy) drew a concept picture of each: 11 pictures.
2. Meshy's image-to-3D model turned each picture into a textured model.
3. A Blender script baked each model to a voxel grid, and each was rebuilt as a voxel character
   rig to match the game's style. What a character held was lost in step 2 and added back by rule.

221 credits. Live in v686. The results are in
[`screenshots/meshy-voxelized/`](screenshots/meshy-voxelized/) and the scripts in
[`tools/meshy-folk/`](tools/meshy-folk/). Seven props (ducklings, a pumpkin boat, a pedal tractor)
went straight from text to 3D; the first batch was wrong and the prompts were rewritten
([`../../docs/prompt-engineering.md`](../../docs/prompt-engineering.md), section 2a).

## What went wrong

- The UI, above.
- A trailer that exaggerated the game was rejected by Roblox as not real gameplay. The AI had
  warned me; I chose the style.
- An ad campaign: the AI's own plan said it would read the numbers daily, and it did not. About
  $33 bought 14 plays before Roblox rejected the ad.
- "Gates passed" was announced before test helpers were removed, and I published at once. The
  order is now: review board first, clean-up last.
- Shipped defects that the agents' tests passed: a flickering inventory, a loading screen under a
  second long, a cart that drove backwards.

Cited record: [`../../docs/ai-engineering-evidence-studio.md`](../../docs/ai-engineering-evidence-studio.md).
Prompts: S088 to S228 in [`../../screenshots/prompts-studio/`](../../screenshots/prompts-studio/).
Folder notes written during the build: [`docs/README.md`](docs/README.md).
