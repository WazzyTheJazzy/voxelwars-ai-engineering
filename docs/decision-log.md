# Decision log: every choice Claude put to me, and what I picked

163 questions in 78 sets from the main PC, 2026-09-26 to 2026-11-24, taken from the saved session transcripts. Claude offered lettered options, usually marked one as its recommendation, and I clicked one or typed my own. The same sets are shown as images in [`../screenshots/decisions/`](../screenshots/decisions/). The 11 questions from my laptop are in [`../other-games/hype-drop/docs/decisions/`](../other-games/hype-drop/docs/decisions/).

| Of these 163 | Count |
|---|---|
| I took Claude's recommended option | 91 |
| I took a different single option | 53 |
| I picked several options (the question allowed it) | 6 |
| I typed my own answer | 8 |
| I skipped the card and answered in a chat message | 5 |

Option letters (A, B, C...) are the order Claude listed them in; the cards themselves had no letters.

## Picks I typed in chat

Some A/B choices were not question cards. Claude or a designer agent laid out lettered directions in a reply or on a board, and I answered in a normal prompt. These are in the prompt pages:

| Prompt | Date | What I typed |
|---|---|---|
| S020 | 2026-09-25 | "B" |
| S146 | 2026-10-20 | "go with the hedgerow, open plots, and option A" |
| L014 | 2026-10-22 | "C" |
| P097 | 2026-11-10 | "I like A more. Don't use voxel hats, caps, accessories, etc. Make custom models in blender." |
| A005 | 2026-11-11 | "Hat and Cape I prefer B. Outfits didn't fully wrap on the backside so it looked more like rip off clothes rather than actual fits. [...]" |

The boards those answers refer to are in [`../screenshots/planning/`](../screenshots/planning/) where they were saved.

## D001 — 2026-09-26 18:29 UTC — session 23e9367c — [image](../screenshots/decisions/decisions-01_2026-09-26_D001-D005.png)

**Claude asked:** To stop your avatar hiding the ground trail, the architect wants the tutorial to tilt the camera down to about 50° once per on-foot step (spawn, boarding, walking the deck, the jump). It eases in over 0.8 s, cancels as soon as you touch the camera, and returns to your own angle when you sit at the helm, so sailing view is unchanged. Should I keep that tilt?

- **A.** Keep the tilt *(recommended)*: All four fixes, including the look-down tilt on the on-foot tutorial steps. It can be switched off later with one config row (TiltEnabled).
- **B.** Tilt only at spawn/boarding: The tilt runs only on tutorial steps 1-2 (the first two walks); later steps keep your camera as-is.
- **C.** No camera tilt: Keep the other three fixes (clear-chevron counting, no cut-off/close chevrons, bolder opaque arrowheads) but never move the camera; the avatar will still hide part of a straight-ahead trail.

**I chose:** **B** (Claude recommended A)

## D002 — 2026-09-28 15:12 UTC — session e966fcba — [image](../screenshots/decisions/decisions-01_2026-09-26_D001-D005.png)

**Claude asked (1 of 2):** Your cycle-11 session is drafting M4's design right now. How should treasure maps and the bigger hold join M4?

- **A.** 2nd round, cycle 11 *(recommended)*: Let the current M4 design finish, then run a second design round that adds maps and hold upgrades on top. Built in the same cycle, with the core treasure loop built and play-tested first; if the cycle runs long, maps and hold slip to cycle 12 without blocking the core.
- **B.** Separate cycle after M4: Leave M4 as it is being designed. Maps and hold upgrades become cycle 12 ("M4b"), after M4 passes the quality gate. Leaner, and M4 ships sooner.
- **C.** Restart M4 design now: Stop the running design and restart it with everything included. Throws away about an hour of survey and draft work.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** Two sessions editing state.json and architecture.md at once would collide. Which session should carry this out?

- **A.** Hand to cycle-11 session *(recommended)*: This session writes a content brief into the repo and sends it to the cycle-11 session, which runs the next design round with the context it already has.
- **B.** This session, after it's done: This session waits until the running M4 design round finishes, then runs the second round and the record-keeping itself.

**I chose:** **A** (the option Claude recommended)

## D003 — 2026-09-28 15:43 UTC — session e966fcba — [image](../screenshots/decisions/decisions-01_2026-09-26_D001-D005.png)

**Claude asked (1 of 2):** Given the review, when should treasure maps (dig) be designed and built?

- **A.** Cycle 12, right after M4 *(recommended)*: Cycle 11 builds the M4 core as designed, plus small forward-compatible hooks slipped into its current revise step (generic save fields, the chart row shape with a dig spot, one daily-claim marker). Maps and digging get their own cycle next, with 'dig' as their one new verb. Nothing gets rebuilt.
- **B.** Keep: 2nd round in cycle 11: As chosen before. A second patch round runs after the current one finishes, and M4 grows to five new actions in one cycle. Bigger play-test and a longer cycle.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** When should the bigger hold (more rack slots, bought with doubloons) arrive?

- **A.** After M5 Open Sea *(recommended)*: Priced from the Open Sea economy, 8 slots first, with 10 only if the part budget allows. Only the save field (an upgrades map) is reserved now, so it needs no data change later.
- **B.** In M4, 8 slots max: Ship it with treasure. The rack grows by one row (a Sloop template re-author), and the value is limited with one isle and 6 chests active at a time.

**I chose:** **A** (the option Claude recommended)

## D004 — 2026-09-28 22:29 UTC — session d6c09f42 — [image](../screenshots/decisions/decisions-01_2026-09-26_D001-D005.png)

**Claude asked:** luau-notes.md on master is already exactly at the cap: check-agents.mjs counts it as 650 lines and allows at most 650, and the cycle 11 commit squeezed text to fit. A 3-line bullet puts it at 653 and the checker fails. How should I make room?

- **A.** Tighten other gotchas: Add the 3-line bullet and shorten 2–3 nearby gotchas by 3 lines total, with the same facts in fewer words. The file stays at 650. This is what cycle 11 did, but it edits text you said to leave alone.
- **B.** Raise the cap to 660: Add the bullet and leave everything else in the file as it is. Change NOTES_MAX_LINES in T-Interactive/tools/check-agents.mjs from 650 to 660, and add a decisions.md entry, as cycle 1 did when it raised the cap from 600 to 650.
- **C.** Put it in computer-player.md: computer-player is the only agent that calls character_navigation. It has 349 lines, well under its cap, so the note fits there without changing luau-notes.md.

**I chose:** **C** (Claude marked no recommendation)

## D005 — 2026-10-06 15:03 UTC — session 8f989eb9 — [image](../screenshots/decisions/decisions-01_2026-09-26_D001-D005.png)

**Claude asked (1 of 2):** Studio is running but sitting on its start page with no place open, and a Roblox Studio installer is also running (possibly an update). How should HOLD FAST get opened?

- **A.** I'll open it now *(recommended)*: You open HOLD FAST from Studio's start page (Recent) and leave the window uncovered. I re-check the MCP connection before building.
- **B.** You open it: After you approve the plan, I open HOLD FAST from the start page with computer-use (one approval prompt for Roblox Studio).

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** Did you press Alt+P to publish cycles 14 and 15 (#36) since Sept 30?

- **A.** Not yet: I leave #36 open, and cycle 16's publish request covers cycles 14, 15 and 16 in one Alt+P.
- **B.** Yes, published: I check Version History (read-only) for the version marked Published, verify it with roblox-publisher (expect STAGED), then build cycle 16.
- **C.** Not sure: I check Version History read-only in your logged-in Chrome and go from there.

**I chose:** **B** (Claude marked no recommendation)

## D006 — 2026-10-11 01:58 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked (1 of 3):** What should 'completed this session' mean for the release? (I'll send three concept options with a recommendation as soon as the trend check finishes.)

- **A.** Public on Roblox *(recommended)*: At the end you press Publish, fill in the maturity questionnaire (I write the answers), upload the icon and thumbnails I make, and set it Public. New games start at 16+ until the audience gate.
- **B.** Private, ready to flip: Built, tested and published privately. Going public is a separate decision for later.
- **C.** Friends test first: Published privately so you and a few friends can play it today. It goes public after their feedback.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** Should the game have purchases at launch?

- **A.** None at launch *(recommended)*: A pure retention test with no receipt code to review. Passes come in v1.1, once real retention numbers exist.
- **B.** One or two game passes: For example 2x income and extra slots. You set the prices and create the passes in Creator Hub before release, so their ids exist.
- **C.** Passes + dev products: More ways to earn, but also more build and review work: ProcessReceipt with an idempotent ledger.

**I chose:** **C** (Claude recommended A)

**Claude asked (3 of 3):** Roblox Studio is closed right now. How should the new place get started?

- **A.** I'll open it *(recommended)*: About 3 minutes: Studio > New > Baseplate, publish it once as a new private experience, turn on Collaborate (cloud autosave, since the MCP can't save) and Studio API access. I do everything else through the MCP.
- **B.** Claude drives it: I open Studio and click through with computer-use (you approve the access prompt). You still confirm creating the new experience, since that's your gate.

**I chose:** **A** (the option Claude recommended)

## D007 — 2026-10-11 02:27 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** Which concept should we build and ship today?

- **A.** Giant Pumpkin *(recommended)*: One giant pumpkin per patch that never stops growing, even while you're offline. Sell it or keep it for the record. Least contested theme, a proven Grow-a-Garden-style loop and pumpkin season right now; other giant crops after Oct 31 are just new data rows.
- **B.** Slime Lab: Fuse two slimes to discover new species from fixed recipes. Slimes make goo even offline, and rarer fusions take longer. The most original (no two-parent breeding game found), but unproven, with more systems to build.
- **C.** Starfall: Stars rain on floating islands and players race for the rare ones; your jar turns them into stardust while you're offline. Meteor showers run on a fixed clock. The most active and social, but a small direct rival exists and it needs the most world and performance work.

**I chose:** **A** (the option Claude recommended)

## D008 — 2026-10-11 04:29 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked (1 of 2):** Create these 7 items in Pumpkin Game now? Passes: 2x Growth 299 R$, +1 Patch Slot 249 R$, Brass Watering Can 149 R$. Developer products: Coins S (3,000) 49 R$, Coins M (15,000) 149 R$, Coins L (60,000) 399 R$, Instant Grow 39 R$. Default images for now; I can add icons later.

- **A.** Yes, create all 7: I create the 3 passes (name and description, then set each one for sale at its price) and the 4 developer products at these prices, then collect the 7 ids for the build.
- **B.** Change prices first: Tell me the prices you want (use Other) and I'll use those instead.

**I chose:** my own answer: "compare against the market"

**Claude asked (2 of 2):** Developer products default to Roblox's Managed pricing (automatic regional prices). Keep it on?

- **A.** Keep it on *(recommended)*: Roblox's default: it adjusts prices by region (they cite about a 10% lift). The base price stays what you set.
- **B.** Turn it off: Everyone pays exactly the listed price in every region.

**I chose:** **A** (the option Claude recommended)

## D009 — 2026-10-11 04:31 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** Create the 7 items with these prices?

- **A.** Suggested prices *(recommended)*: 299 / 249 / 149 for the passes; 49 / 149 / 399 / 39 for the products. At or just under the market middle, which suits a new game; Managed pricing on.
- **B.** Raise 2x Growth to 399: Matches Steal An Egg's X2 Money. Everything else as suggested.

**I chose:** **A** (the option Claude recommended)

## D010 — 2026-10-11 12:04 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** Roblox needs a one-time agreement to turn on Managed Pricing for developer products: automatic price optimization and regional prices, never above your price and never more than 70% below it. Agree, or go without it?

- **A.** Agree, keep it on: I click Agree once. The 4 developer products use Managed Pricing (Roblox says up to about a 10% lift). You can turn it off per item later.
- **B.** Cancel, turn it off: I cancel and switch Managed pricing off on each developer product. Everyone pays exactly the listed price.

**I chose:** **A** (Claude marked no recommendation)

## D011 — 2026-10-11 14:09 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** Roblox asks you to declare: "My experience does not allow trading or gifting" (true: Giant Pumpkin has neither). OK to select that and continue?

