# How the AI was directed: prompts, context, specs, loops, models

My chat prompts are short. That is deliberate and it is also the first thing a reader of
`screenshots/prompts/` will notice, so this page explains where the direction actually lives and
shows it with real text. Everything quoted here is in this repository.

## 1. The five layers of a prompt

A request reaches a model through five layers. I write the first two and approve the third. Claude
writes the fourth and fifth under the rules of the first.

| Layer | Who writes it | Size | Example | Where |
|---|---|---|---|---|
| 1. Standing context | Me, with Claude | 35 KB + ten agent files | Roles, the work cycle, my gates, "a subagent's 'done' is a claim" | [`../CLAUDE.md`](../CLAUDE.md), [`../.claude/agents/`](../.claude/agents/) |
| 2. Chat prompt | Me | 2 to 120 words | "Bow doesn't feel right. It's treated more like a crossbow rather than a bow." | [`../screenshots/prompts/`](../screenshots/prompts/), [`prompts-studio/`](../screenshots/prompts-studio/) |
| 3. Plan | Claude, approved by me | 7 to 23 KB | "VoxelWars Release 3: block-game physics, and what makes each mode fun" | [`../screenshots/planning/`](../screenshots/planning/), [`planning/approved-plans/`](planning/approved-plans/) |
| 4. Decision questions | Claude asks, I answer | 78 sets | "Keep the tilt (Recommended) / Tilt only at spawn/boarding / No camera tilt" → "Tilt only at spawn/boarding" | [`../screenshots/decisions/`](../screenshots/decisions/) |
| 5. Delegation prompt | The orchestrator, to a subagent | median 4,342 characters; 1,281 of them | Below | [`../screenshots/delegation/`](../screenshots/delegation/), [`context/delegation-prompts/`](context/delegation-prompts/) |

So a two-word prompt of mine such as "Start K3" is not a two-word instruction. It selects a step
from an approved plan, which the orchestrator turns into several delegation prompts of about a page
each, every one written to a format the agent file demands.

### What a delegation prompt looks like

This is the opening of a real one, from the orchestrator to the reviewer
([full text](context/delegation-prompts/delegation_luau-reviewer_2026-11-15.md)):

```
Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2 review (PREPARED, NOT APPLIED)
Studio: ... Read-only use only. Studio currently equals the mirror (147 scripts, readback digest
470214779; verified by the Game Master at about 19:55 UTC). The prepared change is NOT in Studio.
Report path: .../luau-reviewer-feel-fix2.md. Return the complete report as your final message ...
Architecture: .../roblox-architect-wardrobe-feel.md (the FEEL spec and C153), with:
- the fix round 1 history: ...
- the re-check that found the problem: ...
Scope: the prepared change in ...
Foreman findings: ... Spot-check any of these you doubt.

What to judge hardest:
- Correctness of the state machine in WardrobeStage: supersede, Apply, Leave and re-tap; ...
- Render assumptions: the prep's two unproven render assumptions ... are untested. Judge whether
  the design degrades safely if they are false ...
```

It has a fixed header (cycle, Studio, report path, architecture), the scope as exact files with
byte counts and hashes, what has and has not been verified, the gate result with an invitation to
doubt it, and a list of what to attack. Those fields are required by `CLAUDE.md`; an agent that
receives a prompt without one must answer `MISSING INPUT: <name>` rather than guess.

## 2. Iterations: how prompts were improved

### 2a. A generated model: sentence one, picture, sentence two

Prompts to Meshy's text-to-3D model, Heavyweight Harvest, 20 October 2026.

First attempt:

> A cute chunky cartoon duckling standing on two small webbed feet, round fluffy body, round head
> with a short flat rounded beak, tiny wing nubs at the sides, simple smooth toy-like shapes, no
> base, no ground

Result, as recorded: "a thin adult duck".

Second attempt, 79 minutes later:

> a chibi baby duckling: a very round fluffy ball of a body as wide as it is long, a big round head
> sitting right on the body with no neck, a short flat rounded bill, two tiny stubby legs with wide
> flat webbed feet, tiny wing nubs

The same pair for the tractor: "two big rear wheels and two small front wheels, a rounded hood"
produced "a pedal car". The retry says "in classic farm-tractor shape: two very large rear wheels,
twice the height of the two small front wheels, a short boxy engine hood at the front with a
vertical exhaust pipe".

