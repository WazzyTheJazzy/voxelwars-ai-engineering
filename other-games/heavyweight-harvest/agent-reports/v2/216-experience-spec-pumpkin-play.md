# Pumpkin Play: Experience Spec

- **Run:** giant-pumpkin v2, Drop 6 "Pumpkin Play", report 216 (experience-designer, Mode board).
- **Built on:**
  - blueprint 215 (roblox-architect, ARCHITECTURE COMPLETE);
  - memo 208;
  - the board brief (`prompts/pumpkin-play-board.md`);
  - today's game, live v723 (mirror 2748546).
- **Aiden's answers:** "A, A, A, A, A, OK". There is one design and no A/B. The four small proposals in 215 are drawn as proposed, and each alternative gets one line.
- **Board:** `T-Interactive/games/giant-pumpkin/art/board-pumpkin-play/index.html`.
- **Date:** 2026-10-22.
- **Scope:** player terms only. There are no coordinates and no element wiring. Build mode writes those as its handoff after Aiden answers the four proposals.

## 1. What the player gets

A growing pumpkin now has things to do for it, and all of them feed one new thing: **care**. Care shows as five leaves on the weight tag, and each full leaf makes the pumpkin 10% heavier. There are four ways to add care:

- pour the water just right;
- shoo the little troubles that visit your patch;
- pick a keeper from the three babies on the vine;
- do errands for four fair folk, who thank you with coins and, later, keepsakes for your patch.

Everything happens in the patch, in the bubble the player already uses, and through the people. The one real list is the Today panel, opened from the goal chip.

## 2. The bar this spec holds

These are the brief's nine principles, applied to Pumpkin Play:

- The pour lives on the Water button. Troubles sit on the pumpkin and are tapped in the world. A tap on a baby picks it. Errands are spoken by the people.
- Every new thing has a picture wherever it is named: leaves, babies, compost sacks, trouble pictures on the fix button, and givers' faces on the chip and the seats.
- Every action answers with a sound, a motion and, where it helps, a number.
- There is one goal on the chip, written as a goal.
- The first minute is unchanged.
- Player copy only: lbs, coins, "Weighs more", "New errand tomorrow". There are no seconds, percentages or system names on screen.
- No timers, no paid random items, no reveal, and nothing new costs Robux.

## 3. The moments

### 3.1 The perfect pour (Signature Moment 1, about 1.5 s)