- **A.** Yes, declare and continue: Select "does not allow trading or gifting", click Continue, and finish the 4 developer products.
- **B.** No, skip Managed Pricing: Cancel. I turn Managed pricing off on the developer products and create them at fixed prices.

**I chose:** **A** (Claude marked no recommendation)

## D012 — 2026-10-11 18:08 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** The final play-through needs the Pumpkin Game Studio window restored and visible for ~30-40 min (it's minimized right now). How do you want to handle it?

- **A.** I'll restore it now: You restore the Studio window, click its title bar once, and leave it uncovered (other windows beside it are fine, just not on top). Say 'go' and I start the play-through.
- **B.** Let Claude click it: I ask for computer-use access to Roblox Studio again and do the one restore click myself. You still need to leave it uncovered.
- **C.** Later: I finish everything else first (release text, records, commit), and we do the play-through when you're away from the PC.

**I chose:** **A** (Claude marked no recommendation)

## D013 — 2026-10-11 18:12 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-02_2026-10-11_D006-D013.png)

**Claude asked:** Which title should the game launch with? (I'll put it on the thumbnail art; it can still be changed later in Creator Hub.)

- **A.** Giant Pumpkin Weigh-Off *(recommended)*: Says the fantasy and the twist in four words; clearly not a 'Grow a ___' clone.
- **B.** Pumpkin Fair Champion: Leans on the competition and the cosy fair.
- **C.** Heaviest Pumpkin at the Fair: Most literal; longer on small icons.

**I chose:** **A** (the option Claude recommended)

## D014 — 2026-10-11 18:37 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-03_2026-10-11_D014-D018.png)

**Claude asked:** How do you want to run the release? Step 1 (Alt+P in Studio) is yours either way.

- **A.** Claude does Creator Hub: After your Alt+P, I set the title, description, icon, thumbnails, genre, Max Players 6 and R15 in your Chrome, then walk the questionnaire and the Public switch with you, one yes at a time.
- **B.** I'll do it all myself: You follow releases/checklist.md (title, description, images, settings, questionnaire, Public) and tell me 'published'. I then verify everything read-only.
- **C.** Not public yet: Stop here: the game stays frozen, private and ready. Go public whenever you choose.

**I chose:** **A** (Claude marked no recommendation)

## D015 — 2026-10-11 19:43 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-03_2026-10-11_D014-D018.png)

**Claude asked:** Roblox's maturity questionnaire has 17 sections. I'd answer every one "No", which should give a Minimal label. Shall I answer and submit it that way?

- **A.** Yes, all No *(recommended)*: I pick No in each section and submit. If any section's wording doesn't fit a plain No, I stop and ask you before going on.
- **B.** Show me each question: Before answering each section, I bring you its exact wording from the form.

**I chose:** **A** (the option Claude recommended)

## D016 — 2026-10-11 20:00 UTC — session bee4eb9a — [image](../screenshots/decisions/decisions-03_2026-10-11_D014-D018.png)

**Claude asked:** Set Giant Pumpkin Weigh-Off to Public now? Anyone on Roblox who's eligible can then find and play it (new games start with 16+ reach) and real Robux purchases go live. Switching back to Private is one click if anything looks wrong.

- **A.** Yes, make it Public *(recommended)*: I switch Audience to Public in Creator Hub and save. Then I check it live: the game page, the store, and the play button logged out. Then your quick live check: plant, harvest, leave, rejoin.
- **B.** Not yet, keep it Private: Nothing changes. Everything stays ready, and going Public later is one switch.

**I chose:** **A** (the option Claude recommended)

## D017 — 2026-10-11 20:22 UTC — session f7a60527 — [image](../screenshots/decisions/decisions-03_2026-10-11_D014-D018.png)

**Claude asked (1 of 4):** What bothers you most when you play it? This sets the priorities in the prompt.

- **A.** The UI look and layout: Text-row panels, a sidebar of menus, toasts, the instruction strip.
- **B.** No sound, motion or feel: Planting, harvesting and selling don't feel like anything.
- **C.** Nothing to aim for: After a few harvests there's no goal pulling you forward or back tomorrow.
- **D.** The world feels empty: No characters, no life at the fair, no reason to look around.

**I chose:** **A + B + C + D** (several picked)

**Claude asked (2 of 4):** How big should v2 be?

- **A.** Two drops *(recommended)*: Drop 1, live within days: new UI, sound, motion and first session, no save changes. Drop 2: the recurring Weigh-Off contest with ribbons and a goal ladder.
- **B.** Feel pass only: Just Drop 1. No new mechanics; the weigh-off waits.
- **C.** One big release: Both together: one gate and one Alt+P, but nothing improves live until it's all done.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Do you want to pick the look before anything gets built?

- **A.** Yes, show me mockups first *(recommended)*: Mock screens on a page you can open on your phone, with two directions where there's a real choice. Building starts after you pick.
- **B.** No, Claude decides: The designer chooses, and you judge the result on the before/after board before Alt+P.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Once the prompt is final, how should it run?

- **A.** New session *(recommended)*: A fresh session starts with the final prompt and a clean context; this build is long and needs the room. You can watch it from the sidebar.
- **B.** Here: Carry on in this conversation.
- **C.** Just save it: Keep the prompt in the repo for later.

**I chose:** **A** (the option Claude recommended)

## D018 — 2026-10-11 23:03 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-03_2026-10-11_D014-D018.png)

**Claude asked (1 of 4):** 1. How should the screens look? (board section 'What you're choosing', frames A1/B1)

- **A.** A: Painted fair *(recommended)*: Wood boards, cream paper, ribbon red, chunky outlined lettering: the screens look like the fair itself.
- **B.** B: Picnic cards: Soft cream cards, gingham headers, pastel tints and round lettering: a light, tidy layer over the world.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** 2. Where do a pumpkin's buttons (water, boost, weigh) appear when you tap it or walk up?

- **A.** A: Bubble by the pumpkin *(recommended)*: A small painted bubble right beside the pumpkin, in the world. Smaller, and has to dodge Roblox's controls.
- **B.** B: Tray between thumbs: A tray at the bottom with the pumpkin's picture, weight and big buttons. Easy to hit, covers the bottom middle.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** 3. Where do the Index, the treats (Robux store) and the daily gift live, now that the HUD keeps only coins, the seed bag and one goal?

- **A.** B: One satchel *(recommended)*: Behind the seed-bag button, with a tab each for Seeds, Index, Treats and Gift. One tap from anywhere.
- **B.** A: Places at the fair: The Index is a book on the Records Board, the store is a treat tent by the stage, and the gift waits at your gate. Fewer players will pass the store.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** 4. How should mutations look (Golden, Frosted, Moonlit)? Jack-o'-Lantern keeps the crop's colours either way.

- **A.** B: Crop shows through *(recommended)*: A Golden Atlantic and a Golden Patch look different, so every Index card is distinct. In the world it reads weaker, so the tag names the mutation and the sparkle stays on.
- **B.** A: One colour each, as v1: Every Golden is the same gold, readable from across the fair, but the Index columns look identical.

**I chose:** **A** (the option Claude recommended)

## D019 — 2026-10-11 23:20 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-04_2026-10-11_D019-D022.png)

**Claude asked (1 of 3):** Store wording (pricing gate): the in-game store lines are reworded into plain words. Names, items, effects and Robux prices stay exactly as they are. 2x Growth: "Grows twice as fast, even while you're away". +1 Patch Slot: "One more plot in your patch". Brass Watering Can: "Every watering counts double" (was "Watering adds +120 s"). Instant Grow: "An hour of growing for one pumpkin". OK?

- **A.** Yes, use the new lines *(recommended)*: Only the one-line descriptions inside the game change; Creator Hub pass pages are untouched.
- **B.** Keep the v1 lines: The store keeps its current descriptions, including "+120 s".

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** First minute (pricing gate): the fifth plot's "+1 Patch Slot" sign stays hidden until a new player's first weigh-in, so nothing for sale is in view in the first minute. After that it shows as in v1. OK?

- **A.** Yes, hide it until the first weigh-in *(recommended)*: Calmer first minute; the pass is still one tap away in the satchel and on its plot afterwards.
- **B.** No, show it from the start: The sign stays visible from the first second, as in v1.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** Live rejoin check (open item #7): did you join the live game, plant and harvest, leave and rejoin, and see coins, seeds and planted pumpkins unchanged?

- **A.** Not yet: It stays open; it doesn't block Drop 1, and I'll repeat a rejoin check after the Drop 1 release anyway.
- **B.** Yes, everything was kept: I'll record it as resolved.
- **C.** Yes, but something was lost: Tell me what in the notes; I'll treat it as a live data bug before anything else.

**I chose:** **B** (Claude marked no recommendation)

## D020 — 2026-10-12 20:15 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-04_2026-10-11_D019-D022.png)

**Claude asked (1 of 2):** The three coin bags in the store now read "+3,000 coins", "+15,000 coins" and "+60,000 coins" instead of the coin emoji. The items, amounts, product ids and Robux prices are unchanged. Keep the words?

- **A.** Keep the words *(recommended)*: Ship Drop 1 exactly as built and checked.
- **B.** Back to the emoji: I change those three lines back and re-check them before you publish.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** Drop 1 is built and every check passed on the exact build in your Studio. Board: https://claude.ai/artifact/A8Kwmvb9cZakdh9nYqVjRD. To put it live, press Alt+P (File > Publish to Roblox) in the Giant Pumpkin Weigh-Off Studio window. Everyone's saves carry over, and v39 stays restorable in Version History. If you chose the emoji above, pick Not yet so I can make that change first.

- **A.** Published: I pressed Alt+P and Studio said it published. Check the live game and record the release.
- **B.** Not yet: Keep v39 live for now and hold Drop 1 in Studio.
- **C.** Change something first: Something on the board or in Studio needs changing before it goes live.

**I chose:** **A** (Claude marked no recommendation)

## D021 — 2026-10-12 20:25 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-04_2026-10-11_D019-D022.png)

**Claude asked (1 of 2):** From outside I can't see the publish yet: the public games API still shows the last update at 9:54 AM ET, before I asked you. Which version does Version History mark Published, and when? (Creator Hub > Giant Pumpkin Weigh-Off > the place > Version History; v39 was yesterday's.) Pick an option, or type the version and time in Other.

- **A.** Read it in my Chrome: You may open that Creator Hub page in my Chrome and read it. Read only: no clicks that change anything.
- **B.** Not published after all: Studio didn't publish. I'll press Alt+P again now and answer Published when it says so.

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (2 of 2):** Join the live game once from its Roblox page. Are your coins, seeds and pumpkins still there, and do you see the new look (the bubble beside the pumpkin, the goal chip at the top)?

- **A.** Kept, new look: My progress is all there and the game shows the Drop 1 screens.
- **B.** Kept, old look: My progress is there, but it still looks like v1.
- **C.** Something's wrong: Progress missing, an error, or something broken. I'll say what in a note.

**I chose:** **A** (Claude marked no recommendation)

## D022 — 2026-10-12 22:25 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-04_2026-10-11_D019-D022.png)

**Claude asked (1 of 4):** Drop 2 board: https://claude.ai/artifact/F78ea6bk3Q3QeNPSPLcE5L. Choice 1: how is the weigh-off shown when a round ends?

- **A.** A: at the stage *(recommended)*: The ceremony plays at the podium beside the stage, in the world; nobody's camera moves. If you entered and you're elsewhere, a small result card tells you how you did.
- **B.** B: a card on every screen: A short weigh-off card drops in on every screen for about 4 s (podium, names, your result), plus the podium at the stage.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Choice 2: where are your weigh-off rosettes shown off? (Rosette colours follow the board: pumpkin orange, teal and rose for 1st, 2nd and 3rd. Say so in a note if you want others.)

- **A.** A: on your patch gate *(recommended)*: A rope rail under your name on your gate, with your best ribbon and your rosettes and counts, seen by everyone who walks past.
- **B.** B: a Prize Wall at the fair: A painted wall beside the Records Board with a row for each grower in the server.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Choice 3: how present is the contest between weigh-offs?

- **A.** A: quiet *(recommended)*: The podium's five lanterns light up through the round, and the host rings a bell about a minute before. Nothing new on your screen.
- **B.** B: a marker on the HUD: Five small lanterns beside the goal chip, showing your place once you've entered. Tapping it draws a trail to the podium.

**I chose:** **B** (Claude recommended A)

**Claude asked (4 of 4):** Choice 4: who weighs in besides you? Most servers have one player today.

- **A.** A: fair growers too *(recommended)*: Three fair growers (Fern, Theo and Mabel) enter every round with fixed pumpkins of about 120, 350 and 900 lbs, so a quiet server is still a real contest.
- **B.** B: players only: Only real players. A one-player round crowns its only grower, so any harvest wins 1st when you're alone.

**I chose:** **A** (the option Claude recommended)

## D023 — 2026-10-13 21:20 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-05_2026-10-13_D023-D026.png)

**Claude asked:** Have you pressed Alt+P for Drop 2? The public game page last changed at 11:17 ET, right after the "every gate passed" commit. That could be your Alt+P or a Team Create autosave, and only Creator Hub's version list can tell them apart.

- **A.** Yes, check via my Chrome: I read your Creator Hub tab, read-only: the published-version list and that version's place file. I confirm the 40 scripts and no test helpers, then record the release.
- **B.** Yes, I'll give the version: You read the newest Published version number in Creator Hub > Version History and tell me. I record the release from that, without touching your Chrome.
- **C.** Not yet, plan polish meanwhile: Studio stays untouched until your Alt+P. Meanwhile I plan the small polish drop on paper: time on the marker, ribbons vs rosettes, your place on the first card, readable podium labels.
- **D.** Not yet, just wait: Nothing changes. The review board waits for you, and you tell me "published" when it's done.

**I chose:** **A** (Claude marked no recommendation)

## D024 — 2026-10-14 02:08 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-05_2026-10-13_D023-D026.png)

**Claude asked (1 of 3):** How should the fair be laid out?

- **A.** A: The Green *(recommended)*: Stall, records board, stage and podium round one 76-stud green, with the patches in two rows beside it. Longest walk 5.9 s (today 3.8 s), and everyone gathers in one place.
- **B.** B: The Fair Road: The stall at one end of a short road and the stage at the other, with the patches along it. Longest walk 8.0 s, two quieter squares, and each landmark closes a view.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** Which countryside wraps the fair?

- **A.** Farmstead *(recommended)*: Barn, silo, farmhouse, duck pond, cows and a working tractor, with a windmill turning behind the stage in the weigh-in shot. About 50 parts; reads from far off.
- **B.** Orchard and millpond: Apple rows, a watermill with a turning wheel, ducks, a footbridge and sheep on the hill. About 40 parts; softer and calmer, with more water.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** How do the reserved future areas look before a drop opens them?

- **A.** Quiet edge *(recommended)*: A closed farm gate on a mown, fenced meadow with hay bales and no words. Nothing promises a date.
- **B.** Signed edge: The same gate with a small painted "Coming soon" sign. It tells players more is coming, but a late drop can disappoint them.

**I chose:** **A** (the option Claude recommended)

## D025 — 2026-10-15 01:12 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-05_2026-10-13_D023-D026.png)

**Claude asked (1 of 4):** Is Drop 3 published (did you press Alt+P)?

- **A.** Yes, it's published: I'll check the live version against git and record the release.
- **B.** Not yet, publishing now: Press Alt+P in the Giant Pumpkin Weigh-Off Studio window. No fall work touches Studio until it's out, so nothing half-built can ship with it.
- **C.** Hold it for the fall drop: Drop 3 ships together with the fall drop instead, and its checks are redone at that release.

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (2 of 4):** May I read the game's numbers in Creator Hub through your Chrome?

- **A.** Yes, read the analytics *(recommended)*: Read only: retention, session length and visits since Drop 2. They set the drop's targets and the ad plan.
- **B.** No, plan without them: The plan uses the research only.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** What launch ad budget should I plan around?

- **A.** Show me a costed plan first *(recommended)*: I bring the creatives, targeting and expected costs; you set the spend after seeing them.
- **B.** Small test, about $50: Enough to measure click-through and cost per play before spending more.
- **C.** Medium, about $250: A real push through Halloween week.
- **D.** Bigger, $500 or more: A strong launch across several days of the season.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Should the fall drop add anything players pay for?

- **A.** Free content; paid items later *(recommended)*: The whole season is free, and new players meet the existing passes. Paid items can follow once the season proves itself, without slowing the Halloween launch.
- **B.** Add a paid Harvest Pass: A free season track for everyone plus a paid track of cosmetic rewards. Prices are yours.
- **C.** Add fall cosmetics for Robux: Patch decorations and the like, sold directly. No random items.

**I chose:** **A** (the option Claude recommended)

## D026 — 2026-10-15 02:08 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-05_2026-10-13_D023-D026.png)

**Claude asked:** Pay the refundable review fee so under-16 players can join before the season opens?

- **A.** Yes, I'll pay it now *(recommended)*: Creator Hub > Giant Pumpkin Weigh-Off > Manage audience, the speed-up option. The docs say 50,000 Robux; check the amount on the button. The review takes about 48 h, and the fee is refundable after 90 days with 25 engaged players. You press Pay yourself; I don't.
- **B.** No, earn the 250 players first: Ads can only reach players 16+ until then. I'd plan an ad test built to find engaged players, at a higher cost per play.
- **C.** Decide with the full plan: I bring the fee and the ads side by side with the season plan, then you choose.

**I chose:** **B** (Claude recommended A)

## D027 — 2026-10-15 13:02 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked (1 of 3):** Which season should we build for Oct 23?

- **A.** A: Prize Pumpkin Season *(recommended)*: Your own Prize Pumpkin tended daily for the Grand Weigh-Off on Nov 28, weekly fall pumpkins and races, fair evenings, Halloween week. No new currency.
- **B.** B: Harvest Festival: Earn Fair Tickets from every weigh-in and spend them at a festival booth on fall seeds and decorations; a shared server basket sets off bonus evenings. Needs a redesign pass first.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** Should paid boosts count in the weekly races?

- **A.** Keep Instant Grow out *(recommended)*: Pumpkins rushed with the paid Instant Grow don't enter a race. The 2x Growth and Brass Can passes still help there, as they always have, and the page says so. The Prize Pumpkin race ignores every purchase.
- **B.** Count everything: Every pumpkin counts, boosted or not.

**I chose:** **B** (Claude recommended A)

**Claude asked (3 of 3):** May I set up the season's Roblox Events in Creator Hub through your Chrome?

- **A.** Yes, create and submit them *(recommended)*: Free promotion: 'Prize Pumpkin Season opens' (Oct 23), 'Lantern Nights' (Oct 26-Nov 1) and 'The Grand Weigh-Off' (Nov 28) with Notify Me, plus the free off-platform featuring request, which is due by Oct 16 for the opening.
- **B.** Draft them; I'll check first: I set them up unsubmitted and show you before anything goes public.
- **C.** Not now: No events or featuring request for the opening.

**I chose:** **A** (the option Claude recommended)

## D028 — 2026-10-16 12:41 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked (1 of 2):** Did you publish Drop 4 with Alt+P? The public games API shows an update at 08:40:49 UTC, and your screenshot shows Drop 4's countdown on your live save. To prove what went live I read Creator Hub's published-versions list in your Chrome (read-only).

- **A.** Yes, verify in my Chrome: I read the published-versions list and the version's script sizes from a Creator Hub tab in your Chrome, read-only, then record the release (schema snapshot, release notes).
- **B.** Yes, but skip Chrome: I record the release from the public update time and your screenshot, without the byte-level proof.
- **C.** No, not published: The 08:40 update was a Team Create save; Drop 4 still waits for your Alt+P, and nothing changes in Studio until then.

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (2 of 2):** When should the NPC life and the loading screen ship?

- **A.** Patch before the opening *(recommended)*: Drop 4.1 by Thu 22 Oct, before the season opens and the ads start: the loading screen showing this season's events, plus a first wave of NPC life (growers tending the free Prize beds, fairgoers walking the fair, reactions at your weigh-in). Drop 5 then adds the rides to the loading screen and NPC racers to the games.
- **B.** All in Drop 5 (Thu 5 Nov): One release instead of two: less for you to publish, but players who arrive from the opening and the ads still see the pop-in and the quieter fair for two weeks.

**I chose:** **A** (the option Claude recommended)

## D029 — 2026-10-17 00:21 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked (1 of 2):** Which direction should the fair's characters take? I'll put it on a direction board with real renders for you to pick from.

- **A.** Storybook farmers + cat *(recommended)*: Our cast stays human but gets expressive faces, outfits and signature props, plus Marmalade the fair cat as the cute mascot. Closest to Gemini's pumpkin-hat girl, and it keeps the names and lines we've built.
- **B.** Storybook farmers only: The same refresh for the human cast, with no animal mascot.
- **C.** Animal villagers: The whole cast becomes animal folk, like the cat (Fern a rabbit, Theo a beaver...). The biggest change: new heads for every person, so it can't make the opening.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** When should the new look land?

- **A.** Try for 4.1, else Drop 5 *(recommended)*: Board this weekend. If you pick by Sunday, the faces, clothes and hats go into 4.1 before your Alt+P on Thu 22 Oct, so the opening and its ads show them. If not, they ship with Drop 5 on Thu 5 Nov.
- **B.** Drop 5 only: Keep 4.1 as built. The refresh and the new ads come with the Regatta on Thu 5 Nov.
- **C.** Just ad mock-ups for now: Storyboard the six ad concepts with today's characters, and decide about a refresh later.

**I chose:** **C** (Claude recommended A)

## D030 — 2026-10-17 14:13 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked:** With the fix, the textures and models are all downloaded before the loading screen leaves. But in Studio, Roblox keeps building the map's 530 union shapes (hedges, fences, trees, corn) for about 3.5-6 s after the screen is gone, and no script can see that happen. How should 4.1 handle it?

- **A.** Stay up 12 s *(recommended)*: The programme stays at least 12 s, which covered the whole build in every Studio test. Skip still works from 1 s for anyone who wants straight in. It may be quicker on live servers than in Studio, but we can't measure that before you publish.
- **B.** Keep 6 s: Release as built. The world is downloaded, and the far scenery fills in over a few seconds after the screen. The live game already does this today behind Roblox's own loading screen.
- **C.** 6 s plus a slow 3-s fade: The programme still leaves at 6 s, but the curtain lifts slowly over 3 s, so most of the build happens behind it. The host's welcome then comes about 3 s later.

**I chose:** **C** (Claude recommended A)

## D031 — 2026-10-17 17:20 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked:** On phones the coin pill and goal chip cover what nearby people say (the host's welcome reads only "...tch is yours."). Which fix should the 4.1.1 patch use?

- **A.** Top row fades *(recommended)*: While a person's line, or the name of the person you're about to talk to, sits under the coin pill or goal chip, that part of the top row fades to faint and comes back when the line ends. Nothing moves, and it works for every line, the host's and keeper's included. Smallest change, least risk before Friday's opening.
- **B.** Lines move below it: The top row stays solid; people's lines and names drop below it on screen when they would land under it, sometimes over the speaker's hat or face. The host's and keeper's lines would switch from Roblox's chat bubbles to the fair's own cards, so it is a bigger change with more to test.

**I chose:** **A** (the option Claude recommended)

## D032 — 2026-10-20 15:08 UTC — session 0b16eaeb — [image](../screenshots/decisions/decisions-06_2026-10-15_D027-D032.png)

**Claude asked:** Your 24 Sep rule says everything in the game world is voxel (cubes on a grid). Meshy makes smooth, textured meshes. How should Meshy be used for Drop 5's props (the pumpkin boats, ducklings and mother duck, the kite, the pedal tractor)?

- **A.** Voxelize Meshy shapes *(recommended)*: Meshy makes the shape; we convert it into the game's voxel blocks with your palette, so the props match the fair and build through the existing voxel tools, with no 3D importing for you. Best for organic shapes like the ducks (and later Marmalade the cat). Costs about 20-30 credits per model.
- **B.** Smooth Meshy models: The props come in as Meshy's own smooth, textured meshes: more detailed, but a new look next to the voxel fair, and each needs your 3D-import click in Studio. This lifts the voxel rule for these props; the designer would show a sample before more are made.
- **C.** Hand-made voxel only: Skip Meshy for Drop 5. The board's voxel concepts (boat, duckling, kite, tractor, sled) become the final props. Spends no credits; Meshy waits for the cast refresh or a later drop.

**I chose:** **A** (the option Claude recommended)

## D033 — 2026-10-21 16:59 UTC — session b72b9c4f — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked (1 of 2):** Which theme should the clicker be built around?

- **A.** Meteor Smash *(recommended)*: Smash meteors into crystal loot; giant meteor bosses; neon on a night sky.
- **B.** Storm Caller: Tap to build a storm; lightning and tornadoes; storm-cell bosses.
- **C.** Forge: Hammer molten metal; sparks and lava; forge-golem bosses.

**I chose:** I did not pick; I answered with a chat message instead (Claude recommended A)

**Claude asked (2 of 2):** What should happen next, on paper (no Studio time)?

- **A.** Look board, then blueprint *(recommended)*: The experience designer makes a visual direction board for your phone (palette, renders of the escalation tiers); you pick; then the architect writes the blueprint.
- **B.** Blueprint straight away: The architect writes the full design (loop, bosses, economy, originality check) now; visuals come later.
- **C.** Just save these notes: Record the direction in the concept file and HQ; nothing else until after Drop 5.

**I chose:** I did not pick; I answered with a chat message instead (Claude recommended A)

## D034 — 2026-10-23 13:41 UTC — session 0f8eab21 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked:** The game-page video has to be real gameplay, so the trailer can't go up as it is. How do you want to handle it?

- **A.** Shoot real-gameplay cut now *(recommended)*: I record a new 60-second cut of actual gameplay (no added effects, no promo text, silent), show it to you, then upload it in your Chrome after your OK. Needs Studio in front and you away from the PC for about 35 minutes.
- **B.** Shoot it later: Same real-gameplay cut, but on another day or time you pick. Nothing is uploaded now.
- **C.** Keep it off Roblox: No game-page video for now. The trailer stays yours to post on YouTube, TikTok, X or Discord yourself.

**I chose:** I did not pick; I answered with a chat message instead (Claude recommended A)

## D035 — 2026-10-24 01:56 UTC — session 0f8eab21 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked:** To get Drop 5 out as fast as possible, what should the first release hold?

- **A.** Core games first *(recommended)*: Pumpkin Regatta, Guess the Weight and Lost Ducklings, plus the Fair Card, pennants, personal bests and the props. Tractor Pull, Kite Hill and the ~25 polish fixes follow a few days later. Aiming for your Alt+P about Mon 26 or Tue 27 Oct.
- **B.** All five games together: Everything in one release: the three core games plus Tractor Pull and Kite Hill and the polish fixes. Aiming for your Alt+P about Wed 28 Oct.

**I chose:** **A** (the option Claude recommended)

## D036 — 2026-10-26 16:41 UTC — session 0f8eab21 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked:** Your front-page video session and the Drop 5.1 release both need Studio, one at a time. Which goes first?

- **A.** Release 5.1 first *(recommended)*: The video session pauses after its current clip. I finish the two small fixes and the release check, then send the ready message (about 45 min). After your Alt+P, the video can show the Tractor Pull and Kite Hill as live games.
- **B.** Video first: The release waits until the video session is done with Studio and has cleared its test settings. The ready message then comes about 45 min after that.

**I chose:** I did not pick; I answered with a chat message instead (Claude recommended A)

## D037 — 2026-10-26 17:01 UTC — session 0f8eab21 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked:** May I check the new version in your Chrome? I'd only read Creator Hub (the published-versions list, and the place file from Version History to compare its scripts with the reviewed build). Nothing gets changed or clicked.

- **A.** Yes, check my Chrome *(recommended)*: Read-only: confirms the version number, when it was published, and that its scripts are byte for byte the reviewed build.
- **B.** No, skip it: I record the release from Roblox's public update time alone, without proof of which build went out.

**I chose:** **A** (the option Claude recommended)

## D038 — 2026-10-26 23:32 UTC — session 0f8eab21 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked:** May I look at the campaign in your Chrome to find Roblox's rejection reason? I'd only read Ads Manager and your Roblox notifications, and change nothing.

- **A.** Yes, read my Chrome *(recommended)*: Read-only: the reason on each rejected ad, the spend so far, and any rejection notice. Then I tell you what it means and what a fixed ad set would need.
- **B.** I'll paste the reason: Click a rejected ad in Ads Manager (or open Roblox's notice) and paste what it says here.

**I chose:** I did not pick; I answered with a chat message instead (Claude recommended A)

## D039 — 2026-10-29 14:37 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-07_2026-10-21_D033-D039.png)

**Claude asked (1 of 3):** How close should VoxelWars look to the reference game in your screenshots?

- **A.** Same feel, own identity *(recommended)*: Same blocky voxel style, chunky pixel font, bright panels and HUD layout ideas, but our own palette, names, icons and lobby layout. Avoids a copycat label and a weak originality check.
- **B.** Very close match: Mirror its lobby layout, menu set and panel styling as closely as we can. Faster to aim at, higher risk of reading as a clone.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 3):** Which hub systems should the first version have? (The reference has all of these.)