What changed: adjectives ("cute", "chunky") became proportions and relations ("as wide as it is
long", "no neck", "twice the height"). The second batch was accepted for three of four props.

The next day the method changed, not just the wording. For the fair's characters the orchestrator
first generated a concept picture with an image model (Nano Banana 2), then turned the picture into
a model. A picture pins down the look in a way a sentence could not. Even then the 3D step dropped
whatever a character was holding, so those were added by hand rules. Three steps, three tools,
each covering the last one's weakness.

### 2b. A handoff: from "continue" to a brief

Hold Fast, cycles 12 to 19: my prompts were "continue", "published and saved", "go". Median two
words. The game got further from release each cycle.

After I played the one-shot game and disliked it, I did not type "fix the UI". I wrote (S095):

> This one shot game has a lot of potential. It seems unfinished and to be honest the ui feels like
> its meant to assist the ai developer while building the game rather than for the user playing it
> ... Let's prompt engineer a new prompt

The result, S096, is 475 words and opens a fresh session. Its parts:

| Part | Text |
|---|---|
| Background with exact identifiers | "universe 10770294697, place 94361761899405, v39, label Minimal, frozen commit db7a338, schema baseline v1" |
| My verdict, with the cause | Four named problems, the first being that the architecture specified the UI "as a wiring list of names, coordinates and literal strings" |
| Decisions already made | Two drops; a mock-up board first; a new session |
| Constraints as prohibitions | Never publish work in progress; never touch the other game's folder |
| A pointer, not a paste | The long brief lives in the repository: [`v2-player-first.md`](../other-games/heavyweight-harvest/docs/prompts/v2-player-first.md) |
| A hard stop | "STOP and ask Aiden to pick before anything visual is built" |
| An honest exit | Done, "or an honest PARTIAL report names the exact step reached" |

See [`../screenshots/interactions/`](../screenshots/interactions/), exchanges S095 and S096.

### 2c. A vague prompt and its concrete successor

| | Prompt | What it produced |
|---|---|---|
| P026, 30 Oct | "We need to fix the fidelity in our game." | Several art rounds; two were later reversed |
| P095, 10 Nov | "Mobile view looks so much better. However, we cannot swing or place blocks. For both PC and mobile there isn't a way to crouch and place blocks on the edge properly ... Crouching looks weird ... When in the locker viewing my character. It comes off as low quality and I can't see all my cosmetics ... Help me compile a plan for all of this." | Two releases that shipped |

The second names four faults I found with my own hands and asks for a plan, not a build.

### 2d. A bug, from report to proof

The bow (P044, 4 November). My prompt names the fault and the reference behaviour. Claude's
closing reply, after the work, lists what it built, then separately "Please judge these by feel;
any of them can change" and "Not tested yet: how it feels in your hands; a second real player".
The exchange is [`exchange-P044`](../screenshots/interactions/). That reply format (done, judge
this, not tested) is itself the product of earlier corrections: it is in the agent files because
early reports claimed more than they had checked.

More bug threads, each with the prompt, the fix and the proof:
[`ai-engineering-evidence.md`](ai-engineering-evidence.md) sections 4 and 5.

### Having one model write the prompt for another

Some of my longer prompts were built with an AI. I gave it the thought in my own words and it gave
back a structured prompt, which I read and then sent to the model doing the work.

| | My words | What the AI built from them | Where it went |
|---|---|---|---|
| G5, 31 Oct | "help me improve my prompt for my brainrot roblox fishing game. When pulling the fish back up they are upside down. Assets are much better. However, they don't connect to the world properly" | A task with two named issues, implementation requirements and an output request ([capture](../screenshots/gemini/gemini-05_2026-10-31_fishing-prompt-fix.png)) | A bug prompt for Hooked After Dark |
| G6, before 28 Oct | A Minecraft-style game on Roblox that hosts fast Hypixel-style minigames (my idea; the Gemini chat is not saved) | A role, a file tree, four numbered systems and output requirements ([text](context/gemini/gemini-06_voxelwars-kickoff-prompt.md)) | The claude.ai chat that made the first VoxelWars build |
| S096, 11 Oct | Four problems I found playing the game, and my choice of two drops | A 475-word handoff brief, written with Claude | A new Claude session |

These are my prompts: the idea, the constraints and the decision to send are mine, and the AI
supplied structure. What I learned is that structure and correctness are separate. G5's structure
was good, but its suggested cause (a fixed 180 degree rotation) was wrong; the real cause was found
later in Studio. G6 produced a build fast, and review then found nine HIGH defects in it.

## 3. Course practices and where each shows

| Practice | What I did | Evidence |
|---|---|---|
| **Prompt engineering** | Symptom-first play notes; constraints up front; a handoff prompt with identifiers, prohibitions, a stop and a definition of done; proportions instead of adjectives for generated models | Section 2; exchanges P044, P095, S088, S096 |
| **Context engineering** | A 35 KB orchestrator file; one file per agent with its tools, model and report markers; a shared notes file every agent reads first; a state file each session resumes from; 24 lesson files carried between sessions; subagents get the full blueprint inline because they do not see my conversation | `CLAUDE.md`, `.claude/agents/`, `context/memory/`, `project-records/state.json` |
| **Spec engineering** | The architect agent writes a blueprint to a required outline (hook, originality check, remotes with validation, budgets, build order, a play-test walkthrough naming the attribute that proves the goal). Designer and scripter agents work to written contracts. Plans are approved before any build | `architecture/`, `../studio-build/ui/CONTRACT-*.md`, `planning/approved-plans/` |
| **Loop engineering** | Reviewer to scripter to reviewer until `VERDICT: PASS`; a quality gate the cycle cannot pass without all five verdicts; "one cycle per run, then report" in place of an endless loop; skeptic agents that try to refute each finding; a rule that a feature failing its check twice ships switched off; stop conditions for usage limits | `CLAUDE.md` "WORK CYCLE" and "QUALITY GATE"; [`testing.md`](testing.md) |
| **Model selection** | Opus for design, code and review; Sonnet for building and testing; Haiku for lookup; a chat model for a first draft; an image model before a 3D model; scripted Blender where it beat generation | README section 3 |
| **Tool and permission design** | The reviewer cannot edit; the architect cannot touch Studio; an API key guard that refuses any target not on an allow-list; spending, pricing and publishing stay mine | [`security.md`](security.md) section 6 |
| **Verification** | Every subagent claim checked in Studio by the orchestrator; static gates with no force flag; tests that must fail on a control first; proof of the published version | [`testing.md`](testing.md), [`test-results/`](test-results/) |
| **Human in the loop** | 78 recorded decision sets; 14 approved plans; lettered gates; I played every build | `../screenshots/decisions/`, `../screenshots/planning/` |

## 4. What I would do differently

- Write the handoff brief (2b) on day one of a project, not after the first failure.
- Never answer a question about a large scope with one word. Ask for the picture first.
- Give the tester a device rule: "phone, landscape, 844 by 390" belongs in the context file, not
  in my memory.
- Put the persona and the first-session test in the architect's required outline, so no blueprint
  can be written without saying who the player is.
