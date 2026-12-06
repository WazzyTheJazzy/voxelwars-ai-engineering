# Hype Drop

**Hook:** "Tap on the beat to hype your crowd until the beat DROPS and the arena erupts; every
upgrade is new stage gear that joins the show."

A rhythm clicker for Roblox, built 21 to 28 October 2026 on a second PC while Heavyweight Harvest
was being worked on in the first.

| | |
|---|---|
| Status | Playable after five cycles. Private. Never staged or made public |
| Size | 36 scripts, 38,771 lines; a 340-part map |
| Blueprint | [`docs/architecture.md`](docs/architecture.md); the first paper design is in [`docs/design-on-master/`](docs/design-on-master/) |
| Kits used | None. Seven modules were ported from Heavyweight Harvest |

## Architecture in brief

- The server validates every tap, with a per-second cap. Beat maths is shared code.
- "The server is the crowd": everyone's on-beat taps feed one shared drop.
- An upgrade is stage gear: one config row and one asset.
- Two modes: a shared arena and a solo story on reserved servers. Save schema v2 with a migration.

## Generated art and music

This is the one game where generated 3D models ship as they are. I set a cap of 1,000 Meshy
credits; 976 were used.

| What | Tool | Result |
|---|---|---|
| Style sheets, stage gear, venues, arena props | Meshy | In the build as smooth meshes. Concepts: [`screenshots/meshy-concepts/`](screenshots/meshy-concepts/) |
| A rigged DJ, crowd fans and two story characters with animation clips | Meshy rigging and animation | In the build. The first clips came out mirrored and were republished |
| Songs | YuE2, an open music model, run on my own GPU through Pinokio. Claude wrote the prompt packs: style tags and section-tagged lyrics, with a checker ([`music/`](music/)) | 40 takes; 10 failed with CUDA out of memory on a 16 GB card. Nothing from the run is confirmed in the game. The licence for commercial use is an open question I had not settled |

## Testing

Cycle 1: review PASS in three rounds, static gates clean, structural test PASS on run 2, play
session completed. Cycle 5: review PASS, gates PASS on 36 scripts, structural test 8 of 8 on run 4,
play session completed. Reports are in [`agent-reports/`](agent-reports/).

## What is missing here

Real app-window captures of these sessions: they ran on my laptop and were not captured there.

My prompts are here. The 53 I typed on the laptop for this game are L001 to L053 in
[`../../screenshots/prompts-laptop/`](../../screenshots/prompts-laptop/) (text:
[`../../docs/context/prompt-log-laptop.md`](../../docs/context/prompt-log-laptop.md)), exported from
that PC's transcripts on 6 December. The nine design prompts typed on the main PC are S155 to S166 in
[`../../screenshots/prompts-studio/`](../../screenshots/prompts-studio/).

[`docs/decisions/`](docs/decisions/) holds the 11 questions Claude put to me with my answers, and two
plans for the story mode. I rejected the first: "The story doesn't have any pressure or threat to make
the player want to actual help the world. If the enemy is friendly that somewhat defeats the purpose."
Claude rewrote it and I approved the second six minutes later.
