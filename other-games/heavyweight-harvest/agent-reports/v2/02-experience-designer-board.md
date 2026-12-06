=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 1 (one-shot folder mode)
Studio: none (board)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/02-experience-designer-board.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md
Mode: board

SUMMARY: The board shows Drop 1 the way a player would meet it. One goal chip; the patch, the stall and the stage as the interface; a three-second weigh-in at the scale; people and sound at the fair; picture cards everywhere. Two directions, A "Painted Fair" and B "Picnic", differ on four real choices, and everything else appears once under "Same in both". Each of the diary's six findings has a fix in both directions, shown beside the matching v1 capture.

BOARD:
- File: T-Interactive/games/giant-pumpkin/art/board/index.html   Frames: 35 (33 phone at 844x390, 2 desktop at 1920x1080)   Directions: A and B
- Publish the folder as one Artifact: index.html plus the 94 files it references (list: tools/board/refs.txt). That is img/s/ (83 WebP copies of the renders, 128 or 256 px, made by the generator; the original PNGs are untouched), img/before/ (10 of the diary captures) and img/v1/hub.jpg, about 1.0 MB of images. The page follows the Artifact contract: no skeleton tags, `<title>` "Weigh-Off Direction Board" in the first 8 KB, colour tokens with dark mode, Google Fonts only, and a small inline script.
- Generator: tools/board/gp_page.py (`python -B gp_page.py`, needs Pillow). It rebuilds the page and the WebP copies, byte-identical to the published file. Edit the board through it, not by hand.
- Checked by rendering it headless: no horizontal overflow at 390 px, plus the 1200 px desktop layout, dark mode, and every frame at 1:1.
- Top: what v1 gets wrong, with diary captures 01 (gate post) and 08 (harvest card), and the six diary findings each paired with its fix.
- What you're choosing: the four choices with A and B side by side, how to answer ("A, but 3B"), the designer's lean, a 7-crop by 4-look Index comparison of pure against blend beside v1's Index (capture 15), and the list of things decided for both.
- A1 Your patch: HUD (coins, "Next ribbon: 250 lbs" at 85%, seed bag); paper weight tags; the ripe Sugar Pie glowing and swaying; a painted bubble beside it (Water refilling, Boost ×2, Weigh glowing); the empty plot glowing; the next plot's sign "50,000 coins"; the pass plot's brass sign; a neighbour's giant at "1,980 lbs".
- A2 Seed stall: the keeper waving behind crates of today's stock; a painted board of picture cards (rarity pill and colour band, dots for seeds left, price on the buy button, moon for overnight crops); a "Next cart" road. Shown beside v1's stall panel (capture 11).
- A3 Seed bag: opened from an empty plot; held seeds as cards with counts and a Plant button.
- A4 Index: opens from a book on the Records Board; rows per crop, Festival column, "9 of 28 found", row bonuses, missing cards faded with "Not yet", one gold for every Golden.
- A5 Treat tent: 2x Growth R$ 299, +1 Patch Slot R$ 249, Brass Watering Can (Owned), Instant Grow R$ 39; the close button is as big as a buy button.
- A6 Gift: pops up on join; seven picture tiles, Day 3 lit, Collect, "Miss a day and it waits for you."
- A7 Desktop: the same patch at 1920x1080; HUD at a fixed size, top centre; bubble sized for a mouse.
- B1 Your patch: rounded white labels; a ring under the tapped Sugar Pie; a tray between the thumbs (portrait, "212 lbs", Ripe, Water, Boost, Weigh).
- B2 Seed stall: the same keeper and crates; a white card with a gingham header; tinted portrait circles, rarity pills, stock dots, green price pills. Shown beside v1's empty stall (capture 10).
- B3-B6 Satchel from the bag button: Seeds, Index (blend: every card different), Treats (scrolled to Instant Grow and Coins S/M/L at R$ 39/49/149/399), Gift (red dot on the tab).
- B7 Desktop: the same patch with the tray low in the middle.
- Weigh-in, animated: a real-speed loop (patch, camera to the scale, drop, count 0 to 312, Red ribbon, coins, home), with a replay button. Its resting frame, also used under reduced motion, is the ribbon moment.
- Weigh-in 0.0 / 0.6 / 1.2 / 2.0 / 2.4 / 3.0 s: lift with dirt and leaves; bounce onto the brass scale with dust and "Tap to skip"; the count; the Red ribbon pinned on the pumpkin, confetti, the host's cheer and the "New ribbon! 250 lbs · +250 coins" banner; coins to the purse (8,230, "+3,120 coins"); home, with the plot glowing and the chip on "Next ribbon: 500 lbs".
- Mutation in A's colours and in B's colours: a Golden Lumina, gold from the lift (no reveal), sparkles, 3× coins, "new in your Index".
- Quick weigh-in (1 s): the pumpkin pops off, a "104 lbs" stamp with a green ribbon over the plot, coins to the purse; the camera stays.
- First session at 0 s: spawn behind the avatar facing their own patch; the host waves "Welcome to the fair! This patch is yours."; a sparkle trail to plot 1 glowing under a seed bag; chip "Your first ribbon"; no coins pill; the "Free patch" sign next door.
- First session at 10 s, 30 s and 60 s: planting (seed hop, puff, sprout, Water glowing); watering ("+24 lbs", "42 lbs"); the first weigh-in (49 lbs, White ribbon, the purse appears with +49).
- First session at 5 min, 10 min and the next day: "New plot: 300 coins" glowing with a trail to the sign; the come-back beat (host: "They keep growing while you're away. See you tomorrow!", chip "Back tomorrow: 2 Lumina seeds"); the next day ("+805 lbs while you were away", chip full). Shown beside v1 captures 03, 06 and 13.
- Seed cart: the cart arrives with Jarrahdale and Cinderella crates, the bell rings, the keeper says "Cart's here! Fresh seeds!".
- The fair is alive: the v1 hub capture with the host, the keeper and five fairgoers on the square, drifting leaves and lantern glow. Shown beside v1 captures 17 (empty square) and 18 (abandoned patches).
- Drop 2 sketch: the weigh-off ceremony (podium, numbered 1st/2nd/3rd rosettes, the host reading a DisplayName, "+150 coins for everyone").
- Also on the board: goal-chip states in both looks; the ribbon ladder from the Rosette renders; the sound and motion kit table (it stacks into cards on a phone); toggles for "Show Roblox's touch areas" and for which look the shared screens use.