- **A.** Shop + Upgrades + Classes: A persistent currency (gold) earned in matches; an upgrades stand; class kits picked in the lobby. The core progression loop.
- **B.** Locker + Crates: Cosmetics (cape, kill message, drop trail, name colour, title) won from crates with odds shown. Gacha is allowed under the 16+ policy; any Robux price is your call.
- **C.** Quests + Playtime rewards: Daily quests and the timed playtime reward ladder (claim at 5, 10, 15 min...). Strong day-1 retention.
- **D.** Leaderboards + Index: Physical top-kills / best-streak / fastest-win boards in the lobby with podium statues, plus a collection index.

**I chose:** **A + B + D** (several picked)

**Claude asked (3 of 3):** Meshy has 221 credits (about 7 textured 3D models, or about 70 generated icons). How should we spend them?

- **A.** Few hero props + icons *(recommended)*: Build the world and most props as code-built voxels (free, matches the style). Spend Meshy on 3-4 hero models (shopkeeper, crates, mascot) and UI icon images.
- **B.** Icons only: All 3D stays code-built voxels. Spend Meshy only on 2D UI icons and panel art.
- **C.** Mostly 3D models: Spend most credits on 3D props. Risk: Meshy meshes are smooth, not blocky, so they can clash with the voxel look.

