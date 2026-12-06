# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 5 "The fair's games", the blueprint | Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405); no Studio call made | Report path: T-Interactive/games/giant-pumpkin/reports/v2/126-roblox-architect-drop5.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (Game Master decisions 1-25) on -drop3, -drop2, architecture-v2.md and architecture.md; mirror src-mirror/ (47 scripts, schema v3) | Task: Drop 5's drop document, a feature drop on the running game, in drop 4's shape and depth. It builds direction B "Country Games" as Aiden picked it on the board ("1 b / 2 keep them for patches / 3 The pumpkin Regatta / 4 Personal bests"). It is built after Drop 4 is live.
Task type: C-HYBRID | Genre: a cozy county-fair farming game (grow giant pumpkins, weigh them on the fair stage for coins and ribbons, the weigh-off every 10 minutes, the Prize Pumpkin Season Fri 23 Oct to Mon 30 Nov 2026)
Feature: The fair's games (Drop 5, direction B "Country Games")
Kits: T-Interactive/kits/README.md | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: online (web search 2026-10-15 for each headline game; rowatcher.com/charts live chart; rblxdb.com returned HTTP 429), on top of the Drop 1-4 checks
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 867 (hard limit 1200; actual before this cycle 824)

## How to read this document

- **Format.** This is a drop document, like Drop 4's. It becomes `architecture-v2-drop5.md` and wins wherever it disagrees with drop4, drop3, drop2, v2 or v1. Anything not named here is unchanged.
- **The type is C-HYBRID.** The drop adds games to the running loop and changes the world in place. It opens no new progression tier.
- **Aiden's picks (2026-10-16), applied everywhere:**
  1. Direction B, "Country Games".
  2. Plots 7 and 8 stay the reserve for patches 7-8. They get a full fence and a closed gate, with a hay wagon inside.
  3. The Pumpkin Regatta leads the ad.
  4. Personal bests only: three pennants per game, plus "Today's best here" on each game's sign for that server. There is no global board for the games.
- **Inputs resolved:**
  - the experience spec (report 124) is the main input;
  - the board's issues #1-#9 (report 123) are answered in "Board issues resolved";
  - the world audit (report 120) is answered by the fixes table W1-W15;
  - the research memo (report 121) set the gambling line, the caps and the controls.
- **Numbers marked "proposal" in the spec are set here against the shipped Balance.** Proposals Aiden may change, none of them a gate, are listed near the end.

| Brief or task ask | Section |
|---|---|
| The games: place, controls, server validation, rewards, caps, feedback | A3-A8, A13, Data Flow |
| The Fair Card, pennants, personal bests, "Today's best here" | A1, A2 |
| Rewards below growing, daily caps, nothing bought enters a game | Economy |
| The season: a featured game each week, the finale pause | A9 |
| Fix every broken piece: D1-D11, #48, #52, #54, #56 | World Layout, the fixes table W1-W15 |
| Schema v3 → v4, one additive migration, with drills | Player Data |
| Part budget lines with reasons, what the fixes give back | Part Budget |
| Release date and build order | Timeline and Build Order |
| Originality of each headline game | Originality Check |
| Board issues #1-#9 | Board issues resolved |

## Core Concept

Drop 5 turns the fair's quiet corners into five free games you walk out to, each placed where the world already invites it. A daily card ties them together.

| Game | Where | What you do |
|---|---|---|
| **The Pumpkin Regatta** (headline and ad) | the Mill Pond, a new Terrain pond in the Glasshouse Garden | Paddle a hollowed giant pumpkin, in your heaviest crop's colours, down a roped lane against the fair's growers and other players |
| **The Tractor Pull** | the tractor field | Feather a pedal tractor's rev needle to drag a sled of your pumpkins 50 ft down a chalk lane |
| **Kite Hill** | the windmill summit | Climb three flights of steps, then fly a kite on the fair's published wind |
| **Guess the Weight** | a show cart at the Prize Pumpkin Field's entrance | One guess a day at a mystery pumpkin, revealed at the next weigh-off |
| **Lost Ducklings** | across the map | Five ducklings hide each day; find them and lead the parade home to their mother at the farm pond |

- **The Fair Card.** Each game's first clear of the UTC day punches one hole. Four holes pay the day's printed prize, a seed or coins. Each game has three pennants for your own marks; they hang on your gate rail. Each game's sign shows "Today's best here" for this server only.
- **The world.**
  - Ten silent props answer back.
  - Market Lane opens as an orchard.
  - Plots 7-8 get a full fence and a closed gate.
  - Every audit defect is fixed.

**The genre lens.** The loop is unchanged: grow, weigh, sell or keep, the weigh-off and the Prize season.
- The games sit in the waits: the watering cooldown, the 10-minute weigh-off rhythm and the 3-hour gap between tends.
- They use what the loop produces without spending it. Your crops' looks dress your boat, sled and kite, and a pumpkin's weight is the thing you guess.
- **Growing never stops while you play.**

## Originality Check

Live chart, 2026-10-15 (rowatcher): Steal An Egg about 993K, Brookhaven 346K, Adopt Me! 262K (Halloween), Murder Mystery 2 204K, Fish It! 67K, Fisch 60K. Grow a Garden 2 is out of the top 20. Each headline game was searched as "roblox <game>"; none returned a Roblox copy.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Fisch (about 60K live) | Fishing. Its reel minigame: hold to keep a white bar on a moving line until a progress bar fills; rarity drops | Tractor Pull: a rev dial, not a bar chasing a target. You feather a needle inside a green band that narrows as the load slides forward; the sled crawls down a real 50-ft lane; the score is feet over three loads; no catch and no rarity | no fish or reel words; "Tractor Pull" lives only inside our game and update notes | three chalk lanes on the farm's tractor field, not a boat at sea |
| Fish It! (about 67K live) | A cast with a luck meter ("perfect" means a better fish), then rapid clicking to reel | No luck meter anywhere: rewards never depend on chance. No rapid tapping: in the Regatta a mash makes a splash and no headway | — | — |
| Adopt Me! Halloween 2026 (about 262K) | Minigames for Candy Corn: Hauntlet (choose doors, every 20 min), Tile Hop, Sleep or Treat, in a minigame hub | Skill-only games; the daily prize is printed and the same for everyone; no door-choosing chance; no event currency; no hub | "Fair Card", never "candy", "arcade" or "event tickets" | games are places out in the farm (pond, field, hill), with no portal or lobby |
| Kite Combat 🪁 (Party & Casual, about 8.6M favourites) | PvP kite fighting: cut other players' lines | Kite Hill: climb a lift band on a published, periodic wind, side by side; no cutting and no PvP; a 45-s height score | "Kite Hill"; no "battle" or "combat" | a windmill summit on a farm |
| Find the Ducks; Bloxburg Duck Hunt; Duck Escape [Horror] | Find hidden ducks for a collection count, or escape a killer duck | Five a day; each found duckling follows you in a parade home to its mother; cosy, no horror; part of the daily card | "Lost Ducklings", not "Find the Ducks" | 16 spots across an existing farm, not themed worlds |
| Roblox boat-race maps (hovercraft, six maps, boosts) | Steer a fast boat round a course | A paddle-rhythm race in pumpkin boats in roped lanes; the growers keep fixed published paces; no boosts, no collisions | "Pumpkin Regatta" (a real fair event since 1999) | one pond in the fair's garden |
| Guess My Weight (Ember Engine, about 259K visits; mechanics unpublished) | unknown | Estimate a pumpkin's weight from its size beside giants of known weight; one guess a day; revealed at the weigh-off | "Guess the Weight" names a booth inside our game, not an experience title | a show cart at the Prize Pumpkin Field |