DIRECTIONS:
- A "Painted Fair": The fair is the interface. Painted signs, a bubble beside the pumpkin, the Index on the Records Board, Robux treats in a tent, one colour per mutation. Trade-off: the store and the Index are a walk away (fewer store visits than a button), the bubble is smaller and must dodge Roblox's controls, painted art costs more and can slide back toward v1's brown, and every Golden card looks the same.
- B "Picnic": A light, tidy card layer over the painted world. A thumb tray, one satchel for everything, the crop showing through each mutation. Trade-off: it looks more like other cosy sims, the satchel is still a menu, the tray covers the bottom middle of the view, and blend mutations read weaker in the world (Golden Cinderella looks orange, Moonlit Patch looks pink).

CHOICES FOR AIDEN:
- How should the screens look?: A painted fair signs (wood boards, cream paper, ribbon red, chunky outlined lettering) | B picnic cards (soft cream cards, gingham headers, pastel tints, round lettering)
- Where do a pumpkin's buttons appear?: A a bubble beside the pumpkin | B a tray at the bottom, between the thumbs
- Where do the Index, the treats and the gift live?: A places at the fair (a book on the Records Board, a treat tent, a gift box at the gate) | B one satchel behind the seed-bag button, with tabs
- How do mutations look?: A one colour per mutation, as v1 | B the crop shows through (blend)
- The board shows a lean (1A 2A 3B 4B) and asks for a reply like "A, but 3B". How often the full weigh-in plays is decided, not a choice: full for anything new, one second otherwise, always skippable.

SPEC: T-Interactive/games/giant-pumpkin/reports/v2/03-experience-spec.md