**I chose:** **A** (the option Claude recommended)

## D040 — 2026-10-29 20:42 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked (1 of 2):** These Gem pack prices follow your 'cheap, $5 for the expensive items' direction: Gem Handful 55 Gems for R$49, Gem Pouch 115 Gems for R$99, Gem Sack 240 Gems for R$199, Gem Vault 500 Gems for R$399 (about $5). The most expensive Gem item, the Tank class, stays at 500 Gems, so it costs one Vault. Gem Crate 100 Gems, store items 150-300 Gems. Use these?

- **A.** Use these *(recommended)*: Set these in MetaConfig and use them for the developer products.
- **B.** Cheaper still: Same Gem amounts at R$29 / 59 / 119 / 249; Tank and store prices unchanged.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** The 4 Gem packs must exist as developer products on Roblox before they can be enabled. Who creates them?

- **A.** You, in my Chrome: You create the 4 products in Creator Hub in my Chrome, asking my OK before each save, then wire their ids and enable the packs.
- **B.** I'll create them: I'll make them in Creator Hub myself and paste you the 4 product ids.

**I chose:** **A** (Claude marked no recommendation)

## D041 — 2026-10-29 20:45 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked:** The first product is filled in, ready to save: "Gem Handful", description "55 Gems for VoxelWars.", price R$49, for sale, with no icon. Roblox's Managed pricing is on, which adjusts the price by region and may round R$49 differently in some countries. Save it?

- **A.** Save, managed pricing off: Turn Managed pricing off so the price is exactly R$49 everywhere, then save. I'll do the same for the other three and ask before each save.
- **B.** Save, managed pricing on: Keep Roblox's regional pricing on, then save. I'll do the same for the other three and ask before each save.
- **C.** Save all 4 without asking: Managed pricing off on all four. Save this one and the other three (Pouch 115/R$99, Sack 240/R$199, Vault 500/R$399) without stopping to ask.

**I chose:** **B** (Claude marked no recommendation)

## D042 — 2026-10-29 20:45 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked:** Saving with Managed pricing on opened a one-time Roblox agreement. It says Roblox will continuously price-optimize these items, update regional prices periodically, may run price tests with advance notice to you, and will never discount more than 70% below or go above your price. Agreeing accepts Roblox's Managed Pricing terms of use for your account. Agree?

- **A.** Agree: Click Agree and save Gem Handful with managed pricing on.
- **B.** Cancel, pricing off: Cancel the dialog, turn Managed pricing off for these products, and save at exactly R$49.

**I chose:** **A** (Claude marked no recommendation)

## D043 — 2026-10-29 20:46 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked:** Roblox now asks for a declaration before saving: "Protect your revenue — My experience does not allow trading or gifting" or "My experience implements the appropriate checks". VoxelWars has no trading or gifting (the code review confirmed it). Which do you declare?

- **A.** No trading or gifting: Select "My experience does not allow trading or gifting" and continue saving Gem Handful.
- **B.** Cancel: Cancel the dialog and don't save the product.

**I chose:** **A** (Claude marked no recommendation)

## D044 — 2026-10-29 20:47 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked:** Gem Handful is saved (product 3723654605, R$49). Gem Pouch is filled in: description "115 Gems for VoxelWars.", R$99, for sale, managed pricing on, no icon. If the trading/gifting declaration comes up again, I'll answer "does not allow trading or gifting" as before. Save it?

- **A.** Save: Save Gem Pouch, then ask again before Gem Sack.
- **B.** Save Pouch, Sack and Vault: Save this one and the last two (Gem Sack 240 Gems R$199, Gem Vault 500 Gems R$399) with the same settings and the same trading/gifting answer, without asking again.

**I chose:** **B** (Claude marked no recommendation)

## D045 — 2026-10-30 00:29 UTC — session 5533faa8 — [image](../screenshots/decisions/decisions-08_2026-10-29_D040-D045.png)

**Claude asked:** The questionnaire preview gives label "Mild", descriptor "Violence (Repeated/Mild)", no non-compliant regions. My answers: Violence Yes, Mild intensity, Repeated (blocky PvP with swords, bow and knife; no blood; bodies vanish). Paid random items Yes, and the game respects the ArePaidRandomItemsRestricted policy API (the Gem Crate is blocked where restricted). No to: blood, fear, crude humor, gambling content, strong language, romance, alcohol, social hangout, free-form user creation (placing blocks counts as building with 3D assets, which Roblox excludes), sensitive issues, cross-experience content, generative AI, paid item trading, media sharing, autoplay feeds. Pay-for-advantage isn't a question here. Roblox's button is "Submit and publish", and it publishes only the content label, not the game. Submit?

- **A.** Submit and publish: Press Submit and publish to set the Mild label with the Violence (Repeated/Mild) descriptor.
- **B.** Change answers: Don't submit; tell me which answer to change.

**I chose:** **A** (Claude marked no recommendation)

## D046 — 2026-10-30 01:17 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-09_2026-10-30_D046-D048.png)

**Claude asked (1 of 4):** What does "fix the fidelity" mean to you? Pick everything that looks wrong in your play-through.

- **A.** Textures look blurry/flat: Block textures should be crisper and have depth: add normal/roughness maps so blocks catch light, and check texture resolution.
- **B.** Lighting looks cheap: Use Future lighting, real shadows, bloom/colour grading, a better sky and atmosphere.
- **C.** Props/models look low-detail: Stalls, trees, crates and NPCs need more shape detail (bevels, trims, layered voxels).
- **D.** UI looks low-res: Icons and fonts look soft or pixel-smeared on screen.

**I chose:** **A + B + C + D** (several picked)

**Claude asked (2 of 4):** How should the studded texture trend work with our Minecraft-style pixel blocks?

- **A.** Studs on top of pixel art: Keep the pixel textures and add a subtle classic Roblox stud pattern on every block face (studs in the normal map plus a light colour layer).
- **B.** Studs replace pixel art: Drop the pixel textures and go full classic studded Roblox look in our colours.
- **C.** Studs on top faces only: Pixel art on the sides, studs only on the tops of blocks (floors, platforms).

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (3 of 4):** The Minecraft-style character: everyone plays as a blocky character instead of their own Roblox avatar. Which version?

