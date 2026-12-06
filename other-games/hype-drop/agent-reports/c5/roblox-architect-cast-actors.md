# HYPE DROP — Architecture Document (cycle 5 addendum: story cast actors)
Cycle: 5 (HYPE DROP) | Studio: not provided (paper only; no Studio calls made) | Report path: T-Interactive/games/drop/reports/c5/roblox-architect-cast-actors.md
Architecture: T-Interactive/games/drop/reports/c4/roblox-architect-story.md (read in full, 1,183 lines) + src-mirror (StoryCast, StoryClient, Showtime story builder, CrowdFx story-rig cap, ClientState, AnimSync, DropClient boot order, Content, Balance, Assets, Main warnings), art/meshy/meshes.json rows rigs.Hoopla / rigs.Knox, reports/c4/world-builder-5-story-props.md, reports/c4/roblox-playtester-3-story.md | Task: TYPE C feature addendum to the story spec. Turn MC HOOPLA and KNOX from stand-ins into real story actors using their new Meshy rigs and moves.
Task type: C-HYBRID | Genre: rhythm clicker / incremental (HYPE DROP), story "Bring Back the Drop"
Feature: Story cast actors (HOOPLA and KNOX as Meshy rigs with their own moves)
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 4 (this feature changes no loop, metadata or place structure; the names HOOPLA and KNOX were searched in cycle 4; the looks are Aiden's picks of 2026-10-27)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 340 static under Workspace.Map and 710 client worst; this addendum adds 0 static parts and at most +2 client-local parts, because 3 rigs x (Root + Body) = 6 where the spec had 4; new worst 712)

## Overview
HOOPLA and KNOX become real client-local actors. They are cloned from `ReplicatedStorage.Assets.Rigs.Hoopla` and `Rigs.Knox` instead of FanRig stand-ins. Each one plays its own moves through a per-actor clip map. The map falls back to clips that are already published while an id is still "".

**Precedence.** This addendum beats the c4 story spec where they differ. Everything not named here stays in force word for word.

**Rulings made here** (for decisions.md):
1. **Looped actors never move.**
   - A looped actor holds its own rest pose, wears the visor and does the rigid nod.
   - It plays no Talk and no Block. This keeps the approved C1_1 note ("KNOX ... just stands still and deadpan").
   - It also matters technically: the visor is billboarded at a fixed offset from Body, so a 41° lean would slide it off his eyes.
   - KNOX's Block plays once he is freed, in C1_3, on "Five years I've been saying no.", right before his YES.
2. **HOOPLA always stands at DeckLeft.**
   - PIP moves to DeckRight in the Prologue. The GarageTV shot's eye sits at DeckRight (5, 10, −27), so a 6-stud actor there would put the camera inside his head.
   - In Chapter 1, PIP stands in the pit at a new camera-facing mark. The pit strip, 1.5 studs between the barricade and the front-row rigs, fits PIP (0.82 deep) but not HOOPLA (about 1.4).
3. **At most 3 rigs on stage** (`Story.ActorMax` 3, unchanged).
   - At most 2 rigs stand through a drop or free goal track, so the Low crowd keeps 4 near fans for the freeing feedback.
   - All 3 stand through the Club anthem (the party).
4. **The facing correction moves from `Balance.Story.RigYawOffset` into each Cast row** (`actor.facing`). FanRig clones face −Z at identity; `Assets.Rigs` face +Z.
5. **The scenes are fixed so every scene re-places its whole cast at 0.0.**
   - Until now, C1_2 and C1_3 relied on C1_1's placements, so a checkpoint resume or a Tour Log replay of C1_3 had no tower: towerDown did nothing.
   - The fix keeps the scene seconds unchanged, so the server holds are untouched.

## Feature Scope
- **Flavour:** C-HYBRID.
  - Client code and config: luau-scripter.
  - Client-local marks, shots, rig measurements and clip fit checks: world-builder. It makes no Workspace change.
- **Agents needed:**
  - luau-scripter (client and config only);
  - world-builder (projection, limb checks, visor measurements);
  - luau-reviewer (client scope);
  - roblox-playtester (Tests 4, 6, 7);
  - computer-player (the walkthrough below).
  - Not needed: ui-designer (no UI change). No server script, remote or schema change.
- **World changes:** no static part. There are 2 new StoryMarks rows, 1 new Shots row and 1 retuned Shots row. All are client-local placement.
- **Current actuals:**
  - 36 game scripts (1,273,643 B, c4 playtester);
  - Workspace.Map 340 static parts;
  - effects-Low animators with playing tracks: arena 7, P1 7, C1_1 7 steady and 8 peak (PIP + KNOX);
  - GraphicsTexture 67.2 MB of 160 on Low.
- **Precondition (the separate runner, in flight):**
  - `ReplicatedStorage.Assets.Rigs.Hoopla` (6 studs) and `Rigs.Knox` (about 6.7 studs) exist, built like `Rigs.Volt`: Root + Body MeshPart + AnimationController > Animator, faces +Z, feet at y 0, 24 bones including `Head` and `headfront`.
  - The 6 moves are published. Knox_Block and Knox_Yes carry the legs fold at import, per their meshes.json notes.

## Feature Design

### 1. Content changes

**Types** (Content.luau, exact):
```lua
export type CastActor = {
	asset: string, folder: string, scale: number, tint: string,
	facing: number, -- degrees the template turns so mark yaw 0 faces +Z: FanRig clones 180, Assets.Rigs and props 0
	visorDrop: number?, -- studs below the mesh top (at scale 1) of the LoopVisor's centre; nil = 0.75 (FanRig)
	visorWidth: number?, -- LoopVisor width in studs at scale 1; nil = 1.1 (FanRig)
}
-- An actor state a scene or a line can ask for. kind: Values.ActStance (a loop the actor stands in),
-- ActPose (a held still frame), ActMove (a one-shot). fallback: an Anims key played when the actor
-- has no row for the state or its clip is unpublished ("" = see the rules below).
export type ActorState = { id: string, kind: string, fallback: string }
-- One actor's clip for one state. fromSeconds: where a move starts or which frame a pose holds;
-- restStart: the played frame at fromSeconds is the rest pose (short fade) or not (long fade);
-- phaseBeats: a stance's loop phase (two actors on one clip never move in lockstep).
export type ActorClip = { cast: string, state: string, key: string, fromSeconds: number, restStart: boolean, phaseBeats: number }
```

**Values** (+):
- `ActStance = "stance"`, `ActPose = "pose"`, `ActMove = "move"`;
- `StateIdle = "idle"`, `StateDance = "dance"`, `StateStill = "still"`, `StateTalk = "talk"`. Code reads only these four state ids; gasp, hype, block and yes exist only as rows.

**Cast** (edit the `actor` field of every row; the row order is unchanged):

| id | asset | folder | scale | tint | facing | visorDrop | visorWidth |
|---|---|---|---|---|---|---|---|
| volt | "" | "" | 1 | "" | 0 | nil | nil |
| hoopla | "Hoopla" | "Rigs" | 1 | "" | 0 | 0.95 (start) | 1.0 (start) |
| pip | "FanRig_B" | "Crowd" | 0.85 | "SunsetOrange" | 180 | nil | nil |
| knox | "Knox" | "Rigs" | 1 | "" | 0 | 0.5 (start) | 1.0 (start) |
| frost, plume | "" | "" | 1 | "" | 0 | nil | nil |
| tarp, streetspeaker, garagetv, looptower | as now | "Story" | 1 | "" | 0 | nil | nil |

- **Scale 1:** the rigs are imported at their story heights, and their own textures carry the colours, so there is no tint.
- **The start visor values are guesses.** world-builder measures both rigs on the held still pose: the eye line below the mesh top, and the head width + 0.2. The Game Master patches the rows.

**ActorStates** (new table, append only):

| id | kind | fallback | Why the fallback |
|---|---|---|---|
| idle | stance | "" | keep the current loop (a rig with none holds its still pose, rule M1) |
| dance | stance | Crowd_Dance | today's freed loop |
| still | pose | "" | today's looped path: Crowd_Groove looped and frozen |
| talk | move | "" | no move: the line carries it |
| gasp | move | Rival_Spin | the same Meshy library move (316), published on VOLT's 1.7 m rig |
| hype | move | Crowd_HandWave | the Celebrate mood's clip |
| block | move | Rival_Challenge | the same Meshy library move (409), published, legs fixed |
| yes | move | Crowd_FistPump | the Hey mood's clip |

**ActorClips** (new table, append only). Lookup `Content.ActorClipByCast[castId][stateId]`.

| cast | state | key | fromSeconds | restStart | phaseBeats |
|---|---|---|---|---|---|
| hoopla | idle | Rival_Groove | 0 | true | 0 |
| hoopla | dance | Rival_Groove | 0 | true | 0 |
| hoopla | still | Hoopla_Talk | 0.2 | true | 0 |
| hoopla | talk | Hoopla_Talk | 0.3 | true | 0 |
| hoopla | gasp | Hoopla_Gasp | 1.0 | false | 0 |
| hoopla | hype | Hoopla_Hype | 0.1 | true | 0 |
| knox | idle | Rival_Groove | 0 | true | 6 |
| knox | dance | Rival_Groove | 0 | true | 6 |
| knox | still | Knox_Talk | 0.2 | true | 0 |
| knox | talk | Knox_Talk | 0.3 | true | 0 |
| knox | block | Knox_Block | 0.3 | true | 0 |
| knox | yes | Knox_Yes | 0.5 | true | 0 |

- **Rival_Groove for idle and dance:** VOLT's groove was fixed for a 1.7 m rig with the same 24 bones. Crowd_Groove "only half fits" a 1.7 m rig (meshes.json, VOLT).
- **Gasp from 1.0 s:** this trims the hands-on-head hold to 1.4 s, so it reads as "whoa" and not as a headache.
- **PIP has no rows:** every state falls back, so he behaves exactly as today.

**Anims** (+6, appended). Timing is kept in Content.Anims like every other clip; `beatsPerLoop` 1 means no beat structure, which satisfies Main's A3 #8 check.
```lua
{ key = "Hoopla_Talk", beatsPerLoop = 1, hitSeconds = 0.6, looped = false, priority = "Action", rmKey = "Hoopla_Talk", rmDamped = true },
{ key = "Hoopla_Gasp", beatsPerLoop = 1, hitSeconds = 3.2, looped = false, priority = "Action", rmKey = "Hoopla_Talk", rmDamped = true },
{ key = "Hoopla_Hype", beatsPerLoop = 1, hitSeconds = 0.8, looped = false, priority = "Action", rmKey = "Hoopla_Talk", rmDamped = true },
{ key = "Knox_Block", beatsPerLoop = 1, hitSeconds = 0.8, looped = false, priority = "Action", rmKey = "Knox_Block", rmDamped = true },
{ key = "Knox_Talk", beatsPerLoop = 1, hitSeconds = 0.6, looped = false, priority = "Action", rmKey = "Knox_Talk", rmDamped = true },
{ key = "Knox_Yes", beatsPerLoop = 1, hitSeconds = 1.4, looped = false, priority = "Action", rmKey = "Knox_Yes", rmDamped = true },
```
`hitSeconds` is the gesture's peak, for authoring only: acting moves are not beat-cued.

**Animation ids** follow the game's one convention:
- `Config.Assets.Animations` gains `Hoopla_Talk = ""`, `Hoopla_Gasp = ""`, `Hoopla_Hype = ""`, `Knox_Block = ""`, `Knox_Talk = ""`, `Knox_Yes = ""`.
- When the runner publishes them, each "" becomes a full `"rbxassetid://<n>"` literal, so Foreman C3 sees it.
- Each id also goes into `T-Interactive/games/drop/content/assets.json` `verified`, and into meshes.json `robloxAnimationId`.
- While an id is "", Main's existing "unpublished" boot warning lists it and the fallback plays. Do not invent numbers.
- Update the Assets header comment: "No id is "" any more" is no longer true.

**StoryMarks** (+2, appended; booth-relative; y = feet; yaw 0 faces +Z after `facing`):

| id | x | y | z | yaw | Use; what world-builder verifies |
|---|---|---|---|---|---|
| WingLeft | −10.5 | 4 | −28 | 90 | HOOPLA's P2 entrance (faces +X, toward centre). Clear of StackL (x −11.25..−6.75, z −23.19..−19.31), the StreetSpeaker prop (−10.5, 4, −37.5) and every venue-1 gear box; the stage deck exists there; the 0.8 s path to DeckLeft is clear |
| PitCheer | 0 | 0 | −15.3 | 0 | PitFront's spot facing the camera: PIP in Chapter 1. The footprint clears the barricade (z −17..−16) and the front-row rigs (z −14, x ±2) as PitFront does (0.29 / 0.84) |

**Shots** (+1, appended; 1 retuned):

| id | frame | eye | look | fov | Note |
|---|---|---|---|---|---|
| HooplaClose (new) | booth | {−2, 10, −15} | {−5.6, 8.1, −27} | 40 | KnoxClose mirrored onto DeckLeft. HOOPLA's head (about y 9.4) lands at screen y .36. Clear of StackL and the haze on the ray. Eye ≥ 1 stud from any part |
| KnoxClose (retune) | booth | {2, 10, −15} | {5.6, 8.9 (start; was 8.1), −27} | 40 | The new KNOX's head is about 0.8 studs higher than the FanRig_D stand-in. Retune to head y .36 |

world-builder also re-projects StoryWide with HOOPLA at DeckLeft and KNOX at DeckRight: heads in .25-.45, nothing important below .70.

**Load asserts** (Content, beside the story block):
- **ActorStates:** ids are unique; kind is one of the three Act* values; fallback is "" or an Anims key; idle, dance, still and talk exist with the kinds stance, stance, pose and move.
- **ActorClips:**
  - cast is a speaker Cast row with `actor.asset ~= ""`;
  - state is an ActorStates id and key is an Anims key;
  - fromSeconds ≥ 0 and phaseBeats ≥ 0;
  - no duplicate (cast, state).
- **Cast:** `facing` is a number in −360..360; visorDrop is nil or ≥ 0; visorWidth is nil or > 0.
- **Actor step arg** is one of:
  - an actorArgs value ("", loop, free, leave);
  - an Anims key;
  - an ActorStates id whose kind is not `pose` (still is reached only through `loop`).

**Balance.Story:**
- **Remove** `RigYawOffset`. Its 180 now lives in PIP's `actor.facing`.
- **Add:**

| Key | Default | Read by | Why |
|---|---|---|---|
| ActFadeSeconds | 0.25 | StoryCast | a move whose played frame starts at rest fades in, and every move fades out, this fast |
| ActNoRestFadeSeconds | 0.6 | StoryCast | a move that starts away from the rest pose (Gasp, hands to head) blends in slowly |
| TalkMinSeconds | 1.5 | StoryCast | fast taps through one speaker's lines never restart Talk more often than this |
| MoveLogEntries | 24 | StoryCast | size of the StoryMoveLog test hook |

### 2. Scene changes
The scene seconds are unchanged (P2 26, P3 27, C1_1 35, C1_2 20, C1_3 36), so the SetService holds and Main's hold check are untouched. The full revised step lists are below; **NEW** and **CHANGED** mark the edits, and every other row is as built. P0, P1, R_Free and R_Boss are unchanged. HOOPLA in P0 stays a voice and portrait: there is no booth, so StoryCast places nothing.

**Cast placement:**

| Span | HOOPLA | KNOX | PIP | Rigs |
|---|---|---|---|---|
| P1, warmup track | — | — | PitFront (as built) | 1 |
| P2 0-4.6 | — | — | PitFront, freed at 0.3 | 1 |
| P2 4.6 → end; groove track; P3; bounce anthem | WingLeft → DeckLeft (enters 4.6) | — | PitFront → **DeckRight** at 22.0 | 2 |
| C1_1 0-30.8 | DeckLeft | DeckRight, looped | **PitCheer** | 3 |
| C1_1 30.8 → end; neon track; C1_2; bounce track | leaves 30.8 (off camera) | DeckRight, looped | PitCheer | 2 |
| C1_3 0-23.6 | — | DeckRight, looped, freed at 2.6 | PitCheer | 2 |
| C1_3 23.6 → end; groove anthem | DeckLeft (enters 23.6, off camera) | DeckRight, dance | PitCheer | 3 |

Every entrance and exit inside a scene happens off camera, except P2, where the shot follows him in. The 30.8 exit and the 23.6 entrance fall inside the VoltWall shot (eye (0, 19, −4), pitched up). DeckLeft is about 9.5° below its frame.

**P2 · First Free**

| at | kind | ref | speaker | arg | |
|---|---|---|---|---|---|
| 0.0 | shot | PitHero | | cut | |
| 0.0 | actor | PitFront | pip | loop | |
| 0.3 | fx | free | pip | | |
| 0.3 | actor | PitFront | pip | free | |
| 0.3 | sfx | FreedChime | | | |
| 1.0 | line | P2_Pip1 | pip | | |
| 4.6 | sfx | DoorBurst | | | |
| 4.6 | shot | HooplaClose | | | NEW (eased 0.6 s) |
| 4.6 | actor | WingLeft | hoopla | gasp | NEW: spawns in the wing; idle stance, then Gasp |
| 4.6 | actor | DeckLeft | hoopla | | NEW: moves in over 0.8 s (a cut under Reduced Motion) |
| 4.8 | line | P2_Hoopla1 | hoopla | | Talk suppressed (Gasp playing) |
| 9.0 | actor | DeckLeft | hoopla | hype | NEW |
| 9.0 | line | P2_Hoopla2 | hoopla | | Talk suppressed (Hype) |
| 13.0 | actor | GarageTV | garagetv | | |
| 13.0 | shot | GarageTV | | | |
| 13.6 | fx | tvOn | garagetv | volt | |
| 14.0 | line | P2_Volt1 | volt | | |
| 18.0 | line | P2_Volt2 | volt | | |
| 22.0 | fx | tvOff | garagetv | | |
| 22.0 | actor | | garagetv | leave | |
| 22.0 | actor | DeckRight | pip | Crowd_Groove | CHANGED: DeckLeft → DeckRight |
| 22.0 | shot | | | | |
| 22.6 | line | P2_Pip2 | pip | | |
| 26.0 | wait | | | | |

Gasp beats: hands on head 4.6-6.0, arms wide 6.8-7.6 ("Who did that?!"). Hype: arms overhead 9.7-11.0 ("Name's MC HOOPLA").

**P3 · Garage Gig**

| at | kind | ref | speaker | arg | |
|---|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut | |
| 0.0 | crowd | Celebrate | | | |
| 0.0 | actor | DeckRight | pip | Crowd_Dance | CHANGED: DeckLeft → DeckRight |
| 0.0 | actor | DeckLeft | hoopla | idle | NEW (re-place: a resume at the groove checkpoint has no HOOPLA) |
| 0.5 | actor | DeckLeft | hoopla | hype | NEW |
| 0.5 | line | P3_Pip1 | pip | | |
| 4.5 | line | P3_Hoopla1 | hoopla | | Talk |
| 8.5 | line | P3_Hoopla2 | hoopla | | Talk |
| 12.5 | line | P3_Hoopla3 | hoopla | | Talk |
| 16.5 | line | P3_Pip2 | pip | | |
| 20.5 | actor | DeckLeft | hoopla | hype | NEW ("Play it LOUD!") |
| 20.5 | line | P3_Pip3 | pip | | |
| 24.5 | crowd | | | | |
| 24.5 | shot | | | | |
| 25.0 | fx | anthemCard | | | |
| 27.0 | wait | | | | |

**C1_1 · Velvet Rope**

| at | kind | ref | speaker | arg | |
|---|---|---|---|---|---|
| 0.0 | shot | StoryWide | | cut | |
| 0.0 | crowd | Looped | | | |
| 0.0 | actor | DeckRight | knox | loop | now Rigs.Knox: still pose + visor + nod |
| 0.0 | actor | PitCheer | pip | Crowd_Groove | CHANGED: DeckLeft → PitCheer |
| 0.0 | actor | DeckLeft | hoopla | idle | NEW |
| 0.0 | actor | TowerBack | looptower | | |
| 0.5 | line | C1_1_Hoopla1 | hoopla | | Talk (on camera) |
| 4.5 | shot | KnoxClose | | | |
| 5.0 | line | C1_1_Knox1 | knox | looped | no move: looped |
| 9.0 | line | C1_1_Pip1 | pip | | |
| 13.0 | shot | TowerClose | | | |
| 13.4 | fx | towerPulse | looptower | | |
| 14.0 | line | C1_1_Hoopla2 | hoopla | | Talk (off camera) |
| 18.0 | line | C1_1_Hoopla3 | hoopla | | Talk (off camera) |
| 22.0 | wall | volt | | intro | |
| 22.0 | shot | VoltWall | | | |
| 23.0 | line | C1_1_Volt1 | volt | | |
| 27.0 | line | C1_1_Volt2 | volt | | |
| 30.8 | actor | | hoopla | leave | NEW (off camera) |
| 31.0 | wall | | | | |
| 31.0 | shot | | | | |
| 31.0 | crowd | | | | |
| 31.4 | line | C1_1_Knox2 | knox | looped | no move |
| 35.0 | wait | | | | |

**C1_2 · Crack in the Loop.** Add two rows after `0.0 actor DeckRight knox loop`:
- `0.0 actor PitCheer pip Crowd_Groove` (NEW, re-place);
- `0.0 actor TowerBack looptower ""` (NEW, re-place; towerFlicker at 0.4 needs it).

Every other row is unchanged. `5.4 C1_2_Knox1 looped` plays no move. HOOPLA does not appear.

**C1_3 · Tower Down**

| at | kind | ref | speaker | arg | |
|---|---|---|---|---|---|
| 0.0 | shot | TowerClose | | cut | |
| 0.0 | crowd | Celebrate | | | |
| 0.0 | actor | TowerBack | looptower | | NEW (re-place) |
| 0.0 | actor | DeckRight | knox | loop | NEW (re-place: looped until 2.6) |
| 0.0 | actor | PitCheer | pip | Crowd_Dance | NEW (re-place) |
| 0.5 | fx | towerDown | looptower | | |
| 0.5 | sfx | TowerDown | | | |
| 2.4 | shot | KnoxClose | | | |
| 2.6 | fx | free | knox | | |
| 2.6 | actor | DeckRight | knox | free | visor off, dance stance, hop |
| 3.4 | actor | DeckRight | knox | block | NEW (wag 3.9-5.0, "saying no"; at rest by 6.9) |
| 3.4 | line | C1_3_Knox1 | knox | | Talk suppressed |
| 7.4 | actor | DeckRight | knox | yes | NEW (fists up 8.3-12.6; ends about 15.5) |
| 7.4 | line | C1_3_Knox2 | knox | | Talk suppressed |
| 11.4 | line | C1_3_Pip1 | pip | | |
| 15.4 | wall | volt | | lose | |
| 15.4 | shot | VoltWall | | | |
| 16.0 | line | C1_3_Volt1 | volt | | |
| 20.0 | line | C1_3_Volt2 | volt | | |
| 23.6 | actor | DeckLeft | hoopla | idle | NEW (off camera) |
| 24.0 | wall | | | | |
| 24.0 | shot | StoryWide | | | |
| 24.4 | actor | DeckLeft | hoopla | gasp | NEW (arms wide 26.6-27.4) |
| 24.4 | line | C1_3_Hoopla1 | hoopla | | Talk suppressed |
| 28.4 | line | C1_3_Knox3 | knox | | Talk |
| 32.4 | line | C1_3_Pip2 | pip | | |
| 35.6 | crowd | | | | |
| 35.6 | shot | | | | |
| 35.6 | actor | | looptower | leave | |
| 35.8 | fx | anthemCard | | | |
| 36.0 | wait | | | | |

**The Low cap** (CrowdFx unchanged: on effects Low, near fans = `NearRigsLow` 6 − story rigs; cap 8):

| Span | Count |
|---|---|
| Arena | 6 near + DJ = 7 |
| P1 | 5 near + PIP + DJ = 7 |
| Prologue with 2 rigs | 4 near + 2 + DJ = 7 |
| C1_1 0-22 (3 rigs) | 3 near + 3 + DJ = 7 |
| C1_1 22-30.8 (VOLT on the wall) | 3 + 3 + DJ + VOLT = 8 |
| C1_2 / C1_3 wall steps (2 rigs) | 4 + 2 + DJ + VOLT = 8 |
| C1_3 23.6-24.0 | 3 + 3 + DJ + VOLT = 8 |
| Club anthem (3 rigs) | 7 |

Nothing exceeds 8.

### 3. Rules for the moves
- **M1. A rig always has a stance.**
  - On spawn, a rig loops its `idle` row. Its first clip starts on StoryCast's next onRender (rule M9).
  - A rig with no playable stance and no loop running holds its `still` pose (no visor, no nod). It is never left in its A-pose bind pose.
  - PIP keeps today's behaviour: his scene arg sets his loop.
- **M2. Talk.** When a line step runs, `StoryCast.speak(speaker)` plays the speaker's `talk` move, once per line, only when all of these hold:
  - the actor is on stage and is a rig;
  - it is not looped;
  - no explicit move of that actor is playing;
  - at least `Story.TalkMinSeconds` have passed since its last Talk.

  Talk is never logged as a fallback: talk's fallback is "". PIP, VOLT and absent actors get nothing.
- **M3. Explicit moves.** An actor step whose arg is a move id (gasp, hype, block, yes, talk) plays once over the stance.
  - Talk never cuts an explicit move.
  - A newer explicit move or Talk first stops the actor's current one (`AnimSync.stopShot`, `Anim.FadeSeconds`), so two Action tracks never blend 50/50.
- **M4. Fades.**
  - A move starting at rest (`restStart` true) fades in over `Story.ActFadeSeconds` (0.25).
  - Gasp (`restStart` false, from 1.0 s, hands on head) fades in over `Story.ActNoRestFadeSeconds` (0.6).
  - Every move fades out over `ActFadeSeconds`, ending at its clip end.
  - Moves play at their own speed (1.0), not on the beat grid: scenes have no music clock.
- **M5. Looped** (arg `loop`):
  - stops any move;
  - holds the actor's `still` row: its own rest frame at `fromSeconds`, Priority Idle;
  - shows the cyan LoopVisor at `top − visorDrop × scale`, `visorWidth × scale` wide;
  - does VOLT's rigid nod (`Story.LoopNodStuds` at `Story.LoopBpm`, os.clock).

  A looped actor gets no Talk and no move steps: they are ignored, and the Content rows avoid them. With no still row, or an unpublished clip, it takes today's path: Crowd_Groove looped and frozen.
- **M6. Freed** (arg `free`):
  - releases the pose and takes the visor off;
  - unfreezes and loops the actor's `dance` stance (fallback Crowd_Dance);
  - hops once (`Crowd.JumpStuds` over `Story.FreedHopBeats`).

  Moves are allowed at once after it.
- **M7. Skip and instant end state.** Marks (as cuts), stances, poses, loop, free, visor and leave apply. Moves and Talk are dropped, because they are only seen.
- **M8. Fallback order** for a state:
  1. the actor's own row, when `AnimSync.available(key)`;
  2. the ActorStates `fallback` key, with the row's `fromSeconds` and `restStart` when a row exists, else 0 and true;
  3. nothing.
- **M9. The Low cap holds even for a frame.**
  - A newly spawned rig raises `ClientState.setStoryRigs` at once, but its first clip starts on StoryCast's next onRender.
  - DropClient's order runs CrowdFx before StoryCast, so a near fan is already demoted by then.
  - A pending arg is replaced only by a non-empty arg: the P2 move step's "" keeps the pending Gasp.
- **M10. Reduced Motion** (AnimSync's `rmKey` rows; moves at `Anim.RmWeight` 0.5 when damped):

| Move | Under Reduced Motion |
|---|---|
| Hoopla_Talk, Knox_Talk | the same clip at weight 0.5 (smaller gestures) |
| Hoopla_Gasp | Hoopla_Talk at 0.5, from 0 (no hands to head, no arms flung wide) |
| Hoopla_Hype | Hoopla_Talk at 0.5, from 0 (no overhead waving) |
| Knox_Block | the same clip at 0.5 (half the lean and wag) |
| Knox_Yes | the same clip at 0.5 (half the arm height and torso twist) |
| Still pose | unchanged: a still frame has no motion |
| Stances, nod, hop, mark moves | Rival_Groove damped (its row); no nod; no hop; WingLeft → DeckLeft is a cut |

When Reduced Motion maps a move to another row, that row starts at 0. Toggling it mid-move leaves the started track alone; loops re-play as today.

### 4. Seams for the scripter

**AnimSync** (additive; existing functions unchanged):
- `act(binding, key, fromSeconds, fadeIn, fadeOut): AnimationTrack?`
  - A one-shot of the played row (rmKey under Reduced Motion; a mapped row starts at 0) at speed 1, Looped false, Priority from the row, weight 1 or `Anim.RmWeight`.
  - It is added to `binding.shots` with `natural = true, fadeOut, stopping = false`, so freeze, stopShot and unbind apply. onTrack never touches a started shot.
  - In onRender, a natural shot with `TimePosition ≥ Length − fadeOut` calls `track:Stop(fadeOut)` once.
  - It returns nil when the key cannot play.
- `hold(binding, key, atSeconds): AnimationTrack?`
  - Stops the loop, then loads its own AnimationTrack for key (not shared with `binding.tracks`).
  - Plays it Looped false at speed 0 with `Anim.FadeSeconds`, `TimePosition = atSeconds`, Priority Idle, and stores it in `binding.holdTrack`.
  - onReducedMotion leaves it alone.
- `unhold(binding)`: stops it with `Anim.FadeSeconds` and destroys it. unbind and stopAll also unhold.

**ClientState:**
- `buildVisor(adornee, topAbove, scale, dropStuds: number?, widthStuds: number?)`: nil means today's 0.75 and 1.1, so CrowdFx's calls are unchanged.
- `actorClip(castId, stateId): ActorClip?` and `actorState(stateId): ActorState?`, maps built once at load.

**StoryCast:**
- `markCFrame = CFrame.new(cx + x, y, z) * CFrame.Angles(0, rad(mark.yaw + actor.facing), 0)` for rigs and props alike. The `Story.RigYawOffset` branch goes.
- Actor gains `acting: string?` (the key of the move or talk running), `actingTrack: AnimationTrack?`, `explicit: boolean`, `talkAt: number`, `held: boolean`, `pendingArg: string?`.
- `applyArg` covers `loop`, `free`, stance ids, move ids, raw Anims keys (today's behaviour, looped false) and "" (props, or a mark-only move), per rules M1-M9. It takes `instant` (rule M7).
- New `StoryCast.speak(castId)` (rule M2).
- **Test hooks** (local, via `ClientState.hookAttribute`; gameplay never reads them):
  - each actor model gets `CastId`, `MarkId`, `ActorTemplate` ("Rigs.Hoopla"), `ActorState` (idle, dance, still or anim) and `ActorClip` (the last played key, from `track.Animation.Name`);
  - ShowGui gets `StoryRigs` (= storyRigs), `StoryMoveLog` (the last `Story.MoveLogEntries` entries `"<castId>:<state>:<playedKey>"` joined by ";", newest last, never reset) and `StoryMoveCount`.
  - Log states: idle, dance, still, talk, gasp, hype, block, yes, and "anim" for a raw Anims key.

**Showtime:**
- `showLine` calls `StoryCast.speak(step.speaker)` right after the StoryLine hook.
- The `StoryCastApi` type gains `speak: (castId: string) -> ()`.
- The instant path already passes `instant` to place.

**Main (optional, LOW):** the cast-template boot warning also notes a template with no Animator.

**What must NOT change:**
- **Arena behaviour.** AnimSync's existing functions and timing, CrowdFx, StageFx, DropClient, every server service, the remotes (10) and PlayerSchema v2 stay as they are.
- **The Low cap rule.** CrowdFx subtracts `ClientState.storyRigs()` from `NearRigsLow` on Low. `Story.ActorMax` stays 3 and `Story.VisorMax` 24.
- **Lines.** The 60-character line cap and every Copy line stay; this feature adds no Copy key. No scene's seconds change.
- **PIP and the rest.** PIP's look, clips and loop/free behaviour (only his Prologue and Ch.1 marks move), the VOLT wall and the Rivals rows stay. Content rows stay append only, with no reorder.

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| Content (ReplicatedStorage.Shared.Config) | Cast actor {asset, folder, scale, tint}; 7 marks; stand-in KNOX; HOOPLA portrait only | Types, Values, Cast actor fields, ActorStates, ActorClips (+ByCast), 6 Anims, 2 StoryMarks, 1 Shot, KnoxClose retune, P2/P3/C1_1/C1_2/C1_3 steps, load asserts (section 1) | — | An Edit-mode require may return the old table (KNOWN GOTCHAS): verify by `.Source` or in play |
| Assets | 27 published Animations | +6 keys at "" until the runner's ids land; header comment | — | "" passes Main's id check and is listed as unpublished; the fallback plays |
| Balance | Story.RigYawOffset 180 | −RigYawOffset; +ActFadeSeconds, ActNoRestFadeSeconds, TalkMinSeconds, MoveLogEntries | — | grep: only StoryCast read RigYawOffset |
| AnimSync | loops, beat cues, freeze | +act, +hold/unhold, natural-shot fade-out in onRender, binding.holdTrack | Balance.Anim | a hold uses its own track, so Hoopla_Talk can be held and acted on the same rig; unbind stops everything |
| ClientState | buildVisor(adornee, topAbove, scale) | optional dropStuds and widthStuds; actorClip and actorState lookups | Content | CrowdFx's calls pass nil, so fan visors are unchanged |
| StoryCast | FanRig clones; yaw + RigYawOffset; Crowd_Groove frozen for loop; Crowd_Dance for free | Section 4 and rules M1-M9; hooks | Content (Cast, ActorClips, ActorStates, StoryMarks), Balance.Story | ids "" → fallbacks; template missing → existing warnOnce, portrait only; booth or StoryActive change → clear (unbind) |
| Showtime | showLine shows the portrait and text | + `StoryCast.speak(step.speaker)` | — | StoryCast absent → skip, as for actor steps |
| Main (optional) | warns when a cast template is missing | also warns when it has no Animator | Assets | warning only |

## Data Flow and Config (new rows only)
- **Remotes:** none. No server code changes, and the server never sees actors (client-local by design).
- **Server → client pushes:** none new.
- **Config:** the Balance.Story rows, Content tables and Assets keys in Feature Design section 1.

## Existing System Interactions
- **CrowdFx:** the near-fan reassign follows `StoryRigs` on Low. 3 rigs leave 3 near fans, and rule M9 keeps the overlap at zero. Looped moods and visors on fans are unchanged.
- **AnimSync:**
  - Reduced Motion re-plays loops only, never acts or holds.
  - onTrack drops only unstarted cues; acts start at once.
  - freeze is unused for held actors.
  - Preload picks up the 6 ids once they are set.
- **Showtime:**
  - Tap-advance can bring a line early. Talk then still obeys rule M2: an explicit move playing suppresses it, which is expected.
  - Skip applies the end state (rule M7).
  - A Tour Log replay clears its actors at the end. With the re-places, C1_2 and C1_3 replays now show the tower, PIP and KNOX.
- **StageFx wall:** VOLT's RivalView rig counts as 1 animator while shown. Entrances and exits are timed inside the VoltWall shots, and the counts in section 2 include it.
- **StoryService / SetService:** untouched; holds are `seconds + grace`, and the seconds are unchanged.
- **Main boot:** the unpublished-id warning lists the 6 keys until they are filled; the existing cast-template warning covers missing rigs.
- **Texture memory:** two character rigs (C1024 N1024 MR512 each) add about 25 MB on Low: 67 → about 92 of 160.

## Build Order
1. **Game Master.** Confirm the runner's import:
   - `Rigs.Hoopla` and `Rigs.Knox` structure: Root, Body MeshPart, AnimationController > Animator, faces +Z (`headfront.z > Head.z`), feet y 0, heights about 6 and 6.7;
   - the 6 ids published and fetched back, with the legs fold on Knox_Block and Knox_Yes.

   Record the ids for step 3. If ids are missing, step 3 proceeds with "" and the walkthrough reports FALLBACK.
2. **world-builder** (Edit and a short play session for clip stepping; no Workspace change; can run beside step 3a):
   - verify WingLeft and PitCheer;
   - verify swept-arm clearances: Hype's T at 0.5 s, Gasp's arms wide and Yes's arms wide at DeckLeft and DeckRight, at least 1 stud from the DJ torso box and the deck;
   - tune HooplaClose and KnoxClose, and re-project StoryWide with the real rigs;
   - measure visorDrop and visorWidth on the held still pose;
   - limb-check Rival_Groove and every fallback clip (Rival_Spin, Rival_Challenge, Crowd_HandWave, Crowd_FistPump, Crowd_Dance) on both rigs;
   - report the final rows. If Rival_Groove fails on a rig, report it; the Game Master then points that rig's idle and dance rows at another passing loop, or deletes them so rule M1's still pose stands in.
3. **luau-scripter** (client and config):
   - a. Content, Assets and Balance rows;
   - b. AnimSync;
   - c. ClientState;
   - d. StoryCast;
   - e. Showtime's one call;
   - f. optionally, Main's warning.

   Proof: the walkthrough steps 1-8 in Studio.
4. **Review:** luau-reviewer (client scope: AnimSync, StoryCast, ClientState, Showtime diff, Content asserts), then mirror and mirror-gate (C3: every new id in `content/assets.json` verified).
5. **Tests:** roblox-playtester Test 4 (marks), Test 6 (config wiring) and Test 7 (Low animators and texture memory, as in the c4 re-run), then computer-player (the walkthrough).
6. **Aiden** saves the place (WAITING ON AIDEN).

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace.Map static | 340 (actual) | unchanged |
| Showcase client worst | 692 | unchanged |
| Story props (client-local) | ≤ 14 | unchanged |
| Story actors (client-local) | ≤ 6 | 3 rigs × (Root + Body); was ≤ 4 |
| Total worst | 712 of 900 | reserve 188; hard limit 3,000 |

## Kid Safety (this feature)
- **Talk:** open palms only.
- **Hype:** a two-arm overhead welcome. The library pick avoided 49's punch-like forearm thrust.
- **Gasp:** surprise. The hands-on-head hold is trimmed to 1.4 s, then the arms open wide in delight. It plays only on excited lines ("Who did that?!", "He's looped too?!").
- **Block:** a playful finger-wag "no", played once by the freed KNOX as a joke before YES. He never pushes, grabs or blocks a path, and never leans toward another character. Looped KNOX stays still and deadpan, as the approved C1_1 note says.
- **Yes:** fists go up overhead, never forward. It is a celebration, not boxing.
- **Looped look:** the cyan visor band over the eyes (never glowing eyes), a calm rest pose and the rigid nod. Freed means dancing at once, with a soft gold glow through the governor.
- **Contact and clearance:** no actor touches another; world-builder confirms the swept-arm clearances.
- **What is not added:** no new line, sound, text input, brightness change or descriptor. Gate #30 (mild cartoon peril) is unchanged.

## PLAY-TEST WALKTHROUGH
**Goal:** in a Studio story server, HOOPLA and KNOX stand as the Meshy rigs at their marks. They play their own moves on the authored beats and Talk on their free lines, and do nothing on looped lines. Story rigs never pass 3, and the effects-Low animator count stays ≤ 7 steady and ≤ 8 peak. The arena is unchanged.

**Proof:**
- **Server:** `Players.<name>` `StoryCleared` = 2 and `Record_everybodysonthelist` > 0 within 10 s of the Club anthem's last beat. The chapter still clears.
- **Client (`execute_luau`, datamodel Client; the actors are client-local by design):**
  - `Workspace.Map.Booths.Booth4.ClientFx.Story_knox.Body.MeshId` == `ReplicatedStorage.Assets.Rigs.Knox.Body.MeshId`, and the same holds for `Story_hoopla` and `Rigs.Hoopla`;
  - `PlayerGui.ShowGui` `StoryMoveLog` contains, in order, `knox:block:Knox_Block`, `knox:yes:Knox_Yes`, `hoopla:gasp:Hoopla_Gasp`, `knox:talk:Knox_Talk` after C1_3.

**Controls:**
- Space taps; `PlayerGui.ShowGui.Dialogue.SkipButton`; `PlayerGui.TitleGui.Title.StoryButton` / `ArenaButton`.
- Server DevHooks: `game.ServerStorage.DevHooks:Invoke("<Op>", "<name>", ...)`.
- Settings from the Client: `ReplicatedStorage.Remotes.Settings_Set:FireServer(2, 2)` (effects Low) and `(1, 2)` (Reduced Motion On).
- Do **not** tap during P2, P3 and C1_3: Talk is suppressed while an explicit move plays, by design.

**Hazards per zone:** Workspace.Map.Arena, Booths, Wings: none (no damage; actors are client-local and untouchable).

**Setup:** Studio, DevDataMode Memory, `ServerStorage.DevServerMode` unset; effects Low before the story; a Client sampler once a second counting Animators with playing tracks over Workspace and PlayerGui (the c4 Test 7 method).

**Steps:**
0. **Edit mode.** `ReplicatedStorage.Assets.Rigs.Hoopla` and `.Knox` each have Root (Part), Body (MeshPart) and AnimationController > Animator. `Assets.Animations` has the 6 keys (record "" or an id).
1. **Prologue to P2.** Skip P0, click `TitleGui.Title.StoryButton` (or `Mode(name, "Story", 1)`), then `AutoGroove(name, true)`.
   - During P1: `ClientFx.Story_pip` exists and `Story_hoopla` does not; ShowGui `StoryRigs` = 1.
2. **P2.** When ShowGui `StoryLine` = "P2:2" (P2_Hoopla1):
   - `Story_hoopla` exists with `ActorTemplate` "Rigs.Hoopla" and `MarkId` "DeckLeft";
   - `Story_hoopla.Body.MeshId` equals `Rigs.Hoopla.Body.MeshId`;
   - the newest hoopla entry in `StoryMoveLog` is `hoopla:gasp:Hoopla_Gasp`, with no `hoopla:talk` after it.

   When `StoryLine` = "P2:3": within 0.5 s the newest hoopla entry is `hoopla:hype:Hoopla_Hype`, and the Animator's `GetPlayingAnimationTracks()` include a track whose `Animation.Name` is "Hoopla_Hype".

   After `StoryLine` "P2:6": `Story_pip` `MarkId` = "DeckRight"; `StoryRigs` = 2. Facing: `Story_hoopla`'s `headfront` bone world Z > its `Head` bone world Z (faces the camera).
3. **Groove track and P3.** While RS `SetState` = "Playing": `StoryRigs` = 2 and the sampler reads ≤ 7. In P3 (no taps):
   - "P3:1" → `hoopla:hype`;
   - "P3:2", "P3:3", "P3:4" → `hoopla:talk:Hoopla_Talk`, each within 0.5 s of its line;
   - "P3:5" → no new hoopla entry;
   - "P3:6" → `hoopla:hype:Hoopla_Hype`.

   No `pip:talk` entry ever appears.
4. **Prologue clears** as in c4 step 8 (`StoryCleared` 1).
5. **C1_1.** `Venue(name, 2)`, then `Chapter(name, 2, true)`. At `StoryScene` "C1_1":
   - `Story_knox` has `ActorTemplate` "Rigs.Knox", `MarkId` "DeckRight", `ActorState` "still" and a `LoopVisor` child;
   - `Story_hoopla` is at DeckLeft and `Story_pip` at "PitCheer"; `StoryRigs` = 3.

   Line checks:
   - "C1_1:1" → `hoopla:talk`;
   - "C1_1:2" (KNOX, looped) → no knox entry within 1 s and `ActorState` still "still";
   - "C1_1:4" / ":5" → `hoopla:talk`.

   After the VoltWall shot: `Story_hoopla` is gone and `StoryRigs` = 2. Sampler: ≤ 7 before 22 s, ≤ 8 from 22 to 31 s.
6. **Neon track, C1_2, bounce track** (AutoGroove on).
   - While Playing: `StoryRigs` = 2.
   - In C1_2: `Story_looptower` and `Story_pip` (PitCheer) exist, and no knox move entry appears on "C1_2:2".
7. **C1_3** (no taps).
   - After 2.6 s: `knox:dance:Rival_Groove`, the `LoopVisor` is gone, `ActorState` "dance".
   - "C1_3:1" → `knox:block:Knox_Block`; "C1_3:2" → `knox:yes:Knox_Yes`; no `knox:talk` on either.
   - `Story_hoopla` exists before `StoryLine` "C1_3:6" → `hoopla:gasp:Hoopla_Gasp`.
   - "C1_3:7" → `knox:talk:Knox_Talk`.
   - `StoryRigs` = 3 from the entrance on. Sampler ≤ 8 throughout, ≤ 7 after 24 s.
8. **Club anthem** to its end (`StoryRigs` 3, sampler ≤ 7). Within 10 s: **Proof (server)**. At the menu, `Booth4.ClientFx` has no `Story_*` child.
9. **Reduced Motion.** `Settings_Set(1, 2)`, then `Scene(name, "C1_3")`:
   - the log shows `knox:block:Knox_Block` and `knox:yes:Knox_Yes`, and their tracks' `WeightTarget` is 0.5;
   - `hoopla:gasp:Hoopla_Talk` appears;
   - `Story_knox`'s pivot Y stays at the mark Y (no nod, no hop).
10. **Arena regression** (a new session): skip P0 and click ArenaButton. c4 A1 holds. `Showcase(true)` on Low: animators 7 (6 near + DJ); `StoryRigs` = 0.

**Fallback reading.** If a step-0 id was "", the played keys are the fallbacks:
- `hoopla:gasp:Rival_Spin`, `hoopla:hype:Crowd_HandWave`;
- `knox:block:Rival_Challenge`, `knox:yes:Crowd_FistPump`, `knox:still:Crowd_Groove`;
- no talk entries.

Report that run as FALLBACK, not PASS.

**Abort if:**
- `Story_hoopla` or `Story_knox` Body MeshId equals any `Assets.Crowd.FanRig_*` Body MeshId;
- `StoryRigs` > 3, or more than 2 rigs during a drop or free goal track;
- the sampler reads > 8 on Low;
- any StoryCast, AnimSync or Showtime error;
- a scene hold passes `SceneUntil` + 2 s;
- a rig shows its A-pose for longer than 1 s.

## Risk Areas
- **Clip fit on the new proportions (MEDIUM).** Rival_Groove and the fallbacks were made on VOLT's 1.7 m rig; KNOX is 1.9 m. world-builder limb-checks them in step 2, and a failing loop is removed so rule M1's still pose stands in.
- **Ids still unpublished (MEDIUM).** The fallbacks keep every beat readable. The walkthrough reports FALLBACK so a "" never passes as done.
- **Hips on Block and Yes (MEDIUM).** Without the legs fold at import the feet swivel. Build Order step 1 checks it before any code relies on it.
- **Visor placement (LOW).** The start values are guesses; world-builder measures them on the held pose. The visor is static because looped actors never move (ruling 1).
- **Gasp reading as distress (LOW).** The trim from 1.0 s, the excited lines, and the gate #30 reviewer reading the scenes cover it.
- **Low near fans drop to 3 during the Club anthem (LOW).** The pit is already freed then. The core freeing tracks keep 4.
- **Arm sweeps near the DJ (LOW).** Computed clearance is 1.25-1.6 studs. world-builder measures it in step 2.

## WAITING ON AIDEN
Already open, not repeated: #30 (questionnaire: mild cartoon peril and sung anthems; these moves add no descriptor), #31, #32, #4, #25-#27.

- { "gate": "studio_ui", "ask": "After the cast-actor build is verified, save the music game place (File > Save to Roblox): Rigs.Hoopla and Rigs.Knox, their 6 published moves and this cycle's script and config changes exist only in the open Studio session until then. Saving is not publishing; the experience stays Private.", "since": "2026-10-27" }

ARCHITECTURE COMPLETE
