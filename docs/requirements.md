# VoxelWars: requirements

**How this page was made.** During the build, requirements lived in three places: Aiden's prompts,
the architecture documents, and the numbered decisions and asks in `project-records/state.json`.
No persona document and no user-story list was written at the time. This page was put together on
2026-12-06, for submission, from those records. Every row names its source, so a reader can check
that the requirement was real and was not invented afterwards. The personas in section 3 are the
one part with no earlier document behind them; their basis is given there.

Citations: `P###` is a prompt in `context/prompt-log.md`. `decisions[n]` and `ask n` are entries in
`project-records/state.json`.

## 1. Functional requirements

| ID | Requirement | Source | Proven by |
|---|---|---|---|
| F1 | A player can queue for any of six modes from the hub, and a match starts within a short wait even alone | `architecture/architecture.md` hook; P071 | checks C01 to C19, C128 |
| F2 | Empty seats are filled by bots tagged `[BOT]` that go through the same server rules as players | `architecture/architecture.md` line 16 | C17, C126, C127 |
| F3 | A real player who joins a queue takes a bot's seat | `architecture/architecture.md` | case tables in C17; two real clients not yet tested (ask 3) |
| F4 | Players place and break blocks on a grid; placement stops when the player looks away | P039 | TrainingHarness checks |
| F5 | The bow is held to draw and released to shoot | P044, `decisions[16]` | TrainingHarness; Aiden's play |
| F6 | Matches are first person with a crosshair | P039, `decisions[12]` | play pass |
| F7 | Matches pay Gold and XP into a saved account | `architecture/architecture-hub.md` | MetaHarness C20 onward |
| F8 | The hub offers classes, upgrades, a Locker, crates with odds shown before opening, an Index, leaderboards | `architecture/architecture-hub.md`, `decisions[8]` | MetaHarness; computer-player hub run |
| F9 | The hub is a town with buildings the player walks into | P058, `decisions[35]` | C122 walkthrough |
| F10 | A dressing room shows the character wearing each cosmetic before purchase | P095, `decisions[52]` | C133, C150 |
| F11 | Gems are bought with Robux; kits and cosmetics are bought with Gems | P023, P102, P104 | C151 (a Studio test purchase by Aiden) |
| F12 | On a phone the player can attack, place, shoot, crouch and bridge | P095 | Release 1 play passes; P099 "Tested on my phone, bridging works" |
| F13 | Bed Wars has team upgrades, generator tiers and a Play again button | Release 3 Wave 2 plan | C171 |
| F14 | Knockback, crits, jump arc and fall damage follow the reference game's feel | P220 | C170 |
| F15 | A new player's first match starts gently: bots hold back 60 s (120 s for a new player) | P163, `decisions[55]` | softer-start board; play pass |
| F16 | Progress is saved and survives a save-format change | `architecture/architecture-hub.md` | migration proofs, C154 |

## 2. Non-functional requirements

| ID | Requirement | Measure | Source | Proven by |
|---|---|---|---|---|
| N1 | Server authority | No game state changes on a client's word | `../CLAUDE.md` CONSTRAINTS | code review; remote-audit gate R1 to R3 |
| N2 | Every remote is rate limited and validates its input | Per-remote minimum gap; type, length and NaN checks | `../CLAUDE.md` | exploit-lint E5; review |
| N3 | Paid grants happen once and only on the server | One `ProcessReceipt` handler with a ledger | `../CLAUDE.md` | exploit-lint E1; remote-audit R2; C151 |
| N4 | Paid random items obey regional policy, failing closed | PolicyService checked before each paid roll | `../CLAUDE.md` | MetaHarness policy checks |
| N5 | No unfiltered player text | No TextBox and no free-text remote in the game | `architecture/architecture-hub.md` | grep in preflight |
| N6 | Save data is never lost or half-written | Operation-based `UpdateAsync` with a session lock | review finding HIGH #5 | schema gate S0 to S3; C154 |
| N7 | Server performance at 60 players | 95% of server frames at 55 Hz or better | ask 108; `decisions.md` 2026-11-24 | C174 load test |
| N8 | Memory on first visit to the dressing room | 150 MB GraphicsTexture peak or less | `decisions[53]` | playtester Test 7 |
| N9 | Phone usability | 44 px targets, 14 px text, HUD cover 20% (hub) and 26% (match) | P094, P210 | `99-mobile-check.luau`; Aiden's phone |
| N10 | Part and triangle budgets | See `project-plan.md` section 3 | architecture documents | ArenaHarness, WorldHarness |
| N11 | Code standard | `--!strict`; no lint error; formatted | `../CLAUDE.md` code conventions | Selene L1, StyLua F1 |
| N12 | Honest content label | Questionnaire answers match what the game does | `../CLAUDE.md` gates | Aiden rechecks before publish |
| N13 | A release can be rolled back | Every release names the version before it | release boards | published-versions reading |
| N14 | Test code cannot run on a live server | Every test hook asserts Studio | review | grep; Main loads harnesses only in Studio |