Verdict: PASS.
- No chart game has a paddle-rhythm pumpkin regatta, a pedal tractor pull, a kite altitude game, a daily guess-the-weight or ducklings that follow you home.
- Two mechanics come near chart games: the pull's needle (near Fisch's reel bar) and minigames for a reward (near Adopt Me's). Both differ in input, presentation and reward: fixed, printed and decided by skill alone.
- The title and metadata are unchanged, and the games are places in our own farm, not a lobby.

## Content Label

Minimal, unchanged. What we will not put in:
- **A gambling look.** No wheels, reels, scratch cards, "prize booths", odds or "closest wins".
  - The card is a punch card with its prize printed before play, the same for everyone that day, on a published rotation.
  - Guess the Weight pays every guess inside a band.
  - Regatta places are shown, never paid.
  - Nobody bets on or picks a boat, a duck or a racer.
- **Fear.** Ducklings are cute; there is no chase, no darkness and nothing like Duck Escape.
- **Violence.** Lanes never touch, boats and kites never collide, and kites cannot cut.
- **Romance and crude humour.** None; the research memo's seed-spitting is left out.
- **Free text or drawing.** Kite looks are picked from a list. Names show only inside fixed templates ("Today's best here: {DisplayName} · 41.2 s"), as the Records Board does.
- **Rewarded media feeds.** None.
- **Store words.** The ad and the update notes never call the fair a "hangout" (the Kids and Select catalog trap).

PolicyService descriptors Aiden declares: **none** (unchanged). No game costs anything, nothing random is sold, and nothing is traded. Drop 4's standing questionnaire question (looks on coin-bought seeds) is unchanged by this drop and is not raised again.

## Kit Composition

Base: none (the petsim kit does not fit). Hazards still honoured:
- one ProcessReceipt, untouched;
- no custom chat;
- audio only from verified licensed takes in `content/assets.json`;
- the store `GiantPumpkinPlayer_v1` is never renamed;
- clients only prompt purchases.

## Retention Design

- **First 60 s (bounce).** Unchanged from Drops 3-4: arrive in your patch, plot 1 glows, the host waves, and you plant, water and weigh by 45-60 s. Nothing of Drop 5 is on the HUD before the card's introduction (A1); the world (the pond, kites over the hill) may already show.
- **Visible progress every 30 s.** Drops 1-4's ticks, plus:
  - the card's holes;
  - the regatta's standings bar and the dock's "Next race 0:08 · 3 boats ready";
  - a kite's height;
  - a duckling's peep;
  - pennants appearing on gate rails as players pass.
- **D1 return reason.** All five refresh at 00:00 UTC:
  - a new card with a new printed prize ("New card in 9 h", hours only);
  - five new duckling spots;
  - a new mystery pumpkin;
  - the next prize in the rotation, shown a day ahead in the card panel;
  - the featured game of the week (Friday 16:00 UTC).
  These sit on top of Drop 4's tends, gift and races.
- **Weekly live-ops slot.** Friday 16:00 UTC: the featured game turns, by config, with the season's week (A9). Saturday 16:00 UTC stays the slot for any republished change.

## Economy: the games against growing

The games pay **in the loop's own currency, capped per day, and never instead of growing**: pumpkins keep growing during every round.

| Reward | Amount | Cap | Against growing |
|---|---|---|---|
| A punch | none (a hole) | one per game per UTC day | — |
| The full card (four holes) | The day's printed prize from a 6-row rotation: 2 Lumina seeds (1,500 coins at the stall), 2,000 coins, 1 Jarrahdale (3,000), 1 seed of this week's fall race variety (500-4,000; outside the season 2 Lumina), 3 Lumina (2,250), 2,500 coins. Average about 2,250, at most 4,000 | once per UTC day | A full card takes about 10-15 minutes of play. A day-3 player with three plots of Jarrahdale earns about 600 coins a minute (a 300-lb Jarrahdale sells for 6,000), so about 7,000 in that time. A first-hour player with two plots of Lumina earns about 200 a minute (about 2,400). The card's average sits at or below either. |
| Pennants | ★ 100, ★★ 250, ★★★ 500 coins | once ever each: 5 games × 850 = 4,250 coins once | the same scale as the first ribbon rungs ("a ribbon pays its weight": Green 100, Red 250, Blue 500) |
| The duckling keepsake | a duckling at your patch (cosmetic) | once, after 7 days with all five home | — |
| Regatta places, "Today's best here", a duck parade, a cheer | nothing | — | — |

- **Nothing a purchase speeds up enters a game.**
  - Boat, sled and kite looks are cosmetic. Every look has the same speed, pull and lift, and no look is sold.
  - No game reads a pass, a product or a boost.
  - No game adds Prize Pumpkin lbs or touches the weekly race.
- **The seasonal prize row ties the card to the race.** On a "race" day the card pays a seed of this week's race variety, so a newcomer can enter the race without spending.
- **Analytics economy.** Card prizes are Gameplay Sources with SKU `FairCard_<prizeId>` (6). Pennants are `Pennant_<gameId>` (5). That makes 72 of the 100 SKUs.

## Core Loop

- **Unchanged:** buy, plant, grow, water, weigh (sell, ribbons, Index, weigh-off), spend; and the Prize loop and the weekly race.
- **Added, each step server-checked:**
  1. **Walk to a game.** The bubble shows its picture and today's line ("Today: a punch", "Punched today · best 41.2 s").
  2. **Tap Start.** The server checks rate, type, range, PatchIndex, canWrite, not paused, not in a round, reach to the game's start, and the game's own state.
  3. **Play one gesture.** The client sends only intents (a stroke, a pedal state, a slider notch, a guess notch). The server's simulation decides the mark.
  4. **The result card.** The server's one update records the punch, any pennant, the best and, on the fourth hole, the prize.
  5. **Back to the patch.**
- **Feelings:** a quick skill hit in the waits, a hole punched, a pennant on your gate, and a card that says what to do next.

## A. Experience

### A1. The Fair Card

**What it is.** A daily punch card with four pumpkin-shaped holes and the day's prize printed on it.
- Each game's first clear of the UTC day punches one hole.
- The featured game's punch counts twice (`FairCard.FeaturedPunches` 2), so three games can fill a card.
- Any four holes pay the prize, granted in the same server update as the fourth punch.
- A new card starts at 00:00 UTC (the season clock: `SeasonService.now()`, offset 0 live). There are no streaks; a missed day costs nothing.

**The introduction (client, once per session until the first punch):**
- **Conditions:**
  - `CardIntroDay` is 0;
  - TutorialStep ≥ 6;
  - either the season is Open and PrizeTendDays ≥ 1, or the season is not Open and PumpkinsSold ≥ `FairCard.IntroMinPumpkinsSold` (3);
  - no moment or panel is open, idle `FairCard.IntroIdleSeconds` (3);
  - within 40 studs of the own ArrivalPoint.
- **What happens:**
  - the host greets at the gate's HostMark (`FairLife.greetAt(HostMark, "HostFairGames")`: "The fair's games are open! Fill your Fair Card for a prize.");
  - the chip shows the card for `FairCard.IntroSpotlightSeconds` (60, A12).
- **A player who finds a game first** (an ad player who came for the regatta) gets the card introduced by the first punch itself: the punch moment says "Your Fair Card! 1 of 4". `CardIntroDay` is set in that punch's update.

**Where it shows:**
- **The goal chip (A12).** The card picture, "Fair Card · 2 of 4", a deep red bar. A tap opens the card panel.
- **The card panel** (`CardGui.Panel`, a real panel; ClientState panel name "Card"):
  - the four holes; a punched hole shows that game's picture;
  - the prize with its portrait, and tomorrow's prize in small type;
  - "New card in 9 h";
  - five game tiles, each with: a tick or "›"; the best mark; three pennant slots; a "×2" badge on the featured game; the duck tile's count and the areas still hiding a duckling (fair, farm, fields, hill);
  - a **Show me** button that draws the existing sparkle trail to that game's sign. For ducks it leads home to the nest box: there is no trail to a duckling, because finding is the game.
- **The satchel's Ribbons tab** carries a compact copy at its top (holes, prize, Open card), with no countdown there. No seventh satchel tab.

**The punch moment (1.6 s, client):**
1. The card slides in at the top left (settle 0.35).
2. The new hole pops at 0.35 s (pop 0.18) with PunchClack and paper crumbs (a GUI sprite).
3. It holds 0.9 s, then slides away (leave 0.2).
4. The chip's bar counts up (count 0.6).

**The full card:**
- after the punch, the card glows (Sparkle) and the prize portrait flies into the bag (seeds) or the purse (coins);
- GoalDone then Claim;
- the chip's done line "Full card! +3 Lumina seeds" for 2 s (A12), then a re-pick. There is no FairCard goal until tomorrow.

### A2. Pennants, personal bests and "Today's best here"

- **Pennants.** Three per game, for your own marks: a small triangle flag in the game's colour with one, two or three cream stars. Pennants are not ribbons or rosettes; fresh eyes already confused those two.
  - Each pays its coins once ever (Economy).
  - Shown in the result card, the card panel and on the game's sign (the marks), and **on your gate rail**: one pennant per game on the RibbonRail faces' new `Pennants` row, showing the best tier won. Anyone walking past sees it. It costs no parts.
- **Bests.** The profile keeps each game's best mark (Player Data).
- **"Today's best here".** Each sign's TodayLabel shows the best mark set **on this server today**: "Today's best here: Sunny · 41.2 s", or "No one yet today".
  - It is kept in server memory, forgotten at 00:00 UTC and at a restart, never saved, and pays nothing.

| Game (colour) | Clear: the punch | ★ / ★★ / ★★★ | Best kept | Sign's mark |
|---|---|---|---|---|
| Guess the Weight (gold #e0b23a) | within 20% ("Near enough") | within 10% ("Close") / 5% ("Very close") / 2% ("Spot on!") | the fewest lbs off | "4 lbs off" |
| Lost Ducklings (duckling yellow #f5d547) | all five home today | all five home on 1 / 3 / 7 days | the days with all five home | — (the nest sign shows today's count) |
| Pumpkin Regatta (pond teal #2aa89c) | finish | under 50 s / 44 s / 40 s | the fastest time | "41.2 s" |
| Tractor Pull (fair red #d0453a) | a full pull with one pumpkin | full pulls with one / two / three pumpkins | the most feet in a round (0-150) | "128 ft" |
| Kite Hill (sky blue #6fb7e6) | 100 ft | 200 / 300 / 400 ft | the highest height | "312 ft" |

### A3. Game mode (every round starts and ends the same way)

| t (s) | Beat | Sound | Motion |
|---|---|---|---|
| — | Within 12 studs of a game's start, the ActionBubble opens in mode **Game**: the game's picture, its name and today's line ("Today: a punch", "Punched today · best 41.2 s", "Next race in 0:32", "After the Grand Weigh-Off") | — | pop |
| 0.0 | One tap or E starts (`Fair_Start`). Once the server's `FairRound` turns to the game (within 2 s): the controls pause (PlayerModule controls off, so the thumbstick and the jump button hide); `ClientState.beginMoment("FairRound")` (the moment lock) | UiTap, then GameStart | — |
| 0.0-0.6 | The camera eases to the game's camera. The chip, the round marker and the event chip step aside (`Hud.stepAside`; FairEvents already steps aside in moments). **The purse stays**, so pennant coins can land in it | — | ease-cam 0.6; leave 0.2 |
| 0.35 | The game's panel settles at the top centre under the 58 px band. The big button (about 118 px) pops in where the jump button was. Leave (×) shows at the top right | — | settle 0.35; pop 0.18 |
| during | One gesture per game (A4-A8); each action answers with a sound, a motion and a number | per game | per game |
| end | The result card at the centre: the mark, "Best today", any pennant (it drops in and its star pops), the punch line on a first clear, a place (regatta); Again and Done, both 44 px or more | Ribbon on a pennant, GoalDone on a clear | settle 0.35 |
| Done + 0.6 | The camera eases back; controls, chip and marker return; `endMoment` | UiClose | ease-cam 0.6; settle 0.35 |

- **Leave (×)** ends the round at once (`Fair_Leave`) with no result and no penalty.
- **The moment lock holds for the whole round:** no gift pop-up, come-back beat, notice card or host greeting starts. A weigh-off result card already waits for `ClientState.busy()`, so it shows after Done; it never drops for a round. The ripe beacon (Drop 4 S3) still shows.
- **The character in the regatta and the pull** rides the boat or the tractor: the owning client pins its own character each render step (`Humanoid.Sit` true, the HumanoidRootPart's CFrame set to the seat pose, zero velocity). Others see it through normal character replication and draw that player's boat under the character. At the round's end the client releases the character on the game's exit mark; a server `PivotTo` to the exit mark backs this up if the character is still more than 20 studs off the exit after Done.
- **Input map:**

  | Action | Touch | Keyboard and mouse | Gamepad |
  |---|---|---|---|
  | Tap (regatta stroke) | the big button | Space, or a click | ButtonA |
  | Hold (pull pedal) | hold the big button | hold Space or the mouse | hold ButtonA |
  | Kite slider | drag the right-side slider (inset 40 px from the edge) | W/S or Up/Down move the thumb a notch every 0.08 s; drag with the mouse | the right stick's Y |
  | Guess | drag the brass weight; −10 / +10 buttons; Guess | A/D or Left/Right ±10 lbs; Enter guesses | the left stick's X moves the weight; ButtonA guesses |
  | Leave | × | Backspace, or ×; never Escape (Roblox's menu) | ButtonB |

  ContextActionService binds at high priority during a round, so Space never jumps.
- **Timing windows are at least a third of a second wide**, and nothing needs rapid tapping, moving and aiming at once, a pinch or a swipe from a screen edge.

### A4. The Pumpkin Regatta (headline; the Mill Pond)

| | |
|---|---|
| You see | Your boat: a hollowed giant pumpkin (9 studs across) in your heaviest weighed pumpkin's variety and look (`HeaviestCrop`, `HeaviestMutation`), you seated with a paddle. Up to five more boats sit in roped lanes 10 studs apart; the finish banner is ahead and the windmill beyond |
| Gathering | Tapping Race on the dock starts the next race gathering (`RaceState` "Gathering"). It closes after `Regatta.GatherSeconds` (8), or as soon as every player within `Regatta.GatherNearStuds` (30) of the dock has a lane, but never sooner than the 3-s countdown. So a lone player waits about 3 s. Lanes fill in the order 3, 4, 2, 5, 1, 6. Empty lanes take the fair's racers in Content order: Mabel, Theo, Rosie, Fern, Bert |
| Gesture | Tap Paddle as the ring meets the button. The ring closes over `Regatta.RingSeconds` (0.8) after each stroke and turns green at 0.70 s |
| Round | About 38-50 s for a steady paddler. The race ends when every player has finished, or at `Regatta.RaceMaxSeconds` (150), so a slow, steady child still finishes |
| Clear (the punch) | Finish |
| Pennants | Under 50, 44 and 40 s |
| Together | Up to six side by side; places 1-6 with times on the result card (never paid); spectators on the bank can tap **Cheer** (S4) |
| Fair play | Lanes never touch, and a boat's look never changes its speed. The racers keep fixed, published paces, shown on the sign: Mabel 39 s, Theo 43.5 s, Rosie 46 s, Fern 49 s, Bert 53 s. A good rhythm beats some of them alone |

- **The server's judge (RegattaService, `FairRules.strokeQuality`).**
  - The judge measures **the interval Δ between a stroke's arrival and the last accepted stroke's arrival**:

    | Δ | Stroke | Quality |
    |---|---|---|
    | under 0.45 s | splash: no headway; the ring restarts, so mashing goes nowhere | 0 |
    | 0.45 to under 0.70 s | rushed | 0.6 |
    | 0.70 to 0.95 s | good stroke | 1.0 |
    | over 0.95 s | late (you glided) | 0.8 |

  - The first stroke after GO is a good stroke.
  - Each stroke moves the boat `quality × Regatta.StrokeStuds` (1.28) over `StrokeGlideSeconds` (0.6) on a Quad Out curve.
  - The course is `Regatta.CourseStuds` (60). The server finds the exact finish crossing and records it in deciseconds.
  - A constant latency cancels out of every Δ. Phone jitter of ±50 ms sits well inside the 0.25-s good window (board #2).
- **What the numbers give:**

  | Paddling | Finish time |
  |---|---|
  | Good strokes on the beat (Δ 0.80) | 37.7 s |
  | Good strokes at Δ 0.85 | 40.0 s (the ★★★ edge) |
  | Good strokes at Δ 0.95 | 44.6 s |
  | Rushed, every 0.6 s | 47.7 s |
  | Late, every 1.2 s | 70.5 s |
  | Late, every 2 s | 117 s |
  | Mashing | never |

- **The racers' boats** follow `FairRules.racerProgress(pace, elapsed)` (an eased constant speed), a pure function of `RaceStartsAt`, so every client draws them with no traffic.
- **Feedback:**
  - GO: the weigh-off bell at the dock.
  - Each good stroke: PaddleSplash, WaterSplash (8-12) and a small surge (pop on the boat).
  - "Steady!" pops after `SteadyStrokes` (3) good strokes in a row (cosmetic).
  - A splash: a soft plop and the ring's red flash (a colour change, not a flicker).
  - The finish: Claps and Confetti (40 or fewer) at the banner; the time counts up on the result card.

### A5. The Tractor Pull (S1; the tractor field)

| | |
|---|---|
| You see | You sit on a little red pedal tractor; a sled behind you carries one, two or three of your pumpkins (looks only: your heaviest crop, then the crops growing in your slots). Chalk lanes, distance boards every 10 ft, the barn and silo ahead |
| Gesture | Hold Pedal: the rev needle rises (fast to 0.40, then slowly). Keep it in the green and the sled moves. Below the green it crawls at 25%. In the red (0.85 and up) for 0.5 s the wheels spin: the sled stops for 1 s and the needle drops to 0.50. Let go and the needle falls |
| Round | Three pulls (1, 2, 3 pumpkins), each up to `Pull.PullSeconds` (14) or a full pull (50 ft), with 1.5 s between; about 30-40 s |
| Clear (the punch) | A full pull with one pumpkin |
| Pennants | Full pulls with one, two and three pumpkins |
| Together | Three lanes side by side |
| Copy check | Holding a needle in a zone is near Fisch's reel bar. Here it is a rev dial, the reward is the sled crawling down a real lane, and the score is feet |

- **The server's simulation (TractorPullService, `FairRules.pullStep`).**
  - **The pedal.** It is a state, held or not, stamped at arrival. The needle moves by fixed rates: `NeedleRiseFast` 0.8/s below `NeedleKnee` 0.40, `NeedleRiseSlow` 0.22/s above it, and `NeedleFall` 0.30/s.
  - **The green band** narrows as the sled advances. It is linear from the start to the full pull:

    | Load | At the start | At the full pull |
    |---|---|---|
    | 1 pumpkin | 0.40-0.78 | 0.48-0.75 |
    | 2 pumpkins | 0.45-0.76 | 0.53-0.72 |
    | 3 pumpkins | 0.50-0.74 | 0.57-0.72 |

  - **Sled speed** in the green is 6.0, 5.5 and 5.0 ft/s by load. The slowest full pull takes about 11 s, inside the 14-s limit.
  - **Lag.** The server's band is `Pull.GraceShare` (0.04) wider on each side than the drawn one. At the slow rate, ±50 ms of jitter moves the needle ±0.011, so lag never costs a phone player (board #2).
  - **No rapid tapping.** The narrowest band (0.15) takes 0.68 s to cross while rising, so holds and releases of 0.3-0.6 s keep the needle in.
- **The marks.** Tier = the heaviest load fully pulled (0-3). The kept best = total feet in the round (0-150).
- **Feedback:**
  - PedalCreak (a quiet loop) while held;
  - CartDust behind the sled;
  - the needle sways in the red (a small sway, no flashing) and WheelSpin plays on a stall;
  - a full pull: Ribbon and a little confetti at the line;
  - feet count on the panel.

### A6. Kite Hill (S2; the windmill summit)

| | |
|---|---|
| You see | Your kite high over the hill, the windmill's sails beside it, other players' kites in the same sky |
| Start | At the kite stand pick a look (pick from a list): Plain orange for everyone; Frosted, Golden or Moonlit when that look is in your Index (any crop); Jack-o'-Lantern with a Jack card. The server checks the Index. Up to six flyers, each on a FlyerSpot |
| Gesture | Slide your thumb up and down the track on the right; the kite follows. Inside the green lift band the kite climbs; outside it sinks. Before each gust the sails spin up and a whoosh sounds; 2 s later the band rises: ride it up |
| Round | 45 s after a 3-s countdown; the height at the end is the score |
| Clear (the punch) | 100 ft |
| Pennants | 200, 300 and 400 ft |
| Fair play | **The wind is one published, periodic pattern on server time, the same for everyone**: a period of `Kite.WindPeriodSeconds` (11.25 s), exactly four per round. Any 45-s round holds the same gust time and band motion, whenever it starts. No random wind |

- **The server's simulation (KiteService, `FairRules.windAt` and `kiteStep`, 10 Hz).**
  - **The band's centre:** c(t) = `BandBase` 0.35 + `BandSwing` 0.12·sin(2πt/P) + `GustRise` 0.35·g(t).
    - g(t) ramps 0 → 1 over 0.5 s at 0.55 of each period, holds for `GustSeconds` 3, and falls over 0.8 s.
    - The half-width is 0.12.
  - **The slider** arrives as notches 0..20.
  - **The notch is in the band** if it lies inside the band's position at any moment of the last `LagWindowSeconds` (0.3). That latency window is board #2's rule.
  - **Height:** +8 ft/s in the band, +20 during a gust, −6 outside, never below 0. A perfect round reaches about 500 ft; 400 ft needs about 85% in the band.
- **Feedback:**
  - KiteFlutter (a quiet loop);
  - CountryCreak louder as the sails speed up (`CountrysideLife.setSailBoost`, the sails at ×3 while any flyer's gust is within 2 s);
  - CountryGust on each gust, GustStreaks near your kite during a gust (6/s or fewer);
  - the height counts on the panel;
  - "Gust coming!" 2 s ahead; Ribbon on a pennant.
- **Seen from afar.** The summit (x 330..390, z 131..179) is at least 337 studs from the WeighCameraMark, so kites are backdrop under B5's cone rule (board #7). Clients draw kites up to `Kite.RenderWithinStuds` (600): they show over the windmill in the weigh-in shot and from the east fields.

### A7. Guess the Weight (the Prize Pumpkin Field's entrance)

| | |
|---|---|
| You see | A show cart (a grower's trolley) east of the FieldPath, just inside the field's gate, carrying the day's mystery pumpkin with a cream "?" card on a stake. Six Prize giants of known weight stand behind it as yardsticks, and your avatar beside it is one more |
| The pumpkin | Each UTC day, per server, one pumpkin "grown by" Fern, Theo or Mabel in turn (the day's grower), in a released crop chosen by the day. Its weight is 150..1,500 lbs in 10-lb steps, fixed before guessing opens. Its size follows the normal curve, D = clamp(cbrt(lbs), 1, 12), so size shows weight. Look: plain |
| Gesture | The bubble offers Guess. The panel sits left of centre, so the pumpkin stays in view on the right: "How heavy is Theo's pumpkin?" over an old steelyard. Drag the brass weight along a beam marked 0-2,000 lbs (10-lb notches; it starts at 500); use −10 and +10; tap Guess. One guess per UTC day; no timer |
| Reveal | At the end of the first weigh-off round at least `Guess.MinRevealSeconds` (30) after the guess, or at the next join if you left. A notice card for you alone: "It weighed 402 lbs. You guessed 420: 18 lbs off. Very close!" Within 40 studs of the stand, the "?" card flips for you alone with the weigh-in's count-up ticks |
| Clear (the punch) | Within 20% |
| Pennants | Within 10, 5 and 2% |
| Bands on screen | Words and lbs only, never percentages: "Near enough", "Close", "Very close", "Spot on!" |

- **Why it is not a lottery.**
  - The weight is fixed before you guess and is the same for everyone in the server.
  - You can walk round it next to giants of known weight.
  - One guess a day; everyone inside a band is paid.
  - Nothing to enter, nothing to buy.
- **Why per server, not global.** A global answer would be on a wiki an hour after the first reveal, and "Spot on!" would mean "read the wiki". The weight is drawn at the server's boot and at each 00:00 UTC. Your guess stores the weight you were judged against, so a restart or a server hop changes nothing for you.
- **Guessing closes** when the reveal a guess would wait for falls on the next UTC day: after about 23:52:30 UTC, with live 10-minute rounds. The stand says "New pumpkin in 7 min".
- **The punch goes to the card of the guess's own day.** A guess revealed on a later day still pays its pennants and best, with no punch. The reveal line says nothing about a punch then.
- **The true weight is never published before your reveal.** The replicated model's size bounds an exploiter's estimate to about 3%; the stake is one punch and a 500-coin pennant once (Risk Areas).
- **Why it moved from the growers' row (the spec's spot).** A pumpkin of up to 11.4 studs fits nowhere there:
  - the weigh-in cone covers the growers' row;
  - the south and north walks are main routes (Patch 6 to the stage, the field and the pond);
  - nothing over 3.5 studs may stand on the lawn.

  The Prize Pumpkin Field's entrance is outside the cone, on every player's daily tend route, and its giants are yardsticks. Walk: about 11 s from the green, 4 s from the field's gate.
- **Feedback:**
  - weight drag: UiTap at each 100-lb notch (throttled);
  - Guess: Buy (paper) and the card pops;
  - reveal: WeighTick count (0.6-1.2 s), then Ribbon on a pennant or GoalDone on a punch.

### A8. Lost Ducklings (home: the farm pond)

- **The day.**
  - The mother duck sits by a small nest box on the pond's south bank.
  - At 00:00 UTC, `FairRules.spotsFor(day)` picks five of 16 world spots (tag DuckSpot), the same five for everyone that day. Each player has their own five ducklings.
  - The pick obeys: at least one "fair" spot, at least one "farm", "fields" or "hill" spot, and at most one "hill" spot.
- **Finding.**
  - Within 40 studs you hear a peep every 4-6 s (client, 3D).
  - **The server finds a duckling for you** when your character is within `Ducks.FindStuds` (8) of its spot: the DucklingService 4 Hz distance pass. No remote and no client claim.
  - It pops, hops and joins your line 2 studs apart along your path. It hops when you jump, waits at a game's edge while you play, then follows on.
- **Home.** Within `Ducks.HomeStuds` (12) of the nest's HomeMark, every found duckling hops into the water to its mother (server). All five home is the clear.
- **Found but not home** ducklings are saved. At your next join the same day they wait by your patch gate and follow you again when you come near. At 00:00 UTC they "go home for the night" (the masks reset).
- **Hints.**
  - the peep;
  - the card's duck tile lights the areas that still hide one (pictures: fair, farm, fields, hill);
  - "Show me" leads to the nest, never to a duckling.
- **Together.** You see other players' parades within 150 studs. Two parades reaching home within `Ducks.ParadeWindowSeconds` (10) of each other give both players "Duck parade!" with Claps and a little confetti at the pond. It pays nothing.
- **The keepsake (S6).** After 7 days with all five home, a duckling waddles round your patch for good, and every player sees it (`DuckKeepsake`).
- **Feedback:**
  - DucklingPeep and DuckHop on joining;
  - home: CountryQuack, small WaterSplash, PondRipple;
  - all five home: GoalDone and the punch.

### A9. The season ties: the featured game and the finale pause

- **The featured game of the week** counts twice on the card. It changes on Fridays at 16:00 UTC, with the weekly race, by `Content.FairFeatured`:
  - the anchor is Fri 6 Nov 16:00 UTC (1793980800);
  - the order is regatta, pull, kite, ducks, guess, with disabled games skipped;
  - before the anchor, from the release, the Regatta is featured (it leads the ad).

  | Week | Featured |
  |---|---|
  | release to 13 Nov | Regatta |
  | 13-20 Nov | Tractor Pull |
  | 20-27 Nov | Kite Hill |
  | 27 Nov-4 Dec | Lost Ducklings |
  | 4-11 Dec | Guess the Weight |
  | then | repeats |

  - It shows as a "×2" badge on its card tile and a "This week: counts double" ribbon on its sign, a GUI with no parts.
  - The host says HostFeatured ("This week the {game} counts double on your Fair Card!") once per visit on its first day.
- **The finale pause.** From `finaleAt` − 600 s to `finaleAt` + 1,200 s (Sat 28 Nov 17:50-18:20 UTC), `FairPaused` is true:
  - no round or guess starts;
  - signs and bubbles read "After the Grand Weigh-Off";
  - a round already running finishes;
  - ducklings keep following.

  The fair gathers at the stage for build 2's ceremony.

### A10. Ten props that answer back (life, never a reward)

| Prop | Now | How |
|---|---|---|
| 1. Cows (4) | Tap Pat: the cow turns its head to you, nods and moos softly (the CountryMoo row, if the Game Master finds a licensed take) | ReactPrompt on each cow (`PropReaction` "Cow"); `CountrysideLife.react`. The paddock gets an 8-wide gap on its yard side, so you can walk in |
| 2. The duck pond | Tap Splash at the bank: the three ducks scatter 3 studs and regroup over 3 s; WaterSplash; a quack. The ducklings' home | ReactPrompt (`PropReaction` "Pond") on the nest box |
| 3. Picnic blankets (green 2, orchard 2) | Sit, two to a blanket | SitSpot attachments with SitPrompt |
| 4. Hay stacks and benches | Sit on the green's four stacks, the Prize Field's two benches, the Mill Pond's benches and Kite Hill's bench | SitSpot ×22 in all |
| 5. Scarecrows | Tip their hats as you pass (within 10 studs, once per 20 s each); the four headless ones get heads (W10) | CountryMover "Scarecrow" Hat joint |
| 6. Tractor and trailer (S3) | Hop on the trailer and ride one lap of the field | RideSpot; the client pins you to the trailer's pose (CountrysideLife's pure-time route) and releases you at the lap's end or on a jump |
| 7. The windmill | Kite Hill, a bench and a lookout back at the fair, a duckling spot at its door, sails that spin up before gusts | A6 |
| 8. Barn, silo, farmhouse | Duckling spots (the barn door). The silo ladder stays scenery: a 26-stud climb is a fall waiting to happen | DuckSpot |
| 9. The East stubble gate | Opens: the short way to the windmill hill | W5 |
| 10. The road west | Ends at a closed farm gate, not an invisible wall | W8 |

- The balloon stays in the sky: not every prop needs a job.
- **Sitting** uses no Seat parts. The client walks you onto the SitSpot's pose and sets `Humanoid.Sit`; a jump or a move stands you up.
  - Nobody is grabbed by walking into a bench.
  - It costs 0 parts.
- Reactions answer once per `Prop.ReactCooldownSeconds` (5) per prop, use the bubble's style (mode **Prop**, one button), and grant nothing.

### A11. When a player meets the games

- **0-10 s and 60 s:** unchanged (Drops 3-4).
- **About 3-5 min:** Drop 4's season intro and the Prize planting, unchanged.
- **About minute 5:** back at the patch, the card's introduction (A1). The chip shows "Fair Card · 0 of 4"; Show me leads to the nearest game.
- **5-10 min:** one or two games, the punch moment, the card at 1-2 of 4.
- **A returning player's ten minutes (day 4):**
  - the welcome back, the gift, the overnight giant weighed;
  - Guess on the way to tend the Prize (punch 1 at the next weigh-off);
  - the Tractor Pull from the field (punch 2);
  - home to replant;
  - the featured Regatta (two holes: the card is full);
  - ducklings home through a Golden Hour;
  - Kite Hill as the long walk.
- **The ripe beacon** (Drop 4 S3) keeps calling them back to a ripe giant.

Walk times (estimates; the world-builder measures with the no-jump Trail agent at stage B, and Test 4 d holds later runs within 110% of that baseline and under the limit):

| Trail target (GameSign) | From the green | Limit | From the nearest patch gate |
|---|---|---|---|
| Mill Pond: `GlasshouseGarden.MillPond.RegattaSign` | about 9 s | 11 s | Patch 6, about 4 s |
| Guess stand: `FestivalField.GuessStand.GuessSign` | about 11 s | 13 s | Patch 3, about 6 s |
| Pull lanes: `Countryside.Near.PullLanes.PullSign` | about 10.5 s | 13 s | Patch 3, about 8 s |
| Duck nest: `Countryside.Near.DuckPond.NestBox` | about 13 s | 16 s | Patch 1 (by the lane beside Plot 7), about 9.5 s |
| Kite Hill: `Countryside.Middle.KiteHill.KiteSign` | about 27 s | 32 s | Patch 6, about 25 s |
| Orchard: `MarketLane.Orchard.Picnic_North` | about 10 s | 12 s | Patch 1, about 7 s |

### A12. The goal chip (board #1)

- **The new candidate FairCard.** It exists when:
  - the card is introduced (`CardIntroDay` > 0, or the introduction played this session);
  - today's card is not full;
  - `FairPaused` is false.
- **Its standing:** `FairCard.GoalBase` 0.40 + `GoalPerHole` 0.15 × holes, so 0.40, 0.55, 0.70, 0.85.
  - During the intro spotlight (`IntroSpotlightSeconds` 60) its standing is 1.0.
  - Its bar (progress) is holes / `FairCard.Holes`.
  - The bar colour is FAIR_BAR #a3322a (3.6:1 on the drawn track #cebb9e; decision 6b's 3:1 rule).
  - Words: GoalFairCard "Fair Card · {n} of {total}". Picture: Items.FairCard. A tap opens the card panel.
- **The tie order** becomes Ribbon, Prize, Plot, FairCard, Index. The hold (60 s) and SwitchMargin (0.23) are unchanged.
- **What this does:**
  - The intro shows the card for one hold. After it a typical Ribbon (0.5-0.8) takes the chip back once, which is not churn.
  - A ready Prize tend and an affordable plot (100%) always win.
  - The card takes the chip when it is clearly the best next goal: at 3 of 4 (0.85) against a Ribbon under 0.62, or at any re-pick after a done line.
  - It never flips back and forth: its standing only rises within a day, and every switch needs a hold and the margin.
- **The full card's done line.** `GoalPicker.noteFairCardFull(prizeText)` shows DoneFairCard "Full card! +{prize}" for 2 s whatever goal was showing (like `noteRowComplete`), after the punch moment, then re-picks.
- **Ducklings never take the chip;** the card shows their count.
- **Fresh eyes judges the chip after the build.**

### A13. The feedback kit

**Sound.** Every key is a `Balance.Audio` row. Ids come only from Roblox's licensed library, picked and verified by the Game Master (PreloadAsync Success with ImageLabel-style instance preloading per decision 21's note; listed in `content/assets.json` verified). **A key with no good take is left out; its moment plays silent, never id 0** (board #8). UI sounds run under 0.6 s; loops play only during a round, 3D at the game, at volume 0.15-0.25.

| New key | Use | Character | Sfx group |
|---|---|---|---|
| PunchClack | a hole punched | a dry ticket punch, 0.3 s | Ui |
| PennantFlap | a pennant won | a cloth flick and one small bell, 0.5 s | Ui |
| GameStart | a round starts | a soft wooden knock, 0.3 s | Ui |
| DucklingPeep | a duckling calls or joins | a tiny peep; 3D, 40-stud roll-off | World |
| CountryMoo | a tapped cow (the missing Drop 3 row) | soft, never a bellow | Country |
| PaddleSplash | a good stroke | a small splash, 0.4 s | World |
| PedalCreak | pedalling | a light squeak loop | World |
| WheelSpin | wheels slipping | a soft scrub, 0.5 s | World |
| KiteFlutter | a kite in the wind | a quiet cloth flutter loop | World |

Reused keys: UiTap, UiOpen, UiClose, GoalDone, Claim, Coins, Claps, Ribbon, Record, Sparkle, Buy, WeighTick, WeighOffBell, CountryGust, CountryCreak, CountryQuack, Water. No slot-machine or casino sound; nothing ticks under a purchase.

**VFX.** Pooled templates in `Assets.Fx`, fired with `:Emit`, at most 40 per burst; continuous rates stay inside the 60/s phone budget.
- New: **GustStreaks** (6/s or fewer, during a gust only), **DuckHop** (6 or fewer), **CheerPuff** (12 or fewer).
- Reused: Confetti, WaterSplash, PondRipple, CartDust, Sparkle.
- The punch crumbs are a GUI sprite.

**Motion.** Shipped tokens only: pop, settle, leave, count, float, ease-cam. Nothing flashes faster than 3 Hz; the needle's red is a small sway.

## Board issues resolved (report 123)

| # | Issue | Resolution |
|---|---|---|
| 1 | The chip gains a Fair Card candidate | A12: standing 0.40 + 0.15 per hole; it yields to a ready Prize tend and an affordable plot; hold and margin kept; a 60-s intro spotlight; a done line the card owns. Fresh eyes judges it |
| 2 | Lag must not punish phones | Regatta: intervals between arrivals (constant latency cancels; a 0.25-s good window). Pull: a pedal state simulated from arrival times, with a 0.04 grace band on each side of the green. Kite: the band's position over the last 0.3 s. Drills D19-D21 prove a constant 200 ms and ±80 ms jitter change no tier |
| 3 | The client-local part line | 100 → **185**: every pool at its cap at once. Boats (6 × 3 = 18: Hull, Fittings with the racer's paddler baked in, Paddle), pull copies (3 × 6 = 18), kites (6 × 2 = 12), ducklings (30 following plus 6 keepsakes). Distance gates keep the measured worst scene near 150: game props within 250 studs of the camera, others' parades within 150, kites within 600 |
| 4 | Mocks are composites | Real captures for the before/after board (Game Master, step 13) |
| 5 | Part counts are estimates | Per-folder lines with reasons (Part Budget); the world-builder reports each folder against its line |
| 6 | Pig Run minute | Not built (direction A) |
| 7 | Kites in the weigh-in backdrop | Confirmed: the summit is at least 337 studs from the WeighCameraMark, so kites are backdrop under B5 zone 1 (beyond 300). Test 4 g adds a kite 100 studs over the summit to the weigh-in capture |
| 8 | 16 audio keys need takes | 9 new keys (A13); the Game Master picks and verifies; a key with no take is left out, never id 0 |
| 9 | Duckling eyes | The Duckling and the mother duck are authored on a 0.25-stud grid, the one exception to the 0.5 rule, for faces on props under 2 studs. A 0.25 eye pair then reads as eyes. Still one union each |

## Service Architecture

63 scripts, up from 47: Script 1, LocalScript 1, ModuleScript 61. With S1 and S2 cut it is 59. Ten scripts change; GardenService does not.

```
ServerScriptService
  Main (Script)                                      MODIFIED (remotes, init order, joins, leaves, DevHooks Fair, Runtime.Guess)
  Services
    PlayerSchema                                     MODIFIED (v4)
    PlayerData                                       MODIFIED (field lists only)
    Analytics                                        MODIFIED (7 custom names)
    FairCardService                                  NEW  (the card, pennants, bests, prize, signs, rail, today's bests)
    FairRoundService                                 NEW  (Fair_Start/Input/Leave/Cheer, one round per player, dispatch)
    RegattaService                                   NEW
    TractorPullService                               NEW  (S1)
    KiteService                                      NEW  (S2)
    GuessService                                     NEW
    DucklingService                                  NEW
    GardenService, ShopService, MonetizationService, ContestService, StageService,
    SeasonService, StandingsService, RateLimiter, ShopSecrets                    UNCHANGED
ReplicatedStorage
  Shared: Config.Balance MODIFIED, Config.Content MODIFIED, Config.Portraits MODIFIED (Game Master),
          Config.Products UNCHANGED; FairRules NEW (pure);
          SeasonCalendar, DayMath, PumpkinLook, RibbonLadder, ContestRound UNCHANGED
  Remotes: the 10 RemoteEvents + Fair_Start, Fair_Input, Fair_Leave, Fair_Guess, Fair_Cheer (S4) = 15
  Assets: Props (+PumpkinBoat, RacerBoat_<racer> x5, Paddle, PedalTractor, PullSled, SledPumpkin, Kite, Duckling),
          Fx (+GustStreaks, DuckHop, CheerPuff)
ServerStorage: Templates (unchanged), Drop5Stage (build only)
StarterGui: GameGui NEW, CardGui NEW; ActionGui (+GameButton, LookButton, CheerButton, PropButton);
            SatchelGui (+RibbonsPage.FairCard)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)                           MODIFIED
  Client: FairCard, FairPlay, Regatta, TractorPull (S1), KiteHill (S2), GuessStand, Ducklings, PropLife   NEW
          ClientState, GoalPicker, Hud, ActionBubble, Notify, FairLife, CountrysideLife, Sfx,
          RibbonsPage, PlotSigns (S5)                MODIFIED
          everything else                            UNCHANGED
Workspace: Map (B: the games' places and the fixes), Runtime (+Guess), ClientFx (+Games)
```

**Require graph (no cycle).**
- FairRules requires Balance, Content, SeasonCalendar and DayMath.
- FairCardService requires PlayerData, Analytics, SeasonService (`now()` only) and FairRules.
- FairRoundService requires RateLimiter, PlayerData, FairCardService and FairRules.
- The game services require FairRoundService, FairCardService, PlayerData and FairRules. GuessService and DucklingService also require RateLimiter and Analytics.
- They register their handlers with FairRoundService at init (`register`). No service requires a game service.
- **GardenService, SeasonService and ContestService are not edited.**
  - Main wires `FairCardService.setPublisher(GardenService.publish)`, the one writer of Coins and Seeds_*, after both init.
  - GuessService reads ContestService's published `ContestStartsAt` / `ContestEndsAt` attributes.

### Scripts Detail

**FairRules (ModuleScript, pure) — ReplicatedStorage.Shared.FairRules**
- **Purpose:** every fair-game rule as pure functions of their arguments, shared by server and client so the client's prediction matches. It reads no clock and touches no Instance.
- **Key functions:**
  - **Days and card:** `dayOf(t)`, `featuredAt(t)`, `pausedAt(t)` (via `SeasonCalendar.seasonAt` and the row's finaleAt), `prizeFor(day, t) -> (row, cropId?, seeds, coins)` (a "race" row reads `SeasonCalendar.raceCropAt`).
  - **Tiers and bests:** `tiersFor(game, mark)`, `cleared(game, mark)`, `betterBest(game, a, b)`.
  - **Regatta:** `strokeQuality(dt) -> (quality, kind)`, `progressAt(strokes, t)`, `finishTime(strokes, course)`, `racerProgress(pace, elapsed)`.
  - **Pull:** `needleStep(needle, held, dt)`, `greenBand(load, ft, grace)`, `pullStep(state, dt, grace)`.
  - **Kite:** `windAt(t) -> (centre, gust, warn)`, `inBand(notch, t, lagSeconds)`, `kiteStep(state, notch, t, dt)`.
  - **Guess:** `bandFor(guess, true)` (0-4), `notchToLbs(n)`.
  - **Ducks:** `spotsFor(day, areaOf) -> { spot indexes }` (a seeded shuffle with the A8 area rules).
- **Depends on:** Balance, Content, SeasonCalendar, DayMath. Expected about 500 lines.

**FairCardService (ModuleScript) — ServerScriptService.Services.FairCardService**
- **Purpose:** the profile's `fair.card`, `pennants` and `bests`, and everything the card shows. It is the one place a game's result becomes a punch, a pennant, a best and a prize. It also owns:
  - the ReplicatedStorage fair attributes;
  - the player Card*, Pennant_* and Best_* attributes;
  - the five GameSign SurfaceGuis and today's bests (server memory);
  - the words of the three new signpost boards;
  - the gate rail's Pennants row;
  - the card and pennant analytics.
- **Key functions:**
  - `init()`: checkConfig; resolve signs (tag GameSign), the signposts and the patches' rails by exact path; a 1-s pass (day change, featured, paused).
  - `now()`, `today()`, `isPaused()`, `featured()`.
  - `recordResult(player, gameId, result: { tier: number, best: number?, place: number?, extra: ((Profile) -> ())? }) -> Outcome`. **One `PlayerData.update`** that:
    1. rolls the card to today;
    2. punches on a first clear (+2 when featured, capped at Holes);
    3. on reaching Holes with `prizeDay` ≠ today, pays the prize (coins, or seeds into `seeds`) and sets `prizeDay`;
    4. pays new pennants' coins and sets them;
    5. keeps the better best;
    6. runs the game's `extra` (the guess's revealAt = 0, the ducks' masks);
    7. sets `introDay` on the first punch.

    After it commits it publishes (the profile publisher, then its own attributes), sends Ui_Notify rows 31-34, updates today's best, writes the sign and the rail, and logs analytics.
  - `onJoin(player)`, `clear(player)`, `setPublisher(fn)`, `dev(op, ...)` (Studio: State, Result).
- **Depends on:** PlayerData, Analytics, SeasonService, FairRules, Balance, Content.
- **Interacts with:** every game service (`recordResult`), FairRoundService (`isPaused`), Main.
- Expected about 700 lines.

**FairRoundService (ModuleScript) — ServerScriptService.Services.FairRoundService**
- **Purpose:** the round lifecycle shared by the Regatta, the Pull and the Kite. It runs:
  - the Fair_Start, Fair_Input, Fair_Leave and Fair_Cheer handlers (the Data Flow order);
  - one round per player;
  - the player attributes `FairRound` and `FairRoundId`;
  - per-game reach checks against GameStart marks (tag GameStart, GameId, Lane);
  - dispatch to the registered game.
- **Key functions:**
  - `register(gameId, handlers: { kinds, canStart(player, option), begin(player, option, mark), input(player, kind, value, t), abandon(player) })`;
  - `endRound(player, gameId)` (a game calls it after its result);
  - `inRound(player)`, `clear(player)`, `dev(op)`.
- **Depends on:** RateLimiter, PlayerData, FairCardService, FairRules, Balance, Content. Expected about 380 lines.

**RegattaService (ModuleScript) — ServerScriptService.Services.RegattaService**
- **Purpose:** the race:
  - the state machine Idle → Gathering → Racing → Done;
  - lanes and racers, the stroke judge, the 10-Hz progress and the 5-Hz lane attributes;
  - finishes and places;
  - results through `FairCardService.recordResult(player, "regatta", { tier = finishDs or 0, best = finishDs, place })`;
  - a leaver's DNF and the 6-player cap (the next race waits).
- **Key functions:** `init`, `canStart`, `begin`, `input` (kind Stroke), `abandon`, `onTick(dt)`, `dev("Race")`.
- Expected about 550 lines.

**TractorPullService (ModuleScript, S1)**
- **Purpose:** three lanes, the pedal-state simulation and three pulls. The result's tier is the heaviest full load; its best is the total feet. It publishes `PullFt`, `PullLoad` and `PullLane`, and the lane occupancy on `PullLanes`.
- Expected about 420 lines.

**KiteService (ModuleScript, S2)**
- **Purpose:** flyer spots, the look check against `profile.index`, the 10-Hz height simulation on the periodic wind and the result. It publishes `KiteFt` (5 Hz), `KiteLook`, `KiteSpot` and `KiteStartedAt`.
- Expected about 400 lines.

**GuessService (ModuleScript) — ServerScriptService.Services.GuessService**
- **Purpose:**
  - the day's mystery pumpkin per server: crop, grower and weight; the model `Runtime.Guess.Mystery`, built from Templates.Pumpkin without its weight tag (5 parts) on the cart's PumpkinMark;
  - the ReplicatedStorage attributes `GuessCrop`, `GuessGrower`, `GuessOpen` and `GuessDayShown` (never the weight);
  - the Fair_Guess handler (one update);
  - the 1-s reveal pass over present players and at join: on `revealAt` ≤ os.time(), `FairCardService.recordResult` with tier = band (a punch only if the guess's day is today), best = lbs off, extra = revealAt 0; then Ui_Notify 35 and `GuessTrueLbs`;
  - today's closest.
- **Key functions:** `init`, `onGuess`, `revealDue(player)`, `onJoin`, `clear`, `dev("Guess", lbs)`.
- Expected about 450 lines.

**DucklingService (ModuleScript) — ServerScriptService.Services.DucklingService**
- **Purpose:**
  - today's spots into ReplicatedStorage (`DuckDay`, `DuckSpot1..5`);
  - each present player's masks: one update per find; on all five home, `FairCardService.recordResult` with tier = fullDays + 1 and extra = the masks, fullDays and the keepsake at 7;
  - the 4-Hz distance pass;
  - parades;
  - `DucksFound`, `DucksHome`, `DuckFullDays` and `DuckKeepsake`.
- **Key functions:** `init`, `onPass(dt)`, `onJoin`, `clear`, `dev("Ducks", csv)`.
- Expected about 450 lines.

**Client.FairCard (ModuleScript)**
- **Purpose:**
  - the card panel (render, Show me trails, tomorrow's prize, "New card in 9 h");
  - the punch and full-card moments (rows 31-32);
  - the introduction (A1);
  - the compact card for RibbonsPage;
  - the read API GoalPicker uses: `introduced()`, `spotlight()`, `openPanel()`.
- **Depends on:** ClientState, FairRules, FairLife, Trail, Hud, Fx, Sfx. Expected about 600 lines.

**Client.FairPlay (ModuleScript)**
- **Purpose:** game mode (A3) and the shared round controller:
  - the ActionBubble provider for mode Game (the GameStart prompts, the line per game), the kite's look button and the cheer;
  - Fair_Start, Fair_Input and Fair_Leave (literal FireServer sites);
  - the controls pause, the camera ease, the HUD step-aside, the moment lock;
  - the big button, the slider, the leave button, the input map, the character pin and release;
  - the result card (row 34), Again and Done;
  - in Studio only, the `Workspace.ClientFx.Games.FairTest` BindableEvent transport (Fire("tap" | "down" | "up" | "slider", n)), which calls the same functions the buttons call.
- **Depends on:** ClientState, ActionBubble, FairRules, Hud, Fx, Sfx, Trail. Expected about 850 lines.

**Client.Regatta, Client.TractorPull (S1), Client.KiteHill (S2)**
- **Purpose:** each game's visuals, its prediction of the own boat, needle or kite with the same FairRules functions (smoothly corrected to the server's 5-Hz attributes), its panel and its sounds.
  - Regatta also draws the dock board, the racers and the other players' boats under their characters, and fires Fair_Cheer (S4).
  - KiteHill draws every flyer's kite and line (a Beam) and drives `CountrysideLife.setSailBoost`.
- About 600, 450 and 450 lines.

**Client.GuessStand (ModuleScript)**
- **Purpose:** the steelyard panel, Fair_Guess (a literal site), the waiting line ("revealed at the weigh-off in 6:10"), the reveal notice and the "?" card flip (row 35).
- About 400 lines.

**Client.Ducklings (ModuleScript)**
- **Purpose:**
  - the local player's hidden ducklings at today's spots;
  - peeps;
  - the following lines for every player within 150 studs (from their masks), waiting at a game's edge;
  - the gate wait after a rejoin;
  - home hops, the parade moment (rows 36-37) and the keepsake ducklings at patches.
- About 550 lines.

**Client.PropLife (ModuleScript)**
- **Purpose:** the ActionBubble provider for mode Prop: Pat, Splash, Sit and Ride (S3). Sitting, scarecrow hat tips and the calls into CountrysideLife's hooks. No remote.
- About 350 lines.

## Data Flow

Every handler keeps v1's order and fails silently: RateLimiter, types, range, PatchIndex > 0, canWrite, state, reach, one update, publish.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Fair_Start | RemoteEvent | C→S | gameIndex (whole, 1..#FairGames); option (whole: a KiteLooks index for the kite, else 0) | RateLimiter "Fair_Start" (1 s); `typeof` number, finite, whole, in range; the row is enabled and of kind "Round"; PatchIndex > 0; canWrite; not `FairCardService.isPaused()`; not already in a round; the HumanoidRootPart within the row's reachStuds of that game's GameStart (the nearest free lane for the pull); game state: regatta Idle or Gathering with a free lane, pull a free lane, kite a free spot and the look owned (any `index` key "<crop>:<column>" > 0; plain always) | `FairRound` = gameId, `FairRoundId` + 1; the game begins (A4-A6); analytics FairRoundStarted |
| Fair_Input | RemoteEvent | C→S | kind (whole 1..3: Stroke, Pedal, Slider); value (whole: Stroke 0; Pedal 0 or 1; Slider 0..`Kite.Notches` 20) | RateLimiter "Fair_Input" (0.08 s); types and ranges per kind; in a round whose game takes that kind and is Playing; the server stamps `workspace:GetServerTimeNow()`; a Pedal value equal to the current state is ignored (idempotent) | the game's simulation takes the intent; nothing is granted here |
| Fair_Leave | RemoteEvent | C→S | none (intent: leave my round) | RateLimiter (0.5 s); in a round | the round ends with no result (a regatta DNF); `FairRound` "" |
| Fair_Guess | RemoteEvent | C→S | notch (whole, 0..`Guess.MaxNotch` 200; lbs = notch × 10) | RateLimiter (1 s); type, finite, whole, range; PatchIndex > 0; canWrite; not paused; `GuessOpen` (a pumpkin stands and the reveal falls before the next 00:00 UTC on the season clock); `fair.guess.day` ≠ today; the HumanoidRootPart within `Guess.ReachStuds` (16) of the cart's GuessAnchor; one update: `fair.guess` = { day, lbs, trueLbs = this server's weight, revealAt } | `GuessDay`, `GuessLbs`, `GuessRevealAt` published (never the weight); analytics GuessMade |
| Fair_Cheer (S4) | RemoteEvent | C→S | none | RateLimiter (2 s); `RaceState` "Racing"; not in that race; the HumanoidRootPart within `Regatta.CheerStuds` (40) of the Dock's PondCentre | FireAllClients(Ui_Notify 38, userId, regatta index); no reward |
| Garden_*, Shop_*, Gift_Claim, Season_* | RemoteEvent | C→S | unchanged | unchanged | unchanged |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | client: index 1..38, numbers finite, a string only on Shout* | rows 31-38 below |

There is no remote for ducklings (the server finds them by distance), sitting, prop reactions or the trailer ride. Those are client-only and grant nothing. **Literal FireServer sites:** 15, one per C→S remote (FairPlay 3, GuessStand 1, Regatta 1 for the cheer, plus the existing 10).

**Ui_Notify rows appended** (text "", numbers only; shipped rows never reordered):

| # | id | Layout | Sent |
|---|---|---|---|
| 31 | FairPunch | a game index, b holes after, c holes added (1-2), d 1 if the card is now full | to the player after recordResult commits |
| 32 | FairPrize | a FairPrizes row, b coins (0 for seeds), c crop index (0 for coins), d seeds | same, on the full card |
| 33 | FairPennant | a game index, b tier 1-3, c coins | same, once per new pennant |
| 34 | FairResult | a game index, b the round's mark (the game's unit), c 1 for a new personal best, d place (regatta 1-6, else 0) | after every round result, a DNF included (mark 0) |
| 35 | GuessReveal | a guess lbs, b true lbs, c band 0-4, d 1 if it punched today's card | at the reveal |
| 36 | DuckFound | a duckling 1-5, b found today | at a find |
| 37 | DucksHome | a home today, b 1 for a duck parade | at a homecoming |
| 38 | FairCheer (S4) | a the cheerer's UserId, b game index | to all clients |

**Server → client pushes (attributes, one writer each, written on change):**
- **ReplicatedStorage:**
  - FairCardService: `FairDay`, `FairFeatured` (game index), `FairPrize` (row), `FairPaused`.
  - DucklingService: `DuckDay`, `DuckSpot1..5`.
  - GuessService: `GuessCrop`, `GuessGrower` (1-3), `GuessOpen`, `GuessDayShown`.
- **Player:**
  - FairCardService: `CardDay`, `CardHoles`, `CardPunched` (bitmask), `CardPrizeDay`, `CardIntroDay`, `Pennant_<gameId>` (0-3), `Best_<gameId>`.
  - FairRoundService: `FairRound` (gameId or ""), `FairRoundId`.
  - GuessService: `GuessDay`, `GuessLbs`, `GuessRevealAt`, `GuessTrueLbs` (0 until revealed), `GuessBand`.
  - DucklingService: `DucksFound`, `DucksHome` (bitmasks for `DuckDay`), `DuckFullDays`, `DuckKeepsake`.
  - KiteService (S2): `KiteFt`, `KiteLook`, `KiteSpot`, `KiteStartedAt`.
  - TractorPullService (S1): `PullFt`, `PullLoad`, `PullLane`.
- **`Map.GlasshouseGarden.MillPond` (RegattaService):** `RaceState`, `RaceId`, `GatherEndsAt`, `RaceStartsAt`, `Lane<k>UserId`, `Lane<k>Racer` (FairRacers index, 0 = a player), `Lane<k>Progress` (studs, one decimal, 5 Hz), `Lane<k>FinishDs`.
- **`Map.Countryside.Near.PullLanes` (S1):** `Lane<k>UserId`.

**Client test hooks** (local, never read by gameplay):
- `GameGui` GameId, RoundPhase ("Gathering", "Countdown", "Playing", "Result", ""); `GameGui.Result` ResultKind;
- `CardGui.Panel` CardOpen; `CardGui.Punch` PunchKind ("Punch", "Full", "");
- `ActionGui.Bubble` Mode (+ "Game", "Prop", "Cheer") and GameId;
- `Workspace.ClientFx.Games` Ducklings (count drawn), Kites, Boats.

## Config (Balance)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Fair_Start / Fair_Input / Fair_Leave / Fair_Guess / Fair_Cheer | number | 1 / 0.08 / 0.5 / 1 / 2 | RateLimiter | the slider sends at most 10/s and pedal changes come at least 0.1 s apart, so nothing real is dropped |
| FairCard.Holes / FeaturedPunches | number | 4 / 2 | FairCardService, FairCard | any four of five; three games fill it on a featured day (3 holes if games are cut, Scope cut) |
| FairCard.PennantCoins | {number} | {100, 250, 500} | FairCardService | the first ribbon rungs' scale |
| FairCard.IntroMinPumpkinsSold / IntroIdleSeconds / IntroSpotlightSeconds | number | 3 / 3 / 60 | FairCard, GoalPicker | after the first minutes; one hold of the chip |
| FairCard.GoalBase / GoalPerHole | number | 0.40 / 0.15 | GoalPicker | board #1 |
| FairCard.FinalePauseBeforeSeconds / FinalePauseAfterSeconds | number | 600 / 1200 | FairRules | 17:50-18:20 UTC on the finale day |
| FairCard.PunchHoldSeconds | number | 0.9 | FairCard | the punch moment |
| Fair.TickSeconds / PublishSeconds | number | 0.1 / 0.2 | the game services | 10-Hz simulation, 5-Hz attributes |
| Fair.RenderWithinStuds / ParadeWithinStuds | number | 250 / 150 | Regatta, TractorPull, Ducklings | the client-local gates (board #3) |
| Fair.ExitPivotBeyondStuds | number | 20 | FairRoundService | the server's backup release |
| Regatta.Lanes / LaneOrder | number / {number} | 6 / {3, 4, 2, 5, 1, 6} | RegattaService | a solo player in the middle |
| Regatta.GatherSeconds / CountdownSeconds / GatherNearStuds | number | 8 / 3 / 30 | RegattaService | a lone player waits about 3 s |
| Regatta.RaceMaxSeconds / DoneSeconds | number | 150 / 4 | RegattaService | a steady slow paddler still finishes |
| Regatta.CourseStuds / StrokeStuds / StrokeGlideSeconds | number | 60 / 1.28 / 0.6 | FairRules | 47 good strokes; about 38 s on the beat |
| Regatta.SplashBelowSeconds / RushedBelowSeconds / GoodUpToSeconds | number | 0.45 / 0.70 / 0.95 | FairRules | A4's judge |
| Regatta.RushedShare / LateShare / SteadyStrokes / RingSeconds | number | 0.6 / 0.8 / 3 / 0.8 | FairRules, Regatta | — |
| Regatta.ReachStuds / CheerStuds | number | 30 / 40 | FairRoundService | the whole dock |
| Pull.Lanes / Pulls / PullSeconds / FullPullFt / ResetSeconds | number | 3 / 3 / 14 / 50 / 1.5 | TractorPullService | A5 |
| Pull.NeedleKnee / NeedleRiseFast / NeedleRiseSlow / NeedleFall | number | 0.40 / 0.8 / 0.22 / 0.30 | FairRules | no rapid tapping |
| Pull.RedFrom / RedHoldSeconds / SpinStallSeconds / SpinDropTo | number | 0.85 / 0.5 / 1.0 / 0.50 | FairRules | — |
| Pull.GreenStart / GreenEnd | {{number}} | {{0.40, 0.78}, {0.45, 0.76}, {0.50, 0.74}} / {{0.48, 0.75}, {0.53, 0.72}, {0.57, 0.72}} | FairRules | the band narrows with the load |
| Pull.GraceShare / SpeedFtPerSecond / CrawlShare / ReachStuds | number / {number} | 0.04 / {6, 5.5, 5} / 0.25 / 16 | FairRules | board #2 |
| Kite.RoundSeconds / CountdownSeconds / Notches / Flyers / ReachStuds | number | 45 / 3 / 20 / 6 / 20 | KiteService | A6 |
| Kite.WindPeriodSeconds / GustAtShare / GustSeconds / GustWarnSeconds / GustRampInSeconds / GustRampOutSeconds | number | 11.25 / 0.55 / 3 / 2 / 0.5 / 0.8 | FairRules | four periods per round: the same for everyone |
| Kite.BandBase / BandSwing / GustRise / BandHalfWidth / LagWindowSeconds | number | 0.35 / 0.12 / 0.35 / 0.12 / 0.3 | FairRules | — |
| Kite.ClimbFtPerSecond / GustClimbFtPerSecond / SinkFtPerSecond | number | 8 / 20 / 6 | FairRules | about 500 ft is the most |
| Kite.VisualBaseStuds / VisualStudsPerFt / DownwindStuds / DownwindPerFt / RenderWithinStuds / SailBoost | number | 20 / 0.2 / 20 / 0.05 / 600 / 3 | KiteHill, CountrysideLife | backdrop kites |
| Guess.MinLbs / MaxLbs / StepLbs / MaxNotch / StartNotch | number | 150 / 1500 / 10 / 200 / 50 | GuessService, GuessStand | size still shows weight (D 5.3-11.4) |
| Guess.ReachStuds / MinRevealSeconds / FlipWithinStuds | number | 16 / 30 / 40 | GuessService, GuessStand | — |
| Ducks.Count / FindStuds / HomeStuds / CheckSeconds | number | 5 / 8 / 12 / 0.25 | DucklingService | A8 |
| Ducks.PeepStuds / PeepEverySeconds / FollowGapStuds | number / {number} / number | 40 / {4, 6} / 2 | Ducklings | — |
| Ducks.ParadeWindowSeconds / KeepsakeDays / SpotSalt | number | 10 / 7 / 7919 | DucklingService, FairRules | spots are public anyway; the salt only spreads them |
| Prop.ReactCooldownSeconds / HatTipStuds / HatTipEverySeconds / ScatterStuds / ScatterSeconds / RegroupSeconds | number | 5 / 10 / 20 / 3 / 0.6 / 3 | PropLife, CountrysideLife | life, no spam |
| Audio.PunchClack / PennantFlap / GameStart / DucklingPeep / CountryMoo / PaddleSplash / PedalCreak / WheelSpin / KiteFlutter | AudioRow | id: the Game Master's verified pick; volume 0.15-0.4; looped true for PedalCreak and KiteFlutter | Sfx | a row with no take is absent |

**Content: rows, not systems** (append only):
- **`FairGames`** (order = game index): { id, displayName, colorHex, portrait "Game_<id>", kind ("Guess", "Ducks", "Round"), better ("higher" or "lower", for tiers), clearMark, marks {3}, bestBetter, unit ("band", "days", "ds", "ft"), reachStuds, enabled }.

  | # | id | displayName | colour | kind | tier unit, clear | marks | best | reach |
  |---|---|---|---|---|---|---|---|---|
  | 1 | guess | Guess the Weight | #e0b23a | Guess | band, higher, clear 1 | {2, 3, 4} | lbs off, lower | 16 |
  | 2 | ducks | Lost Ducklings | #f5d547 | Ducks | full days, higher, clear 1 | {1, 3, 7} | full days, higher | — |
  | 3 | regatta | Pumpkin Regatta | #2aa89c | Round | ds, lower, clear 1500 | {499, 439, 399} | ds, lower | 30 |
  | 4 | pull | Tractor Pull | #d0453a | Round | loads, higher, clear 1 | {1, 2, 3} | ft, higher | 16 |
  | 5 | kite | Kite Hill | #6fb7e6 | Round | ft, higher, clear 100 | {200, 300, 400} | ft, higher | 20 |

  A "lower" tier needs mark > 0 and mark ≤ the threshold.
- **`FairPrizes`** (rotation: `FairPrizes[(day % 6) + 1]`):
  1. { id "lumina2", kind "seed", cropId "lumina", seeds 2 }
  2. { id "coins2000", kind "coins", coins 2000 }
  3. { id "jarrahdale1", kind "seed", cropId "jarrahdale", seeds 1 }
  4. { id "race1", kind "race", seeds 1, fallbackCropId "lumina", fallbackSeeds 2 }
  5. { id "lumina3", kind "seed", cropId "lumina", seeds 3 }
  6. { id "coins2500", kind "coins", coins 2500 }
- **`FairFeatured`:** { anchor 1793980800, everySeconds 604800, order { "regatta", "pull", "kite", "ducks", "guess" } }.
- **`FairRacers`:** { id, name, paceSeconds, shirtHex, cropId }:
  - mabel "Mabel" 39.0 #3d7bd9 jarrahdale;
  - theo "Theo" 43.5 #d0453a cinderella;
  - rosie "Rosie" 46.0 #e3699b lumina;
  - fern "Fern" 49.0 #4fa84a sugarpie;
  - bert "Bert" 53.0 #c9a46a patch.
- **`KiteLooks`:** plain (column ""), frosted, golden, moonlit, jack. Each: { id, displayName, column, portrait "Kite_<id>", sailHex }.
- **`GuessBands`:** near 0.20 "Near enough", close 0.10 "Close", veryclose 0.05 "Very close", spoton 0.02 "Spot on!".
- **`DuckAreas`:** fair, farm, fields, hill, each with portrait "Area_<id>".
- **`Messages`:** + rows 31-38 (text ""), 38 rows in all.
- **`Text`** (signs; DisplayName only as an argument):
  - TodayBest "Today's best here: %s · %s", TodayBestNone "No one yet today";
  - SignClear_guess "Within 20% for a punch", SignClear_ducks "Bring all five home for a punch", SignClear_regatta "Finish for a punch", SignClear_pull "A full pull for a punch", SignClear_kite "100 ft for a punch";
  - SignFeatured "This week: counts double", SignPaused "After the Grand Weigh-Off";
  - MarkSeconds "%s s", MarkFeet "%s ft", MarkLbsOff "%s lbs off";
  - SignRacers "Mabel 39 s · Theo 43.5 s · Rosie 46 s · Fern 49 s · Bert 53 s";
  - NestCount "%s of 5 home today";
  - SignpostRegatta "Mill Pond", SignpostPull "Tractor Pull", SignpostKite "Kite Hill".
- **`Lines`:** HostFairGames "The fair's games are open! Fill your Fair Card for a prize."; HostFeatured "This week the {game} counts double on your Fair Card!".
- **`Copy`** (keys; the designer may change words, never keys):
  - Chip: GoalFairCard "Fair Card · {n} of {total}", DoneFairCard "Full card! +{prize}".
  - Card: CardTitle "Fair Card", CardPrize "Full card: {prize}", CardTomorrow "Tomorrow: {prize}", CardNew "New card in {time}", CardFull "Full! New card in {time}", CardShowMe "Show me", CardFirst "Your Fair Card! {n} of {total}", CardFeatured "×2 this week", CardDucks "{n} of 5 found".
  - Bubble: ButtonRace "Race", ButtonPull "Pull", ButtonFly "Fly", ButtonGuess "Guess", ButtonCheer "Cheer", ButtonPat "Pat", ButtonSplash "Splash", ButtonSit "Sit", ButtonRide "Ride", LineToday "Today: a punch", LinePunched "Punched today · best {mark}", LineNextRace "Next race in {time}", LineBoats "{n} boats ready", LineGuessed "Revealed at the weigh-off in {time}", LineGuessTomorrow "New pumpkin in {time}", LinePaused "After the Grand Weigh-Off".
  - Panels: RaceGo "Paddle!", RaceSteady "Steady!", RacePlace "{place} · {time}", PullCount "Pull {n} of 3 · {load} pumpkins", GustComing "Gust coming!", KiteLeft "{time} left", GuessQuestion "How heavy is {grower}'s pumpkin?", GuessLbs "{lbs} lbs".
  - Result: ResultBestToday "Best today: {mark}", ResultBest "Personal best!", ResultPunch "Punched!", ResultPunched "Already punched today", ResultOut "Out of time", ResultAgain "Again", ResultDone "Done".
  - Guess reveal: GuessReveal "It weighed {true} lbs. You guessed {guess}: {off} lbs off. {band}", GuessRevealExact "It weighed {true} lbs. You guessed it exactly. Spot on!".
  - Ducks: DuckParade "Duck parade!".
- **`Attributes`:** every name in Data Flow. **`Tags`:** + GameStart, GameSign, DuckSpot, DuckHome, PropReaction, SitSpot, RideSpot. **Glyphs:** Emoji 12 or older; stars are images, not ★ text.

**Portraits** (Game Master renders and uploads; non-zero ids, preload Success): Items FairCard, Pennant (white, tinted per game), PennantStar, Game_guess, Game_ducks, Game_regatta, Game_pull, Game_kite, Duckling, Area_fair, Area_farm, Area_fields, Area_hill, Kite_plain, Kite_frosted, Kite_golden, Kite_moonlit, Kite_jack. That is 18.

## Player Data

Store: `GiantPumpkinPlayer_v1` (unchanged name). Schema **v4, additive**.

```lua
local SCHEMA_VERSION = 4
export type FairCard = {
	day: number,      -- the UTC day (season clock) this card is for; 0 = none yet
	holes: number,    -- holes punched that day (0..FairCard.Holes)
	punched: number,  -- bitmask of the games punched that day (bit g-1 = Content.FairGames[g])
	prizeDay: number, -- the UTC day whose full-card prize was paid; 0 = never
	introDay: number, -- the UTC day of the first punch (the card's introduction); 0 = not yet
}
export type FairGuess = {
	day: number,      -- the UTC day of the last guess; 0 = never
	lbs: number,      -- that guess, whole lbs
	trueLbs: number,  -- the mystery pumpkin's weight it is judged against
	revealAt: number, -- os.time() of the weigh-off end it waits for; 0 = revealed
}
export type FairDucks = {
	day: number,      -- the UTC day the masks are for; 0 = never
	found: number,    -- bitmask of that day's ducklings found (bit i-1 = duckling i)
	home: number,     -- bitmask of that day's ducklings home
	fullDays: number, -- days with all five home (pennants at 1/3/7, the keepsake at 7)
}
export type Fair = { card: FairCard, guess: FairGuess, ducks: FairDucks }
-- Profile gains: fair: Fair; pennants: { [string]: boolean } (set, "<gameId>_<tier>");
-- bests: { [string]: number } (whole map, gameId -> best mark in the game's unit)
-- DEFAULTS gains: fair = all zeros, pennants = {}, bests = {}
MIGRATIONS[3] = function(old: any): any -- v3 -> v4: adds fair, pennants and bests; changes nothing else
	if type(old.fair) ~= "table" then old.fair = emptyFair() end -- fresh tables, never DEFAULTS
	if type(old.pennants) ~= "table" then old.pennants = {} end
	if type(old.bests) ~= "table" then old.bests = {} end
	old.SCHEMA_VERSION = 4
	return old
end
-- MIGRATIONS[1] and [2] unchanged.
```

**PlayerData changes** (the save path is untouched):
- `SET_FIELDS` + pennants;
- `WHOLE_MAP_FIELDS` + bests (a 0 best, such as "0 lbs off", is kept; a missing key means none);
- `SEED_NESTED_FIELDS` + "fair";
- `devSession` shows the fair block;
- the header's writers + FairCardService, GuessService and DucklingService.

`reconcile` already handles nested whole-number tables, sets and whole maps.

**Every new field read and written:**

| Field | Written by | Read by |
|---|---|---|
| fair.card | FairCardService (recordResult, one update) | FairCardService.publishPlayer |
| fair.guess | GuessService (the guess); FairCardService via the reveal's `extra` | GuessService (reveal pass, join) |
| fair.ducks | DucklingService (each find); FairCardService via the homecoming's `extra` | DucklingService |
| pennants, bests | FairCardService | FairCardService (attributes, signs, rail) |
| keepsakes ("duckling") | FairCardService via DucklingService's `extra` (S6) | DucklingService (`DuckKeepsake`) |

**What an old save becomes.**
- A v3 profile loads on a v4 server, migrates once with every v3 field equal, and is written back as v4.
- v2 and v1 profiles migrate 1 → 2 → 3 → 4 in one load.
- **The live Drop 4 build reads a v4 save as `OUTCOME_NEWER`**:
  - DataState is "Unsaved" and nothing saves;
  - developer-product receipts wait, never lost or doubled, until a v4 server serves them.

  After the Drop 5 release, restoring the Drop 4 version is therefore not an undo for anyone who played Drop 5. The undo is the Audience switch (Private) plus a roll-forward. Restart servers right after Alt+P.
- Unsure about the schema: **no.** It is one additive migration with drills and schema-guard S2/S3 (`MIGRATIONS[3]` satisfies `hasMigrationFrom(3)`).

**Drills** (Game Master and luau-scripter, Studio play, `drills-d5.md`):
- **D17, the migration.**
  - *On the live Drop 4 code, before the scripter's first edit:*
    - capture a v3 profile written by Drop 4's code path (DevDataMode "Store", DevStoreTag "d17"), with a planted Prize, a weigh-off entered and keepsakes, as `drills/fixtures/d17-v3-profile.json`;
    - rejoin raw with SCHEMA_VERSION 4. Expect "Unsaved", Newer, SaveNow refused, and PeekStore still at 4.
  - *On the v4 build:*
    - d17 migrates with every v3 field equal (settle fields aside), fair zeros, pennants {}, bests {}, SCHEMA_VERSION 4, SaveNow "saved";
    - the d12 v2 fixture and the d10 v1 fixture migrate to 4 in one load;
    - a raw v5 profile loads read-only;
    - mirror-gate S2/S3 pass.
- **D18, card rules** (Memory; DevSeasonClock; DevHooks `Fair Result <gameId> <mark>`):
  - a clear punches once per game per day, and a second clear the same day does not;
  - the featured game punches 2;
  - the fourth hole pays the day's prize once: a rejoin and a repeat clear pay nothing more;
  - 00:00 UTC rolls the card: clears at 23:59:59 and 00:00:01 land on two cards;
  - pennants pay once ever (100/250/500), and bests keep the better;
  - an unwritable profile records nothing;
  - coins, seeds, punch and pennant land in one update (PeekStore after one SaveNow);
  - the race row resolves to the week's variety, and outside the season to 2 Lumina.
- **D19, the regatta:**
  - the judge's four kinds at their edges;
  - a fixed 47-tap script at Δ 0.80 finishes in 37.7 s ± 0.1, the same with a constant 200 ms delay and with ±80 ms jitter (no tier changes);
  - racers finish at their paces;
  - a stopped paddler reaches DNF at 150 s;
  - places sort; a leaver gets DNF;
  - gathering ends early when everyone near is in a lane;
  - the 7th starter waits for the next race.
- **D20, the pull (S1):** a scripted down/up timeline equals the reference result; the grace band; the red stall; full-pull tiers per load; the mark is total feet.
- **D21, the kite (S2):**
  - the same perfect script started at four wind phases reaches equal heights within 1 ft;
  - a 250-ms delayed script loses no tier;
  - looks are gated by the Index.
- **D22, guess:**
  - one guess per day;
  - the reveal at the round end (DevContestRoundSeconds 60) and at the next join;
  - the punch only the same day;
  - closed after the day's last useful boundary;
  - band edges at exactly 20, 10, 5 and 2%;
  - an attribute census shows the true weight never published before a reveal.
- **D23, ducks:**
  - spots deterministic for a day, with the area rules;
  - a find at 8 studs or less, home at 12 or less;
  - kept across a same-day rejoin, reset by a new day;
  - the parade window;
  - fullDays gives pennants at 1, 3 and 7 and the keepsake at 7 (S6).
- **D24, the season ties:** the featured index across the anchor weeks, and the finale pause refusing starts and guesses.
- **Re-runs:**
  - D1 (with fair values);
  - D4 and D5 (receipts on v4 profiles);
  - D7 (ribbons);
  - D9 (signs, after the hedge strips and the spawn mark);
  - D11 (a contest round);
  - D13 (the Prize rules unchanged on v4).

## Monetization and Policy

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none new | — | ProcessReceipt, the ledger, pass effects and the 7 product and pass ids are unchanged | unchanged | none |

- There is no pricing gate this drop.
- Every game is free.
- No game, prize or pennant is sold, sped up or randomised for Robux.
- Countdowns ("Next race 0:08", "New card in 9 h", "Revealed in 6:10") time real events and never sit beside a Robux price. The card panel and the game panels are separate from the Treats tab, and the compact card on the Ribbons tab has no countdown.

## World Layout

**Ground and lighting.**
- Terrain stays the d3-12 recipe. `world/d5-12-terrain.luau` (MODE "build" / "clear") adds three pieces, with the FillBlock "−2" rule of decision 10:
  - the Mill Pond's water;
  - the Kite Hill track (Ground, 8 wide);
  - the pull lanes' access track (Ground, 8 wide).

  Its "clear" restores the original material in those regions, proved by a cell-sample hash.
- StreamingEnabled stays off: 867 parts at most plus Terrain, under B8's 1,200 rule.
- Global lighting is unchanged. There is no new PointLight (18 stay); new things glow only by Neon, and nothing new needs to glow.
- The build method is Drop 4's: `world/d5-90-install.luau` with status, apply, undo and finalize, staged in `ServerStorage.Drop5Stage` (attributes `D5`, `SwapTags`; no live tag), with a round trip against `world/d5-01-baseline.json`. Every property change to an existing piece (CanCollide, CollisionFidelity, a re-pose) is a recorded row, and every write chunk asserts the GameId and PlaceId.

### The Mill Pond  (Workspace.Map.GlasshouseGarden.MillPond)

- **Position:** the pond is centred at (134, 0, 102), Terrain water at x 98..170, z 68..136 (72 × 68), surface y 0, 4 deep, with a 2-cell Sand bank. Built area: x 84..178, z 58..150, inside Bounds x 78..178, z 58..150.
- **District:** Status "Open". The gate moves from `Edge` into `GlasshouseGarden.Entrance`, and the rest of `Edge` becomes `Border`, as FestivalField did.
- **Colours:**
  - dock planks #b98a5a and posts #6e4527;
  - ropes #f3e3c3 and floats #d0453a / #f3e3c3;
  - banner #d0453a with cream #f3e3c3;
  - hay #d9b95f;
  - water #5f9fb4 (the recipe's water colour).
- **Lighting:** none new.
- **Parts:** 11 existing + 8 new = 19 (line 25).
- **Voxel assets:**
  - existing: FarmGate, the HayBench union source, Hedgerow, PumpkinBoat (concept; client prop);
  - to author:
    - Dock (1-stud grid, 6 × 1 × 64 planks on posts);
    - LaneRopes (0.5 grid, 7 lines of 68 studs with floats every 4; ropes 0.5 thick read as rope, not beams);
    - FinishBanner (posts on a 1-stud grid, 7.5 tall; banner on a 0.5 grid, 56 × 2);
    - RegattaSign (1-stud board, 6 × 4 × 0.4, single colour, on stakes).
  - Assets: none inserted.
- **Connections:** the GlasshousePath (x 86..94) → the gate opening at (90, 0, 58.5), 12 wide, centred → a grass bank x 82..90 → the Dock's north end at (93, 1, 70).

| Name (under GlasshouseGarden) | Shape, size | Position | Notes |
|---|---|---|---|
| Entrance.FarmGate.Posts | existing union | (90, 2.75, 58.5) | **CollisionFidelity PreciseConvexDecomposition** (recorded row; W5) |
| Entrance.Gate | existing leaf | swung open inside, along x 84.5, z 58.5..68.5 | a recorded re-pose; always open |
| Border.Hedge_West / Hedge_InnerEast | existing | x 81 / x 174 | **CanCollide true** (W6): the west edge is now closed by a solid hedge |
| MillPond.Dock (Planks + Posts) | unions, 6 × 1 × 64 | x 90..96, z 70..134, top y 1 | Attachments: StartPromptAnchor (93, 2.5, 72) with StartPrompt (GameStart, GameId "regatta"); Lane1Start..Lane6Start (102, 0.5, laneZ) facing +X; Lane1Exit..Lane6Exit (93, 1.5, laneZ); GameCamera (80, 14, 102) looking +X; PondCentre (134, 0, 102); DockBoardAnchor (93, 9, 76) with DockBoard (BillboardGui) |
| MillPond.LaneRopes (Ropes + Floats) | unions | ropes at z 72, 82, 92, 102, 112, 122, 132 from x 98 to 168, y 0.25 | lane centres z 77, 87, 97, 107, 117, 127; CanCollide false |
| MillPond.FinishBanner (Posts + Banner) | unions | posts (166.5, 0, 70) and (166.5, 0, 134); banner y 5.5..7.5 | **7.5 tall, the most inside the cone** (≤ 8); the posts collide |
| MillPond.HayBenches | one union, two benches 6 × 2 × 2 | (112, 0, 64) and (140, 0, 64), facing +Z | SitSpot1..4 (two per bench); collide |
| MillPond.RegattaSign | Part, 6 × 4 × 0.4 | (96.5, 0, 66) on stakes, face toward −Z (the gate) | GameSign, GameId "regatta"; `SignGui` |

- **Character.** A working mill pond with six roped lanes and a dock, where giant-pumpkin boats race under the windmill's gaze.
- **Life:**
  - ambient: racers' boats bob at the start while a race gathers; ripples; spectators on the benches;
  - reactive: your boat surges and splashes on each good stroke, and the dock board counts the next race.
- **Keep-clear.** The cone covers the pond's north-east (lanes 1-3 east of x 129-163). Everything there is 8 studs or less: the water, the ropes, boats with seated avatars (about 6), the banner (7.5). The benches are 2 studs.

### The pull lanes  (Workspace.Map.Countryside.Near.PullLanes; S1)

- **Position:** lanes run west (−X) toward the farmstead in the tractor field's north half, x 14..70, z −122..−146, ground y 0 (Mud). The big tractor keeps its lap on the south half (TractorRoute along z −116, unchanged).
- **Colours:** chalk #f3efe6; boards #8a5a35 with dark numbers #4a2e1a; tractors red #d0453a with wheels #3a3a36; sled #8a5a35; bunting #d0453a / #f3e3c3.
- **Parts:** 14 new in Near.
- **Voxel assets:**
  - existing: PedalTractor (static variant: Body with Trim merged, plus Wheels = 2), PullSled (static: Sled = 1);
  - to author: ChalkLines (0.5 grid), DistanceBoards (1-stud, 5 boards of 2 × 2 on stakes), FullPullBunting (posts on a 1-stud grid, pennants on 0.5), PullSign (single-colour Part).
- **Connections:** the access track, Terrain Ground 8 wide, runs from the north walk's east end (73, 0, −48) north along x 73 to (73, 0, −122). It passes 3 studs east of Corn_E1 (x 66) and west of the field's corn ring (x 78). It enters through **a 10-wide gap in `FieldFences.FieldFence_TractorField_S` at x 68..78** (union rebuilt, 0 parts) to the lanes' east ends.

| Name | Shape, size | Position | Notes |
|---|---|---|---|
| ChalkLines | union | lines at z −122, −130, −138, −146 from x 12 to 70, y 0.1 | inert. Attachments: Lane1Start..Lane3Start (70, 1, −126 / −134 / −142), each with StartPrompt (GameStart, GameId "pull", Lane k); Lane1Exit..3 (74, 1, laneZ); GameCamera (40, 12, −112) looking −Z |
| Tractor1..3 (Body, Wheels) | unions | (62, 0, laneZ), facing −X | the idle tractors; each client hides a busy lane's set and draws the moving copy |
| Sled1..3 | unions | (67.5, 0, laneZ) | — |
| DistanceBoards | union | stakes along z −121.5 at x 56, 46, 36, 26, 16 ("10" … "50") | 2 tall |
| FullPullBunting | union | posts (16, 0, −121) and (16, 0, −147), pennants y 5..6 | not prefixed BuntingLine (no sway) |
| PullSign | Part 6 × 4 × 0.4 | (74, 0, −134), face +X | GameSign, GameId "pull"; within 9 studs of all three prompts |

- **Character.** A chalked pulling ground on a working field, with pedal tractors lined up at the start.
- **Life:**
  - ambient: the big tractor laps the south half;
  - reactive: your sled crawls west in CartDust with your pumpkins aboard.
- **Keep-clear.** The field is north of the camera axis and behind its line (x ≤ 70, z ≤ −110), so it is outside the cone.

### Kite Hill  (Workspace.Map.Countryside.Middle.KiteHill; S2) and the way there

- **The East stubble gate (W5).** `Countryside.Near.FieldFences.Field_GatePosts_EastStubble` (a 4.5-stud post line) is replaced by `Field_Gate_EastStubble` (the FarmGate model: Posts union, **Precise**, a 10-wide opening at z −5..5 centred on (97, 0, 0); its leaf `GateOpen` stands open inside). The stubble's west fence run is rebuilt to meet it. +1 part (the leaf).
- **The track:**
  - Terrain Ground, 8 wide, from (100, 0, 0) south-east to (155, 0, 50);
  - through a 10-wide gap where it crosses the East stubble's field fence (union rebuilt, 0 parts);
  - then to the hill's west foot at (274, 0, 150).
  - About 229 studs, flat, inside the cone at Terrain height.
- **The steps.** Three flights on the hill's west face at z 148..154, 6 wide. Each has 8 rises of 1 stud on 2-stud treads (a 16-stud run) with 1-stud cheeks; landings are at least 4 studs.
  - Flight 1: x 274..290, y 0 → 8.
  - Flight 2: x 294..310, y 8 → 16.
  - Flight 3: x 314..330, y 16 → 24.
  - The world-builder fits each flight to the measured terrain (D9's smoothed tier edges) within ±4 studs in x, cutting the ramp under a flight with Air if needed.
  - **The steps are one union per material, CollisionFidelity PreciseConvexDecomposition.**
  - **Proof:** a no-jump path agent (radius 2, height 5) reaches `KiteSign` from the stubble gate front, and a character walk goes up without a jump.
- **The summit:** x 330..390, z 131..179 at y 24; the windmill at (360, 24, 155).
- **Colours:** steps #8a5a35 and cheeks #6e4527; the stand #b98a5a; the rack in the five kite colours; the bench hay #d9b95f.
- **Parts:** Middle 42 + 6 = 48 (line 70).
- **Voxel assets:** existing Kite (client prop: Sail, plus Spars and Tail merged as Frame = 2), HayBench; to author: Steps and StepCheeks (1-stud grid), KiteStand (0.5 grid, 4 × 5 × 2), KiteRack (0.5 grid), KiteSign.

| Name (under KiteHill) | Shape | Position | Notes |
|---|---|---|---|
| Steps, StepCheeks | unions | as above | Precise; collide |
| KiteStand | union | (338, 24, 144) | Attachments: StartPromptAnchor (337, 25.5, 146) with StartPrompt (GameStart, GameId "kite"); FlyerSpot1..6 at x 338, z 156, 160, 164, 168, 172, 176, facing +X; GameCamera (326, 30, 166) looking +X and up |
| KiteRack | union | on the stand | the five looks as a pick-from-list picture |
| KiteBench | union | (334, 24, 136), facing −X (the lookout back at the fair) | SitSpot1..2 |
| KiteSign | Part 6 × 4 × 0.4 | (333, 24, 150), face −X (the steps' top) | GameSign, GameId "kite" |

- **Character.** A windy summit with a kite stand and a bench, looking back over the whole fair.
- **Life:**
  - ambient: the sails turn and spin up before each gust;
  - reactive: your kite climbs on the lift band and GustStreaks stream past.
- **Keep-clear.** The summit is at least 337 studs from the WeighCameraMark: backdrop (board #7). The steps (8 studs per flight) start 312 studs out, also backdrop.

### Guess the Weight  (Workspace.Map.FestivalField.GuessStand)

- **Position:** the cart is centred at (105, 0, −82), east of the FieldPath and 23 studs inside the gate.
  - It stands 3.6 studs from Border.Bales (x 100..104, z −72.7..−63.3) and 3 or more from the WeekRaceBoard (base (99, 0, −96)).
  - With an 11.4-stud pumpkin the footprint is x 99..111, z −88..−76, outside the cone (at x 105 the cone's half-width is 60.2; |z| ≥ 76).
- **Colours:** the cart as the growers' trolleys; the stake card cream #f3e3c3 with a brown "?" #4a2e1a.
- **Parts:** FestivalField 54 + 4 = 58 (69 at worst, of 75).
- **Voxel assets:** existing TrolleyCart (2 unions) and GuessTag (the stake card, 1); to author GuessSign (single-colour Part). The mystery pumpkin is runtime (GuessService, Templates.Pumpkin, 5 parts).

| Name | Shape | Position | Notes |
|---|---|---|---|
| StandCart (2 unions) | the TrolleyCart model | (105, 0, −82) | Attachments: PumpkinMark (105, 1.5, −82); GuessAnchor (97.5, 1, −82) with StartPrompt (GameStart, GameId "guess"); GameCamera (90, 9, −70) |
| Stake | GuessTag union, 2.5 × 3.5 × 0.5 | (98.5, 0, −79), face −X | `StakeGui.{Question, RevealLabel}`; the client flips it for the guesser only |
| GuessSign | Part 6 × 4 × 0.4 | (97, 0, −76), face +Z (toward the gate) | GameSign, GameId "guess" |

- **Character.** The show field's guess-the-weight cart: a mystery giant with a "?" on its stake, next to the season's giants.
- **Life:**
  - ambient: the day's pumpkin changes at 00:00 UTC;
  - reactive: your reveal flips the card with the weigh-in's ticks.

### Lost Ducklings  (Workspace.Map.Countryside.Near.DuckPond and DuckSpots)

| Name | Shape | Position | Notes |
|---|---|---|---|
| DuckPond.NestBox (Box, Roof) | the DuckHouse concept, 2.5 × 4 × 2.5 | (−3, 0, −143) on the pond's south bank, facing +Z | GameSign (GameId "ducks"; its SignGui shows "{n} of 5 home today"). Attachments: HomeMark (−3, 0.5, −149) (DuckHome); PondReactAnchor (6, 1, −146) with ReactPrompt (PropReaction "Pond") |
| DuckPond.MotherDuck | the Duck concept re-authored on a 0.25 grid, 1 union | (−1, 0.2, −148) | static, beside the nest |
| DuckSpots | an inert 1 × 1 × 1 holder Part | (0, −2, −120), underground, CanCollide, CanQuery and CanTouch false | Attachments Spot01..Spot16 (tag DuckSpot; attributes SpotIndex, Area), each on reachable ground within 2 studs of its prop and 4 or more from a Trail route |

The 16 spots:

| # | Prop | Area |
|---|---|---|
| 1 | the green's north picnic | fair |
| 2 | the green's south picnic | fair |
| 3 | the stall yard's corn | fair |
| 4 | the Records Board's foot | fair |
| 5 | the arch's pumpkin piles | fair |
| 6 | the Prize Field's hay bench | fair |
| 7 | the orchard's north picnic | fair |
| 8 | the Mill Pond's far bank | fair |
| 9 | the barn door, inside the yard | farm |
| 10 | the cow paddock, by its new gap | farm |
| 11 | the tractor field's west end | farm |
| 12 | the south bales (−100, 140) | fields |
| 13 | the south corn scarecrow (40, 160), by **a new 8-wide gap in the SouthCorn fence** | fields |
| 14 | the south-west scarecrow (−150, 130) | fields |
| 15 | the East stubble bales (130, −20) | fields |
| 16 | the windmill door (353, 24, 153) | hill |

**Proof:** a no-jump route from the green to every spot.
- **Parts:** 4 new in Near.
- **Character.** The farm pond's mother duck and her nest, waiting for five wanderers each day.
- **Life:**
  - ambient: the three pond ducks loop, and the mother bobs;
  - reactive: a found duckling peeps and hops into your line, and the parade splashes home.

### The Orchard  (Workspace.Map.MarketLane; Status "Open")

- **Position:** Bounds x −190..−124, z −30..60. The road (z 8..22) stays the cart's and stays clear.
- **Apple rows** run on a 10-stud spacing from x −182 to −132:
  - north plot: rows at z −8 and −22;
  - south plot: rows at z 36 and 50.

  Each plot's trees are three unions: Trunks_<plot>, Canopies_<plot> and Apples_<plot>, 6 in all, from the AppleTree concept.
- **Picnic_North** (Blanket and Basket, 5 × 4) sits at (−150, 0, −15) and **Picnic_South** at (−150, 0, 43), each with SitSpot1..2 (4 parts).
- `Edge` becomes `Border`:
  - FenceRun_NorthPlot and FenceRun_SouthPlot are rebuilt with an 8-wide gap at x −154..−146 (0 parts);
  - Bales_NorthPlot moves to (−186, 0, −15) and Bales_SouthPlot to (−186, 0, 43), both **CanCollide true** (W7).
- **Colours:** trunks #6e4527, canopies #6f9a42 / #84ab4f, apples #d0453a, blanket #d0453a / #f3e3c3, basket #b98a5a.
- **Parts:** 7 + 10 = 17 (line 20). No tree stands within 17 studs of the road's centre (B5 zone 6).
- **Character.** A quiet orchard either side of the road the cart rolls in on.
- **Life:**
  - ambient: the cart passes between the rows;
  - reactive: sit on a blanket; some days a duckling hides there.

### Plots 7 and 8  (Workspace.Map.MorePatches; Status stays "Reserved")

- Each plot gets FenceRun_Left (x −107), FenceRun_Right (x −69) and FenceRun_Back (z −98 / +98), split-rail and 3 tall, closing all four sides with the existing front stubs and the **closed** FarmGate. The Box gate posts stay Box: a closed gate is a wall (#56 closes this way, decision W5).
- **HayWagon** (Wagon and Hay; the HayTrailer concept, 2 unions) stands at (−88, 0, −76) and (−88, 0, 76).
- The walk-through Bale becomes **CanCollide true** (W7).
- **Parts:** 15 + 10 = 25 (line 30).
- The 6-stud lane between Plot 7 and Patch 1 (x −69..−63) stays open: it is the no-jump way to the farm.

### The signpost  (Workspace.Map.Hub.Signpost; #48)

- The four boards are rebuilt at 6 × 2 × 0.4 (from 3.6 × 1.4), with WordLabels at canvas size 64 or more.
- Three boards are added: **Board_Regatta** "Mill Pond" (bearing to the GlasshousePath), **Board_Pull** "Tractor Pull" (to the access track), **Board_Kite** "Kite Hill" (to the stubble gate). Each is a single-colour Part with FrontGui and BackGui (Picture and WordLabel), and FairCardService writes their words.
- The post grows to 12 tall to stack seven boards. It stands behind the WeighCameraMark (x 15 < 19), so it is never in the shot.
- **Parts:** +3 in the Hub.
- **Proof:** every board's word is at least 14 px from 12 studs at 844x390 (Test 5 projection).

### The fixes (audit D1-D11, buglist #48, #52, #54, #56)

| # | Piece | Fix | Parts | Proof |
|---|---|---|---|---|
| W1 (D1, #54) | Tree belts behind every patch | Delete AutumnTree_02, 04, 06, 08, 10 (north) and 12, 14, 16, 18, 20 (south). Then the camera test: at each patch's slots 3-5, the default camera (12.5 behind, 9 up) over yaw ±30° toward the gate. Any canopy still holding a test camera is moved up to 4 studs outward or deleted | −20 | 0 camera positions inside a canopy |
| W2 (D2) | Doubled voxel cells in Barn, Poplar, AutumnTree, FairArch, Farmhouse, Tractor, CartPony, Scarecrow | Drop the duplicate cell from the lower-priority part in each JSON. Rebuild only the affected unions in place, keeping names, pivots, PivotOffsets, attributes, tags and children. **The FairArch's SignBoard (with its SignGui) is not rebuilt** (decision 17) | 0 | 0 duplicate cells in the 8 JSONs; captures of the barn corner and a poplar base |
| W3 (D3) | The road copse | Delete AutumnTree_22, 23 and 24 (AutumnTree_21 stays) | −6 | a clean poplar avenue; no trunk on the south walk |
| W4 (D4, #54) | Fairgoer4 and the growers | Fairgoer4's home goes to (−10, 1, −37), facing the board, beside it, with non-colliding torsos (decision 25 #2). The growers go to (58, 1, 12), (58, 1, 20) and (58, 1, 28), trolleys 3 studs behind at x 61 | 0 | 36 board sightlines clear; zone 3 at 4 studs or more (the closest route passes 4.9 from Fairgoer4); Test 4 g rays; the A3 capture |
| W5 (D5, #56) | Box-sealed gates | **Precise:** the Glasshouse gate (opened), the new East stubble gate, both race boards' Posts. **Box kept:** Plots 7-8 (closed by design) | +1 (the stubble leaf) | rays across each opened gap hit only posts |
| W6 (D6) | Closed places | Glasshouse opened (the Mill Pond, a solid west hedge); Market Lane opened (the orchard); Plots 7-8 closed properly | (in the areas) | zone 5 per district |
| W7 (D7) | Decor collision | B5's rule restated below. Solid now: every hay bale in the fair (patch HayBaleStack ×6, FreeDecor HayBale ×6, the MorePatches bales ×2, the MarketLane bales ×2), every game piece, the paddock and field gaps | 0 | Trail re-runs; the decor clause |
| W8 (D8) | Invisible walls at ±600 | `Countryside.Far.RoadEnd`: a closed FarmGate (Posts, Gate) across the road at (−596, 0, 52.7), with RoadFence_North and RoadFence_South (split-rail, 20 each). `Far.EdgeHedge_<side>`: a Hedgerow union just inside each wall where the terrain scan shows a hill crossing within the clear range (east at x 596, z −60..60 for certain; at most one more per side). The walls stay behind them | ≤ +8 | captures from the road and the east hill: a reason to stop |
| W9 (D9) | Climbable hills | Kept; the summit is now a place with steps | — | — |
| W10 (D10) | Four headless furniture scarecrows | Rebuild the affected Middle-ring furniture sector unions with the Scarecrow model's head and hat | 0 | capture 28 re-shot |
| W11 (D11, #54) | Jumpable hedge strips; the blank spawn pad | `Patches.HedgeStrip_12/23/45/56` rebuilt 3 × 8.5 × 50 (JumpHeight 7.2 no longer clears them). `Hub.SpawnPumpkinMark`: a flat voxel pumpkin (0.5 grid, 4 × 0.2 × 4, #f0841c / #db7100), inert, on the pad's top; the old illegible decal gets Transparency 1 (a recorded row) | +1 | Test 4 c arrival frames (plot 1 still in place, coverage limits); a capture of the pad |
| W12 (#48) | Small sign words | The signpost above; the Records Board's rows to 52 or more on its canvas with shorter rows (Text.BoardRow keeps its arguments and may drop the trailing crop, since string.format ignores extras); the race boards' Sub to 32 (buglist #62, folded) | 0 | 14 px from the audience spot |
| W13 (#52) | The cart and the corn | `Hub.Decor.CornStalks_02` to (−49, 1, 8); `Countryside.Near.Rows.PumpkinRow_02` to z 27 | 0 | Test 4 e cart sweep: only floors and Terrain |
| W14 (D12) | Edit-state look | No change (no player effect) | — | — |
| W15 | Access for the games | Gaps (unions rebuilt, 0 parts): FieldFence_TractorField_S, the East stubble's crossing, the SouthCorn fence, the paddock's yard side | 0 | the no-jump routes of A11 and the duck spots |

**B5's decor rule, restated (decision 11 extended).**
- In the fair (the core, the patches, the districts and every game place), any prop a player can walk into collides. This covers bales, benches, game pieces, fences and posts.
- Plants (corn, hedges' leaves outside the patch strips, trees, flowers), flat decor (blankets) and the countryside's scenery stay walk-through, except the pieces a game, a seat or a gate uses.
- No non-colliding piece taller than 1 stud with its lowest point under 7 studs may stand within 4 studs of a Trail route. The new routes join the route list.

### SpawnLocation

`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0) is unchanged (LookVector +X, the stage), now with the pumpkin mark on top. Players are still placed at their patch's ArrivalPoint, and the arrival frame is unchanged except for the taller hedge strips (Test 4 c).

### Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| GameStart | Attachment | GlasshouseGarden 1, FestivalField 1, Countryside.Near 3 (S1), Countryside.Middle 1 (S2) | 6 | GameId: string = "regatta", "guess", "pull" or "kite"; Lane: number = 1..3 (pull only) | FairRoundService reach; FairPlay's bubble; holds StartPrompt | world-builder |
| GameSign | BasePart | the same four places, plus Countryside.Near (NestBox) | 5 | GameId: string | FairCardService writes SignGui; the Show me trail target | world-builder |
| DuckSpot | Attachment | Countryside.Near (DuckSpots holder) | 16 | SpotIndex: number = 1..16; Area: string = "fair", "farm", "fields" or "hill" | DucklingService, Ducklings | world-builder |
| DuckHome | Attachment | Countryside.Near (NestBox) | 1 | none | home distance | world-builder |
| PropReaction | Attachment | Countryside.Near (cows 4, pond 1) | 5 | ReactKind: string = "Cow" or "Pond" | PropLife; holds ReactPrompt | world-builder |
| SitSpot | Attachment | Hub 8 (green picnics 4, stacks 4), FestivalField 4, GlasshouseGarden 4, MarketLane 4, Countryside.Middle 2 | 22 | SitGroup: string (one per bench or blanket) | PropLife; holds SitPrompt | world-builder |
| RideSpot | Attachment | Countryside.Near (the HayTrailer) | 1 (S3) | none | PropLife ride | world-builder |
| Patch, PatchSlot, FreePatchDecor, FairNpc, GrowerPumpkin, CameraPoint, CountryMover, PrizeBed | as Drop 4 | unchanged | unchanged | unchanged | unchanged | unchanged |
| SeasonalDecor | Model or Union | + the orchard's canopies and apples | the builder reports the new number | none | the seasonal inventory | world-builder |

Every prompt is Style Custom, KeyboardKeyCode E, GamepadKeyCode ButtonX, RequiresLineOfSight false, MaxActivationDistance 12, HoldDuration 0 and Enabled false; the client enables only the focused one. There is no tag under ServerStorage, ever (the staged pieces carry `SwapTags`), and no new name collides with the reserved names (B5).

## UI Brief

- **Global rules.** Scale sizing, targets of 44 px or more, text of 14 px or more at 844x390 and 667x375, no TextBox, no Offset on major elements, CoreUISafeInsets.
- **New ScreenGuis.** **GameGui** (DisplayOrder 25: above ActionGui 20, below the satchel and stall at 30 and MomentGui at 40) and **CardGui** (DisplayOrder 35), both ResetOnSpawn false.
- **Ownership.** The scripter wires the Names below. The experience-designer builds them in build mode, with Assets.Props, Assets.Fx, the world GUIs and the handoff. The ui-designer polishes after review. ButtonFeel gains both ScreenGuis.

| Job | Stable Names | Notes |
|---|---|---|
| Game panel | `GameGui.Panel.{Portrait, Title, Line}`; `.Regatta.{Standings.Lane1..Lane6 (dots), FinishLine, TimeLabel, PlaceLabel, Steady}`; `.Pull.{Dial.{Arc, Green, Red, Needle}, FeetLabel, PullLabel}`; `.Kite.{HeightLabel, TimeLabel, GustCue}`; `.Guess.{Question, Steelyard.{Beam, Marks, Weight}, LbsLabel, MinusButton, PlusButton, GuessButton, StatusLabel}` | Top centre, under the 58 px band. The Guess panel sits left of centre so the pumpkin shows on the right. Weight, Minus, Plus and Guess are 44 px or more |
| Big button | `GameGui.BigButton.{Label, Ring, PopScale}` | About 118 px, centred in the jump zone (`Bubble.JumpZonePxAt390`); Ring is the paddle ring (green from 0.70 s) |
| Kite slider | `GameGui.Slider.{Track, Band, Thumb}` | Right side, inset 40 px or more from the edge, 60% of the height; Thumb 44 px or more |
| Leave | `GameGui.LeaveButton` | Top right below the band; 44 px or more; a drawn ×, not U+2715 |
| Result card | `GameGui.Result.{Title, MarkLabel, BestLabel, PlaceLabel, Pennant.{Flag, Star1, Star2, Star3}, PunchLine, AgainButton, DoneButton}` | Centre; buttons 44 px or more |
| Card panel | `CardGui.Panel.{Title, Holes.Hole1..Hole4.{Picture, Empty, PopScale}, Prize.{Portrait, Label, Tomorrow}, NewCard, Games.Tile_guess / Tile_ducks / Tile_regatta / Tile_pull / Tile_kite.{Picture, Tick, Featured, StatusLabel, Pennants.P1..P3, ShowMe}, Games.Tile_ducks.Areas.Area_fair / farm / fields / hill, CloseButton}` | A panel (ClientState "Card"); tiles 64 px or more; ShowMe 44 px or more; scrolls at 667x375 (inset None, padding as decision 16's flicker fix) |
| Punch moment | `CardGui.Punch.{Holes.Hole1..Hole4.{Picture, PopScale}, Crumbs, Glow}` | Top left, clear of the purse and the chip |
| Bubble | `ActionGui.Bubble.Buttons.GameButton.{Portrait, Label, StatusLabel, KeyHint}`, `.LookButton.Portrait` (kite), `.CheerButton` (S4), `.PropButton.{Label, KeyHint}` | Modes Game, Prop, Cheer |
| Ribbons tab | `SatchelGui.Satchel.Pages.RibbonsPage.FairCard.{Holes.Hole1..Hole4, PrizeLabel, OpenButton}` | At the page's top; no countdown |
| Gate rail | `PatchN.Gate.RibbonRail.RailBoard.<RailFront and RailBack>.Pennants.Pennant_<gameId>.{Flag, Star1..Star3, PopScale}` | Server writes Visible and stars; the client pops; the re-layout keeps room for build 2's keepsake slot |
| Signs (world) | `<GameSign>.SignGui.{Picture, TitleLabel, ClearLabel, Marks.{Star1..3, Mark1..3}, TodayLabel, Featured.Label}`; the regatta's adds `RacersLabel`; the NestBox's `SignGui.CountLabel` | Server-written; 14 px or more from 6 studs |
| Dock board | `GlasshouseGarden.MillPond.Dock.DockBoardAnchor.DockBoard.{TitleLabel, CountLabel}` | BillboardGui; client-written |
| Guess stake | `FestivalField.GuessStand.Stake.StakeGui.{Question, RevealLabel}` | client-local flip for the guesser |

## Signature Moments

1. **The regatta finish (the ad).**
   - Trigger: your bow crosses the banner.
   - What happens: Claps, Confetti and the time counting up; your place among Mabel, Theo and the others; a pennant drops in.
   - Lasts 3 s, then the result card.
   - Builders: world-builder (the pond, dock, ropes, banner); experience-designer (the boats, panel, result card); luau-scripter (RegattaService, Regatta).
   - Game Master: the ad captures from real races.
2. **The full card.**
   - Trigger: the fourth hole.
   - What happens: the punch, then the card glows and the prize hops into your bag; the chip says "Full card! +3 Lumina seeds".
   - Lasts about 3 s.
   - Builders: experience-designer (CardGui); luau-scripter (FairCardService, FairCard).
3. **The duck parade.**
   - Trigger: your fifth duckling home, or two parades home within 10 s.
   - What happens: the ducklings hop into the water to their mother, then splashes, quacks and the punch.
   - Builders: world-builder (the nest and spots); experience-designer (Duckling, DuckHop); luau-scripter (DucklingService, Ducklings).

## Connection Points

- **The Mill Pond.**
  - From: the south walk's east end through `FairPaths.GlasshousePath` (90, 0.5, 53).
  - To: the gate opening at (90, 0, 58.5), 12 wide, now open and Precise, then the grass bank to the Dock's north end (93, 1, 70).
  - Walking; nothing triggers.
- **The pull lanes.** From the north walk's east end (73, 0, −48), up the access track to the fence gap at x 68..78 and the lanes' east ends (70, 1, −126..−142).
- **Kite Hill.** From the StageYard through the fair-edge fence's opening (67.75, z −6..6), or from the north walk's east end across the sand, to the East stubble gate (97, 0, 0). Then the track to (274, 0, 150), the three flights, and the summit (330, 24, 151).
- **The Guess stand.** The Prize Field's gate (90, 0, −58.5), then 23 studs up the FieldPath to the cart's GuessAnchor (97.5, 1, −82).
- **The duck nest.**
  - Either: the lane between Plot 7 and Patch 1 (x −69..−63) north past the belt to the pond's south bank (−3, 0, −140);
  - or: the pull lanes west across the tractor field.
- **The Orchard.** From the road at the lane (−124, 0.1, 15) through the fence gaps at x −154..−146.

## Script Modifications

**PlayerSchema**
- CURRENTLY: v3, 199 lines, hash 2905333482.
- CHANGE: v4 as in Player Data (types, Profile fields, DEFAULTS, `MIGRATIONS[3]`, an `emptyFair()` helper).
- READS: nothing.
- EDGE CASES: a stray non-table `fair`, `pennants` or `bests` is replaced with fresh tables, never the frozen DEFAULTS.
- INTERACTION: the PlayerData acquire loop; schema-guard S2/S3.

**PlayerData**
- CURRENTLY: 1,500 lines.
- CHANGE: field lists and the dev session only.
- EDGE CASES: a seed's `fair` merges one level deep, as season does.
- INTERACTION: three new writers through `update`.

**Main**
- CURRENTLY: 401 lines.
- CHANGE:
  - REQUIRED_REMOTES + Fair_Start, Fair_Input, Fair_Leave, Fair_Guess (+ Fair_Cheer with S4);
  - RUNTIME_SUBFOLDERS + "Guess";
  - init order: PlayerData → StageService → StandingsService → SeasonService → GardenService → ShopService → MonetizationService → ContestService → FairCardService → FairRoundService → RegattaService → TractorPullService → KiteService → GuessService → DucklingService, then `FairCardService.setPublisher(GardenService.publish)`;
  - join: FairCardService.onJoin, GuessService.onJoin, DucklingService.onJoin after SeasonService.onJoin;
  - leave: RateLimiter → FairRoundService.clear (ends any round through the game's abandon) → DucklingService → GuessService → FairCardService → ContestService → SeasonService → ShopService → GardenService → MonetizationService → PlayerData.release;
  - DevHooks op `Fair` (State, Result <gameId> <mark>, Guess <lbs>, Ducks <csv>, Featured <index>, Race).
- EDGE CASES: a cut game's service is not required; its remote rows and Content `enabled` flag go with it.

**Analytics**
- CHANGE: `Custom` + FairRoundStarted (game index), FairCleared (game index), FairCardFull (counter), FairPennant (tier), GuessMade (counter), DuckFound (found today), DucksAllHome (fullDays): 17 of 100. Economy SKUs as in Economy.

**Balance, Content**
- CHANGE: the rows in Config. Content's header comment names the Drop 5 rows. Portraits: the 18 ids (Game Master).

**ClientState**
- CURRENTLY: 1,097 lines.
- CHANGE:
  - sections `Fair` (Card*, Pennant_*, Best_*, FairRound*, Guess*, Ducks*, Kite*, Pull*) and `FairShared` (Fair*, DuckDay, DuckSpot*, Guess* on ReplicatedStorage);
  - Remotes + the new rows;
  - getters `card()`, `fairShared()`, `guess()`, `ducks()`, `round()`;
  - `fairNow()` = `seasonNow()`.
- EDGE CASES: a missing attribute reads 0 or "".

**GoalPicker**
- CURRENTLY: 696 lines.
- CHANGE:
  - candidate FairCard (A12) through `FairCard.introduced()` and `spotlight()`;
  - TIE_ORDER Ribbon 1, Prize 2, Plot 3, FairCard 4, Index 5;
  - isDone and doneView for FairCard;
  - `noteFairCardFull(prizeText)`;
  - a tap opens `FairCard.openPanel()`.
- Nothing else changes.

**Hud**
- CHANGE: one rule: the chip draws a bar for "FairCard" too (line 439's kind list).

**ActionBubble**
- CURRENTLY: 871 lines.
- CHANGE:
  - `addProvider(provider)`: FairPlay (mode Game, plus Cheer) and PropLife (mode Prop) offer `{ distance, point, mode, view, prompt }`;
  - the bubble focuses the nearest among own slots, the Prize bed, the stall and providers, each kind ranked as today with providers after the stall at equal distance;
  - PromptTriggered delegates to the provider's prompt;
  - **folds buglist #63** (the Prize bubble hides while a panel is open, FairEvents' rule).

**Notify**
- CHANGE: rows 31-34 → FairCard and FairPlay; 35 → GuessStand plus a calm notice; 36-37 → Ducklings; 38 → Regatta. Validation is unchanged (index 1..#Messages).

**FairLife**
- CHANGE: HostFairGames (through `greetAt` from FairCard) and HostFeatured (once per visit on the featured game's first day, at the stage). **Folds buglist #14** (idle offsets applied once an animation's Length > 0).

**CountrysideLife**
- CURRENTLY: 909 lines.
- CHANGE:
  - `react(model, kind, towards)`: a cow turns its head to a point and nods; ducks scatter and regroup; a scarecrow's hat tips;
  - `setSailBoost(multiplier)`;
  - `moverPose(model)`: the trailer's pose for the ride, S3;
  - CountryMoo already plays once its Audio row exists.
- **Folds buglist #47** (the "left out" warning names its four causes; review 82's text).
- EDGE CASES: a reaction on a mover that is not animating starts it for its duration.

**Sfx**
- CHANGE: GROUP_OF + the nine keys (A13).

**RibbonsPage**
- CHANGE: renders `FairCard` at the page's top through `FairCard.renderCompact(frame)`.

**PlotSigns (S5)**
- CHANGE: pops a new pennant on the own rail when in view (`Contest.RailInViewStuds`), as rosettes do.

**FairClient**
- CHANGE:
  - REMOTE_NAMES + 5;
  - ScreenGuis + GameGui, CardGui;
  - SHARED_NAMES + FairRules;
  - CLIENT_FX_FOLDERS + "Games";
  - init after CountrysideLife: PropLife, FairCard, FairPlay, Regatta, TractorPull, KiteHill, GuessStand, Ducklings (Notify still last; ButtonFeel gets both new guis);
  - render steps + FairPlay, Regatta, TractorPull, KiteHill, Ducklings, PropLife;
  - second steps + FairCard, FairPlay, GuessStand, Ducklings, PropLife.

**Unchanged:** GardenService, ShopService, MonetizationService, ContestService, StageService, SeasonService, StandingsService, RateLimiter, ShopSecrets, Products, DayMath, PumpkinLook, RibbonLadder, ContestRound, SeasonCalendar, Fx, Trail, SeedCart, ButtonFeel, WeighIn, WeighQueue, Podium, ContestCard, PatchView, Stall, Satchel, Season, FairEvents, SeasonPage.

**New:** FairRules, FairCardService, FairRoundService, RegattaService, TractorPullService, KiteService, GuessService, DucklingService, and the eight client modules (Scripts Detail).

### Existing system interactions

| System | How Drop 5 touches it | Edge cases |
|---|---|---|
| PlayerData | three new writers; one update per result | an unwritable profile: the round plays, the result card shows the mark, nothing is recorded, and the punch line says nothing |
| GardenService.publish | the one writer of Coins and Seeds_* after prizes and pennants (setPublisher, wired by Main) | a player who left between the update and the publish: publish is skipped |
| SeasonService.now / SeasonCalendar | the card's day, the featured week, the pause, the race prize row | the Studio dev clock moves all four together; live offset 0; outside any season the race row falls back |
| ContestService (read only) | the guess's revealAt from `ContestStartsAt` / `ContestEndsAt` | without them (boot), ContestRound.bounds on Contest.RoundSeconds and OffsetSeconds; a Studio round override shortens the wait |
| The moment lock | a round is a moment | ContestCard and notices wait for it; the round ends on Done, Leave or a 10-s result timeout |
| The Trail | Show me targets are GameSign parts | every target is a BasePart (Trail's goalOf); no-jump routes proved |
| CountrysideLife | reactions, sail boost, the ride's pose | a ride ends if the tractor stops animating or the player jumps |
| FairEvents, the event chip | steps aside in moments, unchanged | — |
| The ripe beacon | shows during rounds | — |
| Build 2 (Drop 4) | builds on the v4 code after this release; the RibbonRail re-layout keeps a keepsake slot | no schema change needed for build 2 (keepsakes and title exist in v3) |

## Progression Arc

| Area | What carries the player |
|---|---|
| Your patch (Drops 1-2) | unchanged; your gate rail now also carries your best pennants |
| The stall and the cart | unchanged; a card's prize can be this week's race variety |
| The stage and the podium | unchanged; guesses are revealed at the weigh-off |
| The Prize Pumpkin Field (Drop 4) | unchanged; Guess the Weight at its gate |
| The countryside (Drop 3) | becomes places: the pond's regatta, the field's pull, the hill's kites, ducklings in every corner, ten props that answer back |
| The Fair Card (new, daily) | four holes → a printed prize; three pennants per game → your best marks; the duckling keepsake at 7 days |

The arc widens rather than climbs. Each game's ★ comes in the first days, its ★★★ needs real skill, and the card renews every day with a featured game each week. Nothing repeats an earlier drop's reward.

## Scope cut

**MUST (the release):**
- schema v4 with D17;
- FairRules, FairCardService, FairRoundService, RegattaService, GuessService, DucklingService;
- the Main and Analytics changes;
- the Mill Pond and the Regatta (headline);
- Guess the Weight;
- Lost Ducklings with the parade;
- the Fair Card (chip, panel, punch, full card);
- pennants on the gate rail and the signs, bests, "Today's best here";
- the featured double punch (config-only, so it stays);
- the finale pause;
- the renewed spots' seats and tap reactions (props 1-5, 7-10);
- the Orchard; Plots 7-8;
- every fix W1-W15;
- the client modules for the above.

**SHOULD**, cut last listed first (each cut is a config row plus not building the module and its pieces):
- **S1 the Tractor Pull.** If cut: `enabled` false, the PullLanes pieces and the access track not built, Holes 3 ("any three of four").
- **S2 Kite Hill.** If cut: `enabled` false; the steps, stubble gate and track still ship as a lookout (cheap, and D9 asks for a place); Holes 3. With S1 also cut, 3 games and Holes 3.
- **S3 the trailer ride.**
- **S4 the cheer** (Fair_Cheer and row 38 not created).
- **S5 the rail pennant pop** (the row still shows; no pop).
- **S6 the duckling keepsake** (fullDays still counts; the pennants at 1, 3 and 7 stay).

**Later, as config or a patch (not in Drop 5):** a lantern week for the ducklings around 11 Nov (a look window row and prop variants); new prize rows; more featured weeks.

## Timeline and Build Order

**Release proposal: Aiden's Alt+P on Thu 5 Nov 2026**, with the build to him Wed 4 Nov.
- It is live a day before week 3 opens (Fri 6 Nov 16:00 UTC), the start of the Regatta's featured week and the ad wave.
- Fallback: Fri 6 or Sat 7 Nov. The featured rotation is config, so the Regatta stays featured to Fri 13 Nov whatever the day.
- The latest useful date is Fri 13 Nov.
- Drop 4's build 2 keeps its dates (target Fri 13 Nov, deadline Fri 20 Nov) and builds on Drop 5's v4 code after this release. **Nothing of build 2 folds into Drop 5**, except that the rail re-layout reserves its keepsake slot.

Every Studio write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`. Never publish work in progress; Alt+P is Aiden's.

0. **Now to Thu 22 Oct. The Studio session is Drop 4's release candidate, so nothing of Drop 5 touches Studio.** Repo-only work:
   - the voxel models authored as JSON and rendered for review (Dock, LaneRopes, FinishBanner, KiteStand, Steps, ChalkLines and boards, HayWagon reuse, SpawnPumpkinMark, the 0.25-grid Duckling and MotherDuck, the client props from the d5 concepts);
   - the 18 portraits rendered and uploaded (Game Master);
   - `world/d5-90-install.luau` and `d5-12-terrain.luau` drafted;
   - the Roblox Event and featuring request drafted (gate below; the featuring request is due 7 days ahead, Thu 29 Oct).
1. **Fri 23 Oct, after Drop 4's Alt+P and the restart. Game Master step 0:**
   - D17 part 1 on the live v3 code;
   - `world/d4-90` finalize once Drop 4 is verified live;
   - the fresh baseline `world/d5-01-baseline.json`;
   - the nine audio picks (licensed library, preload Success, `content/assets.json`).
2. **Fri 23-Sun 25, luau-scripter step 1 (alone):** PlayerSchema v4, PlayerData lists, FairRules, the Balance and Content rows; D17 part 2; mirror-gate S2/S3.
   **In parallel, world-builder stage A** (staged, then apply):
   - W1-W15;
   - Plots 7-8; the Orchard;
   - the stubble gate, the tracks and the gaps;
   - the road gate and edge hedges;
   - the signpost.

   Proofs: Test 4 a-j in full with the new routes, captures, and the d5-90 round trip.
3. **Mon 26-Wed 28, luau-scripter step 2 (server):** FairCardService, FairRoundService, RegattaService, GuessService, DucklingService; then TractorPullService and KiteService; Main and Analytics. Then D18-D24's server parts.
   **World-builder stage B:** the Mill Pond (terrain, dock, ropes, banner, benches, sign), the Guess stand, the duck pond and spots, the pull lanes, Kite Hill, prompts and sit spots. Proofs: the cone, walk times, steps, spots, decor, reach.
4. **Wed 28-Fri 30:** luau-reviewer's server lens:
   - the one-update grant;
   - idempotent prizes and pennants;
   - the guess's secret weight;
   - every handler's order;
   - board #2's lag rules.

   **In parallel, experience-designer build mode:** the UI Brief's Names, Assets.Props, Assets.Fx, the world GUIs and the handoff.
5. **Sat 31 Oct, the cut decision:** S1 and S2 by readiness (Holes follows).
   **Fri 30-Mon 2 Nov, luau-scripter step 3 (client):** the eight modules and the modified list; a cross-check of the 15 literal FireServer sites.
6. **Mon 2-Wed 4 Nov, Game Master:**
   - mirror and mirror-gate;
   - luau-reviewer client lens until PASS;
   - ui-designer finisher;
   - roblox-playtester 8/8;
   - drills D17-D24 plus the re-runs;
   - the walkthrough, blind play and fresh eyes;
   - the before/after board from real captures (board #4);
   - preflight: no Dev* attribute (DevSeasonClock, DevContestRoundSeconds), no SeasonClockOffset, helpers removed, d5-90 state recorded, no FairTest bindable in the place file.
7. **Thu 5 Nov:** Aiden's Alt+P; restart servers; live checks; schema-snapshot v4; `d5-90` finalize after it is verified live.

## Part Budget

| Folder | Before (audit) | Drop 5 | Line (cap) | Notes |
|---|---|---|---|---|
| Hub | 199 | 203 | 205 (was 200) | +3 signpost boards (wayfinding to the games), +1 SpawnPumpkinMark (W11). Sit spots are attachments |
| Patches | 269 | 269 | 270 | hedge strips rebuilt taller (0) |
| FairPaths | 32 | 32 | 35 | — |
| Ground | 1 | 1 | 1 | — |
| MorePatches | 15 | 25 | 30 (was 16) | 3 fence runs and a 2-union hay wagon per plot |
| MarketLane | 7 | 17 | 20 (was 8) | the Orchard: 6 tree unions and 2 picnics |
| GlasshouseGarden | 11 | 19 | 25 (was 12) | dock 2, ropes 2, banner 2, benches 1, sign 1 |
| FestivalField | 54 (65 at worst) | 58 (69 at worst) | 75 | cart 2, stake 1, sign 1 |
| Countryside.Near | 177 | 170 | 230 | −20 (W1) −6 (W3) +14 (pull lanes, S1) +4 (duck pond) +1 (stubble leaf) |
| Countryside.Middle | 42 | 48 | 70 | Kite Hill +6 (S2) |
| Countryside.Far | 17 | 25 | 30 | W8 at most +8 |
| **Under Map** | **824** | **867** | **880** | at worst 878, if a Halloween dressing window returns (the field's set +11); the hard limit 1,200 and StreamingEnabled off are unchanged |
| Runtime, server | ≤ 222 | ≤ 227 | — | + the mystery pumpkin (5) |
| Client-local | ≤ 100 | ≤ 185 | 185 | board #3 (the pools at their caps at once); measured worst scene about 150 |
| Templates, Assets, Drop5Stage | not counted | — | — | as before |

- **What the fixes give back:** W1 −20 and W3 −6, against W8 at most +8, W11 +1, the plots +10 and the stubble leaf +1. The fixes net −6, and the new places add 49 (S1 14, S2 6).
- **Reserve:** 13 in today's dressing, 2 at the worst dressing.
- **The next drop that fills Plots 7-8 (two Patch clones, about 88 parts) needs a new Map line.** It stays far under 1,200; B8's streaming rule re-decides only at 1,200.

## PLAY-TEST WALKTHROUGH

Goal: as a returning player in the Regatta's featured week, guess the mystery pumpkin, win a regatta, see the guess revealed at the weigh-off, and pull a full load on the tractor field, so the day's Fair Card fills and pays its prize.

Proof: `Players.<name>` attributes `CardHoles` expected `4` and `CardPrizeDay` expected `20764`, within 5 seconds of the pull's result (both written by FairCardService). Backup: `Pennant_regatta` ≥ 1 and `Seeds_lumina` up by 3 (prize row 5). Read with `execute_luau`, `datamodel_type: "Server"`.
- If S1 is cut: Holes is 3, the proof is `CardHoles` 3 after step 7, and steps 8-9 are skipped.

**Prep** (Game Master, Edit):
- ServerStorage `DevSeasonClock` = 1794052800 (Sat 7 Nov 2026 12:00 UTC: UTC day 20764, week 3, featured Regatta, prize row 5 "3 Lumina seeds");
- `DevContestRoundSeconds` 60;
- Memory mode;
- `DevSeedJson` = a returning player: `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}`;
- helpers installed;
- all removed at clean-up.

**Controls:**
- E = the StartPrompt in every game.
- The in-round transport is the Studio-only `Workspace.ClientFx.Games.FairTest` BindableEvent: `execute_luau` with `datamodel_type "Client"`, Fire("tap"), Fire("down"), Fire("up"). It calls the same functions as `PlayerGui.GameGui.BigButton`. The MCP's tools cannot keep a 0.8-s rhythm, so this is the documented transport; report each use.
- Buttons:
  - `PlayerGui.ActionGui.Bubble.Buttons.GameButton`;
  - `PlayerGui.GameGui.Panel.Guess.{MinusButton, PlusButton, GuessButton}`;
  - `PlayerGui.GameGui.Result.{AgainButton, DoneButton}`, `PlayerGui.GameGui.LeaveButton`;
  - `PlayerGui.HudGui.GoalChip` (opens the card), `PlayerGui.CardGui.Panel.Games.Tile_<id>.ShowMe`, `PlayerGui.CardGui.Panel.CloseButton`.
- character_navigation at speed 1; Patch 1 walks route from the east via (−3, 1, −40) (decision 51).

**Hazards per zone:**
- Workspace.Map.GlasshouseGarden: the Mill Pond is Terrain water. A player who walks in swims; nothing hurts. Walk on the dock.
- Workspace.Map.Countryside: none (the boundary walls stand behind the new gates and hedges).
- Workspace.Map.Hub, Patches, FairPaths, FestivalField, MarketLane, MorePatches: none.

**Steps** (solo; PatchIndex 1):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect:
   - Server: ReplicatedStorage `FairFeatured` 3, `FairPrize` 5, `FairDay` 20764, `FairPaused` false, `GuessOpen` true, `DuckSpot1..5` set;
   - Player `CardHoles` 0;
   - `Workspace.Runtime.Guess.Mystery` present.
2. Navigate to `Workspace.Map.FestivalField.GuessStand.GuessSign` (through the Prize Field's gate). Expect `ActionGui.Bubble` Mode "Game", GameId "guess".
3. Game Master: DevHooks `Fair Guess 400`. Then press E (or click GameButton). Click `MinusButton` ten times (500 → 400 lbs), then `GuessButton`. Expect `GuessDay` 20764, `GuessLbs` 400, `GuessRevealAt` > 0, `CardHoles` still 0. Click `DoneButton`.
4. Navigate to `Workspace.Map.GlasshouseGarden.MillPond.RegattaSign`. Expect Mode "Game", GameId "regatta". Press E. Within 2 s expect `FairRound` "regatta"; within 5 s `MillPond.RaceState` "Racing".
5. Transport: Fire("tap") every 0.8 s until the result (60 s at most). Expect:
   - the player's lane `Lane<k>FinishDs` between 1 and 499;
   - `GameGui.Result.Visible`;
   - `CardHoles` 2 (featured);
   - `Pennant_regatta` ≥ 1;
   - `Best_regatta` ≤ 499.
6. Click `GameGui.Result.DoneButton`. Within 2 s expect CameraType Custom and `FairRound` "".
7. Wait for the round end (60 s at most). Expect `GuessRevealAt` 0, `GuessTrueLbs` 400, `GuessBand` 4, `CardHoles` 3, `Pennant_guess` 3.
8. Navigate to `Workspace.Map.Countryside.Near.PullLanes.PullSign`. Expect GameId "pull". Press E; expect `FairRound` "pull" and a `PullLanes.Lane<k>UserId` equal to the player's.
9. Transport: Fire("down"), wait 1.4 s; then repeat Fire("up"), 0.3 s, Fire("down"), 0.4 s until pull 1 ends (14 s at most); then Fire("up") and let pulls 2 and 3 run out. Expect, within 5 s of the result: **`CardHoles` 4 and `CardPrizeDay` 20764**, and `Seeds_lumina` up by 3.

**Abort if:**
- `FairFeatured` is not 3 within 20 s of spawn (the dev clock is missing);
- a GameSign is missing, or its Trail route returns NoPath;
- `FairRound` stays "" 3 s after E;
- a round ends with no FairResult;
- `CardHoles` rises by more than a step allows (a double punch outside the featured game means the build is broken);
- the camera stays Scriptable 5 s after Done;
- any error from Main, a Service, FairClient or a Client module.

**BLIND PLAY goal** (DevSeasonClock in week 3, real rounds, 10 minutes or 30 rounds):
- Pass:
  - Drop 3's gates (TutorialStep ≥ 5, PumpkinsSold ≥ 1, found through the world);
  - and either one game started from the world with its round ended (`FairRound` back to "" after a FairResult) or one duckling found (`DucksFound` > 0), with no transport.
- Informational: whether it noticed the card, followed a Show me, or tried a prop.

**Fresh eyes.** The 18-frame first 5 minutes, plus 10 Drop 5 frames:
1. the card's intro (host and chip);
2. the card panel;
3. the regatta gathering;
4. mid-race;
5. a result card with a pennant;
6. the punch moment;
7. the full card;
8. the guess panel;
9. a duckling parade;
10. Kite Hill (or the pull).

Added questions: "What is the Fair Card and how do you fill it?", "What would you do next?", "Does any game look like gambling or betting?" Pass: the main loop and the next goal are never unclear, the chip does not churn (board #1), and no frame reads as gambling.

**Playtester manifest deltas:**

| Test | Must now find |
|---|---|
| Test 1, structure | 63 scripts at the paths above (59 with S1 and S2 cut); 15 RemoteEvents (14 without S4); GameGui and CardGui; the Mill Pond, Guess stand, duck pond and spots, pull lanes (S1) and Kite Hill (S2) by name; GlasshouseGarden and MarketLane Status "Open"; Plots 7-8 with 5 fence runs and a wagon; Signpost with 7 boards; `Runtime.Guess`; 1 SpawnLocation |
| Test 2, substance | `--!strict`; byte-identical to the Drop 4 mirror except the modified list; PlayerSchema v4 with MIGRATIONS[1..3]; one ProcessReceipt; every DataStore write pcall'd; no absolute world position in scripts; no pass, product or boost read in any fair module; the true weight never written to a replicated attribute before a reveal |
| Test 3, remotes | 15 remotes; a handler for every C→S remote; 15 literal FireServer sites; Ui_Notify rows 1-38 with the layouts on both sides; no string on rows 31-38 |
| Test 4, world | the cone (the banner and boats ≤ 8; the guess pumpkin at 1,500 lbs outside it; a kite 100 studs over the summit in the weigh-in capture); Trail Success, no jump, from the green and every gate front to each GameSign and each DuckSpot, within the A11 limits; the steps walked; W1's camera test; W2's JSON check; W5's rays; W8's captures; W13's cart sweep; arrival frames with the taller strips; the decor clause with the new routes; reserved names; the tag census (nothing under ServerStorage); every district building inside its Bounds; per-folder counts against the Part Budget lines |
| Test 5, UI | the UI Brief Names; the big button, slider and result buttons ≥ 44 px at 844x390 and 667x375; text ≥ 14 px; no TextBox; nothing season- or card-related beside a Robux price; glyph rules (stars are images) |
| Test 6, tags and config | the Tags table counts; every new Balance key present and read; FairGames 5, FairPrizes 6, FairRacers 5, KiteLooks 5, GuessBands 4, DuckAreas 4, Messages 38; the 18 portrait ids preload Success; every Audio row's id in content/assets.json verified |
| Test 7, performance | a 6-boat race seen from the bank, 3 parades and 6 kites, with Drop 4's Test 7 load: server Heartbeat ≤ 20 ms; client-local ≤ 185 (report the measured worst); continuous emitters ≤ 60/s; PointLights 18; Map ≤ 880 |
| Test 8, boot | clean boots at three dev clocks (week 3, Fri 13 Nov 16:00 across the featured turn, inside the finale pause): within 2 s the Fair* and Duck* attributes; within 10 s the mystery pumpkin and the signs; no warnings from game scripts (a missing Audio row stays silent) |

## Risk Areas

- **Scope in two weeks (HIGH).** Mitigation: strict MUST and SHOULD lines, the cut decision on Sat 31 Oct, Holes as a config row, and repo-only prep before Studio frees up.
- **Rollback after release (v4).** Mitigation: D17 on both builds; the release ask says it plainly; restart servers after Alt+P; the undo is Private plus a roll-forward.
- **Lag fairness on phones.** Mitigation: interval, state and window judging (board #2); D19-D21 with 200 ms and jitter scripts.
- **The regatta feels slow** (about 1.6 studs/s on a 60-stud course). Mitigation: the camera rides close and every stroke splashes; fresh eyes judges it; `CourseStuds` is one row.
- **Answers leak online.** Mitigation: Guess is per server and per day. Duckling spots are global, but finding them is cheap fun, not a contest.
- **Exploits.** A scripted perfect paddle, a teleport to the spots, a read of the mystery pumpkin's size. Mitigation: daily caps bound the value to one punch a game a day and 850 coins once ever per game. No client score is ever accepted; server simulations decide every mark; every remote is rate-limited.
- **A Drop 4 hotfix during the build** (Halloween week). Mitigation: `d5-90 undo` restores the Drop 4 world; modules with unreviewed Drop 5 work reset to the Drop 4 mirror; then the hotfix, review, mirror-gate, preflight and Alt+P, as D.5.
- **The character pin glitches** (a stuck sit, a character left on the water). Mitigation: release on any error and on every phase end; the server's `PivotTo` to the exit mark at 20 studs; a jump always stands you up.
- **GoalPicker churn (board #1).** Mitigation: A12's standing and hold; fresh eyes.
- **The Map line is thin at the worst dressing (2 spare).** Mitigation: per-folder lines; W8 is "at most +8"; the next Halloween dressing needs a 2027 config row and a cap review anyway.
- **"Guess the Weight" read as a prediction game by moderation.** Mitigation: no stake; the weight is fixed first; every guess inside a band is paid; the words are bands, not odds. The research memo judges it estimation.
- **Audio picked by metadata.** Mitigation: verified licensed takes; silent keys rather than id 0; the release ear checks.
- **The Trail up the steps.** Mitigation: Precise unions, a no-jump proof and a walk test before stage B is accepted.

## Mobile Checklist

- [x] **Every action has a touch path:** the bubble's GameButton and PropButton, the big button, the inset slider, the steelyard's weight and the −/+ buttons, Leave, Again and Done, the chip (the card), Show me, Sit and Pat. Nothing needs a key.
- [x] **UI is Scale-based, with 44 px targets and 14 px text** at 844x390 and 667x375. The big button sits in the jump zone only while the jump button is hidden, and nothing sits under the move zone or at a screen edge.
- [x] **Parts are under budget:** 867 of 880 (hard limit 1,200); client-local 185 or fewer; continuous emitters 60/s or fewer.

## Proposals for Aiden's review (not gates)

1. Release Thu 5 Nov (Alt+P), with the Regatta featured from release to Fri 13 Nov; then Pull, Kite, Ducks and Guess in turn each Friday.
2. Guess the Weight stands at the Prize Pumpkin Field's gate, not at the growers' row. The weigh-in cone and the walks leave no room near the stage for a pumpkin of up to 11 studs.
3. The card's prize rotation (2 Lumina; 2,000 coins; 1 Jarrahdale; this week's race variety; 3 Lumina; 2,500 coins) and pennants at 100/250/500 coins.
4. The regatta's racers and paces: Mabel 39 s, Theo 43.5 s, Rosie 46 s, Fern 49 s, Bert 53 s. Rosie and Bert are new fair names.
5. The patch hedge strips raised to 8.5 studs (D11), so nobody can stand on them.
6. The trailer ride as a SHOULD, cut first if time is short.
7. Build 2 stays separate (target 13 Nov, deadline 20 Nov).
8. A lantern week for the ducklings around 11 Nov, as a later option.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 5 release: once every gate passes (reviewer, mirror-gate with schema-guard S2/S3 for v4, playtester 8/8, drills D17-D24 plus the re-runs, walkthrough, blind play, fresh eyes), review the before/after board and press Alt+P by Thu 5 Nov, then restart servers for updates. Know before you press: from this release saves are version 4, so the Drop 4 build can only show them read-only (nothing saves, purchases wait); the undo is the Audience switch to Private plus a roll-forward fix, not a Version History restore.", "since": "2026-10-16" }
- { "gate": "spending", "ask": "The mid-season ad wave led by the Pumpkin Regatta (your pick): the Game Master brings a costed plan (the Engagement objective as at the opening, 16:9 regatta creatives from real Studio captures) to start Fri 6 Nov; you set the budget and dates.", "since": "2026-10-16" }
- { "gate": "studio_ui", "ask": "Creator Hub, in your Chrome with your OK: create a Roblox Event 'The Pumpkin Regatta' for the release (Thu 5 Nov) with Notify Me, submit the free Off-Platform Featuring request 7+ days ahead (by Thu 29 Oct), post the update announcement at release, and swap in a regatta thumbnail then.", "since": "2026-10-16" }

Sources (originality check):
- [Live Roblox charts (rowatcher)](https://rowatcher.com/charts)
- [How to catch fish in Fisch (VGC)](https://videogameschronicle.com/guide/fisch-fishing-tips)
- [Fish It! beginner guide (pixeltwelve)](https://pixeltwelve.com/articles/fish-it-beginner-guide)
- [Fish It!: a beginner's guide (Sportskeeda)](https://www.sportskeeda.com/roblox-news/fish-it-a-beginner-s-guide)
- [Adopt Me Halloween event 2026 (games.gg)](https://games.gg/adopt-me/guides/adopt-me-halloween-event/)
- [Roblox Halloween Spotlight Adopt Me guide (Deltia's Gaming)](https://deltiasgaming.com/?p=386130)
- [Kite Combat stats (rotrends)](https://rotrends.com/game/6579282112/Kite-Combat)
- [Find the Ducks walkthrough (allthings.how)](https://allthings.how/find-the-ducks-walkthrough-every-world-and-duck-location-roblox/)
- [Duck Escape [Horror] guide (allthings.how)](https://allthings.how/duck-escape-horror-how-to-find-all-ducklings-and-escape/)
- [Bloxburg Duck Hunt event (Deltia's Gaming)](https://deltiasgaming.com/?p=194285)
- [Guess My Weight stats (Bloxodes)](https://bloxodes.com/stats/games/guess-my-weight-10188485939)
- [A Roblox boat-race experience](https://www.roblox.com/games/9481718470)
- [Build a Tractor: a beginner's guide (Sportskeeda)](https://www.sportskeeda.com/roblox-news/build-a-tractor-a-beginner-s-guide)
- [West Coast Giant Pumpkin Regatta 2025 (Africanews)](https://www.africanews.com/amp/2025/10/21/giant-pumpkin-regatta-makes-a-splash-in-oregon/)

Files this document was built from (all in C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\):
- prompts\drop5-fair-games.md
- reports\v2\120-world-audit-drop5.md, 121-research-fair-games.md, 123-experience-designer-board-drop5.md, 124-experience-spec-drop5.md
- architecture-v2-drop4.md, architecture-v2-drop3.md, architecture-v2.md, architecture.md
- src-mirror\ (Balance, Content, PlayerSchema, PlayerData, Main, SeasonService, Analytics, GardenService, ClientState, GoalPicker, Hud, ActionBubble, Notify, FairClient, CountrysideLife, RibbonsPage, Trail, ContestRound, DayMath, RateLimiter)
- state.json, buglist.md

ARCHITECTURE COMPLETE
