# Drop 5 experience spec: the fair's games

Experience-designer, board mode, 2026-10-15. Run: giant-pumpkin v2 drop 5 "the fair's games", the direction board.
Board: `art/review-drop5/board-directions.html` (Aiden picks a direction there). Inputs: the brief
(`prompts/drop5-fair-games.md`), the world audit (report 120), the research memo (report 121), the fresh eyes (report 94),
the v1 diary (report 00), architecture-v2 to -drop4.

This is the input the architect turns into the blueprint. It is written in player terms: moments, timings, feedback,
goals, world life, sounds and motion. Places are named relationally with the audit's walk times; the architect sets
positions, wiring, schema, numbers marked "proposal", and the budget line. Both directions are here; the blueprint
builds the one Aiden picks (plus anything he moves across).

---

## 0. What hurts today (against the brief's three kinds of broken piece)

1. Between a tend and the next weigh-off there is nothing to do but wait by your plot (fresh eyes 94, frames 12-16:
   "about four minutes pass with 221 coins and nothing changing").
2. Every countryside prop is mute: 15 dead props invite you and then do nothing (audit, DEAD PROPS 1-15). Cows and the
   tractor are also silent (no audio row).
3. Three places read as unfinished, and none is actually closed (audit D6): a gate to nowhere (Plots 7 and 8), fences
   round nothing (Market Lane), an empty meadow behind a gate (Glasshouse Garden).
