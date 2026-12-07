# VoxelWars: project plan

This page gathers the plan in one place. The plan was not written as one document up front. It grew
in steps: a decision by Aiden, an architecture document from the architect agent, a plan-mode plan
for each release, and a numbered list of asks and decisions in `project-records/state.json`. The
sources are linked in each section.

## 1. Purpose

VoxelWars is a Roblox minigame network in a voxel style. One place holds six modes (Bed Wars,
Sky Wars, Duels, TNT Run, Spleef, Murder Mystery) and a Training arena, with a walk-in hub town
where the player spends what matches pay.

The hook, as the architect wrote it: "Six classic voxel minigames in one lobby, and a match always
starts: clearly tagged [BOT]s fill any empty seat, and they play by the same server rules as you."
(`architecture/architecture.md`, line 7)

The problem it answers: a new Roblox game has no players, so a multiplayer game cannot start a
match. Server-side bots that are labelled honestly let one player have a full match on day one.

## 2. Scope

In scope, and built:

| Area | What |
|---|---|
| Play | Seven mode modules, block building and breaking on a voxel grid, melee, bow, TNT, fall damage and crits |
| Bots | Server-owned bots that fill queues and go through the same server checks as players |
| Account | Gold, Gems, XP and level, classes, upgrades, crates with pity and shown odds, an Index, seasonal leaderboards |
| Hub | A town of six walk-in buildings; statues that join a queue |
| Cosmetics | A dressing room with 38 hand-modelled hats, capes and outfits, Class Kits, effects |
| Phone | Touch controls, bridge assist, a phone layout with a crowding budget |
| Store | Five Gem products and three passes; nothing above about $5 |
| Scale | Release 4 Wave A: arena spacing, a per-frame build budget, a load harness, for 60 players a server |

Out of scope, by decision:

- Player-to-player text, trading and gifting. The game has no free-text channel at all.
- Places joined by teleport. Teleports cost 5 to 15 seconds and do not run in Studio, so every mode
  stays in one place (`state.json` `decisions[1]`).
- Any Minecraft name, logo, texture, mob, sound or music. Release 3 takes mechanics only
  (`project-records/decisions.md`, 2026-11-23).
- An audience under 16. Roblox requires highly engaged players first (250 when this plan was written; the Creator Hub page showed 100 on 6 December 2026); the game has none yet.

## 3. Constraints

**Platform**

- The Studio MCP cannot save or publish a place, and Open Cloud cannot download one. So every
  release is a human Publish in Studio, proven afterwards (see `testing.md`, section 8).
- A script's Source cannot be written past 200,000 characters. The 15,653-line animation data
  module is installed from a file.
- Roblox thins particle effects on slow phones, so effects that must be seen are fired by the
  client's clock.

**Budgets** (all enforced by a check, not by intent)

| Budget | Limit | Where |
|---|---|---|
| Parts in the hub | 5,000 hard; the town uses 3,500 | `architecture/architecture-town.md` |
| Arena decor | 160 parts and 60,000 triangles a set | `architecture/architecture-arenas.md` |
| Texture memory, dressing room | 150 MB peak | playtester Test 7 |
| Bots | 16 a server, 6 a match, brain loop 5 Hz, 6 path computes a second | `src/ReplicatedStorage/Shared/Config.luau` |
| Server frames at 60 players | 95% at 55 Hz or better; 4 ms build budget a frame | `Config.Scale` |
| Phone UI | 44 px buttons, 14 px text, HUD covers at most 20% (hub) or 26% (match) | `studio-build/ui/99-mobile-check.luau` |

**People and machine**

- One person (Aiden) and one PC. Studio needs the display on and the GPU free; about a fifth of the
  prompts are coordination about that.
- A weekly usage limit on the AI plan. It stopped work for about three days (2026-10-30 to 11-02).
- Decisions that stay with Aiden: genre, publishing, pricing, the content questionnaire, any
  spending, any Studio action the tools cannot do (`../CLAUDE.md`, "AIDEN'S GATES").

## 4. Assumptions (recorded as assumptions)