- **A.** Blocky body, own colours: A blocky R6-style body with our own pixel skin (original, not Mojang's Steve). Players pick hair/eyes/skin in the Locker Head tab, like the reference. Capes and hats attach to it.
- **B.** Blocky body, avatar colours: Same blocky body, but tinted from each player's Roblox avatar colours, so players stay recognisable.

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (4 of 4):** Which animations should I make in Blender first?

- **A.** Movement set: Idle, walk, run, jump, fall, for the new blocky character.
- **B.** Combat set: Sword swing, bow draw and release, eat, hit flinch, death.
- **C.** Building set: Block place and block break (mining) arm swings.
- **D.** Hub emotes: Wave, cheer, victory pose, plus shopkeeper idle.

**I chose:** **A + B + C** (several picked)

## D047 — 2026-10-30 01:31 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-09_2026-10-30_D046-D048.png)

**Claude asked (1 of 2):** The pack uses 1 block = 3 studs, the same as our game, with a 6-stud-tall character, exactly 2 blocks like Minecraft. My rig is 5.33 studs. Switch to the pack's 6-stud scale?

- **A.** Use 6 studs *(recommended)*: Matches our 3-stud blocks the way Minecraft does. Legs get a little longer; I'll rebuild the rig and the architect adjusts hitboxes and reach.
- **B.** Keep 5.33 studs: Stays close to today's character height, so combat distances barely change.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** The pack's character is a Steve lookalike, and its diamond sword, pickaxe and TNT copy Minecraft's iconic designs. Shipping those risks a Mojang/Microsoft takedown. What should we do with them?

- **A.** Reuse the rig and animations, own art *(recommended)*: Keep its rig layout and its 5 animation clips (Idle, Walk, Run, Sneak, Attack), but use our own default skin, item colours and shapes.
- **B.** Use it as is: Ship the Steve-style skin and items as they are. Your call on the IP risk.

**I chose:** **B** (Claude recommended A)

## D048 — 2026-11-02 20:52 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-09_2026-10-30_D046-D048.png)

**Claude asked (1 of 4):** How far should the new cartoon look go?

- **A.** Everything *(recommended)*: Menus, both shops, rewards and the match HUD all move to bold rounded text with thick black outlines, gradient banners with studs, lime price buttons and a red X. The pixel font goes away.
- **B.** Keep the match HUD pixel: Menus, shops and rewards switch. The hotbar, hearts and scoreboard keep their Minecraft pixel look during matches.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Your shop screenshots show VIP, 2x Money, coils, Starter Pack, Server Luck and Offline Earnings. What should the Shop actually sell?

- **A.** Same items, new look *(recommended)*: Your shop layouts with today's Gem packs, featured item and crates. Nothing new to price, so it ships soonest, and passes can follow as their own round.
- **B.** Add passes and Starter Pack: Same layouts plus VIP, 2x Gold and a Starter Pack. I propose perks and prices, and create nothing until you OK them.
- **C.** All of it: Also Speed and Jump perks, Server Luck and Offline Earnings. Speed and jump are pay-to-win in PvP, and offline earnings need an idle income this game doesn't have, so this is the biggest build.

**I chose:** **B** (Claude recommended A)

**Claude asked (3 of 4):** How should a crate open?

- **A.** Reel, then chest burst *(recommended)*: Your two references together: five columns spin on a glowing platform and stop on your item, then a chest bursts with beams and a rainbow. Reels use the real odds, with no staged near misses or casino sounds. The 16+ audience must be set before publishing, and I'd recheck the questionnaire.
- **B.** Chest burst only: Chest shakes and bursts open with beams, rainbow and the item flying out. No reel, so no slot-machine look on paid crates. This is the lowest policy risk.
- **C.** Reel on Wood Crate only: The Gold-priced Wood Crate gets the reel. The Gem Crate, which real money can buy into, gets the chest burst.

**I chose:** **B** (Claude recommended A)

**Claude asked (4 of 4):** Which icons should the UI use?

- **A.** Use your pack *(recommended)*: Use the Simulator Icon Pack's images directly and draw the few missing ones to match. It looks like your sheet right away. They belong to other uploaders and no license is stated, so any could vanish or be challenged later.
- **B.** Draw our own: Original glossy icons made with our own tools, so there's no rights question. It takes longer and may not match your sheet as closely.

**I chose:** **A** (the option Claude recommended)

## D049 — 2026-11-02 22:32 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-10_2026-11-02_D049-D052.png)

**Claude asked (1 of 4):** Should I roll this look out to every panel, the HUD and all the rewards?

- **A.** Yes, roll it out *(recommended)*: Convert every other panel, the wallet and side buttons, the scoreboard and the Bed Wars Item Shop, then build the other reward moments.
- **B.** Changes first: Tell me what to change on the Shop, the chest or the hearts, and I'll fix that before going further. Add your notes in Other.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Are these the right products and prices? Starter Pack R$99 (150 Gems, a cape and a title, one per account), VIP R$199 (VIP badge, +10% match XP), 2x Gold R$299 (doubles match gold).

- **A.** Use these *(recommended)*: I'd ask you once more before each save on Creator Hub, as we did with the Gem packs.
- **B.** Change them: Give me your prices or perks in Other.
- **C.** Not yet: Build the UI and leave all three hidden. No products get created this round.

**I chose:** my own answer: "cheaper" (Claude recommended A)

**Claude asked (3 of 4):** 2x Gold and VIP let real money reach Gold, and Gold buys random Wood Crates. How should I handle that?

- **A.** Add the policy check *(recommended)*: Where Roblox restricts paid random items, both passes are hidden with perks off, and pass owners go through the check before opening Wood Crates. Free players are unaffected. We'd also recheck the questionnaire before you publish, since the answers may change.
- **B.** Keep Gold money-free: No policy change. 2x Gold is dropped, and VIP becomes the badge only with no XP bonus, so real money never reaches Gold.

**I chose:** my own answer: "As long as we show % of chance we can let money reach gold" (Claude recommended A)

**Claude asked (4 of 4):** The art is now a chest, but the items are called Wood Crate and Gem Crate. What should they be called?

- **A.** Wood Chest and Gem Chest *(recommended)*: Words match the picture. This changes display text only, not the internal ids or anything players own. You'd need to update any description that mentions crates.
- **B.** Keep Crate: Leave the names as they are.

**I chose:** **A** (the option Claude recommended)

## D050 — 2026-11-03 01:40 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-10_2026-11-02_D049-D052.png)

**Claude asked (1 of 2):** Should I create these on Creator Hub? Starter Pack R$49 (100 Gems, a cape and a title, one per account), VIP R$99 (VIP badge, +10% match XP), 2x Gold R$149 (doubles match gold, not the first-win bonus or level rewards).

- **A.** Create them at these prices *(recommended)*: I create the two passes and the one product in your Chrome, wire the real ids into the game and save in Studio. Nothing goes live until you publish.
- **B.** Change them: Give me different prices or perks in Other.
- **C.** After I've played: Leave them hidden for now. Tell me when you're ready.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 2):** What should the Starter Pack's cape and title be called? They're placeholders right now, and the cape borrows the Autumn icon until it has its own art.

- **A.** Starter Cape and Pioneer *(recommended)*: Keep the current names. I'd draw the cape its own icon before it goes on sale.
- **B.** Other names: Type your names in Other.

**I chose:** **A** (the option Claude recommended)

## D051 — 2026-11-03 04:04 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-10_2026-11-02_D049-D052.png)

**Claude asked (1 of 4):** What should the new 3D items look like?

- **A.** Chunky cartoon *(recommended)*: Rounded shapes, thick black outline and bright three-tone colour, matching your chest art. No pixels. The same models also go in the player's hand, so UI and game agree.
- **B.** 3D voxel: Blocky Minecraft-style models. Closer to the world, but they still read as pixelated up close.
- **C.** Cartoon UI, voxel in hand: Cartoon models on menus, and hand-held items stay blocky. Means making two sets, and menus and hands won't match.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 4):** How should the chest cutscene be staged?

- **A.** Vault + your character *(recommended)*: A dedicated 3D treasure room. Your own character heaves the lid open, then holds the item up. Real light, particles and camera moves, the same every time.
- **B.** Vault, chest only: The same room and camera work, but just the chest and the item. Less animation work.
- **C.** Hub Crate Stage + character: Plays on the real stage in the hub. It feels part of the world, but other players can walk through the shot and hub lighting limits the drama.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Which animation groups should be in the 'ton of animations'?

- **A.** Combat and movement: Sword combos, landing, stumble on knockback, void fall, new eat, place and mine moves, respawn pop-in.
- **B.** Classes and item motion: A signature move for each of the 8 classes on its card, plus spin, bob and swing on every 3D item.
- **C.** Wins and hub idles: Victory dances, defeat slump, kill flex, and idle fidgets when standing around.
- **D.** Hub shopkeepers: Keepers wave, beckon, count coins and react when you walk up.

**I chose:** **A + B + C + D** (several picked)

**Claude asked (4 of 4):** Who runs File > Import 3D in Studio for the new models? It takes about 2-3 imports in total, and the rest is automated.

- **A.** You do it, by computer use *(recommended)*: You approve the dialog once, like last time. I'd need Studio in front during each import, and I'll tell you first.
- **B.** I'll press it: I give you the file path and the steps each time, and you run the import. Nothing touches your desktop, but the build waits on you.

**I chose:** **A** (the option Claude recommended)

## D052 — 2026-11-03 13:22 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-10_2026-11-02_D049-D052.png)

**Claude asked:** Studio's Import Preview window is open, but it looks blank white to me. It's the first of about three imports. What do you see on your screen?

- **A.** I see it, I'll press Import: It shows the batch-1 models. Leave the settings alone, press Import, and tell me when you've done it. I'll file the models and handle the next two batches the same way.
- **B.** Blank for me too: It's white on your screen as well, so Studio's panels aren't drawing. I'll cancel the import and we'll get Studio repainting first, which may mean restarting it. Your work is saved.

**I chose:** **A** (Claude marked no recommendation)

## D053 — 2026-11-03 19:16 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-11_2026-11-03_D053-D056.png)

**Claude asked:** The 34 new animations are a 371 KB data file that has to get into Studio. The agent first tried a compressed, encoded copy through a helper, and a safety check stopped it. It then retried in another form, which was blocked as a workaround, and it stopped there. Nothing was stored. How should the file go in?

- **A.** Write it in pieces *(recommended)*: The plain, readable animation file goes straight into the AnimationData script through Studio's normal tools, in chunks and with no encoding or helper. That's how the previous version went in. Nothing for you to do.
- **B.** Claude clicks Insert from File: The agent leaves a ready model file and I run Insert from File in Studio by computer use. This goes beyond the Import and Save you approved. It needs Studio in front, so it waits until you're out of your game.
- **C.** I'll do Insert from File: You press Insert from File in Studio yourself, with the path I give you. It's one step, and no data passes through me or the agents.

**I chose:** **B** (Claude recommended A)

## D054 — 2026-11-04 02:51 UTC — session a062a4e4 — [image](../screenshots/decisions/decisions-11_2026-11-03_D053-D056.png)

**Claude asked (1 of 4):** What mood should the hub have? Both reference games use a dark sky so that windows, lanterns and fire glow.

- **A.** Autumn dusk *(recommended)*: Deep blue dusk sky, lit windows, lanterns, fire and fog, keeping our autumn colours. Not Halloween, so it won't date. Matches stay in bright daylight, like BedWars.
- **B.** Keep golden hour: Today's warm afternoon light, with more detail added. The glow effects will show much less.
- **C.** Dark night: Near-black sky with strong neon, like Blockverse. The strongest glow, but the hardest to keep readable on phones.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Sprint and crouch don't exist in the game today, so they need keys. Which layout do you want? Phones get on-screen buttons either way.