4. Real defects a player meets: the camera inside the tree belts behind every patch (D1), shimmering seams (D2), a tree
   on the walk (D3), a fairgoer in front of the Records Board (D4), invisible walls (D8), headless scarecrows (D10), a
   blank spawn pad (D11), small sign words (#48), the cart clipping corn (#52).
5. With 0 to 2 players in most servers, the 10-minute weigh-off is the only moment the fair shares.

---

## 1. The frame both directions share

### 1.1 The Fair Card

- **What it is.** A daily punch card with four pumpkin-shaped holes. Each game's **first clear of the UTC day**
  punches one hole. Four punches pay the **prize printed on the card**. Any four of the day's five games fill it.
- **The prize** is the same for every player that day and is shown before anyone plays. Proposal: a seed from the
  stall's rarer rows, rotating daily (Lumina, Jarrahdale, Cinderella, Peanut, Atlantic; a fall variety in its week),
  with a coins day in the rotation. Never a paid product, never a random draw.
- **Featured game of the week.** Changes with the weekly race (Friday 16:00 UTC). Its punch counts twice, so three
  games can fill the card on a busy day. Its booth or place wears extra bunting; the host announces it on Friday.
- **New card** at 00:00 UTC; shown as "New card in 9 h" (hours only; minutes under one hour: "in 40 min"). No streaks:
  a missed day loses nothing.
- **Where it shows.**
  - The goal chip, when the card is the best next goal: card picture, "Fair Card · 2 of 4", a red bar (2 of 4 = half).
    Tapping it opens the card panel.
  - The card panel (a real list, so a panel is right): the four holes (a punched hole shows that game's picture), the
    prize with its portrait, the five games as picture tiles with a tick, "›" or the duckling count; tapping a tile draws
    the existing sparkle trail to that game ("Show me"). The satchel's Ribbons tab carries the same card at its top, so
    it is reachable from the bag too. No seventh satchel tab (six already fill a 667-wide phone).
  - Nothing of the card shows before the card's introduction (1.6).

### 1.2 Pennants

- Three per game, for the player's own marks, printed on the game's sign and in the card panel. Each pays a published
  coin thank-you once (the architect sets it against the ribbon ladder, well under what growing earns in the same time).
- A pennant is a little triangle flag in the game's own colour with one, two or three cream stars. Pennants are **not**
  ribbons or rosettes: fresh eyes already confused those two (report 94, B).
- **On the gate:** a string of won pennants hangs under the RibbonRail, one per game, its stars showing the best tier.
  Anyone walking past sees it. Proposal: a row on the rail's existing SurfaceGui, no new parts.
- Game colours: Guess gold, Ducklings duckling-yellow, Bowling blue, Sheaf Toss hay, Pig Run pink, Regatta pond teal,
  Tractor Pull fair red, Kites sky blue.

### 1.3 Game mode (every game starts and ends the same way)

| t (s) | Beat | Sound | Motion |
|---|---|---|---|
| — | Walking into the game's prompt range (the plots' 12 studs) opens the ActionBubble in a new "game" mode: the game's picture, its name, today's line ("Today: a punch", "Punched today · best 9 pins", "Next run in 2:10") | — | pop |
| 0.0 | One tap (or E) starts. Your controls pause: the thumbstick and jump button hide | UiTap, then GameStart (a soft wooden knock) | — |
| 0.0-0.6 | The camera eases to the game's camera. The HUD's top row (purse, chip, marker, event chip) leaves | — | ease-cam 0.6; leave 0.2 |
| 0.35 | The game's panel settles in at the top centre; the one big button pops in where the jump button was; Leave (×) at the top right | — | settle 0.35; pop 0.18 |
| during | One gesture (each game below). Each action answers with a sound, a motion and, where it helps, a number | per game | per game |
| end | A result card in the centre: the score, "Best today", any pennant, the punch line on a first clear; "Again" and "Done" (both 44 px or more) | Ribbon on a pennant, GoalDone on a clear | settle 0.35 |
| end + 0.6 | Done: the camera eases back, controls and the HUD return | UiClose | ease-cam 0.6; settle 0.35 |

- **Leave (×)** ends the round at once with no result and no penalty.
- **The moment lock** holds during a round: no gift pop-up, come-back beat, notice card or host greeting starts. A
  weigh-off result or a full weigh-in of your own waits until the round ends (the ripe beacon still shows).
- **The first-clear punch** (both directions): the card slides in at the top left (settle 0.35), the new hole pops
  (pop 0.18 at 0.35 s) with a ticket-punch clack, it holds 0.9 s, slides away (leave 0.2). 1.6 s in all. The chip's bar
  counts up (count 0.6).
- **Full card:** after the punch, the card glows (Sparkle) and the prize portrait hops into the bag (0.4 s, as a bought
  seed does), GoalDone then Claim; the chip shows "Full card! +1 Jarrahdale seed" for 2 s, then re-picks.
- **Pennant:** in the result card the pennant drops in (settle) and its star pops; Ribbon (bell) plays; on the gate the
  new pennant shows next time you pass.

### 1.4 Rules every game obeys (kid safety and fair play)

- Free to play: no coins, seeds or Robux to enter, ever.
- The reward is printed before you play (sign, bubble line, card).
- Skill decides, and the same input always gives the same result: fixed rules for pins and pulls, gusts announced and
  the same for everyone, no random wind, no random prize.
- Rewards come for reaching a mark, never for a draw or "closest wins". Places in a race are shown, not paid.
- Nobody bets on or picks a pig, a boat or a duck.
- Daily cap: one punch per game per UTC day; each pennant once ever; "Today's best here" pays nothing. After the
  punch a game stays playable for fun and for pennants.
- No purchase changes any game; nothing in a game adds Prize Pumpkin lbs; nothing season-related or timed sits beside a
  Robux price.
- Server-authoritative: the client sends intent (a tap, a release, an aim and power), never a score, a distance or a
  reward. Remotes rate-limited.
- No free text and no drawing anywhere: kites and boats wear preset looks; names only inside fixed sign templates.
- One-thumb controls: no rapid tapping, no move-and-aim at once, no pinch, nothing that starts at a screen edge; every
  timing window at least a third of a second wide.

### 1.5 Phone layout in game mode (844x390 and 667x375)

- The Roblox top band (58 px) stays clear. The game panel sits at the top centre, under the band.
- The big button (about 118 px) sits where the jump button was, under the right thumb; the jump button is hidden for the
  round only.
- Drag games use the lower middle of the screen; the kite slider runs up the right side, inset from the edge (no edge
  swipes).
- Text 14 px or larger; every target 44 px or larger; result-card buttons 44 px.
- Desktop: Space or click for tap and hold games, mouse drag for bowling, W/S or the mouse for the kite. Gamepad: A for
  tap and hold, the right stick for the kite, the left stick to aim. (The architect confirms the input map.)

### 1.6 When a new player meets the games

- **0-10 s and 60 s: unchanged** (Drop 3 and Drop 4): arrive in your patch, plot 1 glows, the host waves; plant, water
  and weigh by about 45-60 s. Nothing of Drop 5 is on screen.
- **About 3-5 min:** Drop 4's season intro and the Prize planting are unchanged.
- **After the Prize is planted (about minute 4 or 5)** and the player is back at their patch with no moment running: the host's line at the
  gate, "The fair's games are open! Fill your Fair Card for a prize." The chip shows "Fair Card · 0 of 4"; tapping it
  opens the card; "Show me" draws a trail to the nearest game.
- **A player who finds a game first** (an ad-acquired player who came for the regatta): the game works before the
  introduction, and the first punch introduces the card itself ("Your Fair Card! 1 of 4").
- **5-10 min:** one or two games, the punch moment, the card at 1-2 of 4.

### 1.7 Goal logic (the chip)

- New candidate **FairCard**: exists once the card is introduced and while today's card is not full.
- Proposal for its standing: 0.4 + 0.15 x punches (0.4 at 0 of 4, 1.0 at 4). It yields to a ready Prize tend and to an
  affordable plot (both 100%), and beats a Ribbon goal under 0.4. The existing hold and switch-margin rules apply.
- Words (Copy keys, proposal): GoalFairCard "Fair Card · {n} of 4"; DoneFairCard "Full card! +{prize}".
- Picture: a Fair Card portrait (new; the board's card drawing).
- Tap: opens the card panel. Done line: DoneFairCard for 2 s with GoalDone, then re-pick; no FairCard until tomorrow.
- The ducklings never take the chip: the card shows their count.

---

## 2. The two games in both directions

### 2.1 Guess the Weight (at the growers' row by the stage, 2.3 s from the green)

- **What you see.** Each UTC day one grower's show pumpkin (Fern, Theo, Mabel in turn) wears a cream "?" card on a stake
  where its weight tag would be. A different released crop and an honest look each day. Its size follows the normal
  size curve, and its weight stays under 1,728 lbs (proposal: 150 to 1,500 lbs), where size still shows weight. Your
  avatar beside it is your yardstick.
- **The gesture.** Walk up: the bubble offers "Guess". The panel (left of centre, so the pumpkin stays in view on the
  right) asks "How heavy is Theo's pumpkin?" over an old steelyard: drag the brass weight along a beam marked 0 to
  2,000 lbs (steps of 10 lbs), −10 and +10 to fine-tune, "Guess". 15 seconds. One guess per UTC day.
- **The reveal.** At the next weigh-off after your guess, each guesser in the server sees only their own result on the
  notice card: "It weighed 402 lbs. You guessed 420: 18 lbs off, very close!" Near the growers' row, the tag also flips to show the
  weight to you alone with the weigh-in's count-up ticks. A guesser who left sees the result at their next join.
- **Reward.** Within 20%: the punch. Pennants within 10, 5 and 2%. On screen the bands are words and pounds, never
  percentages: "402 lbs. You were 18 lbs off: Very close!" with "Near enough" (20%), "Close" (10%), "Very close" (5%)
  and "Spot on!" (2%).
- **Why it is not a lottery.** The weight is fixed before guessing opens and is the same for everyone; you can walk round
  the pumpkin; one guess a day; everyone inside a band is paid. Nothing to enter, nothing to buy.
- **Feeds the loop.** The eye behind "weigh now or keep growing"; a reason to be at the stage at the weigh-off.
- **Feedback.** Slider drag: UiTap per 100-lb notch (throttled); Guess: Buy (paper) + the tag pops; reveal: WeighTick
  count (count 0.6-1.2), then Ribbon or GoalDone.

### 2.2 Lost Ducklings (home: the farm pond, 13.5 s from the green)

- **What you see.** The mother duck at the farm pond with a small nest box. Each UTC day five ducklings wander to five of
  16 hiding spots across the map, the same five for everyone that day; each player has their own five.
- **Hiding spots (16, proposal):** the green's two picnic blankets, the stall yard's corn, the Records Board's foot, the
  arch's pumpkin piles, the south bales, the south corn scarecrow, the south-west scarecrow, the barn door, the cow
  paddock, the tractor's trailer, the East stubble bales, the windmill door, the Prize field's hay bench, Plots 7-8 or
  Market Lane (by direction), and the Glasshouse Garden's far corner. At least one near and one far spot each day.
- **The gesture.** Walk. Within 40 studs you hear a peep every 4-6 s; within 8 studs the duckling peeps, hops (pop)
  and joins your line, trailing about 2 studs apart along your path (they hop when you jump, wait at a game's edge while
  you play, and follow on). At the pond they hop into the water to their mother.
- **The clear:** all five home (the punch). Found ducklings that are not home yet wait by your patch gate when you
  next join, then follow again.
- **Hints:** the peep, and the card's duck row shows which areas still hide one (pictures: the farm, the fields, the
  fair, the hill). No trail straight to a duckling: finding is the game.
- **Together:** you see other players' parades. Two parades reaching the pond within 10 s: "Duck parade!", the host's
  line, applause, a little confetti.
- **Keepsake:** after seven days with all five home, a duckling waddles round your patch for good (every player sees it).
- **Later:** an optional lantern week around 11 Nov: the ducklings carry little lanterns at dusk. Same game, new look.
- **Feedback.** Peep (3D, 40-stud roll-off), pop on joining; home: CountryQuack + small splashes, ripples (PondRipple);
  five home: GoalDone and the punch.

---

## 3. Direction A, "The Midway"

**Pitch.** The games come to you. Market Lane becomes a lantern-lit midway with a booth game on each side of the cart's
road, and the Pig Run takes the Glasshouse Garden. Every game is within 10 s of the green.

### 3.1 The places

- **Market Lane, the Midway (the lane 8.2 s, the games about 9 to 10 s; 6.5 s from the stall to the lane).** The road-side fences become booth fronts (striped red
  and cream awnings, a counter, a sign board) with short fence runs between. The lane itself stays the cart's road and
  stays clear. Lantern strings cross the lane at four points, high above the cart; bunting runs along both fence lines.
  Bowling in the north plot, Sheaf Toss in the south plot. The red arch closes the view west.
- **Glasshouse Garden, the Pig Run (the gate 6.9 s, the stands about 9 s; the gate is 3.0 s from Patch 6's gate).** A small oval track with a low rail, a grassy
  island with four flags, a starting gate, and four hay-bale stands (red, blue, green, gold) outside the rail. In the
  garden's west half, clear of the weigh-in view. The gate opens properly (D5); the walk-through west hedge becomes solid.
- **Plots 7 and 8:** Aiden's choice (keep for patches, finished look; or Sheaf Toss and the Pig Run move in).

### 3.2 Pumpkin Bowling (headline)

| | |
|---|---|
| You see | Two plank lanes side by side between hay-bale gutters; ten gourd pins (cream, gold, green, orange) on a cream deck; a hay backstop; the arch beyond |
| Gesture | Drag back from the ball and let go: the dotted guide line shows where it will roll, the length of the pull sets the speed |
| Round | Three rolls, each at a fresh rack; about 30 s |
| Clear (punch) | 5 pins in a roll |
| Pennants | 6, 9 and 10 pins (a strike) |
| Your ball | Your best weighed pumpkin's variety and look (a Golden Jarrahdale ball), at one fixed size for everyone |
| Together | Two lanes; spectators clap; "Today's best here" on the booth sign |
| Fair play | The server decides which pins fall from the aim and speed by a fixed rule: the same roll knocks the same pins |

Feedback: drag shows the guide (no sound); release: BallRoll (wooden rumble, 3D, until the pins); impact: PinsTumble
(wooden clatter), PinBurst (≤ 20 gourd chips); a strike adds Record and Confetti (≤ 40); a gutter is a soft plop. The
pins counter on the panel counts up (count 0.6).

### 3.3 Sheaf Toss

| | |
|---|---|
| You see | Two tall posts with height marks every 2 ft, a red bar, a straw sack at your feet, the midway behind |
| Gesture | Hold the big button: a needle sweeps up a gauge (about 1.2 s up, then back); let go while it is in the green band. Over the bar, the bar rises 2 ft |
| Round | Three tries per height; about 40 s |
| Clear (punch) | Over 10 ft |
| Pennants | 16, 20 and 24 ft |
| Together | Everyone at the booth throws at the same height in turn ("Your turn" chime); the last one over takes "Today's best here" |
| Fair play | No wind, no luck; the green band is never narrower than a third of a second of needle travel |

Feedback: hold: ForkWhoosh building; release: the sack arcs (client), HayPuff where it lands; over: SackThump + Claps,
the bar rises (settle); miss: BarRattle (soft). Heights are shown in ft (a stud reads as a foot).

### 3.4 The Pig Run (shared moment)

| | |
|---|---|
| You see | Four piglets in bibs on the oval; four stands in the same colours; a caller's box |
| When | A 30-second run every 10 minutes, halfway between weigh-offs. The architect picks the minute clear of the cart's arrival, the weigh-off call and the fair evenings' start. The run's sign counts down ("Next run 2:10"); 30 s before, the caller's line: "The pigs are lining up!" |
| Gesture | Stand in a stand to join its colour (a ring of that colour under your feet). Tap Cheer when the ring closes on the cowbell beat (about one beat a second, a steady rhythm) |
| Effect | Your stand's on-beat cheers speed its piglet. Empty stands fill with fairgoers who cheer at a fixed, published pace |
| Clear (punch) | 6 beats in 10 on the beat |
| Pennants | 7, 8.5 and 9.5 in 10 |
| The winners | The winning stand's piglet does a victory hop; its cheerers get applause and the same small coin bonus |
| Fair play | You never pick a pig or bet on one; you are paid for your own beat. The on-beat window is generous for laggy phones |

Feedback: the beat: Cowbell (soft, 3D at the run); your tap: a short clap; the ring pulses (float at the beat's
period, under 6% scale); the stand meters on the panel move; finish: Claps + a friendly PigOink, confetti (≤ 40) over
the winning stand.

### 3.5 A's world life

- The Midway: lanterns glow (Neon), bunting sways (FairLife's existing BuntingLine rule), booth signs show the game's
  picture and "Today's best here: {name} · 9 pins" (fixed template, this server only).
- The Pig Run's caller: Fairgoer4 (who moves away from the Records Board anyway, D4) stands at the caller's box and
  cheers. No new NPC rigs.
- Sound: no new loop. The midway is heard through its games' one-shots; the stage crowd and the cart stay the two spots.

---

## 4. Direction B, "Country Games"

**Pitch.** You go out to the games, each where the world already invites it: a pumpkin regatta on a new pond, a pedal
tractor pull on the tractor field, and kites on the windmill hill.

### 4.1 The places

- **Glasshouse Garden, the Mill Pond (the gate 6.9 s, the dock about 9 s; the gate is 3.0 s from Patch 6's gate).** A pond of Terrain water (no parts) with six
  roped lanes, a dock on the west bank where boats start, a red-and-cream finish banner, hay benches on the north bank.
  The pond's corner inside the weigh-in view is flat water; boats (about 6 studs with a seated avatar) and the banner
  (7.5 studs) stay under 8. The gate opens properly (D5); the west hedge becomes solid.
- **The tractor field, the pull lanes (12 s; about 8 s from the Prize field's gate).** Three chalk lanes run toward the
  farmstead, three little red pedal tractors at the start hitched to sleds, distance boards, a bunting line at the full
  pull. The big tractor keeps its lap on the field's other half.
- **The windmill hill, Kite Hill (26 s).** Reached through the East stubble gate (D5 makes it open) and three short
  flights of wooden steps up the terraces, so no one needs to jump. A kite stand and a bench on the summit, a lookout
  back at the fair.
- **Market Lane, the Orchard (open, no game; 8.2 s).** Two rows of apple trees each side of the cart's road, two picnic
  blankets you can sit on, a duckling spot. The cart still drives through.
- **Plots 7 and 8:** Aiden's choice (keep, finished look; or the Tractor Pull and Kite Hill move in).

### 4.2 The Pumpkin Regatta (headline)

| | |
|---|---|
| You see | Your boat: a hollowed giant pumpkin in your heaviest weighed pumpkin's variety and look (a Golden Jarrahdale), you seated with a paddle; five more boats in roped lanes; the finish banner; the windmill ahead |
| Gathering | Step on the dock: the next race gathers for 10 s ("Next race 0:08 · 3 boats ready" above the dock). Players on the dock take lanes; the growers (Fern, Theo, Mabel) and two fairgoers fill empty lanes |
| Gesture | Tap Paddle as the ring meets the button (the ring closes over about 0.8 s). A good stroke surges the boat; too early is a weak stroke and restarts the ring, so mashing is slow; no tap lets the boat glide and slow |
| Round | A 45-second race |
| Clear (punch) | Finish |
| Pennants | Under 50, 44 and 40 s |
| Together | Up to six side by side; the bank's clap button; places 1-6 shown with times, never paid |
| Fair play | Lanes never touch; the boat's look never changes its speed; the growers' boats keep a fixed, published pace (one fast, one middle, one slow), so a good rhythm beats some of them alone |
| Server | Owns the race clock; judges each stroke by the interval since the last accepted stroke (latency-tolerant), so the client sends taps, never a position |

Feedback: start: WeighOffBell (the fair's bell) at the dock; each good stroke: PaddleSplash + WaterSplash (8-12) and a
small surge (pop on the boat); "Steady!" pops after three good strokes in a row; finish: Claps, Confetti (≤ 40) at the
banner, the time counts up on the result card (count).

### 4.3 Pedal Tractor Pull

| | |
|---|---|
| You see | A little red pedal tractor under you, the sled behind loaded with one, two or three of your pumpkins (their looks only), chalk lanes, distance boards, the barn and silo ahead |
| Gesture | Hold Pedal: the rev needle rises. Keep it in the green: the sled moves. In the red for half a second the wheels spin and the sled stops briefly; let go a moment to drop the needle. The green narrows as the load slides forward |
| Round | Three pulls (one, two, three pumpkins); about 30 s |
| Clear (punch) | A full pull with one pumpkin |
| Pennants | Full pulls with one, two and three pumpkins |
| Together | Three lanes side by side |
| Copy check | Holding a needle in a zone is close to Fisch's reel bar: the dial is a rev counter, the star is the sled crawling down a real lane, and the score is feet |
| Server | Decides the distance from the pedal down/up events by a fixed rule |

Feedback: PedalCreak (loop while pedalling, quiet), SledDust (reuse CartDust) behind the sled, the needle shakes in the
red (no flashing), WheelSpin (soft) on a stall; full pull: Ribbon, a little confetti at the line; distance counts on the
panel.

### 4.4 Kite Hill

| | |
|---|---|
| You see | Your kite high over the hill, the windmill's sails beside you, other players' kites in the same sky |
| Gesture | Slide your thumb up and down the track on the right; the kite follows. Keep it in the green lift band: it climbs; outside it sinks. Before each gust the sails spin up and a whoosh sounds; two seconds later the band rises: ride it up |
| Round | 45 s; the height at the end is the score |
| Clear (punch) | 100 ft |
| Pennants | 200, 300 and 400 ft |
| Kites | Plain orange for everyone; Frosted, Golden, Moonlit when that look is in your Index; Jack-o'-Lantern with the Jack look. Picked at the kite stand (pick from a list) |
| Fair play | The gust pattern for a round is published and the same for everyone; no random wind |
| Seen from afar | Kites over the hill are visible from the east fields and sit in the weigh-in shot's far backdrop, like the balloon |

Feedback: KiteFlutter (soft loop), CountryCreak louder as the sails speed up, CountryGust on each gust, GustStreaks
near the kite during a gust (≤ 6/s), the height counts on the panel; a pennant: Ribbon.

### 4.5 B's world life

- The growers race in the regatta as simple voxel paddlers in their shirt colours (client-local); their R15 rigs stay
  at the stage.
- The windmill's sails speed up before gusts while someone flies (CountryMover Sails gets a speed attribute).
- The big tractor keeps lapping; the pedal tractors wait at the start line.
- Sound: no new loop beyond the games' own short loops during a round; the stage crowd and the cart stay the two spots.

---

## 5. Renewed spots (both directions)

| Prop | Now | Cost |
|---|---|---|
| Cows | Tap: the cow turns to you, moos softly, nods | a licensed moo take (CountryMoo row), prompts on the existing cows |
| The duck pond | The ducklings' home; tap the water and the ducks scatter and regroup | a nest box (about 2 parts) |
| Picnic blankets | Sit, two to a blanket; a duckling some days | Seat parts |
| Hay stacks and benches | Sit on the green's stacks, the field's benches, every new game bench | Seat parts |
| Scarecrows | Tip their hats as you pass; the four headless ones get heads (D10) | client motion; rebuilt sector unions |
| Tractor and trailer | Hop on the trailer for a lap of the field | a Seat on the trailer |
| The windmill | A bench and a lookout on the summit; Kite Hill in B; a duckling some days | about 1 part (A); B's set |
| Barn, silo, farmhouse | Duckling spots; the silo ladder stays scenery (a 26-stud climb is a fall waiting to happen) | none |
| The East stubble gate | Opens (D5): the short way to the windmill hill | a property row |
| The balloon | Stays in the sky. Not every prop needs a job | none |
| The road west | Ends at a farm gate, not an invisible wall (D8) | 4-8 parts |

Tap reactions answer once per few seconds per prop (no spam), use the existing prompt style, and never reward
anything: they are life, not a game.

---

## 6. The first 10 minutes of a returning player (day 4)

Both: arrive, welcome-back floats, the gift, weigh the overnight giant (it enters the round), guess the mystery pumpkin
on the way to the stage, the weigh-off at about 1:30 (a rosette and the guess reveal: punch 1), tend the Prize Pumpkin.

- **A:** the Midway at about 3:00 (Bowling, featured: punches 2 and 3), Sheaf Toss at 4:00 (full card, the seed),
  a duckling at 4:30, home to plant at 5:00, the Pig Run at 6:30, the come-back beat at 10:00.
- **B:** the Tractor Pull from the Prize field at about 2:40 (punch 2), home at 3:40, the Regatta at 4:30 (featured:
  full card), ducklings home through Golden Hour by 7:30, Kite Hill as the long walk at 10:00.

The board draws both as timelines. The design point: games sit in the waits (the water cooldown, the 10-minute
weigh-off rhythm, the 3-hour tend gap) and never pull a player away for long from a ripe giant: the ripe beacon (S3)
keeps calling them back.

---

## 7. Sound kit

One family of soft, warm sounds (wood, bells, plucks, cloth). Every key is a `Balance.Audio` row; ids only from Roblox's
licensed library, picked and verified by the Game Master (PreloadAsync Success); a key with no good take is left out and
its moment plays silent rather than with id 0. UI sounds under 0.6 s. Loops play only during a round, 3D at the game,
quiet (volume 0.15-0.25). No slot-machine or casino sounds, nothing ticking under a purchase.

**New keys (proposal):**

| Key | Use | Character | Direction |
|---|---|---|---|
| PunchClack | a hole punched in the card | a ticket punch, dry, 0.3 s | both |
| PennantFlap | a pennant won | a cloth flick and one small bell, 0.5 s | both |
| GameStart | a round starts | a soft wooden knock, 0.3 s | both |
| DucklingPeep | a duckling calls or joins | a tiny peep, 3D, 40-stud roll-off | both |
| CowMoo | a tapped cow (the missing CountryMoo row) | soft, never a bellow | both |
| BallRoll | the bowling pumpkin rolling | a wooden rumble loop, 3D, ≤ 2.5 s | A |
| PinsTumble | pins falling | a wooden clatter, 0.8 s | A |
| ForkWhoosh | the pitchfork swing | an airy whoosh, 0.4 s | A |
| SackThump | the sack landing over the bar | a soft straw thump, 0.4 s | A |
| BarRattle | a miss touching the bar | a light wooden rattle, 0.4 s | A |
| Cowbell | the pig run's beat | a soft cowbell or woodblock, 0.15 s | A |
| PigOink | the winning piglet | one friendly oink, 0.4 s | A |
| PaddleSplash | a good stroke | a small splash, 0.4 s | B |
| PedalCreak | pedalling | a light squeak loop | B |
| WheelSpin | wheels slipping | a soft scrub, 0.5 s | B |
| KiteFlutter | a kite in the wind | a cloth flutter loop, quiet | B |

**Reused:** UiTap, UiOpen, UiClose, GoalDone, Claim, Coins, Claps, Ribbon, Record, Sparkle, Buy, WeighTick, the
weigh-off bell, CountryGust, CountryCreak, CountryQuack, Water.

---

## 8. VFX kit

Pooled emitters fired with `:Emit`, at most 40 per burst, continuous rates within the phone budget (60/s in all).

| Key | Use | Notes |
|---|---|---|
| PinBurst (new) | pins knocked | ≤ 20 small gourd-coloured chips |
| HayPuff (new) | the sack landing | ≤ 16 straw bits |
| GustStreaks (new) | a gust at Kite Hill | white streaks near the kite, ≤ 6/s during a gust only |
| DuckHop (new) | a duckling joining | ≤ 6 dust puffs |
| CheerPuff (new) | a spectator's clap | ≤ 12 confetti |
| Confetti | strike, finish, full card, winning stand | existing, ≤ 40 |
| WaterSplash | each good stroke, ducklings home | existing, 8-12 |
| PondRipple | ducklings in the water | existing |
| CartDust | the sled, the piglets | existing |
| Sparkle / GoldSparkle | the full card glow | existing |

The card's punch crumbs are a GUI sprite, not particles.

---

## 9. Motion tokens

Shipped tokens only: **pop** 0.18 s Back Out (a hole punched, a button in, a duckling joining, a strike), **settle**
0.35 s Quad Out (panels and the card in, the bar rising, a pennant dropping), **leave** 0.2 s Quad In (the HUD out at a
round's start, the card out), **count** 0.6-1.2 s Quad Out (pins, feet, seconds, the guessed weight, the chip's bar),
**float** 2-3 s Sine InOut looping (the beat ring's pulse at the beat period under 6% scale, a kite's idle bob, the
ducklings' waddle), **ease-cam** 0.6 s Sine InOut (into and out of every game's camera). Nothing flashes faster than
three times a second; the tractor needle's shake is a small sway, not a flash.

---

## 10. Fixes in both (what the player notices)

| Piece | What the player notices |
|---|---|
| D1 tree belts (#54) | Working a back-row plot, the camera no longer sits inside orange leaves (every second belt tree goes: 20 parts back) |
| D2 doubled voxel cells | No shimmering saw-tooth seams on barn corners, poplar canopy bases, the arch, the farmhouse, the tractor, the pony, the scarecrows |
| D3 road copse | A clean poplar avenue to the arch; no trunk on the south walk |
| D4 Fairgoer4 and the growers (#54) | The Records Board reads in full; the growers stand a little apart (trail lanes re-checked) |
| D5 sealed gate openings (#56) | Opened gates let you through (Precise collision as recorded rows), the East stubble gate first |
| D6 closed places | Opened, given a game, or properly closed (Plots 7-8 by Aiden's choice) |
| D7 decor collision | In the fair, a hay bale behaves the same everywhere (stand, sit); countryside scenery stays walk-through, stated in B5 |
| D8 invisible walls | The road ends at a farm gate and the hills at a hedge |
| D9 climbable hills | Kept: the summit becomes a place, with steps |
| D10 headless scarecrows | Heads back, no floating hats |
| D11 spawn pad and hedge strips (#54) | A pumpkin mark on the pad; hedge strips stay as decided (decision 58) unless Aiden asks |
| #48 small sign words | Bigger signpost words; new finger boards with pictures to the games |
| #52 cart and corn | The corn stalks and pumpkin row step back from the cart's turn |

---

## 11. Data the experience needs (player terms; the schema is the architect's, one additive v3 to v4 migration)

Today's card (its day, the games punched, the prize claimed); per game: the best mark and the pennants won; today's
guess and its result; ducklings today (found, home) and the days with all five home; the duckling keepsake; kite looks
are read from the Index, not stored. No streak counter.

---

## 12. Scope order (the architect may cut from the bottom)

- **Both, MUST:** the Fair Card (chip, panel, punch, full card), pennants on the gate, Guess the Weight, Lost Ducklings,
  every fix in section 10, the renewed spots' seats and tap reactions.
- **A, MUST:** the Midway dressing, Pumpkin Bowling, Sheaf Toss. **SHOULD:** the Pig Run (the card still fills from
  four games without it).
- **B, MUST:** the Mill Pond and the Regatta. **SHOULD, in order:** the Tractor Pull, then Kite Hill with its steps.
  The Orchard is cheap dressing; it can ship with the fixes.
- The featured-game double punch and the duckling keepsake are SHOULD in both.

## 13. Budget notes for the architect (estimates)

- Static parts: A about +27, B about +32 on top of today's 824 (835 at worst), after the fixes return about 17 (D1 −20,
  D3 −4, D8 +6, D11 +1). Both stay under the 880 cap; the hard limit is 1,200.
- Client-local parts: pins (20 while bowling), ducklings (up to 5 per player seen), race boats and paddlers (up to 12
  during a race), kites. B's race needs the client-local cap raised for the race's duration or boats built as single
  unions; the architect sets the line.
- Server load: the regatta and the pig run publish progress about 5 times a second during a run; nothing per frame on
  the server.

## 14. Open questions

For Aiden (the board's four choices):
1. Direction A "The Midway" or B "Country Games" (recommended: B).
2. Plots 7 and 8: keep for patches 7-8 (recommended) or use them for games now.
3. The ad's lead game: the Regatta (with B, recommended), Bowling (with A), or Lost Ducklings (both).
4. Competition: personal bests and "Today's best here" (recommended), or also a weekly global top 10 for the featured
   game.

For the architect:
- The drop's date (the brief aims at Fri 6 Nov, with week 3).
- The full-card prize rotation, the pennant coins, the guess range, the race and pull constants, against the Balance.
- The Pig Run's minute (A), clear of the cart, the weigh-off call and the fair evenings' start.
- The input map for desktop and gamepad.
- Whether found-but-not-home ducklings persist across a rejoin (proposal: they wait by your patch gate).
