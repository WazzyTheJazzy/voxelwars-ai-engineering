# Gemini: the chats behind the direction changes

I used Gemini in its own app, outside the Claude sessions, to work out direction before taking it to Claude. These are the five chats I could still open on 2026-12-06. I published each as a public share link that day and captured the page; the "Created" date on each page is Gemini's own. Images are in [`../../../screenshots/gemini/`](../../../screenshots/gemini/). The text files here are the page text flattened to one block, for searching; the image is the faithful record.

My 14 prompts to Gemini in these chats are not counted in the 533 prompts I typed to Claude.

| # | Date | Chat | What it led | Capture | Text |
|---|---|---|---|---|---|
| G1 | 2026-10-16 | [Roblox Pumpkin Farm Ad Prompt](https://share.gemini.google/qQv2j3aozhNG) | The ad campaign and the cast refresh of Heavyweight Harvest. | [image](../../../screenshots/gemini/gemini-01_2026-10-16_ad-prompts.png) | [`gemini-01.txt`](gemini-01.txt) |
| G2 | 2026-10-21 | [Roblox Pumpkin Game Renaming Ideas](https://share.gemini.google/ZhivQsCm40vc) | The game's name. | [image](../../../screenshots/gemini/gemini-02_2026-10-21_rename-heavyweight-harvest.png) | [`gemini-02.txt`](gemini-02.txt) |
| G3 | 2026-10-24 | [Roblox Incubator Game Concepts](https://share.gemini.google/VxUoy5sVaqMW) | Direction-finding for the next game. | [image](../../../screenshots/gemini/gemini-03_2026-10-24_incubator-concepts.png) | [`gemini-03.txt`](gemini-03.txt) |
| G4 | 2026-10-30 | [Roblox Game Data & Metrics Analysis](https://share.gemini.google/ZHrmBbOsmmjs) | Market research two days into VoxelWars. | [image](../../../screenshots/gemini/gemini-04_2026-10-30_market-data-analysis.png) | [`gemini-04.txt`](gemini-04.txt) |
| G5 | 2026-10-31 | [Fixing Roblox Fishing Game Prompts](https://share.gemini.google/G2UoOdgzYxbn) | A better prompt for a bug in Hooked After Dark. | [image](../../../screenshots/gemini/gemini-05_2026-10-31_fishing-prompt-fix.png) | [`gemini-05.txt`](gemini-05.txt) |
| G6 | before 2026-10-28 | The VoxelWars kick-off prompt (no chat to share) | The first VoxelWars build. | none | [`gemini-06_voxelwars-kickoff-prompt.md`](gemini-06_voxelwars-kickoff-prompt.md) |

## G1 — 2026-10-16 — Roblox Pumpkin Farm Ad Prompt

**What I typed:**

1. create a prompt for a roblox ad about a grow a pumpkin game. It's animal crossing vibes. On a farm
2. I need a prompt
3. Create a bunch of ad prompts
4. give me a text prompt for this

**What it led:** The ad campaign and the cast refresh of Heavyweight Harvest. Gemini drew the "Pumpkin Acres ad campaign" board in this chat. The next day I gave that board to Claude as the reference (prompt S118: its characters "look much better than ours"). The board is named as the reference in `other-games/heavyweight-harvest/docs/prompts/ad-mockups.md` and in designer reports v2/158 and v2/198.

## G2 — 2026-10-21 — Roblox Pumpkin Game Renaming Ideas

**What I typed:**

1. I currently have a game called Giant Pumpkin Weigh-Off on roblox. The name doesn't have a very good ring to it. Can we make a new name?
2. Lets limit it to either 1 or 2 words
3. using the image provided give me a prompt to generate a professional icon and multiple thumbnails
4. We are going to call the game heavyweight harvest

**What it led:** The game's name. "Heavyweight Harvest" is on both of Gemini's lists; I picked it, and the same day told Claude to change the signs ("yes change the arch sign to Heavyweight Harvest", recorded in `other-games/heavyweight-harvest/docs/state.json`). Gemini also wrote icon and thumbnail prompts here.

## G3 — 2026-10-24 — Roblox Incubator Game Concepts

**What I typed:**

1. Help me come up with a roblox game based on the roblox incubator faq. [followed by the pasted FAQ text on genres, gameplay and visual style]
2. I love the idea of iron grid. What games have people made that follow this idea?
3. hmm Im not liking the idea anymore
4. Lean hard into the RPG / Extraction side (like a gritty, high-stakes tactical dungeon crawler or modern-setting extraction shooter).

**What it led:** Direction-finding for the next game. Gemini offered three concepts, I liked one, asked what already existed, then dropped it ("hmm Im not liking the idea anymore") and asked for another set. None of these six concepts was built. Four days later I started VoxelWars, a competitive game for an older audience, which is the kind of game this chat was looking for; that link is my reading, not something the record states.

## G4 — 2026-10-30 — Roblox Game Data & Metrics Analysis

**What I typed:**

1. [One pasted block: instructions for gathering RoMonitor data on 15 to 30 games and the metrics to derive from it]

**What it led:** Market research two days into VoxelWars. Gemini produced a 15-game table and four derived measures, and concluded that new 2024 games with "fast-paced PvP" can compete with old giants. I found no prompt where I passed this table to Claude. Its figures are Gemini's own and I did not check them. (A second link I shared, `https://share.gemini.google/y7GF7hxgJbxg`, is this same chat.)

## G5 — 2026-10-31 — Fixing Roblox Fishing Game Prompts

**What I typed:**

1. help me improve my prompt for my brainrot roblox fishing game. When pulling the fish back up they are upside down. Assets are much better. However, they don't connect to the world properly

**What it led:** A better prompt for a bug in Hooked After Dark. Gemini rewrote my one-line complaint into a structured task. Its suggested cause was wrong, though: it proposed a fixed 180 degree corrective rotation, and the real cause, found later in Studio, was a degenerate `CFrame.lookAt` straight up the line (`other-games/hooked-after-dark/README.md`). A fixed rotation would not have fixed it.

## G6 — the VoxelWars kick-off prompt

A structured prompt ("Act as a Senior Roblox Systems Architect and Lead Luau Engineer...") that asks for a Hypixel-style minigame foundation: a match state machine, a block place-and-break loop, a sidebar scoreboard and a shop. I gave it to a claude.ai chat, which produced the first VoxelWars build (prompt P001 links that chat). I have no Gemini share link for it, so its Gemini origin is my account. What can be checked: the script names it asks for (`GameManager`, `ShopServer`, `VoxelServer`) are the names in the 27-script first build that the reviewer then examined (`docs/agent-reports/v1/luau-reviewer.md`).

## What this does and does not show

- It shows Gemini setting direction in four places: the ad campaign and cast refresh, the game's name, the search for the next game, and the first VoxelWars prompt.
- It shows me rejecting Gemini's output (G3) and Gemini being wrong (G5).
- It does not show Gemini inside the build. It never touched Studio or the code, and nothing it wrote went in unreviewed.
- Other Gemini chats I remember are not here because I could not find them.