- **A.** Ctrl sprint, Shift crouch *(recommended)*: The Minecraft layout, and Blockverse also sprints on Ctrl. Shift lock has to come off Shift.
- **B.** Shift sprint, Ctrl crouch: A common layout on Roblox. Shift lock also has to come off Shift.
- **C.** Ctrl sprint, C crouch: Keeps Roblox's shift lock camera on Shift, but crouch sits further from WASD.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Who can use the new Training arena, and with which classes?

- **A.** Everyone, all classes *(recommended)*: Any player can try every class and item there, with nothing saved and no rewards. It also works as try-before-you-buy for paid classes like Tank.
- **B.** Everyone, owned classes: Open to all players, but they can only use classes they already own. All items are still free to try.
- **C.** Studio only for now: A testing tool for you. Players never see it until you say so.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Blockverse shows the arm and held item in first person, and ours hides them when you zoom in. Should I build a visible hand?

- **A.** Yes, build it *(recommended)*: The arm and held voxel item show on screen in first person, with their own swing, mine, place and eat motions. About 6 to 8 new clips.
- **B.** Not now: First person stays empty for now. It can be added later.

**I chose:** **A** (the option Claude recommended)

## D055 — 2026-11-05 18:02 UTC — session 2e6aece3 — [image](../screenshots/decisions/decisions-11_2026-11-03_D053-D056.png)

**Claude asked:** The world needs Studio clicks: importing the new 3D models (a few times) and saving after each stage. You declined my permission request earlier, so who should press these?

- **A.** You, with a new OK *(recommended)*: You approve the permission once. I press Import 3D and File > Save, never Publish. Your other windows minimize while I click, and I restore them after. Fastest, since the work doesn't stop for you.
- **B.** I'll press them myself: I stop and tell you exactly what to click, about a minute each time. The work waits until you've done it, so it takes longer if you're away.

**I chose:** **A** (the option Claude recommended)

## D056 — 2026-11-05 18:23 UTC — session 2e6aece3 — [image](../screenshots/decisions/decisions-11_2026-11-03_D053-D056.png)

**Claude asked:** My plan generated the world's assets from code as plain voxel blocks. With Blender, how should the new hub assets be made?

- **A.** Hand-modelled, still blocky *(recommended)*: I model each asset in Blender with more shape and detail: bevelled timber, overlapping roof shingles, layered leaf clusters and painted textures. It keeps the blocky look of your items and characters. It costs more mesh and texture memory than voxel blocks, which I'd measure.
- **B.** Hand-modelled, smoother: Same Blender modelling, but rounder low-poly shapes rather than block-shaped ones. It can look richer, but it may not match the blocky items and characters already in the game.
- **C.** Keep voxel, just preview: Assets stay as generated voxel blocks, as in my plan, and Blender is only used for the sky and for preview renders. Cheapest and most consistent, but the least change in how fleshed out they look.

**I chose:** **B** (Claude recommended A)

## D057 — 2026-11-06 13:33 UTC — session 2e6aece3 — [image](../screenshots/decisions/decisions-12_2026-11-06_D057-D059.png)

**Claude asked (1 of 4):** Which overall layout should the bigger hub follow?

- **A.** Plaza town + river ring *(recommended)*: Like your plaza screenshots: grand stairs from the spawn down into a big square with the portal gate at the far end, three walk-in buildings on each side. A river with bridges circles the town; Training yard, Hall of Fame boards and a garden park sit across the bridges, like the voxel island.
- **B.** Plaza town only: The same town square and six buildings, with Training, boards and garden just behind the buildings. No river. Most compact, shortest walks, lowest cost.
- **C.** Island districts: Each building gets its own clearing along winding paths, with a river, bridges, hills and towers in between. Most to explore, longest walks, hardest to read from the spawn.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** How much bigger should it be?

- **A.** Twice as wide *(recommended)*: About 320 x 290 studs, four times today's area. Spawn to the portal about 5 seconds' walk, the farthest door about 10. The HUD buttons still open every panel from anywhere.
- **B.** One and a half times: About 240 x 216 studs, a bit over twice the area. Cheaper on phones, buildings closer together, less room for the river.
- **C.** Three times as wide: About 480 x 430 studs, nine times the area. Very grand, but 15+ second walks and the heaviest cost on phones.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Your pictures are all bright daytime; the hub is autumn dusk now. Which sky?

- **A.** Bright day *(recommended)*: Blue sky, sun high, like all four outdoor pictures. Warm candlelight stays inside the buildings, which makes the interiors stand out.
- **B.** Keep autumn dusk: The orange evening you approved at Gate B, with lit windows and braziers.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** How far inside should players be able to go?

- **A.** Ground floor rooms *(recommended)*: Every building gets a full furnished ground-floor room with its keeper behind a counter, like your tavern picture. Upper storeys are outside looks with lit windows. The roof hides while you're inside so the camera can see.
- **B.** Two floors in the big ones: Same, plus stairs to a walkable balcony or upper floor in the Classes hall and the Library. More to build and test, more cost.

**I chose:** **A** (the option Claude recommended)

## D058 — 2026-11-06 18:38 UTC — session 2e6aece3 — [image](../screenshots/decisions/decisions-12_2026-11-06_D057-D059.png)

**Claude asked (1 of 4):** Is the Forge's style right for the whole town?

- **A.** Yes, build the kit *(recommended)*: Half-timbered cream plaster, dark timber, terracotta tiles outside; warm tavern-style room on slate inside. The designer models the rest of the kit in this style.
- **B.** Changes first: Tell me what to change (pick Other and type it) and the designer redoes the Forge before the kit grows.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Which tree palette?

- **A.** B: green, autumn accents *(recommended)*: Mostly green canopies with a few amber clusters: reads as a sunny day and frames the red roofs, keeps a harvest note. Falling leaves turn amber.
- **B.** A: autumn, as today: The orange and red canopies you approved at Gate B. Reads as late autumn under the blue noon sky.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** What word goes on the Forge's sign?

- **A.** UPGRADES in gold *(recommended)*: Matches the HUD button and the panel players open there. Already built.
- **B.** FORGE in white: Like your reference picture. One new word piece (about 1,000 triangles); the HUD still says Upgrades.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** How should the six buildings tell themselves apart?

- **A.** One town palette *(recommended)*: All cream plaster, dark timber and red tiles, like a real town; each told apart by its word, shutters, canopy and what's outside it. Already built this way.
- **B.** Keep greybox colours: Each building keeps its own colour (blue Classes, pink Index, red Forge...) on its plaster or tiles. About 5 more texture cells.

**I chose:** **A** (the option Claude recommended)

## D059 — 2026-11-07 15:27 UTC — session 4b846bc3 — [image](../screenshots/decisions/decisions-12_2026-11-06_D057-D059.png)

**Claude asked (1 of 2):** The town and the Vault are done in Studio (behind the Studio-only Polish switch). What should the next round be?

- **A.** Slice 6: match maps *(recommended)*: Next step in the approved round plan: decorate all 6 modes' match maps with the town's art kit (trees, lamps, banners, Bed Wars generator shrines, Duels stands, Murder Mystery rooms). Never breakable, block rules and bot paths unchanged. Then Slice 7 (class gear), then Gate C.
- **B.** Slice 7: class gear first: Each of the 8 classes gets 2-3 voxel gear pieces (Knight helm and shield, Miner hard hat and lamp, Medic bag) so classes read as distinct on cards, statues and in play. Match maps come after.
- **C.** Release push first: Get what's built ready to go live: fix the Murder Mystery murderer leak (T33), add touch controls so phone players can fight and build (P1, live v53 too), run C114, and a real-phone check. Then turn the switches on and publish. Slices 6 and 7 come after.

**I chose:** my own answer: "Do both slice 6 and 7 at the same time with ultracode. Rather than voxel gear pieces let's use blender to make them." (Claude recommended A)

**Claude asked (2 of 2):** You said the light shaft is fine. Is the rest of the Vault approved too (lid breathing, the knock on E, the glints, the rattle sound)?

- **A.** Yes, all approved: Close the Vault look (ask 35). Gate H (playing the whole town) stays open separately.
- **B.** Haven't played it yet: Keep the Vault look open; you'll play it in Studio with Gate H.
- **C.** Approved, and Gate H too: You've played the town and the Vault and both are good: close asks 35 and 32.

**I chose:** **A** (Claude marked no recommendation)

## D060 — 2026-11-09 13:46 UTC — session 94fadc9d — [image](../screenshots/decisions/decisions-13_2026-11-09_D060-D062.png)

**Claude asked (1 of 4):** How far should monetization go? (The audience isn't set to 16+ yet. Robux-bought random items and pay-for-advantage need that declared.)

- **A.** Cosmetics-first *(recommended)*: Keep Gem packs and passes. Add a first-purchase offer, a daily shop rotation, chest bundles (multi-open discount), a seasonal cosmetic pass and Premium perks. Nothing new that buys power.
- **B.** Everything allowed at 16+: All of the above plus paid class kits, Robux-direct chests, limited-time power boosts. Needs the 16+ audience and questionnaire set first.
- **C.** Keep it light: Just tune prices and the Gem pack value curve, add a first-purchase offer and analytics. No new product types yet.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 4):** What should "outfits" be?

- **A.** 3D sets like class gear *(recommended)*: Blender-modelled torso, arm and leg pieces welded onto the blocky body, sold as full sets. Same quality bar as the class gear you liked.
- **B.** Painted clothing: Shirt and pants textures painted on the blocky body. Cheap and lots of variety, but flat.
- **C.** Both: Painted base outfits plus 3D accent pieces (belts, pauldrons, scarves) on top.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** When should the bots fix reach live players?

- **A.** Fix first, ship soon *(recommended)*: Fix the queue bugs (Studio fill off, and the live countdown that can start before bots fill), review and test, then you press Publish. The bot-ownership fix goes out with it.
- **B.** Bundle with the big drop: Fix now in Studio but publish only with the new assets and cosmetics.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Which voxel things should become Blender models?

- **A.** Items, armor, chests *(recommended)*: Swords, tools, bows, food, Murder Mystery knife and gun, visible chain/iron/diamond armor in Bed Wars, the cutscene chests, hats and capes, with icons regenerated. Placeable blocks stay textured cubes.
- **B.** Held weapons and tools first: Start with what's in the hand and the icons; chests, armor and cosmetics later.
- **C.** Only the loot you unbox: Crate cosmetics and chests; leave weapons and tools voxel.

**I chose:** **A** (the option Claude recommended)

## D061 — 2026-11-09 14:09 UTC — session 94fadc9d — [image](../screenshots/decisions/decisions-13_2026-11-09_D060-D062.png)

