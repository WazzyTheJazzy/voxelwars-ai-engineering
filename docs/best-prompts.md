# My twelve best prompts

Most of my 471 prompts are short. Many are two words: "Saved it", "Published it", "Yes, as recommended". Those
work because the standing instructions, the approved plan and the question Claude had just asked carry the context
([`prompt-engineering.md`](prompt-engineering.md) explains the layers). They are not where my direction shows.

These twelve are. Each is quoted in full, exactly as I typed it, spelling included. For each: what the prompt was
doing as a piece of engineering, and what came of it.

| # | Prompt | Game | What it shows |
|---|---|---|---|
| 1 | [S004](#s004) | Hold Fast | A vision with a constraint and an open question |
| 2 | [S088](#s088) | Heavyweight Harvest | Constraints first: a time box, a size limit, a success measure |
| 3 | [S095](#s095) | Heavyweight Harvest | Rejecting work that passed every test, and asking for a better prompt rather than a patch |
| 4 | [S096](#s096) | Heavyweight Harvest | A handoff brief that opens a fresh session |
| 5 | [S145](#s145) | Heavyweight Harvest | Stopping feature work to fix the foundation |
| 6 | [S219](#s219) | Heavyweight Harvest | Play notes: symptoms from my own hands |
| 7 | [P010a](#p010a) | VoxelWars | Asking for a plan, with references, before any build |
| 8 | [P037a](#p037a) | VoxelWars | Play notes with a test requirement |
| 9 | [P044](#p044) | VoxelWars | Correcting a design by naming the reference behaviour |
| 10 | [P095](#p095) | VoxelWars | A phone test turned into a planning request |
| 11 | [P220](#p220) | VoxelWars | A deadline that changed the engineering process |
| 12 | [P226](#p226) | VoxelWars | A non-functional requirement stated as a question about failure |

---

## S004

**A vision with a constraint and an open question.** Hold Fast, 2026-09-23. [prompt page](../screenshots/prompts-studio/studio-01_2026-09-22_S001-S009.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S004_2026-09-23.png)

> I want our new game to be a Sea of Thieves clone. Except I want to change the core loop slightly. I want the player to treat their ship as their base. They begin in a solo player environment to learn the basics of how to build the ship. The ship is a template that the user can slightly alter(Weapon types, cosmetics, etc). Once the player learns the game. Give them the ability to compete against one another. Ships vs ships. This is where the real game unlocks and it's treated more like Sea of thieves. What do you think? What do we need? I want to incorporate Claude design and use that to build all of our 3d models.

**Why it is a good prompt.** States the product in terms of a known reference, then says exactly where it must differ (the ship is the base; solo first, then ship against ship). Ends by asking what is needed, so the first output is an analysis, not code.

**What came of it.** Claude pushed back before building: "ship as your base" was not new by its own check, and it proposed the sharper rule that became the hook: only unbanked cargo can be taken.

---

## S088

**Constraints first: a time box, a size limit, a success measure.** Heavyweight Harvest, 2026-10-11. [prompt page](../screenshots/prompts-studio/studio-09_2026-10-08_S079-S088.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S088_2026-10-11.png)

> Let's try something new. We struggle to release a project. I want to switch it up. Let's think of a one shot roblox game. It must be completed within this session. Don't think too large. As long as the concept is solid and will have a high retention rate.

**Why it is a good prompt.** Written after nineteen cycles of another game had shipped nothing. It names the problem ("We struggle to release a project"), changes the process rather than the feature list, and bounds the work to one session.

**What came of it.** A game was public on Roblox about 17 hours later. This prompt is why "one-shot mode" exists.

---

## S095

**Rejecting work that passed every test, and asking for a better prompt rather than a patch.** Heavyweight Harvest, 2026-10-11. [prompt page](../screenshots/prompts-studio/studio-10_2026-10-11_S089-S095.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S095_2026-10-11.png)

> This one shot game has a lot of potential. It seems unfinished and to be honest the ui feels like its meant to assist the ai developer while building the game rather than for the user playing it. Let's prompt engineer a new prompt and see where we can go

**Why it is a good prompt.** I had played the build. Every agent gate had passed. The prompt names the fault in a way no test could: the interface served the AI that built it, not the player. It then asks to engineer a new prompt, treating the instructions as the thing to fix.

**What came of it.** A tenth agent (experience-designer), direction boards I choose from, and two new gates, "fresh eyes" and "blind play".

---

## S096

**A handoff brief that opens a fresh session.** Heavyweight Harvest, 2026-10-11. [prompt page](../screenshots/prompts-studio/studio-11_2026-10-11_S096-S096.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S096_2026-10-11.png)

> Background (from the session that started this one):
> Giant Pumpkin Weigh-Off went Public on 2026-10-11 after a one-session build that passed every gate: universe 10770294697, place 94361761899405, v39, label Minimal, frozen commit db7a338, schema baseline v1 (hash 89926e7981727ccb).
> 
> Aiden played it and found four problems, all equally important:
> - the UI was built for the AI agents (the architecture specified it as a wiring list of names, coordinates and literal strings; the ui-designer could only restyle);
> - almost no sound, motion or feel;
> - nothing to aim for;
> - an empty fair.
> 
> He chose two drops (Drop 1: feel, goals and life with no save changes; Drop 2: the Weigh-Off contest), a mockup direction board for his pick before building, and a new session to run it. The prompt file records all of this.
> 
> Constraints:
> - The game is live: never publish work in progress (Alt+P is Aiden's), keep saves compatible, leave purchases and ids alone, keep the Minimal label.
> - Hold Fast stays paused at #42: never touch gamemaster/, the HOLD FAST place or the CI key.
> - Never request computer-use for Studio; ask Aiden to click or restore the window instead.
> - Aiden's live rejoin check (state.json waiting_on_aiden #7) may still be open. Don't block on it.
> 
> Records live in T-Interactive/games/giant-pumpkin/ (state.json, releases/release-2026-10-11.md). The project memory has notes on Creator Hub automation in a hidden Chrome tab.
> 
> Task:
> Run the Giant Pumpkin Weigh-Off v2 build described in T-Interactive/games/giant-pumpkin/prompts/v2-player-first.md. Read that whole file first: it is your brief. For this run it replaces CLAUDE.md's one-cycle stop; run in one-shot folder mode as the game's README.md describes, with every gate at full strength.
> 
> Work Drop 1 ("Feel, goals and life") end to end:
> 1. Load and measure: state, Studio, analytics baseline, and real captures of a new player's first session at phone and desktop size, written up as reports/v2/00-first-session-diary.md.
> 2. Create the experience-designer agent and run check-agents.mjs.
> 3. Publish the direction board as an HTML Artifact Aiden can open on his phone, with two directions where a real choice exists. STOP and ask Aiden to pick before anything visual is built.
> 4. Then: the blueprint delta (architecture-v2.md, experience first, no coordinates or literal strings as the UI spec), the build, and verification (every v1 gate plus fresh eyes, blind play and the before/after board).
> 5. Hand Aiden the release review for his Alt+P, then do the live checks and the records.
> 
> Done for this session: Drop 1 is live and recorded, or an honest PARTIAL report names the exact step reached. Drop 2 (the Weigh-Off, schema v2) is the stated next step. Report back with the drop's verdicts, what is live, and what waits on Aiden.
> 
> Shared notes folder for this group of sessions (outside the repo; read siblings' notes there, leave hand-over notes or large findings there instead of pasting them into messages): C:\Users\aiden\AppData\Roaming\Claude\side-session-notes\local_ff82d129-58f1-4c4c-bf4f-01bb67d73eab

**Why it is a good prompt.** Drafted with Claude at the end of the previous session, then sent by me as the first message of a new one. Exact identifiers so nothing has to be rediscovered; my verdict as four named problems with the cause; decisions already made; constraints written as prohibitions; numbered steps with a hard stop for my choice; a definition of done that allows an honest partial; a pointer to a long brief in the repository instead of pasting it.

**What came of it.** The v2 rebuild and ten drops. The same shape was reused for later briefs.

---

## S145

**Stopping feature work to fix the foundation.** Heavyweight Harvest, 2026-10-20. [prompt page](../screenshots/prompts-studio/studio-17_2026-10-20_S143-S152.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S145_2026-10-20.png)

> I am still unhappy with the layout of the environment. We have random long grass blocks sitting around. The player can leave the boundries. If we don't have a solid layout before we add more content to the environment I fear the game is going to be janky. Let's plan out the actual space for the games and ensure they can navigate smoothly through the environment

**Why it is a good prompt.** Names concrete defects I saw (stray blocks, players leaving the bounds), states the risk of carrying on, and asks for a plan before any more content.

**What came of it.** A layout audit, a board with options, and a rebuilt map (Drop 4.1.2).

---

## S219

**Play notes: symptoms from my own hands.** Heavyweight Harvest, 2026-10-26. [prompt page](../screenshots/prompts-studio/studio-25_2026-10-26_S219-S225.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-S219_2026-10-26.png)

> A couple things to note, the guess the pumpkin game I was only able to play once yesterday. Haven't been able to play again. Some of the pumpkin faces clip. I am unable to play the kite game as well as the tractor game. The pumpkin regatta game doesn't play great. I click the paddle button and it feels like I only move an inch. Add wind effects, make it feel like an intense competitive moment. Change the game just a bit to feel better as the actual player. Another thing to note is the when I try to sit on a hay bail my character keeps walking into it. What if we have an animation the user does whenever they interact with the environment. I.E. wave back to NCPs, climb onto the hay bale and sit. down. I know this is a long rampant list. You got it. Let's make the game better for the players.

**Why it is a good prompt.** Eight specific observations from playing the live game, each one checkable: a game I could only play once, faces that clip, a paddle that "feels like I only move an inch", a character that walks into a hay bale instead of sitting.

**What came of it.** Became the scope of Drop 5.2 and a standing lesson file on how I judge a build.

---

## P010a

**Asking for a plan, with references, before any build.** VoxelWars, 2026-10-29, sent with 14 screenshots. [prompt page](../screenshots/prompts/prompts-26_addendum_P002a-P010a-P037a.png)

> Now that we have the base idea on the ground. We need assets and ui to match the attached screenshot. We need to plan out the hub area with shops, upgrades, and figure out if it's better to have the minigames as their own experience and have a portal attached or to just build it all in one.

**Why it is a good prompt.** Sent with 14 reference screenshots. It sets the target ("match the attached screenshot"), lists the areas to plan, and asks for the plan rather than the work.

**What came of it.** The first VoxelWars plan (hub, account systems, assets, UI), approved before the build.

---

## P037a

**Play notes with a test requirement.** VoxelWars, 2026-11-04, sent with 20 screenshots. [prompt page](../screenshots/prompts/prompts-26_addendum_P002a-P010a-P037a.png)

> Let me be able to test everything in the training grounds. Right now it just lets me auto. Sword swing should just be one swing attack. Animations should work with jumping, crouching, sprinting, keeper looks good. Although the animation will sometimes spin his arm and hammer around. This is relatively small stuff. I included screenshots of other roblox games that share a similar genre and compared maps and ui. These games both share 100+ ccu and the quality is noticeably better than compared to ours. To me the assets look more fleshed out. High quality animations within the ui and character movement. Environments contain high quality audio and visuals.

**Why it is a good prompt.** Sent with 20 screenshots. Opens with a requirement about testability ("Let me be able to test everything in the training grounds") and then lists what is wrong with combat and animation as I felt it.

**What came of it.** A Training arena and the polish round; the plan "play fixes, Training arena, and the quality round".

---

## P044

**Correcting a design by naming the reference behaviour.** VoxelWars, 2026-11-04. [prompt page](../screenshots/prompts/prompts-05_2026-11-04_P039-P047.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-P044_2026-11-04.png)

> Bow doesn't feel right. It's treated more like a crossbow rather than a bow. Stay traditional to minecraft. Pull the bow with m1. Bow draws back with arrow. Then let go of m1 to release arrow and it shoots the arrow projectile.

**Why it is a good prompt.** The AI had designed the bow. I played it and said what it was instead ("more like a crossbow"), then gave the behaviour I wanted step by step: pull with the mouse button, draw back, release.

**What came of it.** The design was replaced the same day. Claude's reply separates what it built, what I should judge by feel, and what it had not tested.

---

## P095

**A phone test turned into a planning request.** VoxelWars, 2026-11-10. [prompt page](../screenshots/prompts/prompts-11_2026-11-10_P095-P103.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-P095_2026-11-10.png)

> Published. I am testing mobile layout. A couple things I'd like to point out. Mobile view looks so much better. However, we cannot swing or place blocks. For both PC and mobile there isn't a way to crouch and place blocks on the edge properly like actual bedwars. Crouching looks weird as well as crouch walking. When in the locker viewing my character. It comes off as low quality and I can't see all my cosmetics. I want to revamp the cosmetics and how we view them. Help me compile a plan for all of this.

**Why it is a good prompt.** Starts with what improved, then four faults from a real phone, across input, animation and presentation. Ends "Help me compile a plan for all of this" instead of "fix it".

**What came of it.** Two releases: "Controls" and "Wardrobe".

---

## P220

**A deadline that changed the engineering process.** VoxelWars, 2026-11-23. [prompt page](../screenshots/prompts/prompts-23_2026-11-22_P214-P223.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-P220_2026-11-23.png)

> We need to get the gameplay set in now. Treat it like minecraft physics. We want to game to be as engaging and tied to minecraft as possible. What do you recommend? How do we optimize each game? This needs to be completed by tomorrow and can't spend 3 days fixing bugs.

**Why it is a good prompt.** Sets a direction (movement and combat should follow the reference game's physics), asks for a recommendation, and adds a constraint on how the work may fail: done by tomorrow, no three-day bug hunts.

**What came of it.** A new rule: each feature has its own switch, and one that fails its check twice ships switched off. Release 3 shipped in three waves in two days.

---

## P226

**A non-functional requirement stated as a question about failure.** VoxelWars, 2026-11-24. [prompt page](../screenshots/prompts/prompts-24_2026-11-24_P224-P232.png) · [prompt and Claude's reply](../screenshots/interactions/exchange-P226_2026-11-24.png)

> my next concern is scalability. If we want to support 50 players per server, what about edge players? How do we load balance this issue. On top of that I'd like to scale the maps better to the character sizes and movement now that we have that in place.

**Why it is a good prompt.** Asks about scale before it is a problem: 50 players a server, what happens to players left over, how load is balanced, whether maps fit the movement.

**What came of it.** Release 4: measured load tests, arena spacing changed from 900 to 1,401 studs, a per-frame build budget.

---

## What the weaker prompts looked like

For contrast, three of mine that did not work, with what they cost. They are discussed in the README, section 4.

| Prompt | Text | Cost |
|---|---|---|
| P026 | "We need to fix the fidelity in our game." | Several art rounds; two were later reversed |
| P066 | "Yes to both" | Approved an art approach I rejected the next day, once I saw it |
| S061 to S087 | "continue", "published and saved", "go" | Eight cycles of a game that never shipped |
