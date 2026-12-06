# Pumpkin Play picture board: the brief (Game Master, 2026-10-22)

## Why this board exists

Aiden, 2026-10-22: "the player is waiting for something to happen rather than taking action to do something. We have a currency as well." He picked four ideas ("I like 1, 2, 3, 4") and answered the plan page ("A, A, A, A, A, OK"):
- one update, Alt+P target Fri 20 Nov, with the v5 save update (Drop 5.2) alone first, about Sat 7 Nov;
- the Prize Pumpkin unchanged this season;
- errands give thank-yous that become keepsakes;
- the numbers and the names as set;
- the money OK: the Brass Can doubles a pour's growth but not its care, and coins buy compost, a scarecrow and covers.

The blueprint is reports/v2/215 (roblox-architect, ARCHITECTURE COMPLETE). This board is how Aiden sees it before anyone builds it: on his phone, in pictures, in player words.

## What the board is for

- **One design, not two directions.** Aiden has already chosen. Show the chosen design. Offer an A/B only where 215 leaves a real choice open, and say "same in both" everywhere else.
- **The four proposals are for his review, not gates.** Show each as a clearly marked choice he can change, with the proposed answer drawn and the alternative in one line:
  1. Mabel's keepsakes hang on your gate post (a prize ribbon, then a champion ribbon), apart from build 2's medals on the rail.
  2. The pour works from the bubble's Water button, R and the gamepad's X. Memo 208's "hold on your own pumpkin" is dropped as fiddly on phones.
  3. Others see your troubles, scarecrow, leaves, keeper icon and keepsakes, but not your can's pour.
  4. The bubble's order is Keeper, Fix, Weigh, Water, Boost, Compost, three at a time.
     - 215's UI Brief gives a different LayoutOrder (Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6). Draw proposal 4, and name the difference in your report for the Game Master.

## Principles (the bar)

- **Action, not waiting.** Every frame shows something the player does, and what it gives: seconds of growth, a leaf of care, coins, a thank-you.
- **Care is the one new rule.** Five leaves on the weight tag, up to +50% weight. It never goes down, never touches the Prize Pumpkin, and restarts at 0 for the next planting. The leaves must read at a glance at 844x390.
- **Kid-safe and honest:**
  - The keeper pick is three known babies (Heavy, Fine, Sheen), with no random reveal, no spin, no box, and nothing that looks like gambling.
  - No paid random items, no countdown pressure, no free text.
  - Troubles take nothing when ignored.
  - Errands have no deadline.
- **Phone first:**
  - targets of 44 px or more and text of 14 px or more at 844x390;
  - the pour gauge never under the thumb, off the jump zone and under the HUD row;
  - three bubble buttons at most.
- **Quiet when it should be.** Nothing new appears before TutorialStep 6. The first 60 seconds are Drop 3's, unchanged; say so with one frame.

## Required frames (each with a plain caption: what the player sees, hears and does)

1. **The perfect pour:** 4-6 timed frames (hold, the gold band, release, Perfect with its +240 s and +1% care, a leaf filling), and a Splash for a tap. Also compost dug in (Garden, Worm, Prize: x1.5, x2, x3 on a pour's care).
2. **Patch trouble:** a crow arriving, the Fix button and the shoo, then the reward (+120 s and +2% care). Beetles (three taps), weeds (a 0.5-s hold), a runner, a snail and a chill, one small card each. The scarecrow (6,000 coins) and the covers (4,000) adding +2% care overnight.
3. **Pick your keeper:** 8 s after planting the vine sets three babies; the Picker's three cards; the chosen baby growing; the keeper icon on the tag. No pick means Steady, as today.
4. **Errands from the fair folk:** the Today panel with four seats (Pip crops, Fern care, Theo keepers, Mabel weight), a printed coin reward on each, a thank-you landing, and the errand chip on the HUD. Keepsakes in the patch at 5 and 20 thank-yous (Fern, Pip, Theo, Mabel).
5. **The care leaves** on a weight tag at 0, 2.5 and 5 leaves, at the distance a player stands.
6. **The stall's new cards:** the tool cards (scarecrow, covers) after the crop cards, and the compost cards, with prices in coins and an owned badge.
7. **The 12-minute evening visit** (memo 208 section 2.2, 215's Overview table) as a storyboard of 6-8 frames.
8. **What another player sees** of your patch (proposal 3).
9. The **sound and motion kit** as the bottom table: moment, sound, motion, about how long.

## Materials

- **Today's look:**
  - art/review-drop4-1-4/captures/ (the stall, Marmalade, Pip);
  - art/review-drop4-1-3/captures/ (the cast, Say hello, a Halloween row);
  - reports/v2/214-cat-rounds/ (three play frames, with the HUD and the bubble at desktop size).
- **Renders:**
  - art/portraits/ (manifest.json, manifest-drop4.json, manifest-drop5.json: crop and item renders);
  - new offline renders with the voxel kit in T-Interactive/shared-assets/voxel/ (babies, leaves, crow, beetles, weeds, runner, snail, chill, scarecrow, covers, compost bags, keepsakes). Mark any stand-in as one.
  - Meshy is not used in this run.
- **Palette:**
  - architecture-v2-drop4.md, "Colours (voxel palette; SmoothPlastic; Neon only for lights)";
  - architecture-v2-drop4-1.md's colours (body text at 4.5:1 or better);
  - 215's UI Brief for the Names.
- **Numbers and names:** 215 only (Config (Balance), Feature Design A1-A10). Do not invent prices or rewards.