**Claude asked (1 of 3):** Some countries ban paid random items (Roblox's PolicyService tells us per player). What do players there see?

- **A.** Block chests, sell items *(recommended)*: There, chest Open buttons and keys are hidden and a Workshop sells the same items directly at fixed prices. Passes, boosts, season pass and kits stay on sale everywhere.
- **B.** Hide all money→Gold: Today's rule: there, every Robux path that leads to Gold (passes, boosts, season pass, kits) is hidden too, since Gold buys Wood Chests. Much less to sell in those regions.

**I chose:** my own answer: "We give % rates for everything. We are following guidelines" (Claude recommended A)

**Claude asked (2 of 3):** You set the most expensive item at about $5 (R$399) on 2026-10-29. Keep that ceiling?

- **A.** Lift it *(recommended)*: Add a Gem Hoard (R$799, 1,300 Gems, +45% Best value) and a 10-key chest bundle (R$649 with a guaranteed Epic). Bigger packs give the best per-Robux value.
- **B.** Keep ~$5 max: Nothing above R$399; the top Gem pack gets the best bonus instead.

**I chose:** **B** (Claude recommended A)

**Claude asked (3 of 3):** What may Robux "power boosts" touch?

- **A.** Progress only *(recommended)*: Boosts double match Gold and XP for 10 or 30 matches. Robux never buys combat stats beyond what Gold already buys (upgrades, Tank). Keeps PvP fair for free players and the leaderboards honest.
- **B.** Combat boosts too: Also sell timed in-match buffs (e.g. extra health or speed for some matches), capped. Faster money, but paying players beat free players and bots matter less.

**I chose:** **A** (the option Claude recommended)

## D062 — 2026-11-10 20:31 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-13_2026-11-09_D060-D062.png)

**Claude asked (1 of 4):** On phones there are no buttons to swing, break, place, eat or draw the bow (the code only reads mouse clicks). Which control style should phones get?

- **A.** On-screen buttons *(recommended)*: Bed Wars mobile style: aim with the centre crosshair, a big Attack/Break button (hold to break, hold to draw the bow) and a Place/Use button (hold to keep placing, tap to eat) on the right side, above jump.
- **B.** Tap the world: Tap a block or player to act on what you tapped; long-press to break or place. Fewer buttons, but aiming is less precise in fights.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Crouching already stops you walking off an edge, but in first person you can't look down far enough to hit the side of the block you stand on, so you can't bridge like Bed Wars. How should bridging work?

- **A.** Bridge assist *(recommended)*: While crouched at an edge, aiming at the top of your support block near the edge places the block on its side face out over the drop, like Roblox BedWars. Works the same on PC and phone; the server already accepts it.
- **B.** Only fix the reach: Let the crouch overhang a little further and lower the camera so a careful look-down hits the side face. Truer to Minecraft, harder on phones.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** The Locker's 'Seen by others' is a small front-on viewport, so capes are hidden, and trails, name colour, title, frame and kill message can't show. How should cosmetics be viewed?

- **A.** Dressing room stage *(recommended)*: Opening the Locker moves the camera to a lit stage with your real character: drag to turn, front/back buttons, trails and effects play, your name tag with colour and title shows; the item list sits at the side and you can try on before wearing. Works on phones too.
- **B.** Bigger panel preview: Keep it inside the Locker panel but larger, three-quarter view, turnable, better lit, with 2D overlays for name tag, title, frame and kill line. Trails and particles still can't show.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** For the cosmetics themselves (today: flat voxel capes and hats on one shared texture), what scope do you want first?

- **A.** Viewer, then remake *(recommended)*: Build the dressing room first, then remake the 5 hats and 7 capes in Blender at the class-gear quality you liked (draped capes), with a look board for you to approve; new items, outfits and effects follow after.
- **B.** Full revamp at once: Viewer plus the whole Part B wearables wave together: remade hats and capes, 10 new hats, 6 new capes, 4 outfit sets, textured trails and new effect slots. Bigger, slower, more boards to approve.

**I chose:** **B** (Claude recommended A)

## D063 — 2026-11-15 02:07 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked (1 of 3):** Should a class outfit also show in modes without classes (Duels, TNT Run, Spleef, Murder Mystery)? Today it only shows in matches where you play its class, as the Locker says ("Shows in matches when you play the Knight").

- **A.** Own class only *(recommended)*: Keeps today's rule and the Locker wording. No extra work or testing.
- **B.** Show it everywhere: Your outfit also shows in classless modes. Needs a rule change, a Locker wording change and a check in each of those four modes.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** Can the wardrobe ship before its wear sounds, try-on motions and chest-reveal stands? Those three would follow in a later update.

- **A.** Ship without them *(recommended)*: The wardrobe goes live sooner. Trying items on is silent and still, and chest reveals use today's stand.
- **B.** Wait for them: The wardrobe goes out with sounds, motions and stands. Adds an art and sound pass before release.

**I chose:** **B** (Claude recommended A)

**Claude asked (3 of 3):** The plan has Release 2 as one publish: the wardrobe and Kits, plus Slice 11 (textured trails, kill effects, auras, win effects) and Slice 12 (bigger chest pools with odds). Which goes live first?

- **A.** Wardrobe and Kits first *(recommended)*: Ship the 38 items, the dressing room and the Kits now. Slices 11 and 12 come as their own later updates.
- **B.** Everything together: Keep the original plan: the wardrobe waits until Slices 11 and 12 are built and tested too. Much longer before anything goes live.

**I chose:** **B** (Claude recommended A)

## D064 — 2026-11-15 18:44 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked (1 of 4):** Slice 11 effects board (claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M): which look should the new trails, kill effects, auras and win effects use? It also sets the look of the Mythic and Legendary hat and cape effects you approved.

- **A.** B Glow Forge *(recommended)*: Soft painterly glow, haloed sparks, feels expensive. Matches your "Bigger works" on Mythic. Trade-off: less contrast on bright grass; hub 117 of 120 particles.
- **B.** A Crisp Cut: Clean hard-edged shapes, inked edges, flat colour bands. Reads best on bright grass; cheapest (match 67 of 80). Trade-off: less magic at Epic and up.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Kill effects (play where the kill happened, seen within 120 studs): which tone?

- **A.** B Heroic burst *(recommended)*: A ring runs along the ground, then a column rises. Up to 1.5 s.
- **B.** A Playful pop: Bursts out and falls back down. Under 1.5 s.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Auras (hub and dressing room only, never in a match): how loud?

- **A.** A Quiet, on everyone *(recommended)*: A ground ring and a few motes. Keeps the outfit and cape fully visible, which matters in a wardrobe release.
- **B.** B Full body: A column of motes and a glow behind you, full on you and the 2 nearest players, quiet beyond. Covers some of the outfit.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Trails: should Rare and better trails also shed a few particles?

- **A.** B Ribbon + particles *(recommended)*: Rare and up shed 2-4 sparks, petals or stars behind the textured ribbon. Still under the 80-particle match cap (74).
- **B.** A Ribbon only: Just the textured ribbon; only the Mythic Void trail adds its star stream.

**I chose:** **B** (Claude recommended A)

## D065 — 2026-11-15 18:47 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked:** Run the wardrobe re-check now? It takes about 60 minutes of Studio play sessions: the new try-on sounds, the load-before-swap fix, the hat drop, sparkle sizes, the mannequin heading and the regression checks. Nothing for you to click. It needs the display awake (it sleeps after 15 idle minutes) and no game started on the PC.

- **A.** Go, Studio in front: You bring Studio to the front now and keep the PC from idling 15 minutes (a mouse nudge now and then). Full frame rate, best for the frame strips.
- **B.** Go, Studio behind: You keep using the PC (no games) with Studio behind other windows. About 15 frames a second: the code checks are unaffected, the frame strips are coarser.
- **C.** Later: Hold the re-check; Claude carries on with the Slice 11 spec and tells you when it is ready.

**I chose:** **A** (Claude marked no recommendation)

## D066 — 2026-11-15 20:41 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked:** Dressing room, the first time you try on each piece in a visit: the old piece stays and the try-on sound plays at once, then the new piece drops on. Either way it is never blank or a grey shell, and later taps of the same piece are instant. Which do you want?

- **A.** Quick, then sharpens *(recommended)*: The piece drops on about 0.4-0.8 s after the tap; its texture may be slightly soft for a moment and sharpens during the drop and sparkle.
- **B.** Always crisp: The piece waits until its texture is fully sharp: about 0.1 s if it was already seen, but up to 1-1.5 s on a never-seen piece.

**I chose:** **A** (the option Claude recommended)

## D067 — 2026-11-15 23:08 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked:** Deadlock is running. Last time a Studio play test ran alongside Deadlock, Studio's graphics crashed ("Device removed"). Studio also has unsaved edits from both wardrobe fix rounds (13 scripts, all Studio-only, safe to publish). How should I run the hour-long re-check?

- **A.** Save first, then run *(recommended)*: You save in Studio now (File > Save to Roblox; it publishes nothing), so a crash loses nothing; then I run it behind Deadlock at whatever frame rate Studio gets.
- **B.** Run now, no save: I start right away behind Deadlock. If Studio crashes, the edits are in the repo and can be re-applied, but that costs time.
- **C.** Wait until I close Deadlock: Hold the re-check; I keep working offline on the Slice 11 effects.

**I chose:** my own answer: "deadlock is tabbed out. go ahead" (Claude recommended A)

## D068 — 2026-11-16 03:36 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-14_2026-11-15_D063-D068.png)

**Claude asked:** Start the Slice 11 effects session now? It's about 90 minutes of Studio play: the 12-mark effects check, the wardrobe and memory reruns (including an 8-player match), and the screenshots for your effects review. Nothing for you to click. Timing checks and screenshots need Studio in front at full speed; no game started during it.

- **A.** Studio's in front: You bring Studio to the front and keep the PC awake (a mouse nudge every 10 minutes or so). Everything runs, including the review screenshots.
- **B.** Run it behind: Keep watching YouTube with Studio behind (about 15 fps). The code checks run now; the frame-timed checks and screenshots wait for a later slot with Studio in front.
- **C.** Later: Hold the session; nothing runs in Studio until you say.

**I chose:** **B** (Claude marked no recommendation)

## D069 — 2026-11-18 20:19 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-15_2026-11-18_D069-D072.png)

**Claude asked (1 of 2):** Release 2 saves four new fields for each player (the class outfit, kill effect, aura and win effect they wear). Keep the save format at version 3 with no upgrade step (older servers ignore the fields; rolling back loses nothing), or move to version 4 with an upgrade step in the switch-on change?

- **A.** Keep v3 *(recommended)*: No upgrade step. Older servers leave the new fields alone, and going back to today's version loses nothing.
- **B.** Move to v4: An upgrade step sets all four new fields on every saved player, written into the K3b change.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 2):** The Champion Bundle store icon (the picture I just sent: Champion Cape and Hat with three gems, no text): OK to set it as the product's icon on Creator Hub in your Chrome, with your OK on the save?

- **A.** OK, upload it *(recommended)*: I set it on developer product 3730470072 in your Chrome; you OK the save; I read it back. No price, name or description change.
- **B.** Ship with default icon: Release 2 goes out with Roblox's default product icon; the picture can be added later.
- **C.** Redo the picture: Tell me what to change; the K3b precondition waits for the new picture.

**I chose:** **A** (the option Claude recommended)

## D070 — 2026-11-18 20:22 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-15_2026-11-18_D069-D072.png)

**Claude asked:** The Champion Bundle icon is staged on Creator Hub (developer product 3730470072; name, description "250 Gems, the Champion Hat and the Champion Cape. One per account.", R$199 and managed pricing unchanged). Press Save Changes now? Roblox moderates the image before others see it.

- **A.** Yes, save it: I press Save Changes once, then read the icon back.
- **B.** Don't save: I leave the page without saving; nothing changes on Creator Hub.

**I chose:** **A** (Claude marked no recommendation)

## D071 — 2026-11-18 21:08 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-15_2026-11-18_D069-D072.png)

**Claude asked (1 of 2):** In the town, how many players' auras and hat/cape effects should show at once (nearest first)? Today's limit of 6 and 6 measured 107.55 of the town's 120-particle budget. Each extra pair adds roughly 18, so I'd raise the town budget to match, which costs more GPU on phones.

- **A.** 8 and 8: About 145 particles at the busiest; the town budget goes from 120 to about 150.
- **B.** 10 and 10: About 180 at the busiest; the town budget goes to about 185. Heavier on low-end phones.
- **C.** Everyone in range: No count limit: every player within 60 studs shows; the budget then scales with the crowd and low-end phones may drop frames in a full town.

**I chose:** **C** (Claude marked no recommendation)

**Claude asked (2 of 2):** The dressing room's Win Effect preview cuts off the start of Starfall Crown, Fireworks and Confetti Shower (they start above the frame). Use the taller Win Effect camera shot, so you see each one from its start?

- **A.** Yes, taller shot *(recommended)*: A data-only change: the Win Effect tab gets its own 13.8-stud-tall shot; checked at desktop and both phone sizes.
- **B.** No, keep it: The preview keeps the full-body shot used for outfits.

**I chose:** **B** (Claude recommended A)

## D072 — 2026-11-18 21:56 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-15_2026-11-18_D069-D072.png)

**Claude asked (1 of 3):** Round 2 of the effects needs 6 new textures uploaded to Roblox through Studio (a popping bubble, a cherry petal, a flame tongue, and the repainted Bubbles, Snow and Blossom ribbons; previews on the round 2 page), each verified pixel for pixel. OK to upload them?

- **A.** Yes, upload them *(recommended)*: Claude uploads the 6 through Studio, checks each pixel for pixel, and records the ids; then the redone effects are built in Studio for your retake.
- **B.** Not yet: Nothing is uploaded; the round 2 build waits.

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 3):** Meteor Shower's night band: keep it as shown on the round 2 page (nearly solid, a little glow), or make it fully dark? Fully dark reads best by day, but Firefeathers' warm hem glow (marked Good) would lose its glow too, by the rule that a Legendary effect's glow stays dimmer than its Mythic partner's.