## 3. Personas

**Basis.** The game never had a persona document. Two things did exist: the economy model's two
player types ("Median, about 15 minutes a day" and "Engaged, 1 hour a day", in
`agent-reports/v1/roblox-architect-pricing-pass.md`), and Aiden's own play notes, which describe
real situations (alone on a server, on a phone, comparing the feel to the reference game). The four
personas below are built from those. They were written on 2026-12-06 and were not used to steer the
build; the decisions they summarise were.

| Persona | Who | Wants | The requirement that serves them |
|---|---|---|---|
| **Sam, alone on a new server** | 16, opens the game with no friends online | A match now, not an empty lobby | F1, F2, F15 |
| **Priya, on her phone** | 17, plays in short breaks, landscape, thumbs only | To fight and bridge without a keyboard, and to read the screen | F12, N9 |
| **Marcus, who knows the genre** | 19, has hundreds of hours in block-game PvP | Combat and bridging that feel right: bow draw, knockback, crouch at an edge | F4, F5, F6, F14 |
| **Dana, the collector** | 16, median player, about 15 minutes a day | Something to work toward, and to see a cosmetic on her character before paying | F7, F8, F10, F11, N4 |

A fifth stakeholder is real: **Aiden, the owner**, who needs each release to be safe to publish at
any moment and provable afterwards (N3, N6, N13).

## 4. User stories

Written 2026-12-06 from the recorded requests. Each acceptance line is a check that exists.

| # | Story | Acceptance | Origin |
|---|---|---|---|
| U1 | As Sam, I want a match to start when I am the only player, so I am not left waiting | A statue queue with one player starts with bots (C128); every mode starts from its statue | P071 |
| U2 | As Sam, I want to know which opponents are bots, so I am not misled | Every bot name starts `[BOT]`; bots never take a real user's name | `architecture.md` line 542 |
| U3 | As Sam, I want my first match to be gentle, so I am not beaten in the first seconds | Bots hold back 60 s, or 120 s for a new player | P163 |
| U4 | As Priya, I want buttons for attack, place and shoot, so I can play on a phone | Touch buttons round the jump button; real-input bridging 14 blocks in a line | P095 |
| U5 | As Priya, I want the HUD to leave the middle of the screen clear | Crowding budget passes in `99-mobile-check.luau` | P094, P210 |
| U6 | As Marcus, I want to hold the mouse to draw the bow and release to shoot | Hold-to-draw; a tap fires nothing | P044 |
| U7 | As Marcus, I want block placing to stop when I turn away | No block is placed off the aimed face | P039 |
| U8 | As Marcus, I want to crouch at an edge and bridge | Bridge assist and a crouch with a camera drop | P095 |
| U9 | As Dana, I want to see the odds before I open a chest | Odds are on the card before the open button | `decisions[8]` |
| U10 | As Dana, I want to try a hat on my own character before buying | The dressing room wears the item on the player's character | P095, `decisions[52]` |
| U11 | As Dana, I want a small purchase to leave enough Gems for a second item | Pricing pass: starter amounts cover a second buy | P167 |
| U12 | As Dana, I want my purchases and progress to still be there next time | Receipt ledger; migration keeps every key (C154) | `architecture-hub.md` |
| U13 | As a player, I want to walk into the shop rather than open a menu at a stall | Six walk-in buildings; C122 visits ten of them | P058 |
| U14 | As Aiden, I want to press Publish whenever the board says ready, without shipping test hooks | Clean-up and read-only preflight before the board says ready | `context/memory/aiden-publishes-on-gates-passed.md` |
| U15 | As Aiden, I want proof of what is live after I publish | Place-file chunk sizes match the mirror, with the previous version as a control | `testing.md` section 8 |

## 5. What is not met

Stated plainly, because a requirements page that claims everything is not useful:

- F3 and all two-player combat have never been run with two real people (ask 3, open).
- One real pass purchase on the live game has not been made (ask 16, open).
- N7 is measured in Studio on one PC, not on a live 60-player server.
- The game has been public only since 6 December 2026 (version 806), so no requirement has yet been tested by a real audience.