- Originality is a known risk against the largest Bed Wars game on Roblox. The architect recorded
  the verdict as RISK and said it "follows from Aiden's genre choice" (`architecture/architecture.md`).
- The economy has no telemetry behind it: about 12 to 17 XP a minute and about 15 minutes of play a
  day for a median player (`agent-reports/v1/roblox-architect-pricing-pass.md`).
- Two real players fighting each other has never been tested. It needs a second person
  (`state.json` `waiting_on_aiden` id 3, still open).
- Performance has only been measured on one PC and one phone.

## 5. Method

One orchestrating Claude session (the "Game Master") runs a fixed cycle and hands each kind of work
to a specialist agent. Nothing an agent reports is accepted until the orchestrator has checked it in
Studio. The cycle, from `../CLAUDE.md`:

```
architecture -> creation -> code review (loop until PASS) -> UI polish
  -> structural test + script mirror + static gates -> play test -> record, commit -> human publish
```

VoxelWars ran in "one-shot" mode: its own folder, mirror, gates and reports, with the rule "cut
scope and design rounds, never verification" (`context/memory/oneshot-release-strategy.md`).

New work is built behind a feature switch that is on only in Studio. Aiden's gate turns it on for
live. From Release 3: every feature has its own switch, and a feature that fails its check twice
after a fix ships switched off (`project-records/decisions.md`, 2026-11-23). That rule came from
his deadline in prompt P220.

## 6. Schedule as it happened

| Dates (2026) | Milestone | Live version |
|---|---|---|
| Oct 28 | First build arrives from a chat session (27 scripts); review finds 19 issues; all fixed the same day; bots added | |
| Oct 29 | Hub and account layer; Gem products; questionnaire; first publish | v53 |
| Oct 29 to Nov 3 | Fidelity round (character rig, animation, materials), cartoon UI, 3D item icons | |
| Nov 4 to 9 | Polish slices 1 to 7: controls, bow, UI motion, audio, the town, the Vault, arena decor, class gear | |
| Nov 10 | Bot fixes; everything since v53 published; switches on | v447, v451, v460 |
| Nov 10 to 11 | Release 1 "Controls": touch buttons, bridge assist, crouch | v488 |
| Nov 11 to 22 | Release 2 "Wardrobe": dressing room, 38 wearables, effects, Class Kits, save format v4 | v561 to v757 |
| Nov 23 to 24 | Release 3: knockback, crits, fall damage; Bed Wars upgrades; TNT | v771, v782, v783, v787 |
| Nov 24 to 30 | Release 4 Wave A: scale to 60 players | v806 |
| Dec 1 | Release 4 Wave B (maps) built, switched off, not published | |

500 commits touch the game between 2026-10-28 and 2026-12-01. Version numbers jump because a Team
Create save also makes a place version.

## 7. Risks and how each was handled

| Risk | Handling |
|---|---|
| An agent says "done" and it is not | The orchestrator checks every claim in Studio; `../CLAUDE.md` "Trust, but verify" |
| A publish ships half-built work | Feature switches; a read-only preflight; proof of the live version from the place file |
| A save format change loses player data | One module owns the profile; the schema gate blocks an unversioned change; migrations proven on a real stored save |
| Real money is granted wrongly | One `ProcessReceipt` handler with a once-only ledger; see `security.md` |
| The AI's tests pass but the game feels wrong | Aiden plays each build; his notes become the next fix list |
| The usage limit stops work mid-build | Save at each slice end; resume agents rather than restart them |
| Borrowed names or art | Release 3 rule: mechanics only. Earlier look choices are an accepted risk, see README section 4 |

## 8. Plans for each release

The plan-mode plans that were saved are in `planning/`:

- `light-shaft-is-fine-federated-dolphin.md`: Slices 6 and 7 (arena decor, class gear)
- `typed-imagining-dragon.md`: Part A (bot fixes and the first big publish)
- `published-i-am-testing-rippling-moon.md`: Releases 1 and 2 (Controls, Wardrobe)

Each plan quotes Aiden's request, lists his answers as binding, and states the AI's own reading for
him to correct before approval.