- **A.** Keep as shown *(recommended)*: The band stays nearly solid with a little glow; Firefeathers keeps its glow.
- **B.** Fully dark: The band goes fully dark; Firefeathers' hem glow is dimmed to match the rule.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** Studio has been in a play session since about 21:00 UTC with you as the only player, which is blocking the reviewed aura fix. Is that session yours, and can I apply the fix once it's stopped?

- **A.** Stopped, go ahead: The session is stopped (or you'll stop it now); Claude applies the aura fix in Edit.
- **B.** Still playing: Claude waits; nothing is applied while the session runs.

**I chose:** **A** (Claude marked no recommendation)

## D073 — 2026-11-19 13:42 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-16_2026-11-19_D073-D075.png)

**Claude asked (1 of 4):** Town crowd ('everyone in range'): every player within 60 studs keeps showing its aura and hat or cape effect, but to stay inside the town's particle budget the strength steps down as the crowd grows. You and the nearest wearer stay full and up to six auras and six trails stay full; the rest are quieter, and in a big crowd the farthest show a lighter version (just the aura's ring, just the Mythic's soft glow). With 6 players or fewer it looks exactly as now; only past 49 players within 60 studs would the farthest turn off. OK?

- **A.** Yes *(recommended)*: Everyone in range shows; strength steps down with the crowd; the town stays within its 120-particle budget (60 on low graphics).
- **B.** Raise the budget: Keep more players at full strength by raising the town budget above 120; heavier on phones (say how far in chat).

**I chose:** **A** (the option Claude recommended)

**Claude asked (2 of 4):** Mythic full in matches (Legendary follows the same rule): full strength on you and the nearest wearer, the next wearers a step quieter, every wearer within 60 studs showing at least its glow, and effects keep playing through the win (only trail stars pause). That raises the match particle limit from 80 to 106; full strength on every wearer would need 163 with 8 players and 214 with 12. OK?

- **A.** Yes *(recommended)*: Full on you and the nearest; others step down; match budget 106.
- **B.** Full on everyone: Every wearer at full strength: about 163 particles with 8 players and 214 with 12, roughly double; phones may stutter in matches.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Flash safety: the game's 3-flashes-a-second rule would count the whole screen instead of each effect, so in a crowd only your own and the nearest flashing effect (Storm bolts, Static Crackle, sparkles) flash at a time, and a Thunderclap briefly stills the others. A crowd of Storm trails would otherwise reach 15 flashes a second. OK?

- **A.** Yes *(recommended)*: At most 3 flashes a second on screen, yours first.
- **B.** Per effect only: Keep the per-effect rule only; a crowd can flash up to about 15 times a second.

**I chose:** **A** (the option Claude recommended)

**Claude asked (4 of 4):** Phones: the crowd's frame cost can only be measured on the PC before release (the stand-in crowd is Studio-only and bots wear nothing). OK to accept the PC reading, check the town and a match on your phone right after the Release 2 publish, and lower the limits (one-line settings and a new publish) if it stutters?

- **A.** Yes *(recommended)*: PC reading now, your phone check right after the publish, limits lowered by settings if needed.
- **B.** Lower limits now: Ship Release 2 with lower town and match budgets to be safe on phones, and raise them later if your phone check is smooth.

**I chose:** **A** (the option Claude recommended)

## D074 — 2026-11-21 02:08 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-16_2026-11-19_D073-D075.png)

**Claude asked (1 of 3):** VoxelWars Release 2 still needs PC time from you, with the display on and no game open: about 20 minutes for the save-format check, a few minutes with a window over Studio for the two low-graphics screenshots, then about 2.5 hours of checks after the switch-on change. I drive Studio and you click nothing. How do you want to give that time?

- **A.** Two sittings *(recommended)*: The 20-minute check and the screenshots now. I prepare the switch-on change and get it reviewed in the meantime, then you save and we do the 2.5 hours of checks in a second sitting.
- **B.** Tonight, in one go: About 3 hours or more from now, with some waiting while the switch-on change is reviewed between the parts.
- **C.** Not today: I prepare and review the switch-on change without Studio, and you tell me when the PC is free.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 3):** Right after you publish Release 2 (Alt+P), the servers need restarting so no old Release 1 server keeps running. Who presses Restart servers for updates in Creator Hub?

- **A.** You do it *(recommended)*: I open VoxelWars in Creator Hub in your Chrome and press Restart servers for updates after you OK the click.
- **B.** I'll do it: You press it yourself in Creator Hub (VoxelWars > ... > Restart servers for updates) right after the publish.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** Today's Gold numbers are still marked as placeholders: 25 Gold per match, 10 per kill, 100 per win, 50 per level, the Wood Chest at 250 Gold and Workshop items at 500-3000 Gold. Only Studio shows a "Test prices" note for this, and live players don't see it. What should happen to these numbers for Release 2?

- **A.** Keep today's *(recommended)*: They ship as they are, the Studio-only note comes off in the switch-on change, and we revisit them with real play data after the launch.
- **B.** Show me a page first: I make a page with every Gold reward and price for you to mark keep or change before the switch-on change.

**I chose:** **A** (the option Claude recommended)

## D075 — 2026-11-23 15:45 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-16_2026-11-19_D073-D075.png)

**Claude asked (1 of 4):** VoxelWars block-game update for tomorrow: how much goes in? Wave 1 is the feel (block-game knockback with sprint-hits, falling crits, fall damage, double-tap-W sprint, block-break debris, Sky Wars chest refill). Wave 2 adds TNT, Fireballs and Snowballs. Each wave is tested and publishable on its own, so if Wave 2 runs late, Wave 1 is already live.

- **A.** Feel + TNT/Fireball *(recommended)*: Wave 1, plus TNT and Fireballs in Bed Wars (and TNT in Sky Wars centre chests). Snowballs and diamond team upgrades come next.
- **B.** Feel only: Wave 1 only: the safest for tomorrow. Explosives and team upgrades come after.
- **C.** Everything: Waves 1 and 2, plus Snowballs (Spleef, Sky Wars) and Bed Wars team upgrades bought with diamonds. The most risk of missing tomorrow.

**I chose:** my own answer: "research what each of these games need to succeed. What makes them fun? Spend some time understanding what makes each game mode fun. Then let's compile a list of requirements" (Claude recommended A)

**Claude asked (2 of 4):** Movement speed in VoxelWars: keep Roblox speeds or slow everyone down to the classic block-game pace? Sprint is already 1.3x walk, the same ratio as the classic game.

- **A.** Keep Roblox speed *(recommended)*: Walk 16, sprint about 21. Crouch slows to the classic 0.3x for careful bridging. Roblox players are used to 16; slower can read as sluggish.
- **B.** Classic pace: Walk about 13, sprint about 17, crouch about 4 (exact classic speeds at 3 studs a block). Most faithful, but slower than most Roblox games.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 4):** Jumping in VoxelWars: keep today's quick jump or switch to the floatier classic block-game arc (lower gravity, about 0.55 s in the air instead of 0.42 s)?

- **A.** Keep today's jump *(recommended)*: No risk to bot pathing or the arena checks. The fastest path to tomorrow.
- **B.** Floatier classic arc: Feels closer to the classic game, but changes bot jumps, knockback arcs and arena spacing checks, so it adds testing time.

**I chose:** my own answer: "Minecraft style" (Claude recommended A)

**Claude asked (4 of 4):** Fall damage in VoxelWars matches: falling more than 3 blocks costs 5 HP per extra block (the classic rule), and a fall after a hit credits the hitter. Which modes should have it?

- **A.** Bed Wars, Sky Wars, Duels *(recommended)*: Plus Training, so you can practise. Off in TNT Run, Spleef and Murder Mystery, where falling is the game or there is no combat.
- **B.** No fall damage: Keep today's rule: only the void kills.

**I chose:** **A** (the option Claude recommended)

## D076 — 2026-11-24 07:31 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-17_2026-11-24_D076-D078.png)

**Claude asked (1 of 3):** By "edge players" in a 50-player server, which do you mean? (pick all that apply)

- **A.** Overflow / waiting: Players left over when every match is full or every arena slot is busy: they wait in the hub or get bots. Fix: more arenas per server, queue rules, sending them to another server.
- **B.** Weak devices / bad ping: Low-end phones and laggy connections in a busy server. Fix: streaming, lighter effects, per-device quality, network budgets.
- **C.** Far from the action: Players spread across many arenas and the hub at once. Fix: load only what's near each player (streaming), cap the arenas built at once.

**I chose:** **A** (Claude marked no recommendation)

**Claude asked (2 of 3):** With 50 players in one server, should matches get bigger, or should the server run more matches at once?

- **A.** More matches at once *(recommended)*: Keep match sizes about as they are (e.g. Bed Wars 4 teams), and run several matches side by side so 50 players are all playing. Lower risk; maps only need to fit the new movement.
- **B.** Bigger matches: Grow the modes (e.g. Bed Wars 8 teams, Sky Wars 12-16 players). Maps must also grow with player count; more load per match.
- **C.** Both: Some modes bigger, plus more matches side by side.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** For fitting the maps to the new movement, what matters most to you?

- **A.** Island spacing: Gaps between islands sized for the new jump and knockback, so bridging and void kills feel right.
- **B.** Island and arena size: Islands big enough that a 17-stud sprint hit doesn't knock everyone off instantly; arenas sized to the player count.
- **C.** Build space and height: Room to build bases, bridges and defenses: build-height limits, mid island, generator layout.

**I chose:** **A + B + C** (several picked)

## D077 — 2026-11-30 15:18 UTC — session 07ec0b0e — [image](../screenshots/decisions/decisions-17_2026-11-24_D076-D078.png)

**Claude asked:** May I read VoxelWars' version list and the new version's place file in a Creator Hub tab in your Chrome? It's read-only and nothing is saved to disk. It proves which version went live and that it holds this build's scripts.

- **A.** Yes, read it *(recommended)*: Open a new Creator Hub tab, read published-versions, compare the new version's script sizes with Studio, close the tab
- **B.** Not now: Record the press time from Studio's log only; leave the version number unproven

**I chose:** **A** (the option Claude recommended)

## D078 — 2026-12-06 15:21 UTC — session 1f146e7a — [image](../screenshots/decisions/decisions-17_2026-11-24_D076-D078.png)

**Claude asked (1 of 3):** Which game should the submission present as the application?

- **A.** Heavyweight Harvest *(recommended)*: Giant Pumpkin: Public on Roblox, 42 scripts, built from scratch with no purchased kit, and has the clearest story (one-session build, your critique of the AI-built UI, then drops). Hold Fast and VoxelWars appear as supporting history.
- **B.** VoxelWars: Largest: 167 scripts, v806, most review and test reports. Still private on Roblox, and the folder is big to sort for a public repo today.
- **C.** The whole studio: T-Interactive as the product with all three games. Richest evidence but the least like 'one complete application', and the most to check before making public.

**I chose:** **B** (Claude recommended A)

**Claude asked (2 of 3):** The current repo must stay private (purchased kit source, place IDs, key scope). How should the public repo be made?

- **A.** Build locally, I review *(recommended)*: I assemble a clean new repo in a submission/ folder with no kits, no secrets and fresh history. You look at it, then tell me to create the public GitHub repo and push.
- **B.** Build and publish now: I assemble it, run the secret and kit checks, then create a public repo under WazzyTheJazzy and push without a further stop.
- **C.** Build locally, I push: I assemble it and you create the GitHub repo and push yourself.

**I chose:** **A** (the option Claude recommended)

**Claude asked (3 of 3):** The assignment wants screenshots of all prompts, but only the text of your 472 prompts survives in the transcripts. How should the /screenshots folder be filled?

- **A.** Rendered transcript images *(recommended)*: I render every prompt verbatim, with date and session, into numbered PNG pages, labelled in the README as rendered from the saved transcripts. You can add a few real app screenshots on top.
- **B.** Rendered key prompts only: About 40 pivotal prompts as images (planning, corrections, rejections), with the full 472 as a text log in the repo.
- **C.** I'll capture them myself: I give you a list of the sessions and prompts worth capturing and you screenshot the Claude app yourself.

**I chose:** **A** (the option Claude recommended)

