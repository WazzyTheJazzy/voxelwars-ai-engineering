# PUMPKIN PLAY — Ideas Memo
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox since 21 Oct; live v686 = Drop 4.1.3 "The fair's people"), planning: an ideas memo for Aiden (report 208) | Studio: not provided (no Studio call made) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/208-roblox-architect-pumpkin-play-ideas.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md with -drop3, -drop4, -drop4-1 and -drop5 (GM decisions 1-59); mirror src-mirror/ (live v686, d8dcbd3, 53 scripts, schema v3) | Task: Aiden, 2026-10-22: "let's plan on how to make the pumpkins more engaging for the player. They're able to grow them overnight and throughout the week which is great. However, the player is waiting for something to happen rather than taking action to do something. We have a currency as well. Think of ideas". Coordinator update, same day: Aiden picked ideas 1, 2, 3 and 4 ("I like 1, 2, 3, 4"). Design those four together and keep the rest as short alternatives.
Task type: C-HYBRID | Genre: a growing game at a country fair (grow the heaviest pumpkin and win the weigh-off), voxel art, 6-player servers, the Prize Pumpkin Season (opens Fri 23 Oct 16:00 UTC; Halloween week from Mon 26 Oct; the Pumpkin Regatta Fri 6-13 Nov; the Grand Weigh-Off Sat 28 Nov)
Feature: Pumpkin Play (a planning memo, not a build blueprint)
HOOK: Your giant needs you while it grows: pick its keeper on the vine, pour it just right, shoo the crows, and grow what the fair folk ask for.
ORIGINALITY CHECK: PASS
Originality source: online (Roblox omni-search API, 15 queries, 2026-10-22, plus one web search on Grow a Garden's gear and quests)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 847 (hard limit 1200; actual before this cycle 847)

Part budget note: the package adds no part under Workspace.Map. Its pieces are either client-local (at most +65: babies on the vine, troubles, covers and keepsakes) or server Runtime (at most +18: one 3-part scarecrow per owned patch). Drop 5 ships first and brings the Map to about 885 of its 900 line. KITS USED is none because the petsim kit is the only one in kits/README.md and this live game is kitless.

## In short

1. **The problem.** A growing pumpkin has one verb, Water. Growth follows a square-root curve, so a water is worth 1/(2T) of the pumpkin at T growth-minutes: +5% at 10 minutes, +0.1% at 8 hours. After about 20 minutes nothing the player does changes a pumpkin. The Prize Pumpkin is one tap a day, and coins buy only seeds and three plots.
2. **One new rule joins the four picked ideas: care.** Care is one saved number per planting, shown as up to five leaves on the weight tag, and it multiplies the weight by up to +50%. That is why it matters as much on an overnight giant as on a sprout.
   - Pours and fixed troubles give care while the player is in the patch.
   - A scarecrow and covers give a little care while the player is away.
   - Compost makes each pour count for more.
   - The keeper the player picks sets what the pumpkin is for.
   - The fair folk's errands say what to grow next.
3. **A visit gets busy, and nothing is ever lost.** A 12-minute visit goes from about 15 taps (none a decision or a skill) to about 30 short actions, roughly one every 25 seconds, each 1-2 seconds long and each with a number that moves.
   - A missed pour is today's water.
   - An ignored crow flies off.
   - An unpicked keeper is today's pumpkin.
   - An errand waits until it is done.
4. **Coins.** Three new sinks (compost, a scarecrow, covers) and one new source (errands). An engaged player earns about 1.4-1.9 times today's coins on the pumpkins they care for. Every number is a Balance row.
5. **Effort and date.** Effort L, about the size of Drop 4's opening build: 8 new scripts, 5-7 new remotes, a save update to schema v5, 0 Map parts. It ships as one drop, "Drop 6, Pumpkin Play", after Drop 5 and Drop 4 build 2. Target Alt+P Fri 20 Nov, latest Tue 24 Nov, so it lands before the Grand Weigh-Off weekend. Nothing from it lands in Halloween week.
6. **Aiden decides** five picks and two gates (section 12).

## 1. Today's loop, and where the waiting is (from the code)

### 1.1 What a player does today

| When | A new player | A returning player |
|---|---|---|
| Minute 1 | <ul><li>Plants the free Patch seed (`onPlant`, GardenService.luau:1036).</li><li>Taps Water once: +60 s of growth, then a 60 s cooldown (:1099-1143).</li><li>Waits about 30 s. A pumpkin is ripe when it is 30 s old and its sale repays the seed (`isRipe`, :531).</li><li>Taps Weigh (`onHarvest`, :1262): about 49 lbs, the White ribbon, about 49 coins.</li></ul> | <ul><li>Sees the welcome-back floats for overnight growth (`sendWelcomeBack`, :1511). At most 8 h is credited per absence (`settledGrowth`, :513).</li><li>Weighs the overnight giants.</li></ul> |
| Minute 10 | <ul><li>Five to eight more plant, water, weigh rounds on Patch and Sugar Pie, whose best cycles are about 1 and 4 growth-minutes (table 4.2).</li><li>The cart restocks every 300 s (`stockFor`, ShopService.luau:107).</li><li>Buys plot 2 for 300 coins.</li><li>The guaranteed Golden on the 4th harvest (`rollMutation`, :969).</li><li>The 150-coin Day 1 gift.</li><li>The first weigh-off, every 600 s. The growers enter at 120, 350 and 900 lbs (Content.luau:667).</li><li>After the second weigh-in: the season intro, a 15-19 s walk, and one tap that plants the Prize Pumpkin (`onTend`, SeasonService.luau:901).</li></ul> | <ul><li>Has replanted, claimed the gift, tapped Tend once (+220 lbs on tend-day 2, `tendBlock`, :455) and read the race board.</li><li>Nothing is left that changes a pumpkin.</li></ul> |
| Hour 3 | <ul><li>If still playing: the dearer seeds are now worth leaving. The best cycle is about 30 growth-minutes for a Jarrahdale, 1.5 h for a Cinderella, 4.3 h for a Peanut and 8.2 h for an Atlantic Giant.</li><li>A water now adds under 1%.</li><li>The extra tend opens 3 h after the last one (`ExtraTendGapSeconds` 10800): one tap.</li><li>Looks come from real age only and peak at about 30% after 8 h, so even luck rewards leaving the pumpkin alone.</li></ul> | <ul><li>The same: an extra tend, a weigh-off result, and "weigh now or keep growing".</li></ul> |
| Day 2 | <ul><li>Join, read the floats, weigh, claim the gift (2 Lumina), tap Tend (+220), glance at the race, replant, leave.</li><li>Fresh eyes 134 H called this "a two-minute daily check-in".</li></ul> | <ul><li>The same.</li></ul> |

### 1.2 Where the waiting is

1. **A growing pumpkin has one verb.** Weight is W = floor(K x sqrt(growth minutes)) (GardenService.luau:526). A water adds 60 s of growth, which is only 1/(2T) of the weight at T growth-minutes. The water drop even shows the shrinking number (`WaterGainLbs`, :789).
2. **The Prize Pumpkin is the purest wait in the game.** It is one tap a day, plus up to three more 3 h apart, and its result is fixed by those taps (`tendBlock`).
3. **Every contest scores time, not play.** The weigh-off, the weekly race, the records and the looks all reward growth time.
4. **Coins have only two sinks on the whole server:** seeds (ShopService.luau:248) and three plots (:293, at 300, 3,000 and 50,000). After plot 4, nothing a player can buy changes how a pumpkin grows.
5. **Every action is one tap.** The only decisions are which seed to plant and when to weigh.

Drop 5's five games fill the waits with play elsewhere (the pond, the field, the hill). This package puts play into the patch itself.

### 1.3 What one water is worth, today and with the pour

| Pumpkin (no look) | Today's water (+60 s) | A tap with the pour (+120 s, every 2 min) | A Perfect pour (+240 s, +1% care) |
|---|---|---|---|
| Patch sprout, 1 growth-min, 40 lbs | +17 lbs | +29 lbs | +50 lbs |
| Jarrahdale, 30 growth-min, 301 lbs | +5 lbs (100 coins) | +10 lbs (198) | +23 lbs (454) |
| Cinderella, 1.5 h, 569 lbs | +3 lbs (110) | +6 lbs (220) | +18 lbs (641) |
| Atlantic Giant, 8 h, 2,629 lbs | +3 lbs (164) | +5 lbs (328) | +37 lbs (2,238) |

A tap every 2 minutes grows a pumpkin exactly as fast as today's tap every minute, so a player who never learns the pour loses nothing.

## 2. The package: four ideas, one loop

### 2.1 The shared rule: care

- **What it is.** One saved number per planting, 0 to 50%, drawn as five leaves on the weight tag at 10% each.
- **Weight:** floor(K x sqrt(growth minutes) x (1 + care) x keeper weight).
- **Sale:** weight x value per lb x keeper value x look. This is today's sale line (GardenService.luau:1284) with the two keeper factors added.
- **Earned while you are there:**
  - a Perfect pour: +1%;
  - a Good pour: +0.4%;
  - a fixed trouble: +2%;
  - compost multiplies a pour's care by 1.5, 2 or 3.
- **Earned while you are away:** the scarecrow gives +2% and the covers +2% to each planted pumpkin, once a day.
- **Cap:** 50% per planting (five leaves). A harvest starts the next planting at 0.
- **Never lost:** care only rises.
- **Never on the Prize Pumpkin.** It stays purchase-proof, as Drop 4 set.
- **Why a multiplier.** On a square-root curve, anything that adds growth time fades as the pumpkin grows; a share of the weight does not fade.
- **What it feels like.** A 10-minute visit gives each kept pumpkin about one leaf. A giant kept three or four days, with one visit a day, fills all five. That is "grow it all week" with something to do.

### 2.2 A visit, minute by minute

An evening visit of 12 minutes in the encore week, by a player on their third day with the package. They have:
- a best of 1,150 lbs (Purple ribbon), plots 1-4 and 18,000 coins;
- a scarecrow bought yesterday;
- overnight pumpkins: a Heavy Jarrahdale, a Fine Jarrahdale, a Fine Cinderella kept since yesterday morning (1.2 leaves), and a Porcelain Doll.

| Time | What happens | Piece |
|---|---|---|
| 0:00 | Arrive. The welcome-back floats show, and the scarecrow "kept watch": +2% care on every pumpkin (+31 lbs on the Jarrahdale). | scarecrow |
| 0:15 | The chip reads "Mabel: a 1,040-lb pumpkin" (90% of your best). Pip waves from the stall: "Could you grow me a Kabocha?" | errands |
| 0:30 | Weigh the Heavy Jarrahdale: 1,550 lbs (1,205 x 1.15 for Heavy x 1.12 for care). It is a personal best and finishes Mabel's errand: +4,160 coins and her 3rd thank-you. | errands, keeper, care |
| 0:50 | Replant. 8 s later three babies sit on the vine: Heavy, Fine and a frosty Sheen. Theo's errand asks for "a Fine Jarrahdale", so pick Fine. | keeper, errands |
| 1:10 | Hold the can over the sprout and let go in the gold band: "Perfect!" +50 lbs. Pour the other three. | pour |
| 1:40 | A crow hops onto the Cinderella. Tap Shoo: +2% care (+12 lbs). | trouble |
| 2:00 | Dig Worm compost into the Cinderella you will keep another night (20% of its 10,000 seed price, so 2,000 coins). Its pours now give double care. | compost |
| 2:30 | Weeds come up by the Fine Jarrahdale. Hold Pull. Fern's errand "Pull 3 weeds": 1 of 3. | trouble, errands |
| 3:00 | The cart rolls in. Buy a Kabocha seed (4,000) for Pip. | errands |
| 3:10 | Second pour round (each plot gets thirsty again after 2 minutes). | pour |
| 4:00 | Weigh the Porcelain for the weekly race. Plant the Kabocha and pick Heavy. | keeper |
| 5:00 | Beetles on the Kabocha's leaves. Tap the three. | trouble |
| 5:10 / 7:10 | Third and fourth pour rounds. The Cinderella nears two leaves. | pour, compost |
| 7:30 | Golden Hour starts (the event chip). | season |
| 8:00 | A runner grows off the Cinderella's vine. Snip it: +2%. Weeds again: Fern 2 of 3. | trouble |
| 9:00 | The weigh-off bell rings and the fair's people gather at the stage. | Drop 2, 4.1 |
| 10:00 | The ceremony: the 1,550-lb Jarrahdale is 1st (775 coins). Mabel: "Well grown! You beat my Jarrahdale." | Drop 2, 4.1 |
| 10:30 | Weeds 3 of 3: Fern's errand is done (+240). | errands |
| 11:00 | Fifth pour round. The Kabocha (about 336 lbs, Heavy) is ripe: weigh it, and Pip's errand is done (+2,400). | pour, errands |
| 12:00 | Leave. The scarecrow keeps watch tonight, and the Cinderella will be weighed tomorrow with about 2.5 leaves. | |

### 2.3 The next morning (3-4 minutes; today about 6 taps)

| Time | What happens | Piece |
|---|---|---|
| 0:00 | If you own covers, they sit on the pumpkins. Tap each to lift it: "+412 lbs while you were away", plus "+2% snug". | covers |
| 0:30 | The chip shows today's errands. Mabel's and Fern's seats refilled overnight; Theo's Fine Jarrahdale is still waiting. | errands |
| 0:40 | Weigh the Cinderella. With 2.5 leaves and the Fine keeper it sells for about 1.6 times today's (1.25 x 1.30). | care, keeper |
| 1:00 | Replant, pick a keeper, one pour round, a crow. | keeper, pour, trouble |
| 2:00 | Walk to the Prize Pumpkin and tap Tend (unchanged this season). | Drop 4 |

### 2.4 A new player's first ten minutes (the first minute is unchanged)

| Time | What happens |
|---|---|
| 0:00-1:00 | Drop 3's onboarding as built: plant, tap Water, weigh. There is no gauge, no babies, no troubles and no errands before TutorialStep 6. |
| 1:00-2:30 | Stall, buy, replant (TutorialStep 6). From here the Water button pours when held; a tap still waters, and the gauge shows itself on the first hold. |
| about 3:00 | Drop 4's season intro: plant the Prize Pumpkin. |
| about 4:00 | Errands arrive. The host says "The fair folk could use a hand!" and the chip reads "Fern: try a perfect pour". |
| 4:30 | The first Perfect pour finishes Fern's errand: +200 coins, her first thank-you. |
| 5:00 | The next planting sets three babies, and Theo asks "Pick a keeper" (+100 on the pick). |
| 6:00 | The first crow (troubles start after the first errand). Shoo. |
| 7:00 | Mabel asks for "a 60-lb pumpkin" (90% of a best of about 50 lbs, never under 60). It is done at the next weigh-in (+240). |
| 8:00+ | Drop 5's Fair Card intro, but only after the first errand is done. One intro at a time; fresh eyes judges the spacing. |

### 2.5 How the four work together

- **Errands point at the other three.**
  - Theo asks for a keeper.
  - Fern counts pours and fixes.
  - Mabel asks for a weight, which a Heavy keeper and care both help.
  - Pip asks for a crop, usually this week's variety, so his errands feed the weekly race.
- **Keeper and care multiply.** A Heavy keeper with five leaves weighs x1.73 (1.15 x 1.5). A Fine keeper with five leaves sells for x1.95 (1.5 x 1.30).
- **Pours and troubles share one care track and one cap.**
  - Compost multiplies only pours.
  - The helpers add care while the player is away.
- **A Sheen keeper stacks with a fair evening.** A frosty Sheen weighed in a First Frost comes up Frosted about 9 times in 10 when it takes a look. That gives collectors a way to aim at an Index card, said in words and never as odds.
- **Coins go round.** Heavier, better-cared pumpkins and errands bring coins in; compost, the scarecrow and covers turn them back into care.
- **The season.**
  - Troubles follow the fair evenings: a chill in First Frost, snails under the Harvest Moon.
  - Pip follows the week's variety.
  - Care counts in the weekly race, which already counts passes and boosts.
  - The Prize race stays untouched and purchase-proof. Its own pour is an option for next season (pick 2).

## 3. The four ideas

### 3.1 The perfect pour (idea 4), with compost

| | |
|---|---|
| Verbs and seconds | <ul><li>Press and hold Water: the bubble button, R, ButtonX, or a hold on your own pumpkin.</li><li>The can tips and the water level rises over 1.6 s; let go.</li><li>Gold band (1.04-1.30 s): Perfect. Green band (0.72-1.52 s): Good. A tap, or holding past full: Splash.</li><li>Each pour takes 1.0-1.6 s; a round over 4-5 plots takes about 10 s.</li><li>Compost: one tap at the plot, once per planting.</li></ul> |
| When | <ul><li>On every growing pumpkin, every 2 minutes. The cooldown goes from 60 to 120 s, and a Splash adds 120 s of growth, so growth per minute stays the same.</li><li>At the Prize bed only next season (pick 2).</li></ul> |
| Why it ends the waiting | Every water becomes a one-second skill moment that is worth something on any pumpkin. On an 8-hour Atlantic it is 37 lbs where today's water gives 3 (table 1.3). |
| Numbers (Balance defaults) | <ul><li>Splash +120 s, no care. Good +180 s and +0.4% care. Perfect +240 s and +1% care.</li><li>The Brass Can pass doubles the seconds, as it does today, and never the care.</li><li>Server bands are 0.064 s wider on each side than the drawn ones, so phone jitter never costs a tier (the Tractor Pull's grace rule).</li></ul> |
| Coins | Compost is the new recurring sink. It is priced as a share of the seed and only pays on pumpkins the player keeps, which is the decision. Grades, per planting:<ul><li>Garden compost: care x1.5, 10% of the seed price (min 50).</li><li>Worm compost: care x2, 20% (min 100).</li><li>Prize compost: care x3, 40% (min 200), from the Purple ribbon.</li></ul> |
| Progression and season | Compost grades unlock with ribbons. A pour streak is not planned (no streaks). |
| Social (6 players, no text) | Others see your can pour and splash; only you see the gold flash. |
| Kid safety and Minimal | A watering can and a rising water level, released once. There is no spinner, no reel and no swinging needle, and no odds are shown. The gold band is fixed. A miss still waters. Nothing flashes faster than 3 Hz, and reduced motion drops the tilt. |
| Saves (v5) | `slots.sN.care`, `slots.sN.compost`. The hold's start time lives only in server memory. |
| Server authority | <ul><li>`Garden_Pour(slot, phase)`: the client sends hold-start and release as intents only.</li><li>The server stamps both arrivals and judges the gap, so a constant delay cancels out (the Regatta's judge).</li><li>A scripted perfect pour is no better than a skilled player's, and care is capped.</li><li>`Garden_Compost(slot, grade)`: grade is an index; the server checks the price.</li></ul> |
| Effort | M (S without compost). <ul><li>Server: about 250 lines in PatchCare.</li><li>Client: about 300 lines in PourGauge.</li><li>Care leaves on the WeightTag (experience-designer).</li><li>2 remotes, 0 parts.</li></ul> |
| Clash or synergy | It uses the same thumb as Drop 5's Tractor Pull needle (hold in a band). The pull feathers the hold; the pour lets go once. Each teaches the other. |

### 3.2 Patch trouble (idea 2), with the scarecrow and covers

| | |
|---|---|
| Verbs and seconds | <ul><li>Crow: tap to Shoo.</li><li>Beetles: tap the three to Pick (about 2 s).</li><li>Weeds: hold 0.5 s to Pull.</li><li>Runner (a side shoot off the vine): tap to Snip. This is idea 3's prune.</li><li>Snail: tap to Lift.</li><li>Chill: tap to Cover, on First Frost evenings, with covers.</li><li>Each fix takes 1-2 s.</li></ul> |
| When | <ul><li>Only while you are in your own patch, and only from TutorialStep 6 and your first errand.</li><li>One about every 45-90 s, never more than 2 at once.</li><li>Each stays 75 s and then leaves by itself.</li><li>None during weigh-ins or Drop 5's games (the moment lock).</li></ul> |
| Why it ends the waiting | The patch now does things on its own and asks the player to react, and every fix is a visible gain. |
| Numbers | <ul><li>A fix gives +120 s of growth and +2% care on that pumpkin.</li><li>On an 8-hour Atlantic that is about 58 lbs, or 3,490 coins; on a 30-minute Jarrahdale about 16 lbs, or 320 coins.</li></ul> |
| Coins | Two helpers, each bought once at the stall:<ul><li>Scarecrow, 6,000. It stands in your patch and keeps the crows off while you are away: +2% care on every planted pumpkin per day away, shown in the welcome back.</li><li>Covers, 4,000. They tuck your pumpkins in while you are away (+2% per day away); you lift each with a tap when you are back and the overnight gain pops out. They also bring the chill trouble on First Frost evenings.</li><li>For a day-3 player each pays for itself in 2-3 days.</li></ul> |
| Progression and season | <ul><li>Trouble kinds follow the fair evenings: a chill in First Frost, snails under the Harvest Moon.</li><li>The helpers are mid-game goals, priced between plots 3 and 4.</li><li>Winter rows come in December, for example a Snowfall frost.</li></ul> |
| Social (6 players, no text) | Everyone sees the crows on your pumpkins and your scarecrow, but only you can fix them. Helping a neighbour is the unpicked idea 6, a small later step. |
| Kid safety and Minimal | <ul><li>Cheerful animals: a round cartoon crow, ladybird-bright beetles, a cute snail. Roblox's search shows crows and scarecrows lean horror, so no dark eyes, no flocks and no night.</li><li>Nothing eats, wilts or shrinks, and ignoring a trouble costs nothing.</li></ul> |
| Saves (v5) | `slots.sN.care` (shared with the pour), `tools`, `careNightDay`. Troubles themselves are never saved. |
| Server authority | <ul><li>The server spawns troubles only for an owner whose character is inside their patch.</li><li>`Garden_Fix(slot)` checks the trouble exists, has not expired, and is within reach.</li><li>`Shop_BuyTool(index)`: the index points into a server table with server prices.</li></ul> |
| Effort | M-L. <ul><li>Server: about 350 lines.</li><li>Client: about 450 lines (Troubles).</li><li>Two stall cards.</li><li>Art: crow and snail through Meshy and the voxelizer (about 10-20 credits, within Aiden's standing OK), plus beetle, weeds and runner by hand. Covers model. The patches' FreeDecor scarecrow is reused.</li><li>Parts: Map 0 (six ScarecrowMark Attachments), Runtime +18, client-local +11.</li><li>2 remotes.</li></ul> |
| Clash or synergy | The bubble gains modes. It shows at most three buttons, in the order Keeper, Fix, Weigh, Pour, Compost. Troubles pause while the player is out at Drop 5's games. |

### 3.3 Pick your keeper (idea 3)

| | |
|---|---|
| Verbs and seconds | 8 s after planting, the vine sets three babies. Tap one (about 1 s), or tap it in the world; the other two are pruned away. |
| The three | <ul><li>Heavy (darker, squat): weighs 15% more.</li><li>Fine (smooth, shiny): sells for 30% more a pound.</li><li>Sheen (a tint of one look): "more likely Frosted", Golden or Moonlit, at three times that look's share. Which look rotates by plot and day on a published rule.</li></ul> |
| No pick, no loss | Until a pick, the pumpkin grows as today's (Steady). The player can pick any time before the weigh-in; the babies stay small until they do. |
| Why it ends the waiting | Every planting starts with a decision that changes the result. Errands, the race, the records, coins and the Index each pull a different way, so the same choice is not always right. |
| Coins | <ul><li>Fine: +30% coins.</li><li>Heavy: +15% weight, which also sells 15% more.</li><li>Sheen: leans toward Index rows, which pay 5 times the seed price.</li><li>None of the three dominates.</li></ul> |
| Progression and season | New keepers are config rows, for example a Lantern Sheen next Halloween. |
| Social (6 players, no text) | The keeper's icon shows on the tag, so others see "a Heavy Cinderella". |
| Kid safety and Minimal | Three visible choices, and the offer is the same three every time, so nothing is random. Sheen is worded like the fair evenings, with no numbers. |
| Saves (v5) | `slots.sN.keeper` (0 = Steady). The Sheen's look is derived, so it needs no field. |
| Server authority | `Garden_Keep(slot, keeper)`: keeper is an index 1-3. The server checks the slot is planted and unpicked, the player is within reach, and onboarding is done. |
| Effort | M. <ul><li>Server: about 150 lines, plus about 30 lines in GardenService's weight, value and look lines.</li><li>Client: about 350 lines (Keepers).</li><li>Babies are PumpkinLook at 1.2 studs, client-local +30.</li><li>6 portraits, 1 remote.</li></ul> |
| Clash or synergy | None. Guess the Weight's pumpkin and the growers' giants are untouched. |

### 3.4 Errands from the fair folk (idea 1)

| | |
|---|---|
| Givers and themes | <ul><li>Pip Furrow, crops: "Grow me a {crop}". This week's variety first.</li><li>Fern, care: "{n} perfect pours", "Shoo {n} crows", "Pull {n} weeds".</li><li>Theo, keepers: "A {keeper} {crop}".</li><li>Mabel, weight: "A {lbs}-lb pumpkin", at 90% of your best and never under 60. This gives Aiden's "a 60-lb pumpkin" for a new player.</li></ul> |
| Verbs | <ul><li>No new verbs. Errands complete through what the player already does: weigh, pour, fix, pick.</li><li>Say hello to a giver to hear their ask; their thanks pop when it is done.</li></ul> |
| When | <ul><li>One open errand per giver.</li><li>A finished seat refills the next UTC day. The first few refill at once, as the tutorial.</li><li>No deadline: an errand waits until it is done. Aiden's "by tonight" becomes "today's errand, which waits for you".</li><li>One swap per giver per day (SHOULD).</li></ul> |
| Why it ends the waiting | Errands tell the player what to grow next and why, so a visit has a goal beyond the next ribbon. The fair's people give that goal a face. |
| Coins | Printed on the errand and set from its target, so the reward cannot be farmed:<ul><li>Mabel: 4 coins per lb of the target.</li><li>Pip: 60% of the crop's seed price.</li><li>Theo: 50% of the seed price.</li><li>Fern: 80 per count (min 200).</li><li>Per day: about 900 for a new player, about 7,000 on day 3, about 30,000 on day 10.</li></ul> |
| Thank-yous | Each errand adds one thank-you with its giver. At 5 and 20 thank-yous the giver gives a keepsake for your patch: Fern's sunflower pot, Theo's lantern, Mabel's champion ribbon on your gate, Pip's seed sack. They go in the existing `keepsakes` set and everyone can see them. |
| Progression and season | <ul><li>Pip follows the week's variety; in encore week he asks for any fall variety.</li><li>Thank-yous build toward keepsakes over days 2-28.</li><li>More givers (Rosie, Bert, Hattie) are config rows.</li></ul> |
| Social (6 players, no text) | Givers thank the player in fixed lines with no player names (the 4.1 rule). Keepsakes stand in your patch, and care leaves on tags show who tends their giants. |
| Kid safety and Minimal | No deadline, no failure, and no "hurry". Rewards are printed coins, never a seed pack or anything random. |
| Saves (v5) | `errands` (four seats), `favours`. Keepsakes use the existing v3 set. |
| Server authority | Errands complete only from committed server events (harvest, pour, fix, pick), in one PlayerData.update guarded by the seat's state, so they are idempotent. `Errand_Swap(giver)` (SHOULD): the giver is an index, once per day. |
| Effort | L (M if cut to three kinds without keepsakes). <ul><li>Server: about 500 lines in ErrandService and about 200 in ErrandRules.</li><li>Client: about 450 lines (Errands).</li><li>The errands section in one "Today" panel with Drop 5's card, and the chip.</li><li>About 30 lines, 4 giver portraits, 8 keepsake models.</li><li>Client-local +24, 0-1 remote.</li></ul> |
| Clash or synergy | <ul><li>Drop 5's Fair Card is the other daily. Show both in one "Today" panel, and one chip unit at a time (tie order Ribbon, Prize, Plot, Errand, FairCard, Index). Errands never punch the card.</li><li>The 4.1.3 storybook cast gives the givers faces, routes and Say hello. Marmalade stays out.</li></ul> |

## 4. Coins against today's Balance

### 4.1 Today

| Sources (code) | Sinks (code) |
|---|---|
| <ul><li>Sales: lbs x value per lb x look (GardenService.luau:1284).</li><li>Ribbon rungs: 1 coin per rung lb, once each.</li><li>Index rows: 5 times the seed price.</li><li>Weigh-off: 1st place lbs/2, 2nd lbs/3, 3rd lbs/5; everyone else lbs/10.</li><li>Gifts: 150 to 10,000.</li><li>The Grand Weigh-Off: 1 coin per lb.</li><li>Coin packs (Robux).</li></ul> | <ul><li>Seeds, 20 to 80,000 (ShopService.luau:248).</li><li>Plots at 300, 3,000 and 50,000 (:293).</li><li>Nothing else.</li></ul> |

### 4.2 Each crop's best per-plot cycle today

The best cycle is t* = (2 x price / (K x v))² growth-minutes. Watering doubles growth while the player is there.

| Crop | Best cycle | Coins per growth-minute per plot |
|---|---|---|
| Patch | 1 min | 20 |
| Sugar Pie | 4 min | 38 |
| Porcelain Doll | 4.8 min | 104 |
| Lumina | 11 min | 68 |
| Jarrahdale | 30 min | 101 |
| Cinderella | 91 min | 110 |
| Peanut | 4.3 h | 117 |
| Atlantic Giant | 8.2 h | 162 |

### 4.3 The package's defaults (all Balance rows)

| Row | Default |
|---|---|
| Pour seconds | Splash 120, Good 180, Perfect 240 (cooldown 120). |
| Pour care | Good +0.4%, Perfect +1%. |
| Trouble | +120 s and +2% care. |
| Care cap | 50% (five leaves). |
| Away helpers | Scarecrow +2%, covers +2%, each once a day. |
| Keepers | Heavy x1.15 weight, Fine x1.30 value, Sheen x3 share. |
| Compost | 10% / 20% / 40% of the seed price; care x1.5 / x2 / x3. |
| Tools | Scarecrow 6,000, covers 4,000. |
| Errands | Mabel 4 coins per lb, Pip 0.6 x seed, Theo 0.5 x seed, Fern 80 per count. |

### 4.4 By stage (estimates)

| Stage | What changes | Net |
|---|---|---|
| New player, first hour (about 10,000 coins today) | <ul><li>Errands add about 900.</li><li>Keepers add 15-30%.</li><li>Perfect pours grow sprouts about 25% faster.</li><li>Compost is rarely worth it at this stage.</li></ul> | about +40% |
| Day 3: 4 plots, Jarrahdale and Cinderella, 2 visits (about 100,000 a day today) | <ul><li>Care adds 10-25% and keepers 15-30% on cared pumpkins.</li><li>Errands add about 7,000.</li><li>Compost takes about 2,000-4,000 per kept planting.</li><li>Scarecrow and covers take 10,000 once.</li></ul> | about +40-60% |
| Day 10: 5 Atlantics overnight (about 0.8-1.2 million a day today) | <ul><li>Full care adds up to +50% for about 40 minutes of care a day.</li><li>Keepers and errands (about 30,000) add more.</li><li>Prize compost takes 32,000 per Atlantic planting.</li></ul> | up to x1.9 at full engagement, about x1.5 after compost |

- **Paid options.** None is proposed. A watering-can skin is the only fair candidate, and that is Aiden's pricing gate whenever he wants it.
- **Not proposed:** a Robux compost bundle, because it would buy weight in the race.
- **Brass Can and coin packs.** The two money-adjacent effects (the Brass Can under the pour, and coin packs that can now buy compost) are listed under WAITING ON AIDEN.

## 5. What it saves (schema v5, after Drop 4.2's v4)

| Field | Default | Written by | Read by | Idea |
|---|---|---|---|---|
| `slots.sN.keeper` | 0 | PatchCare (pick) | GardenService (weight, value, look) | 3 |
| `slots.sN.care` | 0 (per mille, 0-500) | PatchCare (pour, fix, helpers) | GardenService.weightOf | 2, 4 |
| `slots.sN.compost` | 0 | PatchCare (dig in) | PatchCare (pour care) | 4 |
| `tools` | {} (set: scarecrow, covers) | ShopService (buy) | PatchCare (helpers) | 2 |
| `careNightDay` | 0 | PatchCare (the join credit) | PatchCare | 2 |
| `errands` | four empty seats { row, target, progress, reward, refillDay, swapDay } | ErrandService | ErrandService | 1 |
| `favours` | {} (giver → thank-yous) | ErrandService | ErrandService | 1 |
| `keepsakes` (existing v3 set) | "folk_<giver>_<tier>" | ErrandService | patch display | 1 |

- **Never saved:** troubles on screen (they only exist while the owner is present), the pour's hold start, and the babies' looks (derived).
- **Planting and harvest** reset keeper, care and compost in the same update that clears the slot today.
- **Migration:** MIGRATIONS[4], v4 to v5, additive. Drill it like D17, and run schema-guard S2/S3.
- **A v4 server** reads a v5 save as OUTCOME_NEWER: read-only, and receipts wait.
- **Packaging.** This is the v5 that decision 16's freeze expects. Ship it alone as "Drop 5.2, the save update" (option D again: PlayerSchema and PlayerData's lists only, nothing on screen). Then build the package behind `Balance.PatchPlay.LiveEnabled = false`.
- **Unsure about the schema:** no.

## 6. Originality (Roblox's own search, 2026-10-22)

| Query | Closest games (players online, upvotes) | What it says |
|---|---|---|
| "grow a garden" | <ul><li>[🎃] Grow a Garden 16,143 (9.44M)</li><li>Grow a Garden 2 1,665 (720K)</li><li>[🌱] Grow a Plant 4,899</li><li>Plant & Steal [CO-OP] 3,076</li><li>Plants & Brainrots 1,990</li><li>Grow Plants 357</li></ul> | Grow a Garden still leads the genre. |
| "pumpkin", "giant pumpkin" | <ul><li>Carve a Pumpkin! 497</li><li>[🎃] Pumpkin Patch Tycoon 60</li><li>Pumpkin Carving Simulator 5 (58K)</li><li>[🎃] Grow a Giant Pumpkin 3</li><li>Grow GIANT Pumpkins! 0</li><li>Farm a Pumpkin 4</li></ul> | No pumpkin-growing game has players. |
| "weigh off" | [🐾 PETS] 🎃 Pumpkin Weigh-Off 0 (18) | A name neighbour with no players. |
| "farm simulator", "grow", "harvest" | <ul><li>Chicken Farm 2,211</li><li>Run Your Own Farmstead 1,965</li><li>Greedy Growers 997</li><li>Farming and Friends 765</li><li>Realistic Farming Experience 497</li><li>Harvest It All 76</li></ul> | Farming is crowded. The listing shows names, not mechanics. |
| "watering plants" | 🌱 Water Your Plant! 9; Grow Plants 347 | A watering game exists, and it is tiny. |
| "scarecrow crows" | 🌾 Farmer vs Crows 3 (348); every other hit is horror (Survive the Scarecrow 12, Scary Baboon 749) | Crows-near-crops exists and is tiny. These words read as horror on Roblox: keep ours cheerful. |
| "farm quests", "deliver crops" | [🎃] Garden Quest 21; melon river tycoon *QUESTS* 187; delivery games | Daily quests are a convention. |
| "garden pests" | Garden Tower Defense 2,911 (1.43M); Garden Defense 14; Survive the Garden 37 | Elsewhere pests mean combat. |
| "pollinate" | Bee Swarm Simulator 27,541 | Bees, not choosing a fruit. |
| "giant vegetable" | [🎃] Grow a Giant Pumpkin 3; Grow a Garden | Nothing new. |
| "heavyweight harvest" | Our game is not listed yet (0 visits). The nearest name is Heavyweight Fishing, 11,191 online. | A name neighbour in search, not a loop match. |

Grow a Garden's mechanics, from the web search: a gear shop of watering cans with limited uses and timed sprinklers (size, growth and mutation boosts, 20,000 to 10 million Sheckles; one also costs 199 Robux), on a 5-minute restock, and daily gear-shop quests that pay seed packs.

What each idea borrows, and what is ours:

1. **Errands.**
   - Borrowed: daily quests (Grow a Garden's gear-shop quests, Garden Quest).
   - Ours: four named fair people with themes and routes; targets set from your own best and this week's variety; printed coins and never a seed pack; no deadline; thank-yous that become keepsakes in your patch.
2. **Patch trouble.**
   - Borrowed: protecting crops (Farmer vs Crows, 3 online) and Grow a Garden's weather events.
   - Ours: troubles happen only while you are there and never take anything; a fix adds care, which multiplies weight; helpers work while you are away; troubles are keyed to the fair evenings.
3. **Pick your keeper.**
   - Borrowed: nothing found in any search. It comes from real growers' culling to one fruit per vine.
   - Ours: all of it.
4. **The perfect pour.**
   - Borrowed: the timing-band mini-game (Fisch's reel bar, our own Tractor Pull).
   - Grow a Garden's watering can is a click, and its sprinklers are timed area boosts.
   - Ours: every water is a 1.3-second hold judged on the server, care leaves, and compost that multiplies skill per planting.

Verdict: PASS. No game found combines these four. The loop stays "one giant per plot, weighed at the fair", and the title, icon, description and place are unchanged.

## 7. Effort and the cut order

| Idea | Size | New or changed code | Parts | Remotes |
|---|---|---|---|---|
| 4 The perfect pour, with compost | M | <ul><li>PatchCare (pour judge, care, compost)</li><li>PourGauge</li><li>WeightTag leaves</li></ul> | 0 | Garden_Pour, Garden_Compost |
| 2 Patch trouble, with helpers | M-L | <ul><li>PatchCare (spawner, fix, the join credit)</li><li>Troubles</li><li>Stall tool cards</li><li>5 critter models</li></ul> | Runtime +18, client-local +11 | Garden_Fix, Shop_BuyTool |
| 3 Pick your keeper | M | <ul><li>Garden_Keep</li><li>CareRules multipliers</li><li>Keepers</li><li>6 portraits</li></ul> | client-local +30 | Garden_Keep |
| 1 Errands | L | <ul><li>ErrandService, ErrandRules</li><li>Errands</li><li>The Today panel and chip</li><li>About 30 lines, 8 keepsakes</li></ul> | client-local +24 | Errand_Swap (SHOULD) |

- **Totals:** 8 new scripts (CareRules, ErrandRules, PatchCare, ErrandService, PourGauge, Troubles, Keepers, Errands) and about 15 changed:
  - server: GardenService, ShopService, SeasonService (S1 only), Main, Analytics, PlayerSchema, PlayerData;
  - config: Balance, Content, Portraits;
  - client: ActionBubble, PatchView, GoalPicker, FolkTalk, Notify, FairClient, Stall.
- **Size:** about 3,000-3,500 lines. Remotes go from 15 to 20-22. 0 Map parts. Client-local adds at most 65, against Drop 5's 290 line.
- **GardenService** sits at about 128 of 200 top-level locals, so new logic lives in PatchCare and CareRules; GardenService only calls them.

Cut order. MUST:
- schema v5;
- the pour with care leaves;
- keepers;
- crow, beetle, weed and runner troubles, with the scarecrow;
- errands: 4 givers, 4 kinds, the panel and the chip.

SHOULD, cut the last listed first:
- S1: the Prize tend pour (next season);
- S2: Worm and Prize compost (Garden compost stays);
- S3: covers and the chill trouble;
- S4: snails and the other evening ties;
- S5: the errand swap;
- S6: keepsakes (thank-yous still count).

## 8. Schedule against the season

| Window | Season | This package | Why |
|---|---|---|---|
| Thu 22 Oct to Sun 1 Nov (Halloween week from Mon 26) | Opening, Lantern Nights | Paper and art only: <ul><li>Aiden's picks;</li><li>the blueprint (architect);</li><li>the board (experience-designer);</li><li>offline voxel models and portraits;</li><li>the v5 drafts, reviewed on paper.</li></ul> | Studio holds 4.1.4, then 4.2, then Drop 5's build, one writer at a time. Nothing in-game for Halloween week. |
| Fri 6 to Sat 7 Nov | The Regatta's week opens | The v5 save update: written, drilled, Alt+P. | Drop 5 is verified live first. |
| Mon 9 to Fri 13 Nov | Regatta week | Drop 4 build 2 (Hall of Fame and ceremony) keeps its slot. | Its deadline (Fri 20 Nov) protects the 28 Nov finale. |
| Sat 14 to Thu 19 Nov | Encore week from Fri 20 Nov | Build behind the flag; review, gates, playtests, fresh eyes, board. | |
| Fri 20 Nov (latest Tue 24 Nov) | Encore; Thanksgiving Thu 26; the Grand Weigh-Off Sat 28 | Alt+P | The new patch for the busiest weekend of the season. The Prize race is untouched. |
| December | Frost Fair | Config rows: winter troubles and winter varieties in Pip's asks; idea 6 (help a neighbour); the Prize pour for the winter season. | |

- **Fallback:** if build 2 runs late, the package moves to Tue 1 Dec and opens the Frost Fair.
- **Faster option (not the default):** the pour alone on Drop 5's v4 code, with growth seconds only (no care, no saved field), from Fri 6 to Tue 10 Nov for the Regatta's ad players. It costs about three days of build 2's window.

## 9. Alternatives (not picked, kept short)

- **5, tools worth saving for** (a row can, a wheelbarrow, a cold frame). Partly inside the package already as compost grades, the scarecrow and covers; the rest would be later Tools rows.
- **6, help a neighbour.** Pour or shoo on another player's patch for a shared +1% care. The trouble spawner already knows who is present, so it is a small add-on for the Frost Fair, and it earns the co-play days ranking signal.
- **Seed lineage.** Save seeds from your heaviest pumpkin; a keeper from your own line grows +5%, with names picked from a list.
- **Best in show.** The weigh-off also judges shape and colour, which would make keepers matter more.
- **The Prize bed's own troubles and pour,** next season.

## 10. Content label and kid safety

Minimal, unchanged. What we will not put in:
- **A gambling look.** No spinner, reel, swinging needle, odds or near-miss animation. The gold band is fixed. Keepers are a fixed offer of three. Errands pay printed coins.
- **Fear.** Cheerful crows, ladybird-like beetles, a cute snail, a friendly scarecrow. No night and no swarms.
- **Loss or punishing time pressure.** No streaks. Troubles leave without taking anything. Errands have no deadline. A missed pour still waters.
- **Free-form text.** No TextBox. Lines are fixed Content rows with {crop} and {lbs} only, and no player names.
- **Romance, crude humour or a rewarded media feed.** None.

PolicyService descriptors Aiden declares: none (unchanged). Nothing paid or random is sold. The standing questionnaire question about looks on coin-bought seeds is not widened: a Sheen shifts a look's share exactly as a fair evening does.

## 11. Risks

- **Scope (L).** Mitigation: the MUST/SHOULD cut, and a schedule that keeps build 2's date.
- **Inflation: x1.4-1.9 for engaged players.** Mitigation:
  - the 50% care cap, the new sinks, and every number as a Balance row;
  - measure perfect-pour share, care at the weigh-in, the keeper split (none above 70%), errands per player-day, D1 at or above 15%, and median session at or above 12 min;
  - economy-designer review when Phase 3 brings it.
- **Phone timing.** Mitigation: the 0.26 s gold window plus server grace, and a drill like D19 (constant 200 ms delay, ±80 ms jitter, no tier change for a centred release).
- **A crowded bubble and chip.** Mitigation: at most three buttons, one intro at a time, and fresh eyes judging both.
- **Another irreversible save step.** Mitigation: option D. After v5 the undo is Private plus a roll-forward.
- **Studio contention.** Mitigation: strictly after Drop 5 and build 2, and built behind a flag.
- **Unheard audio** (no one on the team can hear takes, decision 55). A sound with no good take plays silent; never id 0.
- **Exploits.** A scripted perfect pour equals a skilled player and hits the care cap. Troubles are spawned and checked on the server. Errands pay only from committed server events.

## 12. What Aiden decides

Picks (not gates):
1. **Schedule:** one drop after build 2, target Fri 20 Nov (recommended), or the pour alone, early, in the Regatta week.
2. **The Prize Pumpkin:** unchanged until the Grand Weigh-Off (recommended), with its pour (+10% for a Perfect) from next season; or the pour now.
3. **The errand reward:** thank-yous that become the givers' keepsakes in your patch (recommended), or "errand ribbons", a fifth award beside ribbons, rosettes, pennants and medals.
4. **The defaults in 4.3:** proposals; change any.
5. **Names:** care leaves; Heavy, Fine and Sheen; Garden, Worm and Prize compost; the givers' themes (Pip crops, Fern care, Theo keepers, Mabel weight).

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "Pumpkin Play changes what money reaches, with no new product, pass or price: (a) the Brass Watering Can keeps doubling a pour's growth but not its care, and its blurb 'Every watering counts double' stays true for growth; (b) coins, which Coins S/M/L sell for Robux, will buy compost that adds care and so weight. The weekly race already counts passes and boosts; the Prize Pumpkin stays purchase-proof. OK?", "since": "2026-10-22" }
- { "gate": "live_publish", "ask": "Drop 5.2, the save update to schema v5 (PlayerSchema and PlayerData only, nothing on screen): press Alt+P around Sat 7 Nov once its drill passes. Know before you press: saves become v5, so restoring Drop 5 or earlier is no longer a clean undo; the undo is the Audience switch to Private plus a roll-forward fix.", "since": "2026-10-22" }
- { "gate": "live_publish", "ask": "Drop 6, Pumpkin Play: once every gate passes, review its board and press Alt+P (target Fri 20 Nov, latest Tue 24 Nov), then restart servers for updates.", "since": "2026-10-22" }

There is no new questionnaire or spending gate. Meshy work stays within his standing OK (decision 15), with every spend reported.

## Sources

- [Roblox omni-search API](https://apis.roblox.com/search-api/omni-search?searchQuery=grow%20a%20garden&sessionId=1&pageType=all), 15 queries on 2026-10-22: "grow a garden", "pumpkin", "giant pumpkin", "farm simulator", "grow", "harvest", "giant vegetable", "heavyweight harvest", "watering plants", "scarecrow crows", "farm quests", "garden pests", "pollinate", "weigh off", "deliver crops".
- [Grow a Garden gears (Beebom)](https://beebom.com/grow-a-garden-gear-shop-guide/amp/)
- [Grow a Garden seed and gear shop stock (Deltia's Gaming)](https://deltiasgaming.com/?p=207402)
- [Complete guide to gears in Grow a Garden (Deltia's Gaming)](https://deltiasgaming.com/?p=202943)

Files this memo was built from, all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\:
- architecture-v2.md, architecture-v2-drop3.md, architecture-v2-drop4.md, architecture-v2-drop4-1.md, architecture-v2-drop5.md (decisions 1-59);
- state.json, buglist.md;
- src-mirror\ReplicatedStorage\Shared\Config\Balance.luau, Content.luau, Products.luau;
- src-mirror\ServerScriptService\Services\GardenService.luau, SeasonService.luau, ShopService.luau, ContestService.luau, MonetizationService.luau, PlayerSchema.luau, PlayerData.luau;
- src-mirror\StarterPlayer\StarterPlayerScripts\Client\Hud.luau, GoalPicker.luau, Stall.luau, FolkTalk.luau;
- src-mirror\ReplicatedStorage\Shared\FolkRules.luau.

ARCHITECTURE COMPLETE