**Hold Water** (thumb on the bubble's Water button, R on a keyboard, X on a controller):

| Time | What the player sees and hears |
|---|---|
| 0.00 s | The tube pops in beside the held pumpkin (**pop**). The little can at its top starts tipping. PourFill, a quiet trickle, loops while you hold. For the first 3 holds of a session (until a Perfect), a small note beside the tube reads "Hold, then let go in the gold". |
| 0.00-1.60 s | The water rises at one steady speed and fills the tube in 1.6 s. The green band (Good) runs from 0.72 to 1.52 s and the gold band (Perfect) from 1.04 to 1.30 s. The bands never move and the water never swings. A short grace either side (0.064 s, invisible) means phone jitter never costs a tier. |
| Release in the gold | PourFill stops. PourPerfect plays, a bright chime of 0.4 s. The gold band flashes once (one flash, far under 3 per second). "Perfect!" pops on the tube with the gain, for example "+50 lbs". The pumpkin swells (today's growth swell). About 0.3 s later a tenth of the first empty leaf fills on the tag, with a LeafPop. The tube leaves (**leave**) about 1 s after the release. |
| Release in the green | Water (today's sound). "Good!" pops with its gain. The pumpkin swells and a sliver of leaf fills. About 1 s. |
| A tap, or holding past full | "Splash" shows on the tube, with today's Water sound and WaterSplash at the soil. No leaf fills. About 0.6 s. The client lets go by itself 0.2 s after full. |

The rules around the pour:

- **The refill.** The Water button's ring counts the 2-minute refill (today's ring) after every pour, whatever it scored. A Splash every 2 minutes grows the pumpkin exactly as fast as today's tap every minute, so nobody who never learns the pour loses anything.
- **The gain label.** Water's gain label shows the Perfect gain in gold once pouring is on, so the button itself says what a good pour is worth.
- **The Brass Watering Can.** A pour's growth counts twice, never its care. The pass card stays true.
- **Reduced Motion.** The can does not tip. Everything else plays.
- **Who sees it.** Only the pourer sees the tube and the can. Others see the leaves fill on the tag (proposal 3).

Numbers on the board's 40-lb starter pumpkin (K 40, about one growth-minute):

| Release | Growth | Care | The 40-lb pumpkin becomes |
|---|---|---|---|
| Splash | +2 minutes | none | 69 lbs (+29) |
| Good | +3 minutes | +4 per mille, a sliver | 80 lbs (+40) |
| Perfect | +4 minutes | +10 per mille, a tenth of a leaf | 90 lbs (+50) |

### 3.2 Compost (once per planting, while the pumpkin still grows)

- **When.** The Compost button shows the Garden sack and its price ("300" on a Jarrahdale). It appears only on a growing pumpkin with no compost yet, from the errands' opening on.
- **Tap Compost.** The Picker settles in (**settle**) with the title "Dig in compost" and the line "Pours give more care". It holds three cards, each with its sack picture, multiplier badge and price:
  - Garden, x1.5;
  - Worm, x2, with "From the Red ribbon" until then;
  - Prize, x3, with "From the Purple ribbon" until then.
- **Prices.** Each grade is priced from that pumpkin's seed. On a Jarrahdale they are 300, 600 and 1,200 coins, and the price is printed on the card. The cards are coins only.
- **Tap a card.** CompostDig plays, a soft scoop. A puff of soil (CartDust) rises at the soil. The sack's picture pops onto the tag (**pop**) and the coins count down (**count**). About 1 s.
- **Effect.** From then on every pour's leaf share counts 1.5, 2 or 3 times.

### 3.3 The babies and the keeper pick (Signature Moment 2, about 1.2 s)

**The babies arrive.** Eight seconds after planting (from the errands' opening on), three babies pop up in front of the pumpkin one after another, 0.1 s apart (**pop**). No sound plays. From the player's left they are always the same three:

- Heavy: deep green and squat;
- Fine: smooth pale cream, shiny;
- Sheen: tinted by its look, frosty, golden or moonlit.

They stay small until you pick.

**Keeper joins the bubble.** The bubble's first button becomes Keeper, showing the three babies' strip. It glows the first time ever.

**Tap Keeper, or tap a baby.** The Picker settles in with "Pick a keeper" and three cards:

- Heavy, "Weighs more";
- Fine, "Sells for more";
- Sheen, "More likely Frosted" (or Golden, or Moonlit).

A tap on a baby opens the cards with that baby's card lit. On a computer the cards take 1, 2 and 3, and Backspace closes them (never Escape).

**Tap a card.** KeeperPick plays, a soft snip. The other two babies puff away in leaves. The kept one hops into the pumpkin (**settle**), and its picture pops onto the tag beside the leaves (**pop**). If Theo's intro errand is the pick, it completes: "Theo: thank you! +100".

**No pick, no loss.** Close the cards and decide later, or never pick. Either way the pumpkin grows as a Steady (today's weight). Any pick before the weigh-in counts.

**Nothing like a draw.** There are three known babies, the same three every time, face up. There is no spin, no box and no reveal. Sheen's card says "More likely Frosted", never a number, and nothing here costs Robux.

The keepers' effects, for the architect:

| Keeper | Effect |
|---|---|
| Heavy | x1.15 weight |
| Fine | x1.30 sale per lb |
| Sheen | its look's share x3 in the weigh-in's look pick |

A Heavy keeper with five leaves weighs 1.73 times a Steady pumpkin with no leaves.

### 3.4 Patch trouble

**When troubles turn up:**

- only in your own patch, and only from your first thank-you on;
- not while you are idle (3 minutes without moving or acting);
- not during your weigh-in show, or in the 8 s after it;
- the first one 90 s after you become eligible in a session, then one every 45-90 s;
- never more than two at a time.

Each stays about 75 s, then leaves by itself and takes nothing.

| Trouble | It arrives (0.4-0.6 s) | Fix button (with the trouble's picture) | The fix (0.5-2 s) |
|---|---|---|---|
| Crow | hops onto the pumpkin's top, by the stem | Shoo | TroubleShoo (a soft flutter), a FeatherPuff; the crow flies up and away (**leave**) |
| Beetles | three ladybirds crawl in by the pumpkin | Pick, with a badge counting 3, 2, 1 | one beetle hops off per tap; TroubleFix on the last |
| Weeds | pop up by the pumpkin | Pull (hold 0.5 s; a ring fills round the button) | the weeds pop out; TroubleFix |
| Runner | a shoot grows out along the soil | Snip | the runner snips off; TroubleFix |
| Snail (S4) | Harvest Moon evenings only | Lift | lifted away; TroubleFix |
| Chill (S3) | a frost cap on First Frost evenings, only if you own covers | Cover | a quilt tucks the pumpkin in; TroubleFix |

How fixing works:

- **Every fix** adds 2 more minutes of growth. That gain floats up from the pumpkin, for example "+12 lbs". A fifth of a leaf also fills on the tag, with a LeafPop.
- **The bubble.** The fix button joins the bubble right after Keeper, so it comes first when no keeper is waiting. Boost waits its turn, because the bubble shows three buttons at most (F still boosts on a keyboard).
- **The first trouble ever.** Its fix button glows once.
- **In the world.** Tapping the trouble itself works like the button.
- **Who can fix.** Others see your troubles, but only you can fix them.
- **Leaving by itself.** An unfixed trouble hops, crawls or shrinks away after about 75 s (0.6 s). Nothing else changes.
- **Kept cheerful.** Troubles appear in daytime only. There are no flocks and no dark eyes. Nothing eats, wilts, shrinks or gets hit: a crow is shooed and flies off.

### 3.5 The helpers (coins, bought once at the stall)

**At the stall:**

- From the errands' opening on, two cards follow the seeds in the sideways list:
  - the **Scarecrow**, 6,000 coins, "Keeps watch while you're away";
  - **Covers** (S3), 4,000 coins, "Tucks your pumpkins in at night".
- "Owned" replaces the price once bought.
- A card dims when you can't afford it, like the seed cards.
- Pip's face badge sits on the seed he asked for. That badge is the board's suggestion; see section 10.

**Buying.** The Buy sound plays (today's). "Owned" pops onto the card. A bought scarecrow pops up in your yard and stands there for everyone to see while you are in the server, across the yard from plot 5. It tips its hat when you shoo a crow.

**The next UTC day you come back:**

1. Today's welcome-back numbers play first, as they do now.
2. A calm notice follows: "Your scarecrow kept watch", and "Snug under the covers" if you own covers. Each plays Claim (today's), once per helper.
3. Every pumpkin that stayed overnight grows a fifth of a leaf, with a LeafPop on each tag, 0.15 s apart.
4. The scarecrow tips its hat.

This takes about 2-3 s.

**Covers in the morning:**

- Your overnight pumpkins sit under patchwork quilts. Only you see them.
- Each tag waits under its quilt.
- Tap a quilt to lift it, or the quilts lift themselves after 30 s. The quilt lifts and folds away (**leave**). The welcome-back float plays ("+412 lbs while you were away"), a fifth of a leaf fills, and Claim plays. About 1 s.

### 3.6 Errands from the fair folk

**The errands' intro** (once, A7 order 3). The errands open in any one of these cases:

- after your first Prize Pumpkin tend while the season is open;
- after your third weigh-in while the season is closed;
- after your sixth weigh-in, in any case.

When you are next idle for 3 s within 40 studs of your gate, outside any moment, panel or greeting, three things happen:

1. The host at your gate says "The fair folk could use a hand!"
2. The goal chip changes to the best errand, usually "Fern: try a perfect pour", and glows for 60 s (**float**).
3. The babies appear on unpicked pumpkins, with the Keeper button, Garden compost and the stall's two tool cards.

**The four givers.** Each keeps one errand with its coins printed and no deadline. Each giver's first two errands come back to back; after that a finished seat refills at 00:00 UTC.

| Giver | Wants | Asks (fixed lines) | Reward |
|---|---|---|---|
| Pip, at the stall | crops | "Could you grow me a Kabocha?" (that crop, weighed) | 60% of the seed's price, at least 100 (Kabocha 2,400) |
| Fern | care | first "Try one perfect pour for me!" (+200); then by day "Could you give 3 perfect pours?", "Would you shoo 2 crows for me?", "Could you pull 3 weeds for me?", "Help me with 4 patch troubles?" | 80 coins per count, at least 200 (3 weeds: 240) |
| Theo | keepers | first "Pick a keeper on your vine!" (+100); then "Grow a Fine Jarrahdale, please!" | half the seed's price, at least 100 (Jarrahdale 1,500) |
| Mabel | weight | "Grow a 1,040-lb pumpkin, dear!" (90% of your best, in tens) | 4 coins per lb of the target (4,160) |

**Hearing an ask.** Say hello to Fern, Theo or Mabel while they have an open errand, and their ask replaces their next line (at most every 90 s). Pip asks in his keeper bubble. 215 has him ask when you open the stall; the board draws him asking as you walk up, because the stall panel covers him once it opens (section 10).

**Progress.** The chip reads, for example, "Fern: 1 of 3 weeds". Its bar counts up on each step (**count**, 0.6 s). No sound plays, because the fix already played one.

**A thank-you, about 2 s:**

- GoalDone plays, then Coins (today's).
- The chip shows "{giver}: thank you! +{coins}" in its done look, and your coins count up (**count**).
- A giver within 60 studs says a fixed line:
  - Pip: "Just what I wanted! Thank you!"
  - Fern: "Oh, thank you! How lovely."
  - Theo: "Thanks! I'll measure it later!"
  - Mabel: "Well grown! Thank you, dear."
- The seat in Today shows "Thank you!" and "New errand tomorrow", never a countdown.

**A keepsake (Signature Moment 3, about 3 s).** It arrives at the 5th and the 20th thank-you from a giver:

1. The chip's done line shows.
2. A notice card settles in: "{giver} gave you {keepsake}!"
3. The keepsake pops onto its own spot in your patch with a Sparkle, and Ribbon plays (today's).

Everyone passing sees it. Each giver's keepsake has its own spot, so they never crowd:

| Giver | At 5 thank-yous | At 20 (S6) |
|---|---|---|
| Fern | a sunflower pot | a tub of sunflowers |
| Theo | a garden lantern | a pair of lanterns |
| Pip | a seed sack | a crate of seed sacks |
| Mabel | a prize ribbon, on the outside of your gate's left post (proposal 1) | a champion ribbon, in the same place |

**The Today panel.** Tap the goal chip to open it. The errands come first, and each seat shows:

- the giver's face, name and theme;
- the ask;
- the reward, for example "+2,400";
- progress, for example "0 of 3";
- "{n} thank-yous · {n} more for a keepsake", with a heart.

Pip's seat has "Show me", which lays the trail to his stall. Pip's, Fern's and Theo's seats have "Another", which swaps that errand once a day (S5; the board draws it on Theo's). Mabel's target never changes. Drop 5's Fair Card sits below the errands. The panel scrolls on small phones and shows no timer anywhere.

### 3.7 What another player sees (proposal 3)

Another player sees:

1. your troubles on your pumpkins (only you can fix them);
2. your scarecrow, while you are at the fair;
3. your leaves, keeper picture and compost sack on each tag (a pumpkin with no care shows no leaves to others);
4. your keepsakes in your yard;
5. Mabel's ribbon on your gate post.

They do not see your tube and can, your babies, your covers or your Picker.

Proposal 3's alternative is to also show others your can tipping and splashing.

### 3.8 On a computer and a controller

The layout is the same, a little larger, and each button shows its key:

- Q fixes (Shoo, Pick and the rest);
- E weighs;
- R pours (hold it);
- F boosts;
- 1, 2 and 3 pick a card;
- Backspace closes the cards.

On a controller, X pours and Y fixes.

## 4. The feedback for every action

| Action | Sound | Motion | Number | Effect | About |
|---|---|---|---|---|---|
| Hold Water | **PourFill** (new; quiet loop while held) | the tube pops in; the can tips with the hold; the water rises steadily | none | none | the hold, 1.6 s at most |
| Let go in the gold | **PourPerfect** (new; bright chime) | gold band flashes once; Perfect! pops; the pumpkin swells; a tenth of a leaf | "+N lbs" on the tube | LeafPop at the tag | 1.5 s |
| Let go in the green | Water (today's) | Good! pops; the swell; a sliver of leaf | "+N lbs" | LeafPop (small) | 1 s |
| A tap, or past full | Water (today's) | Splash on the tube | "+N lbs" | WaterSplash at the soil | 0.6 s |
| Dig in compost | **CompostDig** (new; soft scoop) | the Picker settles; the sack pops onto the tag | coins count down | CartDust at the soil | 1 s |
| The babies set | none | three pops, 0.1 s apart | none | none | 0.5 s |
| Pick a keeper | **KeeperPick** (new; soft snip) | two babies puff away; the keeper hops in; its picture pops onto the tag | Theo's +100 if it is his errand | LeafPop x2 | 1.2 s |
| A trouble turns up | none (open question 2) | hops, crawls, pops up or grows out; Fix pops into the bubble; glows the first time ever | none | none | 0.4-0.6 s |
| Shoo the crow | **TroubleShoo** (new; soft flutter) | the crow flies up and away; a fifth of a leaf | "+N lbs" floats up | FeatherPuff, LeafPop | 1 s |
| Pick, Pull, Snip, Lift, Cover | **TroubleFix** (new; a leaf pop) on the last tap | a beetle hops off per tap and the badge counts down; Pull's ring fills over 0.5 s; then the trouble goes | "+N lbs" floats up | LeafPop | 0.5-2 s |
| A trouble leaves by itself | none | it hops, crawls or shrinks away | none | none | 0.6 s |
| Buy the scarecrow or covers | Buy (today's) | Owned pops onto the card; the scarecrow pops up in your yard | coins count down | none | 0.5 s |
| Back the next day | Claim (today's), once per helper | welcome-back numbers, then "Your scarecrow kept watch"; a fifth of a leaf per kept pumpkin; the scarecrow tips its hat | the welcome-back floats | LeafPop per tag | 2-3 s |
| Lift a cover | Claim (today's) | the quilt lifts and folds away | "+N lbs while you were away" | LeafPop | 1 s |
| The errands open | none (the host's line) | the chip changes to Fern's errand and glows for a minute | none | none | 60 s |
| An errand moves on | none | the chip's bar counts up | "1 of 3" | none | 0.6 s |
| An errand done | GoalDone, then Coins (today's) | the chip's done line; the giver's thanks if near | coins count up | none | 2 s |
| A keepsake | Ribbon (today's) | the notice settles; the keepsake pops onto its spot | none | Sparkle | 3 s |

## 5. The first session: 10 s, 60 s, 5 min

Nothing of Pumpkin Play shows before TutorialStep 6. After that, one new thing comes at a time.

| When | What the player sees | New from Pumpkin Play |
|---|---|---|
| 10 s | Today's Drop 3 arrival: your patch, the free Patch seed, plant it, the Water button | nothing |
| 60 s | Today's first water and first weigh-in (about 49 lbs, the White ribbon, the first coins) | nothing |
| After the first buy and replant (TutorialStep 6, about minute 2-4) | Water now pours when held, and a tap still waters. The first hold shows the tube and its note. | the pour, alone |
| About 5 min | Drop 4's season intro has you plant the Prize Pumpkin. Once you tend it, the errands open: the host's line at your gate, and Fern's "try a perfect pour" on the chip, glowing for a minute. Babies, Keeper, Garden compost and the tool cards appear on the next plantings and the stall. | the errands, then the babies |
| A Perfect pour later | "Fern: thank you! +200": the first thank-you | the first thank-you |
| 90 s after that | The first trouble, usually a crow; Shoo glows once | troubles |
| After the first thank-you | Drop 5's Fair Card intro, as Drop 5 wrote it | (Drop 5) |

A first-session player meets the pour, the errands, the keeper pick and troubles, roughly 2-3 minutes apart. Fresh eyes judges the spacing in the play test.

## 6. The goal logic (the chip)

The goal chip stays one chip, and errands join today's goals on it. These are 215's rules in player terms:

- **The pick.** The chip shows the one goal nearest to done, as today.
  - A fresh errand counts as a little under halfway (standing 0.42).
  - It climbs as its progress fills (0.42 + 0.4 x its share; the share holds at 0.99 until the errand is done).
  - So a ribbon you are well on the way to keeps the chip, and a nearly finished errand takes it.
  - A shown goal holds its place for a while (today's rule).
- **The intro spotlight.** For the intro's 60 s the best errand holds the chip and glows.
- **Mabel's bar.** It fills from your best growing pumpkin's weight. When one already meets her target, her bar shows full, which tells the player to weigh it.
- **Ties.** Ribbon first, then Prize, Plot, Errand, Fair Card and Index.

| Goal | Chip words | Picture |
|---|---|---|
| Pip | "Pip: a Kabocha" | Pip's face |
| Fern's intro | "Fern: try a perfect pour" | Fern's face |
| Fern by count | "Fern: 1 of 3 weeds" (or perfect pours, crows, troubles) | Fern's face, with a bar |
| Theo's intro | "Theo: pick a keeper" | Theo's face |
| Theo's keeper | "Theo: a Fine Jarrahdale" | Theo's face |
| Mabel | "Mabel: a 1,040-lb pumpkin" | Mabel's face, with a bar |
| Done | "Mabel: thank you! +4,160" | the done look, green |

The longest chip line is 29 characters. At the chip's 15 px text it needs about 300 px of chip, against today's 274 (section 10). A tap on an errand goal opens the Today panel at the errands.

## 7. The world's life

**Who stands where:**

- The host stands at your gate for the errands' intro.
- Pip is at the seed stall, and Fern, Theo and Mabel are at their places around the fair, as today. Their asks are part of their ordinary lines.
- Your scarecrow stands in your yard across from plot 5.
- Your keepsakes sit on their spots in the same yard, and Mabel's ribbon hangs on your gate's left post.

**What moves:**

- Babies pop up and sit still until picked.
- A crow bobs gently (**float**, under 6%), beetles walk small circles, weeds sway (**float**), and a runner grows once.
- The scarecrow tips its hat on a shoo and on the morning credit.
- Sunflowers sway slightly (**float**). Lanterns are warm and still.
- Nothing loops faster than once in 2 s.

**What you hear.** PourFill plays while you hold, and each fix and pick plays one short sound. There is no new ambience: the fair's existing bed and spot sounds stay as they are.

**For others.** A patch with a scarecrow, keepsakes, leaves on its tags and a crow being shooed looks lived in from the walk. The fair gains life without a single new NPC.

## 8. The sound kit

Six new keys go in `Balance.Audio`, all from one soft, warm family. Everything else reuses today's keys.

| Key | Description for the take | Length | Volume | Notes |
|---|---|---|---|---|
| PourFill | a quiet water trickle into a tin can, seamless loop | loop | 0.12-0.2 | loops only while held; stops on release |
| PourPerfect | a bright, soft chime (a single bell or glockenspiel note) | 0.4 s | 0.3-0.4 | Perfect only; never on Good or Splash |
| TroubleShoo | a soft wing flutter, no caw | under 0.6 s | 0.25-0.35 | the crow only |
| TroubleFix | a small leaf or pluck pop | under 0.4 s | 0.25-0.35 | on the last tap of a fix |
| KeeperPick | a soft garden-shears snip | under 0.4 s | 0.25-0.35 | on the card tap |
| CompostDig | a soft trowel scoop into soil | under 0.6 s | 0.25-0.35 | on the card tap |

**Reused keys:** Water, UiTap, UiOpen, UiClose, GoalDone, Coins, Claim, Buy, Ribbon and Sparkle.

**Rules:**

- Use Roblox-authored library audio only, because another creator's audio can be private and play silence.
- The Game Master verifies that each id loads before it reaches `Balance.Audio`. A row with no take is absent, never id 0.
- No sound is harsh: no slot or reel sounds, no ticking, no caw.
- Nobody on the team can hear takes. Aiden listens in his play test, and a take he dislikes goes to volume 0.

## 9. The effects kit and the motion tokens

**New effects** (pooled under `ReplicatedStorage.Assets.Fx`, fired with `:Emit`):

| Key | What | Burst |
|---|---|---|
| LeafPop | small green leaf squares round the leaf that grew, on the tag's side | 8 or fewer |
| FeatherPuff | cream feather flecks where the crow sat | 8 or fewer |

**Reused effects:** WaterSplash (Drop 5), Sparkle and CartDust (for the compost dig). Continuous rates stay inside the 60-per-second budget, and nothing new emits continuously.

**Motion tokens:**

| Token | Timing | Used for |
|---|---|---|
| pop | 0.18 s, Back Out | the tube appearing; Perfect!, Good! and Splash; the babies (0.1 s apart); a keeper or compost picture landing on the tag; Fix joining the bubble; "Owned"; a keepsake landing |
| settle | 0.35 s, Quad Out | the Picker; the notice cards; the keeper hopping into the pumpkin |
| leave | 0.2 s, Quad In | the tube; the Picker; a crow flying off; a quilt folding away; a trouble leaving by itself |
| count | 0.6-1.2 s, Quad Out | coins; the chip's errand bar; welcome-back numbers; the "+N lbs" floats |
| float | 2-3 s, Sine InOut, looping | the intro chip's one-minute glow; a crow's bob; weeds and sunflowers swaying (all under 6% scale) |
| ease-cam | 0.6 s, Sine InOut | not used: Pumpkin Play never moves the camera |

The gold band's flash is a single flash, so nothing flashes faster than 3 times a second. With Reduced Motion the can doesn't tip and the babies don't hop: they appear in place and the kept one fades into the pumpkin.

## 10. Layout, in words (for build mode)

- **The bubble.** It holds three buttons at most and keeps today's look and every other bubble mode.
  - The pick is 215's priority, which proposal 4 also states: Keeper, Fix, Weigh, Water, Boost, Compost.
  - The board draws them left to right in that same order (proposal 4). The "Or" is 215's own UI Brief LayoutOrder: Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6. With it Water, Boost and Weigh keep today's places and Weigh stays at the right end.
  - The same three buttons show either way; only their places differ.
  - The designer leans to the Or, because Weigh harvests at once and thumbs already find it at the right end.
- **The tube.** It stands beside the held pumpkin on the side away from the bubble, centred on the pumpkin's top. When that side is the thumbstick's area (a pumpkin on the left of the screen), it stands between the pumpkin and the bubble instead. It stays under the coins-and-goal row, out of the jump button's corner, and never under the thumb on Water.
  - 215's UI Brief puts it above the Water button. At 844x390 that fits only when the bubble's top sits low on the screen (below about a third from the bottom), and most standing views put the bubble near the top.
  - The tube is about 44 px wide and 0.3 of the view tall, as 215 says.
- **The Picker.** It sits at the bottom centre, right of the thumbstick's area, as 215 says. Cards are at least 64 px, with a close button as visible as the cards.
- **The weight tag** gets three rows:
  1. the weight;
  2. the keeper picture, the five leaves and the compost sack;
  3. the ripe badge or today's grow bar.

  Its paper is 150 wide, so the tag grows upward by one row (BillboardGui 180 by 84 from 180 by 64). Far tags beyond 60 studs stay weight-only, as today.
- **Who sees the leaves.** You see five empty leaves on your own growing pumpkins once the pour opens, because they invite care. On others' pumpkins the leaves row shows only once that pumpkin has some care. The tag is server-written, so the client hides the empty row on others' tags.
- **Covered tags.** A covered pumpkin's tag waits under the quilt until the lift.
- **The goal chip** grows from 274 to about 300 px for errand lines.
- **The Today panel.** Errands come first, the Fair Card below. Seats are at least 56 px tall. Each seat's thank-you mark is a **heart**, not a leaf (215 names it `Thanks.Leaf`), so that leaves keep meaning care.
- **The stall.** The two tool cards follow the seeds and are hidden until the errands open. A small face badge of Pip sits on the card of the seed he asked for.

## 11. Where the board differs from 215, and why (for the architect)

1. **The tube's place**, section 10. 215's UI Brief rule fits only when the bubble sits low on the screen. Drawn: beside the pumpkin, away from the bubble.
2. **The babies' order.**
   - 215's angles put Heavy on the player's right, opposite card 1: `BabyAnglesDegrees` = {-40, 0, 40} in the slot frame.
   - Drawn: Heavy, Fine, Sheen from the player's left, which is {40, 0, -40}.
3. **The bubble's layout** (proposal 4 versus 215's UI Brief LayoutOrder). See section 10 for both orders. Aiden's answer to proposal 4 settles it, and the losing order should be struck from 215 so the two never disagree in build.
4. **The tag grows** to three rows and 180 by 84, and the leaves follow a per-viewer rule (section 10).
5. **The goal chip** is about 300 px wide.
6. **The thank-you mark** is a heart.
7. **Pip's ask** comes on the walk-up, with his face badge on the asked seed's card. 215 has the ask at stall open, but the stall panel covers him the moment it opens.
8. **Theo's and Pip's marks.** From the aisle, Theo's lantern stands behind the scarecrow. Swapping the Theo and Pip keepsake marks keeps the tallest keepsake in sight.
9. **Numbers in the visit.**
   - Mabel's 1,040-lb ask needs a best of 1,156 lbs or more; memo 208's 1,150 gives 1,030. The board uses a best of 1,160.
   - Compost goes only into growing pumpkins, so the visit digs Worm into the fresh Fine Jarrahdale (600), as 215's Overview says, not into a ripe Cinderella as memo 208 has it.
10. **What another player sees.** The board's frame keeps one pumpkin in the patch, so its tag is clear of Mabel's ribbon and the yard. This is only a picture choice; nothing changes in the game.

## 12. Open questions

Question 1 is on the board for Aiden. Questions 2 and 3 are taste calls the Game Master can forward to him or settle in his play test. The rest are for the Game Master and the architect to settle.

1. **The four proposals** are on the board, each drawn with its "Or". He answers in one line, for example "proposals OK" or "4: keep Weigh on the right".
   1. Mabel's keepsakes on your gate post, or a brass scale weight in your yard instead.
   2. The pour from the Water button, R and X only, or also holding on the pumpkin itself.
   3. Others see troubles, scarecrow, leaves, keeper picture and keepsakes but not the pour, or they also see your can tipping and splashing.
   4. The bubble's left-to-right order: proposal 4, or 215's LayoutOrder. The designer leans to the LayoutOrder.
2. **Troubles arrive silently** in 215. A quiet arrival cue (for example the flutter at a third of its volume for a crow, a leaf rustle for weeds) would help players notice. Should troubles have one, or stay silent with the first-time glow only? Aiden's ear decides in his play test.
3. **Givers' thanks are mostly unheard.** Givers stand around the fair, and you usually weigh at your own patch, beyond the 60-stud reach of their thanks line. Should a giver say their thanks once when you next pass them? This would be a pending thanks, never repeated.
4. **When the CareFirst notice shows.** 215 has "Care leaves make it heavier" with no trigger. The proposal is to show it once, the first time a leaf starts to fill (a first Good or Perfect), as a calm notice card and never during a moment.
5. **Pip's ask timing**: on the walk-up (board) or at stall open (215).
6. **The Theo and Pip keepsake marks swap**, for the world-builder through the architect.
7. **The leaves row's per-viewer rule**, for the architect. The tag is server-written, so the client hides the empty row on others' pumpkins.

## 13. Stand-ins and pictures

- **Board stand-ins.** These were made for the board, not the shipped models: the babies, crow, beetles, weeds, runner, snail, frost cap, quilt cover, compost sacks, the eight keepsakes, and the leaf and heart pictures. The real ones are authored and checked later, on 215's schedule (paper and art to Sun 1 Nov).
- **No Meshy credits** were used.
- **Shipped pictures.** Every crop, item and person picture is the shipped portrait or a render of the 4.1.3 rigs.
- **Captures.** The four Studio captures are marked on the board: reports 122 and 214, and reviews 4.1.3 and 4.1.4.