PRINCIPLES CHECK:
- 1 World first: PASS — The patch (tags, the action offer, the plot glow, the next plot's sign), the stall (keeper, crates of stock, the cart) and the stage carry the loop. Panels exist only for the bag, the Index, the store and the gift, and in A those are places too. B's satchel is a menu by design and is listed as B's cost.
- 2 Show, don't tell: PASS — Every crop, mutation, pass, product and ribbon appears as its render. Stock shows as dots, the restock as a cart, ripeness as a glow and sway. Missing Index cards are real art, faded.
- 3 Every action answers back: PASS — The kit covers plant, water, grow step, ripe, harvest, weigh tick, ribbon, record, mutation, coins, buy, unlock, claim, goal done, open/close and the delivery. Numbers count up and float.
- 4 One clear goal: PASS — One chip, always phrased as a goal and picked from saved data by a fixed rule with a 60 s hold. Onboarding uses the host, a sparkle trail and the plot glow. There is no instruction text anywhere.
- 5 The fair is alive: PASS — A host, a keeper, four or five fairgoers, the seed cart, one ambient bed plus two spots, and drifting leaves. Free patches are decorated and signed.
- 6 Players' words: PASS — lbs and coins; "New plot" instead of "Slot 3"; "Next cart" instead of a clock; dots instead of "x6 left"; "9 of 28 found" instead of a percentage; "Every watering counts double" instead of "+120 s".
- 7 Phone first: PASS — Every frame is at 844x390 with the Game Master's ghosting. The HUD sits below Roblox's bar and the bag above the jump zone. Panels stay clear of the thumbstick ring and the jump zone, and all UI text is 14 px or larger. Desktop frames keep a fixed size. Note: B's tray reaches into the move zone with its non-interactive portrait only, and A's bubble must be clamped on screen (both are in the spec).
- 8 Calm, kind and honest: PASS — Every price matches the live game (R$ 299/249/149/39/49/149/399). Close buttons are as big as buy buttons. There are no timers or badges. Mutations show at once, and the count-up celebrates a weight the tag already showed. No wheels, reels or needles; friendly faces.
- 9 Test hooks never shape the UI: PASS — No visible text is a hook. The spec tells the architect to rewrite v1's walkthrough, which clicks buttons v2 removes, around new stable Names and attributes.

HANDOFF:
- none (board)

ISSUES:
- #1 [MEDIUM]: Gold and Yellow rosette renders are nearly the same colour
  Location: art/portraits items Rosette_Yellow.png and Rosette_Gold.png
  Expected: one colour per tier   Actual: the average colours are #d4ad32 and #dab438
  Impact: a player cannot tell a low ribbon from the top one
  Fix: experience-designer — done on the board: Yellow is left out of the ladder (White, Green 100, Red 250, Blue 500, Purple 1,000, Gold 2,000+). Re-render Gold brighter, with a white-gold rim, only if a Yellow rung is wanted later.
- #2 [MEDIUM]: Blend renders lose the mutation read on several crops
  Location: art/board/img/crops/blend: cinderella_golden, jarrahdale_golden, patch_moonlit, cinderella_moonlit
  Expected: a mutation reads at a glance   Actual: Golden Cinderella is orange, Golden Jarrahdale olive, Moonlit Patch salmon, Moonlit Cinderella raspberry
  Impact: with 4B, players may not notice a mutated pumpkin in the world
  Fix: architect — if Aiden picks 4B, keep each mutation's particles on (at least once ripe) and name the mutation on the tag, within Test 7's budget.
- #3 [MEDIUM]: The scale display sits where big pumpkins hide it
  Location: architecture.md World Layout: WeighStage.ScaleDisplay spans y 7-12, behind a platform whose top is at y 4
  Expected: the number stays visible through the weigh-in   Actual: any pumpkin over about 4 studs tall covers part of it from the front
  Impact: the weigh-in's number is hidden on exactly the pumpkins worth celebrating
  Fix: world-builder — raise the display above a 12-stud pumpkin, or move it beside the scale, so the weigh-in camera frames both
- #4 [LOW]: The brief's own goal example breaks principle 6
  Location: prompts/v2-player-first.md, principle 4 ("Slot 3: 3,000 coins")
  Expected: no slots by number   Actual: "Slot 3"
  Impact: an engine word on the main goal line
  Fix: architect — use "New plot: 3,000 coins", as on the board and in the spec
- #5 [LOW]: The requested come-back line promises a mutation
  Location: this run's Task ("Your Moonlit will be huge by tomorrow")
  Expected: name something the player already has   Actual: mutations are rolled at harvest, so a Moonlit cannot be promised
  Impact: a false promise to the player
  Fix: architect — name the crop ("Your Atlantic Giant will be huge by tomorrow") or tomorrow's gift ("Back tomorrow: 2 Lumina seeds")
- #6 [LOW]: v1's play-test walkthrough clicks UI that v2 removes
  Location: architecture.md PLAY-TEST WALKTHROUGH (Hud.ButtonBar.ShopButton, SeedPicker.List.Row_patch.PlantButton, ShopPanel rows)
  Expected: a walkthrough built on v2's stable Names   Actual: v1's Names
  Impact: computer-player and the blind-play gate would fail for the wrong reason
  Fix: architect — rewrite the walkthrough around the Names build mode creates, keeping TutorialStep (or an equivalent attribute) as the signal

WAITING ON AIDEN:
- pricing: The store's one-line descriptions are reworded into plain words; names, items, effects and prices are unchanged. 2x Growth: "Grows twice as fast, even while you're away". +1 Patch Slot: "One more plot in your patch" (was "Opens slot 5 in your patch"). Brass Watering Can: "Every watering counts double" (was "Watering adds +120 s"). Instant Grow: "An hour of growing for one pumpkin". OK?
- pricing: The fifth plot's +1 Patch Slot sign stays hidden until a new player's first weigh-in, so the first minute has no purchase in view. It shows as in v1 after that. OK?
- pricing: Choice 3 also decides where the Robux store sits: A puts it in a treat tent at the fair (fewer players will pass it than a button), B puts it in a satchel tab. Aiden's pick covers it.

READY FOR REVIEW
